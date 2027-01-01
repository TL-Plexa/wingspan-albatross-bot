using CUDA, JSON3
using CUDA: CUBLAS

const AT_LAYOUTS = (2, 3)
const AT_LAYOUT = 2
const AT_FORMAT = "attn-export-1"
const AT_REC = 24; const AT_SCMAX = 53
const AT_PSLOT = AT_SCMAX + 1
const AT_NKNOWN = 10
const AT_NPX = 1 + AT_NKNOWN
const AT_NSLOT = AT_PSLOT + AT_NKNOWN
const AT_GX = 53
const AT_GX_G = 25
const AT_GX_SBQ = 15
const AT_GX_BON = 25
const AT_GX_GOAL = 49
const AT_GLOB = 48; const AT_GOAL = 12; const AT_BONUS = 4; const AT_NBON = 8; const AT_NGOAL = 4
const AT_NTAIL = AT_NBON + AT_NGOAL + 1 + 6
const AT_OW = 183
const AT_STATIC = 86; const AT_XW = 119; const AT_ROWW = 26
const AT_PH_SETUP = 11
const AT_DCHUNK = 4096
const AT_RCHUNK = 32768

at_erf(x::Float32) = ccall((:erff, Base.Math.libm), Float32, (Float32,), x)
CUDA.@device_override at_erf(x::Float32) = ccall("extern __nv_erff", llvmcall, Cfloat, (Cfloat,), x)
@inline at_gelu(x::Float32) = x * 0.5f0 * (1f0 + at_erf(x * 0.70710677f0))

struct AttnNetW
    d::Int; nh::Int; nl::Int
    layout::Int
    w::Dict{String, Any}
    card_row::Vector{Int16}
    pool::String
    prefix::String
    light::Bool
    plan::Bool
    key::Int
    bopt::Bool
    copt::Bool
    cofix::Bool
    fan::Bool
    fanfix::Bool
    gift::Bool
    val::Bool
    form::Bool
    rare::Bool
    payoff::Bool
end

function at_read_export(prefix::AbstractString)
    man = JSON3.read(read(prefix * ".json", String))
    String(man.format) == AT_FORMAT || error("$(prefix).json: format $(man.format), expected $(AT_FORMAT)")
    Int(man.token_layout) in AT_LAYOUTS || error("$(prefix).json: token layout $(man.token_layout), the device forwards layouts $(AT_LAYOUTS)")
    ENDIAN_BOM == 0x04030201 || error("at_read_export: a little-endian host is needed")
    raw = Vector{Float32}(undef, filesize(prefix * ".f32") ÷ 4)
    read!(prefix * ".f32", raw)
    host = Dict{String, Array{Float32}}()
    for t in man.tensors
        shp = Int[Int(x) for x in t.shape]; n = prod(shp; init = 1); o = Int(t.offset) ÷ 4
        o + n <= length(raw) || error("$(prefix).f32 is shorter than the manifest says ($(t.name))")
        host[String(t.name)] = length(shp) <= 1 ? raw[o + 1:o + n] : reshape(raw[o + 1:o + n], reverse(shp)...)
    end
    return man, host
end

function at_widen!(host, cfg, d, prefix)
    tab = host["card_table"]; n0 = size(tab, 2); nf = Int(get(cfg, :fan_rows, 0))
    for (n, k) in (("fn_table", size(tab, 1)), ("fn_pow", size(host["pow_table"], 1)), ("fn_card_emb.weight", d))
        nf > 0 && haskey(host, n) && size(host[n]) == (k, nf) || error("$(prefix): cfg fan_in 1 needs $(n) of PyTorch shape ($(nf), $(k)) (cfg fan_rows $(nf))")
    end
    haskey(host, "fn_ids") && length(host["fn_ids"]) == nf || error("$(prefix): cfg fan_in 1 needs fn_ids with $(nf) card ids")
    (size(host["pow_table"], 2) == n0 && size(host["card_emb.weight"], 2) == n0) || error("$(prefix): card_table, pow_table and card_emb.weight differ in their rows")
    ids = Int.(host["fn_ids"]); cr = host["card_row"]
    for k in 1:nf
        1 <= ids[k] < length(cr) && Int(cr[ids[k] + 1]) == n0 + k - 1 || error("$(prefix): card_row of promo card $(ids[k]) is not row $(n0 + k - 1)")
    end
    pw = size(host["pow_table"], 1); pc = get(cfg, :fan_pcols, nothing)
    (pc !== nothing && haskey(host, "fn_pow_proj.weight")) || error("$(prefix): cfg fan_in 1 needs fn_pow_proj.weight and cfg fan_pcols: a net converted before that change, convert it again (python/attn_fanpack.py --convert)")
    pcol = Int[Int(x) + 1 for x in pc]
    (!isempty(pcol) && all(k -> pcol[k] < pcol[k + 1], 1:length(pcol) - 1) && 1 <= pcol[1] && pcol[end] <= pw) || error("$(prefix): cfg fan_pcols must be an ascending list of power columns, 0 to $(pw - 1)")
    size(host["fn_pow_proj.weight"]) == (length(pcol), d) || error("$(prefix): cfg fan_in 1 needs fn_pow_proj.weight of PyTorch shape ($(d), $(length(pcol)))")
    all(==(0f0), host["pow_table"][pcol, :]) || error("$(prefix): a standard card uses a power column of fn_pow_proj (cfg fan_pcols); make a new list with python/attn_fanpack.py --refresh")
    host["card_table"] = hcat(tab, host["fn_table"]); host["pow_table"] = hcat(host["pow_table"], host["fn_pow"])
    host["card_emb.weight"] = hcat(host["card_emb.weight"], host["fn_card_emb.weight"])
    return pcol
end

function at_pool_guard(card_row, nrows, C, who)
    for id in 1:size(C, 1)
        C[id, C_HAB] != 0 || continue
        r = id + 1 <= length(card_row) ? Int(card_row[id + 1]) : 0
        0 < r < nrows || error("$(who): card $(id) has no row in the net's card table ($(length(card_row) - 1) ids, $(nrows) rows); a net for the fan packs is made by python/attn_fanpack.py")
    end
    return nothing
end

function at_load(prefix::AbstractString)
    man, host = at_read_export(prefix)
    cfg = man.cfg
    d = Int(cfg.dim); nh = Int(cfg.heads); nl = Int(cfg.layers)
    Int(man.opt_pad) == AT_OW || error("$(prefix): option width $(man.opt_pad), the device builds $(AT_OW)")
    Int(get(cfg, :ctx_w, 0)) == 0 || error("$(prefix): ctx_w > 0 (plain context on the global token) has no device forward")
    pool = String(man.pool); env = get(ENV, "WZ_POOL", "")
    (isempty(env) || env == pool) || error("$(prefix): pool $(pool), WZ_POOL $(env)")
    pool == "standard" || error("$(prefix): pool $(pool); the device engine plays the standard pool")
    d % nh == 0 || error("$(prefix): dim $(d) not divisible by heads $(nh)")
    fan = Int(get(cfg, :fan_in, 0)) == 1; fanfix = Int(get(cfg, :fan_fix, 0)) == 1
    fanfix && !fan && error("$(prefix): cfg fan_fix 1 needs fan_in 1")
    if fan
        Int(man.token_layout) == 3 && Int(get(cfg, :card_opt, 0)) == 1 || error("$(prefix): cfg fan_in 1 needs token layout 3 and card_opt 1")
        pcol = at_widen!(host, cfg, d, prefix)
    end
    w = Dict{String, Any}()
    lin(n) = (w[n * ".W"] = CuArray(permutedims(host[n * ".weight"])); w[n * ".b"] = CuArray(host[n * ".bias"]))
    vec_(dst, src) = (w[dst] = CuArray(host[src]))
    for n in ("stem_card", "stem_bonus", "stem_goal", "stem_global", "stem_setup", "stem_row", "score.1", "score.4", "score.6")
        lin(n)
    end
    for l in 0:nl - 1
        p = "enc.layers.$(l)."
        w[p * "Win"] = CuArray(permutedims(host[p * "self_attn.in_proj_weight"])); vec_(p * "bin", p * "self_attn.in_proj_bias")
        lin(p * "self_attn.out_proj"); lin(p * "linear1"); lin(p * "linear2")
        for q in ("norm1", "norm2")
            vec_(p * q * ".w", p * q * ".weight"); vec_(p * q * ".b", p * q * ".bias")
        end
    end
    vec_("norm.w", "norm.weight"); vec_("norm.b", "norm.bias"); vec_("score.0.w", "score.0.weight"); vec_("score.0.b", "score.0.bias")
    for e in ("type_emb", "pos_emb", "card_emb", "bonus_emb", "goal_emb", "phase_emb", "act_emb", "qphase_emb")
        vec_(e, e * ".weight")
    end
    ow = host["opt_W"]
    size(ow) == (d, AT_OW, 5) || error("$(prefix): opt_W $(size(ow))")
    w["optW"] = [CuArray(ow[:, :, k]) for k in 1:5]
    w["optb"] = [CuArray(host["opt_b"][:, k]) for k in 1:5]
    vec_("no_pend", "no_pend")
    tab = host["card_table"]
    size(tab, 1) == 89 || error("$(prefix): card table width $(size(tab, 1))")
    maximum(host["card_row"]) < size(tab, 2) || error("$(prefix): card_row names row $(Int(maximum(host["card_row"]))), the card table has $(size(tab, 2)) rows")
    w["tstatic"] = CuArray(vcat(tab[1:45, :], tab[49:89, :]))
    length(host["fact_mask"]) == AT_XW || error("$(prefix): fact_mask length")
    vec_("fact", "fact_mask")
    w["act_class"] = CuArray(Int32.(host["act_class"])); w["hab_of_act"] = CuArray(Int32.(host["hab_of_act"]))
    w["mem6"] = CuArray(reshape(Int32.(1:6), 1, 6, 1))
    w["tys_row"] = CuArray(reshape(Int32[11, 11, 11, 12, 12, 12], 6, 1)); w["pos_row"] = CuArray(reshape(Int32[19, 20, 21, 19, 20, 21], 6, 1))
    w["pos_bonus"] = CuArray(reshape(Int32.(22:29), 8, 1))
    lay = Int(man.token_layout)
    if lay == 3
        size(host["stem_gx.weight"]) == (AT_GX_G, d) || error("$(prefix): stem_gx $(size(host["stem_gx.weight"])), want ($(AT_GX_G), $(d)) (an in19 export before in19.5?)")
        for n in ("stem_gx", "play_proj", "stem_btier", "stem_gopp", "bon_link", "known_proj")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
        vec_("play_flag", "play_flag"); vec_("known_flag", "known_flag")
        w["zero_d"] = CUDA.zeros(Float32, d)
        haskey(host, "pow_table") && haskey(host, "pow_proj.weight") || error("$(prefix): layout-3 export without pow_table / pow_proj (made before in19.12: convert again)")
        pw = size(host["pow_table"], 1)
        size(host["pow_table"], 2) == size(tab, 2) && size(host["pow_proj.weight"]) == (pw, d) || error("$(prefix): pow_table $(size(host["pow_table"])), pow_proj $(size(host["pow_proj.weight"]))")
        w["pow_table"] = CuArray(host["pow_table"])
        w["pow_emb"] = CuArray(permutedims(host["pow_proj.weight"])) * w["pow_table"]
        if fan
            Wp = CuArray(permutedims(host["pow_proj.weight"])); n0 = size(tab, 2) - size(host["fn_pow"], 2)
            Wf = CuArray(permutedims(host["fn_pow_proj.weight"]))
            w["pow_emb"] = hcat(Wp * w["pow_table"][:, 1:n0], Wp * CuArray(host["fn_pow"]) .+ Wf * CuArray(host["fn_pow"][pcol, :]))
        end
    end
    light = Int(get(cfg, :power_light, 0)) == 1
    if light
        haskey(host, "light_proj.weight") && size(host["light_proj.weight"]) == (PL_IN, d) ||
            error("$(prefix): cfg power_light 1 needs light_proj.weight of PyTorch shape ($(d), $(PL_IN))")
        w["light_proj.W"] = CuArray(permutedims(host["light_proj.weight"]))
    end
    plan = Int(get(cfg, :plan_code, 0)) == 1
    if plan
        haskey(host, "stem_plan.weight") && size(host["stem_plan.weight"]) == (PLN_IN, d) ||
            error("$(prefix): cfg plan_code 1 needs stem_plan.weight of PyTorch shape ($(d), $(PLN_IN))")
        w["stem_plan.W"] = CuArray(permutedims(host["stem_plan.weight"]))
    end
    key = Int(get(cfg, :key_emb, 0))
    if key > 0
        haskey(host, "key_emb.weight") && size(host["key_emb.weight"]) == (d, key) && haskey(host, "kpfx_emb.weight") &&
            size(host["kpfx_emb.weight"]) == (d, KID_PFX_N) || error("$(prefix): cfg key_emb $(key) needs key_emb.weight ($(key), $(d)) and kpfx_emb.weight ($(KID_PFX_N), $(d))")
        vec_("key_emb", "key_emb.weight"); vec_("kpfx_emb", "kpfx_emb.weight")
    end
    bopt = Int(get(cfg, :bonus_opt, 0)) == 1
    if bopt
        lay == 3 || error("$(prefix): cfg bonus_opt 1 needs token layout 3")
        for (n, k) in (("bopt_glob", d), ("bopt_kept", d), ("bopt_link", d), ("bopt_num", BO_F + 1))
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (k, d) || error("$(prefix): cfg bonus_opt 1 needs $(n).weight of PyTorch shape ($(d), $(k))")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    copt = Int(get(cfg, :card_opt, 0)) == 1; cofix = Int(get(cfg, :card_opt_fix, 0)) == 1
    (copt && !bopt || cofix && !copt) && error("$(prefix): cfg card_opt 1 needs bonus_opt 1, card_opt_fix 1 needs card_opt 1")
    if copt
        for (n, k) in (("copt_glob", d), ("copt_kept", d), ("copt_link", d), ("copt_run_proj", d), ("copt_num", CO_F), ("copt_run_flag", 3))
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (k, d) || error("$(prefix): cfg card_opt 1 needs $(n).weight of PyTorch shape ($(d), $(k))")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    if fan
        for (n, k) in (("fn_mark", 2), ("fn_rev", 2), ("fn_glob", FN_XG), ("fn_run", d), ("fn_top1", d), ("fn_top2", d), ("fn_disc", d),
                       ("fn_opbon", d), ("fn_deck", d), ("fn_blink", d), ("fn_src", 3))
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (k, d) || error("$(prefix): cfg fan_in 1 needs $(n).weight of PyTorch shape ($(d), $(k))")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    gift = Int(get(cfg, :gift_in, 0)) == 1
    if gift
        lay == 3 && copt || error("$(prefix): cfg gift_in 1 needs token layout 3 and card_opt 1")
        for n in ("gf_card", "gf_glob")
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (GF_IN, d) || error("$(prefix): cfg gift_in 1 needs $(n).weight of PyTorch shape ($(d), $(GF_IN)): convert the net again (python/attn_fanpack.py --convert .. --gift 1)")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    val = Int(get(cfg, :val_in, 0)) == 1
    if val
        lay == 3 && copt || error("$(prefix): cfg val_in 1 needs token layout 3 and card_opt 1")
        for (n, k) in VF_LAYERS
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (k, d) || error("$(prefix): cfg val_in 1 needs $(n).weight of PyTorch shape ($(d), $(k)): convert the net again (python/attn_valopt.py --convert)")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    form = Int(get(cfg, :form_fix, 0)) == 1
    form && !(lay == 3 && copt) && error("$(prefix): cfg form_fix 1 needs token layout 3 and card_opt 1")
    rare = Int(get(cfg, :rare_in, 0)) == 1
    if rare
        val && bopt || error("$(prefix): cfg rare_in 1 needs val_in 1 and bonus_opt 1")
        for (n, k) in RR_LAYERS
            haskey(host, n * ".weight") && size(host[n * ".weight"]) == (k == 0 ? d : k, d) || error("$(prefix): cfg rare_in 1 needs $(n).weight of PyTorch shape ($(d), $(k == 0 ? d : k)): convert the net again (python/attn_rareopt.py --convert)")
            w[n * ".W"] = CuArray(permutedims(host[n * ".weight"]))
        end
    end
    payoff = Int(get(cfg, :payoff_in, 0)) == 1
    if payoff
        val || error("$(prefix): cfg payoff_in 1 needs val_in 1")
        haskey(host, "rp_row.weight") && size(host["rp_row.weight"]) == (RP_W, d) || error("$(prefix): cfg payoff_in 1 needs rp_row.weight of PyTorch shape ($(d), $(RP_W)): convert the net again (python/attn_payoff.py --convert)")
        w["rp_row.W"] = CuArray(permutedims(host["rp_row.weight"]))
    end
    return AttnNetW(d, nh, nl, lay, w, Int16.(host["card_row"]), pool, String(prefix), light, plan, key, bopt, copt, cofix, fan, fanfix, gift, val, form, rare, payoff)
end

@inline at_b(c, k, j, b) = Int(@inbounds c[k, j, b])

function at_decode_kernel!(X, F, CID, TY, POS, MEM, cards, tstat, fact, Sc, nt)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nt && return nothing
    j = (i - 1) % Sc + 1; b = (i - 1) ÷ Sc + 1
    ty = at_b(cards, 3, j, b); pos = at_b(cards, 4, j, b); cid = at_b(cards, 1, j, b) | (at_b(cards, 2, j, b) << 8)
    (ty > 12 || pos > 29 || cid >= size(tstat, 2)) && (ty = 0)
    on = ty > 0
    on || (cid = 0; pos = 0)
    onf = on ? 1f0 : 0f0
    c1 = cid + 1
    @inbounds for q in 1:AT_STATIC
        X[q, i] = tstat[q, c1] * onf * fact[q]
    end
    eggs = Float32(at_b(cards, 5, j, b)); f = at_b(cards, 8, j, b)
    board = (ty == 1 || ty == 2) ? 1f0 : 0f0
    room = max(mulr(@inbounds(tstat[39, c1]), 6f0) - eggs, 0f0) * board
    @inbounds begin
        X[87, i] = eggs / 6f0 * onf * fact[87]
        X[88, i] = Float32(at_b(cards, 6, j, b)) / 5f0 * onf * fact[88]
        X[89, i] = Float32(at_b(cards, 7, j, b)) / 5f0 * onf * fact[89]
        X[90, i] = room / 6f0 * onf * fact[90]
        X[91, i] = Float32((f >> 6) & 1) * onf * fact[91]
        for q in 0:3
            u = UInt16(at_b(cards, 17 + 2q, j, b)) | (UInt16(at_b(cards, 18 + 2q, j, b)) << 8)
            X[92 + q, i] = clamp(Float32(reinterpret(Float16, u)), -9f0, 9f0) / 3f0 * onf * fact[92 + q]
        end
        for q in 0:5
            X[96 + q, i] = Float32((f >> q) & 1) * onf * fact[96 + q]
            X[102 + q, i] = Float32(at_b(cards, 11 + q, j, b)) / 5f0 * onf * fact[102 + q]
        end
        bf = at_b(cards, 9, j, b); gr = at_b(cards, 10, j, b)
        for q in 0:7
            X[108 + q, i] = Float32((bf >> q) & 1) * onf * fact[108 + q]
        end
        for q in 0:3
            X[116 + q, i] = Float32((gr >> q) & 1) * onf * fact[116 + q]
        end
        F[1, i] = 0.2f0
        F[2, i] = mulr(X[87, i], 0.6f0); F[3, i] = mulr(X[90, i], 0.6f0); F[4, i] = X[88, i]
        F[5, i] = mulr(X[89, i], 0.5f0); F[6, i] = mulr(X[1, i], 0.45f0)
        for q in 0:14
            F[7 + q, i] = X[24 + q, i] / 3f0
        end
        for q in 0:4
            F[22 + q, i] = X[16 + q, i] / 5f0
        end
        hab = (pos - 1) ÷ 5
        inb = on && 1 <= pos <= 15
        MEM[i] = Int32(inb && ty == 1 ? hab + 1 : inb && ty == 2 ? hab + 4 : 0)
        CID[i] = Int32(cid); TY[i] = Int32(ty); POS[i] = Int32(pos)
    end
    return nothing
end

function at_rowidx_kernel!(TOK, GLB, PND, CLS, QPH, KEY, BON, og, act, opttok, pendtok, phase, keyi, acls, hab, gx, bonusid, S, Sc, nd, r0, nr, opt, form)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        r = r0 + i
        k = clamp(Int(og[r]), 1, nd); base = (k - 1) * S
        a = clamp(Int(act[r]), 0, 161)
        ig = Sc + AT_NBON + AT_NGOAL
        ot = Int(opttok[r]); h = Int(hab[a + 1])
        t = ot >= 0 ? min(ot, Sc - 1) : h >= 0 ? ig + 1 + h + (ot == -2 ? 3 : 0) : ig
        TOK[i] = Int32(base + t + 1); GLB[i] = Int32(base + ig + 1)
        pt = Int(pendtok[k])
        PND[i] = Int32(pt >= 0 ? base + min(pt, Sc - 1) + 1 : 0)
        ac = a
        if form && Int(keyi[k]) == 5
            ((A_HAND <= a <= A_HAND + 39 || A_NUMERIC <= a <= A_NUMERIC + 9 || a == A_YES || a == A_NO) && opt[9, r] == Float16(1)) && (ac = A_TRAY_DECK)
            (A_NUMERIC <= a <= A_NUMERIC + 9 && opt[4, r] == Float16(1)) && (ac = A_HAND)
        end
        CLS[i] = Int32(acls[ac + 1] + 1); QPH[i] = Int32(clamp(Int(phase[k]), 0, 22) + 1); KEY[i] = Int32(clamp(Int(keyi[k]), 1, 5))
        bi = a - A_NUMERIC
        BON[i] = Int32((gx[AT_GX_SBQ, k] > Float16(0.5) && 0 <= bi <= 1 && bonusid[bi + 1, k] > 0) ? base + Sc + bi + 1 : 0)
    end
    return nothing
end

function at_gather_kernel!(out, E, idx, dflt, nrow, n)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > n && return nothing
    r = (i - 1) % nrow + 1; c = (i - 1) ÷ nrow + 1
    j = Int(@inbounds idx[c])
    @inbounds out[r, c] = j > 0 ? E[r, j] : dflt[r]
    return nothing
end
function at_cols(E, idx, dflt = nothing)
    out = CuArray{Float32}(undef, size(E, 1), length(idx))
    n = length(out)
    n > 0 && @cuda threads = 256 blocks = cld(n, 256) at_gather_kernel!(out, E, idx, dflt === nothing ? E : dflt, size(E, 1), n)
    return out
end

function at_ln(x, w, b)
    n = Float32(size(x, 1))
    mu = sum(x; dims = 1) ./ n
    xc = x .- mu
    var = sum(xc .* xc; dims = 1) ./ n
    return (xc .* (1f0 ./ sqrt.(var .+ 1f-5))) .* w .+ b
end

function at_encode(A::AttnNetW, T, lo, hi, Sc)
    w = A.w; d = A.d; nh = A.nh; n = hi - lo + 1; S = Sc + AT_NTAIL; nt = Sc * n
    cards = T.cards[:, 1:Sc, lo:hi]
    X = CuArray{Float32}(undef, AT_XW, nt); F = CuArray{Float32}(undef, AT_ROWW, nt)
    CID = CuArray{Int32}(undef, nt); TY = similar(CID); POS = similar(CID); MEM = similar(CID)
    @cuda threads = 256 blocks = cld(nt, 256) at_decode_kernel!(X, F, CID, TY, POS, MEM, cards, w["tstatic"], w["fact"], Sc, nt)
    hcard = (w["stem_card.W"] * X .+ w["stem_card.b"]) .+ at_cols(w["card_emb"], CID .+ Int32(1))
    L3 = A.layout == 3
    if L3
        on = reshape(Float32.(TY .> Int32(0)), 1, nt)
        b7 = reshape(Float32.((view(cards, 8, :, :) .>> 7) .& 0x01), 1, nt) .* on
        kn = reshape(Float32.((view(cards, 10, :, :) .>> 4) .& 0x01), 1, nt) .* on
        hcard = ((hcard .+ w["play_flag"] .* b7) .+ w["known_flag"] .* kn) .+ at_cols(w["pow_emb"], CID .+ Int32(1)) .* on
    end
    if A.light
        plb = pl_bufs(T)[1]
        plb === nothing && error("$(A.prefix): a power-light net needs token buffers with light records (src/attn_play.jl dev_policy, pl_attach)")
        hcard = hcard .+ w["light_proj.W"] * pl_decode(reshape(plb[:, 1:Sc, lo:hi], PL_REC, nt))
    end
    cog = nothing
    if A.copt
        cof, cog = copt_marks(A, cards, hcard, Sc, n)
        hcard = hcard .+ cof
    end
    A.fan && (hcard = hcard .+ fan_marks(A, T, Sc, lo, hi))
    A.gift && (hcard = hcard .+ gift_cards(A, T, Sc, lo, hi))
    A.val && (hcard = hcard .+ val_cards(A, T, Sc, lo, hi))
    Mm = Float32.(reshape(MEM, Sc, 1, n) .== w["mem6"])
    Rs = CUBLAS.gemm_strided_batched('N', 'N', 1f0, reshape(F, AT_ROWW, Sc, n), Mm)
    hrow = w["stem_row.W"] * reshape(Rs, AT_ROWW, 6n) .+ w["stem_row.b"]
    phase = Int32.(T.phase[lo:hi]); sb = reshape(phase .== Int32(AT_PH_SETUP), 1, n)
    bid = Int32.(T.bonusid[:, lo:hi]); gid = Int32.(T.goalid[:, lo:hi])
    hb = (w["stem_bonus.W"] * reshape(Float32.(T.bonus[:, lo:hi]), AT_BONUS, AT_NBON * n) .+ w["stem_bonus.b"]) .+ at_cols(w["bonus_emb"], vec(bid) .+ Int32(1))
    hg = (w["stem_goal.W"] * reshape(Float32.(T.goal[:, lo:hi]), AT_GOAL, AT_NGOAL * n) .+ w["stem_goal.b"]) .+ at_cols(w["goal_emb"], vec(gid) .+ Int32(1))
    xg = Float32.(T.glob[:, lo:hi])
    gg = ifelse.(sb, w["stem_setup.W"] * xg .+ w["stem_setup.b"], w["stem_global.W"] * xg .+ w["stem_global.b"]) .+ at_cols(w["phase_emb"], phase .+ Int32(1))
    if L3
        gx = Float32.(T.gx[:, lo:hi])
        hb = hb .+ w["stem_btier.W"] * reshape(gx[AT_GX_BON + 1:AT_GX_GOAL, :], 3, AT_NBON * n)
        A.fan && (hb = hb .+ fan_bonus(A, T, lo, hi))
        A.val && (hb = hb .+ val_bonusin(A, T, lo, hi))
        hg = hg .+ w["stem_gopp.W"] * reshape(gx[AT_GX_GOAL + 1:AT_GX, :], 1, AT_NGOAL * n)
        np = AT_NPX * n
        pc = T.cards[:, AT_PSLOT:AT_NSLOT, lo:hi]
        Xp = CuArray{Float32}(undef, AT_XW, np); Fp = CuArray{Float32}(undef, AT_ROWW, np)
        CIDp = CuArray{Int32}(undef, np); TYp = similar(CIDp); POSp = similar(CIDp); MEMp = similar(CIDp)
        @cuda threads = 256 blocks = cld(np, 256) at_decode_kernel!(Xp, Fp, CIDp, TYp, POSp, MEMp, pc, w["tstatic"], w["fact"], AT_NPX, np)
        hp = reshape((((w["stem_card.W"] * Xp .+ w["stem_card.b"]) .+ at_cols(w["card_emb"], CIDp .+ Int32(1))) .+ at_cols(w["pow_emb"], CIDp .+ Int32(1))) .* reshape(Float32.(TYp .> Int32(0)), 1, np), d, AT_NPX, n)
        hk = reshape(sum(hp[:, 2:AT_NPX, :]; dims = 2), d, n)
        gg = ((gg .+ w["stem_gx.W"] * gx[1:AT_GX_G, :]) .+ w["play_proj.W"] * hp[:, 1, :]) .+ w["known_proj.W"] * hk
    end
    if A.plan
        pcb = pln_bufs(T)[2]
        pcb === nothing && error("$(A.prefix): a plan-code net needs token buffers with the plan code (src/attn_play.jl dev_policy, pln_attach)")
        gg = gg .+ w["stem_plan.W"] * Float32.(pcb[:, lo:hi])
    end
    if A.key > 0
        kb = kid_buf(T)
        kb === nothing && error("$(A.prefix): a key net needs token buffers with the key id (src/attn_play.jl dev_policy, kid_attach)")
        kv = Int32.(kb[lo:hi]); kr = kv .& Int32(KID_SHIFT - 1)
        kr = ifelse.(kr .< Int32(A.key), kr, Int32(0))
        gg = (gg .+ at_cols(w["key_emb"], kr .+ Int32(1))) .+ at_cols(w["kpfx_emb"], (kv .>> Int32(12)) .+ Int32(1))
    end
    A.bopt && (gg = gg .+ bopt_global(A, T, lo, hi))
    A.copt && (gg = (gg .+ copt_global(A, T, lo, hi)) .+ cog)
    A.fan && (gg = gg .+ fan_global(A, T, lo, hi))
    A.gift && (gg = gg .+ gift_global(A, T, lo, hi))
    A.val && (gg = gg .+ val_global(A, T, lo, hi))
    H = CuArray{Float32}(undef, d, S, n)
    view(H, :, 1:Sc, :) .= reshape(hcard, d, Sc, n)
    view(H, :, Sc + 1:Sc + 8, :) .= reshape(hb, d, AT_NBON, n)
    view(H, :, Sc + 9:Sc + 12, :) .= reshape(hg, d, AT_NGOAL, n)
    view(H, :, Sc + 13, :) .= gg
    view(H, :, Sc + 14:S, :) .= reshape(hrow, d, 6, n)
    TYS = CuArray{Int32}(undef, S, n); POSS = similar(TYS)
    view(TYS, 1:Sc, :) .= reshape(TY, Sc, n); view(POSS, 1:Sc, :) .= reshape(POS, Sc, n)
    view(TYS, Sc + 1:Sc + 8, :) .= ifelse.(bid .> 0, ifelse.(sb, Int32(9), Int32(5)), Int32(0))
    view(POSS, Sc + 1:Sc + 8, :) .= ifelse.(bid .> 0, w["pos_bonus"], Int32(0))
    view(TYS, Sc + 9:Sc + 12, :) .= ifelse.(gid .> 0, Int32(6), Int32(0)); view(POSS, Sc + 9:Sc + 13, :) .= Int32(0)
    view(TYS, Sc + 13:Sc + 13, :) .= ifelse.(sb, Int32(10), Int32(7))
    view(TYS, Sc + 14:S, :) .= w["tys_row"]; view(POSS, Sc + 14:S, :) .= w["pos_row"]
    mask = TYS .> Int32(0)
    x = reshape(H, d, S * n)
    x = ((x .+ at_cols(w["type_emb"], vec(TYS) .+ Int32(1))) .+ at_cols(w["pos_emb"], vec(POSS) .+ Int32(1))) .* reshape(Float32.(mask), 1, S * n)
    kbias = reshape(ifelse.(mask, 0f0, -Inf32), S, 1, 1, n)
    hd = d ÷ nh; scale = 1f0 / sqrt(Float32(hd))
    heads(z) = reshape(permutedims(reshape(z, hd, nh, S, n), (1, 3, 2, 4)), hd, S, nh * n)
    for l in 0:A.nl - 1
        p = "enc.layers.$(l)."
        y = at_ln(x, w[p * "norm1.w"], w[p * "norm1.b"])
        qkv = w[p * "Win"] * y .+ w[p * "bin"]
        q = heads(qkv[1:d, :]); k = heads(qkv[d + 1:2d, :]); v = heads(qkv[2d + 1:3d, :])
        s4 = reshape(CUBLAS.gemm_strided_batched('T', 'N', scale, k, q), S, S, nh, n) .+ kbias
        s4 = exp.(s4 .- maximum(s4; dims = 1))
        s4 = s4 ./ sum(s4; dims = 1)
        o = CUBLAS.gemm_strided_batched('N', 'N', 1f0, v, reshape(s4, S, S, nh * n))
        o = reshape(permutedims(reshape(o, hd, S, nh, n), (1, 3, 2, 4)), d, S * n)
        x = x .+ (w[p * "self_attn.out_proj.W"] * o .+ w[p * "self_attn.out_proj.b"])
        y = at_ln(x, w[p * "norm2.w"], w[p * "norm2.b"])
        x = x .+ (w[p * "linear2.W"] * at_gelu.(w[p * "linear1.W"] * y .+ w[p * "linear1.b"]) .+ w[p * "linear2.b"])
    end
    return reshape(at_ln(x, w["norm.w"], w["norm.b"]), d, S, n)
end

function at_score!(A::AttnNetW, T, Hf, S, Sc, nd, r0, r1)
    w = A.w; d = A.d; nr = r1 - r0
    TOK = CuArray{Int32}(undef, nr); GLB = similar(TOK); PND = similar(TOK); CLS = similar(TOK); QPH = similar(TOK); KEY = similar(TOK)
    BON = similar(TOK)
    @cuda threads = 256 blocks = cld(nr, 256) at_rowidx_kernel!(TOK, GLB, PND, CLS, QPH, KEY, BON, T.og, T.act, T.opttok, T.pendtok, T.phase,
                                                                T.keyi, w["act_class"], w["hab_of_act"], T.gx, T.bonusid, S, Sc, nd, r0, nr, T.opt, A.form)
    e = at_cols(w["act_emb"], CLS) .+ at_cols(w["qphase_emb"], QPH)
    xo = Float32.(T.opt[:, r0 + 1:r1])
    kr = reshape(KEY, 1, nr)
    o = CUDA.zeros(Float32, d, nr)
    for k in 1:5
        o .= ifelse.(kr .== Int32(k), w["optW"][k] * xo .+ w["optb"][k], o)
    end
    ht = at_cols(Hf, TOK)
    A.layout == 3 && (ht = ht .+ w["bon_link.W"] * at_cols(Hf, BON, w["zero_d"]))
    if A.bopt
        bl, bn = bopt_rows(A, T, nd, r0, nr)
        ht = ht .+ bl; o = o .+ bn
    end
    if A.copt
        cl, cn = copt_rows(A, T, nd, r0, nr)
        ht = ht .+ cl; o = o .+ cn
    end
    if A.fan
        fl, fo = fan_rows(A, T, nd, r0, nr)
        ht = ht .+ fl; o = o .+ fo
    end
    A.val && (o = o .+ val_rows(A, T, nd, r0, nr))
    if A.rare
        rl, rn = rare_rows(A, T, nd, r0, nr)
        ht = ht .+ rl; o = o .+ rn
    end
    A.payoff && (o = o .+ payoff_rows(A, T, r0, nr))
    q = vcat(ht, at_cols(Hf, GLB), at_cols(Hf, PND, w["no_pend"]), e, o)
    y = at_ln(q, w["score.0.w"], w["score.0.b"])
    y = at_gelu.(w["score.1.W"] * y .+ w["score.1.b"])
    y = at_gelu.(w["score.4.W"] * y .+ w["score.4.b"])
    y = w["score.6.W"] * y .+ w["score.6.b"]
    view(T.logit, r0 + 1:r1) .= vec(y)
    return nothing
end

function at_forward!(A::AttnNetW, T, nd::Integer, R::Integer)
    (nd == 0 || R == 0) && return nothing
    A.val && val_ready!(A, T)
    Sc = max(1, Int(maximum(view(T.ncard, 1:nd))))
    S = Sc + AT_NTAIL
    H = CuArray{Float32}(undef, A.d, S, nd)
    for lo in 1:AT_DCHUNK:nd
        hi = min(nd, lo + AT_DCHUNK - 1)
        view(H, :, :, lo:hi) .= at_encode(A, T, lo, hi, Sc)
    end
    Hf = reshape(H, A.d, S * nd)
    for r0 in 0:AT_RCHUNK:R - 1
        at_score!(A, T, Hf, S, Sc, nd, r0, min(R, r0 + AT_RCHUNK))
    end
    return nothing
end
