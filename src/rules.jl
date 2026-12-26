const PH_NORMAL = 1; const PH_WHITE = 2; const PH_BROWN = 3; const PH_PINK = 4; const PH_END_ROUND = 5
const PH_END_GAME = 6; const PH_FOOD_SEL = 7; const PH_EGG_PAY = 8; const PH_DRAW_SEL = 9; const PH_EGG_DISCARD = 10
const PH_SETUP = 11; const PH_FOOD_PAY = 12; const PH_BIRD_SEL = 13; const PH_SLOT_SEL = 14; const PH_HAB_SEL = 15
const PH_EGG_PLACE = 16; const PH_DRAW_CHOICE = 17; const PH_GF_RESET = 18; const PH_GF_BONUS = 19
const PH_LE_BONUS = 20; const PH_DC_RESET = 21; const PH_DC_BONUS = 22

const K_NONE = 0; const K_SETUP_ITEM = 1; const K_SETUP_BONUS = 2; const K_EGG_PAY = 3; const K_FOOD_RESET = 4
const K_FOOD_DIE = 5; const K_FOOD_FOOD = 6; const K_EGG_DISCARD = 7; const K_SEL_TEAL = 8; const K_SEL_YELLOW = 9
const K_ON_TOP = 10; const K_ON_TOP_BIRD = 11
const K_SIDEWAYS = 12
const PT_PLAY_BIRD = 1; const PT_GAIN_FOOD = 2; const PT_LAY_EGGS = 3; const PT_DRAW_CARDS = 4; const PT_PREDATOR = 5
const PT_PLAY_FOREST = 6; const PT_PLAY_GRASSLAND = 7; const PT_PLAY_WETLAND = 8
const PT_RODENT = 9; const PT_TUCK = 10; const PT_NECTAR = 11
const PT_SEED = 12; const PT_INV = 13; const PT_BONUS = 14; const PT_CACHE = 15; const PT_COST3 = 16; const PT_WHITE = 17
const PT_STAR = 18; const PT_FLOCK = 19; const PT_RESET = 20; const PT_UPGRADE = 21

const NECTAR = 6
const FOREST = 1; const GRASSLAND = 2; const WETLAND = 3
const NEST_BOWL = 1; const NEST_CAVITY = 2; const NEST_GROUND = 3; const NEST_PLATFORM = 4; const NEST_WILD = 5; const NEST_NONE = 6
const COL_BROWN = 1; const COL_PINK = 2; const COL_WHITE = 3; const COL_TEAL = 4; const COL_YELLOW = 5; const COL_NONE = 6

const A_PLAY_BIRD = 1; const A_GAIN_FOOD = 2; const A_LAY_EGGS = 3; const A_DRAW_CARDS = 4
const A_HAB_SEL = 5; const A_BIRD_SEL = 8; const A_SLOT_SEL = 48; const A_HAND = 53; const A_BOARD = 93
const A_FOOD = 108; const A_NUMERIC = 118; const A_TRAY_DECK = 128; const A_YES = 132; const A_NO = 133
const A_FEEDER = 149; const A_CONFIRM = 154; const A_DECLINE = 161
const NUM_ACTIONS = 161

@inline oc_gain(n) = @inbounds (1, 2, 2, 2, 3, 4)[min(n + 1, 6)]
@inline oc_discard(n) = @inbounds (true, false, true, true, true, false)[min(n + 1, 6)]
@inline oc_reset(n) = @inbounds (false, true, false, true, false, false)[min(n + 1, 6)]
@inline oc_max_discard_eggs(n) = @inbounds (1, 0, 1, 2, 1, 0)[min(n + 1, 6)]
@inline egg_cost(slot) = @inbounds (0, 1, 1, 2, 2, 0)[slot + 1]
@inline cv(C, id, a) = Int(@inbounds C[id, a])
@inline has_hab(C, id, h) = (cv(C, id, C_HAB) >> (h - 1)) & 1 == 1
@inline side_at(C, c, ns) = (cv(C, c, C_SIDE) == 1 && ns <= 3) ? 1 : 0
const SIDE_CHOICE = get(ENV, "WZ_SIDE_CHOICE", "0") == "1"
const EXTRA_CARD_CHOICE = get(ENV, "WZ_EXTRA_CARD_CHOICE", "0") == "1"
const RESET_FOOD_CHOICE = get(ENV, "WZ_RESET_FOOD_CHOICE", "0") == "1"
const CACHE_PAY_CHOICE = get(ENV, "WZ_CACHE_PAY_CHOICE", "0") == "1"
const RAVEN_R1 = get(ENV, "WZ_RAVEN_R1", "0") == "1"
@inline raven_barred(S, g, c) = RAVEN_R1 && (c == 71 || c == 91) && gi(S, g, F_ROUND) == 1

@inline function next_u64!(S, g, w)
    s = (@inbounds S.U[g, w]) + 0x9e3779b97f4a7c15
    @inbounds S.U[g, w] = s
    z = (s ⊻ (s >> 30)) * 0xbf58476d1ce4e5b9
    z = (z ⊻ (z >> 27)) * 0x94d049bb133111eb
    return z ⊻ (z >> 31)
end
@inline rng_range!(S, g, w, a, n) = a + Int(next_u64!(S, g, w) % UInt64(n))

@inline function vca_clear!(S, g)
    @inbounds S.U[g, U_VCA] = 0; @inbounds S.U[g, U_VCA + 1] = 0; @inbounds S.U[g, U_VCA + 2] = 0
    nothing
end
@inline function vca_add!(S, g, a)
    w = U_VCA + ((a - 1) >> 6)
    @inbounds S.U[g, w] |= UInt64(1) << ((a - 1) & 63)
    nothing
end
@inline vca_empty(S, g) = (@inbounds S.U[g, U_VCA] | S.U[g, U_VCA + 1] | S.U[g, U_VCA + 2]) == 0
@inline vca_legal(S, g) = @inbounds (S.U[g, U_VCA], S.U[g, U_VCA + 1], S.U[g, U_VCA + 2] & ((UInt64(1) << 33) - 1))

@inline function setbit(m::NTuple{3, UInt64}, a)
    b = UInt64(1) << ((a - 1) & 63)
    w = (a - 1) >> 6
    return w == 0 ? (m[1] | b, m[2], m[3]) : w == 1 ? (m[1], m[2] | b, m[3]) : (m[1], m[2], m[3] | b)
end

@inline opp(p) = 3 - p
function birds_in_hab(S, g, p, h)
    n = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h && (n += 1)
    end
    return n
end
function total_food(S, g, p)
    t = 0
    for f in 1:6
        t += gi(S, g, iFOOD(p, f))
    end
    return t
end
function total_eggs(S, g, p)
    t = 0
    for k in 1:gi(S, g, iNB(p))
        t += gi(S, g, iBEGG(p, k))
    end
    return t
end
function any_eggs(S, g, p)
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBEGG(p, k)) > 0 && return true
    end
    return false
end
function bird_at(S, g, p, h, col)
    for k in 1:gi(S, g, iNB(p))
        if gi(S, g, iBHAB(p, k)) == h
            bc = gi(S, g, iBCOL(p, k))
            (bc == col || (gi(S, g, iBSIDE(p, k)) == 1 && bc + 1 == col)) && return k
        end
    end
    return 0
end
function bird_at_exact(S, g, p, h, col)
    for k in 1:gi(S, g, iNB(p))
        (gi(S, g, iBHAB(p, k)) == h && gi(S, g, iBCOL(p, k)) == col) && return k
    end
    return 0
end
function cols_used(S, g, p, h)
    n = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h && (n += 1 + gi(S, g, iBSIDE(p, k)))
    end
    return n
end
@inline is_on_top_id(c) = c == 78 || c == 111 || c == 169 || c == 195

function hand_push!(S, g, p, id)
    n = gi(S, g, iHLEN(p))
    if n >= HAND_CAP
        si!(S, g, F_ERR, 1); return
    end
    si!(S, g, iHAND(p, n + 1), id); si!(S, g, iHLEN(p), n + 1)
end
function hand_remove!(S, g, p, k)
    id = gi(S, g, iHAND(p, k))
    n = gi(S, g, iHLEN(p))
    for j in k:n-1
        si!(S, g, iHAND(p, j), gi(S, g, iHAND(p, j + 1)))
    end
    si!(S, g, iHAND(p, n), 0); si!(S, g, iHLEN(p), n - 1)
    hk_clear!(S, g, id)
    return id
end
@inline function hand_set_aside!(S, g, p, k)
    c = gi(S, g, iHAND(p, k)); kn = hk_known(S, g, c)
    hand_remove!(S, g, p, k)
    kn && hk_set!(S, g, c)
    return c
end
@inline function hand_push_known!(S, g, p, id)
    hand_push!(S, g, p, id)
    hk_set!(S, g, id)
end
function disc_push!(S, g, id)
    n = gi(S, g, F_DISC_N)
    if n >= DECK_CAP
        si!(S, g, F_ERR, 3); return
    end
    si!(S, g, iDISC(n + 1), id); si!(S, g, F_DISC_N, n + 1)
    hk_clear!(S, g, id)
end
function reshuffle_discard_into_deck!(S, g, w)
    m = gi(S, g, F_DISC_N)
    for k in 1:m
        si!(S, g, iDECK(k), gi(S, g, iDISC(k))); si!(S, g, iDISC(k), 0)
    end
    si!(S, g, F_DISC_N, 0); si!(S, g, F_DECK_HEAD, 1); si!(S, g, F_DECK_N, m)
    FANPACKS && (si!(S, g, F_FAN_TOPN, 0); si!(S, g, F_FAN_TOPP, 0))
    for i in m:-1:2
        j = rng_range!(S, g, w, 1, i)
        a = gi(S, g, iDECK(i)); si!(S, g, iDECK(i), gi(S, g, iDECK(j))); si!(S, g, iDECK(j), a)
    end
end
function draw_from_deck!(S, g)
    gi(S, g, F_DECK_N) == 0 && return 0
    h = gi(S, g, F_DECK_HEAD)
    id = gi(S, g, iDECK(h))
    si!(S, g, iDECK(h), 0)
    si!(S, g, F_DECK_HEAD, h + 1); ai!(S, g, F_DECK_N, -1)
    FANPACKS && fan_top_drawn!(S, g)
    return id
end
function maybe_reshuffle_deck!(S, g)
    if gi(S, g, F_DECK_N) == 0 && gi(S, g, F_DISC_N) > 0
        reshuffle_discard_into_deck!(S, g, U_RNG)
        si!(S, g, F_RESH, gi(S, g, F_RESH) | 1)
        return true
    end
    return false
end

function deck_popfirst!(S, g)
    gi(S, g, F_DECK_N) == 0 && return 0
    h = gi(S, g, F_DECK_HEAD)
    id = gi(S, g, iDECK(h))
    si!(S, g, iDECK(h), 0); si!(S, g, F_DECK_HEAD, h + 1); ai!(S, g, F_DECK_N, -1)
    FANPACKS && fan_top_drawn!(S, g)
    return id
end
function bonus_popfirst!(S, g)
    n = gi(S, g, F_BDECK_N)
    n == 0 && return 0
    id = gi(S, g, iBDECKA(1))
    for k in 1:n-1
        si!(S, g, iBDECKA(k), gi(S, g, iBDECKA(k + 1)))
    end
    si!(S, g, iBDECKA(n), 0); si!(S, g, F_BDECK_N, n - 1)
    FANPACKS && fan_event!(S, g, gi(S, g, F_CUR), PT_BONUS)
    return id
end
function bonus_push!(S, g, p, b)
    n = gi(S, g, iBONLEN(p))
    if n >= BON_CAP
        si!(S, g, F_ERR, 13); return
    end
    FANPACKS && fan_bonus_mark!(S, g, b, false)
    si!(S, g, iBON(p, n + 1), b); si!(S, g, iBONLEN(p), n + 1)
end
function bdisc_push!(S, g, b)
    n = gi(S, g, F_BDISC_N)
    if n >= BDECK_CAP
        si!(S, g, F_ERR, 13); return
    end
    FANPACKS && fan_bonus_mark!(S, g, b, false)
    si!(S, g, iBDISC(n + 1), b); si!(S, g, F_BDISC_N, n + 1)
end

function temp_hold!(S, g, p, n)
    m = 0; grp = 1
    for j in 1:TEMP_CAP
        v = gi(S, g, iTEMP(j)); v == 0 && break
        m = j; grp = ((v >> TEMP_S) & TEMP_GM) + 1
    end
    if m + n > TEMP_CAP || grp > TEMP_CAP || grp > TEMP_GM
        si!(S, g, F_ERR, 17); return
    end
    si!(S, g, iTBIRD(grp), gi(S, g, iFRC(1)))
    k = gi(S, g, iHLEN(p)) - n + 1; w = TEMP_G * grp + 8192 * clamp(gi(S, g, iPDISC(p)), 0, 3)
    for i in 1:n
        si!(S, g, iTEMP(m + i), hand_set_aside!(S, g, p, k) + w)
    end
end
function temp_discard_done!(S, g, p)
    ai!(S, g, iPDISC(p), -1)
    for j in 1:TEMP_CAP
        gi(S, g, iTEMP(j)) >= 8192 && ai!(S, g, iTEMP(j), -8192)
    end
end
function temp_resolve!(S, g, p)
    for _ in 1:2 * TEMP_CAP
        v1 = gi(S, g, iTEMP(1)); grp = v1 >> TEMP_S
        grp == 0 && return false
        if v1 >= 8192 && gi(S, g, iPDISC(p)) > 0
            gi(S, g, iHLEN(p)) > 0 && return false
            temp_discard_done!(S, g, p); continue
        end
        hl = gi(S, g, iHLEN(p)); n = 0
        for j in 1:TEMP_CAP
            v = gi(S, g, iTEMP(j)); v >> TEMP_S == grp || break
            hand_push!(S, g, p, v & TEMP_ID); n += 1
        end
        for j in 1:TEMP_CAP
            si!(S, g, iTEMP(j), j + n <= TEMP_CAP ? gi(S, g, iTEMP(j + n)) : 0)
        end
        bc = gi(S, g, iTBIRD(grp & TEMP_GM)); si!(S, g, iTBIRD(grp & TEMP_GM), 0)
        n == 1 && continue
        if hl + n > 40
            temp_keep!(S, g, p, hl + 1, n); continue
        end
        si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
        for k in 1:gi(S, g, iNB(p))
            (bc != 0 && gi(S, g, iBCARD(p, k)) == bc) && (si!(S, g, F_PPB_P, p); si!(S, g, F_PPB_K, k))
        end
        si!(S, g, F_PHASE, PH_BROWN)
        si!(S, g, F_PCK, K_TEMP_KEEP); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_HAND); si!(S, g, F_PCP, p)
        vca_clear!(S, g)
        for i in 1:n
            vca_add!(S, g, A_HAND + hl + i - 1)
        end
        return true
    end
    return false
end
function temp_keep!(S, g, p, h, n)
    hl = gi(S, g, iHLEN(p)); k = hl - n + 1
    k <= h <= hl || (h = k)
    for i in hl-n+1:hl
        i == h ? (k += 1) : disc_push!(S, g, hand_remove!(S, g, p, k))
    end
end

function spend_food!(S, g, p, f, h, n)
    cur = gi(S, g, iFOOD(p, f))
    r = min(cur, n)
    si!(S, g, iFOOD(p, f), cur - r)
    (f == NECTAR && r > 0) && ai!(S, g, iNECT(p, h), r)
    return r
end
function spend_first_food!(S, g, p, h, C = nothing)
    for f in 1:6
        if gi(S, g, iFOOD(p, f)) > 0
            spend_food!(S, g, p, f, h, 1); return
        end
    end
    C === nothing && return
    for f in (FANPACKS ? (1:6) : (2:2))
        spend_food_any!(S, C, g, p, f, h, 1, true, 0, MD_ANY) > 0 && return
    end
    return
end

const MD_ANY = 0
const MD_PLAY = 1
const MD_POWER = 2
@inline function cache_pay_n(S, C, g, p, k, f, md)
    v = cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE)
    v == 1 && return f == 2 ? gi(S, g, iBCF(p, k, 2)) : 0
    (FANPACKS && v > 1) || return 0
    if v == 2
        (f == 1 && (gi(S, g, iBEGG(p, k)) > 0 || (md == MD_PLAY && egg_paid_here(S, g, k)))) || return 0
        return gi(S, g, iBCF(p, k, 1))
    end
    return v == 4 && md == MD_POWER ? gi(S, g, iBCF(p, k, f)) : 0
end
function egg_paid_here(S, g, k)
    pc_find(S, g, K_PLACED_BIRD) == 0 || return false
    for e in 0:1
        i = pc_find(S, g, K_ADD_BIRD_EGG0 + e)
        (i > 0 && !pc_isnothing(S, g, i) && pc_val(S, g, i) == k - 1) && return true
    end
    return false
end
@inline function food_avail(S, C, g, p, f, xk = 0, md = MD_POWER)
    t = gi(S, g, iFOOD(p, f))
    (FANPACKS || f == 2) || return t
    for k in 1:gi(S, g, iNB(p))
        k != xk && (t += cache_pay_n(S, C, g, p, k, f, md))
    end
    return t
end
@inline function total_food_avail(S, C, g, p, md = MD_POWER)
    t = total_food(S, g, p)
    for k in 1:gi(S, g, iNB(p)), f in (FANPACKS ? (1:6) : (2:2))
        t += cache_pay_n(S, C, g, p, k, f, md)
    end
    return t
end
function play_jokers(S, C, g, p)
    t = 0
    for k in 1:gi(S, g, iNB(p))
        cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE) == 3 || continue
        for f in 1:6
            t += gi(S, g, iBCF(p, k, f))
        end
    end
    return t
end
function jokers_left(S, C, g, p, f0 = 0)
    j = play_jokers(S, C, g, p)
    j == 0 && return 0
    for f in 1:5
        j -= max(0, gi(S, g, iPFS(f)) - (f == f0 ? 1 : 0) - food_avail(S, C, g, p, f, 0, MD_PLAY))
    end
    return j
end
function pay_unit!(S, g, p, f, h, s, spend)
    x = f
    if s == 0
        ai!(S, g, iFOOD(p, f), -1)
    else
        if gi(S, g, iBCF(p, s, f)) == 0
            for y in (3, 5, 6, 4, 2, 1)
                gi(S, g, iBCF(p, s, y)) > 0 && (x = y)
            end
        end
        ai!(S, g, iBCF(p, s, x), -1)
    end
    (spend && x == NECTAR) && ai!(S, g, iNECT(p, h), 1)
    return nothing
end
function spend_jokers!(S, C, g, p, h, n)
    r = 0
    for k in 1:gi(S, g, iNB(p))
        cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE) == 3 || continue
        for f in (1, 2, 4, 6, 5, 3)
            t = min(gi(S, g, iBCF(p, k, f)), n - r)
            t > 0 || continue
            ai!(S, g, iBCF(p, k, f), -t); r += t
            f == NECTAR && ai!(S, g, iNECT(p, h), t)
        end
    end
    return r
end
function spend_food_any!(S, C, g, p, f, h, n, spend = true, xk = 0, md = MD_POWER)
    r = (CACHE_PAY_CHOICE || FANPACKS) ? pay_planned!(S, g, p, f, h, n, spend) : 0
    if spend
        r += spend_food!(S, g, p, f, h, n - r)
    else
        cur = gi(S, g, iFOOD(p, f)); t = min(cur, n - r); si!(S, g, iFOOD(p, f), cur - t); r += t
    end
    (FANPACKS || f == 2) || return r
    for k in 1:gi(S, g, iNB(p))
        r >= n && break
        k == xk && continue
        t = min(cache_pay_n(S, C, g, p, k, f, md), n - r)
        t > 0 || continue
        ai!(S, g, iBCF(p, k, f), -t); r += t
        (FANPACKS && spend && f == NECTAR) && ai!(S, g, iNECT(p, h), t)
    end
    return r
end
function pay_play_food!(S, C, g, p, f, h, n)
    r = spend_food_any!(S, C, g, p, f, h, n, true, 0, MD_PLAY)
    (FANPACKS && f <= 5 && r < n) && spend_jokers!(S, C, g, p, h, n - r)
    return nothing
end

@inline function plan_count(S, g, j, u, s)
    n = 0
    for x in 1:u
        gi(S, g, iPCL(j + x)) == s + 1 && (n += 1)
    end
    return n
end
function pay_sources(S, C, g, p, f, xk, md, n = 1, j = 0, u = 0)
    a = gi(S, g, iFOOD(p, f)) - plan_count(S, g, j, u, 0)
    t = max(a, 0); m = a > 0 ? 1 : 0
    for k in 1:gi(S, g, iNB(p))
        k == xk && continue
        a = cache_pay_n(S, C, g, p, k, f, md) - plan_count(S, g, j, u, k)
        a > 0 && (m |= 1 << k; t += a)
    end
    if FANPACKS && md == MD_PLAY && f <= 5 && jokers_left(S, C, g, p, f) > 0
        for k in 1:gi(S, g, iNB(p))
            cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE) == 3 || continue
            a = 0
            for x in 1:6
                a += gi(S, g, iBCF(p, k, x))
            end
            a > 0 && (m |= 1 << k; t = n + 1)
        end
    end
    return t <= n ? m & -m : m
end
function ask_pay_src!(S, C, g, p, f, n, md)
    CACHE_PAY_CHOICE || return false
    m = pay_sources(S, C, g, p, f, 0, md, n)
    count_ones(m) >= 2 || return false
    vca_clear!(S, g)
    for k in 1:BOARD_CAP
        (m >> k) & 1 == 1 && vca_add!(S, g, A_BOARD + k - 1)
    end
    m & 1 == 1 && vca_add!(S, g, A_DECLINE)
    si!(S, g, F_PCK, K_PAY_SRC); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_BOARD)
    pc_put!(S, g, K_I_PAY_FOOD, 0, 0, T_FOOD, f)
    return true
end
function cached_kinds(S, g, p, k)
    m = 0
    for f in 1:6
        gi(S, g, iBCF(p, k, f)) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
function joker_place(S, C, g, p)
    for k in 1:gi(S, g, iNB(p))
        cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE) == 3 && return k
    end
    return 0
end
function joker_asked(S, C, g, p, f, s)
    (FANPACKS && f <= 5) || return 0
    k = joker_place(S, C, g, p)
    (k > 0 && (s == k || (s == -1 && food_avail(S, C, g, p, f, 0, MD_PLAY) == 0))) || return 0
    return count_ones(cached_kinds(S, g, p, k)) >= 2 ? k : 0
end
function ask_pay_kind!(S, C, g, p, f, s)
    k = joker_asked(S, C, g, p, f, s)
    k == 0 && return false
    m = cached_kinds(S, g, p, k); vca_clear!(S, g)
    for y in 1:6
        (m >> (y - 1)) & 1 == 1 && vca_add!(S, g, A_FOOD + y - 1)
    end
    si!(S, g, F_PCK, K_PAY_KIND); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_FOOD)
    pc_put!(S, g, K_I_PAY_FOOD, 0, 0, T_FOOD, f)
    return true
end
function take_pay_src!(S, g, a)
    i = pc_find_exact(S, g, K_I_PAY_FOOD, 0, 0)
    f = i == 0 ? 1 : pc_val(S, g, i)
    pc_delete!(S, g, i); pc_delete!(S, g, pc_find_exact(S, g, K_PAY_SRC, 0, 0))
    FANPACKS && pc_delete!(S, g, pc_find_exact(S, g, K_PAY_KIND, 0, 0))
    si!(S, g, F_PCK, K_NONE); si!(S, g, F_PCT, 0); vca_clear!(S, g)
    return (f, A_BOARD <= a <= A_BOARD + 14 ? a - A_BOARD + 1 : 0)
end
function pay_selected!(S, C, g, p, h)
    for f in 1:6
        for _ in 1:gi(S, g, iPFS(f))
            ask_pay_src!(S, C, g, p, f, gi(S, g, iPFS(f)), MD_PLAY) && return true
            ask_pay_kind!(S, C, g, p, f, -1) && return true
            pay_play_food!(S, C, g, p, f, h, 1); ai!(S, g, iPFS(f), -1)
        end
    end
    return false
end

function rodent_credit(S, C, g, p, card)
    cv(C, card, C_CARDRODENT) == 1 || return 0
    hl = gi(S, g, iHLEN(p))
    for k in 1:hl
        gi(S, g, iHAND(p, k)) == card && (hl -= 1; break)
    end
    return max(0, min(cv(C, card, C_FC + 4), hl))
end
function rodent_cards_paid(S, g)
    i = pc_find_exact(S, g, K_RODENT_CARDS, 0, 0)
    return i == 0 ? 0 : pc_val(S, g, i)
end

@inline face_food1(face) = @inbounds (3, 5, 1, 1, 4, 2)[face]
@inline face_food2(face) = @inbounds (0, 0, 0, 2, 6, 6)[face]
function roll_all!(S, g)
    for k in 1:5
        si!(S, g, iDICE(k), rng_range!(S, g, U_RNG, 1, 6))
        si!(S, g, iDOUT(k), 0)
    end
    (FANPACKS && (FAN_AUTO_RESET || gi(S, g, F_DICE_N) > 0)) && fan_event!(S, g, gi(S, g, F_CUR), PT_RESET)
    si!(S, g, F_DICE_N, 5); si!(S, g, F_DOUT_N, 0)
end
function take_die!(S, g, idx)
    n = gi(S, g, F_DICE_N)
    face = gi(S, g, iDICE(idx))
    for k in idx:n-1
        si!(S, g, iDICE(k), gi(S, g, iDICE(k + 1)))
    end
    si!(S, g, iDICE(n), 0); si!(S, g, F_DICE_N, n - 1)
    no = gi(S, g, F_DOUT_N)
    if no < 5
        si!(S, g, iDOUT(no + 1), face); si!(S, g, F_DOUT_N, no + 1)
    end
    (n - 1 == 0 && gi(S, g, F_DOUT_N) == 5) && roll_all!(S, g)
end
function feeder_can_reset(S, g)
    n = gi(S, g, F_DICE_N)
    n <= 1 && return n == 1
    f1 = gi(S, g, iDICE(1))
    for k in 2:n
        gi(S, g, iDICE(k)) != f1 && return false
    end
    return true
end

function can_afford_bird(S, C, g, p, card, slot)
    total_eggs(S, g, p) < egg_cost(slot) && return false
    a1 = food_avail(S, C, g, p, 1, 0, MD_PLAY); a2 = food_avail(S, C, g, p, 2, 0, MD_PLAY)
    a3 = food_avail(S, C, g, p, 3, 0, MD_PLAY); a4 = food_avail(S, C, g, p, 4, 0, MD_PLAY)
    a5 = food_avail(S, C, g, p, 5, 0, MD_PLAY); a6 = food_avail(S, C, g, p, 6, 0, MD_PLAY)
    return food_cost_ok(C, card, a1, a2, a3, a4, a5, a6, rodent_credit(S, C, g, p, card),
                        FANPACKS ? play_jokers(S, C, g, p) : 0)
end

function food_cost_ok(C, card, a1, a2, a3, a4, a5, a6, dr = 0, jk = 0)
    fi = cv(C, card, C_FC); fs = cv(C, card, C_FC + 1); ff = cv(C, card, C_FC + 2); fr = cv(C, card, C_FC + 3)
    fo = max(0, cv(C, card, C_FC + 4) - dr); fn = cv(C, card, C_FC + 5); fw = cv(C, card, C_FC + 6)
    if cv(C, card, C_OR) == 1
        listed = fi > 0 || fs > 0 || ff > 0 || fr > 0 || fo > 0
        listed || return true
        (fi > 0 && a1 >= 1) && return true
        (fs > 0 && a2 >= 1) && return true
        (ff > 0 && a3 >= 1) && return true
        (fr > 0 && a4 >= 1) && return true
        (fo > 0 && a5 >= 1) && return true
        (a6 >= 1 || jk >= 1) && return true
        return a1 + a2 + a3 + a4 + a5 >= 2
    end
    unmet = 0
    e = min(a1, fi); a1 -= e; unmet += fi - e
    e = min(a2, fs); a2 -= e; unmet += fs - e
    e = min(a3, ff); a3 -= e; unmet += ff - e
    e = min(a4, fr); a4 -= e; unmet += fr - e
    e = min(a5, fo); a5 -= e; unmet += fo - e
    e = min(a6, fn); a6 -= e; un = fn - e; unmet += un
    fnec = min(a6, unmet); a6 -= fnec; unmet -= fnec
    e = min(jk, unmet - un); jk -= e; unmet -= e
    tnn = a1 + a2 + a3 + a4 + a5 + jk
    f21 = min(unmet, tnn ÷ 2)
    tr = f21 * 2
    t = min(a1, tr); a1 -= t; tr -= t
    t = min(a2, tr); a2 -= t; tr -= t
    t = min(a3, tr); a3 -= t; tr -= t
    t = min(a4, tr); a4 -= t; tr -= t
    t = min(a5, tr); a5 -= t; tr -= t
    jk -= tr
    unmet -= f21
    unmet > 0 && return false
    if fw > 0
        (a1 + a2 + a3 + a4 + a5 + a6 + jk) < fw && return false
    end
    return true
end

function is_valid_food_payment(S, C, g, card)
    a1 = gi(S, g, iPFS(1)); a2 = gi(S, g, iPFS(2)); a3 = gi(S, g, iPFS(3))
    a4 = gi(S, g, iPFS(4)); a5 = gi(S, g, iPFS(5)); a6 = gi(S, g, iPFS(6))
    dr = rodent_cards_paid(S, g)
    if a1 + a2 + a3 + a4 + a5 + a6 == 0
        t = 0
        for j in 0:6
            t += cv(C, card, C_FC + j)
        end
        return t - min(dr, cv(C, card, C_FC + 4)) == 0
    end
    return food_cost_ok(C, card, a1, a2, a3, a4, a5, a6, dr)
end

@inline have(S, C, g, p, f) = food_avail(S, C, g, p, f, 0, MD_PLAY) > gi(S, g, iPFS(f)) ||
    (FANPACKS && f <= 5 && jokers_left(S, C, g, p) > 0)

function valid_food_selections(S, C, g, p, card)
    valid = 0
    if cv(C, card, C_OR) == 1
        for f in 1:5
            (cv(C, card, C_FC + f - 1) > 0 && have(S, C, g, p, f)) && (valid |= 1 << (f - 1))
        end
        have(S, C, g, p, NECTAR) && (valid |= 1 << 5)
        if valid == 0
            for f in 1:5
                have(S, C, g, p, f) && (valid |= 1 << (f - 1))
            end
        end
        return valid
    end
    av1 = gi(S, g, iPFS(1)); av2 = gi(S, g, iPFS(2)); av3 = gi(S, g, iPFS(3))
    av4 = gi(S, g, iPFS(4)); av5 = gi(S, g, iPFS(5)); av6 = gi(S, g, iPFS(6))
    r1 = cv(C, card, C_FC); r2 = cv(C, card, C_FC + 1); r3 = cv(C, card, C_FC + 2)
    r4 = cv(C, card, C_FC + 3); r5 = max(0, cv(C, card, C_FC + 4) - rodent_cards_paid(S, g)); r6 = cv(C, card, C_FC + 5)
    wild_required = cv(C, card, C_FC + 6)
    unmet = 0
    if r1 > 0; u = min(av1, r1); av1 -= u; unmet += r1 - u; end
    if r2 > 0; u = min(av2, r2); av2 -= u; unmet += r2 - u; end
    if r3 > 0; u = min(av3, r3); av3 -= u; unmet += r3 - u; end
    if r4 > 0; u = min(av4, r4); av4 -= u; unmet += r4 - u; end
    if r5 > 0; u = min(av5, r5); av5 -= u; unmet += r5 - u; end
    if r6 > 0; u = min(av6, r6); av6 -= u; unmet += r6 - u; end
    nfs = min(av6, unmet); av6 -= nfs; unmet -= nfs
    leftover = av1 + av2 + av3 + av4 + av5
    two = min(unmet, leftover ÷ 2)
    unmet_after = unmet - two
    incomplete = (leftover % 2 == 1) && unmet_after > 0
    total_unmet = unmet_after + wild_required
    total_unmet == 0 && return valid
    direct = 0
    for f in 1:6
        rq = f == 5 ? r5 : cv(C, card, C_FC + f - 1)
        (rq > 0 && gi(S, g, iPFS(f)) < rq) && (direct |= 1 << (f - 1))
    end
    if incomplete
        for f in 1:6
            ((direct >> (f - 1)) & 1 == 1 && have(S, C, g, p, f)) && (valid |= 1 << (f - 1))
        end
        for f in 1:5
            ((direct >> (f - 1)) & 1 == 0 && have(S, C, g, p, f)) && (valid |= 1 << (f - 1))
        end
    else
        for f in 1:6
            ((direct >> (f - 1)) & 1 == 1 && have(S, C, g, p, f)) && (valid |= 1 << (f - 1))
        end
        have(S, C, g, p, NECTAR) && (valid |= 1 << 5)
        if total_unmet > 0
            a2f1 = 0
            for f in 1:5
                (direct >> (f - 1)) & 1 == 0 && (a2f1 += max(0, food_avail(S, C, g, p, f, 0, MD_PLAY) - gi(S, g, iPFS(f))))
            end
            FANPACKS && (a2f1 += jokers_left(S, C, g, p))
            if a2f1 >= 2
                for f in 1:5
                    ((direct >> (f - 1)) & 1 == 0 && have(S, C, g, p, f)) && (valid |= 1 << (f - 1))
                end
            end
        end
    end
    if wild_required > 0
        for f in 1:6
            have(S, C, g, p, f) && (valid |= 1 << (f - 1))
        end
    end
    return valid
end

function joker_filter(S, C, g, p, card, v)
    play_jokers(S, C, g, p) > 0 || return v
    v = joker_filter_picks(S, C, g, p, card, v, jokers_left(S, C, g, p))
    return v == 0 && food_avail(S, C, g, p, NECTAR, 0, MD_PLAY) > gi(S, g, iPFS(NECTAR)) ? 1 << (NECTAR - 1) : v
end
function joker_filter_picks(S, C, g, p, card, v, j)
    j > 0 || return v
    dr = rodent_cards_paid(S, g)
    cv(C, card, C_CARDRODENT) == 1 && (dr += gi(S, g, iHLEN(p)))
    a1 = max(gi(S, g, iPFS(1)), food_avail(S, C, g, p, 1, 0, MD_PLAY)); a2 = max(gi(S, g, iPFS(2)), food_avail(S, C, g, p, 2, 0, MD_PLAY))
    a3 = max(gi(S, g, iPFS(3)), food_avail(S, C, g, p, 3, 0, MD_PLAY)); a4 = max(gi(S, g, iPFS(4)), food_avail(S, C, g, p, 4, 0, MD_PLAY))
    a5 = max(gi(S, g, iPFS(5)), food_avail(S, C, g, p, 5, 0, MD_PLAY)); a6 = food_avail(S, C, g, p, 6, 0, MD_PLAY)
    for f in 1:5
        ((v >> (f - 1)) & 1 == 1 && food_avail(S, C, g, p, f, 0, MD_PLAY) <= gi(S, g, iPFS(f))) || continue
        food_cost_ok(C, card, a1 + (f == 1), a2 + (f == 2), a3 + (f == 3), a4 + (f == 4), a5 + (f == 5), a6, dr, j - 1) || (v &= ~(1 << (f - 1)))
    end
    return v
end

function generate_food_payment_actions!(S, C, g, p)
    vca_clear!(S, g)
    card = gi(S, g, F_PF_CARD)
    if is_valid_food_payment(S, C, g, card)
        vca_add!(S, g, A_CONFIRM); return
    end
    v = valid_food_selections(S, C, g, p, card)
    FANPACKS && (v = joker_filter(S, C, g, p, card, v))
    for f in 1:6
        (v >> (f - 1)) & 1 == 1 && vca_add!(S, g, A_FOOD + f - 1)
    end
    if cv(C, card, C_CARDRODENT) == 1
        left = cv(C, card, C_FC + 4) - rodent_cards_paid(S, g)
        if left > 0 && left > gi(S, g, iPFS(5))
            for i in 0:min(gi(S, g, iHLEN(p)), 40) - 1
                vca_add!(S, g, A_HAND + i)
            end
        end
    end
    vca_empty(S, g) && finish_food_payment!(S, C, g, p)
end

function finish_food_payment!(S, C, g, p)
    card = gi(S, g, F_PF_CARD); hab = gi(S, g, F_PF_HAB)
    slot = cols_used(S, g, p, hab)
    si!(S, g, F_PF_CARD, 0); si!(S, g, F_PF_HAB, 0)
    for f in 1:6
        si!(S, g, iPFS(f), 0)
    end
    vca_clear!(S, g)
    nr = rodent_cards_paid(S, g); rk = replace_target(S, g)
    pn = pc_find_exact(S, g, K_PLACE_NORMAL, 0, 0) > 0
    pc_clear!(S, g)
    nr > 0 && pc_put!(S, g, K_RODENT_CARDS, 0, 0, T_INT, nr)
    pn && pc_put!(S, g, K_PLACE_NORMAL, 0, 0, T_INT, 1)
    si!(S, g, F_PHASE, PH_NORMAL)
    if rk > 0
        cass_replace_main!(S, C, g, p, card, rk)
    else
        continue_after_food_payment!(S, C, g, p, card, hab, slot)
    end
end

function execute_food_payment_choice!(S, C, g, p, a)
    hab = gi(S, g, F_PF_HAB)
    if a == A_CONFIRM
        if is_valid_food_payment(S, C, g, gi(S, g, F_PF_CARD))
            if CACHE_PAY_CHOICE
                pay_selected!(S, C, g, p, hab) && return
            else
                for f in 1:6
                    amt = gi(S, g, iPFS(f))
                    amt > 0 && pay_play_food!(S, C, g, p, f, hab, amt)
                end
            end
            finish_food_payment!(S, C, g, p)
        else
            for f in 1:6
                si!(S, g, iPFS(f), 0)
            end
            generate_food_payment_actions!(S, C, g, p)
        end
        return
    end
    if A_FOOD <= a <= A_FOOD + 5
        ai!(S, g, iPFS(a - A_FOOD + 1), 1)
        generate_food_payment_actions!(S, C, g, p)
    elseif A_HAND <= a <= A_HAND + 39
        k = a - A_HAND + 1
        if 1 <= k <= gi(S, g, iHLEN(p))
            hand_remove!(S, g, p, k)
            pc_put!(S, g, K_RODENT_CARDS, 0, 0, T_INT, rodent_cards_paid(S, g) + 1)
        end
        generate_food_payment_actions!(S, C, g, p)
    end
end

function play_bird_chosen!(S, C, g)
    si!(S, g, F_PHASE, PH_SLOT_SEL)
    p = gi(S, g, F_CUR); h = gi(S, g, F_PPB_HAB)
    card = gi(S, g, iHAND(p, gi(S, g, F_PPB_HIDX) + 1)); ns = cols_used(S, g, p, h)
    if is_on_top_id(card) && birds_in_hab(S, g, p, h) > 0
        vca_clear!(S, g); vca_add!(S, g, A_YES)
        (ns < 5 && can_afford_bird(S, C, g, p, card, ns)) && vca_add!(S, g, A_DECLINE)
        si!(S, g, F_PCK, K_ON_TOP); si!(S, g, F_PCP, 0)
    elseif h == FOREST && cass_replace_ok(S, C, g, p, card)
        vca_clear!(S, g); vca_add!(S, g, A_YES)
        (ns + 1 + cv(C, card, C_SIDE) <= 5 && can_afford_bird(S, C, g, p, card, ns)) && vca_add!(S, g, A_DECLINE)
        si!(S, g, F_PCK, K_ON_TOP); si!(S, g, F_PCP, 0)
    elseif SIDE_CHOICE && side_at(C, card, ns) == 1
        vca_clear!(S, g); vca_add!(S, g, A_YES); vca_add!(S, g, A_DECLINE)
        si!(S, g, F_PCK, K_SIDEWAYS); si!(S, g, F_PCP, 0)
    else
        execute_slot_selection!(S, C, g, ns)
    end
    return nothing
end

function execute_slot_selection!(S, C, g, slot)
    p = gi(S, g, F_CUR)
    hab = gi(S, g, F_PPB_HAB); hidx = gi(S, g, F_PPB_HIDX)
    card = gi(S, g, iHAND(p, hidx + 1))
    si!(S, g, F_PPB_HAB, 0); si!(S, g, F_PPB_HIDX, -1)
    si!(S, g, F_PHASE, PH_NORMAL)
    execute_play_bird_with_card!(S, C, g, p, card, hab, slot, hidx)
    gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
end

function execute_play_bird_with_card!(S, C, g, p, card, hab, slot, hidx)
    hand_remove!(S, g, p, hidx + 1)
    has_cost = false
    for j in 0:6
        cv(C, card, C_FC + j) > 0 && (has_cost = true)
    end
    if has_cost
        si!(S, g, F_PF_CARD, card); si!(S, g, F_PF_HAB, hab)
        for f in 1:6
            si!(S, g, iPFS(f), 0)
        end
        si!(S, g, F_PHASE, PH_FOOD_PAY)
        generate_food_payment_actions!(S, C, g, p)
    else
        rk = replace_target(S, g)
        rk > 0 ? cass_replace_main!(S, C, g, p, card, rk) : continue_after_food_payment!(S, C, g, p, card, hab, slot)
    end
end

function continue_after_food_payment!(S, C, g, p, card, hab, slot)
    ec = egg_cost(slot)
    if ec > 0
        si!(S, g, F_PEGG, ec)
        si!(S, g, F_PB_CARD, card); si!(S, g, F_PB_HAB, hab); si!(S, g, F_PB_COL, slot)
        start_egg_payment_phase!(S, C, g, p)
    else
        finish_play_bird!(S, C, g, p, card, hab, slot)
    end
end

function start_egg_payment_phase!(S, C, g, p)
    nb = gi(S, g, iNB(p))
    if !any_eggs(S, g, p)
        gi(S, g, F_PB_CARD) != 0 && finish_play_bird!(S, C, g, p, gi(S, g, F_PB_CARD), gi(S, g, F_PB_HAB), gi(S, g, F_PB_COL))
        return
    end
    si!(S, g, F_PHASE, PH_EGG_PAY)
    si!(S, g, F_PCK, K_EGG_PAY)
    vca_clear!(S, g)
    for k in 1:nb
        gi(S, g, iBEGG(p, k)) > 0 && vca_add!(S, g, A_BOARD + k - 1)
    end
end

function finish_play_bird!(S, C, g, p, card, hab, col)
    side = side_at(C, card, col)
    i = pc_find_exact(S, g, K_PLACE_NORMAL, 0, 0)
    i > 0 && (side = 0; pc_delete!(S, g, i))
    n = gi(S, g, iNB(p))
    if n >= BOARD_CAP
        si!(S, g, F_ERR, 2)
    else
        n += 1
        si!(S, g, iBCARD(p, n), card); si!(S, g, iBHAB(p, n), hab); si!(S, g, iBCOL(p, n), col)
        note_turn_event!(S, g, PT_PREDATOR + hab)
        si!(S, g, iBEGG(p, n), 0); si!(S, g, iBTUCK(p, n), 0)
        for f in 1:6
            si!(S, g, iBCF(p, n, f), 0)
        end
        si!(S, g, iBACT(p, n), 0); si!(S, g, iBDBL(p, n), 0); by_set!(S, g, p, n, 0, 0, 0, 0)
        si!(S, g, iBSIDE(p, n), side)
        si!(S, g, iNB(p), n)
        rodent_tucks!(S, g, p, n)
        FANPACKS && fan_note_play!(S, C, g, p, card)
    end
    si!(S, g, F_PEGG, 0)
    si!(S, g, F_PB_CARD, 0); si!(S, g, F_PB_HAB, 0); si!(S, g, F_PB_COL, 0)
    (cv(C, card, C_COLOR) == COL_WHITE && cv(C, card, C_POW) == 1) && start_white_power!(S, C, g, n)
end

function card_playable(S, C, g, p, c, h, ns)
    raven_barred(S, g, c) && return false
    (ns < 5 && can_afford_bird(S, C, g, p, c, ns)) && return true
    (h == FOREST && cass_replace_ok(S, C, g, p, c)) && return true
    return is_on_top_id(c) && birds_in_hab(S, g, p, h) > 0
end

function rodent_tucks!(S, g, p, k)
    i = pc_find_exact(S, g, K_RODENT_CARDS, 0, 0)
    i == 0 && return
    n = pc_val(S, g, i)
    pc_delete!(S, g, i)
    n > 0 || return
    ai!(S, g, iBTUCK(p, k), n)
    note_turn_event!(S, g, PT_PREDATOR)
end

@inline is_cassowary(c) = c == 342
@inline cass_replace_ok(S, C, g, p, c) = is_cassowary(c) && birds_in_hab(S, g, p, FOREST) > 0 && can_afford_bird(S, C, g, p, c, 0)
function replace_target(S, g)
    i = pc_find_exact(S, g, K_REPLACE_BIRD, 0, 0)
    return i == 0 ? 0 : pc_val(S, g, i)
end
function cass_replace!(S, C, g, p, card, k)
    disc_push!(S, g, gi(S, g, iBCARD(p, k)))
    ai!(S, g, F_TDISC, gi(S, g, iBTUCK(p, k)))
    si!(S, g, iBCARD(p, k), card); si!(S, g, iBEGG(p, k), 0); si!(S, g, iBTUCK(p, k), 0)
    for f in 1:6
        si!(S, g, iBCF(p, k, f), 0)
    end
    si!(S, g, iBACT(p, k), 0); si!(S, g, iBDBL(p, k), 0); by_set!(S, g, p, k, 0, 0, 0, 0)
    lay_egg_on_bird!(S, C, g, p, k, 4)
    gain_food_from_supply!(S, g, p, 4, 2)
    note_turn_event!(S, g, PT_PREDATOR + FOREST)
end
function cass_replace_main!(S, C, g, p, card, k)
    cass_replace!(S, C, g, p, card, k)
    rodent_tucks!(S, g, p, k)
    FANPACKS && fan_note_play!(S, C, g, p, card)
    (cv(C, card, C_COLOR) == COL_WHITE && cv(C, card, C_POW) == 1) && start_white_power!(S, C, g, k)
end

function cover_bird!(S, g, p, card, k)
    si!(S, g, iBCARD(p, k), card)
    si!(S, g, iBTUCK(p, k), 1 + gi(S, g, iBTUCK(p, k)))
    si!(S, g, iBEGG(p, k), 0)
    for f in 1:6
        si!(S, g, iBCF(p, k, f), 0)
    end
    si!(S, g, iBACT(p, k), 0); si!(S, g, iBDBL(p, k), 0)
    by_set!(S, g, p, k, 0, 0, 0, 0)
    note_turn_event!(S, g, PT_PREDATOR + gi(S, g, iBHAB(p, k)))
    pred_note!(S, g, p)
end

function execute_play_on_top_choice!(S, C, g, a)
    p = gi(S, g, F_CUR); h = gi(S, g, F_PPB_HAB)
    key = gi(S, g, F_PCK)
    vca_clear!(S, g); si!(S, g, F_PCK, K_NONE)
    nb = gi(S, g, iNB(p))
    if key == K_ON_TOP
        if a == A_YES
            for k in 1:nb
                gi(S, g, iBHAB(p, k)) == h && vca_add!(S, g, A_BOARD + k - 1)
            end
            si!(S, g, F_PCK, K_ON_TOP_BIRD); si!(S, g, F_PCP, 0)
            return
        end
        execute_slot_selection!(S, C, g, cols_used(S, g, p, h))
        return
    end
    k = a - A_BOARD + 1
    if !(1 <= k <= nb) || gi(S, g, iBHAB(p, k)) != h
        k = 0
        for j in nb:-1:1
            gi(S, g, iBHAB(p, j)) == h && (k = j)
        end
    end
    hidx = gi(S, g, F_PPB_HIDX)
    card = gi(S, g, iHAND(p, hidx + 1))
    if is_cassowary(card)
        pc_put!(S, g, K_REPLACE_BIRD, 0, 0, T_INT, k)
        execute_slot_selection!(S, C, g, cols_used(S, g, p, h))
        return
    end
    hand_remove!(S, g, p, hidx + 1)
    si!(S, g, F_PPB_HAB, 0); si!(S, g, F_PPB_HIDX, -1)
    si!(S, g, F_PHASE, PH_NORMAL)
    cover_bird!(S, g, p, card, k)
    FANPACKS && fan_note_play!(S, C, g, p, card)
    (cv(C, card, C_COLOR) == COL_WHITE && cv(C, card, C_POW) == 1) && start_white_power!(S, C, g, k)
    gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
end

function execute_sideways_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    vca_clear!(S, g); si!(S, g, F_PCK, K_NONE)
    a == A_YES || pc_put!(S, g, K_PLACE_NORMAL, 0, 0, T_INT, 1)
    execute_slot_selection!(S, C, g, cols_used(S, g, p, gi(S, g, F_PPB_HAB)))
end

function start_white_power!(S, C, g, k)
    p = gi(S, g, F_CUR)
    pc_clear!(S, g)
    r = execute_power!(S, C, g, p, k, false, 0)
    if r == R_CHOICE
        si!(S, g, F_PHASE, PH_WHITE)
        si!(S, g, F_PPB_P, p); si!(S, g, F_PPB_K, k)
        set_pending_request!(S, g)
    end
end

function fs_clear!(S, g)
    for n in 1:FS_CAP
        si!(S, g, iFSR(n), 0); si!(S, g, iFSD(n), 0); si!(S, g, iFSF(n), 0)
    end
end

function execute_gain_food!(S, C, g, p)
    nf = cols_used(S, g, p, FOREST)
    base = oc_gain(nf)
    si!(S, g, F_GF_AMT, base); si!(S, g, F_GF_BONUS, 0)
    if gi(S, g, F_DICE_N) > 0 && oc_reset(nf) && total_food_avail(S, C, g, p, MD_ANY) > 0
        si!(S, g, F_PHASE, PH_GF_RESET); return
    end
    si!(S, g, F_FS_REM, base); fs_clear!(S, g)
    si!(S, g, F_PHASE, PH_FOOD_SEL)
    advance_food_selection!(S, C, g)
end

function advance_food_selection!(S, C, g)
    p = gi(S, g, F_CUR)
    for _ in 1:10_000
        n = gi(S, g, F_FS_REM)
        n > 0 || break
        if n > FS_CAP
            si!(S, g, F_ERR, 5); return
        end
        gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
        gi(S, g, F_DICE_N) == 0 && break
        if gi(S, g, iFSR(n)) == 0 && feeder_can_reset(S, g)
            si!(S, g, F_PCK, K_FOOD_RESET)
            vca_clear!(S, g); vca_add!(S, g, A_YES); vca_add!(S, g, A_NO)
            return
        end
        if gi(S, g, iFSR(n)) == 2
            roll_all!(S, g); si!(S, g, iFSR(n), 0)
            continue
        end
        if gi(S, g, iFSD(n)) == 0
            si!(S, g, F_PCK, K_FOOD_DIE)
            vca_clear!(S, g)
            for k in 1:gi(S, g, F_DICE_N)
                vca_add!(S, g, A_FEEDER + k - 1)
            end
            return
        end
        di = gi(S, g, iFSD(n))
        if di < 1 || di > gi(S, g, F_DICE_N)
            ai!(S, g, F_FS_REM, -1)
            continue
        end
        face = gi(S, g, iDICE(di))
        ft = face_food1(face)
        if face_food2(face) != 0
            if gi(S, g, iFSF(n)) == 0
                si!(S, g, F_PCK, K_FOOD_FOOD)
                vca_clear!(S, g); vca_add!(S, g, A_FOOD + ft - 1); vca_add!(S, g, A_FOOD + face_food2(face) - 1)
                return
            end
            ft = gi(S, g, iFSF(n))
        end
        take_die!(S, g, di)
        ai!(S, g, iFOOD(p, ft), 1)
        ai!(S, g, iFGT(ft), 1)
        FANPACKS && fan_gain!(S, g, p, ft)
        note_feeder_food!(S, g, p, ft)
        ai!(S, g, F_FS_REM, -1)
    end
    if gi(S, g, F_GF_BONUS) == 0
        if oc_discard(cols_used(S, g, p, FOREST)) && gi(S, g, iHLEN(p)) > 0
            si!(S, g, F_GF_BONUS, 1)
            si!(S, g, F_PHASE, PH_GF_BONUS)
            return
        end
    end
    finish_gain_food!(S, C, g)
end

function finish_gain_food!(S, C, g)
    si!(S, g, F_GF_BONUS, 0); si!(S, g, F_GF_AMT, 0)
    si!(S, g, F_PHASE, PH_NORMAL)
    fs_clear!(S, g)
    start_brown_activation!(S, C, g, FOREST)
end

function ask_reset_food!(S, C, g, p)
    RESET_FOOD_CHOICE || return false
    vca_clear!(S, g); n = 0
    for f in 1:6
        food_avail(S, C, g, p, f, 0, MD_ANY) > 0 && (vca_add!(S, g, A_FOOD + f - 1); n += 1)
    end
    n >= 2 || (vca_clear!(S, g); return false)
    si!(S, g, F_PCK, K_RESET_FOOD); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_FOOD)
    return true
end
ask_reset_src!(S, C, g, p, a) = CACHE_PAY_CHOICE && gi(S, g, F_PCK) != K_PAY_SRC && ask_pay_src!(S, C, g, p, fan_reset_food(S, C, g, p, a), 1, MD_ANY)
@inline reset_yes(S, g, a) = a != A_NO || (CACHE_PAY_CHOICE && gi(S, g, F_PCK) == K_PAY_SRC)
function pay_reset_food!(S, C, g, p, h, a)
    if CACHE_PAY_CHOICE && gi(S, g, F_PCK) == K_PAY_SRC
        f, s = take_pay_src!(S, g, a)
        FANPACKS && fan_upgrade_food!(S, g, f)
        pay_unit!(S, g, p, f, h, s, true)
        return
    end
    FANPACKS && fan_upgrade_food!(S, g, fan_reset_food(S, C, g, p, a))
    if A_FOOD <= a <= A_FOOD + 5
        si!(S, g, F_PCK, K_NONE); si!(S, g, F_PCT, 0); vca_clear!(S, g)
        spend_food_any!(S, C, g, p, a - A_FOOD + 1, h, 1, true, 0, MD_ANY)
    else
        spend_first_food!(S, g, p, h, C)
    end
    return
end

function execute_gain_food_reset_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    (a == A_YES && ask_reset_food!(S, C, g, p)) && return
    if reset_yes(S, g, a)
        ask_reset_src!(S, C, g, p, a) && return
        pay_reset_food!(S, C, g, p, FOREST, a)
        roll_all!(S, g)
    end
    si!(S, g, F_FS_REM, gi(S, g, F_GF_AMT)); fs_clear!(S, g)
    si!(S, g, F_PHASE, PH_FOOD_SEL)
    advance_food_selection!(S, C, g)
    gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
end

function execute_gain_food_bonus_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    if a == A_DECLINE
        finish_gain_food!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        return
    end
    if A_HAND <= a <= A_HAND + 39
        k = a - A_HAND + 1
        if 1 <= k <= gi(S, g, iHLEN(p))
            FANPACKS && fan_upgrade_card!(S, g, gi(S, g, iHAND(p, k)))
            disc_push!(S, g, hand_remove!(S, g, p, k))
        end
        gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
        si!(S, g, F_FS_REM, 1); fs_clear!(S, g)
        si!(S, g, F_PHASE, PH_FOOD_SEL)
        advance_food_selection!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    end
end

function execute_lay_eggs!(S, C, g, p)
    base = oc_gain(cols_used(S, g, p, GRASSLAND))
    si!(S, g, F_LE_AMT, base); si!(S, g, F_EP_REM, base); si!(S, g, F_EB_USED, 0)
    si!(S, g, F_PHASE, PH_EGG_PLACE)
end

function execute_egg_placement_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    if a == A_DECLINE
        si!(S, g, F_EP_REM, 0)
        check_lay_eggs_bonus!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        return
    end
    if A_BOARD <= a <= A_BOARD + 14
        k = a - A_BOARD + 1
        if 1 <= k <= gi(S, g, iNB(p))
            if gi(S, g, iBEGG(p, k)) < cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM)
                ai!(S, g, iBEGG(p, k), 1)
                slot = 5 * (gi(S, g, iBHAB(p, k)) - 1) + gi(S, g, iBCOL(p, k))
                si!(S, g, F_ELT, gi(S, g, F_ELT) | (1 << slot))
            end
        end
        ai!(S, g, F_EP_REM, -1)
        if gi(S, g, F_EP_REM) > 0
            cap = false
            for j in 1:gi(S, g, iNB(p))
                gi(S, g, iBEGG(p, j)) < cv(C, gi(S, g, iBCARD(p, j)), C_EGGLIM) && (cap = true)
            end
            cap || si!(S, g, F_EP_REM, 0)
        end
        if gi(S, g, F_EP_REM) <= 0
            check_lay_eggs_bonus!(S, C, g)
            gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        end
    end
end

function check_lay_eggs_bonus!(S, C, g)
    p = gi(S, g, F_CUR)
    md = oc_max_discard_eggs(cols_used(S, g, p, GRASSLAND))
    has_res = gi(S, g, iHLEN(p)) > 0 || total_food_avail(S, C, g, p, MD_ANY) > 0
    if md > 0 && has_res && gi(S, g, F_EB_USED) < md
        si!(S, g, F_PHASE, PH_LE_BONUS); return
    end
    finish_lay_eggs!(S, C, g)
end

function execute_lay_eggs_bonus_choice!(S, C, g, a)
    if a == A_NO
        finish_lay_eggs!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        return
    end
    if a == A_YES
        si!(S, g, F_ED_REM, 1); si!(S, g, F_ED_TGT, 1)
        si!(S, g, F_PHASE, PH_EGG_DISCARD)
        advance_egg_discard!(S, C, g)
    end
end

function advance_egg_discard!(S, C, g)
    p = gi(S, g, F_CUR)
    if gi(S, g, F_ED_REM) <= 0
        si!(S, g, F_EP_REM, gi(S, g, F_ED_TGT)); si!(S, g, F_ED_TGT, 0)
        si!(S, g, F_PHASE, PH_EGG_PLACE)
        return
    end
    vca_clear!(S, g)
    for i in 0:min(gi(S, g, iHLEN(p)) - 1, 39)
        vca_add!(S, g, A_HAND + i)
    end
    for f in 1:6
        food_avail(S, C, g, p, f, 0, MD_ANY) > 0 && vca_add!(S, g, A_FOOD + f - 1)
    end
    if vca_empty(S, g)
        si!(S, g, F_ED_REM, 0)
        si!(S, g, F_EP_REM, gi(S, g, F_ED_TGT)); si!(S, g, F_ED_TGT, 0)
        si!(S, g, F_PHASE, PH_EGG_PLACE)
        return
    end
    si!(S, g, F_PCK, K_EGG_DISCARD)
end

function finish_lay_eggs!(S, C, g)
    si!(S, g, F_EP_REM, 0); si!(S, g, F_LE_AMT, 0); si!(S, g, F_ED_REM, 0); si!(S, g, F_ED_TGT, 0)
    si!(S, g, F_EB_USED, 0)
    start_brown_activation!(S, C, g, GRASSLAND)
end

function execute_draw_cards!(S, C, g, p)
    nw = cols_used(S, g, p, WETLAND)
    base = oc_gain(nw)
    si!(S, g, F_DC_AMT, base); si!(S, g, F_DC_REM, base)
    if oc_reset(nw) && total_food_avail(S, C, g, p, MD_ANY) > 0 && can_draw(S, g)
        si!(S, g, F_PHASE, PH_DC_RESET); return
    end
    si!(S, g, F_PHASE, PH_DRAW_CHOICE)
end

function execute_draw_cards_reset_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    (a == A_YES && ask_reset_food!(S, C, g, p)) && return
    if reset_yes(S, g, a)
        ask_reset_src!(S, C, g, p, a) && return
        pay_reset_food!(S, C, g, p, WETLAND, a)
        for i in 1:3
            c = gi(S, g, iTRAY(i))
            if c != 0
                disc_push!(S, g, c); si!(S, g, iTRAY(i), 0)
            end
        end
        for i in 1:3
            c = draw_from_deck!(S, g)
            c == 0 && break
            si!(S, g, iTRAY(i), c)
        end
    end
    si!(S, g, F_PHASE, PH_DRAW_CHOICE)
end

function execute_draw_card_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    if A_TRAY_DECK <= a <= A_TRAY_DECK + 3
        slot = a - A_TRAY_DECK
        if slot < 3
            c = gi(S, g, iTRAY(slot + 1))
            if c != 0
                si!(S, g, iTRAY(slot + 1), 0); hand_push!(S, g, p, c)
                hk_set!(S, g, c)
            end
        else
            c = draw_from_deck!(S, g)
            c != 0 && hand_push!(S, g, p, c)
        end
        ai!(S, g, F_DC_REM, -1)
        if gi(S, g, F_DC_REM) <= 0 || !any_source(S, g)
            gi(S, g, F_DC_AMT) < 0 ? finish_draw_cards!(S, C, g) :
                check_draw_cards_bonus!(S, C, g)
            gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        end
    end
end

function check_draw_cards_bonus!(S, C, g)
    p = gi(S, g, F_CUR)
    nw = cols_used(S, g, p, WETLAND)
    if oc_discard(nw) && (gi(S, g, iFOOD(p, NECTAR)) > 0 || any_eggs(S, g, p)) && any_source(S, g)
        si!(S, g, F_PHASE, PH_DC_BONUS); return
    end
    finish_draw_cards!(S, C, g)
end

function execute_draw_cards_bonus_choice!(S, C, g, a)
    p = gi(S, g, F_CUR)
    if a == A_DECLINE
        finish_draw_cards!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
        return
    end
    if A_FOOD <= a <= A_FOOD + 5
        FANPACKS && fan_upgrade_food!(S, g, NECTAR)
        spend_food!(S, g, p, NECTAR, WETLAND, 1)
    elseif A_BOARD <= a <= A_BOARD + 14
        k = a - A_BOARD + 1
        if 1 <= k <= gi(S, g, iNB(p))
            (FANPACKS && gi(S, g, iBEGG(p, k)) > 0) && fan_upgrade_egg!(S, g)
            gi(S, g, iBEGG(p, k)) > 0 && ai!(S, g, iBEGG(p, k), -1)
        end
    end
    t = 0
    for i in 3:-1:1
        gi(S, g, iTRAY(i)) != 0 && (t = i)
    end
    if EXTRA_CARD_CHOICE && (t != 0 || gi(S, g, F_DECK_N) > 0)
        si!(S, g, F_DC_AMT, -1); si!(S, g, F_DC_REM, 1); si!(S, g, F_PHASE, PH_DRAW_CHOICE)
        return
    end
    if t != 0
        c = gi(S, g, iTRAY(t)); si!(S, g, iTRAY(t), 0); hand_push!(S, g, p, c)
        hk_set!(S, g, c)
    else
        c = draw_from_deck!(S, g)
        c != 0 && hand_push!(S, g, p, c)
    end
    finish_draw_cards!(S, C, g)
    gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
end

function finish_draw_cards!(S, C, g)
    si!(S, g, F_DC_REM, 0); si!(S, g, F_DC_AMT, 0)
    si!(S, g, F_PHASE, PH_NORMAL)
    start_brown_activation!(S, C, g, WETLAND)
end

function clear_pending_power!(S, g)
    si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
    si!(S, g, F_PCK, K_NONE); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, 0); si!(S, g, F_PCP, 0)
    pc_clear!(S, g)
    vca_clear!(S, g)
end

function start_brown_activation!(S, C, g, hab)
    p = gi(S, g, F_CUR)
    if birds_in_hab(S, g, p, hab) == 0
        si!(S, g, F_PHASE, PH_NORMAL); return
    end
    mc = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == hab && (mc = max(mc, gi(S, g, iBCOL(p, k))))
    end
    si!(S, g, F_PHASE, PH_BROWN)
    si!(S, g, F_ACT_HAB, hab); si!(S, g, F_ACT_COL, mc)
    pc_clear!(S, g)
    brown_pink_run!(S, C, g, 1)
end

function brown_pink_run!(S, C, g, entry)
    mode = entry; nest = 0
    for _ in 1:64
        if mode == 1
            mode = advance_brown_body!(S, C, g)
        else
            mode = process_pink_body!(S, C, g, mode == 3)
            mode == 1 && (nest += 1)
        end
        mode == 0 && break
    end
    mode != 0 && si!(S, g, F_ERR, 7)
    for _ in 1:nest
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    end
end

function advance_brown_body!(S, C, g)
    hab = gi(S, g, F_ACT_HAB)
    if hab == 0
        si!(S, g, F_PHASE, PH_NORMAL); return 0
    end
    p = gi(S, g, F_CUR)
    for _ in 1:6
        col = gi(S, g, F_ACT_COL)
        col < 0 && break
        k = bird_at(S, g, p, hab, col)
        if k > 0 && cv(C, gi(S, g, iBCARD(p, k)), C_COLOR) == COL_BROWN && cv(C, gi(S, g, iBCARD(p, k)), C_POW) == 1
            r = execute_power!(S, C, g, p, k, false, 0)
            if r == R_CHOICE
                si!(S, g, F_PPB_P, p); si!(S, g, F_PPB_K, k)
                set_pending_request!(S, g)
                return 0
            end
            pc_clear!(S, g)
        end
        ai!(S, g, F_ACT_COL, -1)
    end
    si!(S, g, F_PHASE, PH_NORMAL)
    si!(S, g, F_ACT_HAB, 0); si!(S, g, F_ACT_COL, -1)
    clear_pending_power!(S, g)
    return 0
end

function pq_push!(S, g, o, k)
    n = gi(S, g, F_PQ_N)
    if n >= PQ_CAP
        si!(S, g, F_ERR, 14); return
    end
    si!(S, g, iPQP(n + 1), o); si!(S, g, iPQK(n + 1), k); si!(S, g, F_PQ_N, n + 1)
end
function note_turn_event!(S, g, e)
    n = gi(S, g, F_LAT)
    for i in 1:n
        gi(S, g, iLATL(i)) == e && return
    end
    if n >= LAT_CAP
        si!(S, g, F_ERR, 16); return
    end
    si!(S, g, iLATL(n + 1), e); si!(S, g, F_LAT, n + 1)
end

function pred_note!(S, g, p)
    ph = gi(S, g, F_PHASE)
    if p == gi(S, g, F_CUR) && ph != PH_PINK && ph != PH_END_ROUND && ph != PH_END_GAME
        note_turn_event!(S, g, PT_PREDATOR)
    end
    return nothing
end

function pta_trig(S, g)
    m = 0
    for i in 1:gi(S, g, F_PTA)
        m |= 1 << (gi(S, g, iPTAL(i)) - 1)
    end
    return m
end

function tucked_total(S, g, p)
    t = 0
    for k in 1:gi(S, g, iNB(p))
        t += gi(S, g, iBTUCK(p, k))
    end
    return t
end
function tucked_birds(S, g, p)
    n = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBTUCK(p, k)) > 0 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), 25))
    end
    return n
end
@inline begin_turn_tracking!(S, g) = si!(S, g, F_TST, tucked_total(S, g, gi(S, g, F_CUR)))

function check_pink_triggers!(S, C, g, em, n, d1, d2, d3)
    o = opp(gi(S, g, F_CUR))
    for k in 1:gi(S, g, iNB(o))
        c = gi(S, g, iBCARD(o, k))
        (cv(C, c, C_COLOR) == COL_PINK && cv(C, c, C_POW) == 1 && (cv(C, c, C_PTRIG) & em) != 0) || continue
        queued = false
        for i in 1:gi(S, g, F_PQ_N)
            (gi(S, g, iPQP(i)) == o && gi(S, g, iPQK(i)) == k) && (queued = true)
        end
        queued || pq_push!(S, g, o, k)
    end
    if gi(S, g, F_PQ_N) > 0
        for i in 1:n
            si!(S, g, iPTAL(i), gi(S, g, iLATL(i)))
        end
        m = n
        d1 && (m += 1; si!(S, g, iPTAL(m), PT_RODENT))
        d2 && (m += 1; si!(S, g, iPTAL(m), PT_NECTAR))
        d3 && (m += 1; si!(S, g, iPTAL(m), PT_TUCK))
        si!(S, g, F_PTA, m)
        process_pink_body!(S, C, g) == 1 && si!(S, g, F_ERR, 15)
    end
end

function pink_woken(S, g)
    m = 0
    for i in 1:gi(S, g, F_PQ_N)
        m |= 1 << (gi(S, g, iPQK(i)) - 1)
    end
    return m & ~gi(S, g, iPINKUSED(gi(S, g, iPQP(1))))
end
function ask_pink_order!(S, g, o, m)
    si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
    si!(S, g, F_PCK, K_PINK_ORDER); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_BOARD); si!(S, g, F_PCP, o)
    vca_clear!(S, g)
    for k in 1:BOARD_CAP
        (m >> (k - 1)) & 1 == 1 && vca_add!(S, g, A_BOARD + k - 1)
    end
end
function pink_first!(S, g, k)
    at = 0
    for i in 1:gi(S, g, F_PQ_N)
        gi(S, g, iPQK(i)) == k && (at = i)
    end
    at <= 1 && return nothing
    o = gi(S, g, iPQP(at))
    for i in at:-1:2
        si!(S, g, iPQP(i), gi(S, g, iPQP(i - 1))); si!(S, g, iPQK(i), gi(S, g, iPQK(i - 1)))
    end
    si!(S, g, iPQP(1), o); si!(S, g, iPQK(1), k)
    return nothing
end

function process_pink_body!(S, C, g, chosen = false)
    for t in 1:PQ_CAP + 1
        n = gi(S, g, F_PQ_N)
        n == 0 && return 0
        si!(S, g, F_PHASE, PH_PINK)
        o = gi(S, g, iPQP(1)); k = gi(S, g, iPQK(1))
        if !(chosen && t == 1)
            m = pink_woken(S, g)
            if count_ones(m) > 1 && (m >> (k - 1)) & 1 == 1
                ask_pink_order!(S, g, o, m)
                return 0
            end
        end
        for i in 1:n-1
            si!(S, g, iPQP(i), gi(S, g, iPQP(i + 1))); si!(S, g, iPQK(i), gi(S, g, iPQK(i + 1)))
        end
        si!(S, g, F_PQ_N, n - 1)
        r = execute_power!(S, C, g, o, k, true, pta_trig(S, g))
        if r == R_CHOICE
            si!(S, g, F_PPB_P, o); si!(S, g, F_PPB_K, k)
            set_pending_request!(S, g)
            return 0
        end
        r != R_NOTTRIG && si!(S, g, iPINKUSED(o), gi(S, g, iPINKUSED(o)) | (1 << (k - 1)))
        if gi(S, g, F_PQ_N) == 0
            if gi(S, g, F_RESUME) == 1
                si!(S, g, F_RESUME, 0)
                si!(S, g, F_PHASE, PH_BROWN)
                return 1
            end
            si!(S, g, F_PHASE, PH_NORMAL)
            return 0
        end
    end
    return 0
end

@inline turns_in_round(r) = 9 - r

function refill_tray!(S, g)
    for i in 1:3
        if gi(S, g, iTRAY(i)) == 0
            c = draw_from_deck!(S, g)
            c == 0 && break
            si!(S, g, iTRAY(i), c)
        end
    end
end

function reset_tray!(S, g)
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        if c != 0
            disc_push!(S, g, c); si!(S, g, iTRAY(i), 0)
        end
    end
    for i in 1:3
        c = draw_from_deck!(S, g)
        c == 0 && break
        si!(S, g, iTRAY(i), c)
    end
end

function advance_turn!(S, C, g)
    (FANPACKS && gi(S, g, F_FAN_SWIFT) != 0) && return
    p = gi(S, g, F_CUR)
    if TEMP_CARDS && gi(S, g, iTEMP(1)) != 0
        temp_resolve!(S, g, p) && return
    end
    if gi(S, g, iPDISC(p)) > 0
        hl = gi(S, g, iHLEN(p))
        if hl == 0
            si!(S, g, iPDISC(p), 0)
        else
            si!(S, g, F_PHASE, PH_BROWN)
            si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
            si!(S, g, F_PCK, K_END_TURN_DISCARD); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, CT_HAND)
            si!(S, g, F_PCP, p)
            vca_clear!(S, g)
            for i in 1:hl
                vca_add!(S, g, A_HAND + i - 1)
            end
            return
        end
    end
    (FANPACKS && gi(S, g, F_LAT) != 0) && fan_derive!(S, C, g, p)
    n = gi(S, g, F_LAT)
    if n != 0
        em = 0; gf = false
        for i in 1:n
            e = gi(S, g, iLATL(i))
            em |= 1 << (e - 1)
            e == PT_GAIN_FOOD && (gf = true)
        end
        d1 = gf && gi(S, g, iFGT(5)) > 0
        d2 = gi(S, g, iFGT(NECTAR)) > 0
        d3 = tucked_total(S, g, p) > gi(S, g, F_TST)
        d1 && (em |= 1 << (PT_RODENT - 1)); d2 && (em |= 1 << (PT_NECTAR - 1)); d3 && (em |= 1 << (PT_TUCK - 1))
        si!(S, g, F_LAT, 0)
        check_pink_triggers!(S, C, g, em, n, d1, d2, d3)
        gi(S, g, F_PHASE) == PH_PINK && return
    end
    for f in 1:6
        si!(S, g, iFGT(f), 0)
    end
    si!(S, g, F_ELT, 0)
    si!(S, g, F_INVFEED, 0)
    FANPACKS && fan_turn_clear!(S, g)
    for _ in 1:2
        maybe_reshuffle_deck!(S, g)
        refill_tray!(S, g)
    end
    si!(S, g, F_CUR, opp(gi(S, g, F_CUR)))
    begin_turn_tracking!(S, g)
    FANPACKS && fan_turn_start!(S, C, g)
    c1 = gi(S, g, iCUBES(1)); c2 = gi(S, g, iCUBES(2))
    c1 == c2 && ai!(S, g, F_TURN, 1)
    if c1 == 0 && c2 == 0
        start_end_phase!(S, C, g, PH_END_ROUND)
        offer_end_choice!(S, C, g, false)
    else
        si!(S, g, iPINKUSED(gi(S, g, F_CUR)), 0)
    end
end

function start_end_phase!(S, C, g, ph)
    si!(S, g, F_PHASE, ph)
    si!(S, g, F_EPP, gi(S, g, F_FIRST))
    si!(S, g, F_EPB, 0)
    si!(S, g, F_ACTIVATED, 0)
    pc_clear!(S, g)
end

@inline function end_power_left(S, C, g, p, k, color)
    c = gi(S, g, iBCARD(p, k))
    return cv(C, c, C_COLOR) == color && cv(C, c, C_POW) == 1 && (gi(S, g, F_ACTIVATED) >> (k - 1)) & 1 == 0
end

function offer_end_choice!(S, C, g, skip)
    for _ in 1:4
        ph = gi(S, g, F_PHASE)
        color = ph == PH_END_ROUND ? COL_TEAL : COL_YELLOW
        p = gi(S, g, F_EPP)
        if !skip
            any_left = false
            for k in 1:gi(S, g, iNB(p))
                end_power_left(S, C, g, p, k, color) && (any_left = true)
            end
            if any_left
                si!(S, g, F_PCK, ph == PH_END_ROUND ? K_SEL_TEAL : K_SEL_YELLOW)
                vca_clear!(S, g)
                for k in 1:gi(S, g, iNB(p))
                    end_power_left(S, C, g, p, k, color) && vca_add!(S, g, A_BOARD + k - 1)
                end
                vca_add!(S, g, A_DECLINE)
                return
            end
        end
        skip = false
        if p == gi(S, g, F_FIRST)
            si!(S, g, F_EPP, opp(p))
            si!(S, g, F_ACTIVATED, 0)
            pc_clear!(S, g)
            continue
        end
        si!(S, g, F_PHASE, PH_NORMAL); si!(S, g, F_EPP, 0); si!(S, g, F_EPB, 0); si!(S, g, F_ACTIVATED, 0)
        clear_pending_power!(S, g)
        if ph == PH_END_ROUND
            finish_end_round!(S, C, g) && continue
        else
            finish_end_game!(S, C, g)
        end
        return
    end
end

const EM_B = FANPACKS ? 10 : 9; const EM_N = FANPACKS ? 6 : 7; const EM_M = (UInt64(1) << EM_B) - UInt64(1)
@inline function end_marks_pack(S, g, p)
    w1 = UInt64(0); w2 = UInt64(0); w3 = UInt64(0); c = 0
    m = gi(S, g, F_ACTIVATED)
    for k in 1:gi(S, g, iNB(p))
        (m >> (k - 1)) & 1 == 1 || continue
        id = UInt64(gi(S, g, iBCARD(p, k)))
        if c < EM_N
            w1 |= id << (EM_B * c)
        elseif c < 2 * EM_N
            w2 |= id << (EM_B * (c - EM_N))
        else
            w3 |= id << (EM_B * (c - 2 * EM_N))
        end
        c += 1
    end
    return w1, w2, w3
end
@inline function packed_has(w, id)
    for s in 0:EM_N-1
        Int((w >> (EM_B * s)) & EM_M) == id && return true
    end
    return false
end
function end_marks_restore!(S, g, p, w1, w2, w3, ck)
    m = 0; kk = 0
    for k in 1:gi(S, g, iNB(p))
        id = gi(S, g, iBCARD(p, k))
        (packed_has(w1, id) || packed_has(w2, id) || packed_has(w3, id)) && (m |= 1 << (k - 1))
        id == ck && (kk = k)
    end
    si!(S, g, F_ACTIVATED, m)
    return kk
end

function execute_end_power!(S, C, g, k)
    p = gi(S, g, F_EPP)
    if k < 1 || k > gi(S, g, iNB(p))
        offer_end_choice!(S, C, g, false); return
    end
    si!(S, g, F_ACTIVATED, gi(S, g, F_ACTIVATED) | (1 << (k - 1)))
    ck = gi(S, g, iBCARD(p, k)); w1, w2, w3 = end_marks_pack(S, g, p)
    r = execute_power!(S, C, g, p, k, false, 0)
    kk = end_marks_restore!(S, g, p, w1, w2, w3, ck)
    if r == R_CHOICE
        si!(S, g, F_EPB, k)
        si!(S, g, F_PPB_P, p); si!(S, g, F_PPB_K, kk > 0 ? kk : k)
        set_pending_request!(S, g)
        return
    end
    si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
    pc_clear!(S, g)
    offer_end_choice!(S, C, g, false)
end

function finish_end_round!(S, C, g)
    for f in 1:6
        si!(S, g, iFGT(f), 0)
    end
    si!(S, g, F_ELT, 0)
    si!(S, g, F_INVFEED, 0)
    FANPACKS && fan_turn_clear!(S, g)
    si!(S, g, iFOOD(1, NECTAR), 0); si!(S, g, iFOOD(2, NECTAR), 0)
    score_round_goal!(S, C, g)
    maybe_reshuffle_deck!(S, g)
    r = gi(S, g, F_ROUND)
    if r >= 4
        start_end_phase!(S, C, g, PH_END_GAME)
        return true
    end
    r += 1
    si!(S, g, F_ROUND, r); si!(S, g, F_TURN, 1)
    reset_tray!(S, g)
    maybe_reshuffle_deck!(S, g); refill_tray!(S, g)
    cubes = turns_in_round(r) + gi(S, g, F_NOGOAL)
    for p in 1:2
        si!(S, g, iCUBES(p), cubes)
        si!(S, g, iAU(p), 0)
        for h in 1:3
            si!(S, g, iCBH(p, h), 0)
        end
    end
    si!(S, g, F_FIRST, opp(gi(S, g, F_FIRST)))
    si!(S, g, F_CUR, gi(S, g, F_FIRST))
    begin_turn_tracking!(S, g)
    FANPACKS && fan_turn_start!(S, C, g)
    si!(S, g, iPINKUSED(gi(S, g, F_CUR)), 0)
    return false
end

function finish_end_game!(S, C, g)
    si!(S, g, F_OVER, 1)
    s1 = calculate_score(S, C, g, 1); s2 = calculate_score(S, C, g, 2)
    if s1 > s2
        si!(S, g, F_WINNER, 1)
    elseif s2 > s1
        si!(S, g, F_WINNER, 2)
    else
        f1 = total_food(S, g, 1); f2 = total_food(S, g, 2)
        si!(S, g, F_WINNER, f1 > f2 ? 1 : f2 > f1 ? 2 : 0)
    end
end

function start_setup!(S, C, g)
    si!(S, g, F_SETUP_KEPT, 0)
    setup_offer!(S, C, g)
end

function digits_count(v)
    n = 0
    for _ in 1:6
        v == 0 && break
        n += 1; v ÷= 8
    end
    return n
end
function digits_has(v, d)
    for _ in 1:6
        v == 0 && break
        v % 8 == d && return true
        v ÷= 8
    end
    return false
end
function digits_push!(S, g, f, d)
    v = gi(S, g, f)
    if digits_count(v) >= 5
        si!(S, g, F_ERR, 4); return
    end
    si!(S, g, f, 8 * v + d)
end

function setup_offer!(S, C, g)
    for _ in 1:3
        p = gi(S, g, F_SETUP_P)
        remaining = 5 - gi(S, g, F_SETUP_KEPT)
        if remaining > 0
            kc = gi(S, g, F_SETUP_KC)
            nh = gi(S, g, iHLEN(p))
            avail_food = 0
            for f in 1:5
                avail_food += gi(S, g, iFOOD(p, f))
            end
            if remaining >= (nh - digits_count(kc)) + avail_food
                for i in 0:nh-1
                    digits_push!(S, g, F_SETUP_KC, i + 1)
                end
                for f in 1:5
                    for _ in 1:gi(S, g, iFOOD(p, f))
                        digits_push!(S, g, F_SETUP_KF, f)
                    end
                end
                si!(S, g, F_SETUP_KEPT, 5)
            else
                vca_clear!(S, g)
                for i in 0:nh-1
                    (!digits_has(kc, i + 1) && i < 40) && vca_add!(S, g, A_HAND + i)
                end
                for f in 1:5
                    gi(S, g, iFOOD(p, f)) > 0 && vca_add!(S, g, A_FOOD + f - 1)
                end
                si!(S, g, F_PCK, K_SETUP_ITEM)
                return
            end
        end
        if gi(S, g, iBONLEN(p)) > 1
            vca_clear!(S, g); vca_add!(S, g, A_NUMERIC); vca_add!(S, g, A_NUMERIC + 1)
            si!(S, g, F_PCK, K_SETUP_BONUS)
            return
        end
        finish_player_setup!(S, C, g) || return
    end
end

function execute_setup_choice!(S, C, g, a)
    p = gi(S, g, F_SETUP_P)
    k = gi(S, g, F_PCK)
    if k == K_SETUP_ITEM
        if A_HAND <= a <= A_HAND + 39
            ai!(S, g, F_SETUP_KEPT, 1)
            digits_push!(S, g, F_SETUP_KC, a - A_HAND + 1)
        elseif A_FOOD <= a <= A_FOOD + 5
            f = a - A_FOOD + 1
            ai!(S, g, F_SETUP_KEPT, 1)
            digits_push!(S, g, F_SETUP_KF, f)
            ai!(S, g, iFOOD(p, f), -1)
        end
        setup_offer!(S, C, g)
    elseif k == K_SETUP_BONUS
        if gi(S, g, iBONLEN(p)) >= 2
            if a - A_NUMERIC == 0
                d = gi(S, g, iBON(p, 2))
            else
                d = gi(S, g, iBON(p, 1)); si!(S, g, iBON(p, 1), gi(S, g, iBON(p, 2)))
            end
            si!(S, g, iBON(p, 2), 0); si!(S, g, iBONLEN(p), 1)
            bdisc_push!(S, g, d)
        end
        si!(S, g, F_SETUP_BSEL, gi(S, g, F_SETUP_BSEL) | (1 << (p - 1)))
        finish_player_setup!(S, C, g) && setup_offer!(S, C, g)
    end
end

function finish_player_setup!(S, C, g)
    p = gi(S, g, F_SETUP_P)
    kc = gi(S, g, F_SETUP_KC); kf = gi(S, g, F_SETUP_KF)
    nh = gi(S, g, iHLEN(p))
    n = 0
    for i in 1:nh
        c = gi(S, g, iHAND(p, i))
        if digits_has(kc, i)
            n += 1; si!(S, g, iHAND(p, n), c)
        else
            disc_push!(S, g, c)
        end
    end
    for i in n+1:nh
        si!(S, g, iHAND(p, i), 0)
    end
    si!(S, g, iHLEN(p), n)
    for f in 1:5
        si!(S, g, iFOOD(p, f), 0)
    end
    for _ in 1:6
        kf == 0 && break
        ai!(S, g, iFOOD(p, kf % 8), 1); kf ÷= 8
    end
    si!(S, g, iFOOD(p, NECTAR), 1)
    pc_clear!(S, g)
    if p == 1
        si!(S, g, F_SETUP_P, 2)
        si!(S, g, F_SETUP_KEPT, 0)
        return true
    end
    si!(S, g, F_PHASE, PH_NORMAL)
    si!(S, g, F_SETUP_P, 0); si!(S, g, F_SETUP_KEPT, 0)
    si!(S, g, F_PCK, K_NONE)
    vca_clear!(S, g)
    si!(S, g, F_CUR, 1)
    return false
end

function handle_pending_discards!(S, g, p)
    gi(S, g, iPDISC(p)) <= 0 && return
    hl = gi(S, g, iHLEN(p))
    if hl == 0
        si!(S, g, iPDISC(p), 0); return
    end
    i = pc_find_exact(S, g, K_END_TURN_DISCARD, 0, 0)
    i == 0 && return
    if pc_tag(S, g, i) == T_INT && 0 <= pc_val(S, g, i) < hl
        disc_push!(S, g, hand_remove!(S, g, p, pc_val(S, g, i) + 1))
        temp_discard_done!(S, g, p)
        return
    end
    si!(S, g, iPDISC(p), 0)
end

function execute_power_choice!(S, C, g, a)
    key = gi(S, g, F_PCK); kp = gi(S, g, F_PCKP)
    pc_record!(S, g, a)
    vm = vca_legal(S, g); nv = count_ones(vm[1]) + count_ones(vm[2]) + count_ones(vm[3])
    vca_clear!(S, g)
    si!(S, g, F_PCK, K_NONE); si!(S, g, F_PCKP, 0); si!(S, g, F_PCT, 0)
    si!(S, g, F_PCP, 0)
    ph = gi(S, g, F_PHASE)
    p = gi(S, g, F_CUR)
    if ph == PH_BROWN
        if key == K_TEMP_KEEP
            temp_keep!(S, g, p, a - A_HAND + 1, nv)
            si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
            pc_clear!(S, g)
            si!(S, g, F_PHASE, PH_NORMAL)
            advance_turn!(S, C, g)
            return
        end
        if key == K_END_TURN_DISCARD && kp == 0
            handle_pending_discards!(S, g, p)
            pc_clear!(S, g)
            si!(S, g, F_PCP, 0)
            si!(S, g, F_PHASE, PH_NORMAL)
            advance_turn!(S, C, g)
            return
        end
        if gi(S, g, F_PPB_P) != 0
            r = execute_power!(S, C, g, p, gi(S, g, F_PPB_K), false, 0)
            if r == R_CHOICE
                set_pending_request!(S, g); return
            end
        end
        ai!(S, g, F_ACT_COL, -1)
        si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
        pc_clear!(S, g)
        brown_pink_run!(S, C, g, 1)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    elseif ph == PH_WHITE
        if gi(S, g, F_PPB_P) != 0
            r = execute_power!(S, C, g, p, gi(S, g, F_PPB_K), false, 0)
            if r == R_CHOICE
                set_pending_request!(S, g); return
            end
        end
        si!(S, g, F_PHASE, PH_NORMAL)
        clear_pending_power!(S, g)
        advance_turn!(S, C, g)
    elseif ph == PH_PINK
        key == K_PINK_ORDER && pink_first!(S, g, a - A_BOARD + 1)
        if gi(S, g, F_PPB_P) != 0
            o = opp(p); k = gi(S, g, F_PPB_K)
            r = execute_power!(S, C, g, o, k, false, pta_trig(S, g))
            if r == R_CHOICE
                set_pending_request!(S, g); return
            end
            r != R_NOTTRIG && si!(S, g, iPINKUSED(o), gi(S, g, iPINKUSED(o)) | (1 << (k - 1)))
        end
        si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
        pc_clear!(S, g)
        if gi(S, g, F_PQ_N) == 0
            if gi(S, g, F_RESUME) == 1
                si!(S, g, F_RESUME, 0)
                si!(S, g, F_PHASE, PH_BROWN)
                brown_pink_run!(S, C, g, 1)
                gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
            else
                si!(S, g, F_PHASE, PH_NORMAL)
                advance_turn!(S, C, g)
            end
        else
            res = gi(S, g, F_RESUME)
            brown_pink_run!(S, C, g, key == K_PINK_ORDER ? 3 : 2)
            if res == 0 && gi(S, g, F_PQ_N) == 0 && gi(S, g, F_PHASE) == PH_NORMAL && gi(S, g, F_PCK) == K_NONE
                advance_turn!(S, C, g)
            end
        end
    elseif ph == PH_FOOD_SEL
        n = gi(S, g, F_FS_REM)
        if 1 <= n <= FS_CAP
            if key == K_FOOD_RESET
                si!(S, g, iFSR(n), a == A_YES ? 2 : 1)
            elseif key == K_FOOD_DIE
                si!(S, g, iFSD(n), a - A_FEEDER + 1)
            elseif key == K_FOOD_FOOD
                si!(S, g, iFSF(n), a - A_FOOD + 1)
            end
        end
        advance_food_selection!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    elseif ph == PH_EGG_DISCARD
        if CACHE_PAY_CHOICE && key == K_PAY_SRC
            f, s = take_pay_src!(S, g, a)
            FANPACKS && fan_upgrade_food!(S, g, f)
            pay_unit!(S, g, p, f, GRASSLAND, s, true)
        elseif A_HAND <= a <= A_HAND + 39
            k = a - A_HAND + 1
            (FANPACKS && 1 <= k <= gi(S, g, iHLEN(p))) && fan_upgrade_card!(S, g, gi(S, g, iHAND(p, k)))
            (1 <= k <= gi(S, g, iHLEN(p))) && disc_push!(S, g, hand_remove!(S, g, p, k))
        elseif A_FOOD <= a <= A_FOOD + 5
            ask_pay_src!(S, C, g, p, a - A_FOOD + 1, 1, MD_ANY) && return
            FANPACKS && fan_upgrade_food!(S, g, a - A_FOOD + 1)
            spend_food_any!(S, C, g, p, a - A_FOOD + 1, GRASSLAND, 1, true, 0, MD_ANY)
        end
        ai!(S, g, F_ED_REM, -1); ai!(S, g, F_EB_USED, 1)
        advance_egg_discard!(S, C, g)
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    elseif ph == PH_EGG_PAY
        if A_BOARD <= a <= A_BOARD + 14
            k = a - A_BOARD + 1
            if k <= gi(S, g, iNB(p)) && gi(S, g, iBEGG(p, k)) > 0
                ai!(S, g, iBEGG(p, k), -1); ai!(S, g, F_PEGG, -1)
            end
        end
        if gi(S, g, F_PEGG) > 0
            start_egg_payment_phase!(S, C, g, p)
        else
            gi(S, g, F_PB_CARD) != 0 && finish_play_bird!(S, C, g, p, gi(S, g, F_PB_CARD), gi(S, g, F_PB_HAB), gi(S, g, F_PB_COL))
            if gi(S, g, F_PHASE) == PH_EGG_PAY
                si!(S, g, F_PHASE, PH_NORMAL)
                pc_clear!(S, g)
                advance_turn!(S, C, g)
            end
        end
    elseif ph == PH_FOOD_PAY
        if CACHE_PAY_CHOICE && (key == K_PAY_SRC || (FANPACKS && key == K_PAY_KIND))
            f, s = take_pay_src!(S, g, a); h = gi(S, g, F_PF_HAB); y = f
            if key == K_PAY_SRC
                ask_pay_kind!(S, C, g, p, f, s) && return
            else
                s = joker_place(S, C, g, p); y = clamp(a - A_FOOD + 1, 1, 6)
            end
            pay_unit!(S, g, p, y, h, s, true); ai!(S, g, iPFS(f), -1)
            pay_selected!(S, C, g, p, h) && return
            finish_food_payment!(S, C, g, p)
        elseif A_FOOD <= a <= A_FOOD + 5 || a == A_CONFIRM || A_HAND <= a <= A_HAND + 39
            execute_food_payment_choice!(S, C, g, p, a)
        end
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    elseif ph == PH_END_ROUND || ph == PH_END_GAME
        if key == (ph == PH_END_ROUND ? K_SEL_TEAL : K_SEL_YELLOW)
            if a == A_DECLINE
                offer_end_choice!(S, C, g, true)
            else
                t, v = decode_choice(a)
                execute_end_power!(S, C, g, v + 1)
            end
        elseif gi(S, g, F_PPB_P) != 0
            ep = gi(S, g, F_EPP); ck = gi(S, g, iBCARD(ep, gi(S, g, F_PPB_K)))
            w1, w2, w3 = end_marks_pack(S, g, ep)
            r = execute_power!(S, C, g, ep, gi(S, g, F_PPB_K), false, 0)
            kk = end_marks_restore!(S, g, ep, w1, w2, w3, ck)
            if r == R_CHOICE
                kk > 0 && si!(S, g, F_PPB_K, kk)
                set_pending_request!(S, g); return
            end
            si!(S, g, F_PPB_P, 0); si!(S, g, F_PPB_K, 0)
            pc_clear!(S, g)
            offer_end_choice!(S, C, g, false)
        end
    else
        si!(S, g, F_PHASE, PH_NORMAL)
        clear_pending_power!(S, g)
        advance_turn!(S, C, g)
    end
end

function apply!(S, C, g, a)
    apply_body!(S, C, g, a)
    FANPACKS && fan_swift_action!(S, C, g)
    return nothing
end
function apply_body!(S, C, g, a)
    si!(S, g, F_EV_N, 0)
    ph = gi(S, g, F_PHASE)
    if ph == PH_SETUP
        execute_setup_choice!(S, C, g, a)
    elseif ph == PH_HAB_SEL
        if bird_first(S, g, gi(S, g, F_CUR))
            si!(S, g, F_PPB_HAB, a - A_HAB_SEL + 1)
            play_bird_chosen!(S, C, g)
        else
            si!(S, g, F_PPB_HAB, a - A_HAB_SEL + 1); si!(S, g, F_PPB_HIDX, -1)
            si!(S, g, F_PHASE, PH_BIRD_SEL)
        end
    elseif ph == PH_BIRD_SEL
        hidx = a - A_BIRD_SEL
        si!(S, g, F_PPB_HIDX, hidx)
        if bird_first(S, g, gi(S, g, F_CUR))
            si!(S, g, F_PHASE, PH_HAB_SEL)
        else
            play_bird_chosen!(S, C, g)
        end
    elseif ph == PH_SLOT_SEL
        k = gi(S, g, F_PCK)
        if k == K_ON_TOP || k == K_ON_TOP_BIRD
            execute_play_on_top_choice!(S, C, g, a)
        elseif k == K_SIDEWAYS
            execute_sideways_choice!(S, C, g, a)
        else
            execute_slot_selection!(S, C, g, a - A_SLOT_SEL)
        end
    elseif ph == PH_EGG_PLACE
        execute_egg_placement_choice!(S, C, g, a)
    elseif ph == PH_DRAW_CHOICE
        execute_draw_card_choice!(S, C, g, a)
    elseif ph == PH_GF_RESET
        execute_gain_food_reset_choice!(S, C, g, a)
    elseif ph == PH_GF_BONUS
        execute_gain_food_bonus_choice!(S, C, g, a)
    elseif ph == PH_LE_BONUS
        execute_lay_eggs_bonus_choice!(S, C, g, a)
    elseif ph == PH_DC_RESET
        execute_draw_cards_reset_choice!(S, C, g, a)
    elseif ph == PH_DC_BONUS
        execute_draw_cards_bonus_choice!(S, C, g, a)
    elseif ph != PH_NORMAL || a > 4
        execute_power_choice!(S, C, g, a)
    else
        p = gi(S, g, F_CUR)
        si!(S, g, F_PQ_N, 0)
        ai!(S, g, iCUBES(p), -1)
        si!(S, g, iAU(p), gi(S, g, iAU(p)) | (1 << (a - 1)))
        si!(S, g, F_LAT, 1); si!(S, g, iLATL(1), a)
        a >= 2 && ai!(S, g, iCBH(p, a - 1), 1)
        if a == A_PLAY_BIRD
            if bird_first(S, g, p)
                si!(S, g, F_PPB_HAB, 0); si!(S, g, F_PPB_HIDX, -1); si!(S, g, F_PHASE, PH_BIRD_SEL)
            else
                si!(S, g, F_PHASE, PH_HAB_SEL)
            end
            return
        elseif a == A_GAIN_FOOD
            execute_gain_food!(S, C, g, p)
        elseif a == A_LAY_EGGS
            execute_lay_eggs!(S, C, g, p)
        elseif a == A_DRAW_CARDS
            execute_draw_cards!(S, C, g, p)
        end
        gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    end
    return nothing
end

function step!(S, C, g, a)
    d0 = gi(S, g, F_DISC_N)
    si!(S, g, F_RESH, 0)
    apply!(S, C, g, a)
    (gi(S, g, F_RESH) == 0 && gi(S, g, F_DISC_N) < d0) && si!(S, g, F_RESH, 2)
    return nothing
end

function acting_player(S, g)
    ph = gi(S, g, F_PHASE)
    ph == PH_SETUP && return gi(S, g, F_SETUP_P)
    (ph == PH_END_ROUND || ph == PH_END_GAME) && return gi(S, g, F_PCP) > 0 ? gi(S, g, F_PCP) : gi(S, g, F_EPP)
    gi(S, g, F_PCP) > 0 && return gi(S, g, F_PCP)
    return gi(S, g, F_CUR)
end

@inline vca_mask(S, g) = @inbounds (S.U[g, U_VCA], S.U[g, U_VCA + 1], S.U[g, U_VCA + 2])

function legal_mask(S, C, g)
    m = (UInt64(0), UInt64(0), UInt64(0))
    gi(S, g, F_OVER) == 1 && return m
    ph = gi(S, g, F_PHASE)
    p = gi(S, g, F_CUR)
    if ph == PH_SETUP
        return vca_legal(S, g)
    elseif ph == PH_HAB_SEL
        if bird_first(S, g, p)
            k = gi(S, g, F_PPB_HIDX) + 1
            if 1 <= k <= min(gi(S, g, iHLEN(p)), 40)
                c = gi(S, g, iHAND(p, k))
                for h in 1:3
                    (has_hab(C, c, h) && card_playable(S, C, g, p, c, h, cols_used(S, g, p, h))) && (m = setbit(m, A_HAB_SEL + h - 1))
                end
            end
            return m
        end
        for h in 1:3
            ns = cols_used(S, g, p, h)
            for k in 1:min(gi(S, g, iHLEN(p)), 40)
                c = gi(S, g, iHAND(p, k))
                if has_hab(C, c, h) && card_playable(S, C, g, p, c, h, ns)
                    m = setbit(m, A_HAB_SEL + h - 1); break
                end
            end
        end
        return m
    elseif ph == PH_BIRD_SEL
        if bird_first(S, g, p)
            for k in 1:min(gi(S, g, iHLEN(p)), 40)
                c = gi(S, g, iHAND(p, k))
                for h in 1:3
                    if has_hab(C, c, h) && card_playable(S, C, g, p, c, h, cols_used(S, g, p, h))
                        m = setbit(m, A_BIRD_SEL + k - 1); break
                    end
                end
            end
            return m
        end
        h = gi(S, g, F_PPB_HAB)
        ns = cols_used(S, g, p, h)
        for k in 1:min(gi(S, g, iHLEN(p)), 40)
            c = gi(S, g, iHAND(p, k))
            (has_hab(C, c, h) && card_playable(S, C, g, p, c, h, ns)) && (m = setbit(m, A_BIRD_SEL + k - 1))
        end
        return m
    elseif ph == PH_SLOT_SEL
        gi(S, g, F_PCK) != K_NONE && return vca_legal(S, g)
        ns = cols_used(S, g, p, gi(S, g, F_PPB_HAB))
        ns < 5 && (m = setbit(m, A_SLOT_SEL + ns))
        return m
    elseif ph == PH_EGG_PLACE
        for k in 1:gi(S, g, iNB(p))
            gi(S, g, iBEGG(p, k)) < cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) && (m = setbit(m, A_BOARD + k - 1))
        end
        return setbit(m, A_DECLINE)
    elseif ph == PH_DRAW_CHOICE
        for i in 1:3
            gi(S, g, iTRAY(i)) != 0 && (m = setbit(m, A_TRAY_DECK + i - 1))
        end
        gi(S, g, F_DECK_N) > 0 && (m = setbit(m, A_TRAY_DECK + 3))
        return m
    elseif ph == PH_GF_RESET || ph == PH_LE_BONUS || ph == PH_DC_RESET
        (gi(S, g, F_PCK) == K_RESET_FOOD || (CACHE_PAY_CHOICE && gi(S, g, F_PCK) == K_PAY_SRC)) && return vca_legal(S, g)
        return setbit(setbit(m, A_YES), A_NO)
    elseif ph == PH_GF_BONUS
        for i in 0:min(gi(S, g, iHLEN(p)) - 1, 39)
            m = setbit(m, A_HAND + i)
        end
        return setbit(m, A_DECLINE)
    elseif ph == PH_DC_BONUS
        gi(S, g, iFOOD(p, NECTAR)) > 0 && (m = setbit(m, A_FOOD + NECTAR - 1))
        for k in 1:gi(S, g, iNB(p))
            gi(S, g, iBEGG(p, k)) > 0 && (m = setbit(m, A_BOARD + k - 1))
        end
        return setbit(m, A_DECLINE)
    elseif ph != PH_NORMAL
        return vca_legal(S, g)
    end
    gi(S, g, iCUBES(p)) <= 0 && return m
    pb = false
    for h in 1:3
        pb && break
        ns = cols_used(S, g, p, h)
        for k in 1:min(gi(S, g, iHLEN(p)), 40)
            c = gi(S, g, iHAND(p, k))
            if has_hab(C, c, h) && card_playable(S, C, g, p, c, h, ns)
                pb = true; break
            end
        end
    end
    pb && (m = setbit(m, A_PLAY_BIRD))
    m = setbit(m, A_GAIN_FOOD)
    gi(S, g, iNB(p)) > 0 && (m = setbit(m, A_LAY_EGGS))
    ntray = 0
    for i in 1:3
        gi(S, g, iTRAY(i)) != 0 && (ntray += 1)
    end
    gi(S, g, F_DECK_N) + ntray > 0 && (m = setbit(m, A_DRAW_CARDS))
    return m
end

function calculate_score(S, C, g, p)
    o = opp(p)
    s = 0
    for k in 1:gi(S, g, iNB(p))
        s += cv(C, gi(S, g, iBCARD(p, k)), C_VP) + gi(S, g, iBEGG(p, k)) + gi(S, g, iBTUCK(p, k))
        for f in 1:6
            s += gi(S, g, iBCF(p, k, f))
        end
    end
    for k in 1:gi(S, g, iBONLEN(p))
        s += bonus_score(S, C, g, p, gi(S, g, iBON(p, k)))
    end
    FANPACKS && (s += fan_score(S, C, g, p))
    for r in 1:4
        s += gi(S, g, iGP(p, r))
    end
    for h in 1:3
        my = gi(S, g, iNECT(p, h)); op = gi(S, g, iNECT(o, h))
        if my > op && my > 0
            s += 5
        elseif my == op && my > 0
            s += 3
        elseif my < op && my > 0
            s += 2
        end
    end
    return s
end

@inline is_no_goal(id, side) = id == 1 && side == 2

@inline play_bird_cubes(S, g, p) = max(0, turns_in_round(gi(S, g, F_ROUND)) + gi(S, g, F_NOGOAL) - gi(S, g, iCUBES(p)) -
    gi(S, g, iCBH(p, 1)) - gi(S, g, iCBH(p, 2)) - gi(S, g, iCBH(p, 3)))

function food_in_cost(C, c, f1, f2)
    (f1 > 0 && cv(C, c, C_FC + f1 - 1) > 0) && return true
    (f2 > 0 && cv(C, c, C_FC + f2 - 1) > 0) && return true
    return false
end
@inline function food_symbols(C, c, f1, f2)
    n = (f1 > 0 ? cv(C, c, C_FC + f1 - 1) : 0) + (f2 > 0 ? cv(C, c, C_FC + f2 - 1) : 0)
    return cv(C, c, C_OR) == 1 ? min(1, n) : n
end

function evaluate_goal(S, C, g, p, id, side)
    nb = gi(S, g, iNB(p))
    a = side == 1
    if id == 15
        if a
            n = 0
            for col in 0:4
                (bird_at(S, g, p, 1, col) > 0 && bird_at(S, g, p, 2, col) > 0 && bird_at(S, g, p, 3, col) > 0) && (n += 1)
            end
            return n
        end
        w1 = 0; w2 = 0; w3 = 0
        for k in 1:nb
            w = 1 + gi(S, g, iBDBL(p, k)); h = gi(S, g, iBHAB(p, k))
            h == 1 ? (w1 += w) : h == 2 ? (w2 += w) : (w3 += w)
        end
        return max(w1, w2, w3)
    elseif id == 13
        return a ? total_food(S, g, p) : gi(S, g, iHLEN(p))
    elseif id == 6 && !a
        e1 = 0; e2 = 0; e3 = 0
        for k in 1:nb
            h = gi(S, g, iBHAB(p, k)); e = gi(S, g, iBEGG(p, k))
            h == 1 ? (e1 += e) : h == 2 ? (e2 += e) : (e3 += e)
        end
        return min(e1, e2, e3)
    elseif id == 2 && !a
        return play_bird_cubes(S, g, p)
    end
    n = 0
    for k in 1:nb
        c = gi(S, g, iBCARD(p, k)); e = gi(S, g, iBEGG(p, k)); h = gi(S, g, iBHAB(p, k))
        nt = cv(C, c, C_NEST); col = cv(C, c, C_COLOR); vp = cv(C, c, C_VP); bk = cv(C, c, C_BEAK)
        w = 1 + gi(S, g, iBDBL(p, k))
        if id == 1
            a && (n += w * food_symbols(C, c, 5, 3))
        elseif id == 2
            vp <= 3 && (n += w)
        elseif id == 3 || id == 4 || id == 7 || id == 8
            want = id == 3 ? NEST_PLATFORM : id == 4 ? NEST_GROUND : id == 7 ? NEST_BOWL : NEST_CAVITY
            if nt == want || nt == NEST_WILD
                a ? (e >= 1 && (n += w)) : (n += e)
            end
        elseif id == 5
            a ? ((col == COL_WHITE || col == COL_NONE) && (n += w)) : (col == COL_BROWN && (n += w))
        elseif id == 6
            n += w
        elseif id == 9 || id == 12 || id == 14
            hh = id == 9 ? FOREST : id == 12 ? WETLAND : GRASSLAND
            h == hh && (n += a ? w : e)
        elseif id == 10
            if a
                if cv(C, c, C_OR) == 1
                    n += 1
                else
                    for j in 0:6
                        n += cv(C, c, C_FC + j)
                    end
                end
            else
                gi(S, g, iBTUCK(p, k)) >= 1 && (n += w)
            end
        elseif id == 11
            a ? (vp > 4 && (n += w)) : (e == 0 && (n += w))
        elseif id == 16
            n += w * (a ? food_symbols(C, c, 4, 2) : food_symbols(C, c, 1, 0))
        elseif id == 17
            (bk == 4 || bk == (a ? 2 : 3)) && (n += w)
        end
    end
    return n
end

function score_round_goal!(S, C, g)
    r = gi(S, g, F_ROUND)
    (1 <= r <= 4) || return
    id = gi(S, g, iGOAL(r)); side = gi(S, g, iGSIDE(r))
    if is_no_goal(id, side)
        si!(S, g, iGP(1, r), 0); si!(S, g, iGP(2, r), 0)
        ai!(S, g, F_NOGOAL, 1)
        return
    end
    c1 = evaluate_goal(S, C, g, 1, id, side); c2 = evaluate_goal(S, C, g, 2, id, side)
    first = r + 3; second = r; tie = r + 1
    if c1 > c2
        si!(S, g, iGP(1, r), c1 > 0 ? first : 0); si!(S, g, iGP(2, r), c2 > 0 ? second : 0)
    elseif c2 > c1
        si!(S, g, iGP(1, r), c1 > 0 ? second : 0); si!(S, g, iGP(2, r), c2 > 0 ? first : 0)
    else
        pts = c1 > 0 ? tie : 0
        si!(S, g, iGP(1, r), pts); si!(S, g, iGP(2, r), pts)
    end
end

function bird_in_column(S, C, g, p, h, col)
    for k in 1:gi(S, g, iNB(p))
        if gi(S, g, iBHAB(p, k)) == h
            bc = gi(S, g, iBCOL(p, k))
            (bc == col || (gi(S, g, iBSIDE(p, k)) == 1 && bc + 1 == col)) && return k
        end
    end
    return 0
end

function run_position(S, g, p, k, h)
    bc = gi(S, g, iBCOL(p, k))
    pos = bc + 1
    for j in 1:gi(S, g, iNB(p))
        (gi(S, g, iBHAB(p, j)) == h && gi(S, g, iBSIDE(p, j)) == 1 && gi(S, g, iBCOL(p, j)) < bc) && (pos -= 1)
    end
    return pos
end

function longest_monotone(S, C, g, p, h, use_wing)
    v1 = 0; v2 = 0; v3 = 0; v4 = 0; v5 = 0
    w = 0
    occ = 0
    mk = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h || continue
        col = run_position(S, g, p, k, h)
        c = gi(S, g, iBCARD(p, k))
        val = use_wing ? cv(C, c, C_WING) : cv(C, c, C_VP)
        wl = use_wing && cv(C, c, C_WILDWING) == 1
        col == 1 ? (v1 = val) : col == 2 ? (v2 = val) : col == 3 ? (v3 = val) : col == 4 ? (v4 = val) : (v5 = val)
        occ |= 1 << (col - 1)
        w = wl ? (w | (1 << (col - 1))) : (w & ~(1 << (col - 1)))
        FANPACKS && fan_bw(S, g, c, (use_wing ? 33 : 36) + h) == 2 && (mk |= 1 << (col - 1))
    end
    vals = (v1, v2, v3, v4, v5)
    strict = !use_wing
    count_ones(occ) < 3 && return 0
    best = 0
    for st in 1:5
        for len in 3:5
            en = st + len - 1
            en > 5 && break
            ok = true
            for c in st:en
                (occ >> (c - 1)) & 1 == 1 || (ok = false)
            end
            ok || continue
            asc = true; desc = true
            for c in st:en-1
                wild = ((w >> (c - 1)) & 1 == 1) || ((w >> c) & 1 == 1)
                if !wild
                    x = @inbounds vals[c]; y = @inbounds vals[c + 1]
                    strict ? (y > x || (asc = false)) : (y >= x || (asc = false))
                    strict ? (y < x || (desc = false)) : (y <= x || (desc = false))
                end
            end
            (asc || desc) && (best = max(best, FANPACKS ? min(5, len + count_ones((mk >> (st - 1)) & ((1 << len) - 1))) : len))
        end
    end
    return best
end

@inline seq_points(n) = n == 5 ? 8 : n == 4 ? 5 : n == 3 ? 3 : 0

function bonus_score(S, C, g, p, b)
    nb = gi(S, g, iNB(p))
    if b <= 22
        n = 0
        for k in 1:nb
            (cv(C, gi(S, g, iBCARD(p, k)), C_ELIG) >> (b - 1)) & 1 == 1 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        b == 3 && return 2n; b == 7 && return 3n; b == 8 && return 2n; b == 10 && return 2n
        b == 14 && return 2n; b == 18 && return 2n
        hi, ph, lo, pl = b == 1 ? (6, 6, 4, 3) : b == 2 ? (5, 7, 3, 4) : b == 4 ? (7, 7, 4, 3) : b == 5 ? (3, 6, 1, 3) :
                         b == 6 ? (5, 7, 3, 4) : b == 9 ? (3, 8, 1, 3) : b == 11 ? (4, 8, 2, 4) : b == 12 ? (5, 6, 3, 3) :
                         b == 13 ? (5, 7, 3, 4) : b == 15 ? (5, 6, 3, 3) : b == 16 ? (5, 7, 3, 4) : b == 17 ? (3, 8, 1, 3) :
                         b == 19 ? (7, 7, 4, 3) : b == 20 ? (3, 7, 1, 3) : b == 21 ? (4, 7, 2, 3) : (5, 7, 3, 4)
        return n > hi ? ph : n > lo ? pl : 0
    elseif b == 23
        n = 0
        for k in 1:nb
            el = cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM)
            (el > 0 && gi(S, g, iBEGG(p, k)) >= el) && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n > 6 ? 7 : n > 4 ? 4 : 0
    elseif b == 24
        n = 0
        for k in 1:nb
            gi(S, g, iBEGG(p, k)) > 3 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n
    elseif b == 25
        t = tucked_birds(S, g, p)
        return t > 6 ? 6 : t > 3 ? 3 : 0
    elseif b == 26
        n = 0
        for k in 1:nb
            gi(S, g, iBEGG(p, k)) > 0 && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), b))
        end
        return n > 8 ? 6 : n > 6 ? 3 : 0
    elseif b == 27
        t = 0
        for k in 1:nb
            t += gi(S, g, iBCF(p, k, 5)) + gi(S, g, iBCF(p, k, 3))
        end
        return t > 3 ? 6 : t > 1 ? 3 : 0
    elseif b <= 30
        h = b - 27
        types = 0; wild = 0
        for k in 1:nb
            gi(S, g, iBHAB(p, k)) == h || continue
            nt = cv(C, gi(S, g, iBCARD(p, k)), C_NEST)
            nt == NEST_WILD ? (wild += 1) : nt != NEST_NONE && (types |= 1 << (nt - 1))
        end
        n = count_ones(types) + wild
        return n > 4 ? 8 : n > 3 ? 5 : n > 1 ? 3 : 0
    elseif b == 31
        n = 0
        for col in 0:4
            kf = bird_in_column(S, C, g, p, 1, col); kg = bird_in_column(S, C, g, p, 2, col); kw = bird_in_column(S, C, g, p, 3, col)
            if kf > 0 && kg > 0 && kw > 0
                cs = 0
                for k in (kf, kg, kw)
                    cl = cv(C, gi(S, g, iBCARD(p, k)), C_COLOR)
                    cl == COL_NONE && (cl = COL_WHITE)
                    cs |= 1 << (cl - 1)
                end
                count_ones(cs) == 3 && (n += 1)
            end
        end
        return 3n
    elseif b == 32
        FANPACKS && return 2 * min(fan_hab_count(S, g, p, 1), fan_hab_count(S, g, p, 2), fan_hab_count(S, g, p, 3))
        return 2 * min(birds_in_hab(S, g, p, 1), birds_in_hab(S, g, p, 2), birds_in_hab(S, g, p, 3))
    elseif b == 33
        best = 0
        for h in 1:3
            cs = 0
            for k in 1:nb
                if gi(S, g, iBHAB(p, k)) == h
                    cl = cv(C, gi(S, g, iBCARD(p, k)), C_COLOR)
                    cl == COL_NONE && (cl = COL_WHITE)
                    cs |= 1 << (cl - 1)
                end
            end
            best = max(best, count_ones(cs))
        end
        return 2best
    elseif b <= 36
        return seq_points(longest_monotone(S, C, g, p, b - 33, true))
    elseif b <= 39
        return seq_points(longest_monotone(S, C, g, p, b - 36, false))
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
        return sets >= 2 ? 8 : sets >= 1 ? 3 : 0
    elseif b == 41
        total = 0
        for col in 0:4
            nests = 0; nn = 0; wild = 0
            for h in 1:3
                k = bird_in_column(S, C, g, p, h, col)
                k > 0 || continue
                nt = cv(C, gi(S, g, iBCARD(p, k)), C_NEST)
                if nt == NEST_WILD
                    wild += 1
                elseif nt != NEST_NONE
                    nn += 1; nests |= 1 << (nt - 1)
                end
            end
            tb = nn + wild
            u = count_ones(nests)
            if tb == 3
                total += u <= 1 ? 3 : u == 2 ? 1 : 0
            elseif tb == 2
                u <= 1 && (total += 1)
            end
        end
        return total
    elseif b == 42
        n = gi(S, g, iHLEN(p))
        return n > 7 ? 7 : n > 4 ? 4 : 0
    elseif b == 43
        n = total_food(S, g, p)
        return n > 6 ? 7 : n > 3 ? 4 : 0
    end
    return 0
end

const FAN_AUTO_RESET = true
const FAN_WRYBILL_DRAWS = true
const FAN_ROBIN_FROM_SET = false
const FAN_WAG_BONUS = sum(1 << (b - 1) for b in (1:26..., 32, 34:39...))

@inline function fan_own_turn(S, g, p)
    ph = gi(S, g, F_PHASE)
    return p == gi(S, g, F_CUR) && ph != PH_SETUP && ph != PH_PINK && ph != PH_END_ROUND && ph != PH_END_GAME
end
function fan_event!(S, g, p, e)
    fan_own_turn(S, g, p) && note_turn_event!(S, g, e)
    return nothing
end
function fan_gain!(S, g, p, f)
    (1 <= f <= 2 && fan_own_turn(S, g, p)) && si!(S, g, F_FAN_GAIN, gi(S, g, F_FAN_GAIN) | (1 << (f - 1)))
    return nothing
end
function fan_note_play!(S, C, g, p, card)
    t = 0
    for j in 0:6
        t += cv(C, card, C_FC + j)
    end
    (cv(C, card, C_OR) == 0 && t == 3) && fan_event!(S, g, p, PT_COST3)
    cv(C, card, C_COLOR) == COL_WHITE && fan_event!(S, g, p, PT_WHITE)
    cv(C, card, C_NEST) == NEST_WILD && fan_event!(S, g, p, PT_STAR)
    return nothing
end
function fan_flock_tucks(S, C, g, p)
    t = 0
    for k in 1:gi(S, g, iNB(p))
        cv(C, gi(S, g, iBCARD(p, k)), C_FLOCK) == 1 && (t += gi(S, g, iBTUCK(p, k)))
    end
    return t
end
function fan_derive!(S, C, g, p)
    b = gi(S, g, F_FAN_GAIN)
    b & 2 != 0 && note_turn_event!(S, g, PT_SEED)
    b & 1 != 0 && note_turn_event!(S, g, PT_INV)
    fan_flock_tucks(S, C, g, p) > gi(S, g, F_FAN_TSF) && note_turn_event!(S, g, PT_FLOCK)
    return nothing
end
@inline fan_turn_start!(S, C, g) = si!(S, g, F_FAN_TSF, fan_flock_tucks(S, C, g, gi(S, g, F_CUR)))
function fan_turn_clear!(S, g)
    si!(S, g, F_FAN_GAIN, 0); si!(S, g, F_FAN_UPF, 0); si!(S, g, F_FAN_UPE, 0); si!(S, g, iFUPC(1), 0); si!(S, g, iFUPC(2), 0)
    return nothing
end
function fan_upgrade_food!(S, g, f)
    (1 <= f <= 6) || return nothing
    si!(S, g, F_FAN_UPF, gi(S, g, F_FAN_UPF) | (1 << (f - 1)))
    fan_event!(S, g, gi(S, g, F_CUR), PT_UPGRADE)
    return nothing
end
function fan_upgrade_egg!(S, g)
    si!(S, g, F_FAN_UPE, 1)
    fan_event!(S, g, gi(S, g, F_CUR), PT_UPGRADE)
    return nothing
end
function fan_upgrade_card!(S, g, c)
    gi(S, g, iFUPC(1)) == 0 ? si!(S, g, iFUPC(1), c) : si!(S, g, iFUPC(2), c)
    fan_event!(S, g, gi(S, g, F_CUR), PT_UPGRADE)
    return nothing
end
function fan_reset_food(S, C, g, p, a)
    A_FOOD <= a <= A_FOOD + 5 && return a - A_FOOD + 1
    for f in 1:6
        gi(S, g, iFOOD(p, f)) > 0 && return f
    end
    for f in 1:6
        food_avail(S, C, g, p, f, 0, MD_ANY) > 0 && return f
    end
    return 2
end
@inline function fan_top_drawn!(S, g)
    n = gi(S, g, F_FAN_TOPN)
    n > 0 && si!(S, g, F_FAN_TOPN, n - 1)
    n == 1 && si!(S, g, F_FAN_TOPP, 0)
    return nothing
end
function fan_push_top!(S, g, c, p)
    h = gi(S, g, F_DECK_HEAD); n = gi(S, g, F_DECK_N)
    if h > 1
        h -= 1
    else
        h = 1
        for i in min(n, DECK_CAP - 1):-1:1
            si!(S, g, iDECK(i + 1), gi(S, g, iDECK(i)))
        end
    end
    si!(S, g, iDECK(h), c); si!(S, g, F_DECK_HEAD, h); si!(S, g, F_DECK_N, n + 1)
    hk_clear!(S, g, c)
    si!(S, g, F_FAN_TOPN, gi(S, g, F_FAN_TOPP) == p ? gi(S, g, F_FAN_TOPN) + 1 : 1); si!(S, g, F_FAN_TOPP, p)
    return nothing
end
@inline fan_bonus_known(S, g, b) = 1 <= b <= 48 && (gi(S, g, F_FAN_BKN + ((b - 1) >> 4) + 1) >> ((b - 1) & 15)) & 1 == 1
@inline function fan_bonus_mark!(S, g, b, on)
    (1 <= b <= 48) || return nothing
    f = F_FAN_BKN + ((b - 1) >> 4) + 1; x = 1 << ((b - 1) & 15)
    si!(S, g, f, on ? gi(S, g, f) | x : gi(S, g, f) & ~x)
    return nothing
end
function bonus_push_known!(S, g, p, b)
    bonus_push!(S, g, p, b)
    fan_bonus_mark!(S, g, b, true)
    return nothing
end
@inline fan_twice(S, g, c) = (c == 570 && gi(S, g, F_FAN_WAG) & 1 != 0) || (c == 560 && gi(S, g, F_FAN_WAG) & 2 != 0)
@inline fan_bw(S, g, c, b) = (FANPACKS && fan_twice(S, g, c) && (FAN_WAG_BONUS >> (b - 1)) & 1 == 1) ? 2 : 1
function fan_hab_count(S, g, p, h)
    n = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h && (n += fan_bw(S, g, gi(S, g, iBCARD(p, k)), 32))
    end
    return n
end
function fan_score(S, C, g, p)
    s = 0
    for j in 1:4
        b = gi(S, g, iFREVB(j))
        b != 0 && (s += bonus_score(S, C, g, p, b))
        c = gi(S, g, iFTILE(j))
        c == 0 && continue
        for k in 1:gi(S, g, iNB(p))
            gi(S, g, iBCARD(p, k)) == c && (s += 1)
        end
    end
    return s
end
function fan_pfx_white(x)
    r = x % PFX_PRED
    for _ in 1:8
        r == 0 && return false
        r % 4 == PFX_WHITE && return true
        r ÷= 4
    end
    return false
end
@inline fan_swift_ok(S, g) = fan_own_turn(S, g, ctx_player(S, g)) && !fan_pfx_white(ctx_pfx(S, g))
function fan_swift!(S, C, g)
    fan_swift_ok(S, g) || return R_SUCCESS
    p = ctx_player(S, g); h = gi(S, g, iBHAB(p, ctx_bird(S, g)))
    ai!(S, g, iCBH(p, h), 1)
    au = gi(S, g, iAU(p)) | (1 << h)
    play_bird_cubes(S, g, p) == 0 && (au &= ~1)
    si!(S, g, iAU(p), au)
    fan_event!(S, g, p, 1 + h)
    si!(S, g, F_FAN_SWIFT, h)
    return R_SUCCESS
end
function fan_swift_action!(S, C, g)
    h = gi(S, g, F_FAN_SWIFT)
    (h == 0 || gi(S, g, F_PHASE) != PH_NORMAL) && return nothing
    si!(S, g, F_FAN_SWIFT, 0); p = gi(S, g, F_CUR)
    if h == FOREST
        execute_gain_food!(S, C, g, p)
    elseif h == GRASSLAND
        execute_lay_eggs!(S, C, g, p)
    elseif any_source(S, g)
        execute_draw_cards!(S, C, g, p)
    else
        finish_draw_cards!(S, C, g)
    end
    gi(S, g, F_PHASE) == PH_NORMAL && advance_turn!(S, C, g)
    return nothing
end

include("powers.jl")
