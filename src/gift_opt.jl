const GF_S = 1 + 2 * BOARD_CAP + AT_MAXHAND
const GF_REC = 3
const GF_IN = 14
const GK_EGG = 1; const GK_FOOD = 2; const GK_NECT = 3; const GK_CARD = 4; const GK_BONUS = 5; const GK_TUCK = 6; const GK_CACHE = 7
const GT_ANY = 1; const GT_BOWL = 2; const GT_CAVITY = 3; const GT_GROUND = 4
const GT_ROOM = 5; const GT_ROOM_SRC = 6; const GT_ROOM_TUCK = 7
const GT_TUCK = 8; const GT_DECK1 = 9; const GT_DECK2 = 10; const GT_AFTER2 = 11
const GT_FEW_WET = 12; const GT_FEW_FOR = 13; const GT_POOL3 = 14
const GT_ROLL = 15; const GT_EMU = 16; const GT_DUCK = 17; const GT_MANDARIN = 18; const GT_NECTAR = 19
const GT_AVADAVAT = 20; const GT_TRAGOPAN = 21
const GT_WET_EGG = 22; const GT_SHRIKE = 23; const GT_HORNBILL = 24; const GT_HAND = 25; const GT_CRANE = 26; const GT_DOVE = 27; const GT_RES2 = 28
const GT_IBIS = 29
const GT_FAN = 100

@inline function gift_spec(c)
    c == 159 && return (GT_BOWL, 1, GK_EGG, 1, 0, 0)
    c == 188 && return (GT_CAVITY, 1, GK_EGG, 1, 0, 0)
    c == 240 && return (GT_GROUND, 1, GK_EGG, 1, 0, 0)
    c == 277 && return (GT_ROOM_SRC, 1, GK_EGG, 1, 0, 0)
    c == 317 && return (GT_ROOM_TUCK, 1, GK_EGG, 1, 0, 0)
    c == 326 && return (GT_ROOM, 1, GK_EGG, 1, 0, 0)
    c == 389 && return (GT_ROOM, 2, GK_EGG, 2, 0, 0)
    (c == 399 || c == 422) && return (GT_ROOM, 1, GK_EGG, 2, 0, 0)
    c == 447 && return (GT_DOVE, 1, GK_EGG, 1, 1, 0)
    (c == 21 || c == 36 || c == 105 || c == 182 || c == 194 || c == 220 || c == 46 || c == 90 || c == 281 || c == 285 || c == 334 || c == 312 ||
     c == 400) && return (GT_ANY, 1, GK_FOOD, 2, 0, 0)
    (c == 284 || c == 305 || c == 340) && return (GT_ANY, 1, GK_NECT, 2, 0, 0)
    (c == 15 || c == 212) && return (GT_ANY, 1, GK_FOOD, 2, 0, 0)
    c == 146 && return (GT_FEW_FOR, 1, GK_FOOD, 2, 0, 0)
    c == 309 && return (GT_TUCK, 1, GK_FOOD, 2, 0, 0)
    c == 347 && return (GT_TUCK, 1, GK_NECT, 2, 0, 0)
    c == 333 && return (GT_NECTAR, 1, GK_NECT, 2, 0, 0)
    c == 275 && return (GT_ANY, 1, GK_FOOD, 2, 0, 1)
    c == 287 && return (GT_ROLL, 1, GK_FOOD, 3, 0, 1)
    c == 286 && return (GT_EMU, 1, GK_FOOD, 2, 0, 0)
    c == 410 && return (GT_ANY, 1, GK_FOOD, 1, 0, 0)
    c == 304 && return (GT_WET_EGG, 1, GK_FOOD, 1, 1, 0)
    (c == 421 || c == 435) && return (GT_HAND, 1, GK_FOOD, 1, 1, 0)
    (c == 61 || c == 181 || c == 191 || c == 227 || c == 253 || c == 265) && return (GT_DECK1, 1, GK_CARD, 2, 0, 0)
    (c == 406 || c == 414) && return (GT_DECK1, 1, GK_CARD, 2, 0, 1)
    c == 403 && return (GT_DECK2, 2, GK_CARD, 2, 0, 0)
    c == 217 && return (GT_AFTER2, 1, GK_CARD, 2, 0, 0)
    (c == 4 || c == 86) && return (GT_FEW_WET, 1, GK_CARD, 2, 0, 0)
    c == 9 && return (GT_POOL3, 1, GK_CARD, 2, 0, 0)
    (c == 290 || c == 324) && return (GT_DUCK, 1, GK_CARD, 2, 0, 0)
    c == 409 && return (GT_MANDARIN, 1, GK_CARD, 2, 0, 0)
    c == 416 && return (GT_AVADAVAT, 1, GK_CARD, 2, 0, 0)
    c == 428 && return (GT_TRAGOPAN, 1, GK_CARD, 2, 0, 0)
    c == 427 && return (GT_CRANE, 1, GK_CARD, 1, 1, 0)
    c == 402 && return (GT_IBIS, 1, GK_FOOD, 2, 0, 0)
    c == 369 && return (GT_SHRIKE, 1, GK_CACHE, 1, 1, 0)
    c == 394 && return (GT_HORNBILL, 1, GK_TUCK, 1, 1, 0)
    (c == 377 || c == 432) && return (GT_RES2, 1, GK_BONUS, 1, 1, 0)
    c < FAN_ID0 && return (0, 0, 0, 0, 0, 0)
    c == 454 && return (GT_FAN + 1, 1, GK_FOOD, 2, 0, 0)
    c == 463 && return (GT_FAN + 2, 1, GK_FOOD, 2, 0, 0)
    c == 468 && return (GT_ANY, 1, GK_FOOD, 2, 0, 0)
    c == 476 && return (GT_FAN + 3, 1, GK_EGG, 2, 0, 0)
    c == 478 && return (GT_FAN + 4, 1, GK_BONUS, 2, 0, 0)
    (c == 493 || c == 568) && return (GT_FAN + 4, 1, GK_BONUS, 1, 0, 0)
    c == 587 && return (GT_FAN + 4, 1, GK_BONUS, 0, 0, 1)
    c == 509 && return (GT_FAN + 5, 2, GK_EGG, 1, 1, 0)
    c == 521 && return (GT_FAN + 6, 1, GK_FOOD, 1, 1, 0)
    c == 523 && return (GT_FAN + 7, 1, GK_BONUS, 0, 1, 0)
    c == 528 && return (GT_FAN + 8, 1, GK_BONUS, 2, 0, 0)
    c == 544 && return (GT_FAN + 9, 1, GK_CARD, 2, 0, 0)
    c == 548 && return (GT_FAN + 10, 15, GK_EGG, 1, 0, 0)
    c == 561 && return (GT_FAN + 11, 15, GK_EGG, 1, 0, 0)
    c == 553 && return (GT_TUCK, 1, GK_FOOD, 2, 0, 0)
    c == 564 && return (GT_FAN + 12, 1, GK_FOOD, 2, 0, 0)
    c == 575 && return (GT_FAN + 13, 1, GK_TUCK, 1, 1, 0)
    c == 584 && return (GT_GROUND, 1, GK_EGG, 2, 0, 0)
    c == 593 && return (GT_ANY, 1, GK_FOOD, 1, 0, 1)
    c == 594 && return (GT_DECK1, 1, GK_CARD, 2, 0, 0)
    return (0, 0, 0, 0, 0, 0)
end

function gift_nest(S, C, g, q, nest)
    n = 0
    for j in 1:n_birds(S, g, q)
        nest_ok(S, C, g, q, j, nest) && (n += 1)
    end
    return n
end
function gift_room(S, C, g, q, one::Bool)
    n = 0; b = 0
    for j in 1:n_birds(S, g, q)
        r = max(cv(C, bird_card(S, g, q, j), C_EGGLIM) - gi(S, g, iBEGG(q, j)), 0)
        n += r; b = max(b, r)
    end
    return one ? b : n
end
if FANPACKS
"""Test GT_FAN + 1 .. of a fan card: (amount of the table's kind, eggs, bird cards, not certain) he gets now."""
function gift_fan(S, C, g, p, q, k, t, n)
    da = cards_available(S, g); w = t - GT_FAN
    room = k > 0 ? egg_room(S, C, g, p, k) : true
    if w == 1
        return ((oc_avail_mask(S, C, g, p) != 0 && room) ? 1 : 0, 0, 0, 0)
    elseif w == 2
        return (1, oc_any_cap(S, C, g, q) ? 1 : 0, da > 1 ? 1 : 0, 0)
    elseif w == 3
        e = (oc_any_cap(S, C, g, p) && oc_any_cap(S, C, g, q)) ? 1 : 0
        d = da > 1 ? 1 : 0
        return (e, 0, d, (oc_any_cap(S, C, g, p) && da > 0) ? 1 : 0)
    elseif w == 4
        return (bonus_available(S, g) > 1 ? 1 : 0, 0, 0, 0)
    elseif w == 5
        return (oc_avail_mask(S, C, g, q, MD_ANY) != 0 ? min(n, gift_room(S, C, g, q, true)) : 0, 0, 0, 0)
    elseif w == 6
        return (any_eggs(S, g, q) ? 1 : 0, 0, 0, 0)
    elseif w == 7
        return (gi(S, g, iBONLEN(p)) + bonus_available(S, g) > 0 ? 1 : 0, 0, 0, 0)
    elseif w == 8
        return ((gi(S, g, iBONLEN(p)) > 0 && (bonus_available(S, g) > 0 || room)) ? 1 : 0, 0, 0, 0)
    elseif w == 9
        return (gi(S, g, F_DISC_N) > 1 ? 1 : 0, 0, 0, 0)
    elseif w == 10 || w == 11
        return (min(n, gift_nest(S, C, g, q, w == 10 ? NEST_BOWL : NEST_GROUND)), 0, 0, 0)
    elseif w == 12
        return ((food_avail(S, C, g, p, FD_FISH) > 0 && (da > 0 || room)) ? 1 : 0, 0, 0, 0)
    elseif w == 13
        return (fus_can_wet_tuck(S, g, q) ? 1 : 0, 0, 0, 0)
    end
    return (0, 0, 0, 0)
end
else
gift_fan(S, C, g, p, q, k, t, n) = (0, 0, 0, 0)
end

@inline gift_return(c) = c == 38 || c == 84 || c == 112 || c == 163 || c == 197 || c == 383
function gift_now(S, C, g, p, k, c)
    gift_return(c) && return 65536
    t, n, kd, rf, py, un = gift_spec(c)
    t == 0 && return 0
    q = opp(p); da = cards_available(S, g); hp = hand_len(S, g, p)
    m = 0; e = 0; f = 0; d = 0; h = 0
    if t == GT_ANY
        m = n
    elseif t == GT_BOWL
        m = min(n, gift_nest(S, C, g, q, NEST_BOWL))
    elseif t == GT_CAVITY
        m = min(n, gift_nest(S, C, g, q, NEST_CAVITY))
    elseif t == GT_GROUND
        m = min(n, gift_nest(S, C, g, q, NEST_GROUND))
    elseif t == GT_ROOM
        m = min(n, gift_room(S, C, g, q, false))
    elseif t == GT_ROOM_SRC
        m = any_source(S, g) ? min(n, gift_room(S, C, g, q, false)) : 0
    elseif t == GT_ROOM_TUCK
        m = hp > 0 ? min(n, gift_room(S, C, g, q, false)) : 0
    elseif t == GT_TUCK
        m = hp > 0 ? n : 0
    elseif t == GT_DECK1
        m = min(n, max(da - 1, 0))
    elseif t == GT_DECK2
        m = min(n, max(da - 2, 0))
    elseif t == GT_AFTER2
        m = da > 0 ? n : 0
        da <= 2 && (un = 1)
    elseif t == GT_FEW_WET
        a = birds_in_hab(S, g, p, WETLAND); b = birds_in_hab(S, g, q, WETLAND)
        m = (b <= a && n_sources(S, g) > (a == b ? 1 : 0)) ? n : 0
    elseif t == GT_FEW_FOR
        m = birds_in_hab(S, g, q, FOREST) <= birds_in_hab(S, g, p, FOREST) ? n : 0
    elseif t == GT_POOL3
        m = n_sources(S, g) >= 3 ? n : 0
    elseif t == GT_ROLL
        m = da > 0 ? n : 0
    elseif t == GT_EMU
        x = count_ones(dice_with_food(S, g, FD_SEED)); m = x - div(x + 1, 2)
        if gi(S, g, F_DICE_N) == 0 || feeder_can_reset(S, g)
            un = 1; m = max(m, 1)
        end
    elseif t == GT_DUCK
        m = da > 1 ? n : 0
    elseif t == GT_MANDARIN
        m = da > 2 ? n : 0
    elseif t == GT_NECTAR
        m = food_avail(S, C, g, p, NECTAR) > 0 ? n : 0
    elseif t == GT_AVADAVAT
        m = (hp > 0 && any_source(S, g)) ? n : 0
    elseif t == GT_TRAGOPAN
        m = (hp > 0 && k > 0 && egg_room(S, C, g, p, k)) ? n : 0
    elseif t == GT_WET_EGG
        for j in 1:n_birds(S, g, q)
            (gi(S, g, iBHAB(q, j)) == WETLAND && gi(S, g, iBEGG(q, j)) > 0) && (m = n)
        end
    elseif t == GT_SHRIKE
        m = cache_targets(S, C, g, q, FD_INV, GRASSLAND, MD_ANY) != 0 ? n : 0
    elseif t == GT_HORNBILL
        m = (birds_in_hab(S, g, q, FOREST) > 0 && hand_len(S, g, q) > 0) ? n : 0
        h = cache_targets(S, C, g, q, FD_FRUIT, FOREST, MD_ANY) != 0 ? 1 : 0
    elseif t == GT_HAND
        m = hand_len(S, g, q) > 0 ? n : 0
    elseif t == GT_CRANE
        m = (da > 0 && any_eggs(S, g, q)) ? n : 0
        (da == 1 && any_eggs(S, g, p)) && (un = 1)
    elseif t == GT_DOVE
        m = (food_avail(S, C, g, q, FD_SEED, 0, MD_ANY) > 0 && gift_room(S, C, g, q, false) > 0) ? n : 0
    elseif t == GT_RES2
        m = (total_food_avail(S, C, g, q, MD_ANY) + total_eggs(S, g, q) + hand_len(S, g, q) >= 2 && bonus_available(S, g) > 1) ? n : 0
    elseif t == GT_IBIS
        m = n; d = da > 1 ? 1 : 0
    else
        m, e, d, u = gift_fan(S, C, g, p, q, k, t, n)
        u > 0 && (un = 1)
    end
    kd == GK_EGG && (e += m)
    (kd == GK_FOOD || kd == GK_NECT) && (f += m)
    kd == GK_CARD && (d += m)
    b1 = min(e, 7) | (min(f, 3) << 3) | (min(d, 3) << 5) | ((kd == GK_NECT && m > 0) ? 128 : 0)
    b2 = (kd == GK_BONUS && m > 0 ? 1 : 0) | (kd == GK_TUCK && m > 0 ? 2 : 0) | (((kd == GK_CACHE && m > 0) || h > 0) ? 4 : 0)
    (b1 | b2) == 0 && return 256 * 16
    b2 |= 8
    (rf == 1 || (rf == 2 && OPTIONAL_OTHER) || (rf == 3 && GALAH_CHOICE)) && (b2 |= 32)
    un > 0 && (b2 |= 64)
    py > 0 && (b2 |= 128)
    return b1 + 256 * b2
end

@inline gift_key(ky) = ky == K_USE_POWER || ky == K_ACTIVATE_COOP || ky == KE_ACTIVATE_COOP || ky == KA_ACTIVATE_COOP || ky == K_ACTIVATE_POWER ||
    ky == K_USE_RESET || ky == K_START_PLAYER || ky == K_FOOD_CHOICE || ky == KE_FOOD_TYPE || ky == KO_USE_POWER_SINGLE || ky == KO_GIVE_NECTAR ||
    ky == KO_GIVE_RODENT || ky == KO_TUCK_CARD || ky == K_CARD_TO_TUCK || ky == KA_GIVE_CARD || ky == KA_CARD_TO_GIVE || ky == KF_GIVE_FOOD ||
    ky == KF_GIVE_BONUS || ky == KF_EGG_OR_CARD || ky == KF_MAY_RESET ||
    ky == KE_ACTIVATE_STEAL || ky == KE_USE_STEAL || ky == KE_STEAL_FOOD || ky == KA_ACTIVATE_STEAL
function gift_ask(S, C, g, p)
    ky = gi(S, g, F_PCK)
    (gift_key(ky) && gi(S, g, F_PPB_P) == p) || return 0
    w = gi(S, g, F_PCP)
    (w == 0 || w == p) || return 0
    _, _, k, c = fan_walk(S, C, g)
    (c > 0 && 1 <= k <= gi(S, g, iNB(p))) || return 0
    (c == 409 && ky == KA_GIVE_CARD) && return 0
    v = gift_now(S, C, g, p, k, c)
    return (ky == KO_GIVE_RODENT && v > 0) ? v & ~(256 * 64) : v
end

gift_host(G::Integer) = zeros(UInt8, GF_REC, GF_S, G)
gift_attach(T, G::Integer) = merge(T, (gf = CuArray(gift_host(G)),))
@inline function gift_set!(GB, s, k, v)
    @inbounds GB[1, s, k] = (v & 255) % UInt8
    @inbounds GB[2, s, k] = ((v >> 8) & 255) % UInt8
    @inbounds GB[3, s, k] = ((v >> 16) & 255) % UInt8
    return nothing
end
function gift_copier(S, C, g, p, j, kw, brown::Bool)
    c = gi(S, g, iBCARD(opp(p), j)); col = cv(C, c, C_COLOR)
    cv(C, c, C_POW) == 1 || return 0
    (col == COL_WHITE && c != 424) && return kw
    (brown && col == COL_BROWN && !is_copy_power_id(c)) || return 0
    h = gi(S, g, iBHAB(opp(p), j))
    for k in 1:gi(S, g, iNB(p))
        x = gi(S, g, iBCARD(p, k))
        (cv(C, x, C_POW) == 1 && (((x == 348 || x == 350) && h == FOREST) || (x == 372 && h == GRASSLAND))) && return k
    end
    return 0
end
function gift_parrot(S, C, g, p)
    (gi(S, g, F_PCK) == K_COPY_BIRD && gi(S, g, F_PPB_P) == p) || return 0
    _, _, k, c = fan_walk(S, C, g)
    return (c == 424 && 1 <= k <= gi(S, g, iNB(p))) ? k : 0
end
function gift_put!(S, C, GB::AbstractArray, g, k, p)
    @inbounds for s in 1:GF_S, i in 1:GF_REC
        GB[i, s, k] = 0x00
    end
    ph = gi(S, g, F_PHASE)
    ph == PH_SETUP && return nothing
    gift_set!(GB, 1, k, gift_ask(S, C, g, p))
    nbp = gi(S, g, iNB(p)); nbo = gi(S, g, iNB(opp(p)))
    for kb in 1:nbp
        c = gi(S, g, iBCARD(p, kb)); col = cv(C, c, C_COLOR)
        cv(C, c, C_POW) == 1 || continue
        on = (col == COL_BROWN && ph != PH_END_ROUND && ph != PH_END_GAME) || (col == COL_TEAL && ph != PH_END_GAME && !pl_spent(S, C, g, p, kb))
        on && gift_set!(GB, 1 + kb, k, gift_now(S, C, g, p, kb, c))
    end
    kw = gift_parrot(S, C, g, p); brown = ph != PH_END_ROUND && ph != PH_END_GAME
    for j in 1:nbo
        kc = gift_copier(S, C, g, p, j, kw, brown)
        kc > 0 && gift_set!(GB, 1 + nbp + j, k, gift_now(S, C, g, p, kc, gi(S, g, iBCARD(opp(p), j))) | 131072)
    end
    for i in 1:min(gi(S, g, iHLEN(p)), AT_MAXHAND)
        c = gi(S, g, iHAND(p, i))
        (cv(C, c, C_COLOR) == COL_WHITE && cv(C, c, C_POW) == 1) && gift_set!(GB, 1 + nbp + nbo + i, k, gift_now(S, C, g, p, 0, c))
    end
    return nothing
end

function gift_decode(r)
    a = r[1:1, :]; b = r[2:2, :]; c = r[3:3, :]
    bit(q) = Float32.((b .>> q) .& 0x01)
    return vcat(Float32.(a .& 0x07) ./ 2f0, Float32.((a .>> 3) .& 0x03) ./ 2f0, Float32.(a .>> 7), Float32.((a .>> 5) .& 0x03) ./ 2f0,
                bit(0), bit(1), bit(2), bit(3), bit(4), bit(5), bit(6), bit(7), Float32.(c .& 0x01), Float32.((c .>> 1) .& 0x01))
end
gift_need(A, T) = (b = gift_buf(T); b === nothing && error("$(A.prefix): a gift-light net needs token buffers with the gift records (src/attn_play.jl dev_policy, gift_attach)"); b)
function gift_cards(A, T, Sc, lo, hi)
    gb = gift_need(A, T); n = hi - lo + 1; m = min(Sc, GF_S - 1)
    b = gb[:, 2:1 + m, lo:hi]
    Sc > m && (b = hcat(b, CUDA.zeros(UInt8, GF_REC, Sc - m, n)))
    return A.w["gf_card.W"] * gift_decode(reshape(b, GF_REC, Sc * n))
end
gift_global(A, T, lo, hi) = A.w["gf_glob.W"] * gift_decode(gift_need(A, T)[:, 1, lo:hi])
