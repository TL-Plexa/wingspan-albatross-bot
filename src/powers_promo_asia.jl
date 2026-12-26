function power_promo_asia!(S, C, g, card)
    card == 448 && return fas_bali_starling!(S, C, g)
    card == 449 && return fas_bengal_florican!(S, C, g)
    card == 450 && return fas_broadbill!(S, C, g)
    card == 451 && return fas_blood_pheasant!(S, C, g)
    card == 452 && return fas_brahminy_starling!(S, C, g)
    card == 453 && return fas_copper_pheasant!(S, C, g)
    card == 454 && return fas_crimson_tragopan!(S, C, g)
    card == 455 && return fas_daurian_jackdaw!(S, C, g)
    card == 456 && return fas_demoiselle_crane!(S, C, g)
    card == 457 && return fas_giant_fish_owl!(S, C, g)
    card == 458 && return fas_great_argus!(S, C, g)
    card == 459 && return fas_great_eared_nightjar!(S, C, g)
    card == 460 && return fas_racket_tailed_drongo!(S, C, g)
    card == 461 && return fas_greater_spotted_eagle!(S, C, g)
    card == 462 && return fas_indian_courser!(S, C, g)
    card == 463 && return fas_paradise_flycatcher!(S, C, g)
    card == 464 && return fas_luzon_bleeding_heart!(S, C, g)
    card == 465 && return fas_nicobar_pigeon!(S, C, g)
    card == 466 && return fan_tuck_cache_cost!(S, C, g, FD_FISH)
    card == 467 && return fas_pinktail!(S, C, g)
    card == 468 && return fas_purple_sunbird!(S, C, g)
    card == 469 && return fas_steppe_eagle!(S, C, g)
    card == 470 && return fas_sulu_hornbill!(S, C, g)
    card == 471 && return fas_taiwan_blue_magpie!(S, C, g)
    card == 472 && return fas_whiskered_treeswift!(S, C, g)
    return R_NOTPORTED
end

function start_need_promo_asia(S, C, g, c, p, k)
    (c == 448 || c == 449) && return bonus_available(S, g) > 0 ? 1 : 0
    c == 453 && return fas_copper_open(S, C, g, p) ? 1 : 0
    c == 455 && return fan_tile_ok(S, g) ? 1 : 0
    (c == 456 || c == 467) && return can_draw(S, g) ? 1 : 0
    c == 459 && return gi(S, g, F_DECK_N) > 0 ? 1 : 0
    c == 457 && return (bonus_available(S, g) > 0 || gi(S, g, iBONLEN(p)) > 0) ? 1 : 0
    c == 463 && return 1
    c == 469 && return gi(S, g, F_BDISC_N) > 0 ? 1 : 0
    c == 470 && return (fas_bonus_birds(S, C, g, opp(p)) > 0 && bonus_available(S, g) > 0) ? 1 : 0
    (c == 450 || c == 462) && return -1
    (c == 451 || c == 452 || c == 454 || c == 458 || c == 460 || c == 461 || c == 464 || c == 465 || c == 466 || c == 468 ||
     c == 471 || c == 472) && return -1
    return 0
end

function start_no_key_promo_asia(c)
    c == 451 && return (KF_GAIN_FOOD, false)
    c == 452 && return (KF_PAY_FOOD, false)
    c == 454 && return (KF_GIVE_FOOD, false)
    c == 458 && return (KF_CACHE_OWN, false)
    (c == 460 || c == 466) && return (K_CARD_TO_TUCK, false)
    c == 461 && return (KF_TRAY_TUCK, false)
    c == 465 && return (KF_TUCK_1, false)
    c == 471 && return (KF_COST_KIND, false)
    return (0, false)
end

function fas_bali_starling!(S, C, g)
    fan_draw_bonus_list!(S, g, 1) == 0 && return R_SUCCESS
    n = fan_geti(S, g, KF_I_N, 0)
    i = pc_find(S, g, KF_REDRAW_BONUS)
    if i > 0
        yes = pc_istrue(S, g, i); pc_delete!(S, g, i)
        if yes
            x = iPCL(pc_val(S, g, pc_find(S, g, KA_DRAWN_BONUS)) + 1)
            bdisc_push!(S, g, gi(S, g, x)); si!(S, g, x, draw_bonus_card!(S, g))
        end
        n = yes ? n + 1 : 3
        fan_seti!(S, g, KF_I_N, n)
    end
    (n < 3 && bonus_available(S, g) > 0) && return request_binary!(S, g, KF_REDRAW_BONUS)
    return fan_bonus_keep1!(S, C, g)
end

function fas_bengal_florican!(S, C, g)
    p = ctx_player(S, g)
    n = fan_draw_bonus_list!(S, g, 3)
    st, e = fan_num_k!(S, g, KF_SCORE_DRAWN, n, false)
    st == R_CHOICE && return R_CHOICE
    e == 0 && return R_SUCCESS
    l = pc_find(S, g, KA_DRAWN_BONUS)
    x = bonus_score(S, C, g, p, as_lget(S, g, l, e))
    if OPTIONAL_GAINS && x > 0
        every = false
        if x > 9
            answered, every = binary_answer(S, g, K_USE_GAIN)
            answered || return request_binary!(S, g, K_USE_GAIN)
        end
        if !every
            i = pc_find(S, g, KF_COUNT)
            i == 0 && return request_count!(S, g, KF_COUNT, x, false)
            x = clamp(pc_val(S, g, i), 0, x)
        end
    end
    for m in 1:n
        bdisc_push!(S, g, as_lget(S, g, l, m))
    end
    x > 0 && cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_SEED, x)
    si!(S, g, F_RES_FOOD, x)
    return R_SUCCESS
end

function fas_giant_fish_owl!(S, C, g)
    p = ctx_player(S, g)
    fan_draw_bonus_list!(S, g, 1)
    fan_bonus_keep1!(S, C, g) == R_CHOICE && return R_CHOICE
    if !fan_marked(S, g, KO_DISCARD_BONUS)
        st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), true)
        st == R_CHOICE && return R_CHOICE
        e == 0 && return R_SUCCESS
        bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
        fan_mark!(S, g, KO_DISCARD_BONUS)
    end
    st, n = fan_part_k!(S, g, 3)
    st == R_CHOICE && return R_CHOICE
    n > 0 && cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_FISH, n)
    si!(S, g, F_RES_FOOD, n)
    return R_SUCCESS
end

function fas_steppe_eagle!(S, C, g)
    if pc_find(S, g, KA_DRAWN_BONUS) == 0
        n = min(3, gi(S, g, F_BDISC_N))
        n == 0 && return R_SUCCESS
        j = fan_list!(S, g, KA_DRAWN_BONUS, T_LBONUS, n)
        for m in 1:n
            si!(S, g, iPCL(j + m), oc_bdisc_delete!(S, g, rng_range!(S, g, U_RNG, 1, gi(S, g, F_BDISC_N))))
        end
        fan_event!(S, g, ctx_player(S, g), PT_BONUS)
    end
    return fan_bonus_keep1!(S, C, g)
end

function fas_bonus_birds(S, C, g, q)
    n = 0
    for j in 1:n_birds(S, g, q)
        cv(C, bird_card(S, g, q, j), C_BONUSP) == 1 && (n += 1)
    end
    return n
end
function fas_sulu_hornbill!(S, C, g)
    n = fas_bonus_birds(S, C, g, opp(ctx_player(S, g)))
    n == 0 && return R_SUCCESS
    fan_draw_bonus_list!(S, g, n)
    return fan_bonus_keep1!(S, C, g)
end

fas_daurian_jackdaw!(S, C, g) = fan_cache_tile!(S, g, ctx_player(S, g), ctx_bird(S, g))

function fas_broadbill!(S, C, g)
    pink_should_trigger(S, g, PT_CACHE) || return R_NOTTRIG
    st, f = fan_cache_supply_k!(S, C, g, FOODS_ALL6)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fas_blood_pheasant!(S, C, g)
    m = 0
    for f in 1:6
        dice_with_food(S, g, f) == 0 && (m |= 1 << (f - 1))
    end
    m == 0 && return R_SUCCESS
    st, f = fan_next_food!(S, g, KF_GAIN_FOOD, m, OPTIONAL_START || OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    f == 0 && return R_SUCCESS
    gain_food_from_supply!(S, g, ctx_player(S, g), f, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function fas_brahminy_starling!(S, C, g)
    for _ in 1:3
        d = fan_foods_n(S, g, KF_PAY_FOOD)
        (d == 0 || (d < 3 && can_draw(S, g))) || break
        st, f = fan_pay_food_k!(S, C, g, FOODS_ALL6, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
        fan_seti!(S, g, KF_I_N, fan_geti(S, g, KF_I_N, 0) + tuck_card_from_deck!(S, g, ctx_player(S, g), ctx_bird(S, g), 1))
    end
    fan_foods_n(S, g, KF_PAY_FOOD) == 0 && return R_SUCCESS
    st, f = fan_feeder_gain!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, fan_geti(S, g, KF_I_N, 0)); si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function fas_purple_sunbird!(S, C, g)
    if RESET_CHOICE
        r = reset_choice_k!(S, g); r != 0 && return r
    else
        answered, act = binary_answer(S, g, K_ACTIVATE_COOP)
        answered || return request_binary!(S, g, K_ACTIVATE_COOP)
        act || return R_SUCCESS
    end
    if fan_step(S, g) < 1
        roll_all!(S, g); fan_step!(S, g, 1)
    end
    fan_each_gains_die!(S, C, g, true) == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, fan_geti(S, g, KF_I_N, 0))
    return R_SUCCESS
end

function fas_taiwan_blue_magpie!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if fan_step(S, g) < 1
        i = pc_find(S, g, KF_COST_KIND)
        if i == 0
            m = (total_food_avail(S, C, g, p) > 0 ? 1 : 0) | (total_eggs(S, g, p) > 0 ? 2 : 0) | (hand_len(S, g, p) > 0 ? 4 : 0)
            m == 0 && return R_SUCCESS
            return request_positions!(S, g, KF_COST_KIND, CT_NUMERIC, m, true)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        kind = pc_val(S, g, i)
        if kind == 0
            st, f = fan_pay_food_k!(S, C, g, FOODS_ALL6, false)
            st == R_CHOICE && return R_CHOICE
        elseif kind == 1
            em = 0
            for j in 1:n_birds(S, g, p)
                gi(S, g, iBEGG(p, j)) > 0 && (em |= 1 << (j - 1))
            end
            v = trailing_zeros(em)
            if count_ones(em) > 1
                i = pc_find(S, g, KF_PAY_EGG)
                i == 0 && return request_positions!(S, g, KF_PAY_EGG, CT_BOARD, em, false)
                v = pc_val(S, g, i)
            end
            (0 <= v < BOARD_CAP && (em >> v) & 1 == 1) && ai!(S, g, iBEGG(p, v + 1), -1)
        else
            h = 0
            if hand_len(S, g, p) > 1
                i = pc_find(S, g, KF_HAND_DISCARD)
                i == 0 && return request_choice!(S, g, KF_HAND_DISCARD, CT_HAND, hand_len(S, g, p), false)
                h = pc_val(S, g, i)
            end
            0 <= h < hand_len(S, g, p) && disc_push!(S, g, hand_remove!(S, g, p, h + 1))
        end
        fan_step!(S, g, 1)
    end
    fm = 0; n = 0
    for d in 1:2
        st, f = fan_feeder_gain!(S, C, g, d)
        st == R_CHOICE && return R_CHOICE
        if f > 0
            fm |= 1 << (f - 1); n += 1
        end
    end
    si!(S, g, F_RES_FOOD, n)
    fm == 0 && return R_SUCCESS
    cf = trailing_zeros(fm) + 1
    if OPTIONAL_GAINS || count_ones(fm) > 1
        st, cf = fan_next_food!(S, g, KF_CACHE_GAINED, fm, OPTIONAL_GAINS)
        st == R_CHOICE && return R_CHOICE
    end
    if cf > 0
        spend_food_any!(S, C, g, p, cf, gi(S, g, iBHAB(p, k)), 1, false, k)
        cache_food_on_bird!(S, g, p, k, cf, 1, false)
    end
    return R_SUCCESS
end

function fas_whiskered_treeswift!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    food_avail(S, C, g, p, FD_INV, k) > 0 || return R_SUCCESS
    answered, yes = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    yes || return R_SUCCESS
    pay_src_k!(S, C, g, p, FD_INV, 1, k) == R_CHOICE && return R_CHOICE
    spend_food_any!(S, C, g, p, FD_INV, gi(S, g, iBHAB(p, k)), 1, false, k)
    cache_food_on_bird!(S, g, p, k, FD_INV, 1, false)
    si!(S, g, F_RES_FOOD, 1); si!(S, g, F_RES_CARD, draw_cards_from_deck!(S, g, p, 1))
    return R_SUCCESS
end

function fas_column_mask(S, C, g, p, col)
    a = bird_in_column(S, C, g, p, FOREST, col); b = bird_in_column(S, C, g, p, GRASSLAND, col); c = bird_in_column(S, C, g, p, WETLAND, col)
    (a > 0 && b > 0 && c > 0) || return 0
    return (1 << (a - 1)) | (1 << (b - 1)) | (1 << (c - 1))
end
function fas_copper_open(S, C, g, p)
    m = 0
    for col in 0:4
        m |= fas_column_mask(S, C, g, p, col)
    end
    return m & oc_room_mask(S, C, g, p) != 0
end
function fas_copper_pheasant!(S, C, g)
    p = ctx_player(S, g); n = 0
    for col in 0:4
        st, l = fan_lay_on!(S, C, g, p, KF_EGG_1 + col, fas_column_mask(S, C, g, p, col), 1, OPTIONAL_GAINS)
        st == R_CHOICE && return R_CHOICE
        n += l
    end
    si!(S, g, F_RES_EGG, n)
    return R_SUCCESS
end

function fas_crimson_tragopan!(S, C, g)
    p = ctx_player(S, g); q = opp(p); k = ctx_bird(S, g)
    if !fan_marked(S, g, KF_GIVE_FOOD)
        m = oc_avail_mask(S, C, g, p)
        (m == 0 || !egg_room(S, C, g, p, k)) && return R_SUCCESS
        i = pc_find(S, g, KF_GIVE_FOOD)
        i == 0 && return request_positions!(S, g, KF_GIVE_FOOD, CT_FOOD, m, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        st, yes = fan_opp_accept_k!(S, g, q)
        st == R_CHOICE && return R_CHOICE
        if yes
            f = pc_val(S, g, i)
            pay_src_k!(S, C, g, p, f, 1) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1, false); ai!(S, g, iFOOD(q, f), 1)
        end
        fan_mark!(S, g, KF_GIVE_FOOD)
    end
    st, l = fan_eggs_here!(S, C, g, 2)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fas_great_argus!(S, C, g)
    p = ctx_player(S, g)
    if fan_foods_n(S, g, KF_CACHE_OWN) == 0
        st, f = fan_cache_own_k!(S, C, g, 0b001011, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
    end
    m = 0
    for j in 1:n_birds(S, g, p)
        gi(S, g, iBHAB(p, j)) == FOREST && (m |= 1 << (j - 1))
    end
    st, l = fan_lay_on!(S, C, g, p, KF_EGG_1, m, 1, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, 1); si!(S, g, F_RES_EGG, l)
    return R_SUCCESS
end

function fas_flycatcher_round!(S, C, g, q, b, kf, ke)
    own = q == ctx_player(S, g); dec = own ? OPTIONAL_GAINS : OPTIONAL_OTHER
    if fan_step(S, g) < b + 1
        i = pc_find(S, g, kf)
        i == 0 && return request_positions!(S, g, kf, CT_FOOD, FOODS_ALL6, dec, own ? 0 : q)
        f = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
        pc_delete!(S, g, i)
        if f > 0
            own ? gain_food_from_supply!(S, g, q, f, 1) : ai!(S, g, iFOOD(q, f), 1)
        end
        fan_step!(S, g, b + 1)
    end
    st, l = fan_lay_on!(S, C, g, q, ke, (1 << BOARD_CAP) - 1, 1, dec)
    st == R_CHOICE && return R_CHOICE
    if fan_step(S, g) < b + 2
        yes = true
        if !own && can_draw(S, g)
            st, yes = fan_opp_accept_k!(S, g, q)
            st == R_CHOICE && return R_CHOICE
        end
        yes && draw_cards_from_deck!(S, g, q, 1)
        fan_step!(S, g, b + 2)
    end
    return 0
end
function fas_paradise_flycatcher!(S, C, g)
    p = ctx_player(S, g)
    fas_flycatcher_round!(S, C, g, p, 0, KF_GAIN_FOOD, KF_EGG_1) == R_CHOICE && return R_CHOICE
    fas_flycatcher_round!(S, C, g, opp(p), 2, KF_OPP_GAIN_FOOD, KF_OPP_EGG_1) == R_CHOICE && return R_CHOICE
    i = pc_find(S, g, KF_SECOND_ROUND)
    i == 0 && return request_choice!(S, g, KF_SECOND_ROUND, CT_BINARY, 1, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    return fas_flycatcher_round!(S, C, g, p, 4, KF_GAIN_FOOD, KF_EGG_2) == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fas_demoiselle_crane!(S, C, g)
    p = ctx_player(S, g)
    n = fan_draw_list!(S, g, 2)
    st, e = fan_num_k!(S, g, KA_KEEP_CARD, n, false)
    st == R_CHOICE && return R_CHOICE
    e == 0 && return R_SUCCESS
    l = pc_find(S, g, KA_DRAWN_CARDS)
    for m in 1:n
        c = as_lget(S, g, l, m)
        if m == e
            hand_push!(S, g, p, c)
        else
            fan_push_top!(S, g, c, p)
        end
    end
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function fas_great_eared_nightjar!(S, C, g)
    if fan_step(S, g) < 1
        d = 0
        for _ in 1:DECK_CAP
            c = deck_popfirst!(S, g)
            c == 0 && break
            disc_push!(S, g, c)
            has_hab(C, c, FOREST) || break
            d += 1
        end
        fan_seti!(S, g, KF_I_N, d); fan_step!(S, g, 1)
    end
    st, n = fan_part_k!(S, g, fan_geti(S, g, KF_I_N, 0))
    st == R_CHOICE && return R_CHOICE
    if n > 0
        cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_INV, n)
        pred_hit!(S, g)
    end
    si!(S, g, F_RES_FOOD, n)
    return R_SUCCESS
end

function fas_racket_tailed_drongo!(S, C, g)
    p = ctx_player(S, g)
    if !fan_marked(S, g, K_CARD_TO_TUCK)
        i = pc_find(S, g, K_CARD_TO_TUCK)
        if i == 0
            m = 0
            for x in 1:min(hand_len(S, g, p), 40)
                fan_copy_ok(C, gi(S, g, iHAND(p, x))) && (m |= 1 << (x - 1))
            end
            m == 0 && return R_SUCCESS
            return request_positions!(S, g, K_CARD_TO_TUCK, CT_HAND, m, true)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        h = pc_val(S, g, i) + 1
        1 <= h <= hand_len(S, g, p) || return R_SUCCESS
        pc_set_internal!(S, g, KF_I_RUN_CARD, T_CARD, gi(S, g, iHAND(p, h)))
        tuck_from_hand!(S, g, p, ctx_bird(S, g), h)
        fan_mark!(S, g, K_CARD_TO_TUCK)
    end
    i = pc_find(S, g, KF_COPY_POWER)
    i == 0 && return request_choice!(S, g, KF_COPY_POWER, CT_BINARY, 1, true)
    si!(S, g, F_RES_TUCK, 1)
    pc_isnothing(S, g, i) && return R_SUCCESS
    return fan_run_card!(S, g, fan_geti(S, g, KF_I_RUN_CARD, 0))
end

function fas_greater_spotted_eagle!(S, C, g)
    p = ctx_player(S, g)
    if !fan_marked(S, g, KF_REFILL_TRAY)
        if (gi(S, g, iTRAY(1)) == 0 || gi(S, g, iTRAY(2)) == 0 || gi(S, g, iTRAY(3)) == 0) && can_draw(S, g)
            answered, yes = binary_answer(S, g, KF_REFILL_TRAY)
            answered || return request_binary!(S, g, KF_REFILL_TRAY)
            if yes
                refill_tray!(S, g); fan_step!(S, g, 1)
            end
        end
        fan_mark!(S, g, KF_REFILL_TRAY)
    end
    w = fan_geti(S, g, KF_I_N, 0); t = fan_geti(S, g, KF_I_M, 0)
    i = pc_find(S, g, KF_TRAY_TUCK); more = true
    if i > 0
        if pc_isnothing(S, g, i)
            more = false
            (t > 0 || fan_step(S, g) == 1) && pc_delete!(S, g, i)
        else
            s = pc_val(S, g, i) + 1; pc_delete!(S, g, i)
            c = 1 <= s <= 3 ? gi(S, g, iTRAY(s)) : 0
            if c != 0
                si!(S, g, iTRAY(s), 0); ai!(S, g, iBTUCK(p, ctx_bird(S, g)), 1)
                w += cv(C, c, C_WING); t += 1
                fan_seti!(S, g, KF_I_N, w); fan_seti!(S, g, KF_I_M, t)
            end
        end
    end
    if more
        m = 0
        for s in 1:3
            c = gi(S, g, iTRAY(s))
            (c != 0 && w + cv(C, c, C_WING) < 45) && (m |= 1 << (s - 1))
        end
        m != 0 && return request_positions!(S, g, KF_TRAY_TUCK, CT_TRAY, m, true)
    end
    si!(S, g, F_RES_TUCK, t)
    t > 0 && pred_hit!(S, g)
    return R_SUCCESS
end

function fas_indian_courser!(S, C, g)
    pink_should_trigger(S, g, PT_DRAW_CARDS) || return R_NOTTRIG
    (gi(S, g, iTRAY(1)) == 0 && gi(S, g, iTRAY(2)) == 0 && gi(S, g, iTRAY(3)) == 0) && refill_tray!(S, g)
    m = 0
    for x in 1:3
        gi(S, g, iTRAY(x)) != 0 && (m |= 1 << (x - 1))
    end
    st, s = fan_tray_pick!(S, g, KF_TRAY_DRAW, m, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    if s > 0
        hand_push_known!(S, g, ctx_player(S, g), gi(S, g, iTRAY(s))); si!(S, g, iTRAY(s), 0)
        si!(S, g, F_RES_CARD, 1)
    end
    return R_SUCCESS
end

function fas_luzon_bleeding_heart!(S, C, g)
    l = pc_find(S, g, KA_DRAWN_CARDS)
    (l == 0 && !can_draw(S, g)) && return R_SUCCESS
    answered, yes = binary_answer(S, g, K_USE_POWER)
    answered || return request_binary!(S, g, K_USE_POWER)
    yes || return R_SUCCESS
    n = l == 0 ? 0 : as_llen(S, g, l); more = l == 0; v = 0
    for m in 1:n
        v += cv(C, as_lget(S, g, l, m), C_VP)
    end
    if l > 0
        i = pc_find(S, g, KF_DRAW_MORE)
        if i > 0
            more = pc_istrue(S, g, i); pc_delete!(S, g, i)
        end
    end
    if more && v < 6
        c = draw_from_deck!(S, g)
        if c != 0
            as_list_push!(S, g, KA_DRAWN_CARDS, T_LCARD, c); n += 1
            v += cv(C, c, C_VP)
        end
        (c != 0 && n < 3 && v < 6 && can_draw(S, g)) && return request_binary!(S, g, KF_DRAW_MORE)
    end
    n == 0 && return R_SUCCESS
    if v < 6
        ai!(S, g, iBTUCK(ctx_player(S, g), ctx_bird(S, g)), n); si!(S, g, F_RES_TUCK, n)
    else
        l = pc_find(S, g, KA_DRAWN_CARDS)
        for m in 1:n
            disc_push!(S, g, as_lget(S, g, l, m))
        end
    end
    return R_SUCCESS
end

function fas_nicobar_pigeon!(S, C, g)
    st, n = fan_tuck_hand_n!(S, C, g, 5)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fas_pinktail!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); n = 0
    for j in 1:n_birds(S, g, p)
        (j == k || cv(C, bird_card(S, g, p, j), C_FLOCK) == 1) && (n += 1)
    end
    return fan_tuck_deck_n!(S, g, n)
end
