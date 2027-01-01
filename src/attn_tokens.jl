const AT_MAXOPT = 127
const AT_MAXHAND = 20
const AT_CAP_MULT = 12

const AT_CAT_OF = Dict("goal_birds_in_forest" => 1, "goal_birds_in_grassland" => 1, "goal_birds_in_wetland" => 1,
    "goal_bowl_with_egg" => 2, "goal_cavity_with_egg" => 2, "goal_ground_with_egg" => 2, "goal_platform_with_egg" => 2,
    "goal_birds_over_4" => 3, "goal_birds_3_or_less" => 3, "goal_birds_no_eggs" => 3, "goal_birds_with_tucked" => 3,
    "goal_eggs_in_forest" => 4, "goal_eggs_in_grassland" => 4, "goal_eggs_in_wetland" => 4, "goal_eggs_in_bowl" => 4,
    "goal_eggs_in_cavity" => 4, "goal_eggs_in_ground" => 4, "goal_eggs_in_platform" => 4, "goal_sets_of_eggs" => 4,
    "goal_food_in_supply" => 5, "goal_cards_in_hand" => 5,
    "goal_filled_columns" => 6, "goal_birds_in_row" => 6, "goal_total_birds" => 6,
    "goal_cubes_play_bird" => 6,
    "goal_brown_powers" => 7, "goal_white_no_power" => 7,
    "goal_rodent_fish_cost" => 8, "goal_fruit_seed_cost" => 8, "goal_invertebrate_cost" => 8, "goal_total_food_cost" => 8,
    "goal_beak_left" => 8, "goal_beak_right" => 8, "goal_no_goal" => 0)
function at_goal_tables()
    cat = zeros(Int, 17, 2); noeggs = falses(17, 2)
    for l in readlines(joinpath(@__DIR__, "..", "data", "tables", "goal_table.csv"))[2:end]
        isempty(l) && continue
        r = split(l, ','); id = parse(Int, r[1]); s = r[2] == "A" ? 1 : 2; ev = String(r[end])
        cat[id, s] = get(AT_CAT_OF, ev, 0); noeggs[id, s] = ev == "goal_birds_no_eggs"
    end
    return Tuple((cat[i, 1], cat[i, 2]) for i in 1:17), Tuple((noeggs[i, 1], noeggs[i, 2]) for i in 1:17)
end
const AT_GOAL_CAT, AT_NOEGGS = at_goal_tables()
@inline at_goal_cat(id, sd) = (1 <= id <= 17) ? @inbounds(AT_GOAL_CAT[id][sd]) : 0
@inline at_noeggs(id, sd) = (1 <= id <= 17) && @inbounds(AT_NOEGGS[id][sd])
const AT_H20 = Tuple(reinterpret(UInt16, Float16(h / 20)) for h in 0:HAND_CAP)
@inline at_h20(h) = reinterpret(Float16, @inbounds AT_H20[clamp(h, 0, HAND_CAP) + 1])

@inline at_key(ph) = ph == PH_NORMAL ? 1 : ph == PH_HAB_SEL ? 15 : ph == PH_BIRD_SEL ? 13 : ph == PH_DRAW_CHOICE ? 17 : 0
@inline at_keyi(key) = key == 1 ? 1 : key == 15 ? 2 : key == 13 ? 3 : key == 17 ? 4 : 5
@inline at_slot(key) = key == 1 ? 1 : key == 13 ? 2 : key == 15 ? 3 : key == 17 ? 4 : 5
@inline at_optw(key, bf::Bool = false) = key == 1 ? FP_MAIN_G : key == 15 ? (bf ? BF_HAB_W : FP_HAB_G) : key == 13 ? (bf ? BF_BIRD_W : FP_BIRD_G) :
                                          key == 17 ? 100 : FP_OPT2_G

const BF_BIRD_BLK = FP_BIRD_G
const BF_BIRD_W = FP_BIRD_G + 30
const BF_HAB_BLK = FP_HAB_G
const BF_HAB_W = FP_HAB_G + 9
function bf_bird_blocks!(S, C, W, g, p, card)
    for h in 1:3
        fp_grp_bird!(S, C, W, W, g, p, card, h)
        b = BF_BIRD_BLK + 10 * (h - 1)
        for j in 1:9
            ox!(W, g, b + j, xg(W, g, X_OPT + 100 + j))
        end
        ox!(W, g, b + 10, (has_hab(C, card, h) && card_playable(S, C, g, p, card, h, cols_used(S, g, p, h))) ? 1f0 : 0f0)
    end
    for j in 101:109
        ox!(W, g, j, 0f0)
    end
    return nothing
end
function bf_hab_block!(S, C, W, g, p, card, h)
    fp_grp_bird!(S, C, W, W, g, p, card, h)
    for j in 1:9
        ox!(W, g, BF_HAB_BLK + j, xg(W, g, X_OPT + 100 + j))
    end
    return nothing
end

function at_buffers(G::Integer, card_row::Vector{Int16}; cap::Integer = max(AT_CAP_MULT * G, 256), gpu::Bool = true)
    T = (cnt = zeros(Int32, 2), gp = zeros(Int32, G, 3),
         cards = zeros(UInt8, AT_REC, AT_NSLOT, G), tokid = zeros(Int16, AT_NSLOT, G), gx = zeros(Float16, AT_GX, G),
         ncard = zeros(Int16, G), phase = ones(Int8, G), keyi = ones(Int8, G), pendtok = fill(Int8(-1), G),
         glob = zeros(Float16, AT_GLOB, G), goal = zeros(Float16, AT_GOAL * AT_NGOAL, G), goalid = zeros(Int8, AT_NGOAL, G),
         bonus = zeros(Float16, AT_BONUS * AT_NBON, G), bonusid = zeros(Int8, AT_NBON, G),
         opt = zeros(Float16, AT_OW, cap), act = zeros(Int16, cap), opttok = fill(Int8(-1), cap), og = zeros(Int32, cap),
         logit = zeros(Float32, cap), card_row = card_row)
    return gpu ? map(CuArray, T) : T
end
@generated function pl_bufs(T::NamedTuple{N}) where {N}
    return (:pl in N) ? :((T.pl, T.ss)) : :((nothing, nothing))
end
@inline pl_put!(S, C, ::Nothing, SS, g, k, p) = nothing
@generated function pln_bufs(T::NamedTuple{N}) where {N}
    return (:pcg in N) ? :((T.pcg, T.pc, T.pcl)) : :((nothing, nothing, nothing))
end
@inline pln_put!(S, ::Nothing, PC, PCL, g, k, p) = nothing
@generated function kid_buf(T::NamedTuple{N}) where {N}
    return (:kid in N) ? :(T.kid) : :(nothing)
end
@inline kid_put!(S, ::Nothing, g, k) = nothing
@generated function bopt_bufs(T::NamedTuple{N}) where {N}
    return (:boid in N) ? :((T.boid, T.bonum)) : :((nothing, nothing))
end
@inline bopt_put!(S, C, P, ::Nothing, BX, g, k, p) = nothing
@generated function copt_buf(T::NamedTuple{N}) where {N}
    return (:co in N) ? :(T.co) : :(nothing)
end
@generated function copt_fx(T::NamedTuple{N}) where {N}
    return (:cofx in N) ? :(Val(true)) : :(Val(false))
end
@inline copt_put!(S, C, P, T, ::Nothing, g, k, p) = nothing
@inline copt_pbkey(::Val{false}, S, g) = false
@inline copt_pbhab(::Val{false}, S, C, g) = 0
@inline copt_give!(::Val{false}, S, C, T, g, k) = nothing
@inline copt_kea!(::Val{false}, S, C, P, BI, BX, g, k, p) = nothing
@inline copt_diek(::Val{false}, S, g) = false
@inline copt_act(::Val{false}, S, C, g, a) = a
@inline copt_row!(::Val{false}, S, C, W, g, o, a, b) = false
@generated function fan_bufs(T::NamedTuple{N}) where {N}
    return (:fnc in N) ? :((T.fnc, T.fnb, T.fnx)) : :((nothing, nothing, nothing))
end
@generated function fan_kbufs(T::NamedTuple{N}) where {N}
    return (:fnk in N) ? :((T.fnk, T.fnkx)) : :((nothing, nothing))
end
@generated function fan_fx(T::NamedTuple{N}) where {N}
    return (:fnfx in N) ? :(Val(true)) : :(Val(false))
end
@generated function form_fx(T::NamedTuple{N}) where {N}
    return (:fkm in N) ? :(Val(true)) : :(Val(false))
end
@inline form_of(::Val{false}, S, C, g) = 0
@inline form_tokens!(::Val{false}, S, C, P, T, g, k, nc, p) = nc
@inline form_row!(::Val{false}, S, C, P, W, g, p, a, f) = 0
@inline fan_put!(S, C, P, T, ::Nothing, FB, FX, g, k, p, o) = nothing
@inline fan_bkn!(S, C, P, ::Nothing, FKX, fx, g, k, p, o) = nothing
@inline fan_src!(::Val{false}, S, C, T, CO, g, k, p) = false
@inline fan_bopt!(::Val{false}, S, C, P, BI, BX, FB, g, k, p) = nothing
@inline fan_served!(::Val{false}, S, C, T, g, k, p) = nothing
@inline fan_rev(::Val{false}, S, g, i) = 0
@inline fan_paykey(::Val{false}, S, g) = false
@generated function gift_buf(T::NamedTuple{N}) where {N}
    return (:gf in N) ? :(T.gf) : :(nothing)
end
@inline gift_put!(S, C, ::Nothing, g, k, p) = nothing

@inline function at_bfit(S, P, g, p, card, fx = Val(false))
    b = 0x00; nb = gi(S, g, iBONLEN(p))
    for i in 1:min(nb, AT_NBON)
        qual_bonus(P, card, gi(S, g, iBON(p, i))) && (b |= UInt8(1) << (i - 1))
    end
    if fx === Val(true)
        for i in 1:4
            r = fan_rev(fx, S, g, i)
            (r > 0 && nb + i <= AT_NBON && qual_bonus(P, card, r)) && (b |= UInt8(1) << (nb + i - 1))
        end
    end
    return b
end
@inline function at_grel(S, P, g, card)
    b = 0x00
    for r in 1:4
        (at_noeggs(gi(S, g, iGOAL(r)), gi(S, g, iGSIDE(r))) || goal_rel(S, P, g, card, r)) && (b |= UInt8(1) << (r - 1))
    end
    return b
end
@inline function at_play(S, C, g, p, card, c1, c2, c3, n1, n2, n3)
    f = 0x00
    fp_play_kind(S, C, g, p, card, 1, c1, n1) > 0 && (f |= 0x01)
    fp_play_kind(S, C, g, p, card, 2, c2, n2) > 0 && (f |= 0x02)
    fp_play_kind(S, C, g, p, card, 3, c3, n3) > 0 && (f |= 0x04)
    return f
end
@inline at_bpos(S, g, q, kb) = (gi(S, g, iBHAB(q, kb)) - 1) * 5 + gi(S, g, iBCOL(q, kb)) + 1

function at_card!(S, C, T, g, k, j, card, typ, pos, q, kb, flags::UInt8, bfit::UInt8, grel::UInt8, p, miss::Bool)
    row = Int(@inbounds T.card_row[card + 1])
    e = 0; cf = 0; tk = 0
    y1 = 0x0000; y2 = 0x0000; y3 = 0x0000; y4 = 0x0000
    if kb > 0
        e = gi(S, g, iBEGG(q, kb)); tk = gi(S, g, iBTUCK(q, kb))
        for f in 1:6
            cf += gi(S, g, iBCF(q, kb, f))
        end
        na = gi(S, g, iBACT(q, kb))
        if na > 0
            flags |= 0x40
            n = Float32(na)
            y1 = reinterpret(UInt16, Float16(Float32(gi(S, g, iBYE(q, kb))) / n))
            y2 = reinterpret(UInt16, Float16(Float32(gi(S, g, iBYC(q, kb))) / n))
            y3 = reinterpret(UInt16, Float16(Float32(gi(S, g, iBYF(q, kb))) / n))
            y4 = reinterpret(UInt16, Float16(Float32(gi(S, g, iBYP(q, kb))) / n))
        end
    end
    @inbounds begin
        T.cards[1, j, k] = UInt8(row & 0xff); T.cards[2, j, k] = UInt8((row >> 8) & 0xff)
        T.cards[3, j, k] = UInt8(typ); T.cards[4, j, k] = UInt8(pos)
        T.cards[5, j, k] = UInt8(clamp(e, 0, 255)); T.cards[6, j, k] = UInt8(clamp(cf, 0, 255)); T.cards[7, j, k] = UInt8(clamp(tk, 0, 255))
        T.cards[8, j, k] = flags; T.cards[9, j, k] = bfit; T.cards[10, j, k] = grel
        for f in 1:6
            T.cards[10 + f, j, k] = miss ? UInt8(food_missing(S, C, g, p, card, f)) : 0x00
        end
        T.cards[17, j, k] = UInt8(y1 & 0x00ff); T.cards[18, j, k] = UInt8(y1 >> 8)
        T.cards[19, j, k] = UInt8(y2 & 0x00ff); T.cards[20, j, k] = UInt8(y2 >> 8)
        T.cards[21, j, k] = UInt8(y3 & 0x00ff); T.cards[22, j, k] = UInt8(y3 >> 8)
        T.cards[23, j, k] = UInt8(y4 & 0x00ff); T.cards[24, j, k] = UInt8(y4 >> 8)
        T.tokid[j, k] = Int16(card)
    end
    return nothing
end

@inline at_f16(x::Float32) = Float16(x)
@inline at_flag(b::Bool) = b ? Float16(1) : Float16(0)

function at_glob!(S, C, P, W, T, g, k, p, o)
    fp_context!(S, C, P, W, g, p, o, false)
    @inbounds for jj in 1:30
        T.glob[jj, k] = at_f16(cx(W, g, jj))
    end
    a1 = 0f0; a2 = 0f0; a3 = 0f0; a4 = 0f0; a5 = 0f0; a6 = 0f0
    for kk in 1:gi(S, g, F_DICE_N)
        f = gi(S, g, iDICE(kk))
        f == 1 ? (a1 += 0.2f0) : f == 2 ? (a2 += 0.2f0) : f == 3 ? (a3 += 0.2f0) : f == 4 ? (a4 += 0.2f0) : f == 5 ? (a5 += 0.2f0) : (a6 += 0.2f0)
    end
    @inbounds begin
        T.glob[31, k] = at_f16(a1); T.glob[32, k] = at_f16(a2); T.glob[33, k] = at_f16(a3)
        T.glob[34, k] = at_f16(a4); T.glob[35, k] = at_f16(a5); T.glob[36, k] = at_f16(a6)
        for t in 1:6
            T.glob[36 + t, k] = at_f16(Float32(gi(S, g, iFOOD(o, t))) / 5f0)
        end
        T.glob[43, k] = at_f16(Float32(gi(S, g, iBONLEN(p))) / 8f0)
        T.glob[44, k] = at_f16(Float32(gi(S, g, iBONLEN(o))) / 8f0)
        h = gi(S, g, iHLEN(p))
        T.glob[45, k] = at_h20(h); T.glob[46, k] = at_h20(max(0, h - AT_MAXHAND))
        T.glob[47, k] = zero(Float16); T.glob[48, k] = zero(Float16)
    end
    return nothing
end

function at_gx!(S, T, g, k, ph, hab, p, o)
    @inbounds begin
        T.gx[AT_GX_SBQ, k] = zero(Float16)
        nt = 0
        for kb in 1:gi(S, g, iNB(p))
            c = gi(S, g, iBCARD(p, kb)); (c == 365 || c == 392) && (nt += 1)
        end
        T.gx[16, k] = at_f16(Float32(nt) / 2f0)
        au = gi(S, g, iAU(p)); ao = gi(S, g, iAU(o))
        for a in 1:4
            T.gx[16 + a, k] = at_flag((au >> (a - 1)) & 1 == 1); T.gx[20 + a, k] = at_flag((ao >> (a - 1)) & 1 == 1)
        end
        T.gx[25, k] = at_f16(Float32(gi(S, g, iCUBES(o))) / 8f0)
        T.gx[1, k] = at_f16(Float32(max(gi(S, g, F_FS_REM), 0)) / 5f0); T.gx[2, k] = at_f16(Float32(max(gi(S, g, F_DC_REM), 0)) / 5f0)
        T.gx[3, k] = at_f16(Float32(max(gi(S, g, F_EP_REM), 0)) / 5f0); T.gx[4, k] = at_f16(Float32(max(gi(S, g, F_PEGG), 0)) / 5f0)
        T.gx[5, k] = at_f16(Float32(max(gi(S, g, F_ED_REM), 0)) / 5f0)
        for h in 1:3
            T.gx[5 + h, k] = at_flag(hab == h)
        end
        for f in 1:6
            T.gx[8 + f, k] = (ph == PH_FOOD_PAY || gi(S, g, F_PCK) == K_PB_PAY || fan_paykey(fan_fx(T), S, g)) ? at_f16(Float32(gi(S, g, iPFS(f))) / 5f0) : zero(Float16)
        end
    end
    return nothing
end

function at_glob_setup!(S, T, g, k, p)
    @inbounds begin
        for jj in 1:AT_GLOB
            T.glob[jj, k] = zero(Float16)
        end
        for jj in 1:AT_GX_G
            T.gx[jj, k] = zero(Float16)
        end
        T.gx[AT_GX_SBQ, k] = at_flag(gi(S, g, F_PCK) == K_SETUP_BONUS)
        for f in 1:5
            T.glob[f, k] = at_f16(Float32(gi(S, g, iFOOD(p, f))) / 5f0)
        end
        T.glob[6, k] = at_f16(Float32(gi(S, g, F_SETUP_KEPT)) / 5f0)
        T.glob[7, k] = at_flag(gi(S, g, F_PCK) == K_SETUP_ITEM); T.glob[8, k] = at_flag(gi(S, g, F_PCK) == K_SETUP_BONUS)
        T.glob[9, k] = at_f16(Float32(digits_count(gi(S, g, F_SETUP_KC))) / 5f0)
        T.glob[10, k] = at_f16(Float32(digits_count(gi(S, g, F_SETUP_KF))) / 5f0)
        for f in 1:6
            T.glob[10 + f, k] = at_flag(feeder_has(S, g, f))
        end
        T.glob[17, k] = at_f16(Float32(gi(S, g, F_DICE_N)) / 5f0)
        T.glob[18, k] = at_flag(gi(S, g, F_FIRST) == p)
        T.glob[19, k] = at_flag(gi(S, g, F_SETUP_P) == 1); T.glob[20, k] = at_flag(gi(S, g, F_SETUP_P) == 2)
        T.glob[21, k] = at_f16(Float32(gi(S, g, F_DECK_N)) / 100f0)
    end
    return nothing
end

function at_goal_bonus!(S, C, P, T, g, k, p, o)
    r0 = gi(S, g, F_ROUND)
    @inbounds for r in 1:4
        id = gi(S, g, iGOAL(r)); sd = gi(S, g, iGSIDE(r)); q = AT_GOAL * (r - 1)
        T.goal[q + 1, k] = at_f16(Float32(at_goal_cat(id, sd)) / 8f0)
        T.goal[q + 2, k] = at_f16(Float32(evaluate_goal(S, C, g, p, id, sd)) / 8f0)
        T.goal[q + 3, k] = at_f16(Float32(public_goal_count(S, C, g, o, id, sd)) / 8f0)
        T.goal[q + 4, k] = at_f16(Float32(r) / 4f0)
        T.goal[q + 5, k] = at_flag(r < r0); T.goal[q + 6, k] = at_flag(r == r0); T.goal[q + 7, k] = at_flag(r > r0)
        T.goal[q + 8, k] = at_f16(Float32(r + 3) / 7f0); T.goal[q + 9, k] = at_f16(Float32(r) / 7f0)
        T.goal[q + 10, k] = at_f16(Float32(gi(S, g, iGP(p, r))) / 7f0)
        T.goal[q + 11, k] = at_flag(is_no_goal(id, sd)); T.goal[q + 12, k] = zero(Float16)
        T.goalid[r, k] = Int8(2 * id + (sd == 2 ? 1 : 0) + 1)
        T.gx[AT_GX_GOAL + r, k] = at_f16(Float32(gi(S, g, iGP(o, r))) / 7f0)
    end
    setup = gi(S, g, F_PHASE) == PH_SETUP
    sel = (gi(S, g, F_SETUP_BSEL) >> (p - 1)) & 1 == 1; bph = gi(S, g, F_PCK) == K_SETUP_BONUS
    nb = gi(S, g, iBONLEN(p)); ffx = fan_fx(T)
    @inbounds for i in 1:AT_NBON
        q = AT_BONUS * (i - 1)
        b = i <= nb ? gi(S, g, iBON(p, i)) : i - nb <= 4 ? fan_rev(ffx, S, g, i - nb) : 0
        if i <= nb || b > 0
            T.bonus[q + 1, k] = at_f16(Float32(fp_bonus_count(S, C, g, p, b)) / 8f0)
            T.bonus[q + 2, k] = at_f16(Float32(bonus_score(S, C, g, p, b)) / 8f0)
            T.bonus[q + 3, k] = at_flag(setup && sel); T.bonus[q + 4, k] = at_flag(setup && bph && !sel)
            T.bonusid[i, k] = Int8(b)
            need, pts = at_btier(S, C, P, g, p, b)
            T.gx[AT_GX_BON + 3i - 2, k] = at_f16(Float32(need) / 8f0); T.gx[AT_GX_BON + 3i - 1, k] = at_f16(Float32(pts) / 8f0)
            T.gx[AT_GX_BON + 3i, k] = at_f16(Float32(pbv(P, b, PB_SMUL)) / 3f0)
        else
            for jj in 1:AT_BONUS
                T.bonus[q + jj, k] = zero(Float16)
            end
            T.bonusid[i, k] = Int8(0)
            for jj in 3i - 2:3i
                T.gx[AT_GX_BON + jj, k] = zero(Float16)
            end
        end
    end
    return nothing
end

@inline function at_btier(S, C, P, g, p, b)
    cnt = fp_bonus_count(S, C, g, p, b)
    if cnt == 0 && 34 <= b <= 39
        cnt = b <= 36 ? fp_short_run(S, C, g, p, b - 33, true) : fp_short_run(S, C, g, p, b - 36, false)
    end
    c = pbv(P, b, PB_S1C); c > cnt && return c - cnt, pbv(P, b, PB_S1P)
    c = pbv(P, b, PB_SMC); c > cnt && return c - cnt, pbv(P, b, PB_SMP)
    c = pbv(P, b, PB_STC); c > cnt && return c - cnt, pbv(P, b, PB_STP)
    return 0, 0
end

function at_tokens!(S, C, P, W, T, g, k, p, o)
    fx = copt_fx(T)
    ffx = fan_fx(T)
    j = 0; pend = -1; pc = 0
    nk = 0
    if gi(S, g, F_PHASE) == PH_SETUP
        kc = gi(S, g, F_SETUP_KC); item = gi(S, g, F_PCK) == K_SETUP_ITEM
        for i in 1:min(gi(S, g, iHLEN(p)), AT_SCMAX - 3)
            c = hand_card(S, g, p, i); kept = digits_has(kc, i)
            fl = (kept ? 0x10 : 0x00) | ((item && !kept) ? 0x20 : 0x00)
            j += 1; at_card!(S, C, T, g, k, j, c, 8, 0, 0, 0, fl, at_bfit(S, P, g, p, c, ffx), at_grel(S, P, g, c), p, false)
        end
        for i in 1:3
            c = gi(S, g, iTRAY(i)); c == 0 && continue
            j += 1; at_card!(S, C, T, g, k, j, c, 4, 15 + i, 0, 0, 0x00, at_bfit(S, P, g, p, c, ffx), at_grel(S, P, g, c), p, false)
        end
        at_glob_setup!(S, T, g, k, p)
    else
        c1 = 0; c2 = 0; c3 = 0; n1 = 0; n2 = 0; n3 = 0
        for kb in 1:gi(S, g, iNB(p))
            h = gi(S, g, iBHAB(p, kb)); w = 1 + gi(S, g, iBSIDE(p, kb))
            h == 1 ? (c1 += w; n1 += 1) : h == 2 ? (c2 += w; n2 += 1) : (c3 += w; n3 += 1)
        end
        ph = gi(S, g, F_PHASE); ph_hab = 0; hb = -1
        if ph == PH_FOOD_PAY
            pc = gi(S, g, F_PF_CARD); ph_hab = gi(S, g, F_PF_HAB)
        elseif ph == PH_EGG_PAY
            pc = gi(S, g, F_PB_CARD); ph_hab = gi(S, g, F_PB_HAB)
        elseif gi(S, g, F_PCK) == K_ADD_BIRD_HAB || is_pb_play_key(gi(S, g, F_PCK)) || copt_pbkey(fx, S, g) || fan_paykey(ffx, S, g)
            gi(S, g, F_PCK) == K_ADD_BIRD_HAB || (ph_hab = copt_pbkey(fx, S, g) ? copt_pbhab(fx, S, C, g) : gi(S, g, F_PF_HAB))
            ix = pc_find_exact(S, g, K_ADD_BIRD_CARD, gi(S, g, F_PCKP), 0)
            if ix != 0 && (pc_tag(S, g, ix) == T_INT || pc_tag(S, g, ix) == T_BOOL)
                ci = pc_val(S, g, ix)
                (0 <= ci < gi(S, g, iHLEN(p))) && (pc = hand_card(S, g, p, ci + 1); hb = ci)
            end
        end
        pp = gi(S, g, F_PPB_P); pk = gi(S, g, F_PPB_K)
        for kb in 1:gi(S, g, iNB(p))
            c = gi(S, g, iBCARD(p, kb)); pn = pp == p && pk == kb
            j += 1; (pn && pend < 0) && (pend = j - 1)
            at_card!(S, C, T, g, k, j, c, 1, at_bpos(S, g, p, kb), p, kb, pn ? 0x08 : 0x00, at_bfit(S, P, g, p, c, ffx), at_grel(S, P, g, c), p, false)
        end
        for kb in 1:gi(S, g, iNB(o))
            c = gi(S, g, iBCARD(o, kb)); pn = pp == o && pk == kb
            j += 1; (pn && pend < 0) && (pend = j - 1)
            at_card!(S, C, T, g, k, j, c, 2, at_bpos(S, g, o, kb), o, kb, pn ? 0x08 : 0x00, 0x00, at_grel(S, P, g, c), p, false)
        end
        hi = gi(S, g, F_PPB_HIDX)
        for i in 1:min(gi(S, g, iHLEN(p)), AT_MAXHAND)
            c = hand_card(S, g, p, i); pn = hi == i - 1
            j += 1; (pn && pend < 0) && (pend = j - 1)
            fl = at_play(S, C, g, p, c, c1, c2, c3, n1, n2, n3) | (pn ? 0x08 : 0x00) | (i - 1 == hb ? 0x80 : 0x00)
            kn = hk_known(S, g, c) ? 0x10 : 0x00
            at_card!(S, C, T, g, k, j, c, 3, 0, 0, 0, fl, at_bfit(S, P, g, p, c, ffx), at_grel(S, P, g, c) | kn, p, true)
        end
        for i in 1:3
            c = gi(S, g, iTRAY(i)); c == 0 && continue
            j += 1
            at_card!(S, C, T, g, k, j, c, 4, 15 + i, 0, 0, at_play(S, C, g, p, c, c1, c2, c3, n1, n2, n3), at_bfit(S, P, g, p, c, ffx), at_grel(S, P, g, c), p, true)
        end
        at_glob!(S, C, P, W, T, g, k, p, o)
        at_gx!(S, T, g, k, ph, ph_hab, p, o)
        copt_give!(fx, S, C, T, g, k)
        if pc > 0
            at_card!(S, C, T, g, k, AT_PSLOT, pc, 3, 0, 0, 0, 0x80, at_bfit(S, P, g, p, pc, ffx), at_grel(S, P, g, pc), p, true)
        end
        for i in 1:gi(S, g, iHLEN(o))
            c = hand_card(S, g, o, i)
            (hk_known(S, g, c) && nk < AT_NKNOWN) || continue
            nk += 1
            at_card!(S, C, T, g, k, AT_PSLOT + nk, c, 3, 0, 0, 0, 0x00, 0x00, at_grel(S, P, g, c), o, false)
        end
    end
    if pc == 0
        @inbounds for i in 1:AT_REC
            T.cards[i, AT_PSLOT, k] = 0x00
        end
        @inbounds T.tokid[AT_PSLOT, k] = Int16(0)
    end
    @inbounds for jj in AT_PSLOT + nk + 1:AT_NSLOT
        for i in 1:AT_REC
            T.cards[i, jj, k] = 0x00
        end
        T.tokid[jj, k] = Int16(0)
    end
    at_goal_bonus!(S, C, P, T, g, k, p, o)
    @inbounds for jj in j + 1:AT_SCMAX
        for i in 1:AT_REC
            T.cards[i, jj, k] = 0x00
        end
        T.tokid[jj, k] = Int16(0)
    end
    plb, ssb = pl_bufs(T); pl_put!(S, C, plb, ssb, g, k, p)
    pcg, pcb, pcl = pln_bufs(T); pln_put!(S, pcg, pcb, pcl, g, k, p)
    kid_put!(S, kid_buf(T), g, k)
    bi, bx = bopt_bufs(T); bopt_put!(S, C, P, bi, bx, g, k, p)
    copt_put!(S, C, P, T, copt_buf(T), g, k, p); copt_kea!(fx, S, C, P, bi, bx, g, k, p)
    fc, fb, fnx = fan_bufs(T); fan_put!(S, C, P, T, fc, fb, fnx, g, k, p, o)
    fk, fkx = fan_kbufs(T); fan_bkn!(S, C, P, fk, fkx, ffx, g, k, p, o)
    fan_served!(ffx, S, C, T, g, k, p)
    fan_bopt!(ffx, S, C, P, bi, bx, fb, g, k, p)
    gift_put!(S, C, gift_buf(T), g, k, p)
    ph = gi(S, g, F_PHASE)
    @inbounds T.ncard[k] = Int16(j); @inbounds T.pendtok[k] = Int8(pend)
    @inbounds T.phase[k] = Int8(ph); @inbounds T.keyi[k] = Int8(at_keyi(at_key(ph)))
    j = form_tokens!(form_fx(T), S, C, P, T, g, k, j, p)
    return j
end

function at_put_row!(W, T, g, r, wk, a, cid, k, nc)
    @inbounds begin
        for jj in 1:wk
            T.opt[jj, r] = at_f16(xg(W, g, X_OPT + jj))
        end
        for jj in wk + 1:AT_OW
            T.opt[jj, r] = zero(Float16)
        end
        T.act[r] = Int16(a); T.og[r] = Int32(k)
        tok = -1
        if cid > 0
            for jj in 1:nc
                T.tokid[jj, k] == cid && (tok = jj - 1; break)
            end
        end
        T.opttok[r] = Int8(tok)
    end
    return nothing
end
@inline function at_blank_row!(T, r, k)
    @inbounds for jj in 1:AT_OW
        T.opt[jj, r] = zero(Float16)
    end
    @inbounds T.act[r] = Int16(1); @inbounds T.opttok[r] = Int8(-1); @inbounds T.og[r] = Int32(k)
    return nothing
end

function at_rows!(S, C, P, W, T, g, m, p, o, key, k, r0, n, nc)
    r = r0
    if key == 0
        fx = copt_fx(T)
        ffm = form_fx(T); fo = form_of(ffm, S, C, g)
        fp_grp_prep!(S, C, P, W, g, p, o, fp_grp_needs_food(S, g, m) || copt_diek(fx, S, g))
        for a in 1:NUM_ACTIONS
            lg(m, a) || continue
            b = copt_act(fx, S, C, g, a)
            if r >= r0 + n || !fp_option2!(S, C, P, W, g, p, o, b)
                for rr in r + 1:r0 + n
                    at_blank_row!(T, rr, k)
                end
                return false
            end
            fp_grp_opt2!(S, C, P, W, W, g, p, o, b)
            _, cd = opt2_card(S, C, g, p, o, b)
            ot = copt_row!(fx, S, C, W, g, o, a, b)
            cf = form_row!(ffm, S, C, P, W, g, p, a, fo); cf > 0 && (cd = cf)
            r += 1; at_put_row!(W, T, g, r, FP_OPT2_G, a, cd, k, nc)
            ot && (@inbounds T.opttok[r] = Int8(-2))
        end
    elseif key == 13
        fp_grp_prep!(S, C, P, W, g, p, o, false)
        hsel = gi(S, g, F_PPB_HAB)
        bf = bird_first(S, g, p)
        for kk in 1:gi(S, g, iHLEN(p))
            a = A_BIRD_SEL + kk - 1
            (a <= NUM_ACTIONS && lg(m, a) && r < r0 + n) || continue
            c = hand_card(S, g, p, kk)
            fp_card_option!(S, C, P, W, g, p, c, X_OPT)
            if bf
                bf_bird_blocks!(S, C, W, g, p, c)
                r += 1; at_put_row!(W, T, g, r, BF_BIRD_W, a, c, k, nc)
            else
                fp_grp_bird!(S, C, W, W, g, p, c, hsel)
                r += 1; at_put_row!(W, T, g, r, FP_BIRD_G, a, c, k, nc)
            end
        end
    elseif key == 17
        for i in 1:3
            a = A_TRAY_DECK + i - 1; c = gi(S, g, iTRAY(i))
            (lg(m, a) && c != 0 && r < r0 + n) || continue
            fp_card_option!(S, C, P, W, g, p, c, X_OPT)
            r += 1; at_put_row!(W, T, g, r, 100, a, c, k, nc)
        end
        a = A_TRAY_DECK + 3
        if lg(m, a) && r < r0 + n
            fp_card_option!(S, C, P, W, g, p, 0, X_OPT)
            r += 1; at_put_row!(W, T, g, r, 100, a, 0, k, nc)
        end
    elseif key == 15
        fp_grp_prep!(S, C, P, W, g, p, o, false)
        fp_optin!(S, C, P, W, g, p, o)
        hb = bird_first(S, g, p) ? gi(S, g, F_PPB_HIDX) : -1
        cb = 0 <= hb < gi(S, g, iHLEN(p)) ? hand_card(S, g, p, hb + 1) : 0
        for h in 1:3
            a = A_HAB_SEL + h - 1
            (lg(m, a) && r < r0 + n) || continue
            fp_opt_hab!(S, C, W, g, p, o, h); fp_opt_hab_in!(W, W, g, h); fp_grp_hab!(W, W, g, h)
            if cb > 0
                bf_hab_block!(S, C, W, g, p, cb, h)
                r += 1; at_put_row!(W, T, g, r, BF_HAB_W, a, 0, k, nc)
            else
                r += 1; at_put_row!(W, T, g, r, FP_HAB_G, a, 0, k, nc)
            end
        end
    else
        fp_grp_prep!(S, C, P, W, g, p, o, false)
        fp_optin!(S, C, P, W, g, p, o)
        mx, cnt, tray_mx, au, left, trig = fp_main_pre(S, C, g, p)
        for a in 1:4
            (lg(m, a) && r < r0 + n) || continue
            fp_opt_main!(W, g, a, mx, cnt, tray_mx, au, left, trig); fp_opt_main_in!(W, W, g, a); fp_grp_main!(W, W, g, a)
            r += 1; at_put_row!(W, T, g, r, FP_MAIN_G, a, 0, k, nc)
        end
    end
    for rr in r + 1:r0 + n
        at_blank_row!(T, rr, k)
    end
    return true
end

@inline function at_status(S, g, p, m)
    nl = count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3])
    key = at_key(gi(S, g, F_PHASE)); s = at_slot(key)
    nl == 1 && return 1, key, s, 1
    n = bp_count(S, g, p, m, s)
    n == 0 && return 2, key, s, 0
    n > AT_MAXOPT && return 3, key, s, n
    return 0, key, s, n
end

function at_submit!(S, C, P, W, T, g, m)
    p = acting_player(S, g); o = opp(p)
    st, key, _, n = at_status(S, g, p, m)
    st == 1 && return first_legal(m)
    st != 0 && return tuned_action(S, C, P, g, m)
    r0 = Int(CUDA.atomic_add!(pointer(T.cnt, 2), Int32(n)))
    r0 + n > length(T.act) && return BP_RETRY
    k = Int(CUDA.atomic_add!(pointer(T.cnt, 1), Int32(1))) + 1
    nc = at_tokens!(S, C, P, W, T, g, k, p, o)
    at_rows!(S, C, P, W, T, g, m, p, o, key, k, r0, n, nc) || return -tuned_action(S, C, P, g, m)
    @inbounds T.gp[g, 1] = Int32(1); @inbounds T.gp[g, 2] = Int32(r0 + 1); @inbounds T.gp[g, 3] = Int32(n)
    return 0
end

@inline at_pending(T, g) = @inbounds T.gp[g, 1] != 0

function at_finish(S, C, P, T, g)
    @inbounds T.gp[g, 1] = Int32(0)
    r1 = Int(@inbounds T.gp[g, 2]); n = Int(@inbounds T.gp[g, 3])
    best_a, best = 0, -Inf32
    for r in r1:r1 + n - 1
        sc = @inbounds T.logit[r]
        sc > best && (best = sc; best_a = Int(@inbounds T.act[r]))
    end
    best_a > 0 && return best_a
    return tuned_action(S, C, P, g, legal_mask(S, C, g))
end

function at_net!(N::AttnNetW, T; hook = nothing)
    c = Array(T.cnt)
    nd = Int(c[1]); R = min(Int(c[2]), length(T.act))
    nd > 0 && at_forward!(N, T, nd, R)
    (hook !== nothing && nd > 0) && hook(T, nd, R)
    fill!(T.cnt, Int32(0))
    return nd
end
