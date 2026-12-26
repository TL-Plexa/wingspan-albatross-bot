const PCK_NAMES = Dict(K_NONE => "", K_SETUP_ITEM => "setup_item", K_SETUP_BONUS => "setup_bonus",
                       K_EGG_PAY => "egg_payment", K_SEL_TEAL => "select_teal", K_SEL_YELLOW => "select_yellow",
                       K_ON_TOP => "play_on_top", K_ON_TOP_BIRD => "play_on_top_bird",
                       K_SIDEWAYS => "play_sideways")
const PCT_OF_KEY = Dict(K_NONE => 0, K_SETUP_ITEM => 1, K_SETUP_BONUS => 5, K_EGG_PAY => 2, K_FOOD_RESET => 7,
                        K_FOOD_DIE => 9, K_FOOD_FOOD => 3, K_EGG_DISCARD => 1, K_SEL_TEAL => 2, K_SEL_YELLOW => 2,
                        K_ON_TOP => 7, K_ON_TOP_BIRD => 2, K_SIDEWAYS => 7)

mask_hex(m::NTuple{3, UInt64}) = string(m[3], base = 16, pad = 9) * string(m[2], base = 16, pad = 16) * string(m[1], base = 16, pad = 16)

jl(v) = join(v, ';')
digits_list(v) = (d = Int[]; while v > 0; pushfirst!(d, v % 8); v ÷= 8; end; d)

function key_name(k)
    k < 20 && return PCK_NAMES[k]
    k < 40 && return "food_$(k - K_FOOD_RESET_N)_reset"
    k < 60 && return "food_$(k - K_FOOD_DIE_N)_die"
    k < 80 && return "food_$(k - K_FOOD_FOOD_N)_food"
    k < 100 && return "egg_discard_$(k - K_EGG_DISCARD_N)"
    k >= K_DONE_SFX && return key_name(k - K_DONE_SFX) * "_done"
    k >= K_DONE_PFX && return "_done_" * key_name(k - K_DONE_PFX)
    k > KB_ASIA && return KEYS_ASIA[k - KB_ASIA]
    k > KB_OCE && return KEYS_OCE[k - KB_OCE]
    k > KB_EUR && return KEYS_EUR[k - KB_EUR]
    k > KB_BASE && return KEYS_BASE[k - KB_BASE]
    return KEYS_SHARED[k - KB_SHARED]
end
function pfx_string(x)
    s = ""; r = x % PFX_PRED
    while r > 0
        s = ("copy_", "repeat_", "white_")[r % 4] * s
        r ÷= 4
    end
    x >= PFX_PRED && (s = "pred$(x ÷ PFX_PRED)_" * s)
    return s
end
const DICE_NAMES = ("DICE_FISH", "DICE_RODENT", "DICE_INVERTEBRATE", "DICE_INVERTEBRATE_SEED", "DICE_FRUIT_NECTAR",
                    "DICE_SEED_NECTAR")

function pck_string(S, g)
    k = gi(S, g, F_PCK)
    k == K_FOOD_RESET && return "food_$(gi(S, g, F_FS_REM))_reset"
    k == K_FOOD_DIE && return "food_$(gi(S, g, F_FS_REM))_die"
    k == K_FOOD_FOOD && return "food_$(gi(S, g, F_FS_REM))_food"
    k == K_EGG_DISCARD && return "egg_discard_$(gi(S, g, F_ED_REM))"
    k >= KB_SHARED && return pfx_string(gi(S, g, F_PCKP)) * key_name(k)
    return PCK_NAMES[k]
end

function pc_value_string(S, g, i)
    t = gi(S, g, iPCT(i)); v = gi(S, g, iPCV(i)); n = gi(S, g, iPCLEN(i))
    el(tt, x) = tt == T_LCARD ? "C$(x)" : tt == T_LBONUS ? "B$(x)" : tt == T_LFOOD ? "F$(x)" : tt == T_LDIE ? "D$(x - 1)" : string(x)
    t == T_INT && return string(v)
    t == T_BOOL && return v == 1 ? "T" : "F"
    t == T_NOTHING && return "N"
    t == T_FOOD && return "F$(v)"
    t == T_HAB && return "H$(v)"
    t == T_DIE && return "D$(v - 1)"
    t == T_CARD && return "C$(v)"
    t == T_BONUS && return "B$(v)"
    t == T_DFOOD && return "{" * jl(sort(["F$(gi(S, g, iPCL(v + 2m - 1))):$(gi(S, g, iPCL(v + 2m)))" for m in 1:n])) * "}"
    t <= T_LDIE && return "[" * jl(el(t, gi(S, g, iPCL(v + m))) for m in 1:n) * "]"
    t == T_STR && return "?String:" * join((DICE_NAMES[gi(S, g, iPCL(v + m))] for m in 1:n), "__")
    t == T_LBIRD && return "[" * jl("P$(x ÷ 100).$(x % 100)" for x in (gi(S, g, iPCL(v + m)) for m in 1:n)) * "]"
    t == T_BIRD && return "P$(v ÷ 100).$(v % 100)"
    return "?tag$(t)"
end

function pchoices_string(S, g)
    kv = String[]
    kc = gi(S, g, F_SETUP_KC); kf = gi(S, g, F_SETUP_KF)
    kc != 0 && push!(kv, "kept_card_indices=[" * jl(x - 1 for x in digits_list(kc)) * "]")
    kf != 0 && push!(kv, "kept_food_types=[" * jl("F$(x)" for x in digits_list(kf)) * "]")
    for i in 1:gi(S, g, F_PC_N)
        gi(S, g, iPCVOL(i)) == 0 || continue
        push!(kv, pfx_string(gi(S, g, iPCP(i))) * key_name(gi(S, g, iPCK(i))) * "=" * pc_value_string(S, g, i))
    end
    return join(sort!(kv, by = x -> split(x, '=')[1]), '|')
end

birdref(p, k) = p == 0 ? "0" : "$(p).$(k)"
function events_string(S, g)
    ev = String[]
    for i in 1:gi(S, g, F_EV_N)
        c = gi(S, g, iEVC(i)); o = gi(S, g, iEVO(i))
        os = o == R_SUCCESS ? "s" : o == R_FAIL ? "f" : o == R_NOTTRIG ? "n" :
             o == R_CHOICE ? "c=" * pfx_string(gi(S, g, iEVP(i))) * key_name(gi(S, g, iEVK(i))) : "x$(o)"
        push!(ev, "$(c):$(cv(LOADED_C[], c, C_COLOR)):$(os)")
    end
    return jl(ev)
end
const LOADED_C = Ref{Matrix{Int32}}(zeros(Int32, 0, 0))

const FAN_FIELDS = ("fan_gain", "fan_tsf", "fan_upgrade", "fan_tiles", "fan_revealed", "fan_wag", "fan_top", "fan_bonus_known")
function fan_digest!(d, S, g)
    G(f) = gi(S, g, f)
    G(F_FAN_GAIN) != 0 && (d["fan_gain"] = string(G(F_FAN_GAIN)))
    G(F_FAN_TSF) != 0 && (d["fan_tsf"] = string(G(F_FAN_TSF)))
    u = (G(F_FAN_UPF), G(F_FAN_UPE), G(iFUPC(1)), G(iFUPC(2)))
    any(!=(0), u) && (d["fan_upgrade"] = join(u, '.'))
    any(r -> G(iFTILE(r)) != 0, 1:4) && (d["fan_tiles"] = jl(G(iFTILE(r)) for r in 1:4))
    G(iFREVB(1)) != 0 && (d["fan_revealed"] = jl(G(iFREVB(j)) for j in 1:4 if G(iFREVB(j)) != 0))
    G(F_FAN_WAG) != 0 && (d["fan_wag"] = string(G(F_FAN_WAG)))
    G(F_FAN_TOPN) != 0 && (d["fan_top"] = "$(G(F_FAN_TOPN)).$(G(F_FAN_TOPP))")
    k = [b for b in 1:BDECK_CAP if fan_bonus_known(S, g, b)]
    isempty(k) || (d["fan_bonus_known"] = jl(k))
    return d
end
function check_pool(C, ids, what)
    bad = [c for c in ids if c > size(C, 1) || (FANPACKS && c > 0 && C[c, C_HAB] == 0)]
    isempty(bad) || error("$(what) with card $(bad[1]): not in the card table of this run (WZ_FANPACKS = \"$(get(ENV, "WZ_FANPACKS", ""))\")")
    return nothing
end

function digest(S, C, g)
    d = Dict{String, String}()
    LOADED_C[] = C
    G(f) = gi(S, g, f)
    d["phase"] = d["dphase"] = string(G(F_PHASE))
    d["actor"] = string(acting_player(S, g))
    d["mask"] = mask_hex(legal_mask(S, C, g))
    d["harness_reshuffle"] = string(G(F_RESH) & 1)
    d["engine_reshuffle"] = string((G(F_RESH) >> 1) & 1)
    d["round"] = string(G(F_ROUND)); d["turn"] = string(G(F_TURN)); d["cur"] = string(G(F_CUR))
    d["first"] = string(G(F_FIRST)); d["pcp"] = string(G(F_PCP))
    d["s1"] = string(calculate_score(S, C, g, 1)); d["s2"] = string(calculate_score(S, C, g, 2))
    d["game_over"] = string(G(F_OVER)); d["winner"] = string(G(F_WINNER)); d["no_goal_turns"] = string(G(F_NOGOAL))
    for p in 1:2
        q = "p$(p)_"
        d[q * "food"] = jl(G(iFOOD(p, f)) for f in 1:6)
        d[q * "hand"] = jl(G(iHAND(p, k)) for k in 1:G(iHLEN(p)))
        d[q * "bonus"] = jl(G(iBON(p, k)) for k in 1:G(iBONLEN(p)))
        slots = fill("0.0.0.0.0.0.0.0.0.0.0", 15)
        order = Int[]
        for k in 1:G(iNB(p))
            s = 5 * (G(iBHAB(p, k)) - 1) + G(iBCOL(p, k))
            push!(order, s)
            slots[s + 1] = join((G(iBCARD(p, k)), G(iBEGG(p, k)), (G(iBCF(p, k, f)) for f in 1:6)..., G(iBTUCK(p, k)),
                                 G(iBDBL(p, k)), G(iBACT(p, k))), '.') * (G(iBSIDE(p, k)) == 1 ? ".1" : "")
        end
        d[q * "board"] = jl(slots)
        d[q * "board_order"] = jl(order)
        d[q * "cubes"] = string(G(iCUBES(p)))
        d[q * "nectar"] = jl(G(iNECT(p, h)) for h in 1:3)
        scored(r) = r < G(F_ROUND) || G(F_OVER) == 1 || G(F_PHASE) == PH_END_GAME
        d[q * "goal_pts"] = jl(scored(r) ? string(G(iGP(p, r))) : "-" for r in 1:4)
        d[q * "pending_discards"] = string(G(iPDISC(p)))
        d[q * "actions_used"] = jl((G(iAU(p)) >> b) & 1 for b in 0:3)
        d[q * "cubes_by_hab"] = jl(G(iCBH(p, h)) for h in 1:3)
    end
    d["tray"] = jl(G(iTRAY(k)) for k in 1:3)
    d["feeder"] = jl(G(iDICE(k)) - 1 for k in 1:G(F_DICE_N))
    d["feeder_out"] = jl(G(iDOUT(k)) - 1 for k in 1:G(F_DOUT_N))
    h0 = G(F_DECK_HEAD); n = G(F_DECK_N)
    d["deck_len"] = string(n)
    d["deck_next5"] = jl(G(iDECK(h0 + k - 1)) for k in 1:min(5, n))
    d["discard"] = jl(G(iDISC(k)) for k in 1:G(F_DISC_N))
    d["bonus_deck_len"] = string(G(F_BDECK_N))
    d["bonus_discard"] = jl(G(iBDISC(k)) for k in 1:G(F_BDISC_N))
    d["goals"] = jl(string(G(iGOAL(r)), G(iGSIDE(r)) == 1 ? "A" : "B") for r in 1:4)
    d["pck"] = pck_string(S, g)
    d["pct"] = string(G(F_PCK) >= KB_SHARED ? G(F_PCT) : PCT_OF_KEY[G(F_PCK)])
    m = vca_mask(S, g)
    va = [a for a in 1:NUM_ACTIONS if (m[(a - 1) >> 6 + 1] >> ((a - 1) & 63)) & 1 == 1]
    (m[3] >> 63) & 1 == 1 && pushfirst!(va, 0)
    d["valid"] = jl(va)
    d["pchoices"] = pchoices_string(S, g)
    d["setup_player"] = string(G(F_SETUP_P)); d["setup_kept"] = string(G(F_SETUP_KEPT))
    d["setup_bonus_sel"] = jl((G(F_SETUP_BSEL) >> b) & 1 for b in 0:1)
    d["setup_kept_cards"] = jl(x - 1 for x in digits_list(G(F_SETUP_KC)))
    d["setup_kept_foods"] = jl(digits_list(G(F_SETUP_KF)))
    d["food_sel_remaining"] = string(G(F_FS_REM))
    kv = String[]
    for n in 1:FS_CAP
        G(iFSD(n)) > 0 && push!(kv, "food_$(n)_die=$(G(iFSD(n)) - 1)")
        G(iFSF(n)) > 0 && push!(kv, "food_$(n)_food=$(G(iFSF(n)))")
        G(iFSR(n)) > 0 && push!(kv, "food_$(n)_reset=$(G(iFSR(n)) == 2 ? "T" : "F")")
    end
    d["food_sel_choices"] = join(sort(kv), '|')
    d["pending_food_bonus"] = string(G(F_GF_BONUS)); d["gain_food_amount"] = string(G(F_GF_AMT))
    d["lay_eggs_amount"] = string(G(F_LE_AMT)); d["egg_place_remaining"] = string(G(F_EP_REM))
    d["egg_discard_remaining"] = string(G(F_ED_REM)); d["egg_discard_target"] = string(G(F_ED_TGT))
    d["egg_bonus_used"] = string(G(F_EB_USED)); d["draw_cards_amount"] = string(G(F_DC_AMT))
    d["draw_card_remaining"] = string(G(F_DC_REM)); d["draw_sel_remaining"] = "0"; d["pending_draw_bonus"] = "0"
    d["pending_egg_cost"] = string(G(F_PEGG))
    d["pending_play_bird"] = G(F_PB_CARD) == 0 ? "0" : "$(G(F_PB_CARD)).$(G(F_PB_HAB)).$(G(F_PB_COL))"
    d["ppb_habitat"] = string(G(F_PPB_HAB)); d["ppb_hand_idx"] = string(G(F_PPB_HIDX))
    G(F_ORDER) != 0 && (d["play_order"] = string(G(F_ORDER)))
    (TEMP_CARDS && G(iTEMP(1)) != 0) && (d["temp_cards"] = jl("$(G(iTEMP(j)) & TEMP_ID).$((G(iTEMP(j)) >> TEMP_S) & TEMP_GM).$(G(iTEMP(j)) >> 13).$(G(iTBIRD((G(iTEMP(j)) >> TEMP_S) & TEMP_GM)))" for j in 1:TEMP_CAP if G(iTEMP(j)) != 0))
    FANPACKS && fan_digest!(d, S, g)
    c = G(F_PF_CARD)
    if c == 0
        d["pf_cost"] = ""; d["pf_remaining"] = jl(fill("-", 6)); d["pf_wild_remaining"] = "0"; d["pf_is_or"] = "0"
    else
        fc = [cv(C, c, C_FC + j) for j in 0:6]; isor = cv(C, c, C_OR)
        d["pf_cost"] = jl(vcat(fc, isor))
        d["pf_remaining"] = isor == 1 ? jl(fc[f] > 0 ? "1" : "-" for f in 1:6) : jl(fc[1:6])
        d["pf_wild_remaining"] = string(isor == 1 ? 1 : fc[7]); d["pf_is_or"] = string(isor)
    end
    d["pf_habitat"] = string(G(F_PF_HAB)); d["pf_card"] = string(c)
    d["pf_selection"] = jl(G(iPFS(f)) > 0 ? string(G(iPFS(f))) : "-" for f in 1:6)
    d["food_gained_turn"] = jl(G(iFGT(f)) for f in 1:6)
    d["eggs_laid_turn"] = jl(s for s in 0:14 if (G(F_ELT) >> s) & 1 == 1)
    d["end_phase_player"] = string(G(F_EPP)); d["end_phase_bird"] = string(G(F_EPB))
    act = jl(k for k in 1:15 if (G(F_ACTIVATED) >> (k - 1)) & 1 == 1)
    d["activated_teals"] = G(F_PHASE) == PH_END_ROUND ? act : ""
    d["activated_yellows"] = G(F_PHASE) == PH_END_GAME ? act : ""
    d["activation_habitat"] = string(G(F_ACT_HAB)); d["activation_column"] = string(G(F_ACT_COL))
    d["pending_power_bird"] = birdref(G(F_PPB_P), G(F_PPB_K))
    d["pink_queue"] = jl(birdref(G(iPQP(i)), G(iPQK(i))) for i in 1:G(F_PQ_N))
    d["pink_trigger_action"] = jl(PT_NAMES[G(iPTAL(i))] for i in 1:G(F_PTA))
    d["last_action_type"] = jl(PT_NAMES[G(iLATL(i))] for i in 1:G(F_LAT))
    d["turn_start_tucked"] = string(G(F_TST))
    d["tucked_discarded"] = string(G(F_TDISC))
    d["inv_feeder_turn"] = string(G(F_INVFEED))
    d["rng_game"] = string(S.U[g, U_RNG]); d["rng_resh"] = string(S.U[g, U_RESH])
    d["resume_brown"] = string(G(F_RESUME))
    for p in 1:2
        d["pink_used_p$(p)"] = jl(sort([G(iBCARD(p, k)) for k in 1:15 if (G(iPINKUSED(p)) >> (k - 1)) & 1 == 1]))
    end
    d["draw_sel_choices"] = ""
    d["events"] = events_string(S, g)
    return d
end

deal_powers(deal) = ints(get(deal, "powers", ""))

read_deal(path) = Dict(String(split(l, ',', limit = 2)[1]) => String(split(l, ',', limit = 2)[2]) for l in readlines(path)[2:end] if !isempty(l))
ints(s) = isempty(s) ? Int[] : parse.(Int, split(s, ';'))

function from_oracle!(S, C, g, deal::Dict)
    S.I[g, :] .= 0; S.U[g, :] .= 0
    S.U[g, U_RNG] = parse(UInt64, deal["game_rng_seed"])
    S.U[g, U_RESH] = parse(UInt64, deal["reshuffle_rng_seed"])
    deck = ints(deal["deck"])
    length(deck) <= DECK_CAP || error("deal with a deck of $(length(deck)) cards: DECK_CAP is $(DECK_CAP) (WZ_FANPACKS = \"$(get(ENV, "WZ_FANPACKS", ""))\")")
    check_pool(C, vcat(deck, ints(deal["p1_hand"]), ints(deal["p2_hand"]), ints(deal["tray"])), "deal")
    for (k, c) in enumerate(deck)
        si!(S, g, iDECK(k), c)
    end
    si!(S, g, F_DECK_HEAD, 1); si!(S, g, F_DECK_N, length(deck))
    bd = ints(deal["bonus_deck"])
    for (k, b) in enumerate(bd)
        si!(S, g, iBDECKA(k), b)
    end
    si!(S, g, F_BDECK_N, length(bd))
    for p in 1:2
        h = ints(deal["p$(p)_hand"])
        for (k, c) in enumerate(h)
            si!(S, g, iHAND(p, k), c)
        end
        si!(S, g, iHLEN(p), length(h))
        b = ints(deal["p$(p)_bonus_options"])
        for (k, c) in enumerate(b)
            si!(S, g, iBON(p, k), c)
        end
        si!(S, g, iBONLEN(p), length(b))
        for (f, v) in enumerate(ints(deal["p$(p)_food"]))
            si!(S, g, iFOOD(p, f), v)
        end
        si!(S, g, iCUBES(p), parse(Int, deal["p$(p)_cubes"]))
    end
    for (k, c) in enumerate(ints(deal["tray"]))
        si!(S, g, iTRAY(k), c)
    end
    fd = ints(deal["feeder"])
    for (k, f) in enumerate(fd)
        si!(S, g, iDICE(k), f + 1)
    end
    si!(S, g, F_DICE_N, length(fd))
    fo = ints(deal["feeder_out"])
    for (k, f) in enumerate(fo)
        si!(S, g, iDOUT(k), f + 1)
    end
    si!(S, g, F_DOUT_N, length(fo))
    for (r, s) in enumerate(split(deal["goals"], ';'))
        si!(S, g, iGOAL(r), parse(Int, s[1:end-1])); si!(S, g, iGSIDE(r), s[end] == 'A' ? 1 : 2)
    end
    si!(S, g, F_ROUND, parse(Int, deal["round"])); si!(S, g, F_TURN, parse(Int, deal["turn"]))
    si!(S, g, F_CUR, parse(Int, deal["cur"])); si!(S, g, F_FIRST, parse(Int, deal["first"]))
    si!(S, g, F_SETUP_P, parse(Int, deal["setup_player"]))
    si!(S, g, F_PHASE, PH_SETUP)
    si!(S, g, F_PPB_HIDX, -1); si!(S, g, F_ACT_COL, -1)
    start_setup!(S, C, g)
    return S
end

function read_trace(path)
    lines = readlines(path)
    hdr = String.(split(lines[1], ','))
    rows = [String.(split(l, ',')) for l in lines[2:end] if !isempty(l)]
    return hdr, rows
end
