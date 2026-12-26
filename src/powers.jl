const R_NOTPORTED = 0
const R_SUCCESS = 1
const R_FAIL = 2
const R_NOTTRIG = 3
const R_CHOICE = 4
const R_DELEGATE = 5

const T_INT = 0; const T_BOOL = 1; const T_NOTHING = 2; const T_FOOD = 3; const T_HAB = 4; const T_DIE = 5
const T_CARD = 6; const T_BONUS = 7
const T_LINT = 8; const T_LCARD = 9; const T_LBONUS = 10; const T_LFOOD = 11; const T_LDIE = 12
const T_DFOOD = 13
const T_STR = 14
const T_LBIRD = 15
const T_BIRD = 16

const CT_NONE = 0; const CT_HAND = 1; const CT_BOARD = 2; const CT_FOOD = 3; const CT_HAB = 4; const CT_NUMERIC = 5
const CT_TRAY = 6; const CT_BINARY = 7; const CT_OPP = 8; const CT_DIE = 9

const K_FOOD_RESET_N = 20
const K_FOOD_DIE_N = 40
const K_FOOD_FOOD_N = 60
const K_EGG_DISCARD_N = 80
const KB_SHARED = 100
const KB_BASE = 1000
const KB_EUR = 2000
const KB_OCE = 3000
const KB_ASIA = 4000
const KEYS_SHARED = ("card_to_tuck", "egg_bird", "egg_from_bird", "use_power", "activate_predator", "activate_coop",
    "cache_food", "feeder_die_die", "lay_egg", "other_bird_egg", "food_type", "die_select", "_roll_die_select",
    "end_turn_discard", "additional_bird_card", "additional_bird_habitat", "reset_feeder_reset", "reset_feeder_die",
    "reset_feeder_food", "copy_bird", "repeat_bird", "food_1", "food_2", "food_3", "food_4", "food_5", "food_6",
    "food_7", "food_8", "die_1", "_roll_die_1", "die_2", "_roll_die_2", "die_3", "_roll_die_3", "die_4", "_roll_die_4",
    "die_5", "_roll_die_5", "_egg_removed",
    "additional_bird_egg_0", "additional_bird_egg_1", "_eggs_paid", "_placed_bird", "_white_done",
    "_rodent_cards", "_replace_bird", "replace_bird",
    "draw_src_1", "draw_src_2", "draw_src_3", "draw_src_4", "draw_src_5", "draw_src_6", "draw_src_7", "draw_src_8",
    "draw_src_9", "draw_src_10",
    "may_reset_feeder", "rodent_card_1", "rodent_card_2", "rodent_card_3", "tray_pick",
    "_place_normal", "additional_bird_sideways",
    "use_reset_feeder",
    "pb_pay_food", "additional_bird_on_top", "additional_bird_on_top_bird", "use_gain", "reset_food", "end_turn_keep",
    "egg_bird_remove", "food_1_give", "food_2_give", "food_3_give", "food_4_give", "food_5_give", "food_6_give", "food_7_give",
    "food_8_give",
    "_fan_run_card", "_fan_n", "_fan_m", "_fan_step", "_fan_paid", "_fan_mask", "fan_own_or_other", "fan_pay_food",
    "fan_give_food", "fan_cache_own", "fan_cache_supply", "fan_gain_food", "fan_opp_gain_food", "fan_opp_give_food",
    "fan_cache_gained", "fan_cache_paid", "fan_jay_food", "fan_pair_food", "fan_cache_die_food", "fan_pair_die",
    "fan_cache_die", "fan_face_die", "fan_roll_1", "_fan_roll_1", "fan_roll_2", "_fan_roll_2", "fan_roll_3", "_fan_roll_3",
    "fan_g1_reset", "fan_g1_die", "fan_g1_food", "fan_g2_reset", "fan_g2_die", "fan_g2_food", "fan_g3_reset", "fan_g3_die",
    "fan_g3_food", "fan_tray_draw", "fan_tray_tuck", "fan_tray_discard", "fan_trade_tray", "fan_play_tray", "fan_tuck_1",
    "fan_tuck_2", "fan_tuck_3", "fan_tuck_4", "fan_tuck_5", "fan_opp_tuck", "fan_hand_discard", "fan_trade_hand",
    "fan_tuck_behind_1", "fan_tuck_behind_2", "fan_tuck_behind_3", "fan_opp_tuck_behind", "fan_egg_1", "fan_egg_2",
    "fan_egg_3", "fan_egg_4", "fan_egg_5", "fan_opp_egg_1", "fan_opp_egg_2", "fan_opp_egg_bird", "fan_pay_egg",
    "fan_opp_give_egg", "fan_move_from", "fan_move_to", "fan_opp_gain", "fan_opp_accept", "fan_second_round", "fan_draw_more",
    "fan_roll_more", "fan_redraw_card", "fan_redraw_bonus", "fan_copy_power", "fan_run_placed", "fan_refill_tray",
    "fan_may_reset", "fan_keep_or_tuck", "fan_discard_or_keep", "fan_keep_both", "fan_tuck_or_cache", "fan_egg_or_card",
    "fan_take_inv", "fan_take_fruit", "fan_cache_inv", "fan_cache_rodent", "fan_count", "fan_cost_kind", "fan_jay_kind",
    "fan_jay_card", "_fan_jay_cards", "fan_tuck_drawn", "fan_top_card", "fan_play_card", "fan_opp_keep_card",
    "fan_score_drawn", "fan_give_bonus", "fan_opp_give_bonus",
    "pay_source", "_pay_food", "_pay_src", "pay_source_food",
    "pink_order")
const K_CARD_TO_TUCK = KB_SHARED + 1; const K_EGG_BIRD = KB_SHARED + 2; const K_EGG_FROM_BIRD = KB_SHARED + 3
const K_USE_POWER = KB_SHARED + 4; const K_ACTIVATE_PREDATOR = KB_SHARED + 5; const K_ACTIVATE_COOP = KB_SHARED + 6
const K_CACHE_FOOD = KB_SHARED + 7; const K_FEEDER_DIE_DIE = KB_SHARED + 8; const K_LAY_EGG = KB_SHARED + 9
const K_OTHER_BIRD_EGG = KB_SHARED + 10; const K_FOOD_TYPE = KB_SHARED + 11
const K_END_TURN_DISCARD = KB_SHARED + 14
const K_COPY_BIRD = KB_SHARED + 20; const K_REPEAT_BIRD = KB_SHARED + 21
const K_EGG_REMOVED = KB_SHARED + 40
const K_ADD_BIRD_CARD = KB_SHARED + 15; const K_ADD_BIRD_HAB = KB_SHARED + 16
const K_ADD_BIRD_EGG0 = KB_SHARED + 41
const K_EGGS_PAID = KB_SHARED + 43; const K_PLACED_BIRD = KB_SHARED + 44; const K_WHITE_DONE = KB_SHARED + 45
const K_RODENT_CARDS = KB_SHARED + 46
const K_REPLACE_BIRD = KB_SHARED + 47
const K_REPLACE_Q = KB_SHARED + 48
const K_DRAW_SRC_1 = KB_SHARED + 49
const DRAW_SRC_N = 10
const K_MAY_RESET = KB_SHARED + 59
const K_RODENT_CARD_1 = KB_SHARED + 60
const K_TRAY_PICK = KB_SHARED + 63
const K_PLACE_NORMAL = KB_SHARED + 64
KEYS_SHARED[K_PLACE_NORMAL - KB_SHARED] == "_place_normal" || error("powers.jl: K_PLACE_NORMAL")
const K_ADD_BIRD_SIDE = KB_SHARED + 65
KEYS_SHARED[K_ADD_BIRD_SIDE - KB_SHARED] == "additional_bird_sideways" || error("powers.jl: K_ADD_BIRD_SIDE")
const K_USE_RESET = KB_SHARED + 66
KEYS_SHARED[K_USE_RESET - KB_SHARED] == "use_reset_feeder" || error("powers.jl: K_USE_RESET")
const K_PB_PAY = KB_SHARED + 67
const K_PB_TOP = KB_SHARED + 68
const K_PB_TOP_BIRD = KB_SHARED + 69
const K_USE_GAIN = KB_SHARED + 70
const K_RESET_FOOD = KB_SHARED + 71
const K_TEMP_KEEP = KB_SHARED + 72
KEYS_SHARED[K_PB_PAY - KB_SHARED:K_TEMP_KEEP - KB_SHARED] == ("pb_pay_food", "additional_bird_on_top", "additional_bird_on_top_bird",
    "use_gain", "reset_food", "end_turn_keep") || error("powers.jl: the keys of fixes 25 to 30")
@inline is_pb_play_key(k) = k == K_PB_PAY || k == K_PB_TOP || k == K_PB_TOP_BIRD
const FOODS_ALL6 = 0b111111
const FOODS_NO_NECTAR = 0b11111
const DRAW_POWER_REFILL = false
const K_DONE_PFX = 10000; const K_DONE_SFX = 20000
@inline k_food_i(i) = KB_SHARED + 21 + i
@inline k_die_i(i) = KB_SHARED + 28 + 2i
const SPLIT_KEYS = get(ENV, "WZ_SPLIT_KEYS", "0") == "1"
const K_EGG_BIRD_RM = SPLIT_KEYS ? KB_SHARED + 73 : K_EGG_BIRD
@inline k_food_give_i(i) = SPLIT_KEYS ? KB_SHARED + 73 + i : k_food_i(i)
KEYS_SHARED[73:81] == ("egg_bird_remove", ntuple(i -> "food_$(i)_give", 8)...) || error("powers.jl: the keys of fix 43")
fan_key(s) = KB_SHARED + findfirst(==(s), KEYS_SHARED)
const KF_I_RUN_CARD = fan_key("_fan_run_card"); const KF_I_N = fan_key("_fan_n"); const KF_I_M = fan_key("_fan_m")
const KF_I_STEP = fan_key("_fan_step"); const KF_I_PAID = fan_key("_fan_paid"); const KF_I_MASK = fan_key("_fan_mask")
const KF_OWN_OR_OTHER = fan_key("fan_own_or_other"); const KF_PAY_FOOD = fan_key("fan_pay_food")
const KF_GIVE_FOOD = fan_key("fan_give_food"); const KF_CACHE_OWN = fan_key("fan_cache_own")
const KF_CACHE_SUPPLY = fan_key("fan_cache_supply"); const KF_GAIN_FOOD = fan_key("fan_gain_food")
const KF_OPP_GAIN_FOOD = fan_key("fan_opp_gain_food"); const KF_OPP_GIVE_FOOD = fan_key("fan_opp_give_food")
const KF_CACHE_GAINED = fan_key("fan_cache_gained"); const KF_CACHE_PAID = fan_key("fan_cache_paid")
const KF_JAY_FOOD = fan_key("fan_jay_food"); const KF_PAIR_FOOD = fan_key("fan_pair_food")
const KF_CACHE_DIE_FOOD = fan_key("fan_cache_die_food"); const KF_PAIR_DIE = fan_key("fan_pair_die")
const KF_CACHE_DIE = fan_key("fan_cache_die"); const KF_FACE_DIE = fan_key("fan_face_die"); const KF_ROLL_1 = fan_key("fan_roll_1")
const KF_I_ROLL_1 = fan_key("_fan_roll_1"); const KF_ROLL_2 = fan_key("fan_roll_2"); const KF_I_ROLL_2 = fan_key("_fan_roll_2")
const KF_ROLL_3 = fan_key("fan_roll_3"); const KF_I_ROLL_3 = fan_key("_fan_roll_3"); const KF_G1_RESET = fan_key("fan_g1_reset")
const KF_G1_DIE = fan_key("fan_g1_die"); const KF_G1_FOOD = fan_key("fan_g1_food"); const KF_G2_RESET = fan_key("fan_g2_reset")
const KF_G2_DIE = fan_key("fan_g2_die"); const KF_G2_FOOD = fan_key("fan_g2_food"); const KF_G3_RESET = fan_key("fan_g3_reset")
const KF_G3_DIE = fan_key("fan_g3_die"); const KF_G3_FOOD = fan_key("fan_g3_food"); const KF_TRAY_DRAW = fan_key("fan_tray_draw")
const KF_TRAY_TUCK = fan_key("fan_tray_tuck"); const KF_TRAY_DISCARD = fan_key("fan_tray_discard")
const KF_TRADE_TRAY = fan_key("fan_trade_tray"); const KF_PLAY_TRAY = fan_key("fan_play_tray"); const KF_TUCK_1 = fan_key("fan_tuck_1")
const KF_TUCK_2 = fan_key("fan_tuck_2"); const KF_TUCK_3 = fan_key("fan_tuck_3"); const KF_TUCK_4 = fan_key("fan_tuck_4")
const KF_TUCK_5 = fan_key("fan_tuck_5"); const KF_OPP_TUCK = fan_key("fan_opp_tuck"); const KF_HAND_DISCARD = fan_key("fan_hand_discard")
const KF_TRADE_HAND = fan_key("fan_trade_hand"); const KF_TUCK_BEHIND_1 = fan_key("fan_tuck_behind_1")
const KF_TUCK_BEHIND_2 = fan_key("fan_tuck_behind_2"); const KF_TUCK_BEHIND_3 = fan_key("fan_tuck_behind_3")
const KF_OPP_TUCK_BEHIND = fan_key("fan_opp_tuck_behind"); const KF_EGG_1 = fan_key("fan_egg_1"); const KF_EGG_2 = fan_key("fan_egg_2")
const KF_EGG_3 = fan_key("fan_egg_3"); const KF_EGG_4 = fan_key("fan_egg_4"); const KF_EGG_5 = fan_key("fan_egg_5")
const KF_OPP_EGG_1 = fan_key("fan_opp_egg_1"); const KF_OPP_EGG_2 = fan_key("fan_opp_egg_2")
const KF_OPP_EGG_BIRD = fan_key("fan_opp_egg_bird"); const KF_PAY_EGG = fan_key("fan_pay_egg")
const KF_OPP_GIVE_EGG = fan_key("fan_opp_give_egg"); const KF_MOVE_FROM = fan_key("fan_move_from")
const KF_MOVE_TO = fan_key("fan_move_to"); const KF_OPP_GAIN = fan_key("fan_opp_gain"); const KF_OPP_ACCEPT = fan_key("fan_opp_accept")
const KF_SECOND_ROUND = fan_key("fan_second_round"); const KF_DRAW_MORE = fan_key("fan_draw_more")
const KF_ROLL_MORE = fan_key("fan_roll_more"); const KF_REDRAW_CARD = fan_key("fan_redraw_card")
const KF_REDRAW_BONUS = fan_key("fan_redraw_bonus"); const KF_COPY_POWER = fan_key("fan_copy_power")
const KF_RUN_PLACED = fan_key("fan_run_placed"); const KF_REFILL_TRAY = fan_key("fan_refill_tray")
const KF_MAY_RESET = fan_key("fan_may_reset"); const KF_KEEP_OR_TUCK = fan_key("fan_keep_or_tuck")
const KF_DISCARD_OR_KEEP = fan_key("fan_discard_or_keep"); const KF_KEEP_BOTH = fan_key("fan_keep_both")
const KF_TUCK_OR_CACHE = fan_key("fan_tuck_or_cache"); const KF_EGG_OR_CARD = fan_key("fan_egg_or_card")
const KF_TAKE_INV = fan_key("fan_take_inv"); const KF_TAKE_FRUIT = fan_key("fan_take_fruit"); const KF_CACHE_INV = fan_key("fan_cache_inv")
const KF_CACHE_RODENT = fan_key("fan_cache_rodent"); const KF_COUNT = fan_key("fan_count"); const KF_COST_KIND = fan_key("fan_cost_kind")
const KF_JAY_KIND = fan_key("fan_jay_kind"); const KF_JAY_CARD = fan_key("fan_jay_card"); const KF_I_JAY_CARDS = fan_key("_fan_jay_cards")
const KF_TUCK_DRAWN = fan_key("fan_tuck_drawn"); const KF_TOP_CARD = fan_key("fan_top_card"); const KF_PLAY_CARD = fan_key("fan_play_card")
const KF_OPP_KEEP_CARD = fan_key("fan_opp_keep_card"); const KF_SCORE_DRAWN = fan_key("fan_score_drawn")
const KF_GIVE_BONUS = fan_key("fan_give_bonus"); const KF_OPP_GIVE_BONUS = fan_key("fan_opp_give_bonus")
(KF_I_RUN_CARD, KF_OPP_GIVE_BONUS) == (KB_SHARED + 82, KB_SHARED + 179) || error("powers.jl: the keys of the fan packs")
const K_PAY_SRC = KB_SHARED + 180
const K_I_PAY_FOOD = KB_SHARED + 181
const K_I_PAY_SRC = KB_SHARED + 182
const K_PAY_KIND = KB_SHARED + 183
KEYS_SHARED[180:183] == ("pay_source", "_pay_food", "_pay_src", "pay_source_food") || error("powers.jl: the keys of foundation 2")
const K_PINK_ORDER = KB_SHARED + 184
KEYS_SHARED[K_PINK_ORDER - KB_SHARED] == "pink_order" || error("powers.jl: K_PINK_ORDER")
const PFX_PRED = 2048; const PFX_COPY = 1; const PFX_REPEAT = 2; const PFX_WHITE = 3

@inline ctx_player(S, g) = gi(S, g, F_PCALL_P)
@inline ctx_bird(S, g) = gi(S, g, F_PCALL_K)
@inline ctx_card(S, g) = gi(S, g, iBCARD(ctx_player(S, g), ctx_bird(S, g)))
@inline ctx_trigger(S, g) = gi(S, g, F_TRIG)
@inline trig_match(S, g, t) = (FANPACKS && t > 15) ? (gi(S, g, F_FAN_TRIG2) >> (t - 16)) & 1 == 1 :
    (gi(S, g, F_TRIG) >> (t - 1)) & 1 == 1
@inline ctx_pfx(S, g) = gi(S, g, F_PCALL_PFX)

@inline function pc_vis(S, g, i, key, pfx, vol)
    gi(S, g, iPCK(i)) == key && gi(S, g, iPCP(i)) == pfx && gi(S, g, iPCVOL(i)) == vol
end
function pc_find_exact(S, g, key, pfx, vol)
    for i in 1:gi(S, g, F_PC_N)
        pc_vis(S, g, i, key, pfx, vol) && return i
    end
    return 0
end
function pc_find(S, g, key)
    pfx = gi(S, g, F_PCALL_PFX); wv = gi(S, g, F_PCALL_WV); rb = gi(S, g, F_PCALL_RB)
    i = pc_find_exact(S, g, key, pfx, wv)
    (i == 0 && rb != wv) && (i = pc_find_exact(S, g, key, pfx, rb))
    i == 0 && key == KO_BIRD && (i = pc_find_alias(S, g, pfx, wv, rb))
    return i
end
function pc_find_alias(S, g, pfx, wv, rb)
    r = pfx % PFX_PRED; d = r % 4
    (d == PFX_COPY || d == PFX_REPEAT) || return 0
    k = d == PFX_COPY ? K_COPY_BIRD : K_REPEAT_BIRD
    po = pfx - r + r ÷ 4
    i = pc_find_exact(S, g, k, po, wv)
    (i == 0 && rb != wv) && (i = pc_find_exact(S, g, k, po, rb))
    return i
end
function offered_card(S, g)
    w = gi(S, g, F_PPB_P)
    (gi(S, g, F_PCK) == K_USE_GAIN && (w == 1 || w == 2) && gi(S, g, F_PCP) == opp(w)) || return 0
    x = gi(S, g, F_PCKP)
    i = pc_find_exact(S, g, KO_TWO_CARDS, x, 0); j = pc_find_exact(S, g, KO_KEEP_CARD, x, 0)
    (i > 0 && j > 0 && pc_tag(S, g, i) == T_LCARD && gi(S, g, iPCLEN(i)) == 2) && return gi(S, g, iPCL(pc_val(S, g, i) + (oc_eq1(S, g, j) ? 2 : 1)))
    i = pc_find_exact(S, g, KA_DRAWN_CARDS, x, 0); j = pc_find_exact(S, g, KA_GIVE_CARD, x, 0)
    if i > 0 && j > 0 && pc_tag(S, g, i) == T_LCARD && pc_tag(S, g, j) == T_INT
        v = pc_val(S, g, j)
        return 0 <= v < gi(S, g, iPCLEN(i)) ? gi(S, g, iPCL(pc_val(S, g, i) + v + 1)) : 0
    end
    j = pc_find_exact(S, g, KA_CARD_TO_GIVE, x, 0)
    (j > 0 && pc_tag(S, g, j) == T_INT && 0 <= pc_val(S, g, j) < gi(S, g, iHLEN(w))) && return gi(S, g, iHAND(w, pc_val(S, g, j) + 1))
    return 0
end
@inline function fan_list_shown(S, g, k, w)
    gi(S, g, F_PCP) == opp(w) || return false
    a = gi(S, g, F_PCK)
    return k == KA_DRAWN_BONUS ? (a == KF_OPP_ACCEPT || a == KA_KEEP_BONUS) : (k == KA_DRAWN_CARDS && a == KF_OPP_KEEP_CARD)
end
@inline function hidden_list(S, g, i, o, tag)
    (gi(S, g, iPCT(i)) == tag && gi(S, g, iPCVOL(i)) == 0 && gi(S, g, iPCP(i)) == gi(S, g, F_PCKP)) || return false
    k = gi(S, g, iPCK(i)); w = gi(S, g, F_PPB_P)
    (w != 0 && (k == KA_OPP_BONUS ? opp(w) : w) == o) || return false
    (FANPACKS && fan_list_shown(S, g, k, w)) && return false
    return !(k == K_POOL && pc_find_exact(S, g, K_P1_APPLIED, gi(S, g, iPCP(i)), 0) > 0)
end
function list_card_placed(S, g, c, tag, m)
    b = tag == T_LBONUS
    for q in 1:2, k in 1:gi(S, g, b ? iBONLEN(q) : iHLEN(q))
        gi(S, g, b ? iBON(q, k) : iHAND(q, k)) == c && return true
    end
    for k in 1:gi(S, g, b ? F_BDISC_N : F_DISC_N)
        gi(S, g, b ? iBDISC(k) : iDISC(k)) == c && return true
    end
    for k in 1:m
        gi(S, g, b ? iBDECKA(k) : iDECK(k)) == c && return true
    end
    return false
end
function lists_to_pool!(S, g, o, tag, m)
    n = 0
    for i in 1:gi(S, g, F_PC_N)
        hidden_list(S, g, i, o, tag) || continue
        for e in 1:gi(S, g, iPCLEN(i))
            x = iPCL(gi(S, g, iPCV(i)) + e); c = gi(S, g, x)
            (c <= 0 || list_card_placed(S, g, c, tag, m + n)) && continue
            (tag == T_LCARD && hk_known(S, g, c)) && continue
            n += 1; si!(S, g, x, -1)
            if tag == T_LBONUS
                si!(S, g, iBDECKA(m + n), c)
            else
                si!(S, g, iDECK(m + n), c)
            end
        end
    end
    return n
end
function lists_from_pool!(S, g, o, tag, m)
    n = 0
    for i in 1:gi(S, g, F_PC_N)
        hidden_list(S, g, i, o, tag) || continue
        for e in 1:gi(S, g, iPCLEN(i))
            x = iPCL(gi(S, g, iPCV(i)) + e)
            gi(S, g, x) == -1 || continue
            n += 1; f = tag == T_LBONUS ? iBDECKA(m + n) : iDECK(m + n)
            si!(S, g, x, gi(S, g, f)); si!(S, g, f, 0)
        end
    end
    return nothing
end
@inline pc_tag(S, g, i) = gi(S, g, iPCT(i))
@inline pc_val(S, g, i) = gi(S, g, iPCV(i))
@inline pc_isnothing(S, g, i) = gi(S, g, iPCT(i)) == T_NOTHING
@inline pc_istrue(S, g, i) = gi(S, g, iPCT(i)) == T_BOOL && gi(S, g, iPCV(i)) == 1

function pc_put!(S, g, key, pfx, vol, tag, val, len = 0)
    i = pc_find_exact(S, g, key, pfx, vol)
    if i == 0
        n = gi(S, g, F_PC_N)
        if n >= PC_CAP
            si!(S, g, F_ERR, 8); return 0
        end
        i = n + 1
        si!(S, g, F_PC_N, i)
        si!(S, g, iPCK(i), key); si!(S, g, iPCP(i), pfx); si!(S, g, iPCVOL(i), vol)
    end
    si!(S, g, iPCT(i), tag); si!(S, g, iPCV(i), val); si!(S, g, iPCLEN(i), len)
    return i
end
pc_set!(S, g, key, tag, val) = pc_put!(S, g, key, gi(S, g, F_PCALL_PFX), gi(S, g, F_PCALL_RB), tag, val)
@inline function pc_ilevel(S, g)
    pfx_fix6(gi(S, g, F_PCALL_PFX)) && si!(S, g, F_MARK, gi(S, g, F_MARK) | 2)
    return gi(S, g, F_PCALL_RB)
end
function pfx_fix6(x)
    x >= PFX_PRED && return false
    r = x; n = 0; w = false
    for _ in 1:8
        r == 0 && break
        d = r % 4
        (d == PFX_COPY || d == PFX_WHITE) || return false
        w |= d == PFX_WHITE; n += 1; r ÷= 4
    end
    return n >= 2 && w
end
pc_set_internal!(S, g, key, tag, val) = pc_put!(S, g, key, gi(S, g, F_PCALL_PFX), pc_ilevel(S, g), tag, val)
function pc_set_list!(S, g, key, tag, n; internal = false)
    j = gi(S, g, F_PCL_N); w = tag == T_DFOOD ? 2n : n
    if j + w > PCL_CAP
        si!(S, g, F_ERR, 9); return 0
    end
    si!(S, g, F_PCL_N, j + w)
    vol = internal ? pc_ilevel(S, g) : gi(S, g, F_PCALL_WV)
    pc_put!(S, g, key, gi(S, g, F_PCALL_PFX), vol, tag, j, n)
    return j
end
@inline function pc_clear!(S, g)
    si!(S, g, F_PC_N, 0); si!(S, g, F_PCL_N, 0)
    si!(S, g, F_SETUP_KC, 0); si!(S, g, F_SETUP_KF, 0)
end
function pc_delete!(S, g, i)
    n = gi(S, g, F_PC_N)
    (1 <= i <= n) || return
    if i != n
        si!(S, g, iPCK(i), gi(S, g, iPCK(n))); si!(S, g, iPCP(i), gi(S, g, iPCP(n)))
        si!(S, g, iPCT(i), gi(S, g, iPCT(n))); si!(S, g, iPCV(i), gi(S, g, iPCV(n)))
        si!(S, g, iPCLEN(i), gi(S, g, iPCLEN(n))); si!(S, g, iPCVOL(i), gi(S, g, iPCVOL(n)))
    end
    si!(S, g, F_PC_N, n - 1)
end
function pc_drop_volatile!(S, g, lv)
    n = gi(S, g, F_PC_N); m = 0
    for i in 1:n
        gi(S, g, iPCVOL(i)) >= lv && continue
        m += 1
        if m != i
            si!(S, g, iPCK(m), gi(S, g, iPCK(i))); si!(S, g, iPCP(m), gi(S, g, iPCP(i)))
            si!(S, g, iPCT(m), gi(S, g, iPCT(i))); si!(S, g, iPCV(m), gi(S, g, iPCV(i)))
            si!(S, g, iPCLEN(m), gi(S, g, iPCLEN(i))); si!(S, g, iPCVOL(m), gi(S, g, iPCVOL(i)))
        end
    end
    si!(S, g, F_PC_N, m)
end

function decode_choice(a)
    a == A_DECLINE && return (T_NOTHING, 0)
    53 <= a <= 92 && return (T_INT, a - 53)
    93 <= a <= 107 && return (T_INT, a - 93)
    108 <= a <= 113 && return (T_FOOD, a - 107)
    114 <= a <= 116 && return (T_HAB, a - 113)
    a == 117 && return (T_NOTHING, 0)
    118 <= a <= 127 && return (T_INT, a - 118)
    128 <= a <= 131 && return (T_INT, a - 128)
    a == 132 && return (T_BOOL, 1)
    a == 133 && return (T_BOOL, 0)
    134 <= a <= 148 && return (T_INT, a - 134)
    149 <= a <= 153 && return (T_INT, a - 149)
    154 <= a <= 160 && return (T_INT, a - 154)
    return (T_INT, a)
end

function pc_record!(S, g, a)
    key = gi(S, g, F_PCK)
    key == K_NONE && return
    pfx = 0
    if key == K_FOOD_RESET
        key = K_FOOD_RESET_N + gi(S, g, F_FS_REM)
    elseif key == K_FOOD_DIE
        key = K_FOOD_DIE_N + gi(S, g, F_FS_REM)
    elseif key == K_FOOD_FOOD
        key = K_FOOD_FOOD_N + gi(S, g, F_FS_REM)
    elseif key == K_EGG_DISCARD
        key = K_EGG_DISCARD_N + gi(S, g, F_ED_REM)
    elseif key >= KB_SHARED
        pfx = gi(S, g, F_PCKP)
    end
    t, v = decode_choice(a)
    pc_put!(S, g, key, pfx, 0, t, v)
end

@inline function rqv_clear!(S, g)
    @inbounds S.U[g, U_RQV] = 0; @inbounds S.U[g, U_RQV + 1] = 0; @inbounds S.U[g, U_RQV + 2] = 0
    nothing
end
@inline function rqv_add!(S, g, a)
    b = a == 0 ? 191 : a - 1
    @inbounds S.U[g, U_RQV + (b >> 6)] |= UInt64(1) << (b & 63)
    nothing
end
@inline function ct_range(ct)
    ct == CT_HAND && return (53, 92)
    ct == CT_BOARD && return (93, 107)
    ct == CT_FOOD && return (108, 113)
    ct == CT_HAB && return (114, 117)
    ct == CT_NUMERIC && return (118, 127)
    ct == CT_TRAY && return (128, 131)
    ct == CT_BINARY && return (132, 133)
    ct == CT_OPP && return (134, 148)
    return (0, -1)
end
function request_custom!(S, g, key, ct, player = 0)
    si!(S, g, F_RQ_KEY, key); si!(S, g, F_RQ_PFX, gi(S, g, F_PCALL_PFX))
    si!(S, g, F_RQ_TYPE, ct); si!(S, g, F_RQ_PLAYER, player)
    return R_CHOICE
end
function request_choice!(S, g, key, ct, count, can_decline, player = 0)
    rqv_clear!(S, g)
    lo, hi = ct_range(ct)
    for i in 0:count-1
        (lo > 0 && lo + i <= hi) && rqv_add!(S, g, lo + i)
    end
    can_decline && rqv_add!(S, g, A_DECLINE)
    return request_custom!(S, g, key, ct, player)
end
function request_positions!(S, g, key, ct, posmask::Integer, can_decline, player = 0)
    rqv_clear!(S, g)
    lo, hi = ct_range(ct)
    for i in 0:min(hi - lo, 62)
        ((posmask >> i) & 1 == 1 && lo > 0) && rqv_add!(S, g, lo + i)
    end
    can_decline && rqv_add!(S, g, A_DECLINE)
    return request_custom!(S, g, key, ct, player)
end
function binary_answer(S, g, key)
    i = pc_find(S, g, key)
    return i > 0, i > 0 && pc_istrue(S, g, i)
end
request_binary!(S, g, key, player = 0) = request_choice!(S, g, key, CT_BINARY, 2, false, player)

function route_choice_player(S, g, idx)
    if idx == 0 && gi(S, g, F_PHASE) == PH_PINK
        o = gi(S, g, F_PPB_P)
        return o > 0 ? o : 3 - gi(S, g, F_CUR)
    end
    return idx
end
function set_pending_request!(S, g)
    si!(S, g, F_PCK, gi(S, g, F_RQ_KEY)); si!(S, g, F_PCKP, gi(S, g, F_RQ_PFX))
    si!(S, g, F_PCP, route_choice_player(S, g, gi(S, g, F_RQ_PLAYER))); si!(S, g, F_PCT, gi(S, g, F_RQ_TYPE))
    @inbounds for w in 0:2
        S.U[g, U_VCA + w] = S.U[g, U_RQV + w]
    end
end

@inline function res_clear!(S, g)
    si!(S, g, F_RES_FOOD, 0); si!(S, g, F_RES_EGG, 0); si!(S, g, F_RES_CARD, 0); si!(S, g, F_RES_TUCK, 0)
end
function gain_food_from_supply!(S, g, p, f, n)
    ai!(S, g, iFOOD(p, f), n); ai!(S, g, iFGT(f), n)
    (FANPACKS && n > 0) && fan_gain!(S, g, p, f)
    return n
end
function cache_food_on_bird!(S, g, p, k, f, n, from_supply = true)
    ai!(S, g, iBCF(p, k, f), n)
    from_supply && ai!(S, g, iFGT(f), n)
    (FANPACKS && n > 0) && (fan_event!(S, g, p, PT_CACHE); from_supply && fan_gain!(S, g, p, f))
    return n
end
function remove_food!(S, g, p, f, n)
    cur = gi(S, g, iFOOD(p, f)); r = min(cur, n)
    si!(S, g, iFOOD(p, f), cur - r)
    return r
end
const PAY_SRC_N = 9
function pay_plan!(S, g, f, n)
    j = pc_set_list!(S, g, K_I_PAY_SRC, T_LINT, n; internal = true)
    for x in 1:n
        si!(S, g, iPCL(j + x), 0)
    end
    pc_set_internal!(S, g, K_I_PAY_FOOD, T_FOOD, f)
    return j
end
function pay_src_k!(S, C, g, p, f, n, xk = 0, md = MD_POWER, lm = -1)
    (CACHE_PAY_CHOICE || lm != -1) || return 0
    n = min(n, PAY_SRC_N); j = 0; u = 0
    i = pc_find(S, g, K_I_PAY_SRC); listed = i > 0
    if listed
        j = pc_val(S, g, i)
        for x in 1:gi(S, g, iPCLEN(i))
            gi(S, g, iPCL(j + x)) > 0 && (u += 1)
        end
    end
    a = pc_find(S, g, K_PAY_SRC)
    if a > 0
        s = pc_isnothing(S, g, a) ? 0 : pc_val(S, g, a) + 1
        pc_delete!(S, g, a)
        listed || (j = pay_plan!(S, g, f, n); listed = true)
        u += 1; si!(S, g, iPCL(j + u), s + 1)
    end
    u < n || return 0
    m = pay_sources(S, C, g, p, f, xk, md, md == MD_PLAY ? max(n - u, gi(S, g, iPFS(f))) : n - u, j, u) & lm
    if count_ones(m) < 2 || !CACHE_PAY_CHOICE
        (lm == -1 || m == 0) && return 0
        listed || (j = pay_plan!(S, g, f, n))
        si!(S, g, iPCL(j + u + 1), trailing_zeros(m) + 1)
        return 0
    end
    listed || pay_plan!(S, g, f, n)
    return request_positions!(S, g, K_PAY_SRC, CT_BOARD, m >> 1, m & 1 == 1, p == ctx_player(S, g) ? 0 : p)
end
function pay_planned!(S, g, p, f, h, n, spend)
    i = pc_find(S, g, K_I_PAY_SRC)
    i == 0 && return 0
    j = pc_val(S, g, i); l = gi(S, g, iPCLEN(i)); r = 0
    for x in 1:l
        s = gi(S, g, iPCL(j + x))
        (s > 0 && r < n) || break
        pay_unit!(S, g, p, f, h, s - 1, spend); r += 1
    end
    gi(S, g, F_PCL_N) == j + l && si!(S, g, F_PCL_N, j)
    pc_delete!(S, g, i); pc_delete!(S, g, pc_find(S, g, K_I_PAY_FOOD))
    return r
end
function pay_kind_k!(S, C, g, p, f)
    (FANPACKS && CACHE_PAY_CHOICE) || return (0, 0)
    a = pc_find(S, g, K_PAY_KIND)
    if a > 0
        y = pc_val(S, g, a); pc_delete!(S, g, a)
        return (0, y)
    end
    i = pc_find(S, g, K_I_PAY_SRC)
    k = joker_asked(S, C, g, p, f, i == 0 ? -1 : gi(S, g, iPCL(pc_val(S, g, i) + 1)) - 1)
    k == 0 && return (0, 0)
    i == 0 && si!(S, g, iPCL(pay_plan!(S, g, f, 1) + 1), k + 1)
    return (request_positions!(S, g, K_PAY_KIND, CT_FOOD, cached_kinds(S, g, p, k), false, p == ctx_player(S, g) ? 0 : p), 0)
end
function cache_targets(S, C, g, q, f, h, md)
    m = 0
    for j in 1:n_birds(S, g, q)
        (gi(S, g, iBHAB(q, j)) == h && food_avail(S, C, g, q, f, j, md) > 0) && (m |= 1 << (j - 1))
    end
    return m
end
@inline pay_md(S, g, q) = q == ctx_player(S, g) ? MD_POWER : MD_ANY
spend_food_for_power!(S, g, p, k, f, n) = spend_food!(S, g, p, f, gi(S, g, iBHAB(p, k)), n)
function draw_cards_from_deck!(S, g, p, n)
    d = 0
    for _ in 1:n
        c = draw_from_deck!(S, g)
        c == 0 && break
        hand_push!(S, g, p, c); d += 1
    end
    return d
end
@inline can_draw(S, g) = gi(S, g, F_DECK_N) > 0
@inline cards_available(S, g) = gi(S, g, F_DECK_N)
function draw_bonus_card!(S, g)
    if gi(S, g, F_BDECK_N) == 0
        m = gi(S, g, F_BDISC_N)
        m == 0 && return 0
        for k in 1:m
            si!(S, g, iBDECKA(k), gi(S, g, iBDISC(k))); si!(S, g, iBDISC(k), 0)
        end
        si!(S, g, F_BDISC_N, 0); si!(S, g, F_BDECK_N, m)
        for i in m:-1:2
            j = rng_range!(S, g, U_RNG, 1, i)
            a = gi(S, g, iBDECKA(i)); si!(S, g, iBDECKA(i), gi(S, g, iBDECKA(j))); si!(S, g, iBDECKA(j), a)
        end
    end
    return bonus_popfirst!(S, g)
end
function lay_egg_with_choice_k!(S, C, g, key, n = 1)
    p = ctx_player(S, g)
    di = pc_find(S, g, K_DONE_PFX + key)
    di > 0 && return (0, pc_val(S, g, di))
    cap = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBEGG(p, j)) < cv(C, bird_card(S, g, p, j), C_EGGLIM) && (cap |= 1 << (j - 1))
    end
    cap == 0 && return (0, 0)
    i = pc_find(S, g, key)
    i == 0 && return (request_positions!(S, g, key, CT_BOARD, cap, true), 0)
    pc_isnothing(S, g, i) && return (0, 0)
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p)
        l = lay_egg_on_bird!(S, C, g, p, j, n)
        pc_set_internal!(S, g, K_DONE_PFX + key, T_INT, l)
        return (0, l)
    end
    return (0, 0)
end
function remove_egg_with_choice_k!(S, C, g, key)
    p = ctx_player(S, g)
    pc_find(S, g, K_DONE_PFX + key) > 0 && return (0, true)
    m = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBEGG(p, j)) > 0 && (m |= 1 << (j - 1))
    end
    m == 0 && return (0, false)
    i = pc_find(S, g, key)
    i == 0 && return (request_positions!(S, g, key, CT_BOARD, m, true), false)
    pc_isnothing(S, g, i) && return (0, false)
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p) && gi(S, g, iBEGG(p, j)) > 0
        ai!(S, g, iBEGG(p, j), -1)
        pc_set_internal!(S, g, K_DONE_PFX + key, T_BOOL, 1)
        return (0, true)
    end
    return (0, false)
end
function tuck_card_from_deck!(S, g, p, k, n)
    t = 0
    for _ in 1:n
        draw_from_deck!(S, g) == 0 && break
        ai!(S, g, iBTUCK(p, k), 1); t += 1
    end
    return t
end
function tuck_from_hand!(S, g, p, k, h)
    hand_remove!(S, g, p, h)
    ai!(S, g, iBTUCK(p, k), 1)
end
function lay_egg_on_bird!(S, C, g, p, k, n)
    cap = cv(C, gi(S, g, iBCARD(p, k)), C_EGGLIM) - gi(S, g, iBEGG(p, k))
    l = min(max(cap, 0), n)
    ai!(S, g, iBEGG(p, k), l)
    return l
end
@inline bird_card(S, g, p, k) = gi(S, g, iBCARD(p, k))
@inline n_birds(S, g, p) = gi(S, g, iNB(p))
@inline hand_len(S, g, p) = gi(S, g, iHLEN(p))
@inline face_has_food(face, f) = face_food1(face) == f || face_food2(face) == f
function dice_with_food(S, g, f)
    m = 0
    for i in 1:gi(S, g, F_DICE_N)
        face_has_food(gi(S, g, iDICE(i)), f) && (m |= 1 << (i - 1))
    end
    return m
end
@inline roll_die!(S, g) = rng_range!(S, g, U_RNG, 1, 6)
function nth_bit(m, n)
    c = 0
    for j in 1:BOARD_CAP
        if (m >> (j - 1)) & 1 == 1
            c += 1
            c == n && return j
        end
    end
    return 0
end

function draw_tray_or_deck_k!(S, C, g, n, p = ctx_player(S, g), rp = 0, kb = K_DRAW_SRC_1, dec = false)
    d = 0
    for i in 1:min(n, DRAW_SRC_N)
        key = kb + i - 1
        di = pc_find(S, g, K_DONE_PFX + key)
        if di > 0
            d += pc_val(S, g, di); continue
        end
        m = 0
        for t in 1:3
            gi(S, g, iTRAY(t)) != 0 && (m |= 1 << (t - 1))
        end
        can_draw(S, g) && (m |= 1 << 3)
        m == 0 && break
        src = trailing_zeros(m)
        if count_ones(m) > 1 || dec
            ai = pc_find(S, g, key)
            ai == 0 && return (request_positions!(S, g, key, CT_TRAY, m, dec, rp), d)
            if dec && pc_isnothing(S, g, ai)
                pc_set_internal!(S, g, K_DONE_PFX + key, T_INT, 0); continue
            end
            v = pc_val(S, g, ai)
            (0 <= v <= 3 && (m >> v) & 1 == 1) && (src = v)
        end
        got = 0
        if src < 3
            hk_set!(S, g, gi(S, g, iTRAY(src + 1)))
            hand_push!(S, g, p, gi(S, g, iTRAY(src + 1))); si!(S, g, iTRAY(src + 1), 0); got = 1
            DRAW_POWER_REFILL && refill_tray!(S, g)
        else
            c = draw_from_deck!(S, g)
            if c != 0
                hand_push!(S, g, p, c); got = 1
            end
        end
        pc_set_internal!(S, g, K_DONE_PFX + key, T_INT, got)
        d += got
    end
    return (0, d)
end

function feeder_reset_step_k!(S, C, g, kr, rp = 0, mark = true)
    ri = pc_find(S, g, kr)
    if ri == 0
        done = pc_find(S, g, K_DONE_SFX + kr) > 0
        if !done && feeder_can_reset(S, g)
            rqv_clear!(S, g); rqv_add!(S, g, A_YES); rqv_add!(S, g, A_NO)
            return request_custom!(S, g, kr, CT_BINARY, rp)
        end
        (mark && !done) && pc_set!(S, g, K_DONE_SFX + kr, T_BOOL, 1)
        return 0
    end
    if pc_eq1(S, g, ri) && pc_find(S, g, K_DONE_SFX + kr) == 0
        roll_all!(S, g)
        pc_set!(S, g, K_DONE_SFX + kr, T_BOOL, 1)
    end
    return 0
end

const RESET_CHOICE = get(ENV, "WZ_RESET_CHOICE", "0") == "1"
function reset_choice_k!(S, g)
    RESET_CHOICE || return 0
    i = pc_find(S, g, K_USE_RESET)
    i == 0 && return request_choice!(S, g, K_USE_RESET, CT_BINARY, 1, true)
    return pc_isnothing(S, g, i) ? (OPTIONAL_START ? R_NOTTRIG : R_SUCCESS) : 0
end

const OPTIONAL_GAINS = get(ENV, "WZ_OPTIONAL_GAINS", "0") == "1"
@inline function opt_gain_k!(S, g, can = true)
    (OPTIONAL_GAINS && can) || return 0
    i = pc_find(S, g, K_USE_GAIN)
    i == 0 && return request_choice!(S, g, K_USE_GAIN, CT_BINARY, 1, true)
    return pc_isnothing(S, g, i) ? R_SUCCESS : 0
end
function lay_each_k!(S, C, g, tm, each = 1)
    p = ctx_player(S, g); nb = n_birds(S, g, p)
    all = !OPTIONAL_GAINS
    if !all
        i = pc_find(S, g, K_USE_GAIN)
        if i == 0
            tot = 0
            for j in 1:nb
                (tm >> (j - 1)) & 1 == 1 && (tot += clamp(cv(C, bird_card(S, g, p, j), C_EGGLIM) - gi(S, g, iBEGG(p, j)), 0, each))
            end
            tot == 0 && return R_SUCCESS
            return request_choice!(S, g, K_USE_GAIN, CT_BINARY, tot > 1 ? 2 : 1, true)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        all = pc_istrue(S, g, i)
    end
    if all
        for j in 1:nb
            (tm >> (j - 1)) & 1 == 1 && lay_egg_on_bird!(S, C, g, p, j, each)
        end
        return R_SUCCESS
    end
    i1 = pc_find(S, g, K_DONE_PFX + K_EGG_BIRD); m1 = i1 == 0 ? 0 : pc_val(S, g, i1)
    i2 = pc_find(S, g, K_DONE_SFX + K_EGG_BIRD); m2 = i2 == 0 ? 0 : pc_val(S, g, i2)
    bi = pc_find(S, g, K_EGG_BIRD)
    if bi > 0
        pc_isnothing(S, g, bi) && return R_SUCCESS
        j = pc_val(S, g, bi) + 1; pc_delete!(S, g, bi)
        if 1 <= j <= nb && (tm >> (j - 1)) & 1 == 1 && lay_egg_on_bird!(S, C, g, p, j, 1) == 1
            b = 1 << (j - 1)
            if m1 & b == 0
                m1 |= b; pc_set_internal!(S, g, K_DONE_PFX + K_EGG_BIRD, T_INT, m1)
            else
                m2 |= b; pc_set_internal!(S, g, K_DONE_SFX + K_EGG_BIRD, T_INT, m2)
            end
        end
    end
    full = each == 1 ? m1 : m2; om = 0
    for j in 1:nb
        ((tm >> (j - 1)) & 1 == 1 && (full >> (j - 1)) & 1 == 0 && egg_room(S, C, g, p, j)) && (om |= 1 << (j - 1))
    end
    om == 0 && return R_SUCCESS
    return request_positions!(S, g, K_EGG_BIRD, CT_BOARD, om, m1 != 0)
end
@inline egg_room(S, C, g, p, k) = gi(S, g, iBEGG(p, k)) < cv(C, bird_card(S, g, p, k), C_EGGLIM)

const OPTIONAL_START = get(ENV, "WZ_OPTIONAL_START", "0") == "1"
const OPTIONAL_OTHER = get(ENV, "WZ_OPTIONAL_OTHER", "0") == "1"
@inline function opt_other_k!(S, g, q, can = true)
    (OPTIONAL_OTHER && can) || return (0, true)
    i = pc_find(S, g, K_USE_GAIN)
    i == 0 && return (request_choice!(S, g, K_USE_GAIN, CT_BINARY, 1, true, q), false)
    return (0, !pc_isnothing(S, g, i))
end
@inline function keep_bonus_idx(S, g, ki, n)
    pc_isnothing(S, g, ki) && return OPTIONAL_START ? -1 : 0
    ch = pc_val(S, g, ki)
    return 0 <= ch < n ? ch : 0
end

@inline any_source(S, g) = can_draw(S, g) || gi(S, g, iTRAY(1)) != 0 || gi(S, g, iTRAY(2)) != 0 || gi(S, g, iTRAY(3)) != 0
@inline n_sources(S, g) = cards_available(S, g) + (gi(S, g, iTRAY(1)) != 0) + (gi(S, g, iTRAY(2)) != 0) + (gi(S, g, iTRAY(3)) != 0)
@inline function start_dice(S, g, f1, f2 = 0, f3 = 0)
    (gi(S, g, F_DICE_N) == 0 || feeder_can_reset(S, g)) && return 1
    n = (dice_with_food(S, g, f1) != 0) + (f2 != 0 && dice_with_food(S, g, f2) != 0) + (f3 != 0 && dice_with_food(S, g, f3) != 0)
    return n == 1 ? 1 : 0
end
function start_eggs(S, C, g, c, p, k)
    onthis = c == 82 || c == 362 || c == 387 || c == 320 || c == 101
    (onthis && !egg_room(S, C, g, p, k)) && return 0
    c == 101 && return gi(S, g, iCBH(opp(p), GRASSLAND)) > 0 ? 1 : 0
    hk = gi(S, g, iBHAB(p, k)); ck = gi(S, g, iBCOL(p, k)); we = 0
    for j in 1:n_birds(S, g, p)
        b = bird_card(S, g, p, j); nt = cv(C, b, C_NEST); h = gi(S, g, iBHAB(p, j)); cl = gi(S, g, iBCOL(p, j)); e = gi(S, g, iBEGG(p, j))
        if c == 320
            h == WETLAND && (we += e)
            continue
        end
        ok = c == 82 ? (j != k && (nt == NEST_CAVITY || nt == NEST_WILD)) :
             c == 362 ? (j != k && cl == ck && e > 0) :
             c == 387 ? (h == hk && cl < ck) :
             c == 364 ? (h == hk && (cl == ck - 1 || cl == ck + 1)) :
             c == 274 ? wing_gt(C, b, 100) :
             c == 344 ? wing_lt(C, b, 30) :
             c == 307 ? (nt == NEST_PLATFORM || nt == NEST_WILD) :
             (c == 310 || c == 319) ? (nt == NEST_GROUND || nt == NEST_WILD) :
             c == 330 ? nt == NEST_WILD : h == WETLAND
        (ok && (onthis || egg_room(S, C, g, p, j))) && return 1
    end
    return we >= 2 ? 1 : 0
end
function hab_eggs(S, g, p, h, cnt)
    n = 0
    for j in 1:n_birds(S, g, p)
        e = gi(S, g, iBEGG(p, j))
        (gi(S, g, iBHAB(p, j)) == h && e > 0) && (n += cnt ? 1 : e)
    end
    return n
end
function start_need(S, C, g, c)
    (FANPACKS && is_fan(c)) && return fan_start_need(S, C, g, c)
    p = ctx_player(S, g); k = ctx_bird(S, g); q = opp(p)
    (c == 166 || c == 63 || c == 39 || c == 31 || c == 74 || c == 126 || c == 94 || c == 187 || c == 199 || c == 213 || c == 255 ||
     c == 9 || c == 217 || c == 431 || c == 271 || c == 315 || c == 356 || c == 335) &&
        return any_source(S, g) ? 1 : 0
    (c == 18 || c == 406 || c == 414 || c == 426 || c == 306) && return can_draw(S, g) ? 1 : 0
    (c == 41 || c == 242 || c == 248) && return can_draw(S, g) ? 1 : 0
    (c == 368 || c == 438) && return can_draw(S, g) || hand_len(S, g, p) > 0 ? 1 : 0
    c == 375 && return (hab_eggs(S, g, p, WETLAND, false) >= 3 && can_draw(S, g)) || hand_len(S, g, p) > 0 ? 1 : 0
    (c == 134 || c == 254) && return cols_used(S, g, p, gi(S, g, iBHAB(p, k))) < 5 && any_source(S, g) ? 1 : 0
    c == 373 && return hab_eggs(S, g, p, WETLAND, true) > 0 && any_source(S, g) ? 1 : 0
    if c == 49 || c == 85 || c == 230 || c == 279 || c == 337 || c == 398
        n = 0
        for t in 1:3
            x = gi(S, g, iTRAY(t)); x == 0 && continue
            ok = c == 85 ? has_hab(C, x, GRASSLAND) : c == 230 ? has_hab(C, x, WETLAND) : c == 337 ? wing_lt(C, x, 75) :
                 c == 398 ? cv(C, x, C_FC) > 0 : true
            ok && (n += 1)
        end
        return n == 0 || (c == 337 && n > 1) ? 0 : 1
    end
    if c == 407
        cl = gi(S, g, iBCOL(p, k))
        for j in 1:n_birds(S, g, p)
            (gi(S, g, iBCOL(p, j)) == cl && gi(S, g, iBEGG(p, j)) > 0) && return any_source(S, g) ? 1 : 0
        end
        return 0
    end
    (c == 17 || c == 26 || c == 58 || c == 65 || c == 68 || c == 70 || c == 139 || c == 158 || c == 183 || c == 201 || c == 210 ||
     c == 226 || c == 229 || c == 250 || c == 256 || c == 263 || c == 302 || c == 443) && return bonus_available(S, g) > 0 ? 1 : 0
    c == 325 && return birds_in_hab(S, g, p, GRASSLAND) > 0 && bonus_available(S, g) > 0 ? 1 : 0
    c == 357 && return gi(S, g, F_BDISC_N) > 0 ? 1 : 0
    (c == 298 || c == 413 || c == 40 || c == 196 || c == 96 || c == 123 || c == 162 || c == 224) && return 1
    (c == 44 || c == 184 || c == 257 || c == 175 || c == 228 || c == 7 || c == 53 || c == 314 || c == 429) && return 1
    (c == 300 || c == 322) && return gi(S, g, iFOOD(q, NECTAR)) > 0 ? 1 : 0
    (c == 331 || c == 332 || c == 341) && return gi(S, g, iFOOD(q, FD_INV)) > 0 ? 1 : 0
    c == 439 && return gi(S, g, F_INVFEED) == 1 ? 1 : 0
    if c == 329
        for j in 1:n_birds(S, g, p)
            (gi(S, g, iBHAB(p, j)) == FOREST && wing_lt(C, bird_card(S, g, p, j), 49)) && return 1
        end
        return 0
    end
    (c == 176 || c == 33 || c == 133) && return start_dice(S, g, FD_INV)
    c == 20 && return start_dice(S, g, FD_FISH)
    c == 316 && return start_dice(S, g, NECTAR)
    (c == 155 || c == 241 || c == 376) && return start_dice(S, g, FD_INV, FD_FRUIT)
    c == 209 && return start_dice(S, g, FD_SEED, FD_FRUIT)
    c == 370 && return start_dice(S, g, FD_INV, FD_RODENT)
    c == 396 && return start_dice(S, g, FD_INV, FD_SEED)
    c == 445 && return start_dice(S, g, FD_INV, FD_SEED, FD_FRUIT)
    (c == 10 || c == 244 || c == 384 || c == 393 || c == 367 || c == 388 || c == 415 || c == 444) && return 1
    c == 380 && return hab_eggs(S, g, p, GRASSLAND, true) > 0 ? 1 : 0
    c == 441 && return hab_eggs(S, g, p, FOREST, true) > 0 ? 1 : 0
    c == 436 && return birds_in_hab(S, g, p, WETLAND) > 0 ? 1 : 0
    (c == 118 || c == 145 || c == 55 || c == 137 || c == 120 || c == 273 || c == 355 || c == 292 || c == 303 || c == 349 || c == 353 ||
     c == 313) && return RESET_CHOICE ? -1 : 1
    c == 272 && return gi(S, g, iFOOD(q, FD_SEED)) > 0 && can_draw(S, g) ? 1 : 0
    c == 391 && return (gi(S, g, F_ELT) >> (5 * (gi(S, g, iBHAB(p, k)) - 1) + gi(S, g, iBCOL(p, k)))) & 1 == 1 && can_draw(S, g) ? 1 : 0
    c == 352 && return can_draw(S, g) ? 1 : 0
    c == 264 && return birds_in_hab(S, g, p, GRASSLAND) > 0 && can_draw(S, g) ? 1 : 0
    c == 266 && return gi(S, g, F_DISC_N) > 0 ? 1 : 0
    (c == 82 || c == 101 || c == 362 || c == 364 || c == 387 || c == 274 || c == 344 || c == 307 || c == 310 || c == 319 || c == 320 ||
     c == 330 || c == 345) && return start_eggs(S, C, g, c, p, k)
    c == 374 && return n_birds(S, g, p) > 0 ? 1 : 0
    (c == 29 || c == 160) && return ((birds_in_hab(S, g, p, FOREST) > 0 && hab_eggs(S, g, p, FOREST, true) == 0) ||
                                     (birds_in_hab(S, g, p, GRASSLAND) > 0 && hab_eggs(S, g, p, GRASSLAND, true) == 0) ||
                                     (birds_in_hab(S, g, p, WETLAND) > 0 && hab_eggs(S, g, p, WETLAND, true) == 0)) ? 1 : 0
    if c == 64 || c == 144
        for o in 1:2, j in 1:n_birds(S, g, o)
            cv(C, bird_card(S, g, o, j), C_PRED) == 1 && return 1
        end
        return 0
    end
    c == 386 && return hab_eggs(S, g, p, FOREST, false) >= 3 ? 1 : 0
    c == 412 && return hab_eggs(S, g, p, GRASSLAND, false) >= 3 ? 1 : 0
    c == 365 && return count_ones(gi(S, g, iAU(p))) >= 4 ? 1 : 0
    return -1
end
function opt_start_k!(S, C, g, card)
    i = pc_find(S, g, K_USE_POWER)
    need = start_need(S, C, g, card)
    need < 0 && return 0
    i > 0 && return pc_istrue(S, g, i) ? 0 : R_NOTTRIG
    pc_find(S, g, K_DONE_PFX + K_USE_POWER) > 0 && return 0
    need == 1 && return request_binary!(S, g, K_USE_POWER)
    pc_set_internal!(S, g, K_DONE_PFX + K_USE_POWER, T_BOOL, 1)
    return 0
end

function start_no_key(c)
    (FANPACKS && is_fan(c)) && return fan_start_no_key(c)
    (c == 67 || c == 97 || c == 189 || c == 238 || c == 50 || c == 57 || c == 83 || c == 98 || c == 207 || c == 260 || c == 5 ||
     c == 11 || c == 23 || c == 151 || c == 192 || c == 208 || c == 234 || c == 239 || c == 261 || c == 193 || c == 249) &&
        return (K_CARD_TO_TUCK, false)
    (c == 309 || c == 347 || c == 317) && return (KO_TUCK_CARD, false)
    c == 311 && return (KO_TUCK_CARD1, false)
    (c == 361 || c == 381) && return (KA_TUCK0, false)
    (c == 138 || c == 147 || c == 214) && return (KE_TUCK0, false)
    (c == 79 || c == 80 || c == 173) && return (KE_BIRD0, false)
    c == 442 && return (KA_TUCK_CARD, false)
    c == 425 && return (KA_TUCK_COUNT, true)
    (c == 19 || c == 66 || c == 73 || c == 130 || c == 371) && return (K_EGG_BIRD, false)
    (c == 28 || c == 42 || c == 72 || c == 89 || c == 161 || c == 225 || c == 246 || c == 259) && return (K_TARGET_HAB, false)
    (c == 366 || c == 433) && return (KA_MOVE_BIRD, false)
    (c == 131 || c == 180 || c == 348 || c == 350 || c == 372 || c == 424) && return (K_COPY_BIRD, false)
    c == 148 && return (K_REPEAT_BIRD, false)
    (c == 100 || c == 202 || c == 211 || c == 236 || c == 102 || c == 170 || c == 216 || c == 132 || c == 135 || c == 153 || c == 270 ||
     c == 288 || c == 294 || c == 289 || c == 295 || c == 168 || c == 243 || c == 262 || c == 430 || c == 437) &&
        return (K_ADD_BIRD_CARD, false)
    c == 121 && return (KE_ROBIN_FOOD, false)
    c == 185 && return (KE_DIE_TO_REMOVE, false)
    (c == 114 || c == 113) && return (KE_CACHE_BIRD0, false)
    c == 155 && return (K_INDIGO_FOOD, false)
    (c == 209 || c == 241) && return (K_FOOD_FROM_FEEDER, false)
    (c == 370 || c == 376 || c == 396) && return (KA_FOOD_FROM_FEEDER, false)
    (c == 445 || c == 360) && return (KA_FOOD_CHOICE, false)
    c == 337 && return (KO_TRAY_CARD_BEHIND, false)
    (c == 363 || c == 420) && return (KA_SELECT_CARD, false)
    c == 446 && return (KA_TAKE_CARD, false)
    c == 405 && return (KA_CACHE_FOOD, false)
    c == 269 && return (KO_CACHE0, false)
    (c == 382 || c == 385) && return (KA_DRAW0, false)
    (c == 395 || c == 418) && return (KA_SCORE_CARD, false)
    (c == 397 || c == 404) && return (KA_COPY_CARD, false)
    c == 88 && return (KE_DISCARD_FOOD, false)
    c == 128 && return (KE_DISCARD_CARD, false)
    c == 221 && return (K_EGG_BIRD_RM, false)
    c == 308 && return (KO_EGG_BIRD1, false)
    c == 276 && return (KO_BIRD, false)
    c == 233 && return (KE_DISCARD_SEED, false)
    c == 297 && return (KO_DISCARD_SEED, false)
    c == 283 && return (KO_FOOD_TO_DISCARD, false)
    c == 299 && return (KO_FOOD0, false)
    c == 301 && return (KO_RODENT_TO_DISCARD, true)
    c == 321 && return (KO_SEED_COUNT, true)
    c == 328 && return (KO_DISCARD_NECTAR, false)
    c == 338 && return (KO_DISCARD_INV, false)
    c == 333 && return (KO_GIVE_NECTAR, false)
    c == 408 && return (KA_DISCARD_CARD, false)
    (c == 416 || c == 428) && return (KA_GIVE_CARD, false)
    (c == 92 || c == 108) && return (k_food_give_i(1), false)
    (c == 93 || c == 152) && return (KE_FOOD_COUNT, true)
    c == 346 && return (KO_FOOD_COUNT, true)
    c == 282 && return (K_CACHE_COUNT, true)
    return (0, false)
end
@inline function said_no(S, g, key, count = false)
    i = pc_find(S, g, key)
    i == 0 && return false
    return pc_isnothing(S, g, i) || (pc_val(S, g, i) == 0 && (pc_tag(S, g, i) == T_BOOL || (count && pc_tag(S, g, i) == T_INT)))
end
@inline said_yes(S, g, key) = (i = pc_find(S, g, key); i > 0 && pc_istrue(S, g, i))
function start_refused(S, g, card)
    (said_no(S, g, K_ACTIVATE_COOP) || said_no(S, g, K_ACTIVATE_PREDATOR) || said_no(S, g, K_USE_POWER) || said_no(S, g, K_ACTIVATE_POWER) ||
     said_no(S, g, KO_ACTIVATE_POWER) || said_no(S, g, KE_ACTIVATE_STEAL) || said_no(S, g, KA_ACTIVATE_STEAL) ||
     said_no(S, g, KO_USE_POWER_SINGLE)) && return true
    (said_yes(S, g, K_USE_POWER) || said_yes(S, g, K_MAY_RESET)) && return false
    (FANPACKS && said_yes(S, g, KF_G1_RESET)) && return false
    card == 423 && return said_no(S, g, KA_CACHE_FOOD) || said_no(S, g, KA_TUCK_HAND)
    key, count = start_no_key(card)
    return key != 0 && said_no(S, g, key, count)
end

@inline wing_lt(C, card, x) = cv(C, card, C_WILDWING) == 1 || cv(C, card, C_WING) < x
@inline wing_gt(C, card, x) = cv(C, card, C_WILDWING) == 1 || cv(C, card, C_WING) > x

@inline note_feeder_food!(S, g, p, f) = ((f == 1 && p == gi(S, g, F_CUR)) && si!(S, g, F_INVFEED, 1); nothing)

request_count!(S, g, key, maxn, can_decline, player = 0) = request_choice!(S, g, key, CT_NUMERIC, min(maxn, 9) + 1, can_decline, player)

function tray_smallest_mask(S, C, g)
    m = 0; bw = typemax(Int)
    fm = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && cv(C, c, C_WILDWING) == 1) && (fm |= 1 << (t - 1))
    end
    fm != 0 && return fm
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        c == 0 && continue
        w = cv(C, c, C_WING)
        if w < bw
            bw = w; m = 1 << (t - 1)
        elseif w == bw
            m |= 1 << (t - 1)
        end
    end
    return m
end
function pick_tray_slot_k!(S, g, key, m, can_decline = false, rp = 0)
    m == 0 && return (0, 0)
    count_ones(m) == 1 && return (0, trailing_zeros(m) + 1)
    i = pc_find(S, g, key)
    i == 0 && return (request_positions!(S, g, key, CT_TRAY, m, can_decline, rp), 0)
    pc_isnothing(S, g, i) && return (0, 0)
    v = pc_val(S, g, i)
    return (0, (0 <= v <= 2 && (m >> v) & 1 == 1) ? v + 1 : trailing_zeros(m) + 1)
end

@inline bonus_available(S, g) = gi(S, g, F_BDECK_N) + gi(S, g, F_BDISC_N)

function hand_insert!(S, g, p, k, id)
    n = gi(S, g, iHLEN(p))
    if n >= HAND_CAP
        si!(S, g, F_ERR, 1); return
    end
    for j in n:-1:k
        si!(S, g, iHAND(p, j + 1), gi(S, g, iHAND(p, j)))
    end
    si!(S, g, iHAND(p, k), id); si!(S, g, iHLEN(p), n + 1)
end

function ev_log!(S, g, card, r, base = 0)
    n = gi(S, g, F_EV_N)
    if n >= EV_CAP
        si!(S, g, F_ERR, 10); return
    end
    n += 1
    si!(S, g, F_EV_N, n)
    si!(S, g, iEVC(n), card); si!(S, g, iEVO(n), r)
    si!(S, g, iEVK(n), r == R_CHOICE ? gi(S, g, F_RQ_KEY) : 0)
    si!(S, g, iEVP(n), r == R_CHOICE ? pfx_local(gi(S, g, F_RQ_PFX), base) : 0)
end
function pfx_ndig(x)
    r = x % PFX_PRED; n = 0
    for _ in 1:8
        r == 0 && break
        r ÷= 4; n += 1
    end
    return n
end
@inline pfx_local(x, base) = base == 0 ? x : (x % PFX_PRED) % (1 << (2 * max(0, pfx_ndig(x) - pfx_ndig(base))))

function call_power_file!(S, C, g, card)
    if OPTIONAL_START
        r = opt_start_k!(S, C, g, card); r != 0 && return r
        r = power_body!(S, C, g, card)
        return (r == R_SUCCESS && start_refused(S, g, card)) ? R_NOTTRIG : r
    end
    return power_body!(S, C, g, card)
end
@inline function power_body!(S, C, g, card)
    f = cv(C, card, C_PFILE)
    f == 1 && return power_base!(S, C, g, card)
    f == 2 && return power_european!(S, C, g, card)
    f == 3 && return power_oceania!(S, C, g, card)
    f == 4 && return power_asia!(S, C, g, card)
    (FANPACKS && f >= 5) && return fan_power_body!(S, C, g, card)
    return R_NOTPORTED
end

@inline function set_frame!(S, g, p, k, pfx, rb, wv)
    si!(S, g, F_PCALL_P, p); si!(S, g, F_PCALL_K, k); si!(S, g, F_PCALL_PFX, pfx)
    si!(S, g, F_PCALL_RB, rb); si!(S, g, F_PCALL_WV, wv)
end

@inline pred_hit!(S, g) = si!(S, g, F_PRED_HIT, 1)
@inline function pred_frame_done!(S, C, g, p, lv)
    gi(S, g, F_PRED_HIT) == 1 || return
    si!(S, g, F_PRED_HIT, 0)
    cv(C, gi(S, g, iFRC(lv)), C_PRED) == 1 && pred_note!(S, g, p)
end

@inline function call_frame!(S, C, g, p, rb, lv)
    set_frame!(S, g, p, gi(S, g, iFRK(lv)), gi(S, g, iFRP(lv)), rb, gi(S, g, iFRW(lv)))
    return call_power_file!(S, C, g, gi(S, g, iFRC(lv)))
end

function run_frames!(S, C, g, p, k, rb)
    si!(S, g, iFRK(1), k); si!(S, g, iFRC(1), bird_card(S, g, p, k)); si!(S, g, iFRP(1), 0)
    si!(S, g, iFRW(1), rb); si!(S, g, iFRX(1), 0); si!(S, g, F_DLG_DONE, 0)
    lv = 1
    r = call_frame!(S, C, g, p, rb, 1)
    for _ in 1:64
        if r == R_DELEGATE
            if FANPACKS && lv >= FR_CAP && gi(S, g, F_DLG_PFX) <= PFX_REPEAT
                r = R_SUCCESS; continue
            end
            if lv >= FR_CAP
                si!(S, g, F_ERR, 11); return R_FAIL
            end
            tk = gi(S, g, F_DLG_K); d = gi(S, g, F_DLG_PFX)
            wv = gi(S, g, F_VOL) + 1
            si!(S, g, F_VOL, wv)
            lv += 1
            if FANPACKS && tk > 100
                si!(S, g, iFRK(lv), gi(S, g, iFRK(lv - 1))); si!(S, g, iFRC(lv), tk - 100)
                si!(S, g, iFRX(lv), 2)
            elseif tk < 0
                si!(S, g, iFRK(lv), gi(S, g, iFRK(lv - 1))); si!(S, g, iFRC(lv), bird_card(S, g, opp(p), -tk))
                si!(S, g, iFRX(lv), 2)
            else
                si!(S, g, iFRK(lv), tk); si!(S, g, iFRC(lv), bird_card(S, g, p, tk))
                si!(S, g, iFRX(lv), d > PFX_WHITE ? 3 : d == PFX_WHITE ? 4 : 1)
            end
            pp = gi(S, g, iFRP(lv - 1))
            si!(S, g, iFRP(lv), d > PFX_WHITE ? pp + PFX_PRED * (d - PFX_WHITE) : PFX_PRED * (pp ÷ PFX_PRED) + 4 * (pp % PFX_PRED) + d)
            si!(S, g, iFRW(lv), wv)
            r = call_frame!(S, C, g, p, rb, lv)
        elseif lv > 1
            x = gi(S, g, iFRX(lv))
            if x == 4
                (r != R_CHOICE && gi(S, g, F_DICE_N) == 0) && roll_all!(S, g)
                r == R_NOTPORTED && si!(S, g, F_ERR, 6)
                ev_log!(S, g, gi(S, g, iFRC(lv)), r, gi(S, g, iFRP(lv)))
                if r == R_CHOICE
                    lv -= 1
                else
                    pred_frame_done!(S, C, g, p, lv)
                    pc_drop_volatile!(S, g, gi(S, g, iFRW(lv)))
                    lv -= 1
                    set_frame!(S, g, p, gi(S, g, iFRK(lv)), gi(S, g, iFRP(lv)), rb, gi(S, g, iFRW(lv)))
                    pc_set_internal!(S, g, K_WHITE_DONE, T_BOOL, 1)
                    res_clear!(S, g)
                    r = call_frame!(S, C, g, p, rb, lv)
                end
            elseif x == 3 && r != R_CHOICE
                FANPACKS && si!(S, g, F_FAN_SUBHIT, gi(S, g, F_PRED_HIT))
                pred_frame_done!(S, C, g, p, lv)
                pc_drop_volatile!(S, g, gi(S, g, iFRW(lv)))
                lv -= 1
                si!(S, g, F_DLG_DONE, 1)
                r = call_frame!(S, C, g, p, rb, lv)
            else
                r != R_CHOICE && pred_frame_done!(S, C, g, p, lv)
                r == R_NOTTRIG && (r = R_SUCCESS)
                lv -= 1
            end
        else
            break
        end
    end
    (r == R_DELEGATE || lv > 1) && (si!(S, g, F_ERR, 11); r = R_FAIL)
    (lv == 1 && r != R_CHOICE && r != R_FAIL) && pred_frame_done!(S, C, g, p, 1)
    return r
end

@inline is_cross_copy_id(c) = c == 348 || c == 350 || c == 372

function pw_cross_board_copy!(S, C, g, hab)
    q = opp(ctx_player(S, g)); nq = n_birds(S, g, q)
    m = 0
    for j in 1:nq
        c = bird_card(S, g, q, j)
        (gi(S, g, iBHAB(q, j)) == hab && cv(C, c, C_COLOR) == COL_BROWN && cv(C, c, C_POW) == 1 && !is_cross_copy_id(c) &&
         c != 131 && c != 180) &&
            (m |= 1 << (j - 1))
    end
    m == 0 && return R_SUCCESS
    i = pc_find(S, g, K_COPY_BIRD)
    if i == 0
        rqv_clear!(S, g)
        for j in 1:nq
            (m >> (j - 1)) & 1 == 1 && rqv_add!(S, g, 133 + j)
        end
        rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, K_COPY_BIRD, CT_OPP)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    t = pc_val(S, g, i) + 1
    (1 <= t <= nq && (m >> (t - 1)) & 1 == 1) || return R_SUCCESS
    si!(S, g, F_DLG_K, -t); si!(S, g, F_DLG_PFX, PFX_COPY)
    return R_DELEGATE
end

function execute_power!(S, C, g, p, k, fresh, trig)
    card = bird_card(S, g, p, k)
    cv(C, card, C_POW) == 1 || return R_FAIL
    vol0 = gi(S, g, F_VOL)
    rb = fresh ? vol0 + 1 : 0
    si!(S, g, F_VOL, max(vol0, rb))
    FANPACKS && si!(S, g, F_FAN_TRIG2, trig >> 15)
    si!(S, g, F_TRIG, trig); res_clear!(S, g); si!(S, g, F_REC_K, k)
    si!(S, g, F_PRED_HIT, 0)
    r = run_frames!(S, C, g, p, k, rb)
    (r != R_CHOICE && gi(S, g, F_DICE_N) == 0) && roll_all!(S, g)
    r == R_NOTPORTED && si!(S, g, F_ERR, 6)
    ev_log!(S, g, card, r)
    if r == R_SUCCESS && cv(C, card, C_COLOR) == COL_BROWN
        rk = gi(S, g, F_REC_K)
        if rk > 0
            ai!(S, g, iBACT(p, rk), 1)
            ai!(S, g, iBYF(p, rk), gi(S, g, F_RES_FOOD)); ai!(S, g, iBYE(p, rk), gi(S, g, F_RES_EGG))
            ai!(S, g, iBYC(p, rk), gi(S, g, F_RES_CARD)); ai!(S, g, iBYP(p, rk), gi(S, g, F_RES_TUCK))
        end
    end
    pc_drop_volatile!(S, g, fresh ? rb : 1)
    si!(S, g, F_VOL, vol0)
    return r == R_NOTPORTED ? R_FAIL : r
end

const PB_FREE = 9
function pb_cost(C, card, d)
    (FANPACKS && d == PB_FREE) && return (0, 0, 0, 0, 0, 0, 0, 0)
    i = cv(C, card, C_FC); s = cv(C, card, C_FC + 1); f = cv(C, card, C_FC + 2); r = cv(C, card, C_FC + 3)
    o = cv(C, card, C_FC + 4); n = cv(C, card, C_FC + 5); w = cv(C, card, C_FC + 6); isor = cv(C, card, C_OR)
    (1 <= d <= 6 && cv(C, card, C_FC + d - 1) > 0) || return (i, s, f, r, o, n, w, isor)
    isor == 1 && return (0, 0, 0, 0, 0, 0, 0, 0)
    d == 1 && (i -= 1); d == 2 && (s -= 1); d == 3 && (f -= 1)
    d == 4 && (r -= 1); d == 5 && (o -= 1); d == 6 && (n -= 1)
    return (i, s, f, r, o, n, w, 0)
end
function pb_can_afford(S, C, g, p, fc, eggc, rcred = 0)
    total_eggs(S, g, p) >= eggc || return false
    a1 = food_avail(S, C, g, p, 1, 0, MD_PLAY); a2 = food_avail(S, C, g, p, 2, 0, MD_PLAY); a3 = food_avail(S, C, g, p, 3, 0, MD_PLAY)
    a4 = food_avail(S, C, g, p, 4, 0, MD_PLAY); a5 = food_avail(S, C, g, p, 5, 0, MD_PLAY); a6 = food_avail(S, C, g, p, 6, 0, MD_PLAY)
    jk = FANPACKS ? play_jokers(S, C, g, p) : 0
    fc = (fc[1], fc[2], fc[3], fc[4], max(0, fc[5] - rcred), fc[6], fc[7], fc[8])
    if fc[8] == 1
        listed = fc[1] > 0 || fc[2] > 0 || fc[3] > 0 || fc[4] > 0 || fc[5] > 0
        listed || return true
        (fc[1] > 0 && a1 >= 1) && return true
        (fc[2] > 0 && a2 >= 1) && return true
        (fc[3] > 0 && a3 >= 1) && return true
        (fc[4] > 0 && a4 >= 1) && return true
        (fc[5] > 0 && a5 >= 1) && return true
        (a6 >= 1 || jk >= 1) && return true
        return a1 + a2 + a3 + a4 + a5 >= 2
    end
    unmet = 0
    e = min(a1, fc[1]); a1 -= e; unmet += fc[1] - e
    e = min(a2, fc[2]); a2 -= e; unmet += fc[2] - e
    e = min(a3, fc[3]); a3 -= e; unmet += fc[3] - e
    e = min(a4, fc[4]); a4 -= e; unmet += fc[4] - e
    e = min(a5, fc[5]); a5 -= e; unmet += fc[5] - e
    e = min(a6, fc[6]); a6 -= e; un = fc[6] - e; unmet += un
    e = min(a6, unmet); a6 -= e; unmet -= e
    e = min(jk, unmet - un); jk -= e; unmet -= e
    pool = a1 + a2 + a3 + a4 + a5 + jk
    pool >= 2 * unmet || return false
    pool -= 2 * unmet
    return pool + a6 >= fc[7]
end
function pb_pay_food!(S, C, g, p, fc, h)
    if fc[8] == 1
        (fc[1] > 0 || fc[2] > 0 || fc[3] > 0 || fc[4] > 0 || fc[5] > 0) || return
        for f in 1:5
            if fc[f] > 0 && food_avail(S, C, g, p, f, 0, MD_PLAY) >= 1
                spend_food_any!(S, C, g, p, f, h, 1, true, 0, MD_PLAY); return
            end
        end
        if gi(S, g, iFOOD(p, NECTAR)) >= 1
            spend_food!(S, g, p, NECTAR, h, 1); return
        end
        (FANPACKS && spend_jokers!(S, C, g, p, h, 1) > 0) && return
        need = 2
        for f in 1:5
            need -= spend_food_any!(S, C, g, p, f, h, need, false, 0, MD_PLAY)
            need <= 0 && break
        end
        return
    end
    unmet = 0; un = 0
    for f in 1:6
        if fc[f] > 0
            d = fc[f] - spend_food_any!(S, C, g, p, f, h, fc[f], true, 0, MD_PLAY)
            unmet += d
            f == NECTAR && (un = d)
        end
    end
    if unmet > 0
        nn = min(gi(S, g, iFOOD(p, NECTAR)), unmet)
        nn > 0 && spend_food!(S, g, p, NECTAR, h, nn)
        unmet -= nn
    end
    (FANPACKS && unmet > un) && (unmet -= spend_jokers!(S, C, g, p, h, unmet - un))
    if unmet > 0
        need = 2 * unmet
        for f in 1:5
            need -= spend_food_any!(S, C, g, p, f, h, need, false, 0, MD_PLAY)
            need <= 0 && break
        end
        (FANPACKS && need > 0) && spend_jokers!(S, C, g, p, h, need)
    end
    w = fc[7]
    for f in 1:6
        w <= 0 && break
        w -= spend_food_any!(S, C, g, p, f, h, w, true, 0, MD_PLAY)
    end
    (FANPACKS && w > 0) && spend_jokers!(S, C, g, p, h, w)
    return
end
const PB_FOOD_CHOICE = get(ENV, "WZ_PB_FOOD_CHOICE", "0") == "1"
struct PayTable{M}
    C::M
    fc::NTuple{8, Int}
end
@inline pay_table(C, fc) = PayTable(C, (Int(fc[1]), Int(fc[2]), Int(fc[3]), Int(fc[4]), Int(fc[5]), Int(fc[6]), Int(fc[7]), Int(fc[8])))
@inline function cv(W::PayTable, id, a)
    id == 0 || return cv(W.C, id, a)
    f = W.fc; j = a - C_FC
    return j == 0 ? f[1] : j == 1 ? f[2] : j == 2 ? f[3] : j == 3 ? f[4] : j == 4 ? f[5] : j == 5 ? f[6] : j == 6 ? f[7] : j == 7 ? f[8] : 0
end
function pb_pay_k!(S, C, g, p, fc, h)
    (FANPACKS && pc_find(S, g, KF_I_PAID) > 0) || return pb_pay_body!(S, C, g, p, fc, h)
    b1 = own_food(S, g, p, 1); b2 = own_food(S, g, p, 2); b3 = own_food(S, g, p, 3)
    b4 = own_food(S, g, p, 4); b5 = own_food(S, g, p, 5); b6 = own_food(S, g, p, 6)
    r = pb_pay_body!(S, C, g, p, fc, h)
    fan_paid_add!(S, g, 1, b1 - own_food(S, g, p, 1)); fan_paid_add!(S, g, 2, b2 - own_food(S, g, p, 2))
    fan_paid_add!(S, g, 3, b3 - own_food(S, g, p, 3)); fan_paid_add!(S, g, 4, b4 - own_food(S, g, p, 4))
    fan_paid_add!(S, g, 5, b5 - own_food(S, g, p, 5)); fan_paid_add!(S, g, 6, b6 - own_food(S, g, p, 6))
    return r
end
function own_food(S, g, p, f)
    t = gi(S, g, iFOOD(p, f))
    for k in 1:n_birds(S, g, p)
        t += gi(S, g, iBCF(p, k, f))
    end
    return t
end
function fan_paid_add!(S, g, f, n)
    n > 0 || return nothing
    i = pc_find(S, g, KF_I_PAID); j = pc_val(S, g, i)
    for x in 1:gi(S, g, iPCLEN(i))
        (n > 0 && gi(S, g, iPCL(j + x)) == 0) && (si!(S, g, iPCL(j + x), f); n -= 1)
    end
    return nothing
end
function pb_pay_selected_k!(S, C, g, p, h)
    for f in 1:6
        for _ in 1:gi(S, g, iPFS(f))
            pay_src_k!(S, C, g, p, f, 1, 0, MD_PLAY) == R_CHOICE && return R_CHOICE
            st, y = pay_kind_k!(S, C, g, p, f)
            st == R_CHOICE && return R_CHOICE
            if y > 0
                pay_planned!(S, g, p, y, h, 1, true)
            else
                pay_play_food!(S, C, g, p, f, h, 1)
            end
            ai!(S, g, iPFS(f), -1)
        end
    end
    return 0
end
function pb_pay_body!(S, C, g, p, fc, h)
    if !PB_FOOD_CHOICE
        pb_pay_food!(S, C, g, p, fc, h); return 0
    end
    fc[1] + fc[2] + fc[3] + fc[4] + fc[5] + fc[6] + fc[7] == 0 && return 0
    (CACHE_PAY_CHOICE && pc_find(S, g, K_I_PAY_FOOD) > 0) && return pb_pay_selected_k!(S, C, g, p, h)
    W = pay_table(C, fc)
    i = pc_find(S, g, K_PB_PAY)
    if i > 0
        t = pc_tag(S, g, i); f = pc_val(S, g, i); pc_delete!(S, g, i)
        if t == T_FOOD
            have(S, C, g, p, f) && ai!(S, g, iPFS(f), 1)
        elseif is_valid_food_payment(S, W, g, 0)
            CACHE_PAY_CHOICE && return pb_pay_selected_k!(S, C, g, p, h)
            for x in 1:6
                n = gi(S, g, iPFS(x)); si!(S, g, iPFS(x), 0)
                n > 0 && pay_play_food!(S, C, g, p, x, h, n)
            end
            return 0
        end
    end
    rqv_clear!(S, g)
    if is_valid_food_payment(S, W, g, 0)
        rqv_add!(S, g, A_CONFIRM)
    else
        v = valid_food_selections(S, W, g, p, 0)
        FANPACKS && (v = joker_filter(S, W, g, p, 0, v))
        if v == 0
            for x in 1:6
                si!(S, g, iPFS(x), 0)
            end
            pb_pay_food!(S, C, g, p, fc, h); return 0
        end
        for x in 1:6
            (v >> (x - 1)) & 1 == 1 && rqv_add!(S, g, A_FOOD + x - 1)
        end
    end
    si!(S, g, F_PF_HAB, h)
    return request_custom!(S, g, K_PB_PAY, CT_FOOD)
end
function place_bird!(S, C, g, p, card, h, slot, side = side_at(C, card, slot))
    n = n_birds(S, g, p)
    if n >= BOARD_CAP
        si!(S, g, F_ERR, 2); return 0
    end
    n += 1
    si!(S, g, iBCARD(p, n), card); si!(S, g, iBHAB(p, n), h); si!(S, g, iBCOL(p, n), slot)
    si!(S, g, iBEGG(p, n), 0); si!(S, g, iBTUCK(p, n), 0)
    for f in 1:6
        si!(S, g, iBCF(p, n, f), 0)
    end
    si!(S, g, iBACT(p, n), 0); si!(S, g, iBDBL(p, n), 0); by_set!(S, g, p, n, 0, 0, 0, 0)
    si!(S, g, iBSIDE(p, n), side)
    si!(S, g, iNB(p), n)
    return n
end
@inline pb_room_ok(S, C, g, p, card, h, fc, edisc) =
    has_hab(C, card, h) && cols_used(S, g, p, h) < 5 &&
    pb_can_afford(S, C, g, p, fc, max(0, egg_cost(cols_used(S, g, p, h)) - edisc), rodent_credit(S, C, g, p, card))
@inline pb_cass_ok(S, C, g, p, card, fc) =
    is_cassowary(card) && birds_in_hab(S, g, p, FOREST) > 0 && pb_can_afford(S, C, g, p, fc, 0)
const PB_ON_TOP = get(ENV, "WZ_PB_ON_TOP", "0") == "1"
@inline pb_top_ok(S, C, g, p, card, h) = PB_ON_TOP && is_on_top_id(card) && has_hab(C, card, h) && birds_in_hab(S, g, p, h) > 0
function pb_card_ok(S, C, g, p, card, hab, fdisc, edisc)
    raven_barred(S, g, card) && return false
    fc = pb_cost(C, card, fdisc)
    for h in 1:3
        (hab == 0 || hab == h) || continue
        pb_room_ok(S, C, g, p, card, h, fc, edisc) && return true
        (h == FOREST && pb_cass_ok(S, C, g, p, card, fc)) && return true
        pb_top_ok(S, C, g, p, card, h) && return true
    end
    return false
end

function pb_any_playable(S, C, g, hab, fdisc, edisc, df = 0, xh = 0, xe = 0, sk = -1)
    p = ctx_player(S, g)
    ds = 0; dk = 0
    if df > 0
        if sk <= 0 && gi(S, g, iFOOD(p, df)) > 0
            ai!(S, g, iFOOD(p, df), -1); ds = 1
        elseif sk != 0 && (FANPACKS || df == 2)
            for j in 1:n_birds(S, g, p)
                if (sk < 0 || sk == j) && cache_pay_n(S, C, g, p, j, df, MD_POWER) > 0
                    ai!(S, g, iBCF(p, j, df), -1); ds = 2; dk = j; break
                end
            end
        end
    end
    xk = (1 <= xh <= hand_len(S, g, p)) && hk_known(S, g, gi(S, g, iHAND(p, xh)))
    xc = (1 <= xh <= hand_len(S, g, p)) ? hand_remove!(S, g, p, xh) : 0
    k1 = 0; k2 = 0
    if xe >= 1
        for j in 1:n_birds(S, g, p)
            gi(S, g, iBEGG(p, j)) > 0 || continue
            if k1 == 0
                k1 = j; ai!(S, g, iBEGG(p, j), -1)
                (xe >= 2 && gi(S, g, iBEGG(p, j)) > 0) && (k2 = j; ai!(S, g, iBEGG(p, j), -1))
            elseif k2 == 0
                k2 = j; ai!(S, g, iBEGG(p, j), -1)
            end
            (xe < 2 || k2 > 0) && break
        end
    end
    ok = false
    for c in 1:hand_len(S, g, p)
        pb_card_ok(S, C, g, p, gi(S, g, iHAND(p, c)), hab, fdisc, edisc) && (ok = true; break)
    end
    k2 > 0 && ai!(S, g, iBEGG(p, k2), 1)
    k1 > 0 && ai!(S, g, iBEGG(p, k1), 1)
    xc != 0 && hand_insert!(S, g, p, xh, xc)
    (xc != 0 && xk) && hk_set!(S, g, xc)
    ds == 1 && ai!(S, g, iFOOD(p, df), 1)
    ds == 2 && ai!(S, g, iBCF(p, dk, df), 1)
    return ok
end
function pb_pay_mask(S, C, g, p, hab, f)
    m = pay_sources(S, C, g, p, f, 0, MD_POWER); r = 0
    for b in 0:BOARD_CAP
        ((m >> b) & 1 == 1 && pb_any_playable(S, C, g, hab, 0, 0, f, 0, 0, b)) && (r |= 1 << b)
    end
    return r
end

const PB_DECLINED = -1; const PB_PLAYED = -2
function play_bird_from_power_k!(S, C, g, hab, fdisc, edisc)
    p = ctx_player(S, g)
    i = pc_find(S, g, K_ADD_BIRD_CARD)
    if i == 0
        anyp = false
        rqv_clear!(S, g)
        for c in 1:hand_len(S, g, p)
            if pb_card_ok(S, C, g, p, gi(S, g, iHAND(p, c)), hab, fdisc, edisc)
                anyp = true
                c - 1 < 40 && rqv_add!(S, g, A_HAND + c - 1)
            end
        end
        anyp || return PB_DECLINED
        rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, K_ADD_BIRD_CARD, CT_HAND)
    end
    pc_isnothing(S, g, i) && return PB_DECLINED
    (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL) || return PB_DECLINED
    ci = pc_val(S, g, i)
    ip = pc_find(S, g, K_PLACED_BIRD)
    if ip == 0
        (ci < 0 || ci >= hand_len(S, g, p)) && return PB_DECLINED
        card = gi(S, g, iHAND(p, ci + 1))
        fc = pb_cost(C, card, fdisc)
        h = hab
        if h == 0
            hi = pc_find(S, g, K_ADD_BIRD_HAB)
            if hi == 0
                rqv_clear!(S, g); anyh = false
                for hh in 1:3
                    if pb_room_ok(S, C, g, p, card, hh, fc, edisc) || (hh == FOREST && pb_cass_ok(S, C, g, p, card, fc)) ||
                       pb_top_ok(S, C, g, p, card, hh)
                        rqv_add!(S, g, 114 + hh - 1); anyh = true
                    end
                end
                anyh || return PB_DECLINED
                return request_custom!(S, g, K_ADD_BIRD_HAB, CT_HAB)
            end
            h = pc_val(S, g, hi)
        end
        (1 <= h <= 3) || return PB_DECLINED
        rj = 0
        if h == FOREST && ((CACHE_PAY_CHOICE && pc_find(S, g, K_REPLACE_Q) > 0) || pb_cass_ok(S, C, g, p, card, fc))
            ri = pc_find(S, g, K_REPLACE_Q)
            if ri == 0
                fm = 0
                for j in 1:n_birds(S, g, p)
                    gi(S, g, iBHAB(p, j)) == FOREST && (fm |= 1 << (j - 1))
                end
                return request_positions!(S, g, K_REPLACE_Q, CT_BOARD, fm, pb_room_ok(S, C, g, p, card, FOREST, fc, edisc))
            end
            if !pc_isnothing(S, g, ri)
                j = pc_val(S, g, ri) + 1
                (1 <= j <= n_birds(S, g, p) && gi(S, g, iBHAB(p, j)) == FOREST) || return PB_DECLINED
                rj = j
            end
        end
        tj = 0
        if pb_top_ok(S, C, g, p, card, h)
            ti = pc_find(S, g, K_PB_TOP)
            if ti == 0 && pb_room_ok(S, C, g, p, card, h, fc, edisc)
                si!(S, g, F_PF_HAB, h)
                return request_choice!(S, g, K_PB_TOP, CT_BINARY, 1, true)
            end
            if ti == 0 || !pc_isnothing(S, g, ti)
                bm = 0
                for j in 1:n_birds(S, g, p)
                    gi(S, g, iBHAB(p, j)) == h && (bm |= 1 << (j - 1))
                end
                bi = pc_find(S, g, K_PB_TOP_BIRD)
                if bi == 0
                    si!(S, g, F_PF_HAB, h)
                    return request_positions!(S, g, K_PB_TOP_BIRD, CT_BOARD, bm, false)
                end
                tj = pc_val(S, g, bi) + 1
                (1 <= tj <= n_birds(S, g, p) && (bm >> (tj - 1)) & 1 == 1) || (tj = trailing_zeros(bm) + 1)
            end
        end
        if tj > 0
            hand_remove!(S, g, p, ci + 1)
            cover_bird!(S, g, p, card, tj)
            gi(S, g, F_REC_K) == tj && si!(S, g, F_REC_K, 0)
            pc_set_internal!(S, g, K_PLACED_BIRD, T_BIRD, 100 * p + tj)
        elseif rj > 0
            pb_pay_k!(S, C, g, p, fc, FOREST) == R_CHOICE && return R_CHOICE
            hand_remove!(S, g, p, ci + 1)
            cass_replace!(S, C, g, p, card, rj)
            pc_set_internal!(S, g, K_PLACED_BIRD, T_BIRD, 100 * p + rj)
        else
            slot = cols_used(S, g, p, h)
            slot >= 5 && return PB_DECLINED
            side = side_at(C, card, slot)
            if SIDE_CHOICE && side == 1
                si = pc_find(S, g, K_ADD_BIRD_SIDE)
                si == 0 && return request_choice!(S, g, K_ADD_BIRD_SIDE, CT_BINARY, 1, true)
                pc_isnothing(S, g, si) && (side = 0)
            end
            ec = max(0, egg_cost(slot) - edisc)
            ei = pc_find(S, g, K_EGGS_PAID)
            paid = ei == 0 ? 0 : pc_val(S, g, ei)
            for _ in 1:2
                paid < ec || break
                m = 0
                for j in 1:n_birds(S, g, p)
                    gi(S, g, iBEGG(p, j)) > 0 && (m |= 1 << (j - 1))
                end
                m == 0 && return PB_DECLINED
                key = K_ADD_BIRD_EGG0 + paid
                ki = pc_find(S, g, key)
                if ki == 0
                    rqv_clear!(S, g)
                    for j in 1:n_birds(S, g, p)
                        (m >> (j - 1)) & 1 == 1 && rqv_add!(S, g, A_BOARD + j - 1)
                    end
                    return request_custom!(S, g, key, CT_BOARD)
                end
                pc_isnothing(S, g, ki) && return PB_DECLINED
                j = pc_val(S, g, ki) + 1
                if 1 <= j <= n_birds(S, g, p) && gi(S, g, iBEGG(p, j)) > 0
                    ai!(S, g, iBEGG(p, j), -1)
                else
                    ai!(S, g, iBEGG(p, trailing_zeros(m) + 1), -1)
                end
                paid += 1
                pc_set_internal!(S, g, K_EGGS_PAID, T_INT, paid)
            end
            cr = cv(C, card, C_CARDRODENT) == 1 && !(FANPACKS && fdisc == PB_FREE) ? rodent_credit(S, C, g, p, card) : 0
            id1 = 0; id2 = 0; id3 = 0
            for r in 1:min(cr, 3)
                key = K_RODENT_CARD_1 + r - 1
                ki = pc_find(S, g, key)
                if ki == 0
                    hm = 0
                    for c in 1:min(hand_len(S, g, p), 40)
                        hc = gi(S, g, iHAND(p, c))
                        (c != ci + 1 && hc != id1 && hc != id2) && (hm |= 1 << (c - 1))
                    end
                    return request_positions!(S, g, key, CT_HAND, hm, pb_can_afford(S, C, g, p, fc, 0, r - 1))
                end
                pc_isnothing(S, g, ki) && break
                v = pc_val(S, g, ki) + 1
                hc = (1 <= v <= hand_len(S, g, p)) ? gi(S, g, iHAND(p, v)) : 0
                (hc == card || hc == id1 || hc == id2) && (hc = 0)
                r == 1 ? (id1 = hc) : r == 2 ? (id2 = hc) : (id3 = hc)
            end
            nt = (id1 != 0) + (id2 != 0) + (id3 != 0)
            pb_pay_k!(S, C, g, p, (fc[1], fc[2], fc[3], fc[4], max(0, fc[5] - nt), fc[6], fc[7], fc[8]), h) == R_CHOICE && return R_CHOICE
            hand_remove!(S, g, p, ci + 1)
            for hc in (id1, id2, id3)
                hc == 0 && continue
                for c in 1:hand_len(S, g, p)
                    if gi(S, g, iHAND(p, c)) == hc
                        hand_remove!(S, g, p, c); break
                    end
                end
            end
            n = place_bird!(S, C, g, p, card, h, slot, side)
            n == 0 && return R_FAIL
            note_turn_event!(S, g, PT_PREDATOR + h)
            if nt > 0
                ai!(S, g, iBTUCK(p, n), nt)
                pred_note!(S, g, p)
            end
            pc_set_internal!(S, g, K_PLACED_BIRD, T_BIRD, 100 * p + n)
        end
        FANPACKS && fan_note_play!(S, C, g, p, card)
        si!(S, g, F_PF_HAB, 0)
        ip = pc_find(S, g, K_PLACED_BIRD)
    end
    b = pc_val(S, g, ip) % 100
    bc = bird_card(S, g, p, b)
    if cv(C, bc, C_COLOR) == COL_WHITE && cv(C, bc, C_POW) == 1 && pc_find(S, g, K_WHITE_DONE) == 0
        si!(S, g, F_DLG_K, b); si!(S, g, F_DLG_PFX, PFX_WHITE)
        return R_DELEGATE
    end
    return PB_PLAYED
end

include("powers_base.jl")
include("powers_european.jl")
include("powers_oceania.jl")
include("powers_asia.jl")
if FANPACKS
    include("powers_promo.jl")
else
    fan_power_body!(S, C, g, card) = R_NOTPORTED
    fan_start_need(S, C, g, c) = -1
    fan_start_no_key(c) = (0, false)
end
