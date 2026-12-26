const EU_FAM = 12
const KEYS_EUR = ("which_player",
    ntuple(i -> "bird_$(i - 1)", 5)..., ntuple(i -> "card_$(i - 1)", 5)..., "_tucked_count", "_selected_birds",
    "activate_steal", "steal_food", "use_steal", "victim_die", "tray_card", "food_choice", "discard_food",
    "discard_card", "robin_food", "die_to_remove", "_looked_cards", "keep_card", "_cached_count", "_ask_count",
    ntuple(i -> "cache_bird_$(i - 1)", EU_FAM)..., ntuple(i -> "cache_food_$(i - 1)", EU_FAM)...,
    ntuple(i -> "tuck_$(i - 1)", EU_FAM)..., "discard_seed", "_bonus_drawn", "_bird_card_ids",
    "nuthatch_reset", "nuthatch_die", "nuthatch_food", "turtle_dove_choice", "turtle_dove_reset", "turtle_dove_die",
    "turtle_dove_food", "card_or_egg", ntuple(i -> "substitute_rodent_$i", 3)..., ntuple(i -> "card_to_tuck_$i", 3)...,
    "habitat_choice", "food_count", "cuckoo_egg_bird", "oriole_food", "oriole_die", "sparrow_die",
    "_max_possible", "_max_tuck", "_stolen", "_victim_idx", "_victim_done", "_tray_refreshed", "_discarded",
    "_bonus_cards", "_bonus_kept", "_bird_cards",
    "feeder_gain_reset", "feeder_gain_die", "feeder_gain_food")
eu_key(s) = KB_EUR + findfirst(==(s), KEYS_EUR)
eu_shared(s) = KB_SHARED + findfirst(==(s), KEYS_SHARED)
const KE_WHICH_PLAYER = eu_key("which_player")
const KE_BIRD0 = eu_key("bird_0"); const KE_CARD0 = eu_key("card_0")
const KE_TUCKED_COUNT = eu_key("_tucked_count"); const KE_SELECTED = eu_key("_selected_birds")
const KE_ACTIVATE_STEAL = eu_key("activate_steal"); const KE_STEAL_FOOD = eu_key("steal_food")
const KE_USE_STEAL = eu_key("use_steal"); const KE_VICTIM_DIE = eu_key("victim_die")
const KE_TRAY_CARD = eu_key("tray_card"); const KE_FOOD_CHOICE = eu_key("food_choice")
const KE_DISCARD_FOOD = eu_key("discard_food"); const KE_DISCARD_CARD = eu_key("discard_card")
const KE_ROBIN_FOOD = eu_key("robin_food"); const KE_DIE_TO_REMOVE = eu_key("die_to_remove")
const KE_LOOKED = eu_key("_looked_cards"); const KE_KEEP_CARD = eu_key("keep_card")
const KE_CACHED_COUNT = eu_key("_cached_count"); const KE_ASK_COUNT = eu_key("_ask_count")
const KE_CACHE_BIRD0 = eu_key("cache_bird_0"); const KE_CACHE_FOOD0 = eu_key("cache_food_0"); const KE_TUCK0 = eu_key("tuck_0")
const KE_DISCARD_SEED = eu_key("discard_seed"); const KE_BONUS_DRAWN = eu_key("_bonus_drawn")
const KE_BIRD_IDS = eu_key("_bird_card_ids")
const KE_NUT_RESET = eu_key("nuthatch_reset"); const KE_NUT_DIE = eu_key("nuthatch_die"); const KE_NUT_FOOD = eu_key("nuthatch_food")
const KE_TD_CHOICE = eu_key("turtle_dove_choice")
const KE_TD_RESET = eu_key("turtle_dove_reset"); const KE_TD_DIE = eu_key("turtle_dove_die"); const KE_TD_FOOD = eu_key("turtle_dove_food")
const KE_CARD_OR_EGG = eu_key("card_or_egg")
const KE_SUBST1 = eu_key("substitute_rodent_1"); const KE_CTT1 = eu_key("card_to_tuck_1")
const KE_HABITAT_CHOICE = eu_key("habitat_choice"); const KE_FOOD_COUNT = eu_key("food_count")
const KE_CUCKOO_EGG_BIRD = eu_key("cuckoo_egg_bird"); const KE_ORIOLE_FOOD = eu_key("oriole_food")
const KE_ORIOLE_DIE = eu_key("oriole_die"); const KE_SPARROW_DIE = eu_key("sparrow_die")
const KE_ACTIVATE_COOP = eu_shared("activate_coop"); const KE_FOOD_TYPE = eu_shared("food_type")
const KE_ACTIVATE_PREDATOR = eu_shared("activate_predator"); const KE_EGG_BIRD = eu_shared("egg_bird")
const KE_MAX_POSSIBLE = eu_key("_max_possible"); const KE_MAX_TUCK = eu_key("_max_tuck")
const KE_STOLEN = eu_key("_stolen"); const KE_VICTIM_IDX = eu_key("_victim_idx"); const KE_VICTIM_DONE = eu_key("_victim_done")
const KE_TRAY_REFRESHED = eu_key("_tray_refreshed"); const KE_DISCARDED = eu_key("_discarded")
const KE_BONUS_CARDS = eu_key("_bonus_cards"); const KE_BONUS_KEPT = eu_key("_bonus_kept"); const KE_BIRD_CARDS = eu_key("_bird_cards")
const KE_FG_RESET = eu_key("feeder_gain_reset")
const EU_ERR_FAM = 20

function power_european!(S, C, g, card)
    p = ctx_player(S, g); hab = gi(S, g, iBHAB(p, ctx_bird(S, g)))
    (card == 79 || card == 80) && return eu_tuck_hand_to_habitat!(S, C, g, hab, 5, false)
    card == 173 && return eu_tuck_hand_to_habitat!(S, C, g, WETLAND, 3, true)
    card == 90 && return eu_all_players_gain_chosen_food!(S, C, g)
    card == 217 && return eu_savis_warbler!(S, C, g)
    card == 38 && return eu_steal_food!(S, C, g, 0, false)
    card == 84 && return eu_steal_food!(S, C, g, FD_FISH, true)
    card == 112 && return eu_steal_food!(S, C, g, FD_SEED, true)
    card == 163 && return eu_steal_food!(S, C, g, FD_RODENT, true)
    card == 197 && return eu_steal_food!(S, C, g, FD_INV, true)
    card == 55 && return eu_reset_then_feeder_gain!(S, C, g, 0b01010)
    card == 118 && return eu_reset_and_gain!(S, C, g, 0b00001)
    card == 137 && return eu_reset_then_feeder_gain!(S, C, g, 0)
    card == 145 && return eu_reset_and_gain!(S, C, g, 0b00010)
    (card == 41 || card == 242 || card == 248) && return eu_discard_tray_refill_draw!(S, C, g)
    card == 33 && return eu_black_woodpecker!(S, C, g)
    card == 244 && return eu_white_backed_woodpecker!(S, C, g)
    (card == 76 || card == 115) && return eu_cache_seed_from_supply!(S, C, g)
    card == 85 && return eu_gain_habitat_card_from_tray!(S, C, g, GRASSLAND)
    card == 230 && return eu_gain_habitat_card_from_tray!(S, C, g, WETLAND)
    card == 88 && return eu_discard_play_bird!(S, C, g, 1, WETLAND)
    card == 128 && return eu_discard_play_bird!(S, C, g, 2, FOREST)
    card == 221 && return eu_discard_play_bird!(S, C, g, 3, FOREST)
    card == 107 && return eu_eleonoras_falcon!(S, C, g)
    card == 177 && return eu_northern_gannet!(S, C, g)
    card == 121 && return eu_european_robin!(S, C, g)
    card == 185 && return eu_parrot_crossbill!(S, C, g)
    (card == 134 || card == 254) && return eu_draw_per_empty_slot!(S, C, g)
    card == 114 && return eu_eurasian_nutcracker!(S, C, g)
    card == 138 && return eu_tuck_per_opp_cubes!(S, C, g, WETLAND)
    card == 204 && return eu_red_legged_partridge!(S, C, g)
    card == 233 && return eu_theklas_lark!(S, C, g)
    card == 40 && return eu_bonus_then_keep_card!(S, C, g)
    card == 196 && return eu_bonus_then_keep_card!(S, C, g)
    card == 96 && return eu_corsican_nuthatch!(S, C, g)
    card == 123 && return eu_european_turtle_dove!(S, C, g)
    (card == 162 || card == 224) && return eu_little_bustard!(S, C, g)
    (card == 103 || card == 116 || card == 178) && return eu_bonellis_eagle!(S, C, g)
    (card == 122 || card == 142 || card == 165 || card == 111 || card == 169 || card == 195 || card == 149) &&
        return R_SUCCESS
    (card == 29 || card == 160) && return eu_black_redstart!(S, C, g)
    (card == 64 || card == 144) && return eu_cache_rodent_per_predator!(S, C, g)
    (card == 69 || card == 110 || card == 143) && return eu_counts_double!(S, C, g)
    card == 82 && return eu_common_goldeneye!(S, C, g)
    (card == 92 || card == 108) && return eu_discard_food_tuck!(S, C, g, 0)
    card == 93 && return eu_discard_food_tuck!(S, C, g, FD_INV)
    card == 152 && return eu_discard_food_tuck!(S, C, g, FD_SEED)
    card == 101 && return eu_dunnock!(S, C, g)
    card == 113 && return eu_eurasian_magpie!(S, C, g)
    card == 120 && return eu_european_honey_buzzard!(S, C, g)
    card == 147 && return eu_tuck_per_opp_cubes!(S, C, g, GRASSLAND)
    card == 214 && return eu_ruff!(S, C, g)
    (card == 168 || card == 243 || card == 262) && return eu_play_bird_if_all_actions!(S, C, g)
    card == 81 && return eu_common_cuckoo!(S, C, g)
    card == 109 && return eu_eurasian_golden_oriole!(S, C, g)
    card == 117 && return eu_eurasian_tree_sparrow!(S, C, g)
    card == 119 && return eu_european_goldfinch!(S, C, g)
    card == 222 && return eu_snow_bunting!(S, C, g)
    return R_NOTPORTED
end

@inline function eu_geti(S, g, key, d)
    i = pc_find(S, g, key)
    return i == 0 ? d : pc_val(S, g, i)
end

function eu_list_has(S, g, i, x)
    i == 0 && return false
    j = pc_val(S, g, i)
    for m in 1:gi(S, g, iPCLEN(i))
        gi(S, g, iPCL(j + m)) == x && return true
    end
    return false
end

function eu_list_push!(S, g, key, x)
    i = pc_find(S, g, key)
    n0 = i == 0 ? 0 : gi(S, g, iPCLEN(i)); j0 = i == 0 ? 0 : pc_val(S, g, i)
    j = pc_set_list!(S, g, key, T_LINT, n0 + 1; internal = true)
    for m in 1:n0
        si!(S, g, iPCL(j + m), gi(S, g, iPCL(j0 + m)))
    end
    si!(S, g, iPCL(j + n0 + 1), x)
end

@inline function eu_fam(S, g, k0, n)
    n < EU_FAM && return k0 + n
    si!(S, g, F_ERR, EU_ERR_FAM)
    return 0
end

eu_tuck_from_hand!(S, C, g, key) = tuck_from_hand_with_choice!(S, C, g, key)

function eu_feeder_foods(S, g)
    m = 0
    for i in 1:gi(S, g, F_DICE_N)
        face = gi(S, g, iDICE(i))
        m |= 1 << (face_food1(face) - 1)
        face_food2(face) > 0 && (m |= 1 << (face_food2(face) - 1))
    end
    return m
end

function eu_take_first!(S, g, f)
    m = dice_with_food(S, g, f)
    m == 0 && return false
    take_die!(S, g, trailing_zeros(m) + 1)
    return true
end

function eu_draw_one_bonus!(S, g, p)
    b = draw_bonus_card!(S, g)
    b != 0 && bonus_push!(S, g, p, b)
end

function eu_bonus_step!(S, g, p)
    pc_find(S, g, KE_BONUS_DRAWN) > 0 && return 0
    if !OPTIONAL_START
        eu_draw_one_bonus!(S, g, p)
    else
        i = pc_find(S, g, KE_BONUS_CARDS)
        if i == 0 && bonus_available(S, g) > 0
            j = pc_set_list!(S, g, KE_BONUS_CARDS, T_LBONUS, 1; internal = true)
            si!(S, g, iPCL(j + 1), draw_bonus_card!(S, g))
            i = pc_find(S, g, KE_BONUS_CARDS)
        end
        if i > 0
            b = gi(S, g, iPCL(pc_val(S, g, i) + 1))
            ki = pc_find(S, g, K_KEEP_BONUS)
            ki == 0 && return request_choice!(S, g, K_KEEP_BONUS, CT_NUMERIC, 1, true)
            keep_bonus_idx(S, g, ki, 1) == 0 ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
        end
    end
    pc_set_internal!(S, g, KE_BONUS_DRAWN, T_BOOL, 1)
    return 0
end

eu_gain_food_from_feeder!(S, C, g, kr, kd, kf) = gain_food_from_feeder_k!(S, C, g, kr, 0) == R_CHOICE ? R_CHOICE : 0

function eu_any_room(S, C, g, p)
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBEGG(p, j)) < cv(C, bird_card(S, g, p, j), C_EGGLIM) && return true
    end
    return false
end

eu_lay_egg_with_choice!(S, C, g, key) = lay_egg_with_choice_k!(S, C, g, key, 1)[1] == R_CHOICE ? R_CHOICE : 0

function eu_tuck_hand_to_habitat!(S, C, g, h, max_tucks, draw_if_tucked)
    p = ctx_player(S, g)
    nh = birds_in_hab(S, g, p, h)
    mi = pc_find(S, g, KE_MAX_POSSIBLE)
    (mi == 0 && nh == 0) && return R_SUCCESS
    (mi == 0 && hand_len(S, g, p) == 0) && return R_SUCCESS
    tc = eu_geti(S, g, KE_TUCKED_COUNT, 0)
    maxp = mi > 0 ? pc_val(S, g, mi) : min(max_tucks, hand_len(S, g, p), nh)
    mi == 0 && pc_set_internal!(S, g, KE_MAX_POSSIBLE, T_INT, maxp)
    for _ in 1:5
        tc < maxp || break
        bk = KE_BIRD0 + tc
        bi = pc_find(S, g, bk)
        if bi == 0
            sel = pc_find(S, g, KE_SELECTED)
            rqv_clear!(S, g); any = false
            for j in 1:n_birds(S, g, p)
                if gi(S, g, iBHAB(p, j)) == h && !eu_list_has(S, g, sel, j)
                    rqv_add!(S, g, A_BOARD + j - 1); any = true
                end
            end
            any || break
            rqv_add!(S, g, A_DECLINE)
            return request_custom!(S, g, bk, CT_BOARD)
        end
        pc_isnothing(S, g, bi) && break
        idx = pc_val(S, g, bi) + 1
        (1 <= idx <= n_birds(S, g, p)) || break
        ck = KE_CARD0 + tc
        ci = pc_find(S, g, ck)
        ci == 0 && return request_choice!(S, g, ck, CT_HAND, hand_len(S, g, p), false)
        pc_isnothing(S, g, ci) && break
        hi = pc_val(S, g, ci) + 1
        (1 <= hi <= hand_len(S, g, p)) || break
        tuck_from_hand!(S, g, p, idx, hi)
        eu_list_push!(S, g, KE_SELECTED, idx)
        tc += 1
        pc_set_internal!(S, g, KE_TUCKED_COUNT, T_INT, tc)
    end
    fc = eu_geti(S, g, KE_TUCKED_COUNT, 0)
    if draw_if_tucked && fc > 0
        st, d = draw_tray_or_deck_k!(S, C, g, 1)
        st == R_CHOICE && return R_CHOICE
        si!(S, g, F_RES_CARD, d)
    end
    fc > 0 && si!(S, g, F_RES_TUCK, fc)
    return R_SUCCESS
end

function eu_all_players_gain_chosen_food!(S, C, g)
    answered, act = binary_answer(S, g, KE_ACTIVATE_COOP)
    answered || return request_binary!(S, g, KE_ACTIVATE_COOP)
    act || return R_SUCCESS
    i = pc_find(S, g, KE_FOOD_TYPE)
    i == 0 && return request_positions!(S, g, KE_FOOD_TYPE, CT_FOOD, FOODS_ALL6, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    f = pc_val(S, g, i); p = ctx_player(S, g)
    st, take = opt_other_k!(S, g, opp(p)); st == R_CHOICE && return R_CHOICE
    ai!(S, g, iFOOD(p, f), 1); take && ai!(S, g, iFOOD(opp(p), f), 1)
    FANPACKS && fan_gain!(S, g, p, f)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_savis_warbler!(S, C, g)
    p = ctx_player(S, g)
    st, d = draw_tray_or_deck_k!(S, C, g, 2)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    st, take = opt_other_k!(S, g, opp(p), can_draw(S, g)); st == R_CHOICE && return R_CHOICE
    take || return R_SUCCESS
    c = draw_from_deck!(S, g)
    c != 0 && hand_push!(S, g, opp(p), c)
    return R_SUCCESS
end

function eu_steal_food!(S, C, g, ft, cache)
    p = ctx_player(S, g); q = opp(p)
    answered, act = binary_answer(S, g, KE_ACTIVATE_STEAL)
    if !answered
        has = false
        for f in 1:6
            (gi(S, g, iFOOD(q, f)) > 0 && (ft == 0 || f == ft)) && (has = true)
        end
        has || return R_SUCCESS
        return request_binary!(S, g, KE_ACTIVATE_STEAL)
    end
    act || return R_SUCCESS
    st = pc_find(S, g, KE_STOLEN)
    if st > 0
        f = pc_val(S, g, st)
    elseif ft == 0
        av = 0
        for f in 1:6
            gi(S, g, iFOOD(q, f)) > 0 && (av |= 1 << (f - 1))
        end
        av == 0 && return R_SUCCESS
        i = pc_find(S, g, KE_STEAL_FOOD)
        i == 0 && return request_positions!(S, g, KE_STEAL_FOOD, CT_FOOD, av, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    else
        gi(S, g, iFOOD(q, ft)) > 0 || return R_SUCCESS
        answered, use = binary_answer(S, g, KE_USE_STEAL)
        answered || return request_binary!(S, g, KE_USE_STEAL)
        use || return R_SUCCESS
        f = ft
    end
    if st == 0
        gi(S, g, iFOOD(q, f)) > 0 || return R_SUCCESS
        ai!(S, g, iFOOD(q, f), -1)
        pc_set_internal!(S, g, KE_STOLEN, T_FOOD, f)
        pc_set_internal!(S, g, KE_VICTIM_IDX, T_INT, q)
    end
    v = pc_val(S, g, pc_find(S, g, KE_VICTIM_IDX))
    if pc_find(S, g, KE_VICTIM_DONE) == 0
        gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
        feeder_reset_step_k!(S, C, g, K_MAY_RESET, v) == R_CHOICE && return R_CHOICE
        av = gi(S, g, F_DICE_N) == 0 ? 0 : eu_feeder_foods(S, g)
        if av != 0
            vf = 0
            if count_ones(av) == 1 && !OPTIONAL_OTHER
                vf = trailing_zeros(av) + 1
            else
                i = pc_find(S, g, KE_VICTIM_DIE)
                i == 0 && return request_positions!(S, g, KE_VICTIM_DIE, CT_FOOD, av, OPTIONAL_OTHER, v)
                vf = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
            end
            if vf != 0 && dice_with_food(S, g, vf) != 0
                sd, d = pick_die_k!(S, g, K_FEEDER_DIE_DIE, vf, v); sd == R_CHOICE && return R_CHOICE
                take_die!(S, g, d)
                ai!(S, g, iFOOD(v, vf), 1)
            end
        end
        pc_set_internal!(S, g, KE_VICTIM_DONE, T_BOOL, 1)
    end
    if cache
        cache_food_on_bird!(S, g, p, ctx_bird(S, g), f, 1)
    else
        ai!(S, g, iFOOD(p, f), 1)
        FANPACKS && fan_gain!(S, g, p, f)
    end
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_reset_and_gain!(S, C, g, allowed)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    if pc_find(S, g, K_DONE_SFX + KE_FG_RESET) == 0
        roll_all!(S, g)
        pc_set!(S, g, K_DONE_SFX + KE_FG_RESET, T_BOOL, 1)
    end
    for f in 1:5
        (allowed >> (f - 1)) & 1 == 1 || continue
        sd, d = pick_die_k!(S, g, K_FEEDER_DIE_DIE, f); sd == R_CHOICE && return R_CHOICE
        if d > 0
            take_die!(S, g, d)
            ai!(S, g, iFOOD(p, f), 1)
            FANPACKS && fan_gain!(S, g, p, f)
            note_feeder_food!(S, g, p, f)
            si!(S, g, F_RES_FOOD, 1)
            return R_SUCCESS
        end
    end
    return R_SUCCESS
end

function eu_reset_then_feeder_gain!(S, C, g, fmask)
    r = reset_choice_k!(S, g); r != 0 && return r
    if pc_find(S, g, K_DONE_SFX + KE_FG_RESET) == 0
        roll_all!(S, g)
        pc_set!(S, g, K_DONE_SFX + KE_FG_RESET, T_BOOL, 1)
    end
    st = gain_food_from_feeder_k!(S, C, g, KE_FG_RESET, 0, ctx_player(S, g), 0, fmask)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_discard_tray_refill_draw!(S, C, g)
    p = ctx_player(S, g)
    if pc_find(S, g, KE_TRAY_REFRESHED) == 0
        can_draw(S, g) || return R_SUCCESS
        for t in 1:3
            c = gi(S, g, iTRAY(t))
            c != 0 && disc_push!(S, g, c)
            si!(S, g, iTRAY(t), 0)
        end
        for t in 1:3
            c = draw_from_deck!(S, g)
            c == 0 && break
            si!(S, g, iTRAY(t), c)
        end
        pc_set_internal!(S, g, KE_TRAY_REFRESHED, T_BOOL, 1)
    end
    n = 0
    for t in 1:3
        gi(S, g, iTRAY(t)) != 0 && (n += 1)
    end
    n == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_TRAY_CARD)
    i == 0 && return request_choice!(S, g, KE_TRAY_CARD, CT_TRAY, n, false)
    ch = pc_isnothing(S, g, i) ? -1 : pc_val(S, g, i)
    (0 <= ch < n) || return R_SUCCESS
    m = 0
    for t in 1:3
        gi(S, g, iTRAY(t)) == 0 && continue
        if m == ch
            hk_set!(S, g, gi(S, g, iTRAY(t)))
            hand_push!(S, g, p, gi(S, g, iTRAY(t))); si!(S, g, iTRAY(t), 0)
            si!(S, g, F_RES_CARD, 1)
            break
        end
        m += 1
    end
    return R_SUCCESS
end

function eu_black_woodpecker!(S, C, g)
    p = ctx_player(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    n = count_ones(dice_with_food(S, g, FD_INV))
    for _ in 1:n
        eu_take_first!(S, g, FD_INV) || break
        ai!(S, g, iFOOD(p, FD_INV), 1)
        FANPACKS && fan_gain!(S, g, p, FD_INV)
        ai!(S, g, F_RES_FOOD, 1)
    end
    n > 0 && note_feeder_food!(S, g, p, FD_INV)
    return R_SUCCESS
end

function eu_white_backed_woodpecker!(S, C, g)
    st = gain_food_from_feeder_k!(S, C, g, KE_FG_RESET, 0)
    st == R_CHOICE && return R_CHOICE
    st == GF_OK && si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_cache_seed_from_supply!(S, C, g)
    r = opt_gain_k!(S, g); r != 0 && return r
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_SEED, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_gain_habitat_card_from_tray!(S, C, g, h)
    p = ctx_player(S, g)
    n = 0; first_t = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        if c != 0 && has_hab(C, c, h)
            n += 1; first_t == 0 && (first_t = t)
        end
    end
    n == 0 && return R_SUCCESS
    if n == 1
        hk_set!(S, g, gi(S, g, iTRAY(first_t)))
        hand_push!(S, g, p, gi(S, g, iTRAY(first_t))); si!(S, g, iTRAY(first_t), 0)
        si!(S, g, F_RES_CARD, 1)
        return R_SUCCESS
    end
    i = pc_find(S, g, KE_TRAY_CARD)
    i == 0 && return request_choice!(S, g, KE_TRAY_CARD, CT_TRAY, n, false)
    ch = pc_isnothing(S, g, i) ? -1 : pc_val(S, g, i)
    (0 <= ch < n) || (ch = 0)
    m = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && has_hab(C, c, h)) || continue
        if m == ch
            hand_push!(S, g, p, c); si!(S, g, iTRAY(t), 0)
            hk_set!(S, g, c)
            si!(S, g, F_RES_CARD, 1)
            break
        end
        m += 1
    end
    return R_SUCCESS
end

function eu_discard_play_bird!(S, C, g, kind, hab)
    p = ctx_player(S, g)
    if pc_find(S, g, KE_DISCARDED) == 0
        if kind == 1
            held = 0
            for f in 1:6
                (food_avail(S, C, g, p, f) > 0 && (FANPACKS ? pb_pay_mask(S, C, g, p, hab, f) != 0 : pb_any_playable(S, C, g, hab, 0, 0, f))) &&
                    (held |= 1 << (f - 1))
            end
            held == 0 && return R_SUCCESS
            i = pc_find(S, g, KE_DISCARD_FOOD)
            i == 0 && return request_positions!(S, g, KE_DISCARD_FOOD, CT_FOOD, held, true)
            pc_isnothing(S, g, i) && return R_SUCCESS
            f = pc_val(S, g, i)
            food_avail(S, C, g, p, f) < 1 && return R_SUCCESS
            pay_src_k!(S, C, g, p, f, 1, 0, MD_POWER, FANPACKS ? pb_pay_mask(S, C, g, p, hab, f) : -1) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, ctx_bird(S, g))), 1)
        elseif kind == 2
            hm = 0
            for h in 1:min(hand_len(S, g, p), 40)
                pb_any_playable(S, C, g, hab, 0, 0, 0, h) && (hm |= 1 << (h - 1))
            end
            hm == 0 && return R_SUCCESS
            i = pc_find(S, g, KE_DISCARD_CARD)
            i == 0 && return request_positions!(S, g, KE_DISCARD_CARD, CT_HAND, hm, true)
            pc_isnothing(S, g, i) && return R_SUCCESS
            h = pc_val(S, g, i) + 1
            (1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
            disc_push!(S, g, hand_remove!(S, g, p, h))
        else
            any_eggs(S, g, p) || return R_SUCCESS
            pb_any_playable(S, C, g, hab, 0, 0, 0, 0, 1) || return R_SUCCESS
            i = pc_find(S, g, K_EGG_BIRD_RM)
            if i == 0
                rqv_clear!(S, g)
                for j in 1:n_birds(S, g, p)
                    gi(S, g, iBEGG(p, j)) > 0 && rqv_add!(S, g, A_BOARD + j - 1)
                end
                rqv_add!(S, g, A_DECLINE)
                return request_custom!(S, g, K_EGG_BIRD_RM, CT_BOARD)
            end
            pc_isnothing(S, g, i) && return R_SUCCESS
            j = pc_val(S, g, i) + 1
            ((1 <= j <= n_birds(S, g, p)) && gi(S, g, iBEGG(p, j)) > 0) || return R_SUCCESS
            ai!(S, g, iBEGG(p, j), -1)
        end
        pc_set_internal!(S, g, KE_DISCARDED, T_BOOL, 1)
    end
    st = play_bird_from_power_k!(S, C, g, hab, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function eu_eleonoras_falcon!(S, C, g)
    gi(S, g, F_DOUT_N) == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, KE_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, KE_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    n = gi(S, g, F_DOUT_N)
    n == 0 && return R_SUCCESS
    m = 0
    for _ in 1:n
        face_has_food(roll_die!(S, g), FD_RODENT) && (m += 1)
    end
    m > 0 && si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, ctx_player(S, g), ctx_bird(S, g), 1))
    (m > 0 && gi(S, g, F_RES_EGG) > 0) && pred_hit!(S, g)
    return R_SUCCESS
end

function eu_northern_gannet!(S, C, g)
    gi(S, g, F_DOUT_N) == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, KE_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, KE_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    n = gi(S, g, F_DOUT_N)
    n == 0 && return R_SUCCESS
    m = 0
    for _ in 1:n
        face_has_food(roll_die!(S, g), FD_FISH) && (m += 1)
    end
    m > 0 && si!(S, g, F_RES_FOOD, cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_FISH, m))
    m > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

function eu_european_robin!(S, C, g)
    p = ctx_player(S, g)
    av = 0
    for f in 1:6
        gi(S, g, iFGT(f)) > 0 && (av |= 1 << (f - 1))
    end
    av == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_ROBIN_FOOD)
    i == 0 && return request_positions!(S, g, KE_ROBIN_FOOD, CT_FOOD, av, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    gain_food_from_supply!(S, g, p, pc_val(S, g, i), 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_parrot_crossbill!(S, C, g)
    p = ctx_player(S, g)
    gi(S, g, F_DICE_N) == 0 && return R_SUCCESS
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    i = pc_find(S, g, KE_DIE_TO_REMOVE)
    i == 0 && return request_positions!(S, g, KE_DIE_TO_REMOVE, CT_FOOD, eu_feeder_foods(S, g), true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    sd, d = pick_die_k!(S, g, K_FEEDER_DIE_DIE, pc_val(S, g, i)); sd == R_CHOICE && return R_CHOICE
    d > 0 && take_die!(S, g, d)
    gain_food_from_supply!(S, g, p, FD_SEED, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function eu_draw_per_empty_slot!(S, C, g)
    p = ctx_player(S, g)
    empty = 5 - cols_used(S, g, p, gi(S, g, iBHAB(p, ctx_bird(S, g))))
    empty <= 0 && return R_SUCCESS
    if TEMP_CARDS
        st, n = draw_tray_or_deck_k!(S, C, g, empty)
        st == R_CHOICE && return R_CHOICE
        n > 0 && (temp_hold!(S, g, p, n); si!(S, g, F_RES_CARD, 1))
        return R_SUCCESS
    end
    i = pc_find(S, g, KE_LOOKED)
    if i == 0
        st, n = draw_tray_or_deck_k!(S, C, g, empty)
        st == R_CHOICE && return R_CHOICE
        n == 0 && return R_SUCCESS
        i = hand_tail_to_list!(S, g, p, KE_LOOKED, n)
    end
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    if n == 1
        hand_push!(S, g, p, gi(S, g, iPCL(j + 1)))
        si!(S, g, F_RES_CARD, 1)
        return R_SUCCESS
    end
    ki = pc_find(S, g, KE_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KE_KEEP_CARD, CT_NUMERIC, n, false)
    ch = pc_isnothing(S, g, ki) ? -1 : pc_val(S, g, ki)
    (0 <= ch < n) || (ch = 0)
    for m in 1:n
        m == ch + 1 ? hand_push!(S, g, p, gi(S, g, iPCL(j + m))) : disc_push!(S, g, gi(S, g, iPCL(j + m)))
    end
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function eu_eurasian_nutcracker!(S, C, g)
    p = ctx_player(S, g)
    nf = birds_in_hab(S, g, p, FOREST)
    nf == 0 && return R_SUCCESS
    seeds = food_avail(S, C, g, p, FD_SEED)
    mi = pc_find(S, g, KE_MAX_POSSIBLE)
    (seeds == 0 && mi == 0) && return R_SUCCESS
    cc = eu_geti(S, g, KE_CACHED_COUNT, 0)
    ac = eu_geti(S, g, KE_ASK_COUNT, 0)
    maxp = mi > 0 ? pc_val(S, g, mi) : min(5, nf, seeds)
    mi == 0 && pc_set_internal!(S, g, KE_MAX_POSSIBLE, T_INT, maxp)
    for _ in 1:EU_FAM + 1
        cc < maxp || break
        bk = eu_fam(S, g, KE_CACHE_BIRD0, ac)
        bk == 0 && return R_FAIL
        bi = pc_find(S, g, bk)
        if bi == 0
            sel = pc_find(S, g, KE_SELECTED)
            rqv_clear!(S, g); any = false
            for j in 1:n_birds(S, g, p)
                if gi(S, g, iBHAB(p, j)) == FOREST && !eu_list_has(S, g, sel, j) && food_avail(S, C, g, p, FD_SEED, j) > 0
                    rqv_add!(S, g, A_BOARD + j - 1); any = true
                end
            end
            any || break
            rqv_add!(S, g, A_DECLINE)
            return request_custom!(S, g, bk, CT_BOARD)
        end
        if CACHE_PAY_CHOICE && !pc_isnothing(S, g, bi)
            idx = pc_val(S, g, bi) + 1
            if 1 <= idx <= n_birds(S, g, p) && gi(S, g, iBHAB(p, idx)) == FOREST && !eu_list_has(S, g, pc_find(S, g, KE_SELECTED), idx)
                pay_src_k!(S, C, g, p, FD_SEED, 1, idx) == R_CHOICE && return R_CHOICE
                bi = pc_find(S, g, bk)
            end
        end
        ac += 1
        pc_set_internal!(S, g, KE_ASK_COUNT, T_INT, ac)
        pc_isnothing(S, g, bi) && break
        idx = pc_val(S, g, bi) + 1
        if 1 <= idx <= n_birds(S, g, p)
            if gi(S, g, iBHAB(p, idx)) == FOREST && !eu_list_has(S, g, pc_find(S, g, KE_SELECTED), idx) &&
               food_avail(S, C, g, p, FD_SEED, idx) > 0
                spend_food_any!(S, C, g, p, FD_SEED, FOREST, 1, false, idx)
                ai!(S, g, iBCF(p, idx, FD_SEED), 1)
                FANPACKS && fan_event!(S, g, p, PT_CACHE)
                eu_list_push!(S, g, KE_SELECTED, idx)
                cc += 1
                pc_set_internal!(S, g, KE_CACHED_COUNT, T_INT, cc)
            end
        end
    end
    cc > 0 && si!(S, g, F_RES_FOOD, cc)
    return R_SUCCESS
end

function eu_tuck_per_opp_cubes!(S, C, g, h)
    p = ctx_player(S, g)
    cubes = gi(S, g, iCBH(opp(p), h))
    cubes == 0 && return R_SUCCESS
    tc = eu_geti(S, g, KE_TUCKED_COUNT, 0)
    mi = pc_find(S, g, KE_MAX_TUCK)
    maxt = mi > 0 ? pc_val(S, g, mi) : min(cubes, hand_len(S, g, p))
    mi == 0 && pc_set_internal!(S, g, KE_MAX_TUCK, T_INT, maxt)
    for _ in 1:EU_FAM + 1
        tc < maxt || break
        key = eu_fam(S, g, KE_TUCK0, tc)
        key == 0 && return R_FAIL
        st, tucked = eu_tuck_from_hand!(S, C, g, key)
        st == R_CHOICE && return R_CHOICE
        tucked || break
        tc += 1
        pc_set_internal!(S, g, KE_TUCKED_COUNT, T_INT, tc)
    end
    if tc > 0
        st, d = draw_tray_or_deck_k!(S, C, g, tc)
        st == R_CHOICE && return R_CHOICE
        si!(S, g, F_RES_CARD, d)
        si!(S, g, F_RES_TUCK, tc)
    end
    return R_SUCCESS
end

function eu_red_legged_partridge!(S, C, g)
    p = ctx_player(S, g); col = gi(S, g, iBCOL(p, ctx_bird(S, g)))
    if OPTIONAL_GAINS
        any_ok = false
        for h in 1:3
            j = bird_at(S, g, p, h, col)
            (j > 0 && egg_room(S, C, g, p, j)) && (any_ok = true)
        end
        r = opt_gain_k!(S, g, any_ok); r != 0 && return r
    end
    for h in 1:3
        j = bird_at(S, g, p, h, col)
        if j > 0 && gi(S, g, iBEGG(p, j)) < cv(C, bird_card(S, g, p, j), C_EGGLIM)
            ai!(S, g, iBEGG(p, j), 1); ai!(S, g, F_RES_EGG, 1)
        end
    end
    return R_SUCCESS
end

function eu_theklas_lark!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBEGG(p, k)) >= cv(C, bird_card(S, g, p, k), C_EGGLIM) && return R_SUCCESS
    food_avail(S, C, g, p, FD_SEED) == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_DISCARD_SEED)
    i == 0 && return request_choice!(S, g, KE_DISCARD_SEED, CT_BINARY, 1, true)
    (pc_isnothing(S, g, i) || ((pc_tag(S, g, i) == T_BOOL || pc_tag(S, g, i) == T_INT) && pc_val(S, g, i) == 0)) && return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_SEED, 1) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_SEED, gi(S, g, iBHAB(p, k)), 1)
    n = min(2, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
    if n > 0
        ai!(S, g, iBEGG(p, k), n); si!(S, g, F_RES_EGG, n)
    end
    return R_SUCCESS
end

function eu_bonus_then_keep_card!(S, C, g)
    p = ctx_player(S, g)
    eu_bonus_step!(S, g, p) == R_CHOICE && return R_CHOICE
    i = pc_find(S, g, KE_BIRD_CARDS)
    if i == 0
        st, n = draw_tray_or_deck_k!(S, C, g, 3)
        st == R_CHOICE && return R_CHOICE
        n <= 1 && return R_SUCCESS
        i = hand_tail_to_list!(S, g, p, KE_BIRD_CARDS, n)
    end
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    ki = pc_find(S, g, KE_KEEP_CARD)
    ki == 0 && return request_choice!(S, g, KE_KEEP_CARD, CT_NUMERIC, n, false)
    ch = pc_isnothing(S, g, ki) ? -1 : pc_val(S, g, ki)
    (0 <= ch < n) || (ch = 0)
    for m in 1:n
        m == ch + 1 ? hand_push!(S, g, p, gi(S, g, iPCL(j + m))) : disc_push!(S, g, gi(S, g, iPCL(j + m)))
    end
    return R_SUCCESS
end

function eu_corsican_nuthatch!(S, C, g)
    p = ctx_player(S, g)
    eu_bonus_step!(S, g, p) == R_CHOICE && return R_CHOICE
    eu_gain_food_from_feeder!(S, C, g, KE_NUT_RESET, KE_NUT_DIE, KE_NUT_FOOD) == R_CHOICE && return R_CHOICE
    return R_SUCCESS
end

function eu_european_turtle_dove!(S, C, g)
    p = ctx_player(S, g)
    eu_bonus_step!(S, g, p) == R_CHOICE && return R_CHOICE
    i = pc_find(S, g, KE_TD_CHOICE)
    i == 0 && return request_positions!(S, g, KE_TD_CHOICE, CT_NUMERIC, (eu_any_room(S, C, g, p) ? 3 : 1) + (any_source(S, g) ? 4 : 0), false)
    ch = pc_isnothing(S, g, i) ? -1 : pc_val(S, g, i)
    if ch == 0
        eu_gain_food_from_feeder!(S, C, g, KE_TD_RESET, KE_TD_DIE, KE_TD_FOOD) == R_CHOICE && return R_CHOICE
    elseif ch == 1
        eu_lay_egg_with_choice!(S, C, g, KE_EGG_BIRD) == R_CHOICE && return R_CHOICE
    else
        st, _ = draw_tray_or_deck_k!(S, C, g, 1)
        st == R_CHOICE && return R_CHOICE
    end
    return R_SUCCESS
end

function eu_little_bustard!(S, C, g)
    p = ctx_player(S, g)
    eu_bonus_step!(S, g, p) == R_CHOICE && return R_CHOICE
    answered, card = binary_answer(S, g, KE_CARD_OR_EGG)
    if !answered
        if !eu_any_room(S, C, g, p)
            st, _ = draw_tray_or_deck_k!(S, C, g, 1)
            return st == R_CHOICE ? R_CHOICE : R_SUCCESS
        end
        any_source(S, g) && return request_binary!(S, g, KE_CARD_OR_EGG)
        card = false
    end
    if card
        st, _ = draw_tray_or_deck_k!(S, C, g, 1)
        st == R_CHOICE && return R_CHOICE
    else
        eu_lay_egg_with_choice!(S, C, g, KE_EGG_BIRD) == R_CHOICE && return R_CHOICE
    end
    return R_SUCCESS
end

function eu_bonellis_eagle!(S, C, g)
    return R_SUCCESS
end

function eu_black_redstart!(S, C, g)
    p = ctx_player(S, g)
    noegg = 0b111; has = 0
    for j in 1:n_birds(S, g, p)
        has |= 1 << (gi(S, g, iBHAB(p, j)) - 1)
        gi(S, g, iBEGG(p, j)) > 0 && (noegg &= ~(1 << (gi(S, g, iBHAB(p, j)) - 1)))
    end
    noegg &= has
    noegg == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_HABITAT_CHOICE)
    if i > 0
        pc_isnothing(S, g, i) && return R_SUCCESS
        h = pc_val(S, g, i)
        if 1 <= h <= 3 && (noegg >> (h - 1)) & 1 == 1
            for j in 1:n_birds(S, g, p)
                gi(S, g, iBHAB(p, j)) == h && lay_egg_on_bird!(S, C, g, p, j, 1)
            end
            return R_SUCCESS
        end
    end
    rqv_clear!(S, g)
    for h in 1:3
        (noegg >> (h - 1)) & 1 == 1 && rqv_add!(S, g, 114 + h - 1)
    end
    return request_custom!(S, g, KE_HABITAT_CHOICE, CT_HAB)
end

function eu_cache_rodent_per_predator!(S, C, g)
    p = ctx_player(S, g)
    mine = 0; theirs = 0
    for j in 1:n_birds(S, g, p)
        mine += cv(C, bird_card(S, g, p, j), C_PRED)
    end
    for j in 1:n_birds(S, g, opp(p))
        theirs += cv(C, bird_card(S, g, opp(p), j), C_PRED)
    end
    (mine == 0 && theirs == 0) && return R_SUCCESS
    answered, me = binary_answer(S, g, KE_WHICH_PLAYER)
    answered || return request_binary!(S, g, KE_WHICH_PLAYER)
    n = me ? mine : theirs
    n > 0 && cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_RODENT, n)
    return R_SUCCESS
end

function eu_counts_double!(S, C, g)
    si!(S, g, iBDBL(ctx_player(S, g), ctx_bird(S, g)), 1)
    return R_SUCCESS
end

function eu_common_goldeneye!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    n = 0
    for j in 1:n_birds(S, g, p)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        ((nt == NEST_CAVITY || nt == NEST_WILD) && j != k) && (n += 1)
    end
    n == 0 && return R_SUCCESS
    lay_egg_on_bird!(S, C, g, p, k, n)
    return R_SUCCESS
end

function eu_discard_food_tuck!(S, C, g, ft)
    p = ctx_player(S, g); k = ctx_bird(S, g); h = gi(S, g, iBHAB(p, k))
    if ft == 0
        n = 0
        for m in 1:min(5, cards_available(S, g))
            fi = pc_find(S, g, k_food_give_i(m))
            if fi == 0
                av = 0
                for f in 1:6
                    picked = 0
                    for q in 1:m-1
                        pc_val(S, g, pc_find(S, g, k_food_give_i(q))) == f && (picked += 1)
                    end
                    food_avail(S, C, g, p, f) > picked && (av |= 1 << (f - 1))
                end
                av == 0 && break
                return request_positions!(S, g, k_food_give_i(m), CT_FOOD, av, true)
            end
            pc_isnothing(S, g, fi) && break
            n += 1
        end
        n == 0 && return R_SUCCESS
        for m in 1:n
            km = k_food_give_i(m)
            if CACHE_PAY_CHOICE
                pc_find(S, g, K_DONE_PFX + km) > 0 && continue
                pay_src_k!(S, C, g, p, pc_val(S, g, pc_find(S, g, km)), 1) == R_CHOICE && return R_CHOICE
            end
            spend_food_any!(S, C, g, p, pc_val(S, g, pc_find(S, g, km)), h, 1)
            CACHE_PAY_CHOICE && pc_set_internal!(S, g, K_DONE_PFX + km, T_BOOL, 1)
        end
        t = tuck_card_from_deck!(S, g, p, k, n)
        t > 0 && si!(S, g, F_RES_TUCK, t)
        return R_SUCCESS
    end
    av = food_avail(S, C, g, p, ft)
    av <= 0 && return R_SUCCESS
    maxd = min(5, av, cards_available(S, g))
    maxd == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_FOOD_COUNT)
    i == 0 && return request_choice!(S, g, KE_FOOD_COUNT, CT_NUMERIC, maxd + 1, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    ch = pc_val(S, g, i)
    ch == 0 && return R_SUCCESS
    n = min(ch, maxd)
    n <= 0 && return R_SUCCESS
    pay_src_k!(S, C, g, p, ft, n) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, ft, h, n)
    t = tuck_card_from_deck!(S, g, p, k, n)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function eu_dunnock!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    cubes = gi(S, g, iCBH(opp(p), GRASSLAND))
    cubes == 0 && return R_SUCCESS
    n = min(cubes, cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)))
    n > 0 && ai!(S, g, iBEGG(p, k), n)
    return R_SUCCESS
end

function eu_eurasian_magpie!(S, C, g)
    p = ctx_player(S, g)
    cubes = gi(S, g, iCBH(opp(p), GRASSLAND))
    cubes == 0 && return R_SUCCESS
    n_birds(S, g, p) == 0 && return R_SUCCESS
    cc = eu_geti(S, g, KE_CACHED_COUNT, 0)
    for _ in 1:EU_FAM + 1
        cc < cubes || break
        bk = eu_fam(S, g, KE_CACHE_BIRD0, cc)
        bk == 0 && return R_FAIL
        bi = pc_find(S, g, bk)
        bi == 0 && return request_choice!(S, g, bk, CT_BOARD, n_birds(S, g, p), true)
        pc_isnothing(S, g, bi) && break
        j = pc_val(S, g, bi) + 1
        (1 <= j <= n_birds(S, g, p)) || break
        fk = KE_CACHE_FOOD0 + cc
        fi = pc_find(S, g, fk)
        fi == 0 && return request_positions!(S, g, fk, CT_FOOD, FOODS_ALL6, true)
        pc_isnothing(S, g, fi) && break
        ai!(S, g, iBCF(p, j, pc_val(S, g, fi)), 1)
        cc += 1
        pc_set_internal!(S, g, KE_CACHED_COUNT, T_INT, cc)
    end
    return R_SUCCESS
end

function eu_european_honey_buzzard!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g)
    roll_all!(S, g)
    n = 0
    for _ in 1:count_ones(dice_with_food(S, g, FD_INV))
        eu_take_first!(S, g, FD_INV) || break
        ai!(S, g, iFOOD(p, FD_INV), 1); n += 1
    end
    n > 0 && note_feeder_food!(S, g, p, FD_INV)
    return R_SUCCESS
end

function eu_ruff!(S, C, g)
    p = ctx_player(S, g)
    tc = eu_geti(S, g, KE_TUCKED_COUNT, 0)
    drawing = pc_find(S, g, K_DONE_PFX + K_DRAW_SRC_1) > 0
    for _ in 1:4
        (!drawing && tc < 3 && hand_len(S, g, p) > 0) || break
        st, tucked = eu_tuck_from_hand!(S, C, g, KE_TUCK0 + tc)
        st == R_CHOICE && return R_CHOICE
        tucked || break
        tc += 1
        pc_set_internal!(S, g, KE_TUCKED_COUNT, T_INT, tc)
    end
    tc == 0 && return R_SUCCESS
    st, _ = draw_tray_or_deck_k!(S, C, g, tc)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, tc)
    return R_SUCCESS
end

function eu_play_bird_if_all_actions!(S, C, g)
    p = ctx_player(S, g)
    count_ones(gi(S, g, iAU(p))) < 4 && return R_SUCCESS
    st = play_bird_from_power_k!(S, C, g, 0, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function eu_pink_should_trigger(S, g, trig)
    trig_match(S, g, trig) || return false
    return (gi(S, g, iPINKUSED(ctx_player(S, g))) >> (ctx_bird(S, g) - 1)) & 1 == 0
end

@inline function eu_cuckoo_ok(S, C, g, p, k, j)
    c = bird_card(S, g, p, j); nt = cv(C, c, C_NEST)
    return (nt == NEST_BOWL || nt == NEST_GROUND || nt == NEST_WILD) && j != k && gi(S, g, iBEGG(p, j)) < cv(C, c, C_EGGLIM)
end

function eu_common_cuckoo!(S, C, g)
    eu_pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g); n = n_birds(S, g, p)
    okm = 0
    for j in 1:n
        eu_cuckoo_ok(S, C, g, p, k, j) && (okm |= 1 << (j - 1))
    end
    okm == 0 && return R_SUCCESS
    i = pc_find(S, g, KE_CUCKOO_EGG_BIRD)
    i == 0 && return request_positions!(S, g, KE_CUCKOO_EGG_BIRD, CT_BOARD, okm, OPTIONAL_GAINS)
    pc_isnothing(S, g, i) && return R_SUCCESS
    j = pc_val(S, g, i) + 1
    (1 <= j <= n && eu_cuckoo_ok(S, C, g, p, k, j)) && ai!(S, g, iBEGG(p, j), 1)
    return R_SUCCESS
end

function eu_eurasian_golden_oriole!(S, C, g)
    eu_pink_should_trigger(S, g, PT_GAIN_FOOD) || return R_NOTTRIG
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    hi = dice_with_food(S, g, FD_INV) != 0; hf = dice_with_food(S, g, FD_FRUIT) != 0
    (hi || hf) || return R_SUCCESS
    if (hi && hf) || OPTIONAL_GAINS
        i = pc_find(S, g, KE_ORIOLE_FOOD)
        i == 0 && return request_positions!(S, g, KE_ORIOLE_FOOD, CT_FOOD, (hi ? 1 << (FD_INV - 1) : 0) | (hf ? 1 << (FD_FRUIT - 1) : 0), true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        f = pc_val(S, g, i)
    else
        f = hi ? FD_INV : FD_FRUIT
    end
    select_and_take_k!(S, C, g, f, KE_ORIOLE_DIE) == R_CHOICE && return R_CHOICE
    return R_SUCCESS
end

function eu_eurasian_tree_sparrow!(S, C, g)
    eu_pink_should_trigger(S, g, PT_GAIN_FOOD) || return R_NOTTRIG
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    dice_with_food(S, g, FD_SEED) == 0 && return R_SUCCESS
    r = opt_gain_k!(S, g, count_ones(dice_with_food(S, g, FD_SEED)) == 1); r != 0 && return r
    select_and_take_k!(S, C, g, FD_SEED, KE_SPARROW_DIE) == R_CHOICE && return R_CHOICE
    return R_SUCCESS
end

function eu_european_goldfinch!(S, C, g)
    eu_pink_should_trigger(S, g, PT_TUCK) || return R_NOTTRIG
    r = opt_gain_k!(S, g, can_draw(S, g)); r != 0 && return r
    t = tuck_card_from_deck!(S, g, ctx_player(S, g), ctx_bird(S, g), 1)
    t > 0 && si!(S, g, F_RES_TUCK, t)
    return R_SUCCESS
end

function eu_snow_bunting!(S, C, g)
    eu_pink_should_trigger(S, g, PT_TUCK) || return R_NOTTRIG
    st, tucked = eu_tuck_from_hand!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    st, _ = draw_tray_or_deck_k!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end
