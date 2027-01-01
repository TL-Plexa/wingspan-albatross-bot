const VF_REC = 16; const VF_DEC = 80; const VF_BOFF = 16; const VF_BREC = 8
const VF_C = 24; const VF_R = 28; const VF_B = 10; const VF_G = 2
const VF_LAYERS = (("vf_card", VF_C), ("vf_row", VF_R), ("vf_bon", VF_B), ("vf_glob", VF_G))
const VT_N = 401

function val_share_table(C)
    V = zeros(UInt8, VT_N, 3, 4)
    for h in 1:3
        ids = [c for c in 1:size(C, 1) if C[c, C_HAB] != 0 && has_hab(C, c, h)]
        isempty(ids) && continue
        for v in 0:VT_N - 1
            n = (count(c -> C[c, C_WILDWING] == 1 || C[c, C_WING] >= v, ids), count(c -> C[c, C_WILDWING] == 1 || C[c, C_WING] <= v, ids),
                 count(c -> C[c, C_VP] > v, ids), count(c -> C[c, C_VP] < v, ids))
            for q in 1:4
                V[v + 1, h, q] = round(UInt8, 100 * n[q] / length(ids))
            end
        end
    end
    return V
end
val_host(G::Integer, C) = (vfc = zeros(UInt8, VF_REC, AT_SCMAX, G), vfd = zeros(UInt8, VF_DEC, G), vft = val_share_table(C), vfr = zeros(Int32, 1))
val_attach(T, G::Integer, C) = merge(T, map(CuArray, val_host(G, C)))
@generated function val_bufs(T::NamedTuple{N}) where {N}
    return (:vfc in N) ? :((T.vfc, T.vfd)) : :((nothing, nothing))
end

function val_food(S, C, g, p, fc, cr)
    ch = CACHE_PAY_CHOICE; jk = FANPACKS ? play_jokers(S, C, g, p) : 0
    ds = 0; u = 0; lc = 0; r = 0; rp = 0; listed = false; hit = false; bare = false; zero_ = false
    for f in 1:5
        nd = f == 1 ? fc[1] : f == 2 ? fc[2] : f == 3 ? fc[3] : f == 4 ? fc[4] : max(0, fc[5] - cr)
        s = gi(S, g, iFOOD(p, f)); c = food_avail(S, C, g, p, f, 0, MD_PLAY) - s
        if fc[8] == 1
            if nd > 0
                listed = true
                s > 0 && (hit = true)
                s == 0 && (bare = true)
                (c > 0 && (ch || s == 0)) && (zero_ = true)
            end
            nd = 0
        end
        d = min(nd, s + c); x = ch ? max(0, d - c) : min(d, s)
        u += nd - d; ds += x; lc += c - (d - x)
        (c > 0 && !ch) && (r += s - x)
        c == 0 && (rp += x)
    end
    s6 = gi(S, g, iFOOD(p, NECTAR))
    if fc[8] == 1
        listed || return 0
        (zero_ || (jk > 0 && (ch || bare))) && return 0
        (hit || s6 > 0) && return 1
        return 2 - clamp(min(lc, 2 - r), 0, 2)
    end
    x = min(fc[6], s6); un = fc[6] - x; u += un; ds += x; rp += x; s6 -= x
    e = min(jk, u - un); u -= e; lc += jk - e
    nn = min(s6, u)
    q = 2 * (u - nn) + fc[7]
    best = ds + nn + q - max(0, min(lc, q - r))
    for i in 1:min(nn + rp, 16)
        best = min(best, ds + nn - i + q + 2i - max(0, min(lc, q + 2i - r)))
    end
    return best
end

@inline val_bhab(b) = b <= 36 ? b - 33 : b - 36
function val_pack(S, C, g, p, h, wing)
    a = 0; occ = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h || continue
        q = run_position(S, g, p, k, h)
        (1 <= q <= 5) || continue
        c = gi(S, g, iBCARD(p, k)); sh = 10 * (q - 1)
        x = wing ? (cv(C, c, C_WING) & 511) | (cv(C, c, C_WILDWING) == 1 ? 512 : 0) : cv(C, c, C_VP) & 511
        a = (a & ~(1023 << sh)) | (x << sh); occ |= 1 << (q - 1)
    end
    return a, occ
end
@inline function val_pair(x, y, up, wing)
    (wing && ((x | y) & 512) != 0) && return true
    v = x & 511; w = y & 511
    return wing ? (up ? w >= v : w <= v) : (up ? w > v : w < v)
end
function val_end(a, occ, e, up, wing)
    n = 1
    for _ in 1:4
        q = e - n
        (q >= 1 && (occ >> (q - 1)) & 1 == 1 && val_pair((a >> (10 * (q - 1))) & 1023, (a >> (10 * q)) & 1023, up, wing)) || break
        n += 1
    end
    return n
end
function val_tail(S, C, g, p, h, wing)
    a, occ = val_pack(S, C, g, p, h, wing); ns = 0
    for k in 1:gi(S, g, iNB(p))
        gi(S, g, iBHAB(p, k)) == h && (ns += gi(S, g, iBSIDE(p, k)))
    end
    cu = cols_used(S, g, p, h); fr = max(0, 5 - cu); e = 0
    for q in 1:5
        (occ >> (q - 1)) & 1 == 1 && (e = q)
    end
    (e == 0 || cu + 1 - ns != e + 1) && return 0, 0, -1, fr
    return val_end(a, occ, e, true, wing), val_end(a, occ, e, false, wing), (a >> (10 * (e - 1))) & 1023, fr
end
function val_run(S, C, g, p, b, skip, left, hl)
    h = val_bhab(b); wing = b <= 36; la, ld, lv, fr = val_tail(S, C, g, p, h, wing)
    n = 0; up = 0; dn = 0; wl = lv >= 0 && wing && (lv & 512) != 0; m = 0
    for i in 1:hl
        i == skip && continue
        c = gi(S, g, iHAND(p, i))
        has_hab(C, c, h) || continue
        if wing
            n += 1; w = cv(C, c, C_WING)
            cv(C, c, C_WILDWING) == 1 && (wl = true)
            if lv >= 0
                w >= (lv & 511) && (up += 1)
                w <= (lv & 511) && (dn += 1)
            end
        else
            m |= 1 << (cv(C, c, C_VP) & 31)
        end
    end
    if wing
        wl && (up = n; dn = n)
    else
        n = count_ones(m)
        if lv >= 0
            up = count_ones(m >> ((lv & 31) + 1)); dn = count_ones(m & ((1 << (lv & 31)) - 1))
        end
    end
    cap = max(0, min(fr, left)); paid = longest_monotone(S, C, g, p, h, wing)
    lv < 0 && (up = 0; dn = 0)
    return min(5, max(la + min(up, cap), ld + min(dn, cap), min(n, cap), paid)), la, ld, lv, fr, paid
end
@inline function val_steps(P, b, n)
    pbv(P, b, PB_SMUL) > 0 && return pbv(P, b, PB_SMUL) * n
    n >= pbv(P, b, PB_STC) && return pbv(P, b, PB_STP)
    (pbv(P, b, PB_SMC) > 0 && n >= pbv(P, b, PB_SMC)) && return pbv(P, b, PB_SMP)
    return n >= pbv(P, b, PB_S1C) ? pbv(P, b, PB_S1P) : 0
end
function val_count(S, C, g, p, b, skip, left, hl)
    n = 0; m = 0
    for k in 1:gi(S, g, iNB(p))
        (cv(C, gi(S, g, iBCARD(p, k)), C_ELIG) >> (b - 1)) & 1 == 1 && (n += 1)
    end
    f1 = max(0, 5 - cols_used(S, g, p, 1)); f2 = max(0, 5 - cols_used(S, g, p, 2)); f3 = max(0, 5 - cols_used(S, g, p, 3))
    for i in 1:hl
        i == skip && continue
        c = gi(S, g, iHAND(p, i))
        ((cv(C, c, C_ELIG) >> (b - 1)) & 1 == 1 && ((f1 > 0 && has_hab(C, c, 1)) || (f2 > 0 && has_hab(C, c, 2)) || (f3 > 0 && has_hab(C, c, 3)))) && (m += 1)
    end
    return n + min(m, max(0, min(left, f1 + f2 + f3)))
end
function val_pot(S, C, P, g, p, skip, left, hl)
    t = 0
    for i in 1:gi(S, g, iBONLEN(p))
        b = gi(S, g, iBON(p, i))
        if 34 <= b <= 39
            n, _, _, _, _, _ = val_run(S, C, g, p, b, skip, left, hl); t += seq_points(n)
        elseif 1 <= b <= 22
            t += val_steps(P, b, val_count(S, C, g, p, b, skip, left, hl))
        end
    end
    return t
end
function val_share(VT, b, la, ld, lv, fr, paid)
    h = val_bhab(b); need = max(3, paid + 1); o = b <= 36 ? 0 : 2
    if lv < 0
        x = fr >= need ? 100 : 0
        return x, x, x, x > 0 ? 1 : 0
    end
    v = min(lv & 511, VT_N - 1) + 1; w = b <= 36 && (lv & 512) != 0
    a = la + fr < need ? 0 : w ? 100 : Int(@inbounds VT[v, h, o + 1]); d = ld + fr < need ? 0 : w ? 100 : Int(@inbounds VT[v, h, o + 2])
    oa = la + fr >= need; od = ld + fr >= need
    (oa && od && la == ld) && return a, d, max(a, d), 1
    (oa && (!od || la > ld)) && return a, d, a, 0
    return a, d, d, 0
end
function val_hshare(S, C, VT, g, p, h)
    r = 127
    for i in 1:gi(S, g, iBONLEN(p))
        b = gi(S, g, iBON(p, i))
        (b == 33 + h || b == 36 + h) || continue
        _, la, ld, lv, fr, paid = val_run(S, C, g, p, b, 0, 0, 0)
        _, _, x, f = val_share(VT, b, la, ld, lv, fr, paid)
        (r == 127 || x < (r & 127)) && (r = x + 128 * f)
    end
    return r
end

function val_bonus(S, C, g, p)
    t = 0
    for i in 1:gi(S, g, iBONLEN(p))
        t += bonus_score(S, C, g, p, gi(S, g, iBON(p, i)))
    end
    return t
end
function val_place(S, C, P, VT, g, p, c, h, tk, eat, hd, skip, gid, gsd)
    nb = gi(S, g, iNB(p)); k = nb + 1; hl = gi(S, g, iHLEN(p)); col = cols_used(S, g, p, h)
    s1 = gi(S, g, iBCARD(p, k)); s2 = gi(S, g, iBHAB(p, k)); s3 = gi(S, g, iBCOL(p, k)); s4 = gi(S, g, iBEGG(p, k)); s5 = gi(S, g, iBTUCK(p, k))
    s6 = gi(S, g, iBDBL(p, k)); s7 = gi(S, g, iBSIDE(p, k)); s8 = gi(S, g, iBCF(p, k, 3)); s9 = gi(S, g, iBCF(p, k, 5)); f1 = gi(S, g, iFOOD(p, 1))
    si!(S, g, iBCARD(p, k), c); si!(S, g, iBHAB(p, k), h); si!(S, g, iBCOL(p, k), col); si!(S, g, iBEGG(p, k), 0); si!(S, g, iBTUCK(p, k), tk)
    si!(S, g, iBDBL(p, k), 0); si!(S, g, iBSIDE(p, k), side_at(C, c, col)); si!(S, g, iBCF(p, k, 3), 0); si!(S, g, iBCF(p, k, 5), 0)
    si!(S, g, iFOOD(p, 1), f1 - eat)
    si!(S, g, iHLEN(p), hl - hd); si!(S, g, iNB(p), k)
    b = val_bonus(S, C, g, p); q = gid > 0 ? evaluate_goal(S, C, g, p, gid, gsd) : 0
    si!(S, g, iHLEN(p), hl)
    t = val_pot(S, C, P, g, p, skip, hl - hd, hl); sh = val_hshare(S, C, VT, g, p, h)
    si!(S, g, iNB(p), nb); si!(S, g, iFOOD(p, 1), f1)
    si!(S, g, iBCARD(p, k), s1); si!(S, g, iBHAB(p, k), s2); si!(S, g, iBCOL(p, k), s3); si!(S, g, iBEGG(p, k), s4); si!(S, g, iBTUCK(p, k), s5)
    si!(S, g, iBDBL(p, k), s6); si!(S, g, iBSIDE(p, k), s7); si!(S, g, iBCF(p, k, 3), s8); si!(S, g, iBCF(p, k, 5), s9)
    return b, q, t, sh
end

function val_points(S, C, g, p, kb, c)
    t = total_food(S, g, p); hl = gi(S, g, iHLEN(p)); da = cards_available(S, g)
    (c == 92 || c == 108) && return min(5, t, da), 0
    c == 93 && return min(5, gi(S, g, iFOOD(p, 1)), da), 0
    c == 152 && return min(5, gi(S, g, iFOOD(p, 2)), da), 0
    c == 401 && return min(t, birds_in_hab(S, g, p, gi(S, g, iBHAB(p, kb)))), 0
    c == 434 && return min(t, gi(S, g, iNB(p)) - 1), 0
    c == 269 && return min(5, t), 0
    c == 282 && return min(8, gi(S, g, iFOOD(p, 2))), 0
    c == 147 && return 0, min(hl, gi(S, g, iCBH(opp(p), GRASSLAND)))
    c == 214 && return 0, min(3, hl)
    (c == 368 || c == 438) && return 0, min(2, hl + min(2, da))
    if c == 375
        e = 0
        for j in 1:gi(S, g, iNB(p))
            gi(S, g, iBHAB(p, j)) == WETLAND && (e += gi(S, g, iBEGG(p, j)))
        end
        return 0, min(2, hl + min(div(e, 3), da))
    end
    c < FAN_ID0 && return 0, 0
    c == 465 && return 0, min(5, hl)
    (c == 466 || c == 566) && return 0, min(1, hl)
    c == 569 && return min(3, t), 0
    c == 556 && return min(3, gi(S, g, iFOOD(p, 1)) + gi(S, g, iFOOD(p, 2)) + gi(S, g, iFOOD(p, 4)), max(0, cv(C, c, C_EGGLIM) - gi(S, g, iBEGG(p, kb)))), 0
    return 0, 0
end

@inline val_u8(v) = clamp(v, 0, 255) % UInt8
@inline val_i8(v) = (clamp(v, -127, 127) & 255) % UInt8
function val_mode(S, C, g, p)
    ky = gi(S, g, F_PCK)
    (ky == K_ADD_BIRD_CARD || ky == K_ADD_BIRD_HAB) || return 0, 0, 0, 0
    _, _, k, c = copt_run(S, C, g)
    (c > 0 && 1 <= k <= gi(S, g, iNB(p)) && gi(S, g, F_PPB_P) == p) || return -1, 0, 0, 0
    fam, h, fd, ed = pl_ty_args(c)
    fam && return 1, h, fd, ed
    kind, h, fd, ed = pl_white_args(c)
    (kind == 1 || kind == 4) && return 1, h, fd, ed
    kind == 2 && return 1, gi(S, g, iBHAB(p, k)), 0, 0
    if kind == 3
        i = pc_find_exact(S, g, KA_DISCOUNT, gi(S, g, F_PCKP), 0)
        i == 0 && return -1, 0, 0, 0
        return 1, h, pc_eq1(S, g, i) ? fd : 0, pc_eq1(S, g, i) ? 0 : 1
    end
    return -1, 0, 0, 0
end
function val_card!(S, C, P, VT, VC, g, k, t, p, c, i, md, hab, fd, ed, gid, gsd, b0, g0, p0)
    fc = pay_table(C, pb_cost(C, c, fd)).fc
    cr = fd == PB_FREE ? 0 : rodent_credit(S, C, g, p, c); te = total_eggs(S, g, p); sup = total_food(S, g, p)
    pay = !raven_barred(S, g, c) && pb_can_afford(S, C, g, p, fc, 0, cr)
    eat = pay ? val_food(S, C, g, p, fc, cr) : 0; tk = pay ? min(cr, fc[5]) : 0; own = i > 0 ? 1 : 0
    m = 0; v = 0; top = false; any_ = false; xs = 0; xg = 0; xp = 0; full = gi(S, g, iNB(p)) >= BOARD_CAP
    for h in 1:3
        (has_hab(C, c, h) && (hab == 0 || hab == h)) || continue
        nc = cols_used(S, g, p, h)
        nrm = nc < 5 && pay && te >= max(0, egg_cost(min(nc, 5)) - ed)
        tp = md == 0 ? (is_on_top_id(c) && birds_in_hab(S, g, p, h) > 0) : pb_top_ok(S, C, g, p, c, h)
        cs = h == FOREST && pay && is_cassowary(c) && birds_in_hab(S, g, p, FOREST) > 0
        (nrm || tp || cs) && (m |= 1 << (h - 1))
        tp && (top = true)
        (nc < 5 && !full) || continue
        v |= 8 << (h - 1)
        b, q, w, sh = val_place(S, C, P, VT, g, p, c, h, nrm ? tk : 0, nrm ? eat : 0, nrm ? own + tk : own, i, gid, gsd)
        b -= b0; q -= g0; w -= p0
        @inbounds VC[4 + h, t, k] = val_i8(b); @inbounds VC[7 + h, t, k] = val_i8(q); @inbounds VC[10 + h, t, k] = val_i8(w); @inbounds VC[13 + h, t, k] = val_u8(sh)
        if nrm
            xs = any_ ? max(xs, b) : b; xg = any_ ? max(xg, q) : q; xp = any_ ? max(xp, w) : w; any_ = true
        end
    end
    @inbounds VC[1, t, k] = val_u8(m | v)
    m == 0 && return 0, 0, 0, 0, 0, 0, 0
    top && (eat = 0)
    @inbounds VC[2, t, k] = val_u8(eat); @inbounds VC[3, t, k] = val_u8(sup - eat); @inbounds VC[4, t, k] = val_u8(tk)
    return m, eat, sup - eat, tk, xs, xg, xp
end
@inline val_isidx(S, g, i) = i > 0 && (pc_tag(S, g, i) == T_INT || pc_tag(S, g, i) == T_BOOL)
function val_paid(S, C, g, p)
    ph = gi(S, g, F_PHASE); ky = gi(S, g, F_PCK); hl = gi(S, g, iHLEN(p))
    if ph == PH_FOOD_PAY
        c = gi(S, g, F_PF_CARD); n = rodent_cards_paid(S, g)
        (c > 0 && cv(C, c, C_CARDRODENT) == 1) || return 0, 0
        return n, clamp(min(cv(C, c, C_FC + 4) - n - gi(S, g, iPFS(5)), hl), 0, 9)
    elseif ph == PH_EGG_PAY
        return rodent_cards_paid(S, g), 0
    end
    q = ky - K_RODENT_CARD_1
    ((0 <= q <= 2) || ky == K_PB_PAY || ky == K_PAY_SRC) || return 0, 0
    x = gi(S, g, F_PCKP); n = 0
    for r in 0:2
        val_isidx(S, g, pc_find_exact(S, g, K_RODENT_CARD_1 + r, x, 0)) && (n += 1)
    end
    (0 <= q <= 2) || return n, 0
    i = pc_find_exact(S, g, K_ADD_BIRD_CARD, x, 0)
    val_isidx(S, g, i) || return n, 0
    ci = pc_val(S, g, i)
    (0 <= ci < hl) || return n, 0
    return n, clamp(rodent_credit(S, C, g, p, gi(S, g, iHAND(p, ci + 1))) - n, 0, 9)
end

function val_put!(S, C, P, VT, VC, VD, g, k, p)
    @inbounds for t in 1:AT_SCMAX, i in 1:VF_REC
        VC[i, t, k] = 0x00
    end
    @inbounds for i in 1:VF_DEC
        VD[i, k] = 0x00
    end
    ph = gi(S, g, F_PHASE)
    ph == PH_SETUP && return nothing
    nbp = gi(S, g, iNB(p)); hl = gi(S, g, iHLEN(p)); off = nbp + gi(S, g, iNB(opp(p))); nh = min(hl, AT_MAXHAND)
    for kb in 1:nbp
        c = gi(S, g, iBCARD(p, kb)); col = cv(C, c, C_COLOR)
        (cv(C, c, C_POW) == 1 && ((col == COL_TEAL && ph != PH_END_GAME) || col == COL_YELLOW) && !pl_spent(S, C, g, p, kb)) || continue
        a, b = val_points(S, C, g, p, kb, c)
        (a > 0 || b > 0) || continue
        @inbounds VC[1, kb, k] = 0x40; @inbounds VC[2, kb, k] = val_u8(a); @inbounds VC[3, kb, k] = val_u8(b)
    end
    for i in 1:min(gi(S, g, iBONLEN(p)), AT_NBON)
        b = gi(S, g, iBON(p, i)); o = VF_BOFF + VF_BREC * (i - 1)
        if 34 <= b <= 39
            n, la, ld, lv, fr, paid = val_run(S, C, g, p, b, 0, hl, hl); a, d, _, fre = val_share(VT, b, la, ld, lv, fr, paid)
            x = max(lv, 0)
            @inbounds VD[o + 1, k] = val_u8(la | (ld << 3) | ((x & 512) != 0 ? 64 : 0) | (b <= 36 ? 128 : 0))
            @inbounds VD[o + 2, k] = val_u8(x & 255); @inbounds VD[o + 3, k] = val_u8((x >> 8) & 1)
            @inbounds VD[o + 4, k] = val_u8(n); @inbounds VD[o + 5, k] = val_u8(seq_points(n)); @inbounds VD[o + 6, k] = val_u8(1 + 4 * fre)
            @inbounds VD[o + 7, k] = val_u8(a); @inbounds VD[o + 8, k] = val_u8(d)
        elseif 1 <= b <= 22
            n = val_count(S, C, g, p, b, 0, hl, hl)
            @inbounds VD[o + 4, k] = val_u8(n); @inbounds VD[o + 5, k] = val_u8(val_steps(P, b, n)); @inbounds VD[o + 6, k] = 0x02
        end
    end
    a, b = val_paid(S, C, g, p)
    @inbounds VD[9, k] = val_u8(a); @inbounds VD[10, k] = val_u8(b)
    r = gi(S, g, F_ROUND); gid = 0; gsd = 1
    (1 <= r <= 4 && !fp_scored(S, g, r)) && (gid = gi(S, g, iGOAL(r)); gsd = gi(S, g, iGSIDE(r)))
    b0 = val_bonus(S, C, g, p); g0 = gid > 0 ? evaluate_goal(S, C, g, p, gid, gsd) : 0; p0 = val_pot(S, C, P, g, p, 0, hl, hl)
    md, hab, fd, ed = val_mode(S, C, g, p)
    any_ = false; y1 = 0; y2 = 0; y3 = 0; y4 = 0; y5 = 0; y6 = 0
    if md >= 0
        for i in 1:nh
            m, x1, x2, x3, x4, x5, x6 = val_card!(S, C, P, VT, VC, g, k, off + i, p, gi(S, g, iHAND(p, i)), i, md, hab, fd, ed, gid, gsd, b0, g0, p0)
            m == 0 && continue
            y1 = any_ ? min(y1, x1) : x1; y2 = max(y2, x2); y3 = max(y3, x3)
            y4 = any_ ? max(y4, x4) : x4; y5 = any_ ? max(y5, x5) : x5; y6 = any_ ? max(y6, x6) : x6; any_ = true
        end
    end
    t = off + nh
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        c == 0 && continue
        t += 1
        t <= AT_SCMAX && val_card!(S, C, P, VT, VC, g, k, t, p, c, 0, 0, 0, 0, 0, gid, gsd, b0, g0, p0)
    end
    ky = gi(S, g, F_PCK); kind = 0; hi = -1
    if ky == K_ADD_BIRD_CARD
        md == 1 && (kind = 1)
    elseif ky == K_ADD_BIRD_HAB
        i = pc_find_exact(S, g, K_ADD_BIRD_CARD, gi(S, g, F_PCKP), 0)
        if md == 1 && val_isidx(S, g, i)
            kind = 2; hi = pc_val(S, g, i)
        end
    elseif ph == PH_BIRD_SEL
        kind = 1
    elseif ph == PH_HAB_SEL
        kind = 2; hi = gi(S, g, F_PPB_HIDX)
    elseif ph == PH_NORMAL
        kind = 3
    end
    @inbounds VD[1, k] = val_u8(kind | (any_ ? 4 : 0))
    @inbounds VD[2, k] = val_u8(kind == 2 && 0 <= hi < nh ? off + hi + 1 : 0)
    @inbounds VD[3, k] = val_u8(y1); @inbounds VD[4, k] = val_u8(y2); @inbounds VD[5, k] = val_u8(y3)
    @inbounds VD[6, k] = val_i8(y4); @inbounds VD[7, k] = val_i8(y5); @inbounds VD[8, k] = val_i8(y6)
    return nothing
end

function val_kernel!(S, C, P, VT, VC, VD, gp, og, G, RT)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > G && return nothing
    @inbounds gp[g, 1] == 0 && return nothing
    val_put!(S, C, P, VT, VC, VD, g, Int(@inbounds og[gp[g, 2]]), acting_player(S, g))
    rare_put!(RT, S, C, VD, g, Int(@inbounds og[gp[g, 2]]))
    return nothing
end
function val_fill!(p, Sd, Cd, Pd, G::Integer)
    (p.kind == DP_ATTN && p.N.val) || return nothing
    T = p.T
    @cuda threads = 128 blocks = cld(G, 128) val_kernel!(Sd, Cd, Pd, T.vft, T.vfc, T.vfd, T.gp, T.og, G, rare_buf(T))
    payoff_fill!(T, Sd, Cd, G)
    fill!(T.vfr, Int32(1))
    return nothing
end

val_need(A, T) = (b = val_bufs(T); b[1] === nothing && error("$(A.prefix): a net with val_in needs token buffers with the values (src/attn_play.jl dev_policy, val_attach)"); b)
function val_ready!(A, T)
    val_need(A, T)
    Array(T.vfr)[1] == 1 || error("$(A.prefix): this tool plays a net with val_in and does not call val_fill! before the net (src/val_opt.jl)")
    fill!(T.vfr, Int32(0))
    return nothing
end
val_int8(x) = Float32.(x) .- 256f0 .* (x .> 0x7f)
function val_decode(r)
    f1 = r[1:1, :]; bd = Float32.((f1 .>> 6) .& 0x01); ho = 1f0 .- bd; s = r[14:16, :]
    pl = vcat((f1 .>> 3) .& 0x01, (f1 .>> 4) .& 0x01, (f1 .>> 5) .& 0x01)
    held = Float32.(pl) .* ((s .& 0x7f) .!= 0x7f)
    return vcat(Float32.((f1 .& 0x07) .!= 0x00), Float32.(r[2:2, :]) ./ 4f0 .* ho, Float32.(r[3:3, :]) ./ 8f0 .* ho, Float32.(r[4:4, :]) ./ 3f0,
                val_int8(r[5:13, :]) ./ 4f0, Float32.(s .& 0x7f) ./ 100f0 .* held, Float32.(s .>> 7) .* held, held,
                Float32.(r[2:2, :]) ./ 5f0 .* bd, Float32.(r[3:3, :]) ./ 3f0 .* bd)
end
val_cards(A, T, Sc, lo, hi) = A.w["vf_card.W"] * val_decode(reshape(val_need(A, T)[1][:, 1:Sc, lo:hi], VF_REC, Sc * (hi - lo + 1)))
val_global(A, T, lo, hi) = A.w["vf_glob.W"] * (Float32.(val_need(A, T)[2][9:10, lo:hi]) ./ 3f0)
function val_bonusin(A, T, lo, hi)
    r = reshape(val_need(A, T)[2][VF_BOFF + 1:VF_DEC, lo:hi], VF_BREC, AT_NBON * (hi - lo + 1)); a = r[1:1, :]; kd = r[6:6, :]
    v = Float32.(r[2:2, :]) .+ 256f0 .* Float32.(r[3:3, :])
    x = vcat(Float32.(kd .& 0x01), Float32.(a .& 0x07) ./ 5f0, Float32.((a .>> 3) .& 0x07) ./ 5f0, v ./ ifelse.(a .> 0x7f, 200f0, 10f0), Float32.((a .>> 6) .& 0x01),
             Float32.(r[4:4, :]) ./ 5f0, Float32.(r[5:5, :]) ./ 8f0, Float32.(r[7:8, :]) ./ 100f0, Float32.((kd .>> 2) .& 0x01))
    return A.w["vf_bon.W"] * x
end
function val_row_kernel!(X, VC, VD, og, act, tok, nd, r0, nr)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        for j in 1:VF_R
            X[j, i] = 0f0
        end
        k = clamp(Int(og[r0 + i]), 1, nd); a = Int(act[r0 + i]); b = Int(VD[1, k]); kind = b & 3
        i8(x) = Float32(reinterpret(Int8, x)) / 4f0
        if kind == 3
            if a == A_PLAY_BIRD && b & 4 != 0
                X[1, i] = 1f0; X[2, i] = Float32(VD[3, k]) / 4f0; X[3, i] = Float32(VD[4, k]) / 8f0; X[4, i] = Float32(VD[5, k]) / 3f0
                X[5, i] = i8(VD[6, k]); X[6, i] = i8(VD[7, k]); X[7, i] = i8(VD[8, k])
            end
            return nothing
        end
        h = A_HAB_SEL <= a <= A_HAB_SEL + 2 ? a - A_HAB_SEL + 1 : A_FOOD + 6 <= a <= A_FOOD + 8 ? a - A_FOOD - 5 : 0
        t = kind == 1 ? Int(tok[r0 + i]) + 1 : kind == 2 && h > 0 ? Int(VD[2, k]) : 0
        1 <= t <= AT_SCMAX || return nothing
        f = Int(VC[1, t, k]); m = f & 7
        (f & 64 == 0 && (kind == 1 ? m != 0 : (m >> (h - 1)) & 1 == 1)) || return nothing
        X[1, i] = 1f0; X[2, i] = Float32(VC[2, t, k]) / 4f0; X[3, i] = Float32(VC[3, t, k]) / 8f0; X[4, i] = Float32(VC[4, t, k]) / 3f0
        first_ = true
        for q in 1:3
            on = (m >> (q - 1)) & 1 == 1 && (f >> (q + 2)) & 1 == 1 && (kind == 1 || q == h)
            on || continue
            s = Int(VC[13 + q, t, k]); held = s & 127 != 127
            for j in 0:2
                x = i8(VC[4 + 3j + q, t, k])
                X[5 + j, i] = first_ ? x : max(X[5 + j, i], x)
                kind == 1 && (X[10 + 3j + q, i] = x)
            end
            first_ = false
            if held
                y = Float32(s & 127) / 100f0; z = s > 127 ? 1f0 : 0f0
                if kind == 1
                    X[19 + q, i] = y; X[22 + q, i] = z; X[25 + q, i] = 1f0
                else
                    X[8, i] = y; X[9, i] = z; X[10, i] = 1f0
                end
            end
        end
    end
    return nothing
end
function val_rows(A, T, nd, r0, nr)
    vc, vd = val_need(A, T); X = CuArray{Float32}(undef, VF_R, nr)
    @cuda threads = 256 blocks = cld(nr, 256) val_row_kernel!(X, vc, vd, T.og, T.act, T.opttok, nd, r0, nr)
    return A.w["vf_row.W"] * X
end
