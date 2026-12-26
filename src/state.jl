using CUDA
using CUDA: Adapt

const FAN_SLUGS = ("uk", "asia", "europe", "us", "ca", "nz")
const FAN_SETS = ("promoUK", "promoAsia", "promoEurope", "promoUS", "promoCA", "promoNZ")
function fan_parse(s)
    w = filter(!isempty, strip.(split(lowercase(s), ',')))
    for x in w
        (x in FAN_SLUGS || x == "live" || x == "all") || error("WZ_FANPACKS: unknown word \"$(x)\" (uk, asia, europe, us, ca, nz, live, all)")
    end
    return ntuple(i -> FAN_SLUGS[i] in w || "all" in w || (i <= 4 && "live" in w), 6)
end
const FAN_PACKS = fan_parse(get(ENV, "WZ_FANPACKS", ""))
const FANPACKS = any(FAN_PACKS)
const FAN_ID0 = 448; const FAN_MAXID = 597
@inline is_fan(c) = c >= FAN_ID0

const HAND_CAP = 64
const DECK_CAP = FANPACKS ? 446 + 25 * count(FAN_PACKS) : 446
const BOARD_CAP = 15
const FS_CAP = 8
const BON_CAP = 16
const BDECK_CAP = 43
const PC_CAP = 64
const PCL_CAP = 64
const PQ_CAP = 16
const EV_CAP = 16
const LAT_CAP = FANPACKS ? 21 : 11
const FR_CAP = 6

const F_ROUND = 1; const F_TURN = 2; const F_CUR = 3; const F_FIRST = 4; const F_PHASE = 5
const F_PCP = 6
const F_OVER = 7
const F_WINNER = 8
const F_NOGOAL = 9
const F_PCK = 10
const F_SETUP_P = 11
const F_SETUP_KEPT = 12
const F_SETUP_KC = 13
const F_PPB_HAB = 14
const F_PPB_HIDX = 15
const F_PEGG = 16
const F_PB_CARD = 17; const F_PB_HAB = 18; const F_PB_COL = 19
const F_PF_CARD = 20; const F_PF_HAB = 21
const F_GF_AMT = 22
const F_GF_BONUS = 23
const F_FS_REM = 24
const F_SETUP_KF = 25
const F_SETUP_BSEL = 26
const F_LAT = 27
const F_LE_AMT = 28
const F_EP_REM = 29
const F_EB_USED = 30
const F_ED_REM = 31
const F_ED_TGT = 32
const F_DC_AMT = 33
const F_DC_REM = 34
const F_DICE_N = 35
const F_DECK_HEAD = 36
const F_DECK_N = 37
const F_DISC_N = 38
const F_EPP = 39
const F_ACTIVATED = 40
const F_ERR = 41
const F_ACT_HAB = 42
const F_ACT_COL = 43
const F_ELT = 44
const F_DOUT_N = 45
const F_BDISC_N = 46
const F_BDECK_N = 47
const F_RESH = 48
const F_PCT = 49
const F_PCKP = 50
const F_PPB_P = 51
const F_PPB_K = 52
const F_PTA = 53
const F_RESUME = 54
const F_EPB = 55
const F_PQ_N = 56
const F_PC_N = 57
const F_PCL_N = 58
const F_EV_N = 59
const F_VOL = 60
const F_RQ_KEY = 61
const F_RQ_PFX = 62
const F_RQ_TYPE = 63
const F_RQ_PLAYER = 64
const F_RES_TUCK = 65
const F_DLG_K = 66
const F_DLG_PFX = 67
const F_MARK = 68
const F_INVFEED = 69
const F_TRIG = 70
const F_PCALL_P = 71
const F_PCALL_K = 72
const F_PCALL_PFX = 73
const F_PCALL_RB = 74
const F_PCALL_WV = 75
const F_TST = 76
const F_DLG_DONE = 77
const F_DLG_M = 78
const NS = 78

const F_FOOD = NS
const F_NECT = F_FOOD + 12
const F_CUBES = F_NECT + 6
const F_GP = F_CUBES + 2
const F_AU = F_GP + 8
const F_CBH = F_AU + 2
const F_HLEN = F_CBH + 6
const F_HAND = F_HLEN + 2
const F_BONLEN = F_HAND + 2 * HAND_CAP
const F_BON = F_BONLEN + 2
const F_NB = F_BON + 2 * BON_CAP
const F_BCARD = F_NB + 2
const F_BHAB = F_BCARD + 2 * BOARD_CAP
const F_BCOL = F_BHAB + 2 * BOARD_CAP
const F_BEGG = F_BCOL + 2 * BOARD_CAP
const F_BCF = F_BEGG + 2 * BOARD_CAP
const F_BTUCK = F_BCF + 12 * BOARD_CAP
const F_DICE = F_BTUCK + 2 * BOARD_CAP
const F_DOUT = F_DICE + 5
const F_TRAY = F_DOUT + 5
const F_GOAL = F_TRAY + 3
const F_GSIDE = F_GOAL + 4
const F_PFS = F_GSIDE + 4
const F_FGT = F_PFS + 6
const F_BDISC = F_FGT + 6
const F_FSR = F_BDISC + BDECK_CAP
const F_FSD = F_FSR + FS_CAP
const F_FSF = F_FSD + FS_CAP
const F_DECK = F_FSF + FS_CAP
const F_DISC = F_DECK + DECK_CAP
const F_BACT = F_DISC + DECK_CAP
const F_BDBL = F_BACT + 2 * BOARD_CAP
const F_PDISC = F_BDBL + 2 * BOARD_CAP
const F_PINKUSED = F_PDISC + 2
const F_BDECKA = F_PINKUSED + 2
const F_PCK_K = F_BDECKA + BDECK_CAP
const F_PC_P = F_PCK_K + PC_CAP
const F_PC_T = F_PC_P + PC_CAP
const F_PC_V = F_PC_T + PC_CAP
const F_PC_LEN = F_PC_V + PC_CAP
const F_PC_VOL = F_PC_LEN + PC_CAP
const F_PCL = F_PC_VOL + PC_CAP
const F_PQ_P = F_PCL + PCL_CAP
const F_PQ_K = F_PQ_P + PQ_CAP
const F_EV_CARD = F_PQ_K + PQ_CAP
const F_EV_OUT = F_EV_CARD + EV_CAP
const F_EV_KEY = F_EV_OUT + EV_CAP
const F_EV_PFX = F_EV_KEY + EV_CAP
const F_LATL = F_EV_PFX + EV_CAP
const F_PTAL = F_LATL + LAT_CAP
const F_FRK = F_PTAL + LAT_CAP
const F_FRC = F_FRK + FR_CAP
const F_FRP = F_FRC + FR_CAP
const F_FRW = F_FRP + FR_CAP
const F_FRX = F_FRW + FR_CAP
const F_BSIDE = F_FRX + FR_CAP
const F_TDISC = F_BSIDE + 2 * BOARD_CAP
const F_RES_FOOD = F_TDISC + 1
const F_RES_EGG = F_RES_FOOD + 1
const F_RES_CARD = F_RES_EGG + 1
const F_REC_K = F_RES_CARD + 1
const F_BYF = F_REC_K + 1
const F_BYE = F_BYF + 2 * BOARD_CAP
const F_BYC = F_BYE + 2 * BOARD_CAP
const F_BYP = F_BYC + 2 * BOARD_CAP
const HK_W = FANPACKS ? 38 : 32
const F_HKNOWN = F_BYP + 2 * BOARD_CAP
const F_PRED_HIT = F_HKNOWN + HK_W
const F_PRED_CARRY = F_PRED_HIT + 1
const F_ORDER = F_PRED_CARRY + 1
const TEMP_CARDS = get(ENV, "WZ_TEMP_CARDS", "0") == "1"
const TEMP_CAP = TEMP_CARDS ? 12 : 0
const F_TEMP = F_ORDER
const TEMP_S = FANPACKS ? 10 : 9; const TEMP_G = 1 << TEMP_S; const TEMP_ID = TEMP_G - 1; const TEMP_GM = FANPACKS ? 7 : 15
const F_TBIRD = F_TEMP + TEMP_CAP
const F_FAN = F_TBIRD + TEMP_CAP
const FAN_N = FANPACKS ? 23 : 0
const F_FAN_TRIG2 = F_FAN + 1
const F_FAN_GAIN = F_FAN + 2
const F_FAN_TSF = F_FAN + 3
const F_FAN_UPF = F_FAN + 4
const F_FAN_UPE = F_FAN + 5
const F_FAN_UPC = F_FAN + 5
const F_FAN_SWIFT = F_FAN + 8
const F_FAN_TILE = F_FAN + 8
const F_FAN_REVB = F_FAN + 12
const F_FAN_WAG = F_FAN + 17
const F_FAN_SUBHIT = F_FAN + 18
const F_FAN_TOPN = F_FAN + 19
const F_FAN_TOPP = F_FAN + 20
const F_FAN_BKN = F_FAN + 20
const NF = F_FAN + FAN_N

@inline iTEMP(j) = F_TEMP + j
@inline iTBIRD(i) = F_TBIRD + i
@inline iFUPC(j) = F_FAN_UPC + j
@inline iFTILE(r) = F_FAN_TILE + r
@inline iFREVB(j) = F_FAN_REVB + j
@inline iFOOD(p, f) = F_FOOD + 6 * (p - 1) + f
@inline iNECT(p, h) = F_NECT + 3 * (p - 1) + h
@inline iCUBES(p) = F_CUBES + p
@inline iGP(p, r) = F_GP + 4 * (p - 1) + r
@inline iAU(p) = F_AU + p
@inline iCBH(p, h) = F_CBH + 3 * (p - 1) + h
@inline iHLEN(p) = F_HLEN + p
@inline iHAND(p, k) = F_HAND + HAND_CAP * (p - 1) + k
@inline iBONLEN(p) = F_BONLEN + p
@inline iBON(p, k) = F_BON + BON_CAP * (p - 1) + k
@inline iNB(p) = F_NB + p
@inline iBCARD(p, k) = F_BCARD + BOARD_CAP * (p - 1) + k
@inline iBHAB(p, k) = F_BHAB + BOARD_CAP * (p - 1) + k
@inline iBCOL(p, k) = F_BCOL + BOARD_CAP * (p - 1) + k
@inline iBEGG(p, k) = F_BEGG + BOARD_CAP * (p - 1) + k
@inline iBCF(p, k, f) = F_BCF + 6 * (BOARD_CAP * (p - 1) + k - 1) + f
@inline iBTUCK(p, k) = F_BTUCK + BOARD_CAP * (p - 1) + k
@inline iDICE(k) = F_DICE + k
@inline iDOUT(k) = F_DOUT + k
@inline iTRAY(k) = F_TRAY + k
@inline iGOAL(r) = F_GOAL + r
@inline iGSIDE(r) = F_GSIDE + r
@inline iPFS(f) = F_PFS + f
@inline iFGT(f) = F_FGT + f
@inline iBDISC(k) = F_BDISC + k
@inline iFSR(n) = F_FSR + n
@inline iFSD(n) = F_FSD + n
@inline iFSF(n) = F_FSF + n
@inline iDECK(k) = F_DECK + k
@inline iDISC(k) = F_DISC + k
@inline iBACT(p, k) = F_BACT + BOARD_CAP * (p - 1) + k
@inline iBDBL(p, k) = F_BDBL + BOARD_CAP * (p - 1) + k
@inline iBSIDE(p, k) = F_BSIDE + BOARD_CAP * (p - 1) + k
@inline iBYF(p, k) = F_BYF + BOARD_CAP * (p - 1) + k
@inline iBYE(p, k) = F_BYE + BOARD_CAP * (p - 1) + k
@inline iBYC(p, k) = F_BYC + BOARD_CAP * (p - 1) + k
@inline iBYP(p, k) = F_BYP + BOARD_CAP * (p - 1) + k
@inline function by_set!(S, g, p, k, f, e, c, t)
    si!(S, g, iBYF(p, k), f); si!(S, g, iBYE(p, k), e); si!(S, g, iBYC(p, k), c); si!(S, g, iBYP(p, k), t)
end
@inline by_copy!(S, g, p, k, q, j) =
    by_set!(S, g, p, k, gi(S, g, iBYF(q, j)), gi(S, g, iBYE(q, j)), gi(S, g, iBYC(q, j)), gi(S, g, iBYP(q, j)))
@inline hk_word(c) = F_HKNOWN + ((c - 1) >> 4) + 1
@inline hk_known(S, g, c) = 1 <= c <= 16 * HK_W && (gi(S, g, hk_word(c)) >> ((c - 1) & 15)) & 1 == 1
@inline function hk_set!(S, g, c)
    1 <= c <= 16 * HK_W && si!(S, g, hk_word(c), gi(S, g, hk_word(c)) | (1 << ((c - 1) & 15)))
    return nothing
end
@inline function hk_clear!(S, g, c)
    1 <= c <= 16 * HK_W && si!(S, g, hk_word(c), gi(S, g, hk_word(c)) & ~(1 << ((c - 1) & 15)))
    return nothing
end
@inline iPDISC(p) = F_PDISC + p
@inline iPINKUSED(p) = F_PINKUSED + p
@inline iBDECKA(k) = F_BDECKA + k
@inline iPCK(i) = F_PCK_K + i
@inline iPCP(i) = F_PC_P + i
@inline iPCT(i) = F_PC_T + i
@inline iPCV(i) = F_PC_V + i
@inline iPCLEN(i) = F_PC_LEN + i
@inline iPCVOL(i) = F_PC_VOL + i
@inline iPCL(j) = F_PCL + j
@inline iPQP(i) = F_PQ_P + i
@inline iPQK(i) = F_PQ_K + i
@inline iEVC(i) = F_EV_CARD + i
@inline iEVO(i) = F_EV_OUT + i
@inline iEVK(i) = F_EV_KEY + i
@inline iEVP(i) = F_EV_PFX + i
@inline iLATL(i) = F_LATL + i
@inline iPTAL(i) = F_PTAL + i
@inline iFRK(lv) = F_FRK + lv
@inline iFRC(lv) = F_FRC + lv
@inline iFRP(lv) = F_FRP + lv
@inline iFRW(lv) = F_FRW + lv
@inline iFRX(lv) = F_FRX + lv

const U_RNG = 1
const U_RESH = 2
const U_POL = 3
const U_VCA = 4
const U_RQV = 7
const NU = 9

struct GS{MI, MU}
    I::MI
    U::MU
end
Adapt.@adapt_structure GS

GS(G::Integer) = GS(zeros(Int16, G, NF), zeros(UInt64, G, NU))
to_device(S::GS) = GS(CuArray(S.I), CuArray(S.U))
host_copy(S::GS) = GS(Array(S.I), Array(S.U))
ngames(S::GS) = size(S.I, 1)

@inline gi(S, g, f) = Int(@inbounds S.I[g, f])
@inline si!(S, g, f, v) = (@inbounds S.I[g, f] = v % Int16; nothing)
@inline ai!(S, g, f, d) = si!(S, g, f, gi(S, g, f) + d)
@inline bird_first(S, g, p) = (gi(S, g, F_ORDER) >> (p - 1)) & 1 == 1

const C_VP = 1; const C_NEST = 2; const C_EGGLIM = 3; const C_WING = 4; const C_WILDWING = 5
const C_HAB = 6
const C_FC = 7
const C_OR = 14
const C_COLOR = 15; const C_BEAK = 16; const C_SIDE = 17
const C_ELIG = 18
const C_POW = 19
const C_EXP = 20
const C_PRED = 21; const C_FLOCK = 22; const C_ONTOP = 23; const C_CARDRODENT = 24; const C_SPENDCACHE = 25
const C_PCAT = 26
const C_PFILE = 27
const C_PTRIG = 28
const C_BONUSP = 29
const NCATTR = FANPACKS ? 29 : 28

const CARD_TABLE = joinpath(@__DIR__, "..", "data", "tables", "card_table.csv")
const POWER_CATALOG = joinpath(@__DIR__, "..", "data", "tables", "power_catalog.csv")
const FAN_CARD_TABLE = joinpath(@__DIR__, "..", "data", "tables", "card_table_fanpacks.csv")
const FAN_ATTRS = joinpath(@__DIR__, "..", "data", "tables", "fanpack_attrs.csv")
const PFILE_CODE = Dict("powers_base.jl" => 1, "powers_european.jl" => 2, "powers_oceania.jl" => 3, "powers_asia.jl" => 4)
const PT_NAMES = ("play_bird", "gain_food", "lay_eggs", "draw_cards", "predator_success",
                  "play_bird_forest", "play_bird_grassland", "play_bird_wetland", "gain_food_rodent", "tuck_card", "gain_nectar",
                  "gain_seed", "gain_invertebrate", "draw_bonus", "cache_food", "play_cost_3", "play_white", "play_star_nest",
                  "tuck_flocking", "reset_feeder", "upgrade")

function fan_rows(hdr)
    l = readlines(FAN_CARD_TABLE); h = split(l[1], ',')
    (h[1:end-1] == hdr && h[end] == "pack") || error("card_table_fanpacks.csv: columns differ from card_table.csv (write it again: test/fanpack_tables.py)")
    return filter(r -> FAN_PACKS[findfirst(==(r[end]), FAN_SETS)], [split(x, ',') for x in l[2:end] if !isempty(x)])
end
function fan_load_attrs!(C)
    l = readlines(FAN_ATTRS)
    l[1] == "id,has_bonus_power,file,pink_triggers" || error("fanpack_attrs.csv header")
    for x in l[2:end]
        isempty(x) && continue
        r = split(x, ','); id = parse(Int, r[1])
        C[id, C_HAB] == 0 && continue
        C[id, C_BONUSP] = parse(Int, r[2])
        is_fan(id) || continue
        C[id, C_PFILE] = 4 + findfirst(s -> r[3] == "powers_promo_$(s).jl", FAN_SLUGS)
        for e in split(r[4], ';'; keepempty = false)
            C[id, C_PTRIG] |= 1 << (findfirst(==(e), PT_NAMES) - 1)
        end
    end
    return C
end

function load_card_table(path = CARD_TABLE)
    lines = readlines(path)
    hdr = split(lines[1], ',')
    col(name) = findfirst(==(name), hdr)
    rows = [split(l, ',') for l in lines[2:end] if !isempty(l)]
    num(r, name) = parse(Int, r[col(name)])
    maxid = maximum(num(r, "id") for r in rows)
    C = zeros(Int32, FANPACKS ? max(maxid, FAN_MAXID) : maxid, NCATTR)
    FANPACKS && append!(rows, fan_rows(hdr))
    for r in rows
        id = num(r, "id")
        C[id, C_VP] = num(r, "victory_points"); C[id, C_NEST] = num(r, "nest_type")
        C[id, C_EGGLIM] = num(r, "egg_limit"); C[id, C_WING] = num(r, "wingspan_cm")
        C[id, C_WILDWING] = num(r, "wingspan_wild")
        C[id, C_HAB] = num(r, "forest") + 2 * num(r, "grassland") + 4 * num(r, "wetland")
        for (j, k) in enumerate(("cost_inv", "cost_seed", "cost_fish", "cost_fruit", "cost_rodent", "cost_nectar", "cost_wild"))
            C[id, C_FC + j - 1] = num(r, k)
        end
        C[id, C_OR] = num(r, "cost_is_or"); C[id, C_COLOR] = num(r, "color"); C[id, C_BEAK] = num(r, "beak_direction")
        C[id, C_SIDE] = num(r, "is_sideways")
        el = 0
        for b in split(r[col("bonus_eligibility")], ';'; keepempty = false)
            bb = parse(Int, b)
            bb <= 22 && (el |= 1 << (bb - 1))
        end
        C[id, C_ELIG] = el
        C[id, C_EXP] = num(r, "expansion"); C[id, C_PRED] = num(r, "is_predator"); C[id, C_FLOCK] = num(r, "is_flocking")
        C[id, C_ONTOP] = num(r, "can_play_on_top"); C[id, C_CARDRODENT] = num(r, "can_pay_card_for_rodent")
        C[id, C_SPENDCACHE] = num(r, "has_spendable_cache"); C[id, C_PCAT] = num(r, "power_category")
    end
    if isfile(POWER_CATALOG)
        cl = readlines(POWER_CATALOG)
        ch = split(cl[1], ',')
        cc(name) = findfirst(==(name), ch)
        for l in cl[2:end]
            isempty(l) && continue
            r = split(l, ',')
            id = parse(Int, r[1])
            id <= maxid || continue
            C[id, C_PFILE] = get(PFILE_CODE, r[cc("file")], 0)
            t = r[cc("pink_triggers")]
            for e in split(t, ';'; keepempty = false)
                C[id, C_PTRIG] |= 1 << (findfirst(==(e), PT_NAMES) - 1)
            end
        end
    end
    FANPACKS && fan_load_attrs!(C)
    return C
end

function set_enabled!(C, ids)
    C[:, C_POW] .= 0
    for id in ids
        id <= size(C, 1) && (C[id, C_POW] = 1)
    end
    return C
end
