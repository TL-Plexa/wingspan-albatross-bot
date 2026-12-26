function power_promo_uk!(S, C, g, card)
    card == 548 && return fan_all_lay_nest!(S, C, g, NEST_BOWL)
    card == 549 && return fuk_eurasian_blackcap!(S, C, g)
    card == 550 && return pw_pink_gain_supply!(S, C, g, PT_SEED, FD_SEED)
    card == 551 && return fuk_eurasian_skylark!(S, C, g)
    card == 552 && return fuk_eurasian_wigeon!(S, C, g)
    card == 553 && return fuk_golden_plover!(S, C, g)
    card == 554 && return fuk_european_greenfinch!(S, C, g)
    card == 555 && return pw_tuck_from_hand_gain_food!(S, C, g, FD_FISH)
    card == 556 && return fuk_european_stonechat!(S, C, g)
    card == 557 && return fuk_garden_warbler!(S, C, g)
    card == 558 && return fuk_spotted_woodpecker!(S, C, g)
    card == 559 && return fan_tuck_deck_n!(S, g, fuk_star_birds(S, C, g, ctx_player(S, g)))
    card == 560 && return fuk_marsh_warbler!(S, C, g)
    card == 561 && return fan_all_lay_nest!(S, C, g, NEST_GROUND)
    card == 562 && return fan_draw_discard_if!(S, C, g, FD_INV, 0)
    card == 563 && return fan_tuck_deck_n!(S, g, fuk_other_birds(S, g, ctx_player(S, g), ctx_bird(S, g)))
    card == 564 && return fuk_sandwich_tern!(S, C, g)
    card == 565 && return pw_pink_gain_supply!(S, C, g, PT_INV, FD_INV)
    card == 566 && return fan_tuck_cache_cost!(S, C, g, FD_RODENT)
    card == 567 && return fuk_tundra_swan!(S, C, g)
    card == 568 && return fuk_western_capercaillie!(S, C, g)
    card == 569 && return fuk_western_jackdaw!(S, C, g)
    card == 570 && return fan_wag_set!(S, g)
    card == 571 && return fuk_whooper_swan!(S, C, g)
    card == 572 && return fan_tuck_deck_n!(S, g, gi(S, g, iCBH(opp(ctx_player(S, g)), FOREST)))
    return R_NOTPORTED
end

function start_need_promo_uk(S, C, g, c, p, k)
    (c == 548 || c == 561) && return fuk_nest_room(S, C, g, c == 548 ? NEST_BOWL : NEST_GROUND) ? 1 : 0
    c == 549 && return OPTIONAL_GAINS ? -1 : (fuk_fruit_mask(S, C, g, p) & oc_room_mask(S, C, g, p)) != 0 ? 1 : 0
    c == 554 && return start_dice(S, g, FD_SEED)
    c == 559 && return fuk_star_birds(S, C, g, p) > 0 && can_draw(S, g) ? 1 : 0
    c == 562 && return can_draw(S, g) ? 1 : 0
    c == 563 && return fuk_other_birds(S, g, p, k) > 0 && can_draw(S, g) ? 1 : 0
    c == 568 && return bonus_available(S, g) > 0 ? 1 : 0
    c == 572 && return gi(S, g, iCBH(opp(p), FOREST)) > 0 && can_draw(S, g) ? 1 : 0
    (c == 550 || c == 551 || c == 565 || c == 567) && return -1
    (c == 553 || c == 555 || c == 556 || c == 557 || c == 558 || c == 560 || c == 564 || c == 566 || c == 569 || c == 571) && return -1
    c == 552 && return OPTIONAL_GAINS ? -1 : any_source(S, g) ? 1 : 0
    c == 570 && return -1
    return 0
end
function start_no_key_promo_uk(c)
    (c == 553 || c == 555 || c == 566) && return (K_CARD_TO_TUCK, false)
    c == 556 && return (KF_PAY_FOOD, false)
    c == 557 && return (K_ADD_BIRD_CARD, false)
    c == 560 && return (K_COPY_BIRD, false)
    c == 569 && return (KF_CACHE_OWN, false)
    c == 571 && return (KF_TUCK_1, false)
    return (0, false)
end

function fuk_star_birds(S, C, g, p)
    n = 0
    for j in 1:n_birds(S, g, p)
        cv(C, bird_card(S, g, p, j), C_NEST) == NEST_WILD && (n += 1)
    end
    return n
end
@inline fuk_other_birds(S, g, p, k) = birds_in_hab(S, g, p, gi(S, g, iBHAB(p, k))) - 1
function fuk_fruit_mask(S, C, g, p)
    m = 0
    for j in 1:n_birds(S, g, p)
        fan_food_count(C, bird_card(S, g, p, j), FD_FRUIT) > 0 && (m |= 1 << (j - 1))
    end
    return m
end
function fuk_nest_room(S, C, g, nest)
    for q in 1:2, j in 1:n_birds(S, g, q)
        nt = cv(C, bird_card(S, g, q, j), C_NEST)
        ((nt == nest || nt == NEST_WILD) && egg_room(S, C, g, q, j)) && return true
    end
    return false
end
function fuk_yellow_mask(S, C, g, q)
    m = 0
    for j in 1:n_birds(S, g, q)
        c = bird_card(S, g, q, j)
        (cv(C, c, C_COLOR) == COL_YELLOW && cv(C, c, C_POW) == 1 && c != 560) && (m |= 1 << (j - 1))
    end
    return m
end
function fuk_column_mask(S, g, p, k)
    a = gi(S, g, iBCOL(p, k)); b = a + gi(S, g, iBSIDE(p, k)); m = 0
    for j in 1:n_birds(S, g, p)
        x = gi(S, g, iBCOL(p, j)); y = x + gi(S, g, iBSIDE(p, j))
        (x <= b && a <= y) && (m |= 1 << (j - 1))
    end
    return m
end

fuk_eurasian_blackcap!(S, C, g) = lay_each_k!(S, C, g, fuk_fruit_mask(S, C, g, ctx_player(S, g)))

function fuk_eurasian_skylark!(S, C, g)
    pink_should_trigger(S, g, PT_BONUS) || return R_NOTTRIG
    p = ctx_player(S, g)
    if pc_find(S, g, KO_DISCARD_BONUS) == 0
        bonus_available(S, g) == 0 && return R_SUCCESS
        r = opt_gain_k!(S, g); r != 0 && return r
        bonus_push!(S, g, p, draw_bonus_card!(S, g))
    end
    st, e = fan_num_k!(S, g, KO_DISCARD_BONUS, gi(S, g, iBONLEN(p)), false)
    st == R_CHOICE && return R_CHOICE
    e > 0 && bdisc_push!(S, g, oc_bonus_popat!(S, g, p, e))
    return R_SUCCESS
end

function fuk_eurasian_wigeon!(S, C, g)
    fan_tray_prep!(S, g) == R_CHOICE && return R_CHOICE
    m = 0
    for t in 1:3
        c = gi(S, g, iTRAY(t))
        (c != 0 && fan_food_count(C, c, FD_SEED) > 0) && (m |= 1 << (t - 1))
    end
    st, s = fan_tray_pick!(S, g, KF_TRAY_DRAW, m, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    s == 0 && return R_SUCCESS
    c = gi(S, g, iTRAY(s))
    c == 0 && return R_SUCCESS
    hand_push_known!(S, g, ctx_player(S, g), c); si!(S, g, iTRAY(s), 0)
    si!(S, g, F_RES_CARD, 1)
    return R_SUCCESS
end

function fuk_golden_plover!(S, C, g)
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    tucked || return R_SUCCESS
    answered, self_first = binary_answer(S, g, K_START_PLAYER)
    answered || return request_binary!(S, g, K_START_PLAYER)
    fan_each_gains_die!(S, C, g, self_first) == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, fan_geti(S, g, KF_I_N, 0))
    return R_SUCCESS
end

function fuk_european_greenfinch!(S, C, g)
    p = ctx_player(S, g); n0 = gi(S, g, iFOOD(p, FD_SEED))
    r = pw_take_all_from_feeder!(S, C, g, FD_SEED)
    r == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_FOOD, gi(S, g, iFOOD(p, FD_SEED)) - n0)
    return r
end

function fuk_european_stonechat!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    for _ in 1:3
        fan_foods_n(S, g, KF_PAY_FOOD) < 3 || break
        st, f = fan_pay_food_k!(S, C, g, egg_room(S, C, g, p, k) ? 11 : 0, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
        lay_egg_on_bird!(S, C, g, p, k, 1)
    end
    return R_SUCCESS
end

function fuk_garden_warbler!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    own = fan_geti(S, g, KF_I_M, 0)
    if own == 0
        own = bird_card(S, g, p, k); fan_seti!(S, g, KF_I_M, own)
    end
    st = play_bird_from_power_k!(S, C, g, gi(S, g, iBHAB(p, k)), 0, 0)
    (st == R_CHOICE || st == R_DELEGATE || st == R_FAIL) && return st
    i = pc_find(S, g, K_PLACED_BIRD)
    (st == PB_PLAYED && i > 0) || return R_SUCCESS
    m = 1 << (pc_val(S, g, i) % 100 - 1)
    bird_card(S, g, p, k) == own && (m |= 1 << (k - 1))
    return lay_each_k!(S, C, g, m)
end

function fuk_spotted_woodpecker!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    if fan_step(S, g) < 1
        (egg_room(S, C, g, p, k) && food_avail(S, C, g, p, FD_INV) > 0) || return R_SUCCESS
        answered, yes = binary_answer(S, g, K_USE_POWER)
        answered || return request_binary!(S, g, K_USE_POWER)
        yes || return R_SUCCESS
        pay_src_k!(S, C, g, p, FD_INV, 1) == R_CHOICE && return R_CHOICE
        spend_food_any!(S, C, g, p, FD_INV, gi(S, g, iBHAB(p, k)), 1)
        fan_step!(S, g, 1)
    end
    st, _ = fan_eggs_here!(S, C, g, 2)
    return st == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fuk_marsh_warbler!(S, C, g)
    rc = fan_geti(S, g, KF_I_RUN_CARD, 0)
    rc > 0 && return fan_run_card!(S, g, rc)
    p = ctx_player(S, g); q = opp(p)
    mo = fuk_yellow_mask(S, C, g, p) & ~(1 << (ctx_bird(S, g) - 1)); mq = fuk_yellow_mask(S, C, g, q)
    (mo | mq) == 0 && return R_SUCCESS
    own = mo != 0
    if mo != 0 && mq != 0
        answered, own = binary_answer(S, g, KF_OWN_OR_OTHER)
        answered || return request_binary!(S, g, KF_OWN_OR_OTHER)
    end
    m = own ? mo : mq
    i = pc_find(S, g, K_COPY_BIRD)
    i == 0 && return request_positions!(S, g, K_COPY_BIRD, own ? CT_BOARD : CT_OPP, m, true)
    pc_isnothing(S, g, i) && return R_SUCCESS
    v = pc_val(S, g, i)
    (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) || return R_SUCCESS
    return fan_run_card!(S, g, bird_card(S, g, own ? p : q, v + 1))
end

function fuk_sandwich_tern!(S, C, g)
    p = ctx_player(S, g); k = ctx_bird(S, g); q = opp(p)
    if fan_step(S, g) < 1
        (food_avail(S, C, g, p, FD_FISH) > 0 && (can_draw(S, g) || egg_room(S, C, g, p, k))) || return R_SUCCESS
        answered, yes = binary_answer(S, g, K_USE_POWER)
        answered || return request_binary!(S, g, K_USE_POWER)
        yes || return R_SUCCESS
        st, take = fan_opp_accept_k!(S, g, q)
        st == R_CHOICE && return R_CHOICE
        if take
            pay_src_k!(S, C, g, p, FD_FISH, 1) == R_CHOICE && return R_CHOICE
            spend_food_any!(S, C, g, p, FD_FISH, gi(S, g, iBHAB(p, k)), 1, false)
            ai!(S, g, iFOOD(q, FD_FISH), 1)
        end
        fan_seti!(S, g, KF_I_N, tuck_card_from_deck!(S, g, p, k, 1))
        fan_step!(S, g, 1)
    end
    si!(S, g, F_RES_TUCK, fan_geti(S, g, KF_I_N, 0))
    st2, _ = fan_eggs_here!(S, C, g, 1)
    return st2 == R_CHOICE ? R_CHOICE : R_SUCCESS
end

function fuk_tundra_swan!(S, C, g)
    pink_should_trigger(S, g, PT_DRAW_CARDS) || return R_NOTTRIG
    r = opt_gain_k!(S, g, can_draw(S, g)); r != 0 && return r
    draw_cards_from_deck!(S, g, ctx_player(S, g), 1)
    return R_SUCCESS
end

function fuk_western_capercaillie!(S, C, g)
    p = ctx_player(S, g); q = opp(p)
    n = fan_draw_bonus_list!(S, g, 2)
    if n > 0 && !fan_marked(S, g, KA_KEEP_BONUS)
        st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, false)
        st == R_CHOICE && return R_CHOICE
        keep = true
        if OPTIONAL_START
            i = pc_find(S, g, K_USE_GAIN)
            i == 0 && return request_choice!(S, g, K_USE_GAIN, CT_BINARY, 1, true)
            keep = !pc_isnothing(S, g, i)
        end
        b = as_lget(S, g, pc_find(S, g, KA_DRAWN_BONUS), e)
        keep ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
        fan_list_del!(S, g, KA_DRAWN_BONUS, e)
        fan_mark!(S, g, KA_KEEP_BONUS)
        n -= 1
    end
    n == 0 && return R_SUCCESS
    st2, take = fan_opp_accept_k!(S, g, q, true)
    st2 == R_CHOICE && return R_CHOICE
    o = as_lget(S, g, pc_find(S, g, KA_DRAWN_BONUS), 1)
    take ? bonus_push_known!(S, g, q, o) : bdisc_push!(S, g, o)
    return R_SUCCESS
end

function fuk_western_jackdaw!(S, C, g)
    for _ in 1:3
        fan_foods_n(S, g, KF_CACHE_OWN) < 3 || break
        st, f = fan_cache_own_k!(S, C, g, FOODS_ALL6, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
    end
    for i in 1:min(fan_foods_n(S, g, KF_CACHE_OWN), 3)
        st, _ = fan_feeder_gain!(S, C, g, i)
        st == R_CHOICE && return R_CHOICE
    end
    return R_SUCCESS
end

function fuk_whooper_swan!(S, C, g)
    p = ctx_player(S, g); col = fuk_column_mask(S, g, p, ctx_bird(S, g))
    n = fan_geti(S, g, KF_I_N, 0); sv = fan_geti(S, g, KF_I_MASK, 0)
    for x in n+1:3
        om = col & ~sv
        (om == 0 || hand_len(S, g, p) == 0) && break
        i = pc_find(S, g, KF_TUCK_1 + x - 1)
        i == 0 && return request_choice!(S, g, KF_TUCK_1 + x - 1, CT_HAND, hand_len(S, g, p), true)
        pc_isnothing(S, g, i) && break
        h = pc_val(S, g, i) + 1
        (1 <= h <= hand_len(S, g, p)) || break
        j = trailing_zeros(om) + 1
        if count_ones(om) > 1
            bi = pc_find(S, g, KF_TUCK_BEHIND_1 + x - 1)
            bi == 0 && return request_positions!(S, g, KF_TUCK_BEHIND_1 + x - 1, CT_BOARD, om, false)
            v = pc_val(S, g, bi)
            (0 <= v < BOARD_CAP && (om >> v) & 1 == 1) && (j = v + 1)
        end
        tuck_from_hand!(S, g, p, j, h)
        sv |= 1 << (j - 1); n = x
        fan_seti!(S, g, KF_I_N, n); fan_seti!(S, g, KF_I_MASK, sv)
    end
    n == 0 && return R_SUCCESS
    st, d = draw_tray_or_deck_k!(S, C, g, 1, p, 0, K_DRAW_SRC_1, OPTIONAL_GAINS)
    st == R_CHOICE && return R_CHOICE
    si!(S, g, F_RES_TUCK, n); si!(S, g, F_RES_CARD, d)
    return R_SUCCESS
end
