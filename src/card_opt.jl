const CO_N = 12
const CO_YES = 11; const CO_NO = 12
const CO_F = 8
const CO_FOOD = 1; const CO_EGG = 2; const CO_CARD = 4; const CO_TUCK = 8; const CO_CACHE = 16

copt_attach(T, G::Integer, fix::Bool) = (t = merge(T, (co = CUDA.zeros(UInt8, AT_REC, CO_N, G),)); fix ? merge(t, (cofx = nothing,)) : t)

@inline copt_slot(a) = A_NUMERIC <= a <= A_NUMERIC + 9 ? a - A_NUMERIC + 1 : a == A_YES ? CO_YES : a == A_NO ? CO_NO : 0

function copt_walk(S, C, g)
    if FANPACKS
        fq, fj, fk, _ = fan_walk(S, C, g)
        fj == 0 && return 0, 0, 0
        return fq, fj, fk
    end
    a = gi(S, g, F_PPB_P); k = gi(S, g, F_PPB_K)
    ((a == 1 || a == 2) && 1 <= k <= gi(S, g, iNB(a))) || return 0, 0, 0
    q = a; j = k; x = gi(S, g, F_PCKP)
    (x > 0 && gi(S, g, F_PCK) > KB_SHARED) || return q, j, k
    np = x ÷ PFX_PRED; r = x % PFX_PRED; par = PFX_PRED * np
    if np > 0
        own = gi(S, g, iBCARD(a, k)); m = 0
        for i in 1:gi(S, g, iNB(a))
            c = gi(S, g, iBCARD(a, i))
            (cv(C, c, C_PRED) == 1 && c != own && cv(C, c, C_POW) == 1 && cv(C, c, C_COLOR) == COL_BROWN) && (m |= 1 << (i - 1))
        end
        j = nth_bit(m, np); k = j
        j == 0 && return 0, 0, 0
    end
    nd = 0; y = r
    while y > 0
        nd += 1; y ÷= 4
    end
    for i in nd-1:-1:0
        d = (r >> (2 * i)) & 3
        e = pc_find_exact(S, g, d == PFX_WHITE ? K_PLACED_BIRD : d == PFX_COPY ? K_COPY_BIRD : K_REPEAT_BIRD, par, 0)
        e == 0 && return 0, 0, 0
        v = pc_val(S, g, e)
        if d == PFX_WHITE
            (pc_tag(S, g, e) == T_BIRD && v ÷ 100 == a) || return 0, 0, 0
            q = a; j = v % 100; k = j
        else
            pc_tag(S, g, e) == T_INT || return 0, 0, 0
            c = gi(S, g, iBCARD(q, j))
            if c == 348 || c == 350 || c == 372 || c == 424
                q = opp(a); j = v + 1
            else
                q = a; j = v + 1; k = j
            end
        end
        1 <= j <= gi(S, g, iNB(q)) || return 0, 0, 0
        par = PFX_PRED * np + 4 * (par % PFX_PRED) + d
    end
    return q, j, k
end
@inline function copt_run(S, C, g)
    FANPACKS && return fan_walk(S, C, g)
    q, j, k = copt_walk(S, C, g)
    return q, j, k, j == 0 ? 0 : gi(S, g, iBCARD(q, j))
end
@inline copt_card(S, C, g) = copt_run(S, C, g)[4]
@inline function copt_list(S, g, key, x)
    i = pc_find_exact(S, g, key, x, 0)
    (i > 0 && gi(S, g, iPCT(i)) == T_LCARD) || return 0, 0
    return iPCL(gi(S, g, iPCV(i))), gi(S, g, iPCLEN(i))
end
@inline function copt_int(S, g, key, x, d)
    i = pc_find_exact(S, g, key, x, 0)
    return (i > 0 && gi(S, g, iPCT(i)) == T_INT) ? gi(S, g, iPCV(i)) : d
end

@inline function copt_set!(C, T, CO, k, v, c, aside::Bool)
    (1 <= v <= CO_N && 1 <= c <= size(C, 1) && c + 1 <= length(T.card_row)) || return nothing
    @inbounds begin
        CO[1, v, k] = (c & 0xff) % UInt8; CO[2, v, k] = ((c >> 8) & 0xff) % UInt8; CO[3, v, k] = 0x03; CO[4, v, k] = aside ? 0x01 : 0x00
    end
    return nothing
end
@inline function copt_num!(CO, k, v, marks, n, cm)
    @inbounds begin
        CO[5, v, k] = (marks & 0xff) % UInt8; CO[6, v, k] = (n & 0xff) % UInt8
        CO[7, v, k] = (cm & 0xff) % UInt8; CO[8, v, k] = ((cm >> 8) & 0xff) % UInt8
    end
    return nothing
end

function copt_src!(S, C, T, CO, g, k, p)
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP); ct = gi(S, g, F_PCT)
    c0 = 0; n = 0
    if ct == CT_NUMERIC
        wet = false
        if ky == K_TUCK_INDEX
            c0, n = copt_list(S, g, K_AUDOUIN_DRAWN, x)
        elseif ky == K_P1_PICK || ky == K_OPP_PICK
            c0, n = copt_list(S, g, K_POOL, x)
        elseif ky == KE_KEEP_CARD
            c0, n = copt_list(S, g, KE_BIRD_CARDS, x)
            n == 0 && ((c0, n) = copt_list(S, g, KE_LOOKED, x))
        elseif ky == KO_KEEP_CARD
            c0, n = copt_list(S, g, KO_IBIS_CARDS, x)
        elseif ky == KO_WETLAND_BIRD
            c0, n = copt_list(S, g, KO_LOOKED, x); wet = true
        elseif ky == KA_KEEP_CARD || ky == KA_TUCK_CARD || ky == KA_GIVE_CARD
            c0, n = copt_list(S, g, KA_DRAWN_CARDS, x)
        elseif KA_SELECT_CARD <= ky <= KA_SELECT_CARD + 3
            sel = 0
            i = pc_find_exact(S, g, KA_CARDS_TO_DISCARD, x, 0)
            if i > 0 && gi(S, g, iPCT(i)) == T_LINT
                for e in 1:gi(S, g, iPCLEN(i))
                    t = gi(S, g, iPCL(gi(S, g, iPCV(i))) + e)
                    1 <= t <= 3 && (sel |= 1 << (t - 1))
                end
            end
            v = 0; w = 11
            for t in 1:3
                c = gi(S, g, iTRAY(t))
                c == 0 && continue
                if (sel >> (t - 1)) & 1 == 1
                    w -= 1; copt_set!(C, T, CO, k, w, c, true)
                else
                    v += 1; copt_set!(C, T, CO, k, v, c, false)
                end
            end
            return true
        elseif ky == KA_OPP_RES || ky == KA_OPP_RES + 1
            v = 0
            total_food_avail(S, C, g, p) > 0 && (v += 1; copt_num!(CO, k, v, CO_FOOD, 0, 0))
            total_eggs(S, g, p) > 0 && (v += 1; copt_num!(CO, k, v, CO_EGG, 0, 0))
            gi(S, g, iHLEN(p)) > 0 && (v += 1; copt_num!(CO, k, v, CO_CARD, 0, 0))
            return true
        elseif ky == KA_HB_CUR[2] || ky == KA_HB_O1[2] || ky == KA_HB_O2[2]
            hc = gi(S, g, iHLEN(p)) > 0; hf = gi(S, g, iFOOD(p, FD_FRUIT)) > 0
            copt_num!(CO, k, 1, (hc ? CO_TUCK : 0) | (hf ? CO_CACHE : 0), 0, 0)
            if hc && hf
                copt_num!(CO, k, 2, CO_TUCK, 0, 0); copt_num!(CO, k, 3, CO_CACHE, 0, 0)
            end
            return true
        end
        n == 0 && return false
        m = vca_mask(S, g); v = 0
        for i in 1:n
            c = gi(S, g, c0 + i)
            (wet && !(1 <= c <= size(C, 1) && has_hab(C, c, WETLAND))) && continue
            v += 1
            v > 10 && break
            copt_set!(C, T, CO, k, v, c, !lg(m, A_NUMERIC + v - 1))
        end
        return true
    elseif ct == CT_BINARY
        if ky == KO_KEEP_CARD
            c0, n = copt_list(S, g, KO_TWO_CARDS, x)
            n == 2 || return false
            copt_set!(C, T, CO, k, CO_YES, gi(S, g, c0 + 1), false); copt_set!(C, T, CO, k, CO_NO, gi(S, g, c0 + 2), false)
            return true
        elseif ky == KO_HAND_OR_TUCK
            c0, n = copt_list(S, g, KO_LOOKED, x)
            want = copt_int(S, g, KO_WETLAND_BIRD, x, 0); v = 0
            for i in 1:n
                c = gi(S, g, c0 + i)
                (1 <= c <= size(C, 1) && has_hab(C, c, WETLAND)) || continue
                v == want && copt_set!(C, T, CO, k, CO_YES, c, false)
                v += 1
            end
            return n > 0
        elseif ky == KO_ACTION
            i = pc_find_exact(S, g, KO_IBIS_SINGLE, x, 0)
            if i > 0
                copt_set!(C, T, CO, k, CO_YES, gi(S, g, iPCV(i)), false)
                return true
            end
            c0, n = copt_list(S, g, KO_IBIS_CARDS, x)
            n == 2 || return false
            copt_set!(C, T, CO, k, CO_YES, gi(S, g, c0 + (copt_int(S, g, KO_KEEP_CARD, x, 0) == 1 ? 2 : 1)), false)
            return true
        elseif KA_DRAW0 <= ky <= KA_DRAW0 + 2
            c0, n = copt_list(S, g, KA_DRAWN_CARDS, x); n = min(n, 3); cm = 0
            for i in 1:n
                c = gi(S, g, c0 + i)
                1 <= c <= size(C, 1) && (cm += cv(C, c, C_WING))
                copt_set!(C, T, CO, k, i, c, true)
            end
            copt_num!(CO, k, CO_YES, 0, n, cm); copt_num!(CO, k, CO_NO, 0, n, cm)
            return n > 0
        elseif ky == KA_TAKE_CARD
            copt_set!(C, T, CO, k, CO_YES, gi(S, g, iTRAY(2)), false)
            return true
        end
    end
    return false
end

@inline copt_tok(S, g, p, q, j) = q == p ? j : gi(S, g, iNB(p)) + j

function copt_mark!(S, C, T, g, k, p)
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    tl = KA_TAILOR_I + 2 <= ky <= KA_TAILOR_I + 15
    sv = (KA_CACHE_BIRD_I <= ky <= KA_CACHE_BIRD_I + 4) || (KA_CACHE_ON_BIRD + 1 <= ky <= KA_CACHE_ON_BIRD + AS_NB) ||
         (KA_FOOD_FOR_BIRD + 1 <= ky <= KA_FOOD_FOR_BIRD + AS_NB)
    (x > 0 || tl || sv) || return nothing
    q, j, kb, c = copt_run(S, C, g)
    c == 0 && return nothing
    a = gi(S, g, F_PPB_P)
    (j == 0 || (q == a && j == gi(S, g, F_PPB_K))) || (@inbounds T.cards[10, copt_tok(S, g, p, q, j), k] |= 0x20)
    nb = gi(S, g, iNB(a)); s = 0; m = 0
    if tl && c == 374
        for i in KA_TAILOR_I + 1:ky - 1
            b = copt_int(S, g, i, x, -1) + 1
            1 <= b <= nb && (@inbounds T.cards[10, copt_tok(S, g, p, a, b), k] |= 0x80)
        end
    elseif sv && c == 401
        h = gi(S, g, iBHAB(a, kb))
        for b in 1:nb
            gi(S, g, iBHAB(a, b)) == h || continue
            m += 1
            m == ky - KA_CACHE_BIRD_I + 1 && (s = b)
        end
    elseif sv && c == 434
        n = ky > KA_CACHE_ON_BIRD && ky <= KA_CACHE_ON_BIRD + AS_NB ? ky - KA_CACHE_ON_BIRD : ky - KA_FOOD_FOR_BIRD
        for b in 1:nb
            b == kb && continue
            m += 1
            m == n && (s = b)
        end
    end
    s > 0 && (@inbounds T.cards[10, copt_tok(S, g, p, a, s), k] |= 0x40)
    return nothing
end

struct CoNoTok end
@inline Base.setindex!(::CoNoTok, v, i, j) = nothing

function copt_put!(S, C, P, T, CO::AbstractArray, g, k, p)
    @inbounds for v in 1:CO_N, i in 1:AT_REC
        CO[i, v, k] = 0x00
    end
    (gi(S, g, F_PCK) > KB_SHARED && gi(S, g, F_PHASE) != PH_SETUP) || return nothing
    copt_mark!(S, C, T, g, k, p)
    (copt_src!(S, C, T, CO, g, k, p) | fan_src!(fan_fx(T), S, C, T, CO, g, k, p)) || return nothing
    c1 = 0; c2 = 0; c3 = 0; n1 = 0; n2 = 0; n3 = 0
    for kb in 1:gi(S, g, iNB(p))
        h = gi(S, g, iBHAB(p, kb)); w = 1 + gi(S, g, iBSIDE(p, kb))
        h == 1 ? (c1 += w; n1 += 1) : h == 2 ? (c2 += w; n2 += 1) : (c3 += w; n3 += 1)
    end
    R = (card_row = T.card_row, cards = CO, tokid = CoNoTok())
    for v in 1:CO_N
        (@inbounds CO[3, v, k]) == 0x03 || continue
        c = Int(@inbounds CO[1, v, k]) | (Int(@inbounds CO[2, v, k]) << 8); aside = Int(@inbounds CO[4, v, k])
        at_card!(S, C, R, g, k, v, c, 3, aside, 0, 0, at_play(S, C, g, p, c, c1, c2, c3, n1, n2, n3), at_bfit(S, P, g, p, c, fan_fx(T)), at_grel(S, P, g, c), p, true)
    end
    return nothing
end

@inline function copt_pbkey(::Val{true}, S, g)
    k = gi(S, g, F_PCK)
    return k == K_ADD_BIRD_EGG0 || k == K_ADD_BIRD_EGG0 + 1 || K_RODENT_CARD_1 <= k <= K_RODENT_CARD_1 + 2 || k == K_REPLACE_Q
end
@inline function copt_pbhab(::Val{true}, S, C, g)
    gi(S, g, F_PCK) == K_REPLACE_Q && return FOREST
    i = pc_find_exact(S, g, K_ADD_BIRD_HAB, gi(S, g, F_PCKP), 0)
    (i > 0 && pc_tag(S, g, i) == T_HAB) && return pc_val(S, g, i)
    _, _, k, c = copt_run(S, C, g)
    c == 0 && return 0
    fam, h, _, _ = pl_ty_args(c)
    fam && return h
    kind, h, _, _ = pl_white_args(c)
    return kind == 2 ? gi(S, g, iBHAB(gi(S, g, F_PPB_P), k)) : kind > 0 ? h : 0
end
@inline function copt_give!(::Val{true}, S, C, T, g, k)
    m = gi(S, g, F_PCK) - k_food_give_i(0)
    2 <= m <= 5 || return nothing
    c = copt_card(S, C, g)
    (c == 92 || c == 108) || return nothing
    x = gi(S, g, F_PCKP)
    for f in 1:6
        n = 0
        for i in 1:m-1
            e = pc_find_exact(S, g, k_food_give_i(i), x, 0)
            (e > 0 && pc_tag(S, g, e) == T_FOOD && pc_val(S, g, e) == f) && (n += 1)
        end
        @inbounds T.gx[8 + f, k] = at_f16(Float32(n) / 5f0)
    end
    return nothing
end
@inline function copt_kea!(::Val{true}, S, C, P, BI, BX, g, k, p)
    gi(S, g, F_PCK) == KO_KEEP_BONUS_CARD && return nothing
    (gi(S, g, F_PCK) > KB_SHARED && gi(S, g, F_PHASE) != PH_SETUP) || return nothing
    c0, n = bopt_list(S, g, KO_TEMP_BONUS, gi(S, g, F_PCKP))
    for v in 1:min(n, BO_N)
        b = gi(S, g, c0 + v)
        1 <= b <= BO_IDS || continue
        @inbounds BI[v, k] = (-b) % Int8
        bopt_nums!(S, C, P, BX, g, k, p, v, b)
    end
    return nothing
end

@inline copt_diek(::Val{true}, S, g) = gi(S, g, F_PCK) == KA_ASIA_DIE || gi(S, g, F_PCK) == KO_KINGFISHER_DIE
function copt_die(S, C, g, v)
    asia = gi(S, g, F_PCK) == KA_ASIA_DIE
    i = pc_find_exact(S, g, asia ? KA_FOOD_FROM_FEEDER : KO_KINGFISHER_FOOD, gi(S, g, F_PCKP), 0)
    if i > 0 && pc_tag(S, g, i) == T_FOOD
        f = pc_val(S, g, i)
    elseif dice_with_food(S, g, FD_INV) != 0
        f = FD_INV
    elseif asia
        c = copt_card(S, C, g)
        f = c == 370 ? FD_RODENT : c == 376 ? FD_FRUIT : FD_SEED
    else
        f = dice_with_food(S, g, FD_FISH) != 0 ? FD_FISH : FD_RODENT
    end
    return nth_die(dice_with_food(S, g, f), v + 1)
end

function copt_act(::Val{true}, S, C, g, a)
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP)
    if A_NUMERIC <= a <= A_NUMERIC + 9
        copt_diek(Val(true), S, g) || return a
        d = copt_die(S, C, g, a - A_NUMERIC)
        return 1 <= d <= 5 ? A_FEEDER + d - 1 : a
    elseif A_HAND <= a < A_HAND + 39
        (ky == KA_TUCK_CARD_I + 2 && copt_card(S, C, g) == 438) || return a
        t = copt_int(S, g, KA_TUCK_CARD_I + 1, x, -1)
        return (t >= 0 && a - A_HAND >= t) ? a + 1 : a
    elseif A_TRAY_DECK <= a <= A_TRAY_DECK + 2 && x > 0
        cl, _, _ = fp_key_class(ky)
        cl == FPK_TRAY || return a
        id = copt_card(S, C, g); w = a - A_TRAY_DECK + 1; s = 0
        id == 0 && return a
        if id == 337
            s = w
        else
            m = 0
            for i in 1:3
                c = gi(S, g, iTRAY(i))
                c == 0 && continue
                ok = id == 85 ? has_hab(C, c, GRASSLAND) : id == 230 ? has_hab(C, c, WETLAND) :
                     id == 335 ? (cv(C, c, C_NEST) == NEST_PLATFORM || cv(C, c, C_NEST) == NEST_WILD) : id == 398 ? cv(C, c, C_FC) > 0 : true
                ok || continue
                m += 1
                m == w && (s = i)
            end
        end
        (s == 0 || gi(S, g, iTRAY(s)) == 0) && return a
        b, _, _, _ = fp_pending_base(S, g)
        b == FPK_TRAY || return A_TRAY_DECK + s - 1
        m = 0
        for i in 1:s
            gi(S, g, iTRAY(i)) != 0 && (m += 1)
        end
        return A_TRAY_DECK + m - 1
    end
    return a
end

function copt_row!(::Val{true}, S, C, W, g, o, a, b)
    if A_NUMERIC <= a <= A_NUMERIC + 9 && b != a
        xs!(W, g, X_OPT + 14, 0f0); xs!(W, g, X_OPT + 8, 1f0); xs!(W, g, X_OPT + 135, Float32(a - A_NUMERIC) / 10f0)
    elseif A_FOOD + 6 <= a <= A_FOOD + 8 && gi(S, g, F_PCK) == KA_TARGET_HAB
        h = a - (A_FOOD + 6) + 1; _, _, k, c = copt_run(S, C, g)
        w = c == 0 ? 1 : 1 + gi(S, g, iBSIDE(gi(S, g, F_PPB_P), k))
        u = clamp(cols_used(S, g, o, h), 0, 5); r = u + w <= 5
        xs!(W, g, X_OPT + 133, Float32(birds_in_hab(S, g, o, h)) / 5f0)
        xs!(W, g, X_OPT + 174, r ? Float32(egg_cost(u)) / 2f0 : 0f0); xs!(W, g, X_OPT + 175, r ? Float32(u + 1) / 5f0 : 0f0)
        xs!(W, g, X_OPT + 176, Float32(oc_gain(u)) / 4f0); xs!(W, g, X_OPT + 177, Float32(oc_gain(r ? u + w : u)) / 4f0)
        return true
    end
    return false
end

function copt_vec(A, rec)
    w = A.w; J = size(rec, 2); m = J * size(rec, 3)
    X = CuArray{Float32}(undef, AT_XW, m); F = CuArray{Float32}(undef, AT_ROWW, m)
    CID = CuArray{Int32}(undef, m); TY = similar(CID); POS = similar(CID); MEM = similar(CID)
    @cuda threads = 256 blocks = cld(m, 256) at_decode_kernel!(X, F, CID, TY, POS, MEM, rec, w["tstatic"], w["fact"], J, m)
    u = (((w["stem_card.W"] * X .+ w["stem_card.b"]) .+ at_cols(w["card_emb"], CID .+ Int32(1))) .+ at_cols(w["pow_emb"], CID .+ Int32(1))) .*
        reshape(Float32.(TY .> Int32(0)), 1, m)
    return u, POS
end
function copt_row_kernel!(R, X, co, og, act, nd, r0, nr)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        k = clamp(Int(og[r0 + i]), 1, nd); v = copt_slot(Int(act[r0 + i]))
        on = v > 0 && co[3, max(v, 1), k] == 0x03 && co[4, max(v, 1), k] == 0x00
        nm = v > 0 && co[3, max(v, 1), k] == 0x00
        for b in 1:AT_REC
            R[b, 1, i] = on ? co[b, v, k] : 0x00
        end
        X[1, i] = on ? 1f0 : 0f0
        mk = nm ? Int(co[5, v, k]) : 0
        for b in 0:4
            X[2 + b, i] = Float32((mk >> b) & 1)
        end
        X[7, i] = nm ? Float32(co[6, v, k]) / 3f0 : 0f0
        X[8, i] = nm ? Float32(Int(co[7, v, k]) | (Int(co[8, v, k]) << 8)) / 110f0 : 0f0
    end
    return nothing
end
copt_need(A, T) = (c = copt_buf(T); c === nothing && error("$(A.prefix): a card-option net needs token buffers with the card options (src/attn_play.jl dev_policy, copt_attach)"); c)
function copt_global(A, T, lo, hi)
    n = hi - lo + 1; u, pos = copt_vec(A, copt_need(A, T)[:, :, lo:hi])
    part(on) = reshape(sum(reshape(u .* reshape(Float32.(on), 1, CO_N * n), A.d, CO_N, n); dims = 2), A.d, n)
    return A.w["copt_glob.W"] * part(pos .== Int32(0)) .+ A.w["copt_kept.W"] * part(pos .== Int32(1))
end
function copt_marks(A, cards, hcard, Sc, n)
    b10 = reshape(cards[10, :, :], 1, Sc * n); bit(q) = Float32.((b10 .>> q) .& 0x01)
    b5 = bit(5); b6 = bit(6)
    g = reshape(sum(reshape(hcard .* max.(b5, b6), A.d, Sc, n); dims = 2), A.d, n)
    return A.w["copt_run_flag.W"] * vcat(b5, b6, bit(7)), A.w["copt_run_proj.W"] * g
end
function copt_rows(A, T, nd, r0, nr)
    co = copt_need(A, T)
    R = CuArray{UInt8}(undef, AT_REC, 1, nr); X = CuArray{Float32}(undef, CO_F, nr)
    @cuda threads = 256 blocks = cld(nr, 256) copt_row_kernel!(R, X, co, T.og, T.act, nd, r0, nr)
    return A.w["copt_link.W"] * copt_vec(A, R)[1], A.w["copt_num.W"] * X
end
