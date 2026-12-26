const YKEEP = get(ENV, "WZ_YKEEP", "0") == "1"
const YKEEP_DRAW = get(ENV, "WZ_YKEEP_DRAW", "1") == "1"
const YK_BONUS = (17, 26, 40, 58, 65, 68, 70, 96, 123, 139, 158, 162, 183, 196, 201, 210, 224, 226, 229, 250, 256, 263, 298, 302,
                  318, 325, 377, 413, 432, 443)
const YK_FORCE = get(ENV, "WZ_YKEEP_FORCE", "1") != "1" ? 0 : get(ENV, "WZ_YKEEP_FORCE4", "1") == "1" ? 4 : 3
const YK_NST = 36

yk_make(G) = YKEEP ? (X = GS(CUDA.zeros(Int16, G, NF), CUDA.zeros(UInt64, G, NU)), st = CUDA.zeros(Int32, YK_NST), fin = CUDA.zeros(Int8, G, 4)) : nothing
yk_host(G) = YKEEP ? (X = GS(G), st = zeros(Int32, YK_NST), fin = zeros(Int8, G, 4)) : nothing
@inline yk_inc!(st, i) = (CUDA.atomic_add!(pointer(st, i), Int32(1)); nothing)
@inline yk_inc!(st::Array, i) = (st[i] += Int32(1); nothing)
function yk_line(st, fc)
    t(k) = fc[2 + k] + fc[10 + k]
    return string("ykeep=1 ykeep_draw=", Int(YKEEP_DRAW), " yk_active=", st[1], " yk_hid_card=", st[2], " yk_hid_res=", st[3], " yk_steered=", st[4],
                  " yk_yield=", st[5], " yk_end_seats=", sum(fc[2:16]), " yk_end_reserved=", sum(t, 1:4), " yk_end_payable=", sum(fc[11:14]),
                  join((" yk_end_tier$(k)=$(t(k))" for k in 1:4)), " yk_grass=", st[6], " yk_forest_egg=", st[7], " yk_egg_steer=", st[8],
                  " yk_full_first=", st[9], " yk_full_end=", st[10], " yk_force=", YK_FORCE, " yk_forced=", st[11],
                  join((" yk_ask_$(n)=$(join(st[8 + 4k:11 + 4k], '/')) yk_dec_$(n)=$(join(st[20 + 4k:23 + 4k], '/'))" for (k, n) in enumerate(("select", "egg", "bird")))),
                  " yk_dec_unpayable=", st[36])
end
yk_fin_counts(fin) = (v = zeros(Int, 16); foreach(x -> v[Int(x) + 1] += 1, view(fin, :, 1:2)); v)

@inline yk_bit(m, a) = (b = a - 1; ((b < 64 ? m[1] : b < 128 ? m[2] : m[3]) >> (b & 63)) & 1 == 1)
@inline yk_minus(m, h) = (m[1] & ~h[1], m[2] & ~h[2], m[3] & ~h[3])
@inline yk_meet(m, h) = (m[1] & h[1], m[2] & h[2], m[3] & h[3])
@inline yk_none(m) = (m[1] | m[2] | m[3]) == 0
@inline yk_n(m) = count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3])
@inline yk_act(::Nothing, m, a) = a
@inline yk_act(YK, m, a) = yk_bit(m, a) ? a : yk_first(m)
@inline yk_first(m) = (m[1] != 0 ? trailing_zeros(m[1]) + 1 : m[2] != 0 ? trailing_zeros(m[2]) + 65 : trailing_zeros(m[3]) + 129)

@inline yk_q(c) = c == 289 ? 1 : c == 295 ? 2 : c == 308 ? 3 : 0
@inline function yk_left(S, C, g, p)
    l = 0; ph = gi(S, g, F_PHASE); ep = gi(S, g, F_EPP)
    (ph == PH_END_GAME && ep != p && p == gi(S, g, F_FIRST)) && return 0
    for k in 1:gi(S, g, iNB(p))
        c = gi(S, g, iBCARD(p, k)); q = yk_q(c)
        (q > 0 && cv(C, c, C_POW) == 1) || continue
        (ph == PH_END_GAME && ep == p && (gi(S, g, F_ACTIVATED) >> (k - 1)) & 1 == 1) && continue
        l |= 1 << (q - 1)
    end
    return l
end
@inline function yk_feggs(S, g, p)
    t = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == FOREST && (t += gi(S, g, iBEGG(p, k)))
    end
    return t
end
function yk_place(S, C, g, p, R, left, te, fe, hx, wx, food)
    for q in 1:3
        (left >> (q - 1)) & 1 == 1 || continue
        (q == 3 && fe < 2) && continue
        ed = q == 1 ? 0 : q == 2 ? 1 : 5
        for h in 1:3
            (q != 3 || h == GRASSLAND) || continue
            has_hab(C, R, h) || continue
            pb_top_ok(S, C, g, p, R, h) && return true
            food || continue
            u = cols_used(S, g, p, h) + (h == hx ? wx : 0)
            (u < 5 && te >= max(0, egg_cost(u) - ed)) && return true
            (h == FOREST && is_cassowary(R) && birds_in_hab(S, g, p, FOREST) > 0) && return true
        end
    end
    return false
end
@inline yk_need(C, card, f, j, cr) = j < 0 ? 0 : j > 0 ? Int(f == j) : max(0, cv(C, card, C_FC + f - 1) - (f == 5 ? cr : 0))
@inline function yk_listed(C, card)
    for f in 1:5
        cv(C, card, C_FC + f - 1) > 0 && return true
    end
    return false
end
function yk_pair(S, C, g, p, R, c, sel, fx, crc, crr, jc, jr)
    U = 0; cov = 0; L = 0; l = 0; u = 0; must = 0
    for f in 1:5
        s = (sel ? gi(S, g, iPFS(f)) : 0) + Int(f == fx)
        a = food_avail(S, C, g, p, f) - s
        rc = yk_need(C, c, f, jc, crc); rr = yk_need(C, R, f, jr, crr)
        if c > 0
            t = min(s, rc); rc -= t; l += s - t
        end
        d = max(0, rc + rr - a)
        U += d; cov += min(d, rc); L += max(0, a - rc - rr); u += rc; must += max(0, rc - a)
    end
    n = gi(S, g, iFOOD(p, NECTAR)); rn = yk_need(C, c, 6, jc, 0); wc = yk_need(C, c, 7, jc, 0)
    if sel
        t = min(gi(S, g, iPFS(NECTAR)) + Int(fx == NECTAR), rn); rn -= t; n -= t
    end
    U += rn + yk_need(C, R, 6, jr, 0); cov += rn; u += rn; must += rn; wr = yk_need(C, R, 7, jr, 0)
    for t in 0:u, ns in 0:min(n, u - t)
        k = t + ns; r = wc + 2 * t - l
        (k < must || (r < 0 && ns > 0)) && continue
        r = max(r, 0); m = min(k, cov)
        L + k - m >= r - min(n - ns, wc, r) + 2 * (U - m) + wr && return true
    end
    return false
end
function yk_food(S, C, g, p, R, c, sel, fx, oth, paid)
    crc = (c > 0 && cv(C, c, C_CARDRODENT) == 1) ? clamp(cv(C, c, C_FC + 4) - paid, 0, oth) : 0
    crr = cv(C, R, C_CARDRODENT) == 1 ? min(cv(C, R, C_FC + 4), oth - crc) : 0
    oc = c > 0 && cv(C, c, C_OR) == 1; or = cv(C, R, C_OR) == 1
    c1 = c == 0 || (oc && !yk_listed(C, c)) ? -1 : oc ? 1 : 0
    r1 = or && !yk_listed(C, R) ? -1 : or ? 1 : 0
    for jc in c1:(c1 == 1 ? 5 : c1), jr in r1:(r1 == 1 ? 5 : r1)
        (jc > 0 && cv(C, c, C_FC + jc - 1) == 0) && continue
        (jr > 0 && cv(C, R, C_FC + jr - 1) == 0) && continue
        yk_pair(S, C, g, p, R, c, sel, fx, crc + paid, crr, jc, jr) && return true
    end
    return false
end
yk_pay(S, C, g, p, R, left, fe = yk_feggs(S, g, p)) = yk_place(S, C, g, p, R, left, total_eggs(S, g, p), fe, 0, 0,
                                       yk_food(S, C, g, p, R, 0, false, 0, gi(S, g, iHLEN(p)) - 1, 0))
@inline function yk_tier(C, c)
    c == 318 && return 1, 4
    c == 263 && return 1, 3
    c == 48 && return 1, 2
    c == 103 && return 1, 1
    v = cv(C, c, C_VP)
    if v >= 4
        for x in YK_BONUS
            x == c && return 2, v
        end
    end
    return v >= 7 ? 3 : 4, v
end
function yk_reserve(S, C, g, p, left)
    r4 = gi(S, g, F_ROUND) >= 4; best = -1; bi = 0; bc = 0; bt = 0; bp = false
    for i in 1:min(gi(S, g, iHLEN(p)), 40)
        c = gi(S, g, iHAND(p, i)); t, v = yk_tier(C, c)
        (t < 4 || r4) || continue
        yk_place(S, C, g, p, c, left, 99, 99, 0, 0, true) || continue
        pay = r4 && yk_pay(S, C, g, p, c, left)
        s = (5 - t) * 1_000_000 + (pay ? 100_000 : 0) + v * 1000 + 999 - c
        s > best && (best = s; bi = i; bc = c; bt = t; bp = pay)
    end
    return bi, bc, bt, bp
end

function yk_normal(S, C, g, p, c, h, R, left)
    ns = cols_used(S, g, p, h)
    ns < 5 || return false
    te = total_eggs(S, g, p); fe = yk_feggs(S, g, p); ec = egg_cost(ns)
    te >= ec || return false
    return yk_place(S, C, g, p, R, left, te - ec, fe - max(0, ec - (te - fe)), h, 1 + side_at(C, c, ns),
                    yk_food(S, C, g, p, R, c, false, 0, max(0, gi(S, g, iHLEN(p)) - 2), 0))
end
function yk_top(S, C, g, p, c, h, R, left)
    is_on_top_id(c) || return false
    te = total_eggs(S, g, p); fe = yk_feggs(S, g, p); fd = yk_food(S, C, g, p, R, 0, false, 0, max(0, gi(S, g, iHLEN(p)) - 2), 0)
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h || continue
        e = gi(S, g, iBEGG(p, k))
        yk_place(S, C, g, p, R, left, te - e, fe - (h == FOREST ? e : 0), 0, 0, fd) && return true
    end
    return false
end
@inline yk_cards_ok(S, C, g, p, c) = cv(C, c, C_CARDRODENT) == 0 ||
    food_cost_ok(C, c, gi(S, g, iFOOD(p, 1)), food_avail(S, C, g, p, 2), gi(S, g, iFOOD(p, 3)), gi(S, g, iFOOD(p, 4)), gi(S, g, iFOOD(p, 5)),
                 gi(S, g, iFOOD(p, 6)), min(cv(C, c, C_FC + 4), max(0, gi(S, g, iHLEN(p)) - 2)))
@inline yk_fills(C, c, u) = u < 5 && u + 1 + (SIDE_CHOICE ? 0 : side_at(C, c, u)) >= 5
function yk_other(S, C, g, p, ri, h0, res, R, left)
    for h in 1:3
        (h0 == 0 || h0 == h) || continue
        ns = cols_used(S, g, p, h)
        for k in 1:min(gi(S, g, iHLEN(p)), 40)
            k == ri && continue
            c = gi(S, g, iHAND(p, k))
            (has_hab(C, c, h) && card_playable(S, C, g, p, c, h, ns) && (ri == 0 || yk_cards_ok(S, C, g, p, c) || is_on_top_id(c))) || continue
            ((left & 4) != 0 && h == GRASSLAND && yk_fills(C, c, ns) && !(is_on_top_id(c) && birds_in_hab(S, g, p, h) > 0)) && continue
            (!res || yk_normal(S, C, g, p, c, h, R, left) || yk_top(S, C, g, p, c, h, R, left)) && return true
        end
    end
    return false
end

@inline function yk_pc_has(S, g, key)
    for i in 1:gi(S, g, F_PC_N)
        gi(S, g, iPCK(i)) == key && return true
    end
    return false
end
@inline function yk_coop(S, C, g, p, j)
    v = -1
    total_food_avail(S, C, g, p) > 0 && (v += 1; v == j && return 1)
    total_eggs(S, g, p) > 0 && (v += 1; v == j && return 2)
    gi(S, g, iHLEN(p)) > 0 && (v += 1; v == j && return 3)
    return 0
end
@inline yk_power_phase(ph) = ph == PH_WHITE || ph == PH_BROWN || ph == PH_PINK || ph == PH_END_ROUND || ph == PH_END_GAME
function yk_hide_card(S, C, g, p, m, ri, R, left)
    z = (UInt64(0), UInt64(0), UInt64(0)); h = z
    ph = gi(S, g, F_PHASE); key = gi(S, g, F_PCK); hl = gi(S, g, iHLEN(p))
    if ph == PH_NORMAL
        (yk_bit(m, A_PLAY_BIRD) && !yk_other(S, C, g, p, ri, 0, false, R, left)) && (h = setbit(h, A_PLAY_BIRD))
    elseif ph == PH_HAB_SEL
        bird_first(S, g, p) && return z
        for x in 1:3
            (yk_bit(m, A_HAB_SEL + x - 1) && !yk_other(S, C, g, p, ri, x, false, R, left)) && (h = setbit(h, A_HAB_SEL + x - 1))
        end
    elseif ph == PH_BIRD_SEL
        h = setbit(h, A_BIRD_SEL + ri - 1)
        for k in 1:min(hl, 40)
            yk_cards_ok(S, C, g, p, gi(S, g, iHAND(p, k))) || (h = setbit(h, A_BIRD_SEL + k - 1))
        end
    elseif ph == PH_GF_BONUS || ph == PH_EGG_DISCARD || ph == PH_FOOD_PAY
        h = setbit(h, A_HAND + ri - 1)
    elseif ph == PH_LE_BONUS
        (hl == 1 && total_food_avail(S, C, g, p) == 0) && (h = setbit(h, A_YES))
    elseif yk_power_phase(ph) && (gi(S, g, F_PCP) == 0 || gi(S, g, F_PCP) == p)
        if gi(S, g, F_PCT) == CT_HAND
            if key == K_TEMP_KEEP
                yk_bit(m, A_HAND + ri - 1) || return z
                return yk_minus(m, setbit(z, A_HAND + ri - 1))
            end
            i = ri
            if key == KA_TUCK_CARD_I + 2 && !yk_pc_has(S, g, K_DONE_PFX + KA_TUCK_CARD_I + 1)
                j = pc_find_exact(S, g, KA_TUCK_CARD_I + 1, gi(S, g, F_PCKP), 0)
                if j > 0 && pc_tag(S, g, j) == T_INT
                    t1 = pc_val(S, g, j) + 1
                    ri == t1 && return z
                    ri > t1 && (i = ri - 1)
                end
            end
            h = setbit(h, A_HAND + i - 1)
            if key == K_ADD_BIRD_CARD
                for k in 1:min(hl, 40)
                    yk_cards_ok(S, C, g, p, gi(S, g, iHAND(p, k))) || (h = setbit(h, A_HAND + k - 1))
                end
            end
        elseif key == KA_TUCK_COUNT
            for n in hl:9
                h = setbit(h, A_NUMERIC + n)
            end
        elseif hl == 1
            if key == KA_GIVE_CARD || key == KA_TUCK_CARD || key == KA_PL_DISCARD + 1 || key == KA_PL_DISCARD + 2
                h = setbit(h, A_YES)
            elseif key == KA_HB_CUR[2] || key == KA_HB_O1[2] || key == KA_HB_O2[2]
                h = setbit(setbit(h, A_NUMERIC), A_NUMERIC + 1)
            elseif KE_BIRD0 <= key <= KE_BIRD0 + 4
                for k in 0:14
                    h = setbit(h, A_BOARD + k)
                end
            elseif KA_OPP_RES <= key <= KA_OPP_RES + 1
                for j in 0:2
                    yk_coop(S, C, g, p, j) == 3 && (h = setbit(h, A_NUMERIC + j))
                end
            end
        end
    end
    return h
end

@inline function yk_copy!(X, S, g)
    for f in 1:NF
        @inbounds X.I[g, f] = S.I[g, f]
    end
    for f in 1:NU
        @inbounds X.U[g, f] = S.U[g, f]
    end
    return nothing
end
@noinline function yk_try(S, C, g, p, R, a, X, b = 0)
    yk_copy!(X, S, g)
    apply!(X, C, g, a)
    b > 0 && apply!(X, C, g, b)
    for f in 1:5
        si!(X, g, iFOOD(p, f), min(gi(S, g, iFOOD(p, f)), gi(X, g, iFOOD(p, f))))
    end
    left = yk_left(X, C, g, p)
    left == 0 && return false
    for k in 1:gi(X, g, iHLEN(p))
        gi(X, g, iHAND(p, k)) == R && return yk_pay(X, C, g, p, R, left)
    end
    return false
end
function yk_try2(S, C, g, p, R, a, X)
    yk_try(S, C, g, p, R, a, X) || return false
    (yk_power_phase(gi(X, g, F_PHASE)) && acting_player(X, g) == p) || return true
    m = legal_mask(X, C, g)
    (yk_none(m) || yk_bit(m, A_DECLINE) || yk_bit(m, A_NO)) && return true
    for b in 1:NUM_ACTIONS
        yk_bit(m, b) && yk_try(S, C, g, p, R, a, X, b) && return true
    end
    return false
end
function yk_anyfood(S, C, g, p, R, left)
    gi(S, g, iFOOD(p, NECTAR)) > 0 && return true
    te = total_eggs(S, g, p); fe = yk_feggs(S, g, p); oth = gi(S, g, iHLEN(p)) - 1
    for f in 1:5
        food_avail(S, C, g, p, f) > 0 || continue
        yk_place(S, C, g, p, R, left, te, fe, 0, 0, yk_food(S, C, g, p, R, 0, false, f, oth, 0)) && return true
    end
    return false
end
function yk_anyegg(S, C, g, p, R, left)
    te = total_eggs(S, g, p); fe = yk_feggs(S, g, p)
    te > 0 || return false
    return yk_place(S, C, g, p, R, left, te - 1, te > fe ? fe : fe - 1, 0, 0, yk_food(S, C, g, p, R, 0, false, 0, gi(S, g, iHLEN(p)) - 1, 0))
end
@inline function yk_pbcard(S, g, p)
    i = pc_find_exact(S, g, K_ADD_BIRD_CARD, gi(S, g, F_PCKP), 0)
    (i > 0 && (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL)) || return 0
    v = pc_val(S, g, i)
    return 0 <= v < gi(S, g, iHLEN(p)) ? gi(S, g, iHAND(p, v + 1)) : 0
end
function yk_power_opt(S, C, g, p, key, a, R, left, X)
    pfx1 = key == K_RODENT_CARD_1 || key == K_RODENT_CARD_1 + 1 || key == K_RODENT_CARD_1 + 2 || key == K_REPLACE_Q || key == K_PB_TOP
    ((a == A_DECLINE || a == A_NO) && !pfx1) && return true
    if KA_OPP_RES <= key <= KA_OPP_RES + 1
        t = yk_coop(S, C, g, p, a - A_NUMERIC)
        return t == 1 ? yk_anyfood(S, C, g, p, R, left) : t == 2 ? yk_anyegg(S, C, g, p, R, left) : true
    end
    if key == K_PB_PAY
        (A_FOOD <= a <= A_FOOD + 5) || return true
        c = yk_pbcard(S, g, p)
        c == 0 && return true
        hx = gi(S, g, F_PF_HAB); ns = cols_used(S, g, p, hx)
        return yk_place(S, C, g, p, R, left, total_eggs(S, g, p), yk_feggs(S, g, p), hx, 1 + side_at(C, c, ns),
                        yk_food(S, C, g, p, R, c, true, a - A_FOOD + 1, max(0, gi(S, g, iHLEN(p)) - 2), 0))
    end
    if key == K_ADD_BIRD_CARD
        c = gi(S, g, iHAND(p, a - A_HAND + 1)); pp = gi(S, g, F_PPB_P); pk = gi(S, g, F_PPB_K)
        pc = pp > 0 && pk > 0 ? gi(S, g, iBCARD(pp, pk)) : 0
        anyh = pc == 168 || pc == 243 || pc == 262
        ok = false; bad = false
        for h in 1:3
            has_hab(C, c, h) || continue
            (cols_used(S, g, p, h) < 5 || pb_top_ok(S, C, g, p, c, h)) || continue
            (yk_normal(S, C, g, p, c, h, R, left) || (PB_ON_TOP && yk_top(S, C, g, p, c, h, R, left))) ? (ok = true) : (bad = true)
        end
        (ok && (anyh || !bad)) || return false
    elseif key == K_ADD_BIRD_HAB && A_FOOD + 6 <= a <= A_FOOD + 8
        c = yk_pbcard(S, g, p); h = a - A_FOOD - 5
        (c == 0 || yk_normal(S, C, g, p, c, h, R, left) || (PB_ON_TOP && yk_top(S, C, g, p, c, h, R, left))) || return false
    elseif key == K_PB_TOP
        c = yk_pbcard(S, g, p); h = gi(S, g, F_PF_HAB)
        (c == 0 || (a == A_YES ? yk_top(S, C, g, p, c, h, R, left) : yk_normal(S, C, g, p, c, h, R, left))) || return false
    end
    return yk_try2(S, C, g, p, R, a, X)
end
function yk_hide_res(S, C, g, p, m, ri, R, left, X)
    h = (UInt64(0), UInt64(0), UInt64(0)); ph = gi(S, g, F_PHASE); key = gi(S, g, F_PCK); hl = gi(S, g, iHLEN(p))
    if ph == PH_NORMAL
        (yk_bit(m, A_PLAY_BIRD) && !yk_other(S, C, g, p, ri, 0, true, R, left)) && (h = setbit(h, A_PLAY_BIRD))
        return h
    end
    pw = yk_power_phase(ph)
    (pw || ph == PH_HAB_SEL || ph == PH_BIRD_SEL || ph == PH_SLOT_SEL || ph == PH_FOOD_PAY || ph == PH_LE_BONUS || ph == PH_GF_RESET ||
     ph == PH_DC_RESET || ph == PH_GF_BONUS || ph == PH_EGG_DISCARD || ph == PH_DC_BONUS || ph == PH_EGG_PAY) || return h
    bf = bird_first(S, g, p); hx = gi(S, g, F_PPB_HAB); hi = gi(S, g, F_PPB_HIDX)
    cs = (ph == PH_HAB_SEL || ph == PH_SLOT_SEL) && 0 <= hi < hl ? gi(S, g, iHAND(p, hi + 1)) : 0
    for a in 1:NUM_ACTIONS
        yk_bit(m, a) || continue
        ok = true
        if pw
            ok = yk_power_opt(S, C, g, p, key, a, R, left, X)
        elseif ph == PH_HAB_SEL
            x = a - A_HAB_SEL + 1
            ok = !bf ? yk_other(S, C, g, p, ri, x, true, R, left) :
                 cs == 0 || yk_normal(S, C, g, p, cs, x, R, left) || yk_top(S, C, g, p, cs, x, R, left)
        elseif ph == PH_BIRD_SEL
            c = gi(S, g, iHAND(p, a - A_BIRD_SEL + 1)); ok = false
            for x in 1:3
                (bf || x == hx) || continue
                (has_hab(C, c, x) && card_playable(S, C, g, p, c, x, cols_used(S, g, p, x))) || continue
                (yk_normal(S, C, g, p, c, x, R, left) || yk_top(S, C, g, p, c, x, R, left)) && (ok = true; break)
            end
        elseif ph == PH_SLOT_SEL
            if key == K_ON_TOP
                ok = cs == 0 || (a == A_YES ? yk_top(S, C, g, p, cs, hx, R, left) : yk_normal(S, C, g, p, cs, hx, R, left))
            elseif key == K_ON_TOP_BIRD
                ok = yk_try(S, C, g, p, R, a, X)
            end
        elseif ph == PH_FOOD_PAY
            c = gi(S, g, F_PF_CARD); hd = A_HAND <= a <= A_HAND + 39
            if hd || A_FOOD <= a <= A_FOOD + 5
                ok = yk_food(S, C, g, p, R, c, true, hd ? 0 : a - A_FOOD + 1, max(0, hl - 1 - Int(hd)), rodent_cards_paid(S, g) + Int(hd))
            end
        elseif ph == PH_LE_BONUS
            ok = a != A_YES || hl >= 2 || yk_anyfood(S, C, g, p, R, left)
        elseif (ph == PH_GF_RESET || ph == PH_DC_RESET) && a == A_YES && key != K_RESET_FOOD && RESET_FOOD_CHOICE
            ok = yk_anyfood(S, C, g, p, R, left)
        elseif a != A_NO && a != A_DECLINE
            ok = yk_try(S, C, g, p, R, a, X)
        end
        ok || (h = setbit(h, a))
    end
    return h
end

function yk_steer(S, C, g, p, ri, R, left)
    if ri == 0
        YKEEP_DRAW || return 0
        for h in 1:3
            (cols_used(S, g, p, h) < 5 && ((left & 3) != 0 || h == GRASSLAND)) && return A_DRAW_CARDS
        end
        return 0
    end
    yk_food(S, C, g, p, R, 0, false, 0, gi(S, g, iHLEN(p)) - 1, 0) || return A_GAIN_FOOD
    a12 = (left & 3) != 0 && yk_place(S, C, g, p, R, left & 3, 99, 99, 0, 0, true)
    a3 = (left & 4) != 0 && yk_place(S, C, g, p, R, left & 4, 99, 99, 0, 0, true)
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBEGG(p, k)) < cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) || continue
        (a12 || (a3 && gi(S, g, iBHAB(p, k)) == FOREST)) && return A_LAY_EGGS
    end
    return 0
end

@noinline function yk_fill_try(S, C, g, p, a, X)
    yk_copy!(X, S, g); apply!(X, C, g, a)
    for _ in 1:8
        cols_used(X, g, p, GRASSLAND) >= 5 && return true
        (yk_power_phase(gi(X, g, F_PHASE)) && acting_player(X, g) == p) || return false
        k = gi(X, g, F_PCK); m = legal_mask(X, C, g)
        yk_none(m) && return false
        if k == K_PB_PAY
            c = yk_pbcard(X, g, p)
            return c > 0 && gi(X, g, F_PF_HAB) == GRASSLAND && yk_fills(C, c, cols_used(X, g, p, GRASSLAND))
        elseif k == K_ADD_BIRD_HAB
            b = yk_bit(m, A_FOOD + 6) ? A_FOOD + 6 : yk_bit(m, A_FOOD + 8) ? A_FOOD + 8 : A_FOOD + 7
        elseif k == K_ADD_BIRD_SIDE
            b = A_DECLINE
        elseif k == K_PB_TOP || k == K_PB_TOP_BIRD || k == K_REPLACE_Q || K_ADD_BIRD_EGG0 <= k <= K_ADD_BIRD_EGG0 + 1 ||
               K_RODENT_CARD_1 <= k <= K_RODENT_CARD_1 + 2
            b = yk_first(m)
        else
            return false
        end
        yk_bit(m, b) || return false
        apply!(X, C, g, b)
    end
    return false
end
function yk_hide_grass(S, C, g, p, m, ri, R, left, u, X)
    h = (UInt64(0), UInt64(0), UInt64(0)); ph = gi(S, g, F_PHASE); key = gi(S, g, F_PCK); hl = gi(S, g, iHLEN(p))
    hi = gi(S, g, F_PPB_HIDX); cs = (ph == PH_HAB_SEL || ph == PH_SLOT_SEL) && 0 <= hi < hl ? gi(S, g, iHAND(p, hi + 1)) : 0
    top(c) = is_on_top_id(c) && birds_in_hab(S, g, p, GRASSLAND) > 0
    if ph == PH_NORMAL
        (yk_bit(m, A_PLAY_BIRD) && !yk_other(S, C, g, p, ri, 0, false, R, left) && yk_other(S, C, g, p, ri, 0, false, R, left & 3)) && (h = setbit(h, A_PLAY_BIRD))
    elseif ph == PH_HAB_SEL
        a = A_HAB_SEL + GRASSLAND - 1
        bad = bird_first(S, g, p) ? cs > 0 && yk_fills(C, cs, u) && !top(cs) :
              !yk_other(S, C, g, p, ri, GRASSLAND, false, R, left) && yk_other(S, C, g, p, ri, GRASSLAND, false, R, left & 3)
        (yk_bit(m, a) && bad) && (h = setbit(h, a))
    elseif ph == PH_BIRD_SEL
        bf = bird_first(S, g, p); hx = gi(S, g, F_PPB_HAB)
        for k in 1:min(hl, 40)
            yk_bit(m, A_BIRD_SEL + k - 1) || continue
            c = gi(S, g, iHAND(p, k)); ok = false
            for x in 1:3
                (bf || x == hx) || continue
                (has_hab(C, c, x) && card_playable(S, C, g, p, c, x, cols_used(S, g, p, x))) || continue
                (x != GRASSLAND || !yk_fills(C, c, u) || top(c)) && (ok = true)
            end
            ok || (h = setbit(h, A_BIRD_SEL + k - 1))
        end
    elseif ph == PH_SLOT_SEL && gi(S, g, F_PPB_HAB) == GRASSLAND && cs > 0
        (key == K_ON_TOP && yk_fills(C, cs, u)) && (h = setbit(h, A_DECLINE))
        (key == K_SIDEWAYS && u + 2 >= 5) && (h = setbit(h, A_YES))
    elseif yk_power_phase(ph) && (key == K_ADD_BIRD_CARD || key == K_ADD_BIRD_HAB || key == K_PB_TOP || key == K_ADD_BIRD_SIDE || key == K_TARGET_HAB)
        for a in 1:NUM_ACTIONS
            yk_bit(m, a) || continue
            (a == A_DECLINE && (key == K_ADD_BIRD_CARD || key == K_TARGET_HAB)) && continue
            yk_fill_try(S, C, g, p, a, X) && (h = setbit(h, a))
        end
    end
    return h
end

@noinline yk_egg_after(S, C, g, p, k, a, X) = (yk_copy!(X, S, g); apply!(X, C, g, a); gi(X, g, iBEGG(p, k)))
function yk_hide_egg(S, C, g, p, m, fe, X)
    z = (UInt64(0), UInt64(0), UInt64(0)); good = z; ph = gi(S, g, F_PHASE); key = gi(S, g, F_PCK); pw = yk_power_phase(ph)
    (ph == PH_EGG_PLACE || (pw && gi(S, g, F_PCT) == CT_BOARD && key != K_COPY_BIRD && key != K_REPEAT_BIRD && key != K_SEL_TEAL && key != K_SEL_YELLOW)) || return z
    tl = pw && KA_TAILOR_I + 1 <= key <= KA_TAILOR_I + 15
    if tl
        for i in KA_TAILOR_I + 1:key - 1
            j = pc_find_exact(S, g, i, gi(S, g, F_PCKP), 0)
            (j > 0 && pc_tag(S, g, j) == T_INT && gi(S, g, iBHAB(p, pc_val(S, g, j) + 1)) == FOREST) && (fe += 1)
        end
        fe < 2 || return z
    end
    for k in 1:gi(S, g, iNB(p))
        a = A_BOARD + k - 1
        (yk_bit(m, a) && gi(S, g, iBHAB(p, k)) == FOREST) || continue
        if pw && !tl
            b = yk_minus(m, setbit(z, a))
            yk_none(b) && return z
            yk_egg_after(S, C, g, p, k, a, X) > yk_egg_after(S, C, g, p, k, yk_first(b), X) || continue
        elseif tl
            gi(S, g, iBEGG(p, k)) < cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) || continue
        end
        good = setbit(good, a)
    end
    return yk_none(good) ? z : yk_minus(m, good)
end

@inline function yk_own(S, g, p)
    gi(S, g, F_PHASE) == PH_END_GAME || return 0, 0
    key = gi(S, g, F_PCK)
    key == K_SEL_YELLOW && return 1, 0
    (gi(S, g, F_PPB_P) == p && gi(S, g, F_PPB_K) > 0 && gi(S, g, F_PCKP) == 0) || return 0, 0
    q = yk_q(gi(S, g, iBCARD(p, gi(S, g, F_PPB_K))))
    q == 0 && return 0, 0
    (q == 3 && (key == KO_EGG_BIRD1 || key == KO_EGG_BIRD2)) && return 2, q
    return key == K_ADD_BIRD_CARD ? (3, q) : (0, 0)
end
function yk_best(S, C, g, p, k, q, left, m)
    l = k == 1 ? left : 1 << (q - 1); fe = (k == 3 && q == 3) ? 99 : yk_feggs(S, g, p); best = -1; bi = 0; bc = 0; bt = 0
    l == 0 && return 0, 0, 0
    for i in 1:min(gi(S, g, iHLEN(p)), 40)
        (k != 3 || yk_bit(m, A_HAND + i - 1)) || continue
        c = gi(S, g, iHAND(p, i))
        yk_pay(S, C, g, p, c, l, fe) || continue
        t, v = yk_tier(C, c); s = (5 - t) * 1_000_000 + v * 1000 + 999 - c
        s > best && (best = s; bi = i; bc = c; bt = t)
    end
    return bi, bc, bt
end
function yk_force(S, C, g, p, m, k, q, left, YK)
    i, R, t = yk_best(S, C, g, p, k, q, left, m)
    (i > 0 && t <= YK_FORCE) || return m
    if k > 1 && left != 0
        _, R2, t2, pay2 = yk_reserve(S, C, g, p, left)
        (pay2 && R2 != R && t2 < t) && return m
    end
    z = (UInt64(0), UInt64(0), UInt64(0))
    r = k == 3 ? setbit(z, A_HAND + i - 1) : yk_minus(m, setbit(z, A_DECLINE))
    (yk_none(r) || r == m) && return m
    yk_inc!(YK.st, 11)
    return r
end
@inline yk_note!(S, C, g, a, ::Nothing) = nothing
@inline function yk_note!(S, C, g, a, YK)
    gi(S, g, F_PHASE) == PH_END_GAME || return nothing
    p = acting_player(S, g); k, q = yk_own(S, g, p); left = yk_left(S, C, g, p)
    (k > 1 || (k == 1 && left != 0)) && yk_count!(S, C, g, p, a, k, q, left, YK)
    return nothing
end
@noinline function yk_count!(S, C, g, p, a, k, q, left, YK)
    _, _, t = yk_best(S, C, g, p, k, q, left, legal_mask(S, C, g))
    if t > 0
        yk_inc!(YK.st, 7 + 4k + t); a == A_DECLINE && yk_inc!(YK.st, 19 + 4k + t)
    elseif a == A_DECLINE
        yk_inc!(YK.st, 36)
    end
    return nothing
end

yd_make(G, gpu = true) = (z = gpu ? CUDA.zeros : zeros; (a = (z(Int16, G, NF), z(Int16, G, NF)), e = z(Int16, G, NF), on = z(Int8, G, 3), q = z(Int16, G, 2, 3)))
@inline yd_latch!(S, g, ::Nothing) = nothing
@inline function yd_latch!(S, g, D)
    gi(S, g, F_ROUND) >= 4 && gi(S, g, F_OVER) == 0 || return nothing
    ph = gi(S, g, F_PHASE); p = acting_player(S, g)
    if ph == PH_END_GAME
        (@inbounds D.on[g, 3]) == 0 && yd_copy!(D.e, D.on, S, g, 3)
    elseif ph != PH_END_ROUND && (@inbounds D.on[g, p]) == 0
        yd_copy!(p == 1 ? D.a[1] : D.a[2], D.on, S, g, p)
    end
    return nothing
end
@noinline function yd_copy!(B, on, S, g, i)
    for f in 1:NF
        @inbounds B[g, f] = S.I[g, f]
    end
    @inbounds on[g, i] = Int8(1)
    return nothing
end
@inline yd_about(S, C, g, p, k, q) = k == 1 ? yk_left(S, C, g, p) : 1 << (q - 1)
@inline yd_offer!(S, C, g, m, ::Nothing) = nothing
@inline function yd_offer!(S, C, g, m, D)
    gi(S, g, F_PHASE) == PH_END_GAME || return nothing
    p = acting_player(S, g); k, q = yk_own(S, g, p)
    (k > 0 && yk_bit(m, A_DECLINE)) || return nothing
    l = yd_about(S, C, g, p, k, q)
    for x in 1:3
        (l >> (x - 1)) & 1 == 1 && (@inbounds D.q[g, p, x] |= Int16(1))
    end
    return nothing
end
@inline yd_note!(S, C, g, a, ::Nothing) = nothing
@inline function yd_note!(S, C, g, a, D)
    (a == A_DECLINE && gi(S, g, F_PHASE) == PH_END_GAME) || return nothing
    p = acting_player(S, g); k, q = yk_own(S, g, p)
    k > 0 || return nothing
    l = yd_about(S, C, g, p, k, q)
    for x in 1:3
        (l >> (x - 1)) & 1 == 1 && (@inbounds D.q[g, p, x] = Int16(1 + 256 * k))
    end
    return nothing
end

@inline function yk_cut(YK, m, h, i)
    h = yk_meet(m, h)
    yk_none(h) && return m
    r = yk_minus(m, h)
    yk_none(r) && (yk_inc!(YK.st, 5); return m)
    yk_inc!(YK.st, i)
    return r
end
@inline yk_mask(S, C, g, m, ::Nothing) = m
@inline function yk_mask(S, C, g, m, YK)
    (yk_none(m) || gi(S, g, F_PHASE) == PH_SETUP) && return m
    p = acting_player(S, g); left = yk_left(S, C, g, p)
    left == 0 && yk_own(S, g, p)[1] < 2 && return m
    return yk_filter(S, C, g, m, YK, p, left)
end
@noinline function yk_filter(S, C, g, m, YK, p, left)
    ph = gi(S, g, F_PHASE); k, q = yk_own(S, g, p)
    left == 0 && return yk_force(S, C, g, p, m, k, q, left, YK)
    ri, R, t, pay = yk_reserve(S, C, g, p, left)
    if (left & 4) != 0
        u = cols_used(S, g, p, GRASSLAND); fe = yk_feggs(S, g, p)
        if (@inbounds YK.fin[g, p + 2]) == 0
            @inbounds YK.fin[g, p + 2] = Int8(u < 5 ? 1 : 2)
            u < 5 || yk_inc!(YK.st, 9)
        end
        (3 <= u <= 4 && (ph != PH_END_GAME || fe >= 2)) && (m = yk_cut(YK, m, yk_hide_grass(S, C, g, p, m, ri, R, left, u, YK.X), 6))
        (u < 5 && fe < 2 && gi(S, g, F_ROUND) >= 4) && (m = yk_cut(YK, m, yk_hide_egg(S, C, g, p, m, fe, YK.X), 7))
        (k == 1 && u >= 5 && (@inbounds YK.fin[g, p]) == 0) && yk_inc!(YK.st, 10)
    end
    if k == 1
        yk_inc!(YK.st, 1)
        (@inbounds YK.fin[g, p]) == 0 && (@inbounds YK.fin[g, p] = Int8(1 + t + (pay ? 8 : 0)))
    end
    k > 0 && return yk_force(S, C, g, p, m, k, q, left, YK)
    if ph == PH_END_GAME && gi(S, g, F_PPB_P) == p && gi(S, g, F_PPB_K) > 0
        yk_q(gi(S, g, iBCARD(p, gi(S, g, F_PPB_K)))) > 0 && return m
    end
    yk_inc!(YK.st, 1)
    ri > 0 && (m = yk_cut(YK, m, yk_hide_card(S, C, g, p, m, ri, R, left), 2))
    gi(S, g, F_ROUND) >= 4 || return m
    if ri > 0 && pay
        yk_n(m) == 1 && return m
        m = yk_cut(YK, m, yk_hide_res(S, C, g, p, m, ri, R, left, YK.X), 3)
    elseif ph == PH_NORMAL
        a = yk_steer(S, C, g, p, ri, R, left)
        if a > 0 && yk_bit(m, a) && yk_n(m) > 1
            m = setbit((UInt64(0), UInt64(0), UInt64(0)), a); yk_inc!(YK.st, 4)
            (a == A_LAY_EGGS && (left & 4) != 0 && yk_feggs(S, g, p) < 2) && yk_inc!(YK.st, 8)
        end
    end
    return m
end
