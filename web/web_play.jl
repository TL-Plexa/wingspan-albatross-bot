include(joinpath(@__DIR__, "attn_pick_service.jl"))
include(joinpath(root, "src", "bird_first.jl"))
using Random

const WP_CKPT = joinpath(DP_CKPT, "attn_crB_r7")
const WP_MAIN = get(ENV, "WP_MAIN", root)
const WP_GAMES = joinpath(WP_MAIN, "play_games")
const WP_MASTER = joinpath(WP_MAIN, "data", "cards", "master.json")
const WP_STEPS = joinpath(WP_MAIN, "data", "cards", "bonus_steps.csv")
const WP_HTML = joinpath(@__DIR__, "web_play.html")
const WP_LEARN = (("web_learn.jl", "wl"), ("web_position.jl", "wpos"), ("web_playout.jl", "wpo"))

const WP_SWITCHES = [k => (v isa Bool ? (v ? "1" : "0") : String(v)) for (k, v) in (
    "WZ_RESET_CHOICE" => RESET_CHOICE, "WZ_GALAH_CHOICE" => GALAH_CHOICE, "WZ_PB_FOOD_CHOICE" => PB_FOOD_CHOICE, "WZ_PB_ON_TOP" => PB_ON_TOP,
    "WZ_EXTRA_CARD_CHOICE" => EXTRA_CARD_CHOICE, "WZ_RESET_FOOD_CHOICE" => RESET_FOOD_CHOICE, "WZ_OPTIONAL_GAINS" => OPTIONAL_GAINS,
    "WZ_TEMP_CARDS" => TEMP_CARDS, "WZ_OPTIONAL_START" => OPTIONAL_START, "WZ_OPTIONAL_OTHER" => OPTIONAL_OTHER,
    "WZ_SIDE_CHOICE" => SIDE_CHOICE, "WZ_HIDDEN_INFO" => HIDDEN_INFO, "WZ_SPLIT_KEYS" => SPLIT_KEYS, "WZ_RAVEN_R1" => RAVEN_R1,
    "WZ_FANPACKS" => join((s for (s, on) in zip(FAN_SLUGS, FAN_PACKS) if on), ","), "WZ_CACHE_PAY_CHOICE" => CACHE_PAY_CHOICE)]

wp_json(@nospecialize(x)) = (io = IOBuffer(); wp_json!(io, x); String(take!(io)))
function wp_json!(io::IO, @nospecialize(x))
    if x === nothing
        print(io, "null")
    elseif x isa AbstractString
        print(io, JSON3.write(String(x)))
    elseif x isa Symbol
        wp_json!(io, String(x))
    elseif x isa Bool || x isa Integer
        print(io, x)
    elseif x isa AbstractFloat
        isfinite(x) ? print(io, Float64(x)) : print(io, "null")
    elseif x isa NamedTuple || x isa AbstractDict
        print(io, '{'); c = false
        for k in keys(x)
            c && print(io, ','); c = true; wp_json!(io, String(k)); print(io, ':'); wp_json!(io, x[k])
        end
        print(io, '}')
    elseif x isa Union{AbstractArray, Tuple}
        print(io, '[')
        for i in eachindex(x)
            i > 1 && print(io, ','); wp_json!(io, x[i])
        end
        print(io, ']')
    else
        error("wp_json: no form for a $(typeof(x))")
    end
    return nothing
end

struct WPBad <: Exception; msg::String; end
Base.showerror(io::IO, e::WPBad) = print(io, e.msg)
wp_bad(s...) = throw(WPBad(string(s...)))

const WP_PH = ("NORMAL", "WHITE", "BROWN", "PINK", "END_ROUND", "END_GAME", "FOOD_SEL", "EGG_PAY", "DRAW_SEL", "EGG_DISCARD", "SETUP",
               "FOOD_PAY", "BIRD_SEL", "SLOT_SEL", "HAB_SEL", "EGG_PLACE", "DRAW_CHOICE", "GF_RESET", "GF_BONUS", "LE_BONUS", "DC_RESET", "DC_BONUS")
const WP_HAB = ("forest", "grassland", "wetland")
const WP_FOOD = ("invertebrate", "seed", "fish", "fruit", "rodent", "nectar")
const WP_FACE = ("fish", "rodent", "invertebrate", "invertebrate/seed", "fruit/nectar", "seed/nectar")
const WP_NEST = ("bowl", "cavity", "ground", "platform", "wild", "none")
const WP_COLOR = ("brown", "pink", "white", "teal", "yellow", "none")
const WP_EXP = ("core", "ee", "oe", "ae", FAN_SETS...)
const WP_BEAK = ("none", "left", "right", "both")
const WP_BCOUNT = ("birds worth less than 4 points", "birds that can live in 2 or 3 habitats", "birds with a flocking power",
    "birds with seed in their food cost", "birds with a food cost of 3 food", "birds with a ground or star nest", "endangered species",
    "birds with a predator power", "birds with fish in their food cost", "birds that eat only invertebrates", "birds that live only in the forest",
    "birds with a wingspan over 65 cm", "birds with a cavity or star nest", "birds with a wild food in their food cost",
    "birds with a wingspan of 30 cm or less", "birds with a platform or star nest", "birds that live only in the grassland",
    "birds with rodent in their food cost", "birds with an egg limit of 2 or less", "birds with fruit in their food cost",
    "birds that live only in the wetland", "birds with a bowl or star nest")

function wp_csv(path)
    rows = Vector{Vector{String}}()
    for l in eachline(path)
        isempty(l) && continue
        f = String[]; b = IOBuffer(); q = false
        for ch in l
            ch == '"' ? (q = !q) : (ch == ',' && !q) ? push!(f, String(take!(b))) : write(b, ch)
        end
        push!(f, String(take!(b))); push!(rows, f)
    end
    return rows
end

function wp_data(C)
    td = dirname(CARD_TABLE)
    name = Dict(parse(Int, r[1]) => r[2] for r in wp_csv(CARD_TABLE)[2:end])
    FANPACKS && foreach(r -> name[parse(Int, r[1])] = String(strip(r[2], '"')), fan_rows(split(readline(CARD_TABLE), ',')))
    ML = JSON3.read(read(WP_MASTER, String)); M = Dict(Int(c["id"]) => c for c in ML)
    ids = [Int(c["id"]) for c in ML if haskey(name, Int(c["id"]))]
    length(ids) == length(name) || error("master.json lacks cards of the engine's card table")
    card = Dict{Int, Any}(); ptext = Dict{Int, String}()
    for c in ids
        m = M[c]; ptext[c] = something(m["Power text"], "")
        cost = Dict{String, Int}(WP_FOOD[f] => cv(C, c, C_FC + f - 1) for f in 1:6 if cv(C, c, C_FC + f - 1) > 0)
        cost["wild"] = cv(C, c, C_FC + 6)
        star = cv(C, c, C_WILDWING) == 1
        card[c] = (id = c, name = name[c], points = cv(C, c, C_VP), cost = cost, cost_or = cv(C, c, C_OR) == 1, nest = WP_NEST[cv(C, c, C_NEST)],
                   egg_cap = cv(C, c, C_EGGLIM), wingspan = star ? nothing : cv(C, c, C_WING), wingspan_wild = star,
                   habitats = [WP_HAB[h] for h in 1:3 if has_hab(C, c, h)], color = WP_COLOR[cv(C, c, C_COLOR)], power_text = ptext[c],
                   expansion = WP_EXP[cv(C, c, C_EXP)], predator = cv(C, c, C_PRED) == 1, flocking = cv(C, c, C_FLOCK) == 1,
                   bonus_card_bird = m["Bonus card"] == "X", beak = WP_BEAK[cv(C, c, C_BEAK)])
    end
    counted = Dict(r[1] => r[2] for r in wp_csv(WP_STEPS)[2:end])
    bonus = Dict{Int, String}(); btext = Dict{Int, String}()
    for r in wp_csv(joinpath(td, "bonus_table.csv"))[2:end]
        b = parse(Int, r[1]); bonus[b] = r[2]; n1, n2, n3, p1, p2, p3, per = parse.(Int, r[6:12])
        what = b <= 22 ? WP_BCOUNT[b] : replace(replace(get(counted, r[2], ""), r" ?\(?[^(;]*engine fix 13\)?" => ""), r"; the engine reports.*" => "")
        btext[b] = b == 41 ? "Per column: 1 point for a matching pair of nests, 3 points for a matching trio" :
            per > 0 ? "$(per) point$(per == 1 ? "" : "s") per item. Counts: $(what)" :
            "Counts: $(what). " * (n2 > 0 ? "$(n1)$(n2 - 1 > n1 ? " to $(n2 - 1)" : ""): $(p1) points; $(n2)$(n3 - 1 > n2 ? " to $(n3 - 1)" : ""): $(p2); $(n3) or more: $(p3)" :
                                             "$(n1)$(n3 - 1 > n1 ? " to $(n3 - 1)" : ""): $(p1) points; $(n3) or more: $(p3)")
    end
    goal = Dict((parse(Int, r[1]), r[2] == "A" ? 1 : 2) => r[3] for r in wp_csv(joinpath(td, "goal_table.csv"))[2:end])
    return (ids = ids, name = name, card = card, ptext = ptext, bonus = bonus, btext = btext, goal = goal)
end

function wp_deal(ids, seed::Int)
    rng = MersenneTwister(seed)
    deck = shuffle(rng, copy(ids)); bdeck = shuffle(rng, collect(1:43))
    faces = collect(0:5); feeder = [rand(rng, faces) for _ in 1:5]
    tray = splice!(deck, 1:3)
    tiles = shuffle(rng, collect(Int8(1):Int8(17)))
    goals = [string(tiles[r], rand(rng, ['A', 'B'])) for r in 1:4]
    d = Dict{String, String}("game_rng_seed" => string(hash((seed, :game))), "reshuffle_rng_seed" => string(hash((seed, :reshuffle))),
        "tray" => jl(tray), "feeder" => jl(feeder), "feeder_out" => "", "goals" => jl(goals),
        "round" => "1", "turn" => "1", "cur" => "1", "first" => "1", "setup_player" => "1")
    for p in 1:2
        d["p$(p)_hand"] = jl(splice!(deck, 1:5)); d["p$(p)_bonus_options"] = jl(splice!(bdeck, 1:2))
        d["p$(p)_food"] = "1;1;1;1;1;1"; d["p$(p)_cubes"] = "8"
    end
    d["deck"] = jl(deck); d["bonus_deck"] = jl(bdeck)
    return d
end

const WP_USE = (q = "Use this power?", y = "Use the power", n = "Do not use the power")
const WP_WORDS = [
    (r"^fan_opp_gain$", (548, 561), (q = "The other player's bird lets you lay 1 egg on each of your matching birds", y = "Lay all the eggs", n = "Choose bird by bird", d = "Lay no egg", three = true)),
    (r"^fan_opp_egg_bird$", (548, 561), (q = "Choose the next of your birds that gets 1 egg", v = "Lay an egg on", d = "Lay no more eggs")),
    (r"^egg_bird$", (548, 549, 557, 561), (q = "Choose the next bird that gets 1 egg", v = "Lay an egg on", d = "Lay no more eggs")),
    (r"^fan_tray_draw$", (552,), (q = "Choose the tray card with a seed in its cost", v = "Take", d = "Take no card")),
    (r"^fan_pay_food$", (556,), (q = "Discard a food to lay 1 egg on this bird?", v = "Discard", d = "Discard no more food")),
    (r"^fan_own_or_other$", (560,), (q = "Copy a yellow power from which board?", y = "One of my own birds", n = "One of the other player's birds")),
    (r"^use_power$", (558,), (q = "Discard 1 invertebrate to lay up to 2 eggs on this bird?", y = "Discard 1 invertebrate", n = "Do not use the power")),
    (r"^use_power$", (564,), (q = "Give 1 fish to the other player, tuck 1 card and lay 1 egg?", y = "Give 1 fish", n = "Do not use the power")),
    (r"^fan_opp_accept$", (564,), (q = "The other player gives you 1 fish. Take it?", y = "Take the fish", d = "Refuse it (the other player keeps it)")),
    (r"^fan_opp_accept$", (568,), (q = "The other player gives you this bonus card. Take it?", y = "Take the bonus card", d = "Refuse it (it is discarded)")),
    (r"^keep_bonus$", (568,), (q = "Which bonus card is yours? The other one is offered to the other player",)),
    (r"^discard_bonus$", (551,), (q = "Discard 1 of your bonus cards",)),
    (r"^fan_cache_own$", (569,), (q = "Cache a food from your supply here to gain 1 die?", v = "Cache", d = "Cache no more food")),
    (r"^fan_tuck_\d$", (571,), (q = "Choose a hand card to tuck behind a bird of this column", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_tuck_behind_\d$", (571,), (q = "Behind which bird does the card go?", v = "Tuck behind")),
    (r"^fan_redraw_bonus$", (448,), (q = "Discard this bonus card and draw a new one?", y = "Discard it, draw a new one", n = "Stop drawing")),
    (r"^keep_bonus$", (448, 457), (q = "Keep this bonus card?", v = "Keep", d = "Keep none")),
    (r"^keep_bonus$", (469, 470), (q = "Keep which bonus card? The others are discarded", v = "Keep", d = "Keep none")),
    (r"^fan_score_drawn$", (449,), (q = "Score which bonus card now? 1 seed is cached per point; all are discarded", v = "Score")),
    (r"^fan_count$", (449, 489), (q = "How many seeds do you cache?", v = "Cache")),
    (r"^fan_count$", (457, 546), (q = "How many fish do you cache on this bird?", v = "Cache")),
    (r"^fan_count$", (459, 526), (q = "How many invertebrates do you cache on this bird?", v = "Cache")),
    (r"^fan_count$", (479,), (q = "How many rodents do you cache on this bird?", v = "Cache")),
    (r"^use_gain$", (449,), (q = "Cache 1 seed for every point?", y = "Cache all", n = "Choose the number (up to 9)")),
    (r"^use_gain$", (568,), (q = "Keep the bonus card you picked?", y = "Keep it", d = "Discard it")),
    (r"^use_gain$", (478, 494), (q = "Keep all drawn bonus cards?", y = "Keep all drawn bonus cards", n = "Choose card by card", d = "Keep none", three = true)),
    (r"^fan_cache_supply$", (450,), (q = "Cache 1 food from the supply on this bird", v = "Cache", d = "Cache nothing")),
    (r"^fan_gain_food$", (451,), (q = "Gain 1 food that no die in the birdfeeder shows", v = "Gain", d = "Gain nothing")),
    (r"^fan_gain_food$", (463,), (q = "Gain 1 food from the supply", v = "Gain", d = "Gain no food")),
    (r"^fan_pay_food$", (452,), (q = "Discard a food to tuck 1 card (up to 3 foods; at least 1 gives a die)", v = "Discard", d = "Discard no more food")),
    (r"^fan_pay_food$", (471,), (q = "Discard which food?", v = "Discard")),
    (r"^fan_egg_\d$", (453,), (q = "Lay 1 egg on a bird of this filled column", v = "Lay 1 egg on", d = "Lay no egg in this column")),
    (r"^fan_egg_1$", (458,), (q = "Lay 1 egg on a bird in your forest", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_egg_\d$", (463,), (q = "Lay 1 egg on any of your birds", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_give_food$", (454,), (q = "Give 1 food to the other player to lay 2 eggs on this bird", v = "Give", d = "Do not use the power")),
    (r"^fan_opp_accept$", (454,), (q = "The other player gives you 1 food. Take it? It lays its eggs in both cases", y = "Take the food", d = "Refuse it")),
    (r"^fan_opp_accept$", (463,), (q = "Draw 1 card from the deck?", y = "Draw the card", d = "Draw no card")),
    (r"^eggs_to_lay$", (454,), (q = "How many eggs do you lay on this bird?", v = "Lay")),
    (r"^keep_card$", (456,), (q = "Keep which card? The other goes on top of the deck", v = "Keep")),
    (r"^discard_bonus$", (457,), (q = "Discard 1 bonus card to cache 3 fish on this bird?", v = "Discard", d = "Keep all bonus cards, no fish")),
    (r"^fan_cache_own$", (458,), (q = "Move 1 food from your supply onto this bird to lay 1 egg in the forest", v = "Cache", d = "Do not use the power")),
    (r"^card_to_tuck$", (460,), (q = "Tuck a card with a brown power behind this bird", v = "Tuck", d = "Do not use the power")),
    (r"^card_to_tuck$", (466,), (q = "Tuck 1 card; 1 fish is cached for each fish in its cost", v = "Tuck", d = "Do not use the power")),
    (r"^fan_copy_power$", (460,), (q = "Use the power of the tucked card?", y = "Use its power", d = "Do not use it")),
    (r"^fan_refill_tray$", (461,), (q = "Refill the tray first?", y = "Refill the tray", n = "Leave the tray as it is")),
    (r"^fan_tray_tuck$", (461,), (q = "Tuck a tray card (all together under 45 cm)", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_tray_draw$", (462,), (q = "Draw 1 card from the tray", v = "Draw", d = "Draw no card")),
    (r"^fan_opp_gain_food$", (463,), (q = "The other player's Flycatcher: gain 1 food from the supply", v = "Gain", d = "Gain no food")),
    (r"^fan_opp_egg_1$", (463,), (q = "The other player's Flycatcher: lay 1 egg on any of your birds", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_second_round$", (463,), (q = "Gain a food, lay an egg and draw a card a second time (only you)?", y = "Do all three again", d = "Stop here")),
    (r"^fan_draw_more$", (464,), (q = "Draw one more card? Under 6 points in total: all are tucked; else all are discarded", y = "Draw one more", n = "Stop")),
    (r"^fan_tuck_\d$", (465,), (q = "Tuck a card from your hand behind this bird (up to 5)", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_cost_kind$", (471,), (q = "Discard what to gain 2 dice?", v = "Discard", d = "Do not use the power")),
    (r"^fan_pay_egg$", (471,), (q = "Which bird gives the egg?", v = "Take 1 egg from")),
    (r"^fan_hand_discard$", (471,), (q = "Discard which card?", v = "Discard")),
    (r"^fan_cache_gained$", (471,), (q = "Cache which of the 2 gained foods on this bird?", v = "Cache", d = "Cache none")),
    (r"^fan_opp_give_egg$", (521,), (q = "Discard 1 egg to gain 1 invertebrate? Choose the bird that gives the egg", v = "Take 1 egg from", d = "Discard no egg")),
    (r"^fan_opp_give_food$", (509,), (q = "Give 1 food to the other player to lay up to 2 eggs on one of your birds?", v = "Give", d = "Give no food")),
    (r"^fan_opp_egg_1$", (509,), (q = "Choose the bird that gets the eggs (1 or 2)", v = "Lay eggs on", d = "Lay no egg")),
    (r"^adjacent_bird$", (501,), (q = "Move 1 egg from this bird to an adjacent bird to draw 1 card (if there is one)?", v = "Move the egg to", d = "Do not use the power")),
    (r"^discard_bonus$", (517,), (q = "Discard a bonus card to draw 4, keep 1 and draw 1 bird card?", v = "Discard", d = "Do not use the power")),
    (r"^fan_copy_power$", (520,), (q = "Copy the brown power of the discarded card?", y = "Copy the power", d = "Do not copy it")),
    (r"^fan_keep_or_tuck$", (504,), (q = "Keep one of the drawn cards or tuck one?", y = "Keep 1 card", n = "Tuck 1 card behind this bird", d = "Neither: discard them all", three = true)),
    (r"^fan_tuck_drawn$", (504,), (q = "Choose the drawn card to tuck", v = "Tuck")),
    (r"^fan_pair_die$", (506,), (q = "Two dice show the same face: choose the die to gain", v = "Take", d = "Take no die")),
    (r"^fan_pair_food$", (506,), (q = "Choose the food of the die", v = "Gain")),
    (r"^fan_cache_supply$", (507,), (q = "Choose the next food to cache on this bird (4 in all)", v = "Cache", d = "Cache no more food")),
    (r"^fan_gain_food$", (516, 522), (q = "Choose the next food to gain: 1 of each type the other player holds", v = "Gain", d = "Gain no more food")),
    (r"^fan_tuck_1$", (575,), (q = "Tuck 1 card from your hand behind one of your wetland birds?", v = "Tuck", d = "Tuck no card")),
    (r"^fan_tuck_behind_1$", (575,), (q = "Behind which wetland bird do you tuck it?", v = "Tuck it behind")),
    (r"^fan_opp_tuck$", (575,), (q = "The other player's American Wigeon: tuck 1 card from your hand behind one of your wetland birds?", v = "Tuck", d = "Tuck no card")),
    (r"^fan_opp_tuck_behind$", (575,), (q = "Behind which of your wetland birds do you tuck it?", v = "Tuck it behind")),
    (r"^keep_bonus$", (576,), (q = "Keep which bonus card? The other one is scored now for eggs, then discarded", d = "Keep neither")),
    (r"^fan_score_drawn$", (576,), (q = "Which of the two bonus cards is scored now for eggs? Both are discarded", v = "Score")),
    (r"^fan_roll_1$", (577,), (q = "Choose a die to roll (it stays outside the birdfeeder)", v = "Roll")),
    (r"^fan_gain_food$", (577,), (q = "Gain 1 food of the rolled face or of the opposite face", v = "Gain", d = "Gain nothing")),
    (r"^fan_tuck_drawn$", (578,), (q = "Tuck which of the drawn cards behind this bird?", v = "Tuck", d = "Tuck no more, take the rest into the hand")),
    (r"^fan_cache_own$", (579,), (q = "Cache 1 food from your supply on this bird to gain 1 die?", v = "Cache", d = "Cache nothing (no die)")),
    (r"^fan_g1_die$", (579, 586), (q = "Choose a die from the birdfeeder", v = "Take", d = "Take no die")),
    (r"^fan_g1_food$", (579, 586), (q = "Which food of the die do you take?", v = "Take")),
    (r"^fan_run_placed$", (580,), (q = "Activate the brown power of the bird you just played?", y = "Activate it", d = "Do not activate it")),
    (r"^tray_action$", (581,), (q = "Change the tray before you discard a card from it?", d = "Leave the tray as it is")),
    (r"^fan_tray_discard$", (581,), (q = "Discard which tray card with a brown power?", v = "Discard")),
    (r"^fan_copy_power$", (581,), (q = "Use the brown power of the discarded card with this bird?", y = "Use its power", d = "Do not use it")),
    (r"^fan_hand_discard$", (582,), (q = "Discard 1 card to lay 2 eggs on a bird with the same nest?", v = "Discard", d = "Discard no card (no eggs)")),
    (r"^fan_egg_1$", (582,), (q = "Which bird gets the eggs?", v = "Lay the eggs on")),
    (r"^eggs_to_lay$", (576, 582, 584, 588), (q = "How many eggs do you lay?", v = "Lay")),
    (r"^fan_jay_kind$", (583,), (q = "The other player paid for an upgrade. What do you take?", d = "Take nothing")),
    (r"^fan_jay_food$", (583,), (q = "Cache which of the foods the other player paid?", v = "Cache")),
    (r"^fan_jay_card$", (583,), (q = "Tuck which of the cards the other player discarded?", v = "Tuck")),
    (r"^fan_opp_egg_1$", (584,), (q = "The other player's Eastern Meadowlark: lay 1 egg on one of your ground or star nest birds", v = "Lay an egg on", d = "Lay no egg")),
    (r"^fan_keep_both$", (585,), (q = "Discard 2 food to keep both bonus cards?", y = "Pay 2 food and keep both", d = "Pay nothing and keep one")),
    (r"^fan_pay_food$", (585,), (q = "Choose the next food to discard (2 in all)", v = "Discard")),
    (r"^keep_bonus$", (585,), (q = "Keep which bonus card?", d = "Keep neither")),
    (r"^keep_bonus$", (587,), (q = "Which bonus card is yours? The other one is revealed and scores for both players", v = "Mine:")),
    (r"^use_gain$", (587,), (q = "Keep your own bonus card?", y = "Keep it", d = "Discard it (the other one is still revealed)")),
    (r"^fan_face_die$", (588,), (q = "Choose a die: all dice with this face leave, 1 egg for each", v = "Remove all dice that show")),
    (r"^repeat_bird$", (589,), (q = "Activate the brown power of which adjacent bird?", v = "Activate", d = "Activate none")),
    (r"^fan_tuck_or_cache$", (590,), (q = "Tuck a tray card under 65 cm, or cache a rodent from the birdfeeder?", y = "Tuck a tray card", n = "Cache a rodent", d = "Do nothing", three = true)),
    (r"^fan_tray_tuck$", (590,), (q = "Tuck which tray card?", v = "Tuck")),
    (r"^fan_may_reset$", (593,), (q = "Reset the birdfeeder first?", y = "Reset it", n = "Keep the dice as they are")),
    (r"^fan_g1_die$", (593,), (q = "Take an invertebrate from the birdfeeder: which die?", v = "Take", d = "Take no invertebrate")),
    (r"^fan_g2_die$", (593,), (q = "Take a fruit from the birdfeeder: which die?", v = "Take", d = "Take no fruit")),
    (r"^fan_opp_gain_food$", (593,), (q = "The other player's Scarlet Tanager: gain 1 invertebrate or 1 fruit?", v = "Gain", d = "Gain nothing")),
    (r"^fan_opp_accept$", (594,), (q = "Draw 1 card from the deck?", y = "Draw 1 card", d = "Draw no card")),
    (r"^fan_trade_hand$", (594,), (q = "Trade a card from your hand for a tray card?", v = "Give", d = "Do not trade")),
    (r"^fan_trade_tray$", (594,), (q = "Which tray card do you take?", v = "Take")),
    (r"^fan_hand_discard$", (595,), (q = "Discard cards; then draw as many and 1 more", v = "Discard", d = "Discard no more, draw now")),
    (r"^fan_cache_inv$", (596,), (q = "Cache 1 invertebrate on this bird?", y = "Cache it", d = "Do not cache it")),
    (r"^fan_cache_rodent$", (487, 596), (q = "Cache 1 rodent on this bird?", y = "Cache it", d = "Do not cache it")),
    (r"^repeat_bird$", (597,), (q = "Activate which predator next?", v = "Activate", d = "Activate no more predators")),
    (r"^fan_cache_supply$", (597,), (q = "A predator succeeded: cache 1 food of your choice on this bird", v = "Cache", d = "Cache nothing")),
    (r"^fan_play_tray$", (473,), (q = "Play which bird from the tray? You pay its food and eggs", v = "Play", d = "Play no bird")),
    (r"^fan_cache_own$", (475,), (q = "Cache 1 food from your supply on this bird?", v = "Cache", d = "Cache nothing (you may still gain a food)")),
    (r"^fan_gain_food$", (475,), (q = "Gain 1 food of a type cached on this bird?", v = "Gain", d = "Gain nothing")),
    (r"^fan_egg_or_card$", (476,), (q = "All players lay 1 egg, or all players draw 1 card?", y = "Each player lays 1 egg", n = "Each player draws 1 card")),
    (r"^egg_bird$", (476,), (q = "Lay 1 egg on any of your birds", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_opp_egg_1$", (476,), (q = "The other player's Canada Warbler: lay 1 egg on any of your birds", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_opp_accept$", (476,), (q = "Draw 1 card from the deck?", y = "Draw the card", d = "Draw no card")),
    (r"^fan_own_or_other$", (477,), (q = "Count the yellow birds of which player? You draw 1 card for each", y = "Count my birds", n = "Count the other player's birds")),
    (r"^fan_play_card$", (477,), (q = "Play one of the drawn birds for free? The others are discarded", v = "Play", d = "Play none, discard them all")),
    (r"^opp_keep_bonus$", (478,), (q = "Your new bonus card: keep it?", v = "Keep", d = "Decline it (it is discarded)")),
    (r"^keep_bonus$", (478, 494), (q = "Keep which bonus card next?", d = "Keep no more bonus cards")),
    (r"^fan_keep_or_tuck$", (480,), (q = "Keep one of the drawn cards or tuck one?", y = "Keep 1 card", n = "Tuck 1 card behind this bird")),
    (r"^keep_card$", (480,), (q = "Keep which card? The other two go back on the deck", v = "Keep")),
    (r"^fan_tuck_drawn$", (480,), (q = "Tuck which card? The other two go back on the deck", v = "Tuck")),
    (r"^fan_tuck_drawn$", (482,), (q = "Tuck which drawn card (under 100 cm)? The others go back on the deck", v = "Tuck")),
    (r"^fan_top_card$", (480, 482), (q = "Which card goes on top of the deck (the next one drawn)?", v = "Put on top:")),
    (r"^fan_move_from$", (481,), (q = "Move an egg? Choose the bird that gives it (up to 4 eggs in all)", v = "Take 1 egg from", d = "Move no more eggs")),
    (r"^fan_move_to$", (481,), (q = "Which bird gets the egg?", v = "Move the egg to")),
    (r"^fan_pay_food$", (483,), (q = "Discard 1 invertebrate or 1 fish to tuck up to 2 tray cards?", v = "Discard", d = "Do not use the power")),
    (r"^fan_tray_tuck$", (483,), (q = "Tuck which tray card (up to 2)?", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_cache_supply$", (484,), (q = "Cache 1 food from the cost of the top discarded card", v = "Cache", d = "Cache nothing")),
    (r"^card_to_tuck$", (486,), (q = "Tuck 1 card from your hand to draw 1 card from the deck?", v = "Tuck", d = "Do not use the power")),
    (r"^fan_redraw_card$", (486,), (q = "Discard the drawn card and draw a new one?", y = "Discard it and draw again", n = "Keep it")),
    (r"^egg_bird$", (488,), (q = "Lay 1 egg on one of your star nest birds", v = "Lay 1 egg on", d = "Lay no egg")),
    (r"^fan_roll_1$", (490,), (q = "Choose the die to roll, up to 3 times (it stays outside the birdfeeder)", v = "Roll")),
    (r"^fan_roll_more$", (490,), (q = "Roll the same die again? Any invertebrate in up to 3 rolls caches 1", y = "Roll again", n = "Stop rolling")),
    (r"^fan_tuck_\d$", (491,), (q = "Tuck a card from your hand? Each one draws a bonus card, you keep 1 (up to 5)", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_cache_die$", (492,), (q = "Cache a seed or a fruit from the birdfeeder: which die?", v = "Take", d = "Take no die")),
    (r"^keep_bonus$", (493,), (q = "Keep which bonus card?", d = "Keep neither")),
    (r"^fan_opp_accept$", (493,), (q = "Take the bonus card that is left?", y = "Take the bonus card", d = "Refuse it (it is discarded)")),
    (r"^discard_bonus$", (494,), (q = "Discard bonus cards? You draw as many and 1 more", v = "Discard", d = "Discard no more, draw now")),
    (r"^fan_cache_supply$", (497,), (q = "Cache an invertebrate or a fruit (1 for each matching forest bird)", v = "Cache", d = "Cache no more food")),
    (r"^fan_give_bonus$", (523,), (q = "Give which bonus card to the other player? It then gives you one back", v = "Give")),
    (r"^fan_opp_give_bonus$", (523,), (q = "The other player's Black Robin: give one of your bonus cards back", v = "Give")),
    (r"^discard_bonus$", (523, 540), (q = "Discard 1 of your bonus cards", v = "Discard")),
    (r"^fan_give_bonus$", (528,), (q = "Give a bonus card to the other player to draw 2 new ones and lay 1 egg?", v = "Give", d = "Do not use the power")),
    (r"^fan_opp_accept$", (528,), (q = "The other player gives you this bonus card. Take it? It draws and lays in both cases", y = "Take the bonus card", d = "Refuse it (the other player keeps it)")),
    (r"^keep_bonus$", (528, 530, 532, 540), (q = "Keep which of the new bonus cards?", v = "Keep", d = "Keep no more of the new bonus cards")),
    (r"^discard_bonus$", (530,), (q = "Discard a bonus card to cache 3 fish on this bird (up to 3 times)? With 1 or more discarded you draw 1 new bonus card", v = "Discard", d = "Discard no more")),
    (r"^discard_bonus$", (532,), (q = "Discard a bonus card and draw a new one (up to 2 times)?", v = "Discard", d = "Stop")),
    (r"^fan_count$", (538,), (q = "How many rodents do you discard? Each draws 2 more bonus cards", v = "Discard")),
    (r"^keep_bonus$", (538,), (q = "Keep which of the drawn bonus cards?", v = "Keep", d = "Keep none")),
    (r"^fan_discard_or_keep$", (525,), (q = "The drawn card has an invertebrate in its cost", y = "Discard it and lay 1 egg here (a full bird: no egg)", n = "Keep the card")),
    (r"^egg_bird$", (527,), (q = "Lay 1 egg on another bird in this row", v = "Lay an egg on", d = "Lay no egg")),
    (r"^keep_card$", (529,), (q = "Keep which card? Of the other two, one goes on top of the deck and one is discarded", v = "Keep")),
    (r"^fan_top_card$", (529,), (q = "Which card goes on top of the deck? The other one is discarded", v = "Put on top:")),
    (r"^card_to_tuck$", (531,), (q = "Tuck a bird under 65 cm to cache 1 rodent?", v = "Tuck", d = "Do not use the power")),
    (r"^card_to_tuck$", (536,), (q = "Tuck a card to gain 1 die?", v = "Tuck", d = "Do not use the power")),
    (r"^fan_may_reset$", (534,), (q = "Reset the birdfeeder first?", y = "Reset it", n = "Keep the dice as they are")),
    (r"^fan_g1_die$", (534,), (q = "Take a die with a fruit or a nectar", v = "Take", d = "Take no die")),
    (r"^draw_src_1$", (535,), (q = "A bird next to this one has an egg: draw 1 card", v = "Draw", d = "Draw no card")),
    (r"^fan_cache_paid$", (539,), (q = "Cache a food you paid for the new bird on this bird?", v = "Cache", d = "Cache no more")),
    (r"^fan_tuck_\d$", (541,), (q = "Tuck a card from your hand behind this bird (up to 5)", v = "Tuck", d = "Tuck no more cards")),
    (r"^fan_pay_food$", (542,), (q = "Discard 1 food to draw and discard a card? Beak to the left: 2 eggs here, else 1", v = "Discard", d = "Do not use the power")),
    (r"^fan_cache_own$", (543,), (q = "Move 1 invertebrate from your supply onto this bird to lay 1 egg here?", v = "Cache", d = "Do not use the power")),
    (r"^keep_card$", (544,), (q = "Take which card first? The other player takes one of the two left, you get the last", v = "Take")),
    (r"^fan_opp_keep_card$", (544,), (q = "The other player's Variable Oystercatcher: take one of these cards", v = "Take", d = "Take none (the other player gets both)")),
    (r"^fan_cache_die$", (545,), (q = "The birdfeeder was reset: choose a die to cache on this bird", v = "Cache", d = "Cache nothing")),
    (r"^fan_cache_die_food$", (545,), (q = "Cache which food of the die?", v = "Cache")),
    (r"^fan_play_card$", (546,), (q = "Play one of the drawn birds for free? The others are discarded. A fish in its cost: up to 2 fish are cached here", v = "Play", d = "Play none, discard all")),
    (r"^card_to_tuck$", (591,), (q = "Tuck a card from your hand behind this bird (you must)", v = "Tuck")),
    (r"^eggs_to_lay$", (509,), (q = "How many eggs do you lay on that bird?", v = "Lay")),
    (r"^egg_bird$", (514,), (q = "Choose the next bird that gets 1 egg", v = "Lay an egg on", d = "Lay no more eggs")),
    (r"^pay_source$", (), (q = "Where does this food come from?", v = "Take it from the cache of", d = "From my supply")),
    (r"^pay_source_food$", (), (q = "Rock Ptarmigan pays: which of its foods leaves?", v = "Take")),
    (r"^fan_g\d_reset$", (), (q = "All dice in the birdfeeder show the same face. Reroll it first?", y = "Reroll the birdfeeder", n = "Keep the dice as they are")),
    (r"^fan_g\d_die$", (), (q = "Choose a die from the birdfeeder", v = "Take", d = "Take no die")),
    (r"^fan_g\d_food$", (), (q = "Which food of the die do you gain?", v = "Gain")),
    (r"^pink_order$", (), (q = "Several of your pink birds wake up: which one acts first?", v = "Run")),
    (r"^repeat_bird$", (411,), (q = "Run which predator next?", v = "Run")),
    (r"^feeder_die_die$", (185,), (q = "Several dice show that food: which one leaves the birdfeeder?", v = "Remove")),
    (r"^cache_bird_\d$", (401,), (q = "Choose the food to cache on this bird", v = "Cache", d = "Cache nothing on this bird")),
    (r"^(use_power|use_power_single|activate_power|activate_coop|activate_steal|use_steal|activate_predator)$", (), WP_USE),
    (r"^end_turn_discard$", (), (q = "End of the turn: discard 1 card from your hand", v = "Discard")),
    (r"^end_turn_keep$", (), (q = "End of the turn: keep which card? The others are discarded", v = "Keep")),
    (r"^use_reset_feeder$", (), (q = "Reset the birdfeeder and use this power?", y = "Reset the birdfeeder and use the power", d = "Do not use the power (no reset)")),
    (r"^galah_seed_die$", (), (q = "You may gain a seed: choose the die", v = "Take", d = "Take no seed")),
    (r"^pb_pay_food$", (), (q = "Pay for the bird you play", v = "Pay")),
    (r"^reset_food$", (), (q = "Which food do you pay for the reset?", v = "Pay")),
    (r"^additional_bird_on_top$", (), (q = "Play the bird on top of another bird?", y = "Play it on top of a bird (no food, no eggs)", d = "Place it as a normal bird")),
    (r"^additional_bird_on_top_bird$", (), (q = "Choose the bird that gets covered", v = "Play it on top of")),
    (r"^use_gain$", (), (q = "Take what this power gives?", y = "Take it", n = "Choose one by one", d = "Take nothing", three = true)),
    (r"^egg_bird_remove$", (), (q = "Choose the bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^p\d_bird_remove$", (), (q = "Choose the bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^food_\d_give$", (), (q = "Choose the next food to discard", v = "Discard", d = "Discard no more food")),
    (r"^tray_card_behind$", (), (q = "Choose the tray card to tuck", v = "Tuck", d = "Tuck nothing")),
    (r"^egg_bird$", (16, 47, 154, 218, 354, 358), (q = "Choose the next bird that gets 1 egg", v = "Lay an egg on", d = "Lay no more eggs")),
    (r"^cache_food$", (2, 43, 75, 198, 203, 231), (q = "Take 1 seed from the birdfeeder: cache it on this bird?", y = "Take the seed and cache it on this bird",
        n = "Take the seed and put it in the supply", d = "Take no seed", three = true)),
    (r"^keep_card$", (357,), (q = "Choose the discarded bonus card to keep", d = "Keep no bonus card")),
    (r"^keep_bonus$", (318,), (q = "Choose the first bonus card to keep (you may keep 2)", d = "Keep no bonus card")),
    (r"^keep_bonus_card$", (318,), (q = "Choose the second bonus card to keep", d = "Keep only one bonus card")),
    (r"^discard_bonus_1$", (263,), (q = "Choose a bonus card to discard", d = "Keep none of the drawn bonus cards")),
    (r"(_reset|reset_feeder)$", (), (q = "All dice in the birdfeeder show the same face. Reroll it first?", y = "Reroll the birdfeeder", n = "Keep the dice as they are")),
    (r"^(my_die|opp_die|die_select|die_\d+|attempt_\d+(_die_\d+)?)$", (), (q = "Choose a die to roll", v = "Roll")),
    (r"^die_to_remove$", (), (q = "Choose the food whose die leaves the birdfeeder", v = "Remove a die that shows", d = "Remove no die")),
    (r"^victim_die$", (), (q = "A food was stolen from you: gain 1 die from the birdfeeder", v = "Take", d = "Take no die")),
    (r"_die$", (), (q = "Choose a die from the birdfeeder", v = "Take", d = "Take no die")),
    (r"^continue_\d$", (), (q = "Food was cached. Roll again?", y = "Roll again (a miss returns the cached food)", n = "Stop and keep the cached food")),
    (r"^reroll_\d$", (), (q = "Reroll the dice that show no rodent?", y = "Reroll the dice without a rodent", n = "Stop rolling")),
    (r"^start_player$", (), (q = "Who takes a die first?", y = "Power owner first", n = "Other player first")),
    (r"^which_player$", (), (q = "Cache 1 rodent per predator of which player?", y = "Count the owner's predators", n = "Count the other player's predators")),
    (r"^card_or_egg$", (), (q = "Gain a card or lay an egg?", y = "Gain 1 card", n = "Lay 1 egg")),
    (r"^eggs_or_food$", (), (q = "Eggs or food?", y = "Lay 2 eggs on this bird", n = "Gain 2 dice from the birdfeeder")),
    (r"^hand_or_tuck$", (), (q = "Keep the chosen card or tuck it?", y = "Put the card in hand", n = "Tuck the card behind this bird")),
    (r"^give_rodent$", (), (q = "A rodent was found. Give it to the other player to lay up to 3 eggs here?", y = "Give the rodent away and lay the eggs", n = "Keep the rodent")),
    (r"^give_nectar$", (), (q = "Give 1 nectar to the other player?", y = "Give 1 nectar", n = "Do not give nectar")),
    (r"^cache_or_tuck$", (), (q = "Cache a food or tuck a card?", y = "Cache 1 food from the supply", n = "Tuck 1 card from hand")),
    (r"^gain_seed$", (), (q = "Gain a seed or tuck a card?", y = "Gain 1 seed", n = "Tuck 1 card from the deck")),
    (r"^discount_type$", (430,), (q = "Which discount for the bird you play?", y = "Ignore 1 invertebrate in the cost", n = "Ignore 1 egg in the cost")),
    (r"^discount_type$", (), (q = "Which discount for the bird you play?", y = "Ignore 1 seed in the cost", n = "Ignore 1 egg in the cost")),
    (r"^cache_fish$", (), (q = "A fish was rolled. Cache it?", y = "Cache the fish on this bird", n = "Put the fish in the supply")),
    (r"^move_fish$", (), (q = "Move 1 cached fish from this bird to your supply?", y = "Move 1 cached fish to the supply", n = "Leave the fish cached")),
    (r"^draw_\d$", (), (q = "Draw a card from the deck? (total wingspan under 110 cm: all are tucked, else discarded)", y = "Draw a card", n = "Stop drawing")),
    (r"^take_card$", (), (q = "Take the middle card of the tray?", y = "Take the middle tray card", n = "Leave the middle tray card")),
    (r"^move_bird$", (), (q = "Move this bird to the other player's board and draw 3 cards?", y = "Move the bird and draw 3 cards", n = "Leave the bird here")),
    (r"^discard_nectar$", (), (q = "Discard 1 nectar for this power?", y = "Discard 1 nectar", n = "Do not discard")),
    (r"^discard_invertebrate$", (), (q = "Discard 1 invertebrate for this power?", y = "Discard 1 invertebrate", n = "Do not discard")),
    (r"^discard_seed$", (), (q = "Discard 1 seed for this power?", y = "Discard 1 seed", n = "Do not discard", d = "Do not discard")),
    (r"cache_invertebrate$", (), (q = "Cache 1 invertebrate from your supply on a grassland bird?", y = "Cache 1 invertebrate", n = "Do not cache", d = "Do not cache")),
    (r"^lay_egg$", (), (q = "Lay 1 egg on this bird?", y = "Lay 1 egg on this bird", n = "Lay no egg")),
    (r"^lay_ground_egg$", (), (q = "Lay 1 egg on a bird with a ground nest?", y = "Lay 1 egg", n = "Lay no egg")),
    (r"^opp_\d_wants_egg$", (), (q = "Lay 1 egg on one of your birds?", y = "Lay 1 egg", n = "Lay no egg")),
    (r"^p\d_wants_discard$", (), (q = "Discard 1 egg from a wetland bird to gain 1 food?", y = "Discard 1 egg for 1 food", n = "Do not discard")),
    (r"^p\d_wants_fish$", (), (q = "Discard 1 card from hand to gain 1 fish?", y = "Discard 1 card for 1 fish", n = "Do not discard")),
    (r"^p\d_wants$", (427,), (q = "Discard 1 egg to draw 1 card?", y = "Discard 1 egg for 1 card", n = "Do not discard")),
    (r"^p\d_wants$", (), (q = "Discard 1 seed to lay 1 egg?", y = "Discard 1 seed for 1 egg", n = "Do not discard")),
    (r"^player_\d_discard$", (), (q = "Discard 1 card from hand to gain 1 invertebrate?", y = "Discard 1 card for 1 invertebrate", n = "Do not discard")),
    (r"^opp_wants$", (), (q = "Roll a die and gain that food?", y = "Roll a die", n = "Do not roll")),
    (r"^opp_participate$", (), (q = "Discard 2 resources to draw 2 bonus cards and keep 1?", y = "Discard 2 resources", n = "Do not take part")),
    (r"^cache_on_bird_\d+$", (), (q = "Cache 1 food on one of your other birds?", y = "Cache 1 food", n = "Cache nothing here")),
    (r"^additional_bird_sideways$", (), (q = "Place the bird sideways?", y = "Place it sideways", d = "Place it as a normal bird")),
    (r"^additional_bird_egg_\d$", (), (q = "Pay 1 egg for the bird you play", v = "Take 1 egg from")),
    (r"^(egg_from_bird|other_bird_egg|egg_bird_\d|opp_egg_bird_\d)$", (), (q = "Choose the bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^egg_bird$", (127, 157, 221), (q = "Choose the bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^p\d_egg_bird$", (304,), (q = "Choose the wetland bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^p\d_bird$", (427,), (q = "Choose the bird that gives 1 egg", v = "Take 1 egg from", d = "Take no egg")),
    (r"^bird$", (), (q = "Choose a cavity or star nest bird: all its eggs are discarded, 2 cards tucked per egg", v = "Discard all eggs from", d = "Discard no eggs")),
    (r"(^bird_\d|tuck_bird)$", (), (q = "Choose the bird that gets a tucked card", v = "Tuck a card under", d = "Tuck no more cards")),
    (r"cache_bird(_\d+)?$", (), (q = "Choose the bird to cache food on", v = "Cache on", d = "Cache no more food")),
    (r"^tailor_bird_\d+$", (), (q = "Build the connected group of birds with the same nest: choose the next bird", v = "Add to the group:", d = "The group is complete")),
    (r"^copy_bird$", (), (q = "Copy the power of which bird?", v = "Copy", d = "Copy nothing")),
    (r"^repeat_bird$", (), (q = "Repeat the power of which bird?", v = "Repeat", d = "Repeat nothing")),
    (r"^replace_bird$", (), (q = "Replace which forest bird?", v = "Replace", d = "Play it normally, replace nothing")),
    (r"(egg_bird|_egg|_egg_\d|ground_bird|target_bird|adjacent_bird|p\d_bird|opp_\d_bird)$", (), (q = "Choose the bird that gets 1 egg", v = "Lay an egg on", d = "Lay no egg")),
    (r"^(discard_food|food_to_discard|opp_food_\d)$", (), (q = "Choose the food to discard", v = "Discard", d = "Discard no food")),
    (r"^food_\d$", (92, 108, 298, 299, 346), (q = "Choose the next food to discard", v = "Discard", d = "Discard no more food")),
    (r"^(cache_food|cache_food_\d+|food_for_bird_\d+)$", (), (q = "Cache the food on this bird?", v = "Cache", y = "Cache it on this bird", n = "Put it in the supply", d = "Cache nothing")),
    (r"^cache_\d+$", (), (q = "Cache this food on the bird?", v = "Cache", y = "Cache it on this bird", n = "Put it in the supply", d = "Cache no more food")),
    (r"^cache_food_point$", (), (q = "Cache 1 food on this bird for the next point of the bonus card", v = "Cache", d = "Cache no more food")),
    (r"^food_type_\d+$", (412,), (q = "Which food do you gain?", y = "Gain 1 invertebrate", n = "Gain 1 seed", d = "Do not take this food", three = true)),
    (r"^food_type_\d+$", (), (q = "Which food do you gain?", v = "Gain", d = "Do not take this food")),
    (r"^steal_food$", (), (q = "Which food do you steal?", v = "Steal", d = "Steal nothing")),
    (r"(^food_(\d|type|from_feeder|choice)|_food|_food_\d+|_wild|^wild_food)$", (), (q = "Choose a food to gain", v = "Gain", d = "Gain no food")),
    (r"^target_habitat$", (), (q = "Choose the habitat the bird moves to", v = "Move to the", d = "Do not move the bird")),
    (r"^additional_bird_habitat$", (), (q = "Choose the habitat for the bird you play", v = "Play it in the")),
    (r"^habitat_choice$", (), (q = "Choose the habitat: 1 egg on each bird there", v = "Lay eggs in the")),
    (r"^additional_bird_card$", (), (q = "Choose a bird to play with this power", v = "Play", d = "Play no bird")),
    (r"^rodent_card_\d$", (), (q = "Pay a rodent of the cost with a hand card?", v = "Pay a rodent with", d = "Pay the remaining rodents with food")),
    (r"^(give_card|card_to_give)$", (), (q = "Give 1 card to the other player?", v = "Give", y = "Give 1 card", n = "Give no card")),
    (r"^(discard_card|p\d_card|player_\d_card|opp_card_\d)$", (), (q = "Choose the card to discard", v = "Discard", d = "Discard no card")),
    (r"draw_src_\d+$", (), (q = "Draw a card: from the tray or the deck", v = "Take", d = "Draw no card")),
    (r"^(tray_card|card_choice)$", (280, 337, 398), (q = "Choose the tray card to tuck", v = "Tuck", d = "Tuck nothing")),
    (r"^tray_card$", (), (q = "Choose the tray card to take", v = "Take", d = "Take nothing")),
    (r"^card_choice$", (271, 315, 356), (q = "Choose the tray card to take", v = "Take", d = "Take nothing")),
    (r"^tray_pick$", (), (q = "Tie for the smallest bird: choose the tray card to tuck", v = "Tuck")),
    (r"(card_to_tuck(_\d)?|tuck_card(_\d)?|^card_\d|^tuck_\d+|^tuck_hand|^card_choice)$", (), (q = "Tuck a card from your hand", v = "Tuck", y = "Tuck 1 card", n = "Tuck no card", d = "Tuck no card")),
    (r"^keep_card$", (), (q = "Choose the card to keep",)),
    (r"^(keep_bonus|keep_bonus_card|opp_keep_bonus)$", (), (q = "Choose the bonus card to keep", d = "Keep no bonus card")),
    (r"^(discard_bonus.*|discard_drawn_\d)$", (), (q = "Choose a bonus card to discard",)),
    (r"^score_card$", (), (q = "Score one of your bonus cards now: cache that much food here", d = "Score none")),
    (r"^copy_card$", (), (q = "Copy one of the other player's bonus cards", d = "Copy none")),
    (r"^(p1_pick|opp_pick)$", (), (q = "Choose one of the drawn cards", d = "Take no card")),
    (r"^wetland_bird$", (), (q = "Choose the wetland card to use",)),
    (r"^tuck_index$", (), (q = "Tuck one of the 2 drawn cards, the other goes to your hand",)),
    (r"^select_card_\d$", (), (q = "Choose the next tray card to discard", d = "Discard no more tray cards")),
    (r"^tray_action$", (), (q = "Reset or refill the tray first?", d = "Leave the tray as it is (decline)")),
    (r"^turtle_dove_choice$", (), (q = "Food, egg or card?",)),
    (r"^opp_resource_type_\d$", (), (q = "Choose the resource to discard",)),
    (r"^action$", (314,), (q = "Fruit or nectar?",)),
    (r"^action$", (266,), (q = "Tuck the card or keep it?", y = "Tuck the card behind this bird", n = "Put the card in hand")),
    (r"action$", (), (q = "Tuck a card and / or cache a fruit on your forest birds?", d = "Do nothing (decline)")),
    (r"^food_discard_count$", (298,), (q = "How many food do you discard?", d = "Discard no food")),
    (r"^(food_count|food_discard_count|rodent_to_discard|fish_to_discard)$", (), (q = "How many do you discard?", d = "Discard nothing (decline)")),
    (r"^(rodent_to_cache|fish_to_cache|cache_count)$", (), (q = "How many do you cache?", d = "Cache nothing (decline)")),
    (r"^eggs_to_lay$", (), (q = "How many eggs do you lay on this bird?",)),
    (r"^seed_count$", (), (q = "How many seeds do you discard? (1 egg each)",)),
    (r"^tuck_count$", (), (q = "How many cards do you tuck?",)),
]
const WP_UNWORDED = Dict{String, Int}()
const WP_NOWORD = (q = "Choose",)

wp_row(kn, card) = (i = findfirst(((re, cards, _),) -> occursin(re, kn) && (isempty(cards) || card in cards), WP_WORDS); i === nothing ? nothing : WP_WORDS[i])
function wp_words(kn, card)
    r = wp_row(kn, card); r === nothing || return r[3]
    k = card == 0 ? kn : "$(kn) card $(card)"; WP_UNWORDED[k] = get(WP_UNWORDED, k, 0) + 1
    return WP_NOWORD
end

const WP_GAIN = Dict{Int, String}(c => t for (cs, t) in (
    ((27,), "Gain 1 fish from the supply"), ((104,), "Gain 1 invertebrate from the supply"), ((343,), "Gain 1 nectar from the supply"),
    ((117,), "Gain 1 seed from the birdfeeder"), ((164,), "Cache 1 rodent from the supply on this bird"), ((119,), "Tuck 1 card from the deck behind this bird"),
    ((62, 76, 115, 156, 171, 200, 245), "Cache 1 seed from the supply on this bird"),
    ((59, 172, 174, 219, 323, 361, 363, 417, 419, 420), "Lay 1 egg on this bird"), ((204,), "Lay 1 egg on each bird in this column"),
    ((16, 47, 154, 218, 354, 358), "Lay all the eggs of this power"),
    ((550,), "Gain 1 seed from the supply"), ((565,), "Gain 1 invertebrate from the supply"), ((551,), "Draw 1 bonus card, then discard 1"),
    ((567,), "Draw 1 card from the deck"), ((499,), "Draw 1 card (tray or deck)"), ((518,), "Tuck 1 card from the deck behind this bird"),
    ((548, 549, 557, 561), "Lay all the eggs of this power"), ((514,), "Lay 2 eggs on each adjacent platform or star nest"),
    ((574,), "Lay 1 egg on each bird in this row and column"), ((495, 515, 524, 528, 535), "Lay 1 egg on this bird"), ((487,), "Gain 1 rodent from the supply")) for c in cs)
const WP_REFUSE = Dict("Gain" => "Take nothing", "Cache" => "Cache nothing", "Tuck" => "Tuck no card", "Lay" => "Lay no egg", "Draw" => "Draw nothing")
const WP_GIFT = Dict{Int, String}(c => t for (cs, t) in (
    ((21, 36, 281, 312), "1 fruit from the supply"), ((105, 220, 334), "1 invertebrate from the supply"), ((182,), "1 fish from the supply"),
    ((194, 285, 309, 400), "1 seed from the supply"), ((284, 305, 340, 347), "1 nectar from the supply"),
    ((61, 181, 191, 217, 227, 253, 265), "1 card from the deck"), ((402,), "1 card from the deck and 1 invertebrate"), ((403,), "2 cards from the deck"),
    ((406,), "1 card from the deck (it stays only if it can live in the wetland)"),
    ((414,), "1 card from the deck (it stays only if its cost has an invertebrate or a seed)"),
    ((290, 324, 409, 416, 428), "the card the other player gives you"), ((333,), "the nectar the other player gives you"),
    ((275,), "the rodent the other player gives you")) for c in cs)
function wp_gain_words(H, w, run, foe)
    if foe
        g = get(WP_GIFT, run, "")
        if run in (46, 90)
            i = findlast(i -> gi(H, 1, iPCT(i)) == T_FOOD && gi(H, 1, iPCP(i)) == gi(H, 1, F_PCKP) && key_name(gi(H, 1, iPCK(i))) in ("food_choice", "food_type"), 1:gi(H, 1, F_PC_N))
            i === nothing || (g = "1 $(WP_FOOD[gi(H, 1, iPCV(i))]) from the supply")
        elseif run == 286
            g = "$(wp_plural(div(count_ones(dice_with_food(H, 1, 2)), 2), "seed")) from the birdfeeder"
        end
        return isempty(g) ? w : (q = "Take $(g)?", y = "Take $(g)", d = "Take nothing")
    end
    g = get(WP_GAIN, run, ""); isempty(g) && return w
    return (q = g * "?", y = g, n = "Choose the birds one by one", d = WP_REFUSE[first(split(g))], three = true)
end
wp_named(H, D, x, s) = (c = x.kn == "use_gain" && x.foe ? offered_card(H, 1) : 0; c == 0 ? s : replace(s, "the card the other player gives you" => "$(D.name[c]) from the other player"))

function wp_ctx(H, C)
    p = acting_player(H, 1); ph = gi(H, 1, F_PHASE); k = gi(H, 1, F_PCK); own = 0; run = 0; kn = ""; foe = false; way = Tuple{Int, Int}[]
    if k >= KB_SHARED && ph in (PH_WHITE, PH_BROWN, PH_PINK, PH_END_ROUND, PH_END_GAME)
        kn = key_name(k); pp = gi(H, 1, F_PPB_P); pk = gi(H, 1, F_PPB_K)
        (1 <= pp <= 2 && 1 <= pk <= gi(H, 1, iNB(pp))) && (own = run = gi(H, 1, iBCARD(pp, pk)))
        pre = gi(H, 1, F_PCKP)
        if pre != 0 && own != 0
            pv = Dict{Tuple{String, Int}, String}((key_name(gi(H, 1, iPCK(i))), gi(H, 1, iPCP(i))) => pc_value_string(H, 1, i) for i in 1:gi(H, 1, F_PC_N))
            try
                y = pre
                card(z) = (c = key_owner_card(H, C, 1, pv, z); c > 0 ? c : error("no card for prefix $(z)"))
                if own == 560 && y > PFX_PRED && y % PFX_PRED != 0
                    append!(way, ((PFX_COPY, card(y % PFX_PRED)), (0, card(y)))); y = 0
                end
                while y != 0
                    r = y % PFX_PRED; pushfirst!(way, (r % 4, card(y))); y = r == 0 ? 0 : y - r + r ÷ 4
                end
                run = way[end][2]
            catch e
                empty!(way)
                aplog("NOTE copied power not found: ", first(sprint(showerror, e), 120))
                s = "copied power not found: $(kn) card $(own)"; WP_UNWORDED[s] = get(WP_UNWORDED, s, 0) + 1
            end
        end
    end
    k in (K_RESET_FOOD, K_PAY_SRC, K_PAY_KIND) && (kn = key_name(k))
    own != 0 && (foe = gi(H, 1, F_PPB_P) != p)
    w = isempty(kn) ? WP_NOWORD : wp_words(kn, run)
    kn == "use_gain" && (w = wp_gain_words(H, w, run, foe))
    return (p = p, who = p, ph = ph, k = k, kn = kn, own = own, run = run, way = way, foe = foe, w = w)
end

function wp_way(D, x)
    a = x.own; foe = x.foe ? "the other player's bird" : ""; s = D.name[a] * (x.foe ? " ($(foe))" : ""); chain = false; by = a
    for (d, c) in x.way
        if d == PFX_WHITE
            s = "$(D.name[c]) ($(foe)$(x.foe ? ", " : "")just played through $(D.name[a]))"; a = c; chain = false
        else
            s *= (chain ? ", which " : " ") * (d == PFX_COPY ? "copies" : d == PFX_REPEAT ? (by in (580, 589) ? "activates" : "repeats") : "runs") * " the power of $(D.name[c])"; chain = true
        end
        by = c
    end
    return s, a
end
wp_waiting(H, x) = x.run == 298 && occursin(r"^(food_discard_count|food_\d(_give)?)$", x.kn) ? wp_nth(wp_plist(H, T_LBONUS, ("_temp_bonus_cards",)), 1) : 0

wp_plural(n, s) = "$(n) $(s)$(n == 1 ? "" : "s")"
function wp_costtext(fc)
    s = join(["$(fc[f]) $(WP_FOOD[f])" for f in 1:6 if fc[f] > 0], fc[8] == 1 ? " or " : " + ")
    fc[7] > 0 && (s = isempty(s) ? "$(fc[7]) wild" : s * " + $(fc[7]) wild")
    return isempty(s) ? "free" : s
end
wp_costtext(C, c) = wp_costtext(pb_cost(C, c, 0))
wp_first_food(H, C, p) = (f = fan_reset_food(H, C, 1, p, A_YES); (gi(H, 1, iFOOD(p, f)) > 0 ? "" : "cached ") * WP_FOOD[f])
wp_asks_food(H, C, p) = RESET_FOOD_CHOICE && count(f -> food_avail(H, C, 1, p, f, 0, MD_ANY) > 0, 1:6) >= 2
wp_reset_pay(H, C, p) = wp_asks_food(H, C, p) ? "1 food (you choose it next)" : "1 $(wp_first_food(H, C, p))"
wp_ent(H, k) = something(findfirst(i -> gi(H, 1, iPCK(i)) == k && gi(H, 1, iPCP(i)) == gi(H, 1, F_PCKP), 1:gi(H, 1, F_PC_N)), 0)
wp_val(H, k) = (i = wp_ent(H, k); i == 0 ? -1 : gi(H, 1, iPCV(i)))
wp_pb_card(H, x) = (ci = wp_val(H, K_ADD_BIRD_CARD); 0 <= ci < gi(H, 1, iHLEN(x.who)) ? gi(H, 1, iHAND(x.who, ci + 1)) : 0)
function wp_pb_question(H, C, D, x)
    c = wp_pb_card(H, x); h = gi(H, 1, F_PF_HAB)
    s = c == 0 ? "the bird" : D.name[c]; hs = 1 <= h <= 3 ? " in the $(WP_HAB[h])" : ""
    x.k == K_PB_TOP && return "Play $(s)$(hs) on top of another bird?"
    x.k == K_PB_TOP_BIRD && return "Choose the bird$(hs) that $(s) covers"
    c == 0 && return x.w.q
    j = wp_ent(H, KA_DISCOUNT); off = j != 0 && gi(H, 1, iPCV(j)) == 1
    fc = pb_cost(C, c, off ? (x.run == 430 ? 1 : 2) : 0)
    nr = count(1:3) do m
        e = wp_ent(H, K_RODENT_CARD_1 + m - 1); e != 0 && gi(H, 1, iPCT(e)) in (T_INT, T_BOOL)
    end
    fc = Base.setindex(fc, max(0, fc[5] - nr), 5)
    ch = join(["$(gi(H, 1, iPFS(f))) $(WP_FOOD[f])" for f in 1:6 if gi(H, 1, iPFS(f)) > 0], ", ")
    return "Pay for $(s)$(hs) (cost: $(wp_costtext(fc)))" * (isempty(ch) ? "" : ". Chosen: $(ch)")
end
function wp_plist(H, tag, keys = ())
    for i in gi(H, 1, F_PC_N):-1:1
        (gi(H, 1, iPCT(i)) == tag && gi(H, 1, iPCP(i)) == gi(H, 1, F_PCKP) && (isempty(keys) || key_name(gi(H, 1, iPCK(i))) in keys)) || continue
        return [gi(H, 1, iPCL(gi(H, 1, iPCV(i)) + m)) for m in 1:gi(H, 1, iPCLEN(i))]
    end
    return Int[]
end
wp_nth(v, i) = 1 <= i <= length(v) ? v[i] : 0

function wp_shown(H, C, x)
    one(tag, k) = wp_nth(wp_plist(H, tag, (k,)), 1)
    x.kn == "use_gain" && x.foe && return (offered_card(H, 1), 0)
    x.kn == "hand_or_tuck" && return (wp_nth([c for c in wp_plist(H, T_LCARD, ("_looked_cards",)) if c > 0 && has_hab(C, c, WETLAND)], max(0, wp_val(H, KO_WETLAND_BIRD)) + 1), 0)
    FANPACKS || return (0, 0)
    x.kn in ("fan_discard_or_keep", "fan_redraw_card") && return (one(T_LCARD, "_drawn_cards"), 0)
    x.kn == "fan_copy_power" && return (max(0, wp_val(H, KF_I_RUN_CARD)), 0)
    (x.kn == "fan_redraw_bonus" || (x.kn == "fan_opp_accept" && x.run in (493, 568))) && return (0, one(T_LBONUS, "_drawn_bonus_cards"))
    if x.kn == "fan_opp_accept" && x.run == 528
        o = gi(H, 1, F_PPB_P); n = wp_val(H, KF_GIVE_BONUS); return (0, 0 <= n < gi(H, 1, iBONLEN(o)) ? gi(H, 1, iBON(o, n + 1)) : 0)
    end
    x.kn == "use_gain" && x.run in (568, 587) && return (0, wp_nth(wp_plist(H, T_LBONUS, ("_drawn_bonus_cards",)), max(0, wp_val(H, KA_KEEP_BONUS)) + 1))
    return (0, 0)
end

function wp_known(H, C, D, x, q)
    kn = x.kn; val(k) = wp_val(H, k); nb = gi(H, 1, iNB(x.who)); bird(j) = 1 <= j <= nb ? D.name[gi(H, 1, iBCARD(x.who, j))] : "?"
    foods(v) = join(("$(count(==(f), v)) $(WP_FOOD[f])" for f in 1:6 if f in v), ", "); faces(v) = join((WP_FACE[f] for f in v), ", ")
    bon(b) = "$(D.bonus[b]) (now $(wp_plural(bonus_score(H, C, 1, x.p, b), "point")))"
    if x.k in (K_PAY_SRC, K_PAY_KIND)
        f = val(K_I_PAY_FOOD); pc = x.ph == PH_FOOD_PAY ? gi(H, 1, F_PF_CARD) : 0; f in 1:6 || return q
        s = x.k == K_PAY_SRC ? "where does this 1 $(WP_FOOD[f]) come from?" : "Rock Ptarmigan pays 1 $(WP_FOOD[f]): which of its foods leaves?"
        return pc > 0 ? "Pay for $(D.name[pc]): $(s)" : uppercasefirst(s)
    end
    c, b = wp_shown(H, C, x)
    kn == "hand_or_tuck" && return c == 0 ? q : "Keep $(D.name[c]) or tuck it?"
    kn == "use_gain" && c != 0 && return wp_named(H, D, x, q)
    c != 0 && (q *= " ($(D.name[c]))"); b != 0 && (q *= " " * bon(b))
    m = match(r"^cache_bird_(\d)$", kn)
    if m !== nothing && x.run == 401
        h = gi(H, 1, iBHAB(x.who, get(wp_birds(H, x.who), x.run, gi(H, 1, F_PPB_K))))
        j = wp_nth([j for j in 1:nb if gi(H, 1, iBHAB(x.who, j)) == h], parse(Int, m[1]) + 1)
        return j == 0 ? q : "Choose the food to cache on $(bird(j))"
    elseif startswith(kn, "reroll_")
        v = wp_plist(H, T_LDIE, ("_dice_state",)); isempty(v) || return "The dice show $(faces(v)) ($(count(==(2), v)) with a rodent). $(q)"
    elseif occursin(r"^draw_\d$", kn)
        v = wp_plist(H, T_LCARD, ("_drawn_cards",)); isempty(v) || return "$(q) So far: $(wp_plural(length(v), "card")), $(sum(cv(C, c, C_WING) for c in v)) cm"
    elseif x.run in (92, 108) && occursin(r"^food_\d(_give)?$", kn)
        v = [val(k_food_give_i(i)) for i in 1:parse(Int, match(r"\d", kn).match) - 1]; isempty(v) || return "$(q). Chosen: $(foods(v))"
    elseif occursin(r"^(additional_bird_(egg_\d|habitat|sideways)|rodent_card_\d|replace_bird)$", kn)
        c = wp_pb_card(H, x); c == 0 && return q
        s = replace(q, "the bird you play" => D.name[c], "the bird sideways" => "$(D.name[c]) sideways"); return s == q ? "$(D.name[c]): $(q)" : s
    elseif startswith(kn, "tailor_bird_")
        v = [bird(val(KA_TAILOR_I + i) + 1) for i in 1:parse(Int, match(r"\d+$", kn).match) - 1]; isempty(v) || return "$(q). Group so far: $(join(v, ", "))"
    end
    FANPACKS || return q
    if kn == "fan_opp_accept" && x.run == 454
        f = val(KF_GIVE_FOOD); f in 1:6 && return replace(q, "1 food" => "1 $(WP_FOOD[f])")
    elseif kn == "fan_draw_more"
        v = wp_plist(H, T_LCARD, ("_drawn_cards",)); return "$(q). So far: $(wp_plural(length(v), "card")), $(wp_plural(sum(cv(C, c, C_VP) for c in v; init = 0), "point"))"
    elseif kn == "fan_roll_more"
        v = [gi(H, 1, iPCV(e)) for e in (wp_ent(H, KF_I_ROLL_1 + 2i) for i in 0:2) if e != 0 && gi(H, 1, iPCT(e)) == T_DIE]; return "$(q). Rolled so far: $(faces(v))"
    elseif x.run in (478, 494, 538, 585) && kn in ("use_gain", "fan_count", "fan_keep_both")
        v = wp_plist(H, T_LBONUS, ("_drawn_bonus_cards",)); isempty(v) || return "$(q) Drawn: $(join((bon(b) for b in v), ", "))"
    end
    return q
end

function wp_tray_slot(H, C, x, i)
    ok = !(x.kn in ("tray_card", "tray_card_behind")) ? nothing :
        x.run == 85 ? (c -> has_hab(C, c, GRASSLAND)) : x.run == 230 ? (c -> has_hab(C, c, WETLAND)) :
        x.run == 335 ? (c -> cv(C, c, C_NEST) in (NEST_PLATFORM, NEST_WILD)) : x.run == 398 ? (c -> cv(C, c, C_FC) > 0) :
        x.run == 337 ? nothing : (c -> true)
    ok === nothing && return i + 1
    return wp_nth([t for t in 1:3 if gi(H, 1, iTRAY(t)) != 0 && ok(gi(H, 1, iTRAY(t)))], i + 1)
end

function wp_num(H, C, D, x, i, nopt, hide)
    kn = x.kn; q = x.who
    cardopt(v, c) = c == 0 ? nothing : ("$(v) $(hide ? "a card" : D.name[c])", (card_id = c, kind = "card"))
    bonopt(v, b) = b == 0 ? nothing : ("$(v) $(hide ? "a bonus card" : D.bonus[b])", (bonus_id = b, kind = "bonus"))
    n = i; r = nothing
    if kn == "keep_card" && x.run == 357
        r = bonopt("Keep", gi(H, 1, iBDISC(i + 1)))
    elseif kn in ("keep_bonus", "keep_bonus_card", "fan_score_drawn")
        r = bonopt(get(x.w, :v, "Keep"), wp_nth(wp_plist(H, T_LBONUS, ("_drawn_bonus_cards", "_temp_bonus_cards", "_bonus_cards")), i + 1))
    elseif kn == "opp_keep_bonus"
        r = bonopt("Keep", wp_nth(wp_plist(H, T_LBONUS, ("_opp_bonus_cards",)), i + 1))
    elseif kn in ("fan_tuck_drawn", "fan_play_card", "fan_top_card", "fan_opp_keep_card")
        r = cardopt(get(x.w, :v, "Choose"), wp_nth(wp_plist(H, T_LCARD, ("_drawn_cards",)), i + 1))
    elseif kn == "fan_jay_card"
        r = cardopt("Tuck", wp_nth(wp_plist(H, T_LCARD, ("_fan_jay_cards",)), i + 1))
    elseif kn in ("fan_give_bonus", "fan_opp_give_bonus")
        r = bonopt("Give", gi(H, 1, iBON(q, i + 1)))
    elseif kn == "fan_jay_kind"
        i <= 2 && (r = (("Cache a food the other player paid", "Lay the egg on this bird", "Tuck a card the other player discarded")[i + 1], (kind = "other",)))
    elseif kn == "fan_cost_kind"
        i <= 2 && (r = (("Discard a food", "Discard an egg", "Discard a card")[i + 1], (kind = "other",)))
    elseif kn == "fan_count"
        f = x.run in (449, 489) ? "seed" : x.run in (457, 546) ? "fish" : x.run in (459, 526) ? "invertebrate" : "rodent"; v = get(x.w, :v, "Cache")
        all_ = x.run in (459, 479) ? wp_val(H, KF_I_N) : 0
        r = (n == 0 ? "$(v) nothing" : n == 9 && all_ > 9 ? "$(v) all $(all_) $(f)" : "$(v) $(n) $(f)" * (x.run == 538 ? " (draw $(wp_plural(2n, "more bonus card")))" : ""), (kind = "other",))
    elseif kn in ("keep_card", "tuck_index", "tuck_card", "give_card", "p1_pick", "opp_pick")
        r = cardopt(kn in ("tuck_index", "tuck_card") ? "Tuck" : kn == "give_card" ? "Give" : endswith(kn, "pick") ? "Take" : kn == "keep_card" ? get(x.w, :v, "Keep") : "Keep", wp_nth(wp_plist(H, T_LCARD), i + 1))
    elseif kn == "wetland_bird"
        r = cardopt("Use", wp_nth([c for c in wp_plist(H, T_LCARD) if c > 0 && has_hab(C, c, WETLAND)], i + 1))
    elseif kn == "score_card" || startswith(kn, "discard_bonus")
        r = bonopt(kn == "score_card" ? "Score" : "Discard", gi(H, 1, iBON(q, i + 1)))
    elseif startswith(kn, "discard_drawn")
        r = bonopt("Discard", gi(H, 1, iBON(q, gi(H, 1, iBONLEN(q)) - nopt + i + 1)))
    elseif kn == "copy_card"
        r = bonopt("Copy", gi(H, 1, iBON(opp(q), i + 1)))
    elseif startswith(kn, "select_card")
        sel = wp_plist(H, T_LINT, ("_cards_to_discard",)); t = wp_nth([t for t in 1:3 if gi(H, 1, iTRAY(t)) != 0 && !(t in sel)], i + 1)
        t > 0 && (c = gi(H, 1, iTRAY(t)); r = ("Discard $(D.name[c]) from the tray", (card_id = c, tray_slot = t, where = "tray", kind = "tray")))
    elseif endswith(kn, "_die")
        foods = x.run in (155, 241, 376, 109) ? (1, 4) : x.run == 209 ? (2, 4) : x.run == 370 ? (1, 5) : x.run == 396 ? (1, 2) : x.run == 117 ? (2,) : (1, 3, 5)
        f = 0
        for e in 1:gi(H, 1, F_PC_N)
            (gi(H, 1, iPCT(e)) == T_FOOD && gi(H, 1, iPCP(e)) == gi(H, 1, F_PCKP) && gi(H, 1, iPCV(e)) in foods) && (f = gi(H, 1, iPCV(e)))
        end
        f == 0 && (f = something(findfirst(g -> g in foods && dice_with_food(H, 1, g) != 0, 1:6), 0))
        d = f == 0 ? 0 : wp_nth([d for d in 1:gi(H, 1, F_DICE_N) if (dice_with_food(H, 1, f) >> (d - 1)) & 1 == 1], i + 1)
        d > 0 && (fc = WP_FACE[gi(H, 1, iDICE(d))]; r = ("Take the $(fc) die (as $(WP_FOOD[f]))", (die = fc, die_index = d, where = "feeder", food = WP_FOOD[f], kind = "die")))
    elseif kn == "tray_action"
        i <= 2 && (r = (("Leave the tray as it is", "Reset the tray (3 new cards)", "Refill the empty tray slots")[i + 1], (kind = "other",)))
    elseif kn == "turtle_dove_choice"
        i <= 2 && (r = (("Gain 1 die from the birdfeeder", "Lay 1 egg", "Draw 1 card")[i + 1], (kind = "other",)))
    elseif startswith(kn, "opp_resource_type")
        have = [s for (s, v) in (("a food", total_food_avail(H, C, 1, q, MD_ANY)), ("an egg", total_eggs(H, 1, q)), ("a card", gi(H, 1, iHLEN(q)))) if v > 0]
        i < length(have) && (r = ("Discard " * have[i + 1], (kind = "other",)))
    elseif kn == "action" && x.run == 314
        i <= 1 && (r = (("Gain 1 fruit", "Discard 1 fruit to gain 1 nectar")[i + 1], (kind = "food", food = ("fruit", "nectar")[i + 1])))
    elseif endswith(kn, "action")
        hc = gi(H, 1, iHLEN(q)) > 0; hf = gi(H, 1, iFOOD(q, 4)) > 0
        i <= 3 && (r = (((hc && hf) ? "Tuck a card and cache a fruit" : hc ? "Tuck a card" : "Cache a fruit", "Only tuck a card", "Only cache a fruit", "Do nothing")[i + 1], (kind = "other",)))
    elseif kn == "food_count"
        f = x.run == 93 ? "invertebrate" : x.run == 152 ? "seed" : "food"
        r = ("Discard $(n) $(f)" * (x.run == 346 ? " (lay $(wp_plural(n, "egg")))" : " (tuck $(wp_plural(n, "card")))"), (kind = "other",))
    elseif kn == "food_discard_count"
        r = (wp_waiting(H, x) == 0 ? "Discard $(n) food (draw $(wp_plural(n + 1, "bonus card")), keep 1)" : n == 0 ? "Discard no food (only the card you drew)" :
             "Discard $(n) food (draw $(wp_plural(n, "more bonus card")), keep 1 of $(n + 1))", (kind = "other",))
    elseif kn == "rodent_to_discard"
        r = ("Discard $(n) rodent for $(n) nectar", (kind = "other",))
    elseif kn == "fish_to_discard"
        r = ("Discard $(n) fish (tuck $(wp_plural(n, "card")))", (kind = "other",))
    elseif kn in ("rodent_to_cache", "fish_to_cache", "cache_count")
        f = kn == "cache_count" ? "seed" : first(split(kn, '_')); r = ("Cache $(n) $(f)", (kind = "other",))
    elseif kn == "eggs_to_lay"
        r = ("Lay $(wp_plural(n, "egg"))", (kind = "other",))
    elseif kn == "seed_count"
        r = ("Discard $(n) seed (lay $(wp_plural(n, "egg")))", (kind = "other",))
    elseif kn == "tuck_count"
        r = ("Tuck $(wp_plural(n, "card"))", (kind = "other",))
    end
    r !== nothing && return r
    s = "number:" * (isempty(kn) ? "phase$(x.ph)" : kn) * " card $(x.run)"; WP_UNWORDED[s] = get(WP_UNWORDED, s, 0) + 1
    return ("Choice $(i + 1)", (kind = "other",))
end

function wp_opt(H, C, D, x, a, ll, hide)
    p = x.p; q = x.who; ph = x.ph; k = x.k; w = x.w; pow = !isempty(x.kn)
    verb = get(w, :v, pow ? "Choose" : "")
    seen(c) = !hide || hk_known(H, 1, c)
    if 1 <= a <= 4 && ph == PH_NORMAL
        g(h) = oc_gain(cols_used(H, 1, p, h))
        return (("Play a bird", "Gain food ($(g(1)) $(g(1) == 1 ? "die" : "dice"))", "Lay eggs ($(wp_plural(g(2), "egg")))", "Draw cards ($(wp_plural(g(3), "card")))")[a], (kind = "main",))
    elseif A_HAB_SEL <= a < A_BIRD_SEL
        h = a - A_HAB_SEL + 1; ns = cols_used(H, 1, p, h); e = ns < 5 ? egg_cost(ns) : 0
        return ("Play it in the $(WP_HAB[h])" * (ns < 5 ? " (column $(ns + 1), $(wp_plural(e, "egg")))" : " (row is full)"), (kind = "habitat", habitat = WP_HAB[h], column = ns < 5 ? ns + 1 : nothing))
    elseif A_BIRD_SEL <= a < A_SLOT_SEL
        c = gi(H, 1, iHAND(p, a - A_BIRD_SEL + 1))
        return ("Play $(D.name[c])", (kind = "bird", card_id = c, where = "hand"))
    elseif A_SLOT_SEL <= a < A_HAND
        return ("Column $(a - A_SLOT_SEL + 1)", (kind = "other", column = a - A_SLOT_SEL + 1))
    elseif A_HAND <= a < A_BOARD
        i = a - A_HAND + 1; c = i <= gi(H, 1, iHLEN(q)) ? gi(H, 1, iHAND(q, i)) : 0
        v = ph == PH_SETUP ? "Keep" : ph == PH_FOOD_PAY ? "Pay a rodent with" : pow ? verb : "Discard"
        play = x.kn == "additional_bird_card"
        if x.run == 438 && x.kn == "tuck_card_2"
            for e in 1:gi(H, 1, F_PC_N)
                (key_name(gi(H, 1, iPCK(e))) == "tuck_card_1" && gi(H, 1, iPCP(e)) == gi(H, 1, F_PCKP)) && (i > gi(H, 1, iPCV(e)) && (c = gi(H, 1, iHAND(q, i + 1))))
            end
        end
        return ("$(v) $(play || seen(c) ? D.name[c] : ph == PH_SETUP ? "an item" : "a card")", (kind = play ? "bird" : "card", card_id = c, where = "hand"))
    elseif A_BOARD <= a < A_FOOD || A_NO < a < A_FEEDER
        o = a < A_FOOD ? q : opp(q); j = a < A_FOOD ? a - A_BOARD + 1 : a - A_NO
        c = gi(H, 1, iBCARD(o, j)); e = gi(H, 1, iBEGG(o, j)); h = gi(H, 1, iBHAB(o, j)); lim = cv(C, c, C_EGGLIM)
        v = ph == PH_EGG_PLACE ? "Lay an egg on" : ph in (PH_EGG_PAY, PH_DC_BONUS) ? "Take 1 egg from" :
            k == K_ON_TOP_BIRD ? (cv(C, gi(H, 1, iHAND(p, gi(H, 1, F_PPB_HIDX) + 1)), C_ONTOP) == 1 && !is_cassowary(gi(H, 1, iHAND(p, gi(H, 1, F_PPB_HIDX) + 1))) ? "Play on top of" : "Replace") :
            k in (K_SEL_TEAL, K_SEL_YELLOW) ? "Use" : verb
        eg = occursin("egg", lowercase(v))
        return ("$(v) $(D.name[c])" * (eg ? " ($(e) of $(lim))" : "") * (ph == PH_DC_BONUS ? " for 1 extra card" : ""),
                (kind = eg ? "egg" : "bird", card_id = c, player = o, habitat = WP_HAB[h], column = gi(H, 1, iBCOL(o, j)) + 1))
    elseif A_FOOD <= a < A_FOOD + 6
        f = WP_FOOD[a - A_FOOD + 1]
        if ph == PH_SETUP
            return (hide ? "Keep an item" : "Keep 1 $(f)", (kind = "food", food = f, where = "supply"))
        end
        s = ph == PH_FOOD_PAY && k != K_PAY_KIND ? "Pay 1 $(f)" : ph == PH_DC_BONUS ? "Pay 1 $(f) for 1 extra card" : ph == PH_EGG_DISCARD ? "Discard 1 $(f)" :
            ph == PH_FOOD_SEL ? "Take it as $(f)" : x.kn == "die_to_remove" ? "$(verb) $(f)" : "$(verb) 1 $(f)"
        return (s, (kind = "food", food = f, where = ph == PH_FOOD_SEL ? "feeder" : "supply"))
    elseif 114 <= a <= 116 && x.kn == "additional_bird_habitat"
        h = a - 113; ns = cols_used(H, 1, q, h); e = ns < 5 ? max(0, egg_cost(ns) - (x.run in (477, 546) ? 5 : x.run == 295 ? 1 : 0)) : 0
        return ("$(verb) $(WP_HAB[h])" * (ns < 5 ? " (column $(ns + 1), $(wp_plural(e, "egg")))" : " (row is full)"), (kind = "habitat", habitat = WP_HAB[h]))
    elseif 114 <= a <= 116
        return ("$(verb) $(WP_HAB[a - 113])", (kind = "habitat", habitat = WP_HAB[a - 113]))
    elseif A_NUMERIC <= a < A_TRAY_DECK
        i = a - A_NUMERIC
        if k == K_SETUP_BONUS && ph == PH_SETUP
            b = gi(H, 1, iBON(p, i + 1))
            return (hide ? "Keep a bonus card" : "Keep $(D.bonus[b])", (kind = "bonus", bonus_id = b))
        end
        return wp_num(H, C, D, x, i, count(b -> A_NUMERIC <= b < A_TRAY_DECK, ll), hide)
    elseif A_TRAY_DECK <= a < A_TRAY_DECK + 3
        t = pow ? wp_tray_slot(H, C, x, a - A_TRAY_DECK) : a - A_TRAY_DECK + 1
        c = t > 0 ? gi(H, 1, iTRAY(t)) : 0
        c == 0 && return ("Tray card $(a - A_TRAY_DECK + 1)", (kind = "tray",))
        return ("$(pow ? verb : "Take") $(D.name[c]) from the tray", (kind = "tray", card_id = c, where = "tray", tray_slot = t))
    elseif a == A_TRAY_DECK + 3
        return ("Draw from the deck", (kind = "deck",))
    elseif a == A_YES || a == A_NO
        y = a == A_YES
        s = ph == PH_GF_RESET ? (y ? "Pay $(wp_reset_pay(H, C, p)) and reroll the birdfeeder" : "Do not reroll") :
            ph == PH_LE_BONUS ? (y ? "Discard a card or food for 1 extra egg" : "No extra egg") :
            ph == PH_DC_RESET ? (y ? "Pay $(wp_reset_pay(H, C, p)) and refresh the tray" : "Keep the tray") :
            ph == PH_FOOD_SEL ? (y ? "Reroll the birdfeeder" : "Keep the dice as they are") :
            k == K_SIDEWAYS ? "Place it sideways" :
            k == K_ON_TOP ? (is_cassowary(gi(H, 1, iHAND(p, gi(H, 1, F_PPB_HIDX) + 1))) ? "Replace a forest bird" : "Play it on top of a bird") : ""
        if isempty(s) && x.kn == "keep_card"
            cs = wp_plist(H, T_LCARD); c1 = wp_nth(cs, y ? 1 : 2); c2 = wp_nth(cs, y ? 2 : 1)
            (c1 > 0 && c2 > 0) && return (hide ? "Keep the $(y ? "first" : "second") card, give the other" : "Keep $(D.name[c1]), give $(D.name[c2]) to the other player", (kind = "card", card_id = c1))
        end
        isempty(s) && (s = y ? get(w, :y, "Yes") : get(w, :n, "No"))
        if y && x.kn == "take_card" && gi(H, 1, iTRAY(2)) > 0
            c = gi(H, 1, iTRAY(2)); return ("Take $(D.name[c]) from the tray", (kind = "tray", card_id = c, where = "tray", tray_slot = 2))
        end
        return (y ? wp_named(H, D, x, s) : s, (kind = "yesno",))
    elseif A_FEEDER <= a < A_CONFIRM
        i = a - A_FEEDER + 1
        i > gi(H, 1, F_DICE_N) && return ("$(pow ? verb : "Take") a die from outside the birdfeeder", (kind = "die",))
        f = WP_FACE[gi(H, 1, iDICE(i))]
        return ("$(pow ? verb : "Take") the $(f) die", (kind = "die", die = f, die_index = i, where = "feeder"))
    elseif a == A_CONFIRM
        return ("Confirm the payment", (kind = "yesno",))
    elseif a == A_DECLINE
        s = ph == PH_EGG_PLACE ? "Lay no more eggs" : ph == PH_GF_BONUS ? "No extra food" : ph == PH_DC_BONUS ? "No extra card" :
            k == K_SEL_TEAL ? "Use no more round-end powers" : k == K_SEL_YELLOW ? "Use no more game-end powers" :
            (k == K_ON_TOP || k == K_SIDEWAYS) ? "Place it as a normal bird" : ""
        isempty(s) && (s = A_NO in ll && !haskey(w, :three) ? "Decline (same as: $(get(w, :n, "No")))" : get(w, :d, get(w, :n, "Decline")))
        return (s, (kind = "yesno",))
    end
    s = "action:$(a)"; WP_UNWORDED[s] = get(WP_UNWORDED, s, 0) + 1
    return ("Option $(a)", (kind = "other",))
end

function wp_options(H, C, D, x, ll, you)
    out = Dict{String, Any}[]
    for a in ll
        t, h = wp_opt(H, C, D, x, a, ll, false); tp, _ = wp_opt(H, C, D, x, a, ll, true)
        b = get(h, :bonus_id, 0)
        if b > 0
            s = bonus_score(H, C, 1, x.p, b); t *= " (now $(wp_plural(s, "point")))"
            h = merge(h, (bonus_name = D.bonus[b], bonus_text = D.btext[b], points_now = s))
        end
        d = Dict{String, Any}("id" => a, "text" => t, "pub" => tp, "kind" => "other", "card_id" => nothing, "where" => nothing, "habitat" => nothing,
                              "column" => nothing, "food" => nothing, "die" => nothing, "tray_slot" => nothing)
        for (k, v) in pairs(h)
            k == :player ? (d["where"] = v == you ? "board_you" : "board_net") : (d[String(k)] = v)
        end
        push!(out, d)
    end
    n = Dict{String, Int}(); tot = Dict{String, Int}()
    foreach(d -> tot[d["text"]] = get(tot, d["text"], 0) + 1, out)
    for d in out
        t = d["text"]; tot[t] == 1 && continue
        n[t] = get(n, t, 0) + 1; same = d["pub"] == t; d["text"] = "$(t) (no. $(n[t]) of $(tot[t]))"; same && (d["pub"] = d["text"])
    end
    return out
end

function wp_question(H, C, D, x, hide = false)
    p = x.p; ph = x.ph; k = x.k; r = gi(H, 1, F_ROUND)
    hb() = (i = gi(H, 1, F_PPB_HIDX) + 1; 1 <= i <= gi(H, 1, iHLEN(p)) ? gi(H, 1, iHAND(p, i)) : 0)
    pt(c) = c > 0 && !isempty(D.ptext[c]) ? D.ptext[c] : nothing
    if !isempty(x.kn)
        c = x.own; q = x.w.q
        m = match(r"^cache_on_bird_(\d+)$", x.kn)
        if m !== nothing
            pk = gi(H, 1, F_PPB_K); j = wp_nth([j for j in 1:gi(H, 1, iNB(x.who)) if j != pk], parse(Int, m[1]))
            j > 0 && (q = "Cache 1 food on $(D.name[gi(H, 1, iBCARD(x.who, j))])?")
        end
        k == K_RESET_FOOD && (q = ph == PH_GF_RESET ? "Gain food: which food do you pay to reroll the birdfeeder?" : "Draw cards: which food do you pay to refresh the tray?")
        is_pb_play_key(k) && (q = wp_pb_question(H, C, D, x))
        hide || (q = wp_known(H, C, D, x, q))
        if c == 0
            pc = k in (K_PAY_SRC, K_PAY_KIND) && ph == PH_FOOD_PAY ? gi(H, 1, F_PF_CARD) : 0; return (q, pc, pt(pc))
        end
        if k == KA_CACHE_POINT
            i = wp_ent(H, KA_CACHED_COUNT); i == 0 || (q *= " ($(wp_plural(gi(H, 1, iPCV(i)), "point")) left)")
        end
        b = wp_waiting(H, x)
        b == 0 || (q = "You drew $(hide ? "a bonus card" : "$(D.bonus[b]) (now $(wp_plural(bonus_score(H, C, 1, p, b), "point")))"). " *
                       (x.kn == "food_discard_count" ? "Discard how many food to draw more bonus cards?" : q))
        nm, c = wp_way(D, x)
        return ("$(nm): $(q)", c, x.run == c ? pt(c) : "$(D.name[x.run]): $(D.ptext[x.run])")
    elseif ph == PH_SETUP
        k == K_SETUP_BONUS && return ("Setup: choose the bonus card you keep", 0, nothing)
        n = gi(H, 1, F_SETUP_KEPT)
        kept = vcat([D.name[gi(H, 1, iHAND(p, i))] for i in digits_list(gi(H, 1, F_SETUP_KC))], [WP_FOOD[f] for f in digits_list(gi(H, 1, F_SETUP_KF))])
        return ("Setup: keep 5 items (cards and food together), choose number $(n + 1)" * (isempty(kept) ? "" : ". Kept: " * join(kept, ", ")), 0, nothing)
    elseif ph == PH_NORMAL
        return ("Round $(r), turn $(wp_turn(H)): choose your action", 0, nothing)
    elseif ph == PH_BIRD_SEL
        return ("Choose a bird to play", 0, nothing)
    elseif ph == PH_HAB_SEL
        c = bird_first(H, 1, p) ? hb() : 0
        return c > 0 ? ("Choose the habitat for $(D.name[c])", c, pt(c)) : ("Choose the habitat to play a bird in", 0, nothing)
    elseif ph == PH_SLOT_SEL
        c = hb(); s = c > 0 ? D.name[c] : "the bird"
        q = k == K_ON_TOP ? (c > 0 && is_cassowary(c) ? "Play $(s) with its power (replace a forest bird)?" : "Play $(s) on top of another bird?") :
            k == K_ON_TOP_BIRD ? "Choose the bird that $(s) covers or replaces" : k == K_SIDEWAYS ? "Place $(s) sideways (2 columns)?" : "Choose the column for $(s)"
        return (q, c, pt(c))
    elseif ph == PH_FOOD_PAY
        c = gi(H, 1, F_PF_CARD); ch = join(["$(gi(H, 1, iPFS(f))) $(WP_FOOD[f])" for f in 1:6 if gi(H, 1, iPFS(f)) > 0], ", ")
        return ("Pay for $(D.name[c]) (cost: $(wp_costtext(C, c)))" * (isempty(ch) ? "" : ". Chosen: $(ch)"), c, pt(c))
    elseif ph == PH_EGG_PAY
        c = gi(H, 1, F_PB_CARD)
        return ("Pay $(wp_plural(gi(H, 1, F_PEGG), "egg")) for $(c > 0 ? D.name[c] : "the bird"): choose a bird that gives 1", c, pt(c))
    elseif ph == PH_FOOD_SEL
        n = gi(H, 1, F_FS_REM)
        k == K_FOOD_RESET && return ("All dice show the same face. Reroll the birdfeeder?", 0, nothing)
        k == K_FOOD_FOOD && return ("This die shows two foods: choose one", 0, nothing)
        return ("Gain food: choose a die ($(n) to take)", 0, nothing)
    elseif ph == PH_EGG_PLACE
        return ("Lay eggs: choose a bird ($(wp_plural(gi(H, 1, F_EP_REM), "egg")) left)", 0, nothing)
    elseif ph == PH_DRAW_CHOICE
        gi(H, 1, F_DC_AMT) < 0 && return ("Draw cards: choose the extra card you paid for", 0, nothing)
        return ("Draw cards: choose a card ($(gi(H, 1, F_DC_REM)) to draw)", 0, nothing)
    elseif ph == PH_GF_RESET
        return ("Gain food: pay 1 food to reroll the birdfeeder first?" * (wp_asks_food(H, C, p) ? "" : " (the engine takes your first food type)"), 0, nothing)
    elseif ph == PH_GF_BONUS
        return ("Gain food: discard 1 card for 1 extra food?", 0, nothing)
    elseif ph == PH_LE_BONUS
        return ("Lay eggs: discard 1 card or 1 food for 1 extra egg?", 0, nothing)
    elseif ph == PH_EGG_DISCARD
        return ("Lay eggs: choose the card or food to discard for 1 extra egg", 0, nothing)
    elseif ph == PH_DC_RESET
        return ("Draw cards: pay 1 food to refresh the tray first?" * (wp_asks_food(H, C, p) ? "" : " (the engine takes your first food type)"), 0, nothing)
    elseif ph == PH_DC_BONUS
        t = findfirst(i -> gi(H, 1, iTRAY(i)) != 0, 1:3)
        (EXTRA_CARD_CHOICE && (t !== nothing || gi(H, 1, F_DECK_N) > 0)) && return ("Draw cards: pay 1 nectar or 1 egg for 1 extra card? (you choose the card next)", 0, nothing)
        return ("Draw cards: pay 1 nectar or 1 egg for 1 extra card? (the engine gives " * (t === nothing ? "the top card of the deck" : "the leftmost tray card, $(D.name[gi(H, 1, iTRAY(t))])") * ")", 0, nothing)
    elseif k == K_SEL_TEAL
        return ("End of round $(r): choose the next round-end power", 0, nothing)
    elseif k == K_SEL_YELLOW
        return ("End of the game: choose the next game-end power", 0, nothing)
    end
    s = "question:$(WP_PH[ph])/$(k)"; WP_UNWORDED[s] = get(WP_UNWORDED, s, 0) + 1
    return ("Choose", 0, nothing)
end

wp_turns(H) = turns_in_round(clamp(gi(H, 1, F_ROUND), 1, 4)) + gi(H, 1, F_NOGOAL)
wp_turn(H) = clamp(wp_turns(H) - gi(H, 1, iCUBES(gi(H, 1, F_CUR))) + (gi(H, 1, F_PHASE) in (PH_NORMAL, PH_SETUP) ? 1 : 0), 1, wp_turns(H))

wp_hand(H, p) = [gi(H, 1, iHAND(p, k)) for k in 1:gi(H, 1, iHLEN(p))]
wp_birds(H, p) = Dict(gi(H, 1, iBCARD(p, k)) => k for k in 1:gi(H, 1, iNB(p)))
wp_cached(H, p, k) = [gi(H, 1, iBCF(p, k, f)) for f in 1:6]

const WP_KEEP = (9, 40, 134, 196, 254, 373, 407, 431, 578)
wp_disc(H) = [gi(H, 1, iDISC(k)) for k in 1:gi(H, 1, F_DISC_N)]
function wp_temp(H, C)
    x = wp_ctx(H, C); cur = gi(H, 1, F_CUR); held = Int[gi(H, 1, iTEMP(j)) & TEMP_ID for j in 1:TEMP_CAP if gi(H, 1, iTEMP(j)) != 0]
    x.kn == "end_turn_keep" && return (cur, Int[gi(H, 1, iHAND(cur, a - A_HAND + 1)) for a in legal_list(H, C, 1) if A_HAND <= a < A_BOARD], held)
    p, inh, aside = wp_temp_power(H, x)
    isempty(held) && return (p, inh, aside)
    return p == cur ? (cur, inh, vcat(aside, held)) : (cur, Int[], held)
end
function wp_temp_power(H, x)
    p = gi(H, 1, F_PPB_P); inh = Int[]; aside = Int[]
    (isempty(x.kn) || x.own == 0) && return (0, inh, aside)
    pre = gi(H, 1, F_PCKP); n = 0; lists = false
    for i in 1:gi(H, 1, F_PC_N)
        gi(H, 1, iPCP(i)) == pre || continue
        t = gi(H, 1, iPCT(i)); k = gi(H, 1, iPCK(i)); v = gi(H, 1, iPCV(i))
        k in (KF_I_JAY_CARDS, KF_I_RUN_CARD) && continue
        if t == T_LCARD
            lists = true; append!(aside, gi(H, 1, iPCL(v + m)) for m in 1:gi(H, 1, iPCLEN(i)))
        elseif t == T_CARD
            lists = true; push!(aside, v)
        elseif K_DONE_PFX + K_DRAW_SRC_1 <= k < K_DONE_PFX + K_DRAW_SRC_1 + DRAW_SRC_N
            n += v
        elseif k in (K_DONE_PFX + KA_TUCK_CARD_I + 1, K_DONE_PFX + KA_TUCK_CARD_I + 2)
            n -= 1
        end
    end
    h = wp_hand(H, p)
    (!lists && x.run in WP_KEEP && n > 0) && (inh = h[max(1, end - n + 1):end])
    gone = Set(vcat(h, wp_hand(H, opp(p)), wp_disc(H), [gi(H, 1, iTRAY(t)) for t in 1:3]))
    return (p, inh, unique(c for c in aside if c > 0 && !(c in gone)))
end
wp_hold(H, p, T) = T[1] == p ? vcat(wp_hand(H, p), T[3]) : wp_hand(H, p)
wp_rolls(H) = Dict((gi(H, 1, iPCK(i)), gi(H, 1, iPCP(i))) => (gi(H, 1, iPCT(i)) == T_DIE ? [gi(H, 1, iPCV(i))] : [gi(H, 1, iPCL(gi(H, 1, iPCV(i)) + m)) for m in 1:gi(H, 1, iPCLEN(i))])
    for i in 1:gi(H, 1, F_PC_N) if gi(H, 1, iPCT(i)) == T_DIE || (gi(H, 1, iPCT(i)) == T_LDIE && gi(H, 1, iPCK(i)) == KA_DICE_STATE))
function wp_subseq(a, b)
    j = 1
    for v in b; (j <= length(a) && a[j] == v) && (j += 1); end
    return j > length(a)
end

function wp_fx_player(pre, post, D, p, you, h0, h1)
    sg(n) = n > 0 ? "+$(n)" : string(n)
    a = String[]; b = String[]; add(s, t = s) = (push!(a, s); push!(b, t))
    for f in 1:6
        v = gi(post, 1, iFOOD(p, f)) - gi(pre, 1, iFOOD(p, f)); v != 0 && add("$(sg(v)) $(WP_FOOD[f])")
    end
    up = 0; down = 0
    for c in setdiff(h1, h0)
        (p == you || hk_known(post, 1, c)) ? add("+card $(D.name[c])") : (push!(a, "+card $(D.name[c])"); up += 1)
    end
    B0 = wp_birds(pre, p); B1 = wp_birds(post, p)
    for c in setdiff(h0, h1)
        haskey(B1, c) && continue
        (p == you || hk_known(pre, 1, c)) ? add("-card $(D.name[c])") : (push!(a, "-card $(D.name[c])"); down += 1)
    end
    up > 0 && push!(b, "+$(wp_plural(up, "card"))"); down > 0 && push!(b, "-$(wp_plural(down, "card"))")
    for c in sort!(collect(setdiff(keys(B1), keys(B0))))
        k = B1[c]; add("$(D.name[c]) placed in the $(WP_HAB[gi(post, 1, iBHAB(p, k))]), column $(gi(post, 1, iBCOL(p, k)) + 1)")
    end
    for c in sort!(collect(setdiff(keys(B0), keys(B1))))
        add("$(D.name[c]) leaves the board")
    end
    for (c, k) in sort!(collect(B1))
        j = get(B0, c, 0); d(f) = f(post, k) - (j == 0 ? 0 : f(pre, j))
        v = d((S, i) -> gi(S, 1, iBEGG(p, i))); v != 0 && add("$(sg(v)) $(abs(v) == 1 ? "egg" : "eggs") on $(D.name[c])")
        v = d((S, i) -> gi(S, 1, iBTUCK(p, i))); v != 0 && add("$(sg(v)) tucked behind $(D.name[c])")
        cf = wp_cached(post, p, k) .- (j == 0 ? zeros(Int, 6) : wp_cached(pre, p, j))
        for f in 1:6
            cf[f] != 0 && add("$(sg(cf[f])) $(WP_FOOD[f]) cached on $(D.name[c])")
        end
        (j != 0 && gi(post, 1, iBHAB(p, k)) != gi(pre, 1, iBHAB(p, j))) && add("$(D.name[c]) moves to the $(WP_HAB[gi(post, 1, iBHAB(p, k))])")
    end
    bn(S) = [gi(S, 1, iBON(p, i)) for i in 1:gi(S, 1, iBONLEN(p))]
    for (s, v) in (("+bonus card", setdiff(bn(post), bn(pre))), ("-bonus card", setdiff(bn(pre), bn(post)))), x in v
        add("$(s) $(D.bonus[x])", p == you ? "$(s) $(D.bonus[x])" : s)
    end
    return a, b
end

function wp_fx(pre, post, C, D, you)
    L = Tuple{String, String}[]; line(a, b = a) = push!(L, (a, b))
    if gi(pre, 1, F_PHASE) == PH_SETUP
        if gi(post, 1, F_PHASE) != PH_SETUP
            for p in 1:2
                h = wp_hand(post, p); fd = join([WP_FOOD[f] for f in 1:6 if gi(post, 1, iFOOD(p, f)) > 0], ", "); s = "kept $(wp_plural(length(h), "card")) and food: $(fd)"
                line("$(p == you ? "You" : "Net") $(s)" * (isempty(h) ? "" : " (" * join((D.name[c] for c in h), ", ") * ")"),
                     "$(p == you ? "You" : "Net") $(s)" * (p == you && !isempty(h) ? " (" * join((D.name[c] for c in h), ", ") * ")" : ""))
            end
            line("Round 1 starts")
        end
        return L
    end
    T0 = wp_temp(pre, C); T1 = wp_temp(post, C)
    for p in (gi(pre, 1, F_CUR), opp(gi(pre, 1, F_CUR)))
        a, b = wp_fx_player(pre, post, D, p, you, wp_hold(pre, p, T0), wp_hold(post, p, T1))
        w = p == you ? "You: " : "Net: "
        isempty(a) || line(w * join(a, ", "), w * join(b, ", "))
    end
    ran = String[]
    for i in 1:min(gi(post, 1, F_EV_N), EV_CAP)
        o = gi(post, 1, iEVO(i)); c = gi(post, 1, iEVC(i))
        (o == R_SUCCESS || o == R_FAIL) && push!(ran, D.name[c] * (o == R_FAIL ? " (failed)" : ""))
    end
    isempty(ran) || line("Power done: " * join(ran, ", "))
    fc(v) = join((WP_FACE[f] for f in v), ", ")
    din(S) = [gi(S, 1, iDICE(i)) for i in 1:gi(S, 1, F_DICE_N)]; dout(S) = [gi(S, 1, iDOUT(i)) for i in 1:gi(S, 1, F_DOUT_N)]
    i0 = din(pre); i1 = din(post); o0 = dout(pre); o1 = dout(post)
    rolled = post.U[1, U_RNG] != pre.U[1, U_RNG] && !(length(o1) >= length(o0) && o1[1:length(o0)] == o0 && wp_subseq(i1, i0))
    rolled && line("Birdfeeder rolled: " * fc(vcat(i1, o1)))
    out = rolled ? o1 : o1[min(end, length(o0)) + 1:end]
    r0 = wp_rolls(pre); dr = [v for (k, v) in sort!(collect(wp_rolls(post)); by = first) if get(r0, k, Int[]) != v]
    isempty(dr) || line("Dice rolled: " * fc(reduce(vcat, dr)))
    nfood(S) = sum(gi(S, 1, iFOOD(p, f)) for p in 1:2 for f in 1:6) + sum((sum(wp_cached(S, p, k)) for p in 1:2 for k in 1:gi(S, 1, iNB(p))); init = 0)
    (!isempty(out) && isempty(dr) && gi(post, 1, F_PCK) >= KB_SHARED && nfood(post) <= nfood(pre)) && line((FANPACKS && wp_ctx(post, C).run == 588 ? "Removed from the birdfeeder: " : "Taken from the birdfeeder, not in the supply yet: ") * fc(out))
    t0 = [gi(pre, 1, iTRAY(i)) for i in 1:3]; t1 = [gi(post, 1, iTRAY(i)) for i in 1:3]
    if gi(post, 1, F_RESH) == 0
        nd = setdiff(wp_disc(post), wp_disc(pre)); a = [D.name[c] for c in nd if c in t0]; b = [D.name[c] for c in setdiff(nd, t0, wp_hold(pre, 1, T0), wp_hold(pre, 2, T0))]
        own = gi(pre, 1, F_PPB_P); own == 0 && (own = gi(pre, 1, F_CUR))
        isempty(a) || line("Discarded from the tray: " * join(a, ", "))
        isempty(b) || line("Drawn from the deck and discarded: " * join(b, ", "), "Drawn from the deck and discarded: " * (own == you ? join(b, ", ") : wp_plural(length(b), "card")))
    end
    new = [c for c in t1 if c != 0 && !(c in t0)]
    isempty(new) || line("New in the tray: " * join((D.name[c] for c in new), ", "))
    gi(post, 1, F_RESH) != 0 && line("The discard pile is shuffled into the deck")
    r = gi(pre, 1, F_ROUND)
    if gi(post, 1, F_ROUND) != r || (gi(post, 1, F_PHASE) == PH_END_GAME && gi(pre, 1, F_PHASE) != PH_END_GAME) || (gi(post, 1, F_OVER) == 1 && gi(pre, 1, F_PHASE) != PH_END_GAME)
        line("End of round $(r): goal points you $(gi(post, 1, iGP(you, r))), net $(gi(post, 1, iGP(opp(you), r)))")
        gi(post, 1, F_ROUND) != r && line("Round $(gi(post, 1, F_ROUND)) starts")
    end
    return L
end

const WP_REFUSAL = r"^(Decline|Do nothing|Do not |No |Stop|Leave |Keep the |Refuse |Neither|Keep neither|\w+ (no|nothing|none|0)\b)"

function wp_turn_end(pre, H, C, a, you, over)
    over || return wp_copy(H)
    P = wp_copy(pre); si!(P, 1, iCUBES(you), 1); step!(P, C, 1, a)
    return P
end

function wp_net_turn!(V, G, pre, a, x, bird, o, fx, rnd, trn)
    H = G.H; C = V.X.C; D = V.D; you = G.you; q = opp(you)
    x.ph == PH_NORMAL && x.p == q && (G.t0 = (H = pre, n = G.n - 1, round = rnd, turn = trn, main = a, action = o["pub"], birds = String[], food = zeros(Int, 6), eggs = 0,
                                              cards = Tuple{String, Bool}[], powers = Int[]))
    t = G.t0; t === nothing && return
    over = gi(H, 1, F_ROUND) != t.round || gi(H, 1, F_PHASE) in (PH_END_ROUND, PH_END_GAME) || gi(H, 1, F_OVER) != 0
    done = over || gi(H, 1, F_CUR) != q
    post = done ? wp_turn_end(pre, H, C, a, you, over) : H
    B0 = wp_birds(pre, q); B1 = wp_birds(post, q); tray = [gi(pre, 1, iTRAY(i)) for i in 1:3]
    food = [max(0, gi(post, 1, iFOOD(q, f)) - gi(pre, 1, iFOOD(q, f))) for f in 1:6]
    eggs = sum((max(0, gi(post, 1, iBEGG(q, k)) - (haskey(B0, c) ? gi(pre, 1, iBEGG(q, B0[c])) : 0)) for (c, k) in B1); init = 0)
    new = setdiff(wp_hold(post, q, wp_temp(post, C)), wp_hold(pre, q, wp_temp(pre, C)))
    placed = sort!(collect(setdiff(keys(B1), keys(B0))); by = c -> B1[c])
    ran = Int[]
    if any(l -> !startswith(l[1], "Power done: "), fx)
        x.own != 0 && push!(ran, x.own)
        append!(ran, gi(H, 1, iEVC(i)) for i in 1:min(gi(H, 1, F_EV_N), EV_CAP) if gi(H, 1, iEVO(i)) == R_SUCCESS)
        occursin(WP_REFUSAL, o["text"]) && filter!(c -> c != x.own && c != bird, ran)
        filter!(c -> haskey(B0, c) || haskey(B1, c), ran)
    end
    t = merge(t, (birds = vcat(t.birds, ["$(D.name[c]) in the $(WP_HAB[gi(post, 1, iBHAB(q, B1[c]))])" for c in placed]), food = t.food .+ food, eggs = t.eggs + eggs,
                  cards = vcat(t.cards, [(D.name[c], c in tray || hk_known(post, 1, c)) for c in new]), powers = union(t.powers, ran)))
    G.t0 = done ? nothing : t
    done && push!(G.nets, wp_net_done(D, t, post, you, over, G.n - 1))
    return
end

function wp_net_done(D, t, post, you, over, last)
    q = opp(you); fxp(p) = wp_fx_player(t.H, post, D, p, you, wp_hand(t.H, p), wp_hand(post, p))
    mine = fxp(you)[1]; na, nb = fxp(q)
    if gi(post, 1, F_DECK_N) <= gi(t.H, 1, F_DECK_N)
        given = Set("-card $(D.name[c])" for c in intersect(wp_hand(t.H, you), wp_hand(post, q)))
        mine = [s in given ? s * " (given to the net)" : s for s in mine]
    end
    function summary(all)
        s = [i == 1 && t.main == A_PLAY_BIRD ? b : b * " (by a power)" for (i, b) in enumerate(t.birds)]
        fd = join(["$(t.food[f]) $(WP_FOOD[f])" for f in 1:6 if t.food[f] > 0], ", "); isempty(fd) || push!(s, "took $(fd)")
        t.eggs > 0 && push!(s, "laid $(wp_plural(t.eggs, "egg"))")
        cd = [n for (n, k) in t.cards if k || all]; h = length(t.cards) - length(cd); h > 0 && push!(cd, "$(wp_plural(h, "card")) from the deck")
        isempty(cd) || push!(s, "drew " * join(cd, ", "))
        return join(s, "; ")
    end
    return (round = t.round, turn = t.turn, action = t.action, summary = (summary(true), summary(false)), powers = [D.name[c] for c in t.powers], you_gained = mine,
            net_gained = (join(na, ", "), join(nb, ", ")), round_ended = over, n = t.n, last = last, pre = t.H, post = post, net_full = na)
end
function wp_last_net_turn(G, reveal)
    isempty(G.nets) && return nothing
    return wp_net_turn_field(G.nets[end], reveal)
end
function wp_net_turn_field(t, reveal)
    i = reveal ? 1 : 2
    d = (round = t.round, turn = t.turn, action = t.action, summary = t.summary[i], powers = t.powers, you_gained = t.you_gained, net_gained = t.net_gained[i])
    return t.round_ended ? merge(d, (round_ended = true,)) : d
end
function wp_prev_net_turn(G, reveal)
    length(G.nets) >= 2 || return nothing
    a = G.nets[end - 1]; b = G.nets[end]
    (a.round_ended && b.round == a.round + 1 && b.turn == 1) || return nothing
    return wp_net_turn_field(a, reveal)
end

mutable struct WPGame
    H::Any; seed::Int; you::Int; id::String; dir::String; order::Tuple{Int, Int}
    n::Int
    log::Vector{Any}; started::String; ended::Any; problem::Any
    snaps::Vector{Any}
    undos::Int
    gc::Vector{Any}
    t0::Any
    nets::Vector{Any}
    extra::NamedTuple
end
wp_side(G, p) = p == G.you ? "you" : "net"
wp_copy(H) = GS(copy(H.I), copy(H.U))
wp_jsonl(path, x) = open(io -> println(io, wp_json(x)), path, "a")

function wp_new(V, seed::Int, first::String)
    first in ("you", "net", "random") || wp_bad("first: you, net or random")
    0 <= seed < typemax(Int) || wp_bad("seed: a whole number of 0 or more")
    first == "random" && (first = rand(Bool) ? "you" : "net")
    you = first == "you" ? 1 : 2
    H = GS(1); from_oracle!(H, V.X.C, 1, wp_deal(V.D.ids, seed))
    order = you == 1 ? (1, V.netorder) : (V.netorder, 1); bf_set_order!(H, 1, order...)
    base = "web_$(Dates.format(now(), "yyyy-mm-dd_HHMM"))_seed$(seed)"; id = base; j = 1
    while ispath(joinpath(V.games, id)); j += 1; id = "$(base)_$(j)"; end
    dir = joinpath(V.games, id); mkpath(joinpath(dir, "leaves"))
    G = WPGame(H, seed, you, id, dir, order, 0, Any[], Dates.format(now(), "yyyy-mm-ddTHH:MM:SS"), nothing, nothing, Any[], 0, Any[nothing, nothing, nothing, nothing], nothing, Any[], NamedTuple())
    wp_header(V, G)
    return G
end

function wp_winner(G)
    gi(G.H, 1, F_OVER) == 0 && return nothing
    w = gi(G.H, 1, F_WINNER)
    return w == 0 ? "tie" : wp_side(G, w)
end

wp_scored(H, q) = q < gi(H, 1, F_ROUND) || gi(H, 1, F_OVER) != 0 || gi(H, 1, F_PHASE) == PH_END_GAME
function wp_goal_count(pre, post, C, p, q)
    id = gi(post, 1, iGOAL(q)); s = gi(post, 1, iGSIDE(q))
    return id == 2 && s == 2 ? play_bird_cubes(pre, 1, p) : evaluate_goal(post, C, 1, p, id, s)
end

function wp_header(V, G)
    over = gi(G.H, 1, F_OVER) != 0
    d = (format = "web_play-1", id = G.id, seed = G.seed, deal = "MersenneTwister(seed) deal of test/oracle_trace.jl" * (FANPACKS ? ", with $(length(V.D.ids)) cards (fan packs)" : ""), net = V.net, net_spec = V.spec,
         seats = (you = G.you, net = opp(G.you)), order = (seat1 = G.order[1], seat2 = G.order[2]),
         engine = (hidden_info = HIDDEN_INFO, side_choice = SIDE_CHOICE, draw_power_refill = DRAW_POWER_REFILL,
                   env = merge(Dict{String, String}(k => v for (k, v) in ENV if startswith(k, "WZ_")), Dict(WP_SWITCHES)), powers = "all ported powers of the standard pool" * (FANPACKS ? " and the fan packs" : ""),
                   state_columns = NF, state_words = NU, julia = string(VERSION)),
         started = G.started, ended = G.ended, over = over, decisions = G.n, undos = G.undos, goal_counts = G.gc,
         final = over ? (you = wp_final(G.H, V.X.C, G.you), net = wp_final(G.H, V.X.C, opp(G.you))) : nothing, winner = wp_winner(G))
    open(io -> print(io, wp_json(merge(d, G.extra))), joinpath(G.dir, "game.json"), "w")
end

wp_leaf(H, C, seed, n, ll) = "leaf,1\nleaf_seed,$(seed)\nleaf_step,$(n)\ncandidates,$(jl(ll))\n" * leaf_body(H, C, 1) *
    "play_order,$(gi(H, 1, F_ORDER))\ninv_feeder_turn,$(gi(H, 1, F_INVFEED))\n"

wp_raw(G) = (open(io -> write(io, G.H.I[1, :]), joinpath(G.dir, "states_I.bin"), "a"); open(io -> write(io, G.H.U[1, :]), joinpath(G.dir, "states_U.bin"), "a"))

function wp_apply!(V, G, a, src, lg)
    H = G.H; C = V.X.C; D = V.D
    x = wp_ctx(H, C); ll = legal_list(H, C, 1); a in ll || error("option $(a) is not legal now")
    opts = wp_options(H, C, D, x, ll, G.you); q, bird, _ = wp_question(H, C, D, x)
    o = opts[findfirst(==(a), ll)]; who = wp_side(G, x.p)
    logit = lg === nothing ? nothing : [(v = get(lg, b, NaN); isfinite(v) ? Float64(v) : nothing) for b in ll]
    write(joinpath(G.dir, "leaves", "$(G.n).leaf"), wp_leaf(H, C, G.seed, G.n, ll)); wp_raw(G)
    rnd = gi(H, 1, F_ROUND); trn = wp_turn(H)
    wp_jsonl(joinpath(G.dir, "decisions.jsonl"), (index = G.n, round = rnd, turn = trn, seat = who, player = x.p, phase = x.ph, phase_name = WP_PH[x.ph],
        key = isempty(x.kn) ? pck_string(H, 1) : pfx_string(gi(H, 1, F_PCKP)) * x.kn, power_card = x.own, question = q, legal = ll, chosen = a,
        texts = [d["text"] for d in opts], source = src, logits = logit))
    if src == "person" && length(ll) > 1 && isdefined(@__MODULE__, :wl_live_view)
        try; wl_live_view(V, G, ll); catch e; aplog("net view not saved: ", first(sprint(showerror, e), 200)); end
    end
    pre = wp_copy(H)
    step!(H, C, 1, a)
    src == "person" && push!(G.snaps, (H = pre, n = G.n, nlog = length(G.log), gc = copy(G.gc), t0 = G.t0, nnet = length(G.nets)))
    G.n += 1
    for q in 1:4
        (wp_scored(H, q) && !wp_scored(pre, q)) || continue
        G.gc[q] = (you = wp_goal_count(pre, H, C, G.you, q), net = wp_goal_count(pre, H, C, opp(G.you), q))
        wp_header(V, G)
    end
    sc = nothing; hidden = false
    if logit !== nothing
        ix = sortperm([v === nothing ? -Inf : v for v in logit]; rev = true)
        sc = [(text = opts[i]["text"], logit = logit[i], pick = ll[i] == a) for i in ix]
        hidden = any(d -> d["text"] != d["pub"], opts)
    end
    w = (who == "you" ? "You" : "Net") * (bird > 0 && !isempty(x.kn) ? " ($(D.name[bird]))" : "") * ": "; tail = src == "forced" ? " (only option)" : ""
    pub = who == "you" ? o["text"] : o["pub"]
    push!(G.log, (n = length(G.log) + 1, who = who, round = rnd, turn = trn, decision = G.n - 1, text = w * o["text"] * tail, pub = w * pub * tail, scores = sc, hidden = hidden))
    fx = wp_fx(pre, H, C, D, G.you); wp_net_turn!(V, G, pre, a, x, bird, o, fx, rnd, trn)
    for (t, tp) in fx
        push!(G.log, (n = length(G.log) + 1, who = "game", round = rnd, turn = trn, decision = G.n - 1, text = t, pub = tp, scores = nothing, hidden = false))
    end
    e = gi(H, 1, F_ERR); (e != 0 && !(FANPACKS && e == 41)) && (G.problem = "engine error flag F_ERR = $(gi(H, 1, F_ERR)) after decision $(G.n - 1)")
    if gi(H, 1, F_OVER) != 0
        G.ended = Dates.format(now(), "yyyy-mm-ddTHH:MM:SS"); wp_raw(G); wp_header(V, G)
    end
    return nothing
end

function wp_undo_block(V, G)
    H = G.H; D = V.D; net = opp(G.you)
    gi(H, 1, F_OVER) != 0 && return "the game is over"
    isempty(G.snaps) && return "there is no earlier choice of yours"
    s = G.snaps[end]; P = s.H; same(r) = view(H.I, 1, r) == view(P.I, 1, r)
    grown(n, a) = gi(H, 1, n) >= gi(P, 1, n) && same(a + 1:a + gi(P, 1, n))
    (same(F_DECK_HEAD:F_DECK_N) && same(F_DECK + 1:F_DECK + DECK_CAP)) || return "a card came from the deck"
    (same(F_BDECK_N:F_BDECK_N) && same(F_BDECKA + 1:F_BDECKA + BDECK_CAP)) || return "a bonus card was drawn"
    (!FANPACKS || same(F_FAN_TOPN:F_FAN_TOPP)) || return "you have seen the top of the deck"
    (H.U[1, U_RNG] == P.U[1, U_RNG] && H.U[1, U_RESH] == P.U[1, U_RESH]) || return "dice were rolled or cards shuffled"
    (grown(F_DISC_N, F_DISC) && grown(F_BDISC_N, F_BDISC)) || return "a card came out of a discard pile"
    (gi(P, 1, F_PHASE) == PH_SETUP && gi(H, 1, F_PHASE) != PH_SETUP) && return "the net has shown its starting food"
    hid = [D.name[c] for c in wp_hand(P, net) if !hk_known(P, 1, c)]
    append!(hid, D.bonus[gi(P, 1, iBON(net, k))] for k in 1:gi(P, 1, iBONLEN(net))); append!(hid, D.bonus[gi(P, 1, iBDISC(k))] for k in 1:gi(P, 1, F_BDISC_N))
    T = wp_temp(P, V.X.C); T[1] == net && append!(hid, D.name[c] for c in T[3] if !hk_known(P, 1, c))
    seen = [e.pub for e in G.log[s.nlog + 1:end]]
    top(S, n, f, names) = (k = gi(S, 1, n); k == 0 ? "" : names[gi(S, 1, f(k))])
    for (n, f, names) in ((F_DISC_N, iDISC, D.name), (F_BDISC_N, iBDISC, D.bonus))
        a = top(H, n, f, names); a == top(P, n, f, names) || push!(seen, a)
    end
    if acting_player(H, 1) == G.you
        x = wp_ctx(H, V.X.C); append!(seen, d["text"] for d in wp_options(H, V.X.C, D, x, legal_list(H, V.X.C, 1), G.you))
    end
    any(occursin(h, t) for h in hid for t in seen) && return "you have seen a hidden card since"
    return nothing
end

function wp_undo!(V, G)
    b = wp_undo_block(V, G); b === nothing || wp_bad("cannot go back: ", b)
    s = G.snaps[end]; f = joinpath(G.dir, "decisions.jsonl"); k = G.undos + 1
    lines = map(readlines(f)) do l
        (endswith(l, r",\"undone\":true,\"undo\":\d+}") || parse(Int, match(r"^\{\"index\":(\d+)", l)[1]) < s.n) ? l : chop(l) * ",\"undone\":true,\"undo\":$(k)}"
    end
    write(f, join(lines, '\n') * "\n")
    for (x, w) in (("states_I.bin", 2NF), ("states_U.bin", 8NU)); open(io -> truncate(io, s.n * w), joinpath(G.dir, x), "r+"); end
    for i in s.n:G.n; try; rm(joinpath(G.dir, "leaves", "$(i).leaf"); force = true); catch; end; end
    G.H = s.H; G.n = s.n; G.problem = nothing; G.undos = k; resize!(G.log, s.nlog); pop!(G.snaps); G.t0 = s.t0; resize!(G.nets, s.nnet)
    back = G.gc != s.gc; G.gc = s.gc; back && wp_header(V, G)
    return nothing
end

function wp_advance!(V, G)
    while gi(G.H, 1, F_OVER) == 0
        ll = legal_list(G.H, V.X.C, 1); p = acting_player(G.H, 1)
        if isempty(ll)
            G.problem = "the engine has no legal action (phase $(WP_PH[gi(G.H, 1, F_PHASE)]), decision $(G.n))"; return G
        end
        if length(ll) == 1
            wp_apply!(V, G, ll[1], "forced", nothing)
        elseif p == G.you
            return G
        elseif V.net == "none"
            wp_apply!(V, G, rand(MersenneTwister(hash((G.seed, G.n))), ll), "random", nothing)
        else
            t0 = time(); a, info, P = ap_pick_state(V.X, G.H, ll; dump = true)
            V.stat[1] += 1; V.stat[2] += time() - t0
            for l in info
                startswith(l, "NOTE") && (V.stat[3] += 1; aplog(l))
            end
            wp_apply!(V, G, a, P === nothing ? "tuned" : "net", P === nothing ? nothing : Dict(zip(P.act, P.logit)))
        end
    end
    return G
end

wp_nectar(H, p) = sum((m = gi(H, 1, iNECT(p, h)); o = gi(H, 1, iNECT(opp(p), h)); m == 0 ? 0 : m > o ? 5 : m == o ? 3 : 2) for h in 1:3)
function wp_final(H, C, p)
    nb = 1:gi(H, 1, iNB(p))
    d = (birds = sum((cv(C, gi(H, 1, iBCARD(p, k)), C_VP) for k in nb); init = 0), bonus = sum((bonus_score(H, C, 1, p, gi(H, 1, iBON(p, k))) for k in 1:gi(H, 1, iBONLEN(p))); init = 0),
         goals = sum(gi(H, 1, iGP(p, r)) for r in 1:4), eggs = total_eggs(H, 1, p), cached = sum((sum(wp_cached(H, p, k)) for k in nb); init = 0),
         tucked = sum((gi(H, 1, iBTUCK(p, k)) for k in nb); init = 0), nectar = wp_nectar(H, p))
    FANPACKS && (d = merge(d, (cached = d.cached + count(r -> gi(H, 1, iFTILE(r)) != 0 && any(k -> gi(H, 1, iBCARD(p, k)) == gi(H, 1, iFTILE(r)), nb), 1:4),
                               revealed = sum((bonus_score(H, C, 1, p, b) for b in wp_revealed(H)); init = 0))))
    return merge(d, (total = sum(values(d)),))
end
wp_revealed(H) = [gi(H, 1, iFREVB(j)) for j in 1:4 if gi(H, 1, iFREVB(j)) != 0]
wp_spendable(C, c) = (v = cv(C, c, C_SPENDCACHE); v == 0 ? "" : ("its seed pays any cost", "its invertebrate pays any cost while an egg is on it",
    "its food pays for a bird as any food but nectar", "its food pays the cost of your bird powers")[v])
function wp_onbird(H, C, c)
    r = FANPACKS ? something(findfirst(r -> gi(H, 1, iFTILE(r)) == c, 1:4), 0) : 0; s = FANPACKS || CACHE_PAY_CHOICE ? wp_spendable(C, c) : ""
    return merge(r == 0 ? NamedTuple() : (goal_tile = r,), isempty(s) ? NamedTuple() : (spendable = s,))
end
wp_breakdown(H, C, p, hide) = (d = wp_final(H, C, p); hide ? merge(d, (bonus = nothing, total = d.total - d.bonus)) : d)

function wp_player(H, C, D, p, show, T)
    nb = gi(H, 1, iNB(p)); over = gi(H, 1, F_OVER) != 0; setup = gi(H, 1, F_PHASE) == PH_SETUP
    row(h) = [(k = k0; c = gi(H, 1, iBCARD(p, k)); cf = wp_cached(H, p, k);
               merge((card = D.card[c], column = gi(H, 1, iBCOL(p, k)) + 1, eggs = gi(H, 1, iBEGG(p, k)), cached = Dict(WP_FOOD[f] => cf[f] for f in 1:6 if cf[f] > 0),
                tucked = gi(H, 1, iBTUCK(p, k)), sideways = gi(H, 1, iBSIDE(p, k)) == 1), wp_onbird(H, C, c))) for k0 in sort([k for k in 1:nb if gi(H, 1, iBHAB(p, k)) == h]; by = k -> gi(H, 1, iBCOL(p, k)))]
    byhab(f) = (forest = f(1), grassland = f(2), wetland = f(3))
    hide = !show && !over
    hand = Any[T[1] == p && c in T[2] ? merge(D.card[c], (temp = true,)) : D.card[c] for c in wp_hand(H, p)]
    T[1] == p && append!(hand, merge(D.card[c], (temp = true, aside = true)) for c in T[3])
    return (score = hide ? public_score(H, C, 1, p) : calculate_score(H, C, 1, p), score_excludes_bonus = hide, breakdown = wp_breakdown(H, C, p, hide), cubes_left = gi(H, 1, iCUBES(p)),
            cubes = merge(byhab(h -> gi(H, 1, iCBH(p, h))), (play_bird = play_bird_cubes(H, 1, p),)),
            food = Dict(WP_FOOD[f] => (setup && !show ? 1 : gi(H, 1, iFOOD(p, f))) for f in 1:6), eggs = total_eggs(H, 1, p),
            egg_capacity = sum((cv(C, gi(H, 1, iBCARD(p, k)), C_EGGLIM) for k in 1:nb); init = 0), nectar_spent = byhab(h -> gi(H, 1, iNECT(p, h))),
            hand = show ? hand : Any[], hand_size = setup && !show ? 5 : gi(H, 1, iHLEN(p)),
            known_hand = [D.card[c] for c in wp_hand(H, p) if hk_known(H, 1, c)],
            bonus = show ? [(b = gi(H, 1, iBON(p, i)); (id = b, name = D.bonus[b], text = D.btext[b], points_now = bonus_score(H, C, 1, p, b))) for i in 1:gi(H, 1, iBONLEN(p))] : Any[],
            bonus_count = setup && !show ? 2 : gi(H, 1, iBONLEN(p)), board = byhab(row))
end

function wp_state(V, G, reveal::Bool)
    H = G.H; C = V.X.C; D = V.D; you = G.you; net = opp(you); over = gi(H, 1, F_OVER) != 0; r = gi(H, 1, F_ROUND); ph = gi(H, 1, F_PHASE)
    goals = map(1:4) do q
        id = gi(H, 1, iGOAL(q)); s = gi(H, 1, iGSIDE(q)); done = wp_scored(H, q); at = done ? G.gc[q] : nothing
        n = at === nothing ? (you = evaluate_goal(H, C, 1, you, id, s), net = evaluate_goal(H, C, 1, net, id, s)) : at
        tile = (round = q, code = "$(id)$(s == 1 ? "A" : "B")", name = D.goal[(id, s)], you = n.you, net = n.net, scored = done,
                points_you = done ? gi(H, 1, iGP(you, q)) : nothing, points_net = done ? gi(H, 1, iGP(net, q)) : nothing)
        at === nothing ? tile : merge(tile, (at_scoring = true,))
    end
    p = acting_player(H, 1); ll = over ? Int[] : legal_list(H, C, 1); question = nothing; options = Any[]
    if !over && p == you && length(ll) > 1
        x = wp_ctx(H, C); w = wp_waiting(H, x); hide = !reveal && w != 0 && gi(H, 1, F_PPB_P) != you
        t, b, pt = wp_question(H, C, D, x, hide)
        question = (text = t, bird = b == 0 ? nothing : D.card[b], power_text = pt)
        sc, sb = wp_shown(H, C, x); w == 0 && (w = sb); sc == 0 || (question = merge(question, (shown_card = D.card[sc],)))
        (w != 0 && !hide) && (question = merge(question, (bonus_id = w, bonus_name = D.bonus[w], bonus_text = D.btext[w], points_now = bonus_score(H, C, 1, x.p, w))))
        options = [delete!(d, "pub") for d in wp_options(H, C, D, x, ll, you)]
    end
    log = [(n = e.n, who = e.who, round = e.round, turn = e.turn, decision = e.decision, text = reveal ? e.text : e.pub, scores = e.hidden && !reveal ? nothing : e.scores) for e in G.log]
    T = wp_temp(H, C); ub = wp_undo_block(V, G)
    st = (game = (id = G.id, seed = G.seed, net = V.net, over = over, winner = wp_winner(G), problem = G.problem, seat = you), decision = G.n,
          round = r, turn = wp_turn(H), turns_in_round = wp_turns(H), to_move = over ? "you" : wp_side(G, p), first_player = wp_side(G, gi(H, 1, F_FIRST)), phase = WP_PH[ph],
          goals = goals, feeder = (in = [WP_FACE[gi(H, 1, iDICE(i))] for i in 1:gi(H, 1, F_DICE_N)], out = gi(H, 1, F_DOUT_N)),
          tray = [(c = gi(H, 1, iTRAY(i)); c == 0 ? nothing : D.card[c]) for i in 1:3], deck_count = gi(H, 1, F_DECK_N), discard_count = gi(H, 1, F_DISC_N),
          players = (you = wp_player(H, C, D, you, true, T), net = wp_player(H, C, D, net, reveal, T)), question = question, options = options, log = log, last_net_turn = wp_last_net_turn(G, reveal), prev_net_turn = wp_prev_net_turn(G, reveal),
          can_undo = ub === nothing, undo_blocked = ub)
    dn = ph == PH_SETUP ? 0 : gi(H, 1, F_DISC_N); bn = ph == PH_SETUP ? 0 : gi(H, 1, F_BDISC_N); bcard(b) = (id = b, name = D.bonus[b], text = D.btext[b])
    st = merge(st, (discard_top = dn == 0 ? nothing : D.card[gi(H, 1, iDISC(dn))], bonus_discard_top = bn == 0 ? nothing : bcard(gi(H, 1, iBDISC(bn)))))
    FANPACKS && (st = merge(st, (revealed_bonus = [merge(bcard(b), (you = bonus_score(H, C, 1, you, b), net = bonus_score(H, C, 1, net, b))) for b in wp_revealed(H)],)))
    return over ? merge(st, (final = (you = wp_final(H, C, you), net = wp_final(H, C, net)),)) : st
end

function wp_setup(o)
    if o["--net"] == "none"
        o["--selftest"] == "0" && error("--net none is for --selftest only")
        C = load_card_table(); set_enabled!(C, [id for id in 1:size(C, 1) if C[id, C_PFILE] > 0])
        return (X = (C = C,), D = wp_data(C), net = "none", spec = "none", netorder = 1, light = false, games = o["--games"], game = Ref{Any}(nothing),
                lock = ReentrantLock(), stat = [0.0, 0.0, 0.0])
    end
    X = try
        ap_setup(o["--net"])
    catch e
        occursin("has no row in the net's card table", sprint(showerror, e)) || rethrow()
        println("STOPPED: the net $(basename(o["--net"])) does not know the fan pack cards, and WZ_FANPACKS=$(Dict(WP_SWITCHES)["WZ_FANPACKS"]) puts them in the deck. ",
                "Needed: a net made for the fan packs (python/attn_fanpack.py), or WZ_FANPACKS empty."); flush(stdout); exit(1)
    end
    D = wp_data(X.C); pre = X.PA.N.prefix; no = bf_net_order(pre); bf_check!(X.PA, no)
    return (X = X, D = D, net = basename(pre), spec = o["--net"], netorder = no, light = X.PA.N.light, games = o["--games"], game = Ref{Any}(nothing), lock = ReentrantLock(), stat = [0.0, 0.0, 0.0])
end

function wp_body(body)
    b = isempty(strip(body)) ? Dict{Symbol, Any}() : (try; JSON3.read(body); catch; wp_bad("the body is not JSON"); end); b isa AbstractDict || wp_bad("the body must be a JSON object")
    return b
end

function wp_route(V, method, target, body)
    path = first(split(target, '?')); reveal = occursin(r"[?&]reveal=1", target); g = V.game[]
    json(x) = (200, "application/json; charset=utf-8", wp_json(x))
    if method == "GET" && path in ("/", "/index.html")
        isfile(WP_HTML) || wp_bad("missing page: $(WP_HTML)")
        return 200, "text/html; charset=utf-8", read(WP_HTML, String)
    elseif method == "GET" && path == "/api/state"
        g === nothing && return json((game = nothing,))
        wp_advance!(V, g)
        return json(wp_state(V, g, reveal))
    elseif method == "POST" && path in ("/api/act", "/api/new", "/api/report", "/api/undo")
        b = wp_body(body)
        reveal |= get(b, :reveal, 0) in (1, true)
        if path == "/api/new"
            s = get(b, :seed, nothing); s === nothing && (s = rand(1:999_999_999)); s isa Integer || wp_bad("seed: a whole number or null")
            V.game[] = g = wp_new(V, Int(s), String(something(get(b, :first, nothing), "random")))
            aplog("new game ", g.id, ", you are seat ", g.you)
            wp_advance!(V, g); return json(wp_state(V, g, reveal))
        end
        g === nothing && wp_bad("no game yet: start a new game")
        if path == "/api/report"
            note = strip(string(get(b, :note, ""))); isempty(note) && wp_bad("the note is empty")
            wp_jsonl(joinpath(g.dir, "reports.jsonl"), (decision = g.n, note = note, time = Dates.format(now(), "yyyy-mm-ddTHH:MM:SS"), last_log = isempty(g.log) ? nothing : g.log[end].text))
            return json((ok = true,))
        end
        d = get(b, :decision, nothing); (d === nothing || d == g.n) || wp_bad("this answer is for decision $(d), the game is at decision $(g.n)")
        if path == "/api/undo"
            wp_undo!(V, g); aplog("went back to decision ", g.n); return json(wp_state(V, g, reveal))
        end
        a = get(b, :id, nothing); a isa Integer || wp_bad("id: the id of an option")
        gi(g.H, 1, F_OVER) == 0 || wp_bad("the game is over")
        acting_player(g.H, 1) == g.you || wp_bad("it is not your decision")
        a in legal_list(g.H, V.X.C, 1) || wp_bad("option $(a) is not legal now")
        wp_apply!(V, g, Int(a), "person", nothing); wp_advance!(V, g)
        return json(wp_state(V, g, reveal))
    end
    b = method == "POST" ? wp_body(body) : Dict{Symbol, Any}()
    for (_, p) in WP_LEARN
        f = Symbol(p, "_route"); isdefined(@__MODULE__, f) || continue
        r = getfield(@__MODULE__, f)(V, method, path, target, b); r === nothing || return r
    end
    return 404, "application/json; charset=utf-8", wp_json((error = "unknown address $(method) $(path)",))
end

function wp_serve(V, sock)
    try
        m = match(r"^(GET|POST) (\S+)", readline(sock)); n = 0
        while true
            h = readline(sock); isempty(h) && break
            c = match(r"^content-length:\s*(\d+)"i, h); c === nothing || (n = parse(Int, c[1]))
        end
        m === nothing && return
        code, ct, out = n > 1 << 20 ? (400, "application/json", "{\"error\":\"body too large\"}") : begin
            body = String(read(sock, n))
            lock(V.lock) do
                try
                    wp_route(V, m[1], m[2], body)
                catch e
                    e isa WPBad ? aplog("refused: ", e.msg) : Base.display_error(stderr, e, catch_backtrace())
                    e isa WPBad || (try; open(io -> println(io, Dates.format(now(), "yyyy-mm-dd HH:MM:SS"), " ", m[1], " ", m[2], " ", first(body, 300), "\n", sprint(showerror, e, catch_backtrace()), "\n"), joinpath(WP_GAMES, "server_errors.log"), "a"); catch; end)
                    400, "application/json; charset=utf-8", wp_json((error = first(sprint(showerror, e), 400),))
                end
            end
        end
        write(sock, "HTTP/1.1 $(code) $(code == 200 ? "OK" : "Error")\r\nContent-Type: $(ct)\r\nContent-Length: $(sizeof(out))\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n", out)
    catch e
        e isa Union{Base.IOError, EOFError} || aplog("connection error: ", first(sprint(showerror, e), 200))
    finally
        close(sock)
    end
end

function wp_loop(V, server)
    while isopen(server)
        sock = try; accept(server); catch e; isopen(server) ? rethrow() : return; end
        @async wp_serve(V, sock)
    end
end

function wp_colname(j)
    best = ("?", 0)
    for s in names(Main; all = true)
        t = string(s); (startswith(t, "F_") && isdefined(Main, s)) || continue
        v = getfield(Main, s); (v isa Int && best[2] < v && (v == j || NS <= v < j)) && (best = (t, v))
    end
    return best[2] == j ? best[1] : best[1] * "+$(j - best[2])"
end

function wp_httptest(V)
    port, server = listenany(ip"127.0.0.1", 9391); task = @async wp_loop(V, server); out = Tuple{String, Bool}[]
    idle = connect(ip"127.0.0.1", port)
    function req(method, path, body = "")
        c = connect(ip"127.0.0.1", port)
        write(c, "$(method) $(path) HTTP/1.1\r\nHost: localhost\r\nContent-Length: $(sizeof(body))\r\n\r\n", body)
        h, b = split(String(read(c)), "\r\n\r\n"; limit = 2)
        return parse(Int, split(h)[2]), b
    end
    js(x) = (x[1], JSON3.read(x[2])); ok(k, v) = push!(out, (k, v))
    ef = tempname()
    open(ef, "w") do eio; redirect_stderr(eio) do
        c, b = js(req("GET", "/api/state")); ok("state before the first game", c == 200 && b.game === nothing)
        c, b = js(req("POST", "/api/act", "{\"id\":1}")); ok("act without a game: 400", c == 400 && haskey(b, :error))
        c, b = js(req("POST", "/api/new", "{\"seed\":123,\"first\":\"you\"}")); ok("new game", c == 200 && b.game.seed == 123 && b.to_move == "you" && length(b.options) >= 2)
        ok("last_net_turn is null before the net's first turn", haskey(b, :last_net_turn) && b.last_net_turn === nothing)
        c, e = js(req("POST", "/api/act", "{\"id\":160}")); ok("illegal option: 400", c == 400 && haskey(e, :error))
        c, e = js(req("POST", "/api/act", "{\"id\":$(b.options[1].id),\"decision\":99}")); ok("answer for another decision: 400", c == 400)
        c, s = js(req("POST", "/api/act", "{\"id\":$(b.options[1].id)}")); ok("act", c == 200 && s.decision > b.decision)
        ok("undo offered after a setup choice", s.can_undo === true && s.undo_blocked === nothing && b.can_undo === false && b.undo_blocked isa String)
        c, u = js(req("POST", "/api/undo?reveal=0", "{}")); ok("undo", c == 200 && u.decision == b.decision && JSON3.write(u.options) == JSON3.write(b.options) && length(u.log) == length(b.log))
        c, e = js(req("POST", "/api/undo", "{}")); ok("undo without an earlier choice: 400", c == 400 && haskey(e, :error))
        c, s = js(req("POST", "/api/act", "{\"id\":$(b.options[1].id)}")); ok("act after undo", c == 200 && s.decision > b.decision)
        c, s2 = js(req("GET", "/api/state?reveal=1")); ok("reveal=1 shows the net's hand", c == 200 && length(s2.players.net.hand) == 5 && isempty(s.players.net.hand))
        c, e = js(req("POST", "/api/report", "{\"note\":\"test \\\"quoted\\\" é\"}")); ok("bug report", c == 200 && e.ok && isfile(joinpath(V.game[].dir, "reports.jsonl")))
        c, e = js(req("POST", "/api/new", "{bad")); ok("bad JSON: 400, the game stays", c == 400 && V.game[].seed == 123)
        c, h = req("GET", "/"); ok("page (web_play.html)", c == (isfile(WP_HTML) ? 200 : 400))
        c, _ = req("GET", "/favicon.ico"); ok("unknown address: 404", c == 404)
    end; end
    ok("refused requests leave no stack trace", filesize(ef) == 0)
    close(idle); close(server); wait(task)
    return out
end

function wp_scene_start(V, seed, birds)
    G = wp_new(V, seed, "you"); wp_advance!(V, G)
    while gi(G.H, 1, F_PHASE) == PH_SETUP; wp_apply!(V, G, legal_list(G.H, V.X.C, 1)[1], "person", nothing); wp_advance!(V, G); end
    for (c, h, col, e) in birds; as_board_push!(G.H, 1, G.you, c, h, col, e, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0); end
    return G
end
function wp_scene(V, seed, act, birds)
    C = V.X.C; G = wp_scene_start(V, seed, birds)
    wp_apply!(V, G, act, "person", nothing); wp_advance!(V, G)
    while gi(G.H, 1, F_PHASE) in (PH_DC_RESET, PH_DC_BONUS, PH_DRAW_CHOICE)
        ll = legal_list(G.H, C, 1); a = findfirst(in((A_NO, A_DECLINE, A_TRAY_DECK + 3)), ll); wp_apply!(V, G, ll[something(a, 1)], "person", nothing); wp_advance!(V, G)
    end
    while wp_ctx(G.H, C).kn in ("use_power", "use_reset_feeder"); wp_apply!(V, G, A_YES, "person", nothing); wp_advance!(V, G); end
    return G
end
function wp_scenes(V, chk)
    C = V.X.C; D = V.D; go!(G, a) = (n = length(G.log); wp_apply!(V, G, a, "person", nothing); wp_advance!(V, G); [e.pub for e in G.log[n + 1:end]])
    hd(G) = JSON3.read(wp_json(wp_state(V, G, false))).players.you; tm(G) = [Int(c.id) for c in hd(G).hand if get(c, :temp, false)]; as(G) = [Int(c.id) for c in hd(G).hand if get(c, :aside, false)]
    kn(G) = wp_ctx(G.H, C).kn; deck = A_TRAY_DECK + 3; refused(G) = try; wp_undo!(V, G); false; catch e; e isa WPBad; end
    for (card, birds, n) in ((407, [(407, WETLAND, 0, 1), (2, FOREST, 0, 1), (7, GRASSLAND, 0, 1)], 3), (134, [(134, WETLAND, 0, 0)], 4), (373, [(373, WETLAND, 0, 1), (39, WETLAND, 1, 1)], 2))
        G = wp_scene(V, 800_000 + card, 4, birds); s = "scene $(card)"; got = Int[]; late = TEMP_CARDS && card == 134
        chk("$(s): asks for the first draw, no temporary card yet", kn(G) == "draw_src_1" && isempty(tm(G)), kn(G))
        for i in 1:n
            tray = i == 2; pre = digest(G.H, C, 1); a = tray ? first(x for x in legal_list(G.H, C, 1) if x < deck) : deck
            L = go!(G, a); t = tm(G); c = setdiff(t, got); got = t
            chk("$(s): each drawn card is temporary and in the log", length(t) == i && length(c) == 1 && any(l -> occursin("+card $(D.name[c[1]])", l), L), "$(i): $(t) $(L)")
            chk("$(s): no temporary card leaves the log's hand early", !any(l -> occursin("-card", l), L), L)
            if tray
                chk("$(s): undo after a tray card", wp_undo_block(V, G) === nothing && (wp_undo!(V, G); digest(G.H, C, 1) == pre)); go!(G, a); got = tm(G)
            else
                chk("$(s): undo refused after a deck card", wp_undo_block(V, G) == "a card came from the deck" && refused(G))
            end
        end
        late ? chk("$(s): end_turn_keep offers exactly the drawn cards, all temporary, in the hand", kn(G) == "end_turn_keep" && isempty(as(G)) && length(got) == n && hd(G).hand_size == length(hd(G).hand) && sort([Int(o["card_id"]) for o in wp_state(V, G, false).options]) == sort(got), "$(kn(G)) $(as(G)) $(got)") :
            chk("$(s): all held aside at the keep question, hand_size without them", kn(G) == "keep_card" && sort(as(G)) == sort(got) && hd(G).hand_size == length(hd(G).hand) - n, "$(kn(G)) $(as(G)) $(got)")
        L = go!(G, legal_list(G.H, C, 1)[2]); chk("$(s): the choice ends it: $(n - 1) cards leave, no flag stays", isempty(tm(G)) && sum(count("-card", l) for l in L if startswith(l, "You: ")) == n - 1, L)
    end
    asked = 0
    for i in 1:12
        G = wp_scene(V, 810_000 + i, 4, [(273, WETLAND, 0, 0)]); kn(G) == "fish_to_discard" || continue
        asked += 1; L = [e.pub for e in G.log if e.decision == G.n - 1]
        chk("Black Noddy: roll and fish in the log before the question", any(startswith("Birdfeeder rolled: "), L) && any(l -> occursin(r"not in the supply yet: fish", l), L), L)
        chk("Black Noddy: undo refused after the roll", wp_undo_block(V, G) !== nothing && refused(G))
        ll = legal_list(G.H, C, 1); z = [(P = wp_copy(G.H); step!(P, C, 1, a); digest(P, C, 1)) for a in (A_NUMERIC, A_DECLINE)]
        chk("Black Noddy: 'Discard 0 fish' and the decline have one effect", A_NUMERIC in ll && A_DECLINE in ll && z[1] == z[2], [k for k in keys(z[1]) if z[1][k] != z[2][k]])
    end
    chk("Black Noddy: the question came up", asked > 0)
    for card in (134, 254, 407, 74, 94)
        G = wp_scene(V, 820_000 + card, 4, [(5, WETLAND, 0, 0), (card, WETLAND, 1, 0), (2, FOREST, 1, 1), (7, GRASSLAND, 1, 1)]); h0 = wp_hand(G.H, G.you)
        for _ in 1:12
            x = wp_ctx(G.H, C); (x.run == card && startswith(x.kn, r"draw_src|keep_card")) || break
            ll = legal_list(G.H, C, 1); go!(G, deck in ll ? deck : ll[1])
        end
        (TEMP_CARDS && card in (134, 254)) && (T = wp_temp(G.H, C); chk("scene $(card): the 3 held cards stay aside and temporary while American Coot asks", wp_ctx(G.H, C).run == 5 && T[1] == G.you && length(T[3]) == 3 && as(G) == T[3] && tm(G) == T[3], "$(kn(G)) $(T)"))
        x = wp_ctx(G.H, C); new = setdiff(wp_hand(G.H, G.you), h0); off = [gi(G.H, 1, iHAND(G.you, a - A_HAND + 1)) for a in legal_list(G.H, C, 1) if A_HAND <= a < A_BOARD]
        println("ENGINE $(D.name[card]), then American Coot in the same turn: the tuck question ($(x.kn)) offers $(length(intersect(new, off))) of the $(length(new)) new hand cards; open end-of-turn discards $(gi(G.H, 1, iPDISC(G.you)))")
    end
end

function wp_goalscenes(V, chk)
    C = V.X.C; saved(G) = JSON3.read(read(joinpath(G.dir, "game.json"), String)).goal_counts
    for (r, id, side) in ((4, 12, 2), (1, 2, 2))
        G = wp_scene_start(V, 830_000 + r, [(274, WETLAND, 0, 1)]); y = G.you; s = "scene goal of round $(r)"; a = A_LAY_EGGS
        for (f, v) in ((F_ROUND, r), (iGOAL(r), id), (iGSIDE(r), side), (iCUBES(y), 1), (iCUBES(opp(y)), 0)); si!(G.H, 1, f, v); end
        live(p) = evaluate_goal(G.H, C, 1, p, id, side)
        while true
            wp_apply!(V, G, a, "person", nothing); wp_advance!(V, G); G.gc[r] === nothing || break
            ll = legal_list(G.H, C, 1); a = A_DECLINE in ll ? A_DECLINE : A_NO in ll ? A_NO : ll[1]
        end
        c = G.gc[r]; want = r == 4 ? (you = total_eggs(G.H, 1, y), net = 0) : (you = 7, net = 8)
        chk("$(s): the counts at scoring", c == want && saved(G)[r].you == c.you && saved(G)[r].net == c.net, "$(c) $(want)")
        chk("$(s): the points follow from the counts", (gi(G.H, 1, iGP(y, r)), gi(G.H, 1, iGP(opp(y), r))) == (wp_goalpts(c.you, c.net, r), wp_goalpts(c.net, c.you, r)))
        if r == 1
            t = wp_state(V, G, false).goals[1]
            chk("$(s): the live count is reset, the tile is not", live(y) == 0 && t.you == 7 && t.net == 8 && t.at_scoring, t)
            chk("$(s): undo is refused (new tray)", wp_undo_block(V, G) == "a card came from the deck", wp_undo_block(V, G)); continue
        end
        b = wp_undo_block(V, G); chk("$(s): undo across the scoring is allowed", b === nothing, b); b === nothing || continue
        wp_undo!(V, G); t = wp_state(V, G, false).goals[4]
        chk("$(s): undo drops the counts", G.gc[4] === nothing && !t.scored && !haskey(t, :at_scoring) && saved(G)[4] === nothing, t)
        wp_apply!(V, G, a, "person", nothing); wp_advance!(V, G); chk("$(s): the same answer again gives the same counts", G.gc[4] == c, G.gc[4])
        while gi(G.H, 1, F_OVER) == 0
            ll = legal_list(G.H, C, 1); wp_apply!(V, G, A_YES in ll ? A_YES : ll[1], "person", nothing); wp_advance!(V, G)
        end
        t = wp_state(V, G, false).goals[4]
        chk("$(s): a game-end power moves the live count, not the tile", live(y) > c.you && G.gc[4] == c && t.you == c.you && t.net == c.net, "$(live(y)) $(t)")
    end
end
wp_goalpts(mine, other, r) = mine == 0 ? 0 : mine > other ? r + 3 : mine == other ? r + 1 : r

function wp_ask(G, own, key, pre, ents = (); bonus = 0, asked = G.you, lists = ())
    H = wp_copy(G.H); y = G.you; pc_clear!(H, 1)
    for (f, v) in ((F_PHASE, PH_WHITE), (F_CUR, y), (F_PCP, asked == y ? 0 : asked), (F_PPB_P, y), (F_PPB_K, own), (F_PCK, key), (F_PCKP, pre), (F_PCALL_PFX, pre), (F_PCALL_RB, 0)); si!(H, 1, f, v); end
    for (k, px, t, v) in ents; pc_put!(H, 1, k, px, 0, t, v); end
    bonus == 0 || (lists = ((KO_TEMP_BONUS, T_LBONUS, [bonus]),))
    for (k, t, v) in lists
        j = pc_set_list!(H, 1, k, t, length(v); internal = true); foreach(((m, e),) -> si!(H, 1, iPCL(j + m), e), enumerate(v))
    end
    return H
end
function wp_wordscenes(V, chk)
    C = V.X.C; D = V.D
    G = wp_scene_start(V, 840_001, [(153, GRASSLAND, 0, 1), (170, GRASSLAND, 1, 1), (389, GRASSLAND, 2, 1), (298, FOREST, 0, 1), (418, WETLAND, 0, 1), (412, GRASSLAND, 3, 1),
                                    (386, FOREST, 1, 1), (411, FOREST, 2, 1), (435, FOREST, 3, 1), (148, WETLAND, 1, 1), (131, WETLAND, 2, 1)]); y = G.you
    ask = let G0 = G; (a...; k...) -> wp_ask(G0, a...; k...); end
    qu(H, hide = false) = wp_question(H, C, D, wp_ctx(H, C), hide)
    op(H, ll) = [String(d["text"]) for d in wp_options(H, C, D, wp_ctx(H, C), ll, y)]
    same(k, got, want) = chk("words: $(k)", got == want, "got $(got), want $(want)")
    pb(i, px) = (K_PLACED_BIRD, px, T_BIRD, 100 * y + i); use = "Use this power?"; W = PFX_WHITE
    same("a bird played by a bird played by a power", qu(ask(1, K_USE_POWER, 4W + W, (pb(2, 0), pb(3, W)))), ("Golden Pheasant (just played through Mountain Bluebird): $(use)", 389, D.ptext[389]))
    same("a bird played by a power", qu(ask(1, K_USE_POWER, W, (pb(2, 0),))), ("Mountain Bluebird (just played through House Wren): $(use)", 170, D.ptext[170]))
    same("the other player asked by a played bird", qu(ask(1, K_USE_POWER, W, (pb(2, 0),); asked = opp(y)))[1], "Mountain Bluebird (the other player's bird, just played through House Wren): $(use)")
    fm = D.name[435]
    same("a copied power", qu(ask(11, K_USE_POWER, PFX_COPY, ((K_COPY_BIRD, 0, T_INT, 8),))), ("Gray Catbird copies the power of $(fm): $(use)", 131, "$(fm): $(D.ptext[435])"))
    same("a repeated power", qu(ask(10, K_USE_POWER, PFX_REPEAT, ((K_REPEAT_BIRD, 0, T_INT, 8),)))[1], "Hooded Merganser repeats the power of $(fm): $(use)")
    same("a predator of the Oriental Bay-Owl", qu(ask(8, K_USE_POWER, PFX_PRED))[1], "Oriental Bay-Owl runs the power of $(fm): $(use)")
    same("a bird's own power", qu(ask(1, K_USE_POWER, 0))[1], "House Wren: $(use)")
    six = collect(A_FOOD:A_FOOD + 5)
    for n in (3, 1)
        H = ask(5, KA_CACHE_POINT, 0, ((KA_CACHED_COUNT, 0, T_INT, n),))
        same("Red-Crowned Crane, points left", qu(H)[1], "$(D.name[418]): Cache 1 food on this bird for the next point of the bonus card ($(wp_plural(n, "point")) left)")
        same("Red-Crowned Crane, answers", op(H, [six; A_DECLINE]), [["Cache 1 $(f)" for f in WP_FOOD]; "Cache no more food"])
    end
    same("Oriental Magpie-Robin, answers", op(ask(6, KA_FOOD_TYPE_I + 1, 0), [A_YES, A_NO, A_DECLINE]), ["Gain 1 invertebrate", "Gain 1 seed", "Do not take this food"])
    same("Eurasian Treecreeper, answers", op(ask(7, KA_FOOD_TYPE_I + 1, 0), [six[1:2]; A_DECLINE]), ["Gain 1 invertebrate", "Gain 1 seed", "Do not take this food"])
    nums = [A_NUMERIC, A_NUMERIC + 1, A_NUMERIC + 2, A_DECLINE]; H = ask(4, KO_FOOD_DISCARD_COUNT, 0)
    same("Kea without a waiting card, question", qu(H)[1], "Kea: How many food do you discard?")
    same("Kea without a waiting card, answers", op(H, nums), ["Discard 0 food (draw 1 bonus card, keep 1)", "Discard 1 food (draw 2 bonus cards, keep 1)", "Discard 2 food (draw 3 bonus cards, keep 1)", "Discard no food"])
    b = 1; H = ask(4, KO_FOOD_DISCARD_COUNT, 0; bonus = b); card = "$(D.bonus[b]) (now $(wp_plural(bonus_score(H, C, 1, y, b), "point")))"
    same("Kea with a waiting card, question", qu(H)[1], "Kea: You drew $(card). Discard how many food to draw more bonus cards?")
    same("Kea with a waiting card, question for the other seat", qu(H, true)[1], "Kea: You drew a bonus card. Discard how many food to draw more bonus cards?")
    same("Kea with a waiting card, answers", op(H, nums), ["Discard no food (only the card you drew)", "Discard 1 food (draw 1 more bonus card, keep 1 of 2)", "Discard 2 food (draw 2 more bonus cards, keep 1 of 3)", "Discard no food"])
    same("Kea with a waiting card, the food question", qu(ask(4, KO_FOOD0, 0; bonus = b))[1], "Kea: You drew $(card). Choose the next food to discard")
    G = wp_scene_start(V, 840_002, ()); y = G.you; go!(a) = (wp_apply!(V, G, a, "person", nothing); wp_advance!(V, G)); kn() = wp_ctx(G.H, C).kn
    si!(G.H, 1, iHAND(y, 1), 298); si!(G.H, 1, iHLEN(y), max(1, gi(G.H, 1, iHLEN(y)))); foreach(f -> si!(G.H, 1, iFOOD(y, f), 3), 1:6)
    go!(A_PLAY_BIRD)
    for _ in 1:40
        kn() == "food_discard_count" && break
        ll = legal_list(G.H, C, 1); go!(A_YES in ll ? A_YES : ll[1])
    end
    chk("Kea played: it asks for the number of food", kn() == "food_discard_count", kn()); kn() == "food_discard_count" || return
    b = wp_waiting(G.H, wp_ctx(G.H, C)); println("KEA a bonus card waits at the food count: ", b == 0 ? "no" : "yes")
    function named()
        z = JSON3.read(wp_json(wp_state(V, G, false))).question
        b == 0 && return !haskey(z, :bonus_id)
        return z.bonus_id == b && z.bonus_name == D.bonus[b] && z.bonus_text == D.btext[b] && z.points_now isa Integer && occursin(D.bonus[b], z.text)
    end
    chk("Kea played: the question carries the waiting card, if one waits (number of food)", named())
    if b != 0
        G.you = opp(y); s = wp_json(wp_state(V, G, false)); G.you = y
        chk("Kea played: the other seat's state at reveal=0 does not name the waiting card", !occursin(D.bonus[b], s))
    end
    go!(A_NUMERIC + 2); chk("Kea played: the question carries the waiting card, if one waits (first food)", kn() == "food_0" && named(), kn())
    for _ in 1:2; go!(legal_list(G.H, C, 1)[1]); end
    chk("Kea played: 3 bonus cards at the keep question", kn() == "keep_bonus_card" && count(o -> o["kind"] == "bonus", wp_state(V, G, false).options) == 3, kn())
end

function wp_auditscenes(V, chk)
    C = V.X.C; D = V.D; same(k, got, want) = chk("words: $(k)", got == want, "got $(got), want $(want)")
    qu(H) = wp_question(H, C, D, wp_ctx(H, C))[1]; op(H, ll, you) = [String(d["text"]) for d in wp_options(H, C, D, wp_ctx(H, C), ll, you)]
    G = wp_scene_start(V, 860_001, [(92, GRASSLAND, 0, 1), (401, FOREST, 0, 1), (2, FOREST, 1, 1), (413, FOREST, 2, 1), (382, GRASSLAND, 1, 1), (293, WETLAND, 0, 1),
                                    (374, GRASSLAND, 2, 1), (290, WETLAND, 1, 1), (153, GRASSLAND, 3, 1), (76, FOREST, 3, 1)])
    y = G.you; z = opp(y); ask(a...; k...) = wp_ask(G, a...; k...); h1 = D.name[gi(G.H, 1, iHAND(y, 1))]; picked = ((K_ADD_BIRD_CARD, 0, T_INT, 0),)
    H = ask(2, KA_CACHE_BIRD_I + 1, 0); same("House Crow names the bird", qu(H), "House Crow: Choose the food to cache on Acorn Woodpecker")
    same("House Crow, answers", op(H, [A_FOOD, A_DECLINE], y), ["Cache 1 invertebrate", "Cache nothing on this bird"])
    same("Philippine Eagle names the dice", qu(ask(4, KA_REROLL_I + 2, 0; lists = ((KA_DICE_STATE, T_LDIE, [2, 1, 2, 3, 4]),))),
         "Philippine Eagle: The dice show rodent, fish, rodent, invertebrate, invertebrate/seed (2 with a rodent). Reroll the dice that show no rodent?")
    chk("words: Eurasian Eagle-Owl gives the total", endswith(qu(ask(5, KA_DRAW0 + 1, 0; lists = ((KA_DRAWN_CARDS, T_LCARD, [2, 7]),))), " So far: 2 cards, 69 cm"))
    same("Grey Teal names the card", qu(ask(6, KO_HAND_OR_TUCK, 0; lists = ((KO_LOOKED, T_LCARD, [2, 5]),))), "Grey Teal: Keep American Coot or tuck it?")
    same("Common Starling lists the picks", qu(ask(1, k_food_give_i(3), 0, ((k_food_give_i(1), 0, T_FOOD, 2), (k_food_give_i(2), 0, T_FOOD, 2)))), "Common Starling: Choose the next food to discard. Chosen: 2 seed")
    same("a play by a power: the egg", qu(ask(9, K_ADD_BIRD_EGG0, 0, picked)), "House Wren: Pay 1 egg for $(h1)")
    H = ask(9, K_ADD_BIRD_HAB, 0, picked); same("a play by a power: the habitat", (qu(H), op(H, [114], y)), ("House Wren: Choose the habitat for $(h1)", ["Play it in the forest (column 5, 2 eggs)"]))
    same("Common Tailorbird lists the group", qu(ask(7, KA_TAILOR_I + 2, 0, ((KA_TAILOR_I + 1, 0, T_INT, 2),))),
         "Common Tailorbird: Build the connected group of birds with the same nest: choose the next bird. Group so far: Acorn Woodpecker")
    H = ask(8, K_USE_GAIN, 0, ((KO_KEEP_CARD, 0, T_BOOL, 1),); lists = ((KO_TWO_CARDS, T_LCARD, [2, 7]),), asked = z); w = "American Goldfinch from the other player"
    same("the card the other player offers", (qu(H), op(H, [A_YES, A_DECLINE], z)), ("Green Pygmy-Goose (the other player's bird): Take $(w)?", ["Take $(w)", "Take nothing"]))
    same("the order of the pink birds", (qu(ask(0, K_PINK_ORDER, 0)), op(ask(0, K_PINK_ORDER, 0), [A_BOARD, A_BOARD + 1], y)),
         ("Several of your pink birds wake up: which one acts first?", ["Run Common Starling", "Run House Crow"]))
    H = ask(0, K_PAY_SRC, 0, ((K_I_PAY_FOOD, 0, T_FOOD, 2),)); si!(H, 1, F_PHASE, PH_FOOD_PAY); si!(H, 1, F_PF_CARD, gi(H, 1, iHAND(y, 1)))
    same("where a food comes from", (qu(H), op(H, [A_BOARD + 9, A_DECLINE], y)), ("Pay for $(h1): where does this 1 seed come from?", ["Take it from the cache of Coal Tit", "From my supply"]))
    si!(H, 1, F_PHASE, PH_DC_RESET); same("where the food of a reset comes from", qu(H), "Where does this 1 seed come from?")
    FANPACKS || return
    B = [(c, s, k) for (c, s, k) in ((454, FOREST, 0), (464, FOREST, 1), (460, FOREST, 2), (568, FOREST, 3), (490, WETLAND, 0), (528, WETLAND, 1), (560, GRASSLAND, 0), (585, FOREST, 4), (459, WETLAND, 2), (7, GRASSLAND, 1)) if haskey(D.card, c)]
    G = wp_scene_start(V, 860_002, [(c, s, k, 0) for (c, s, k) in B]); y = G.you; z = opp(y); at(c) = something(findfirst(b -> b[1] == c, B), 0)
    if at(454) > 0
        chk("words: Crimson-Bellied Tragopan names the food", occursin("gives you 1 fruit.", qu(ask(at(454), KF_OPP_ACCEPT, 0, ((KF_GIVE_FOOD, 0, T_FOOD, 4),); asked = z))))
        chk("words: Luzon Bleeding-Heart gives the points", endswith(qu(ask(at(464), KF_DRAW_MORE, 0; lists = ((KA_DRAWN_CARDS, T_LCARD, [2]),))), "So far: 1 card, 5 points"))
        H = ask(at(460), KF_COPY_POWER, 0, ((KF_I_RUN_CARD, 0, T_CARD, 2),)); chk("words: Greater Racket-Tailed Drongo names the card, which is not a temporary card", occursin("(Acorn Woodpecker)", qu(H)) && isempty(wp_temp(H, C)[3]), qu(H))
        same("a power of a card on no board", qu(ask(at(460), K_USE_POWER, PFX_COPY, ((KF_I_RUN_CARD, 0, T_CARD, 2),))), "Greater Racket-Tailed Drongo copies the power of Acorn Woodpecker: Use this power?")
        H = ask(at(459), KF_COUNT, 0, ((KF_I_N, 0, T_INT, 12),)); same("Great Eared Nightjar, more than 9", op(H, [A_NUMERIC, A_NUMERIC + 8, A_NUMERIC + 9], y), ["Cache nothing", "Cache 8 invertebrate", "Cache all 12 invertebrate"])
    end
    if at(568) > 0
        H = ask(at(568), KF_OPP_ACCEPT, 0; lists = ((KA_DRAWN_BONUS, T_LBONUS, [3]),), asked = z); chk("words: Western Capercaillie names the bonus card", occursin(D.bonus[3], qu(H)) && wp_shown(H, C, wp_ctx(H, C)) == (0, 3), qu(H))
    end
    at(490) > 0 && chk("words: Piping Plover gives the rolls", endswith(qu(ask(at(490), KF_ROLL_MORE, 0, ((KF_I_ROLL_1, 0, T_DIE, 1),))), "Rolled so far: fish"))
    if at(528) > 0
        H = ask(at(528), KF_OPP_ACCEPT, 0, ((KF_GIVE_BONUS, 0, T_INT, 0),); asked = z); chk("words: Magenta Petrel names the bonus card", occursin(D.bonus[gi(H, 1, iBON(y, 1))], qu(H)), qu(H))
    end
    if at(585) > 0
        H = ask(at(585), KF_KEEP_BOTH, 0; lists = ((KA_DRAWN_BONUS, T_LBONUS, [3, 4]),)); chk("words: Eastern Whip-Poor-Will names both bonus cards", occursin(D.bonus[3], qu(H)) && occursin(D.bonus[4], qu(H)), qu(H))
    end
    H = G.H; a = (wp_final(H, C, y), wp_final(H, C, z)); b = 1
    si!(H, 1, iFTILE(1), gi(H, 1, iBCARD(y, 1))); si!(H, 1, iFREVB(1), b); gi(H, 1, F_DISC_N) == 0 && disc_push!(H, 1, 2)
    for (p, v) in ((y, a[1]), (z, a[2]))
        d = wp_final(H, C, p); chk("a cached goal tile and a revealed bonus card are in the score table", d.total == calculate_score(H, C, 1, p) && d.cached == v.cached + (p == y) && d.revealed == bonus_score(H, C, 1, p, b), "seat $(p): $(d), before $(v)")
    end
    s = JSON3.read(wp_json(wp_state(V, G, false))); birds = vcat(collect(s.players.you.board.forest), collect(s.players.you.board.grassland), collect(s.players.you.board.wetland))
    chk("the page gets the open information of the fan packs", length(s.revealed_bonus) == 1 && s.revealed_bonus[1].id == b && count(x -> get(x, :goal_tile, 0) == 1, birds) == 1 && s.discard_top.id == gi(H, 1, iDISC(gi(H, 1, F_DISC_N))), s.revealed_bonus)
end

const WP_BARE = ("Yes", "No", "Decline")
function wp_stopcheck(V, G, chk, what)
    x = wp_ctx(G.H, V.X.C); w = "$(what): key $(isempty(x.kn) ? WP_PH[x.ph] : x.kn), card $(x.run) $(get(V.D.name, x.run, ""))"
    s = JSON3.read(wp_json(wp_state(V, G, false))); tx = [String(o.text) for o in s.options]; s.question === nothing && return
    chk("built fan pack positions: every question and answer has words", all(!isempty ∘ strip, tx) && allunique(tx) && (isempty(x.kn) || !any(in(WP_BARE), tx)), "$(w): $(s.question.text) => $(tx)")
    for (n, pl) in pairs(s.players)
        chk("built fan pack positions: the score breakdown adds up", pl.breakdown.total == pl.score == sum(something(v, 0) for (k, v) in pairs(pl.breakdown) if k !== :total), "$(w), $(n): $(pl.breakdown), score $(pl.score)")
    end
end
function wp_pull!(H, c)
    a = gi(H, 1, F_DECK_HEAD); b = a + gi(H, 1, F_DECK_N) - 1; k = findfirst(k -> gi(H, 1, iDECK(k)) == c, a:b); k === nothing && return false
    si!(H, 1, iDECK(a + k - 1), gi(H, 1, iDECK(b))); si!(H, 1, iDECK(b), 0); si!(H, 1, F_DECK_N, b - a); return true
end
function wp_fanscene(V, c, t, chk, what)
    C = V.X.C; rng = MersenneTwister(hash((c, t))); G = nothing
    for j in 0:9
        G = wp_scene_start(V, 1_000_000 + 100c + 10t + j, ()); wp_pull!(G.H, c) && break
        j == 9 && error("the card was in no deck")
    end
    H = G.H; y = G.you; z = opp(y); col = cv(C, c, C_COLOR); h = first(h for h in 1:3 if has_hab(C, c, h))
    find(ok) = (a = gi(H, 1, F_DECK_HEAD); for k in a:a + gi(H, 1, F_DECK_N) - 1; d = gi(H, 1, iDECK(k)); ok(d) && (wp_pull!(H, d); return d); end; 0)
    put(p, d, hab, k) = d == 0 || as_board_push!(H, 1, p, d, hab, k, min(1, cv(C, d, C_EGGLIM)), 0, 1, 1, 0, 1, 1, 0, 0, 0, 0)
    for hab in 1:3, k in 0:1
        mine = iseven(t) ? COL_BROWN : COL_WHITE
        (col != COL_WHITE && hab == h && k == 0) ? put(y, c, hab, k) : put(y, find(d -> has_hab(C, d, hab) && cv(C, d, C_COLOR) == mine && cv(C, d, C_SIDE) == 0 && (c != 597 || mine != COL_BROWN || cv(C, d, C_PRED) == 1)), hab, k)
        put(z, find(d -> has_hab(C, d, hab) && cv(C, d, C_COLOR) == (k == 0 ? COL_YELLOW : COL_WHITE) && cv(C, d, C_SIDE) == 0), hab, k)
    end
    for f in 1:6
        si!(H, 1, iFOOD(y, f), t == 3 && f == 6 ? 0 : t == 4 && col != COL_WHITE ? Int(f == 1) : 3); si!(H, 1, iFOOD(z, f), t == 2 ? 1 : 2)
    end
    for _ in 1:2; hand_push!(H, 1, y, find(d -> cv(C, d, C_COLOR) == COL_BROWN)); end
    for _ in 1:4; disc_push!(H, 1, find(d -> true)); end
    for _ in 1:2; take_die!(H, 1, 1); end
    col == COL_WHITE && hand_push!(H, 1, y, c); begin_turn_tracking!(H, 1)
    if col in (COL_TEAL, COL_YELLOW)
        col == COL_YELLOW && si!(H, 1, F_ROUND, 4); si!(H, 1, iCUBES(y), 1); si!(H, 1, iCUBES(z), 0)
    end
    act = col == COL_WHITE ? A_PLAY_BIRD : h + 1; turns = 0
    for _ in 1:150
        (gi(H, 1, F_OVER) != 0 || G.problem !== nothing) && break
        x = wp_ctx(H, C); ll = legal_list(H, C, 1)
        x.ph == PH_NORMAL && (turns += 1) > (col == COL_PINK ? 3 : 1) && break
        wp_stopcheck(V, G, chk, what); some = [a for a in ll if a != A_DECLINE]
        k = x.ph == PH_BIRD_SEL ? findfirst(a -> gi(H, 1, iHAND(y, a - A_BIRD_SEL + 1)) == c, ll) : nothing
        a = x.ph == PH_NORMAL && turns == 1 && act in ll ? act : k !== nothing ? ll[k] :
            x.kn in ("use_power", "use_reset_feeder", "activate_predator", "activate_coop") && A_YES in ll && rand(rng) < 0.9 ? A_YES : rand(rng, isempty(some) || rand(rng) < 0.2 ? ll : some)
        wp_apply!(V, G, a, "person", nothing); wp_advance!(V, G)
    end
    chk("built fan pack positions: played without an engine error", G.problem === nothing, "$(what): $(G.problem)")
    return G
end
function wp_fanscenes(V, chk)
    FANPACKS || return
    asked = Set{Tuple{String, Int}}(); t0 = time(); n = 0
    for c in sort!(filter(is_fan, V.D.ids)), t in 1:4
        what = "card $(c) $(V.D.name[c]), position $(t)"
        try
            G = wp_fanscene(V, c, t, chk, what); n += 1
            foreach(d -> push!(asked, (String(d.key), Int(d.power_card))), (JSON3.read(l) for l in eachline(joinpath(G.dir, "decisions.jsonl"))))
        catch e
            chk("built fan pack positions: played without an engine error", false, "$(what): " * first(sprint(showerror, e, catch_backtrace()), 900))
        end
    end
    println("FAN PACK positions played: $(n), ", round(Int, time() - t0), " s")
    rare = ["$(replace(r[1].pattern, r"[\^\$]" => "")) $(c)" for r in WP_WORDS for c in r[2] if haskey(V.D.card, c) && is_fan(c) && !any(((k, d),) -> d == c && occursin(r[1], k), asked)]
    println("FAN PACK rows of words never met in them (own power, not through a copier): ", isempty(rare) ? "none" : join(rare, ", "))
end

const WP_NEWQ = ("use_reset_feeder", "galah_seed_die", "pb_pay_food", "additional_bird_on_top", "additional_bird_on_top_bird", "use_gain", "reset_food", "end_turn_keep",
                 "eggs_to_lay", "egg_bird", "cache_food", "keep_bonus", "keep_bonus_card", "cache_food_point", "pink_order", "pay_source", "pay_source_food")
wp_ownrow(kn, card) = (r = wp_row(kn, card); r !== nothing && occursin(kn, r[1].pattern))

wp_counts(H, p) = (nb = 1:gi(H, 1, iNB(p)); vcat([gi(H, 1, iFOOD(p, f)) for f in 1:6], [sum((wp_cached(H, p, k)[f] for k in nb); init = 0) for f in 1:6],
    [total_eggs(H, 1, p), sum((gi(H, 1, iBTUCK(p, k)) for k in nb); init = 0), gi(H, 1, iHLEN(p)), gi(H, 1, iBONLEN(p)), length(nb)]))
function wp_textsum(D, H, p, texts)
    num(re) = sum((parse(Int, m[1]) for m in (match(re, t) for t in texts) if m !== nothing); init = 0)
    hit(s) = count(startswith(s), texts); v = zeros(Int, 17)
    for f in 1:6
        v[f] = num(Regex("^([+-]\\d+) $(WP_FOOD[f])\$")); v[6 + f] = num(Regex("^([+-]\\d+) $(WP_FOOD[f]) cached on "))
    end
    v[13] = num(r"^([+-]\d+) eggs? on "); v[14] = num(r"^([+-]\d+) tucked behind "); v[15] = hit("+card ") - hit("-card "); v[16] = hit("+bonus card") - hit("-bonus card")
    hand = Set(D.name[c] for c in wp_hand(H, p)); B = Dict(D.name[c] => k for (c, k) in wp_birds(H, p))
    for t in texts
        m = match(r"^(.+) placed in the ", t); m === nothing || (v[17] += 1; v[15] -= m[1] in hand)
        m = match(r"^(.+) leaves the board$", t); m === nothing && continue
        k = B[m[1]]; v[17] -= 1; v[13] -= gi(H, 1, iBEGG(p, k)); v[14] -= gi(H, 1, iBTUCK(p, k)); v[7:12] .-= wp_cached(H, p, k)
    end
    return v
end

function wp_selftest(V, N, from = 1)
    C = V.X.C; D = V.D; V = merge(V, (games = mktempdir(),)); bad = Dict{String, Vector{String}}(); tot = Dict{String, Int}(); names_ = String[]
    chk(k, ok, msg = "") = (haskey(tot, k) || push!(names_, k); tot[k] = get(tot, k, 0) + 1; ok || push!(get!(bad, k, String[]), string(msg)); ok)
    dd = joinpath(root, "data", "tables", "m0"); std = FANPACKS ? filter(!is_fan, D.ids) : D.ids
    for f in readdir(dd)
        m = match(r"^seed_(\d+)\.deal\.csv$", f); m === nothing && continue
        a = read_deal(joinpath(dd, f)); b = wp_deal(std, parse(Int, m[1]))
        chk("deal equals the stored deal file", all(k -> a[k] == b[k], keys(b)), "$(f): $([k for k in keys(b) if a[k] != b[k]])")
    end
    sample = Dict{Tuple{String, Int}, String}(); keysseen = Dict{String, Int}(); lost = Dict{Int, Int}(); nleaf = 0; npick = 0; t0 = time(); scores = String[]; src = Dict{String, Int}(); badcont = 0; ncont = 0
    maxt = 0.0
    foreach(k -> chk("every question of the rule switches has its own row of words", wp_ownrow(k, 0), k), WP_NEWQ)
    foreach(((k, o, c),) -> chk("the keys of WZ_SPLIT_KEYS have the old words", wp_row(k, 0) !== nothing && wp_words(k, 0) == wp_words(o, c), k),
        vcat([("egg_bird_remove", "egg_bird", 127), ("tray_card_behind", "tray_card", 280), ("p1_bird_remove", "p1_bird", 427), ("p2_bird_remove", "p2_bird", 427)], [("food_$(i)_give", "food_$(i)", 92) for i in 1:8]))
    for (i, r) in enumerate(WP_WORDS), c in r[2], k in (is_fan(c) ? unique(vcat(collect(KEYS_SHARED), collect(KEYS_BASE), collect(KEYS_EUR), collect(KEYS_OCE), collect(KEYS_ASIA))) : String[])
        occursin(r[1], k) && chk("fan packs: no row of words hides another", wp_row(k, c) === r, "key $(k), card $(c), row $(i)")
    end
    chk("fan packs: every card has its data", !FANPACKS || (length(D.ids) == 446 + 25 * count(FAN_PACKS) && all(c -> haskey(D.card, c) && !isempty(D.ptext[c]), filter(is_fan, D.ids))), length(D.ids))
    newseen = Dict{String, Int}(); nmoved = 0; nnet = [0, 0, 0]; bare = Dict{String, Int}()
    foreach(((k, v),) -> chk("HTTP: $(k)", v), wp_httptest(V))
    wp_scenes(V, chk); wp_goalscenes(V, chk); wp_wordscenes(V, chk); wp_auditscenes(V, chk); wp_fanscenes(V, chk)
    offer = Dict{String, Int}(); note!(k) = offer[k] = get(offer, k, 0) + 1; nundo = 0; nblock = Dict{String, Int}()
    for i in from:from + N - 1
        rng = MersenneTwister(9000 + i); G = nothing
        try
            G = wp_new(V, 700_000 + i, isodd(i) ? "you" : "net"); wp_advance!(V, G); base = nothing; last = nothing
            while gi(G.H, 1, F_OVER) == 0 && G.problem === nothing
                s0 = wp_state(V, G, false); j0 = JSON3.read(wp_json(s0)); j1 = JSON3.read(wp_json(wp_state(V, G, true)))
                chk("JSON state builds at every stop", true)
                for js in (j0, j1), w in (:you, :net)
                    pl = js.players[w]; bd = pl.breakdown
                    chk("the score breakdown adds up to the score", bd.total == pl.score == sum(something(bd[k], 0) for k in (:birds, :bonus, :goals, :eggs, :cached, :tucked, :nectar)) + get(bd, :revealed, 0) && (bd.bonus === nothing) == pl.score_excludes_bonus, "game $(i) decision $(G.n) $(w): $(bd) score $(pl.score)")
                end
                for (q, go) in enumerate(j0.goals)
                    gq = G.gc[q]; chk("a goal shows frozen counts exactly when it is scored", go.scored == (gq !== nothing) == get(go, :at_scoring, false), "game $(i) decision $(G.n) round $(q)")
                    gq === nothing && continue
                    chk("a scored goal shows the counts at its scoring", go.you == gq.you && go.net == gq.net, "game $(i) decision $(G.n) round $(q)")
                    nmoved += any(((v, p),) -> v != evaluate_goal(G.H, C, 1, p, gi(G.H, 1, iGOAL(q)), gi(G.H, 1, iGSIDE(q))), ((gq.you, G.you), (gq.net, opp(G.you))))
                end
                net = opp(G.you)
                chk("reveal=0 hides hand and bonus of the net", isempty(j0.players.net.hand) && isempty(j0.players.net.bonus))
                hid = [D.name[c] for c in wp_hand(G.H, net) if !hk_known(G.H, 1, c)]; append!(hid, D.bonus[gi(G.H, 1, iBON(net, k))] for k in 1:gi(G.H, 1, iBONLEN(net)))
                late = [e.text for e in s0.log[max(1, end - 60):end] if e.who == "net"]
                filter!(h -> !any(e -> occursin("$(h) from the tray", e.text), s0.log), hid)
                leak = [(h, t) for h in hid for t in late if occursin(h, t)]
                chk("reveal=0 net log lines name no hidden card", isempty(leak), "game $(i) decision $(G.n): $(leak[1:min(end, 1)])")
                lt = s0.last_net_turn; ltx = lt === nothing ? "" : "$(lt.action); $(lt.summary); $(lt.net_gained)"
                chk("reveal=0 last_net_turn names no hidden card", !any(h -> occursin(h, ltx), hid), "game $(i) decision $(G.n): $(ltx)")
                x = wp_ctx(G.H, C); ks = isempty(x.kn) ? "$(WP_PH[x.ph])/$(pck_string(G.H, 1))" : x.kn; keysseen[ks] = get(keysseen, ks, 0) + 1; haskey(sample, (ks, x.run)) || (sample[(ks, x.run)] = "$(j0.question.text) => $(join((String(o.text) for o in j0.options), " | "))")
                tx = [String(o.text) for o in j0.options]; ids = [Int(o.id) for o in j0.options]
                chk("options equal the legal set (2 or more)", ids == legal_list(G.H, C, 1) && length(ids) >= 2)
                chk("every option has a text", all(!isempty ∘ strip, tx) && !isempty(j0.question.text), "$(ks)")
                chk("no two options with one text", allunique(tx), "$(ks) card $(x.run): $(tx)")
                for o in j0.options
                    o.kind == "bonus" || continue
                    note!("bonus card options with points, $(ks)")
                    P = wp_copy(G.H); si!(P, 1, iBON(G.you, 1), Int(o.bonus_id)); si!(P, 1, iBONLEN(G.you), 1)
                    v = get(o, :points_now, nothing); want = wp_breakdown(P, C, G.you, false).bonus
                    chk("a bonus option has the points of the breakdown if the card were held", v isa Integer && v == want && endswith(o.text, "(now $(wp_plural(want, "point")))"), "$(ks) card $(x.run): $(o.text), want $(want)")
                    chk("a bonus option has the card's name and text", get(o, :bonus_name, "") == D.bonus[Int(o.bonus_id)] && get(o, :bonus_text, "") == D.btext[Int(o.bonus_id)], "$(ks) card $(x.run)")
                end
                if gi(G.H, 1, F_PHASE) != PH_SETUP && (base === nothing || rand(rng) < 0.1)
                    fd = [gi(G.H, 1, iFOOD(p, f)) - sum((parse(Int, m[1]) for e in G.log if e.who == "game" && startswith(e.pub, p == G.you ? "You: " : "Net: ") for m in eachmatch(Regex("(?:: |, )([+-]\\d+) $(WP_FOOD[f])(?=,|\$)"), e.pub)); init = 0) for p in 1:2 for f in 1:6]
                    base === nothing && (base = fd); chk("the log's food lines add up to the supply", fd == base, "game $(i) decision $(G.n): $(fd) $(base)")
                end
                T = wp_temp(G.H, C); hj = j0.players.you.hand
                chk("hand list = engine hand plus the cards held aside", count(c -> !get(c, :aside, false), hj) == j0.players.you.hand_size && (T[1] == G.you ? length(T[2]) + length(T[3]) : 0) == count(c -> get(c, :temp, false), hj))
                T[1] == G.you && !isempty(T[3]) && x.kn in ("keep_card", "tuck_index", "p1_pick", "wetland_bird") && chk("the cards of a keep question are temporary", all(o -> o.card_id === nothing || Int(o.card_id) in T[3], j0.options), "$(x.kn) $(x.run)")
                x.kn == "end_turn_keep" && chk("the cards of the end-of-turn keep question are temporary", sort([Int(o.card_id) for o in j0.options]) == sort(T[2]), "game $(i) decision $(G.n)")
                chk("reveal=0 sends no temporary card of the net", all(c -> !haskey(c, :temp), vcat(collect(j0.players.net.hand), collect(j0.players.net.known_hand))))
                b = wp_undo_block(V, G); b === nothing || (nblock[b] = get(nblock, b, 0) + 1)
                if last !== nothing
                    ev = any(e -> e.decision >= last.n && occursin(r"^(Birdfeeder rolled|Dice rolled|New in the tray|Drawn from the deck|The discard pile|Net kept)", e.pub) && !(FANPACKS && startswith(e.pub, "New in the tray")), G.log) || gi(G.H, 1, F_DECK_N) != last.deck
                    chk("undo is refused after a chance event", !ev || b !== nothing, "game $(i) decision $(G.n)")
                    if b === nothing && rand(rng) < 0.12
                        wp_undo!(V, G); nundo += 1; chk("undo restores the state of the last choice", G.n == last.n && G.H.I == last.H.I && G.H.U == last.H.U && length(G.log) == last.nlog && G.gc == last.gc)
                        chk("undo restores last_net_turn", wp_json(wp_last_net_turn(G, false)) == last.lt && G.t0 === last.t0, "game $(i) decision $(G.n)"); last = nothing; continue
                    elseif b !== nothing && rand(rng) < 0.05
                        n0 = G.n; I0 = copy(G.H.I); no = try; wp_undo!(V, G); false; catch e; e isa WPBad; end
                        chk("a refused undo changes nothing", no && G.n == n0 && G.H.I == I0)
                    end
                end
                last = (n = G.n, H = wp_copy(G.H), nlog = length(G.log), deck = gi(G.H, 1, F_DECK_N), gc = copy(G.gc), lt = wp_json(s0.last_net_turn), t0 = G.t0)
                t1 = time(); wp_apply!(V, G, rand(rng, ids), "person", nothing); wp_advance!(V, G); maxt = max(maxt, time() - t1); npick += 1
                chk("later actions do not move the counts of a scored goal", all(q -> last.gc[q] === nothing || G.gc[q] == last.gc[q], 1:4), "game $(i) decision $(G.n)")
                time() - t1 > 5 && aplog("  game ", i, " decision ", G.n, " took ", round(time() - t1; digits = 1), " s: ", ks, " card ", x.run)
            end
            chk("game runs to its end without an error", gi(G.H, 1, F_OVER) == 1 && G.problem === nothing, "game $(i): $(G.problem)")
        catch e
            chk("game runs to its end without an error", false, "game $(i), decision $(G === nothing ? -1 : G.n): " * first(sprint(showerror, e, catch_backtrace()), 900))
            continue
        end
        gi(G.H, 1, F_OVER) == 1 || continue
        aplog("game ", i, " played: ", G.n, " decisions, ", round(Int, time() - t0), " s")
        fs = JSON3.read(wp_json(wp_state(V, G, false)))
        for (s, p) in ((:you, G.you), (:net, opp(G.you)))
            chk("final scores equal the engine's", fs.final[s].total == calculate_score(G.H, C, 1, p) == fs.players[s].score, "game $(i) $(s): $(fs.final[s]) vs $(calculate_score(G.H, C, 1, p))")
            chk("the score breakdown at the game end is the final score table", JSON3.write(fs.players[s].breakdown) == JSON3.write(fs.final[s]), "game $(i) $(s)")
        end
        push!(scores, "$(fs.final.you.total)-$(fs.final.net.total)")
        J = JSON3.read(read(joinpath(G.dir, "game.json"), String)); all_ = [JSON3.read(l) for l in eachline(joinpath(G.dir, "decisions.jsonl"))]
        dec = [d for d in all_ if !get(d, :undone, false)]; chk("undone lines are kept and marked", J.undos == length(unique(d.undo for d in all_ if get(d, :undone, false))) && [d.index for d in dec] == 0:length(dec) - 1, "game $(i)")
        chk("one leaf per kept decision", length(readdir(joinpath(G.dir, "leaves"))) == length(dec)); kept = 0; turn = (0, 0)
        chk("game.json has the final scores", J.over && J.final.you.total == fs.final.you.total && J.final.net.total == fs.final.net.total && J.winner == fs.game.winner && J.decisions == length(dec))
        chk("game.json has every switch", all(((k, v),) -> get(J.engine.env, Symbol(k), "") == v, WP_SWITCHES))
        R = GS(1); from_oracle!(R, C, 1, wp_deal(D.ids, Int(J.seed))); bf_set_order!(R, 1, Int(J.order.seat1), Int(J.order.seat2))
        rawI = reshape(reinterpret(Int16, read(joinpath(G.dir, "states_I.bin"))), NF, :); rawU = reshape(reinterpret(UInt64, read(joinpath(G.dir, "states_U.bin"))), NU, :)
        rowsok = size(rawI, 2) == length(dec) + 1
        chk("one last_net_turn per main action of the net", [t.n for t in G.nets] == [d.index for d in dec if d.phase == PH_NORMAL && d.seat == "net"], "game $(i)")
        for t in G.nets
            s = "game $(i) round $(t.round) turn $(t.turn)"; nnet .+= (1, !isempty(t.you_gained), t.round_ended)
            for (w, p, tx) in (("you_gained", G.you, t.you_gained), ("net_gained", opp(G.you), t.net_full))
                dv = wp_counts(t.post, p) .- wp_counts(t.pre, p); chk("$(w) equals the change of the counts in the net's turn", wp_textsum(D, t.pre, p, tx) == dv, "$(s): $(tx) $(dv)")
            end
            E = GS(1); E.I[1, :] .= view(rawI, :, t.last + 2)
            chk("a net turn starts and ends at the recorded states", view(t.pre.I, 1, :) == view(rawI, :, t.n + 1) && (t.round_ended ? all(p -> wp_counts(E, p)[[1:5; 7:17]] == wp_counts(t.post, p)[[1:5; 7:17]], 1:2) :
                view(t.post.I, 1, :) == view(E.I, 1, :)), s)
        end
        cont = Set(rand(rng, 0:length(dec) - 1, 10)); acts = [Int(d.chosen) for d in dec]
        for (m, d) in enumerate(dec)
            src[d.source] = get(src, d.source, 0) + 1
            (d.source == "net") && chk("net pick is the largest logit", d.logits[findfirst(==(d.chosen), d.legal)] == maximum(v for v in d.logits if v !== nothing))
            rowsok &= view(rawI, :, m) == view(R.I, 1, :) && view(rawU, :, m) == view(R.U, 1, :)
            L = GS(1); txt = read(joinpath(G.dir, "leaves", "$(d.index).leaf"), String)
            ok = try
                load_leaf!(L, C, 1, txt); a = digest(L, C, 1); b = digest(R, C, 1); dk = [k for k in keys(b) if !(k in STEPKEYS) && get(a, k, "") != b[k]]
                isempty(dk) || (length(get!(bad, "leaf round trip (digest)", String[])) < 5 && push!(bad["leaf round trip (digest)"], "game $(i) decision $(d.index) $(d.key): $(dk)"))
                isempty(dk)
            catch e
                push!(get!(bad, "leaf round trip (digest)", String[]), "game $(i) decision $(d.index) $(d.key): $(first(sprint(showerror, e), 200))"); false
            end
            haskey(tot, "leaf round trip (digest)") || push!(names_, "leaf round trip (digest)"); tot["leaf round trip (digest)"] = get(tot, "leaf round trip (digest)", 0) + 1
            nleaf += 1
            for j in 1:NF
                (L.I[1, j] != R.I[1, j] && !(F_DECK < j <= F_DECK + DECK_CAP) && j != F_DECK_HEAD) && (lost[j] = get(lost, j, 0) + 1)
            end
            if ok && d.index in cont
                ncont += 1
                for a in acts[m:end]; step!(L, C, 1, a); end
                da = digest(L, C, 1); db = digest(G.H, C, 1); same = all(k -> da[k] == db[k], ("s1", "s2", "p1_board", "p2_board", "rng_game", "game_over"))
                same || (badcont += 1)
            end
            x = wp_ctx(R, C)
            if x.kn in WP_NEWQ
                newseen[x.kn] = get(newseen, x.kn, 0) + 1
                chk("own words: $(x.kn)", wp_ownrow(x.kn, x.run) && (x.kn != "use_gain" || x.w.q != wp_words("use_gain", 0).q), "card $(x.run), other player asked $(x.foe): $(d.question)")
            end
            startswith(x.kn, "fan_") && (r = wp_row(x.kn, x.run); chk("fan packs: a question of the packs has a row of its own", r !== nothing && startswith(r[1].pattern, "^fan_"), "key $(x.kn), card $(x.run) $(get(D.name, x.run, "")): $(d.question)"))
            for t in d.texts
                (!isempty(x.kn) && String(t) in WP_BARE) && (bk = "$(x.kn) card $(x.run) \"$(t)\""; bare[bk] = get(bare, bk, 0) + 1)
            end
            T = wp_temp(R, C); hc = [gi(R, 1, iHAND(x.who, a - A_HAND + 1)) for a in d.legal if A_HAND <= a < A_BOARD && a - A_HAND < gi(R, 1, iHLEN(x.who))]
            isempty(T[2]) && isempty(T[3]) || note!("stops with temporary cards, $(get(D.name, x.run, "no power asks"))")
            any(in(vcat(T[2], T[3])), hc) && note!("TEMPORARY CARD OFFERED by $(get(D.name, x.run, "no power"))" * (x.run in WP_KEEP ? " (its own choice)" : " (ANOTHER POWER)"))
            tn = (gi(R, 1, F_CUR), gi(R, 1, F_ROUND) * 100 + gi(R, 1, F_TURN)); tn == turn || (kept = 0; turn = tn)
            (kept != 0 && kept in hc) && note!("card kept by Great Crested Grebe / Storm Petrel offered later in the same turn")
            (gi(R, 1, iPDISC(x.who)) > 0 && !isempty(hc) && x.kn != "end_turn_discard") && note!("hand cards offered while a \"discard 1 at the end of your turn\" is open")
            (x.kn == "keep_card" && x.run in (134, 254)) && (kept = wp_nth(wp_plist(R, T_LCARD), Int(d.chosen) - A_NUMERIC + 1))
            open_ = [q for q in 1:4 if !wp_scored(R, q)]
            step!(R, C, 1, Int(d.chosen))
            for q in open_
                wp_scored(R, q) || continue
                gid = gi(R, 1, iGOAL(q)); gsd = gi(R, 1, iGSIDE(q)); gj = J.goal_counts[q]
                swift = FANPACKS && any(gi(R, 1, iBCARD(p, k)) == 498 for p in 1:2 for k in 1:gi(R, 1, iNB(p)))
                gn = gid == 2 && gsd == 2 && swift && gj !== nothing ? [Int(gj.you), Int(gj.net)] : [gid == 2 && gsd == 2 ? count(e -> e.round == q && e.player == p && e.phase == PH_NORMAL && e.chosen == A_PLAY_BIRD, dec) : evaluate_goal(R, C, 1, p, gid, gsd) for p in (G.you, opp(G.you))]
                chk("game.json goal_counts = the counts at the scoring step", gj !== nothing && [gj.you, gj.net] == gn, "game $(i) round $(q) goal $(gid)/$(gsd): $(gj) $(gn)")
                chk("goal points follow from the counts at scoring", [gi(R, 1, iGP(p, q)) for p in (G.you, opp(G.you))] == [wp_goalpts(gn[1], gn[2], q), wp_goalpts(gn[2], gn[1], q)], "game $(i) round $(q) goal $(gid)/$(gsd): $(gn)")
            end
        end
        chk("record replays to the identical final state", digest(R, C, 1) == digest(G.H, C, 1) && R.I == G.H.I && R.U == G.H.U, "game $(i)")
        chk("raw state rows equal the replay at every decision", rowsok && view(rawI, :, size(rawI, 2)) == view(R.I, 1, :), "game $(i)")
    end
    for (file, p) in WP_LEARN
        isfile(joinpath(@__DIR__, file)) || (println("LEARNING TOOLS $(file): not there"); continue)
        f = Symbol(p, "_selftest"); found = isdefined(@__MODULE__, f) ? (try; getfield(@__MODULE__, f)(V); catch e; [first(sprint(showerror, e, catch_backtrace()), 900)]; end) : ["not loaded, or no $(f)"]
        chk("learning tools: $(file)", isempty(found), join(found, "; "))
    end
    chk("every question and numbered answer met has words (key and card)", isempty(WP_UNWORDED), join(("$(k) x $(v)" for (k, v) in WP_UNWORDED), "; "))
    chk("no answer met is a bare Decline / Yes / No (key and card)", isempty(bare), join(keys(bare), "; "))
    println("\nSELFTEST games=$(N) person_decisions=$(npick) sources=$(src) scores(you-net)=$(join(scores, ' '))")
    @printf("SELFTEST time %.0f s; net decisions %d, mean %.1f ms; longest answer to a click %.2f s; engine NOTE lines %d\n", time() - t0, Int(V.stat[1]), 1000 * V.stat[2] / max(1, V.stat[1]), maxt, Int(V.stat[3]))
    println("UNDO done in play: $(nundo); refused at stops: ", join(("$(k)=$(v)" for (k, v) in sort!(collect(nblock); by = last, rev = true)), ", "))
    println("GOALS scored goals whose live count had moved on, over all stops: $(nmoved)")
    println("NET TURNS checked: $(nnet[1]); you gained or lost something in $(nnet[2]); the round ended with $(nnet[3])")
    println("TEMPORARY cards, decisions of both seats; bonus card options of the person:"); foreach(((k, v),) -> println("     $(v) x ", k), sort!(collect(offer)))
    fail = 0
    for k in names_
        b = get(bad, k, String[]); fail += !isempty(b)
        println(isempty(b) ? "PASS " : "FAIL ", k, ": ", tot[k] - length(b), " of ", tot[k]); foreach(s -> println("     ", first(s, 1200)), b[1:min(end, 5)])
    end
    println("LEAF columns that differ after load_leaf! (deck position aside), of $(nleaf) leaves: ")
    fam = Dict{String, Int}()
    for (j, n) in lost
        f = replace(wp_colname(j), r"\+\d+$" => ""); fam[f] = max(get(fam, f, 0), n)
    end
    println("     ", join(("$(k)=$(v)" for (k, v) in sort!(collect(fam); by = last, rev = true)), " "))
    println("LEAF played on to the end with the recorded actions: $(ncont - badcont) of $(ncont) reach the same result")
    println("KEYS seen: ", join(("$(k)=$(v)" for (k, v) in sort!(collect(keysseen); by = last, rev = true)), " "))
    for (k, v) in sort!(collect(sample); by = string ∘ first)
        println("WORDS ", k[1], " [", k[2], "]: ", first(v, 420))
    end
    println("NEW QUESTIONS seen (both seats): ", isempty(newseen) ? "none" : join(("$(k)=$(newseen[k])" for k in WP_NEWQ if haskey(newseen, k)), " "))
    println("NEW QUESTIONS never seen: ", all(k -> haskey(newseen, k), WP_NEWQ) ? "none" : join((k for k in WP_NEWQ if !haskey(newseen, k)), " "))
    println("ANSWERS with a bare Decline / Yes / No: ", isempty(bare) ? "none" : bare)
    met = copy(WP_UNWORDED); println("UNWORDED in play: ", isempty(met) ? "none" : met)
    empty!(WP_UNWORDED)
    for t in (KEYS_SHARED, KEYS_BASE, KEYS_EUR, KEYS_OCE, KEYS_ASIA), k in t
        (startswith(k, "_") || (startswith(k, "fan_") && any(r -> occursin(r[1], k), WP_WORDS))) || wp_words(k, 0)
    end
    println("UNWORDED power keys (no row in WP_WORDS): ", isempty(WP_UNWORDED) ? "none" : join(sort!(collect(keys(WP_UNWORDED))), ' '))
    println("hidden-information inputs: ", HIDDEN_INFO, "; net ", V.net, " order ", V.netorder, " light ", V.light)
    println(fail == 0 ? "SELFTEST PASS" : "SELFTEST FAIL ($(fail) checks)")
    return fail == 0
end
const STEPKEYS = Set(["harness_reshuffle", "engine_reshuffle", "events"])

for (file, _) in WP_LEARN
    isfile(joinpath(@__DIR__, file)) || continue
    try; include(joinpath(@__DIR__, file)); catch e; aplog("learning file $(file) did not load: ", first(sprint(showerror, e), 600)); end
end

function wp_main(args)
    o = Dict("--net" => "attn:" * WP_CKPT, "--port" => "9390", "--games" => WP_GAMES, "--selftest" => "0", "--from" => "1")
    isodd(length(args)) && error("arguments come in pairs: --name value")
    for i in 1:2:length(args)
        haskey(o, args[i]) || error("unknown argument $(args[i])"); o[args[i]] = args[i + 1]
    end
    println("SWITCHES ", join(("$(k)=$(v)" for (k, v) in WP_SWITCHES), " "))
    aplog("code loaded"); V = wp_setup(o); aplog("set up"); n = parse(Int, o["--selftest"])
    n > 0 && exit(wp_selftest(V, n, parse(Int, o["--from"])) ? 0 : 1)
    S = GS(1); from_oracle!(S, V.X.C, 1, wp_deal(V.D.ids, 1)); bf_set_order!(S, 1, V.netorder, V.netorder)
    t = @elapsed ap_pick_state(V.X, S, legal_list(S, V.X.C, 1); dump = true)
    port = parse(Int, o["--port"]); server = listen(ip"127.0.0.1", port)
    aplog(@sprintf("net %s, order %d, hidden information %s, %s (warm-up %.0f s)", V.net, V.netorder, HIDDEN_INFO, CUDA.name(CUDA.device()), t))
    println("READY http://localhost:$(port)"); flush(stdout)
    wp_loop(V, server)
end

abspath(PROGRAM_FILE) == (@__FILE__) && wp_main(ARGS)
