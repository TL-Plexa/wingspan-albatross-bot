using Base.Cartesian: @nexprs, @ntuple

const BR = 16
const NHB = 256
const NT = 256
const BR2 = 16
const UPT = 4
const HP = 20
const BP_OPT2_MAXREGS = 128
const V4 = NTuple{4, VecElement{Float32}}
const BCTX = FP_CTX2 + FP_BOARD + FP_GRP + FP_G8
const BNO = FP_OPT2_G
BCTX - NT <= NT || error("policy_batched.jl: the context kernels cover at most 2 NT context columns")
BNO <= NT || error("policy_batched.jl: the option kernels flag one option column per thread")
const B_W1C = 1; const B_W1O = 2; const B_B1 = 3; const B_W2 = 4; const B_B2 = 5; const B_N1 = 6; const B_NO = 7
const B_JEND = 8
const B_OX = 9
const B_CAP = 10
const B_ROW = 11
const B_TAB = 12
const B_NC = 13
const B_NH = 14
const B_W2M = 15; const B_B2M = 16; const B_NH2 = 17
const NBO = 17
const SUB_FLAGS = (2, 4, 5, 9, 13)

struct PB{VF, MF, VI, MI}
    wt::VF
    bo::MI
    cnt::VI
    dg::MI
    ctx::MF
    hc::MF
    ox::VF
    og::VI
    oi::VI
    osc::VF
    gp::MI
    om::VI
    nl::Int
    nhmax::Int
end
Adapt.@adapt_structure PB

const SPARSE_OPT = get(ENV, "WZ_SPARSE_OPT", "0") == "1"
SPARSE_OPT && println(stderr, "option rows: sparse with a column mask (WZ_SPARSE_OPT)")
const OMW = cld(BNO, 32)
(OMW * BR <= NHB && OMW * BR2 <= NT) || error("policy_batched.jl: the sparse row head loads a tile's mask words in one pass")

const OPT_CAP_MULT = 8
const OPT_CAP_MULT5 = 12
bp_caps(G) = (4G, max(OPT_CAP_MULT * G, 256), 3G, 4G, max(OPT_CAP_MULT5 * G, 256))
const BP_RETRY = typemin(Int)

function bp_build(W::PW, P::PT, G::Integer)
    w = W.w; ncards = size(P.pf, 1)
    wt = Float32[]; bo = zeros(Int32, 5, NBO)
    W1o(s, i, j) = w[W.off[s, O_W1O] + (i - 1) * W.off[s, O_NO] + j]
    nl = 0; nhmax = 0
    for s in 1:5
        nh = W.off[s, O_NH]; nh == 0 && continue
        nh2 = W.off[s, O_NH2]; ls = nh2 > 0 ? 2 : 1
        (nl == 0 || nl == ls) || error("batched policy: slots with one and with two hidden layers in one net")
        nl = ls; nhmax = max(nhmax, nh)
        if ls == 1
            nh == NHB || error("batched policy: slot $(s) has $(nh) hidden units, the one-layer kernels assume $(NHB)")
        else
            (nh == NT * UPT && nh2 == NT * UPT) ||
                error("batched policy: slot $(s) layers $(nh), $(nh2); bp_ctx2_kernel! and bp_opt2_kernel! need $(NT * UPT) and $(NT * UPT)")
        end
        n1 = W.off[s, O_N1]; no = W.off[s, O_NO]
        (n1 <= BCTX && no <= BNO) || error("batched policy: slot $(s) dims $(n1), $(no)")
        b2 = w[W.off[s, O_B2] + 1]
        b2 === -0f0 && error("batched policy: b2 is -0 (the zero-term argument needs b2 != -0)")
        bo[s, B_N1] = n1; bo[s, B_NO] = no; bo[s, B_NH] = nh; bo[s, B_NH2] = nh2
        bo[s, B_W1C] = length(wt); for j in 1:n1, i in 1:nh; push!(wt, w[W.off[s, O_W1C] + (i - 1) * n1 + j]); end
        bo[s, B_W1O] = length(wt); for j in 1:no, i in 1:nh; push!(wt, W1o(s, i, j)); end
        bo[s, B_B1] = length(wt); append!(wt, w[W.off[s, O_B1] .+ (1:nh)])
        if ls == 2
            bo[s, B_W2M] = length(wt); for j in 1:nh, i in 1:nh2; push!(wt, w[W.off[s, O_W2M] + (i - 1) * nh + j]); end
            bo[s, B_B2M] = length(wt); append!(wt, w[W.off[s, O_B2M] .+ (1:nh2)])
        end
        bo[s, B_W2] = length(wt); append!(wt, w[W.off[s, O_W2] .+ (1:(ls == 2 ? nh2 : nh))])
        bo[s, B_B2] = length(wt); push!(wt, b2)
        bo[s, B_NC] = ncards
        if s == 2 || s == 4
            bo[s, B_JEND] = 86; bo[s, B_TAB] = length(wt)
            for c in 1:ncards, i in 1:nh
                acc = 0f0
                for j in 1:86
                    acc += mulr(W1o(s, i, j), P.pf[c, j])
                end
                push!(wt, acc)
            end
        elseif s == 5
            bo[s, B_JEND] = 102; bo[s, B_TAB] = length(wt)
            for t in SUB_FLAGS, c in 1:ncards, i in 1:nh
                acc = 0f0
                for j in 1:102
                    x = j == t ? 1f0 : j >= 17 ? P.pf[c, j - 16] : 0f0
                    acc += mulr(W1o(s, i, j), x)
                end
                push!(wt, acc)
            end
        end
    end
    all(isfinite, wt) || error("batched policy: non-finite weight")
    caps = bp_caps(G)
    nox = 0; nrow = 0
    for s in 1:5
        bo[s, B_CAP] = caps[s]; bo[s, B_OX] = nox; bo[s, B_ROW] = nrow
        nox += caps[s] * max(bo[s, B_NO], 1); nrow += caps[s]
    end
    return PB(wt, bo, zeros(Int32, 10), zeros(Int32, G, 5), zeros(Float32, BCTX, G), zeros(Float32, nhmax, G),
              zeros(Float32, nox), zeros(Int32, nrow), zeros(Int32, nrow), zeros(Float32, nrow),
              zeros(Int32, G, 3), zeros(Int32, SPARSE_OPT ? nrow * OMW : 1), nl, nhmax)
end
bp_to_device(B::PB) = PB((x isa Array ? CuArray(x) : x for x in (getfield(B, f) for f in fieldnames(PB)))...)

@inline bo(B, s, k) = Int(@inbounds B.bo[s, k])

function bp_count(S, g, p, m, s)
    n = 0
    if s == 1
        for a in 1:4; lg(m, a) && (n += 1); end
    elseif s == 2
        for k in 1:gi(S, g, iHLEN(p))
            a = A_BIRD_SEL + k - 1
            (a <= NUM_ACTIONS && lg(m, a)) && (n += 1)
        end
    elseif s == 3
        for h in 1:3; lg(m, A_HAB_SEL + h - 1) && (n += 1); end
    elseif s == 4
        for i in 1:3
            (lg(m, A_TRAY_DECK + i - 1) && gi(S, g, iTRAY(i)) != 0) && (n += 1)
        end
        lg(m, A_TRAY_DECK + 3) && (n += 1)
    else
        n = count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3])
    end
    return n
end

function opt2_card(S, C, g, p, o, a)
    if A_HAB_SEL <= a <= A_HAB_SEL + 2
        return 0, 0
    elseif A_BIRD_SEL <= a <= A_BIRD_SEL + 39
        return 3, hand_card(S, g, p, a - A_BIRD_SEL + 1)
    elseif A_SLOT_SEL <= a <= A_SLOT_SEL + 4
        return 0, 0
    elseif A_HAND <= a <= A_HAND + 39
        return 4, hand_card(S, g, fp_hand_owner(S, g, p), a - A_HAND + 1)
    elseif A_BOARD <= a <= A_BOARD + 14
        q, k = fp_board_bird(S, g, p, o, a - A_BOARD + 1)
        return 5, gi(S, g, iBCARD(q, k))
    elseif A_FOOD <= a <= A_NUMERIC + 9
        return 0, 0
    elseif A_TRAY_DECK <= a <= A_TRAY_DECK + 2
        return 6, fp_tray_card(S, C, g, a - A_TRAY_DECK + 1)
    elseif A_NO + 1 <= a <= A_NO + 15
        return 7, gi(S, g, iBCARD(o, a - A_NO))
    end
    return 0, 0
end

@inline function bp_put_option!(W, B, g, s, r, r0, a, tid, card)
    no = bo(B, s, B_NO); gr = bo(B, s, B_ROW) + r
    j0 = tid == 0 ? 1 : bo(B, s, B_JEND) + 1
    base = bo(B, s, B_OX) + (r - 1) * no
    if SPARSE_OPT
        for w in 1:OMW
            mw = UInt32(0)
            for j in max(j0, 32 * (w - 1) + 1):min(no, 32 * w)
                v = xg(W, g, X_OPT + j)
                if v != 0f0
                    @inbounds B.ox[base + j] = v
                    mw |= UInt32(1) << ((j - 1) & 31)
                end
            end
            @inbounds B.om[(gr - 1) * OMW + w] = mw % Int32
        end
    else
        for j in j0:no
            @inbounds B.ox[base + j] = xg(W, g, X_OPT + j)
        end
    end
    @inbounds B.og[gr] = g; @inbounds B.oi[gr] = tid == 0 ? Int32(0) : Int32(tid << 16 | card)
    xs!(W, g, X_SC + 2 * (r - r0) - 1, Float32(a))
    return nothing
end

function bp_submit!(S, C, P, W, B, g, m)
    s = bp_slot(S, W, g)
    s == 0 && (xs!(W, g, X_SN, 0f0); return tuned_action(S, C, P, g, m))
    return bp_submit_net!(S, C, P, W, B, g, m, s)
end

@inline function bp_slot(S, W, g)
    ph = gi(S, g, F_PHASE)
    s = ph == PH_NORMAL ? 1 : ph == PH_BIRD_SEL ? 2 : ph == PH_HAB_SEL ? 3 : ph == PH_DRAW_CHOICE ? 4 : 0
    if s == 0 || woff(W, s, O_NH) == 0
        woff(W, 5, O_NH) == 0 && return 0
        (!fp_allphase(W) && (ph == PH_FOOD_SEL || ph == PH_SETUP)) && return 0
        s = 5
    end
    return s
end

struct OXS{V}
    ox::V
    off::Int
    j0::Int
    no::Int
end
@inline function xs!(W::OXS, g, k, v)
    j = k - X_OPT
    (W.j0 <= j <= W.no) && (@inbounds W.ox[W.off + j] = v)
    return nothing
end
@inline fp_static_skip(W::OXS, base) = W.j0 > base - X_OPT + NPF
struct OXM{V, M}
    ox::V
    om::M
    off::Int
    moff::Int
    j0::Int
    no::Int
end
@inline function xs!(W::OXM, g, k, v)
    j = k - X_OPT
    if W.j0 <= j <= W.no
        i = W.moff + ((j - 1) >> 5) + 1; b = UInt32(1) << ((j - 1) & 31)
        m = @inbounds(W.om[i]) % UInt32
        if v != 0f0
            @inbounds W.ox[W.off + j] = v
            @inbounds W.om[i] = (m | b) % Int32
        else
            @inbounds W.om[i] = (m & ~b) % Int32
        end
    end
    return nothing
end
@inline fp_static_skip(W::OXM, base) = W.j0 > base - X_OPT + NPF
@inline function opt_clear!(W::OXM, g, n)
    if n >= W.no
        for w in 1:OMW
            @inbounds W.om[W.moff + w] = Int32(0)
        end
    else
        for j in 1:n
            xs!(W, g, X_OPT + j, 0f0)
        end
    end
    return nothing
end
struct CXS{M}
    ctx::M
end
@inline xs!(W::CXS, g, k, v) = (@inbounds W.ctx[k - X_CTX, g] = v; nothing)
@inline xg(W::CXS, g, k) = @inbounds W.ctx[k - X_CTX, g]

@inline function opt2_tab(a)
    A_HAB_SEL <= a <= A_HAB_SEL + 2 && return false
    A_BIRD_SEL <= a <= A_BIRD_SEL + 39 && return true
    A_SLOT_SEL <= a <= A_SLOT_SEL + 4 && return false
    A_HAND <= a <= A_HAND + 39 && return true
    A_BOARD <= a <= A_BOARD + 14 && return true
    A_FOOD <= a <= A_NUMERIC + 9 && return false
    A_TRAY_DECK <= a <= A_TRAY_DECK + 2 && return true
    A_NO + 1 <= a <= A_NO + 15 && return true
    return false
end

function bp_submit_net!(S, C, P, W, B, g, m, s)
    xs!(W, g, X_SN, 0f0)
    ph = gi(S, g, F_PHASE)
    p = acting_player(S, g); o = opp(p)
    n = bp_count(S, g, p, m, s)
    n == 0 && return tuned_action(S, C, P, g, m)
    r0 = Int(CUDA.atomic_add!(pointer(B.cnt, 5 + s), Int32(n)))
    r0 + n > bo(B, s, B_CAP) && return BP_RETRY
    k = Int(CUDA.atomic_add!(pointer(B.cnt, s), Int32(1))) + 1
    @inbounds B.dg[k, s] = g
    gctx = fp_gctx(W, s); gopt = fp_gopt(W, s)
    if s == 5
        fp_sub_context!(S, C, P, CXS(B.ctx), g, p, o, ph, woff(W, 5, O_N1) > FP_CTX2)
        if gctx || gopt
            fp_grp_prep!(S, C, P, W, g, p, o, gopt && fp_grp_needs_food(S, g, m))
            gctx && fp_grp_ctx!(S, C, P, CXS(B.ctx), W, g, p, o, FP_CTX2 + FP_BOARD, fp_steps(W, 5))
        end
    else
        fp_context!(S, C, P, W, g, p, o, woff(W, s, O_N1) > 38)
        woff(W, s, O_N1) > FP_CTX1 && fp_board_traits!(S, P, W, g, p, FP_CTX1)
        if gctx || gopt
            fp_grp_prep!(S, C, P, W, g, p, o, false)
            gctx && fp_grp_ctx!(S, C, P, W, W, g, p, o, FP_CTX1 + FP_BOARD, fp_steps(W, s))
        end
        for j in 1:bo(B, s, B_N1)
            @inbounds B.ctx[j, g] = xg(W, g, X_CTX + j)
        end
    end
    r = r0
    if s == 1
        wide = fp_wide(W, s)
        wide && fp_optin!(S, C, P, W, g, p, o)
        mx, cnt, tray_mx, au, left, trig = fp_main_pre(S, C, g, p)
        for a in 1:4
            lg(m, a) || continue
            fp_opt_main!(W, g, a, mx, cnt, tray_mx, au, left, trig)
            wide && fp_opt_main_in!(W, W, g, a)
            gopt && fp_grp_main!(W, W, g, a)
            r += 1; bp_put_option!(W, B, g, s, r, r0, a, 0, 0)
        end
    elseif s == 2
        hsel = gi(S, g, F_PPB_HAB)
        for kk in 1:gi(S, g, iHLEN(p))
            a = A_BIRD_SEL + kk - 1
            (a <= NUM_ACTIONS && lg(m, a)) || continue
            c = hand_card(S, g, p, kk)
            fp_card_option!(S, C, P, W, g, p, c, X_OPT)
            gopt && fp_grp_bird!(S, C, W, W, g, p, c, hsel)
            r += 1; bp_put_option!(W, B, g, s, r, r0, a, 1, c)
        end
    elseif s == 3
        wide = fp_wide(W, s)
        wide && fp_optin!(S, C, P, W, g, p, o)
        for h in 1:3
            a = A_HAB_SEL + h - 1
            lg(m, a) || continue
            fp_opt_hab!(S, C, W, g, p, o, h)
            wide && fp_opt_hab_in!(W, W, g, h)
            gopt && fp_grp_hab!(W, W, g, h)
            r += 1; bp_put_option!(W, B, g, s, r, r0, a, 0, 0)
        end
    elseif s == 4
        for i in 1:3
            a = A_TRAY_DECK + i - 1
            c = gi(S, g, iTRAY(i))
            (lg(m, a) && c != 0) || continue
            fp_card_option!(S, C, P, W, g, p, c, X_OPT); r += 1; bp_put_option!(W, B, g, s, r, r0, a, 2, c)
        end
        a = A_TRAY_DECK + 3
        if lg(m, a)
            fp_card_option!(S, C, P, W, g, p, 0, X_OPT); r += 1; bp_put_option!(W, B, g, s, r, r0, a, 0, 0)
        end
    else
        allp = fp_allphase(W)
        no = bo(B, s, B_NO); jend = bo(B, s, B_JEND); ob = bo(B, s, B_OX); rb = bo(B, s, B_ROW)
        for a in 1:NUM_ACTIONS
            lg(m, a) || continue
            O = SPARSE_OPT ? OXM(B.ox, B.om, ob + r * no, (rb + r) * OMW, opt2_tab(a) ? jend + 1 : 1, no) :
                             OXS(B.ox, ob + r * no, opt2_tab(a) ? jend + 1 : 1, no)
            if (!allp && A_FEEDER <= a <= A_FEEDER + 4) || !fp_option2!(S, C, P, O, g, p, o, a)
                for rr in r + 1:r0 + n
                    @inbounds B.og[rb + rr] = g; @inbounds B.oi[rb + rr] = Int32(0)
                    if SPARSE_OPT
                        for w in 1:OMW
                            @inbounds B.om[(rb + rr - 1) * OMW + w] = Int32(0)
                        end
                    end
                end
                xs!(W, g, X_SN, 0f0)
                return -tuned_action(S, C, P, g, m)
            end
            gopt && fp_grp_opt2!(S, C, P, O, W, g, p, o, a)
            tid, c = opt2_card(S, C, g, p, o, a)
            r += 1
            @inbounds B.og[rb + r] = g; @inbounds B.oi[rb + r] = tid == 0 ? Int32(0) : Int32(tid << 16 | c)
            xs!(W, g, X_SC + 2 * (r - r0) - 1, Float32(a))
        end
    end
    @inbounds B.gp[g, 1] = s; @inbounds B.gp[g, 2] = bo(B, s, B_ROW) + r0 + 1; @inbounds B.gp[g, 3] = n
    return 0
end

@inline bp_pending(B, g) = @inbounds B.gp[g, 1] != 0

function bp_finish(S, C, P, W, B, g)
    @inbounds B.gp[g, 1] = 0
    r1 = Int(@inbounds B.gp[g, 2]); n = Int(@inbounds B.gp[g, 3])
    best_a, best_s = 0, -Inf32
    for k in 1:n
        a = unsafe_trunc(Int, xg(W, g, X_SC + 2k - 1)); sc = @inbounds B.osc[r1 + k - 1]
        record_score!(W, g, a, sc)
        sc > best_s && (best_s = sc; best_a = a)
    end
    best_a > 0 && return best_a
    xs!(W, g, X_SN, 0f0)
    return tuned_action(S, C, P, g, legal_mask(S, C, g))
end

function bp_play_kernel!(S, C, P, W, B, steps, done, nmax, max_steps)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(steps) && return nothing
    @inbounds done[g] != 0 && return nothing
    n = Int(@inbounds steps[g])
    if bp_pending(B, g)
        step!(S, C, g, bp_finish(S, C, P, W, B, g)); n += 1
    end
    s = 0; m = (UInt64(0), UInt64(0), UInt64(0))
    for _ in 1:nmax
        if n >= max_steps || gi(S, g, F_OVER) != 0
            @inbounds done[g] = Int32(1); break
        end
        m = legal_mask(S, C, g)
        if (m[1] | m[2] | m[3]) == 0
            @inbounds done[g] = Int32(1); break
        end
        s = bp_slot(S, W, g)
        s != 0 && break
        xs!(W, g, X_SN, 0f0)
        step!(S, C, g, tuned_action(S, C, P, g, m)); n += 1
    end
    if s != 0
        a = bp_submit_net!(S, C, P, W, B, g, m, s)
        (a == 0 || a == BP_RETRY) || (step!(S, C, g, abs(a)); n += 1)
    end
    @inbounds steps[g] = n
    return nothing
end

@inline tile_mac(acc::NTuple{N, Float32}, w, xs, j) where {N} = ntuple(r -> acc[r] + mulr(w, @inbounds xs[j, r]), Val(N))
@inline function tab_start(B, rb, r, nr, tb, nc, s, t)
    r <= nr || return 0f0
    oi = Int(@inbounds B.oi[rb + r])
    oi == 0 && return 0f0
    lt = s == 5 ? (oi >> 16) - 3 : 0
    return @inbounds B.wt[tb + (lt * nc + (oi & 0xffff) - 1) * NHB + t]
end

function bp_ctx_kernel!(B)
    s = Int(blockIdx().y); r0 = (Int(blockIdx().x) - 1) * BR
    nd = Int(@inbounds B.cnt[s])
    r0 >= nd && return nothing
    nh = bo(B, s, B_NH); u0 = (Int(blockIdx().z) - 1) * NT
    u0 >= nh && return nothing
    nr = min(BR, nd - r0)
    n1 = bo(B, s, B_N1); t = Int(threadIdx().x); u = u0 + t
    xs = CuStaticSharedArray(Float32, (BCTX, BR))
    nz = CuStaticSharedArray(Bool, BCTX)
    k = t - 1
    while k < n1 * BR
        r = k ÷ n1 + 1; j = k % n1 + 1
        @inbounds xs[j, r] = r <= nr ? B.ctx[j, B.dg[r0 + r, s]] : 0f0
        k += NT
    end
    sync_threads()
    if t <= n1
        f = false
        for r in 1:nr
            f |= @inbounds xs[t, r] != 0f0
        end
        @inbounds nz[t] = f
    end
    t <= n1 - NT && (@inbounds nz[NT + t] = true)
    sync_threads()
    acc = ntuple(_ -> 0f0, Val(BR))
    o1 = bo(B, s, B_W1C)
    for j in 1:n1
        @inbounds nz[j] || continue
        acc = tile_mac(acc, @inbounds(B.wt[o1 + (j - 1) * nh + u]), xs, j)
    end
    b1 = @inbounds B.wt[bo(B, s, B_B1) + u]
    for r in 1:BR
        r <= nr && (@inbounds B.hc[u, B.dg[r0 + r, s]] = acc[r] + b1)
    end
    return nothing
end

function bp_ctx2_kernel!(B)
    s = Int(blockIdx().y); r0 = (Int(blockIdx().x) - 1) * BR
    nd = Int(@inbounds B.cnt[s])
    r0 >= nd && return nothing
    nh = bo(B, s, B_NH); nr = min(BR, nd - r0)
    n1 = bo(B, s, B_N1); t = Int(threadIdx().x)
    xs = CuStaticSharedArray(Float32, (HP, BCTX))
    kl = CuStaticSharedArray(Int16, BCTX)
    wc = CuStaticSharedArray(Int32, NT ÷ 32)
    p4 = reinterpret(Core.LLVMPtr{V4, CUDA.AS.Shared}, pointer(xs))
    k = t - 1
    while k < n1 * BR
        r = k ÷ n1 + 1; j = k % n1 + 1
        @inbounds xs[r, j] = r <= nr ? B.ctx[j, B.dg[r0 + r, s]] : 0f0
        k += NT
    end
    sync_threads()
    f = false
    if t <= n1
        for r in 1:nr
            f |= @inbounds xs[r, t] != 0f0
        end
    end
    m = compact_list!(kl, wc, f, t)
    if n1 > NT
        t <= n1 - NT && (@inbounds kl[m + t] = Int16(NT + t))
        m += n1 - NT
        sync_threads()
    end
    o1 = bo(B, s, B_W1C)
    @nexprs 16 r -> (a1_r = 0f0; a2_r = 0f0; a3_r = 0f0; a4_r = 0f0)
    if m > 0
        jj = Int(@inbounds kl[1]); wb = o1 + (jj - 1) * nh + t
        n1_ = @inbounds B.wt[wb]; n2_ = @inbounds B.wt[wb + NT]; n3_ = @inbounds B.wt[wb + 2NT]; n4_ = @inbounds B.wt[wb + 3NT]
        for i in 1:m
            w1 = n1_; w2 = n2_; w3 = n3_; w4 = n4_; q = (jj - 1) * (HP ÷ 4)
            if i < m
                jj = Int(@inbounds kl[i + 1]); wb = o1 + (jj - 1) * nh + t
                n1_ = @inbounds B.wt[wb]; n2_ = @inbounds B.wt[wb + NT]; n3_ = @inbounds B.wt[wb + 2NT]; n4_ = @inbounds B.wt[wb + 3NT]
            end
            @nexprs 4 v -> (y_v = unsafe_load(p4, q + v, Val(16)))
            @nexprs 4 v -> (x_{4v-3} = y_v[1].value; x_{4v-2} = y_v[2].value; x_{4v-1} = y_v[3].value; x_{4v} = y_v[4].value)
            @nexprs 4 v -> begin
                if !zero4(x_{4v-3}, x_{4v-2}, x_{4v-1}, x_{4v})
                    @nexprs 4 e -> (a1_{4v-4+e} += mulr(w1, x_{4v-4+e}); a2_{4v-4+e} += mulr(w2, x_{4v-4+e});
                                    a3_{4v-4+e} += mulr(w3, x_{4v-4+e}); a4_{4v-4+e} += mulr(w4, x_{4v-4+e}))
                end
            end
        end
    end
    ob1 = bo(B, s, B_B1)
    b1 = @inbounds B.wt[ob1 + t]; b2 = @inbounds B.wt[ob1 + t + NT]; b3 = @inbounds B.wt[ob1 + t + 2NT]; b4 = @inbounds B.wt[ob1 + t + 3NT]
    @nexprs 16 r -> begin
        if r <= nr
            g = Int(@inbounds B.dg[r0 + r, s])
            @inbounds B.hc[t, g] = a1_r + b1; @inbounds B.hc[t + NT, g] = a2_r + b2
            @inbounds B.hc[t + 2NT, g] = a3_r + b3; @inbounds B.hc[t + 3NT, g] = a4_r + b4
        end
    end
    return nothing
end

@inline function opt_rows_sparse!(xs, B, t, no, nr, rb, ob, jend, ::Val{BRT}, nthr) where {BRT}
    ms = CuStaticSharedArray(UInt32, (OMW, BRT))
    if t <= OMW * BRT
        r = (t - 1) ÷ OMW + 1; w = (t - 1) % OMW + 1
        @inbounds ms[w, r] = r <= nr ? (B.om[(rb + r - 1) * OMW + w] % UInt32) : UInt32(0)
    end
    sync_threads()
    k = t - 1
    while k < no * BRT
        r = k ÷ no + 1; j = k % no + 1
        v = 0f0
        if r <= nr && (j > jend || @inbounds(B.oi[rb + r]) == 0) &&
           ((@inbounds(ms[((j - 1) >> 5) + 1, r]) >> ((j - 1) & 31)) & UInt32(1)) != UInt32(0)
            v = @inbounds B.ox[ob + k + 1]
        end
        @inbounds xs[j, r] = v
        k += nthr
    end
    return nothing
end

function bp_opt_kernel!(B)
    s = Int(blockIdx().y); r0 = (Int(blockIdx().x) - 1) * BR
    nrows = min(Int(@inbounds B.cnt[5 + s]), bo(B, s, B_CAP))
    r0 >= nrows && return nothing
    nr = min(BR, nrows - r0)
    no = bo(B, s, B_NO); t = Int(threadIdx().x)
    rb = bo(B, s, B_ROW) + r0; ob = bo(B, s, B_OX) + r0 * no; jend = bo(B, s, B_JEND)
    xs = CuStaticSharedArray(Float32, (BNO, BR))
    nz = CuStaticSharedArray(Bool, BNO)
    ts = CuStaticSharedArray(Float32, (NHB + 1, BR))
    if SPARSE_OPT
        opt_rows_sparse!(xs, B, t, no, nr, rb, ob, jend, Val(BR), NHB)
    else
        k = t - 1
        while k < no * BR
            r = k ÷ no + 1; j = k % no + 1
            v = 0f0
            if r <= nr && (j > jend || @inbounds(B.oi[rb + r]) == 0)
                v = @inbounds B.ox[ob + k + 1]
            end
            @inbounds xs[j, r] = v
            k += NHB
        end
    end
    sync_threads()
    if t <= no
        f = false
        for r in 1:nr
            f |= @inbounds xs[t, r] != 0f0
        end
        @inbounds nz[t] = f
    end
    sync_threads()
    tb = bo(B, s, B_TAB); nc = bo(B, s, B_NC)
    acc = ntuple(r -> tab_start(B, rb, r, nr, tb, nc, s, t), Val(BR))
    oo = bo(B, s, B_W1O)
    for j in 1:no
        @inbounds nz[j] || continue
        acc = tile_mac(acc, @inbounds(B.wt[oo + (j - 1) * NHB + t]), xs, j)
    end
    w2 = @inbounds B.wt[bo(B, s, B_W2) + t]
    for r in 1:BR
        if r <= nr
            hv = acc[r] + @inbounds B.hc[t, B.og[rb + r]]
            @inbounds ts[t, r] = hv > 0f0 ? mulr(w2, hv) : 0f0
        end
    end
    sync_threads()
    if t <= nr
        sc = @inbounds B.wt[bo(B, s, B_B2) + 1]
        for i in 1:NHB
            sc += @inbounds ts[i, t]
        end
        @inbounds B.osc[rb + t] = sc
    end
    return nothing
end

@inline function tab_start2(B, rb, r, nr, tb, nc, s, u, nh)
    r <= nr || return 0f0
    oi = Int(@inbounds B.oi[rb + r])
    oi == 0 && return 0f0
    lt = s == 5 ? (oi >> 16) - 3 : 0
    return @inbounds B.wt[tb + (lt * nc + (oi & 0xffff) - 1) * nh + u]
end
@inline function col_any(xs, j, nr)
    f = false
    for r in 1:nr
        f |= @inbounds xs[j, r] != 0f0
    end
    return f
end
@inline function compact_list!(list, wc, f, t)
    lane = (t - 1) % 32; wi = (t - 1) ÷ 32
    bal = CUDA.vote_ballot_sync(0xffffffff, f)
    lane == 0 && (@inbounds wc[wi + 1] = Int32(count_ones(bal)))
    sync_threads()
    off = 0
    for w in 1:wi
        off += Int(@inbounds wc[w])
    end
    f && (@inbounds list[off + count_ones(bal & ((UInt32(1) << lane) - UInt32(1))) + 1] = Int16(t))
    m = 0
    for w in 1:(NT ÷ 32)
        m += Int(@inbounds wc[w])
    end
    sync_threads()
    return m
end
@inline function list_mac(acc, list, m, wt, base, stride, xs)
    m == 0 && return acc
    j = Int(@inbounds list[1]); wn = @inbounds wt[base + (j - 1) * stride]
    for i in 1:m
        w = wn; jc = j
        if i < m
            j = Int(@inbounds list[i + 1]); wn = @inbounds wt[base + (j - 1) * stride]
        end
        acc = tile_mac(acc, w, xs, jc)
    end
    return acc
end
@inline function score_pass(B, s, hs, a, k, t, nr, sc)
    i = (k - 1) * NT + t
    bm = @inbounds B.wt[bo(B, s, B_B2M) + i]; w2 = @inbounds B.wt[bo(B, s, B_W2) + i]
    for r in 1:BR2
        hv = a[r] + bm
        @inbounds hs[r, t] = (r <= nr && hv > 0f0) ? mulr(w2, hv) : 0f0
    end
    sync_threads()
    if t <= nr
        for i2 in 1:NT
            sc += @inbounds hs[t, i2]
        end
    end
    sync_threads()
    return sc
end
@inline zero4(x1, x2, x3, x4) = (reinterpret(UInt32, x1) | reinterpret(UInt32, x2) | reinterpret(UInt32, x3) | reinterpret(UInt32, x4)) == 0

function bp_opt2_kernel!(B)
    s = Int(blockIdx().y); r0 = (Int(blockIdx().x) - 1) * BR2
    nrows = min(Int(@inbounds B.cnt[5 + s]), bo(B, s, B_CAP))
    r0 >= nrows && return nothing
    nr = min(BR2, nrows - r0)
    no = bo(B, s, B_NO); nh = bo(B, s, B_NH); n2 = bo(B, s, B_NH2); t = Int(threadIdx().x)
    rb = bo(B, s, B_ROW) + r0; ob = bo(B, s, B_OX) + r0 * no; jend = bo(B, s, B_JEND)
    xs = CuStaticSharedArray(Float32, (BNO, BR2))
    kl = CuStaticSharedArray(Int16, NT)
    jl = CuStaticSharedArray(Int16, NT)
    wc = CuStaticSharedArray(Int32, NT ÷ 32)
    hs = CuStaticSharedArray(Float32, (HP, NT))
    p4 = reinterpret(Core.LLVMPtr{V4, CUDA.AS.Shared}, pointer(hs))
    if SPARSE_OPT
        opt_rows_sparse!(xs, B, t, no, nr, rb, ob, jend, Val(BR2), NT)
    else
        k = t - 1
        while k < no * BR2
            r = k ÷ no + 1; j = k % no + 1
            v = 0f0
            if r <= nr && (j > jend || @inbounds(B.oi[rb + r]) == 0)
                v = @inbounds B.ox[ob + k + 1]
            end
            @inbounds xs[j, r] = v
            k += NT
        end
    end
    sync_threads()
    mk = compact_list!(kl, wc, t <= no && col_any(xs, t, nr), t)
    tb = bo(B, s, B_TAB); nc = bo(B, s, B_NC); oo = bo(B, s, B_W1O); om = bo(B, s, B_W2M)
    @nexprs 16 r -> (a1_r = 0f0; a2_r = 0f0; a3_r = 0f0; a4_r = 0f0)
    for c in 0:(nh ÷ NT - 1)
        u = c * NT + t
        acc = ntuple(r -> tab_start2(B, rb, r, nr, tb, nc, s, u, nh), Val(BR2))
        acc = list_mac(acc, kl, mk, B.wt, oo + u, nh, xs)
        f = false
        for r in 1:BR2
            v = 0f0
            if r <= nr
                hv = acc[r] + @inbounds B.hc[u, B.og[rb + r]]
                v = hv > 0f0 ? hv : 0f0
            end
            @inbounds hs[r, t] = v
            f |= v != 0f0
        end
        m = compact_list!(jl, wc, f, t)
        if m > 0
            jj = Int(@inbounds jl[1]); wb = om + (c * NT + jj - 1) * n2 + t
            n1_ = @inbounds B.wt[wb]; n2_ = @inbounds B.wt[wb + NT]; n3_ = @inbounds B.wt[wb + 2NT]; n4_ = @inbounds B.wt[wb + 3NT]
            for i in 1:m
                w1 = n1_; w2 = n2_; w3 = n3_; w4 = n4_; q = (jj - 1) * (HP ÷ 4)
                if i < m
                    jj = Int(@inbounds jl[i + 1]); wb = om + (c * NT + jj - 1) * n2 + t
                    n1_ = @inbounds B.wt[wb]; n2_ = @inbounds B.wt[wb + NT]; n3_ = @inbounds B.wt[wb + 2NT]; n4_ = @inbounds B.wt[wb + 3NT]
                end
                @nexprs 4 v -> (y_v = unsafe_load(p4, q + v, Val(16)))
                @nexprs 4 v -> (x_{4v-3} = y_v[1].value; x_{4v-2} = y_v[2].value; x_{4v-1} = y_v[3].value; x_{4v} = y_v[4].value)
                @nexprs 4 v -> begin
                    if !zero4(x_{4v-3}, x_{4v-2}, x_{4v-1}, x_{4v})
                        @nexprs 4 e -> (a1_{4v-4+e} += mulr(w1, x_{4v-4+e}); a2_{4v-4+e} += mulr(w2, x_{4v-4+e});
                                        a3_{4v-4+e} += mulr(w3, x_{4v-4+e}); a4_{4v-4+e} += mulr(w4, x_{4v-4+e}))
                    end
                end
            end
        end
        sync_threads()
    end
    a1 = @ntuple 16 r -> a1_r; a2 = @ntuple 16 r -> a2_r; a3 = @ntuple 16 r -> a3_r; a4 = @ntuple 16 r -> a4_r
    sc = @inbounds B.wt[bo(B, s, B_B2) + 1]
    sc = score_pass(B, s, hs, a1, 1, t, nr, sc)
    sc = score_pass(B, s, hs, a2, 2, t, nr, sc)
    sc = score_pass(B, s, hs, a3, 3, t, nr, sc)
    sc = score_pass(B, s, hs, a4, 4, t, nr, sc)
    t <= nr && (@inbounds B.osc[rb + t] = sc)
    return nothing
end

const FIT_GRID_MODE = parse(Int, get(ENV, "WZ_FIT_GRID", "0"))
FIT_GRID_MODE in (0, 1, 2) || error("WZ_FIT_GRID: 0, 1 or 2; got $(FIT_GRID_MODE)")
const FIT_GRID = FIT_GRID_MODE != 0
FIT_GRID && println(stderr, "net kernel grids: fitted to the last row counts (WZ_FIT_GRID=", FIT_GRID_MODE, FIT_GRID_MODE == 2 ? ", no margin" : "", ")")
function bp_fit_caps(G, snap)
    full = bp_caps(G)
    return ntuple(s -> min(max(FIT_GRID_MODE == 2 ? Int(snap[5 + s]) : Int(snap[5 + s]) * 3 ÷ 2 + 1024, 256), full[s]), 5)
end

function bp_ctx!(B, G, caps = bp_caps(G))
    nd = min(G, maximum(caps))
    if B.nl == 2
        @cuda threads = NT blocks = (cld(nd, BR), 5) maxregs = BP_OPT2_MAXREGS bp_ctx2_kernel!(B)
    else
        @cuda threads = NT blocks = (cld(nd, BR), 5, cld(B.nhmax, NT)) bp_ctx_kernel!(B)
    end
    return nothing
end
function bp_opt!(B, G, caps = bp_caps(G), snap = nothing)
    if B.nl == 2
        @cuda threads = NT blocks = (cld(maximum(caps), BR2), 5) maxregs = BP_OPT2_MAXREGS bp_opt2_kernel!(B)
    else
        @cuda threads = NHB blocks = (cld(maximum(caps), BR), 5) bp_opt_kernel!(B)
    end
    snap === nothing || copyto!(snap, B.cnt)
    fill!(B.cnt, Int32(0))
    return nothing
end
bp_net!(B, G, caps = bp_caps(G), snap = nothing) = (bp_ctx!(B, G, caps); bp_opt!(B, G, caps, snap); nothing)
