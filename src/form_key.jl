const FORM_NAMES = ("keep", "give", "tuck", "rodent", "food", "eggs")
function form_groups(s)
    w = String[strip(x) for x in split(s, ',') if !isempty(strip(x))]
    "all" in w && return ntuple(_ -> true, 6)
    all(x -> x == "cards" || x in FORM_NAMES, w) && !isempty(w) || error("WZ_FORM_GROUPS '$(s)': all, cards, $(join(FORM_NAMES, ", "))")
    return ntuple(i -> FORM_NAMES[i] in w || (i <= 4 && "cards" in w), 6)
end
const FORM_ON = form_groups(get(ENV, "WZ_FORM_GROUPS", "all"))
const FG_KEEP = FORM_ON[1]; const FG_GIVE = FORM_ON[2]; const FG_TUCK = FORM_ON[3]; const FG_RODENT = FORM_ON[4]; const FG_FOOD = FORM_ON[5]; const FG_EGGS = FORM_ON[6]
const FM_KEEP = 1; const FM_GIVE = 2; const FM_CARD = 3; const FM_FOOD = 4; const FM_EGG = 5

form_attach(T) = merge(T, (fkm = nothing,))

@noinline function form_of(::Val{true}, S, C, g)
    ky = gi(S, g, F_PCK)
    (ky > KB_SHARED && gi(S, g, F_PHASE) != PH_SETUP) || return 0
    (FG_KEEP && ky == K_TEMP_KEEP) && return FM_KEEP
    ((FG_GIVE && ky == KA_GIVE_CARD) || (FG_TUCK && ky == K_TUCK_INDEX)) && return form_list(S, g)[2] > 0 ? FM_GIVE : 0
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
    gi(S, g, F_PCT) == CT_NUMERIC || return 0, 0
    return copt_list(S, g, gi(S, g, F_PCK) == K_TUCK_INDEX ? K_AUDOUIN_DRAWN : KA_DRAWN_CARDS, gi(S, g, F_PCKP))
end

@noinline function form_tokens!(v::Val{true}, S, C, T, g, k, nc)
    f = form_of(v, S, C, g)
    f == 0 && return nothing
    @inbounds begin
        T.phase[k] = Int8(f == FM_FOOD ? PH_FOOD_PAY : f == FM_EGG ? PH_EGG_PAY : PH_BROWN)
        T.pendtok[k] = Int8(-1)
        for j in 1:nc
            T.cards[8, j, k] &= 0xf7; T.cards[10, j, k] &= 0x1f
        end
    end
    f == FM_GIVE && form_nocopt!(copt_buf(T), k)
    return nothing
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
        A_HAND <= a <= A_HAND + 39 || return nothing
        xs!(W, g, X_OPT + 4, 0f0); xs!(W, g, X_OPT + 9, 1f0)
        for j in 181:183
            xs!(W, g, X_OPT + j, 0f0)
        end
    elseif f == FM_GIVE
        A_NUMERIC <= a <= A_NUMERIC + 9 || return nothing
        c0, n = form_list(S, g); i = a - A_NUMERIC + 1
        i <= n || return nothing
        c = gi(S, g, c0 + i)
        1 <= c <= size(C, 1) || return nothing
        opt_clear!(W, g, FP_OPT2_G)
        xs!(W, g, X_OPT + 4, 1f0)
        fp_card_option!(S, C, P, W, g, p, c, X_OPT + 16)
        w = 1 + cv(C, c, C_SIDE); cost = 99
        for h in 1:3
            cl = cols_used(S, g, p, h)
            (has_hab(C, c, h) && cl + w <= 5) && (cost = min(cost, egg_cost(cl)))
        end
        if cost < 99
            xs!(W, g, X_OPT + 181, 1f0); xs!(W, g, X_OPT + 182, Float32(cost) / 2f0); xs!(W, g, X_OPT + 183, total_eggs(S, g, p) >= cost ? 1f0 : 0f0)
        end
    end
    return nothing
end
