const RP_W = 30; const RP_T = 17
const RP_COLS = ("g_eggs", "g_cards", "g_food", "g_points", "s_eggs", "s_cards", "s_food", "unit", "pay", "ftype", "own", "k_eggs", "k_cards", "k_food", "k_points", "egg_this", "each_bird")
const RP_UNIT = 8; const RP_PAY = 9; const RP_FTYPE = 10; const RP_OWN = 11; const RP_KEEP = 11; const RP_EGGT = 16; const RP_EACH = 17
const RU_HELD = 1; const RU_CUBES = 2; const RU_SLOTS = 3; const RU_WEGG = 4; const RU_CEGG = 5
const RP_TABLE = joinpath(@__DIR__, "..", "data", "tables", "row_payoff.csv")

function payoff_table(n)
    l = readlines(RP_TABLE); l[1] == "id," * join(RP_COLS, ',') || error("$(RP_TABLE): columns differ from src/row_payoff.jl (python/attn_payoff.py --table)")
    R = zeros(UInt8, n, RP_T)
    for x in l[2:end]
        v = parse.(Int, split(x, ',')); v[1] <= n && (R[v[1], :] .= UInt8.(v[2:end]))
    end
    return R
end
payoff_attach(T, C) = merge(T, (rp = CUDA.zeros(UInt8, RP_W, length(T.act)), rpt = CuArray(payoff_table(size(C, 1)))))
@generated payoff_buf(T::NamedTuple{N}) where {N} = (:rp in N) ? :(T.rp) : :(nothing)

@inline rpv(RT, c, j) = Int(@inbounds RT[c, j])
@inline food8(H, f) = (H >> (8 * (f - 1))) & 255
function payoff_row(S, C, RT, g, p, h, nc)
    cu = cols_used(S, g, p, h); wd = nc > 0 ? 1 + cv(C, nc, C_SIDE) : 0; b = oc_gain(cu + wd)
    hd = gi(S, g, iHLEN(p)) - (nc > 0 ? 1 : 0); eg = 0; rm = nc > 0 ? cv(C, nc, C_EGGLIM) : 0; nr = nc > 0 ? 1 : 0
    for k in 1:gi(S, g, iNB(p))
        e = gi(S, g, iBEGG(p, k)); eg += e; rm += max(0, cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) - e)
        gi(S, g, iBHAB(p, k)) == h && (nr += 1)
    end
    H = 0; ff = 0
    for f in 1:6
        H |= clamp(food_avail(S, C, g, p, f), 0, 255) << (8 * (f - 1))
    end
    ue = 0; uc = 0; uf = 0; up = 0; pe = 0; pc = 0; pf = 0
    if h == FOREST
        uf = b; ff = b
    elseif h == GRASSLAND
        ue = min(b, rm); eg += ue; rm -= ue
    else
        uc = b; hd += b
    end
    for i in 0:5
        c = nc; col = cu; room = 0
        if i == 0
            nc == 0 && continue
            room = cv(C, nc, C_EGGLIM)
        else
            col = 5 - i; k = bird_at_exact(S, g, p, h, col)
            k == 0 && continue
            c = gi(S, g, iBCARD(p, k)); room = max(0, cv(C, c, C_EGGLIM) - gi(S, g, iBEGG(p, k)))
        end
        (c <= size(RT, 1) && cv(C, c, C_POW) == 1) || continue
        e = rpv(RT, c, 1); d = rpv(RT, c, 2); f = rpv(RT, c, 3); q = rpv(RT, c, 4); se = rpv(RT, c, 5); sc = rpv(RT, c, 6); sf = rpv(RT, c, 7)
        (e | d | f | q) == 0 && continue
        rpv(RT, c, RP_EGGT) == 1 || (room = rm)
        room = min(room, rm); eggs = e > 0; own = rpv(RT, c, RP_OWN) == 1; ft = rpv(RT, c, RP_FTYPE); u = rpv(RT, c, RP_UNIT); pay = rpv(RT, c, RP_PAY)
        held = ff
        if ft > 0
            held += food8(H, ft)
        else
            for x in 1:6
                held += food8(H, x)
            end
        end
        if u == RU_HELD
            n = min(held, 9)
            eggs && (n = min(n, room))
            e *= n; d *= n; f *= n; sf = n
        elseif u == RU_CUBES
            n = min(gi(S, g, iCBH(opp(p), WETLAND)), hd); d = n; q = n; sc = n
        elseif u == RU_SLOTS
            cu + wd < 5 || (d = 0)
        elseif u == RU_WEGG || u == RU_CEGG
            hit = false
            for j in 1:gi(S, g, iNB(p))
                (gi(S, g, iBEGG(p, j)) > 0 && (u == RU_WEGG ? gi(S, g, iBHAB(p, j)) == WETLAND : gi(S, g, iBCOL(p, j)) == col)) && (hit = true)
            end
            hit || (d = 0)
        end
        if rpv(RT, c, RP_EACH) == 1
            q = min(q, nr); sc = min(sc, nr); sf = min(sf, nr)
        end
        ha = hd + (own ? d : 0); fa = held + (own ? f : 0); drop = false
        if pay == 1
            drop = se > eg || sc > ha || sf > fa || (eggs && room == 0 && d == rpv(RT, c, RP_KEEP + 2) && f == rpv(RT, c, RP_KEEP + 3) && q == rpv(RT, c, RP_KEEP + 4))
        elseif pay >= 2
            mc = max(0, sc - ha); mf = max(0, sf - fa)
            drop = sc + sf > 0 && (mc + mf == sc + sf || (pay == 3 && mf > 0))
            q -= mc + mf; sc -= mc; sf -= mf
        end
        if drop
            e = rpv(RT, c, RP_KEEP + 1); d = rpv(RT, c, RP_KEEP + 2); f = rpv(RT, c, RP_KEEP + 3); q = rpv(RT, c, RP_KEEP + 4); se = 0; sc = 0; sf = 0
        end
        e = min(e, room)
        ue += e; uc += d; uf += f; up += q; pe += se; pc += sc; pf += sf
        hd += (u == RU_SLOTS ? 0 : d) - sc
        eg += e - se; rm += se - e
        x = sf
        if own
            x -= min(f, sf); ff += f - min(f, sf)
        end
        if ft > 0
            y = min(x, food8(H, ft)); H -= y << (8 * (ft - 1)); ff -= x - y
        else
            y = min(x, ff); ff -= y; x -= y
            for t in 1:6
                y = min(x, food8(H, t)); H -= y << (8 * (t - 1)); x -= y
            end
        end
        own || (ff += f)
    end
    return ue, uc, uf, up, pe, pc, pf
end

@inline function payoff_store!(RP, r, o, a, b)
    @inbounds RP[o + 1, r] = val_i8(a[1] - b[1]); @inbounds RP[o + 2, r] = val_i8(a[2] - b[2]); @inbounds RP[o + 3, r] = val_i8(a[3] - b[3]); @inbounds RP[o + 4, r] = val_i8(a[4] - b[4])
    @inbounds RP[o + 5, r] = val_i8(a[5] - b[5]); @inbounds RP[o + 6, r] = val_i8(a[6] - b[6]); @inbounds RP[o + 7, r] = val_i8(a[7] - b[7])
    return nothing
end
function payoff_put!(S, C, RT, VC, VD, RP, act, tok, g, k, p, r1, no)
    kind = Int(@inbounds VD[1, k]) & 3; rd = gi(S, g, F_ROUND); cb = gi(S, g, iCUBES(p)); left = cb; off = gi(S, g, iNB(p)) + gi(S, g, iNB(opp(p)))
    for q in rd + 1:4
        left += turns_in_round(q) + gi(S, g, F_NOGOAL)
    end
    for r in r1:r1 + no - 1
        for j in 1:RP_W
            @inbounds RP[j, r] = 0x00
        end
        a = Int(@inbounds act[r]); h = 0
        if kind == 3
            A_GAIN_FOOD <= a <= A_DRAW_CARDS || continue
            payoff_store!(RP, r, 0, payoff_row(S, C, RT, g, p, a - 1, 0), (0, 0, 0, 0, 0, 0, 0))
        elseif kind != 0
            kind == 2 && (h = A_HAB_SEL <= a <= A_HAB_SEL + 2 ? a - A_HAB_SEL + 1 : A_FOOD + 6 <= a <= A_FOOD + 8 ? a - A_FOOD - 5 : -1)
            t = kind == 1 ? Int(@inbounds tok[r]) + 1 : Int(@inbounds VD[2, k]); i = t - off
            (h >= 0 && 1 <= t <= AT_SCMAX && 1 <= i <= gi(S, g, iHLEN(p))) || continue
            f = Int(@inbounds VC[1, t, k]); c = gi(S, g, iHAND(p, i))
            for q in 1:3
                ((h == 0 || h == q) && (f >> (q - 1)) & 1 == 1 && (f >> (q + 2)) & 1 == 1) || continue
                payoff_store!(RP, r, 7 * q, payoff_row(S, C, RT, g, p, q, c), payoff_row(S, C, RT, g, p, q, 0))
            end
        else
            continue
        end
        @inbounds RP[29, r] = val_i8(cb); @inbounds RP[30, r] = val_i8(left)
    end
    return nothing
end
function payoff_kernel!(S, C, RT, VC, VD, RP, act, tok, gp, og, G)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > G && return nothing
    @inbounds gp[g, 1] == 0 && return nothing
    r1 = Int(@inbounds gp[g, 2])
    payoff_put!(S, C, RT, VC, VD, RP, act, tok, g, Int(@inbounds og[r1]), acting_player(S, g), r1, Int(@inbounds gp[g, 3]))
    return nothing
end
function payoff_fill!(T, Sd, Cd, G)
    payoff_buf(T) === nothing && return nothing
    @cuda threads = 128 blocks = cld(G, 128) payoff_kernel!(Sd, Cd, T.rpt, T.vfc, T.vfd, T.rp, T.act, T.opttok, T.gp, T.og, G)
    return nothing
end

payoff_decode(r) = vcat(val_int8(r[1:28, :]) ./ 5f0, Float32.(r[29:29, :]) ./ 8f0, Float32.(r[30:30, :]) ./ 26f0)
function payoff_rows(A, T, r0, nr)
    rp = payoff_buf(T); rp === nothing && error("$(A.prefix): a net with payoff_in needs token buffers with the row payoff (src/attn_play.jl dev_policy, payoff_attach)")
    return A.w["rp_row.W"] * payoff_decode(rp[:, r0 + 1:r0 + nr])
end
