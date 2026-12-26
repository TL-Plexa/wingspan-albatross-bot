const KEYS_OCE = ("cache_count",
    "opp_egg_bird", "egg_done", "opp_egg_done", "_feeder_reset",
    "p1_wants_discard", "p2_wants_discard", "p1_egg_bird", "p2_egg_bird", "_p1_egg_removed", "_p2_egg_removed",
    "p1_food", "p2_food", "tuck_card",
    "opp_1_wants_egg", "opp_2_wants_egg", "opp_1_bird", "opp_2_bird", "opp_1_applied", "opp_2_applied",
    "wetland_bird", "hand_or_tuck", "feeder_reset", "fish_gained", "fish_to_discard", "fish_to_cache",
    "rodent_found", "give_rodent", "die_taken", "rodent_to_cache", "food_choice", "kookaburra_die",
    "tray_card", "food_to_discard", "discard_seed", "eggs_to_lay", "_discard_count", "food_0",
    "rodent_to_discard", "action", "seed_count", "discard_nectar",
    "lorikeet_1_reset", "lorikeet_1_die", "lorikeet_1_food", "lorikeet_2_reset", "lorikeet_2_die", "lorikeet_2_food",
    "discard_invertebrate", "tuck_card_1", "tuck_card_2", "tuck_card_3", "keep_card", "use_power_single",
    "tray_action", "card_choice", "_tray_action_done", "give_nectar", "_nectar_given", "eggs_or_food",
    "parrot_1_reset", "parrot_1_die", "parrot_1_food", "parrot_2_reset", "parrot_2_die", "parrot_2_food",
    "adjacent_bird", "_cards_drawn", "_num_drawn", "_discards_done", "discard_bonus_1", "discard_bonus_2",
    "bird", "food_discard_count", ntuple(i -> "food_$(i - 1)_spent", 9)..., "_temp_bonus_cards", "keep_bonus_card",
    "discard_bonus", "discard_drawn_1", "discard_drawn_2", "_drawn_bonus_cards", "keep_bonus", "discard_bird",
    "food_count", "_available_count", "activate_power", "_cached_count", ntuple(i -> "cache_$(i - 1)", 5)...,
    "egg_bird_1", "egg_bird_2", "nightjar_reset", "nightjar_die", "nightjar_food", "kingfisher_food", "kingfisher_die",
    "_looked_cards", "_two_cards", "_ibis_single", "_ibis_cards", "_ibis_returned", "_replaced_bird",
    "_eggs_laid", "_rodent_count", "_reset", "_seed_spent", "_nectar_spent", "_tucked", "_max_to_tuck",
    "_p1_food_given", "_p2_food_given",
    "galah_seed_die",
    "tray_card_behind")
oc_key(s) = KB_OCE + findfirst(==(s), KEYS_OCE)
oc_shared(s) = KB_SHARED + findfirst(==(s), KEYS_SHARED)
const KO_LOOKED = oc_key("_looked_cards"); const KO_TWO_CARDS = oc_key("_two_cards")
const KO_IBIS_SINGLE = oc_key("_ibis_single"); const KO_IBIS_CARDS = oc_key("_ibis_cards")
const KO_IBIS_RETURNED = oc_key("_ibis_returned"); const KO_REPLACED = oc_key("_replaced_bird")
const KO_EGGS_LAID = oc_key("_eggs_laid"); const KO_RODENT_COUNT = oc_key("_rodent_count"); const KO_RESET = oc_key("_reset")
const KO_SEED_SPENT = oc_key("_seed_spent"); const KO_NECTAR_SPENT = oc_key("_nectar_spent")
const KO_TUCKED = oc_key("_tucked"); const KO_MAX_TO_TUCK = oc_key("_max_to_tuck")
const KO_P1_FOOD_GIVEN = oc_key("_p1_food_given")
const KO_GALAH_DIE = oc_key("galah_seed_die")
const GALAH_CHOICE = get(ENV, "WZ_GALAH_CHOICE", "0") == "1"
const K_CACHE_COUNT = oc_key("cache_count")
const KO_OPP_EGG_BIRD = oc_key("opp_egg_bird"); const KO_EGG_DONE = oc_key("egg_done")
const KO_OPP_EGG_DONE = oc_key("opp_egg_done"); const KO_FEEDER_RESET_I = oc_key("_feeder_reset")
const KO_P1_WANTS = oc_key("p1_wants_discard"); const KO_P1_EGG_BIRD = oc_key("p1_egg_bird")
const KO_P1_EGG_REMOVED = oc_key("_p1_egg_removed"); const KO_P1_FOOD = oc_key("p1_food")
const KO_TUCK_CARD = oc_key("tuck_card")
const KO_OPP1_WANTS = oc_key("opp_1_wants_egg"); const KO_OPP1_BIRD = oc_key("opp_1_bird")
const KO_OPP1_APPLIED = oc_key("opp_1_applied")
const KO_WETLAND_BIRD = oc_key("wetland_bird"); const KO_HAND_OR_TUCK = oc_key("hand_or_tuck")
const KO_FEEDER_RESET = oc_key("feeder_reset"); const KO_FISH_GAINED = oc_key("fish_gained")
const KO_FISH_TO_DISCARD = oc_key("fish_to_discard"); const KO_FISH_TO_CACHE = oc_key("fish_to_cache")
const KO_RODENT_FOUND = oc_key("rodent_found"); const KO_GIVE_RODENT = oc_key("give_rodent")
const KO_DIE_TAKEN = oc_key("die_taken"); const KO_RODENT_TO_CACHE = oc_key("rodent_to_cache")
const KO_FOOD_CHOICE = oc_key("food_choice"); const KO_KOOKA_DIE = oc_key("kookaburra_die")
const KO_TRAY_CARD = oc_key("tray_card"); const KO_FOOD_TO_DISCARD = oc_key("food_to_discard")
const KO_TRAY_CARD_BEHIND = SPLIT_KEYS ? oc_key("tray_card_behind") : KO_TRAY_CARD
const KO_DISCARD_SEED = oc_key("discard_seed"); const KO_EGGS_TO_LAY = oc_key("eggs_to_lay")
const KO_DISCARD_COUNT = oc_key("_discard_count"); const KO_FOOD0 = oc_key("food_0")
const KO_RODENT_TO_DISCARD = oc_key("rodent_to_discard"); const KO_ACTION = oc_key("action")
const KO_SEED_COUNT = oc_key("seed_count"); const KO_DISCARD_NECTAR = oc_key("discard_nectar")
const KO_LORI1 = oc_key("lorikeet_1_reset")
const KO_DISCARD_INV = oc_key("discard_invertebrate"); const KO_TUCK_CARD1 = oc_key("tuck_card_1")
const KO_KEEP_CARD = oc_key("keep_card"); const KO_USE_POWER_SINGLE = oc_key("use_power_single")
const KO_TRAY_ACTION = oc_key("tray_action"); const KO_CARD_CHOICE = oc_key("card_choice")
const KO_TRAY_ACTION_DONE = oc_key("_tray_action_done")
const KO_GIVE_NECTAR = oc_key("give_nectar"); const KO_NECTAR_GIVEN = oc_key("_nectar_given")
const KO_EGGS_OR_FOOD = oc_key("eggs_or_food"); const KO_PARROT1 = oc_key("parrot_1_reset")
const KO_ADJACENT_BIRD = oc_key("adjacent_bird")
const KO_CARDS_DRAWN = oc_key("_cards_drawn"); const KO_NUM_DRAWN = oc_key("_num_drawn")
const KO_DISCARDS_DONE = oc_key("_discards_done"); const KO_DISCARD_BONUS1 = oc_key("discard_bonus_1")
const KO_BIRD = oc_key("bird"); const KO_FOOD_DISCARD_COUNT = oc_key("food_discard_count")
const KO_FOOD0_SPENT = oc_key("food_0_spent")
const KO_TEMP_BONUS = oc_key("_temp_bonus_cards"); const KO_KEEP_BONUS_CARD = oc_key("keep_bonus_card")
const KO_DISCARD_BONUS = oc_key("discard_bonus"); const KO_DISCARD_DRAWN1 = oc_key("discard_drawn_1")
const KO_DRAWN_BONUS = oc_key("_drawn_bonus_cards"); const KO_KEEP_BONUS = oc_key("keep_bonus")
const KO_DISCARD_BIRD = oc_key("discard_bird"); const KO_FOOD_COUNT = oc_key("food_count")
const KO_AVAILABLE_COUNT = oc_key("_available_count"); const KO_ACTIVATE_POWER = oc_key("activate_power")
const KO_CACHED_COUNT = oc_key("_cached_count"); const KO_CACHE0 = oc_key("cache_0")
const KO_EGG_BIRD1 = oc_key("egg_bird_1"); const KO_EGG_BIRD2 = oc_key("egg_bird_2")
const KO_ADD_CARD = oc_shared("additional_bird_card"); const KO_ADD_HAB = oc_shared("additional_bird_habitat")
const KO_FEEDER_DIE_DIE = oc_shared("feeder_die_die")
const KO_NIGHTJAR = oc_key("nightjar_reset")
const KO_KINGFISHER_FOOD = oc_key("kingfisher_food"); const KO_KINGFISHER_DIE = oc_key("kingfisher_die")
const OC_SET_ORDER = (1, 2, 3, 4, 5, 6)

function power_oceania!(S, C, g, card)
    card == 265 && return oc_both_players_draw!(S, C, g)
    card == 277 && return oc_brolga!(S, C, g)
    card == 281 && return oc_both_players_gain_food!(S, C, g, FD_FRUIT)
    card == 285 && return oc_both_players_gain_food!(S, C, g, FD_SEED)
    card == 305 && return oc_both_players_gain_food!(S, C, g, NECTAR)
    card == 334 && return oc_both_players_gain_food!(S, C, g, FD_INV)
    card == 326 && return oc_both_players_lay_egg!(S, C, g)
    card == 287 && return oc_galah!(S, C, g)
    card == 284 && return oc_all_gain_plus!(S, C, g, NECTAR, FD_SEED)
    card == 312 && return oc_all_gain_plus!(S, C, g, FD_FRUIT, FD_FRUIT)
    card == 340 && return oc_all_gain_plus!(S, C, g, NECTAR, 0)
    card == 304 && return oc_lesser_frigatebird!(S, C, g)
    card == 309 && return oc_tuck_then_all_gain!(S, C, g, FD_SEED)
    card == 347 && return oc_tuck_then_all_gain!(S, C, g, NECTAR)
    card == 317 && return oc_noisy_miner!(S, C, g)
    card == 272 && return oc_zebra_finch!(S, C, g)
    (card == 300 || card == 322) && return oc_if_opp_has_gain!(S, C, g, NECTAR, false)
    (card == 331 || card == 332) && return oc_if_opp_has_gain!(S, C, g, FD_INV, false)
    card == 341 && return oc_if_opp_has_gain!(S, C, g, FD_INV, true)
    card == 278 && return oc_look_tuck!(S, C, g, 1)
    card == 291 && return oc_look_tuck!(S, C, g, 2)
    card == 336 && return oc_look_tuck!(S, C, g, 3)
    card == 351 && return oc_look_tuck!(S, C, g, 4)
    card == 293 && return oc_grey_teal!(S, C, g)
    card == 273 && return oc_fish_all!(S, C, g, false)
    card == 355 && return oc_fish_all!(S, C, g, true)
    card == 275 && return oc_black_shouldered_kite!(S, C, g)
    card == 292 && return oc_grey_shrikethrush!(S, C, g)
    card == 303 && return oc_laughing_kookaburra!(S, C, g)
    card == 349 && return oc_tawny_frogmouth!(S, C, g)
    card == 353 && return oc_white_bellied_sea_eagle!(S, C, g)
    card == 280 && return oc_cockatiel!(S, C, g)
    card == 283 && return oc_crimson_chat!(S, C, g)
    card == 297 && return oc_horsfields_bushlark!(S, C, g)
    card == 299 && return oc_kelp_gull!(S, C, g)
    card == 301 && return oc_korimako!(S, C, g)
    card == 314 && return oc_mistletoebird!(S, C, g)
    card == 321 && return oc_peaceful_dove!(S, C, g)
    card == 328 && return oc_rainbow_lorikeet!(S, C, g)
    card == 338 && return oc_rufous_banded_honeyeater!(S, C, g)
    card == 311 && return oc_maned_duck!(S, C, g)
    (card == 290 || card == 324) && return oc_green_pygmy_goose!(S, C, g)
    card == 271 && return oc_tray_nest!(S, C, g, NEST_CAVITY)
    card == 315 && return oc_tray_nest!(S, C, g, NEST_GROUND)
    card == 356 && return oc_tray_nest!(S, C, g, NEST_BOWL)
    card == 335 && return oc_royal_spoonbill!(S, C, g)
    card == 337 && return oc_rufous_owl!(S, C, g)
    card == 279 && return oc_budgerigar!(S, C, g)
    card == 286 && return oc_emu!(S, C, g)
    card == 306 && return oc_little_penguin!(S, C, g)
    card == 316 && return oc_new_holland_honeyeater!(S, C, g)
    card == 327 && return oc_pukeko!(S, C, g)
    card == 333 && return oc_red_winged_parrot!(S, C, g)
    card == 266 && return oc_australian_ibis!(S, C, g)
    card == 263 && return oc_abbotts_booby!(S, C, g)
    card == 270 && return oc_play_bird!(S, C, g, WETLAND, 1)
    card == 288 && return oc_play_bird!(S, C, g, GRASSLAND, 1)
    card == 294 && return oc_play_bird!(S, C, g, FOREST, 1)
    card == 276 && return oc_blyths_hornbill!(S, C, g)
    card == 298 && return oc_kea!(S, C, g)
    card == 313 && return oc_masked_lapwing!(S, C, g)
    card == 318 && return oc_north_island_brown_kiwi!(S, C, g)
    card == 325 && return oc_draw_bonus_keep1!(S, C, g, 0)
    card == 329 && return oc_red_wattlebird!(S, C, g)
    card == 342 && return oc_southern_cassowary!(S, C, g)
    card == 346 && return oc_stubble_quail!(S, C, g)
    card == 352 && return oc_tuck_deck_each!(S, C, g, 0)
    card == 354 && return oc_lay_each_hab!(S, C, g, GRASSLAND, OPTIONAL_GAINS)
    card == 357 && return oc_wrybill!(S, C, g)
    card == 282 && return oc_crested_pigeon!(S, C, g)
    card == 264 && return oc_tuck_deck_each!(S, C, g, GRASSLAND)
    card == 267 && return oc_australian_magpie!(S, C, g)
    card == 269 && return oc_australian_raven!(S, C, g)
    card == 274 && return oc_lay_each_wing!(S, C, g, 1)
    card == 344 && return oc_lay_each_wing!(S, C, g, 2)
    card == 289 && return oc_play_bird!(S, C, g, 0, 0)
    card == 295 && return oc_play_bird!(S, C, g, 0, 1)
    card == 302 && return oc_draw_bonus_keep1!(S, C, g, 4)
    card == 307 && return oc_lay_egg_on_nest_type!(S, C, g, NEST_PLATFORM)
    (card == 310 || card == 319) && return oc_lay_egg_on_nest_type!(S, C, g, NEST_GROUND)
    card == 308 && return oc_magpie_lark!(S, C, g)
    card == 320 && return oc_pacific_black_duck!(S, C, g)
    card == 330 && return oc_red_backed_fairywren!(S, C, g)
    card == 345 && return oc_lay_each_hab!(S, C, g, WETLAND)
    card == 268 && return oc_owlet_nightjar!(S, C, g)
    card == 339 && return oc_sacred_kingfisher!(S, C, g)
    card == 296 && return oc_bronze_cuckoo!(S, C, g)
    card == 323 && return oc_pheasant_coucal!(S, C, g)
    card == 343 && return oc_spangled_drongo!(S, C, g)
    (card == 348 || card == 350) && return pw_cross_board_copy!(S, C, g, FOREST)
    return R_NOTPORTED
end

@inline function oc_geti(S, g, key, d)
    i = pc_find(S, g, key)
    return i == 0 ? d : pc_val(S, g, i)
end
@inline function oc_true(S, g, key)
    i = pc_find(S, g, key)
    return i > 0 && pc_istrue(S, g, i)
end
@inline oc_eq0(S, g, i) = (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL) && pc_val(S, g, i) == 0
@inline oc_eq1(S, g, i) = (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL) && pc_val(S, g, i) == 1
@inline oc_food_key(i) = i == 0 ? KO_FOOD0 : k_food_give_i(i)
function oc_nth(m, n)
    c = 0
    for d in 1:16
        if (m >> (d - 1)) & 1 == 1
            c += 1
            c == n && return d
        end
    end
    return 0
end
function oc_have_mask(S, g, p, hi)
    m = 0
    for f in 1:hi
        gi(S, g, iFOOD(p, f)) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
function oc_avail_mask(S, C, g, p, md = MD_POWER)
    m = 0
    for f in 1:6
        food_avail(S, C, g, p, f, 0, md) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
function oc_any_cap(S, C, g, q)
    for j in 1:n_birds(S, g, q)
        gi(S, g, iBEGG(q, j)) < cv(C, bird_card(S, g, q, j), C_EGGLIM) && return true
    end
    return false
end
@inline oc_room(S, C, g, q, j) = gi(S, g, iBEGG(q, j)) < cv(C, bird_card(S, g, q, j), C_EGGLIM)
function oc_room_mask(S, C, g, q)
    m = 0
    for j in 1:n_birds(S, g, q)
        oc_room(S, C, g, q, j) && (m |= 1 << (j - 1))
    end
    return m
end
function oc_take_first!(S, g, f)
    m = dice_with_food(S, g, f)
    m == 0 && return false
    take_die!(S, g, trailing_zeros(m) + 1)
    return true
end
function oc_ask_die_kinds!(S, g, key, m, q)
    rqv_clear!(S, g); seen = 0
    for d in 1:gi(S, g, F_DICE_N)
        b = 1 << gi(S, g, iDICE(d))
        ((m >> (d - 1)) & 1 == 1 && seen & b == 0) || continue
        seen |= b
        rqv_add!(S, g, A_FEEDER + d - 1)
    end
    rqv_add!(S, g, A_DECLINE)
    return request_custom!(S, g, key, CT_DIE, q)
end
function oc_take_all!(S, g, f)
    n = 0
    for _ in 1:count_ones(dice_with_food(S, g, f))
        oc_take_first!(S, g, f) || break
        n += 1
    end
    return n
end
oc_tuck_from_hand!(S, C, g, key) = tuck_from_hand_with_choice!(S, C, g, key)
function oc_tray_action!(S, g, ta)
    if ta == 1
        for t in 1:3
            c = gi(S, g, iTRAY(t))
            c != 0 && disc_push!(S, g, c)
            si!(S, g, iTRAY(t), 0)
        end
        for t in 1:3
            can_draw(S, g) && si!(S, g, iTRAY(t), draw_from_deck!(S, g))
        end
    elseif ta == 2
        for t in 1:3
            (gi(S, g, iTRAY(t)) == 0 && can_draw(S, g)) && si!(S, g, iTRAY(t), draw_from_deck!(S, g))
        end
    end
end
function oc_bonus_popat!(S, g, p, i)
    n = gi(S, g, iBONLEN(p))
    b = gi(S, g, iBON(p, i))
    for m in i:n-1
        si!(S, g, iBON(p, m), gi(S, g, iBON(p, m + 1)))
    end
    si!(S, g, iBON(p, n), 0); si!(S, g, iBONLEN(p), n - 1)
    return b
end
function oc_bdisc_delete!(S, g, i)
    n = gi(S, g, F_BDISC_N)
    b = gi(S, g, iBDISC(i))
    for m in i:n-1
        si!(S, g, iBDISC(m), gi(S, g, iBDISC(m + 1)))
    end
    si!(S, g, iBDISC(n), 0); si!(S, g, F_BDISC_N, n - 1)
    return b
end
function oc_disc_popfirst!(S, g)
    n = gi(S, g, F_DISC_N)
    n == 0 && return 0
    c = gi(S, g, iDISC(1))
    for m in 1:n-1
        si!(S, g, iDISC(m), gi(S, g, iDISC(m + 1)))
    end
    si!(S, g, iDISC(n), 0); si!(S, g, F_DISC_N, n - 1)
    return c
end
function oc_shuffle_discard!(S, g)
    n = gi(S, g, F_DISC_N)
    for i in n:-1:2
        j = rng_range!(S, g, U_RNG, 1, i)
        a = gi(S, g, iDISC(i)); si!(S, g, iDISC(i), gi(S, g, iDISC(j))); si!(S, g, iDISC(j), a)
    end
end
function oc_board_delete!(S, g, p, j)
    n = gi(S, g, iNB(p))
    for m in j:n-1
        si!(S, g, iBCARD(p, m), gi(S, g, iBCARD(p, m + 1))); si!(S, g, iBHAB(p, m), gi(S, g, iBHAB(p, m + 1)))
        si!(S, g, iBCOL(p, m), gi(S, g, iBCOL(p, m + 1))); si!(S, g, iBEGG(p, m), gi(S, g, iBEGG(p, m + 1)))
        si!(S, g, iBTUCK(p, m), gi(S, g, iBTUCK(p, m + 1)))
        for f in 1:6
            si!(S, g, iBCF(p, m, f), gi(S, g, iBCF(p, m + 1, f)))
        end
        si!(S, g, iBACT(p, m), gi(S, g, iBACT(p, m + 1))); si!(S, g, iBDBL(p, m), gi(S, g, iBDBL(p, m + 1)))
        si!(S, g, iBSIDE(p, m), gi(S, g, iBSIDE(p, m + 1))); by_copy!(S, g, p, m, p, m + 1)
    end
    si!(S, g, iBCARD(p, n), 0); si!(S, g, iBHAB(p, n), 0); si!(S, g, iBCOL(p, n), 0); si!(S, g, iBEGG(p, n), 0)
    si!(S, g, iBTUCK(p, n), 0)
    for f in 1:6
        si!(S, g, iBCF(p, n, f), 0)
    end
    si!(S, g, iBACT(p, n), 0); si!(S, g, iBDBL(p, n), 0); si!(S, g, iBSIDE(p, n), 0); by_set!(S, g, p, n, 0, 0, 0, 0)
    si!(S, g, iNB(p), n - 1)
    for i in 1:gi(S, g, F_PC_N)
        (gi(S, g, iPCT(i)) == T_BIRD && gi(S, g, iPCV(i)) ÷ 100 == p && gi(S, g, iPCV(i)) % 100 > j) && ai!(S, g, iPCV(i), -1)
    end
end
function oc_coop!(S, g, key = K_ACTIVATE_COOP)
    answered, act = binary_answer(S, g, key)
    answered || return request_binary!(S, g, key)
    act || return R_SUCCESS
    return 0
end

function oc_both_players_draw!(S, C, g)
    can_draw(S, g) || return R_SUCCESS
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p), cards_available(S, g) > 1); st == R_CHOICE && return R_CHOICE
    if can_draw(S, g)
        hand_push!(S, g, p, draw_from_deck!(S, g)); si!(S, g, F_RES_CARD, 1)
    end
    (take && can_draw(S, g)) && hand_push!(S, g, opp(p), draw_from_deck!(S, g))
    return R_SUCCESS
end

function oc_brolga!(S, C, g)
    (pc_find(S, g, K_ACTIVATE_COOP) == 0 && !any_source(S, g)) && return R_SUCCESS
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g); q = opp(p)
    if pc_find(S, g, K_DONE_PFX + KO_OPP_EGG_BIRD) == 0 && oc_any_cap(S, C, g, q)
        i = pc_find(S, g, KO_OPP_EGG_BIRD)
        i == 0 && return request_positions!(S, g, KO_OPP_EGG_BIRD, CT_BOARD, oc_room_mask(S, C, g, q), true, q)
        if !pc_isnothing(S, g, i)
            j = pc_val(S, g, i) + 1
            (1 <= j <= n_birds(S, g, q) && oc_room(S, C, g, q, j)) && ai!(S, g, iBEGG(q, j), 1)
        end
        pc_set_internal!(S, g, K_DONE_PFX + KO_OPP_EGG_BIRD, T_BOOL, 1)
    end
    st, d = draw_tray_or_deck_k!(S, C, g, 2)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function oc_both_players_gain_food!(S, C, g, f)
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, f), 1); take && ai!(S, g, iFOOD(opp(p), f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function oc_both_players_lay_egg!(S, C, g)
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    te = 0
    for step in 1:2
        q = step == 1 ? p : opp(p)
        dk = step == 1 ? KO_EGG_DONE : KO_OPP_EGG_DONE
        if oc_true(S, g, dk)
            te += 1; continue
        end
        if !oc_any_cap(S, C, g, q)
            pc_set!(S, g, dk, T_BOOL, 1)
            continue
        end
        ck = step == 1 ? K_EGG_BIRD : KO_OPP_EGG_BIRD
        i = pc_find(S, g, ck)
        if i > 0
            if !pc_isnothing(S, g, i)
                j = pc_val(S, g, i) + 1
                if 1 <= j <= n_birds(S, g, q) && oc_room(S, C, g, q, j)
                    ai!(S, g, iBEGG(q, j), 1); te += 1
                end
            end
            pc_set!(S, g, dk, T_BOOL, 1)
            continue
        end
        return request_positions!(S, g, ck, CT_BOARD, oc_room_mask(S, C, g, q), true, step == 1 ? 0 : q)
    end
    si!(S, g, F_RES_EGG, te)
    return R_SUCCESS
end

function oc_galah!(S, C, g)
    can_draw(S, g) || return R_SUCCESS
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_FEEDER_RESET_I) == 0
        roll_all!(S, g)
        pc_set_internal!(S, g, KO_FEEDER_RESET_I, T_BOOL, 1)
    end
    if GALAH_CHOICE
        m = dice_with_food(S, g, FD_SEED)
        if m != 0
            i = pc_find(S, g, KO_GALAH_DIE)
            i == 0 && return oc_ask_die_kinds!(S, g, KO_GALAH_DIE, m, opp(p))
            if !pc_isnothing(S, g, i)
                d = pc_val(S, g, i) + 1
                if 1 <= d <= gi(S, g, F_DICE_N) && (m >> (d - 1)) & 1 == 1
                    take_die!(S, g, d)
                    ai!(S, g, iFOOD(opp(p), FD_SEED), 1)
                end
            end
        end
    else
        oc_take_first!(S, g, FD_SEED) && ai!(S, g, iFOOD(opp(p), FD_SEED), 1)
    end
    t = tuck_card_from_deck!(S, g, p, k, 2)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function oc_all_gain_plus!(S, C, g, fa, fb)
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, fa), 1); take && ai!(S, g, iFOOD(opp(p), fa), 1)
    fb != 0 && ai!(S, g, iFOOD(p, fb), 1)
    FANPACKS && fan_gain!(S, g, p, fb)
    si!(S, g, F_RES_FOOD, fb != 0 ? 2 : 1)
    return R_SUCCESS
end

function oc_lesser_frigatebird!(S, C, g)
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    for t in 1:2
        q = t == 1 ? p : opp(p)
        rk = KO_P1_EGG_REMOVED + q - 1
        wmask = 0
        for j in 1:n_birds(S, g, q)
            (gi(S, g, iBHAB(q, j)) == WETLAND && gi(S, g, iBEGG(q, j)) > 0) && (wmask |= 1 << (j - 1))
        end
        (wmask == 0 && !oc_true(S, g, rk)) && continue
        who = q == p ? 0 : q
        wk = KO_P1_WANTS + q - 1
        wi = pc_find(S, g, wk)
        wi == 0 && return request_choice!(S, g, wk, CT_BINARY, 2, false, who)
        pc_istrue(S, g, wi) || continue
        ek = KO_P1_EGG_BIRD + q - 1
        ei = pc_find(S, g, ek)
        ei == 0 && return request_positions!(S, g, ek, CT_BOARD, wmask, true, who)
        pc_isnothing(S, g, ei) && continue
        j = pc_val(S, g, ei) + 1
        (1 <= j <= n_birds(S, g, q)) || continue
        removed = oc_true(S, g, rk)
        (gi(S, g, iBHAB(q, j)) == WETLAND && (gi(S, g, iBEGG(q, j)) > 0 || removed)) || continue
        if !removed
            ai!(S, g, iBEGG(q, j), -1)
            pc_set_internal!(S, g, rk, T_BOOL, 1)
        end
        fk = KO_P1_FOOD + q - 1
        fi = pc_find(S, g, fk)
        fi == 0 && return request_positions!(S, g, fk, CT_FOOD, FOODS_ALL6, false, who)
        gk = KO_P1_FOOD_GIVEN + q - 1
        if !pc_isnothing(S, g, fi) && pc_find(S, g, gk) == 0
            ai!(S, g, iFOOD(q, pc_val(S, g, fi)), 1)
            pc_set_internal!(S, g, gk, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function oc_tuck_then_all_gain!(S, C, g, f)
    st, tucked = oc_tuck_from_hand!(S, C, g, KO_TUCK_CARD)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, f), 1); take && ai!(S, g, iFOOD(opp(p), f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function oc_noisy_miner!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    st, tucked = oc_tuck_from_hand!(S, C, g, KO_TUCK_CARD)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    if pc_find(S, g, KO_EGGS_LAID) == 0
        n = 2
        if OPTIONAL_GAINS && egg_room(S, C, g, p, k)
            n = min(2, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
            i = pc_find(S, g, KO_EGGS_TO_LAY)
            i == 0 && return request_count!(S, g, KO_EGGS_TO_LAY, n, false)
            n = clamp(pc_val(S, g, i), 0, n)
        end
        pc_set_internal!(S, g, KO_EGGS_LAID, T_INT, lay_egg_on_bird!(S, C, g, p, k, n))
    end
    q = opp(p)
    if oc_any_cap(S, C, g, q)
        wk = KO_OPP1_WANTS + q - 1
        wi = pc_find(S, g, wk)
        wi == 0 && return request_choice!(S, g, wk, CT_BINARY, 2, false, q)
        if pc_istrue(S, g, wi)
            bk = KO_OPP1_BIRD + q - 1
            bi = pc_find(S, g, bk)
            bi == 0 && return request_positions!(S, g, bk, CT_BOARD, oc_room_mask(S, C, g, q), false, q)
            ak = KO_OPP1_APPLIED + q - 1
            if pc_find(S, g, ak) == 0
                if !pc_isnothing(S, g, bi)
                    j = pc_val(S, g, bi) + 1
                    (1 <= j <= n_birds(S, g, q) && oc_room(S, C, g, q, j)) && ai!(S, g, iBEGG(q, j), 1)
                end
                pc_set!(S, g, ak, T_BOOL, 1)
            end
        end
    end
    si!(S, g, F_RES_TUCK, 1)
    si!(S, g, F_RES_EGG, oc_geti(S, g, KO_EGGS_LAID, 0))
    return R_SUCCESS
end

function oc_zebra_finch!(S, C, g)
    p = ctx_player(S, g)
    if gi(S, g, iFOOD(opp(p), FD_SEED)) > 0
        t = tuck_card_from_deck!(S, g, p, ctx_bird(S, g), 1)
        t > 0 && si!(S, g, F_RES_TUCK, t)
    end
    return R_SUCCESS
end

function oc_if_opp_has_gain!(S, C, g, f, cache)
    p = ctx_player(S, g)
    gi(S, g, iFOOD(opp(p), f)) > 0 || return R_SUCCESS
    if cache
        cache_food_on_bird!(S, g, p, ctx_bird(S, g), f, 1)
    else
        gain_food_from_supply!(S, g, p, f, 1)
    end
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function oc_look_tuck!(S, C, g, kind)
    can_draw(S, g) || return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    p = ctx_player(S, g); k = ctx_bird(S, g)
    c = draw_from_deck!(S, g)
    wild = cv(C, c, C_WILDWING) == 1; w = cv(C, c, C_WING)
    hit = kind == 1 ? (cv(C, c, C_FC) > 0 || cv(C, c, C_FC + 4) > 0) :
          kind == 2 ? wing_lt(C, c, 40) :
          kind == 3 ? has_hab(C, c, WETLAND) : (wild || w > 65)
    if !hit
        disc_push!(S, g, c)
        return R_SUCCESS
    end
    ai!(S, g, iBTUCK(p, k), 1)
    if kind == 2 || kind == 4
        cache_food_on_bird!(S, g, p, k, FD_RODENT, 1); si!(S, g, F_RES_FOOD, 1)
    end
    si!(S, g, F_RES_TUCK, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end

function oc_grey_teal!(S, C, g)
    (pc_find(S, g, KO_LOOKED) > 0 || can_draw(S, g)) || return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    p = ctx_player(S, g); k = ctx_bird(S, g)
    li = pc_find(S, g, KO_LOOKED)
    if li == 0
        c1 = draw_from_deck!(S, g)
        c2 = c1 == 0 ? 0 : draw_from_deck!(S, g)
        c3 = c2 == 0 ? 0 : draw_from_deck!(S, g)
        n = (c1 != 0) + (c2 != 0) + (c3 != 0)
        j = pc_set_list!(S, g, KO_LOOKED, T_LCARD, n; internal = true)
        n >= 1 && si!(S, g, iPCL(j + 1), c1); n >= 2 && si!(S, g, iPCL(j + 2), c2); n >= 3 && si!(S, g, iPCL(j + 3), c3)
        li = pc_find(S, g, KO_LOOKED)
    end
    j = pc_val(S, g, li); n = gi(S, g, iPCLEN(li))
    n == 0 && return R_SUCCESS
    c1 = gi(S, g, iPCL(j + 1)); c2 = n >= 2 ? gi(S, g, iPCL(j + 2)) : 0; c3 = n >= 3 ? gi(S, g, iPCL(j + 3)) : 0
    wm = 0
    for m in 1:n
        has_hab(C, gi(S, g, iPCL(j + m)), WETLAND) && (wm |= 1 << (m - 1))
    end
    nw = count_ones(wm)
    if nw == 0
        for m in 1:n
            disc_push!(S, g, gi(S, g, iPCL(j + m)))
        end
        return R_SUCCESS
    end
    ci = trailing_zeros(wm) + 1
    if nw > 1
        i = pc_find(S, g, KO_WETLAND_BIRD)
        i == 0 && return request_choice!(S, g, KO_WETLAND_BIRD, CT_NUMERIC, nw, false)
        if !pc_isnothing(S, g, i)
            ch = pc_val(S, g, i)
            (0 <= ch < nw) && (ci = oc_nth(wm, ch + 1))
        end
    end
    chosen = ci == 1 ? c1 : ci == 2 ? c2 : c3
    hi = pc_find(S, g, KO_HAND_OR_TUCK)
    hi == 0 && return request_binary!(S, g, KO_HAND_OR_TUCK)
    for m in 1:n
        m == ci || disc_push!(S, g, gi(S, g, iPCL(j + m)))
    end
    if pc_istrue(S, g, hi)
        hand_push!(S, g, p, chosen); si!(S, g, F_RES_CARD, 1)
    else
        ai!(S, g, iBTUCK(p, k), 1)
        si!(S, g, F_RES_TUCK, 1)
    end
    return R_SUCCESS
end

function oc_fish_all!(S, C, g, heron)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_FEEDER_RESET) == 0
        roll_all!(S, g)
        pc_set!(S, g, KO_FEEDER_RESET, T_BOOL, 1)
    end
    if pc_find(S, g, KO_FISH_GAINED) == 0
        n = oc_take_all!(S, g, FD_FISH)
        pc_set!(S, g, KO_FISH_GAINED, T_INT, n)
        n == 0 && return R_SUCCESS
    end
    fg = oc_geti(S, g, KO_FISH_GAINED, 0)
    fg == 0 && return R_SUCCESS
    key = heron ? KO_FISH_TO_CACHE : KO_FISH_TO_DISCARD
    i = pc_find(S, g, key)
    mx = heron ? fg : min(fg, cards_available(S, g))
    (i == 0 && mx > 0) && return request_count!(S, g, key, mx, true)
    n = (i == 0 || pc_isnothing(S, g, i)) ? 0 : pc_val(S, g, i)
    n = min(n, mx)
    fg - n > 0 && ai!(S, g, iFOOD(p, FD_FISH), fg - n)
    if heron
        n > 0 && cache_food_on_bird!(S, g, p, k, FD_FISH, n)
        si!(S, g, F_RES_FOOD, fg)
        pred_hit!(S, g)
    else
        t = n > 0 ? tuck_card_from_deck!(S, g, p, k, n) : 0
        t > 0 && si!(S, g, F_RES_TUCK, t)
        si!(S, g, F_RES_FOOD, fg - n)
    end
    return R_SUCCESS
end

function oc_black_shouldered_kite!(S, C, g)
    r = RESET_CHOICE ? reset_choice_k!(S, g) : oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_RODENT_FOUND) == 0
        roll_all!(S, g)
        rf = dice_with_food(S, g, FD_RODENT) != 0
        pc_set!(S, g, KO_RODENT_FOUND, T_BOOL, rf ? 1 : 0)
        rf || return R_SUCCESS
    end
    oc_true(S, g, KO_RODENT_FOUND) || return R_SUCCESS
    gi_ = pc_find(S, g, KO_GIVE_RODENT)
    gi_ == 0 && return request_choice!(S, g, KO_GIVE_RODENT, CT_BINARY, 2, false)
    take = true
    if pc_istrue(S, g, gi_)
        st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    end
    if pc_find(S, g, KO_DIE_TAKEN) == 0
        oc_take_first!(S, g, FD_RODENT)
        pc_set!(S, g, KO_DIE_TAKEN, T_BOOL, 1)
    end
    pred_hit!(S, g)
    if !pc_istrue(S, g, gi_)
        ai!(S, g, iFOOD(p, FD_RODENT), 1)
        si!(S, g, F_RES_FOOD, 1)
        return R_SUCCESS
    end
    take && ai!(S, g, iFOOD(opp(p), FD_RODENT), 1)
    n = max(0, min(3, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k))))
    ai!(S, g, iBEGG(p, k), n)
    si!(S, g, F_RES_EGG, n)
    return R_SUCCESS
end

function oc_grey_shrikethrush!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    ri = pc_find(S, g, KO_RODENT_COUNT)
    if ri == 0
        roll_all!(S, g)
        pc_set_internal!(S, g, KO_RODENT_COUNT, T_INT, oc_take_all!(S, g, FD_RODENT))
        ri = pc_find(S, g, KO_RODENT_COUNT)
    end
    rc = pc_val(S, g, ri)
    rc == 0 && return R_SUCCESS
    i = pc_find(S, g, KO_RODENT_TO_CACHE)
    if i == 0
        rqv_clear!(S, g)
        for m in 0:rc
            rqv_add!(S, g, A_NUMERIC + m)
        end
        return request_custom!(S, g, KO_RODENT_TO_CACHE, CT_NUMERIC)
    end
    cc = pc_val(S, g, i)
    keep = rc - cc
    keep > 0 && gain_food_from_supply!(S, g, p, FD_RODENT, keep)
    cc > 0 && cache_food_on_bird!(S, g, p, k, FD_RODENT, cc)
    si!(S, g, F_RES_FOOD, max(keep, 0) + max(cc, 0))
    pred_hit!(S, g)
    return R_SUCCESS
end

function oc_laughing_kookaburra!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    if pc_find(S, g, KO_FEEDER_RESET) == 0
        roll_all!(S, g)
        pc_set!(S, g, KO_FEEDER_RESET, T_BOOL, 1)
    end
    av = 0
    for f in (FD_INV, FD_FISH, FD_RODENT)
        dice_with_food(S, g, f) != 0 && (av |= 1 << (f - 1))
    end
    av == 0 && return R_SUCCESS
    f = trailing_zeros(av) + 1
    if count_ones(av) > 1
        i = pc_find(S, g, KO_FOOD_CHOICE)
        i == 0 && return request_positions!(S, g, KO_FOOD_CHOICE, CT_FOOD, av, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    end
    st = select_and_take_k!(S, C, g, f, KO_KOOKA_DIE)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    st == GF_OK && pred_hit!(S, g)
    return R_SUCCESS
end

function oc_tawny_frogmouth!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_RESET) == 0
        roll_all!(S, g)
        pc_set_internal!(S, g, KO_RESET, T_BOOL, 1)
    end
    inv = dice_with_food(S, g, FD_INV) != 0; rod = dice_with_food(S, g, FD_RODENT) != 0
    (inv || rod) || return R_SUCCESS
    if inv && rod
        i = pc_find(S, g, KO_FOOD_CHOICE)
        i == 0 && return request_positions!(S, g, KO_FOOD_CHOICE, CT_FOOD, 0b10001, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    else
        f = inv ? FD_INV : FD_RODENT
    end
    r = take_die_for_food_k!(S, C, g, f, KO_FEEDER_DIE_DIE, 0)
    r == R_CHOICE && return R_CHOICE
    r == GF_OK || return R_SUCCESS
    cache_food_on_bird!(S, g, p, k, f, 1)
    si!(S, g, F_RES_FOOD, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end

function oc_white_bellied_sea_eagle!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_FEEDER_RESET) == 0
        roll_all!(S, g)
        pc_set!(S, g, KO_FEEDER_RESET, T_BOOL, 1)
    end
    av = 0
    for f in (FD_FISH, FD_RODENT)
        dice_with_food(S, g, f) != 0 && (av |= 1 << (f - 1))
    end
    av == 0 && return R_SUCCESS
    f = trailing_zeros(av) + 1
    if count_ones(av) > 1
        i = pc_find(S, g, KO_FOOD_CHOICE)
        i == 0 && return request_positions!(S, g, KO_FOOD_CHOICE, CT_FOOD, av, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    end
    m = dice_with_food(S, g, f)
    if m == 0
        f = f == FD_FISH ? FD_RODENT : FD_FISH
        m = dice_with_food(S, g, f)
        m == 0 && return R_SUCCESS
    end
    take_die!(S, g, trailing_zeros(m) + 1)
    cache_food_on_bird!(S, g, p, k, f, 1)
    si!(S, g, F_RES_FOOD, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end

function oc_cockatiel!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    food_avail(S, C, g, p, FD_SEED) == 0 && return R_SUCCESS
    am = 0
    for t in 1:3
        gi(S, g, iTRAY(t)) != 0 && (am |= 1 << (t - 1))
    end
    am == 0 && return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    na = count_ones(am)
    i = pc_find(S, g, KO_TRAY_CARD_BEHIND)
    i == 0 && return request_choice!(S, g, KO_TRAY_CARD_BEHIND, CT_TRAY, na, false)
    ch = pc_val(S, g, i)
    (0 <= ch < na) || return R_SUCCESS
    t = oc_nth(am, ch + 1)
    gi(S, g, iTRAY(t)) == 0 && return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_SEED, 1) == R_CHOICE && return R_CHOICE
    si!(S, g, iTRAY(t), 0)
    spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), 1)
    ai!(S, g, iBTUCK(p, k), 1)
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function oc_crimson_chat!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    total_food_avail(S, C, g, p) == 0 && return R_SUCCESS
    can_draw(S, g) || return R_SUCCESS
    i = pc_find(S, g, KO_FOOD_TO_DISCARD)
    i == 0 && return request_positions!(S, g, KO_FOOD_TO_DISCARD, CT_FOOD, oc_avail_mask(S, C, g, p), true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    f = pc_val(S, g, i)
    pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1)
    t = tuck_card_from_deck!(S, g, p, k, 1)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function oc_horsfields_bushlark!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBEGG(p, k)) >= cv(C, bird_card(S, g, p, k), C_EGGLIM) && return R_SUCCESS
    ss = pc_find(S, g, KO_SEED_SPENT) > 0
    (food_avail(S, C, g, p, FD_SEED) == 0 && !ss) && return R_SUCCESS
    i = pc_find(S, g, KO_DISCARD_SEED)
    i == 0 && return request_choice!(S, g, KO_DISCARD_SEED, CT_BINARY, 2, false)
    pc_istrue(S, g, i) || return R_SUCCESS
    if !ss
        pay_src_k!(S, C, g, p, FD_SEED, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), 1)
        pc_set_internal!(S, g, KO_SEED_SPENT, T_BOOL, 1)
    end
    mx = min(2, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
    mx <= 0 && return R_SUCCESS
    j = pc_find(S, g, KO_EGGS_TO_LAY)
    j == 0 && return request_choice!(S, g, KO_EGGS_TO_LAY, CT_NUMERIC, mx + 1, false)
    el = min(pc_val(S, g, j), mx)
    ai!(S, g, iBEGG(p, k), el)
    si!(S, g, F_RES_EGG, el)
    return R_SUCCESS
end

function oc_kelp_gull!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    dc = oc_geti(S, g, KO_DISCARD_COUNT, 0)
    (dc == 0 && total_food_avail(S, C, g, p) == 0) && return R_SUCCESS
    for i in dc:8
        key = oc_food_key(i)
        ki = pc_find(S, g, key)
        if ki == 0
            av = oc_avail_mask(S, C, g, p)
            (av == 0 || dc >= n_sources(S, g)) && break
            return request_positions!(S, g, key, CT_FOOD, av, true)
        end
        pc_isnothing(S, g, ki) && break
        f = pc_val(S, g, ki)
        pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1)
        dc += 1
        pc_set_internal!(S, g, KO_DISCARD_COUNT, T_INT, dc)
    end
    dc == 0 && return R_SUCCESS
    st, d = draw_tray_or_deck_k!(S, C, g, dc)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function oc_korimako!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    rc = food_avail(S, C, g, p, FD_RODENT)
    rc == 0 && return R_SUCCESS
    i = pc_find(S, g, KO_RODENT_TO_DISCARD)
    i == 0 && return request_count!(S, g, KO_RODENT_TO_DISCARD, rc, true)
    (pc_isnothing(S, g, i) || pc_val(S, g, i) == 0) && return R_SUCCESS
    n = pc_val(S, g, i)
    pay_src_k!(S, C, g, p, FD_RODENT, n) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_RODENT, gi(S, g, iBHAB(p, k)), n)
    gain_food_from_supply!(S, g, p, NECTAR, n)
    si!(S, g, F_RES_FOOD, n)
    return R_SUCCESS
end

function oc_mistletoebird!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    has = food_avail(S, C, g, p, FD_FRUIT) >= 1
    i = pc_find(S, g, KO_ACTION)
    if i == 0
        has && return request_choice!(S, g, KO_ACTION, CT_NUMERIC, 2, false)
        gain_food_from_supply!(S, g, p, FD_FRUIT, 1)
        si!(S, g, F_RES_FOOD, 1)
        return R_SUCCESS
    end
    if oc_eq1(S, g, i) && has
        pay_src_k!(S, C, g, p, FD_FRUIT, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, FD_FRUIT, gi(S, g, iBHAB(p, k)), 1)
        gain_food_from_supply!(S, g, p, NECTAR, 1)
    else
        gain_food_from_supply!(S, g, p, FD_FRUIT, 1)
    end
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function oc_peaceful_dove!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    sa = food_avail(S, C, g, p, FD_SEED)
    sa == 0 && return R_SUCCESS
    cap = cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k))
    cap <= 0 && return R_SUCCESS
    mx = min(sa, cap)
    i = pc_find(S, g, KO_SEED_COUNT)
    i == 0 && return request_choice!(S, g, KO_SEED_COUNT, CT_NUMERIC, mx + 1, false)
    dc = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
    dc < 0 && (dc = 0)
    dc = min(dc, mx)
    dc == 0 && return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_SEED, dc) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), dc, false)
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, dc))
    return R_SUCCESS
end

function oc_rainbow_lorikeet!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    ns = pc_find(S, g, KO_NECTAR_SPENT) > 0
    (food_avail(S, C, g, p, NECTAR) == 0 && !ns) && return R_SUCCESS
    answered, yes = binary_answer(S, g, KO_DISCARD_NECTAR)
    answered || return request_binary!(S, g, KO_DISCARD_NECTAR)
    yes || return R_SUCCESS
    if !ns
        pay_src_k!(S, C, g, p, NECTAR, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, NECTAR, gi(S, g, iBHAB(p, k)), 1)
        pc_set_internal!(S, g, KO_NECTAR_SPENT, T_BOOL, 1)
    end
    nf = 0
    for i in 1:2
        st = gain_food_from_feeder_k!(S, C, g, KO_LORI1 + 3 * (i - 1), 0)
        st == R_CHOICE && return R_CHOICE
        st == GF_OK && (nf += 1)
    end
    si!(S, g, F_RES_FOOD, nf)
    return R_SUCCESS
end

function oc_rufous_banded_honeyeater!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    food_avail(S, C, g, p, FD_INV) == 0 && return R_SUCCESS
    answered, yes = binary_answer(S, g, KO_DISCARD_INV)
    answered || return request_binary!(S, g, KO_DISCARD_INV)
    yes || return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_INV, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_INV, gi(S, g, iBHAB(p, k)), 1)
    gain_food_from_supply!(S, g, p, NECTAR, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function oc_maned_duck!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    hand_len(S, g, p) == 0 && return R_SUCCESS
    ct = oc_geti(S, g, KO_TUCKED, 0)
    mi = pc_find(S, g, KO_MAX_TO_TUCK)
    mx = mi > 0 ? pc_val(S, g, mi) : min(3, hand_len(S, g, p))
    mi == 0 && pc_set_internal!(S, g, KO_MAX_TO_TUCK, T_INT, mx)
    for i in 1:mx
        key = KO_TUCK_CARD1 + i - 1
        ki = pc_find(S, g, key)
        if ki == 0
            hand_len(S, g, p) == 0 && break
            return request_choice!(S, g, key, CT_HAND, hand_len(S, g, p), true)
        end
        pc_isnothing(S, g, ki) && break
        pc_find(S, g, K_DONE_PFX + key) > 0 && continue
        h = pc_val(S, g, ki) + 1
        if 1 <= h <= hand_len(S, g, p)
            tuck_from_hand!(S, g, p, k, h)
            ct += 1
        end
        pc_set_internal!(S, g, K_DONE_PFX + key, T_BOOL, 1)
        pc_set_internal!(S, g, KO_TUCKED, T_INT, ct)
    end
    if ct > 0
        gain_food_from_supply!(S, g, p, FD_SEED, 1)
        si!(S, g, F_RES_TUCK, ct); si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function oc_green_pygmy_goose!(S, C, g)
    p = ctx_player(S, g)
    dn = cards_available(S, g)
    if dn < 2 && pc_find(S, g, KO_TWO_CARDS) == 0
        dn == 0 && return R_SUCCESS
        i = pc_find(S, g, KO_USE_POWER_SINGLE)
        i == 0 && return request_choice!(S, g, KO_USE_POWER_SINGLE, CT_BINARY, 2, true)
        oc_eq1(S, g, i) || return R_SUCCESS
        si!(S, g, F_RES_CARD, draw_cards_from_deck!(S, g, p, 1))
        return R_SUCCESS
    end
    i = pc_find(S, g, K_USE_POWER)
    i == 0 && return request_choice!(S, g, K_USE_POWER, CT_BINARY, 2, true)
    oc_eq1(S, g, i) || return R_SUCCESS
    ti = pc_find(S, g, KO_TWO_CARDS)
    if ti == 0
        a = draw_from_deck!(S, g); b = draw_from_deck!(S, g)
        jj = pc_set_list!(S, g, KO_TWO_CARDS, T_LCARD, 2; internal = true)
        si!(S, g, iPCL(jj + 1), a); si!(S, g, iPCL(jj + 2), b)
        ti = pc_find(S, g, KO_TWO_CARDS)
    end
    c1 = gi(S, g, iPCL(pc_val(S, g, ti) + 1)); c2 = gi(S, g, iPCL(pc_val(S, g, ti) + 2))
    j = pc_find(S, g, KO_KEEP_CARD)
    j == 0 && return request_choice!(S, g, KO_KEEP_CARD, CT_BINARY, 2, false)
    q = opp(p)
    st, take = opt_other_k!(S, g, q); st == R_CHOICE && return R_CHOICE
    keep1 = oc_eq1(S, g, j)
    hand_push!(S, g, p, keep1 ? c1 : c2)
    take ? hand_push_known!(S, g, q, keep1 ? c2 : c1) : disc_push!(S, g, keep1 ? c2 : c1)
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function oc_tray_nest!(S, C, g, nest)
    p = ctx_player(S, g)
    i = pc_find(S, g, KO_TRAY_ACTION)
    (i == 0 && can_draw(S, g)) && return request_choice!(S, g, KO_TRAY_ACTION, CT_NUMERIC, 3, true)
    if pc_find(S, g, KO_TRAY_ACTION_DONE) == 0
        oc_tray_action!(S, g, (i == 0 || pc_isnothing(S, g, i)) ? -1 : pc_val(S, g, i))
    end
    pc_set_internal!(S, g, KO_TRAY_ACTION_DONE, T_BOOL, 1)
    mm = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && (cv(C, c, C_NEST) == nest || cv(C, c, C_NEST) == NEST_WILD)) && (mm |= 1 << (t - 1))
    end
    mm == 0 && return R_SUCCESS
    ci = pc_find(S, g, KO_CARD_CHOICE)
    if ci == 0
        rqv_clear!(S, g)
        for t in 1:3
            (mm >> (t - 1)) & 1 == 1 && rqv_add!(S, g, A_TRAY_DECK + t - 1)
        end
        return request_custom!(S, g, KO_CARD_CHOICE, CT_TRAY)
    end
    t = pc_val(S, g, ci) + 1
    (1 <= t <= 3 && (mm >> (t - 1)) & 1 == 1) || return R_SUCCESS
    hk_set!(S, g, gi(S, g, iTRAY(t)))
    hand_push!(S, g, p, gi(S, g, iTRAY(t))); si!(S, g, iTRAY(t), 0)
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function oc_royal_spoonbill!(S, C, g)
    p = ctx_player(S, g)
    if pc_find(S, g, KO_TRAY_ACTION_DONE) == 0
        i = pc_find(S, g, KO_TRAY_ACTION)
        (i == 0 && can_draw(S, g)) && return request_choice!(S, g, KO_TRAY_ACTION, CT_NUMERIC, 3, true)
        oc_tray_action!(S, g, (i == 0 || pc_isnothing(S, g, i)) ? -1 : pc_val(S, g, i))
        pc_set_internal!(S, g, KO_TRAY_ACTION_DONE, T_BOOL, 1)
    end
    mm = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && (cv(C, c, C_NEST) == NEST_PLATFORM || cv(C, c, C_NEST) == NEST_WILD)) && (mm |= 1 << (t - 1))
    end
    mm == 0 && return R_SUCCESS
    n = count_ones(mm)
    if n == 1
        t = trailing_zeros(mm) + 1
        hk_set!(S, g, gi(S, g, iTRAY(t)))
        hand_push!(S, g, p, gi(S, g, iTRAY(t))); si!(S, g, iTRAY(t), 0)
        si!(S, g, F_RES_CARD, 1)
        return R_SUCCESS
    end
    i = pc_find(S, g, KO_TRAY_CARD)
    i == 0 && return request_choice!(S, g, KO_TRAY_CARD, CT_TRAY, n, false)
    pc_isnothing(S, g, i) && return R_SUCCESS
    ch = pc_val(S, g, i)
    (0 <= ch < n) || return R_SUCCESS
    t = oc_nth(mm, ch + 1)
    gi(S, g, iTRAY(t)) == 0 && return R_SUCCESS
    hk_set!(S, g, gi(S, g, iTRAY(t)))
    hand_push!(S, g, p, gi(S, g, iTRAY(t))); si!(S, g, iTRAY(t), 0)
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function oc_rufous_owl!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    mm = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && wing_lt(C, c, 75)) && (mm |= 1 << (t - 1))
    end
    mm == 0 && return R_SUCCESS
    if count_ones(mm) == 1
        t = trailing_zeros(mm) + 1
    else
        i = pc_find(S, g, KO_TRAY_CARD_BEHIND)
        i == 0 && return request_positions!(S, g, KO_TRAY_CARD_BEHIND, CT_TRAY, mm, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        t = pc_val(S, g, i) + 1
        (1 <= t <= 3 && (mm >> (t - 1)) & 1 == 1) || return R_SUCCESS
    end
    si!(S, g, iTRAY(t), 0)
    ai!(S, g, iBTUCK(p, k), 1)
    si!(S, g, F_RES_TUCK, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end

function oc_budgerigar!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    st, best = pick_tray_slot_k!(S, g, K_TRAY_PICK, tray_smallest_mask(S, C, g))
    st == R_CHOICE && return R_CHOICE
    best == 0 && return R_SUCCESS
    si!(S, g, iTRAY(best), 0)
    ai!(S, g, iBTUCK(p, k), 1)
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function oc_emu!(S, C, g)
    r = oc_coop!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    st, take = opt_other_k!(S, g, opp(p), count_ones(dice_with_food(S, g, FD_SEED)) > 1); st == R_CHOICE && return R_CHOICE
    n = oc_take_all!(S, g, FD_SEED)
    n == 0 && return R_SUCCESS
    keep = div(n + 1, 2)
    ai!(S, g, iFOOD(p, FD_SEED), keep)
    FANPACKS && fan_gain!(S, g, p, FD_SEED)
    (n - keep > 0 && take) && ai!(S, g, iFOOD(opp(p), FD_SEED), n - keep)
    si!(S, g, F_RES_FOOD, keep)
    return R_SUCCESS
end

function oc_little_penguin!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    n = min(5, cards_available(S, g))
    n == 0 && return R_SUCCESS
    fc = 0
    for _ in 1:n
        can_draw(S, g) || break
        c = draw_from_deck!(S, g)
        c == 0 && break
        disc_push!(S, g, c)
        fc += cv(C, c, C_FC + 2)
    end
    if fc > 0
        cache_food_on_bird!(S, g, p, k, FD_FISH, fc); si!(S, g, F_RES_FOOD, fc)
        pred_hit!(S, g)
    end
    return R_SUCCESS
end

function oc_new_holland_honeyeater!(S, C, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    st, d = pick_die_k!(S, g, KO_FEEDER_DIE_DIE, NECTAR); st == R_CHOICE && return R_CHOICE
    if d > 0
        take_die!(S, g, d)
        ai!(S, g, iFOOD(ctx_player(S, g), NECTAR), 1); si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function oc_pukeko!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    h = gi(S, g, iBHAB(p, k)); col = gi(S, g, iBCOL(p, k))
    na = 0; first_j = 0; am = 0
    for j in 1:n_birds(S, g, p)
        if gi(S, g, iBHAB(p, j)) == h && abs(gi(S, g, iBCOL(p, j)) - col) == 1 && oc_room(S, C, g, p, j)
            na += 1; first_j == 0 && (first_j = j); am |= 1 << (j - 1)
        end
    end
    na == 0 && return R_SUCCESS
    if na == 1 && !OPTIONAL_GAINS
        ai!(S, g, iBEGG(p, first_j), 1); si!(S, g, F_RES_EGG, 1)
        return R_SUCCESS
    end
    i = pc_find(S, g, KO_ADJACENT_BIRD)
    i == 0 && return request_positions!(S, g, KO_ADJACENT_BIRD, CT_BOARD, am, OPTIONAL_GAINS)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p)
        if gi(S, g, iBHAB(p, j)) == h && abs(gi(S, g, iBCOL(p, j)) - col) == 1 && oc_room(S, C, g, p, j)
            ai!(S, g, iBEGG(p, j), 1); si!(S, g, F_RES_EGG, 1)
        end
    end
    return R_SUCCESS
end

function oc_red_winged_parrot!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    (food_avail(S, C, g, p, NECTAR) < 1 && !oc_true(S, g, KO_NECTAR_GIVEN)) && return R_SUCCESS
    answered, use = binary_answer(S, g, KO_GIVE_NECTAR)
    answered || return request_binary!(S, g, KO_GIVE_NECTAR)
    use || return R_SUCCESS
    if !oc_true(S, g, KO_NECTAR_GIVEN)
        st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
        pay_src_k!(S, C, g, p, NECTAR, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, NECTAR, gi(S, g, iBHAB(p, k)), 1, false)
        take && ai!(S, g, iFOOD(opp(p), NECTAR), 1)
        pc_set_internal!(S, g, KO_NECTAR_GIVEN, T_BOOL, 1)
    end
    eggs = false
    if oc_room(S, C, g, p, k)
        answered, eggs = binary_answer(S, g, KO_EGGS_OR_FOOD)
        answered || return request_binary!(S, g, KO_EGGS_OR_FOOD)
    end
    if eggs
        si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 2))
    else
        nf = 0
        for i in 1:2
            st = gain_food_from_feeder_k!(S, C, g, KO_PARROT1 + 3 * (i - 1), 0)
            st == R_CHOICE && return R_CHOICE
            st == GF_OK && (nf += 1)
        end
        si!(S, g, F_RES_FOOD, nf)
    end
    return R_SUCCESS
end

function oc_australian_ibis!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    oc_shuffle_discard!(S, g)
    n = gi(S, g, F_DISC_N)
    si1 = pc_find(S, g, KO_IBIS_SINGLE)
    if si1 > 0 || (n < 2 && pc_find(S, g, KO_IBIS_CARDS) == 0)
        (n == 0 && si1 == 0) && return R_SUCCESS
        if si1 == 0
            c = oc_disc_popfirst!(S, g)
            pc_set_internal!(S, g, KO_IBIS_SINGLE, T_CARD, c)
        else
            c = pc_val(S, g, si1)
        end
        i = pc_find(S, g, KO_ACTION)
        i == 0 && return request_binary!(S, g, KO_ACTION)
        if oc_eq1(S, g, i)
            ai!(S, g, iBTUCK(p, k), 1); si!(S, g, F_RES_TUCK, 1)
        else
            hand_push!(S, g, p, c); si!(S, g, F_RES_CARD, 1)
        end
        return R_SUCCESS
    end
    ci2 = pc_find(S, g, KO_IBIS_CARDS)
    if ci2 == 0
        a = oc_disc_popfirst!(S, g); b = oc_disc_popfirst!(S, g)
        jj = pc_set_list!(S, g, KO_IBIS_CARDS, T_LCARD, 2; internal = true)
        si!(S, g, iPCL(jj + 1), a); si!(S, g, iPCL(jj + 2), b)
        ci2 = pc_find(S, g, KO_IBIS_CARDS)
    end
    c1 = gi(S, g, iPCL(pc_val(S, g, ci2) + 1)); c2 = gi(S, g, iPCL(pc_val(S, g, ci2) + 2))
    ki = pc_find(S, g, KO_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KO_KEEP_CARD, CT_NUMERIC, 2, false)
    keep = pc_isnothing(S, g, ki) ? 0 : pc_val(S, g, ki)
    (0 <= keep <= 1) || (keep = 0)
    kept = keep == 0 ? c1 : c2
    if pc_find(S, g, KO_IBIS_RETURNED) == 0
        disc_push!(S, g, keep == 0 ? c2 : c1)
        pc_set_internal!(S, g, KO_IBIS_RETURNED, T_BOOL, 1)
    end
    i = pc_find(S, g, KO_ACTION)
    i == 0 && return request_binary!(S, g, KO_ACTION)
    if oc_eq1(S, g, i)
        ai!(S, g, iBTUCK(p, k), 1); si!(S, g, F_RES_TUCK, 1)
    else
        hand_push!(S, g, p, kept); si!(S, g, F_RES_CARD, 1)
    end
    return R_SUCCESS
end

function oc_abbotts_booby!(S, C, g)
    p = ctx_player(S, g)
    if !oc_true(S, g, KO_CARDS_DRAWN)
        n = min(3, bonus_available(S, g))
        n == 0 && return R_SUCCESS
        for _ in 1:n
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
        end
        pc_set_internal!(S, g, KO_CARDS_DRAWN, T_BOOL, 1)
        pc_set_internal!(S, g, KO_NUM_DRAWN, T_INT, n)
    end
    done = oc_geti(S, g, KO_DISCARDS_DONE, 0)
    need = min(2, gi(S, g, iBONLEN(p)) + done - 1)
    for i in done+1:need
        i > 2 && break
        key = KO_DISCARD_BONUS1 + i - 1
        ki = pc_find(S, g, key)
        bl = gi(S, g, iBONLEN(p))
        (ki == 0 && bl > 1) && return request_choice!(S, g, key, CT_NUMERIC, bl, OPTIONAL_START && i == 1)
        if OPTIONAL_START && i == 1 && ki > 0 && pc_isnothing(S, g, ki)
            for _ in 1:oc_geti(S, g, KO_NUM_DRAWN, 0)
                bdisc_push!(S, g, oc_bonus_popat!(S, g, p, gi(S, g, iBONLEN(p))))
            end
            return R_SUCCESS
        end
        ch = (ki == 0 || pc_isnothing(S, g, ki)) ? 0 : pc_val(S, g, ki)
        (ch < 0 || ch >= bl) && (ch = 0)
        bl > 0 && bdisc_push!(S, g, oc_bonus_popat!(S, g, p, ch + 1))
        pc_set_internal!(S, g, KO_DISCARDS_DONE, T_INT, i)
    end
    return R_SUCCESS
end

function oc_play_bird!(S, C, g, hab, edisc)
    st = play_bird_from_power_k!(S, C, g, hab, 0, edisc)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function oc_blyths_hornbill!(S, C, g)
    can_draw(S, g) || return R_SUCCESS
    p = ctx_player(S, g); k = ctx_bird(S, g)
    m = 0
    for j in 1:n_birds(S, g, p)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        ((nt == NEST_CAVITY || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) > 0) && (m |= 1 << (j - 1))
    end
    m == 0 && return R_SUCCESS
    i = pc_find(S, g, KO_BIRD)
    if i == 0
        rqv_clear!(S, g)
        for j in 1:n_birds(S, g, p)
            (m >> (j - 1)) & 1 == 1 && rqv_add!(S, g, A_BOARD + j - 1)
        end
        rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, KO_BIRD, CT_BOARD)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    (j < 1 || j > n_birds(S, g, p)) && return R_SUCCESS
    nt = cv(C, bird_card(S, g, p, j), C_NEST)
    ((nt != NEST_CAVITY && nt != NEST_WILD) || gi(S, g, iBEGG(p, j)) == 0) && return R_SUCCESS
    e = gi(S, g, iBEGG(p, j))
    si!(S, g, iBEGG(p, j), 0)
    t = tuck_card_from_deck!(S, g, p, k, 2 * e)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function oc_kea!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KO_TEMP_BONUS) == 0 && bonus_available(S, g) > 0
        j = pc_set_list!(S, g, KO_TEMP_BONUS, T_LBONUS, 1; internal = true)
        si!(S, g, iPCL(j + 1), draw_bonus_card!(S, g))
    end
    tf = total_food_avail(S, C, g, p)
    if pc_find(S, g, KO_FOOD_DISCARD_COUNT) == 0
        tf > 0 && return request_count!(S, g, KO_FOOD_DISCARD_COUNT, tf, true)
        pc_set!(S, g, KO_FOOD_DISCARD_COUNT, T_INT, 0)
    end
    i = pc_find(S, g, KO_FOOD_DISCARD_COUNT)
    dc = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
    sp = 0
    for fi in 0:dc-1
        fi > 8 && break
        key = oc_food_key(fi)
        ki = pc_find(S, g, key)
        if ki == 0
            av = oc_avail_mask(S, C, g, p)
            av == 0 && break
            return request_positions!(S, g, key, CT_FOOD, av, false)
        end
        if !pc_isnothing(S, g, ki) && pc_find(S, g, KO_FOOD0_SPENT + fi) == 0
            f = pc_val(S, g, ki)
            pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1)
            pc_set!(S, g, KO_FOOD0_SPENT + fi, T_BOOL, 1)
        end
        pc_find(S, g, KO_FOOD0_SPENT + fi) > 0 && (sp += 1)
    end
    ti = pc_find(S, g, KO_TEMP_BONUS)
    ti == 0 && return R_SUCCESS
    j = pc_val(S, g, ti); n = gi(S, g, iPCLEN(ti))
    x = min(1 + sp - n, bonus_available(S, g))
    if x > 0
        j0 = j
        j = pc_set_list!(S, g, KO_TEMP_BONUS, T_LBONUS, n + x; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), gi(S, g, iPCL(j0 + m)))
        end
        for m in n+1:n+x
            si!(S, g, iPCL(j + m), draw_bonus_card!(S, g))
        end
        n += x
    end
    if n == 1 && !OPTIONAL_START
        bonus_push!(S, g, p, gi(S, g, iPCL(j + 1)))
        return R_SUCCESS
    end
    ki = pc_find(S, g, KO_KEEP_BONUS_CARD)
    ki == 0 && return request_choice!(S, g, KO_KEEP_BONUS_CARD, CT_NUMERIC, n, OPTIONAL_START)
    keep = keep_bonus_idx(S, g, ki, n)
    for m in 1:n
        b = gi(S, g, iPCL(j + m))
        m - 1 == keep ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
    end
    return R_SUCCESS
end

function oc_masked_lapwing!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    av = oc_geti(S, g, KO_FEEDER_RESET_I, 0)
    if av == 0
        roll_all!(S, g)
        for d in 1:gi(S, g, F_DICE_N)
            face = gi(S, g, iDICE(d))
            av |= 1 << (face_food1(face) - 1)
            face_food2(face) > 0 && (av |= 1 << (face_food2(face) - 1))
        end
        pc_set_internal!(S, g, KO_FEEDER_RESET_I, T_INT, av)
    end
    gm = oc_geti(S, g, K_DONE_PFX + KO_FEEDER_DIE_DIE, 0)
    for f in OC_SET_ORDER
        ((av >> (f - 1)) & 1 == 1 && (gm >> (f - 1)) & 1 == 0) || continue
        st, d = pick_die_k!(S, g, KO_FEEDER_DIE_DIE, f); st == R_CHOICE && return R_CHOICE
        d == 0 && continue
        i = pc_find(S, g, KO_FEEDER_DIE_DIE); i > 0 && pc_delete!(S, g, i)
        face = gi(S, g, iDICE(d))
        take_die!(S, g, d)
        for x in (face_food1(face), face_food2(face))
            (x > 0 && (gm >> (x - 1)) & 1 == 0) || continue
            gm |= 1 << (x - 1)
            ai!(S, g, iFOOD(p, x), 1)
            FANPACKS && fan_gain!(S, g, p, x)
            note_feeder_food!(S, g, p, x)
        end
        pc_set_internal!(S, g, K_DONE_PFX + KO_FEEDER_DIE_DIE, T_INT, gm)
    end
    return R_SUCCESS
end

function oc_north_island_brown_kiwi!(S, C, g)
    p = ctx_player(S, g)
    li = pc_find(S, g, KO_DRAWN_BONUS)
    (li == 0 && gi(S, g, iBONLEN(p)) == 0) && return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    di = pc_find(S, g, KO_DISCARD_BONUS)
    di == 0 && return request_choice!(S, g, KO_DISCARD_BONUS, CT_NUMERIC, gi(S, g, iBONLEN(p)), false)
    li > 0 && return oc_kiwi_keep!(S, g, p, li)
    if !oc_true(S, g, KO_CARDS_DRAWN)
        ch = pc_isnothing(S, g, di) ? 0 : pc_val(S, g, di)
        (ch < 0 || ch >= gi(S, g, iBONLEN(p))) && (ch = 0)
        bdisc_push!(S, g, oc_bonus_popat!(S, g, p, ch + 1))
        n = min(4, bonus_available(S, g))
        n == 0 && return R_SUCCESS
        if OPTIONAL_START
            j = pc_set_list!(S, g, KO_DRAWN_BONUS, T_LBONUS, n; internal = true)
            for m in 1:n
                si!(S, g, iPCL(j + m), draw_bonus_card!(S, g))
            end
            return oc_kiwi_keep!(S, g, p, pc_find(S, g, KO_DRAWN_BONUS))
        end
        for _ in 1:n
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
        end
        n <= 2 && return R_SUCCESS
        pc_set_internal!(S, g, KO_CARDS_DRAWN, T_BOOL, 1)
        pc_set_internal!(S, g, KO_NUM_DRAWN, T_INT, n)
        pc_set_internal!(S, g, KO_DISCARDS_DONE, T_INT, 0)
    end
    need = oc_geti(S, g, KO_NUM_DRAWN, 4) - 2
    done = oc_geti(S, g, KO_DISCARDS_DONE, 0)
    nd = need + 2
    for i in done+1:need
        i > 2 && break
        key = KO_DISCARD_DRAWN1 + i - 1
        ki = pc_find(S, g, key)
        bl = gi(S, g, iBONLEN(p)); r = nd - (i - 1)
        ki == 0 && return request_choice!(S, g, key, CT_NUMERIC, r, false)
        ch = pc_isnothing(S, g, ki) ? 0 : pc_val(S, g, ki)
        (ch < 0 || ch >= r) && (ch = 0)
        if bl >= r
            bdisc_push!(S, g, oc_bonus_popat!(S, g, p, bl - r + ch + 1))
            pc_set_internal!(S, g, KO_DISCARDS_DONE, T_INT, i)
        end
    end
    return R_SUCCESS
end

function oc_kiwi_keep!(S, g, p, li)
    j = pc_val(S, g, li); n = gi(S, g, iPCLEN(li))
    k1 = pc_find(S, g, KO_KEEP_BONUS)
    k1 == 0 && return request_choice!(S, g, KO_KEEP_BONUS, CT_NUMERIC, n, true)
    c1 = keep_bonus_idx(S, g, k1, n); c2 = -1
    if c1 >= 0 && n > 1
        k2 = pc_find(S, g, KO_KEEP_BONUS_CARD)
        k2 == 0 && return request_positions!(S, g, KO_KEEP_BONUS_CARD, CT_NUMERIC, ((1 << n) - 1) & ~(1 << c1), true)
        c2 = keep_bonus_idx(S, g, k2, n)
    end
    for m in 0:n-1
        b = gi(S, g, iPCL(j + m + 1))
        (m == c1 || m == c2) ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
    end
    return R_SUCCESS
end

function oc_draw_bonus_keep1!(S, C, g, mx)
    p = ctx_player(S, g)
    if mx == 0
        mx = birds_in_hab(S, g, p, GRASSLAND)
        mx == 0 && return R_SUCCESS
    end
    i = pc_find(S, g, KO_DRAWN_BONUS)
    if i == 0
        bonus_available(S, g) == 0 && return R_SUCCESS
        n = min(mx, bonus_available(S, g))
        if n == 1 && !OPTIONAL_START
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
            return R_SUCCESS
        end
        j = pc_set_list!(S, g, KO_DRAWN_BONUS, T_LBONUS, n; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), draw_bonus_card!(S, g))
        end
        i = pc_find(S, g, KO_DRAWN_BONUS)
    end
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    ki = pc_find(S, g, KO_KEEP_BONUS)
    ki == 0 && return request_choice!(S, g, KO_KEEP_BONUS, CT_NUMERIC, n, OPTIONAL_START)
    ch = keep_bonus_idx(S, g, ki, n)
    ch >= 0 && bonus_push!(S, g, p, gi(S, g, iPCL(j + ch + 1)))
    for m in 1:n
        m - 1 != ch && bdisc_push!(S, g, gi(S, g, iPCL(j + m)))
    end
    return R_SUCCESS
end

function oc_red_wattlebird!(S, C, g)
    p = ctx_player(S, g)
    n = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        (gi(S, g, iBHAB(p, j)) == FOREST && wing_lt(C, c, 49)) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    gain_food_from_supply!(S, g, p, NECTAR, n)
    return R_SUCCESS
end

function oc_southern_cassowary!(S, C, g)
    return R_SUCCESS
end

function oc_stubble_quail!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, KO_FOOD_COUNT)
    if i == 0
        av = total_food_avail(S, C, g, p)
        av <= 0 && return R_SUCCESS
        mx = min(6, av, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
        mx <= 0 && return R_SUCCESS
        return request_count!(S, g, KO_FOOD_COUNT, mx, true)
    end
    (pc_isnothing(S, g, i) || pc_val(S, g, i) <= 0) && return R_SUCCESS
    dc = min(pc_val(S, g, i), 6)
    sp = 0
    for fi in 0:dc-1
        key = oc_food_key(fi)
        ki = pc_find(S, g, key)
        if ki == 0
            av = oc_avail_mask(S, C, g, p)
            av == 0 && break
            return request_positions!(S, g, key, CT_FOOD, av, false)
        end
        if pc_find(S, g, KO_FOOD0_SPENT + fi) == 0
            f = pc_val(S, g, ki)
            pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1)
            pc_set!(S, g, KO_FOOD0_SPENT + fi, T_BOOL, 1)
        end
        sp += 1
    end
    lay_egg_on_bird!(S, C, g, p, k, sp)
    return R_SUCCESS
end

function oc_tuck_deck_each!(S, C, g, h)
    p = ctx_player(S, g)
    h == 0 && (h = gi(S, g, iBHAB(p, ctx_bird(S, g))))
    t = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == h || continue
        if can_draw(S, g)
            draw_from_deck!(S, g)
            ai!(S, g, iBTUCK(p, j), 1); t += 1
        end
    end
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function oc_lay_each_hab!(S, C, g, h, opt = false)
    p = ctx_player(S, g)
    if opt
        tm = 0
        for j in 1:n_birds(S, g, p)
            gi(S, g, iBHAB(p, j)) == h && (tm |= 1 << (j - 1))
        end
        return lay_each_k!(S, C, g, tm)
    end
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == h && oc_room(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

function oc_wrybill!(S, C, g)
    p = ctx_player(S, g)
    nb = gi(S, g, F_BDISC_N)
    nb == 0 && return R_SUCCESS
    pc_find(S, g, KO_AVAILABLE_COUNT) == 0 && pc_set_internal!(S, g, KO_AVAILABLE_COUNT, T_INT, nb)
    cc = oc_geti(S, g, KO_AVAILABLE_COUNT, 0)
    ki = pc_find(S, g, KO_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KO_KEEP_CARD, CT_NUMERIC, min(cc, 10), OPTIONAL_START)
    (OPTIONAL_START && pc_isnothing(S, g, ki)) && return R_SUCCESS
    ch = pc_isnothing(S, g, ki) ? 0 : pc_val(S, g, ki)
    (ch < 0 || ch >= cc) && (ch = 0)
    ch + 1 <= nb && bonus_push!(S, g, p, oc_bdisc_delete!(S, g, ch + 1))
    (FANPACKS && FAN_WRYBILL_DRAWS) && fan_event!(S, g, p, PT_BONUS)
    return R_SUCCESS
end

function oc_crested_pigeon!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    seed = food_avail(S, C, g, p, FD_SEED, k)
    seed == 0 && return R_SUCCESS
    i = pc_find(S, g, K_CACHE_COUNT)
    i == 0 && return request_choice!(S, g, K_CACHE_COUNT, CT_NUMERIC, min(8, seed) + 1, false)
    n = min(pc_val(S, g, i), seed)
    if n > 0
        pay_src_k!(S, C, g, p, FD_SEED, n, k) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), n, false, k)
        cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_SEED, n)
    end
    return R_SUCCESS
end

function oc_australian_magpie!(S, C, g)
    answered, act = binary_answer(S, g, KO_ACTIVATE_POWER)
    answered || return request_binary!(S, g, KO_ACTIVATE_POWER)
    act || return R_SUCCESS
    p = ctx_player(S, g); k = ctx_bird(S, g)
    h = gi(S, g, iBHAB(p, k)); col = gi(S, g, iBCOL(p, k))
    n = 0
    for j in 1:n_birds(S, g, p)
        j == k && continue
        if (gi(S, g, iBHAB(p, j)) == h || gi(S, g, iBCOL(p, j)) == col) && gi(S, g, iBEGG(p, j)) > 0
            ai!(S, g, iBEGG(p, j), -1); n += 1
        end
    end
    n == 0 && return R_SUCCESS
    cache_food_on_bird!(S, g, p, k, FD_SEED, 2 * n)
    return R_SUCCESS
end

function oc_australian_raven!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    cc = oc_geti(S, g, KO_CACHED_COUNT, 0)
    for _ in 1:6
        cc < 5 || break
        av = as_cache_mask(S, C, g, p, k)
        av == 0 && break
        key = KO_CACHE0 + cc
        ki = pc_find(S, g, key)
        ki == 0 && return request_positions!(S, g, key, CT_FOOD, av, true)
        pc_isnothing(S, g, ki) && break
        f = pc_val(S, g, ki)
        pay_src_k!(S, C, g, p, f, 1, k) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1, false, k)
        cache_food_on_bird!(S, g, p, k, f, 1)
        cc += 1
        pc_set_internal!(S, g, KO_CACHED_COUNT, T_INT, cc)
    end
    return R_SUCCESS
end

function oc_lay_each_wing!(S, C, g, kind)
    p = ctx_player(S, g)
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        wild = cv(C, c, C_WILDWING) == 1; w = cv(C, c, C_WING)
        ok = kind == 1 ? (wild || w > 100) : (wild || w < 30)
        (ok && oc_room(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

function oc_lay_egg_on_nest_type!(S, C, g, nest)
    p = ctx_player(S, g)
    for j in 1:n_birds(S, g, p)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        ((nt == nest || nt == NEST_WILD) && oc_room(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

function oc_magpie_lark!(S, C, g)
    p = ctx_player(S, g)
    if pc_find(S, g, K_EGGS_PAID) == 0
        fe = 0; fm = 0
        for j in 1:n_birds(S, g, p)
            if gi(S, g, iBHAB(p, j)) == FOREST
                fe += gi(S, g, iBEGG(p, j))
                gi(S, g, iBEGG(p, j)) > 0 && (fm |= 1 << (j - 1))
            end
        end
        fe < 2 && return R_SUCCESS
        pb_any_playable(S, C, g, GRASSLAND, 0, 5) || return R_SUCCESS
        n = n_birds(S, g, p)
        i1 = pc_find(S, g, KO_EGG_BIRD1)
        i1 == 0 && return request_positions!(S, g, KO_EGG_BIRD1, CT_BOARD, fm, true)
        pc_isnothing(S, g, i1) && return R_SUCCESS
        j1 = pc_val(S, g, i1) + 1
        (1 <= j1 <= n) || return R_SUCCESS
        (gi(S, g, iBHAB(p, j1)) != FOREST || gi(S, g, iBEGG(p, j1)) < 1) && return R_SUCCESS
        i2 = pc_find(S, g, KO_EGG_BIRD2)
        if i2 == 0
            m2 = gi(S, g, iBEGG(p, j1)) < 2 ? fm & ~(1 << (j1 - 1)) : fm
            return request_positions!(S, g, KO_EGG_BIRD2, CT_BOARD, m2, true)
        end
        pc_isnothing(S, g, i2) && return R_SUCCESS
        j2 = pc_val(S, g, i2) + 1
        (1 <= j2 <= n) || return R_SUCCESS
        gi(S, g, iBHAB(p, j2)) != FOREST && return R_SUCCESS
        if j1 == j2
            gi(S, g, iBEGG(p, j1)) < 2 && return R_SUCCESS
            ai!(S, g, iBEGG(p, j1), -2)
        else
            gi(S, g, iBEGG(p, j2)) < 1 && return R_SUCCESS
            ai!(S, g, iBEGG(p, j1), -1); ai!(S, g, iBEGG(p, j2), -1)
        end
        pc_set_internal!(S, g, K_EGGS_PAID, T_BOOL, 1)
    end
    st = play_bird_from_power_k!(S, C, g, GRASSLAND, 0, 5)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function oc_pacific_black_duck!(S, C, g)
    p = ctx_player(S, g)
    we = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == WETLAND && (we += gi(S, g, iBEGG(p, j)))
    end
    n = div(we, 2)
    n == 0 && return R_SUCCESS
    lay_egg_on_bird!(S, C, g, p, ctx_bird(S, g), n)
    return R_SUCCESS
end

function oc_red_backed_fairywren!(S, C, g)
    p = ctx_player(S, g)
    for j in 1:n_birds(S, g, p)
        (cv(C, bird_card(S, g, p, j), C_NEST) == NEST_WILD && oc_room(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

function oc_pink_should_trigger(S, g, trig)
    trig_match(S, g, trig) || return false
    return (gi(S, g, iPINKUSED(ctx_player(S, g))) >> (ctx_bird(S, g) - 1)) & 1 == 0
end

function oc_owlet_nightjar!(S, C, g)
    oc_pink_should_trigger(S, g, PT_GAIN_FOOD) || return R_NOTTRIG
    gain_food_from_feeder_k!(S, C, g, KO_NIGHTJAR, FD_INV, ctx_player(S, g), 0, 0, OPTIONAL_GAINS) == R_CHOICE && return R_CHOICE
    return R_SUCCESS
end

function oc_sacred_kingfisher!(S, C, g)
    oc_pink_should_trigger(S, g, PT_GAIN_FOOD) || return R_NOTTRIG
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    av = 0
    for f in (FD_INV, FD_FISH, FD_RODENT)
        dice_with_food(S, g, f) != 0 && (av |= 1 << (f - 1))
    end
    av == 0 && return R_SUCCESS
    f = trailing_zeros(av) + 1
    if count_ones(av) > 1 || OPTIONAL_GAINS
        i = pc_find(S, g, KO_KINGFISHER_FOOD)
        i == 0 && return request_positions!(S, g, KO_KINGFISHER_FOOD, CT_FOOD, av, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    end
    st = select_and_take_k!(S, C, g, f, KO_KINGFISHER_DIE)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && pred_hit!(S, g)
    return R_SUCCESS
end

function oc_bronze_cuckoo!(S, C, g)
    oc_pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g)
    ns = 0; first_j = 0; vm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        if wing_lt(C, c, 30) && oc_room(S, C, g, p, j)
            ns += 1; first_j == 0 && (first_j = j); vm |= 1 << (j - 1)
        end
    end
    ns == 0 && return R_SUCCESS
    if ns > 1 || OPTIONAL_GAINS
        i = pc_find(S, g, K_EGG_BIRD)
        i == 0 && return request_positions!(S, g, K_EGG_BIRD, CT_BOARD, vm, OPTIONAL_GAINS)
        (OPTIONAL_GAINS && pc_isnothing(S, g, i)) && return R_SUCCESS
        if !pc_isnothing(S, g, i) && 0 <= pc_val(S, g, i) < n_birds(S, g, p)
            j = pc_val(S, g, i) + 1
            c = bird_card(S, g, p, j)
            if wing_lt(C, c, 30) && oc_room(S, C, g, p, j)
                ai!(S, g, iBEGG(p, j), 1)
                return R_SUCCESS
            end
        end
    end
    ai!(S, g, iBEGG(p, first_j), 1)
    return R_SUCCESS
end

function oc_pheasant_coucal!(S, C, g)
    oc_pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    r = opt_gain_k!(S, g, egg_room(S, C, g, ctx_player(S, g), ctx_bird(S, g))); r != 0 && return r
    lay_egg_on_bird!(S, C, g, ctx_player(S, g), ctx_bird(S, g), 1)
    return R_SUCCESS
end

function oc_spangled_drongo!(S, C, g)
    oc_pink_should_trigger(S, g, PT_NECTAR) || return R_NOTTRIG
    r = opt_gain_k!(S, g); r != 0 && return r
    gain_food_from_supply!(S, g, ctx_player(S, g), NECTAR, 1)
    return R_SUCCESS
end
