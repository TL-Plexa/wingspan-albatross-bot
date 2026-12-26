const LEAF_NOT_STATE = Set(["leaf", "leaf_seed", "leaf_step", "candidates", "step", "action", "harness_reshuffle",
                            "engine_reshuffle", "events"])

function leaf_dict(text::AbstractString)
    d = Dict{String, String}()
    for l in eachsplit(text, '\n')
        l == "---" && break
        isempty(l) && continue
        i = findfirst(',', l)
        d[String(l[1:i-1])] = String(l[i+1:end])
    end
    return d
end

const NAME2KEYS = let d = Dict{String, Vector{Int}}()
    base = Int[]
    append!(base, (k for k in keys(PCK_NAMES) if k > 0))
    for n in 1:FS_CAP, b in (K_FOOD_RESET_N, K_FOOD_DIE_N, K_FOOD_FOOD_N, K_EGG_DISCARD_N)
        push!(base, b + n)
    end
    for (kb, t) in ((KB_SHARED, KEYS_SHARED), (KB_BASE, KEYS_BASE), (KB_EUR, KEYS_EUR), (KB_OCE, KEYS_OCE), (KB_ASIA, KEYS_ASIA))
        append!(base, kb .+ (1:length(t)))
    end
    for k in base
        push!(get!(d, key_name(k), Int[]), k)
    end
    for k in base, x in (K_DONE_PFX + k, K_DONE_SFX + k)
        n = key_name(x)
        (haskey(d, n) && d[n][1] < K_DONE_PFX) || push!(get!(d, n, Int[]), x)
    end
    d
end
const PFX_TOKENS = ("copy_" => PFX_COPY, "repeat_" => PFX_REPEAT, "white_" => PFX_WHITE)
const PFILE_KB = (KB_BASE, KB_EUR, KB_OCE, KB_ASIA, KB_ASIA, KB_ASIA, KB_ASIA, KB_ASIA, KB_ASIA, KB_ASIA)

function parse_key(s::AbstractString)
    pre = 0
    m = match(r"^pred(\d+)_(.*)$", s)
    if m !== nothing && !haskey(NAME2KEYS, s)
        pre = PFX_PRED * parse(Int, m.captures[1]); s = m.captures[2]
    end
    digs = Int[]
    while true
        haskey(NAME2KEYS, s) && return String(s), pre + foldl((a, x) -> 4a + x, digs; init = 0)
        t = findfirst(p -> startswith(s, p.first), PFX_TOKENS)
        t === nothing && error("unknown pending_choices key: $(s)")
        push!(digs, PFX_TOKENS[t].second); s = s[length(PFX_TOKENS[t].first)+1:end]
    end
end

function key_code(C, name, card)
    ks = NAME2KEYS[name]
    length(ks) == 1 && return ks[1]
    card > 0 && (f = cv(C, card, C_PFILE)) > 0 || error("key $(name) is in several tables and its power is unknown")
    for kb in (PFILE_KB[f], PFILE_KB...)
        i = findfirst(k -> kb < k % K_DONE_PFX < kb + 1000, ks)
        i === nothing || return ks[i]
    end
    error("key $(name) is in no power table (card $(card))")
end

function key_owner(S, C, g, pv, pre)
    pre == 0 && return gi(S, g, F_PPB_P), gi(S, g, F_PPB_K)
    r = pre % PFX_PRED
    if r == 0
        p, k = key_owner(S, C, g, pv, 0)
        own = bird_card(S, g, p, k); m = 0
        for j in 1:n_birds(S, g, p)
            c = bird_card(S, g, p, j)
            (cv(C, c, C_PRED) == 1 && c != own && cv(C, c, C_POW) == 1 && cv(C, c, C_COLOR) == COL_BROWN) && (m |= 1 << (j - 1))
        end
        return p, nth_bit(m, pre ÷ PFX_PRED)
    end
    d = r % 4; par = pre - r + r ÷ 4
    p, k = key_owner(S, C, g, pv, par)
    if d == PFX_WHITE
        v = pv[("_placed_bird", par)]
        q, j = parse.(Int, split(v[2:end], '.'))
        return q, j
    end
    t = parse(Int, pv[(d == PFX_COPY ? "copy_bird" : "repeat_bird", par)]) + 1
    c = bird_card(S, g, p, k)
    return (c == 348 || c == 350 || c == 372 || c == 424) ? (opp(p), t) : (p, t)
end

function key_owner_card(S, C, g, pv, pre)
    p = gi(S, g, F_PPB_P); p == 0 && return 0
    root = bird_card(S, g, p, gi(S, g, F_PPB_K)); i = pre ÷ PFX_PRED; r = pre % PFX_PRED
    if i > 0 && (r == 0 || root == 560)
        m = 0
        for j in 1:n_birds(S, g, p)
            c = bird_card(S, g, p, j)
            (cv(C, c, C_PRED) == 1 && c != root && cv(C, c, C_POW) == 1 && cv(C, c, C_COLOR) == COL_BROWN) && (m |= 1 << (j - 1))
        end
        j = nth_bit(m, i)
        return j == 0 ? 0 : bird_card(S, g, p, j)
    end
    r == 0 && return root
    d = r % 4; par = pre - r + r ÷ 4
    if d == PFX_WHITE
        q, j = parse.(Int, split(pv[("_placed_bird", par)][2:end], '.'))
        return bird_card(S, g, q, j)
    end
    c = key_owner_card(S, C, g, pv, par)
    (d == PFX_COPY && c in (460, 520, 581, 560)) && return parse(Int, pv[("_fan_run_card", par)][2:end])
    t = parse(Int, pv[(d == PFX_COPY ? "copy_bird" : "repeat_bird", par)]) + 1
    return bird_card(S, g, c in (348, 350, 372, 424) ? opp(p) : p, t)
end

function parse_pcval(v::AbstractString)
    v == "T" && return T_BOOL, 1, Int[]
    v == "F" && return T_BOOL, 0, Int[]
    v == "N" && return T_NOTHING, 0, Int[]
    occursin(r"^-?\d+$", v) && return T_INT, parse(Int, v), Int[]
    if startswith(v, "?String:")
        return T_STR, 0, [findfirst(==(x), DICE_NAMES) for x in split(v[9:end], "__")]
    end
    m = match(r"^P(\d+)\.(\d+)$", v)
    m !== nothing && return T_BIRD, 100 * parse(Int, m.captures[1]) + parse(Int, m.captures[2]), Int[]
    if startswith(v, "{")
        els = split(v[2:end-1], ';'; keepempty = false)
        pool = Int[]
        for e in els
            f, n = split(e[2:end], ':'); push!(pool, parse(Int, f), parse(Int, n))
        end
        return T_DFOOD, 0, pool
    end
    if startswith(v, "[")
        els = split(v[2:end-1], ';'; keepempty = false)
        isempty(els) && return T_LINT, 0, Int[]
        c = els[1][1]
        c == 'P' && return T_LBIRD, 0, [(x = match(r"^P(\d+)\.(\d+)$", e); 100 * parse(Int, x[1]) + parse(Int, x[2])) for e in els]
        tag = c == 'C' ? T_LCARD : c == 'B' ? T_LBONUS : c == 'F' ? T_LFOOD : c == 'D' ? T_LDIE : T_LINT
        vals = [parse(Int, tag == T_LINT ? e : e[2:end]) for e in els]
        tag == T_LDIE && (vals .+= 1)
        return tag, 0, vals
    end
    t = v[1] == 'F' ? T_FOOD : v[1] == 'H' ? T_HAB : v[1] == 'D' ? T_DIE : v[1] == 'C' ? T_CARD : v[1] == 'B' ? T_BONUS :
        error("unknown pending_choices value: $(v)")
    x = parse(Int, v[2:end])
    return t, t == T_DIE ? x + 1 : x, Int[]
end

function fan_load_leaf!(S, g, d)
    v(k) = haskey(d, k) ? parse.(Int, split(d[k], ('.', ';'))) : Int[]
    one!(f, k) = foreach(x -> si!(S, g, f, x), v(k))
    many!(f0, k) = foreach(((j, x),) -> si!(S, g, f0 + j, x), enumerate(v(k)))
    one!(F_FAN_GAIN, "fan_gain"); one!(F_FAN_TSF, "fan_tsf"); one!(F_FAN_WAG, "fan_wag")
    foreach((f, x) -> si!(S, g, f, x), (F_FAN_UPF, F_FAN_UPE, iFUPC(1), iFUPC(2)), v("fan_upgrade"))
    many!(F_FAN_TILE, "fan_tiles"); many!(F_FAN_REVB, "fan_revealed")
    foreach((f, x) -> si!(S, g, f, x), (F_FAN_TOPN, F_FAN_TOPP), v("fan_top"))
    foreach(b -> fan_bonus_mark!(S, g, b, true), v("fan_bonus_known"))
    return nothing
end

load_leaf!(S, C, g, text::AbstractString) = load_leaf!(S, C, g, leaf_dict(text))
function load_leaf!(S, C, g, d::Dict{String, String})
    S.I[g, :] .= 0; S.U[g, :] .= 0
    I(k) = parse(Int, d[k])
    set!(f, k) = si!(S, g, f, I(k))
    list!(f0, k) = (v = ints(d[k]); for (j, x) in enumerate(v); si!(S, g, f0 + j, x); end; length(v))
    flags(k) = foldl((a, (j, x)) -> a | (x << (j - 1)), enumerate(ints(d[k])); init = 0)
    w(k) = isempty(d[k]) ? UInt64(0) : parse(UInt64, d[k])
    S.U[g, U_RNG] = w("rng_game"); S.U[g, U_RESH] = w("rng_resh")
    set!(F_ROUND, "round"); set!(F_TURN, "turn"); set!(F_CUR, "cur"); set!(F_FIRST, "first"); set!(F_PHASE, "dphase")
    set!(F_PCP, "pcp"); set!(F_OVER, "game_over"); set!(F_WINNER, "winner"); set!(F_NOGOAL, "no_goal_turns")
    for p in 1:2
        q = "p$(p)_"
        list!(F_FOOD + 6 * (p - 1), q * "food")
        si!(S, g, iHLEN(p), list!(F_HAND + HAND_CAP * (p - 1), q * "hand"))
        si!(S, g, iBONLEN(p), list!(F_BON + BON_CAP * (p - 1), q * "bonus"))
        slots = split(d[q * "board"], ';')
        order = ints(d[q * "board_order"])
        for (k, s) in enumerate(order)
            x = parse.(Int, split(slots[s + 1], '.'))
            si!(S, g, iBCARD(p, k), x[1]); si!(S, g, iBEGG(p, k), x[2])
            for f in 1:6
                si!(S, g, iBCF(p, k, f), x[2 + f])
            end
            si!(S, g, iBTUCK(p, k), x[9]); si!(S, g, iBDBL(p, k), x[10]); si!(S, g, iBACT(p, k), x[11])
            length(x) >= 12 && si!(S, g, iBSIDE(p, k), x[12])
            si!(S, g, iBHAB(p, k), s ÷ 5 + 1); si!(S, g, iBCOL(p, k), s % 5)
        end
        si!(S, g, iNB(p), length(order))
        set!(iCUBES(p), q * "cubes")
        list!(F_NECT + 3 * (p - 1), q * "nectar")
        for (r, x) in enumerate(split(d[q * "goal_pts"], ';'))
            x == "-" || si!(S, g, iGP(p, r), parse(Int, x))
        end
        set!(iPDISC(p), q * "pending_discards")
        si!(S, g, iAU(p), flags(q * "actions_used"))
        list!(F_CBH + 3 * (p - 1), q * "cubes_by_hab")
    end
    list!(F_TRAY, "tray")
    si!(S, g, F_DICE_N, list!(F_DICE, "feeder")); si!(S, g, F_DOUT_N, list!(F_DOUT, "feeder_out"))
    for k in 1:gi(S, g, F_DICE_N); ai!(S, g, iDICE(k), 1); end
    for k in 1:gi(S, g, F_DOUT_N); ai!(S, g, iDOUT(k), 1); end
    si!(S, g, F_DECK_N, list!(F_DECK, "deck")); si!(S, g, F_DECK_HEAD, 1)
    si!(S, g, F_DISC_N, list!(F_DISC, "discard"))
    si!(S, g, F_BDECK_N, list!(F_BDECKA, "bonus_deck"))
    si!(S, g, F_BDISC_N, list!(F_BDISC, "bonus_discard"))
    for (r, s) in enumerate(split(d["goals"], ';'))
        si!(S, g, iGOAL(r), parse(Int, s[1:end-1])); si!(S, g, iGSIDE(r), s[end] == 'A' ? 1 : 2)
    end
    set!(F_FS_REM, "food_sel_remaining"); set!(F_ED_REM, "egg_discard_remaining")
    for a in ints(d["valid"])
        a == 0 ? (S.U[g, U_VCA + 2] |= UInt64(1) << 63) : vca_add!(S, g, a)
    end
    set!(F_SETUP_P, "setup_player"); set!(F_SETUP_KEPT, "setup_kept")
    si!(S, g, F_SETUP_BSEL, flags("setup_bonus_sel"))
    si!(S, g, F_SETUP_KC, foldl((a, x) -> 8a + x + 1, ints(d["setup_kept_cards"]); init = 0))
    si!(S, g, F_SETUP_KF, foldl((a, x) -> 8a + x, ints(d["setup_kept_foods"]); init = 0))
    for e in split(d["food_sel_choices"], '|'; keepempty = false)
        m = match(r"^food_(\d+)_(reset|die|food)=(.*)$", e)
        n = parse(Int, m[1])
        m[2] == "reset" ? si!(S, g, iFSR(n), m[3] == "T" ? 2 : 1) :
        m[2] == "die" ? si!(S, g, iFSD(n), parse(Int, m[3]) + 1) : si!(S, g, iFSF(n), parse(Int, m[3]))
    end
    set!(F_GF_BONUS, "pending_food_bonus"); set!(F_GF_AMT, "gain_food_amount"); set!(F_LE_AMT, "lay_eggs_amount")
    set!(F_EP_REM, "egg_place_remaining"); set!(F_ED_TGT, "egg_discard_target"); set!(F_EB_USED, "egg_bonus_used")
    set!(F_DC_AMT, "draw_cards_amount"); set!(F_DC_REM, "draw_card_remaining"); set!(F_PEGG, "pending_egg_cost")
    if d["pending_play_bird"] != "0"
        x = parse.(Int, split(d["pending_play_bird"], '.'))
        si!(S, g, F_PB_CARD, x[1]); si!(S, g, F_PB_HAB, x[2]); si!(S, g, F_PB_COL, x[3])
    end
    set!(F_PPB_HAB, "ppb_habitat"); set!(F_PPB_HIDX, "ppb_hand_idx")
    set!(F_PF_CARD, "pf_card"); set!(F_PF_HAB, "pf_habitat")
    for (f, x) in enumerate(split(d["pf_selection"], ';'))
        x == "-" || si!(S, g, iPFS(f), parse(Int, x))
    end
    list!(F_FGT, "food_gained_turn")
    si!(S, g, F_ELT, foldl((a, s) -> a | (1 << s), ints(d["eggs_laid_turn"]); init = 0))
    set!(F_EPP, "end_phase_player"); set!(F_EPB, "end_phase_bird")
    act = gi(S, g, F_PHASE) == PH_END_ROUND ? "activated_teals" : "activated_yellows"
    si!(S, g, F_ACTIVATED, foldl((a, k) -> a | (1 << (k - 1)), ints(d[act]); init = 0))
    set!(F_ACT_HAB, "activation_habitat"); set!(F_ACT_COL, "activation_column")
    bref(s) = s == "0" ? (0, 0) : Tuple(parse.(Int, split(s, '.')))
    pp, pk = bref(d["pending_power_bird"]); si!(S, g, F_PPB_P, pp); si!(S, g, F_PPB_K, pk)
    pq = split(d["pink_queue"], ';'; keepempty = false)
    for (i, s) in enumerate(pq)
        p, k = bref(s); si!(S, g, iPQP(i), p); si!(S, g, iPQK(i), k)
    end
    si!(S, g, F_PQ_N, length(pq))
    ev(k) = [findfirst(==(x), PT_NAMES) for x in split(d[k], ';'; keepempty = false)]
    for (i, e) in enumerate(ev("pink_trigger_action")); si!(S, g, iPTAL(i), e); end
    si!(S, g, F_PTA, length(ev("pink_trigger_action")))
    for (i, e) in enumerate(ev("last_action_type")); si!(S, g, iLATL(i), e); end
    si!(S, g, F_LAT, length(ev("last_action_type")))
    set!(F_RESUME, "resume_brown"); set!(F_TST, "turn_start_tucked")
    haskey(d, "tucked_discarded") && set!(F_TDISC, "tucked_discarded")
    haskey(d, "inv_feeder_turn") && set!(F_INVFEED, "inv_feeder_turn")
    haskey(d, "play_order") && set!(F_ORDER, "play_order")
    if haskey(d, "temp_cards")
        TEMP_CARDS || error("leaf with temp_cards: start with WZ_TEMP_CARDS=1")
        for (j, s) in enumerate(split(d["temp_cards"], ';'))
            v = parse.(Int, split(s, '.')); c, x, b = v; si!(S, g, iTEMP(j), c + TEMP_G * x + 8192b)
            length(v) >= 4 && si!(S, g, iTBIRD(x), v[4])
        end
    end
    FANPACKS ? fan_load_leaf!(S, g, d) : any(k -> haskey(d, k), FAN_FIELDS) && error("leaf with fan pack fields: start with WZ_FANPACKS")
    check_pool(C, [gi(S, g, f) for f in [[iHAND(p, k) for p in 1:2 for k in 1:gi(S, g, iHLEN(p))]; [iBCARD(p, k) for p in 1:2 for k in 1:gi(S, g, iNB(p))];
                                         iTRAY.(1:3); iDECK.(1:gi(S, g, F_DECK_N)); iDISC.(1:gi(S, g, F_DISC_N))]], "leaf")
    for p in 1:2
        m = 0
        for c in ints(d["pink_used_p$(p)"])
            k = findfirst(k -> gi(S, g, iBCARD(p, k)) == c, 1:gi(S, g, iNB(p)))
            k === nothing && error("pink_used card $(c) not on player $(p)'s board")
            m |= 1 << (k - 1)
        end
        si!(S, g, iPINKUSED(p), m)
    end
    pv = Dict{Tuple{String, Int}, String}()
    ents = Tuple{String, Int, String}[]
    for e in split(d["pchoices"], '|'; keepempty = false)
        ks, vs = split(e, '='; limit = 2)
        (ks == "kept_card_indices" || ks == "kept_food_types") && continue
        nm, pf = parse_key(ks)
        pv[(nm, pf)] = vs; push!(ents, (nm, pf, vs))
    end
    function code(nm, pf)
        (!SPLIT_KEYS && occursin(r"^(_done_)?(egg_bird_remove|food_\d_give|p\d_bird_remove|tray_card_behind)$", nm)) &&
            error("leaf with key $(nm): start with WZ_SPLIT_KEYS=1")
        length(NAME2KEYS[nm]) == 1 && return NAME2KEYS[nm][1]
        FANPACKS && return key_code(C, nm, key_owner_card(S, C, g, pv, pf))
        o = key_owner(S, C, g, pv, pf)
        return key_code(C, nm, o[1] == 0 ? 0 : bird_card(S, g, o[1], o[2]))
    end
    pck = d["pck"]
    if !isempty(pck)
        k = findfirst(==(pck), PCK_NAMES)
        if k !== nothing
            si!(S, g, F_PCK, k)
        elseif occursin(r"^food_\d+_(reset|die|food)$", pck)
            si!(S, g, F_PCK, endswith(pck, "_reset") ? K_FOOD_RESET : endswith(pck, "_die") ? K_FOOD_DIE : K_FOOD_FOOD)
        elseif occursin(r"^egg_discard_\d+$", pck)
            si!(S, g, F_PCK, K_EGG_DISCARD)
        else
            nm, pf = parse_key(pck)
            si!(S, g, F_PCK, code(nm, pf)); si!(S, g, F_PCKP, pf); set!(F_PCT, "pct")
        end
    end
    for (nm, pf, vs) in ents
        k = code(nm, pf)
        t, v, pool = parse_pcval(vs)
        j = gi(S, g, F_PCL_N)
        if t >= T_LINT && t != T_BIRD
            for (m, x) in enumerate(pool); si!(S, g, iPCL(j + m), x); end
            si!(S, g, F_PCL_N, j + length(pool))
            pc_put!(S, g, k, pf, 0, t, j, t == T_DFOOD ? length(pool) ÷ 2 : length(pool))
        else
            pc_put!(S, g, k, pf, 0, t, v)
        end
    end
    return S
end
