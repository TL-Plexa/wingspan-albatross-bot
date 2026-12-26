function power_promo_us!(S, C, g, card)
    card == 573 && return fan_draw_discard_if!(S, C, g, FD_INV, 1)
    card == 574 && return fus_american_cliff_swallow!(S, C, g)
    card == 575 && return fus_american_wigeon!(S, C, g)
    card == 576 && return fus_black_rosy_finch!(S, C, g)
    card == 577 && return fus_black_and_white_warbler!(S, C, g)
    card == 578 && return fus_blue_winged_teal!(S, C, g)
    card == 579 && return fus_boat_tailed_grackle!(S, C, g)
    card == 580 && return fus_brown_creeper!(S, C, g)
    card == 581 && return fus_brown_thrasher!(S, C, g)
    card == 582 && return fus_cactus_wren!(S, C, g)
    card == 583 && return fus_california_scrub_jay!(S, C, g)
    card == 584 && return fus_eastern_meadowlark!(S, C, g)
    card == 585 && return fus_eastern_whip_poor_will!(S, C, g)
    card == 586 && return fus_laughing_gull!(S, C, g)
    card == 587 && return fus_lesser_prairie_chicken!(S, C, g)
    card == 588 && return fus_mountain_quail!(S, C, g)
    card == 589 && return fus_phainopepla!(S, C, g)
    card == 590 && return fus_prairie_falcon!(S, C, g)
    card == 591 && return fus_purple_finch!(S, C, g)
    card == 592 && return fus_pyrrhuloxia!(S, C, g)
    card == 593 && return fus_scarlet_tanager!(S, C, g)
    card == 594 && return fus_surfbird!(S, C, g)
    card == 595 && return fus_virginia_rail!(S, C, g)
    card == 596 && return fus_western_screech_owl!(S, C, g)
    card == 597 && return fus_yellow_billed_magpie!(S, C, g)
    return R_NOTPORTED
end

function start_need_promo_us(S, C, g, c, p, k)
    q = opp(p)
    c == 573 && return can_draw(S, g) ? 1 : 0
    c == 574 && return OPTIONAL_GAINS ? -1 : (fan_row_col_mask(S, g, p, k) & oc_room_mask(S, C, g, p)) != 0 ? 1 : 0
    c == 575 && return (fus_can_wet_tuck(S, g, p) || fus_can_wet_tuck(S, g, q)) ? 1 : 0
    (c == 576 || c == 585 || c == 587) && return bonus_available(S, g) > 0 ? 1 : 0
    c == 577 && return 1
    (c == 578 || c == 588 || c == 592) && return RESET_CHOICE ? -1 : 1
    (c == 579 || c == 583 || c == 586) && return -1
    c == 580 && return -1
    c == 581 && return any_source(S, g) ? 1 : 0
    c == 582 && return -1
    c == 584 && return (egg_room(S, C, g, p, k) || (fus_nest_mask(S, C, g, q, NEST_GROUND) & oc_room_mask(S, C, g, q)) != 0) ? 1 : 0
    (c == 589 || c == 590) && return -1
    c == 591 && return (can_draw(S, g) || hand_len(S, g, p) > 0) ? 1 : 0
    c == 593 && return 1
    c == 594 && return (can_draw(S, g) || (hand_len(S, g, p) > 0 && any_source(S, g))) ? 1 : 0
    c == 595 && return any_source(S, g) ? 1 : 0
    (c == 596 || c == 597) && return -1
    return 0
end

function start_no_key_promo_us(c)
    c == 580 && return (K_ADD_BIRD_CARD, false)
    c == 582 && return (KF_HAND_DISCARD, false)
    (c == 589 || c == 597) && return (K_REPEAT_BIRD, false)
    return (0, false)
end

function fus_nest_mask(S, C, g, q, nest)
    m = 0
    for j in 1:n_birds(S, g, q)
        nt = cv(C, bird_card(S, g, q, j), C_NEST)
        (nt == nest || nt == NEST_WILD) && (m |= 1 << (j - 1))
    end
    return m
end
function fus_wet_mask(S, g, q)
    m = 0
    for j in 1:n_birds(S, g, q)
        gi(S, g, iBHAB(q, j)) == WETLAND && (m |= 1 << (j - 1))
    end
    return m
end
@inline fus_can_wet_tuck(S, g, q) = hand_len(S, g, q) > 0 && fus_wet_mask(S, g, q) != 0
@inline fus_tray_mask(S, g) = (gi(S, g, iTRAY(1)) != 0 ? 1 : 0) | (gi(S, g, iTRAY(2)) != 0 ? 2 : 0) | (gi(S, g, iTRAY(3)) != 0 ? 4 : 0)

fus_american_cliff_swallow!(S, C, g) = lay_each_k!(S, C, g, fan_row_col_mask(S, g, ctx_player(S, g), ctx_bird(S, g)))

function fus_wet_tuck!(S, g, q, kc, kb)
    fan_marked(S, g, kc) && return (0, fan_geti(S, g, K_DONE_PFX + kc, 0))
    t = 0
    if fus_can_wet_tuck(S, g, q)
        rp = q == ctx_player(S, g) ? 0 : q
        i = pc_find(S, g, kc)
        i == 0 && return (request_choice!(S, g, kc, CT_HAND, hand_len(S, g, q), true, rp), 0)
        if !pc_isnothing(S, g, i)
            m = fus_wet_mask(S, g, q); j = trailing_zeros(m) + 1
            if count_ones(m) > 1
                b = pc_find(S, g, kb)
                b == 0 && return (request_positions!(S, g, kb, CT_BOARD, m, false, rp), 0)
                v = pc_val(S, g, b)
                (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) && (j = v + 1)
            end
            h = pc_val(S, g, i) + 1
            if 1 <= h <= hand_len(S, g, q)
                tuck_from_hand!(S, g, q, j, h); t = 1
            end
        end
    end
    fan_seti!(S, g, K_DONE_PFX + kc, t)
    return (0, t)
end
function fus_american_wigeon!(S, C, g)
    p = ctx_player(S, g)
    st, t = fus_wet_tuck!(S, g, p, KF_TUCK_1, KF_TUCK_BEHIND_1)
    st == R_CHOICE && return R_CHOICE
    if fan_step(S, g) < 1
        fan_seti!(S, g, KF_I_N, t == 1 ? 1 + tuck_card_from_deck!(S, g, p, ctx_bird(S, g), 1) : 0)
        fan_step!(S, g, 1)
    end
    st, _ = fus_wet_tuck!(S, g, opp(p), KF_OPP_TUCK, KF_OPP_TUCK_BEHIND)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, fan_geti(S, g, KF_I_N, 0))
    return R_SUCCESS
end

function fus_black_rosy_finch!(S, C, g)
    n = fan_draw_bonus_list!(S, g, 2)
    n == 0 && return R_SUCCESS
    if fan_step(S, g) < 1
        st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, OPTIONAL_START)
        st == R_CHOICE && return R_CHOICE
        x = e == 0 ? 1 : n == 2 ? 3 - e : 0
        if e == 0 && n == 2
            st, x = fan_num_k!(S, g, KF_SCORE_DRAWN, 2, false)
            st == R_CHOICE && return R_CHOICE
        end
        i = pc_find(S, g, KA_DRAWN_BONUS); p = ctx_player(S, g)
        fan_seti!(S, g, KF_I_N, x == 0 ? 0 : bonus_score(S, C, g, p, as_lget(S, g, i, x)))
        for m in 1:n
            b = as_lget(S, g, i, m)
            m == e ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
        end
        fan_step!(S, g, 1)
    end
    st, _ = fan_eggs_here!(S, C, g, fan_geti(S, g, KF_I_N, 0))
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fus_black_and_white_warbler!(S, C, g)
    st, face = as_select_roll!(S, g, KF_ROLL_1, KF_I_ROLL_1)
    st == R_CHOICE && return R_CHOICE
    st == AS_ROLLED || return R_SUCCESS
    st, f = fan_next_food!(S, g, KF_GAIN_FOOD, fan_opposite_mask(face), OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    if f > 0
        gain_food_from_supply!(S, g, ctx_player(S, g), f, 1); si!(S, g, F_RES_FOOD, 1)
    end
    return R_SUCCESS
end

function fus_blue_winged_teal!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if fan_step(S, g) < 1
        roll_all!(S, g)
        fan_seti!(S, g, KF_I_N, count_ones(dice_with_food(S, g, FD_SEED))); fan_step!(S, g, 1)
    end
    n = fan_geti(S, g, KF_I_N, 0)
    n == 0 && return R_SUCCESS
    if fan_step(S, g) < 2
        st, d = draw_tray_or_deck_k!(S, C, g, n)
        st == R_CHOICE && return R_CHOICE
        hand_tail_to_list!(S, g, p, KA_DRAWN_CARDS, d); fan_step!(S, g, 2)
    end
    for _ in 1:5
        m = as_llen(S, g, pc_find(S, g, KA_DRAWN_CARDS))
        m == 0 && break
        i = pc_find(S, g, KF_TUCK_DRAWN)
        i == 0 && return request_choice!(S, g, KF_TUCK_DRAWN, CT_NUMERIC, m, true)
        none = pc_isnothing(S, g, i); e = pc_val(S, g, i) + 1; pc_delete!(S, g, i)
        none && break
        (1 <= e <= m) || (e = 1)
        hk_clear!(S, g, as_lget(S, g, pc_find(S, g, KA_DRAWN_CARDS), e))
        fan_list_del!(S, g, KA_DRAWN_CARDS, e); ai!(S, g, iBTUCK(p, k), 1)
    end
    i = pc_find(S, g, KA_DRAWN_CARDS)
    for m in 1:as_llen(S, g, i)
        hand_push!(S, g, p, as_lget(S, g, i, m))
    end
    return R_SUCCESS
end

function fus_boat_tailed_grackle!(S, C, g)
    pink_should_trigger(S, g, PT_CACHE) || return R_NOTTRIG
    if fan_foods_n(S, g, KF_CACHE_OWN) < 1
        st, f = fan_cache_own_k!(S, C, g, FOODS_ALL6, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && return R_SUCCESS
    end
    return fan_feeder_gain!(S, C, g, 1)[1] == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fus_brown_creeper!(S, C, g)
    st = play_bird_from_power_k!(S, C, g, FOREST, 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    b = pc_find(S, g, K_PLACED_BIRD)
    (st == PB_PLAYED && b > 0) || return R_SUCCESS
    j = pc_val(S, g, b) % 100
    (1 <= j <= n_birds(S, g, ctx_player(S, g))) || return R_SUCCESS
    i = pc_find(S, g, KF_RUN_PLACED)
    if i == 0
        c = bird_card(S, g, ctx_player(S, g), j)
        (cv(C, c, C_COLOR) == COL_BROWN && cv(C, c, C_POW) == 1) || return R_SUCCESS
        return request_choice!(S, g, KF_RUN_PLACED, CT_BINARY, 1, true)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    fan_seti!(S, g, K_REPEAT_BIRD, j - 1)
    si!(S, g, F_DLG_K, j); si!(S, g, F_DLG_PFX, PFX_REPEAT)
    return R_DELEGATE
end

function fus_brown_thrasher!(S, C, g)
    fan_tray_prep!(S, g) == R_CHOICE && return R_CHOICE
    if !fan_marked(S, g, KF_TRAY_DISCARD)
        m = 0
        for t in 1:3
            c = gi(S, g, iTRAY(t))
            (c != 0 && fan_copy_ok(C, c)) && (m |= 1 << (t - 1))
        end
        st, t = fan_tray_pick!(S, g, KF_TRAY_DISCARD, m, false)
        st == R_CHOICE && return R_CHOICE
        (1 <= t <= 3) || return R_SUCCESS
        c = gi(S, g, iTRAY(t))
        si!(S, g, iTRAY(t), 0); disc_push!(S, g, c)
        pc_set_internal!(S, g, KF_I_RUN_CARD, T_CARD, c)
        fan_mark!(S, g, KF_TRAY_DISCARD)
    end
    i = pc_find(S, g, KF_COPY_POWER)
    i == 0 && return request_choice!(S, g, KF_COPY_POWER, CT_BINARY, 1, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    return fan_run_card!(S, g, fan_geti(S, g, KF_I_RUN_CARD, 0))
end

@inline fus_nest_fit(a, b) = b == NEST_WILD || a == NEST_WILD || (a == b && a != NEST_NONE)
function fus_cactus_wren!(S, C, g)
    p = ctx_player(S, g); room = oc_room_mask(S, C, g, p)
    nt = fan_geti(S, g, KF_I_N, 0)
    if nt == 0
        hm = 0
        for h in 1:min(hand_len(S, g, p), 40)
            a = cv(C, gi(S, g, iHAND(p, h)), C_NEST)
            for j in 1:n_birds(S, g, p)
                ((room >> (j - 1)) & 1 == 1 && fus_nest_fit(a, cv(C, bird_card(S, g, p, j), C_NEST))) && (hm |= 1 << (h - 1))
            end
        end
        hm == 0 && return R_SUCCESS
        i = pc_find(S, g, KF_HAND_DISCARD)
        i == 0 && return request_positions!(S, g, KF_HAND_DISCARD, CT_HAND, hm, true)
        pc_isnothing(S, g, i) && return R_SUCCESS
        h = pc_val(S, g, i) + 1
        (1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
        c = hand_remove!(S, g, p, h); disc_push!(S, g, c)
        nt = cv(C, c, C_NEST); fan_seti!(S, g, KF_I_N, nt)
    end
    m = 0
    for j in 1:n_birds(S, g, p)
        ((room >> (j - 1)) & 1 == 1 && fus_nest_fit(nt, cv(C, bird_card(S, g, p, j), C_NEST))) && (m |= 1 << (j - 1))
    end
    m == 0 && return R_SUCCESS
    j = trailing_zeros(m) + 1
    if count_ones(m) > 1
        i = pc_find(S, g, KF_EGG_1)
        i == 0 && return request_positions!(S, g, KF_EGG_1, CT_BOARD, m, false)
        v = pc_val(S, g, i)
        (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) && (j = v + 1)
    end
    n = min(2, cv(C, bird_card(S, g, p, j), C_EGGLIM) - gi(S, g, iBEGG(p, j)))
    if OPTIONAL_GAINS
        i = pc_find(S, g, KO_EGGS_TO_LAY)
        i == 0 && return request_count!(S, g, KO_EGGS_TO_LAY, n, false)
        n = clamp(pc_val(S, g, i), 0, n)
    end
    si!(S, g, F_RES_EGG, lay_egg_on_bird!(S, C, g, p, j, n))
    return R_SUCCESS
end

function fus_in_disc(S, g, c)
    c == 0 && return 0
    for x in 1:gi(S, g, F_DISC_N)
        gi(S, g, iDISC(x)) == c && return c
    end
    return 0
end
function fus_california_scrub_jay!(S, C, g)
    pink_should_trigger(S, g, PT_UPGRADE) || return R_NOTTRIG
    p = ctx_player(S, g); k = ctx_bird(S, g)
    fm = gi(S, g, F_FAN_UPF) & FOODS_ALL6
    c1 = fus_in_disc(S, g, gi(S, g, iFUPC(1))); c2 = fus_in_disc(S, g, gi(S, g, iFUPC(2)))
    km = (fm != 0 ? 1 : 0) | ((gi(S, g, F_FAN_UPE) == 1 && egg_room(S, C, g, p, k)) ? 2 : 0) | ((c1 != 0 || c2 != 0) ? 4 : 0)
    km == 0 && return R_SUCCESS
    kd = trailing_zeros(km)
    if OPTIONAL_GAINS || count_ones(km) > 1
        i = pc_find(S, g, KF_JAY_KIND)
        i == 0 && return request_positions!(S, g, KF_JAY_KIND, CT_NUMERIC, km, OPTIONAL_GAINS)
        pc_isnothing(S, g, i) && return R_SUCCESS
        v = pc_val(S, g, i)
        (0 <= v <= 2 && (km >> v) & 1 == 1) && (kd = v)
    end
    if kd == 0
        f = trailing_zeros(fm) + 1
        if count_ones(fm) > 1
            i = pc_find(S, g, KF_JAY_FOOD)
            i == 0 && return request_positions!(S, g, KF_JAY_FOOD, CT_FOOD, fm, false)
            v = pc_val(S, g, i)
            (1 <= v <= 6 && (fm >> (v - 1)) & 1 == 1) && (f = v)
        end
        cache_food_on_bird!(S, g, p, k, f, 1)
    elseif kd == 1
        lay_egg_on_bird!(S, C, g, p, k, 1)
    else
        c = c1 != 0 ? c1 : c2
        if c1 != 0 && c2 != 0
            i = pc_find(S, g, KF_I_JAY_CARDS)
            if i == 0
                j = fan_list!(S, g, KF_I_JAY_CARDS, T_LCARD, 2)
                si!(S, g, iPCL(j + 1), c1); si!(S, g, iPCL(j + 2), c2)
                i = pc_find(S, g, KF_I_JAY_CARDS)
                i > 0 && si!(S, g, iPCVOL(i), 0)
            end
            st, e = fan_num_k!(S, g, KF_JAY_CARD, 2, false)
            st == R_CHOICE && return R_CHOICE
            c = e == 2 ? c2 : c1
        end
        fan_disc_take!(S, g, c) && ai!(S, g, iBTUCK(p, k), 1)
    end
    return R_SUCCESS
end

function fus_eastern_meadowlark!(S, C, g)
    st, _ = fan_eggs_here!(S, C, g, 2)
    st == R_CHOICE && return R_CHOICE
    q = opp(ctx_player(S, g))
    st, _ = fan_lay_on!(S, C, g, q, KF_OPP_EGG_1, fus_nest_mask(S, C, g, q, NEST_GROUND), 1, OPTIONAL_OTHER)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fus_eastern_whip_poor_will!(S, C, g)
    p = ctx_player(S, g); n = fan_draw_bonus_list!(S, g, 2)
    i = pc_find(S, g, KF_KEEP_BOTH)
    (i == 0 && n == 2 && total_food_avail(S, C, g, p) >= 2) && return request_choice!(S, g, KF_KEEP_BOTH, CT_BINARY, 1, true)
    (i == 0 || pc_isnothing(S, g, i)) && return fan_bonus_keep1!(S, C, g)
    for _ in 1:2
        fan_foods_n(S, g, KF_PAY_FOOD) < 2 || break
        st, f = fan_pay_food_k!(S, C, g, FOODS_ALL6, false)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    i = pc_find(S, g, KA_DRAWN_BONUS)
    for m in 1:n
        bonus_push!(S, g, p, as_lget(S, g, i, m))
    end
    return R_SUCCESS
end

function fus_laughing_gull!(S, C, g)
    pink_should_trigger(S, g, PT_RESET) || return R_NOTTRIG
    return fan_feeder_gain!(S, C, g, 1)[1] == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fus_lesser_prairie_chicken!(S, C, g)
    n = fan_draw_bonus_list!(S, g, 2)
    n == 0 && return R_SUCCESS
    st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, false)
    st == R_CHOICE && return R_CHOICE
    u = pc_find(S, g, K_USE_GAIN)
    u == 0 && return request_choice!(S, g, K_USE_GAIN, CT_BINARY, 1, true)
    keep = !pc_isnothing(S, g, u); i = pc_find(S, g, KA_DRAWN_BONUS)
    for m in 1:n
        b = as_lget(S, g, i, m)
        if m != e
            fan_reveal!(S, g, b)
        elseif keep
            bonus_push!(S, g, ctx_player(S, g), b)
        else
            bdisc_push!(S, g, b)
        end
    end
    return R_SUCCESS
end

function fus_mountain_quail!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    if fan_step(S, g) < 1
        roll_all!(S, g); fan_step!(S, g, 1)
    end
    if fan_step(S, g) < 2
        seen = 0; m = 0
        for d in 1:gi(S, g, F_DICE_N)
            b = 1 << gi(S, g, iDICE(d))
            seen & b == 0 && (m |= 1 << (d - 1))
            seen |= b
        end
        m == 0 && return R_SUCCESS
        d = trailing_zeros(m) + 1
        if count_ones(m) > 1
            i = pc_find(S, g, KF_FACE_DIE)
            if i == 0
                rqv_clear!(S, g)
                for x in 1:5
                    (m >> (x - 1)) & 1 == 1 && rqv_add!(S, g, A_FEEDER + x - 1)
                end
                return request_custom!(S, g, KF_FACE_DIE, CT_DIE)
            end
            v = pc_val(S, g, i)
            (0 <= v < gi(S, g, F_DICE_N)) && (d = v + 1)
        end
        fan_seti!(S, g, KF_I_N, fan_remove_face!(S, g, gi(S, g, iDICE(d)))); fan_step!(S, g, 2)
    end
    st, _ = fan_eggs_here!(S, C, g, fan_geti(S, g, KF_I_N, 0))
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fus_phainopepla!(S, C, g)
    p = ctx_player(S, g)
    i = pc_find(S, g, K_REPEAT_BIRD)
    if i == 0
        m = fan_adjacent_mask(S, g, p, ctx_bird(S, g))
        for j in 1:n_birds(S, g, p)
            fan_copy_ok(C, bird_card(S, g, p, j)) || (m &= ~(1 << (j - 1)))
        end
        m == 0 && return R_SUCCESS
        return request_positions!(S, g, K_REPEAT_BIRD, CT_BOARD, m, true)
    end
    pc_isnothing(S, g, i) && return R_SUCCESS
    t = pc_val(S, g, i) + 1
    (1 <= t <= n_birds(S, g, p) && fan_copy_ok(C, bird_card(S, g, p, t))) || return R_SUCCESS
    si!(S, g, F_DLG_K, t); si!(S, g, F_DLG_PFX, PFX_REPEAT)
    return R_DELEGATE
end

function fus_prairie_falcon!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); tm = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && wing_lt(C, c, 65)) && (tm |= 1 << (t - 1))
    end
    i = pc_find(S, g, KF_TUCK_OR_CACHE)
    if i == 0
        rod = dice_with_food(S, g, FD_RODENT) != 0 || feeder_can_reset(S, g)
        (tm != 0 || rod) || return R_SUCCESS
        rqv_clear!(S, g)
        tm != 0 && rqv_add!(S, g, A_YES)
        rod && rqv_add!(S, g, A_NO)
        rqv_add!(S, g, A_DECLINE)
        return request_custom!(S, g, KF_TUCK_OR_CACHE, CT_BINARY)
    end
    pc_isnothing(S, g, i) && return OPTIONAL_START ? R_NOTTRIG : R_SUCCESS
    if pc_istrue(S, g, i)
        st, t = fan_tray_pick!(S, g, KF_TRAY_TUCK, tm, false)
        st == R_CHOICE && return R_CHOICE
        (1 <= t <= 3) || return R_SUCCESS
        si!(S, g, iTRAY(t), 0); ai!(S, g, iBTUCK(p, k), 1)
        si!(S, g, F_RES_TUCK, 1)
    else
        feeder_reset_step_k!(S, C, g, K_MAY_RESET) == R_CHOICE && return R_CHOICE
        oc_take_first!(S, g, FD_RODENT) || return R_SUCCESS
        cache_food_on_bird!(S, g, p, k, FD_RODENT, 1)
        si!(S, g, F_RES_FOOD, 1)
    end
    pred_hit!(S, g)
    return R_SUCCESS
end

function fus_purple_finch!(S, C, g)
    if fan_step(S, g) < 1
        fan_seti!(S, g, KF_I_N, draw_cards_from_deck!(S, g, ctx_player(S, g), 1)); fan_step!(S, g, 1)
    end
    p = ctx_player(S, g); n = hand_len(S, g, p); h = 1
    si!(S, g, F_RES_CARD, fan_geti(S, g, KF_I_N, 0))
    n == 0 && return R_SUCCESS
    if n > 1
        i = pc_find(S, g, K_CARD_TO_TUCK)
        i == 0 && return request_choice!(S, g, K_CARD_TO_TUCK, CT_HAND, n, false)
        h = clamp(pc_val(S, g, i) + 1, 1, n)
    end
    tuck_from_hand!(S, g, p, ctx_bird(S, g), h)
    si!(S, g, F_RES_TUCK, 1)
    return R_SUCCESS
end

function fus_pyrrhuloxia!(S, C, g)
    r = reset_choice_k!(S, g); r != 0 && return r
    roll_all!(S, g)
    n = oc_take_all!(S, g, FD_SEED)
    n > 0 && gain_food_from_supply!(S, g, ctx_player(S, g), FD_SEED, n)
    return fan_tuck_deck_n!(S, g, 5 - n)
end

function fus_die_or_not!(S, C, g, i, f)
    kr = KF_G1_RESET + 3 * (i - 1)
    fan_marked(S, g, kr) && return (0, fan_geti(S, g, K_DONE_PFX + kr, 0))
    st = gain_food_from_feeder_k!(S, C, g, kr, f, ctx_player(S, g), 0, 0, true)
    st == R_CHOICE && return (R_CHOICE, 0)
    n = st == GF_OK ? 1 : 0
    fan_seti!(S, g, K_DONE_PFX + kr, n)
    return (0, n)
end
function fus_scarlet_tanager!(S, C, g)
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
    st, a = fus_die_or_not!(S, C, g, 1, FD_INV)
    st == R_CHOICE && return R_CHOICE
    st, b = fus_die_or_not!(S, C, g, 2, FD_FRUIT)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, a + b)
    a + b == 0 && return R_SUCCESS
    q = opp(ctx_player(S, g))
    st, f = fan_next_food!(S, g, KF_OPP_GAIN_FOOD, (1 << (FD_INV - 1)) | (1 << (FD_FRUIT - 1)), true, q)
    st == R_CHOICE && return R_CHOICE
    f > 0 && ai!(S, g, iFOOD(q, f), 1)
    return R_SUCCESS
end

function fus_surfbird!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    if fan_step(S, g) < 1
        yes = false
        if cards_available(S, g) > 1
            st, yes = fan_opp_accept_k!(S, g, q)
            st == R_CHOICE && return R_CHOICE
        end
        fan_seti!(S, g, KF_I_N, draw_cards_from_deck!(S, g, p, 1))
        yes && draw_cards_from_deck!(S, g, q, 1)
        fan_step!(S, g, 1)
    end
    si!(S, g, F_RES_CARD, fan_geti(S, g, KF_I_N, 0))
    m = fus_tray_mask(S, g)
    (m == 0 || hand_len(S, g, p) == 0) && return R_SUCCESS
    i = pc_find(S, g, KF_TRADE_HAND)
    i == 0 && return request_choice!(S, g, KF_TRADE_HAND, CT_HAND, hand_len(S, g, p), true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    st, t = fan_tray_pick!(S, g, KF_TRADE_TRAY, m, false)
    st == R_CHOICE && return R_CHOICE
    h = pc_val(S, g, i) + 1
    (1 <= t <= 3 && 1 <= h <= hand_len(S, g, p)) || return R_SUCCESS
    c = gi(S, g, iTRAY(t))
    si!(S, g, iTRAY(t), hand_remove!(S, g, p, h)); hand_push_known!(S, g, p, c)
    return R_SUCCESS
end

function fus_virginia_rail!(S, C, g)
    p = ctx_player(S, g); n = fan_geti(S, g, KF_I_N, 0)
    if fan_step(S, g) < 1
        i = pc_find(S, g, KF_HAND_DISCARD); stop = false
        if i > 0
            stop = pc_isnothing(S, g, i); h = pc_val(S, g, i) + 1; pc_delete!(S, g, i)
            if !stop && 1 <= h <= hand_len(S, g, p)
                disc_push!(S, g, hand_remove!(S, g, p, h))
                n += 1; fan_seti!(S, g, KF_I_N, n)
            end
        end
        (!stop && hand_len(S, g, p) > 0 && n + 1 < n_sources(S, g)) && return request_choice!(S, g, KF_HAND_DISCARD, CT_HAND, hand_len(S, g, p), true)
        fan_step!(S, g, 1)
    end
    st, _ = draw_tray_or_deck_k!(S, C, g, n + 1)
    st == R_CHOICE && return R_CHOICE
    n + 1 > DRAW_SRC_N && draw_cards_from_deck!(S, g, p, n + 1 - DRAW_SRC_N)
    return R_SUCCESS
end

function fus_western_screech_owl!(S, C, g)
    answered, act = binary_answer(S, g, K_ACTIVATE_PREDATOR)
    answered || return request_binary!(S, g, K_ACTIVATE_PREDATOR)
    act || return R_SUCCESS
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if fan_step(S, g) < 1
        for d in 1:gi(S, g, F_DICE_N)
            si!(S, g, iDICE(d), roll_die!(S, g))
        end
        fan_step!(S, g, 1)
    end
    inv = dice_with_food(S, g, FD_INV) != 0; rod = dice_with_food(S, g, FD_RODENT) != 0
    if OPTIONAL_GAINS && inv
        i = pc_find(S, g, KF_CACHE_INV)
        i == 0 && return request_choice!(S, g, KF_CACHE_INV, CT_BINARY, 1, true)
        inv = !pc_isnothing(S, g, i)
    end
    if OPTIONAL_GAINS && rod
        i = pc_find(S, g, KF_CACHE_RODENT)
        i == 0 && return request_choice!(S, g, KF_CACHE_RODENT, CT_BINARY, 1, true)
        rod = !pc_isnothing(S, g, i)
    end
    inv && cache_food_on_bird!(S, g, p, k, FD_INV, 1)
    rod && cache_food_on_bird!(S, g, p, k, FD_RODENT, 1)
    (inv || rod) && pred_hit!(S, g)
    si!(S, g, F_RES_FOOD, (inv ? 1 : 0) + (rod ? 1 : 0))
    roll_all!(S, g)
    return R_SUCCESS
end

function fus_yellow_billed_magpie!(S, C, g)
    p = ctx_player(S, g)
    if fan_step(S, g) < 1
        pm = 0
        for j in 1:n_birds(S, g, p)
            c = bird_card(S, g, p, j)
            (cv(C, c, C_PRED) == 1 && c != ctx_card(S, g) && cv(C, c, C_POW) == 1 && cv(C, c, C_COLOR) == COL_BROWN) && (pm |= 1 << (j - 1))
        end
        r = fan_geti(S, g, KF_I_M, 0)
        dn = fan_geti(S, g, KF_I_MASK, 0)
        if gi(S, g, F_DLG_DONE) == 1
            si!(S, g, F_DLG_DONE, 0)
            if r > 0
                gi(S, g, F_FAN_SUBHIT) == 1 && fan_seti!(S, g, KF_I_N, fan_geti(S, g, KF_I_N, 0) + 1)
                dn |= 1 << (r - 1); r = 0
                fan_seti!(S, g, KF_I_MASK, dn); fan_seti!(S, g, KF_I_M, 0)
            end
        end
        if r == 0
            left = 0
            for x in 1:count_ones(pm)
                (dn >> (x - 1)) & 1 == 0 && (left |= 1 << (nth_bit(pm, x) - 1))
            end
            i = pc_find(S, g, K_REPEAT_BIRD)
            (i == 0 && left != 0) && return request_positions!(S, g, K_REPEAT_BIRD, CT_BOARD, left, true)
            if i > 0 && !pc_isnothing(S, g, i)
                v = pc_val(S, g, i); pc_delete!(S, g, i)
                (0 <= v < BOARD_CAP && (left >> v) & 1 == 1) && (r = count_ones(pm & ((1 << (v + 1)) - 1)))
                fan_seti!(S, g, KF_I_M, r)
            elseif i > 0 && dn != 0
                pc_delete!(S, g, i)
            end
        end
        j = r > 0 ? nth_bit(pm, r) : 0
        if j > 0
            si!(S, g, F_DLG_K, j); si!(S, g, F_DLG_PFX, PFX_WHITE + r)
            return R_DELEGATE
        end
        fan_step!(S, g, 1)
    end
    n = fan_geti(S, g, KF_I_N, 0)
    for _ in 1:BOARD_CAP
        fan_foods_n(S, g, KF_CACHE_SUPPLY) < n || break
        st, f = fan_cache_supply_k!(S, C, g, FOODS_ALL6)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    return R_SUCCESS
end
