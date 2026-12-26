const KEYS_BASE = ("tuck_index", "keep_bonus", "_drawn_bonus_cards", "lay_ground_egg", "ground_bird", "bowl_bird_egg",
    "food_choice", "activate_power", "egg_done", "opp_1_egg_done", "opp_2_egg_done",
    "ground_egg", "opp_1_ground_egg", "opp_2_ground_egg", "bowl_egg", "opp_1_bowl_egg", "opp_2_bowl_egg",
    "cavity_egg", "opp_1_cavity_egg", "opp_2_cavity_egg", "additional_egg_done", "additional_ground_egg",
    "additional_bowl_egg", "additional_cavity_egg",
    "redstart_reset", "redstart_die", "redstart_food", "inv_feeder_reset", "inv_feeder_die", "inv_feeder_food",
    "indigo_food", "indigo_die", "food_from_feeder", "grosbeak_die", "tanager_die",
    "start_player", "my_food", "opp_1_food", "opp_2_food",
    "my_die_select_die", "opp_1_die_select_die", "opp_2_die_select_die", "target_habitat",
    "draw_card_1", "draw_card_2", "fewest_birds_1_reset", "fewest_birds_1_die", "fewest_birds_1_food",
    "fewest_birds_2_reset", "fewest_birds_2_die", "fewest_birds_2_food", "discard_food", "gain_food",
    "_pool", "p1_pick", "_p1_applied", "opp_pick", "_opp_applied",
    "substitute_rodent_1", "substitute_rodent_2", "substitute_rodent_3",
    "card_to_tuck_1", "card_to_tuck_2", "card_to_tuck_3",
    "_audouin_drawn", "cavity_bird_egg", "vulture_die", "vulture_food", "magpie_die", "magpie_food",
    "_gained_0", "_gained_1", "_gained_2", "_drew_1", "_drew_2", "_fewest_done_1", "_fewest_done_2",
    "opp_draw_src_1", "my_feeder_reset", "opp_1_feeder_reset", "opp_2_feeder_reset")
const K_TUCK_INDEX = KB_BASE + 1; const K_KEEP_BONUS = KB_BASE + 2; const K_DRAWN_BONUS = KB_BASE + 3
const K_LAY_GROUND_EGG = KB_BASE + 4; const K_GROUND_BIRD = KB_BASE + 5; const K_BOWL_BIRD_EGG = KB_BASE + 6
const K_FOOD_CHOICE = KB_BASE + 7; const K_ACTIVATE_POWER = KB_BASE + 8
const K_EGG_DONE = KB_BASE + 9
const K_GROUND_EGG = KB_BASE + 12; const K_BOWL_EGG = KB_BASE + 15; const K_CAVITY_EGG = KB_BASE + 18
const K_ADD_EGG_DONE = KB_BASE + 21
const K_ADD_GROUND_EGG = KB_BASE + 22; const K_ADD_BOWL_EGG = KB_BASE + 23; const K_ADD_CAVITY_EGG = KB_BASE + 24
const K_REDSTART = KB_BASE + 25; const K_INV_FEEDER = KB_BASE + 28
const K_INDIGO_FOOD = KB_BASE + 31; const K_INDIGO_DIE = KB_BASE + 32; const K_FOOD_FROM_FEEDER = KB_BASE + 33
const K_GROSBEAK_DIE = KB_BASE + 34; const K_TANAGER_DIE = KB_BASE + 35
const K_START_PLAYER = KB_BASE + 36; const K_MY_FOOD = KB_BASE + 37; const K_MY_DIE = KB_BASE + 40
const K_TARGET_HAB = KB_BASE + 43; const K_DRAW_CARD_1 = KB_BASE + 44
const K_FEWEST_1 = KB_BASE + 46
const K_DISCARD_FOOD = KB_BASE + 52; const K_GAIN_FOOD_B = KB_BASE + 53
const K_POOL = KB_BASE + 54; const K_P1_PICK = KB_BASE + 55; const K_P1_APPLIED = KB_BASE + 56
const K_OPP_PICK = KB_BASE + 57; const K_OPP_APPLIED = KB_BASE + 58
const K_SUBST_RODENT_1 = KB_BASE + 59; const K_CARD_TO_TUCK_1 = KB_BASE + 62
const K_AUDOUIN_DRAWN = KB_BASE + 65; const K_CAVITY_BIRD_EGG = KB_BASE + 66
const K_VULTURE_DIE = KB_BASE + 67; const K_MAGPIE_DIE = KB_BASE + 69
const K_GAINED_0 = KB_BASE + 71
const K_DREW_1 = KB_BASE + 74; const K_FEWEST_DONE_1 = KB_BASE + 76
const K_OPP_DRAW_SRC = KB_BASE + 78
const K_MY_RESET = KB_BASE + 79

const FD_INV = 1; const FD_SEED = 2; const FD_FISH = 3; const FD_FRUIT = 4; const FD_RODENT = 5

function power_base!(S, C, g, card)
    card == 166 && return pw_draw_cards!(S, C, g, 1)
    card == 63 && return pw_draw_cards!(S, C, g, 2)
    (card == 59 || card == 172 || card == 174 || card == 219) && return pw_lay_eggs_on_this!(S, C, g, 1)
    (card == 62 || card == 156 || card == 171 || card == 200 || card == 245) && return pw_cache_food!(S, C, g, FD_SEED)
    (card == 2 || card == 43 || card == 75 || card == 198 || card == 203 || card == 231) &&
        return pw_gain_food_feeder_may_cache!(S, C, g, FD_SEED)
    card == 67 && return pw_tuck_from_hand_gain_food!(S, C, g, FD_FRUIT)
    (card == 97 || card == 189) && return pw_tuck_from_hand_gain_food!(S, C, g, FD_SEED)
    card == 238 && return pw_tuck_from_hand_gain_food!(S, C, g, FD_INV)
    (card == 50 || card == 57 || card == 83 || card == 98 || card == 207 || card == 260) &&
        return pw_tuck_from_hand_may_lay_egg!(S, C, g)
    (card == 5 || card == 11 || card == 23 || card == 151 || card == 192 || card == 208 || card == 234 || card == 239 ||
     card == 261) && return pw_tuck_from_hand_draw!(S, C, g)
    (card == 6 || card == 37 || card == 125) && return pw_discard_egg_from_other_gain_food!(S, C, g, 1)
    (card == 71 || card == 91) && return pw_discard_egg_from_other_gain_food!(S, C, g, 2)
    (card == 8 || card == 22 || card == 51 || card == 56 || card == 106 || card == 124 || card == 167) &&
        return pw_roll_outside_cache_if_match!(S, C, g, FD_RODENT)
    (card == 14 || card == 30 || card == 87 || card == 223 || card == 247 || card == 252) &&
        return pw_roll_outside_cache_if_match!(S, C, g, FD_FISH)
    (card == 12 || card == 99) && return pw_discard_food_tuck_from_deck!(S, C, g, FD_FISH, 2)
    (card == 34 || card == 60 || card == 215) && return pw_discard_food_tuck_from_deck!(S, C, g, FD_SEED, 2)
    (card == 19 || card == 66 || card == 73 || card == 130) && return pw_bairds_sparrow!(S, C, g)
    card == 18 && return pw_audouins_gull!(S, C, g)
    card == 16 && return pw_lay_egg_on_nest_type!(S, C, g, NEST_CAVITY)
    card == 176 && return pw_take_all_from_feeder!(S, C, g, FD_INV)
    card == 20 && return pw_take_all_from_feeder!(S, C, g, FD_FISH)
    (card == 17 || card == 26 || card == 58 || card == 65 || card == 68 || card == 70 || card == 139 || card == 158 ||
     card == 183 || card == 201 || card == 210 || card == 226 || card == 229 || card == 250 || card == 256) &&
        return pw_draw_2_bonus_keep_1!(S, C, g)
    (card == 131 || card == 180) && return pw_copy_brown!(S, C, g)
    (card == 21 || card == 36) && return pw_all_players_gain_food!(S, C, g, FD_FRUIT)
    (card == 105 || card == 220) && return pw_all_players_gain_food!(S, C, g, FD_INV)
    card == 182 && return pw_all_players_gain_food!(S, C, g, FD_FISH)
    card == 194 && return pw_all_players_gain_food!(S, C, g, FD_SEED)
    (card == 61 || card == 181 || card == 191 || card == 227 || card == 253) && return pw_all_players_draw!(S, C, g)
    (card == 44 || card == 184 || card == 257) && return pw_gain_supply!(S, C, g, FD_INV, 1)
    card == 39 && return pw_draw_cards!(S, C, g, 2)
    card == 175 && return pw_gain_supply!(S, C, g, FD_FRUIT, 1)
    card == 228 && return pw_gain_supply!(S, C, g, FD_SEED, 1)
    card == 7 && return pw_gain_supply!(S, C, g, FD_SEED, 3)
    card == 53 && return pw_gain_supply!(S, C, g, FD_FISH, 3)
    (card == 24 || card == 95 || card == 179 || card == 205 || card == 206 || card == 232) &&
        return pw_look_at_deck_tuck_if_small!(S, C, g, 75)
    (card == 129 || card == 136 || card == 186) && return pw_look_at_deck_tuck_if_small!(S, C, g, 100)
    card == 140 && return pw_look_at_deck_tuck_if_small!(S, C, g, 50)
    card == 47 && return pw_lay_egg_on_nest_type!(S, C, g, NEST_GROUND)
    card == 154 && return pw_lay_egg_on_nest_type!(S, C, g, NEST_PLATFORM)
    card == 218 && return pw_lay_egg_on_nest_type!(S, C, g, NEST_BOWL)
    card == 49 && return pw_brant!(S, C, g)
    card == 193 && return pw_pygmy_nuthatch!(S, C, g)
    card == 249 && return pw_white_throated_swift!(S, C, g)
    card == 240 && return pw_all_lay_nest_choice!(S, C, g, NEST_GROUND, K_GROUND_EGG, K_ADD_GROUND_EGG, true, true)
    card == 159 && return pw_all_lay_nest_choice!(S, C, g, NEST_BOWL, K_BOWL_EGG, K_ADD_BOWL_EGG, true, true)
    card == 188 && return pw_all_lay_nest_choice!(S, C, g, NEST_CAVITY, K_CAVITY_EGG, K_ADD_CAVITY_EGG, true, true)
    card == 10 && return pw_feeder_gain_result!(S, C, g, K_REDSTART, 0)
    card == 133 && return pw_feeder_gain_result!(S, C, g, K_INV_FEEDER, FD_INV)
    card == 155 && return pw_two_food_from_feeder!(S, C, g, FD_INV, FD_FRUIT, K_INDIGO_FOOD, K_INDIGO_DIE, true)
    card == 209 && return pw_two_food_from_feeder!(S, C, g, FD_SEED, FD_FRUIT, K_FOOD_FROM_FEEDER, K_GROSBEAK_DIE, false)
    card == 241 && return pw_two_food_from_feeder!(S, C, g, FD_INV, FD_FRUIT, K_FOOD_FROM_FEEDER, K_TANAGER_DIE, false)
    (card == 15 || card == 212) && return pw_each_player_gains_die!(S, C, g)
    (card == 28 || card == 42 || card == 72 || card == 89 || card == 161 || card == 225 || card == 246 || card == 259) &&
        return pw_move_if_rightmost!(S, C, g)
    card == 148 && return pw_hooded_merganser!(S, C, g)
    (card == 4 || card == 86) && return pw_fewest_birds_draw!(S, C, g, WETLAND)
    card == 146 && return pw_fewest_birds_gain_die!(S, C, g, FOREST)
    card == 141 && return pw_green_heron!(S, C, g)
    (card == 127 || card == 157) && return pw_franklins_gull!(S, C, g)
    (card == 100 || card == 202 || card == 211 || card == 236) && return pw_play_additional_bird!(S, C, g, FOREST)
    (card == 102 || card == 170 || card == 216) && return pw_play_additional_bird!(S, C, g, GRASSLAND)
    (card == 132 || card == 135) && return pw_play_additional_bird!(S, C, g, WETLAND)
    card == 153 && return pw_play_additional_bird!(S, C, g, 0)
    card == 9 && return pw_american_oystercatcher!(S, C, g)
    card == 46 && return pw_bluethroat!(S, C, g)
    card == 48 && return pw_bonellis_eagle!(S, C, g)
    (card == 31 || card == 74 || card == 126) && return pw_draw_then_discard!(S, C, g, 1)
    (card == 94 || card == 187 || card == 199 || card == 213 || card == 255) && return pw_draw_then_discard!(S, C, g, 2)
    card == 3 && return pw_american_avocet!(S, C, g)
    (card == 52 || card == 54 || card == 258) && return pw_cowbird_bowl_nest!(S, C, g)
    card == 25 && return pw_barrows_goldeneye!(S, C, g)
    card == 27 && return pw_pink_gain_supply!(S, C, g, PT_PLAY_WETLAND, FD_FISH)
    card == 104 && return pw_pink_gain_supply!(S, C, g, PT_PLAY_FOREST, FD_INV)
    card == 150 && return pw_horned_lark!(S, C, g)
    card == 164 && return pw_loggerhead_shrike!(S, C, g)
    (card == 32 || card == 237) && return pw_vulture!(S, C, g, K_VULTURE_DIE)
    card == 35 && return pw_vulture!(S, C, g, K_MAGPIE_DIE)
    return R_NOTPORTED
end

function pw_draw_cards!(S, C, g, n)
    st, d = draw_tray_or_deck_k!(S, C, g, n)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function pw_lay_eggs_on_this!(S, C, g, n)
    r = opt_gain_k!(S, g, egg_room(S, C, g, ctx_player(S, g), ctx_bird(S, g))); r != 0 && return r
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, ctx_player(S, g), ctx_bird(S, g), n))
    return R_SUCCESS
end

function pw_cache_food!(S, C, g, f)
    r = opt_gain_k!(S, g); r != 0 && return r
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), f, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_gain_food_feeder_may_cache!(S, C, g, f)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    dice_with_food(S, g, f) == 0 && return R_SUCCESS
    answered, cache = binary_answer(S, g, K_CACHE_FOOD)
    answered || return request_choice!(S, g, K_CACHE_FOOD, CT_BINARY, 2, OPTIONAL_GAINS)
    (OPTIONAL_GAINS && pc_isnothing(S, g, pc_find(S, g, K_CACHE_FOOD))) && return R_SUCCESS
    m = dice_with_food(S, g, f)
    if count_ones(m) == 1
        take_die!(S, g, trailing_zeros(m) + 1)
    else
        i = pc_find(S, g, K_FEEDER_DIE_DIE)
        if i == 0
            rqv_clear!(S, g)
            for d in 1:gi(S, g, F_DICE_N)
                (m >> (d - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + d - 1)
            end
            return request_custom!(S, g, K_FEEDER_DIE_DIE, CT_DIE)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        di = pc_val(S, g, i) + 1
        (di < 1 || di > gi(S, g, F_DICE_N)) && return R_SUCCESS
        take_die!(S, g, di)
    end
    note_feeder_food!(S, g, p, f)
    if cache
        cache_food_on_bird!(S, g, p, k, f, 1)
    else
        gain_food_from_supply!(S, g, p, f, 1)
    end
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function tuck_from_hand_with_choice!(S, C, g, key)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, key)
    (i > 0 && !pc_isnothing(S, g, i) && pc_find(S, g, K_DONE_PFX + key) > 0) && return (0, true)
    hand_len(S, g, p) == 0 && return (0, false)
    if i > 0
        pc_isnothing(S, g, i) && return (0, false)
        pc_find(S, g, K_DONE_PFX + key) > 0 && return (0, true)
        h = pc_val(S, g, i) + 1
        if 1 <= h <= hand_len(S, g, p)
            tuck_from_hand!(S, g, p, k, h)
            pc_set_internal!(S, g, K_DONE_PFX + key, T_BOOL, 1)
            return (0, true)
        end
        return (0, false)
    end
    return (request_choice!(S, g, key, CT_HAND, hand_len(S, g, p), true), false)
end

function pw_tuck_from_hand_gain_food!(S, C, g, f)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    gain_food_from_supply!(S, g, ctx_player(S, g), f, 1)
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_tuck_from_hand_may_lay_egg!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    si!(S, g, F_RES_TUCK, 1)
    if gi(S, g, iBEGG(p, k)) < cv(C, bird_card(S, g, p, k), C_EGGLIM)
        answered, lay = binary_answer(S, g, K_LAY_EGG)
        answered || return request_binary!(S, g, K_LAY_EGG)
        lay && si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    end
    return R_SUCCESS
end

function pw_tuck_from_hand_draw!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    st, d = draw_tray_or_deck_k!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function pw_discard_egg_from_other_gain_food!(S, C, g, nfood)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    others = 0
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBEGG(p, j)) > 0 && j != k) && (others |= 1 << (j - 1))
    end
    ri0 = pc_find(S, g, K_EGG_REMOVED)
    (others == 0 && !(ri0 > 0 && pc_istrue(S, g, ri0))) && return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    i = pc_find(S, g, K_OTHER_BIRD_EGG)
    if i == 0
        rqv_clear!(S, g)
        for j in 1:n_birds(S, g, p)
            (others >> (j - 1)) & 1 == 1 && rqv_add!(S, g, A_BOARD + j - 1)
        end
        return request_custom!(S, g, K_OTHER_BIRD_EGG, CT_BOARD)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    ri = pc_find(S, g, K_EGG_REMOVED)
    if !(ri > 0 && pc_istrue(S, g, ri))
        j = pc_val(S, g, i) + 1
        (1 <= j <= n_birds(S, g, p)) || return R_SUCCESS
        (gi(S, g, iBEGG(p, j)) > 0 && j != k) || return R_SUCCESS
        ai!(S, g, iBEGG(p, j), -1)
        pc_set_internal!(S, g, K_EGG_REMOVED, T_BOOL, 1)
    end
    for n in 1:nfood
        key = k_food_i(n)
        pc_find(S, g, key) == 0 && return request_positions!(S, g, key, CT_FOOD, FOODS_ALL6, false)
    end
    nf = 0
    for n in 1:nfood
        fi = pc_find(S, g, k_food_i(n))
        if !pc_isnothing(S, g, fi)
            gain_food_from_supply!(S, g, p, pc_val(S, g, fi), 1); nf += 1
        end
    end
    si!(S, g, F_RES_FOOD, nf)
    return R_SUCCESS
end

function pw_bairds_sparrow!(S, C, g)
    st, l = lay_egg_with_choice_k!(S, C, g, K_EGG_BIRD, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_EGG, l)
    return R_SUCCESS
end

function pw_roll_outside_cache_if_match!(S, C, g, f)
    gi(S, g, F_DOUT_N) == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    n = gi(S, g, F_DOUT_N)
    n == 0 && return R_SUCCESS
    matches = 0
    for _ in 1:n
        face_has_food(roll_die!(S, g), f) && (matches += 1)
    end
    if matches > 0
        cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), f, 1)
        si!(S, g, F_RES_FOOD, 1)
        pred_hit!(S, g)
    end
    return R_SUCCESS
end

function pw_discard_food_tuck_from_deck!(S, C, g, f, n)
    p = ctx_player(S, g)
    food_avail(S, C, g, p, f) == 0 && return R_SUCCESS
    can_draw(S, g) || return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, ctx_bird(S, g))), 1, false)
    t = tuck_card_from_deck!(S, g, p, ctx_bird(S, g), n)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function pw_audouins_gull!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, K_AUDOUIN_DRAWN)
    if i == 0
        c1 = draw_from_deck!(S, g)
        c2 = c1 == 0 ? 0 : draw_from_deck!(S, g)
        if c2 == 0
            if c1 != 0
                hand_push!(S, g, p, c1); si!(S, g, F_RES_CARD, 1)
            end
            return R_SUCCESS
        end
        j = pc_set_list!(S, g, K_AUDOUIN_DRAWN, T_LCARD, 2; internal = true)
        si!(S, g, iPCL(j + 1), c1); si!(S, g, iPCL(j + 2), c2)
        i = pc_find(S, g, K_AUDOUIN_DRAWN)
    end
    ti = pc_find(S, g, K_TUCK_INDEX)
    (ti == 0 || pc_isnothing(S, g, ti)) && return request_choice!(S, g, K_TUCK_INDEX, CT_NUMERIC, 2, false)
    j = pc_val(S, g, i)
    ai!(S, g, iBTUCK(p, k), 1)
    hand_push!(S, g, p, gi(S, g, iPCL(j + (pc_val(S, g, ti) == 0 ? 2 : 1))))
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function pw_draw_then_discard!(S, C, g, n)
    p = ctx_player(S, g)
    st, d = draw_tray_or_deck_k!(S, C, g, n)
    st == R_CHOICE && return R_CHOICE
    d > 0 && ai!(S, g, iPDISC(p), 1)
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function pw_lay_egg_on_nest_type!(S, C, g, nest)
    p = ctx_player(S, g); tm = 0
    for j in 1:n_birds(S, g, p)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        (nt == nest || nt == NEST_WILD) && (tm |= 1 << (j - 1))
    end
    return lay_each_k!(S, C, g, tm)
end

function pw_take_all_from_feeder!(S, C, g, f)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    n = 0
    for _ in 1:count_ones(dice_with_food(S, g, f))
        m = dice_with_food(S, g, f)
        m == 0 && break
        take_die!(S, g, trailing_zeros(m) + 1)
        n += 1
    end
    if n > 0
        gain_food_from_supply!(S, g, ctx_player(S, g), f, n)
        note_feeder_food!(S, g, ctx_player(S, g), f)
    end
    return R_SUCCESS
end

function pw_draw_2_bonus_keep_1!(S, C, g)
    p = ctx_player(S, g)
    i = pc_find(S, g, K_DRAWN_BONUS)
    if i == 0
        nb = bonus_available(S, g)
        nb == 0 && return R_SUCCESS
        n = min(2, nb)
        if n == 1 && !OPTIONAL_START
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
            return R_SUCCESS
        end
        j = pc_set_list!(S, g, K_DRAWN_BONUS, T_LBONUS, n; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), draw_bonus_card!(S, g))
        end
        i = pc_find(S, g, K_DRAWN_BONUS)
    end
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    ki = pc_find(S, g, K_KEEP_BONUS)
    ki == 0 && return request_choice!(S, g, K_KEEP_BONUS, CT_NUMERIC, n, OPTIONAL_START)
    ch = keep_bonus_idx(S, g, ki, n)
    ch >= 0 && bonus_push!(S, g, p, gi(S, g, iPCL(j + ch + 1)))
    for m in 0:n-1
        m != ch && bdisc_push!(S, g, gi(S, g, iPCL(j + m + 1)))
    end
    return R_SUCCESS
end

function pw_copy_brown!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    own = bird_card(S, g, p, k); hab = gi(S, g, iBHAB(p, k))
    okm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        (gi(S, g, iBHAB(p, j)) == hab && cv(C, c, C_COLOR) == COL_BROWN && c != own && cv(C, c, C_POW) == 1 &&
         c != 131 && c != 180 && !is_cross_copy_id(c)) && (okm |= 1 << (j - 1))
    end
    okm == 0 && return R_SUCCESS
    i = pc_find(S, g, K_COPY_BIRD)
    i == 0 && return request_positions!(S, g, K_COPY_BIRD, CT_BOARD, okm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    t = pc_val(S, g, i) + 1
    (1 <= t <= n_birds(S, g, p)) || return R_SUCCESS
    tc = bird_card(S, g, p, t)
    (gi(S, g, iBHAB(p, t)) != hab || cv(C, tc, C_COLOR) != COL_BROWN || tc == own || tc == 131 || tc == 180 ||
     is_cross_copy_id(tc)) && return R_SUCCESS
    cv(C, tc, C_POW) == 1 || return R_SUCCESS
    si!(S, g, F_DLG_K, t); si!(S, g, F_DLG_PFX, PFX_COPY)
    return R_DELEGATE
end

function pink_should_trigger(S, g, trig)
    trig_match(S, g, trig) || return false
    return (gi(S, g, iPINKUSED(ctx_player(S, g))) >> (ctx_bird(S, g) - 1)) & 1 == 0
end

function pw_american_avocet!(S, C, g)
    pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    nground = 0; first_j = 0; okm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        if (nt == NEST_GROUND || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM) && j != k
            nground += 1; first_j == 0 && (first_j = j); okm |= 1 << (j - 1)
        end
    end
    nground == 0 && return R_SUCCESS
    if !OPTIONAL_GAINS
        if nground == 1
            lay_egg_on_bird!(S, C, g, p, first_j, 1)
            return R_SUCCESS
        end
        answered, yes = binary_answer(S, g, K_LAY_GROUND_EGG)
        answered || return request_binary!(S, g, K_LAY_GROUND_EGG)
        yes || return R_SUCCESS
    end
    i = pc_find(S, g, K_GROUND_BIRD)
    i == 0 && return request_positions!(S, g, K_GROUND_BIRD, CT_BOARD, okm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        if (nt == NEST_GROUND || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM) && j != k
            lay_egg_on_bird!(S, C, g, p, j, 1)
        end
    end
    return R_SUCCESS
end

function pw_cowbird_bowl_nest!(S, C, g)
    pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g)
    nbowl = 0; first_j = 0; okm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        if (nt == NEST_BOWL || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM)
            nbowl += 1; first_j == 0 && (first_j = j); okm |= 1 << (j - 1)
        end
    end
    nbowl == 0 && return R_SUCCESS
    if nbowl == 1 && !OPTIONAL_GAINS
        ai!(S, g, iBEGG(p, first_j), 1)
        return R_SUCCESS
    end
    i = pc_find(S, g, K_BOWL_BIRD_EGG)
    i == 0 && return request_positions!(S, g, K_BOWL_BIRD_EGG, CT_BOARD, okm, OPTIONAL_GAINS)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        ((nt == NEST_BOWL || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

@inline function cavity_target(S, C, g, p, j, k)
    c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
    return (nt == NEST_CAVITY || nt == NEST_WILD) && j != k && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM)
end
function pw_barrows_goldeneye!(S, C, g)
    pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    okm = 0
    for j in 1:n_birds(S, g, p)
        cavity_target(S, C, g, p, j, k) && (okm |= 1 << (j - 1))
    end
    okm == 0 && return R_SUCCESS
    i = pc_find(S, g, K_CAVITY_BIRD_EGG)
    i == 0 && return request_positions!(S, g, K_CAVITY_BIRD_EGG, CT_BOARD, okm, OPTIONAL_GAINS)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    (1 <= j <= n_birds(S, g, p) && cavity_target(S, C, g, p, j, k)) && ai!(S, g, iBEGG(p, j), 1)
    return R_SUCCESS
end

function pw_pink_gain_supply!(S, C, g, trig, f)
    pink_should_trigger(S, g, trig) || return R_NOTTRIG
    r = opt_gain_k!(S, g); r != 0 && return r
    gain_food_from_supply!(S, g, ctx_player(S, g), f, 1)
    return R_SUCCESS
end

function pw_horned_lark!(S, C, g)
    pink_should_trigger(S, g, PT_PLAY_GRASSLAND) || return R_NOTTRIG
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked && si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function pw_loggerhead_shrike!(S, C, g)
    pink_should_trigger(S, g, PT_RODENT) || return R_NOTTRIG
    r = opt_gain_k!(S, g); r != 0 && return r
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_RODENT, 1)
    return R_SUCCESS
end

function pw_vulture!(S, C, g, kdie)
    pink_should_trigger(S, g, PT_PREDATOR) || return R_NOTTRIG
    p = ctx_player(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    nd = gi(S, g, F_DICE_N)
    nd == 0 && return R_SUCCESS
    i = pc_find(S, g, kdie)
    if i == 0
        rqv_clear!(S, g)
        for d in 1:nd
            rqv_add!(S, g, A_FEEDER + d - 1)
        end
        OPTIONAL_GAINS && rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, kdie, CT_DIE)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    di = pc_val(S, g, i)
    (0 <= di < nd) || return R_SUCCESS
    face = gi(S, g, iDICE(di + 1))
    f = face_food1(face)
    if face_food2(face) != 0
        fi = pc_find(S, g, kdie + 1)
        if fi == 0
            rqv_clear!(S, g)
            rqv_add!(S, g, A_FOOD + face_food1(face) - 1); rqv_add!(S, g, A_FOOD + face_food2(face) - 1)
            return request_custom!(S, g, kdie + 1, CT_FOOD)
        end
        f = pc_val(S, g, fi)
    end
    take_die!(S, g, di + 1)
    ai!(S, g, iFOOD(p, f), 1)
    return R_SUCCESS
end

const GF_OK = 0; const GF_NOFOOD = -1; const GF_DECL = -2

@inline pc_eq1(S, g, i) = (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL) && pc_val(S, g, i) == 1

function nth_die(m, n)
    c = 0
    for d in 1:5
        if (m >> (d - 1)) & 1 == 1
            c += 1
            c == n && return d
        end
    end
    return 0
end

function gain_food_from_feeder_k!(S, C, g, kr, target, p = ctx_player(S, g), rp = 0, fmask = 0, dec = false)
    pc_find(S, g, K_DONE_PFX + kr + 1) > 0 && return GF_OK
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    gi(S, g, F_DICE_N) == 0 && return GF_NOFOOD
    feeder_reset_step_k!(S, C, g, kr, rp, false) == R_CHOICE && return R_CHOICE
    n = gi(S, g, F_DICE_N)
    elig = 0
    if target != 0
        elig = dice_with_food(S, g, target)
    elseif fmask != 0
        for d in 1:n
            face = gi(S, g, iDICE(d))
            ((fmask >> (face_food1(face) - 1)) & 1 == 1 || (face_food2(face) != 0 && (fmask >> (face_food2(face) - 1)) & 1 == 1)) &&
                (elig |= 1 << (d - 1))
        end
    else
        elig = (1 << n) - 1
    end
    elig == 0 && return GF_NOFOOD
    di = pc_find(S, g, kr + 1)
    if di == 0
        rqv_clear!(S, g)
        for d in 1:n
            (elig >> (d - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + d - 1)
        end
        dec && rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, kr + 1, CT_DIE, rp)
    end
    pc_isnothing(S, g, di) && return GF_DECL
    d = pc_val(S, g, di) + 1
    (d < 1 || d > n) && return GF_NOFOOD
    face = gi(S, g, iDICE(d))
    f = face_food1(face)
    if face_food2(face) != 0
        f1in = fmask == 0 || (fmask >> (face_food1(face) - 1)) & 1 == 1
        f2in = fmask == 0 || (fmask >> (face_food2(face) - 1)) & 1 == 1
        if target != 0
            f = target
        elseif f1in != f2in
            f = f1in ? face_food1(face) : face_food2(face)
        else
            fi = pc_find(S, g, kr + 2)
            if fi == 0
                rqv_clear!(S, g); rqv_add!(S, g, A_FOOD + face_food1(face) - 1); rqv_add!(S, g, A_FOOD + face_food2(face) - 1)
                return request_custom!(S, g, kr + 2, CT_FOOD, rp)
            end
            f = pc_val(S, g, fi)
        end
    end
    take_die!(S, g, d)
    ai!(S, g, iFOOD(p, f), 1); ai!(S, g, iFGT(f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    note_feeder_food!(S, g, p, f)
    pc_set_internal!(S, g, K_DONE_PFX + kr + 1, T_FOOD, f)
    return GF_OK
end

function take_die_for_food_k!(S, C, g, f, kd, player)
    m = dice_with_food(S, g, f)
    m == 0 && return GF_NOFOOD
    if count_ones(m) == 1
        take_die!(S, g, trailing_zeros(m) + 1)
        note_feeder_food!(S, g, player == 0 ? ctx_player(S, g) : player, f)
        return GF_OK
    end
    i = pc_find(S, g, kd)
    if i == 0
        rqv_clear!(S, g)
        for d in 1:gi(S, g, F_DICE_N)
            (m >> (d - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + d - 1)
        end
        return request_custom!(S, g, kd, CT_DIE, player)
    end
    pc_isnothing(S, g, i) && return GF_DECL
    d = pc_val(S, g, i) + 1
    (d < 1 || d > gi(S, g, F_DICE_N)) && return GF_NOFOOD
    take_die!(S, g, d)
    note_feeder_food!(S, g, player == 0 ? ctx_player(S, g) : player, f)
    return GF_OK
end

function pick_die_k!(S, g, key, f, player = 0)
    m = dice_with_food(S, g, f)
    m == 0 && return (0, 0)
    km = 0; seen = 0
    for d in 1:gi(S, g, F_DICE_N)
        b = 1 << gi(S, g, iDICE(d))
        ((m >> (d - 1)) & 1 == 1 && seen & b == 0) || continue
        seen |= b; km |= 1 << (d - 1)
    end
    count_ones(km) == 1 && return (0, trailing_zeros(m) + 1)
    i = pc_find(S, g, key)
    if i == 0
        rqv_clear!(S, g)
        for d in 1:gi(S, g, F_DICE_N)
            (km >> (d - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + d - 1)
        end
        return (request_custom!(S, g, key, CT_DIE, player), 0)
    end
    v = pc_val(S, g, i)
    return (0, (0 <= v < 5 && (km >> v) & 1 == 1) ? v + 1 : trailing_zeros(m) + 1)
end

function select_and_take_k!(S, C, g, f, key)
    p = ctx_player(S, g)
    m = dice_with_food(S, g, f)
    m == 0 && return GF_NOFOOD
    if count_ones(m) == 1
        take_die!(S, g, trailing_zeros(m) + 1); ai!(S, g, iFOOD(p, f), 1)
        FANPACKS && fan_gain!(S, g, p, f)
        note_feeder_food!(S, g, p, f)
        return GF_OK
    end
    i = pc_find(S, g, key)
    i == 0 && return request_choice!(S, g, key, CT_NUMERIC, count_ones(m), true)
    pc_isnothing(S, g, i) && return GF_DECL
    ci = pc_val(S, g, i) + 1
    if 1 <= ci <= count_ones(m)
        take_die!(S, g, nth_die(m, ci)); ai!(S, g, iFOOD(p, f), 1)
        FANPACKS && fan_gain!(S, g, p, f)
        note_feeder_food!(S, g, p, f)
        return GF_OK
    end
    return GF_NOFOOD
end

@inline function nest_ok(S, C, g, q, j, nest)
    c = bird_card(S, g, q, j); nt = cv(C, c, C_NEST)
    return (nt == nest || nt == NEST_WILD) && gi(S, g, iBEGG(q, j)) < cv(C, c, C_EGGLIM)
end

function pw_all_players_gain_food!(S, C, g, f)
    answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
    answered || return request_binary!(S, g, K_ACTIVATE_COOP)
    act || return R_SUCCESS
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, f), 1); take && ai!(S, g, iFOOD(opp(p), f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_all_players_draw!(S, C, g)
    can_draw(S, g) || return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
    answered || return request_binary!(S, g, K_ACTIVATE_COOP)
    act || return R_SUCCESS
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p), cards_available(S, g) > 1); st == R_CHOICE && return R_CHOICE
    for t in 1:2
        q = t == 1 ? p : opp(p)
        (q == p || take) || continue
        c = draw_from_deck!(S, g)
        c != 0 && hand_push!(S, g, q, c)
    end
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function pw_gain_supply!(S, C, g, f, n)
    gain_food_from_supply!(S, g, ctx_player(S, g), f, n)
    si!(S, g, F_RES_FOOD, n)
    return R_SUCCESS
end

function pw_look_at_deck_tuck_if_small!(S, C, g, mx)
    can_draw(S, g) || return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    c = draw_from_deck!(S, g)
    c == 0 && return R_SUCCESS
    if wing_lt(C, c, mx)
        ai!(S, g, iBTUCK(ctx_player(S, g), ctx_bird(S, g)), 1)
        si!(S, g, F_RES_TUCK, 1)
        pred_hit!(S, g)
    else
        disc_push!(S, g, c)
    end
    return R_SUCCESS
end

function pw_brant!(S, C, g)
    p = ctx_player(S, g)
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        if c != 0
            hand_push!(S, g, p, c); si!(S, g, iTRAY(i), 0)
            hk_set!(S, g, c)
        end
    end
    return R_SUCCESS
end

function pw_pygmy_nuthatch!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    i = pc_find(S, g, K_FOOD_CHOICE)
    i == 0 && return request_positions!(S, g, K_FOOD_CHOICE, CT_FOOD, 0b11, true)
    if !pc_isnothing(S, g, i)
        gain_food_from_supply!(S, g, ctx_player(S, g), pc_val(S, g, i), 1)
        si!(S, g, F_RES_FOOD, 1)
    end
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function pw_white_throated_swift!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    r = pw_bairds_sparrow!(S, C, g)
    r == R_SUCCESS && si!(S, g, F_RES_TUCK, 1)
    return r
end

function pw_all_lay_nest_choice!(S, C, g, nest, kb, kadd, route_opp, check_first)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
    if !answered
        any_ok = false
        for q in 1:2, j in 1:n_birds(S, g, q)
            nest_ok(S, C, g, q, j, nest) && (any_ok = true)
        end
        any_ok || return R_SUCCESS
        return request_binary!(S, g, K_ACTIVATE_COOP)
    end
    act || return R_SUCCESS
    tot = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        kdone = q == p ? K_EGG_DONE : K_EGG_DONE + q
        kch = q == p ? kb : kb + q
        di = pc_find(S, g, kdone)
        if di > 0 && pc_istrue(S, g, di)
            tot += 1; continue
        end
        okm = 0
        for j in 1:n_birds(S, g, q)
            nest_ok(S, C, g, q, j, nest) && (okm |= 1 << (j - 1))
        end
        if okm == 0
            pc_set!(S, g, kdone, T_BOOL, 1)
            continue
        end
        ci = pc_find(S, g, kch)
        if ci > 0
            if !pc_isnothing(S, g, ci)
                j = pc_val(S, g, ci) + 1
                if 1 <= j <= n_birds(S, g, q) && nest_ok(S, C, g, q, j, nest)
                    ai!(S, g, iBEGG(q, j), 1); tot += 1
                end
            end
            pc_set!(S, g, kdone, T_BOOL, 1)
            continue
        end
        return request_positions!(S, g, kch, CT_BOARD, okm, true, (route_opp && q != p) ? q : 0)
    end
    ad = pc_find(S, g, K_ADD_EGG_DONE)
    if ad > 0 && pc_istrue(S, g, ad)
        si!(S, g, F_RES_EGG, tot); return R_SUCCESS
    end
    fi = pc_find(S, g, kb)
    fst = (fi == 0 || pc_isnothing(S, g, fi)) ? 0 : pc_val(S, g, fi) + 1
    any_add = false
    addm = 0
    for j in 1:n_birds(S, g, p)
        (nest_ok(S, C, g, p, j, nest) && j != fst) && (any_add = true)
        (nest_ok(S, C, g, p, j, nest) && (!check_first || j != fst)) && (addm |= 1 << (j - 1))
    end
    if !any_add
        pc_set!(S, g, K_ADD_EGG_DONE, T_BOOL, 1)
        si!(S, g, F_RES_EGG, tot)
        return R_SUCCESS
    end
    xi = pc_find(S, g, kadd)
    if xi > 0
        if !pc_isnothing(S, g, xi)
            j = pc_val(S, g, xi) + 1
            if 1 <= j <= n_birds(S, g, p) && nest_ok(S, C, g, p, j, nest) && (!check_first || j != fst)
                ai!(S, g, iBEGG(p, j), 1); tot += 1
            end
        end
        pc_set!(S, g, K_ADD_EGG_DONE, T_BOOL, 1)
        si!(S, g, F_RES_EGG, tot)
        return R_SUCCESS
    end
    return request_positions!(S, g, kadd, CT_BOARD, addm, true)
end

function pw_feeder_gain_result!(S, C, g, kr, target)
    st = gain_food_from_feeder_k!(S, C, g, kr, target)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_two_food_from_feeder!(S, C, g, f1, f2, kfood, kdie, roll_empty)
    (roll_empty && gi(S, g, F_DICE_N) == 0) && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    h1 = dice_with_food(S, g, f1) != 0; h2 = dice_with_food(S, g, f2) != 0
    (h1 || h2) || return R_SUCCESS
    f = 0
    if h1 != h2
        f = h1 ? f1 : f2
    else
        i = pc_find(S, g, kfood)
        i == 0 && return request_positions!(S, g, kfood, CT_FOOD, (1 << (f1 - 1)) | (1 << (f2 - 1)), true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    end
    st = select_and_take_k!(S, C, g, f, kdie)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_each_player_gains_die!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
    answered || return request_binary!(S, g, K_ACTIVATE_COOP)
    act || return R_SUCCESS
    spi = pc_find(S, g, K_START_PLAYER)
    spi == 0 && return request_binary!(S, g, K_START_PLAYER)
    self_first = pc_istrue(S, g, spi)
    for t in 1:2
        is_self = (t == 1) == self_first
        pl = is_self ? p : q
        kg = K_GAINED_0 + (is_self ? 0 : q)
        pc_find(S, g, kg) > 0 && continue
        gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
        gi(S, g, F_DICE_N) == 0 && continue
        feeder_reset_step_k!(S, C, g, K_MY_RESET + (is_self ? 0 : q), is_self ? 0 : q) == R_CHOICE && return R_CHOICE
        avail = 0
        for d in 1:gi(S, g, F_DICE_N)
            face = gi(S, g, iDICE(d))
            avail |= 1 << (face_food1(face) - 1)
            face_food2(face) != 0 && (avail |= 1 << (face_food2(face) - 1))
        end
        avail == 0 && continue
        kf = is_self ? K_MY_FOOD : K_MY_FOOD + q
        f = 0
        if count_ones(avail) == 1 && (is_self || !OPTIONAL_OTHER)
            f = trailing_zeros(avail) + 1
        else
            i = pc_find(S, g, kf)
            if i == 0
                is_self && return request_positions!(S, g, kf, CT_FOOD, avail, true)
                return request_positions!(S, g, kf, CT_FOOD, avail, OPTIONAL_OTHER, q)
            end
            f = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
        end
        if f != 0
            st = take_die_for_food_k!(S, C, g, f, is_self ? K_MY_DIE : K_MY_DIE + q, is_self ? 0 : q)
            st == R_CHOICE && return R_CHOICE
            st == GF_OK && ai!(S, g, iFOOD(pl, f), 1)
            (FANPACKS && st == GF_OK) && fan_gain!(S, g, pl, f)
        end
        pc_set_internal!(S, g, kg, T_BOOL, 1)
    end
    return R_SUCCESS
end

function pw_move_if_rightmost!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    hab = gi(S, g, iBHAB(p, k))
    n = 0; mc = -1
    for j in 1:n_birds(S, g, p)
        if gi(S, g, iBHAB(p, j)) == hab
            n += 1; mc = max(mc, gi(S, g, iBCOL(p, j)))
        end
    end
    n == 0 && return R_SUCCESS
    gi(S, g, iBCOL(p, k)) != mc && return R_SUCCESS
    i = pc_find(S, g, K_TARGET_HAB)
    if i > 0
        pc_isnothing(S, g, i) && return R_SUCCESS
        t = pc_val(S, g, i)
        if pc_tag(S, g, i) == T_HAB && t != hab && 1 <= t <= 3
            col = cols_used(S, g, p, t)
            col + 1 + gi(S, g, iBSIDE(p, k)) > 5 && return R_SUCCESS
            si!(S, g, iBCOL(p, k), col); si!(S, g, iBHAB(p, k), t)
            return R_SUCCESS
        end
    end
    hm = 0
    for h in 1:3
        (h != hab && cols_used(S, g, p, h) + 1 + gi(S, g, iBSIDE(p, k)) <= 5) && (hm |= 1 << (h - 1))
    end
    hm == 0 && return R_SUCCESS
    rqv_clear!(S, g)
    for h in 1:3
        (hm >> (h - 1)) & 1 == 1 && rqv_add!(S, g, 113 + h)
    end
    rqv_add!(S, g, A_DECLINE)
    return request_custom!(S, g, K_TARGET_HAB, CT_HAB)
end

@inline is_copy_power_id(c) = c == 131 || c == 180 || c == 348 || c == 350 || c == 372

function pw_hooded_merganser!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    own = bird_card(S, g, p, k); hab = gi(S, g, iBHAB(p, k))
    okm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        (gi(S, g, iBHAB(p, j)) == hab && cv(C, c, C_PRED) == 1 && c != own && cv(C, c, C_POW) == 1 &&
         cv(C, c, C_COLOR) == COL_BROWN && !is_copy_power_id(c)) && (okm |= 1 << (j - 1))
    end
    okm == 0 && return R_SUCCESS
    i = pc_find(S, g, K_REPEAT_BIRD)
    i == 0 && return request_positions!(S, g, K_REPEAT_BIRD, CT_BOARD, okm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    t = pc_val(S, g, i) + 1
    (1 <= t <= n_birds(S, g, p)) || return R_SUCCESS
    tc = bird_card(S, g, p, t)
    (gi(S, g, iBHAB(p, t)) != hab || cv(C, tc, C_PRED) != 1 || tc == own || cv(C, tc, C_COLOR) != COL_BROWN) && return R_SUCCESS
    cv(C, tc, C_POW) == 1 || return R_SUCCESS
    si!(S, g, F_DLG_K, t); si!(S, g, F_DLG_PFX, PFX_REPEAT)
    return R_DELEGATE
end

function pw_fewest_birds_draw!(S, C, g, h)
    i = pc_find(S, g, K_ACTIVATE_POWER)
    (i == 0 && !any_source(S, g)) && return R_SUCCESS
    i == 0 && return request_choice!(S, g, K_ACTIVATE_POWER, CT_BINARY, 2, true)
    pc_eq1(S, g, i) || return R_SUCCESS
    p = ctx_player(S, g)
    c1 = birds_in_hab(S, g, 1, h); c2 = birds_in_hab(S, g, 2, h); mn = min(c1, c2)
    nd = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        (q == 1 ? c1 : c2) == mn || continue
        st, d = draw_tray_or_deck_k!(S, C, g, 1, q, q == p ? 0 : q, q == p ? K_DRAW_SRC_1 : K_OPP_DRAW_SRC, OPTIONAL_OTHER && q != p)
        st == R_CHOICE && return R_CHOICE
        nd += d
    end
    si!(S, g, F_RES_CARD, nd)
    return R_SUCCESS
end

function pw_fewest_birds_gain_die!(S, C, g, h)
    i = pc_find(S, g, K_ACTIVATE_POWER)
    i == 0 && return request_choice!(S, g, K_ACTIVATE_POWER, CT_BINARY, 2, true)
    pc_eq1(S, g, i) || return R_SUCCESS
    p = ctx_player(S, g)
    c1 = birds_in_hab(S, g, 1, h); c2 = birds_in_hab(S, g, 2, h); mn = min(c1, c2)
    own_first = true
    if c1 == c2
        spi = pc_find(S, g, K_START_PLAYER)
        spi == 0 && return request_binary!(S, g, K_START_PLAYER)
        own_first = pc_istrue(S, g, spi)
    end
    for t in 1:2
        q = (t == 1) == own_first ? p : opp(p)
        if (q == 1 ? c1 : c2) == mn && pc_find(S, g, K_FEWEST_DONE_1 + q - 1) == 0
            gain_food_from_feeder_k!(S, C, g, K_FEWEST_1 + 3 * (q - 1), 0, q, q, 0, OPTIONAL_OTHER && q != p) == R_CHOICE && return R_CHOICE
            pc_set_internal!(S, g, K_FEWEST_DONE_1 + q - 1, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function pw_green_heron!(S, C, g)
    p = ctx_player(S, g)
    avail = 0
    for f in 1:6
        food_avail(S, C, g, p, f) > 0 && (avail |= 1 << (f - 1))
    end
    avail == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_POWER)
    answered || return request_binary!(S, g, K_ACTIVATE_POWER)
    act || return R_SUCCESS
    i = pc_find(S, g, K_DISCARD_FOOD)
    i == 0 && return request_positions!(S, g, K_DISCARD_FOOD, CT_FOOD, avail, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    df = pc_val(S, g, i)
    j = pc_find(S, g, K_GAIN_FOOD_B)
    j == 0 && return request_positions!(S, g, K_GAIN_FOOD_B, CT_FOOD, FOODS_ALL6 & ~(1 << (df - 1)), true)
    pc_isnothing(S, g, j) && return R_SUCCESS
    pay_src_k!(S, C, g, p, df, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, df, gi(S, g, iBHAB(p, ctx_bird(S, g))), 1)
    gain_food_from_supply!(S, g, p, pc_val(S, g, j), 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function pw_franklins_gull!(S, C, g)
    p = ctx_player(S, g)
    ((any_eggs(S, g, p) && any_source(S, g)) || pc_find(S, g, K_DONE_PFX + K_EGG_BIRD_RM) > 0) || return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    st, removed = remove_egg_with_choice_k!(S, C, g, K_EGG_BIRD_RM)
    st == R_CHOICE && return R_CHOICE
    if removed
        st, d = draw_tray_or_deck_k!(S, C, g, 2)
        st == R_CHOICE && return R_CHOICE
        si!(S, g, F_RES_CARD, d)
    end
    return R_SUCCESS
end

function pw_play_additional_bird!(S, C, g, h)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    hab = h == 0 ? gi(S, g, iBHAB(p, k)) : h
    st = play_bird_from_power_k!(S, C, g, hab, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function hand_tail_to_list!(S, g, p, key, n)
    hl = hand_len(S, g, p)
    j = pc_set_list!(S, g, key, T_LCARD, n; internal = true)
    for m in 1:n
        si!(S, g, iPCL(j + m), gi(S, g, iHAND(p, hl - n + m)))
    end
    for _ in 1:n
        hand_set_aside!(S, g, p, hand_len(S, g, p))
    end
    return pc_find(S, g, key)
end

function pool_delete!(S, g, i, m)
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    jn = pc_set_list!(S, g, K_POOL, T_LCARD, n - 1; internal = true)
    c = 0
    for a in 1:n
        a == m && continue
        c += 1
        si!(S, g, iPCL(jn + c), gi(S, g, iPCL(j + a)))
    end
end

function pw_american_oystercatcher!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    i = pc_find(S, g, K_POOL)
    if i == 0
        st, n = draw_tray_or_deck_k!(S, C, g, 3)
        st == R_CHOICE && return R_CHOICE
        i = hand_tail_to_list!(S, g, p, K_POOL, n)
    end
    n = gi(S, g, iPCLEN(i))
    n == 0 && return R_SUCCESS
    pk = pc_find(S, g, K_P1_PICK)
    pk == 0 && return request_choice!(S, g, K_P1_PICK, CT_NUMERIC, n, false)
    if pc_find(S, g, K_P1_APPLIED) == 0
        if !pc_isnothing(S, g, pk)
            v = pc_val(S, g, pk)
            if 0 <= v < n
                hand_push!(S, g, p, gi(S, g, iPCL(pc_val(S, g, i) + v + 1)))
                pool_delete!(S, g, i, v + 1)
            end
        end
        pc_set_internal!(S, g, K_P1_APPLIED, T_BOOL, 1)
    end
    i = pc_find(S, g, K_POOL); n = gi(S, g, iPCLEN(i))
    if n > 1
        ok = pc_find(S, g, K_OPP_PICK)
        ok == 0 && return request_choice!(S, g, K_OPP_PICK, CT_NUMERIC, n, OPTIONAL_OTHER, q)
        if pc_find(S, g, K_OPP_APPLIED) == 0
            if !pc_isnothing(S, g, ok)
                v = pc_val(S, g, ok)
                if 0 <= v < n
                    hand_push_known!(S, g, q, gi(S, g, iPCL(pc_val(S, g, i) + v + 1)))
                    pool_delete!(S, g, i, v + 1)
                end
            end
            pc_set_internal!(S, g, K_OPP_APPLIED, T_BOOL, 1)
        end
    end
    i = pc_find(S, g, K_POOL); n = gi(S, g, iPCLEN(i)); j = pc_val(S, g, i)
    seen = pc_find(S, g, K_OPP_PICK) > 0
    for m in 1:n
        c = gi(S, g, iPCL(j + m))
        seen ? hand_push_known!(S, g, p, c) : hand_push!(S, g, p, c)
    end
    return R_SUCCESS
end

function pw_bluethroat!(S, C, g)
    answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
    answered || return request_binary!(S, g, K_ACTIVATE_COOP)
    act || return R_SUCCESS
    i = pc_find(S, g, K_FOOD_CHOICE)
    i == 0 && return request_positions!(S, g, K_FOOD_CHOICE, CT_FOOD, FOODS_ALL6, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    f = pc_val(S, g, i); p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, f), 1); take && ai!(S, g, iFOOD(opp(p), f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

pw_bonellis_eagle!(S, C, g) = R_SUCCESS
