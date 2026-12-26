const PL_REC = 4
const PL_IN = 12
const PL_CAP = 8
const PL_ACT = 1; const PL_COND = 2; const PL_NOTPOSS = 3

pl_attach(T, G::Integer) = merge(T, (pl = CUDA.zeros(UInt8, PL_REC, AT_SCMAX, G),
                                     ss = GS(CUDA.zeros(Int16, G, NF), CUDA.zeros(UInt64, G, NU))))

@inline pl_from_deck(c) = c == 477 || c == 546
@inline function pl_ty_args(c)
    (c == 168 || c == 243 || c == 262 || c == 289) && return (true, 0, 0, 0)
    c == 295 && return (true, 0, 0, 1)
    c == 308 && return (true, GRASSLAND, 0, 5)
    pl_from_deck(c) && return (true, 0, PB_FREE, 5)
    return (false, 0, 0, 0)
end
@inline function pl_white_args(c)
    (c == 100 || c == 202 || c == 211 || c == 236 || c == 128 || c == 221) && return (1, FOREST, 0, 0)
    (c == 102 || c == 170 || c == 216) && return (1, GRASSLAND, 0, 0)
    (c == 132 || c == 135 || c == 88) && return (1, WETLAND, 0, 0)
    c == 270 && return (1, WETLAND, 0, 1)
    c == 288 && return (1, GRASSLAND, 0, 1)
    c == 294 && return (1, FOREST, 0, 1)
    c == 153 && return (2, 0, 0, 0)
    c == 430 && return (3, FOREST, FD_INV, 0)
    c == 437 && return (3, GRASSLAND, FD_SEED, 0)
    (c == 474 || c == 557) && return (2, 0, 0, 0)
    (c == 539 || c == 580) && return (1, FOREST, 0, 0)
    c == 473 && return (4, 0, 0, 0)
    return (0, 0, 0, 0)
end
@inline function pl_white_ok(S, C, g, p, c, t, kind, h, fd, ed)
    kind == 1 && return pb_card_ok(S, C, g, p, t, h, fd, ed)
    kind == 3 && return pb_card_ok(S, C, g, p, t, h, fd, 0) || pb_card_ok(S, C, g, p, t, h, 0, 1)
    for hh in 1:3
        (has_hab(C, c, hh) && pb_card_ok(S, C, g, p, t, hh, 0, 0)) && return true
    end
    return false
end
@inline function pl_forest_eggs(S, g, p)
    fe = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == FOREST && (fe += gi(S, g, iBEGG(p, k)))
    end
    return fe
end
@inline pl_ty_cond(S, g, p, c) = (c == 168 || c == 243 || c == 262) ? count_ones(gi(S, g, iAU(p)) & 15) >= 4 :
                                 c == 308 ? pl_forest_eggs(S, g, p) >= 2 : true
function pl_fan_cond(S, C, g, p, c)
    if c == 453
        for col in 0:4
            (bird_in_column(S, C, g, p, FOREST, col) > 0 && bird_in_column(S, C, g, p, GRASSLAND, col) > 0 && bird_in_column(S, C, g, p, WETLAND, col) > 0) && return true
        end
        return false
    elseif c == 507
        n = 0
        for f in 1:6
            gi(S, g, iFOOD(p, f)) > 0 && (n += 1)
        end
        return n == 5
    elseif c == 503
        m = 0
        for k in 1:gi(S, g, iNB(p))
            gi(S, g, iBEGG(p, k)) >= 2 && (m |= 1 << (gi(S, g, iBHAB(p, k)) - 1))
        end
        return m == 7
    elseif c == 489 || c == 508
        kc = 0
        for k in 1:gi(S, g, iNB(p))
            gi(S, g, iBCARD(p, k)) == c && (kc = k)
        end
        kc == 0 && return true
        c == 489 && return gi(S, g, iBCF(p, kc, 2)) < 2
        for k in 1:gi(S, g, iNB(p))
            (gi(S, g, iBHAB(p, k)) == gi(S, g, iBHAB(p, kc)) && cv(C, gi(S, g, iBCARD(p, k)), C_PRED) == 1) && return true
        end
        return false
    end
    return true
end
@inline function pl_cond(S, C, g, p, c)
    (c == 168 || c == 243 || c == 262 || c == 365 || c == 392) && return count_ones(gi(S, g, iAU(p))) >= 4
    if c == 29 || c == 160
        has = 0; egg = 0
        for k in 1:gi(S, g, iNB(p))
            b = 1 << (gi(S, g, iBHAB(p, k)) - 1); has |= b
            gi(S, g, iBEGG(p, k)) > 0 && (egg |= b)
        end
        return (has & ~egg) != 0
    end
    c == 308 && return pl_forest_eggs(S, g, p) >= 2
    FANPACKS && return pl_fan_cond(S, C, g, p, c)
    return true
end
@inline function pl_snap(S, g, p)
    f = 0
    for x in 1:6
        f += gi(S, g, iFOOD(p, x))
    end
    e = 0; c = 0; t = 0; l = 0; d = 0; nb = gi(S, g, iNB(p))
    for k in 1:nb
        e += gi(S, g, iBEGG(p, k)); t += gi(S, g, iBTUCK(p, k)); d += gi(S, g, iBDBL(p, k))
        l += (8 * gi(S, g, iBHAB(p, k)) + gi(S, g, iBCOL(p, k)) + 1) * k
        for x in 1:6
            c += gi(S, g, iBCF(p, k, x))
        end
    end
    FANPACKS && (d += 100 * gi(S, g, F_FAN_WAG) + 1000 * ((gi(S, g, iFTILE(1)) > 0) + (gi(S, g, iFTILE(2)) > 0) + (gi(S, g, iFTILE(3)) > 0) + (gi(S, g, iFTILE(4)) > 0)))
    return (f, e, gi(S, g, iHLEN(p)), c, t, nb, gi(S, g, iBONLEN(p)), l, d)
end

@noinline function pl_dry(S, SS, C, g, p, kb)
    @inbounds for f in 1:NF
        SS.I[g, f] = S.I[g, f]
    end
    @inbounds for w in 1:NU
        SS.U[g, w] = S.U[g, w]
    end
    c = gi(S, g, iBCARD(p, kb))
    si!(SS, g, F_PHASE, cv(C, c, C_COLOR) == COL_YELLOW ? PH_END_GAME : PH_END_ROUND)
    si!(SS, g, F_EPP, p); si!(SS, g, F_EPB, 0); si!(SS, g, F_ACTIVATED, 0)
    clear_pending_power!(SS, g)
    si!(SS, g, F_EV_N, 0); si!(SS, g, F_VOL, 0); si!(SS, g, F_ERR, 0)
    gi(SS, g, F_DICE_N) == 0 && roll_all!(SS, g)
    cond = pl_cond(SS, C, g, p, c)
    s0 = pl_snap(SS, g, p); u0 = @inbounds SS.U[g, U_RNG]
    r = execute_power!(SS, C, g, p, kb, false, 0)
    r == R_CHOICE && return PL_ACT
    (pl_snap(SS, g, p) != s0 || @inbounds(SS.U[g, U_RNG]) != u0) && return PL_ACT
    (r == R_NOTTRIG || !cond) && return PL_COND
    return PL_NOTPOSS
end

@inline function pl_bird(S, SS, C, g, p, kb)
    c = gi(S, g, iBCARD(p, kb))
    b1 = UInt8(1) << (pl_dry(S, SS, C, g, p, kb) - 1)
    fam, h, fd, ed = pl_ty_args(c)
    n = 0; hm = UInt32(0)
    if fam
        b1 |= 0x08
        pl_ty_cond(S, g, p, c) && (b1 |= 0x10)
        if pl_from_deck(c)
            (cols_used(S, g, p, 1) < 5 || cols_used(S, g, p, 2) < 5 || cols_used(S, g, p, 3) < 5) && (b1 |= 0x20)
            return b1, 0x00, hm
        end
        for i in 1:min(gi(S, g, iHLEN(p)), 40)
            if pb_card_ok(S, C, g, p, gi(S, g, iHAND(p, i)), h, fd, ed)
                n += 1; i <= 32 && (hm |= UInt32(1) << (i - 1))
            end
        end
        n > 0 && (b1 |= 0x20)
    end
    return b1, UInt8(min(n, PL_CAP)), hm
end
@inline function pl_white(S, C, g, p, i)
    c = gi(S, g, iHAND(p, i))
    kind, h, fd, ed = pl_white_args(c)
    kind == 0 && return 0x00, 0x00, UInt32(0)
    n = 0; wm = UInt32(0)
    if kind == 4
        for t in 1:3
            x = gi(S, g, iTRAY(t))
            (x != 0 && pb_card_ok(S, C, g, p, x, 0, 0, 0)) && (n += 1)
        end
        return (n > 0 ? 0x03 : 0x01), n % UInt8, wm
    end
    for t in 1:min(gi(S, g, iHLEN(p)), 40)
        t == i && continue
        if pl_white_ok(S, C, g, p, c, gi(S, g, iHAND(p, t)), kind, h, fd, ed)
            n += 1; t <= 32 && (wm |= UInt32(1) << (t - 1))
        end
    end
    return 0x01 | (n > 0 ? 0x02 : 0x00), UInt8(min(n, PL_CAP)), wm
end
@inline function pl_spent(S, C, g, p, kb)
    ph = gi(S, g, F_PHASE); col = cv(C, gi(S, g, iBCARD(p, kb)), C_COLOR)
    ((ph == PH_END_ROUND && col == COL_TEAL) || (ph == PH_END_GAME && col == COL_YELLOW)) || return false
    return gi(S, g, F_EPP) == p && (gi(S, g, F_ACTIVATED) >> (kb - 1)) & 1 == 1
end

function pl_put!(S, C, PLB::AbstractArray, SS, g, k, p)
    @inbounds for j in 1:AT_SCMAX, i in 1:PL_REC
        PLB[i, j, k] = 0x00
    end
    gi(S, g, F_PHASE) == PH_SETUP && return nothing
    nbp = gi(S, g, iNB(p)); nbo = gi(S, g, iNB(opp(p))); nh = min(gi(S, g, iHLEN(p)), AT_MAXHAND)
    hm = UInt32(0); wm = UInt32(0)
    for kb in 1:nbp
        c = gi(S, g, iBCARD(p, kb)); col = cv(C, c, C_COLOR)
        ((col == COL_TEAL || col == COL_YELLOW) && cv(C, c, C_POW) == 1 && !pl_spent(S, C, g, p, kb)) || continue
        b1, b2, m = pl_bird(S, SS, C, g, p, kb)
        hm |= m
        @inbounds PLB[1, kb, k] = b1; @inbounds PLB[2, kb, k] = b2
    end
    for i in 1:nh
        b3, b4, m = pl_white(S, C, g, p, i)
        b3 == 0x00 && continue
        wm |= m
        j = nbp + nbo + i
        @inbounds PLB[3, j, k] = b3; @inbounds PLB[4, j, k] = b4
    end
    for i in 1:nh
        j = nbp + nbo + i
        (hm >> (i - 1)) & 1 == 1 && (@inbounds PLB[3, j, k] |= 0x04)
        (wm >> (i - 1)) & 1 == 1 && (@inbounds PLB[3, j, k] |= 0x08)
    end
    return nothing
end

function pl_decode(pl)
    b(r, q) = Float32.((pl[r:r, :] .>> q) .& 0x01)
    return vcat(b(1, 0), b(1, 1), b(1, 2), b(1, 3), b(1, 4), b(1, 5), Float32.(pl[2:2, :]) ./ 4f0,
                b(3, 0), b(3, 1), b(3, 2), b(3, 3), Float32.(pl[4:4, :]) ./ 4f0)
end
