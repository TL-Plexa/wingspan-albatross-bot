function power_promo_europe!(S, C, g, card)
    card == 498 && return fan_swift!(S, C, g)
    card == 499 && return feu_black_necked_grebe!(S, C, g)
    card == 500 && return feu_common_crane!(S, C, g)
    card == 501 && return feu_common_eider!(S, C, g)
    card == 502 && return feu_common_murre!(S, C, g)
    card == 503 && return feu_common_pheasant!(S, C, g)
    card == 504 && return feu_common_snipe!(S, C, g)
    card == 505 && return feu_opp_has_gain!(S, C, g, FD_FISH)
    card == 506 && return feu_common_wood_pigeon!(S, C, g)
    card == 507 && return feu_crested_tit!(S, C, g)
    card == 508 && return feu_eurasian_curlew!(S, C, g)
    card == 509 && return feu_eurasian_siskin!(S, C, g)
    card == 510 && return feu_eurasian_wren!(S, C, g)
    card == 511 && return feu_eurasian_wryneck!(S, C, g)
    card == 512 && return feu_european_herring_gull!(S, C, g)
    card == 513 && return feu_european_serin!(S, C, g)
    card == 514 && return feu_iberian_magpie!(S, C, g)
    card == 515 && return feu_italian_sparrow!(S, C, g)
    card == 516 && return fan_copy_opp_foods!(S, C, g)
    card == 517 && return feu_mediterranean_shearwater!(S, C, g)
    card == 518 && return feu_merlin!(S, C, g)
    card == 519 && return feu_opp_has_gain!(S, C, g, FD_RODENT)
    card == 520 && return feu_spotless_starling!(S, C, g)
    card == 521 && return feu_tree_pipit!(S, C, g)
    card == 522 && return fan_copy_opp_foods!(S, C, g)
    return R_NOTPORTED
end

function start_need_promo_europe(S, C, g, c, p, k)
    c == 498 && return fan_swift_ok(S, g) ? 1 : 0
    (c == 499 || c == 510 || c == 518) && return -1
    (c == 501 || c == 512 || c == 513 || c == 517) && return -1
    c == 500 && return feu_crane_seed(S, C, g) ? 1 : 0
    c == 502 && return feu_murre_n(S, g, p, k) > 0 && can_draw(S, g) ? 1 : 0
    c == 504 && return feu_action_types(S, g, p) > 0 && can_draw(S, g) ? 1 : 0
    c == 505 && return gi(S, g, iFOOD(opp(p), FD_FISH)) > 0 ? 1 : 0
    c == 519 && return gi(S, g, iFOOD(opp(p), FD_RODENT)) > 0 ? 1 : 0
    c == 520 && return can_draw(S, g) ? 1 : 0
    (c == 509 || c == 521) && return 1
    ok = c == 503 ? (feu_two_eggs_everywhere(S, g, p) && egg_room(S, C, g, p, k)) :
         c == 506 ? (gi(S, g, F_DICE_N) == 0 || feeder_can_reset(S, g) || feu_pair_mask(S, g) != 0) :
         c == 507 ? feu_five_foods(S, g, p) :
         c == 508 ? (feu_predator_here(S, C, g, p, k) && egg_room(S, C, g, p, k)) :
         c == 511 ? total_food(S, g, p) > total_food(S, g, opp(p)) :
         c == 514 ? feu_magpie_mask(S, C, g, p, k) & oc_room_mask(S, C, g, p) != 0 :
         c == 515 ? feu_sparrow_ok(S, C, g, p, k) :
         (c == 516 || c == 522) ? oc_have_mask(S, g, opp(p), 6) != 0 : false
    ok || return 0
    return OPTIONAL_GAINS ? -1 : 1
end

function start_no_key_promo_europe(c)
    c == 501 && return (KO_ADJACENT_BIRD, false)
    (c == 503 || c == 508) && return (KO_EGGS_TO_LAY, true)
    c == 506 && return (KF_PAIR_DIE, false)
    c == 507 && return (KF_CACHE_SUPPLY, false)
    c == 511 && return (KF_G1_DIE, false)
    c == 512 && return (K_CARD_TO_TUCK, false)
    c == 517 && return (KO_DISCARD_BONUS, false)
    (c == 516 || c == 522) && return (KF_GAIN_FOOD, false)
    return (0, false)
end

function feu_black_necked_grebe!(S, C, g)
    pink_should_trigger(S, g, PT_COST3) || return R_NOTTRIG
    r = opt_gain_k!(S, g, any_source(S, g)); r != 0 && return r
    st, d = draw_tray_or_deck_k!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function feu_eurasian_wren!(S, C, g)
    pink_should_trigger(S, g, PT_WHITE) || return R_NOTTRIG
    st, f = fan_feeder_gain!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function feu_merlin!(S, C, g)
    pink_should_trigger(S, g, PT_FLOCK) || return R_NOTTRIG
    r = opt_gain_k!(S, g, can_draw(S, g)); r != 0 && return r
    fan_tuck_deck_n!(S, g, 1)
    gi(S, g, F_RES_TUCK) > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

@inline feu_crane_seed(S, C, g) = (c = fan_top_discard(S, g); c != 0 && fan_food_count(C, c, FD_SEED) > 0)
function feu_common_crane!(S, C, g)
    feu_crane_seed(S, C, g) || return R_SUCCESS
    si!(S, g, F_RES_FOOD, gain_food_from_supply!(S, g, ctx_player(S, g), FD_SEED, 1))
    return R_SUCCESS
end

function feu_common_eider!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if !fan_marked(S, g, KO_ADJACENT_BIRD)
        gi(S, g, iBEGG(p, k)) > 0 || return R_SUCCESS
        m = fan_adjacent_mask(S, g, p, k) & oc_room_mask(S, C, g, p)
        m == 0 && return R_SUCCESS
        i = pc_find(S, g, KO_ADJACENT_BIRD)
        i == 0 && return request_positions!(S, g, KO_ADJACENT_BIRD, CT_BOARD, m, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        v = pc_val(S, g, i)
        j = (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) ? v + 1 : trailing_zeros(m) + 1
        ai!(S, g, iBEGG(p, k), -1); ai!(S, g, iBEGG(p, j), 1)
        fan_mark!(S, g, KO_ADJACENT_BIRD)
    end
    st, d = draw_tray_or_deck_k!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function feu_opp_has_gain!(S, C, g, f)
    gi(S, g, iFOOD(opp(ctx_player(S, g)), f)) > 0 || return R_SUCCESS
    pred_hit!(S, g)
    return oc_if_opp_has_gain!(S, C, g, f, false)
end

function feu_pair_mask(S, g)
    n = gi(S, g, F_DICE_N); seen = 0; two = 0; m = 0
    for d in 1:n
        b = 1 << gi(S, g, iDICE(d))
        two |= seen & b; seen |= b
    end
    for d in 1:n
        b = 1 << gi(S, g, iDICE(d))
        two & b != 0 && (m |= 1 << (d - 1); two &= ~b)
    end
    return m
end
function feu_common_wood_pigeon!(S, C, g)
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    m = feu_pair_mask(S, g)
    m == 0 && return R_SUCCESS
    d = trailing_zeros(m) + 1
    if OPTIONAL_GAINS || count_ones(m) > 1
        i = pc_find(S, g, KF_PAIR_DIE)
        if i == 0
            rqv_clear!(S, g)
            for x in 1:gi(S, g, F_DICE_N)
                (m >> (x - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + x - 1)
            end
            OPTIONAL_GAINS && rqv_add!(S, g, A_DECLINE)
            return request_custom!(S, g, KF_PAIR_DIE, CT_DIE)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        v = pc_val(S, g, i)
        (0 <= v <= 4 && (m >> v) & 1 == 1) && (d = v + 1)
    end
    face = gi(S, g, iDICE(d)); f = face_food1(face); f2 = face_food2(face)
    if f2 != 0
        i = pc_find(S, g, KF_PAIR_FOOD)
        if i == 0
            rqv_clear!(S, g); rqv_add!(S, g, A_FOOD + f - 1); rqv_add!(S, g, A_FOOD + f2 - 1)
            return request_custom!(S, g, KF_PAIR_FOOD, CT_FOOD)
        end
        pc_val(S, g, i) == f2 && (f = f2)
    end
    p = ctx_player(S, g)
    take_die!(S, g, d)
    gain_food_from_supply!(S, g, p, f, 1)
    note_feeder_food!(S, g, p, f)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function feu_eurasian_wryneck!(S, C, g)
    p = ctx_player(S, g)
    total_food(S, g, p) > total_food(S, g, opp(p)) || return R_SUCCESS
    st, f = fan_feeder_gain!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function feu_european_herring_gull!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    si!(S, g, F_RES_TUCK, 1)
    c = fan_disc_pop!(S, g)
    if c != 0
        hand_push_known!(S, g, ctx_player(S, g), c); si!(S, g, F_RES_CARD, 1)
    end
    return R_SUCCESS
end

function feu_european_serin!(S, C, g)
    p = ctx_player(S, g)
    (total_food(S, g, p) > 0 && can_draw(S, g)) || return R_SUCCESS
    answered, use = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    use || return R_SUCCESS
    h = gi(S, g, iBHAB(p, ctx_bird(S, g)))
    for f in 1:6
        spend_food!(S, g, p, f, h, gi(S, g, iFOOD(p, f)))
    end
    return fan_tuck_deck_n!(S, g, 3)
end

@inline feu_sparrow_ok(S, C, g, p, k) = 2 <= gi(S, g, iBEGG(p, k)) <= 3 && egg_room(S, C, g, p, k)
function feu_italian_sparrow!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    feu_sparrow_ok(S, C, g, p, k) || return R_SUCCESS
    r = opt_gain_k!(S, g); r != 0 && return r
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end

function feu_spotless_starling!(S, C, g)
    if pc_find(S, g, KF_I_RUN_CARD) == 0
        c = draw_from_deck!(S, g)
        c == 0 && return R_SUCCESS
        disc_push!(S, g, c)
        pc_set_internal!(S, g, KF_I_RUN_CARD, T_CARD, c)
    end
    c = fan_geti(S, g, KF_I_RUN_CARD, 0)
    (c > 0 && fan_copy_ok(C, c)) || return R_SUCCESS
    i = pc_find(S, g, KF_COPY_POWER)
    i == 0 && return request_choice!(S, g, KF_COPY_POWER, CT_BINARY, 1, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    return fan_run_card!(S, g, c)
end

function feu_tree_pipit!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_step(S, g) < 1
        gain_food_from_supply!(S, g, p, FD_INV, 1)
        fan_step!(S, g, 1)
    end
    si!(S, g, F_RES_FOOD, 1)
    m = 0
    for j in 1:n_birds(S, g, q)
        gi(S, g, iBEGG(q, j)) > 0 && (m |= 1 << (j - 1))
    end
    m == 0 && return R_SUCCESS
    i = pc_find(S, g, KF_OPP_GIVE_EGG)
    i == 0 && return request_positions!(S, g, KF_OPP_GIVE_EGG, CT_BOARD, m, true, q)
    pc_isnothing(S, g, i) && return R_SUCCESS
    v = pc_val(S, g, i)
    j = (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) ? v + 1 : trailing_zeros(m) + 1
    ai!(S, g, iBEGG(q, j), -1)
    ai!(S, g, iFOOD(q, FD_INV), 1)
    return R_SUCCESS
end

function feu_eurasian_siskin!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_foods_n(S, g, KF_OPP_GIVE_FOOD) == 0
        st, f = fan_next_paid!(S, C, g, KF_OPP_GIVE_FOOD, oc_avail_mask(S, C, g, q, MD_ANY), true, 0, q, MD_ANY)
        st == R_CHOICE && return R_CHOICE
        if f > 0
            spend_food_any!(S, C, g, q, f, FOREST, 1, false, 0, MD_ANY)
            gain_food_from_supply!(S, g, p, f, 1)
        end
    end
    if fan_foods_n(S, g, KF_OPP_GIVE_FOOD) > 0
        room = oc_room_mask(S, C, g, q); n = 2
        if OPTIONAL_OTHER && room != 0
            i = pc_find(S, g, KF_OPP_EGG_1)
            i == 0 && return request_positions!(S, g, KF_OPP_EGG_1, CT_BOARD, room, true, q)
            v = pc_isnothing(S, g, i) ? -1 : pc_val(S, g, i)
            if 0 <= v < n_birds(S, g, q) && cv(C, bird_card(S, g, q, v + 1), C_EGGLIM) - gi(S, g, iBEGG(q, v + 1)) >= 2
                e = pc_find(S, g, KO_EGGS_TO_LAY)
                e == 0 && return request_positions!(S, g, KO_EGGS_TO_LAY, CT_NUMERIC, 0b110, false, q)
                n = clamp(pc_val(S, g, e), 1, 2)
            end
        end
        fan_lay_on!(S, C, g, q, KF_OPP_EGG_1, room, n, OPTIONAL_OTHER)[1] == R_CHOICE && return R_CHOICE
    end
    return fan_tuck_deck_n!(S, g, 2)
end

function feu_mediterranean_shearwater!(S, C, g)
    p = ctx_player(S, g)
    if !fan_marked(S, g, KO_DISCARD_BONUS)
        st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), true)
        st == R_CHOICE && return R_CHOICE
        e == 0 && return R_SUCCESS
        bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
        fan_draw_bonus_list!(S, g, 4)
        fan_mark!(S, g, KO_DISCARD_BONUS)
    end
    fan_bonus_keep1!(S, C, g) == R_CHOICE && return R_CHOICE
    st, d = draw_tray_or_deck_k!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function feu_two_eggs_everywhere(S, g, p)
    m = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBEGG(p, j)) >= 2 && (m |= 1 << gi(S, g, iBHAB(p, j)))
    end
    return count_ones(m) == 3
end
function feu_common_pheasant!(S, C, g)
    feu_two_eggs_everywhere(S, g, ctx_player(S, g)) || return R_SUCCESS
    return fan_eggs_here!(S, C, g, 3)[1] == R_CHOICE ? R_CHOICE : R_SUCCESS
end

@inline feu_action_types(S, g, p) = count_ones(gi(S, g, iAU(p)) & 15)
function feu_common_snipe!(S, C, g)
    p = ctx_player(S, g)
    n = fan_draw_list!(S, g, feu_action_types(S, g, p))
    n == 0 && return R_SUCCESS
    i = pc_find(S, g, KF_KEEP_OR_TUCK)
    i == 0 && return request_choice!(S, g, KF_KEEP_OR_TUCK, CT_BINARY, 2, OPTIONAL_GAINS)
    keep = pc_istrue(S, g, i); none = pc_isnothing(S, g, i); e = 0
    if !none
        st, e = fan_num_k!(S, g, keep ? KA_KEEP_CARD : KF_TUCK_DRAWN, n, false)
        st == R_CHOICE && return R_CHOICE
    end
    l = pc_find(S, g, KA_DRAWN_CARDS)
    for m in 1:n
        c = as_lget(S, g, l, m)
        if m != e
            disc_push!(S, g, c)
        elseif keep
            hand_push!(S, g, p, c); si!(S, g, F_RES_CARD, 1)
        else
            ai!(S, g, iBTUCK(p, ctx_bird(S, g)), 1); si!(S, g, F_RES_TUCK, 1)
        end
    end
    return R_SUCCESS
end

function feu_predator_here(S, C, g, p, k)
    for j in 1:n_birds(S, g, p)
        (gi(S, g, iBHAB(p, j)) == gi(S, g, iBHAB(p, k)) && cv(C, bird_card(S, g, p, j), C_PRED) == 1) && return true
    end
    return false
end
function feu_eurasian_curlew!(S, C, g)
    feu_predator_here(S, C, g, ctx_player(S, g), ctx_bird(S, g)) || return R_SUCCESS
    return fan_eggs_here!(S, C, g, 2)[1] == R_CHOICE ? R_CHOICE : R_SUCCESS
end

@inline feu_murre_n(S, g, p, k) = count_ones(fan_row_col_mask(S, g, p, k) & ~(1 << (k - 1)))
feu_common_murre!(S, C, g) = fan_tuck_deck_n!(S, g, feu_murre_n(S, g, ctx_player(S, g), ctx_bird(S, g)))

@inline feu_five_foods(S, g, p) = count_ones(oc_have_mask(S, g, p, 6)) == 5
function feu_crested_tit!(S, C, g)
    feu_five_foods(S, g, ctx_player(S, g)) || return R_SUCCESS
    for _ in 1:4
        fan_foods_n(S, g, KF_CACHE_SUPPLY) < 4 || break
        st, f = fan_cache_supply_k!(S, C, g, FOODS_ALL6)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    si!(S, g, F_RES_FOOD, fan_foods_n(S, g, KF_CACHE_SUPPLY))
    return R_SUCCESS
end

function feu_magpie_mask(S, C, g, p, k)
    a = fan_adjacent_mask(S, g, p, k); m = 0
    for j in 1:n_birds(S, g, p)
        nt = cv(C, bird_card(S, g, p, j), C_NEST)
        ((a >> (j - 1)) & 1 == 1 && (nt == NEST_PLATFORM || nt == NEST_WILD)) && (m |= 1 << (j - 1))
    end
    return m
end
feu_iberian_magpie!(S, C, g) = lay_each_k!(S, C, g, feu_magpie_mask(S, C, g, ctx_player(S, g), ctx_bird(S, g)), 2)
