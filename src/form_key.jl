const FORM_NAMES = ("keep", "give", "tuck", "rodent", "food", "eggs", "take", "pair", "bonus")
function form_groups(s)
    w = String[strip(x) for x in split(s, ',') if !isempty(strip(x))]
    "all" in w && return ntuple(_ -> true, 9)
    all(x -> x == "cards" || x in FORM_NAMES, w) && !isempty(w) || error("WZ_FORM_GROUPS '$(s)': all, cards, $(join(FORM_NAMES, ", "))")
    return ntuple(i -> FORM_NAMES[i] in w || (i <= 4 && "cards" in w), 9)
end
const FORM_ON = form_groups(get(ENV, "WZ_FORM_GROUPS", "all"))
const FG_KEEP = FORM_ON[1]; const FG_GIVE = FORM_ON[2]; const FG_TUCK = FORM_ON[3]; const FG_RODENT = FORM_ON[4]; const FG_FOOD = FORM_ON[5]; const FG_EGGS = FORM_ON[6]
const FG_TAKE = FORM_ON[7]; const FG_PAIR = FORM_ON[8]; const FG_BONUS = FORM_ON[9]
const FM_KEEP = 1; const FM_GIVE = 2; const FM_CARD = 3; const FM_FOOD = 4; const FM_EGG = 5
const FM_TAKE = 6; const FM_PLAIN = 7

form_attach(T) = merge(T, (fkm = nothing,))

@noinline function form_of(::Val{true}, S, C, g)
    ky = gi(S, g, F_PCK)
    (ky > KB_SHARED && gi(S, g, F_PHASE) != PH_SETUP) || return 0
    (FG_KEEP && ky == K_TEMP_KEEP) && return FM_KEEP
    ((FG_GIVE && ky == KA_GIVE_CARD) || (FG_TUCK && ky == K_TUCK_INDEX)) && return form_room(S, g) ? FM_GIVE : 0
    (FG_TAKE && gi(S, g, F_PCT) == CT_NUMERIC && (ky == KE_KEEP_CARD || ky == KA_KEEP_CARD || ky == KO_KEEP_CARD || ky == K_P1_PICK || ky == K_OPP_PICK || ky == KO_WETLAND_BIRD)) &&
        return form_room(S, g) ? FM_TAKE : 0
    (FG_PAIR && ky == KO_KEEP_CARD && gi(S, g, F_PCT) == CT_BINARY) && return form_room(S, g) ? FM_TAKE : 0
    (FG_BONUS && ky == KA_OPP_KEEP_BONUS) && return FM_PLAIN
    (FG_RODENT && K_RODENT_CARD_1 <= ky <= K_RODENT_CARD_1 + 2) && return FM_CARD
    if FG_FOOD
        (ky == K_PB_PAY || ky == K_RESET_FOOD || ky == KA_OPP_FOOD || ky == KA_OPP_FOOD + 1) && return FM_FOOD
        if ky == KO_FOOD0 || (SPLIT_KEYS && k_food_give_i(1) <= ky <= k_food_give_i(8))
            c = copt_card(S, C, g)
            (c == 298 || c == 346) && return FM_FOOD
        end
    end
    if FG_EGGS
        (ky == K_ADD_BIRD_EGG0 || ky == K_ADD_BIRD_EGG0 + 1 || ky == KA_OPP_EGG_BIRD || ky == KA_OPP_EGG_BIRD + 1) && return FM_EGG
        (SPLIT_KEYS && (ky == KA_P_BIRD_RM + 1 || ky == KA_P_BIRD_RM + 2)) && return FM_EGG
    end
    return 0
end
@inline function form_list(S, g)
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    if gi(S, g, F_PCT) == CT_BINARY
        c0, n = copt_list(S, g, KO_TWO_CARDS, x)
        return (ky == KO_KEEP_CARD && n == 2) ? (c0, n) : (0, 0)
    end
    gi(S, g, F_PCT) == CT_NUMERIC || return 0, 0
    if ky == KE_KEEP_CARD
        c0, n = copt_list(S, g, KE_BIRD_CARDS, x)
        return n > 0 ? (c0, n) : copt_list(S, g, KE_LOOKED, x)
    end
    return copt_list(S, g, ky == K_TUCK_INDEX ? K_AUDOUIN_DRAWN : (ky == K_P1_PICK || ky == K_OPP_PICK) ? K_POOL : ky == KO_KEEP_CARD ? KO_IBIS_CARDS :
                     ky == KO_WETLAND_BIRD ? KO_LOOKED : KA_DRAWN_CARDS, x)
end
@inline function form_card(S, C, g, a)
    c0, n = form_list(S, g); b = gi(S, g, F_PCT) == CT_BINARY
    i = b ? (a == A_YES ? 1 : a == A_NO ? 2 : 0) : A_NUMERIC <= a <= A_NUMERIC + 9 ? a - A_NUMERIC + 1 : 0
    1 <= i <= n || return 0
    c = 0
    if !b && gi(S, g, F_PCK) == KO_WETLAND_BIRD
        m = 0
        for q in 1:n
            y = gi(S, g, c0 + q)
            (1 <= y <= size(C, 1) && has_hab(C, y, WETLAND)) || continue
            m += 1
            m == i && (c = y)
        end
    else
        c = gi(S, g, c0 + i)
    end
    return 1 <= c <= size(C, 1) ? c : 0
end
@inline function form_room(S, g)
    n = form_list(S, g)[2]; p = acting_player(S, g)
    t = gi(S, g, iNB(1)) + gi(S, g, iNB(2)) + min(gi(S, g, iHLEN(p)), AT_MAXHAND)
    for i in 1:3
        gi(S, g, iTRAY(i)) != 0 && (t += 1)
    end
    return n > 0 && t + n <= AT_SCMAX
end
@noinline function form_cards!(S, C, P, T, g, k, nc, p)
    c1 = 0; c2 = 0; c3 = 0; n1 = 0; n2 = 0; n3 = 0
    for kb in 1:gi(S, g, iNB(p))
        h = gi(S, g, iBHAB(p, kb)); w = 1 + gi(S, g, iBSIDE(p, kb))
        h == 1 ? (c1 += w; n1 += 1) : h == 2 ? (c2 += w; n2 += 1) : (c3 += w; n3 += 1)
    end
    m = vca_mask(S, g); j = nc
    for q in 0:11
        a = q <= 9 ? A_NUMERIC + q : q == 10 ? A_YES : A_NO
        lg(m, a) || continue
        c = form_card(S, C, g, a)
        (c > 0 && j < AT_SCMAX) || continue
        j += 1
        at_card!(S, C, T, g, k, j, c, 3, 0, 0, 0, at_play(S, C, g, p, c, c1, c2, c3, n1, n2, n3), at_bfit(S, P, g, p, c, fan_fx(T)), at_grel(S, P, g, c), p, true)
    end
    @inbounds T.ncard[k] = Int16(j)
    return j
end

@noinline function form_tokens!(v::Val{true}, S, C, P, T, g, k, nc, p)
    f = form_of(v, S, C, g)
    f == 0 && return nc
    @inbounds begin
        f == FM_PLAIN || (T.phase[k] = Int8(f == FM_FOOD ? PH_FOOD_PAY : f == FM_EGG ? PH_EGG_PAY : PH_BROWN))
        T.pendtok[k] = Int8(-1)
        for j in 1:nc
            T.cards[8, j, k] &= 0xf7; T.cards[10, j, k] &= 0x1f
        end
    end
    (f == FM_GIVE || f == FM_TAKE) || return nc
    form_nocopt!(copt_buf(T), k)
    return form_cards!(S, C, P, T, g, k, nc, p)
end
@inline form_nocopt!(::Nothing, k) = nothing
@inline function form_nocopt!(CO::AbstractArray, k)
    @inbounds for v in 1:CO_N, i in 1:AT_REC
        CO[i, v, k] = 0x00
    end
    return nothing
end

@noinline function form_row!(::Val{true}, S, C, P, W, g, p, a, f)
    if f == FM_KEEP
        A_HAND <= a <= A_HAND + 39 || return 0
        xs!(W, g, X_OPT + 4, 0f0); xs!(W, g, X_OPT + 9, 1f0)
        for j in 181:183
            xs!(W, g, X_OPT + j, 0f0)
        end
    elseif f == FM_GIVE || f == FM_TAKE
        c = form_card(S, C, g, a)
        c == 0 && return 0
        opt_clear!(W, g, FP_OPT2_G)
        xs!(W, g, X_OPT + (f == FM_GIVE ? 4 : 9), 1f0)
        fp_card_option!(S, C, P, W, g, p, c, X_OPT + 16)
        f == FM_TAKE && return c
        w = 1 + cv(C, c, C_SIDE); cost = 99
        for h in 1:3
            cl = cols_used(S, g, p, h)
            (has_hab(C, c, h) && cl + w <= 5) && (cost = min(cost, egg_cost(cl)))
        end
        if cost < 99
            xs!(W, g, X_OPT + 181, 1f0); xs!(W, g, X_OPT + 182, Float32(cost) / 2f0); xs!(W, g, X_OPT + 183, total_eggs(S, g, p) >= cost ? 1f0 : 0f0)
        end
        return c
    end
    return 0
end
