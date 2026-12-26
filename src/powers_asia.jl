const AS_NF = 10
const AS_NB = 14
const KEYS_ASIA = ("food_choice", "_tucked_count", "tuck_0", "tuck_1", "tuck_2", "discard_count", "wild_food",
    "move_bird", "target_habitat", "_cached_this_turn", "_cached_types",
    ntuple(a -> "_attempt_$(a)_done", 3)..., ntuple(a -> "_attempt_$(a)_cached", 3)...,
    ntuple(i -> (iseven(i) ? "_roll_" : "") * "attempt_$(div(i - 1, 6) + 1)_die_$(div((i - 1) % 6, 2) + 1)", 18)...,
    "continue_1", "continue_2", "attempt_1", "_roll_attempt_1", "attempt_2", "_roll_attempt_2", "attempt_3",
    "_roll_attempt_3",
    "cache_done", "cache_invertebrate", "cache_bird", "opp_1_cache_done", "opp_1_cache_invertebrate",
    "opp_1_cache_bird", "opp_2_cache_done", "opp_2_cache_invertebrate", "opp_2_cache_bird",
    "food_from_feeder", "asia_die", "_drawn_cards", "keep_card", "tuck_card_1", "tuck_card_2", "tuck_card_3",
    "_opp_discarded", "opp_resource_type_0", "opp_resource_type_1", "opp_food_0", "opp_food_1",
    "_available_food_0", "_available_food_1", "opp_egg_bird_0", "opp_egg_bird_1", "_birds_with_eggs_0",
    "_birds_with_eggs_1", "opp_card_0", "opp_card_1", "_owner_done", "_drawn_bonus_cards", "keep_bonus",
    "_opponent_done", "opp_participate", "_opp_cards_drawn", "_opp_bonus_cards", "opp_keep_bonus",
    "_draw_count", "draw_0", "draw_1", "draw_2", "activate_steal", "victim_1_wild", "victim_2_wild",
    "_cached_count", ntuple(i -> "food_type_$i", AS_NF)..., ntuple(i -> "cache_$i", AS_NF)...,
    "p1_egg_1", "p1_egg_2", "p2_egg_1", "p2_egg_2", "p1_egg_1_applied", "p1_egg_2_applied", "p2_egg_1_applied",
    "p2_egg_2_applied", "additional_egg_1", "additional_egg_2", "additional_egg_1_applied",
    "additional_egg_2_applied", "wild_food_1", "wild_food_2", "move_fish",
    "done", "action", "tuck_bird", "tuck_card", "opp_1_done", "opp_1_action", "opp_1_tuck_bird", "opp_1_tuck_card",
    "opp_2_done", "opp_2_action", "opp_2_tuck_bird", "opp_2_tuck_card",
    "score_card", "copy_card", "tray_card", "p1_egg_bird", "p2_egg_bird", "_bird_idx",
    ntuple(i -> "cache_bird_$(i - 1)", 5)..., "_cached", "discard_card", "give_card",
    "my_die", "_roll_my_die", "my_die_food", "opp_wants", "opp_die", "_roll_opp_die", "opp_die_food",
    "_dice_state", "_rerolls_remaining", "reroll_1", "reroll_2", "_bonus_drawn", "_bonus_cards",
    "card_to_give", "_cards_to_discard", "_selection_count", ntuple(i -> "select_card_$(i - 1)", 4)...,
    "p1_wants_fish", "p2_wants_fish", "p1_card", "p2_card", "_p1_egg_laid", "_p2_egg_laid", "additional_egg_bird",
    "cache_or_tuck", "tuck_hand", "tuck_count", "_kept", "p1_wants", "p2_wants", "p1_bird", "p2_bird",
    "p1_applied", "p2_applied", "gain_seed", "discount_type", ntuple(i -> "cache_on_bird_$i", AS_NB)...,
    ntuple(i -> "food_for_bird_$i", AS_NB)..., ntuple(i -> "_cached_bird_$i", AS_NB)...,
    "_rolled", "_rolled_inv", "player_1_discard", "player_2_discard", "player_1_card", "player_2_card",
    "player_1_done", "player_2_done", "_rolled_foods", "choose_food", "card_choice", "laughingthrush_reset",
    "laughingthrush_die", "laughingthrush_food", "take_card", "_drawn", "target_bird",
    "_got_fish", "_rolled_str", "cache_fish", "_predator_index",
    "_taken_food", "_food_gained", "_rolled_faces", "_stole_1", "_stole_2", "_comp_1", "_comp_2",
    ntuple(i -> "_done_$i", AS_NF)..., "_gained_1", "_gained_2", "_moved", "_tucked", "_opp_1_tucked", "_opp_2_tucked",
    "_p1_laid", "_p2_laid", "_seeds_given", "_my_gained", "_feeder_reset", "_p1_traded", "_p2_traded", "_hand_size",
    ntuple(i -> "tailor_bird_$i", 15)...,
    "p1_bird_remove", "p2_bird_remove",
    "cache_food_point")
as_key(s) = KB_ASIA + findfirst(==(s), KEYS_ASIA)
as_shared(s) = KB_SHARED + findfirst(==(s), KEYS_SHARED)
const KA_FOOD_CHOICE = as_key("food_choice"); const KA_TUCKED_COUNT = as_key("_tucked_count"); const KA_TUCK0 = as_key("tuck_0")
const KA_DISCARD_COUNT = as_key("discard_count"); const KA_WILD_FOOD = as_key("wild_food")
const KA_GOT_FISH = as_key("_got_fish"); const KA_ROLLED_STR = as_key("_rolled_str"); const KA_CACHE_FISH = as_key("cache_fish")
const KA_PRED_INDEX = as_key("_predator_index")
const KA_TAKEN_FOOD = as_key("_taken_food"); const KA_FOOD_GAINED = as_key("_food_gained"); const KA_ROLLED_FACES = as_key("_rolled_faces")
const KA_STOLE = as_key("_stole_1") - 1; const KA_COMP = as_key("_comp_1") - 1; const KA_DONE_I = as_key("_done_1") - 1
const KA_GAINED_I = as_key("_gained_1") - 1; const KA_MOVED = as_key("_moved"); const KA_TUCKED = as_key("_tucked")
const KA_HB_TUCKED = (as_key("_tucked"), as_key("_opp_1_tucked"), as_key("_opp_2_tucked"))
const KA_P_LAID = as_key("_p1_laid") - 1; const KA_SEEDS_GIVEN = as_key("_seeds_given"); const KA_MY_GAINED = as_key("_my_gained")
const KA_FEEDER_RESET = as_key("_feeder_reset"); const KA_P_TRADED = as_key("_p1_traded") - 1; const KA_HAND_SIZE = as_key("_hand_size")
const KA_MOVE_BIRD = as_key("move_bird"); const KA_TARGET_HAB = as_key("target_habitat")
const KA_CACHED_TT = as_key("_cached_this_turn"); const KA_CACHED_TYPES = as_key("_cached_types")
const KA_ATT_DONE = as_key("_attempt_1_done") - 1; const KA_ATT_CACHED = as_key("_attempt_1_cached") - 1
const KA_ATT_DIE = as_key("attempt_1_die_1")
const KA_CONTINUE = as_key("continue_1") - 1
const KA_ATTEMPT = as_key("attempt_1")
const KA_SHRIKE = as_key("cache_done")
const KA_FOOD_FROM_FEEDER = as_key("food_from_feeder"); const KA_ASIA_DIE = as_key("asia_die")
const KA_DRAWN_CARDS = as_key("_drawn_cards"); const KA_KEEP_CARD = as_key("keep_card"); const KA_TUCK_CARD_I = as_key("tuck_card_1") - 1
const KA_OPP_DISCARDED = as_key("_opp_discarded")
const KA_OPP_RES = as_key("opp_resource_type_0"); const KA_OPP_FOOD = as_key("opp_food_0")
const KA_AVAIL_FOOD = as_key("_available_food_0"); const KA_OPP_EGG_BIRD = as_key("opp_egg_bird_0")
const KA_BIRDS_EGGS = as_key("_birds_with_eggs_0"); const KA_OPP_CARD = as_key("opp_card_0")
const KA_OWNER_DONE = as_key("_owner_done"); const KA_DRAWN_BONUS = as_key("_drawn_bonus_cards"); const KA_KEEP_BONUS = as_key("keep_bonus")
const KA_OPPONENT_DONE = as_key("_opponent_done"); const KA_OPP_PART = as_key("opp_participate")
const KA_OPP_CARDS_DRAWN = as_key("_opp_cards_drawn"); const KA_OPP_BONUS = as_key("_opp_bonus_cards"); const KA_OPP_KEEP_BONUS = as_key("opp_keep_bonus")
const KA_DRAW_COUNT = as_key("_draw_count"); const KA_DRAW0 = as_key("draw_0")
const KA_ACTIVATE_STEAL = as_key("activate_steal"); const KA_VICTIM_WILD = as_key("victim_1_wild") - 1
const KA_CACHED_COUNT = as_key("_cached_count"); const KA_FOOD_TYPE_I = as_key("food_type_1") - 1; const KA_CACHE_I = as_key("cache_1") - 1
const KA_PEGG = as_key("p1_egg_1")
const KA_ADD_EGG = as_key("additional_egg_1") - 1
const KA_WILD_FOOD_I = as_key("wild_food_1") - 1; const KA_MOVE_FISH = as_key("move_fish")
const KA_HB_CUR = (as_key("done"), as_key("action"), as_key("tuck_bird"), as_key("tuck_card"), as_key("cache_bird"))
const KA_HB_O1 = (as_key("opp_1_done"), as_key("opp_1_action"), as_key("opp_1_tuck_bird"), as_key("opp_1_tuck_card"), as_key("opp_1_cache_bird"))
const KA_HB_O2 = (as_key("opp_2_done"), as_key("opp_2_action"), as_key("opp_2_tuck_bird"), as_key("opp_2_tuck_card"), as_key("opp_2_cache_bird"))
const KA_SCORE_CARD = as_key("score_card"); const KA_COPY_CARD = as_key("copy_card"); const KA_TRAY_CARD = as_key("tray_card")
const KA_P_EGG_BIRD = as_key("p1_egg_bird") - 1
const KA_BIRD_IDX = as_key("_bird_idx"); const KA_CACHE_BIRD_I = as_key("cache_bird_0")
const KA_CACHE_POINT = as_key("cache_food_point")
const KA_CACHED = as_key("_cached"); const KA_DISCARD_CARD = as_key("discard_card"); const KA_GIVE_CARD = as_key("give_card")
const KA_CACHE_BIRD = as_key("cache_bird"); const KA_TUCK_CARD = as_key("tuck_card")
const KA_MY_DIE = as_key("my_die"); const KA_MY_DIE_FOOD = as_key("my_die_food"); const KA_OPP_WANTS = as_key("opp_wants")
const KA_OPP_DIE = as_key("opp_die"); const KA_OPP_DIE_ROLL = as_key("_roll_opp_die"); const KA_OPP_DIE_FOOD = as_key("opp_die_food")
const KA_DICE_STATE = as_key("_dice_state"); const KA_REROLLS = as_key("_rerolls_remaining"); const KA_REROLL_I = as_key("reroll_1") - 1
const KA_BONUS_DRAWN = as_key("_bonus_drawn"); const KA_BONUS_CARDS = as_key("_bonus_cards")
const KA_CARD_TO_GIVE = as_key("card_to_give"); const KA_CARDS_TO_DISCARD = as_key("_cards_to_discard")
const KA_SEL_COUNT = as_key("_selection_count"); const KA_SELECT_CARD = as_key("select_card_0")
const KA_P_WANTS_FISH = as_key("p1_wants_fish") - 1; const KA_P_CARD = as_key("p1_card") - 1
const KA_P_EGG_LAID = as_key("_p1_egg_laid") - 1; const KA_ADD_EGG_BIRD = as_key("additional_egg_bird")
const KA_CACHE_OR_TUCK = as_key("cache_or_tuck"); const KA_TUCK_HAND = as_key("tuck_hand"); const KA_TUCK_COUNT = as_key("tuck_count")
const KA_KEPT = as_key("_kept"); const KA_P_WANTS = as_key("p1_wants") - 1; const KA_P_BIRD = as_key("p1_bird") - 1
const KA_P_BIRD_RM = SPLIT_KEYS ? as_key("p1_bird_remove") - 1 : KA_P_BIRD
const KA_P_APPLIED = as_key("p1_applied") - 1; const KA_GAIN_SEED = as_key("gain_seed"); const KA_DISCOUNT = as_key("discount_type")
const KA_CACHE_ON_BIRD = as_key("cache_on_bird_1") - 1; const KA_FOOD_FOR_BIRD = as_key("food_for_bird_1") - 1
const KA_CACHED_BIRD = as_key("_cached_bird_1") - 1
const KA_ROLLED = as_key("_rolled"); const KA_ROLLED_INV = as_key("_rolled_inv")
const KA_PL_DISCARD = as_key("player_1_discard") - 1; const KA_PL_CARD = as_key("player_1_card") - 1; const KA_PL_DONE = as_key("player_1_done") - 1
const KA_ROLLED_FOODS = as_key("_rolled_foods"); const KA_CHOOSE_FOOD = as_key("choose_food"); const KA_CARD_CHOICE = as_key("card_choice")
const KA_LT_RESET = as_key("laughingthrush_reset")
const KA_TAKE_CARD = as_key("take_card"); const KA_DRAWN = as_key("_drawn"); const KA_TARGET_BIRD = as_key("target_bird")
const KA_TAILOR_I = as_key("tailor_bird_1") - 1
const KA_ACTIVATE_COOP = as_shared("activate_coop"); const KA_EGG_BIRD = as_shared("egg_bird")
const KA_EGG_FROM_BIRD = as_shared("egg_from_bird"); const KA_USE_POWER = as_shared("use_power")
const KA_CACHE_FOOD = as_shared("cache_food"); const KA_FEEDER_DIE_DIE = as_shared("feeder_die_die")
const KA_ADD_CARD = as_shared("additional_bird_card"); const KA_DIE_SELECT = as_shared("die_select")
const AS_ROLLED = 10; const AS_DECL = 11; const AS_NODICE = 12
const AS_ERR_FAM = 30
const AS_ERR_COOP = 31

function power_asia!(S, C, g, card)
    card == 360 && return as_gain_choice_food!(S, C, g, 0b01011)
    card == 361 && return as_tuck_up_to!(S, C, g, 3, 1)
    card == 381 && return as_tuck_up_to!(S, C, g, 3, 0)
    card == 363 && return as_black_drongo!(S, C, g)
    (card == 366 || card == 433) && return as_move_to_opponent!(S, C, g, card == 433)
    card == 367 && return as_roll_cache_attempts!(S, C, g, 3, 0b10100)
    card == 388 && return as_roll_cache_attempts!(S, C, g, 2, 0b10001)
    card == 415 && return as_roll_cache_attempts!(S, C, g, 2, 0b00101)
    card == 444 && return as_white_throated_kingfisher!(S, C, g)
    card == 369 && return as_brown_shrike!(S, C, g)
    card == 370 && return as_gain_specific_from_feeder!(S, C, g, FD_INV, FD_RODENT, true)
    card == 376 && return as_gain_specific_from_feeder!(S, C, g, FD_INV, FD_FRUIT, false)
    card == 396 && return as_gain_specific_from_feeder!(S, C, g, FD_INV, FD_SEED, false)
    card == 371 && return as_common_iora!(S, C, g)
    card == 373 && return as_common_sandpiper!(S, C, g)
    card == 378 && return as_crested_lark!(S, C, g)
    card == 380 && return as_desert_wheatear!(S, C, g)
    (card == 382 || card == 385) && return as_draw_wingspan_tuck!(S, C, g)
    card == 384 && return as_eurasian_kestrel!(S, C, g)
    card == 390 && return as_graceful_prinia!(S, C, g)
    card == 391 && return as_grandala!(S, C, g)
    card == 393 && return as_great_cormorant!(S, C, g)
    card == 394 && return as_great_hornbill!(S, C, g)
    card == 398 && return as_green_bee_eater!(S, C, g)
    card == 399 && return as_green_pheasant!(S, C, g)
    card == 400 && return as_himalayan_monal!(S, C, g)
    card == 405 && return as_large_billed_crow!(S, C, g)
    card == 406 && return as_little_egret!(S, C, g)
    card == 407 && return as_little_grebe!(S, C, g)
    card == 408 && return as_little_ringed_plover!(S, C, g)
    card == 410 && return as_olive_backed_sunbird!(S, C, g)
    card == 414 && return as_plumbeous_redstart!(S, C, g)
    card == 416 && return as_red_avadavat!(S, C, g)
    card == 417 && return as_red_junglefowl!(S, C, g)
    card == 419 && return as_red_vented_bulbul!(S, C, g)
    card == 420 && return as_red_wattled_lapwing!(S, C, g)
    card == 421 && return as_rhinoceros_auklet!(S, C, g)
    card == 422 && return as_rock_pigeon!(S, C, g)
    card == 423 && return as_rook!(S, C, g)
    card == 425 && return as_rosy_starling!(S, C, g)
    card == 427 && return as_sarus_crane!(S, C, g)
    card == 428 && return as_satyr_tragopan!(S, C, g)
    card == 429 && return as_scaly_breasted_munia!(S, C, g)
    card == 435 && return as_sri_lanka_frogmouth!(S, C, g)
    card == 439 && return as_verditer_flycatcher!(S, C, g)
    card == 441 && return as_white_browed_tit_warbler!(S, C, g)
    card == 442 && return as_white_crested_laughingthrush!(S, C, g)
    card == 445 && return as_willow_tit!(S, C, g)
    card == 446 && return as_yellow_bittern!(S, C, g)
    card == 447 && return as_zebra_dove!(S, C, g)
    card == 358 && return as_asian_emerald_dove!(S, C, g)
    (card == 377 || card == 432) && return as_coop_bonus_draw!(S, C, g)
    card == 379 && return as_desert_finch!(S, C, g)
    card == 383 && return as_eurasian_hoopoe!(S, C, g)
    card == 389 && return as_golden_pheasant!(S, C, g)
    (card == 395 || card == 418) && return as_score_bonus_cache!(S, C, g, card == 418)
    card == 402 && return as_ibisbill!(S, C, g)
    card == 403 && return as_indian_peafowl!(S, C, g)
    card == 424 && return as_rose_ringed_parakeet!(S, C, g)
    (card == 430 || card == 437) && return as_play_bird_discount!(S, C, g, card == 430 ? FOREST : GRASSLAND)
    card == 431 && return as_smew!(S, C, g)
    card == 443 && return as_white_headed_duck!(S, C, g)
    card == 362 && return as_bearded_reedling!(S, C, g)
    card == 364 && return as_black_stork!(S, C, g)
    card == 365 && return as_black_naped_oriole!(S, C, g)
    card == 368 && return as_brambling!(S, C, g)
    card == 375 && return as_common_teal!(S, C, g)
    card == 386 && return as_eggs_food_may_cache!(S, C, g, FOREST)
    card == 412 && return as_eggs_food_may_cache!(S, C, g, GRASSLAND)
    card == 387 && return as_fire_fronted_serin!(S, C, g)
    card == 392 && return as_gray_wagtail!(S, C, g)
    card == 401 && return as_house_crow!(S, C, g)
    card == 409 && return as_mandarin_duck!(S, C, g)
    card == 413 && return as_philippine_eagle!(S, C, g)
    card == 426 && return as_ruddy_shelduck!(S, C, g)
    card == 434 && return as_sri_lanka_blue_magpie!(S, C, g)
    card == 438 && return as_twite!(S, C, g)
    card == 374 && return as_common_tailorbird!(S, C, g)
    (card == 397 || card == 404) && return as_copy_opp_bonus!(S, C, g)
    card == 359 && return as_asian_koel!(S, C, g)
    card == 440 && return as_violet_cuckoo!(S, C, g)
    card == 372 && return pw_cross_board_copy!(S, C, g, GRASSLAND)
    card == 411 && return as_oriental_bay_owl!(S, C, g)
    card == 436 && return as_stork_billed_kingfisher!(S, C, g)
    return R_NOTPORTED
end

@inline function as_geti(S, g, key, d)
    i = pc_find(S, g, key)
    return i == 0 ? d : pc_val(S, g, i)
end
@inline function as_flag(S, g, key)
    i = pc_find(S, g, key)
    return i > 0 && pc_istrue(S, g, i)
end
@inline as_eq0(S, g, i) = (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL) && pc_val(S, g, i) == 0

@inline as_lget(S, g, i, m) = gi(S, g, iPCL(pc_val(S, g, i) + m))
@inline as_llen(S, g, i) = gi(S, g, iPCLEN(i))

function as_list_push!(S, g, key, tag, x)
    i = pc_find(S, g, key)
    n0 = i == 0 ? 0 : as_llen(S, g, i); j0 = i == 0 ? 0 : pc_val(S, g, i)
    j = pc_set_list!(S, g, key, tag, n0 + 1; internal = true)
    for m in 1:n0
        si!(S, g, iPCL(j + m), gi(S, g, iPCL(j0 + m)))
    end
    si!(S, g, iPCL(j + n0 + 1), x)
end

function as_list_delete!(S, g, key, tag, m)
    i = pc_find(S, g, key)
    n0 = as_llen(S, g, i); j0 = pc_val(S, g, i)
    j = pc_set_list!(S, g, key, tag, n0 - 1; internal = true)
    c = 0
    for t in 1:n0
        t == m && continue
        c += 1
        si!(S, g, iPCL(j + c), gi(S, g, iPCL(j0 + t)))
    end
end

function as_dfood_add!(S, g, key, f)
    i = pc_find(S, g, key)
    n0 = i == 0 ? 0 : as_llen(S, g, i); j0 = i == 0 ? 0 : pc_val(S, g, i)
    found = false
    for m in 1:n0
        gi(S, g, iPCL(j0 + 2m - 1)) == f && (found = true)
    end
    n = found ? n0 : n0 + 1
    j = pc_set_list!(S, g, key, T_DFOOD, n; internal = true)
    for m in 1:n0
        ff = gi(S, g, iPCL(j0 + 2m - 1)); cc = gi(S, g, iPCL(j0 + 2m))
        si!(S, g, iPCL(j + 2m - 1), ff); si!(S, g, iPCL(j + 2m), ff == f ? cc + 1 : cc)
    end
    if !found
        si!(S, g, iPCL(j + 2n - 1), f); si!(S, g, iPCL(j + 2n), 1)
    end
end

function as_feeder_foods(S, g)
    m = 0
    for i in 1:gi(S, g, F_DICE_N)
        face = gi(S, g, iDICE(i))
        m |= 1 << (face_food1(face) - 1)
        face_food2(face) > 0 && (m |= 1 << (face_food2(face) - 1))
    end
    return m
end
function as_has_foods(S, g, p, nt)
    m = 0
    for f in 1:nt
        gi(S, g, iFOOD(p, f)) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
function as_cache_mask(S, C, g, p, xk)
    m = 0
    for f in 1:6
        food_avail(S, C, g, p, f, xk) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
@inline function as_count_food(S, g, p)
    t = 0
    for f in 1:6
        t += gi(S, g, iFOOD(p, f))
    end
    return t
end
@inline function as_any_capacity(S, C, g, q)
    for j in 1:n_birds(S, g, q)
        gi(S, g, iBEGG(q, j)) < cv(C, bird_card(S, g, q, j), C_EGGLIM) && return true
    end
    return false
end
@inline as_has_cap(S, C, g, q, j) = gi(S, g, iBEGG(q, j)) < cv(C, bird_card(S, g, q, j), C_EGGLIM)
function as_cap_mask(S, C, g, q)
    m = 0
    for j in 1:n_birds(S, g, q)
        as_has_cap(S, C, g, q, j) && (m |= 1 << (j - 1))
    end
    return m
end

function as_select_food!(S, g, key, mask)
    i = pc_find(S, g, key)
    i == 0 && return (request_positions!(S, g, key, CT_FOOD, mask, true), 0)
    pc_isnothing(S, g, i) && return (0, 0)
    return (0, pc_val(S, g, i))
end

function as_pick_die!(S, g, key, rkey, n_prior = 0, player = 0)
    pc_find(S, g, rkey) > 0 && return AS_ROLLED
    k = gi(S, g, F_DICE_N)
    nopt = min(k + (gi(S, g, F_DOUT_N) > n_prior ? 1 : 0), 5)
    nopt == 0 && return AS_NODICE
    idx = 1
    if nopt > 1
        i = pc_find(S, g, key)
        if i == 0
            rqv_clear!(S, g)
            for d in 1:nopt
                rqv_add!(S, g, A_FEEDER + d - 1)
            end
            return request_custom!(S, g, key, CT_DIE, player)
        end
        idx = pc_val(S, g, i) + 1
    end
    fromf = 1 <= idx <= k
    if fromf
        for d in idx:k-1
            si!(S, g, iDICE(d), gi(S, g, iDICE(d + 1)))
        end
        si!(S, g, iDICE(k), 0); si!(S, g, F_DICE_N, k - 1)
    end
    pc_set_internal!(S, g, rkey, T_INT, fromf ? 1 : 0)
    return AS_ROLLED
end
function as_pick_dice!(S, g, kb, nd)
    held = 0
    for d in 1:nd
        kk = kb + 2 * (d - 1)
        as_pick_die!(S, g, kk, kk + 1, d - 1 - held) == R_CHOICE && return R_CHOICE
        i = pc_find(S, g, kk + 1)
        (i > 0 && pc_tag(S, g, i) == T_INT && pc_val(S, g, i) == 1) && (held += 1)
    end
    return 0
end
function as_select_roll!(S, g, key, rkey, n_prior = 0, rr = 0, player = 0)
    ri = pc_find(S, g, rkey)
    (ri > 0 && pc_tag(S, g, ri) == T_DIE) && return (AS_ROLLED, pc_val(S, g, ri))
    fromf = false
    if rr != 0
        pc_find(S, g, rr) == 0 && return (AS_NODICE, 0)
    else
        st = as_pick_die!(S, g, key, rkey, n_prior, player)
        st == AS_ROLLED || return (st, 0)
        fromf = pc_val(S, g, pc_find(S, g, rkey)) == 1
    end
    face = roll_die!(S, g)
    if fromf
        no = gi(S, g, F_DOUT_N)
        no < 5 && (si!(S, g, iDOUT(no + 1), face); si!(S, g, F_DOUT_N, no + 1))
    end
    pc_set_internal!(S, g, rkey, T_DIE, face)
    return (AS_ROLLED, face)
end

as_tuck_hand!(S, C, g, key) = tuck_from_hand_with_choice!(S, C, g, key)

as_lay_egg_choice!(S, C, g, key) = lay_egg_with_choice_k!(S, C, g, key, 1)[1] == R_CHOICE ? R_CHOICE : 0
as_remove_egg_choice!(S, C, g, key) = remove_egg_with_choice_k!(S, C, g, key)

function as_board_delete!(S, g, p, k)
    n = n_birds(S, g, p)
    for j in k:n-1
        si!(S, g, iBCARD(p, j), gi(S, g, iBCARD(p, j + 1))); si!(S, g, iBHAB(p, j), gi(S, g, iBHAB(p, j + 1)))
        si!(S, g, iBCOL(p, j), gi(S, g, iBCOL(p, j + 1))); si!(S, g, iBEGG(p, j), gi(S, g, iBEGG(p, j + 1)))
        si!(S, g, iBTUCK(p, j), gi(S, g, iBTUCK(p, j + 1)))
        for f in 1:6
            si!(S, g, iBCF(p, j, f), gi(S, g, iBCF(p, j + 1, f)))
        end
        si!(S, g, iBACT(p, j), gi(S, g, iBACT(p, j + 1))); si!(S, g, iBDBL(p, j), gi(S, g, iBDBL(p, j + 1)))
        si!(S, g, iBSIDE(p, j), gi(S, g, iBSIDE(p, j + 1))); by_copy!(S, g, p, j, p, j + 1)
    end
    si!(S, g, iBCARD(p, n), 0); si!(S, g, iBHAB(p, n), 0); si!(S, g, iBCOL(p, n), 0); si!(S, g, iBEGG(p, n), 0)
    si!(S, g, iBTUCK(p, n), 0); si!(S, g, iBACT(p, n), 0); si!(S, g, iBDBL(p, n), 0); si!(S, g, iBSIDE(p, n), 0)
    by_set!(S, g, p, n, 0, 0, 0, 0)
    for f in 1:6
        si!(S, g, iBCF(p, n, f), 0)
    end
    si!(S, g, iNB(p), n - 1)
end
function as_board_push!(S, g, q, card, h, col, egg, tuck, c1, c2, c3, c4, c5, c6, act, dbl, side)
    n = n_birds(S, g, q)
    if n >= BOARD_CAP
        si!(S, g, F_ERR, 2); return 0
    end
    n += 1
    si!(S, g, iBCARD(q, n), card); si!(S, g, iBHAB(q, n), h); si!(S, g, iBCOL(q, n), col)
    si!(S, g, iBEGG(q, n), egg); si!(S, g, iBTUCK(q, n), tuck)
    si!(S, g, iBCF(q, n, 1), c1); si!(S, g, iBCF(q, n, 2), c2); si!(S, g, iBCF(q, n, 3), c3)
    si!(S, g, iBCF(q, n, 4), c4); si!(S, g, iBCF(q, n, 5), c5); si!(S, g, iBCF(q, n, 6), c6)
    si!(S, g, iBACT(q, n), act); si!(S, g, iBDBL(q, n), dbl); si!(S, g, iBSIDE(q, n), side)
    by_set!(S, g, q, n, 0, 0, 0, 0)
    si!(S, g, iNB(q), n)
    return n
end

function as_hand_tail_to_list!(S, g, p, key, d)
    hl = hand_len(S, g, p); d = min(d, hl)
    j = pc_set_list!(S, g, key, T_LCARD, d; internal = true)
    for m in 1:d
        si!(S, g, iPCL(j + m), gi(S, g, iHAND(p, hl - d + m)))
    end
    for _ in 1:d
        hand_set_aside!(S, g, p, hand_len(S, g, p))
    end
    return pc_find(S, g, key)
end

@inline function as_fam(S, g, k0, n, cap)
    n <= cap && return k0 + n
    si!(S, g, F_ERR, AS_ERR_FAM)
    return 0
end

function as_gain_choice_food!(S, C, g, mask)
    st, f = as_select_food!(S, g, KA_FOOD_CHOICE, mask)
    st == R_CHOICE && return R_CHOICE
    if f != 0
        gain_food_from_supply!(S, g, ctx_player(S, g), f, 1)
        si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function as_tuck_up_to!(S, C, g, mx, egg)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    tc = as_geti(S, g, KA_TUCKED_COUNT, 0)
    for _ in 1:mx
        (tc < mx && hand_len(S, g, p) > 0) || break
        st, t = as_tuck_hand!(S, C, g, KA_TUCK0 + tc)
        st == R_CHOICE && return R_CHOICE
        t || break
        tc += 1
        pc_set_internal!(S, g, KA_TUCKED_COUNT, T_INT, tc)
    end
    tc == 0 && return R_SUCCESS
    if egg == 1
        r = opt_gain_k!(S, g, egg_room(S, C, g, p, k)); r == R_CHOICE && return r
        r == 0 && si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    end
    si!(S, g, F_RES_TUCK, tc)
    return R_SUCCESS
end

as_black_drongo!(S, C, g) = as_tray_discard_egg!(S, C, g, true)

function as_move_to_opponent!(S, C, g, dove)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    h = gi(S, g, iBHAB(p, k)); col = gi(S, g, iBCOL(p, k))
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == h && gi(S, g, iBCOL(p, j)) > col) && return R_SUCCESS
    end
    i = pc_find(S, g, KA_MOVE_BIRD)
    (i == 0 && !any_source(S, g)) && return R_SUCCESS
    i == 0 && return request_choice!(S, g, KA_MOVE_BIRD, CT_BINARY, 2, true)
    (pc_isnothing(S, g, i) || as_eq0(S, g, i)) && return R_SUCCESS
    q = opp(p)
    card = bird_card(S, g, p, k)
    ti = pc_find(S, g, KA_TARGET_HAB)
    if ti == 0
        rqv_clear!(S, g); anyh = false
        for hh in 1:3
            if has_hab(C, card, hh) && cols_used(S, g, q, hh) + 1 + gi(S, g, iBSIDE(p, k)) <= 5
                rqv_add!(S, g, 114 + hh - 1); anyh = true
            end
        end
        anyh || return R_SUCCESS
        return request_custom!(S, g, KA_TARGET_HAB, CT_HAB)
    end
    pc_tag(S, g, ti) == T_HAB || return R_SUCCESS
    th = pc_val(S, g, ti)
    has_hab(C, card, th) || return R_SUCCESS
    nc = cols_used(S, g, q, th)
    sd = gi(S, g, iBSIDE(p, k))
    nc + 1 + sd <= 5 || return R_SUCCESS
    st, nd = draw_tray_or_deck_k!(S, C, g, 3)
    st == R_CHOICE && return R_CHOICE
    ai!(S, g, F_TDISC, gi(S, g, iBTUCK(p, k)))
    as_board_delete!(S, g, p, k)
    as_board_push!(S, g, q, card, th, nc, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, sd)
    kt = gi(S, g, F_REC_K)
    if kt == k
        si!(S, g, F_REC_K, 0)
    elseif k < kt
        si!(S, g, F_REC_K, kt - 1)
    end
    si!(S, g, F_RES_CARD, nd)
    return R_SUCCESS
end

function as_return_cached!(S, g, p, k)
    i = pc_find(S, g, KA_CACHED_TYPES)
    i == 0 && return
    j0 = pc_val(S, g, i)
    for m in 1:as_llen(S, g, i)
        f = gi(S, g, iPCL(j0 + 2m - 1)); c = gi(S, g, iPCL(j0 + 2m))
        cur = gi(S, g, iBCF(p, k, f))
        cur > 0 && si!(S, g, iBCF(p, k, f), max(0, cur - c))
    end
end

function as_attempt_cache!(S, g, p, k, a, f, ctt)
    as_flag(S, g, KA_ATT_CACHED + a) && return ctt
    cache_food_on_bird!(S, g, p, k, f, 1)
    ctt += 1
    pc_set_internal!(S, g, KA_CACHED_TT, T_INT, ctt)
    as_dfood_add!(S, g, KA_CACHED_TYPES, f)
    pc_set_internal!(S, g, KA_ATT_CACHED + a, T_BOOL, 1)
    return ctt
end

function as_roll_cache_attempts!(S, C, g, nd, mask)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    ctt = as_geti(S, g, KA_CACHED_TT, 0)
    for a in 1:3
        as_flag(S, g, KA_ATT_DONE + a) && continue
        rolled = 0; nr = 0
        (a == 1 && as_pick_dice!(S, g, KA_ATT_DIE, nd) == R_CHOICE) && return R_CHOICE
        for d in 1:nd
            kk = KA_ATT_DIE + 6 * (a - 1) + 2 * (d - 1)
            st, face = as_select_roll!(S, g, kk, kk + 1, d - 1, a > 1 ? KA_ATT_DIE + 2 * (d - 1) + 1 : 0)
            st == R_CHOICE && return R_CHOICE
            if st == AS_ROLLED
                nr += 1
                rolled |= 1 << (face_food1(face) - 1)
                face_food2(face) > 0 && (rolled |= 1 << (face_food2(face) - 1))
            end
        end
        nr == 0 && break
        hit = rolled & mask
        if hit != 0
            ctt = as_attempt_cache!(S, g, p, k, a, 8 * sizeof(hit) - leading_zeros(hit), ctt)
            if a < 3
                answered, cont = binary_answer(S, g, KA_CONTINUE + a)
                answered || return request_binary!(S, g, KA_CONTINUE + a)
                pc_set_internal!(S, g, KA_ATT_DONE + a, T_BOOL, 1)
                if !cont
                    si!(S, g, F_RES_FOOD, ctt)
                    ctt > 0 && pred_hit!(S, g)
                    return R_SUCCESS
                end
            else
                pc_set_internal!(S, g, KA_ATT_DONE + a, T_BOOL, 1)
            end
        else
            ctt > 0 && as_return_cached!(S, g, p, k)
            return R_SUCCESS
        end
    end
    si!(S, g, F_RES_FOOD, ctt)
    ctt > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

function as_white_throated_kingfisher!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    ctt = as_geti(S, g, KA_CACHED_TT, 0)
    for a in 1:3
        as_flag(S, g, KA_ATT_DONE + a) && continue
        kk = KA_ATTEMPT + 2 * (a - 1)
        st, face = as_select_roll!(S, g, kk, kk + 1, 0, a > 1 ? KA_ATTEMPT + 1 : 0)
        st == R_CHOICE && return R_CHOICE
        st != AS_ROLLED && break
        f1 = face_food1(face); f2 = face_food2(face); f = 0
        (f1 == FD_INV || f1 == FD_FISH || f1 == FD_RODENT) && (f = f1)
        (f == 0 && (f2 == FD_INV || f2 == FD_FISH || f2 == FD_RODENT)) && (f = f2)
        if f != 0
            ctt = as_attempt_cache!(S, g, p, k, a, f, ctt)
            if a < 3
                answered, cont = binary_answer(S, g, KA_CONTINUE + a)
                answered || return request_binary!(S, g, KA_CONTINUE + a)
                pc_set_internal!(S, g, KA_ATT_DONE + a, T_BOOL, 1)
                if !cont
                    si!(S, g, F_RES_FOOD, ctt)
                    ctt > 0 && pred_hit!(S, g)
                    return R_SUCCESS
                end
            else
                pc_set_internal!(S, g, KA_ATT_DONE + a, T_BOOL, 1)
            end
        else
            ctt > 0 && as_return_cached!(S, g, p, k)
            return R_SUCCESS
        end
    end
    si!(S, g, F_RES_FOOD, ctt)
    ctt > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

function as_brown_shrike!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    for t in 1:2
        q = t == 1 ? p : opp(p)
        gm = cache_targets(S, C, g, q, FD_INV, GRASSLAND, pay_md(S, g, q))
        gm == 0 && continue
        kb = KA_SHRIKE + 3 * (q == p ? 0 : q); rp = q == p ? 0 : q
        as_flag(S, g, kb) && continue
        ci = pc_find(S, g, kb + 1)
        ci == 0 && return request_choice!(S, g, kb + 1, CT_BINARY, 1, true, rp)
        pc_eq1(S, g, ci) || continue
        bi = pc_find(S, g, kb + 2)
        bi == 0 && return request_positions!(S, g, kb + 2, CT_BOARD, gm, false, rp)
        j = pc_val(S, g, bi) + 1
        if 1 <= j <= n_birds(S, g, q) && gi(S, g, iBHAB(q, j)) == GRASSLAND
            pay_src_k!(S, C, g, q, FD_INV, 1, j, pay_md(S, g, q)) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, q, FD_INV, GRASSLAND, 1, false, j, pay_md(S, g, q))
            ai!(S, g, iBCF(q, j, FD_INV), 1)
            FANPACKS && fan_event!(S, g, q, PT_CACHE)
            pc_set!(S, g, kb, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_gain_specific_from_feeder!(S, C, g, f1, f2, may_cache)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    ti = pc_find(S, g, KA_TAKEN_FOOD)
    (ti == 0 && feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE) && return R_CHOICE
    h1 = dice_with_food(S, g, f1) != 0; h2 = dice_with_food(S, g, f2) != 0
    (h1 || h2 || ti > 0) || return R_SUCCESS
    if ti > 0
        f = pc_val(S, g, ti)
    else
        if h1 != h2
            f = h1 ? f1 : f2
        else
            st, f = as_select_food!(S, g, KA_FOOD_FROM_FEEDER, (1 << (f1 - 1)) | (1 << (f2 - 1)))
            st == R_CHOICE && return R_CHOICE
            f == 0 && return R_SUCCESS
        end
        st = select_and_take_k!(S, C, g, f, KA_ASIA_DIE)
        st == R_CHOICE && return R_CHOICE
        st != GF_OK && return R_SUCCESS
        pc_set_internal!(S, g, KA_TAKEN_FOOD, T_FOOD, f)
    end
    if may_cache
        ai!(S, g, iFOOD(p, f), -1)
        answered, yes = binary_answer(S, g, KA_CACHE_FOOD)
        if !answered
            ai!(S, g, iFOOD(p, f), 1)
            return request_binary!(S, g, KA_CACHE_FOOD)
        end
        if yes
            cache_food_on_bird!(S, g, p, k, f, 1)
        else
            ai!(S, g, iFOOD(p, f), 1)
        end
    end
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_common_iora!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); col = gi(S, g, iBCOL(p, k))
    vm = 0
    for j in 1:n_birds(S, g, p)
        (j != k && gi(S, g, iBCOL(p, j)) == col && as_has_cap(S, C, g, p, j)) && (vm |= 1 << (j - 1))
    end
    vm == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_EGG_BIRD)
    i == 0 && return request_positions!(S, g, KA_EGG_BIRD, CT_BOARD, vm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p) && j != k && gi(S, g, iBCOL(p, j)) == col && as_has_cap(S, C, g, p, j)
        ai!(S, g, iBEGG(p, j), 1)
        si!(S, g, F_RES_EGG, 1)
    end
    return R_SUCCESS
end

function as_common_sandpiper!(S, C, g)
    p = ctx_player(S, g)
    nw = 0
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == WETLAND && gi(S, g, iBEGG(p, j)) > 0) && (nw += 1)
    end
    i = pc_find(S, g, KA_DRAWN_CARDS)
    if i == 0
        nw == 0 && return R_SUCCESS
        st, d = draw_tray_or_deck_k!(S, C, g, nw)
        st == R_CHOICE && return R_CHOICE
        i = as_hand_tail_to_list!(S, g, p, KA_DRAWN_CARDS, d)
    end
    n = as_llen(S, g, i)
    n == 0 && return R_SUCCESS
    if n == 1
        hand_push!(S, g, p, as_lget(S, g, i, 1))
        si!(S, g, F_RES_CARD, 1)
        return R_SUCCESS
    end
    ki = pc_find(S, g, KA_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KA_KEEP_CARD, CT_NUMERIC, n, false)
    ch = pc_isnothing(S, g, ki) ? 0 : pc_val(S, g, ki)
    (0 <= ch < n) || (ch = 0)
    hand_push!(S, g, p, as_lget(S, g, i, ch + 1))
    for m in 1:n
        m - 1 != ch && disc_push!(S, g, as_lget(S, g, i, m))
    end
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function as_crested_lark!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBEGG(p, k)) >= cv(C, bird_card(S, g, p, k), C_EGGLIM) && return R_SUCCESS
    food_avail(S, C, g, p, FD_SEED) == 0 && return R_SUCCESS
    answered, use = binary_answer(S, g, KA_USE_POWER)
    answered || return request_binary!(S, g, KA_USE_POWER)
    use || return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_SEED, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), 1)
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end

function as_desert_wheatear!(S, C, g)
    p = ctx_player(S, g)
    n = 0
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == GRASSLAND && gi(S, g, iBEGG(p, j)) > 0) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    ri = pc_find(S, g, KA_ROLLED_FACES)
    if ri == 0
        as_pick_dice!(S, g, k_die_i(1), n) == R_CHOICE && return R_CHOICE
        nr = 0
        for d in 1:n
            st, _ = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
            st == R_CHOICE && return R_CHOICE
            st == AS_ROLLED && (nr += 1)
        end
        j = pc_set_list!(S, g, KA_ROLLED_FACES, T_LDIE, nr; internal = true)
        m = 0
        for d in 1:n
            st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
            st == AS_ROLLED && (m += 1; si!(S, g, iPCL(j + m), face))
        end
        ri = pc_find(S, g, KA_ROLLED_FACES)
    end
    m = 0
    for t in 1:as_llen(S, g, ri)
        face = as_lget(S, g, ri, t)
        m |= 1 << (face_food1(face) - 1)
        face_food2(face) > 0 && (m |= 1 << (face_food2(face) - 1))
    end
    m == 0 && return R_SUCCESS
    if count_ones(m) == 1
        gain_food_from_supply!(S, g, p, trailing_zeros(m) + 1, 1)
        si!(S, g, F_RES_FOOD, 1)
        return R_SUCCESS
    end
    st, f = as_select_food!(S, g, KA_FOOD_CHOICE, m)
    st == R_CHOICE && return R_CHOICE
    f == 0 && return R_SUCCESS
    gain_food_from_supply!(S, g, p, f, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_draw_wingspan_tuck!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if pc_find(S, g, KA_DRAWN_CARDS) == 0
        pc_set_list!(S, g, KA_DRAWN_CARDS, T_LCARD, 0; internal = true)
        pc_set_internal!(S, g, KA_DRAW_COUNT, T_INT, 0)
    end
    dc = as_geti(S, g, KA_DRAW_COUNT, 0)
    i = pc_find(S, g, KA_DRAWN_CARDS)
    tw = 0
    for m in 1:as_llen(S, g, i)
        tw += cv(C, as_lget(S, g, i, m), C_WING)
    end
    for _ in 1:3
        (dc < 3 && tw < 110 && can_draw(S, g)) || break
        answered, yes = binary_answer(S, g, KA_DRAW0 + dc)
        answered || return request_binary!(S, g, KA_DRAW0 + dc)
        yes || break
        c = draw_from_deck!(S, g)
        as_list_push!(S, g, KA_DRAWN_CARDS, T_LCARD, c)
        tw += cv(C, c, C_WING)
        dc += 1
        pc_set_internal!(S, g, KA_DRAW_COUNT, T_INT, dc)
    end
    i = pc_find(S, g, KA_DRAWN_CARDS)
    n = as_llen(S, g, i)
    n == 0 && return R_SUCCESS
    if tw < 110
        ai!(S, g, iBTUCK(p, k), n)
        si!(S, g, F_RES_TUCK, n)
        pred_hit!(S, g)
    else
        for m in 1:n
            disc_push!(S, g, as_lget(S, g, i, m))
        end
    end
    return R_SUCCESS
end

function as_eurasian_kestrel!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    as_pick_dice!(S, g, k_die_i(1), 3) == R_CHOICE && return R_CHOICE
    nr = 0; rod = false
    for d in 1:3
        st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
        st == R_CHOICE && return R_CHOICE
        if st == AS_ROLLED
            nr += 1
            face_has_food(face, FD_RODENT) && (rod = true)
        end
    end
    nr == 0 && return R_SUCCESS
    if rod
        cache_food_on_bird!(S, g, p, k, FD_RODENT, 1)
        si!(S, g, F_RES_FOOD, 1)
        pred_hit!(S, g)
    end
    return R_SUCCESS
end

function as_graceful_prinia!(S, C, g)
    p = ctx_player(S, g)
    answered, use = binary_answer(S, g, KA_USE_POWER)
    answered || return request_binary!(S, g, KA_USE_POWER)
    use || return R_SUCCESS
    st, removed = as_remove_egg_choice!(S, C, g, KA_EGG_FROM_BIRD)
    st == R_CHOICE && return R_CHOICE
    removed || return R_SUCCESS
    gain_food_from_supply!(S, g, p, FD_INV, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_grandala!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    b = 5 * (gi(S, g, iBHAB(p, k)) - 1) + gi(S, g, iBCOL(p, k))
    (gi(S, g, F_ELT) >> b) & 1 == 1 || return R_SUCCESS
    t = tuck_card_from_deck!(S, g, p, k, 1)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function as_great_cormorant!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    cf = gi(S, g, iBCF(p, k, FD_FISH))
    mv = pc_find(S, g, KA_MOVED) > 0
    gf = 0
    if cf > 0 || mv
        pc_find(S, g, KA_MOVE_FISH) == 0 && return request_binary!(S, g, KA_MOVE_FISH)
        as_flag(S, g, KA_MOVE_FISH) && (gf = 1)
        if as_flag(S, g, KA_MOVE_FISH) && !mv
            si!(S, g, iBCF(p, k, FD_FISH), cf - 1)
            ai!(S, g, iFOOD(p, FD_FISH), 1)
            pc_set_internal!(S, g, KA_MOVED, T_BOOL, 1)
        end
    end
    as_pick_dice!(S, g, k_die_i(1), 2) == R_CHOICE && return R_CHOICE
    nr = 0; fish = false
    for d in 1:2
        st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
        st == R_CHOICE && return R_CHOICE
        if st == AS_ROLLED
            nr += 1
            face_has_food(face, FD_FISH) && (fish = true)
        end
    end
    if nr == 0
        si!(S, g, F_RES_FOOD, gf)
        return R_SUCCESS
    end
    fish && cache_food_on_bird!(S, g, p, k, FD_FISH, 1)
    si!(S, g, F_RES_FOOD, gf + (fish ? 1 : 0))
    fish && pred_hit!(S, g)
    return R_SUCCESS
end

function as_great_hornbill!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    for t in 1:2
        q = t == 1 ? p : opp(p)
        kk = q == p ? KA_HB_CUR : (q == 1 ? KA_HB_O1 : KA_HB_O2)
        rp = q == p ? 0 : q
        birds_in_hab(S, g, q, FOREST) == 0 && continue
        ft = cache_targets(S, C, g, q, FD_FRUIT, FOREST, pay_md(S, g, q))
        hc = hand_len(S, g, q) > 0; hf = ft != 0
        (hc || hf) || continue
        as_flag(S, g, kk[1]) && continue
        ai = pc_find(S, g, kk[2])
        ai == 0 && return request_positions!(S, g, kk[2], CT_NUMERIC, (hc && hf) ? 0b1111 : 0b0001, true, rp)
        fm = 0
        for j in 1:n_birds(S, g, q)
            gi(S, g, iBHAB(q, j)) == FOREST && (fm |= 1 << (j - 1))
        end
        if pc_isnothing(S, g, ai) || (pc_tag(S, g, ai) == T_INT && pc_val(S, g, ai) == 3)
            pc_set!(S, g, kk[1], T_BOOL, 1)
            continue
        end
        a = pc_val(S, g, ai)
        if (a == 0 || a == 1) && hc
            tb = pc_find(S, g, kk[3])
            tb == 0 && return request_positions!(S, g, kk[3], CT_BOARD, fm, false, rp)
            tcd = pc_find(S, g, kk[4])
            tcd == 0 && return request_choice!(S, g, kk[4], CT_HAND, hand_len(S, g, q), false, rp)
            bj = pc_val(S, g, tb) + 1; cj = pc_val(S, g, tcd) + 1
            tk = KA_HB_TUCKED[q == p ? 1 : q + 1]
            if pc_find(S, g, tk) == 0 && 1 <= bj <= n_birds(S, g, q) && 1 <= cj <= hand_len(S, g, q) && gi(S, g, iBHAB(q, bj)) == FOREST
                hand_remove!(S, g, q, cj)
                ai!(S, g, iBTUCK(q, bj), 1)
            end
            pc_set_internal!(S, g, tk, T_BOOL, 1)
        end
        if (a == 0 || a == 2) && hf
            cb = pc_find(S, g, kk[5])
            cb == 0 && return request_positions!(S, g, kk[5], CT_BOARD, ft, false, rp)
            bj = pc_val(S, g, cb) + 1
            if 1 <= bj <= n_birds(S, g, q) && gi(S, g, iBHAB(q, bj)) == FOREST
                pay_src_k!(S, C, g, q, FD_FRUIT, 1, bj, pay_md(S, g, q)) == R_CHOICE && return R_CHOICE
                spend_food_any!(S, C, g, q, FD_FRUIT, FOREST, 1, false, bj, pay_md(S, g, q))
                ai!(S, g, iBCF(q, bj, FD_FRUIT), 1)
                FANPACKS && fan_event!(S, g, q, PT_CACHE)
            end
        end
        pc_set!(S, g, kk[1], T_BOOL, 1)
    end
    return R_SUCCESS
end

function as_green_bee_eater!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    m = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && cv(C, c, C_FC) > 0) && (m |= 1 << (t - 1))
    end
    m == 0 && return R_SUCCESS
    if count_ones(m) > 1
        i = pc_find(S, g, KA_TRAY_CARD)
        i == 0 && return request_choice!(S, g, KA_TRAY_CARD, CT_TRAY, count_ones(m), false)
        ch = pc_val(S, g, i)
        (ch < 0 || ch >= count_ones(m)) && (ch = 0)
        t = nth_die(m, ch + 1)
    else
        t = trailing_zeros(m) + 1
    end
    si!(S, g, iTRAY(t), 0)
    ai!(S, g, iBTUCK(p, k), 1)
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function as_green_pheasant!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    te = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        as_any_capacity(S, C, g, q) || continue
        key = KA_P_EGG_BIRD + q
        i = pc_find(S, g, key)
        i == 0 && return request_positions!(S, g, key, CT_BOARD, as_cap_mask(S, C, g, q), OPTIONAL_OTHER && q != p, q == p ? 0 : q)
        if !pc_isnothing(S, g, i) && pc_find(S, g, KA_P_LAID + q) == 0
            j = pc_val(S, g, i) + 1
            if 1 <= j <= n_birds(S, g, q) && as_has_cap(S, C, g, q, j)
                ai!(S, g, iBEGG(q, j), 1)
                q == p && (te += 1)
            end
            pc_set_internal!(S, g, KA_P_LAID + q, T_BOOL, 1)
        end
    end
    si!(S, g, F_RES_EGG, te)
    return R_SUCCESS
end

function as_himalayan_monal!(S, C, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    if pc_find(S, g, KA_SEEDS_GIVEN) == 0
        p = ctx_player(S, g)
        st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
        ai!(S, g, iFOOD(p, FD_SEED), 1); take && ai!(S, g, iFOOD(opp(p), FD_SEED), 1)
        FANPACKS && fan_gain!(S, g, p, FD_SEED)
        pc_set_internal!(S, g, KA_SEEDS_GIVEN, T_BOOL, 1)
    end
    st, l = lay_egg_with_choice_k!(S, C, g, KA_EGG_BIRD, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, 1); si!(S, g, F_RES_EGG, l)
    return R_SUCCESS
end

function as_large_billed_crow!(S, C, g)
    p = ctx_player(S, g)
    n_birds(S, g, p) == 0 && return R_SUCCESS
    f = 0
    if pc_find(S, g, KA_CACHED) == 0
        av = as_cache_mask(S, C, g, p, 0)
        av == 0 && return R_SUCCESS
        st, f = as_select_food!(S, g, KA_CACHE_FOOD, av)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
    end
    bi = pc_find(S, g, KA_CACHE_BIRD)
    if bi == 0
        bm = 0
        for j in 1:min(n_birds(S, g, p), 15)
            ((!FANPACKS && f != FD_SEED) || food_avail(S, C, g, p, f, j) > 0) && (bm |= 1 << (j - 1))
        end
        return request_positions!(S, g, KA_CACHE_BIRD, CT_BOARD, bm, false)
    end
    j = pc_val(S, g, bi) + 1
    if 1 <= j <= n_birds(S, g, p)
        if pc_find(S, g, KA_CACHED) == 0
            pay_src_k!(S, C, g, p, f, 1, j) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, ctx_bird(S, g))), 1, false, j) > 0 && ai!(S, g, iBCF(p, j, f), 1)
            FANPACKS && fan_event!(S, g, p, PT_CACHE)
            pc_set_internal!(S, g, KA_CACHED, T_BOOL, 1)
        end
        if hand_len(S, g, p) > 0
            st, t = as_tuck_hand!(S, C, g, KA_TUCK_CARD)
            st == R_CHOICE && return R_CHOICE
            t && si!(S, g, F_RES_TUCK, 1)
        end
        si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function as_little_egret!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    st, take = opt_other_k!(S, g, q, cards_available(S, g) > 1); st == R_CHOICE && return R_CHOICE
    if can_draw(S, g)
        hand_push!(S, g, p, draw_from_deck!(S, g))
        si!(S, g, F_RES_CARD, 1)
    end
    if take && can_draw(S, g)
        c = draw_from_deck!(S, g)
        has_hab(C, c, WETLAND) ? hand_push!(S, g, q, c) : disc_push!(S, g, c)
    end
    return R_SUCCESS
end

function as_little_grebe!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); col = gi(S, g, iBCOL(p, k))
    i = pc_find(S, g, KA_DRAWN_CARDS)
    if i == 0
        n = 0
        for j in 1:n_birds(S, g, p)
            (gi(S, g, iBCOL(p, j)) == col && gi(S, g, iBEGG(p, j)) > 0) && (n += 1)
        end
        n == 0 && return R_SUCCESS
        st, d = draw_tray_or_deck_k!(S, C, g, min(n, 3))
        st == R_CHOICE && return R_CHOICE
        i = as_hand_tail_to_list!(S, g, p, KA_DRAWN_CARDS, d)
    end
    nd = as_llen(S, g, i)
    nd == 0 && return R_SUCCESS
    si!(S, g, F_RES_CARD, 1)
    if nd == 1
        hand_push!(S, g, p, as_lget(S, g, i, 1))
        return R_SUCCESS
    end
    ki = pc_find(S, g, KA_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KA_KEEP_CARD, CT_NUMERIC, nd, false)
    ch = pc_isnothing(S, g, ki) ? 0 : pc_val(S, g, ki)
    (0 <= ch < nd) || (ch = 0)
    hand_push!(S, g, p, as_lget(S, g, i, ch + 1))
    for m in 1:nd
        m - 1 != ch && disc_push!(S, g, as_lget(S, g, i, m))
    end
    return R_SUCCESS
end

function as_little_ringed_plover!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBEGG(p, k)) >= cv(C, bird_card(S, g, p, k), C_EGGLIM) && return R_SUCCESS
    hand_len(S, g, p) == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_DISCARD_CARD)
    i == 0 && return request_choice!(S, g, KA_DISCARD_CARD, CT_HAND, hand_len(S, g, p), true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    h = pc_val(S, g, i) + 1
    (1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
    disc_push!(S, g, gi(S, g, iHAND(p, h)))
    hand_remove!(S, g, p, h)
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end

function as_olive_backed_sunbird!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    st, face = as_select_roll!(S, g, KA_MY_DIE, KA_MY_DIE + 1)
    st == R_CHOICE && return R_CHOICE
    mf = st == AS_ROLLED
    if st == AS_ROLLED
        f = face_food1(face); f2 = face_food2(face)
        if f2 != 0
            fi = pc_find(S, g, KA_MY_DIE_FOOD)
            if fi == 0
                rqv_clear!(S, g); rqv_add!(S, g, A_FOOD + f - 1); rqv_add!(S, g, A_FOOD + f2 - 1)
                return request_custom!(S, g, KA_MY_DIE_FOOD, CT_FOOD)
            end
            f = pc_val(S, g, fi)
        end
        if pc_find(S, g, KA_MY_GAINED) == 0
            gain_food_from_supply!(S, g, p, f, 1)
            pc_set_internal!(S, g, KA_MY_GAINED, T_BOOL, 1)
        end
    end
    answered, ow = binary_answer(S, g, KA_OPP_WANTS)
    answered || return request_binary!(S, g, KA_OPP_WANTS, q)
    if ow
        st, face = as_select_roll!(S, g, KA_OPP_DIE, KA_OPP_DIE_ROLL, 0, 0, q)
        st == R_CHOICE && return R_CHOICE
        if st == AS_ROLLED
            f = face_food1(face); f2 = face_food2(face)
            if f2 != 0
                fi = pc_find(S, g, KA_OPP_DIE_FOOD)
                if fi == 0
                    rqv_clear!(S, g); rqv_add!(S, g, A_FOOD + f - 1); rqv_add!(S, g, A_FOOD + f2 - 1)
                    return request_custom!(S, g, KA_OPP_DIE_FOOD, CT_FOOD, q)
                end
                f = pc_val(S, g, fi)
            end
            ai!(S, g, iFOOD(q, f), 1)
        end
    end
    mf && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_plumbeous_redstart!(S, C, g)
    p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p), cards_available(S, g) > 1); st == R_CHOICE && return R_CHOICE
    if can_draw(S, g)
        hand_push!(S, g, p, draw_from_deck!(S, g))
        si!(S, g, F_RES_CARD, 1)
    end
    if take && can_draw(S, g)
        c = draw_from_deck!(S, g)
        (cv(C, c, C_FC) > 0 || cv(C, c, C_FC + 1) > 0) ? hand_push!(S, g, opp(p), c) : disc_push!(S, g, c)
    end
    return R_SUCCESS
end

function as_red_avadavat!(S, C, g)
    p = ctx_player(S, g)
    gd = pc_find(S, g, K_DONE_PFX + KA_CARD_TO_GIVE) > 0
    if !gd
        (hand_len(S, g, p) == 0 || !any_source(S, g)) && return R_SUCCESS
        answered, give = binary_answer(S, g, KA_GIVE_CARD)
        answered || return request_binary!(S, g, KA_GIVE_CARD)
        give || return R_SUCCESS
        i = pc_find(S, g, KA_CARD_TO_GIVE)
        i == 0 && return request_choice!(S, g, KA_CARD_TO_GIVE, CT_HAND, hand_len(S, g, p), false)
        h = pc_val(S, g, i) + 1
        (1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
        st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
        gc = hand_remove!(S, g, p, h)
        take ? hand_push_known!(S, g, opp(p), gc) : disc_push!(S, g, gc)
        pc_set_internal!(S, g, K_DONE_PFX + KA_CARD_TO_GIVE, T_BOOL, 1)
    end
    st, d = draw_tray_or_deck_k!(S, C, g, 2)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function as_red_junglefowl!(S, C, g)
    p = ctx_player(S, g)
    r = opt_gain_k!(S, g, total_eggs(S, g, p) < 6 && egg_room(S, C, g, p, ctx_bird(S, g))); r != 0 && return r
    total_eggs(S, g, p) < 6 && si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, ctx_bird(S, g), 1))
    return R_SUCCESS
end

function as_red_vented_bulbul!(S, C, g)
    p = ctx_player(S, g)
    r = opt_gain_k!(S, g, gi(S, g, iFOOD(p, FD_FRUIT)) >= 1 && egg_room(S, C, g, p, ctx_bird(S, g))); r != 0 && return r
    gi(S, g, iFOOD(p, FD_FRUIT)) >= 1 && si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, ctx_bird(S, g), 1))
    return R_SUCCESS
end

as_red_wattled_lapwing!(S, C, g) = as_tray_discard_egg!(S, C, g, false)
function as_tray_discard_egg!(S, C, g, grass)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    pc_find(S, g, K_DONE_PFX + K_USE_GAIN) > 0 && return as_tray_egg!(S, C, g, p, k)
    av = 0
    for t in 1:3
        gi(S, g, iTRAY(t)) != 0 && (av |= 1 << (t - 1))
    end
    av == 0 && return R_SUCCESS
    sc = as_geti(S, g, KA_SEL_COUNT, 0)
    for _ in 1:4
        ci = pc_find(S, g, KA_CARDS_TO_DISCARD)
        sel = 0
        for m in 1:(ci == 0 ? 0 : as_llen(S, g, ci))
            sel |= 1 << (as_lget(S, g, ci, m) - 1)
        end
        rem = av & ~sel
        rem == 0 && break
        key = as_fam(S, g, KA_SELECT_CARD - 1, sc + 1, 4)
        key == 0 && return R_FAIL
        si = pc_find(S, g, key)
        si == 0 && return request_choice!(S, g, key, CT_NUMERIC, count_ones(rem), true)
        pc_isnothing(S, g, si) && break
        c = pc_val(S, g, si) + 1
        (1 <= c <= count_ones(rem)) && as_list_push!(S, g, KA_CARDS_TO_DISCARD, T_LINT, nth_die(rem, c))
        sc += 1
        pc_set_internal!(S, g, KA_SEL_COUNT, T_INT, sc)
    end
    ci = pc_find(S, g, KA_CARDS_TO_DISCARD)
    (ci == 0 || as_llen(S, g, ci) == 0) && return R_SUCCESS
    pred = false
    for m in 1:as_llen(S, g, ci)
        t = as_lget(S, g, ci, m); c = gi(S, g, iTRAY(t))
        if c != 0
            (grass ? has_hab(C, c, GRASSLAND) : cv(C, c, C_PRED) == 1) && (pred = true)
            si!(S, g, iTRAY(t), 0); disc_push!(S, g, c)
        end
    end
    for t in 1:3
        (gi(S, g, iTRAY(t)) == 0 && can_draw(S, g)) && si!(S, g, iTRAY(t), draw_from_deck!(S, g))
    end
    pred || return R_SUCCESS
    OPTIONAL_GAINS && pc_set_internal!(S, g, K_DONE_PFX + K_USE_GAIN, T_BOOL, 1)
    return as_tray_egg!(S, C, g, p, k)
end
function as_tray_egg!(S, C, g, p, k)
    r = opt_gain_k!(S, g, egg_room(S, C, g, p, k)); r != 0 && return r
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end

function as_rhinoceros_auklet!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    as_pick_dice!(S, g, k_die_i(1), 2) == R_CHOICE && return R_CHOICE
    fish = false
    for d in 1:2
        st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
        st == R_CHOICE && return R_CHOICE
        (st == AS_ROLLED && face_has_food(face, FD_FISH)) && (fish = true)
    end
    fc = 0
    if !as_flag(S, g, KA_CACHED)
        fish && (cache_food_on_bird!(S, g, p, k, FD_FISH, 1); fc = 1)
        pc_set_internal!(S, g, KA_CACHED, T_BOOL, 1)
    end
    for t in 1:2
        q = t == 1 ? p : opp(p)
        hand_len(S, g, q) == 0 && continue
        wi = pc_find(S, g, KA_P_WANTS_FISH + q)
        wi == 0 && return request_choice!(S, g, KA_P_WANTS_FISH + q, CT_BINARY, 2, false, q == p ? 0 : q)
        pc_istrue(S, g, wi) || continue
        ci = pc_find(S, g, KA_P_CARD + q)
        ci == 0 && return request_choice!(S, g, KA_P_CARD + q, CT_HAND, hand_len(S, g, q), true, q == p ? 0 : q)
        if !pc_isnothing(S, g, ci) && pc_find(S, g, KA_P_TRADED + q) == 0
            h = pc_val(S, g, ci) + 1
            if 1 <= h <= hand_len(S, g, q)
                disc_push!(S, g, gi(S, g, iHAND(q, h)))
                hand_remove!(S, g, q, h)
                ai!(S, g, iFOOD(q, FD_FISH), 1)
            end
            pc_set_internal!(S, g, KA_P_TRADED + q, T_BOOL, 1)
        end
    end
    si!(S, g, F_RES_FOOD, fc)
    fish && pred_hit!(S, g)
    return R_SUCCESS
end

function as_rock_pigeon!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    te = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        as_any_capacity(S, C, g, q) || continue
        key = KA_P_EGG_BIRD + q
        i = pc_find(S, g, key)
        i == 0 && return request_positions!(S, g, key, CT_BOARD, as_cap_mask(S, C, g, q), OPTIONAL_OTHER && q != p, q == p ? 0 : q)
        as_flag(S, g, KA_P_EGG_LAID + q) && continue
        if !pc_isnothing(S, g, i)
            j = pc_val(S, g, i) + 1
            if 1 <= j <= n_birds(S, g, q) && as_has_cap(S, C, g, q, j)
                ai!(S, g, iBEGG(q, j), 1)
                pc_set_internal!(S, g, KA_P_EGG_LAID + q, T_BOOL, 1)
                q == p && (te += 1)
            end
        end
    end
    if as_any_capacity(S, C, g, p)
        i = pc_find(S, g, KA_ADD_EGG_BIRD)
        i == 0 && return request_positions!(S, g, KA_ADD_EGG_BIRD, CT_BOARD, as_cap_mask(S, C, g, p), false)
        if !pc_isnothing(S, g, i)
            j = pc_val(S, g, i) + 1
            if 1 <= j <= n_birds(S, g, p) && as_has_cap(S, C, g, p, j)
                ai!(S, g, iBEGG(p, j), 1); te += 1
            end
        end
    end
    si!(S, g, F_RES_EGG, te)
    return R_SUCCESS
end

function as_rook_cache!(S, C, g, p, k)
    st, f = as_select_food!(S, g, KA_CACHE_FOOD, as_cache_mask(S, C, g, p, k))
    st == R_CHOICE && return (R_CHOICE, false)
    f == 0 && return (0, false)
    pay_src_k!(S, C, g, p, f, 1, k) == R_CHOICE && return (R_CHOICE, false)
    spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1, false, k)
    cache_food_on_bird!(S, g, p, k, f, 1)
    return (0, true)
end

function as_rook!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    hf = as_cache_mask(S, C, g, p, k) != 0; hc = hand_len(S, g, p) > 0
    (hf || hc) || return R_SUCCESS
    did = false
    if hf && hc
        answered, ch = binary_answer(S, g, KA_CACHE_OR_TUCK)
        answered || return request_binary!(S, g, KA_CACHE_OR_TUCK)
        if ch
            st, did = as_rook_cache!(S, C, g, p, k)
        else
            st, did = as_tuck_hand!(S, C, g, KA_TUCK_HAND)
        end
    elseif hf
        st, did = as_rook_cache!(S, C, g, p, k)
    else
        st, did = as_tuck_hand!(S, C, g, KA_TUCK_HAND)
    end
    st == R_CHOICE && return R_CHOICE
    if did
        t = tuck_card_from_deck!(S, g, p, k, 1)
        t > 0 && si!(S, g, F_RES_TUCK, t)
    end
    return R_SUCCESS
end

function as_rosy_starling!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    hi = pc_find(S, g, KA_HAND_SIZE)
    hs = hi > 0 ? pc_val(S, g, hi) : hand_len(S, g, p)
    hi == 0 && pc_set_internal!(S, g, KA_HAND_SIZE, T_INT, hs)
    hs == 0 && return R_SUCCESS
    mt = min(3, hs)
    ti = pc_find(S, g, KA_TUCK_COUNT)
    ti == 0 && return request_choice!(S, g, KA_TUCK_COUNT, CT_NUMERIC, mt + 1, false)
    nt = pc_isnothing(S, g, ti) ? 0 : pc_val(S, g, ti)
    nt == 0 && return R_SUCCESS
    nt = min(nt, mt)
    tucked = 0; chs = hs
    for i in 1:nt
        ki = pc_find(S, g, KA_TUCK_CARD_I + i)
        if ki == 0
            chs > 0 && return request_choice!(S, g, KA_TUCK_CARD_I + i, CT_HAND, chs, false)
            break
        end
        c = pc_val(S, g, ki)
        if !pc_isnothing(S, g, ki) && 0 <= c < chs
            if pc_find(S, g, K_DONE_PFX + KA_TUCK_CARD_I + i) == 0
                tuck_from_hand!(S, g, p, k, c + 1)
                pc_set_internal!(S, g, K_DONE_PFX + KA_TUCK_CARD_I + i, T_BOOL, 1)
            end
            tucked += 1; chs -= 1
        end
    end
    tucked >= 1 && (gain_food_from_supply!(S, g, p, FD_INV, 1); si!(S, g, F_RES_FOOD, 1))
    tucked > 0 && si!(S, g, F_RES_TUCK, tucked)
    return R_SUCCESS
end

function as_sarus_crane!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    (!answered && !can_draw(S, g)) && return R_SUCCESS
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    nc = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        any_eggs(S, g, q) || continue
        wk = KA_P_WANTS + q
        wi = pc_find(S, g, wk)
        (wi == 0 && !can_draw(S, g)) && continue
        wi == 0 && return q == p ? request_binary!(S, g, wk) : request_choice!(S, g, wk, CT_BINARY, 2, false, q)
        pc_istrue(S, g, wi) || continue
        bk = KA_P_BIRD_RM + q
        if q == p
            st, rm = as_remove_egg_choice!(S, C, g, bk)
            st == R_CHOICE && return R_CHOICE
            rm || continue
        end
        if pc_find(S, g, bk) == 0
            q == p && continue
            em = 0
            for j in 1:n_birds(S, g, q)
                gi(S, g, iBEGG(q, j)) > 0 && (em |= 1 << (j - 1))
            end
            return request_positions!(S, g, bk, CT_BOARD, em, false, q)
        end
        ak = KA_P_APPLIED + q
        if pc_find(S, g, ak) == 0
            rm2 = q == p
            if q != p
                bi = pc_find(S, g, bk)
                if bi > 0 && !pc_isnothing(S, g, bi)
                    j = pc_val(S, g, bi) + 1
                    (1 <= j <= n_birds(S, g, q) && gi(S, g, iBEGG(q, j)) > 0) && (ai!(S, g, iBEGG(q, j), -1); rm2 = true)
                end
            end
            (rm2 && can_draw(S, g)) && (hand_push!(S, g, q, draw_from_deck!(S, g)); nc += 1)
            pc_set!(S, g, ak, T_BOOL, 1)
        end
    end
    si!(S, g, F_RES_CARD, nc)
    return R_SUCCESS
end

function as_satyr_tragopan!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBEGG(p, k)) >= cv(C, bird_card(S, g, p, k), C_EGGLIM) && return R_SUCCESS
    hand_len(S, g, p) == 0 && return R_SUCCESS
    answered, give = binary_answer(S, g, KA_GIVE_CARD)
    answered || return request_binary!(S, g, KA_GIVE_CARD)
    give || return R_SUCCESS
    i = pc_find(S, g, KA_CARD_TO_GIVE)
    i == 0 && return request_choice!(S, g, KA_CARD_TO_GIVE, CT_HAND, hand_len(S, g, p), false)
    ch = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
    (ch < 0 || ch >= hand_len(S, g, p)) && (ch = 0)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    gc = hand_remove!(S, g, p, ch + 1)
    take ? hand_push_known!(S, g, opp(p), gc) : disc_push!(S, g, gc)
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 2))
    return R_SUCCESS
end

function as_scaly_breasted_munia!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    answered, seed = binary_answer(S, g, KA_GAIN_SEED)
    if !answered
        can_draw(S, g) && return request_binary!(S, g, KA_GAIN_SEED)
        seed = true
    end
    if seed
        gain_food_from_supply!(S, g, p, FD_SEED, 1)
        si!(S, g, F_RES_FOOD, 1)
    else
        t = tuck_card_from_deck!(S, g, p, k, 1)
        t > 0 && si!(S, g, F_RES_TUCK, t)
    end
    return R_SUCCESS
end

function as_sri_lanka_frogmouth!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    if pc_find(S, g, KA_ROLLED) == 0
        st, face = as_select_roll!(S, g, k_die_i(1), k_die_i(1) + 1)
        st == R_CHOICE && return R_CHOICE
        if st == AS_ROLLED
            pc_set_internal!(S, g, KA_ROLLED, T_DIE, face)
            pc_set_internal!(S, g, KA_ROLLED_INV, T_BOOL, face_has_food(face, FD_INV) ? 1 : 0)
        else
            pc_set_internal!(S, g, KA_ROLLED, T_DIE, 4)
            pc_set_internal!(S, g, KA_ROLLED_INV, T_BOOL, 0)
        end
    end
    if as_flag(S, g, KA_ROLLED_INV) && pc_find(S, g, KA_CACHED) == 0
        cache_food_on_bird!(S, g, p, k, FD_INV, 1)
        pc_set_internal!(S, g, KA_CACHED, T_BOOL, 1)
    end
    for t in 1:2
        q = t == 1 ? p : opp(p)
        dk = KA_PL_DISCARD + q
        if pc_find(S, g, dk) == 0
            hand_len(S, g, q) > 0 && return request_binary!(S, g, dk, q == p ? 0 : q)
            pc_set!(S, g, dk, T_BOOL, 0)
        end
        if as_flag(S, g, dk) && pc_find(S, g, KA_PL_DONE + q) == 0
            if hand_len(S, g, q) > 0
                ck = KA_PL_CARD + q
                ci = pc_find(S, g, ck)
                ci == 0 && return request_choice!(S, g, ck, CT_HAND, hand_len(S, g, q), false, q == p ? 0 : q)
                c = pc_val(S, g, ci)
                if !pc_isnothing(S, g, ci) && 0 <= c < hand_len(S, g, q)
                    disc_push!(S, g, gi(S, g, iHAND(q, c + 1)))
                    hand_remove!(S, g, q, c + 1)
                    ai!(S, g, iFOOD(q, FD_INV), 1)
                    FANPACKS && fan_gain!(S, g, q, FD_INV)
                end
            end
            pc_set!(S, g, KA_PL_DONE + q, T_BOOL, 1)
        end
    end
    pc_find(S, g, KA_CACHED) > 0 && si!(S, g, F_RES_FOOD, 1)
    pc_find(S, g, KA_CACHED) > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

function as_verditer_flycatcher!(S, C, g)
    if gi(S, g, F_INVFEED) == 1
        gain_food_from_supply!(S, g, ctx_player(S, g), FD_FRUIT, 1)
        si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function as_white_browed_tit_warbler!(S, C, g)
    p = ctx_player(S, g)
    nf = 0
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == FOREST && gi(S, g, iBEGG(p, j)) > 0) && (nf += 1)
    end
    nf == 0 && return R_SUCCESS
    if pc_find(S, g, KA_ROLLED) == 0
        as_pick_dice!(S, g, k_die_i(1), nf) == R_CHOICE && return R_CHOICE
        nfood = 0
        for d in 1:nf
            st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
            st == R_CHOICE && return R_CHOICE
            st == AS_ROLLED && (nfood += face_food2(face) > 0 ? 2 : 1)
        end
        pc_set_internal!(S, g, KA_ROLLED, T_BOOL, 1)
        j = pc_set_list!(S, g, KA_ROLLED_FOODS, T_LFOOD, nfood; internal = true)
        m = 0
        for d in 1:nf
            st, face = as_select_roll!(S, g, k_die_i(d), k_die_i(d) + 1, d - 1)
            st == AS_ROLLED || continue
            m += 1; si!(S, g, iPCL(j + m), face_food1(face))
            face_food2(face) > 0 && (m += 1; si!(S, g, iPCL(j + m), face_food2(face)))
        end
    end
    i = pc_find(S, g, KA_ROLLED_FOODS)
    n = i == 0 ? 0 : as_llen(S, g, i)
    n == 0 && return R_SUCCESS
    um = 0
    for m in 1:n
        um |= 1 << (as_lget(S, g, i, m) - 1)
    end
    if count_ones(um) == 1
        gain_food_from_supply!(S, g, p, trailing_zeros(um) + 1, 1)
        si!(S, g, F_RES_FOOD, 1)
        return R_SUCCESS
    end
    st, f = as_select_food!(S, g, KA_CHOOSE_FOOD, um)
    st == R_CHOICE && return R_CHOICE
    if f != 0 && (um >> (f - 1)) & 1 == 1
        gain_food_from_supply!(S, g, p, f, 1)
        si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function as_white_crested_laughingthrush!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    td = pc_find(S, g, KA_TUCKED) > 0
    (hand_len(S, g, p) == 0 && !td) && return R_SUCCESS
    answered, use = binary_answer(S, g, KA_TUCK_CARD)
    answered || return request_binary!(S, g, KA_TUCK_CARD)
    use || return R_SUCCESS
    hs = hand_len(S, g, p)
    i = pc_find(S, g, KA_CARD_CHOICE)
    i == 0 && return request_choice!(S, g, KA_CARD_CHOICE, CT_HAND, hs, false)
    c = pc_val(S, g, i)
    if !td
        (!pc_isnothing(S, g, i) && 0 <= c < hs) || return R_SUCCESS
        tuck_from_hand!(S, g, p, k, c + 1)
        pc_set_internal!(S, g, KA_TUCKED, T_BOOL, 1)
    end
    si!(S, g, F_RES_TUCK, 1)
    st = gain_food_from_feeder_k!(S, C, g, KA_LT_RESET, 0, ctx_player(S, g), 0, 0b1011)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_willow_tit!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    av = 0
    dice_with_food(S, g, FD_INV) != 0 && (av |= 1 << (FD_INV - 1))
    dice_with_food(S, g, FD_SEED) != 0 && (av |= 1 << (FD_SEED - 1))
    dice_with_food(S, g, FD_FRUIT) != 0 && (av |= 1 << (FD_FRUIT - 1))
    av == 0 && return R_SUCCESS
    if count_ones(av) == 1
        f = trailing_zeros(av) + 1
    else
        st, f = as_select_food!(S, g, KA_FOOD_CHOICE, av)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
    end
    st = take_die_for_food_k!(S, C, g, f, KA_FEEDER_DIE_DIE, 0)
    st == R_CHOICE && return R_CHOICE
    st != GF_OK && return R_SUCCESS
    cache_food_on_bird!(S, g, p, k, f, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function as_yellow_bittern!(S, C, g)
    p = ctx_player(S, g)
    gi(S, g, iTRAY(2)) == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_TAKE_CARD)
    i == 0 && return request_choice!(S, g, KA_TAKE_CARD, CT_BINARY, 2, true)
    (pc_isnothing(S, g, i) || as_eq0(S, g, i)) && return R_SUCCESS
    hk_set!(S, g, gi(S, g, iTRAY(2)))
    hand_push!(S, g, p, gi(S, g, iTRAY(2)))
    si!(S, g, iTRAY(2), 0)
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function as_zebra_dove!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    el = 0
    for t in 1:2
        q = t == 1 ? p : opp(p)
        food_avail(S, C, g, q, FD_SEED, 0, pay_md(S, g, q)) < 1 && continue
        as_any_capacity(S, C, g, q) || continue
        rp = q == p ? 0 : q
        wk = KA_P_WANTS + q
        wi = pc_find(S, g, wk)
        wi == 0 && return q == p ? request_binary!(S, g, wk) : request_choice!(S, g, wk, CT_BINARY, 2, false, q)
        pc_istrue(S, g, wi) || continue
        bk = KA_P_BIRD + q
        bi = pc_find(S, g, bk)
        bi == 0 && return request_positions!(S, g, bk, CT_BOARD, as_cap_mask(S, C, g, q), false, rp)
        ak = KA_P_APPLIED + q
        if pc_find(S, g, ak) == 0
            pay_src_k!(S, C, g, q, FD_SEED, 1, 0, pay_md(S, g, q)) == R_CHOICE && return R_CHOICE
            bi = pc_find(S, g, bk)
            spend_food_any!(S, C, g, q, FD_SEED, WETLAND, 1, false, 0, pay_md(S, g, q))
            if !pc_isnothing(S, g, bi)
                j = pc_val(S, g, bi) + 1
                (1 <= j <= n_birds(S, g, q) && as_has_cap(S, C, g, q, j)) && (ai!(S, g, iBEGG(q, j), 1); el += 1)
            end
            pc_set!(S, g, ak, T_BOOL, 1)
        end
    end
    si!(S, g, F_RES_EGG, el)
    return R_SUCCESS
end

function as_asian_emerald_dove!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); col = gi(S, g, iBCOL(p, k)); tm = 0
    for j in 1:n_birds(S, g, p)
        (j != k && gi(S, g, iBCOL(p, j)) == col) && (tm |= 1 << (j - 1))
    end
    return lay_each_k!(S, C, g, tm, 2)
end

function as_coop_discard!(S, C, g, q)
    d = as_geti(S, g, KA_OPP_DISCARDED, 0)
    for _ in 1:2
        d < 2 || break
        tf = total_food_avail(S, C, g, q, MD_ANY); te = total_eggs(S, g, q); tc = hand_len(S, g, q)
        tf + te + tc == 0 && return 0
        nopt = (tf > 0 ? 1 : 0) + (te > 0 ? 1 : 0) + (tc > 0 ? 1 : 0)
        ri = pc_find(S, g, KA_OPP_RES + d)
        ri == 0 && return request_choice!(S, g, KA_OPP_RES + d, CT_NUMERIC, nopt, false, q)
        rc = pc_isnothing(S, g, ri) ? 0 : pc_val(S, g, ri)
        (rc < 0 || rc >= nopt) && (rc = 0)
        typ = 0; c = -1
        tf > 0 && (c += 1; c == rc && typ == 0 && (typ = 1))
        te > 0 && (c += 1; c == rc && typ == 0 && (typ = 2))
        tc > 0 && (c += 1; c == rc && typ == 0 && (typ = 3))
        if typ == 1
            fi = pc_find(S, g, KA_OPP_FOOD + d)
            if fi == 0
                n = 0
                for f in (FD_SEED, FD_INV, FD_FISH, FD_FRUIT, FD_RODENT, NECTAR)
                    food_avail(S, C, g, q, f, 0, MD_ANY) > 0 && (n += 1)
                end
                j = pc_set_list!(S, g, KA_AVAIL_FOOD + d, T_LFOOD, n; internal = true)
                m = 0
                for f in (FD_SEED, FD_INV, FD_FISH, FD_FRUIT, FD_RODENT, NECTAR)
                    food_avail(S, C, g, q, f, 0, MD_ANY) > 0 && (m += 1; si!(S, g, iPCL(j + m), f))
                end
                fm = 0
                for f in 1:6
                    food_avail(S, C, g, q, f, 0, MD_ANY) > 0 && (fm |= 1 << (f - 1))
                end
                return request_positions!(S, g, KA_OPP_FOOD + d, CT_FOOD, fm, false, q)
            end
            ai = pc_find(S, g, KA_AVAIL_FOOD + d)
            ai == 0 && (si!(S, g, F_ERR, AS_ERR_COOP); return R_FAIL)
            if pc_tag(S, g, fi) == T_FOOD
                ft = pc_val(S, g, fi)
            else
                v = pc_val(S, g, fi)
                ft = (pc_tag(S, g, fi) != T_INT || v < 0 || v >= as_llen(S, g, ai)) ? as_lget(S, g, ai, 1) : as_lget(S, g, ai, v + 1)
            end
            pay_src_k!(S, C, g, q, ft, 1, 0, MD_ANY) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, q, ft, WETLAND, 1, true, 0, MD_ANY)
        elseif typ == 2
            ei = pc_find(S, g, KA_OPP_EGG_BIRD + d)
            if ei == 0
                n = 0
                for j in 1:n_birds(S, g, q)
                    gi(S, g, iBEGG(q, j)) > 0 && (n += 1)
                end
                jj = pc_set_list!(S, g, KA_BIRDS_EGGS + d, T_LBIRD, n; internal = true)
                m = 0; em = 0
                for j in 1:n_birds(S, g, q)
                    gi(S, g, iBEGG(q, j)) > 0 && (m += 1; si!(S, g, iPCL(jj + m), 100 * q + j); em |= 1 << (j - 1))
                end
                return request_positions!(S, g, KA_OPP_EGG_BIRD + d, CT_BOARD, em, false, q)
            end
            bl = pc_find(S, g, KA_BIRDS_EGGS + d)
            bl == 0 && (si!(S, g, F_ERR, AS_ERR_COOP); return R_FAIL)
            bc = pc_isnothing(S, g, ei) ? -1 : pc_val(S, g, ei)
            j = bc + 1
            (1 <= j <= n_birds(S, g, q) && gi(S, g, iBEGG(q, j)) > 0) || (j = as_lget(S, g, bl, 1) % 100)
            ai!(S, g, iBEGG(q, j), -1)
        else
            ci = pc_find(S, g, KA_OPP_CARD + d)
            ci == 0 && return request_choice!(S, g, KA_OPP_CARD + d, CT_HAND, hand_len(S, g, q), false, q)
            cc = pc_isnothing(S, g, ci) ? 0 : pc_val(S, g, ci)
            (cc < 0 || cc >= hand_len(S, g, q)) && (cc = 0)
            disc_push!(S, g, hand_remove!(S, g, q, cc + 1))
        end
        d += 1
        pc_set_internal!(S, g, KA_OPP_DISCARDED, T_INT, d)
    end
    return 0
end

function as_keep_bonus_from!(S, g, q, i, ki)
    n = as_llen(S, g, i)
    ch = keep_bonus_idx(S, g, ki, n)
    ch >= 0 && bonus_push!(S, g, q, as_lget(S, g, i, ch + 1))
    for m in 1:n
        m - 1 != ch && bdisc_push!(S, g, as_lget(S, g, i, m))
    end
end
function as_pop_bonus_list!(S, g, key, nmax)
    n = min(nmax, bonus_available(S, g))
    j = pc_set_list!(S, g, key, T_LBONUS, n; internal = true)
    for m in 1:n
        si!(S, g, iPCL(j + m), draw_bonus_card!(S, g))
    end
    return pc_find(S, g, key)
end

function as_draw_bonus_list2!(S, g, key)
    b1 = draw_bonus_card!(S, g)
    b2 = b1 == 0 ? 0 : draw_bonus_card!(S, g)
    n = (b1 != 0) + (b2 != 0)
    j = pc_set_list!(S, g, key, T_LBONUS, n; internal = true)
    n >= 1 && si!(S, g, iPCL(j + 1), b1)
    n >= 2 && si!(S, g, iPCL(j + 2), b2)
    return pc_find(S, g, key)
end

function as_coop_bonus_draw!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    pfx_fix6(ctx_pfx(S, g)) && si!(S, g, F_MARK, gi(S, g, F_MARK) | 1)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    if !as_flag(S, g, KA_OWNER_DONE)
        if pc_find(S, g, KA_DRAWN_BONUS) == 0 && bonus_available(S, g) == 0
            pc_set_internal!(S, g, KA_OWNER_DONE, T_BOOL, 1)
        else
            i = pc_find(S, g, KA_DRAWN_BONUS)
            i == 0 && (i = as_draw_bonus_list2!(S, g, KA_DRAWN_BONUS))
            n = as_llen(S, g, i)
            if n == 1 && !OPTIONAL_START
                bonus_push!(S, g, p, as_lget(S, g, i, 1))
                pc_set_internal!(S, g, KA_OWNER_DONE, T_BOOL, 1)
            elseif n >= 1
                ki = pc_find(S, g, KA_KEEP_BONUS)
                ki == 0 && return request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, n, OPTIONAL_START)
                as_keep_bonus_from!(S, g, p, i, ki)
                pc_set_internal!(S, g, KA_OWNER_DONE, T_BOOL, 1)
            end
        end
    end
    as_flag(S, g, KA_OWNER_DONE) || return R_SUCCESS
    as_flag(S, g, KA_OPPONENT_DONE) && return R_SUCCESS
    tot = total_food_avail(S, C, g, q, MD_ANY) + total_eggs(S, g, q) + hand_len(S, g, q)
    if pc_find(S, g, KA_OPP_PART) == 0 && (tot < 2 || bonus_available(S, g) == 0)
        pc_set_internal!(S, g, KA_OPPONENT_DONE, T_BOOL, 1)
        return R_SUCCESS
    end
    pi = pc_find(S, g, KA_OPP_PART)
    pi == 0 && return request_choice!(S, g, KA_OPP_PART, CT_BINARY, 2, false, q)
    if !pc_eq1(S, g, pi)
        pc_set_internal!(S, g, KA_OPPONENT_DONE, T_BOOL, 1)
        return R_SUCCESS
    end
    rd = as_coop_discard!(S, C, g, q)
    rd == 0 || return rd
    if !as_flag(S, g, KA_OPP_CARDS_DRAWN)
        as_draw_bonus_list2!(S, g, KA_OPP_BONUS)
        pc_set_internal!(S, g, KA_OPP_CARDS_DRAWN, T_BOOL, 1)
    end
    oi = pc_find(S, g, KA_OPP_BONUS)
    n = as_llen(S, g, oi)
    if n == 0
        pc_set_internal!(S, g, KA_OPPONENT_DONE, T_BOOL, 1)
    elseif n == 1 && !OPTIONAL_START
        bonus_push!(S, g, q, as_lget(S, g, oi, 1))
        pc_set_internal!(S, g, KA_OPPONENT_DONE, T_BOOL, 1)
    else
        ki = pc_find(S, g, KA_OPP_KEEP_BONUS)
        ki == 0 && return request_choice!(S, g, KA_OPP_KEEP_BONUS, CT_NUMERIC, n, OPTIONAL_START, q)
        as_keep_bonus_from!(S, g, q, oi, ki)
        pc_set_internal!(S, g, KA_OPPONENT_DONE, T_BOOL, 1)
    end
    return R_SUCCESS
end

function as_desert_finch!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    n = 0
    for j in 1:n_birds(S, g, p)
        (j != k && gi(S, g, iBHAB(p, j)) == GRASSLAND) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    if OPTIONAL_GAINS
        n = min(n, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
        n <= 0 && return R_SUCCESS
        i = pc_find(S, g, KO_EGGS_TO_LAY)
        i == 0 && return request_count!(S, g, KO_EGGS_TO_LAY, n, false)
        n = clamp(pc_val(S, g, i), 0, n)
    end
    lay_egg_on_bird!(S, C, g, p, k, n)
    return R_SUCCESS
end

function as_eurasian_hoopoe!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    answered, act = binary_answer(S, g, KA_ACTIVATE_STEAL)
    answered || return request_binary!(S, g, KA_ACTIVATE_STEAL)
    act || return R_SUCCESS
    stl = pc_find(S, g, KA_STOLE + q) > 0
    if stl || gi(S, g, iFOOD(q, FD_INV)) > 0
        if !stl
            ai!(S, g, iFOOD(q, FD_INV), -1); ai!(S, g, iFOOD(p, FD_INV), 1)
            FANPACKS && fan_gain!(S, g, p, FD_INV)
            pc_set_internal!(S, g, KA_STOLE + q, T_BOOL, 1)
        end
        i = pc_find(S, g, KA_VICTIM_WILD + q)
        i == 0 && return request_choice!(S, g, KA_VICTIM_WILD + q, CT_FOOD, 6, OPTIONAL_OTHER, q)
        if !pc_isnothing(S, g, i) && pc_find(S, g, KA_COMP + q) == 0
            ai!(S, g, iFOOD(q, pc_val(S, g, i)), 1)
            pc_set_internal!(S, g, KA_COMP + q, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_golden_pheasant!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    for n in 1:2
        for t in 1:2
            q = t == 1 ? p : opp(p)
            as_any_capacity(S, C, g, q) || continue
            key = KA_PEGG + 2 * (q - 1) + (n - 1)
            i = pc_find(S, g, key)
            i == 0 && return request_positions!(S, g, key, CT_BOARD, as_cap_mask(S, C, g, q), OPTIONAL_OTHER && q != p, q == p ? 0 : q)
            if pc_find(S, g, key + 4) == 0
                if !pc_isnothing(S, g, i)
                    j = pc_val(S, g, i) + 1
                    (1 <= j <= n_birds(S, g, q) && as_has_cap(S, C, g, q, j)) && ai!(S, g, iBEGG(q, j), 1)
                end
                pc_set!(S, g, key + 4, T_BOOL, 1)
            end
        end
    end
    for n in 1:2
        as_any_capacity(S, C, g, p) || break
        key = KA_ADD_EGG + n
        i = pc_find(S, g, key)
        i == 0 && return request_positions!(S, g, key, CT_BOARD, as_cap_mask(S, C, g, p), false)
        if pc_find(S, g, key + 2) == 0
            if !pc_isnothing(S, g, i)
                j = pc_val(S, g, i) + 1
                (1 <= j <= n_birds(S, g, p) && as_has_cap(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
            end
            pc_set!(S, g, key + 2, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_bonus_delete!(S, g, p, m)
    n = gi(S, g, iBONLEN(p))
    for t in m:n-1
        si!(S, g, iBON(p, t), gi(S, g, iBON(p, t + 1)))
    end
    si!(S, g, iBON(p, n), 0); si!(S, g, iBONLEN(p), n - 1)
end

function as_score_bonus_cache!(S, C, g, crane)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    nb = gi(S, g, iBONLEN(p))
    nb == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_SCORE_CARD)
    i == 0 && return request_choice!(S, g, KA_SCORE_CARD, CT_NUMERIC, nb, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    ci = pc_val(S, g, i)
    (ci < 0 || ci >= nb) && (ci = 0)
    b = gi(S, g, iBON(p, ci + 1))
    sc = bonus_score(S, C, g, p, b)
    if !crane
        cache_food_on_bird!(S, g, p, k, FD_SEED, sc)
        return R_SUCCESS
    end
    if OPTIONAL_GAINS
        left = as_geti(S, g, KA_CACHED_COUNT, sc)
        i = pc_find(S, g, KA_CACHE_POINT)
        if i > 0
            f = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i); pc_delete!(S, g, i)
            f != 0 && cache_food_on_bird!(S, g, p, k, f, 1)
            left = f == 0 ? 0 : left - 1
        end
        pc_set_internal!(S, g, KA_CACHED_COUNT, T_INT, left)
        left > 0 && return request_positions!(S, g, KA_CACHE_POINT, CT_FOOD, FOODS_ALL6, true)
    else
        st, f = as_select_food!(S, g, KA_CACHE_FOOD, FOODS_ALL6)
        st == R_CHOICE && return R_CHOICE
        f != 0 && cache_food_on_bird!(S, g, p, k, f, sc)
    end
    as_bonus_delete!(S, g, p, ci + 1)
    bdisc_push!(S, g, b)
    nb2 = draw_bonus_card!(S, g)
    nb2 != 0 && bonus_push!(S, g, p, nb2)
    return R_SUCCESS
end

function as_ibisbill!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    for t in 1:2
        q = t == 1 ? p : opp(p)
        (q == p || take) || continue
        can_draw(S, g) && hand_push!(S, g, q, draw_from_deck!(S, g))
        ai!(S, g, iFOOD(q, FD_INV), 1)
        FANPACKS && fan_gain!(S, g, q, FD_INV)
    end
    can_draw(S, g) && hand_push!(S, g, p, draw_from_deck!(S, g))
    return R_SUCCESS
end

function as_indian_peafowl!(S, C, g)
    p = ctx_player(S, g)
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    (!answered && !any_source(S, g)) && return R_SUCCESS
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    if pc_find(S, g, KA_DRAWN) == 0
        st, take = opt_other_k!(S, g, opp(p), cards_available(S, g) > 2); st == R_CHOICE && return R_CHOICE
        own = 0
        for t in 1:2, _ in 1:2
            q = t == 1 ? p : opp(p)
            if (q == p || take) && can_draw(S, g)
                hand_push!(S, g, q, draw_from_deck!(S, g)); q == p && (own += 1)
            end
        end
        pc_set_internal!(S, g, KA_DRAWN, T_INT, own)
    end
    draw_tray_or_deck_k!(S, C, g, 1)[1] == R_CHOICE && return R_CHOICE
    return R_SUCCESS
end

function as_rose_ringed_parakeet!(S, C, g)
    p = ctx_player(S, g); q = opp(p); own = ctx_card(S, g); nq = n_birds(S, g, q)
    m = 0
    for j in 1:nq
        c = bird_card(S, g, q, j)
        (cv(C, c, C_COLOR) == COL_WHITE && cv(C, c, C_POW) == 1 && c != own) && (m |= 1 << (j - 1))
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
    (1 <= t <= nq) || return R_SUCCESS
    tc = bird_card(S, g, q, t)
    (cv(C, tc, C_COLOR) == COL_WHITE && cv(C, tc, C_POW) == 1) || return R_SUCCESS
    si!(S, g, F_DLG_K, -t); si!(S, g, F_DLG_PFX, PFX_COPY)
    return R_DELEGATE
end

function as_play_bird_discount!(S, C, g, hab)
    i = pc_find(S, g, KA_DISCOUNT)
    i == 0 && return request_choice!(S, g, KA_DISCOUNT, CT_BINARY, 2, false)
    fd = pc_eq1(S, g, i) ? 1 : 0
    nf = hab == FOREST ? FD_INV : FD_SEED
    st = play_bird_from_power_k!(S, C, g, hab, fd * nf, 1 - fd)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function as_smew!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    st, nd = draw_tray_or_deck_k!(S, C, g, 4)
    st == R_CHOICE && return R_CHOICE
    nd == 0 && return R_SUCCESS
    nt = min(2, nd)
    for i in 1:nt
        key = KA_TUCK_CARD_I + i
        pc_find(S, g, K_DONE_PFX + key) > 0 && continue
        r = nd - (i - 1)
        hl = hand_len(S, g, p)
        h = hl - r + 1
        if r > nt - (i - 1) && hl <= 40
            m = 0
            for c in max(1, hl - r + 1):hl
                m |= 1 << (c - 1)
            end
            ki = pc_find(S, g, key)
            ki == 0 && return request_positions!(S, g, key, CT_HAND, m, false)
            v = pc_val(S, g, ki) + 1
            (hl - r + 1 <= v <= hl) && (h = v)
        end
        (1 <= h <= hl) && tuck_from_hand!(S, g, p, k, h)
        pc_set_internal!(S, g, K_DONE_PFX + key, T_BOOL, 1)
    end
    si!(S, g, F_RES_TUCK, nt)
    return R_SUCCESS
end

function as_white_headed_duck!(S, C, g)
    p = ctx_player(S, g)
    i = pc_find(S, g, KA_DRAWN_BONUS)
    if i == 0
        bonus_available(S, g) == 0 && return R_SUCCESS
        if min(3, bonus_available(S, g)) == 1 && !OPTIONAL_START
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
            return R_SUCCESS
        end
        i = as_pop_bonus_list!(S, g, KA_DRAWN_BONUS, 3)
    end
    ki = pc_find(S, g, KA_KEEP_BONUS)
    ki == 0 && return request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, as_llen(S, g, i), OPTIONAL_START)
    as_keep_bonus_from!(S, g, p, i, ki)
    return R_SUCCESS
end

function as_bearded_reedling!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); col = gi(S, g, iBCOL(p, k))
    n = 0
    for j in 1:n_birds(S, g, p)
        (j != k && gi(S, g, iBCOL(p, j)) == col && gi(S, g, iBEGG(p, j)) > 0) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    lay_egg_on_bird!(S, C, g, p, k, n)
    return R_SUCCESS
end

function as_black_stork!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    h = gi(S, g, iBHAB(p, k)); col = gi(S, g, iBCOL(p, k))
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == h || continue
        c = gi(S, g, iBCOL(p, j))
        ((c == col - 1 || c == col + 1) && as_has_cap(S, C, g, p, j)) && ai!(S, g, iBEGG(p, j), 1)
    end
    return R_SUCCESS
end

function as_black_naped_oriole!(S, C, g)
    p = ctx_player(S, g)
    count_ones(gi(S, g, iAU(p))) < 4 && return R_SUCCESS
    st, f = as_select_food!(S, g, KA_WILD_FOOD, FOODS_ALL6)
    st == R_CHOICE && return R_CHOICE
    if f != 0 && pc_find(S, g, KA_FOOD_GAINED) == 0
        gain_food_from_supply!(S, g, p, f, 1)
        pc_set_internal!(S, g, KA_FOOD_GAINED, T_BOOL, 1)
    end
    as_lay_egg_choice!(S, C, g, KA_EGG_BIRD) == R_CHOICE && return R_CHOICE
    draw_cards_from_deck!(S, g, p, 1)
    return R_SUCCESS
end

function as_brambling!(S, C, g)
    p = ctx_player(S, g)
    pc_find(S, g, KA_DRAWN) == 0 && pc_set_internal!(S, g, KA_DRAWN, T_INT, draw_cards_from_deck!(S, g, p, 2))
    hand_len(S, g, p) == 0 && return R_SUCCESS
    tc = as_geti(S, g, KA_TUCKED_COUNT, 0)
    mt = min(2, tc + hand_len(S, g, p))
    for _ in 1:2
        tc < mt || break
        st, t = as_tuck_hand!(S, C, g, KA_TUCK0 + tc)
        st == R_CHOICE && return R_CHOICE
        t || break
        tc += 1
        pc_set_internal!(S, g, KA_TUCKED_COUNT, T_INT, tc)
    end
    tc > 0 && si!(S, g, F_RES_TUCK, tc)
    return R_SUCCESS
end

function as_common_teal!(S, C, g)
    p = ctx_player(S, g)
    we = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == WETLAND && (we += gi(S, g, iBEGG(p, j)))
    end
    pc_find(S, g, KA_DRAWN) == 0 && pc_set_internal!(S, g, KA_DRAWN, T_INT, draw_cards_from_deck!(S, g, p, div(we, 3)))
    tc = as_geti(S, g, KA_TUCKED_COUNT, 0)
    if tc < 2 && hand_len(S, g, p) > 0
        st, t = as_tuck_hand!(S, C, g, KA_TUCK_CARD_I + tc + 1)
        st == R_CHOICE && return R_CHOICE
        if t
            pc_set_internal!(S, g, KA_TUCKED_COUNT, T_INT, tc + 1)
            if tc + 1 < 2 && hand_len(S, g, p) > 0
                st2, t2 = as_tuck_hand!(S, C, g, KA_TUCK_CARD_I + tc + 2)
                st2 == R_CHOICE && return R_CHOICE
                t2 && pc_set_internal!(S, g, KA_TUCKED_COUNT, T_INT, tc + 2)
            end
        end
    end
    ft = as_geti(S, g, KA_TUCKED_COUNT, 0)
    ft > 0 && si!(S, g, F_RES_TUCK, ft)
    return R_SUCCESS
end

function as_eggs_food_may_cache!(S, C, g, hab)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    eggs = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == hab && (eggs += gi(S, g, iBEGG(p, j)))
    end
    nf = div(eggs, 3)
    nf == 0 && return R_SUCCESS
    cr = 2
    for i in 1:nf
        fk = as_fam(S, g, KA_FOOD_TYPE_I, i, AS_NF); ck = as_fam(S, g, KA_CACHE_I, i, AS_NF)
        (fk == 0 || ck == 0) && return R_FAIL
        if hab == FOREST
            st, f = as_select_food!(S, g, fk, 0b11)
            st == R_CHOICE && return R_CHOICE
            f == 0 && continue
        else
            fi = pc_find(S, g, fk)
            fi == 0 && return request_choice!(S, g, fk, CT_BINARY, 2, OPTIONAL_GAINS)
            (OPTIONAL_GAINS && pc_isnothing(S, g, fi)) && continue
            f = pc_eq1(S, g, fi) ? FD_INV : FD_SEED
        end
        if cr > 0
            if hab == FOREST
                answered, yes = binary_answer(S, g, ck)
                answered || return request_binary!(S, g, ck)
            else
                ci = pc_find(S, g, ck)
                ci == 0 && return request_binary!(S, g, ck)
                yes = pc_eq1(S, g, ci)
            end
            dn = pc_find(S, g, KA_DONE_I + i) > 0
            if yes
                if !dn
                    cache_food_on_bird!(S, g, p, k, f, 1)
                    pc_set_internal!(S, g, KA_CACHED_COUNT, T_INT, as_geti(S, g, KA_CACHED_COUNT, 0) + 1)
                    pc_set_internal!(S, g, KA_DONE_I + i, T_BOOL, 1)
                end
                cr -= 1
            elseif !dn
                gain_food_from_supply!(S, g, p, f, 1)
                pc_set_internal!(S, g, KA_DONE_I + i, T_BOOL, 1)
            end
        elseif pc_find(S, g, KA_DONE_I + i) == 0
            gain_food_from_supply!(S, g, p, f, 1)
            pc_set_internal!(S, g, KA_DONE_I + i, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_fire_fronted_serin!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    h = gi(S, g, iBHAB(p, k)); col = gi(S, g, iBCOL(p, k))
    n = 0
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == h && gi(S, g, iBCOL(p, j)) < col) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    lay_egg_on_bird!(S, C, g, p, k, n)
    return R_SUCCESS
end

function as_gray_wagtail!(S, C, g)
    p = ctx_player(S, g)
    count_ones(gi(S, g, iAU(p))) < 4 && return R_SUCCESS
    for i in 1:2
        st, f = as_select_food!(S, g, KA_WILD_FOOD_I + i, FOODS_ALL6)
        st == R_CHOICE && return R_CHOICE
        if f != 0 && pc_find(S, g, KA_GAINED_I + i) == 0
            gain_food_from_supply!(S, g, p, f, 1)
            pc_set_internal!(S, g, KA_GAINED_I + i, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_house_crow!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); h = gi(S, g, iBHAB(p, k))
    nr = birds_in_hab(S, g, p, h)
    nr == 0 && return R_SUCCESS
    bi = as_geti(S, g, KA_BIRD_IDX, 0)
    for _ in 1:5
        bi < nr || break
        t = 0; c = 0
        for j in 1:n_birds(S, g, p)
            if gi(S, g, iBHAB(p, j)) == h
                c += 1
                c == bi + 1 && (t = j)
            end
        end
        av = as_cache_mask(S, C, g, p, t)
        total_food_avail(S, C, g, p) == 0 && break
        f = 0
        if av != 0
            st, f = as_select_food!(S, g, KA_CACHE_BIRD_I + bi, av)
            st == R_CHOICE && return R_CHOICE
        end
        if f != 0
            pay_src_k!(S, C, g, p, f, 1, t) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, h, 1, false, t) > 0 && ai!(S, g, iBCF(p, t, f), 1)
        end
        bi += 1
        pc_set_internal!(S, g, KA_BIRD_IDX, T_INT, bi)
    end
    return R_SUCCESS
end

function as_mandarin_duck!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    (!can_draw(S, g) && pc_find(S, g, KA_DRAWN_CARDS) == 0) && return R_SUCCESS
    answered, act = binary_answer(S, g, KA_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KA_ACTIVATE_COOP)
    act || return R_SUCCESS
    i = pc_find(S, g, KA_DRAWN_CARDS)
    if i == 0
        n = min(5, cards_available(S, g))
        j = pc_set_list!(S, g, KA_DRAWN_CARDS, T_LCARD, n; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), draw_from_deck!(S, g))
        end
        i = pc_find(S, g, KA_DRAWN_CARDS)
    end
    n = as_llen(S, g, i)
    if n < 3
        for m in 1:n
            hand_push!(S, g, p, as_lget(S, g, i, m))
        end
        return R_SUCCESS
    end
    ki = pc_find(S, g, KA_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KA_KEEP_CARD, CT_NUMERIC, n, false)
    kx = pc_isnothing(S, g, ki) ? 1 : pc_val(S, g, ki) + 1
    ti = pc_find(S, g, KA_TUCK_CARD)
    ti == 0 && return request_positions!(S, g, KA_TUCK_CARD, CT_NUMERIC, ((1 << n) - 1) & ~(1 << (kx - 1)), false)
    tx = pc_isnothing(S, g, ti) ? min(2, n) : pc_val(S, g, ti) + 1
    gv = pc_find(S, g, KA_GIVE_CARD)
    gv == 0 && return request_positions!(S, g, KA_GIVE_CARD, CT_NUMERIC, ((1 << n) - 1) & ~(1 << (kx - 1)) & ~(1 << (tx - 1)), false)
    gx = pc_isnothing(S, g, gv) ? min(3, n) : pc_val(S, g, gv) + 1
    if kx == tx || kx == gx || tx == gx
        kx = 1; tx = min(2, n); gx = min(3, n)
    end
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    for m in 1:n
        c = as_lget(S, g, i, m)
        if m == kx
            hand_push!(S, g, p, c)
        elseif m == tx
            ai!(S, g, iBTUCK(p, k), 1)
        elseif m == gx && take
            hand_push_known!(S, g, opp(p), c)
        else
            disc_push!(S, g, c)
        end
    end
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function as_philippine_eagle!(S, C, g)
    p = ctx_player(S, g)
    if pc_find(S, g, KA_DICE_STATE) == 0
        roll_all!(S, g)
        n = gi(S, g, F_DICE_N)
        j = pc_set_list!(S, g, KA_DICE_STATE, T_LDIE, n; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), gi(S, g, iDICE(m)))
        end
        pc_set_internal!(S, g, KA_REROLLS, T_INT, 2)
    end
    for _ in 1:3
        rr = as_geti(S, g, KA_REROLLS, 0)
        rr > 0 || break
        key = KA_REROLL_I + 3 - rr
        answered, yes = binary_answer(S, g, key)
        answered || return request_binary!(S, g, key)
        yes || break
        di = pc_find(S, g, KA_DICE_STATE)
        n = as_llen(S, g, di); j0 = pc_val(S, g, di)
        j = pc_set_list!(S, g, KA_DICE_STATE, T_LDIE, n; internal = true)
        for m in 1:n
            f = gi(S, g, iPCL(j0 + m))
            si!(S, g, iPCL(j + m), face_has_food(f, FD_RODENT) ? f : roll_die!(S, g))
        end
        pc_set_internal!(S, g, KA_REROLLS, T_INT, rr - 1)
    end
    di = pc_find(S, g, KA_DICE_STATE)
    rod = 0
    for m in 1:as_llen(S, g, di)
        face_has_food(as_lget(S, g, di, m), FD_RODENT) && (rod += 1)
    end
    if pc_find(S, g, KA_FEEDER_RESET) == 0
        roll_all!(S, g)
        pc_set_internal!(S, g, KA_FEEDER_RESET, T_BOOL, 1)
    end
    rod >= 3 || return R_SUCCESS
    pred_hit!(S, g)
    if !as_flag(S, g, KA_BONUS_DRAWN)
        as_draw_bonus_list2!(S, g, KA_BONUS_CARDS)
        pc_set_internal!(S, g, KA_BONUS_DRAWN, T_BOOL, 1)
    end
    bi = pc_find(S, g, KA_BONUS_CARDS)
    n = bi == 0 ? 0 : as_llen(S, g, bi)
    n == 0 && return R_SUCCESS
    if n == 1 && !OPTIONAL_START
        bonus_push!(S, g, p, as_lget(S, g, bi, 1))
        return R_SUCCESS
    end
    ki = pc_find(S, g, KA_KEEP_BONUS)
    ki == 0 && return request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, n, OPTIONAL_START)
    as_keep_bonus_from!(S, g, p, bi, ki)
    return R_SUCCESS
end

function as_ruddy_shelduck!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, KA_DRAWN_CARDS)
    if i == 0
        !can_draw(S, g) && return R_SUCCESS
        n = min(5, cards_available(S, g))
        j = pc_set_list!(S, g, KA_DRAWN_CARDS, T_LCARD, n; internal = true)
        for m in 1:n
            si!(S, g, iPCL(j + m), draw_from_deck!(S, g))
        end
        i = pc_find(S, g, KA_DRAWN_CARDS)
    end
    ki = pc_find(S, g, KA_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KA_KEEP_CARD, CT_NUMERIC, as_llen(S, g, i), false)
    kx = pc_isnothing(S, g, ki) ? 1 : pc_val(S, g, ki) + 1
    (kx < 1 || kx > as_llen(S, g, i)) && (kx = 1)
    if pc_find(S, g, KA_KEPT) == 0
        hand_push!(S, g, p, as_lget(S, g, i, kx))
        as_list_delete!(S, g, KA_DRAWN_CARDS, T_LCARD, kx)
        pc_set_internal!(S, g, KA_KEPT, T_BOOL, 1)
        i = pc_find(S, g, KA_DRAWN_CARDS)
    end
    n = as_llen(S, g, i)
    if n > 0
        ti = pc_find(S, g, KA_TUCK_CARD)
        ti == 0 && return request_choice!(S, g, KA_TUCK_CARD, CT_NUMERIC, n, false)
        tx = pc_isnothing(S, g, ti) ? 1 : pc_val(S, g, ti) + 1
        (tx < 1 || tx > n) && (tx = 1)
        ai!(S, g, iBTUCK(p, k), 1)
        for m in 1:n
            m != tx && disc_push!(S, g, as_lget(S, g, i, m))
        end
    end
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function as_sri_lanka_blue_magpie!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    no = n_birds(S, g, p) - 1
    no <= 0 && return R_SUCCESS
    total_food_avail(S, C, g, p) == 0 && return R_SUCCESS
    i = 0
    for j in 1:n_birds(S, g, p)
        j == k && continue
        i += 1
        as_flag(S, g, KA_CACHED_BIRD + i) && continue
        av = as_cache_mask(S, C, g, p, j)
        total_food_avail(S, C, g, p) == 0 && break
        if av == 0
            pc_set_internal!(S, g, KA_CACHED_BIRD + i, T_BOOL, 1)
            continue
        end
        ck = as_fam(S, g, KA_CACHE_ON_BIRD, i, AS_NB)
        ck == 0 && return R_FAIL
        ci = pc_find(S, g, ck)
        ci == 0 && return request_binary!(S, g, ck)
        pc_istrue(S, g, ci) || continue
        fk = KA_FOOD_FOR_BIRD + i
        fi = pc_find(S, g, fk)
        fi == 0 && return request_positions!(S, g, fk, CT_FOOD, av, true)
        if !pc_isnothing(S, g, fi) && !as_flag(S, g, KA_CACHED_BIRD + i)
            f = pc_val(S, g, fi)
            pay_src_k!(S, C, g, p, f, 1, j) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1, false, j) > 0 && ai!(S, g, iBCF(p, j, f), 1)
            pc_set_internal!(S, g, KA_CACHED_BIRD + i, T_BOOL, 1)
        end
    end
    return R_SUCCESS
end

function as_twite!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    pc_find(S, g, KA_DRAWN) == 0 && pc_set_internal!(S, g, KA_DRAWN, T_INT, draw_cards_from_deck!(S, g, p, 2))
    hs = hand_len(S, g, p)
    hs == 0 && return R_SUCCESS
    k1 = KA_TUCK_CARD_I + 1; k2 = KA_TUCK_CARD_I + 2
    i1 = pc_find(S, g, k1)
    i1 == 0 && return request_choice!(S, g, k1, CT_HAND, hs, false)
    if hs == 1
        c = pc_val(S, g, i1)
        (!pc_isnothing(S, g, i1) && 0 <= c < hs) && tuck_from_hand!(S, g, p, k, c + 1)
        si!(S, g, F_RES_TUCK, 1)
        return R_SUCCESS
    end
    i2 = pc_find(S, g, k2)
    i2 == 0 && return request_choice!(S, g, k2, CT_HAND, hs - 1, false)
    fc = pc_val(S, g, i1)
    t1 = (!pc_isnothing(S, g, i1) && 0 <= fc < hs) ? fc + 1 : 0
    t2 = 0
    if !pc_isnothing(S, g, i2)
        a = pc_val(S, g, i2) + 1
        a >= t1 && (a += 1)
        a <= hs && (t2 = a)
    end
    nt = (t1 > 0 ? 1 : 0) + (t2 > 0 ? 1 : 0)
    hi = max(t1, t2); lo = min(t1, t2)
    (hi > 0 && hi <= hand_len(S, g, p)) && tuck_from_hand!(S, g, p, k, hi)
    (lo > 0 && lo <= hand_len(S, g, p)) && tuck_from_hand!(S, g, p, k, lo)
    nt > 0 && si!(S, g, F_RES_TUCK, nt)
    return R_SUCCESS
end

function as_common_tailorbird!(S, C, g)
    p = ctx_player(S, g)
    nb = n_birds(S, g, p)
    nb == 0 && return R_SUCCESS
    gm = 0; cn = NEST_WILD
    for i in 1:min(nb, 15)
        cm = 0
        for j in 1:nb
            (gm >> (j - 1)) & 1 == 1 && continue
            nt = cv(C, bird_card(S, g, p, j), C_NEST)
            (nt == cn || nt == NEST_WILD || cn == NEST_WILD) || continue
            (gm == 0 || as_touches_group(S, g, p, j, gm)) && (cm |= 1 << (j - 1))
        end
        cm == 0 && break
        key = KA_TAILOR_I + i
        ki = pc_find(S, g, key)
        ki == 0 && return request_positions!(S, g, key, CT_BOARD, cm, i > 1)
        pc_isnothing(S, g, ki) && break
        j = pc_val(S, g, ki) + 1
        (1 <= j <= nb && (cm >> (j - 1)) & 1 == 1) || (j = trailing_zeros(cm) + 1)
        gm |= 1 << (j - 1)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        (cn == NEST_WILD && nt != NEST_WILD) && (cn = nt)
    end
    for j in 1:nb
        (gm >> (j - 1)) & 1 == 1 && lay_egg_on_bird!(S, C, g, p, j, 1)
    end
    return R_SUCCESS
end
function as_touches_group(S, g, p, j, gm)
    hj = gi(S, g, iBHAB(p, j)); aj = gi(S, g, iBCOL(p, j)); bj = aj + gi(S, g, iBSIDE(p, j))
    for t in 1:n_birds(S, g, p)
        (gm >> (t - 1)) & 1 == 1 || continue
        ht = gi(S, g, iBHAB(p, t)); at = gi(S, g, iBCOL(p, t)); bt = at + gi(S, g, iBSIDE(p, t))
        if ht == hj
            (bt + 1 == aj || bj + 1 == at) && return true
        elseif abs(ht - hj) == 1
            (at <= bj && aj <= bt) && return true
        end
    end
    return false
end

function as_copy_opp_bonus!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    nb = gi(S, g, iBONLEN(q))
    nb == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_COPY_CARD)
    i == 0 && return request_choice!(S, g, KA_COPY_CARD, CT_NUMERIC, nb, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    ci = pc_val(S, g, i)
    (ci < 0 || ci >= nb) && (ci = 0)
    b = gi(S, g, iBON(q, ci + 1))
    for m in 1:gi(S, g, iBONLEN(p))
        gi(S, g, iBON(p, m)) == b && return R_SUCCESS
    end
    bonus_push!(S, g, p, b)
    return R_SUCCESS
end

function as_pink_should_trigger(S, g, trig)
    trig_match(S, g, trig) || return false
    return (gi(S, g, iPINKUSED(ctx_player(S, g))) >> (ctx_bird(S, g) - 1)) & 1 == 0
end

function as_asian_koel!(S, C, g)
    as_pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    vm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        (j != k && (nt == NEST_PLATFORM || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM) + 3) && (vm |= 1 << (j - 1))
    end
    vm == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_TARGET_BIRD)
    i == 0 && return request_positions!(S, g, KA_TARGET_BIRD, CT_BOARD, vm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    if 1 <= j <= n_birds(S, g, p)
        c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
        if (nt == NEST_PLATFORM || nt == NEST_WILD) && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM) + 3
            ai!(S, g, iBEGG(p, j), 1)
        end
    end
    return R_SUCCESS
end

function as_violet_cuckoo!(S, C, g)
    as_pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    vm = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j); lim = cv(C, c, C_EGGLIM)
        (j != k && lim > 0 && wing_lt(C, c, 30) && gi(S, g, iBEGG(p, j)) < lim + 2) && (vm |= 1 << (j - 1))
    end
    vm == 0 && return R_SUCCESS
    i = pc_find(S, g, KA_TARGET_BIRD)
    i == 0 && return request_positions!(S, g, KA_TARGET_BIRD, CT_BOARD, vm, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    (1 <= j <= n_birds(S, g, p) && (vm >> (j - 1)) & 1 == 1) && ai!(S, g, iBEGG(p, j), 1)
    return R_SUCCESS
end

function as_oriental_bay_owl!(S, C, g)
    done = gi(S, g, F_DLG_DONE) == 1
    si!(S, g, F_DLG_DONE, 0)
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    p = ctx_player(S, g); own = ctx_card(S, g)
    m = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        (cv(C, c, C_PRED) == 1 && c != own && cv(C, c, C_POW) == 1 && cv(C, c, C_COLOR) == COL_BROWN) && (m |= 1 << (j - 1))
    end
    m == 0 && return R_SUCCESS
    si!(S, g, F_DLG_M, m)
    r = as_geti(S, g, KA_PRED_INDEX, 0); dn = as_geti(S, g, K_DONE_PFX + KA_PRED_INDEX, 0)
    if done && r > 0
        dn |= 1 << (r - 1); r = 0
        pc_set_internal!(S, g, K_DONE_PFX + KA_PRED_INDEX, T_INT, dn); pc_set_internal!(S, g, KA_PRED_INDEX, T_INT, 0)
    end
    if r == 0
        left = 0
        for x in 1:count_ones(m)
            (dn >> (x - 1)) & 1 == 0 && (left |= 1 << (nth_bit(m, x) - 1))
        end
        if left != 0
            v = trailing_zeros(left)
            if count_ones(left) > 1
                i = pc_find(S, g, K_REPEAT_BIRD)
                i == 0 && return request_positions!(S, g, K_REPEAT_BIRD, CT_BOARD, left, false)
                w = pc_val(S, g, i); pc_delete!(S, g, i)
                (0 <= w < BOARD_CAP && (left >> w) & 1 == 1) && (v = w)
            end
            r = count_ones(m & ((1 << (v + 1)) - 1))
            pc_set_internal!(S, g, KA_PRED_INDEX, T_INT, r)
        end
    end
    if r > 0
        si!(S, g, F_DLG_K, nth_bit(m, r)); si!(S, g, F_DLG_PFX, PFX_WHITE + r)
        return R_DELEGATE
    end
    si!(S, g, F_RES_TUCK, 0)
    return R_SUCCESS
end

function as_stork_billed_kingfisher!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    n = birds_in_hab(S, g, p, WETLAND)
    n == 0 && return R_SUCCESS
    if pc_find(S, g, KA_ROLLED) == 0
        st, _ = as_select_roll!(S, g, KA_DIE_SELECT, KA_DIE_SELECT + 1)
        st == R_CHOICE && return R_CHOICE
        fish = 0
        j = pc_set_list!(S, g, KA_ROLLED_STR, T_STR, n; internal = true)
        for m in 1:n
            f = roll_die!(S, g)
            si!(S, g, iPCL(j + m), f)
            face_has_food(f, FD_FISH) && (fish += 1)
        end
        pc_set_internal!(S, g, KA_ROLLED, T_BOOL, 1)
        pc_set_internal!(S, g, KA_GOT_FISH, T_BOOL, fish > 0 ? 1 : 0)
    end
    as_flag(S, g, KA_GOT_FISH) || return R_SUCCESS
    answered, yes = binary_answer(S, g, KA_CACHE_FISH)
    answered || return request_binary!(S, g, KA_CACHE_FISH)
    yes ? cache_food_on_bird!(S, g, p, k, FD_FISH, 1) : gain_food_from_supply!(S, g, p, FD_FISH, 1)
    si!(S, g, F_RES_FOOD, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end
