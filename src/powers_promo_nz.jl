function power_promo_nz!(S, C, g, card)
    card == 523 && return fnz_black_robin!(S, C, g)
    card == 524 && return fnz_blue_duck!(S, C, g)
    card == 525 && return fnz_fernbird!(S, C, g)
    card == 526 && return fnz_great_spotted_kiwi!(S, C, g)
    card == 527 && return fnz_long_tailed_cuckoo!(S, C, g)
    card == 528 && return fnz_magenta_petrel!(S, C, g)
    card == 529 && return fnz_dabchick!(S, C, g)
    card == 530 && return fnz_fairy_tern!(S, C, g)
    card == 531 && return fnz_falcon!(S, C, g)
    card == 532 && return fnz_rock_wren!(S, C, g)
    card == 533 && return fnz_scaup!(S, C, g)
    card == 534 && return fnz_kokako!(S, C, g)
    card == 535 && return fnz_paradise_shelduck!(S, C, g)
    card == 536 && return fnz_red_crowned_parakeet!(S, C, g)
    card == 537 && return fnz_rifleman!(S, C, g)
    card == 538 && return fnz_shore_plover!(S, C, g)
    card == 539 && return fnz_south_island_saddleback!(S, C, g)
    card == 540 && return fnz_takahe!(S, C, g)
    card == 541 && return fnz_spotted_shag!(S, C, g)
    card == 542 && return fnz_stitchbird!(S, C, g)
    card == 543 && return fnz_tomtit!(S, C, g)
    card == 544 && return fnz_variable_oystercatcher!(S, C, g)
    card == 545 && return fnz_weka!(S, C, g)
    card == 546 && return fnz_yellow_eyed_penguin!(S, C, g)
    card == 547 && return fnz_yellowhead!(S, C, g)
    return R_NOTPORTED
end

function start_need_promo_nz(S, C, g, c, p, k)
    (c == 527 || c == 545) && return -1
    (c == 524 || c == 547) && return RESET_CHOICE ? -1 : 1
    (c == 528 || c == 530 || c == 531 || c == 536 || c == 539 || c == 541 || c == 542 || c == 543) && return -1
    c == 523 && return (bonus_available(S, g) > 0 || gi(S, g, iBONLEN(p)) > 0) ? 1 : 0
    (c == 532 || c == 538 || c == 540) && return bonus_available(S, g) > 0 ? 1 : 0
    (c == 525 || c == 529 || c == 533 || c == 546) && return can_draw(S, g) ? 1 : 0
    c == 534 && return 1
    c == 537 && return dice_with_food(S, g, FD_RODENT) == 0 ? 1 : 0
    c == 544 && return gi(S, g, F_DISC_N) > 0 ? 1 : 0
    c == 526 && return OPTIONAL_GAINS ? -1 : 1
    if c == 535
        (fnz_egg_beside(S, g, p, k) ? any_source(S, g) : egg_room(S, C, g, p, k)) || return 0
        return OPTIONAL_GAINS ? -1 : 1
    end
    return 0
end

function start_no_key_promo_nz(c)
    c == 528 && return (KF_GIVE_BONUS, false)
    c == 530 && return (KO_DISCARD_BONUS, false)
    (c == 531 || c == 536) && return (K_CARD_TO_TUCK, false)
    c == 535 && return (K_DRAW_SRC_1, false)
    c == 539 && return (K_ADD_BIRD_CARD, false)
    c == 541 && return (KF_TUCK_1, false)
    c == 542 && return (KF_PAY_FOOD, false)
    c == 543 && return (KF_CACHE_OWN, false)
    return (0, false)
end

function fnz_egg!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    r = opt_gain_k!(S, g, egg_room(S, C, g, p, k)); r != 0 && return r
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    return R_SUCCESS
end
function fnz_bonus_in!(S, g, n, s)
    fan_step(S, g) > s && return 0
    if fan_step(S, g) < s
        fan_draw_bonus_list!(S, g, n); fan_step!(S, g, s)
    end
    p = ctx_player(S, g); none = false
    i = pc_find(S, g, KA_KEEP_BONUS)
    if i > 0
        none = pc_isnothing(S, g, i); e = pc_val(S, g, i) + 1; pc_delete!(S, g, i)
        l = pc_find(S, g, KA_DRAWN_BONUS)
        if !none && 1 <= e <= as_llen(S, g, l)
            bonus_push!(S, g, p, as_lget(S, g, l, e)); fan_list_del!(S, g, KA_DRAWN_BONUS, e)
        end
    end
    l = pc_find(S, g, KA_DRAWN_BONUS); m = as_llen(S, g, l)
    (OPTIONAL_START && !none && m > 0) && return request_choice!(S, g, KA_KEEP_BONUS, CT_NUMERIC, m, true)
    for x in 1:m
        none ? bdisc_push!(S, g, as_lget(S, g, l, x)) : bonus_push!(S, g, p, as_lget(S, g, l, x))
    end
    pc_delete!(S, g, l)
    fan_step!(S, g, s + 1)
    return 0
end
function fnz_egg_beside(S, g, p, k)
    a = fan_adjacent_mask(S, g, p, k)
    for j in 1:n_birds(S, g, p)
        ((a >> (j - 1)) & 1 == 1 && gi(S, g, iBEGG(p, j)) > 0) && return true
    end
    return false
end

function fnz_black_robin!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_step(S, g) < 1
        for _ in 1:min(2, bonus_available(S, g))
            bonus_push!(S, g, p, draw_bonus_card!(S, g))
        end
        fan_step!(S, g, 1)
    end
    if fan_step(S, g) < 2
        st, e = fan_num_k!(S, g, KF_GIVE_BONUS, gi(S, g, iBONLEN(p)), false)
        st == R_CHOICE && return R_CHOICE
        e == 0 && return R_SUCCESS
        bonus_push_known!(S, g, q, oc_bonus_popat!(S, g, p, e))
        fan_step!(S, g, 2)
    end
    if fan_step(S, g) < 3
        st, e = fan_num_k!(S, g, KF_OPP_GIVE_BONUS, gi(S, g, iBONLEN(q)), false, q)
        st == R_CHOICE && return R_CHOICE
        e > 0 && bonus_push_known!(S, g, p, oc_bonus_popat!(S, g, q, e))
        fan_step!(S, g, 3)
    end
    st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), false)
    st == R_CHOICE && return R_CHOICE
    e > 0 && bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
    return R_SUCCESS
end

function fnz_magenta_petrel!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_step(S, g) < 1
        (bonus_available(S, g) > 0 || egg_room(S, C, g, p, ctx_bird(S, g))) || return R_SUCCESS
        st, e = fan_num_k!(S, g, KF_GIVE_BONUS, gi(S, g, iBONLEN(p)), true)
        st == R_CHOICE && return R_CHOICE
        e == 0 && return R_SUCCESS
        OPTIONAL_OTHER && fan_bonus_mark!(S, g, gi(S, g, iBON(p, e)), true)
        st, yes = fan_opp_accept_k!(S, g, q)
        st == R_CHOICE && return R_CHOICE
        yes && bonus_push_known!(S, g, q, oc_bonus_popat!(S, g, p, e))
        fan_step!(S, g, 1)
    end
    fnz_bonus_in!(S, g, 2, 2) == R_CHOICE && return R_CHOICE
    return fnz_egg!(S, C, g)
end

function fnz_fairy_tern!(S, C, g)
    p = ctx_player(S, g); n = fan_geti(S, g, KF_I_N, 0)
    if fan_step(S, g) < 1
        for _ in 1:3
            n < 3 || break
            st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), true)
            st == R_CHOICE && return R_CHOICE
            (e == 0 && n == 0) && return R_SUCCESS
            pc_delete!(S, g, pc_find(S, g, KO_DISCARD_BONUS))
            e == 0 && break
            bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
            cache_food_on_bird!(S, g, p, ctx_bird(S, g), FD_FISH, 3)
            n += 1; fan_seti!(S, g, KF_I_N, n)
        end
        fan_step!(S, g, 1)
    end
    si!(S, g, F_RES_FOOD, 3 * n)
    return fnz_bonus_in!(S, g, 1, 2) == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fnz_rock_wren!(S, C, g)
    p = ctx_player(S, g)
    fnz_bonus_in!(S, g, 1, 1) == R_CHOICE && return R_CHOICE
    for r in 1:2
        if fan_step(S, g) < 3r
            bonus_available(S, g) > 0 || return R_SUCCESS
            st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), true)
            st == R_CHOICE && return R_CHOICE
            e == 0 && return R_SUCCESS
            pc_delete!(S, g, pc_find(S, g, KO_DISCARD_BONUS))
            bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
            fan_step!(S, g, 3r)
        end
        fnz_bonus_in!(S, g, 1, 3r + 1) == R_CHOICE && return R_CHOICE
    end
    return R_SUCCESS
end

function fnz_shore_plover!(S, C, g)
    p = ctx_player(S, g)
    m = fan_draw_bonus_list!(S, g, 2)
    if fan_step(S, g) < 1
        mx = min(4, food_avail(S, C, g, p, FD_RODENT), (bonus_available(S, g) + 1) ÷ 2)
        if mx > 0
            i = pc_find(S, g, KF_COUNT)
            i == 0 && return request_count!(S, g, KF_COUNT, mx, false)
            n = clamp(pc_val(S, g, i), 0, mx)
            if n > 0
                pay_src_k!(S, C, g, p, FD_RODENT, n) == R_CHOICE && return R_CHOICE
                spend_food_any!(S, C, g, p, FD_RODENT, gi(S, g, iBHAB(p, ctx_bird(S, g))), n)
                a = min(2n, bonus_available(S, g))
                j0 = pc_val(S, g, pc_find(S, g, KA_DRAWN_BONUS))
                j = fan_list!(S, g, KA_DRAWN_BONUS, T_LBONUS, m + a)
                for x in 1:m + a
                    si!(S, g, iPCL(j + x), x <= m ? gi(S, g, iPCL(j0 + x)) : draw_bonus_card!(S, g))
                end
            end
        end
        fan_step!(S, g, 1)
    end
    return fan_bonus_keep1!(S, C, g)
end

function fnz_takahe!(S, C, g)
    p = ctx_player(S, g)
    (fan_step(S, g) < 1 && bonus_available(S, g) == 0) && return R_SUCCESS
    fnz_bonus_in!(S, g, 2, 1) == R_CHOICE && return R_CHOICE
    birds_in_hab(S, g, p, gi(S, g, iBHAB(p, ctx_bird(S, g)))) > 1 || return R_SUCCESS
    st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), false)
    st == R_CHOICE && return R_CHOICE
    e > 0 && bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
    return R_SUCCESS
end

function fnz_blue_duck!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    if fan_step(S, g) < 1
        roll_all!(S, g); fan_step!(S, g, 1)
    end
    return dice_with_food(S, g, FD_RODENT) == 0 ? fnz_egg!(S, C, g) : R_SUCCESS
end

function fnz_kokako!(S, C, g)
    i = pc_find(S, g, KF_MAY_RESET)
    i == 0 && return request_binary!(S, g, KF_MAY_RESET)
    if fan_step(S, g) < 1
        if pc_istrue(S, g, i)
            roll_all!(S, g)
        else
            pc_set_internal!(S, g, K_DONE_SFX + KF_G1_RESET, T_BOOL, 1)
        end
        fan_step!(S, g, 1)
    end
    st, f = fan_feeder_gain!(S, C, g, 1, (1 << (FD_FRUIT - 1)) | (1 << (NECTAR - 1)))
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function fnz_rifleman!(S, C, g)
    dice_with_food(S, g, FD_RODENT) == 0 || return R_SUCCESS
    si!(S, g, F_RES_FOOD, gain_food_from_supply!(S, g, ctx_player(S, g), FD_INV, 1))
    return R_SUCCESS
end

function fnz_weka!(S, C, g)
    pink_should_trigger(S, g, PT_RESET) || return R_NOTTRIG
    gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
    feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
    n = gi(S, g, F_DICE_N)
    i = pc_find(S, g, KF_CACHE_DIE)
    if i == 0
        rqv_clear!(S, g)
        for d in 1:n
            rqv_add!(S, g, A_FEEDER + d - 1)
        end
        OPTIONAL_GAINS && rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, KF_CACHE_DIE, CT_DIE)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    d = pc_val(S, g, i) + 1
    (1 <= d <= n) || (d = 1)
    face = gi(S, g, iDICE(d)); f = face_food1(face); f2 = face_food2(face)
    if f2 != 0
        i = pc_find(S, g, KF_CACHE_DIE_FOOD)
        if i == 0
            rqv_clear!(S, g); rqv_add!(S, g, A_FOOD + f - 1); rqv_add!(S, g, A_FOOD + f2 - 1)
            return request_custom!(S, g, KF_CACHE_DIE_FOOD, CT_FOOD)
        end
        pc_val(S, g, i) == f2 && (f = f2)
    end
    take_die!(S, g, d)
    cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), f, 1)
    return R_SUCCESS
end

function fnz_yellowhead!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    n = 0
    for _ in 1:2
        roll_all!(S, g); n += count_ones(dice_with_food(S, g, FD_INV))
    end
    n > 0 && cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_INV, n)
    return R_SUCCESS
end

function fnz_great_spotted_kiwi!(S, C, g)
    st, n = fan_part_k!(S, g, 2)
    st == R_CHOICE && return R_CHOICE
    n > 0 && cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), FD_INV, n)
    si!(S, g, F_RES_FOOD, n)
    return R_SUCCESS
end

function fnz_long_tailed_cuckoo!(S, C, g)
    pink_should_trigger(S, g, PT_LAY_EGGS) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g); m = 0
    for j in 1:n_birds(S, g, p)
        (j != k && gi(S, g, iBHAB(p, j)) == gi(S, g, iBHAB(p, k))) && (m |= 1 << (j - 1))
    end
    st, l = fan_lay_on!(S, C, g, p, K_EGG_BIRD, m, 1, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_EGG, l)
    return R_SUCCESS
end

function fnz_paradise_shelduck!(S, C, g)
    p = ctx_player(S, g)
    fnz_egg_beside(S, g, p, ctx_bird(S, g)) || return fnz_egg!(S, C, g)
    st, d = draw_tray_or_deck_k!(S, C, g, 1, p, 0, K_DRAW_SRC_1, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end

function fnz_stitchbird!(S, C, g)
    if fan_foods_n(S, g, KF_PAY_FOOD) < 1
        (egg_room(S, C, g, ctx_player(S, g), ctx_bird(S, g)) && can_draw(S, g)) || return R_SUCCESS
        st, f = fan_pay_food_k!(S, C, g, FOODS_ALL6, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
        c = draw_from_deck!(S, g); b = 0
        if c != 0
            disc_push!(S, g, c); b = cv(C, c, C_BEAK)
        end
        fan_seti!(S, g, KF_I_N, (b == 2 || b == 4) ? 2 : 1)
    end
    st, l = fan_eggs_here!(S, C, g, fan_geti(S, g, KF_I_N, 0))
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fnz_tomtit!(S, C, g)
    if fan_foods_n(S, g, KF_CACHE_OWN) < 1
        st, f = fan_cache_own_k!(S, C, g, 1 << (FD_INV - 1), true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
    end
    si!(S, g, F_RES_FOOD, 1)
    st, l = fan_eggs_here!(S, C, g, 1)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fnz_fernbird!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    fan_draw_list!(S, g, 1) == 0 && return R_SUCCESS
    c = as_lget(S, g, pc_find(S, g, KA_DRAWN_CARDS), 1)
    if fan_food_count(C, c, FD_INV) == 0
        disc_push!(S, g, c); return R_SUCCESS
    end
    answered, egg = binary_answer(S, g, KF_DISCARD_OR_KEEP)
    answered || return request_binary!(S, g, KF_DISCARD_OR_KEEP)
    if egg
        disc_push!(S, g, c); si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, k, 1))
    else
        hand_push!(S, g, p, c); si!(S, g, F_RES_CARD, 1)
    end
    return R_SUCCESS
end

function fnz_dabchick!(S, C, g)
    p = ctx_player(S, g)
    n = fan_draw_list!(S, g, 3)
    if !fan_marked(S, g, KA_KEEP_CARD)
        st, e = fan_num_k!(S, g, KA_KEEP_CARD, n, false)
        st == R_CHOICE && return R_CHOICE
        e == 0 && return R_SUCCESS
        hand_push!(S, g, p, as_lget(S, g, pc_find(S, g, KA_DRAWN_CARDS), e))
        fan_list_del!(S, g, KA_DRAWN_CARDS, e); fan_mark!(S, g, KA_KEEP_CARD)
        n -= 1
    end
    st, e = fan_num_k!(S, g, KF_TOP_CARD, n, false)
    st == R_CHOICE && return R_CHOICE
    l = pc_find(S, g, KA_DRAWN_CARDS)
    for x in 1:n
        c = as_lget(S, g, l, x)
        x == e ? fan_push_top!(S, g, c, p) : disc_push!(S, g, c)
    end
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function fnz_falcon!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, K_CARD_TO_TUCK)
    if i == 0
        m = 0
        for x in 1:min(hand_len(S, g, p), 40)
            wing_lt(C, gi(S, g, iHAND(p, x)), 65) && (m |= 1 << (x - 1))
        end
        m == 0 && return R_SUCCESS
        return request_positions!(S, g, K_CARD_TO_TUCK, CT_HAND, m, true)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    h = pc_val(S, g, i) + 1
    (1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
    tuck_from_hand!(S, g, p, k, h)
    cache_food_on_bird!(S, g, p, k, FD_RODENT, 1)
    pred_hit!(S, g)
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, 1)
    return R_SUCCESS
end

function fnz_scaup!(S, C, g)
    p = ctx_player(S, g)
    c = draw_from_deck!(S, g)
    c == 0 && return R_SUCCESS
    if fan_food_count(C, c, FD_INV) > 0
        disc_push!(S, g, c)
        si!(S, g, F_RES_FOOD, gain_food_from_supply!(S, g, p, FD_INV, 1))
    else
        ai!(S, g, iBTUCK(p, ctx_bird(S, g)), 1); si!(S, g, F_RES_TUCK, 1)
    end
    return R_SUCCESS
end

function fnz_red_crowned_parakeet!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    st, f = fan_feeder_gain!(S, C, g, 1)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, f > 0 ? 1 : 0)
    return R_SUCCESS
end

function fnz_spotted_shag!(S, C, g)
    st, n = fan_tuck_hand_n!(S, C, g, 5)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fnz_variable_oystercatcher!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_step(S, g) < 1
        n = gi(S, g, F_DISC_N)
        n == 0 && return R_SUCCESS
        for i in n:-1:2
            j = rng_range!(S, g, U_RNG, 1, i)
            a = gi(S, g, iDISC(i)); si!(S, g, iDISC(i), gi(S, g, iDISC(j))); si!(S, g, iDISC(j), a)
        end
        m = min(3, n)
        l = fan_list!(S, g, KA_DRAWN_CARDS, T_LCARD, m)
        for x in 1:m
            si!(S, g, iPCL(l + x), fan_disc_pop!(S, g))
        end
        fan_step!(S, g, 1)
    end
    if fan_step(S, g) < 2
        l = pc_find(S, g, KA_DRAWN_CARDS); n = as_llen(S, g, l)
        st, e = fan_num_k!(S, g, KA_KEEP_CARD, n, false)
        st == R_CHOICE && return R_CHOICE
        hand_push!(S, g, p, as_lget(S, g, l, e))
        fan_list_del!(S, g, KA_DRAWN_CARDS, e)
        for x in 1:n - 1
            hk_set!(S, g, as_lget(S, g, l, x))
        end
        fan_step!(S, g, 2)
    end
    l = pc_find(S, g, KA_DRAWN_CARDS); n = as_llen(S, g, l)
    st, e = fan_num_k!(S, g, KF_OPP_KEEP_CARD, n, OPTIONAL_OTHER, q)
    st == R_CHOICE && return R_CHOICE
    for x in 1:n
        hand_push_known!(S, g, x == e ? q : p, as_lget(S, g, l, x))
    end
    return R_SUCCESS
end

function fnz_south_island_saddleback!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    own = fan_geti(S, g, KF_I_M, 0)
    if own == 0
        own = bird_card(S, g, p, k); fan_seti!(S, g, KF_I_M, own)
    end
    fan_paid_start!(S, g)
    st = play_bird_from_power_k!(S, C, g, FOREST, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    (st == PB_PLAYED && bird_card(S, g, p, k) == own) || return R_SUCCESS
    for _ in 1:10
        st, f = fan_cache_paid_k!(S, C, g, FOREST)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    return R_SUCCESS
end

function fnz_yellow_eyed_penguin!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    own = fan_geti(S, g, KF_I_N, 0)
    if own == 0
        own = bird_card(S, g, p, k); fan_seti!(S, g, KF_I_N, own)
    end
    n = fan_draw_list!(S, g, 5)
    c = fan_geti(S, g, KF_I_M, 0)
    if c == 0
        l = pc_find(S, g, KA_DRAWN_CARDS); i = pc_find(S, g, KF_PLAY_CARD)
        if i == 0
            m = 0
            for x in 1:n
                pb_card_ok(S, C, g, p, as_lget(S, g, l, x), 0, PB_FREE, 5) && (m |= 1 << (x - 1))
            end
            m != 0 && return request_positions!(S, g, KF_PLAY_CARD, CT_NUMERIC, m, true)
        elseif !pc_isnothing(S, g, i)
            e = pc_val(S, g, i) + 1
            if 1 <= e <= n
                c = as_lget(S, g, l, e); fan_seti!(S, g, KF_I_M, c)
            end
        end
    end
    fish = false
    if c != 0
        st = fan_play_from!(S, C, g, c, false, PB_FREE, 5)
        st == R_CHOICE && return R_CHOICE
        fan_discard_drawn!(S, g)
        (st == R_DELEGATE || st == R_FAIL) && return st
        fish = st == PB_PLAYED && fan_food_count(C, c, FD_FISH) > 0 && bird_card(S, g, p, k) == own
    end
    st2, x = fan_part_k!(S, g, fish ? 2 : 0)
    st2 == R_CHOICE && return R_CHOICE
    fan_discard_drawn!(S, g)
    x > 0 && cache_food_on_bird!(S, g, p, k, FD_FISH, x)
    return R_SUCCESS
end
