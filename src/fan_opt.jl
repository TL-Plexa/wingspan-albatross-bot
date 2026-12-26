const FN_C = 5
const FN_B = 19 + 2 * BOARD_CAP
const FN_X = 20
const FN_XG = 12
const FN_K = AT_NBON
const FN_KF = 5
const FN_PAY = 17; const FN_BYN = 18; const FN_MARK = 18; const FN_REV = FN_B
FN_REV == FN_MARK + 2 * BOARD_CAP + 1 || error("fan_opt.jl: places of T.fnb")
KF_I_ROLL_2 == KF_I_ROLL_1 + 2 && KF_I_ROLL_3 == KF_I_ROLL_1 + 4 || error("fan_opt.jl: the roll keys moved")

fan_host(G::Integer) = (fnc = zeros(UInt8, AT_REC, FN_C, G), fnb = zeros(UInt8, FN_B, G), fnx = zeros(Float16, FN_X, G),
                        fnk = zeros(Int8, FN_K + 1, G), fnkx = zeros(Float16, FN_KF, FN_K, G))
fan_attach(T, G::Integer, fix::Bool) = (t = merge(T, map(CuArray, fan_host(G))); fix ? merge(t, (fnfx = nothing,)) : t)

@inline function fan_run_id(S, g, x)
    i = pc_find_exact(S, g, KF_I_RUN_CARD, x, 0)
    return (i > 0 && gi(S, g, iPCT(i)) == T_CARD) ? gi(S, g, iPCV(i)) : 0
end
function fan_walk(S, C, g)
    a = gi(S, g, F_PPB_P); k = gi(S, g, F_PPB_K)
    ((a == 1 || a == 2) && 1 <= k <= gi(S, g, iNB(a))) || return 0, 0, 0, 0
    q = a; j = k; root = gi(S, g, iBCARD(a, k)); c = root; x = gi(S, g, F_PCKP)
    (x > 0 && gi(S, g, F_PCK) > KB_SHARED) || return q, j, k, c
    np = x ÷ PFX_PRED; r = x % PFX_PRED; par = PFX_PRED * np
    if np > 0
        m = 0
        for i in 1:gi(S, g, iNB(a))
            t = gi(S, g, iBCARD(a, i))
            (cv(C, t, C_PRED) == 1 && t != root && cv(C, t, C_POW) == 1 && cv(C, t, C_COLOR) == COL_BROWN) && (m |= 1 << (i - 1))
        end
        j = nth_bit(m, np); k = j
        j == 0 && return 0, 0, 0, 0
        c = gi(S, g, iBCARD(a, j))
        (r == 0 || root == 560) && return q, j, k, c
    end
    for i in 5:-1:0
        d = (r >> (2 * i)) & 3
        d == 0 && continue
        if d == PFX_COPY && (c == 460 || c == 520 || c == 581 || c == 560)
            c = fan_run_id(S, g, par)
            c == 0 && return 0, 0, 0, 0
            q = a; j = 0
            for p in 1:2, b in 1:gi(S, g, iNB(p))
                gi(S, g, iBCARD(p, b)) == c && (q = p; j = b)
            end
        else
            e = pc_find_exact(S, g, d == PFX_WHITE ? K_PLACED_BIRD : d == PFX_COPY ? K_COPY_BIRD : K_REPEAT_BIRD, par, 0)
            e == 0 && return 0, 0, 0, 0
            v = pc_val(S, g, e)
            if d == PFX_WHITE
                (pc_tag(S, g, e) == T_BIRD && v ÷ 100 == a) || return 0, 0, 0, 0
                q = a; j = v % 100; k = j
            else
                pc_tag(S, g, e) == T_INT || return 0, 0, 0, 0
                j = v + 1
                if c == 348 || c == 350 || c == 372 || c == 424
                    q = opp(a)
                else
                    q = a; k = j
                end
            end
            1 <= j <= gi(S, g, iNB(q)) || return 0, 0, 0, 0
            c = gi(S, g, iBCARD(q, j))
        end
        par = PFX_PRED * np + 4 * (par % PFX_PRED) + d
    end
    return q, j, k, c
end

function fan_src!(::Val{true}, S, C, T, CO, g, k, p)
    if gi(S, g, F_PCK) == K_USE_GAIN
        c = offered_card(S, g)
        copt_set!(C, T, CO, k, CO_YES, c, false)
        return c > 0
    end
    FANPACKS || return false
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    if ky == KF_COPY_POWER
        c = fan_run_id(S, g, x)
        copt_set!(C, T, CO, k, CO_YES, c, false)
        return c > 0
    end
    one = ky == KF_REDRAW_CARD || ky == KF_DISCARD_OR_KEEP
    seen = ky == KF_KEEP_OR_TUCK || ky == KF_DRAW_MORE
    (one || seen || ky == KF_TUCK_DRAWN || ky == KF_TOP_CARD || ky == KF_PLAY_CARD || ky == KF_OPP_KEEP_CARD || ky == KF_JAY_CARD) || return false
    c0, n = copt_list(S, g, ky == KF_JAY_CARD ? KF_I_JAY_CARDS : KA_DRAWN_CARDS, x)
    n > 0 || return false
    if one
        copt_set!(C, T, CO, k, CO_NO, gi(S, g, c0 + 1), false)
        return true
    end
    m = vca_mask(S, g)
    for v in 1:10
        v <= n && copt_set!(C, T, CO, k, v, gi(S, g, c0 + v), seen || !lg(m, A_NUMERIC + v - 1))
    end
    return true
end

@inline function fan_bopt1!(S, C, P, BI, BX, g, k, p, v, b, on::Bool)
    (1 <= v <= BO_N && 1 <= b <= BO_IDS) || return nothing
    @inbounds BI[v, k] = (on ? b : -b) % Int8
    bopt_nums!(S, C, P, BX, g, k, p, v, b)
    return nothing
end
function fan_bopt!(::Val{true}, S, C, P, BI, BX, FB, g, k, p)
    FANPACKS || return nothing
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    gi(S, g, F_PHASE) == PH_SETUP && return nothing
    if ky == KF_SCORE_DRAWN || ky == KF_GIVE_BONUS || ky == KF_OPP_GIVE_BONUS
        c0, n = ky == KF_SCORE_DRAWN ? bopt_list(S, g, KA_DRAWN_BONUS, x) : (iBON(p, 0), gi(S, g, iBONLEN(p)))
        m = vca_mask(S, g)
        for v in 1:BO_N
            (v <= n && lg(m, A_NUMERIC + v - 1)) && fan_bopt1!(S, C, P, BI, BX, g, k, p, v, gi(S, g, c0 + v), true)
        end
        return nothing
    end
    (ky == KF_KEEP_BOTH || ky == KF_REDRAW_BONUS || ky == KF_OPP_ACCEPT || ky == K_USE_GAIN) || return nothing
    c0, n = bopt_list(S, g, KA_DRAWN_BONUS, x)
    yn = 1
    if ky == KF_REDRAW_BONUS
        n > 0 || return nothing
        fan_bopt1!(S, C, P, BI, BX, g, k, p, 1, gi(S, g, c0 + 1), true)
        yn = 2
    elseif ky == KF_KEEP_BOTH
        n > 0 || return nothing
        for v in 1:2
            v <= n && fan_bopt1!(S, C, P, BI, BX, g, k, p, v, gi(S, g, c0 + v), true)
        end
    else
        c = fan_walk(S, C, g)[4]
        if ky == KF_OPP_ACCEPT
            if c == 528
                o = opp(p); e = copt_int(S, g, KF_GIVE_BONUS, x, -1) + 1
                1 <= e <= gi(S, g, iBONLEN(o)) || return nothing
                b = gi(S, g, iBON(o, e))
                fan_bonus_known(S, g, b) || return nothing
                fan_bopt1!(S, C, P, BI, BX, g, k, p, 1, b, true)
            elseif (c == 493 || c == 568) && n > 0
                fan_bopt1!(S, C, P, BI, BX, g, k, p, 1, gi(S, g, c0 + 1), true)
            else
                return nothing
            end
        elseif (c == 478 || c == 494) && n > 0
            for v in 1:BO_N
                v <= n && fan_bopt1!(S, C, P, BI, BX, g, k, p, v, gi(S, g, c0 + v), true)
            end
        elseif (c == 568 || c == 587) && n > 0
            e = copt_int(S, g, KA_KEEP_BONUS, x, 0) + 1
            for v in 1:2
                (v <= n && (v == e || c == 587)) && fan_bopt1!(S, C, P, BI, BX, g, k, p, v, gi(S, g, c0 + v), v == e)
            end
        else
            return nothing
        end
    end
    @inbounds FB[FN_BYN, k] = yn % UInt8
    return nothing
end

function fan_served!(::Val{true}, S, C, T, g, k, p)
    FANPACKS || return nothing
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP); t = 0
    if ky == KF_RUN_PLACED
        i = pc_find_exact(S, g, K_PLACED_BIRD, x, 0)
        if i > 0 && pc_tag(S, g, i) == T_BIRD
            v = pc_val(S, g, i); q = v ÷ 100; j = v % 100
            ((q == 1 || q == 2) && 1 <= j <= gi(S, g, iNB(q))) && (t = copt_tok(S, g, p, q, j))
        end
    elseif ky == KF_MOVE_TO
        j = copt_int(S, g, KF_MOVE_FROM, x, -1) + 1
        1 <= j <= gi(S, g, iNB(p)) && (t = copt_tok(S, g, p, p, j))
    elseif ky == KF_TRADE_TRAY
        j = copt_int(S, g, KF_TRADE_HAND, x, -1) + 1
        1 <= j <= min(gi(S, g, iHLEN(p)), AT_MAXHAND) && (t = gi(S, g, iNB(p)) + gi(S, g, iNB(opp(p))) + j)
    end
    t > 0 && (@inbounds T.cards[10, t, k] |= 0x40)
    return nothing
end

@inline fan_rev(::Val{true}, S, g, i) = FANPACKS ? gi(S, g, iFREVB(i)) : 0
@inline function fan_paykey(::Val{true}, S, g)
    ky = gi(S, g, F_PCK)
    ((ky == K_PAY_SRC || ky == K_PAY_KIND) && gi(S, g, F_PHASE) != PH_FOOD_PAY) || return false
    x = gi(S, g, F_PCKP)
    i = pc_find_exact(S, g, K_ADD_BIRD_CARD, x, 0)
    return i > 0 && pc_tag(S, g, i) != T_NOTHING && pc_find_exact(S, g, K_PLACED_BIRD, x, 0) == 0
end

@inline function fan_rec!(S, C, P, R, fx, g, k, s, c, p, c1, c2, c3, n1, n2, n3)
    (1 <= c <= size(C, 1) && c + 1 <= length(R.card_row)) || return nothing
    at_card!(S, C, R, g, k, s, c, 3, 0, 0, 0, at_play(S, C, g, p, c, c1, c2, c3, n1, n2, n3), at_bfit(S, P, g, p, c, fx), at_grel(S, P, g, c), p, true)
    return nothing
end
function fan_pay!(S, C, FB, FX, g, k, p)
    ky = gi(S, g, F_PCK)
    (ky == K_PAY_SRC || ky == K_PAY_KIND) || return nothing
    i = pc_find_exact(S, g, K_I_PAY_FOOD, gi(S, g, F_PCKP), 0)
    f = (i > 0 && pc_tag(S, g, i) == T_FOOD) ? pc_val(S, g, i) : 0
    (1 <= f <= 6) || (f = 0)
    f > 0 && (@inbounds FX[f, k] = one(Float16))
    m = vca_mask(S, g)
    if ky == K_PAY_SRC
        @inbounds FB[FN_PAY, k] = 0x01
        @inbounds FX[12, k] = one(Float16)
        lg(m, A_DECLINE) && (@inbounds FB[1, k] = min(f == 0 ? 1 : gi(S, g, iFOOD(p, f)), 255) % UInt8)
        for b in 1:BOARD_CAP
            (b <= gi(S, g, iNB(p)) && lg(m, A_BOARD + b - 1)) || continue
            n = 1
            if f > 0
                n = gi(S, g, iBCF(p, b, f))
                if cv(C, gi(S, g, iBCARD(p, b)), C_SPENDCACHE) == 3
                    n = 0
                    for y in 1:6
                        n += gi(S, g, iBCF(p, b, y))
                    end
                end
            end
            @inbounds FB[1 + b, k] = min(n, 255) % UInt8
        end
    else
        @inbounds FB[FN_PAY, k] = 0x02
        b = joker_place(S, C, g, p)
        for y in 1:6
            (b > 0 && lg(m, A_FOOD + y - 1)) && (@inbounds FB[y, k] = min(gi(S, g, iBCF(p, b, y)), 255) % UInt8)
        end
    end
    return nothing
end
function fan_num!(S, C, FX, g, k, c)
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    if ky == KF_DRAW_MORE
        c0, n = copt_list(S, g, KA_DRAWN_CARDS, x); v = 0
        for i in 1:3
            i <= n || continue
            t = gi(S, g, c0 + i)
            1 <= t <= size(C, 1) && (v += cv(C, t, C_VP))
        end
        @inbounds FX[7, k] = at_f16(Float32(v) / 5f0); @inbounds FX[8, k] = at_f16(Float32(n) / 3f0)
    elseif ky == KF_TRAY_TUCK && c == 461
        @inbounds FX[7, k] = at_f16(Float32(copt_int(S, g, KF_I_N, x, 0)) / 45f0)
        @inbounds FX[8, k] = at_f16(Float32(copt_int(S, g, KF_I_M, x, 0)) / 3f0)
    elseif ky == KF_ROLL_MORE
        n = copt_int(S, g, KF_I_N, x, 1)
        @inbounds FX[8, k] = at_f16(Float32(n) / 3f0)
        for i in 1:3
            e = pc_find_exact(S, g, KF_I_ROLL_1 + 2 * (i - 1), x, 0)
            (i <= n && e > 0 && face_has_food(pc_val(S, g, e), FD_INV)) && (@inbounds FX[9, k] = one(Float16))
        end
    elseif ky == KF_OPP_ACCEPT && c == 454
        e = pc_find_exact(S, g, KF_GIVE_FOOD, x, 0)
        if e > 0 && pc_tag(S, g, e) == T_FOOD
            f = pc_val(S, g, e)
            1 <= f <= 6 && (@inbounds FX[f, k] = one(Float16))
        end
    end
    return nothing
end
@inline fan_revput!(::Val{false}, S, C, FB, FX, g, k, p, o) = nothing
function fan_revput!(::Val{true}, S, C, FB, FX, g, k, p, o)
    nb = gi(S, g, iBONLEN(p)); m = 0
    for i in 1:4
        b = fan_rev(Val(true), S, g, i)
        (b > 0 && nb + i <= AT_NBON) || continue
        m |= 1 << (nb + i - 1)
        @inbounds FX[12 + nb + i, k] = at_f16(Float32(bonus_score(S, C, g, o, b)) / 8f0)
    end
    @inbounds FB[FN_REV, k] = m % UInt8
    return nothing
end
function fan_put!(S, C, P, T, FC::AbstractArray, FB, FX, g, k, p, o)
    @inbounds for s in 1:FN_C, i in 1:AT_REC
        FC[i, s, k] = 0x00
    end
    @inbounds for i in 1:FN_B
        FB[i, k] = 0x00
    end
    @inbounds for i in 1:FN_X
        FX[i, k] = zero(Float16)
    end
    gi(S, g, F_PHASE) == PH_SETUP && return nothing
    asks = gi(S, g, F_PCK) > KB_SHARED
    asks && fan_pay!(S, C, FB, FX, g, k, p)
    FANPACKS || return nothing
    fx = fan_fx(T)
    c1 = 0; c2 = 0; c3 = 0; n1 = 0; n2 = 0; n3 = 0
    for kb in 1:gi(S, g, iNB(p))
        h = gi(S, g, iBHAB(p, kb)); w = 1 + gi(S, g, iBSIDE(p, kb))
        h == 1 ? (c1 += w; n1 += 1) : h == 2 ? (c2 += w; n2 += 1) : (c3 += w; n3 += 1)
    end
    R = (card_row = T.card_row, cards = FC, tokid = CoNoTok())
    if asks
        _, j, _, c = fan_walk(S, C, g)
        (c > 0 && j == 0) && fan_rec!(S, C, P, R, fx, g, k, 1, c, p, c1, c2, c3, n1, n2, n3)
        fan_num!(S, C, FX, g, k, c)
    end
    kn = gi(S, g, F_FAN_TOPN); w = gi(S, g, F_FAN_TOPP); h = gi(S, g, F_DECK_HEAD)
    if w == p
        for i in 1:3
            i <= min(kn, gi(S, g, F_DECK_N)) && fan_rec!(S, C, P, R, fx, g, k, 1 + i, gi(S, g, iDECK(h + i - 1)), p, c1, c2, c3, n1, n2, n3)
        end
        @inbounds FX[10, k] = at_f16(Float32(min(kn, 3)) / 3f0)
    elseif w == o
        @inbounds FX[11, k] = at_f16(Float32(min(kn, 3)) / 3f0)
    end
    nd = gi(S, g, F_DISC_N)
    nd > 0 && fan_rec!(S, C, P, R, fx, g, k, 5, gi(S, g, iDISC(nd)), p, c1, c2, c3, n1, n2, n3)
    for q in 1:2, b in 1:gi(S, g, iNB(q))
        c = gi(S, g, iBCARD(q, b)); m = fan_twice(S, g, c) ? 2 : 0
        for r in 1:4
            gi(S, g, iFTILE(r)) == c && (m |= 1)
        end
        m > 0 && (@inbounds FB[FN_MARK + copt_tok(S, g, p, q, b), k] = m % UInt8)
    end
    fan_revput!(fx, S, C, FB, FX, g, k, p, o)
    return nothing
end
function fan_bkn!(S, C, P, FK::AbstractArray, FKX, fx, g, k, p, o)
    @inbounds for i in 1:FN_K
        FK[i, k] = Int8(0)
        for f in 1:FN_KF
            FKX[f, i, k] = zero(Float16)
        end
    end
    @inbounds FK[FN_K + 1, k] = Int8(0)
    (FANPACKS && gi(S, g, F_PHASE) != PH_SETUP) || return nothing
    n = 0
    for i in 1:gi(S, g, iBONLEN(o))
        b = gi(S, g, iBON(o, i))
        (1 <= b <= BO_IDS && fan_bonus_known(S, g, b)) || continue
        n += 1
        n <= FN_K || continue
        need, pts = at_btier(S, C, P, g, o, b)
        @inbounds begin
            FK[n, k] = b % Int8
            FKX[1, n, k] = at_f16(Float32(fp_bonus_count(S, C, g, o, b)) / 8f0); FKX[2, n, k] = at_f16(Float32(bonus_score(S, C, g, o, b)) / 8f0)
            FKX[3, n, k] = at_f16(Float32(need) / 8f0); FKX[4, n, k] = at_f16(Float32(pts) / 8f0)
            FKX[5, n, k] = at_f16(Float32(pbv(P, b, PB_SMUL)) / 3f0)
        end
    end
    over = n > FN_K ? 4 : 0
    (gi(S, g, F_FAN_TOPP) == p && gi(S, g, F_FAN_TOPN) > 3) && (over |= 2)
    for i in 1:4
        (fan_rev(fx, S, g, i) > 0 && gi(S, g, iBONLEN(p)) + i > AT_NBON) && (over |= 1)
    end
    @inbounds FK[FN_K + 1, k] = over % Int8
    return nothing
end

fan_need(A, T) = (b = fan_bufs(T); b[1] === nothing && error("$(A.prefix): a fan-pack net needs token buffers with the fan arrays (src/attn_play.jl dev_policy, fan_attach)"); b)
function fan_global(A, T, lo, hi)
    w = A.w; n = hi - lo + 1; fc, _, fx = fan_need(A, T); fk, fkx = fan_kbufs(T)
    u = reshape(copt_vec(A, fc[:, :, lo:hi])[1], A.d, FN_C, n)
    ub = bopt_vec(A, vec(Int32.(fk[1:FN_K, lo:hi])), reshape(Float32.(fkx[:, :, lo:hi]), FN_KF, FN_K * n))
    g = w["fn_glob.W"] * Float32.(fx[1:FN_XG, lo:hi])
    g = g .+ w["fn_run.W"] * u[:, 1, :]
    g = g .+ w["fn_top1.W"] * u[:, 2, :]
    g = g .+ w["fn_top2.W"] * (u[:, 3, :] .+ u[:, 4, :])
    g = g .+ w["fn_disc.W"] * u[:, 5, :]
    return g .+ w["fn_opbon.W"] * reshape(sum(reshape(ub, A.d, FN_K, n); dims = 2), A.d, n)
end
function fan_marks(A, T, Sc, lo, hi)
    fb = fan_need(A, T)[2]; n = hi - lo + 1; m = min(Sc, 2 * BOARD_CAP)
    b = fb[FN_MARK + 1:FN_MARK + m, lo:hi]
    Sc > m && (b = vcat(b, CUDA.zeros(UInt8, Sc - m, n)))
    b = reshape(b, 1, Sc * n)
    return A.w["fn_mark.W"] * vcat(Float32.(b .& 0x01), Float32.((b .>> 1) .& 0x01))
end
function fan_bonus(A, T, lo, hi)
    _, fb, fx = fan_need(A, T); n = hi - lo + 1
    r = reduce(vcat, [(fb[FN_REV:FN_REV, lo:hi] .>> q) .& 0x01 for q in 0:AT_NBON - 1])
    return A.w["fn_rev.W"] * vcat(reshape(Float32.(r), 1, AT_NBON * n), reshape(Float32.(fx[FN_XG + 1:FN_X, lo:hi]), 1, AT_NBON * n))
end
function fan_row_kernel!(R, X, B, fc, fb, og, act, nd, r0, nr)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        k = clamp(Int(og[r0 + i]), 1, nd); a = Int(act[r0 + i])
        for b in 1:AT_REC
            R[b, 1, i] = a == A_TRAY_DECK + 3 ? fc[b, 2, k] : 0x00
        end
        q = Int(fb[FN_PAY, k]); s = 0
        if q == 1
            s = a == A_DECLINE ? 1 : A_BOARD <= a < A_BOARD + BOARD_CAP ? 2 + a - A_BOARD : 0
        elseif q == 2
            s = A_FOOD <= a <= A_FOOD + 5 ? 1 + a - A_FOOD : 0
        end
        X[1, i] = s > 0 ? 1f0 : 0f0
        X[2, i] = s > 0 ? Float32(fb[max(s, 1), k]) / 5f0 : 0f0
        X[3, i] = (q == 1 && s == 1) ? 1f0 : 0f0
        y = Int(fb[FN_BYN, k])
        B[i] = ((y == 1 && a == A_YES) || (y == 2 && a == A_NO)) ? Int32(k) : Int32(0)
    end
    return nothing
end
function fan_rows(A, T, nd, r0, nr)
    w = A.w; fc, fb, _ = fan_need(A, T); bi, bx = bopt_need(A, T)
    R = CuArray{UInt8}(undef, AT_REC, 1, nr); X = CuArray{Float32}(undef, 3, nr); B = CuArray{Int32}(undef, nr)
    @cuda threads = 256 blocks = cld(nr, 256) fan_row_kernel!(R, X, B, fc, fb, T.og, T.act, nd, r0, nr)
    named = w["fn_deck.W"] * copt_vec(A, R)[1]
    Bh = Array(B); rows = findall(>(Int32(0)), Bh)
    if !isempty(rows)
        ks = CuArray(Int.(Bh[rows])); m = length(rows)
        id = vec(max.(Int32.(bi[:, ks]), Int32(0)))
        u = bopt_vec(A, id, reshape(Float32.(bx[:, :, ks]), BO_F, BO_N * m))
        at = zeros(Int32, nr); at[rows] = Int32.(1:m)
        named = named .+ at_cols(w["fn_blink.W"] * reshape(sum(reshape(u, A.d, BO_N, m); dims = 2), A.d, m), CuArray(at), w["zero_d"])
    end
    return named, w["fn_src.W"] * X
end
