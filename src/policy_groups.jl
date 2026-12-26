@inline tq(W, g, i) = xg(W, g, X_TMP + i)
@inline tqi(W, g, i) = unsafe_trunc(Int, xg(W, g, X_TMP + i))
@inline tq!(W, g, i, v) = xs!(W, g, X_TMP + i, Float32(v))
@inline tqadd!(W, g, i, v) = xs!(W, g, X_TMP + i, xg(W, g, X_TMP + i) + Float32(v))
@inline ox!(W, g, j, v) = xs!(W, g, X_OPT + j, v)

const Q_COLS = 0; const Q_NB = 3; const Q_BROWN = 6
const Q_YLD = 9
const Q_EGGS = 28; const Q_ROOM = 29; const Q_FOOD = 30; const Q_NECT = 31; const Q_HAND = 32; const Q_CUBES = 33
const Q_DICE = 34; const Q_TRAY = 35; const Q_MISS = 36; const Q_NPLAY = 37; const Q_MINCOST = 38; const Q_NHAB = 39
const Q_BEST = 39; const Q_MEAN = 45; const Q_ONLY = 51
const Q_HBEST = 54
const Q_HMEAN = 72
const Q_HVP = 90; const Q_HBROWN = 93; const Q_GKIND = 96; const Q_GOWN = 99; const Q_GOPP = 102; const Q_HCNT = 105
const Q_END = 108
const QG_A = 108
const QG_NEED = 114; const QG_TOT = 120; const QG_WILD = 127
const QG_OPINK = 127
const QG_PPINK = 136
const QG_GFUN = 146; const QG_GBASE = 147
const QG_COLS = 147; const QG_NB = 150; const QG_EGGS = 154
const QG_GAIN = 154; const QG_LOSE = 160
const QG_ND = 166
const QG_GN = 172
const QG_GFT = 179
const QG_SETUP = 180
const QG_JOK = 181
QG_JOK <= NTMP || error("policy_groups.jl: the tmp block needs $(QG_JOK) columns, NTMP is $(NTMP)")

for (tb, names) in (("shared", KEYS_SHARED), ("base", KEYS_BASE), ("eur", KEYS_EUR), ("oce", KEYS_OCE), ("asia", KEYS_ASIA)), nm in names
    (endswith(nm, "additional_bird_habitat") && !(tb == "shared" && nm == "additional_bird_habitat")) &&
        error("policy_groups.jl: key $(nm) of table $(tb) ends with additional_bird_habitat")
end
KEYS_SHARED[K_ADD_BIRD_HAB - KB_SHARED] == "additional_bird_habitat" || error("policy_groups.jl: K_ADD_BIRD_HAB")
KEYS_SHARED[K_ADD_BIRD_CARD - KB_SHARED] == "additional_bird_card" || error("policy_groups.jl: K_ADD_BIRD_CARD")

@inline function fp_play_kind(S, C, g, p, card, h, cols, nb)
    (has_hab(C, card, h) && !raven_barred(S, g, card)) || return 0
    (cols + 1 + cv(C, card, C_SIDE) <= 5 && can_afford_bird(S, C, g, p, card, cols)) && return 1
    (h == FOREST && cass_replace_ok(S, C, g, p, card)) && return 1
    return (is_on_top_id(card) && nb > 0) ? 2 : 0
end
@inline fp_is_brown(C, card) = cv(C, card, C_COLOR) == COL_BROWN && cv(C, card, C_POW) == 1
@inline function fp_cgroup(P, card, i)
    i == 1 || return pfv(P, card, 29 + i)
    f = 0f0
    for j in 24:30
        f += pfv(P, card, j)
    end
    return f
end
@inline fp_scored(S, g, r) = r < gi(S, g, F_ROUND) || (r == gi(S, g, F_ROUND) && gi(S, g, F_PHASE) == PH_END_GAME)
@inline function fp_face_mask(face)
    m = 1 << (face_food1(face) - 1)
    f2 = face_food2(face)
    f2 != 0 && (m |= 1 << (f2 - 1))
    return m
end

function fp_bonus_count(S, C, g, p, b)
    nb = gi(S, g, iNB(p))
    if b <= 22
        n = 0
        for k in 1:nb
            c = gi(S, g, iBCARD(p, k))
            (cv(C, c, C_ELIG) >> (b - 1)) & 1 == 1 && (n += fan_bw(S, g, c, b))
        end
        return n
    elseif b == 23
        n = 0
        for k in 1:nb
            el = cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM)
            (el > 0 && gi(S, g, iBEGG(p, k)) >= el) && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n
    elseif b == 24
        n = 0
        for k in 1:nb
            gi(S, g, iBEGG(p, k)) > 3 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n
    elseif b == 25
        return tucked_birds(S, g, p)
    elseif b == 26
        n = 0
        for k in 1:nb
            gi(S, g, iBEGG(p, k)) > 0 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n
    elseif b == 27
        t = 0
        for k in 1:nb
            t += gi(S, g, iBCF(p, k, 5)) + gi(S, g, iBCF(p, k, 3))
        end
        return t
    elseif b <= 30
        h = b - 27
        types = 0; wild = 0
        for k in 1:nb
            gi(S, g, iBHAB(p, k)) == h || continue
            nt = cv(C, gi(S, g, iBCARD(p, k)), C_NEST)
            nt == NEST_WILD ? (wild += 1) : nt != NEST_NONE && (types |= 1 << (nt - 1))
        end
        return count_ones(types) + wild
    elseif b == 31
        return bonus_score(S, C, g, p, b) ÷ 3
    elseif b == 32 || b == 33
        return bonus_score(S, C, g, p, b) ÷ 2
    elseif b <= 36
        return longest_monotone(S, C, g, p, b - 33, true)
    elseif b <= 39
        return longest_monotone(S, C, g, p, b - 36, false)
    elseif b == 40
        cb = 0; cg = 0; cp = 0; cc = 0; wild = 0
        for k in 1:nb
            nt = cv(C, gi(S, g, iBCARD(p, k)), C_NEST)
            nt == NEST_WILD ? (wild += 1) : nt == NEST_BOWL ? (cb += 1) : nt == NEST_GROUND ? (cg += 1) :
                nt == NEST_PLATFORM ? (cp += 1) : nt == NEST_CAVITY ? (cc += 1) : nothing
        end
        sets = 0
        for _ in 1:64
            gaps = (cb == 0) + (cg == 0) + (cp == 0) + (cc == 0)
            gaps > wild && break
            cb > 0 ? (cb -= 1) : (wild -= 1)
            cg > 0 ? (cg -= 1) : (wild -= 1)
            cp > 0 ? (cp -= 1) : (wild -= 1)
            cc > 0 ? (cc -= 1) : (wild -= 1)
            sets += 1
        end
        return sets
    elseif b == 41
        return bonus_score(S, C, g, p, b)
    elseif b == 42
        return gi(S, g, iHLEN(p))
    elseif b == 43
        return total_food(S, g, p)
    end
    return 0
end

function fp_short_run(S, C, g, p, h, use_wing)
    v1 = 0; v2 = 0; v3 = 0; v4 = 0; v5 = 0; occ = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h || continue
        col = run_position(S, g, p, k, h)
        c = gi(S, g, iBCARD(p, k))
        val = use_wing ? cv(C, c, C_WING) : cv(C, c, C_VP)
        col == 1 ? (v1 = val) : col == 2 ? (v2 = val) : col == 3 ? (v3 = val) : col == 4 ? (v4 = val) : (v5 = val)
        occ |= 1 << (col - 1)
    end
    occ == 0 && return 0
    vals = (v1, v2, v3, v4, v5)
    for c in 1:4
        ((occ >> (c - 1)) & 3) == 3 || continue
        (use_wing || (@inbounds vals[c]) != (@inbounds vals[c + 1])) && return 2
    end
    return 1
end

function fp_optin!(S, C, P, W, g, p, o)
    for i in 1:Q_END
        tq!(W, g, i, 0f0)
    end
    eggs = 0; room = 0
    for k in 1:gi(S, g, iNB(p))
        c = gi(S, g, iBCARD(p, k)); h = gi(S, g, iBHAB(p, k)); e = gi(S, g, iBEGG(p, k))
        tqadd!(W, g, Q_COLS + h, 1 + gi(S, g, iBSIDE(p, k))); tqadd!(W, g, Q_NB + h, 1)
        eggs += e; room += cv(C, c, C_EGGLIM) - e
        fp_is_brown(C, c) && tqadd!(W, g, Q_BROWN + h, 1)
        for i in 1:6
            tqadd!(W, g, Q_YLD + 6 * (h - 1) + i, fp_cgroup(P, c, i))
        end
    end
    hs = gi(S, g, iHLEN(p))
    tq!(W, g, Q_EGGS, eggs); tq!(W, g, Q_ROOM, room); tq!(W, g, Q_FOOD, total_food(S, g, p))
    tq!(W, g, Q_NECT, gi(S, g, iFOOD(p, NECTAR))); tq!(W, g, Q_HAND, hs); tq!(W, g, Q_CUBES, gi(S, g, iCUBES(p)))
    tq!(W, g, Q_DICE, gi(S, g, F_DICE_N))
    nt = 0
    for i in 1:3
        gi(S, g, iTRAY(i)) != 0 && (nt += 1)
    end
    tq!(W, g, Q_TRAY, nt)
    c1 = tqi(W, g, Q_COLS + 1); c2 = tqi(W, g, Q_COLS + 2); c3 = tqi(W, g, Q_COLS + 3)
    n1 = tqi(W, g, Q_NB + 1); n2 = tqi(W, g, Q_NB + 2); n3 = tqi(W, g, Q_NB + 3)
    nplay = 0; mincost = -1; missm = 0
    for k in 1:hs
        c = hand_card(S, g, p, k)
        k1 = fp_play_kind(S, C, g, p, c, 1, c1, n1); k2 = fp_play_kind(S, C, g, p, c, 2, c2, n2); k3 = fp_play_kind(S, C, g, p, c, 3, c3, n3)
        np = (k1 > 0) + (k2 > 0) + (k3 > 0)
        if np > 0
            nplay += 1
            for i in 1:6
                gv = fp_cgroup(P, c, i); i == 6 && (gv = gv / 3f0)
                tq!(W, g, Q_BEST + i, max(tq(W, g, Q_BEST + i), gv)); tqadd!(W, g, Q_MEAN + i, gv)
            end
            vp = Float32(cv(C, c, C_VP)) / 9f0; br = fp_is_brown(C, c)
            for h in 1:3
                kk = h == 1 ? k1 : h == 2 ? k2 : k3
                kk > 0 || continue
                cost = kk == 1 ? egg_cost(h == 1 ? c1 : h == 2 ? c2 : c3) : 0
                (mincost < 0 || cost < mincost) && (mincost = cost)
                hc = tqi(W, g, Q_HCNT + h) + 1
                tq!(W, g, Q_HCNT + h, hc)
                np == 1 && tqadd!(W, g, Q_ONLY + h, 1)
                for i in 1:6
                    gv = fp_cgroup(P, c, i); i == 6 && (gv = gv / 3f0)
                    q = 6 * (h - 1) + i
                    tq!(W, g, Q_HBEST + q, max(tq(W, g, Q_HBEST + q), gv)); tqadd!(W, g, Q_HMEAN + q, gv)
                end
                if hc == 1 || vp > tq(W, g, Q_HVP + h)
                    tq!(W, g, Q_HVP + h, vp); tq!(W, g, Q_HBROWN + h, br ? 1f0 : 0f0)
                elseif vp == tq(W, g, Q_HVP + h)
                    br && tq!(W, g, Q_HBROWN + h, 1f0)
                end
            end
        end
        if !can_afford_bird(S, C, g, p, c, 0)
            for i in 1:6
                cv(C, c, C_FC + i - 1) - (i == 5 ? rodent_credit(S, C, g, p, c) : 0) > food_avail(S, C, g, p, i, 0, MD_PLAY) &&
                    (missm |= 1 << (i - 1))
            end
        end
    end
    tq!(W, g, Q_NPLAY, nplay); tq!(W, g, Q_MINCOST, max(mincost, 0))
    tq!(W, g, Q_NHAB, (tqi(W, g, Q_HCNT + 1) > 0) + (tqi(W, g, Q_HCNT + 2) > 0) + (tqi(W, g, Q_HCNT + 3) > 0))
    if nplay > 0
        for i in 1:6
            tq!(W, g, Q_MEAN + i, tq(W, g, Q_MEAN + i) / Float32(nplay))
        end
    end
    for h in 1:3
        hc = tqi(W, g, Q_HCNT + h)
        hc > 0 || continue
        for i in 1:6
            q = Q_HMEAN + 6 * (h - 1) + i
            tq!(W, g, q, tq(W, g, q) / Float32(hc))
        end
    end
    miss = 0
    for i in 1:6
        ((missm >> (i - 1)) & 1 == 1 && feeder_has(S, g, i)) && (miss += 1)
    end
    tq!(W, g, Q_MISS, miss)
    r = gi(S, g, F_ROUND)
    if 1 <= r <= 4
        id = gi(S, g, iGOAL(r)); side = gi(S, g, iGSIDE(r))
        h = id == 9 ? FOREST : id == 14 ? GRASSLAND : id == 12 ? WETLAND : 0
        if h > 0
            n = side == 1 ? 5f0 : 10f0
            tq!(W, g, Q_GKIND + h, side == 1 ? 1f0 : 2f0)
            tq!(W, g, Q_GOWN + h, Float32(evaluate_goal(S, C, g, p, id, side)) / n)
            tq!(W, g, Q_GOPP + h, Float32(evaluate_goal(S, C, g, o, id, side)) / n)
        end
    end
    return nothing
end

function fp_opt_main_in!(Wo, Wt, g, a)
    for j in 13:48
        ox!(Wo, g, j, 0f0)
    end
    if a >= 2
        h = a - 1
        c = tqi(Wt, g, Q_COLS + h)
        y = oc_gain(c)
        hand = tqi(Wt, g, Q_HAND); food = tqi(Wt, g, Q_FOOD); eggs = tqi(Wt, g, Q_EGGS)
        off = 0; pay = 0; rs = false; rp = false
        if h == 1
            off = oc_discard(c) ? 1 : 0; pay = min(off, hand)
            rs = oc_reset(c); rp = rs && food > 0 && tqi(Wt, g, Q_DICE) > 0
        elseif h == 2
            off = oc_max_discard_eggs(c); pay = min(off, hand + food)
        else
            off = oc_discard(c) ? 1 : 0; pay = (tqi(Wt, g, Q_NECT) > 0 || eggs > 0) ? off : 0
            rs = oc_reset(c); rp = rs && food > 0
        end
        ox!(Wo, g, 13, Float32(y) / 4f0); ox!(Wo, g, 14, Float32(off) / 2f0); ox!(Wo, g, 15, Float32(pay) / 2f0)
        ox!(Wo, g, 16, rs ? 1f0 : 0f0); ox!(Wo, g, 17, rp ? 1f0 : 0f0)
        ox!(Wo, g, 18, tq(Wt, g, Q_BROWN + h) / 5f0)
        for j in 1:6
            ox!(Wo, g, 18 + j, tq(Wt, g, Q_YLD + 6 * (h - 1) + j) / 5f0)
        end
        ox!(Wo, g, 25, tq(Wt, g, Q_NB + h) / 5f0)
        if a == 3
            room = tqi(Wt, g, Q_ROOM)
            ox!(Wo, g, 26, Float32(room) / 15f0); ox!(Wo, g, 27, Float32(min(y, room)) / 4f0)
        elseif a == 2
            ox!(Wo, g, 28, tq(Wt, g, Q_DICE) / 5f0); ox!(Wo, g, 29, tq(Wt, g, Q_MISS) / 6f0)
        else
            ox!(Wo, g, 30, Float32(hand) / 20f0); ox!(Wo, g, 31, tq(Wt, g, Q_TRAY) / 3f0)
        end
    else
        ox!(Wo, g, 32, tq(Wt, g, Q_NPLAY) / 20f0); ox!(Wo, g, 33, tq(Wt, g, Q_MINCOST) / 2f0)
        ox!(Wo, g, 34, tq(Wt, g, Q_EGGS) / 10f0)
        for j in 1:6
            ox!(Wo, g, 34 + j, tq(Wt, g, Q_BEST + j)); ox!(Wo, g, 40 + j, tq(Wt, g, Q_MEAN + j))
        end
        ox!(Wo, g, 47, tq(Wt, g, Q_NHAB) / 3f0)
    end
    ox!(Wo, g, 48, tq(Wt, g, Q_CUBES) / 8f0)
    return nothing
end

function fp_opt_hab_in!(Wo, Wt, g, h)
    c = tqi(Wt, g, Q_COLS + h)
    full = c >= 5
    cost = full ? 0 : egg_cost(c)
    ox!(Wo, g, 11, Float32(cost) / 2f0)
    ox!(Wo, g, 12, (!full && tqi(Wt, g, Q_EGGS) >= cost) ? 1f0 : 0f0); ox!(Wo, g, 13, full ? 1f0 : 0f0)
    ox!(Wo, g, 14, Float32(oc_gain(c)) / 4f0); ox!(Wo, g, 15, Float32(oc_gain(c + 1)) / 4f0)
    ox!(Wo, g, 16, tq(Wt, g, Q_BROWN + h) / 5f0)
    for j in 1:6
        ox!(Wo, g, 16 + j, tq(Wt, g, Q_YLD + 6 * (h - 1) + j) / 5f0)
    end
    ox!(Wo, g, 23, tq(Wt, g, Q_ONLY + h) / 5f0)
    for j in 1:6
        ox!(Wo, g, 23 + j, tq(Wt, g, Q_HBEST + 6 * (h - 1) + j)); ox!(Wo, g, 29 + j, tq(Wt, g, Q_HMEAN + 6 * (h - 1) + j))
    end
    ox!(Wo, g, 36, tq(Wt, g, Q_HVP + h)); ox!(Wo, g, 37, tq(Wt, g, Q_HBROWN + h))
    k = tqi(Wt, g, Q_GKIND + h)
    ox!(Wo, g, 38, k == 1 ? 1f0 : 0f0); ox!(Wo, g, 39, k == 2 ? 1f0 : 0f0)
    ox!(Wo, g, 40, tq(Wt, g, Q_GOWN + h)); ox!(Wo, g, 41, tq(Wt, g, Q_GOPP + h))
    return nothing
end

const FP_PINK_PT = (PT_PLAY_FOREST, PT_PLAY_GRASSLAND, PT_PLAY_WETLAND, PT_GAIN_FOOD, PT_RODENT, PT_LAY_EGGS, PT_TUCK, PT_PREDATOR, PT_NECTAR)

function fp_pink_count!(S, C, W, g, q, base)
    for k in 1:9
        tq!(W, g, base + k, 0f0)
    end
    for b in 1:gi(S, g, iNB(q))
        c = gi(S, g, iBCARD(q, b))
        m = cv(C, c, C_PTRIG)
        (cv(C, c, C_COLOR) == COL_PINK && m != 0 && cv(C, c, C_POW) == 1) || continue
        for k in 1:9
            (m >> (@inbounds(FP_PINK_PT[k]) - 1)) & 1 == 1 && tqadd!(W, g, base + k, 1)
        end
    end
    return nothing
end

@inline function fp_grp_card(S, g, p, setup, kc, nk, j)
    setup || return hand_card(S, g, p, j)
    d = (kc >> (3 * (nk - j))) & 7
    return (1 <= d <= gi(S, g, iHLEN(p))) ? hand_card(S, g, p, d) : 0
end
@inline function fp_food_ok(C, W, g, card, t, d)
    return food_cost_ok(C, card, tqi(W, g, QG_A + 1) + (t == 1 ? d : 0), tqi(W, g, QG_A + 2) + (t == 2 ? d : 0),
                        tqi(W, g, QG_A + 3) + (t == 3 ? d : 0), tqi(W, g, QG_A + 4) + (t == 4 ? d : 0),
                        tqi(W, g, QG_A + 5) + (t == 5 ? d : 0), tqi(W, g, QG_A + 6) + (t == 6 ? d : 0),
                        0, FANPACKS ? tqi(W, g, QG_JOK) : 0)
end
@inline function fp_cost_mask(C, card)
    m = 0
    for t in 1:6
        cv(C, card, C_FC + t - 1) > 0 && (m |= 1 << (t - 1))
    end
    return m
end
@inline function fp_gain_mask(C, W, g, card)
    fp_food_ok(C, W, g, card, 0, 0) && return 0
    m = 0
    for t in 1:6
        fp_food_ok(C, W, g, card, t, 1) && (m |= 1 << (t - 1))
    end
    return m
end
@inline function fp_feeder_mask(S, g)
    nd = gi(S, g, F_DICE_N)
    nd == 0 && return 63
    m = 0
    for k in 1:nd
        m |= fp_face_mask(gi(S, g, iDICE(k)))
    end
    return m
end

function fp_grp_prep!(S, C, P, W, g, p, o, food)
    setup = gi(S, g, F_PHASE) == PH_SETUP
    tq!(W, g, QG_SETUP, setup ? 1f0 : 0f0)
    for i in QG_A + 1:QG_WILD
        tq!(W, g, i, 0f0)
    end
    kc = gi(S, g, F_SETUP_KC); nk = digits_count(kc)
    if setup
        tq!(W, g, QG_A + 6, 1f0)
        kf = gi(S, g, F_SETUP_KF)
        for _ in 1:6
            kf == 0 && break
            f = kf % 8
            (1 <= f <= 6) && tqadd!(W, g, QG_A + f, 1)
            kf ÷= 8
        end
    else
        for t in 1:6
            tq!(W, g, QG_A + t, max(food_avail(S, C, g, p, t, 0, MD_PLAY) - gi(S, g, iPFS(t)), 0))
        end
    end
    FANPACKS && tq!(W, g, QG_JOK, setup ? 0 : max(jokers_left(S, C, g, p), 0))
    n = setup ? nk : gi(S, g, iHLEN(p))
    wild = 0
    for j in 1:n
        c = fp_grp_card(S, g, p, setup, kc, nk, j)
        c == 0 && continue
        isor = cv(C, c, C_OR) == 1
        for t in 1:6
            ct = cv(C, c, C_FC + t - 1)
            ct > 0 || continue
            tqadd!(W, g, QG_NEED + t, 1)
            isor || tqadd!(W, g, QG_TOT + t, ct)
        end
        wild += cv(C, c, C_FC + 6)
    end
    tq!(W, g, QG_WILD, wild)
    fp_pink_count!(S, C, W, g, o, QG_OPINK); fp_pink_count!(S, C, W, g, p, QG_PPINK)
    r = gi(S, g, F_ROUND)
    if 1 <= r <= 4 && !fp_scored(S, g, r)
        tq!(W, g, QG_GFUN, 1f0)
        tq!(W, g, QG_GBASE, evaluate_goal(S, C, g, p, gi(S, g, iGOAL(r)), gi(S, g, iGSIDE(r))))
    else
        tq!(W, g, QG_GFUN, 0f0); tq!(W, g, QG_GBASE, 0f0)
    end
    for h in 1:3
        tq!(W, g, QG_COLS + h, 0f0); tq!(W, g, QG_NB + h, 0f0)
    end
    eggs = 0
    for k in 1:gi(S, g, iNB(p))
        h = gi(S, g, iBHAB(p, k))
        tqadd!(W, g, QG_COLS + h, 1 + gi(S, g, iBSIDE(p, k))); tqadd!(W, g, QG_NB + h, 1)
        eggs += gi(S, g, iBEGG(p, k))
    end
    tq!(W, g, QG_EGGS, eggs)
    food || return nothing
    for i in QG_GAIN + 1:QG_GFT
        tq!(W, g, i, 0f0)
    end
    fm = gi(S, g, F_PHASE) == PH_GF_BONUS ? fp_feeder_mask(S, g) : 0
    for j in 1:n
        c = fp_grp_card(S, g, p, setup, kc, nk, j)
        c == 0 && continue
        nm = fp_cost_mask(C, c)
        cm = 0
        if fp_food_ok(C, W, g, c, 0, 0)
            for t in 1:6
                (tqi(W, g, QG_A + t) > 0 && !fp_food_ok(C, W, g, c, t, -1)) && tqadd!(W, g, QG_LOSE + t, 1)
            end
        else
            for t in 1:6
                if fp_food_ok(C, W, g, c, t, 1)
                    cm |= 1 << (t - 1); tqadd!(W, g, QG_GAIN + t, 1)
                end
            end
        end
        for f in 1:6
            tm = fp_face_mask(f)
            (nm & tm) != 0 && tqadd!(W, g, QG_ND + f, 1)
            (cm & tm) != 0 && tqadd!(W, g, QG_GN + f, 1)
        end
        (cm & fm) != 0 && tqadd!(W, g, QG_GFT, 1)
    end
    return nothing
end

@inline function fp_grp_traits!(C, P, Wc, g, o1, oh, card)
    for t in 1:19
        cxadd!(Wc, g, o1 + t, pfv(P, card, 45 + t))
    end
    cxadd!(Wc, g, o1 + 20, pfv(P, card, 18)); cxadd!(Wc, g, o1 + 21, pfv(P, card, 16)); cxadd!(Wc, g, o1 + 22, pfv(P, card, 19))
    cxadd!(Wc, g, o1 + 23, pfv(P, card, 17)); cxadd!(Wc, g, o1 + 24, pfv(P, card, 20))
    for h in 1:3
        has_hab(C, card, h) && cxadd!(Wc, g, oh + h, 1f0)
    end
    return nothing
end

function fp_grp_ctx!(S, C, P, Wc, Wt, g, p, o, off, steps::Bool)
    for i in 1:FP_GRP + FP_G8
        cx!(Wc, g, off + i, 0f0)
    end
    setup = tqi(Wt, g, QG_SETUP) == 1
    for t in 1:6
        cx!(Wc, g, off + t, tq(Wt, g, QG_NEED + t) / 10f0)
        cx!(Wc, g, off + 6 + t, Float32(max(tqi(Wt, g, QG_TOT + t) - tqi(Wt, g, QG_A + t), 0)) / 10f0)
    end
    cx!(Wc, g, off + 13, tq(Wt, g, QG_WILD) / 10f0)
    o1 = off + 13
    for k in 1:gi(S, g, iHLEN(p))
        c = hand_card(S, g, p, k)
        fp_grp_traits!(C, P, Wc, g, o1, o1 + 48, c)
        (!setup && playable_now(S, C, g, p, c)) && fp_grp_traits!(C, P, Wc, g, o1 + 24, o1 + 51, c)
    end
    if setup
        kc = gi(S, g, F_SETUP_KC); nk = digits_count(kc)
        for j in 1:nk
            c = fp_grp_card(S, g, p, true, kc, nk, j)
            c != 0 && fp_grp_traits!(C, P, Wc, g, o1 + 24, o1 + 51, c)
        end
    end
    for i in o1 + 1:o1 + 54
        cx!(Wc, g, i, cx(Wc, g, i) / 10f0)
    end
    o2 = off + 67
    r0 = gi(S, g, F_ROUND)
    for r in 1:4
        fp_scored(S, g, r) && continue
        id = gi(S, g, iGOAL(r)); side = gi(S, g, iGSIDE(r))
        own = evaluate_goal(S, C, g, p, id, side)
        op = public_goal_count(S, C, g, o, id, side)
        q = o2 + 4 * (r - 1)
        cx!(Wc, g, q + 1, Float32(own) / 10f0); cx!(Wc, g, q + 2, Float32(op) / 10f0)
        cx!(Wc, g, q + 3, r == r0 ? 1f0 : 0f0); cx!(Wc, g, q + 4, Float32(own - op) / 10f0)
    end
    q = o2 + 16
    for i in 1:min(gi(S, g, iBONLEN(p)), 3)
        b = gi(S, g, iBON(p, i))
        q1 = q + 7 * (i - 1)
        cnt = fp_bonus_count(S, C, g, p, b)
        if steps && cnt == 0 && 34 <= b <= 39
            cnt = b <= 36 ? fp_short_run(S, C, g, p, b - 33, true) : fp_short_run(S, C, g, p, b - 36, false)
        end
        cx!(Wc, g, q1 + 1, Float32(cnt) / 8f0); cx!(Wc, g, q1 + 2, Float32(bonus_score(S, C, g, p, b)) / 8f0)
        if steps
            cx!(Wc, g, q1 + 3, Float32(pbv(P, b, PB_S1C)) / 8f0); cx!(Wc, g, q1 + 4, Float32(pbv(P, b, PB_STC)) / 8f0)
            cx!(Wc, g, q1 + 5, Float32(pbv(P, b, PB_S1P)) / 8f0); cx!(Wc, g, q1 + 6, Float32(pbv(P, b, PB_STP)) / 8f0)
            cx!(Wc, g, q1 + 7, Float32(pbv(P, b, PB_SMUL)) / 3f0)
            q8 = off + FP_GRP + 2 * (i - 1)
            cx!(Wc, g, q8 + 1, Float32(pbv(P, b, PB_SMC)) / 8f0); cx!(Wc, g, q8 + 2, Float32(pbv(P, b, PB_SMP)) / 8f0)
        else
            cx!(Wc, g, q1 + 3, Float32(pbv(P, b, PB_T1C)) / 8f0); cx!(Wc, g, q1 + 4, Float32(pbv(P, b, PB_TTC)) / 8f0)
            cx!(Wc, g, q1 + 5, Float32(pbv(P, b, PB_T1P)) / 8f0); cx!(Wc, g, q1 + 6, Float32(pbv(P, b, PB_TTP)) / 8f0)
            cx!(Wc, g, q1 + 7, Float32(pbv(P, b, PB_MUL)) / 3f0)
        end
    end
    o3 = off + 104
    for t in 1:6
        cx!(Wc, g, o3 + t, Float32(public_food(S, g, o, t)) / 5f0)
    end
    fp_board_traits!(S, P, Wc, g, o, o3 + 6)
    for k in 1:9
        cx!(Wc, g, o3 + 78 + k, tq(Wt, g, QG_OPINK + k) / 3f0)
        cx!(Wc, g, o3 + 87 + k, tq(Wt, g, QG_PPINK + k) / 3f0)
    end
    o4 = off + 200
    left = gi(S, g, iCUBES(p)); extra = gi(S, g, F_NOGOAL)
    for r in r0 + 1:4
        (is_no_goal(gi(S, g, iGOAL(r - 1)), gi(S, g, iGSIDE(r - 1))) && !fp_scored(S, g, r - 1)) && (extra += 1)
        left += turns_per_round(r) + extra
    end
    cx!(Wc, g, o4 + 1, Float32(left) / 26f0)
    cx!(Wc, g, o4 + 2, r0 >= 4 ? 1f0 : 0f0)
    cx!(Wc, g, o4 + 3, Float32(tqi(Wt, g, QG_A + 1) + tqi(Wt, g, QG_A + 2) + tqi(Wt, g, QG_A + 3) + tqi(Wt, g, QG_A + 4) + tqi(Wt, g, QG_A + 5)) / 10f0)
    return nothing
end

@inline function fp_grp_main!(Wo, Wt, g, a)
    v49 = 0f0; v50 = 0f0
    if a == 2
        v49 = tq(Wt, g, QG_OPINK + 4) / 3f0; v50 = Float32(tqi(Wt, g, QG_OPINK + 5) + tqi(Wt, g, QG_OPINK + 9)) / 3f0
    elseif a == 3
        v49 = tq(Wt, g, QG_OPINK + 6) / 3f0
    elseif a == 1
        v50 = Float32(tqi(Wt, g, QG_OPINK + 1) + tqi(Wt, g, QG_OPINK + 2) + tqi(Wt, g, QG_OPINK + 3)) / 3f0
    end
    ox!(Wo, g, 49, v49); ox!(Wo, g, 50, v50)
    return nothing
end

@inline fp_grp_hab!(Wo, Wt, g, h) = ox!(Wo, g, 42, tq(Wt, g, QG_OPINK + h) / 3f0)

function fp_goal_delta_bird(S, C, Wt, g, p, card, h, col)
    tqi(Wt, g, QG_GFUN) == 0 && return 0
    nb = gi(S, g, iNB(p))
    nb >= BOARD_CAP && return 0
    k = nb + 1
    s1 = gi(S, g, iBCARD(p, k)); s2 = gi(S, g, iBHAB(p, k)); s3 = gi(S, g, iBCOL(p, k)); s4 = gi(S, g, iBEGG(p, k))
    s5 = gi(S, g, iBTUCK(p, k)); s6 = gi(S, g, iBDBL(p, k)); s7 = gi(S, g, iBSIDE(p, k))
    si!(S, g, iBCARD(p, k), card); si!(S, g, iBHAB(p, k), h); si!(S, g, iBCOL(p, k), col); si!(S, g, iBEGG(p, k), 0)
    si!(S, g, iBTUCK(p, k), 0); si!(S, g, iBDBL(p, k), 0); si!(S, g, iBSIDE(p, k), cv(C, card, C_SIDE))
    si!(S, g, iNB(p), k)
    r = gi(S, g, F_ROUND)
    d = evaluate_goal(S, C, g, p, gi(S, g, iGOAL(r)), gi(S, g, iGSIDE(r))) - tqi(Wt, g, QG_GBASE)
    si!(S, g, iNB(p), nb)
    si!(S, g, iBCARD(p, k), s1); si!(S, g, iBHAB(p, k), s2); si!(S, g, iBCOL(p, k), s3); si!(S, g, iBEGG(p, k), s4)
    si!(S, g, iBTUCK(p, k), s5); si!(S, g, iBDBL(p, k), s6); si!(S, g, iBSIDE(p, k), s7)
    return d
end

function fp_grp_bird!(S, C, Wo, Wt, g, p, card, h)
    for j in 101:109
        ox!(Wo, g, j, 0f0)
    end
    (1 <= h <= 3) || return nothing
    cols = tqi(Wt, g, QG_COLS + h); nb = tqi(Wt, g, QG_NB + h)
    ox!(Wo, g, 100 + h, 1f0)
    y1 = Float32(oc_gain(cols)) / 4f0
    ox!(Wo, g, 106, y1)
    ox!(Wo, g, 108, Float32(nb) / 5f0)
    if fp_play_kind(S, C, g, p, card, h, cols, nb) == 1
        ox!(Wo, g, 104, Float32(egg_cost(cols)) / 2f0)
        ox!(Wo, g, 105, Float32(cols + 1) / 5f0)
        ox!(Wo, g, 107, Float32(oc_gain(cols + 1 + cv(C, card, C_SIDE))) / 4f0)
        ox!(Wo, g, 109, Float32(fp_goal_delta_bird(S, C, Wt, g, p, card, h, cols)) / 4f0)
    else
        ox!(Wo, g, 107, y1)
    end
    return nothing
end

@inline function fp_pink_food(S, Wt, g, tm)
    n = 0
    ((tm >> 5) & 1 == 1 && gi(S, g, iFGT(NECTAR)) == 0) && (n += tqi(Wt, g, QG_OPINK + 9))
    if (tm >> 4) & 1 == 1 && gi(S, g, iFGT(5)) == 0
        gf = false
        for i in 1:gi(S, g, F_LAT)
            e = gi(S, g, iLATL(i))
            (e == PT_GAIN_FOOD || e == PT_RODENT) && (gf = true)
        end
        gf && (n += tqi(Wt, g, QG_OPINK + 5))
    end
    return n
end

function fp_grp_opt2!(S, C, P, Wo, Wt, g, p, o, a)
    ph = gi(S, g, F_PHASE)
    if A_FEEDER <= a <= A_FEEDER + 4
        i = a - A_FEEDER + 1
        i <= gi(S, g, F_DICE_N) || return nothing
        face = gi(S, g, iDICE(i))
        ox!(Wo, g, 164 + face_food1(face), 1f0)
        face_food2(face) != 0 && ox!(Wo, g, 164 + face_food2(face), 1f0)
        ox!(Wo, g, 171, tq(Wt, g, QG_ND + face) / 10f0); ox!(Wo, g, 172, tq(Wt, g, QG_GN + face) / 10f0)
        ph == PH_FOOD_SEL && ox!(Wo, g, 179, Float32(fp_pink_food(S, Wt, g, fp_face_mask(face))) / 3f0)
    elseif A_FOOD <= a <= A_FOOD + 5
        t = a - A_FOOD + 1
        ox!(Wo, g, 171, tq(Wt, g, QG_NEED + t) / 10f0); ox!(Wo, g, 172, tq(Wt, g, QG_GAIN + t) / 10f0)
        ox!(Wo, g, 173, tq(Wt, g, QG_LOSE + t) / 10f0)
        ph == PH_FOOD_SEL && ox!(Wo, g, 179, Float32(fp_pink_food(S, Wt, g, 1 << (t - 1))) / 3f0)
    elseif A_HAND <= a <= A_HAND + 39
        k = a - A_HAND + 1
        q = fp_hand_owner(S, g, p)
        k <= gi(S, g, iHLEN(q)) || return nothing
        c = hand_card(S, g, q, k)
        w = 1 + cv(C, c, C_SIDE)
        room = false; cost = 99
        for h in 1:3
            cl = tqi(Wt, g, QG_COLS + h)
            (has_hab(C, c, h) && cl + w <= 5) || continue
            room = true; cost = min(cost, egg_cost(cl))
        end
        if room
            ox!(Wo, g, 181, 1f0); ox!(Wo, g, 182, Float32(cost) / 2f0); ox!(Wo, g, 183, tqi(Wt, g, QG_EGGS) >= cost ? 1f0 : 0f0)
        end
        if ph == PH_GF_BONUS
            gn = tqi(Wt, g, QG_GFT)
            setup = tqi(Wt, g, QG_SETUP) == 1
            n = setup ? digits_count(gi(S, g, F_SETUP_KC)) : gi(S, g, iHLEN(p))
            if k <= n
                kc = gi(S, g, F_SETUP_KC)
                ck = fp_grp_card(S, g, p, setup, kc, digits_count(kc), k)
                (ck != 0 && (fp_gain_mask(C, Wt, g, ck) & fp_feeder_mask(S, g)) != 0) && (gn -= 1)
            end
            ox!(Wo, g, 172, Float32(gn) / 10f0)
        end
    elseif A_BOARD <= a <= A_BOARD + 14
        ph == PH_EGG_PLACE || return nothing
        k = a - A_BOARD + 1
        nb = gi(S, g, iNB(p))
        k <= nb || return nothing
        h = gi(S, g, iBHAB(p, k))
        room = cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) - gi(S, g, iBEGG(p, k))
        most = true
        for j in 1:nb
            (gi(S, g, iBHAB(p, j)) == h && cv(C, gi(S, g, iBCARD(p, j)), C_EGGLIM) - gi(S, g, iBEGG(p, j)) > room) && (most = false)
        end
        ox!(Wo, g, 180, most ? 1f0 : 0f0)
        if tqi(Wt, g, QG_GFUN) == 1
            r = gi(S, g, F_ROUND)
            ai!(S, g, iBEGG(p, k), 1)
            d = evaluate_goal(S, C, g, p, gi(S, g, iGOAL(r)), gi(S, g, iGSIDE(r))) - tqi(Wt, g, QG_GBASE)
            ai!(S, g, iBEGG(p, k), -1)
            ox!(Wo, g, 178, Float32(d) / 4f0)
        end
    elseif (A_FOOD + 6 <= a <= A_FOOD + 9) || (A_HAB_SEL <= a <= A_HAB_SEL + 2)
        h = a >= A_FOOD + 6 ? a - (A_FOOD + 6) + 1 : a - A_HAB_SEL + 1
        h <= 3 || return nothing
        cols = tqi(Wt, g, QG_COLS + h); w = 1
        if gi(S, g, F_PCK) == K_ADD_BIRD_HAB
            i = pc_find_exact(S, g, K_ADD_BIRD_CARD, gi(S, g, F_PCKP), 0)
            if i != 0 && (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL)
                ci = pc_val(S, g, i)
                (0 <= ci < gi(S, g, iHLEN(p)) && cv(C, hand_card(S, g, p, ci + 1), C_SIDE) == 1) && (w = 2)
            end
            ox!(Wo, g, 179, tq(Wt, g, QG_OPINK + h) / 3f0)
        end
        y1 = Float32(oc_gain(cols)) / 4f0
        ox!(Wo, g, 176, y1)
        if cols + w <= 5
            ox!(Wo, g, 174, Float32(egg_cost(cols)) / 2f0); ox!(Wo, g, 175, Float32(cols + 1) / 5f0)
            ox!(Wo, g, 177, Float32(oc_gain(cols + w)) / 4f0)
        else
            ox!(Wo, g, 177, y1)
        end
    end
    return nothing
end

@inline fp_grp_needs_food(S, g, m) =
    any_lg(m, A_FEEDER, A_FEEDER + 4) || any_lg(m, A_FOOD, A_FOOD + 5) || gi(S, g, F_PHASE) == PH_GF_BONUS
