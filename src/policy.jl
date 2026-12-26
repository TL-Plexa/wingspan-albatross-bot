using JSON3, Printf

const HIDDEN_INFO = lowercase(strip(get(ENV, "WZ_HIDDEN_INFO", "legal")))
(HIDDEN_INFO == "legal" || HIDDEN_INFO == "leak") || error("WZ_HIDDEN_INFO must be \"legal\" or \"leak\", got \"$(HIDDEN_INFO)\"")
const HIDDEN_LEGAL = HIDDEN_INFO == "legal"
println(stderr, "hidden-information inputs: ", HIDDEN_INFO, " (WZ_HIDDEN_INFO)")
(FANPACKS && get(ENV, "WZ_YKEEP", "0") == "1") && error("WZ_YKEEP=1 and WZ_FANPACKS cannot be used together")
const SETUP_DEALT_CARDS = 5
const SETUP_DEALT_FOOD = 1

const TP_BASE = (:brown_early => 0.4f0, :brown_late => 0.2f0, :pink_early => 0.3f0, :pink_late => 0.15f0,
    :teal_early => 1.5f0, :teal_late => 0.8f0, :white_early => 1.5f0, :white_late => 3.0f0,
    :yellow_early => 1.0f0, :yellow_late => 3.0f0,
    :vp_w => 1.0f0, :egg_cap_w => 0.5f0, :egg_cap_max => 3.0f0, :bonus_syn => 2.0f0, :cost_pen => 0.5f0,
    :goal_w => 0.0f0, :play_thresh => 2.0f0, :play_thresh_early => 0.5f0, :food_low => 3.0f0, :hand_low => 3.0f0,
    :eggs_round => 5.0f0, :eggs_cap_min => 3.0f0, :hab_birds_w => 0.5f0, :hab_first => 2.0f0,
    :egg_rem_w => 1.0f0, :egg_vp_w => 0.1f0, :egg_goal_w => 0.0f0, :egg_bonus_w => 0.0f0,
    :deck_val => 3.0f0, :tray_good => 3.0f0, :reset_food_min => 2.0f0, :nectar_val => 10.0f0, :nectar_last => 0.05f0,
    :spare_hand => 3.0f0, :spare_food => 4.0f0, :numeric_frac => 1.0f0, :keep_n_cards => 3.0f0, :keep_val_min => 0.0f0)
const TP_TAGS = (:plus_food, :plus_eggs, :plus_cards, :plus_bonus, :play_bird, :point_bomb, :point_engine,
    :is_predator, :is_cacher, :is_tucker, :is_cycler, :is_coop, :alt_food, :alt_eggs, :alt_cards,
    :alt_play, :is_alt_action, :alt_nectar, :plus_nectar)
const NTB = length(TP_BASE)
const NTAG = length(TP_TAGS)
const NTP = NTB + 2 * NTAG
for (i, (k, _)) in enumerate(TP_BASE)
    @eval const $(Symbol("T_", k)) = $i
end
@inline T_TAGE(i) = NTB + i
@inline T_TAGL(i) = NTB + NTAG + i

function load_tuned_params(path)
    d = JSON3.read(read(path, String))
    names = vcat([String(k) for (k, _) in TP_BASE], ["tag_e_" * String(t) for t in TP_TAGS], ["tag_l_" * String(t) for t in TP_TAGS])
    dv = vcat(Float32[v for (_, v) in TP_BASE], zeros(Float32, 2 * NTAG))
    return Float32[Float32(get(d, Symbol(k), dv[i])) for (i, k) in enumerate(names)]
end

const PB_BONUS = 1
const PB_GOAL = 2
const PB_TAGS = 3
const PB_BCAT = 4
const PB_T1C = 5; const PB_TTC = 6; const PB_T1P = 7; const PB_TTP = 8; const PB_MUL = 9
const PB_S1C = 10; const PB_SMC = 11; const PB_STC = 12; const PB_S1P = 13; const PB_SMP = 14; const PB_STP = 15; const PB_SMUL = 16
const NPB = 16
const NPF = 86

struct PT{MV, MF, MI}
    tp::MV
    pf::MF
    pb::MI
end
Adapt.@adapt_structure PT
const POLICY_CARDS = joinpath(@__DIR__, "..", "data", "tables", "policy_cards.csv")

function load_policy_cards!(pf, pb, path)
    lines = readlines(path)
    hdr = split(lines[1], ',')
    @assert hdr[1:4] == ["id", "has_tags", "bonus_q", "goal_rel"] && length(hdr) == 4 + NPF
    for l in lines[2:end]
        isempty(l) && continue
        r = split(l, ',')
        id = parse(Int, r[1])
        pb[id, PB_TAGS] = parse(Int, r[2])
        for b in split(r[3], ';'; keepempty = false)
            pb[id, PB_BONUS] |= Int64(1) << (parse(Int, b) - 1)
        end
        for gs in split(r[4], ';'; keepempty = false)
            tile = parse(Int, gs[1:end-1]); side = gs[end] == 'A' ? 1 : 2
            pb[id, PB_GOAL] |= Int64(1) << (2 * (tile - 1) + side - 1)
        end
        for j in 1:NPF
            pf[id, j] = parse(Float32, r[4 + j])
        end
    end
    return nothing
end
function load_policy_tables(tp::Vector{Float32}, ncards::Integer; path = POLICY_CARDS)
    pf = zeros(Float32, ncards, NPF); pb = zeros(Int64, ncards, NPB)
    load_policy_cards!(pf, pb, path)
    FANPACKS && load_policy_cards!(pf, pb, joinpath(dirname(path), "policy_cards_fanpacks.csv"))
    bl = readlines(joinpath(dirname(path), "bonus_table.csv"))
    split(bl[1], ',')[1:3] == ["id", "name", "category"] || error("bonus_table.csv header")
    split(bl[1], ',')[1:5] == ["id", "name", "category", "kind", "param"] ||
        error("bonus_table.csv has no kind / param columns: write it again with test/oracle_trace.jl")
    split(bl[1], ',') == ["id", "name", "category", "kind", "param", "first_count", "mid_count", "top_count", "first_points", "mid_points", "top_points", "per_item"] ||
        error("bonus_table.csv has no bonus-step columns")
    for l in bl[2:end]
        isempty(l) && continue
        r = split(l, ',')
        b = parse(Int, r[1])
        pb[b, PB_BCAT] = parse(Int, r[3])
        if r[4] == "eligibility_tiered"
            th = [parse.(Int, split(x, ':')) for x in split(r[5], ';')]
            (length(th) == 3 && th[3] == [-1, 0]) || error("bonus_table.csv: bonus $(b) threshold list $(r[5])")
            pb[b, PB_T1C] = th[2][1] + 1; pb[b, PB_TTC] = th[1][1] + 1; pb[b, PB_T1P] = th[2][2]; pb[b, PB_TTP] = th[1][2]
        elseif r[4] == "eligibility_linear"
            pb[b, PB_MUL] = parse(Int, r[5])
        end
        for (j, col) in enumerate((PB_S1C, PB_SMC, PB_STC, PB_S1P, PB_SMP, PB_STP, PB_SMUL))
            pb[b, col] = parse(Int, r[5 + j])
        end
        if r[4] != "code"
            (pb[b, PB_S1C], pb[b, PB_STC], pb[b, PB_S1P], pb[b, PB_STP], pb[b, PB_SMUL], pb[b, PB_SMC], pb[b, PB_SMP]) ==
                (pb[b, PB_T1C], pb[b, PB_TTC], pb[b, PB_T1P], pb[b, PB_TTP], pb[b, PB_MUL], 0, 0) || error("bonus_table.csv: bonus $(b): step columns differ from kind / param")
        end
    end
    return PT(tp, pf, pb)
end
policy_to_device(P::PT) = PT(CuArray(P.tp), CuArray(P.pf), CuArray(P.pb))

const O_W1C = 1; const O_W1O = 2; const O_B1 = 3; const O_W2 = 4; const O_B2 = 5
const O_NH = 6
const O_N1 = 7
const O_NO = 8
const O_W2M = 9; const O_B2M = 10
const O_NH2 = 11
const NOFF = 11
const NH_CAP = 1024
const FP_OPT2_ALL = 164
const FP_CTX1 = 74; const FP_CTX2 = 196
const FP_BOARD = 72
const FP_GRP = 203
const FP_G8 = 6
const FP_MAIN_OLD = 12; const FP_MAIN_WIDE = 48; const FP_MAIN_G = 50
const FP_HAB_OLD = 10; const FP_HAB_WIDE = 41; const FP_HAB_G = 42
const FP_BIRD_G = 109
const FP_OPT2_G = 183
const NTMP = 184
const X_CTX = 0; const X_OPT = FP_CTX2 + FP_BOARD + FP_GRP + FP_G8; const X_SN = X_OPT + FP_OPT2_G + 1; const X_SC = X_SN
const X_TMP = X_SN + 2 * 161
const X_HC = X_TMP + NTMP; const X_H1 = X_HC + NH_CAP
const XW = X_H1 + NH_CAP
const XWB = X_HC

struct PW{MV, MI, MX}
    w::MV
    off::MI
    x::MX
end
Adapt.@adapt_structure PW

const FP_SLOT_PHASE = (1, 13, 15, 17, 0)
function load_fast_weights(path, G::Integer; width = XW)
    j = JSON3.read(read(path, String))
    n1 = Int(get(j, :ctx_dim, 38))
    w = Float32[]; off = zeros(Int32, 5, NOFF)
    for (k, v) in pairs(j[:phases])
        ph = parse(Int, String(k))
        slot = findfirst(==(ph), FP_SLOT_PHASE)
        slot === nothing && error("phase key $(ph) in $(path): fast_action has no option encoding for it")
        rows = v[:W1]
        nh = length(rows); ncol = length(rows[1])
        nk = ph == 0 ? Int(get(v, :ctx_dim, 196)) : n1
        ph == 0 && nk != FP_CTX2 && nk != FP_CTX2 + FP_BOARD && nk != FP_CTX2 + FP_BOARD + FP_GRP && nk != FP_CTX2 + FP_BOARD + FP_GRP + FP_G8 &&
            error("sub net ctx_dim $(nk): fast_sub_action prepares with 196 (FP_CTX2_DIM), 268 (with the board traits), 471 (with the input groups) or 477 (with G8)")
        ph != 0 && nk > FP_CTX1 && nk != FP_CTX1 + FP_BOARD && nk != FP_CTX1 + FP_BOARD + FP_GRP && nk != FP_CTX1 + FP_BOARD + FP_GRP + FP_G8 &&
            error("ctx_dim $(nk): the card-phase context is 38, 74, 146 (with the board traits), 349 (with the input groups) or 355 (with G8)")
        nh <= NH_CAP || error("hidden size $(nh) > NH_CAP")
        no = ncol - nk
        old, wide, grp = ph == 1 ? (FP_MAIN_OLD, FP_MAIN_WIDE, FP_MAIN_G) : ph == 15 ? (FP_HAB_OLD, FP_HAB_WIDE, FP_HAB_G) :
                         ph == 13 ? (100, 100, FP_BIRD_G) : ph == 17 ? (100, 100, 100) : (FP_OPT2_ALL, FP_OPT2_ALL, FP_OPT2_G)
        (no <= old || no == wide || no == grp) || error("phase key $(ph): $(no) option columns, expected up to $(old), $(wide) or $(grp)")
        W1 = Float32[Float32(rows[i][c]) for i in 1:nh, c in 1:ncol]
        off[slot, O_NH] = nh; off[slot, O_N1] = nk; off[slot, O_NO] = no
        off[slot, O_W1C] = length(w); append!(w, vec(permutedims(W1[:, 1:nk])))
        off[slot, O_W1O] = length(w); append!(w, vec(permutedims(W1[:, nk+1:end])))
        off[slot, O_B1] = length(w); append!(w, Float32.(v[:b1]))
        if haskey(v, :W2m)
            m2 = v[:W2m]; nh2 = length(m2)
            (length(m2[1]) == nh && nh2 % 4 == 0 && length(v[:b2m]) == nh2 && length(v[:W2]) == nh2) ||
                error("phase key $(ph): W2m $(nh2) x $(length(m2[1])) does not fit W1 $(nh) x $(ncol)")
            off[slot, O_NH2] = nh2
            off[slot, O_W2M] = length(w)
            for i in 1:nh2
                r = m2[i]
                for c in 1:nh; push!(w, Float32(r[c])); end
            end
            off[slot, O_B2M] = length(w); append!(w, Float32.(v[:b2m]))
        end
        off[slot, O_W2] = length(w); append!(w, Float32.(v[:W2]))
        off[slot, O_B2] = length(w); push!(w, Float32(v[:b2]))
    end
    j = nothing; GC.gc()
    return PW(w, off, zeros(Float32, width, G))
end
weights_to_device(W::PW) = PW(CuArray(W.w), CuArray(W.off), CuArray(W.x))
no_weights(G::Integer) = PW(Float32[0f0], zeros(Int32, 5, NOFF), zeros(Float32, XW, G))

@inline mulr(a::Float32, b::Float32) = a * b
CUDA.@device_override @inline mulr(a::Float32, b::Float32) =
    ccall("llvm.nvvm.mul.rn.f", llvmcall, Float32, (Float32, Float32), a, b)
@inline tpv(P, k) = @inbounds P.tp[k]
@inline pfv(P, id, j) = @inbounds P.pf[id, j]
@inline pbv(P, id, c) = @inbounds P.pb[id, c]
@inline xg(W, g, k) = @inbounds W.x[k, g]
@inline xs!(W, g, k, v) = (@inbounds W.x[k, g] = v; nothing)
@inline wv(W, k) = @inbounds W.w[k]
@inline woff(W, s, c) = Int(@inbounds W.off[s, c])

@inline function lg(m, a)
    b = a - 1
    w = b < 64 ? m[1] : b < 128 ? m[2] : m[3]
    return (w >> (b & 63)) & 1 == 1
end
@inline function first_legal(m)
    m[1] != 0 && return trailing_zeros(m[1]) + 1
    m[2] != 0 && return trailing_zeros(m[2]) + 65
    m[3] != 0 && return trailing_zeros(m[3]) + 129
    return 0
end
@inline function any_lg(m, lo, hi)
    for a in lo:hi
        lg(m, a) && return true
    end
    return false
end
@inline hand_card(S, g, p, k) = gi(S, g, iHAND(p, k))
@inline qual_bonus(P, card, b) = (pbv(P, card, PB_BONUS) >> (b - 1)) & 1 == 1
@inline goal_rel(S, P, g, card, r) =
    (pbv(P, card, PB_GOAL) >> (2 * (gi(S, g, iGOAL(r)) - 1) + gi(S, g, iGSIDE(r)) - 1)) & 1 == 1
@inline function feeder_has(S, g, f)
    for k in 1:gi(S, g, F_DICE_N)
        face = gi(S, g, iDICE(k))
        (face_food1(face) == f || face_food2(face) == f) && return true
    end
    return false
end
function playable_now(S, C, g, p, card)
    for h in 1:3
        (has_hab(C, card, h) && card_playable(S, C, g, p, card, h, cols_used(S, g, p, h))) && return true
    end
    return false
end
@inline food_missing(S, C, g, p, card, f) = can_afford_bird(S, C, g, p, card, 0) ? 0 :
    clamp(cv(C, card, C_FC + f - 1) - (f == 5 ? rodent_credit(S, C, g, p, card) : 0) - food_avail(S, C, g, p, f, 0, MD_PLAY), 0, 255)
function missing_total(S, C, g, p, card)
    a1 = food_avail(S, C, g, p, 1, 0, MD_PLAY); a2 = food_avail(S, C, g, p, 2, 0, MD_PLAY); a3 = food_avail(S, C, g, p, 3, 0, MD_PLAY)
    a4 = food_avail(S, C, g, p, 4, 0, MD_PLAY); a5 = food_avail(S, C, g, p, 5, 0, MD_PLAY); a6 = food_avail(S, C, g, p, 6, 0, MD_PLAY)
    dr = rodent_credit(S, C, g, p, card); jk = FANPACKS ? play_jokers(S, C, g, p) : 0
    tc = 0
    for j in 0:6
        tc += cv(C, card, C_FC + j)
    end
    for k in 0:tc - 1
        food_cost_ok(C, card, a1, a2, a3, a4, a5, a6 + k, dr, jk) && return k
    end
    return tc
end
@inline is_last_turn(S, g) = gi(S, g, iCUBES(1)) <= 1 && gi(S, g, iCUBES(2)) <= 1
@inline turns_per_round(r) = r == 1 ? 8 : r == 2 ? 7 : r == 3 ? 6 : 5

function tn_bird_value(S, C, P, g, p, card)
    rnd = gi(S, g, F_ROUND)
    vp = mulr(Float32(cv(C, card, C_VP)), tpv(P, T_vp_w))
    rem = 0
    for r in rnd:4
        rem += turns_per_round(r)
    end
    early = rnd <= 2
    col = cv(C, card, C_COLOR)
    power = 0f0
    if col == COL_BROWN
        power = mulr(Float32(rem), early ? tpv(P, T_brown_early) : tpv(P, T_brown_late))
    elseif col == COL_PINK
        power = mulr(Float32(rem), early ? tpv(P, T_pink_early) : tpv(P, T_pink_late))
    elseif col == COL_TEAL
        power = mulr(Float32(4 - rnd + 1), early ? tpv(P, T_teal_early) : tpv(P, T_teal_late))
    elseif col == COL_WHITE
        power = rnd >= 3 ? tpv(P, T_white_late) : tpv(P, T_white_early)
    elseif col == COL_YELLOW
        power = rnd >= 3 ? tpv(P, T_yellow_late) : tpv(P, T_yellow_early)
    end
    egg_value = mulr(min(Float32(cv(C, card, C_EGGLIM)), tpv(P, T_egg_cap_max)), tpv(P, T_egg_cap_w))
    bonus_value = 0f0
    for k in 1:gi(S, g, iBONLEN(p))
        qual_bonus(P, card, gi(S, g, iBON(p, k))) && (bonus_value += tpv(P, T_bonus_syn))
    end
    goal_value = 0f0
    if tpv(P, T_goal_w) != 0f0
        for r in rnd:4
            goal_rel(S, P, g, card, r) && (goal_value += tpv(P, T_goal_w))
        end
    end
    tag_value = 0f0
    if pbv(P, card, PB_TAGS) == 1
        for i in 1:NTAG
            tag_value += mulr(pfv(P, card, 45 + i), tpv(P, early ? T_TAGE(i) : T_TAGL(i)))
        end
    end
    tc = 0
    for j in 0:6
        tc += cv(C, card, C_FC + j)
    end
    cv(C, card, C_OR) == 1 && (tc = min(tc, 1))
    return vp + power + egg_value + bonus_value + goal_value + tag_value - mulr(Float32(tc), tpv(P, T_cost_pen))
end

function tn_food_value(S, C, P, g, p, f, withstate)
    held = Float32(gi(S, g, iFOOD(p, f)))
    f == NECTAR && return (withstate && is_last_turn(S, g)) ? tpv(P, T_nectar_last) : tpv(P, T_nectar_val)
    needed = 0f0
    for k in 1:gi(S, g, iHLEN(p))
        c = hand_card(S, g, p, k)
        cv(C, c, C_OR) == 1 && continue
        amt = cv(C, c, C_FC + f - 1)
        amt > 0 && (needed += Float32(amt))
    end
    return max(needed - held, 0.1f0)
end

@inline function board_cap(S, C, g, p)
    cap = 0
    for k in 1:gi(S, g, iNB(p))
        cap += cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) - gi(S, g, iBEGG(p, k))
    end
    return cap
end

function tn_main_action(S, C, P, g, m)
    p = acting_player(S, g)
    total_f = total_food(S, g, p)
    hs = gi(S, g, iHLEN(p)); bs = gi(S, g, iNB(p))
    can_play = lg(m, A_PLAY_BIRD)
    best_val = -100f0
    if can_play
        for k in 1:hs
            c = hand_card(S, g, p, k)
            aff = false
            for h in 1:3
                has_hab(C, c, h) || continue
                n = birds_in_hab(S, g, p, h)
                (n < 5 && !raven_barred(S, g, c) && can_afford_bird(S, C, g, p, c, n)) && (aff = true; break)
            end
            aff && (best_val = max(best_val, tn_bird_value(S, C, P, g, p, c)))
        end
    end
    rnd = gi(S, g, F_ROUND)
    if lg(m, A_LAY_EGGS) && bs > 0 && Float32(rnd) >= tpv(P, T_eggs_round)
        Float32(board_cap(S, C, g, p)) >= tpv(P, T_eggs_cap_min) && return A_LAY_EGGS
    end
    if can_play && (best_val >= tpv(P, T_play_thresh) || (rnd <= 2 && best_val >= tpv(P, T_play_thresh_early)))
        return A_PLAY_BIRD
    end
    lg(m, A_GAIN_FOOD) && Float32(total_f) < tpv(P, T_food_low) && hs > 0 && return A_GAIN_FOOD
    lg(m, A_DRAW_CARDS) && Float32(hs) < tpv(P, T_hand_low) && return A_DRAW_CARDS
    can_play && return A_PLAY_BIRD
    if lg(m, A_LAY_EGGS) && bs > 0
        board_cap(S, C, g, p) > 0 && return A_LAY_EGGS
    end
    lg(m, A_GAIN_FOOD) && return A_GAIN_FOOD
    lg(m, A_DRAW_CARDS) && return A_DRAW_CARDS
    lg(m, A_LAY_EGGS) && return A_LAY_EGGS
    return first_legal(m)
end

function tn_habitat_selection(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_s = 0, -1000f0
    for a in A_HAB_SEL:A_HAB_SEL + 2
        lg(m, a) || continue
        h = a - A_HAB_SEL + 1
        n = birds_in_hab(S, g, p, h)
        s = mulr(Float32(n), tpv(P, T_hab_birds_w)) + (n == 0 ? tpv(P, T_hab_first) : 0f0)
        best_card = -100f0
        for k in 1:gi(S, g, iHLEN(p))
            c = hand_card(S, g, p, k)
            (has_hab(C, c, h) && !raven_barred(S, g, c) && can_afford_bird(S, C, g, p, c, n)) && (best_card = max(best_card, tn_bird_value(S, C, P, g, p, c)))
        end
        s += best_card
        s > best_s && (best_s = s; best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_bird_selection(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_v = 0, -1000f0
    for a in A_BIRD_SEL:A_BIRD_SEL + 39
        lg(m, a) || continue
        idx = a - A_BIRD_SEL + 1
        idx > gi(S, g, iHLEN(p)) && continue
        v = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, idx))
        v > best_v && (best_v = v; best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_egg_placement(S, C, P, g, m)
    p = acting_player(S, g)
    rnd = gi(S, g, F_ROUND)
    best_a, best_s = 0, -1000f0
    for a in A_BOARD:A_BOARD + 14
        lg(m, a) || continue
        bi = a - A_BOARD + 1
        bi > gi(S, g, iNB(p)) && continue
        c = gi(S, g, iBCARD(p, bi))
        s = mulr(Float32(cv(C, c, C_EGGLIM) - gi(S, g, iBEGG(p, bi))), tpv(P, T_egg_rem_w)) + mulr(Float32(cv(C, c, C_VP)), tpv(P, T_egg_vp_w))
        if tpv(P, T_egg_goal_w) != 0f0
            for r in rnd:4
                goal_rel(S, P, g, c, r) && (s += tpv(P, T_egg_goal_w))
            end
        end
        if tpv(P, T_egg_bonus_w) != 0f0
            for k in 1:gi(S, g, iBONLEN(p))
                qual_bonus(P, c, gi(S, g, iBON(p, k))) && (s += tpv(P, T_egg_bonus_w))
            end
        end
        s > best_s && (best_s = s; best_a = a)
    end
    return best_a > 0 ? best_a : A_DECLINE
end

function tn_draw_card_choice(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_v = 0, -1000f0
    for i in 1:3
        a = A_TRAY_DECK + i - 1
        lg(m, a) || continue
        c = gi(S, g, iTRAY(i))
        c == 0 && continue
        v = tn_bird_value(S, C, P, g, p, c)
        v > best_v && (best_v = v; best_a = a)
    end
    lg(m, A_TRAY_DECK + 3) && tpv(P, T_deck_val) > best_v && (best_a = A_TRAY_DECK + 3)
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_feeder_die(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_v = 0, -1000f0
    for a in A_FEEDER:A_FEEDER + 4
        lg(m, a) || continue
        di = a - A_FEEDER + 1
        di > gi(S, g, F_DICE_N) && continue
        face = gi(S, g, iDICE(di))
        v = max(0f0, tn_food_value(S, C, P, g, p, face_food1(face), true))
        face_food2(face) != 0 && (v = max(v, tn_food_value(S, C, P, g, p, face_food2(face), true)))
        v > best_v && (best_v = v; best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_food_type(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_v = 0, -1000f0
    for a in A_FOOD:A_FOOD + 5
        lg(m, a) || continue
        v = tn_food_value(S, C, P, g, p, a - A_FOOD + 1, true)
        v > best_v && (best_v = v; best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_food_payment(S, C, P, g, m)
    p = acting_player(S, g)
    lg(m, A_FOOD + NECTAR - 1) && return A_FOOD + NECTAR - 1
    best_a, best_s = 0, -1000f0
    for a in A_FOOD:A_FOOD + 5
        lg(m, a) || continue
        f = a - A_FOOD + 1
        s = Float32(gi(S, g, iFOOD(p, f))) - tn_food_value(S, C, P, g, p, f, false)
        s > best_s && (best_s = s; best_a = a)
    end
    for a in A_CONFIRM:A_CONFIRM + 6
        (lg(m, a) && best_a == 0) && (best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_binary(S, C, P, g, m, ph)
    ph == PH_GF_RESET && return A_NO
    p = acting_player(S, g)
    if ph == PH_LE_BONUS
        spare = Float32(gi(S, g, iHLEN(p))) > tpv(P, T_spare_hand) || Float32(total_food(S, g, p)) > tpv(P, T_spare_food)
        return spare ? A_YES : A_NO
    elseif ph == PH_DC_RESET
        if Float32(total_food(S, g, p)) > tpv(P, T_reset_food_min)
            good = false
            for i in 1:3
                c = gi(S, g, iTRAY(i))
                (c != 0 && tn_bird_value(S, C, P, g, p, c) >= tpv(P, T_tray_good)) && (good = true; break)
            end
            good || return A_YES
        end
        return A_NO
    end
    return A_YES
end

function tn_gain_food_bonus(S, C, P, g, m)
    p = acting_player(S, g)
    hs = gi(S, g, iHLEN(p))
    hs <= 2 && return A_DECLINE
    best_a, worst = A_DECLINE, 1000f0
    for a in A_HAND:A_HAND + 39
        lg(m, a) || continue
        ci = a - A_HAND + 1
        ci > hs && continue
        v = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, ci))
        v < worst && (worst = v; best_a = a)
    end
    return worst < 2f0 ? best_a : A_DECLINE
end

function tn_draw_cards_bonus(S, C, P, g, m)
    p = acting_player(S, g)
    (lg(m, A_FOOD + NECTAR - 1) && gi(S, g, iFOOD(p, NECTAR)) > 0) && return A_FOOD + NECTAR - 1
    best_a, most = A_DECLINE, 0
    for a in A_BOARD:A_BOARD + 14
        lg(m, a) || continue
        bi = a - A_BOARD + 1
        bi > gi(S, g, iNB(p)) && continue
        e = gi(S, g, iBEGG(p, bi))
        e > most && (most = e; best_a = a)
    end
    return most >= 2 ? best_a : A_DECLINE
end

function tn_board_bird(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_s = 0, -1000f0
    for a in A_BOARD:A_BOARD + 14
        lg(m, a) || continue
        bi = a - A_BOARD + 1
        bi > gi(S, g, iNB(p)) && continue
        s = Float32(cv(C, gi(S, g, iBCARD(p, bi)), C_VP)) + mulr(Float32(gi(S, g, iBEGG(p, bi))), 0.5f0)
        s > best_s && (best_s = s; best_a = a)
    end
    (lg(m, A_DECLINE) && best_a == 0) && return A_DECLINE
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_hand_card(S, C, P, g, m)
    p = acting_player(S, g)
    hs = gi(S, g, iHLEN(p))
    (lg(m, A_DECLINE) && hs <= 2) && return A_DECLINE
    best_a, worst = 0, 1000f0
    for a in A_HAND:A_HAND + 39
        lg(m, a) || continue
        ci = a - A_HAND + 1
        ci > hs && continue
        v = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, ci))
        v < worst && (worst = v; best_a = a)
    end
    best_a > 0 && return best_a
    lg(m, A_DECLINE) && return A_DECLINE
    return first_legal(m)
end

function tn_keep_card(S, C, P, g, m)
    p = acting_player(S, g); best_a, best_v = 0, -1000f0
    for a in A_HAND:A_HAND + 39
        (lg(m, a) && a - A_HAND + 1 <= gi(S, g, iHLEN(p))) || continue
        v = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, a - A_HAND + 1))
        v > best_v && (best_v = v; best_a = a)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_numeric(S, C, P, g, m)
    n = 0
    for a in A_NUMERIC:A_NUMERIC + 9
        lg(m, a) && (n += 1)
    end
    n == 0 && return first_legal(m)
    k = clamp(unsafe_trunc(Int, round(mulr(tpv(P, T_numeric_frac), Float32(n - 1)))) + 1, 1, n)
    for a in A_NUMERIC:A_NUMERIC + 9
        lg(m, a) || continue
        k -= 1
        k == 0 && return a
    end
    return first_legal(m)
end

function tn_most(m)
    for a in A_NUMERIC+9:-1:A_NUMERIC
        lg(m, a) && return a
    end
    return first_legal(m)
end

function tn_cache_point(m)
    lg(m, A_FOOD + 4) && return A_FOOD + 4
    lg(m, A_FOOD + 2) && return A_FOOD + 2
    return first_legal(m)
end

@inline setup_before(vi, i, vj, j) = isless(-vi, -vj) || (isequal(-vi, -vj) && i < j)

function tn_setup(S, C, P, g, m)
    fl = first_legal(m)
    fl == 0 && return 1
    p = acting_player(S, g)
    hs = gi(S, g, iHLEN(p))
    if gi(S, g, F_PCK) == K_SETUP_BONUS
        best_a, best_n, j = fl, -1, 0
        for a in 1:NUM_ACTIONS
            lg(m, a) || continue
            j += 1
            j > gi(S, g, iBONLEN(p)) && break
            b = gi(S, g, iBON(p, j))
            n = 0
            for k in 1:hs
                qual_bonus(P, hand_card(S, g, p, k), b) && (n += 1)
            end
            n > best_n && (best_n = n; best_a = a)
        end
        return best_a
    end
    kept = gi(S, g, F_SETUP_KC)
    n_target = clamp(unsafe_trunc(Int, round(tpv(P, T_keep_n_cards))), 0, 5)
    cnt = 0; pi_ = 0; pv = 0f0
    for _ in 1:hs
        bi = 0; bv = 0f0
        for i in 1:hs
            vi = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, i))
            (pi_ != 0 && !setup_before(pv, pi_, vi, i)) && continue
            (bi == 0 || setup_before(vi, i, bv, bi)) && (bi = i; bv = vi)
        end
        bi == 0 && break
        pi_ = bi; pv = bv
        cnt >= n_target && break
        if bv >= tpv(P, T_keep_val_min)
            cnt += 1
            idx = bi - 1
            (!digits_has(kept, idx + 1) && idx + A_HAND <= NUM_ACTIONS && lg(m, A_HAND + idx)) && return A_HAND + idx
        end
    end
    best_a, best_v = 0, -1000f0
    for a in A_FOOD:A_FOOD + 5
        lg(m, a) || continue
        v = tn_food_value(S, C, P, g, p, a - A_FOOD + 1, true)
        v > best_v && (best_v = v; best_a = a)
    end
    return best_a > 0 ? best_a : fl
end

function hr_habitat_power(S, C, P, g, m)
    p = acting_player(S, g)
    best_a, best_c = 0, -1
    for a in A_FOOD + 6:A_FOOD + 9
        lg(m, a) || continue
        h = a - (A_FOOD + 6) + 1
        if h <= 3
            n = birds_in_hab(S, g, p, h)
            n > best_c && (best_c = n; best_a = a)
        end
    end
    best_a > 0 && return best_a
    lg(m, A_FOOD + 9) && return A_FOOD + 9
    lg(m, A_DECLINE) && return A_DECLINE
    return first_legal(m)
end

function hr_opp_bird(m)
    for a in A_NO + 1:A_NO + 15
        lg(m, a) && return a
    end
    lg(m, A_DECLINE) && return A_DECLINE
    return first_legal(m)
end

function tn_power_choice(S, C, P, g, m)
    any_lg(m, A_HAND, A_HAND + 39) && return tn_hand_card(S, C, P, g, m)
    any_lg(m, A_BOARD, A_BOARD + 14) && return tn_board_bird(S, C, P, g, m)
    any_lg(m, A_FOOD, A_FOOD + 5) && return tn_food_type(S, C, P, g, m)
    any_lg(m, A_FEEDER, A_FEEDER + 4) && return tn_feeder_die(S, C, P, g, m)
    any_lg(m, A_TRAY_DECK, A_TRAY_DECK + 3) && return tn_draw_card_choice(S, C, P, g, m)
    any_lg(m, A_FOOD + 6, A_FOOD + 9) && return hr_habitat_power(S, C, P, g, m)
    any_lg(m, A_NO + 1, A_NO + 15) && return hr_opp_bird(m)
    any_lg(m, A_NUMERIC, A_NUMERIC + 9) && return tn_numeric(S, C, P, g, m)
    lg(m, A_YES) && return A_YES
    lg(m, A_DECLINE) && return A_DECLINE
    return first_legal(m)
end

@inline tn_or_first(m, a) = lg(m, a) ? a : first_legal(m)
@inline function tn_yesno(m, yes::Bool)
    a = yes ? A_YES : A_NO; b = yes ? A_NO : A_DECLINE
    return lg(m, a) ? a : tn_or_first(m, b)
end

function tn_food_spare(S, C, P, g, m)
    p = acting_player(S, g); best_a = 0; best_v = 0f0
    for f in 1:6
        lg(m, A_FOOD + f - 1) || continue
        v = Float32(gi(S, g, iFOOD(p, f))) - tn_food_value(S, C, P, g, p, f, true)
        (best_a == 0 || v > best_v) && (best_a = A_FOOD + f - 1; best_v = v)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_list_card(S, C, P, g, m, key, most::Bool)
    i = pc_find_exact(S, g, key, gi(S, g, F_PCKP), 0); p = acting_player(S, g); best_a = 0; best_v = 0f0
    for n in 1:(i == 0 ? 0 : min(gi(S, g, iPCLEN(i)), 10))
        c = gi(S, g, iPCL(gi(S, g, iPCV(i)) + n))
        (lg(m, A_NUMERIC + n - 1) && c > 0) || continue
        v = tn_bird_value(S, C, P, g, p, c)
        (best_a == 0 || (most ? v > best_v : v < best_v)) && (best_a = A_NUMERIC + n - 1; best_v = v)
    end
    return best_a, best_v
end

function tn_bonus_entry(S, C, g, m, held::Bool)
    p = acting_player(S, g); i = held ? 0 : pc_find_exact(S, g, KA_DRAWN_BONUS, gi(S, g, F_PCKP), 0)
    len = held ? gi(S, g, iBONLEN(p)) : i == 0 ? 0 : gi(S, g, iPCLEN(i)); best_a = 0; best_v = 0
    for n in 1:min(len, 10)
        lg(m, A_NUMERIC + n - 1) || continue
        b = held ? gi(S, g, iBON(p, n)) : gi(S, g, iPCL(gi(S, g, iPCV(i)) + n))
        b > 0 || continue
        v = bonus_score(S, C, g, p, b)
        (best_a == 0 || (held ? v < best_v : v > best_v)) && (best_a = A_NUMERIC + n - 1; best_v = v)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_face_most(S, g, m)
    best_a = 0; best_n = 0; nd = gi(S, g, F_DICE_N)
    for d in 1:nd
        lg(m, A_FEEDER + d - 1) || continue
        n = 0
        for x in 1:nd
            gi(S, g, iDICE(x)) == gi(S, g, iDICE(d)) && (n += 1)
        end
        n > best_n && (best_a = A_FEEDER + d - 1; best_n = n)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_tray_tuck(S, C, g, m)
    best_a = 0; best_w = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (lg(m, A_TRAY_DECK + t - 1) && c > 0) || continue
        w = cv(C, c, C_WING)
        (best_a == 0 || w < best_w) && (best_a = A_TRAY_DECK + t - 1; best_w = w)
    end
    return best_a > 0 ? best_a : first_legal(m)
end

function tn_trade_hand(S, C, P, g, m)
    p = acting_player(S, g); best_a = 0; low = 0f0; top = -1000f0
    for k in 1:min(gi(S, g, iHLEN(p)), 40)
        lg(m, A_HAND + k - 1) || continue
        v = tn_bird_value(S, C, P, g, p, hand_card(S, g, p, k))
        (best_a == 0 || v < low) && (best_a = A_HAND + k - 1; low = v)
    end
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        c > 0 && (top = max(top, tn_bird_value(S, C, P, g, p, c)))
    end
    (best_a == 0 || (top <= low && lg(m, A_DECLINE))) && return tn_or_first(m, A_DECLINE)
    return best_a
end

function tn_drawn_poor(S, C, P, g)
    i = pc_find_exact(S, g, KA_DRAWN_CARDS, gi(S, g, F_PCKP), 0)
    (i > 0 && gi(S, g, iPCLEN(i)) > 0) || return false
    c = gi(S, g, iPCL(gi(S, g, iPCV(i)) + 1))
    return c > 0 && tn_bird_value(S, C, P, g, acting_player(S, g), c) < tpv(P, T_deck_val)
end
function tn_rolled_inv(S, g)
    for r in 0:2
        i = pc_find_exact(S, g, KF_I_ROLL_1 + 2r, gi(S, g, F_PCKP), 0); i == 0 && continue
        f = gi(S, g, iPCV(i))
        (1 <= f <= 6 && (face_food1(f) == FD_INV || face_food2(f) == FD_INV)) && return true
    end
    return false
end

function tn_pay_source(S, C, g, m, pk)
    if pk == K_PAY_SRC
        lg(m, A_DECLINE) && return A_DECLINE
        p = acting_player(S, g)
        for k in 1:gi(S, g, iNB(p))
            (lg(m, A_BOARD + k - 1) && cv(C, gi(S, g, iBCARD(p, k)), C_SPENDCACHE) != 3) && return A_BOARD + k - 1
        end
        return first_legal(m)
    end
    i = pc_find_exact(S, g, K_I_PAY_FOOD, gi(S, g, F_PCKP), 0)
    f = i == 0 ? 0 : gi(S, g, iPCV(i))
    (1 <= f <= 6 && lg(m, A_FOOD + f - 1)) && return A_FOOD + f - 1
    for x in (1, 2, 4, 6, 5, 3)
        lg(m, A_FOOD + x - 1) && return A_FOOD + x - 1
    end
    return first_legal(m)
end

function tn_fan(S, C, P, g, m, k)
    k == KF_PAY_FOOD && return tn_food_payment(S, C, P, g, m)
    if k == KF_OPP_GIVE_FOOD
        (lg(m, A_DECLINE) && board_cap(S, C, g, acting_player(S, g)) <= 0) && return A_DECLINE
        return tn_food_spare(S, C, P, g, m)
    end
    (k == KF_GIVE_FOOD || k == KF_CACHE_OWN || k == KF_CACHE_GAINED) && return tn_food_spare(S, C, P, g, m)
    (k == KF_CACHE_SUPPLY || k == KF_CACHE_PAID || k == KF_JAY_FOOD || k == KF_CACHE_DIE_FOOD) && return tn_cache_point(m)
    (k == KF_GAIN_FOOD || k == KF_OPP_GAIN_FOOD || k == KF_PAIR_FOOD) && return tn_food_type(S, C, P, g, m)
    if KF_G1_RESET <= k <= KF_G3_FOOD
        r = (k - KF_G1_RESET) % 3
        r == 1 && return tn_feeder_die(S, C, P, g, m)
        r == 2 && return tn_food_type(S, C, P, g, m)
    end
    (KF_G1_RESET <= k <= KF_G3_FOOD || k == KF_MAY_RESET) &&
        return tn_yesno(m, !(feeder_has(S, g, FD_FRUIT) || feeder_has(S, g, NECTAR)))
    (k == KF_PAIR_DIE || k == KF_CACHE_DIE) && return tn_feeder_die(S, C, P, g, m)
    k == KF_FACE_DIE && return tn_face_most(S, g, m)
    if k == KF_ROLL_1
        for a in A_FEEDER+4:-1:A_FEEDER
            lg(m, a) && return a
        end
        return first_legal(m)
    end
    (k == KF_TRAY_DRAW || k == KF_TRADE_TRAY || k == KF_PLAY_TRAY) && return tn_draw_card_choice(S, C, P, g, m)
    k == KF_TRAY_TUCK && return tn_tray_tuck(S, C, g, m)
    k == KF_TRADE_HAND && return tn_trade_hand(S, C, P, g, m)
    (KF_TUCK_1 <= k <= KF_TUCK_5 || k == KF_OPP_TUCK || k == KF_HAND_DISCARD) && return tn_hand_card(S, C, P, g, m)
    (KF_TUCK_BEHIND_1 <= k <= KF_TUCK_BEHIND_3 || k == KF_OPP_TUCK_BEHIND) && return tn_board_bird(S, C, P, g, m)
    (KF_EGG_1 <= k <= KF_EGG_5 || k == KF_OPP_EGG_1 || k == KF_OPP_EGG_BIRD || k == KF_MOVE_TO) &&
        return tn_or_first(m, tn_egg_placement(S, C, P, g, m))
    (k == KF_OPP_GIVE_EGG || k == KF_MOVE_FROM) && return tn_or_first(m, A_DECLINE)
    k == KF_COUNT && return tn_most(m)
    if k == KF_PLAY_CARD || k == KF_OPP_KEEP_CARD
        a, _ = tn_list_card(S, C, P, g, m, KA_DRAWN_CARDS, true)
        return a > 0 ? a : first_legal(m)
    end
    late = gi(S, g, F_ROUND) >= 4
    if k == KF_TUCK_DRAWN
        a, v = tn_list_card(S, C, P, g, m, KA_DRAWN_CARDS, false)
        (a > 0 && lg(m, A_DECLINE) && !late && v >= tpv(P, T_deck_val)) && return A_DECLINE
        return a > 0 ? a : first_legal(m)
    end
    k == KF_SCORE_DRAWN && return tn_bonus_entry(S, C, g, m, false)
    (k == KF_GIVE_BONUS || k == KF_OPP_GIVE_BONUS) && return tn_bonus_entry(S, C, g, m, true)
    k == KF_ROLL_MORE && return tn_yesno(m, !tn_rolled_inv(S, g))
    k == KF_REDRAW_CARD && return tn_yesno(m, tn_drawn_poor(S, C, P, g))
    k == KF_KEEP_OR_TUCK && return tn_yesno(m, !late)
    k == KF_DISCARD_OR_KEEP && return tn_yesno(m, late)
    (k == KF_DRAW_MORE || k == KF_REDRAW_BONUS) && return tn_yesno(m, false)
    (k == KF_OWN_OR_OTHER || KF_OPP_GAIN <= k <= KF_CACHE_RODENT) && return tn_yesno(m, true)
    return first_legal(m)
end

function tuned_action(S, C, P, g, m)
    ph = gi(S, g, F_PHASE)
    ph == PH_SETUP && return tn_setup(S, C, P, g, m)
    ph == PH_NORMAL && return tn_main_action(S, C, P, g, m)
    ph == PH_HAB_SEL && return tn_habitat_selection(S, C, P, g, m)
    ph == PH_BIRD_SEL && return tn_bird_selection(S, C, P, g, m)
    pk = gi(S, g, F_PCK)
    (pk == K_PB_PAY || pk == K_RESET_FOOD) && return tn_food_payment(S, C, P, g, m)
    (CACHE_PAY_CHOICE && (pk == K_PAY_SRC || pk == K_PAY_KIND)) && return tn_pay_source(S, C, g, m, pk)
    (FANPACKS && KF_OWN_OR_OTHER <= pk <= KF_OPP_GIVE_BONUS) && return tn_fan(S, C, P, g, m, pk)
    pk == K_TEMP_KEEP && return tn_keep_card(S, C, P, g, m)
    (pk == K_PB_TOP || pk == K_PB_TOP_BIRD) && return first_legal(m)
    (OPTIONAL_GAINS && pk == KO_EGGS_TO_LAY) && return tn_most(m)
    pk == KA_CACHE_POINT && return tn_cache_point(m)
    pk == K_PINK_ORDER && return first_legal(m)
    (pk == K_REPEAT_BIRD && ph == PH_END_ROUND && gi(S, g, F_PCKP) == 0) && return first_legal(m)
    ph == PH_SLOT_SEL && return first_legal(m)
    ph == PH_EGG_PLACE && return tn_egg_placement(S, C, P, g, m)
    ph == PH_DRAW_CHOICE && return tn_draw_card_choice(S, C, P, g, m)
    (ph == PH_GF_RESET || ph == PH_LE_BONUS || ph == PH_DC_RESET) && return tn_binary(S, C, P, g, m, ph)
    ph == PH_GF_BONUS && return tn_gain_food_bonus(S, C, P, g, m)
    ph == PH_DC_BONUS && return tn_draw_cards_bonus(S, C, P, g, m)
    if ph == PH_FOOD_SEL
        any_lg(m, A_FEEDER, A_FEEDER + 4) && return tn_feeder_die(S, C, P, g, m)
        any_lg(m, A_FOOD, A_FOOD + 5) && return tn_food_type(S, C, P, g, m)
        lg(m, A_YES) && return A_NO
        return first_legal(m)
    end
    ph == PH_FOOD_PAY && return tn_food_payment(S, C, P, g, m)
    ph == PH_EGG_PAY && return tn_board_bird(S, C, P, g, m)
    if ph == PH_EGG_DISCARD
        any_lg(m, A_FOOD, A_FOOD + 5) && return tn_food_type(S, C, P, g, m)
        any_lg(m, A_HAND, A_HAND + 39) && return tn_hand_card(S, C, P, g, m)
        return first_legal(m)
    end
    (ph == PH_BROWN || ph == PH_WHITE || ph == PH_PINK || ph == PH_END_ROUND || ph == PH_END_GAME) &&
        return tn_power_choice(S, C, P, g, m)
    return first_legal(m)
end

@inline cx(W, g, i) = xg(W, g, X_CTX + i)
@inline cx!(W, g, i, v) = xs!(W, g, X_CTX + i, v)
@inline cxadd!(W, g, i, v) = xs!(W, g, X_CTX + i, xg(W, g, X_CTX + i) + v)

@inline function bonus_any(S, P, g, p, card)
    for i in 1:min(gi(S, g, iBONLEN(p)), 2)
        qual_bonus(P, card, gi(S, g, iBON(p, i))) && return true
    end
    return false
end
@inline function goal_any(S, P, g, card)
    for r in 1:4
        goal_rel(S, P, g, card, r) && return true
    end
    return false
end

function public_score(S, C, g, p)
    s = calculate_score(S, C, g, p)
    for k in 1:gi(S, g, iBONLEN(p))
        s -= bonus_score(S, C, g, p, gi(S, g, iBON(p, k)))
    end
    return s
end
@inline hidden_setup(S, g) = HIDDEN_LEGAL && gi(S, g, F_PHASE) == PH_SETUP
@inline public_hand_size(S, g, o) = hidden_setup(S, g) ? SETUP_DEALT_CARDS : gi(S, g, iHLEN(o))
@inline public_food(S, g, o, t) = hidden_setup(S, g) ? SETUP_DEALT_FOOD : gi(S, g, iFOOD(o, t))
@inline function public_goal_count(S, C, g, o, id, side)
    (hidden_setup(S, g) && id == 13) && return side == 1 ? 6 * SETUP_DEALT_FOOD : SETUP_DEALT_CARDS
    return evaluate_goal(S, C, g, o, id, side)
end

function fp_context!(S, C, P, W, g, p, o, ext)
    for f in 1:6
        cx!(W, g, f, Float32(gi(S, g, iFOOD(p, f))) / 5f0)
        cx!(W, g, 6 + f, feeder_has(S, g, f) ? 1f0 : 0f0)
    end
    cx!(W, g, 13, Float32(gi(S, g, F_DICE_N)) / 5f0)
    cx!(W, g, 14, Float32(gi(S, g, F_ROUND)) / 4f0)
    cx!(W, g, 15, Float32(gi(S, g, F_TURN)) / 8f0)
    cx!(W, g, 16, Float32(calculate_score(S, C, g, p)) / 150f0)
    cx!(W, g, 17, Float32(HIDDEN_LEGAL ? public_score(S, C, g, o) : calculate_score(S, C, g, o)) / 150f0)
    cx!(W, g, 18, Float32(public_hand_size(S, g, o)) / 20f0)
    for h in 1:3
        cx!(W, g, 18 + h, Float32(gi(S, g, iNECT(p, h))) / 10f0)
        cx!(W, g, 21 + h, Float32(gi(S, g, iNECT(o, h))) / 10f0)
    end
    cx!(W, g, 25, Float32(gi(S, g, iCUBES(p))) / 8f0)
    cx!(W, g, 26, Float32(gi(S, g, iNB(p))) / 15f0)
    cx!(W, g, 27, Float32(gi(S, g, iNB(o))) / 15f0)
    cx!(W, g, 28, gi(S, g, F_FIRST) == p ? 1f0 : 0f0)
    cx!(W, g, 29, gi(S, g, F_PHASE) == PH_NORMAL ? 1f0 : 0f0)
    cx!(W, g, 30, Float32(gi(S, g, F_DECK_N)) / 100f0)
    cx!(W, g, 31, Float32(gi(S, g, F_PHASE)) / 22f0)
    for h in 1:3
        cx!(W, g, 31 + h, Float32(birds_in_hab(S, g, p, h)) / 5f0)
    end
    hs = gi(S, g, iHLEN(p))
    cx!(W, g, 35, Float32(hs) / 20f0)
    cx!(W, g, 36, Float32(board_cap(S, C, g, p)) / 15f0)
    npl = 0
    for k in 1:hs
        playable_now(S, C, g, p, hand_card(S, g, p, k)) && (npl += 1)
    end
    cx!(W, g, 37, Float32(npl) / 20f0)
    nt = 0
    for i in 1:3
        gi(S, g, iTRAY(i)) != 0 && (nt += 1)
    end
    cx!(W, g, 38, Float32(nt) / 3f0)
    ext || return nothing
    for i in 39:74
        cx!(W, g, i, 0f0)
    end
    sumvp = 0f0; nbonus = 0; ngoal = 0; minmiss = -1; n1miss = 0
    for k in 1:hs
        c = hand_card(S, g, p, k)
        ba = bonus_any(S, P, g, p, c)
        ba && (nbonus += 1)
        goal_any(S, P, g, c) && (ngoal += 1)
        if playable_now(S, C, g, p, c)
            v = Float32(cv(C, c, C_VP)) / 9f0; sumvp += v
            for h in 1:3
                has_hab(C, c, h) || continue
                o3 = 38 + 3 * (h - 1)
                cx!(W, g, o3 + 1, max(cx(W, g, o3 + 1), v)); cxadd!(W, g, o3 + 2, 1f0)
                ba && cxadd!(W, g, o3 + 3, 1f0)
            end
        else
            mm = missing_total(S, C, g, p, c)
            (minmiss < 0 || mm < minmiss) && (minmiss = mm)
            mm == 1 && (n1miss += 1)
        end
    end
    for h in 1:3
        o3 = 38 + 3 * (h - 1)
        cx!(W, g, o3 + 2, cx(W, g, o3 + 2) / 5f0); cx!(W, g, o3 + 3, cx(W, g, o3 + 3) / 5f0)
    end
    cx!(W, g, 48, sumvp / 5f0); cx!(W, g, 49, Float32(nbonus) / 10f0); cx!(W, g, 50, Float32(ngoal) / 10f0)
    cx!(W, g, 51, Float32(max(minmiss, 0)) / 5f0); cx!(W, g, 52, Float32(n1miss) / 10f0)
    nb = min(gi(S, g, iBONLEN(p)), 2)
    for k in 1:gi(S, g, iNB(p))
        c = gi(S, g, iBCARD(p, k))
        f = 0f0
        for j in 24:30
            f += pfv(P, c, j)
        end
        cxadd!(W, g, 53, f)
        for j in 1:5
            cxadd!(W, g, 53 + j, pfv(P, c, 30 + j))
        end
        for i in 1:nb
            qual_bonus(P, c, gi(S, g, iBON(p, i))) && cxadd!(W, g, 58 + i, 1f0)
        end
        for r in 1:4
            goal_rel(S, P, g, c, r) && cxadd!(W, g, 60 + r, 1f0)
        end
        cxadd!(W, g, 74, Float32(cv(C, c, C_VP)) / 9f0)
    end
    for k in 1:gi(S, g, iNB(o))
        c = gi(S, g, iBCARD(o, k))
        for r in 1:4
            goal_rel(S, P, g, c, r) && cxadd!(W, g, 64 + r, 1f0)
        end
        cxadd!(W, g, 69, Float32(cv(C, c, C_VP)) / 9f0)
    end
    for i in 53:69
        cx!(W, g, i, cx(W, g, i) / 5f0)
    end
    cx!(W, g, 74, cx(W, g, 74) / 5f0)
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        c == 0 && continue
        playable_now(S, C, g, p, c) && cxadd!(W, g, 70, 1f0 / 3f0)
        bonus_any(S, P, g, p, c) && cxadd!(W, g, 71, 1f0 / 3f0)
        goal_any(S, P, g, c) && cxadd!(W, g, 72, 1f0 / 3f0)
        cx!(W, g, 73, max(cx(W, g, 73), Float32(cv(C, c, C_VP)) / 9f0))
    end
    return nothing
end

function fp_board_traits!(S, P, W, g, p, off)
    for i in 1:FP_BOARD
        cx!(W, g, off + i, 0f0)
    end
    for k in 1:gi(S, g, iNB(p))
        c = gi(S, g, iBCARD(p, k)); o = off + 24 * (gi(S, g, iBHAB(p, k)) - 1)
        for t in 1:19
            cxadd!(W, g, o + t, pfv(P, c, 45 + t))
        end
        cxadd!(W, g, o + 20, pfv(P, c, 18)); cxadd!(W, g, o + 21, pfv(P, c, 16)); cxadd!(W, g, o + 22, pfv(P, c, 19))
        cxadd!(W, g, o + 23, pfv(P, c, 17)); cxadd!(W, g, o + 24, pfv(P, c, 20))
    end
    for i in 1:FP_BOARD
        cx!(W, g, off + i, cx(W, g, off + i) / 5f0)
    end
    return nothing
end

@inline fp_static_skip(W, base) = false

function fp_card_option!(S, C, P, W, g, p, card, base, bon::Bool = true)
    tab = fp_static_skip(W, base)
    for j in (tab ? NPF + 1 : 1):100
        xs!(W, g, base + j, 0f0)
    end
    if card == 0
        xs!(W, g, base + 100, 1f0)
        return nothing
    end
    if !tab
        for j in 1:NPF
            xs!(W, g, base + j, pfv(P, card, j))
        end
    end
    xs!(W, g, base + 87, playable_now(S, C, g, p, card) ? 1f0 : 0f0)
    for f in 1:6
        xs!(W, g, base + 87 + f, Float32(food_missing(S, C, g, p, card, f)) / 5f0)
    end
    for i in 1:(bon ? min(gi(S, g, iBONLEN(p)), 2) : 0)
        xs!(W, g, base + 93 + i, qual_bonus(P, card, gi(S, g, iBON(p, i))) ? 1f0 : 0f0)
    end
    for r in 1:4
        xs!(W, g, base + 95 + r, goal_rel(S, P, g, card, r) ? 1f0 : 0f0)
    end
    return nothing
end

function fp_prepare!(W, g, s)
    nh = woff(W, s, O_NH); n1 = woff(W, s, O_N1)
    o1 = woff(W, s, O_W1C); ob = woff(W, s, O_B1)
    for i in 1:nh
        acc = 0f0
        r = o1 + (i - 1) * n1
        for j in 1:n1
            acc += mulr(wv(W, r + j), xg(W, g, X_CTX + j))
        end
        xs!(W, g, X_HC + i, acc + wv(W, ob + i))
    end
    return nothing
end

function fp_score(W, g, s)
    nh = woff(W, s, O_NH); no = woff(W, s, O_NO)
    oo = woff(W, s, O_W1O); o2 = woff(W, s, O_W2)
    sc = wv(W, woff(W, s, O_B2) + 1)
    nh2 = woff(W, s, O_NH2)
    if nh2 > 0
        for i in 1:nh
            acc = 0f0
            r = oo + (i - 1) * no
            for j in 1:no
                acc += mulr(wv(W, r + j), xg(W, g, X_OPT + j))
            end
            hv = acc + xg(W, g, X_HC + i)
            xs!(W, g, X_H1 + i, hv > 0f0 ? hv : 0f0)
        end
        om = woff(W, s, O_W2M); ob = woff(W, s, O_B2M)
        i = 1
        while i <= nh2
            r1 = om + (i - 1) * nh; r2 = r1 + nh; r3 = r2 + nh; r4 = r3 + nh
            a1 = 0f0; a2 = 0f0; a3 = 0f0; a4 = 0f0
            for j in 1:nh
                x = xg(W, g, X_H1 + j)
                a1 += mulr(wv(W, r1 + j), x); a2 += mulr(wv(W, r2 + j), x)
                a3 += mulr(wv(W, r3 + j), x); a4 += mulr(wv(W, r4 + j), x)
            end
            hv = a1 + wv(W, ob + i); hv > 0f0 && (sc += mulr(wv(W, o2 + i), hv))
            hv = a2 + wv(W, ob + i + 1); hv > 0f0 && (sc += mulr(wv(W, o2 + i + 1), hv))
            hv = a3 + wv(W, ob + i + 2); hv > 0f0 && (sc += mulr(wv(W, o2 + i + 2), hv))
            hv = a4 + wv(W, ob + i + 3); hv > 0f0 && (sc += mulr(wv(W, o2 + i + 3), hv))
            i += 4
        end
        return sc
    end
    for i in 1:nh
        acc = 0f0
        r = oo + (i - 1) * no
        for j in 1:no
            acc += mulr(wv(W, r + j), xg(W, g, X_OPT + j))
        end
        hv = acc + xg(W, g, X_HC + i)
        hv > 0f0 && (sc += mulr(wv(W, o2 + i), hv))
    end
    return sc
end

@inline function record_score!(W, g, a, s)
    n = unsafe_trunc(Int, xg(W, g, X_SN))
    xs!(W, g, X_SC + 2n + 1, Float32(a)); xs!(W, g, X_SC + 2n + 2, s)
    xs!(W, g, X_SN, Float32(n + 1))
    return nothing
end
@inline opt_clear!(W, g, n) = (for j in 1:n; xs!(W, g, X_OPT + j, 0f0); end; nothing)

function fp_opt_hab!(S, C, W, g, p, o, h)
    opt_clear!(W, g, 10)
    xs!(W, g, X_OPT + h, 1f0)
    xs!(W, g, X_OPT + 4, Float32(birds_in_hab(S, g, p, h)) / 5f0)
    xs!(W, g, X_OPT + 5, Float32(birds_in_hab(S, g, o, h)) / 5f0)
    mx, cnt = 0f0, 0
    for k in 1:gi(S, g, iHLEN(p))
        c = hand_card(S, g, p, k)
        if has_hab(C, c, h) && playable_now(S, C, g, p, c)
            mx = max(mx, Float32(cv(C, c, C_VP)) / 9f0); cnt += 1
        end
    end
    xs!(W, g, X_OPT + 6, mx); xs!(W, g, X_OPT + 7, Float32(cnt) / 5f0)
    xs!(W, g, X_OPT + 8, cx(W, g, 18 + h))
    sumvp, nb = 0f0, 0
    for k in 1:gi(S, g, iNB(p))
        if gi(S, g, iBHAB(p, k)) == h
            sumvp += Float32(cv(C, gi(S, g, iBCARD(p, k)), C_VP)) / 9f0; nb += 1
        end
    end
    xs!(W, g, X_OPT + 9, nb > 0 ? sumvp / Float32(nb) : 0f0)
    return nothing
end

@inline is_all4_id(c) = c == 168 || c == 243 || c == 262
function fp_main_pre(S, C, g, p)
    mx, cnt = 0f0, 0
    for k in 1:gi(S, g, iHLEN(p))
        c = hand_card(S, g, p, k)
        if playable_now(S, C, g, p, c)
            mx = max(mx, Float32(cv(C, c, C_VP)) / 9f0); cnt += 1
        end
    end
    tray_mx = 0f0
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        c != 0 && (tray_mx = max(tray_mx, Float32(cv(C, c, C_VP)) / 9f0))
    end
    au = Int(gi(S, g, iAU(p)))
    nt = 0
    for k in 1:gi(S, g, iNB(p))
        is_all4_id(gi(S, g, iBCARD(p, k))) && (nt += 1)
    end
    return mx, cnt, tray_mx, au, Float32(4 - count_ones(au & 15)) / 4f0, Float32(min(nt, 3)) / 3f0
end
@inline function fp_opt_main!(W, g, a, mx, cnt, tray_mx, au, left, trig)
    opt_clear!(W, g, 12)
    xs!(W, g, X_OPT + a, 1f0); xs!(W, g, X_OPT + 5, mx); xs!(W, g, X_OPT + 6, Float32(cnt) / 20f0)
    xs!(W, g, X_OPT + 7, cx(W, g, 36)); xs!(W, g, X_OPT + 8, tray_mx)
    used = (au >> (a - 1)) & 1 == 1
    xs!(W, g, X_OPT + 9, used ? 1f0 : 0f0); xs!(W, g, X_OPT + 10, left)
    xs!(W, g, X_OPT + 11, trig); xs!(W, g, X_OPT + 12, (trig > 0f0 && !used) ? 1f0 : 0f0)
    return nothing
end

include("policy_groups.jl")

@inline fp_gopt(W, s) = woff(W, s, O_NO) > (s == 1 ? FP_MAIN_WIDE : s == 3 ? FP_HAB_WIDE : s == 5 ? FP_OPT2_ALL : 100)
@inline fp_gctx(W, s) = woff(W, s, O_N1) > (s == 5 ? FP_CTX2 : FP_CTX1) + FP_BOARD
@inline fp_steps(W, s) = woff(W, s, O_N1) > (s == 5 ? FP_CTX2 : FP_CTX1) + FP_BOARD + FP_GRP
@inline fp_wide(W, s) = woff(W, s, O_NO) > (s == 1 ? FP_MAIN_OLD : FP_HAB_OLD)

function fast_action(S, C, P, W, g, m)
    xs!(W, g, X_SN, 0f0)
    ph = gi(S, g, F_PHASE)
    s = ph == PH_NORMAL ? 1 : ph == PH_BIRD_SEL ? 2 : ph == PH_HAB_SEL ? 3 : ph == PH_DRAW_CHOICE ? 4 : 0
    if s == 0 || woff(W, s, O_NH) == 0
        woff(W, 5, O_NH) == 0 && return tuned_action(S, C, P, g, m)
        return fast_sub_action(S, C, P, W, g, m)
    end
    p = acting_player(S, g); o = opp(p)
    fp_context!(S, C, P, W, g, p, o, woff(W, s, O_N1) > 38)
    woff(W, s, O_N1) > FP_CTX1 && fp_board_traits!(S, P, W, g, p, FP_CTX1)
    gctx = fp_gctx(W, s); gopt = fp_gopt(W, s)
    if gctx || gopt
        fp_grp_prep!(S, C, P, W, g, p, o, false)
        gctx && fp_grp_ctx!(S, C, P, W, W, g, p, o, FP_CTX1 + FP_BOARD, fp_steps(W, s))
    end
    fp_prepare!(W, g, s)
    best_a, best_s = 0, -Inf32
    if ph == PH_BIRD_SEL
        hsel = gi(S, g, F_PPB_HAB)
        for k in 1:gi(S, g, iHLEN(p))
            a = A_BIRD_SEL + k - 1
            (a <= NUM_ACTIONS && lg(m, a)) || continue
            fp_card_option!(S, C, P, W, g, p, hand_card(S, g, p, k), X_OPT)
            gopt && fp_grp_bird!(S, C, W, W, g, p, hand_card(S, g, p, k), hsel)
            sc = fp_score(W, g, s); record_score!(W, g, a, sc)
            sc > best_s && (best_s = sc; best_a = a)
        end
    elseif ph == PH_DRAW_CHOICE
        for i in 1:3
            a = A_TRAY_DECK + i - 1
            c = gi(S, g, iTRAY(i))
            (lg(m, a) && c != 0) || continue
            fp_card_option!(S, C, P, W, g, p, c, X_OPT)
            sc = fp_score(W, g, s); record_score!(W, g, a, sc)
            sc > best_s && (best_s = sc; best_a = a)
        end
        a = A_TRAY_DECK + 3
        if lg(m, a)
            fp_card_option!(S, C, P, W, g, p, 0, X_OPT)
            sc = fp_score(W, g, s); record_score!(W, g, a, sc)
            sc > best_s && (best_s = sc; best_a = a)
        end
    elseif ph == PH_HAB_SEL
        wide = fp_wide(W, s)
        wide && fp_optin!(S, C, P, W, g, p, o)
        for h in 1:3
            a = A_HAB_SEL + h - 1
            lg(m, a) || continue
            fp_opt_hab!(S, C, W, g, p, o, h)
            wide && fp_opt_hab_in!(W, W, g, h)
            gopt && fp_grp_hab!(W, W, g, h)
            sc = fp_score(W, g, s); record_score!(W, g, a, sc)
            sc > best_s && (best_s = sc; best_a = a)
        end
    else
        wide = fp_wide(W, s)
        wide && fp_optin!(S, C, P, W, g, p, o)
        mx, cnt, tray_mx, au, left, trig = fp_main_pre(S, C, g, p)
        for a in 1:4
            lg(m, a) || continue
            fp_opt_main!(W, g, a, mx, cnt, tray_mx, au, left, trig)
            wide && fp_opt_main_in!(W, W, g, a)
            gopt && fp_grp_main!(W, W, g, a)
            sc = fp_score(W, g, s); record_score!(W, g, a, sc)
            sc > best_s && (best_s = sc; best_a = a)
        end
    end
    best_a > 0 && return best_a
    xs!(W, g, X_SN, 0f0)
    return tuned_action(S, C, P, g, m)
end

@inline function pending_card(S, g, p, o)
    pp = gi(S, g, F_PPB_P); pk = gi(S, g, F_PPB_K)
    (pp == p && pk > 0) && return gi(S, g, iBCARD(p, pk))
    (pp == o && pk > 0) && return gi(S, g, iBCARD(o, pk))
    hi = gi(S, g, F_PPB_HIDX)
    (0 <= hi < gi(S, g, iHLEN(p))) && return hand_card(S, g, p, hi + 1)
    return 0
end

@inline function bird_extras!(S, C, W, g, q, k)
    e = gi(S, g, iBEGG(q, k))
    xs!(W, g, X_OPT + 117, Float32(e) / 6f0)
    xs!(W, g, X_OPT + 118, Float32(max(cv(C, gi(S, g, iBCARD(q, k)), C_EGGLIM) - e, 0)) / 6f0)
    t = 0
    for f in 1:6
        t += gi(S, g, iBCF(q, k, f))
    end
    xs!(W, g, X_OPT + 119, Float32(t) / 5f0)
    xs!(W, g, X_OPT + 120, Float32(gi(S, g, iBTUCK(q, k))) / 5f0)
    return nothing
end

const FPK_TRAY = 1
const FPK_PBOARD = 2
const FPK_OPPEGG = 3
const FPK_LIST = 4
const FPK_PHAND = 5
function fp_key_classes()
    out = NTuple{4, Int}[]
    for (b, names) in ((KB_SHARED, KEYS_SHARED), (KB_BASE, KEYS_BASE), (KB_EUR, KEYS_EUR), (KB_OCE, KEYS_OCE), (KB_ASIA, KEYS_ASIA))
        for (i, nm) in enumerate(names)
            base = nm
            while true
                if startswith(base, "copy_"); base = base[6:end]
                elseif startswith(base, "white_"); base = base[7:end]
                elseif (m = match(r"^pred[0-9]+_", base)) !== nothing; base = base[length(m.match) + 1:end]
                else break end
            end
            cls = 0; n = 0; lc = 0
            if base == "tray_card" || base == "tray_card_behind"
                cls = FPK_TRAY
            elseif (m = match(r"^p([0-9]+)_egg_bird$", base)) !== nothing || (m = match(r"^opp_([0-9]+)_cavity_egg$", base)) !== nothing
                cls = FPK_PBOARD; n = parse(Int, m.captures[1])
            elseif startswith(base, "opp_egg_bird_")
                cls = 0
            elseif base == "opp_egg_bird"
                cls = FPK_OPPEGG
            elseif (m = match(r"^p([0-9]+)_card$", base)) !== nothing || (m = match(r"^player_([0-9]+)_card$", base)) !== nothing
                cls = FPK_PHAND; n = parse(Int, m.captures[1])
            end
            cls == 0 && continue
            base == nm || error("fp_key_classes: rule key $(nm) has a prefix in its own name")
            push!(out, (b + i, cls, n, lc))
        end
    end
    return Tuple(out)
end
const FP_KEY_CLASSES = fp_key_classes()
@inline function fp_key_class(k)
    for e in FP_KEY_CLASSES
        e[1] == k && return e[2], e[3], e[4]
    end
    return 0, 0, 0
end
@inline function fp_pending_base(S, g)
    k = gi(S, g, F_PCK)
    k >= KB_SHARED || return 0, 0, 0, 0
    r = gi(S, g, F_PCKP) % PFX_PRED
    x = r
    while x > 0
        x % 4 == PFX_REPEAT && return 0, 0, 0, 0
        x ÷= 4
    end
    c, n, lc = fp_key_class(k)
    return c, n, lc, r
end
@inline function fp_hand_owner(S, g, p)
    gi(S, g, F_PHASE) == PH_PINK && return 3 - gi(S, g, F_CUR)
    c, n, _, _ = fp_pending_base(S, g)
    c == FPK_PHAND && return 1 <= n <= 2 ? n : p
    return p
end
@inline function fp_board_src(S, g, p, o)
    gi(S, g, F_PHASE) == PH_PINK && return 3 - gi(S, g, F_CUR), 0
    c, n, lc, r = fp_pending_base(S, g)
    if c == FPK_PBOARD
        return (1 <= n <= 2 ? n : p), 0
    elseif c == FPK_LIST
        return p, (lc == 0 ? 0 : pc_find_exact(S, g, lc, r, 0))
    elseif c == FPK_OPPEGG
        return ((gi(S, g, F_PPB_P) == o && gi(S, g, F_PPB_K) > 0) ? p : o), 0
    end
    return p, 0
end
@inline function fp_board_bird(S, g, p, o, k)
    q, i = fp_board_src(S, g, p, o)
    if i == 0
        return k <= gi(S, g, iNB(q)) ? (q, k) : (0, 0)
    end
    k <= gi(S, g, iPCLEN(i)) || return 0, 0
    v = gi(S, g, iPCL(gi(S, g, iPCV(i)) + k))
    return v ÷ 100, v % 100
end
@inline function fp_tray_card(S, C, g, j)
    c, _, _, _ = fp_pending_base(S, g)
    c == FPK_TRAY || return gi(S, g, iTRAY(j))
    pp = gi(S, g, F_PPB_P); pk = gi(S, g, F_PPB_K)
    id = (pp > 0 && pk > 0) ? gi(S, g, iBCARD(pp, pk)) : 0
    id == 337 && return gi(S, g, iTRAY(j))
    m = 0
    for i in 1:3
        cd = gi(S, g, iTRAY(i))
        cd == 0 && continue
        ok = id == 85 ? has_hab(C, cd, GRASSLAND) : id == 230 ? has_hab(C, cd, WETLAND) :
             id == 335 ? (cv(C, cd, C_NEST) == NEST_PLATFORM || cv(C, cd, C_NEST) == NEST_WILD) :
             id == 398 ? cv(C, cd, C_FC) > 0 : true
        ok || continue
        m += 1
        m == j && return cd
    end
    return 0
end

function fp_option2!(S, C, P, W, g, p, o, a)
    opt_clear!(W, g, FP_OPT2_G)
    if A_HAB_SEL <= a <= A_HAB_SEL + 2
        h = a - A_HAB_SEL + 1
        xs!(W, g, X_OPT + 1, 1f0); xs!(W, g, X_OPT + 129 + h, 1f0)
        xs!(W, g, X_OPT + 133, Float32(birds_in_hab(S, g, p, h)) / 5f0)
    elseif A_BIRD_SEL <= a <= A_BIRD_SEL + 39
        k = a - A_BIRD_SEL + 1
        k <= gi(S, g, iHLEN(p)) || return false
        xs!(W, g, X_OPT + 2, 1f0)
        fp_card_option!(S, C, P, W, g, p, hand_card(S, g, p, k), X_OPT + 16)
    elseif A_SLOT_SEL <= a <= A_SLOT_SEL + 4
        xs!(W, g, X_OPT + 3, 1f0); xs!(W, g, X_OPT + 134, Float32(a - A_SLOT_SEL + 1) / 5f0)
    elseif A_HAND <= a <= A_HAND + 39
        k = a - A_HAND + 1
        q = fp_hand_owner(S, g, p)
        k <= gi(S, g, iHLEN(q)) || return false
        (HIDDEN_LEGAL && q != p) && return false
        xs!(W, g, X_OPT + 4, 1f0)
        fp_card_option!(S, C, P, W, g, p, hand_card(S, g, q, k), X_OPT + 16)
    elseif A_BOARD <= a <= A_BOARD + 14
        q, k = fp_board_bird(S, g, p, o, a - A_BOARD + 1)
        q == 0 && return false
        xs!(W, g, X_OPT + 5, 1f0)
        fp_card_option!(S, C, P, W, g, p, gi(S, g, iBCARD(q, k)), X_OPT + 16)
        bird_extras!(S, C, W, g, q, k)
    elseif A_FOOD <= a <= A_FOOD + 5
        t = a - A_FOOD + 1
        xs!(W, g, X_OPT + 6, 1f0); xs!(W, g, X_OPT + 120 + t, 1f0)
        xs!(W, g, X_OPT + 127, Float32(gi(S, g, iFOOD(p, t))) / 5f0)
        xs!(W, g, X_OPT + 128, feeder_has(S, g, t) ? 1f0 : 0f0)
        xs!(W, g, X_OPT + 129, t == 6 ? 1f0 : 0f0)
    elseif A_FOOD + 6 <= a <= A_FOOD + 9
        h = a - (A_FOOD + 6) + 1
        xs!(W, g, X_OPT + 7, 1f0)
        if h <= 3
            xs!(W, g, X_OPT + 129 + h, 1f0)
            xs!(W, g, X_OPT + 133, Float32(birds_in_hab(S, g, p, h)) / 5f0)
        else
            xs!(W, g, X_OPT + 16, 1f0)
        end
    elseif A_NUMERIC <= a <= A_NUMERIC + 9
        xs!(W, g, X_OPT + 8, 1f0); xs!(W, g, X_OPT + 135, Float32(a - A_NUMERIC) / 10f0)
        if gi(S, g, F_PHASE) == PH_SETUP && gi(S, g, F_PCK) == K_SETUP_BONUS
            bi = a - A_NUMERIC + 1
            bi <= gi(S, g, iBONLEN(p)) || return false
            b = gi(S, g, iBON(p, bi))
            xs!(W, g, X_OPT + 153, Float32(pbv(P, b, PB_BCAT)) / 10f0)
            kept = gi(S, g, F_SETUP_KC); nd = 0; nk = 0
            for k in 1:gi(S, g, iHLEN(p))
                if qual_bonus(P, hand_card(S, g, p, k), b)
                    nd += 1
                    digits_has(kept, k) && (nk += 1)
                end
            end
            xs!(W, g, X_OPT + 154, Float32(nd) / 5f0); xs!(W, g, X_OPT + 155, Float32(nk) / 5f0)
            nt = 0
            for i in 1:3
                c = gi(S, g, iTRAY(i))
                (c != 0 && qual_bonus(P, c, b)) && (nt += 1)
            end
            xs!(W, g, X_OPT + 156, Float32(nt) / 3f0)
        end
    elseif A_TRAY_DECK <= a <= A_TRAY_DECK + 3
        slot = a - A_TRAY_DECK + 1
        if slot <= 3
            c = fp_tray_card(S, C, g, slot)
            c == 0 && return false
            xs!(W, g, X_OPT + 9, 1f0)
            fp_card_option!(S, C, P, W, g, p, c, X_OPT + 16)
        else
            xs!(W, g, X_OPT + 10, 1f0); xs!(W, g, X_OPT + 116, 1f0)
        end
    elseif a == A_YES
        xs!(W, g, X_OPT + 11, 1f0)
    elseif a == A_NO
        xs!(W, g, X_OPT + 12, 1f0)
    elseif A_NO + 1 <= a <= A_NO + 15
        k = a - A_NO
        k <= gi(S, g, iNB(o)) || return false
        xs!(W, g, X_OPT + 13, 1f0)
        fp_card_option!(S, C, P, W, g, o, gi(S, g, iBCARD(o, k)), X_OPT + 16, !HIDDEN_LEGAL)
        bird_extras!(S, C, W, g, o, k)
    elseif A_FEEDER <= a <= A_FEEDER + 4
        i = a - A_FEEDER + 1
        nd = gi(S, g, F_DICE_N)
        if i == nd + 1 && gi(S, g, F_PCK) >= KB_SHARED && gi(S, g, F_PCT) == CT_DIE && gi(S, g, F_PHASE) != PH_FOOD_SEL
            xs!(W, g, X_OPT + 14, 1f0); xs!(W, g, X_OPT + 149, Float32(nd) / 5f0)
            return true
        end
        i <= nd || return false
        face = gi(S, g, iDICE(i))
        xs!(W, g, X_OPT + 14, 1f0); xs!(W, g, X_OPT + 140 + face, 1f0)
        f2 = face_food2(face)
        own = gi(S, g, iFOOD(p, face_food1(face)))
        f2 != 0 && (own = max(own, gi(S, g, iFOOD(p, f2))))
        xs!(W, g, X_OPT + 147, Float32(own) / 5f0)
        cnt = 0
        for k in 1:nd
            gi(S, g, iDICE(k)) == face && (cnt += 1)
        end
        xs!(W, g, X_OPT + 148, Float32(cnt) / 5f0)
        xs!(W, g, X_OPT + 149, Float32(nd) / 5f0)
        xs!(W, g, X_OPT + 150, f2 != 0 ? 1f0 : 0f0)
    elseif A_CONFIRM <= a <= A_CONFIRM + 6
        xs!(W, g, X_OPT + 15, 1f0)
        xs!(W, g, X_OPT + 136, Float32(a - A_CONFIRM) / 7f0)
        xs!(W, g, X_OPT + 137, a == A_CONFIRM ? 1f0 : 0f0)
    elseif a == A_DECLINE
        xs!(W, g, X_OPT + 16, 1f0)
    else
        return false
    end
    return true
end

function fp_sub_context!(S, C, P, W, g, p, o, ph, wide)
    fp_context!(S, C, P, W, g, p, o, true)
    for i in 75:196
        cx!(W, g, i, 0f0)
    end
    1 <= ph <= 22 && cx!(W, g, 74 + ph, 1f0)
    c = pending_card(S, g, p, o)
    c != 0 && fp_card_option!(S, C, P, W, g, p, c, X_CTX + 96)
    wide && fp_board_traits!(S, P, W, g, p, FP_CTX2)
    return nothing
end

@inline fp_allphase(W) = woff(W, 5, O_NO) >= FP_OPT2_ALL

function fast_sub_action(S, C, P, W, g, m)
    ph = gi(S, g, F_PHASE)
    allp = fp_allphase(W)
    (!allp && (ph == PH_FOOD_SEL || ph == PH_SETUP)) && return tuned_action(S, C, P, g, m)
    p = acting_player(S, g); o = opp(p)
    fp_sub_context!(S, C, P, W, g, p, o, ph, woff(W, 5, O_N1) > FP_CTX2)
    gctx = fp_gctx(W, 5); gopt = fp_gopt(W, 5)
    if gctx || gopt
        fp_grp_prep!(S, C, P, W, g, p, o, gopt && fp_grp_needs_food(S, g, m))
        gctx && fp_grp_ctx!(S, C, P, W, W, g, p, o, FP_CTX2 + FP_BOARD, fp_steps(W, 5))
    end
    fp_prepare!(W, g, 5)
    best_a, best_s = 0, -Inf32
    for a in 1:NUM_ACTIONS
        lg(m, a) || continue
        if (!allp && A_FEEDER <= a <= A_FEEDER + 4) || !fp_option2!(S, C, P, W, g, p, o, a)
            xs!(W, g, X_SN, 0f0)
            return tuned_action(S, C, P, g, m)
        end
        gopt && fp_grp_opt2!(S, C, P, W, W, g, p, o, a)
        sc = fp_score(W, g, 5); record_score!(W, g, a, sc)
        sc > best_s && (best_s = sc; best_a = a)
    end
    best_a > 0 && return best_a
    xs!(W, g, X_SN, 0f0)
    return tuned_action(S, C, P, g, m)
end

const POL_TUNED = 1; const POL_FAST = 2
@inline function policy_action(S, C, P, W, g, m, kind)
    kind == POL_FAST && return fast_action(S, C, P, W, g, m)
    xs!(W, g, X_SN, 0f0)
    return tuned_action(S, C, P, g, m)
end

function pscores_string(W, g)
    n = Int(W.x[X_SN, g])
    return join([string(Int(W.x[X_SC + 2k - 1, g]), ":", @sprintf("%.6e", W.x[X_SC + 2k, g])) for k in 1:n], ';')
end
