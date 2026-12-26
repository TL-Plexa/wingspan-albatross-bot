for s in FAN_SLUGS
    @eval $(Symbol("power_promo_", s, "!"))(S, C, g, card) = R_NOTPORTED
    @eval $(Symbol("start_need_promo_", s))(S, C, g, c, p, k) = 0
    @eval $(Symbol("start_no_key_promo_", s))(c) = (0, false)
end

@inline function fan_power_body!(S, C, g, card)
    f = cv(C, card, C_PFILE)
    r = f == 5 ? power_promo_uk!(S, C, g, card) : f == 6 ? power_promo_asia!(S, C, g, card) :
        f == 7 ? power_promo_europe!(S, C, g, card) : f == 8 ? power_promo_us!(S, C, g, card) :
        f == 9 ? power_promo_ca!(S, C, g, card) : f == 10 ? power_promo_nz!(S, C, g, card) : R_NOTPORTED
    return r == R_NOTPORTED ? R_NOTTRIG : r
end
function fan_start_need(S, C, g, c)
    f = cv(C, c, C_PFILE); p = ctx_player(S, g); k = ctx_bird(S, g)
    f == 5 && return start_need_promo_uk(S, C, g, c, p, k)
    f == 6 && return start_need_promo_asia(S, C, g, c, p, k)
    f == 7 && return start_need_promo_europe(S, C, g, c, p, k)
    f == 8 && return start_need_promo_us(S, C, g, c, p, k)
    f == 9 && return start_need_promo_ca(S, C, g, c, p, k)
    f == 10 && return start_need_promo_nz(S, C, g, c, p, k)
    return 0
end
function fan_start_no_key(c)
    c <= 472 && return start_no_key_promo_asia(c)
    c <= 497 && return start_no_key_promo_ca(c)
    c <= 522 && return start_no_key_promo_europe(c)
    c <= 547 && return start_no_key_promo_nz(c)
    c <= 572 && return start_no_key_promo_uk(c)
    return start_no_key_promo_us(c)
end

@inline function fan_geti(S, g, key, d)
    i = pc_find(S, g, key)
    return i == 0 ? d : pc_val(S, g, i)
end
@inline fan_seti!(S, g, key, v) = (pc_set_internal!(S, g, key, T_INT, v); nothing)
@inline fan_marked(S, g, key) = pc_find(S, g, K_DONE_PFX + key) > 0
@inline fan_mark!(S, g, key) = (pc_set_internal!(S, g, K_DONE_PFX + key, T_BOOL, 1); nothing)
@inline fan_step(S, g) = fan_geti(S, g, KF_I_STEP, 0)
@inline fan_step!(S, g, s) = fan_seti!(S, g, KF_I_STEP, s)

function fan_num_k!(S, g, key, n, dec, q = 0)
    n <= 0 && return (0, 0)
    (n == 1 && !dec) && return (0, 1)
    i = pc_find(S, g, key)
    if i == 0
        (n > 10 && gi(S, g, F_ERR) == 0) && si!(S, g, F_ERR, 41)
        return (request_choice!(S, g, key, CT_NUMERIC, min(n, 10), dec, q), 0)
    end
    pc_isnothing(S, g, i) && return (0, 0)
    v = pc_val(S, g, i)
    return (0, 0 <= v < n ? v + 1 : 1)
end
@inline fan_list!(S, g, key, tag, n) = pc_set_list!(S, g, key, tag, n; internal = true)
function fan_list_del!(S, g, key, m)
    i = pc_find(S, g, key)
    i == 0 && return nothing
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i))
    (1 <= m <= n) || return nothing
    for x in m:n-1
        si!(S, g, iPCL(j + x), gi(S, g, iPCL(j + x + 1)))
    end
    si!(S, g, iPCLEN(i), n - 1)
    return nothing
end
function fan_draw_list!(S, g, n)
    i = pc_find(S, g, KA_DRAWN_CARDS)
    i > 0 && return gi(S, g, iPCLEN(i))
    m = min(n, cards_available(S, g)); t = 0
    j = fan_list!(S, g, KA_DRAWN_CARDS, T_LCARD, m)
    for _ in 1:m
        c = draw_from_deck!(S, g)
        c == 0 && break
        t += 1; si!(S, g, iPCL(j + t), c)
    end
    t < m && si!(S, g, iPCLEN(pc_find(S, g, KA_DRAWN_CARDS)), t)
    return t
end
function fan_discard_drawn!(S, g)
    i = pc_find(S, g, KA_DRAWN_CARDS)
    i == 0 && return nothing
    for m in 1:gi(S, g, iPCLEN(i))
        disc_push!(S, g, as_lget(S, g, i, m))
    end
    si!(S, g, iPCLEN(i), 0)
    return nothing
end
function fan_draw_bonus_list!(S, g, n)
    i = pc_find(S, g, KA_DRAWN_BONUS)
    i == 0 && (i = as_pop_bonus_list!(S, g, KA_DRAWN_BONUS, n))
    return gi(S, g, iPCLEN(i))
end
function fan_bonus_keep1!(S, C, g)
    fan_marked(S, g, KA_KEEP_BONUS) && return R_SUCCESS
    i = pc_find(S, g, KA_DRAWN_BONUS)
    n = i == 0 ? 0 : gi(S, g, iPCLEN(i))
    n == 0 && return R_SUCCESS
    st, e = fan_num_k!(S, g, KA_KEEP_BONUS, n, OPTIONAL_START)
    st == R_CHOICE && return R_CHOICE
    j = pc_val(S, g, i); p = ctx_player(S, g)
    for m in 1:n
        b = gi(S, g, iPCL(j + m))
        m == e ? bonus_push!(S, g, p, b) : bdisc_push!(S, g, b)
    end
    fan_mark!(S, g, KA_KEEP_BONUS)
    return R_SUCCESS
end

function fan_next_food!(S, g, key, m, dec, q = 0)
    d = fan_geti(S, g, K_DONE_PFX + key, 0)
    d >= 100 && return (0, 0)
    i = pc_find(S, g, key)
    if i > 0
        if pc_isnothing(S, g, i)
            if d > 0
                pc_delete!(S, g, i); fan_seti!(S, g, K_DONE_PFX + key, d + 100)
            end
            return (0, 0)
        end
        f = pc_val(S, g, i); pc_delete!(S, g, i)
        if 1 <= f <= 6 && (m >> (f - 1)) & 1 == 1
            fan_seti!(S, g, K_DONE_PFX + key, d + 1)
            return (0, f)
        end
    end
    if m == 0
        fan_seti!(S, g, K_DONE_PFX + key, d + 100)
        return (0, 0)
    end
    return (request_positions!(S, g, key, CT_FOOD, m, dec, q), 0)
end
@inline fan_foods_n(S, g, key) = fan_geti(S, g, K_DONE_PFX + key, 0) % 100
function fan_next_paid!(S, C, g, key, m, dec, xk = 0, q = 0, md = MD_POWER)
    kw = K_DONE_SFX + key
    f = CACHE_PAY_CHOICE ? fan_geti(S, g, kw, 0) : 0
    if f == 0
        st, f = fan_next_food!(S, g, key, m, dec, q)
        f > 0 || return (st, 0)
    else
        pc_delete!(S, g, pc_find(S, g, kw)); fan_seti!(S, g, K_DONE_PFX + key, fan_geti(S, g, K_DONE_PFX + key, 0) + 1)
    end
    if pay_src_k!(S, C, g, q == 0 ? ctx_player(S, g) : q, f, 1, xk, md) == R_CHOICE
        fan_seti!(S, g, kw, f); fan_seti!(S, g, K_DONE_PFX + key, fan_geti(S, g, K_DONE_PFX + key, 0) - 1)
        return (R_CHOICE, 0)
    end
    return (0, f)
end
function fan_pay_food_k!(S, C, g, mask, dec)
    p = ctx_player(S, g)
    st, f = fan_next_paid!(S, C, g, KF_PAY_FOOD, mask & oc_avail_mask(S, C, g, p), dec, 0)
    f > 0 && spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, ctx_bird(S, g))), 1)
    return (st, f)
end
function fan_cache_own_k!(S, C, g, mask, dec)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    st, f = fan_next_paid!(S, C, g, KF_CACHE_OWN, mask & as_cache_mask(S, C, g, p, k), dec, k)
    if f > 0
        spend_food_any!(S, C, g, p, f, gi(S, g, iBHAB(p, k)), 1, false, k)
        cache_food_on_bird!(S, g, p, k, f, 1, false)
    end
    return (st, f)
end
function fan_paid_start!(S, g)
    pc_find(S, g, KF_I_PAID) > 0 && return nothing
    j = fan_list!(S, g, KF_I_PAID, T_LFOOD, 10)
    for x in 1:10
        si!(S, g, iPCL(j + x), 0)
    end
    return nothing
end
function fan_cache_paid_k!(S, C, g, h)
    i = pc_find(S, g, KF_I_PAID)
    i == 0 && return (0, 0)
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i)); m = 0
    for x in 1:n
        f = gi(S, g, iPCL(j + x))
        f > 0 && (m |= 1 << (f - 1))
    end
    st, f = fan_next_food!(S, g, KF_CACHE_PAID, m, true)
    f > 0 || return (st, 0)
    e = 0
    for x in n:-1:1
        gi(S, g, iPCL(j + x)) == f && (e = x)
    end
    si!(S, g, iPCL(j + e), 0)
    p = ctx_player(S, g)
    cache_food_on_bird!(S, g, p, ctx_bird(S, g), f, 1, false)
    f == NECTAR && ai!(S, g, iNECT(p, h), -1)
    return (0, f)
end
function fan_cache_supply_k!(S, C, g, mask, dec = OPTIONAL_GAINS)
    st, f = fan_next_food!(S, g, KF_CACHE_SUPPLY, mask, dec)
    f > 0 && cache_food_on_bird!(S, g, ctx_player(S, g), ctx_bird(S, g), f, 1)
    return (st, f)
end
function fan_part_k!(S, g, n)
    (OPTIONAL_GAINS && n > 0) || return (0, n)
    i = pc_find(S, g, KF_COUNT)
    i == 0 && return (request_count!(S, g, KF_COUNT, n, false), 0)
    v = pc_val(S, g, i)
    return (0, v >= min(n, 9) ? n : max(v, 0))
end
function fan_feeder_gain!(S, C, g, i, fmask = 0)
    kr = KF_G1_RESET + 3 * (i - 1)
    fan_marked(S, g, kr) && return (0, 0)
    st = gain_food_from_feeder_k!(S, C, g, kr, 0, ctx_player(S, g), 0, fmask, OPTIONAL_GAINS)
    st == R_CHOICE && return (R_CHOICE, 0)
    st == GF_OK && return (0, fan_geti(S, g, K_DONE_PFX + kr + 1, 0))
    fan_mark!(S, g, kr)
    return (0, 0)
end
function fan_each_gains_die!(S, C, g, self_first)
    p = ctx_player(S, g); q = opp(p)
    for t in 1:2
        is_self = (t == 1) == self_first
        dn = fan_geti(S, g, KF_I_MASK, 0); bit = is_self ? 1 : 2
        dn & bit != 0 && continue
        gi(S, g, F_DICE_N) == 0 && roll_all!(S, g)
        pl = is_self ? p : q; o = is_self ? 0 : q
        feeder_reset_step_k!(S, C, g, K_MY_RESET + o, o) == R_CHOICE && return R_CHOICE
        av = 0
        for x in 1:6
            dice_with_food(S, g, x) != 0 && (av |= 1 << (x - 1))
        end
        f = 0
        if count_ones(av) == 1 && (is_self || !OPTIONAL_OTHER)
            f = trailing_zeros(av) + 1
        elseif av != 0
            i = pc_find(S, g, K_MY_FOOD + o)
            i == 0 && return request_positions!(S, g, K_MY_FOOD + o, CT_FOOD, av, is_self || OPTIONAL_OTHER, o)
            f = pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i)
        end
        if f != 0
            r = take_die_for_food_k!(S, C, g, f, K_MY_DIE + o, o)
            r == R_CHOICE && return R_CHOICE
            if r == GF_OK
                ai!(S, g, iFOOD(pl, f), 1)
                fan_gain!(S, g, pl, f)
                if is_self
                    ai!(S, g, iFGT(f), 1); fan_seti!(S, g, KF_I_N, 1)
                end
            end
        end
        fan_seti!(S, g, KF_I_MASK, dn | bit)
    end
    return 0
end
@inline fan_food_count(C, c, f) = food_symbols(C, c, f, 0)
@inline fan_opposite_mask(face) = face <= 2 ? 20 : (face == 3 || face == 6) ? 35 : 43
function fan_remove_face!(S, g, face)
    n = 0
    for d in 1:gi(S, g, F_DICE_N)
        gi(S, g, iDICE(d)) == face && (n += 1)
    end
    for _ in 1:n
        d = 0
        for x in gi(S, g, F_DICE_N):-1:1
            gi(S, g, iDICE(x)) == face && (d = x)
        end
        d > 0 && take_die!(S, g, d)
    end
    return n
end

function fan_lay_on!(S, C, g, q, key, mask, n, dec)
    fan_marked(S, g, key) && return (0, fan_geti(S, g, K_DONE_PFX + key, 0))
    m = mask & oc_room_mask(S, C, g, q); l = 0
    if m != 0
        j = trailing_zeros(m) + 1
        if dec || count_ones(m) > 1
            i = pc_find(S, g, key)
            i == 0 && return (request_positions!(S, g, key, CT_BOARD, m, dec, q == ctx_player(S, g) ? 0 : q), 0)
            v = pc_val(S, g, i)
            j = pc_isnothing(S, g, i) ? 0 : (0 <= v < BOARD_CAP && (m >> v) & 1 == 1) ? v + 1 : j
        end
        j > 0 && (l = lay_egg_on_bird!(S, C, g, q, j, n))
    end
    fan_seti!(S, g, K_DONE_PFX + key, l)
    return (0, l)
end
function fan_eggs_here!(S, C, g, n)
    if fan_marked(S, g, KO_EGGS_TO_LAY)
        l = fan_geti(S, g, K_DONE_PFX + KO_EGGS_TO_LAY, 0)
        si!(S, g, F_RES_EGG, gi(S, g, F_RES_EGG) + l)
        return (0, l)
    end
    p = ctx_player(S, g); k = ctx_bird(S, g)
    mx = clamp(cv(C, bird_card(S, g, p, k), C_EGGLIM) - gi(S, g, iBEGG(p, k)), 0, max(n, 0))
    if OPTIONAL_GAINS && mx > 0
        i = pc_find(S, g, KO_EGGS_TO_LAY)
        i == 0 && return (request_count!(S, g, KO_EGGS_TO_LAY, mx, false), 0)
        mx = clamp(pc_val(S, g, i), 0, mx)
    end
    l = mx > 0 ? lay_egg_on_bird!(S, C, g, p, k, mx) : 0
    si!(S, g, F_RES_EGG, gi(S, g, F_RES_EGG) + l)
    fan_seti!(S, g, K_DONE_PFX + KO_EGGS_TO_LAY, l)
    return (0, l)
end
function fan_lay_each!(S, C, g, q, tm, ka, kb)
    fan_marked(S, g, ka) && return 0
    rp = q == ctx_player(S, g) ? 0 : q
    sv = fan_geti(S, g, K_DONE_PFX + kb, 0)
    om = tm & ~sv & oc_room_mask(S, C, g, q)
    i = pc_find(S, g, ka)
    if i == 0
        om != 0 && return request_choice!(S, g, ka, CT_BINARY, count_ones(om) > 1 ? 2 : 1, true, rp)
    elseif pc_istrue(S, g, i)
        for j in 1:n_birds(S, g, q)
            (om >> (j - 1)) & 1 == 1 && lay_egg_on_bird!(S, C, g, q, j, 1)
        end
    elseif !pc_isnothing(S, g, i)
        b = pc_find(S, g, kb); stop = false
        if b > 0
            stop = pc_isnothing(S, g, b); v = pc_val(S, g, b); pc_delete!(S, g, b)
            if !stop && 0 <= v < BOARD_CAP && (om >> v) & 1 == 1
                lay_egg_on_bird!(S, C, g, q, v + 1, 1)
                sv |= 1 << v; om &= ~(1 << v); fan_seti!(S, g, K_DONE_PFX + kb, sv)
            end
        end
        (!stop && om != 0) && return request_positions!(S, g, kb, CT_BOARD, om, sv != 0, rp)
    end
    fan_mark!(S, g, ka)
    return 0
end
function fan_all_lay_nest!(S, C, g, nest)
    p = ctx_player(S, g)
    for t in 1:2
        q = t == 1 ? p : opp(p); tm = 0
        for j in 1:n_birds(S, g, q)
            nt = cv(C, bird_card(S, g, q, j), C_NEST)
            (nt == nest || nt == NEST_WILD) && (tm |= 1 << (j - 1))
        end
        fan_lay_each!(S, C, g, q, tm, t == 1 ? K_USE_GAIN : KF_OPP_GAIN, t == 1 ? K_EGG_BIRD : KF_OPP_EGG_BIRD) == R_CHOICE && return R_CHOICE
    end
    return R_SUCCESS
end

function fan_tuck_deck_n!(S, g, n)
    t = tuck_card_from_deck!(S, g, ctx_player(S, g), ctx_bird(S, g), n)
    si!(S, g, F_RES_TUCK, gi(S, g, F_RES_TUCK) + t)
    return R_SUCCESS
end
function fan_tuck_hand_n!(S, C, g, mx)
    kd = K_DONE_SFX + KF_TUCK_1
    i = pc_find(S, g, kd); n = i == 0 ? 0 : pc_val(S, g, i)
    if i == 0
        for x in 1:min(mx, 5)
            st, t = tuck_from_hand_with_choice!(S, C, g, KF_TUCK_1 + x - 1)
            st == R_CHOICE && return (R_CHOICE, n)
            t || break
            n += 1
        end
        fan_seti!(S, g, kd, n)
    end
    si!(S, g, F_RES_TUCK, n)
    return (0, n)
end
function fan_tuck_cache_cost!(S, C, g, f)
    p = ctx_player(S, g); k = ctx_bird(S, g)
    i = pc_find(S, g, K_CARD_TO_TUCK); c = 0
    if i > 0 && !pc_isnothing(S, g, i) && 0 <= pc_val(S, g, i) < hand_len(S, g, p)
        c = gi(S, g, iHAND(p, pc_val(S, g, i) + 1))
    end
    st, tucked = tuck_from_hand_with_choice!(S, C, g, K_CARD_TO_TUCK)
    st == R_CHOICE && return R_CHOICE
    (tucked && c != 0) || return R_SUCCESS
    n = fan_food_count(C, c, f)
    si!(S, g, F_RES_TUCK, 1); si!(S, g, F_RES_FOOD, n)
    n > 0 && cache_food_on_bird!(S, g, p, k, f, n)
    return R_SUCCESS
end
function fan_draw_discard_if!(S, C, g, f, nc)
    c = draw_from_deck!(S, g)
    c == 0 && return R_SUCCESS
    disc_push!(S, g, c)
    fan_food_count(C, c, f) > 0 || return R_SUCCESS
    p = ctx_player(S, g)
    gain_food_from_supply!(S, g, p, f, 1)
    nc > 0 && cache_food_on_bird!(S, g, p, ctx_bird(S, g), f, nc)
    si!(S, g, F_RES_FOOD, 1 + nc)
    return R_SUCCESS
end
function fan_copy_opp_foods!(S, C, g)
    p = ctx_player(S, g); m = oc_have_mask(S, g, opp(p), 6)
    if !OPTIONAL_GAINS
        for f in 1:6
            (m >> (f - 1)) & 1 == 1 && gain_food_from_supply!(S, g, p, f, 1)
        end
        return R_SUCCESS
    end
    for _ in 1:7
        dn = fan_geti(S, g, KF_I_MASK, 0)
        st, f = fan_next_food!(S, g, KF_GAIN_FOOD, m & ~dn, true)
        st == R_CHOICE && return R_CHOICE
        f == 0 && break
        gain_food_from_supply!(S, g, p, f, 1)
        fan_seti!(S, g, KF_I_MASK, dn | (1 << (f - 1)))
    end
    return R_SUCCESS
end

function fan_opp_accept_k!(S, g, q, always = false)
    (always || OPTIONAL_OTHER) || return (0, true)
    i = pc_find(S, g, KF_OPP_ACCEPT)
    i == 0 && return (request_choice!(S, g, KF_OPP_ACCEPT, CT_BINARY, 1, true, q), false)
    return (0, !pc_isnothing(S, g, i))
end
function fan_tray_pick!(S, g, key, mask, dec)
    i = pc_find(S, g, key)
    if i > 0
        v = pc_val(S, g, i)
        return (0, pc_isnothing(S, g, i) ? 0 : 0 <= v <= 2 ? v + 1 : 0)
    end
    mask == 0 && return (0, 0)
    (count_ones(mask) == 1 && !dec) && return (0, trailing_zeros(mask) + 1)
    return (request_positions!(S, g, key, CT_TRAY, mask, dec), 0)
end
function fan_tray_prep!(S, g)
    pc_find(S, g, KO_TRAY_ACTION_DONE) > 0 && return 0
    i = pc_find(S, g, KO_TRAY_ACTION)
    if i == 0
        can_draw(S, g) || return 0
        return request_choice!(S, g, KO_TRAY_ACTION, CT_NUMERIC, 3, true)
    end
    oc_tray_action!(S, g, pc_isnothing(S, g, i) ? 0 : pc_val(S, g, i))
    pc_set_internal!(S, g, KO_TRAY_ACTION_DONE, T_BOOL, 1)
    return 0
end
function fan_adjacent_mask(S, g, p, k)
    m = 0
    for j in 1:n_birds(S, g, p)
        (j != k && as_touches_group(S, g, p, j, 1 << (k - 1))) && (m |= 1 << (j - 1))
    end
    return m
end
function fan_row_col_mask(S, g, p, k)
    h = gi(S, g, iBHAB(p, k)); a = gi(S, g, iBCOL(p, k)); b = a + gi(S, g, iBSIDE(p, k)); m = 0
    for j in 1:n_birds(S, g, p)
        x = gi(S, g, iBCOL(p, j)); y = x + gi(S, g, iBSIDE(p, j))
        (gi(S, g, iBHAB(p, j)) == h || (x <= b && a <= y)) && (m |= 1 << (j - 1))
    end
    return m
end

@inline fan_top_discard(S, g) = (n = gi(S, g, F_DISC_N); n == 0 ? 0 : gi(S, g, iDISC(n)))
function fan_disc_pop!(S, g)
    n = gi(S, g, F_DISC_N)
    n == 0 && return 0
    c = gi(S, g, iDISC(n))
    si!(S, g, iDISC(n), 0); si!(S, g, F_DISC_N, n - 1)
    return c
end
function fan_disc_take!(S, g, id)
    n = gi(S, g, F_DISC_N); f = 0
    for x in 1:n
        gi(S, g, iDISC(x)) == id && (f = x)
    end
    f == 0 && return false
    for x in f:n-1
        si!(S, g, iDISC(x), gi(S, g, iDISC(x + 1)))
    end
    si!(S, g, iDISC(n), 0); si!(S, g, F_DISC_N, n - 1)
    return true
end
function fan_return_top!(S, g, a)
    i = pc_find(S, g, KA_DRAWN_CARDS)
    i == 0 && return 0
    j = pc_val(S, g, i); n = gi(S, g, iPCLEN(i)); t = fan_geti(S, g, K_DONE_PFX + KF_TOP_CARD, 0)
    q = pc_find(S, g, KF_TOP_CARD)
    if q > 0
        e = pc_val(S, g, q) + 1; pc_delete!(S, g, q)
        (a + t <= e <= n) || (e = a + t)
        c = gi(S, g, iPCL(j + e))
        for x in e:-1:a+t+1
            si!(S, g, iPCL(j + x), gi(S, g, iPCL(j + x - 1)))
        end
        si!(S, g, iPCL(j + a + t), c)
        t += 1; fan_seti!(S, g, K_DONE_PFX + KF_TOP_CARD, t)
    end
    if n - (a + t) >= 1
        return request_positions!(S, g, KF_TOP_CARD, CT_NUMERIC, ((1 << n) - 1) & ~((1 << (a + t - 1)) - 1), false)
    end
    n < a && return 0
    p = ctx_player(S, g)
    for x in n:-1:a
        fan_push_top!(S, g, gi(S, g, iPCL(j + x)), p)
    end
    si!(S, g, iPCLEN(pc_find(S, g, KA_DRAWN_CARDS)), a - 1)
    return 0
end

@inline fan_copy_ok(C, c) = cv(C, c, C_COLOR) == COL_BROWN && cv(C, c, C_POW) == 1
function fan_run_card!(S, g, card)
    pc_set_internal!(S, g, KF_I_RUN_CARD, T_CARD, card)
    si!(S, g, F_DLG_K, 100 + card); si!(S, g, F_DLG_PFX, PFX_COPY)
    return R_DELEGATE
end
@inline fan_play_moved(S, g) = fan_marked(S, g, K_ADD_BIRD_CARD)
function fan_play_from!(S, C, g, card, open, fdisc, edisc)
    if !fan_play_moved(S, g)
        p = ctx_player(S, g)
        for t in 1:3
            gi(S, g, iTRAY(t)) == card && si!(S, g, iTRAY(t), 0)
        end
        i = pc_find(S, g, KA_DRAWN_CARDS); e = 0
        for m in 1:(i == 0 ? 0 : gi(S, g, iPCLEN(i)))
            as_lget(S, g, i, m) == card && (e = m)
        end
        e > 0 && fan_list_del!(S, g, KA_DRAWN_CARDS, e)
        open ? hand_push_known!(S, g, p, card) : hand_push!(S, g, p, card)
        fan_seti!(S, g, K_ADD_BIRD_CARD, hand_len(S, g, p) - 1)
        fan_mark!(S, g, K_ADD_BIRD_CARD)
    end
    return play_bird_from_power_k!(S, C, g, 0, fdisc, edisc)
end
function fan_reveal!(S, g, b)
    for j in 1:4
        if gi(S, g, iFREVB(j)) == 0
            si!(S, g, iFREVB(j), b); return nothing
        end
    end
    si!(S, g, F_ERR, 40)
    return nothing
end
@inline fan_tile_ok(S, g) = (r = gi(S, g, F_ROUND); 1 <= r <= 4 && gi(S, g, F_PHASE) != PH_END_GAME && gi(S, g, iFTILE(r)) == 0)
function fan_cache_tile!(S, g, p, k)
    fan_tile_ok(S, g) || return R_SUCCESS
    r = gi(S, g, F_ROUND)
    si!(S, g, iFTILE(r), bird_card(S, g, p, k))
    si!(S, g, iGOAL(r), 1); si!(S, g, iGSIDE(r), 2)
    fan_event!(S, g, p, PT_CACHE)
    return R_SUCCESS
end
function fan_wag_set!(S, g)
    c = ctx_card(S, g)
    x = c == 570 ? 1 : c == 560 ? 2 : 0
    si!(S, g, F_FAN_WAG, gi(S, g, F_FAN_WAG) | x)
    return R_SUCCESS
end

for s in FAN_SLUGS
    f = joinpath(@__DIR__, "powers_promo_$(s).jl")
    isfile(f) && include(f)
end
