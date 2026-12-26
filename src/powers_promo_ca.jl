function power_promo_ca!(S, C, g, card)
    card == 473 && return fca_black_capped_chickadee!(S, C, g)
    card == 474 && return fca_blackpoll_warbler!(S, C, g)
    card == 475 && return fca_canada_jay!(S, C, g)
    card == 476 && return fca_canada_warbler!(S, C, g)
    card == 477 && return fca_dovekie!(S, C, g)
    card == 478 && return fca_evening_grosbeak!(S, C, g)
    card == 479 && return fca_great_grey_owl!(S, C, g)
    card == 480 && return fca_greater_scaup!(S, C, g)
    card == 481 && return fca_greater_snow_goose!(S, C, g)
    card == 482 && return fca_gyrfalcon!(S, C, g)
    card == 483 && return fca_harlequin_duck!(S, C, g)
    card == 484 && return fca_ivory_gull!(S, C, g)
    card == 485 && return fca_king_eider!(S, C, g)
    card == 486 && return fca_northern_pintail!(S, C, g)
    card == 487 && return fca_northern_saw_whet_owl!(S, C, g)
    card == 488 && return fca_ovenbird!(S, C, g)
    card == 489 && return fca_pine_grosbeak!(S, C, g)
    card == 490 && return fca_piping_plover!(S, C, g)
    card == 491 && return fca_qupanuaq!(S, C, g)
    card == 492 && return fca_rock_ptarmigan!(S, C, g)
    card == 493 && return fca_rufous_hummingbird!(S, C, g)
    card == 494 && return fca_rusty_blackbird!(S, C, g)
    card == 495 && return fca_sharp_tailed_grouse!(S, C, g)
    card == 496 && return fca_tufted_puffin!(S, C, g)
    card == 497 && return fca_varied_thrush!(S, C, g)
    return R_NOTPORTED
end

function start_need_promo_ca(S, C, g, c, p, k)
    (c == 488 || c == 495) && return -1
    (c == 473 || c == 474 || c == 475 || c == 481 || c == 483 || c == 486 || c == 487 || c == 490 || c == 491 || c == 496) && return -1
    c == 476 && return (can_draw(S, g) || oc_room_mask(S, C, g, p) != 0) ? 1 : 0
    (c == 477 || c == 479 || c == 480 || c == 482) && return can_draw(S, g) ? 1 : 0
    (c == 478 || c == 493) && return bonus_available(S, g) > 0 ? 1 : 0
    c == 494 && return (bonus_available(S, g) > 0 || gi(S, g, iBONLEN(p)) > 0) ? 1 : 0
    ok = c == 484 ? fca_top_foods(S, C, g) != 0 :
         c == 485 ? total_food(S, g, p) < 4 :
         c == 489 ? gi(S, g, iBCF(p, k, FD_SEED)) < 2 :
         c == 492 ? (gi(S, g, F_DICE_N) == 0 || feeder_can_reset(S, g) || fca_seed_fruit_dice(S, g) != 0) :
         c == 497 ? fca_thrush_n(S, C, g, p) > 0 : false
    ok || return 0
    return OPTIONAL_GAINS ? -1 : 1
end

function start_no_key_promo_ca(c)
    c == 473 && return (KF_PLAY_TRAY, false)
    c == 474 && return (K_ADD_BIRD_CARD, false)
    c == 481 && return (KF_MOVE_FROM, false)
    c == 483 && return (KF_PAY_FOOD, false)
    (c == 484 || c == 497) && return (KF_CACHE_SUPPLY, false)
    c == 485 && return (KF_G1_DIE, false)
    c == 486 && return (K_CARD_TO_TUCK, false)
    c == 491 && return (KF_TUCK_1, false)
    c == 492 && return (KF_CACHE_DIE, false)
    return (0, false)
end

function fca_black_capped_chickadee!(S, C, g)
    c = 0
    if !fan_play_moved(S, g)
        p = ctx_player(S, g); m = 0
        for t in 1:3
            x = gi(S, g, iTRAY(t))
            (x != 0 && pb_card_ok(S, C, g, p, x, 0, 0, 0)) && (m |= 1 << (t - 1))
        end
        st, t = fan_tray_pick!(S, g, KF_PLAY_TRAY, m, true)
        st == R_CHOICE && return R_CHOICE
        t == 0 && return R_SUCCESS
        c = gi(S, g, iTRAY(t))
        c == 0 && return R_SUCCESS
    end
    st = fan_play_from!(S, C, g, c, true, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    return R_SUCCESS
end

function fca_blackpoll_warbler!(S, C, g)
    st = play_bird_from_power_k!(S, C, g, gi(S, g, iBHAB(ctx_player(S, g), ctx_bird(S, g))), 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    st == PB_PLAYED || return R_SUCCESS
    fan_draw_bonus_list!(S, g, 1)
    return fan_bonus_keep1!(S, C, g)
end

function fca_yellow_n(S, C, g, q)
    n = 0
    for j in 1:n_birds(S, g, q)
        cv(C, bird_card(S, g, q, j), C_COLOR) == COL_YELLOW && (n += 1)
    end
    return n
end
function fca_dovekie!(S, C, g)
    c = 0
    if !fan_play_moved(S, g)
        p = ctx_player(S, g)
        n1 = fca_yellow_n(S, C, g, p); n2 = fca_yellow_n(S, C, g, opp(p)); own = true
        if n2 > 0
            answered, own = binary_answer(S, g, KF_OWN_OR_OTHER)
            answered || return request_binary!(S, g, KF_OWN_OR_OTHER)
        end
        n = fan_draw_list!(S, g, own ? n1 : n2)
        n == 0 && return R_SUCCESS
        l = pc_find(S, g, KA_DRAWN_CARDS); m = 0
        for e in 1:n
            pb_card_ok(S, C, g, p, as_lget(S, g, l, e), 0, PB_FREE, 5) && (m |= 1 << (e - 1))
        end
        if m != 0
            i = pc_find(S, g, KF_PLAY_CARD)
            if i == 0
                (m >> 10 != 0 && gi(S, g, F_ERR) == 0) && si!(S, g, F_ERR, 41)
                return request_positions!(S, g, KF_PLAY_CARD, CT_NUMERIC, m, true)
            end
            if !pc_isnothing(S, g, i)
                e = pc_val(S, g, i) + 1
                1 <= e <= n && (c = as_lget(S, g, l, e))
            end
        end
        if c == 0
            fan_discard_drawn!(S, g)
            return R_SUCCESS
        end
    end
    st = fan_play_from!(S, C, g, c, false, PB_FREE, 5)
    st == R_CHOICE && return R_CHOICE
    fan_discard_drawn!(S, g)
    return (st == R_DELEGATE || st == R_FAIL) ? st : R_SUCCESS
end

function fca_take_bonus!(S, g)
    p = ctx_player(S, g); l = pc_find(S, g, KA_DRAWN_BONUS); n = l == 0 ? 0 : as_llen(S, g, l)
    n == 0 && return R_SUCCESS
    every = !OPTIONAL_START
    if OPTIONAL_START
        i = pc_find(S, g, K_USE_GAIN)
        (i == 0 && n > 1) && return request_choice!(S, g, K_USE_GAIN, CT_BINARY, 2, true)
        every = i > 0 && pc_istrue(S, g, i)
        if i == 0 || (!every && !pc_isnothing(S, g, i))
            x = pc_find(S, g, KA_KEEP_BONUS)
            x == 0 && return request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, min(n, 10), true)
            if !pc_isnothing(S, g, x)
                e = pc_val(S, g, x) + 1; pc_delete!(S, g, x)
                (1 <= e <= n) || (e = 1)
                bonus_push!(S, g, p, as_lget(S, g, pc_find(S, g, KA_DRAWN_BONUS), e))
                fan_list_del!(S, g, KA_DRAWN_BONUS, e)
                return n == 1 ? R_SUCCESS : request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, min(n - 1, 10), true)
            end
        end
    end
    l = pc_find(S, g, KA_DRAWN_BONUS)
    for m in 1:n
        b = as_lget(S, g, l, m)
        every ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
    end
    return R_SUCCESS
end

function fca_evening_grosbeak!(S, C, g)
    if fan_step(S, g) < 1
        b1 = draw_bonus_card!(S, g); b = draw_bonus_card!(S, g); b2 = draw_bonus_card!(S, g)
        n = (b1 != 0) + (b2 != 0)
        j = fan_list!(S, g, KA_DRAWN_BONUS, T_LBONUS, n)
        n >= 1 && si!(S, g, iPCL(j + 1), b1)
        n >= 2 && si!(S, g, iPCL(j + 2), b2)
        if b != 0
            j = fan_list!(S, g, KA_OPP_BONUS, T_LBONUS, 1); si!(S, g, iPCL(j + 1), b)
        end
        fan_step!(S, g, 1)
    end
    if fan_step(S, g) < 2
        l = pc_find(S, g, KA_OPP_BONUS)
        if l > 0
            q = opp(ctx_player(S, g)); yes = true
            if OPTIONAL_OTHER
                i = pc_find(S, g, KA_OPP_KEEP_BONUS)
                i == 0 && return request_choice!(S, g, KA_OPP_KEEP_BONUS, CT_NUMERIC, 1, true, q)
                yes = !pc_isnothing(S, g, i)
            end
            b = as_lget(S, g, l, 1)
            yes ? bonus_push!(S, g, q, b) : bdisc_push!(S, g, b)
            si!(S, g, iPCLEN(l), 0)
        end
        fan_step!(S, g, 2)
    end
    return fca_take_bonus!(S, g)
end

function fca_qupanuaq!(S, C, g)
    st, n = fan_tuck_hand_n!(S, C, g, 5)
    st == R_CHOICE && return R_CHOICE
    n == 0 && return R_SUCCESS
    fan_draw_bonus_list!(S, g, n)
    return fan_bonus_keep1!(S, C, g)
end

function fca_rufous_hummingbird!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    n = fan_draw_bonus_list!(S, g, 2)
    if fan_step(S, g) < 1
        n == 0 && return R_SUCCESS
        st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, OPTIONAL_START)
        st == R_CHOICE && return R_CHOICE
        if e > 0
            bonus_push!(S, g, p, as_lget(S, g, pc_find(S, g, KA_DRAWN_BONUS), e))
            fan_list_del!(S, g, KA_DRAWN_BONUS, e); n -= 1
        end
        i = pc_find(S, g, KA_KEEP_BONUS)
        i > 0 && pc_delete!(S, g, i)
        fan_step!(S, g, 1)
    end
    n == 0 && return R_SUCCESS
    e = 1
    if n == 1
        st, yes = fan_opp_accept_k!(S, g, q, true)
        st == R_CHOICE && return R_CHOICE
        yes || (e = 0)
    else
        st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, true, q)
        st == R_CHOICE && return R_CHOICE
    end
    l = pc_find(S, g, KA_DRAWN_BONUS)
    for m in 1:n
        b = as_lget(S, g, l, m)
        m == e ? bonus_push_known!(S, g, q, b) : bdisc_push!(S, g, b)
    end
    return R_SUCCESS
end

function fca_rusty_blackbird!(S, C, g)
    if fan_step(S, g) < 1
        p = ctx_player(S, g); n = fan_geti(S, g, KF_I_N, 0)
        for _ in 1:BON_CAP + 1
            st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), true)
            st == R_CHOICE && return R_CHOICE
            i = pc_find(S, g, KO_DISCARD_BONUS)
            i > 0 && pc_delete!(S, g, i)
            e == 0 && break
            bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
            n += 1; fan_seti!(S, g, KF_I_N, n)
        end
        fan_draw_bonus_list!(S, g, n + 1)
        fan_step!(S, g, 1)
    end
    return fca_take_bonus!(S, g)
end

function fca_canada_jay!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if fan_foods_n(S, g, KF_CACHE_OWN) == 0
        st, _ = fan_cache_own_k!(S, C, g, FOODS_ALL6, true)
        st == R_CHOICE && return R_CHOICE
    end
    n = fan_foods_n(S, g, KF_CACHE_OWN); m = 0
    for x in 1:6
        gi(S, g, iBCF(p, k, x)) > 0 && (m |= 1 << (x - 1))
    end
    st, f = fan_next_food!(S, g, KF_GAIN_FOOD, m, true)
    st == R_CHOICE && return R_CHOICE
    if f > 0
        gain_food_from_supply!(S, g, p, f, 1); n += 1
    end
    si!(S, g, F_RES_FOOD, n)
    refused = n == 0 && (pc_find(S, g, KF_CACHE_OWN) > 0 || pc_find(S, g, KF_GAIN_FOOD) > 0)
    return refused && OPTIONAL_START ? R_NOTTRIG : R_SUCCESS
end

function fca_top_foods(S, C, g)
    c = fan_top_discard(S, g); m = 0
    c == 0 && return 0
    cv(C, c, C_FC + 6) > 0 && return Int(FOODS_ALL6)
    for f in 1:6
        cv(C, c, C_FC + f - 1) > 0 && (m |= 1 << (f - 1))
    end
    return m
end
function fca_ivory_gull!(S, C, g)
    m = fca_top_foods(S, C, g)
    m == 0 && return R_SUCCESS
    if count_ones(m) == 1 && !OPTIONAL_GAINS
        cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), trailing_zeros(m) + 1, 1)
        si!(S, g, F_RES_FOOD, 1)
        return R_SUCCESS
    end
    st, f = fan_cache_supply_k!(S, C, g, m)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function fca_king_eider!(S, C, g)
    total_food(S, g, ctx_player(S, g)) < 4 || return R_SUCCESS
    st, f = fan_feeder_gain!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function fca_pine_grosbeak!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    gi(S, g, iBCF(p, k, FD_SEED)) < 2 || return R_SUCCESS
    st, n = fan_part_k!(S, g, 2)
    st == R_CHOICE && return R_CHOICE
    n > 0 && cache_food_on_bird!(S, g, p, k, FD_SEED, n)
    return R_SUCCESS
end

function fca_seed_fruit_dice(S, g)
    m = 0; seen = 0
    for d in 1:gi(S, g, F_DICE_N)
        face = gi(S, g, iDICE(d))
        ((face_has_food(face, FD_SEED) || face_has_food(face, FD_FRUIT)) && (seen >> face) & 1 == 0) || continue
        seen |= 1 << face; m |= 1 << (d - 1)
    end
    return m
end
function fca_rock_ptarmigan!(S, C, g)
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    m = fca_seed_fruit_dice(S, g)
    m == 0 && return R_SUCCESS
    d = trailing_zeros(m) + 1
    if OPTIONAL_GAINS || count_ones(m) > 1
        i = pc_find(S, g, KF_CACHE_DIE)
        if i == 0
            rqv_clear!(S, g)
            for x in 1:gi(S, g, F_DICE_N)
                (m >> (x - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + x - 1)
            end
            OPTIONAL_GAINS && rqv_add!(S, g, A_DECLINE)
            return request_custom!(S, g, KF_CACHE_DIE, CT_DIE)
        end
        pc_isnothing(S, g, i) && return R_SUCCESS
        v = pc_val(S, g, i)
        (0 <= v <= 4 && (m >> v) & 1 == 1) && (d = v + 1)
    end
    f = face_has_food(gi(S, g, iDICE(d)), FD_SEED) ? FD_SEED : FD_FRUIT
    take_die!(S, g, d)
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), f, 1)
    si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function fca_thrush_n(S, C, g, p)
    n = 0
    for j in 1:n_birds(S, g, p)
        c = bird_card(S, g, p, j)
        (gi(S, g, iBHAB(p, j)) == FOREST && fan_food_count(C, c, FD_INV) + fan_food_count(C, c, FD_FRUIT) > 0) && (n += 1)
    end
    return n
end
function fca_varied_thrush!(S, C, g)
    n = fca_thrush_n(S, C, g, ctx_player(S, g))
    for _ in 1:BOARD_CAP
        fan_foods_n(S, g, KF_CACHE_SUPPLY) < n || break
        st, f = fan_cache_supply_k!(S, C, g, 0b001001)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    return R_SUCCESS
end

function fca_roll_outside!(S, g, f)
    m = 0
    for _ in 1:gi(S, g, F_DOUT_N)
        face_has_food(roll_die!(S, g), f) && (m += 1)
    end
    return m
end
function fca_northern_saw_whet_owl!(S, C, g)
    gi(S, g, F_DOUT_N) == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    if fan_step(S, g) < 1
        fan_seti!(S, g, KF_I_N, fca_roll_outside!(S, g, FD_RODENT)); fan_step!(S, g, 1)
    end
    fan_geti(S, g, KF_I_N, 0) > 0 || return R_SUCCESS
    gain = true; cache = true
    if OPTIONAL_GAINS
        i = pc_find(S, g, K_USE_GAIN)
        i == 0 && return request_choice!(S, g, K_USE_GAIN, CT_BINARY, 1, true)
        gain = !pc_isnothing(S, g, i)
        i = pc_find(S, g, KF_CACHE_RODENT)
        i == 0 && return request_choice!(S, g, KF_CACHE_RODENT, CT_BINARY, 1, true)
        cache = !pc_isnothing(S, g, i)
    end
    p = ctx_player(S, g)
    gain && gain_food_from_supply!(S, g, p, FD_RODENT, 1)
    cache && cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_RODENT, 1)
    si!(S, g, F_RES_FOOD, (gain ? 1 : 0) + (cache ? 1 : 0))
    (gain || cache) && pred_hit!(S, g)
    return R_SUCCESS
end

function fca_piping_plover!(S, C, g)
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    n = fan_geti(S, g, KF_I_N, 1); stop = false; hit = false
    i = pc_find(S, g, KF_ROLL_MORE)
    if i > 0
        stop = !pc_istrue(S, g, i); pc_delete!(S, g, i)
        if !stop
            n += 1; fan_seti!(S, g, KF_I_N, n)
        end
    end
    for a in 1:min(n, 3)
        st, face = as_select_roll!(S, g, KF_ROLL_1, KF_I_ROLL_1 + 2 * (a - 1), 0, a == 1 ? 0 : KF_I_ROLL_1)
        st == R_CHOICE && return R_CHOICE
        st == AS_ROLLED || return R_SUCCESS
        face_has_food(face, FD_INV) && (hit = true)
    end
    (n < 3 && !stop) && return request_binary!(S, g, KF_ROLL_MORE)
    hit || return R_SUCCESS
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_INV, 1)
    si!(S, g, F_RES_FOOD, 1)
    pred_hit!(S, g)
    return R_SUCCESS
end

function fca_tufted_puffin!(S, C, g)
    gi(S, g, F_DOUT_N) == 0 && return R_SUCCESS
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    n = 0
    for _ in 1:3
        n += fca_roll_outside!(S, g, FD_FISH)
    end
    n > 0 && cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_FISH, n)
    return R_SUCCESS
end

function fca_great_grey_owl!(S, C, g)
    if fan_step(S, g) < 1
        n = fan_draw_list!(S, g, 5); l = pc_find(S, g, KA_DRAWN_CARDS); x = 0
        for m in 1:n
            x += fan_food_count(C, as_lget(S, g, l, m), FD_RODENT)
        end
        fan_discard_drawn!(S, g)
        fan_seti!(S, g, KF_I_N, x); fan_step!(S, g, 1)
    end
    st, r = fan_part_k!(S, g, fan_geti(S, g, KF_I_N, 0))
    st == R_CHOICE && return R_CHOICE
    r > 0 || return R_SUCCESS
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_RODENT, r)
    si!(S, g, F_RES_FOOD, r)
    pred_hit!(S, g)
    return R_SUCCESS
end

function fca_greater_scaup!(S, C, g)
    if fan_step(S, g) < 1
        p = ctx_player(S, g)
        n = fan_draw_list!(S, g, 3)
        n == 0 && return R_SUCCESS
        i = pc_find(S, g, KF_KEEP_OR_TUCK)
        i == 0 && return request_binary!(S, g, KF_KEEP_OR_TUCK)
        w = pc_istrue(S, g, i) ? 1 : 2
        st, e = fan_num_k!(S, g, w == 1 ? KA_KEEP_CARD : KF_TUCK_DRAWN, n, false)
        st == R_CHOICE && return R_CHOICE
        if w == 1
            hand_push!(S, g, p, as_lget(S, g, pc_find(S, g, KA_DRAWN_CARDS), e))
        else
            ai!(S, g, iBTUCK(p, ctx_bird(S, g)), 1)
        end
        fan_list_del!(S, g, KA_DRAWN_CARDS, e)
        fan_seti!(S, g, KF_I_N, w); fan_step!(S, g, 1)
    end
    fan_return_top!(S, g, 1) == R_CHOICE && return R_CHOICE
    w = fan_geti(S, g, KF_I_N, 0)
    si!(S, g, F_RES_CARD, w == 1 ? 1 : 0); si!(S, g, F_RES_TUCK, w == 2 ? 1 : 0)
    return R_SUCCESS
end

function fca_gyrfalcon!(S, C, g)
    if fan_step(S, g) < 1
        n = fan_draw_list!(S, g, 3); l = pc_find(S, g, KA_DRAWN_CARDS); m = 0; e = 0
        for x in 1:n
            wing_lt(C, as_lget(S, g, l, x), 100) && (m |= 1 << (x - 1))
        end
        if m != 0
            e = trailing_zeros(m) + 1
            if count_ones(m) > 1
                i = pc_find(S, g, KF_TUCK_DRAWN)
                i == 0 && return request_positions!(S, g, KF_TUCK_DRAWN, CT_NUMERIC, m, false)
                v = pc_val(S, g, i)
                (0 <= v < n && (m >> v) & 1 == 1) && (e = v + 1)
            end
        end
        if e > 0
            ai!(S, g, iBTUCK(ctx_player(S, g), ctx_bird(S, g)), 1)
            fan_list_del!(S, g, KA_DRAWN_CARDS, e)
        end
        fan_seti!(S, g, KF_I_N, e > 0 ? 1 : 0); fan_step!(S, g, 1)
    end
    fan_return_top!(S, g, 1) == R_CHOICE && return R_CHOICE
    if fan_geti(S, g, KF_I_N, 0) == 1
        si!(S, g, F_RES_TUCK, 1); pred_hit!(S, g)
    end
    return R_SUCCESS
end

function fca_harlequin_duck!(S, C, g)
    n = fan_geti(S, g, KF_I_N, 0)
    paid = fan_foods_n(S, g, KF_PAY_FOOD) > 0
    for _ in 1:3
        m = 0
        for t in 1:3
            gi(S, g, iTRAY(t)) != 0 && (m |= 1 << (t - 1))
        end
        (n < 2 && m != 0) || break
        if !paid
            st, f = fan_pay_food_k!(S, C, g, 0b000101, true)
            st == R_CHOICE && return R_CHOICE
            f == 0 && return R_SUCCESS
            paid = true
        end
        i = pc_find(S, g, KF_TRAY_TUCK)
        i == 0 && return request_positions!(S, g, KF_TRAY_TUCK, CT_TRAY, m, true)
        pc_isnothing(S, g, i) && break
        t = pc_val(S, g, i) + 1; pc_delete!(S, g, i)
        (1 <= t <= 3 && gi(S, g, iTRAY(t)) != 0) || continue
        si!(S, g, iTRAY(t), 0); ai!(S, g, iBTUCK(ctx_player(S, g), ctx_bird(S, g)), 1)
        n += 1; fan_seti!(S, g, KF_I_N, n)
    end
    si!(S, g, F_RES_TUCK, n)
    return R_SUCCESS
end

function fca_northern_pintail!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    if fan_draw_list!(S, g, 1) > 0
        n = fan_geti(S, g, KF_I_N, 0)
        i = pc_find(S, g, KF_REDRAW_CARD)
        if i > 0
            yes = pc_istrue(S, g, i); pc_delete!(S, g, i)
            if yes
                x = iPCL(pc_val(S, g, pc_find(S, g, KA_DRAWN_CARDS)) + 1); c = draw_from_deck!(S, g)
                if c != 0
                    disc_push!(S, g, gi(S, g, x)); si!(S, g, x, c)
                end
            end
            n = yes ? n + 1 : 2
            fan_seti!(S, g, KF_I_N, n)
        end
        (n < 2 && can_draw(S, g)) && return request_binary!(S, g, KF_REDRAW_CARD)
        hand_push!(S, g, ctx_player(S, g), as_lget(S, g, pc_find(S, g, KA_DRAWN_CARDS), 1))
        si!(S, g, F_RES_CARD, 1)
    end
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

const FCA_ANY_BIRD = (1 << BOARD_CAP) - 1
function fca_canada_warbler!(S, C, g)
    p = ctx_player(S, g); q = opp(p); w = fan_geti(S, g, KF_I_M, 0)
    if w == 0
        e = oc_room_mask(S, C, g, p) != 0; d = can_draw(S, g)
        (e || d) || return R_SUCCESS
        w = e ? 1 : 2
        if e && d
            answered, yes = binary_answer(S, g, KF_EGG_OR_CARD)
            answered || return request_binary!(S, g, KF_EGG_OR_CARD)
            w = yes ? 1 : 2
        end
        fan_seti!(S, g, KF_I_M, w)
    end
    if w == 1
        st, l = fan_lay_on!(S, C, g, p, K_EGG_BIRD, FCA_ANY_BIRD, 1, OPTIONAL_GAINS)
        st == R_CHOICE && return R_CHOICE
        st, _ = fan_lay_on!(S, C, g, q, KF_OPP_EGG_1, FCA_ANY_BIRD, 1, OPTIONAL_OTHER)
        st == R_CHOICE && return R_CHOICE
        si!(S, g, F_RES_EGG, l)
        return R_SUCCESS
    end
    yes = false
    if cards_available(S, g) > 1
        st, yes = fan_opp_accept_k!(S, g, q)
        st == R_CHOICE && return R_CHOICE
    end
    si!(S, g, F_RES_CARD, draw_cards_from_deck!(S, g, p, 1))
    yes && draw_cards_from_deck!(S, g, q, 1)
    return R_SUCCESS
end

function fca_greater_snow_goose!(S, C, g)
    p = ctx_player(S, g); n = fan_geti(S, g, KF_I_N, 0)
    for _ in 1:4
        n < 4 || break
        room = oc_room_mask(S, C, g, p); fm = 0
        for j in 1:n_birds(S, g, p)
            (gi(S, g, iBEGG(p, j)) > 0 && room & ~(1 << (j - 1)) != 0) && (fm |= 1 << (j - 1))
        end
        fm == 0 && break
        i = pc_find(S, g, KF_MOVE_FROM)
        i == 0 && return request_positions!(S, g, KF_MOVE_FROM, CT_BOARD, fm, true)
        if pc_isnothing(S, g, i)
            n > 0 && pc_delete!(S, g, i)
            break
        end
        a = pc_val(S, g, i)
        (0 <= a < BOARD_CAP && (fm >> a) & 1 == 1) || (a = trailing_zeros(fm))
        tm = room & ~(1 << a); b = trailing_zeros(tm)
        if count_ones(tm) > 1
            o = pc_find(S, g, KF_MOVE_TO)
            o == 0 && return request_positions!(S, g, KF_MOVE_TO, CT_BOARD, tm, false)
            v = pc_val(S, g, o); pc_delete!(S, g, o)
            (0 <= v < BOARD_CAP && (tm >> v) & 1 == 1) && (b = v)
        end
        pc_delete!(S, g, pc_find(S, g, KF_MOVE_FROM))
        ai!(S, g, iBEGG(p, a + 1), -1); ai!(S, g, iBEGG(p, b + 1), 1)
        n += 1; fan_seti!(S, g, KF_I_N, n)
    end
    return R_SUCCESS
end

function fca_ovenbird!(S, C, g)
    pink_should_trigger(S, g, PT_STAR) || return R_NOTTRIG
    p = ctx_player(S, g); m = 0
    for j in 1:n_birds(S, g, p)
        cv(C, bird_card(S, g, p, j), C_NEST) == NEST_WILD && (m |= 1 << (j - 1))
    end
    st, l = fan_lay_on!(S, C, g, p, K_EGG_BIRD, m, 1, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_EGG, l)
    return R_SUCCESS
end

function fca_sharp_tailed_grouse!(S, C, g)
    pink_should_trigger(S, g, PT_PLAY_GRASSLAND) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    r = opt_gain_k!(S, g, egg_room(S, C, g, p, k)); r != 0 && return r
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end
