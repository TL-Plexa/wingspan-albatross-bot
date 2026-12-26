const L_KIND = 1; const L_SEAT = 2; const L_CAP = 3; const L_N = 4; const L_X = 4
const L_SI = 11; const L_FORCED = 12; const L_PEND = 13; const L_STATUS = 14; const L_PLAYED = 15; const L_HIST = 16
const L_OWN = 17; const NL = 17
const LK_NONE = 0; const LK_BIRD = 1; const LK_ACTS = 2
const LS_ACTIVE = 1; const LS_PLAYED = 2; const LS_CAP = 3; const LS_GONE = 4; const LS_NOROOM = 5; const LS_STUCK = 6
const LS_ILLEGAL = 7
const LS_NAMES = (:active, :played, :cap, :gone, :noroom, :stuck, :illegal)
const LP_NONE = 0; const LP_PLAY = 1; const LP_DRAW = 2; const LP_FOOD = 3; const LP_EGGS = 4
const PLAYOUT_LINE = Int32(-1)

@inline lv(L, g, k) = Int(@inbounds L[g, k])
@inline lset!(L, g, k, v) = (@inbounds L[g, k] = v % Int32; nothing)

const LINE_KEEP_KEYS = Tuple(b + i for (b, names) in ((KB_SHARED, KEYS_SHARED), (KB_BASE, KEYS_BASE), (KB_EUR, KEYS_EUR),
                                                      (KB_OCE, KEYS_OCE), (KB_ASIA, KEYS_ASIA))
                             for (i, nm) in enumerate(names) if occursin(r"tuck|discard|card_to_give", nm))
@inline function line_keep_key(k)
    (k == K_EGG_DISCARD || K_EGG_DISCARD_N <= k < KB_SHARED) && return true
    k < KB_SHARED && return false
    kb = k % K_DONE_PFX
    for e in LINE_KEEP_KEYS
        e == kb && return true
    end
    return false
end

@inline function clearbit(m::NTuple{3, UInt64}, a)
    b = ~(UInt64(1) << ((a - 1) & 63))
    w = (a - 1) >> 6
    return w == 0 ? (m[1] & b, m[2], m[3]) : w == 1 ? (m[1], m[2] & b, m[3]) : (m[1], m[2], m[3] & b)
end

@inline function line_hand_idx(S, g, p, card)
    for k in 1:gi(S, g, iHLEN(p))
        gi(S, g, iHAND(p, k)) == card && return k
    end
    return 0
end
@inline function line_tray_idx(S, g, card)
    for j in 1:3
        gi(S, g, iTRAY(j)) == card && return j
    end
    return 0
end
@inline function line_on_board(S, g, p, card)
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBCARD(p, k)) == card && return true
    end
    return false
end
@inline line_stage_card(L, g, s) = lv(L, g, L_X + 3s - 2)

function line_needed(S, C, g, p, card)
    can_afford_bird(S, C, g, p, card, 0) && return 0
    need = 0
    if cv(C, card, C_OR) == 1
        for t in 1:5
            cv(C, card, C_FC + t - 1) > 0 && (need |= 1 << (t - 1))
        end
        return need | 32
    end
    short = false
    for t in 1:6
        if cv(C, card, C_FC + t - 1) > gi(S, g, iFOOD(p, t))
            need |= 1 << (t - 1); short = true
        end
    end
    need |= 32
    return short ? need : 63
end

function line_main!(S, C, L, g, p, m)
    lset!(L, g, L_PEND, LP_NONE)
    nst = lv(L, g, L_N)
    for _ in 1:2
        si = lv(L, g, L_SI)
        line_on_board(S, g, p, line_stage_card(L, g, si)) || break
        lset!(L, g, L_PLAYED, lv(L, g, L_PLAYED) + 1)
        if si == nst
            lset!(L, g, L_STATUS, LS_PLAYED); return 0
        end
        lset!(L, g, L_SI, si + 1)
    end
    if lv(L, g, L_FORCED) >= lv(L, g, L_CAP)
        lset!(L, g, L_STATUS, LS_CAP); return 0
    end
    si = lv(L, g, L_SI)
    card = line_stage_card(L, g, si); hab = lv(L, g, L_X + 3si - 1); ff = lv(L, g, L_X + 3si) != 0
    a = 0; kind = LP_NONE
    if line_hand_idx(S, g, p, card) == 0
        if line_tray_idx(S, g, card) == 0
            lset!(L, g, L_STATUS, LS_GONE); return 0
        end
        a = A_DRAW_CARDS; kind = LP_DRAW
    else
        nxt = cols_used(S, g, p, hab)
        if nxt + 1 + cv(C, card, C_SIDE) > 5
            lset!(L, g, L_STATUS, LS_NOROOM); return 0
        end
        food_ok = can_afford_bird(S, C, g, p, card, 0)
        eggs_ok = total_eggs(S, g, p) >= egg_cost(nxt)
        if food_ok && eggs_ok
            a = A_PLAY_BIRD; kind = LP_PLAY
        elseif !food_ok && (eggs_ok || ff)
            a = A_GAIN_FOOD; kind = LP_FOOD
        else
            room = false
            for k in 1:gi(S, g, iNB(p))
                gi(S, g, iBEGG(p, k)) < cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) && (room = true)
            end
            if !room
                lset!(L, g, L_STATUS, LS_STUCK); return 0
            end
            a = A_LAY_EGGS; kind = LP_EGGS
        end
    end
    if !lg(m, a)
        lset!(L, g, L_STATUS, LS_ILLEGAL); return 0
    end
    lset!(L, g, L_FORCED, lv(L, g, L_FORCED) + 1); lset!(L, g, L_PEND, kind)
    lset!(L, g, L_HIST, lv(L, g, L_HIST) * 9 + a + 4 * (si - 1))
    return a
end

@inline function line_forced!(L, g, m, a)
    (1 <= a <= NUM_ACTIONS && lg(m, a)) && return a
    lset!(L, g, L_STATUS, LS_ILLEGAL)
    return 0
end

function line_decide!(S, C, L, g, m)
    kind = lv(L, g, L_KIND)
    (kind == LK_NONE || lv(L, g, L_STATUS) != LS_ACTIVE) && return 0, m
    p = lv(L, g, L_SEAT); ph = gi(S, g, F_PHASE)
    if kind == LK_ACTS
        (ph == PH_NORMAL && gi(S, g, F_CUR) == p) || return 0, m
        f = lv(L, g, L_FORCED)
        if f >= lv(L, g, L_N)
            lset!(L, g, L_STATUS, LS_PLAYED); return 0, m
        end
        a = lv(L, g, L_X + f + 1)
        if lg(m, a)
            lset!(L, g, L_FORCED, f + 1); return a, m
        end
        lset!(L, g, L_STATUS, LS_ILLEGAL); return 0, m
    end
    acting_player(S, g) == p || return 0, m
    ph == PH_NORMAL && return line_main!(S, C, L, g, p, m), m
    si = lv(L, g, L_SI); nst = lv(L, g, L_N)
    card = line_stage_card(L, g, si)
    own = gi(S, g, F_CUR) == p; pend = lv(L, g, L_PEND)
    if own && pend == LP_PLAY
        if ph == PH_HAB_SEL
            return line_forced!(L, g, m, A_HAB_SEL + lv(L, g, L_X + 3si - 1) - 1), m
        elseif ph == PH_BIRD_SEL
            i = line_hand_idx(S, g, p, card)
            return line_forced!(L, g, m, i == 0 ? 0 : A_BIRD_SEL + i - 1), m
        end
    elseif own && pend == LP_DRAW
        j = line_tray_idx(S, g, card)
        if j != 0 && ph == PH_DC_RESET
            return line_forced!(L, g, m, A_NO), m
        elseif j != 0 && ph == PH_DRAW_CHOICE
            return line_forced!(L, g, m, A_TRAY_DECK + j - 1), m
        end
    elseif own && pend == LP_FOOD && ph == PH_FOOD_SEL
        need = line_hand_idx(S, g, p, card) == 0 ? 0 : line_needed(S, C, g, p, card)
        k = gi(S, g, F_PCK)
        if need != 0 && (k == K_FOOD_DIE || k == K_FOOD_FOOD)
            m2 = (UInt64(0), UInt64(0), UInt64(0)); n = 0; last = 0
            if k == K_FOOD_DIE
                for d in 1:5
                    a = A_FEEDER + d - 1
                    (lg(m, a) && d <= gi(S, g, F_DICE_N)) || continue
                    face = gi(S, g, iDICE(d)); f2 = face_food2(face)
                    ((need >> (face_food1(face) - 1)) & 1 == 1 || (f2 != 0 && (need >> (f2 - 1)) & 1 == 1)) || continue
                    m2 = setbit(m2, a); n += 1; last = a
                end
            else
                for t in 1:6
                    a = A_FOOD + t - 1
                    (lg(m, a) && (need >> (t - 1)) & 1 == 1) || continue
                    m2 = setbit(m2, a); n += 1; last = a
                end
            end
            n == 1 && return last, m
            n > 1 && return 0, m2
        end
    end
    ((m[1] >> (A_HAND - 1)) | (m[2] & ((UInt64(1) << (A_HAND + 40 - 65)) - 1))) == 0 && return 0, m
    (ph == PH_GF_BONUS || ph == PH_EGG_DISCARD || line_keep_key(gi(S, g, F_PCK))) || return 0, m
    m2 = m; found = false
    for k in 1:min(gi(S, g, iHLEN(p)), 40)
        a = A_HAND + k - 1
        lg(m, a) || continue
        c = gi(S, g, iHAND(p, k))
        (c == card || (si < nst && c == line_stage_card(L, g, nst))) || continue
        m2 = clearbit(m2, a); found = true
    end
    (found && (m2[1] | m2[2] | m2[3]) != 0) && return 0, m2
    return 0, m
end

@inline function line_reset!(L, g)
    lset!(L, g, L_SI, 1); lset!(L, g, L_FORCED, 0); lset!(L, g, L_PEND, LP_NONE); lset!(L, g, L_STATUS, LS_ACTIVE)
    lset!(L, g, L_PLAYED, 0); lset!(L, g, L_HIST, 0); lset!(L, g, L_OWN, 0)
    return nothing
end

function line_final!(S, C, L, g, p)
    kind = lv(L, g, L_KIND)
    if kind == LK_ACTS
        (lv(L, g, L_STATUS) == LS_ACTIVE && lv(L, g, L_FORCED) >= lv(L, g, L_N)) && lset!(L, g, L_STATUS, LS_PLAYED)
    elseif kind == LK_BIRD
        nst = lv(L, g, L_N)
        for _ in 1:2
            si = lv(L, g, L_SI)
            (lv(L, g, L_STATUS) == LS_ACTIVE && line_on_board(S, g, p, line_stage_card(L, g, si))) || break
            lset!(L, g, L_PLAYED, lv(L, g, L_PLAYED) + 1)
            si == nst ? lset!(L, g, L_STATUS, LS_PLAYED) : lset!(L, g, L_SI, si + 1)
        end
    end
    lset!(L, g, L_OWN, calculate_score(S, C, g, p))
    return nothing
end

function line_policy(S, C, L, g, fp)
    m = legal_mask(S, C, g)
    (m[1] | m[2] | m[3]) == 0 && return 0
    a, m = line_decide!(S, C, L, g, m)
    a != 0 && return a
    return fast_action(S, C, fp.P, fp.W, g, m)
end

function line_plan_bird!(L, g, seat, cap, stages)
    1 <= length(stages) <= 2 || error("a bird line has 1 or 2 stages")
    0 <= cap <= 9 || error("bird line cap $(cap): L_HIST holds 9 forced steps")
    L[g, :] .= 0
    L[g, L_KIND] = LK_BIRD; L[g, L_SEAT] = seat; L[g, L_CAP] = cap; L[g, L_N] = length(stages)
    for (s, (card, hab, ff)) in enumerate(stages)
        L[g, L_X + 3s - 2] = card; L[g, L_X + 3s - 1] = hab; L[g, L_X + 3s] = ff ? 1 : 0
    end
    return L
end
function line_plan_acts!(L, g, seat, acts)
    1 <= length(acts) <= 6 || error("an action list has 1 to 6 actions")
    L[g, :] .= 0
    L[g, L_KIND] = LK_ACTS; L[g, L_SEAT] = seat; L[g, L_N] = length(acts)
    for (i, a) in enumerate(acts)
        L[g, L_X + i] = a
    end
    return L
end
function line_hist(h::Integer)
    out = Tuple{Int, Int}[]
    while h > 0
        d = h % 9; pushfirst!(out, ((d - 1) % 4 + 1, (d - 1) ÷ 4 + 1)); h ÷= 9
    end
    return out
end
