const WPOS_FOODS = Dict("invertebrate" => 1, "invertebrates" => 1, "invert" => 1, "worm" => 1, "bug" => 1, "insect" => 1, "seed" => 2, "seeds" => 2, "wheat" => 2,
    "grain" => 2, "fish" => 3, "fruit" => 4, "fruits" => 4, "berry" => 4, "berries" => 4, "cherry" => 4, "rodent" => 5, "rodents" => 5, "mouse" => 5, "rat" => 5,
    "nectar" => 6, "flower" => 6)
const WPOS_HABS = Dict("forest" => 1, "f" => 1, "grassland" => 2, "g" => 2, "wetland" => 3, "w" => 3)
const WPOS_CUBES = merge(WPOS_HABS, Dict("playbird" => 4, "playabird" => 4, "play" => 4))
const WPOS_SEATS = Dict("you" => :you, "human" => :you, "me" => :you, "net" => :net, "engine" => :net, "ai" => :net, "bot" => :net)
const WPOS_OWNER = (you = "your", net = "the net's")
const WPOS_ROAMS = (348, 350, 372)
const WPOS_BIRDS = (0, 3, 6, 9, 12)

wpos_norm(s) = replace(lowercase(Base.Unicode.normalize(string(s); stripmark = true)), r"[^a-z0-9]" => "")
wpos_blank(x) = x === nothing || (x isa AbstractString && isempty(strip(x)))
wpos_blocks(P) = any(s -> !startswith(s, "note: "), P)

function wpos_dist(a, b)
    x = collect(a); y = collect(b); prev = collect(0:length(y)); cur = similar(prev)
    for i in eachindex(x)
        cur[1] = i
        for j in eachindex(y); cur[j + 1] = min(prev[j + 1] + 1, cur[j] + 1, prev[j] + (x[i] == y[j] ? 0 : 1)); end
        prev, cur = cur, prev
    end
    return prev[end]
end
function wpos_near(names, x)
    k = wpos_norm(x); v = [((!isempty(k) && occursin(k, wpos_norm(n))) ? 0 : wpos_dist(k, wpos_norm(n)), String(n)) for n in names]
    return join((n for (_, n) in first(sort!(v), 3)), ", ")
end

function wpos_plain(form)
    form isa Union{AbstractDict, NamedTuple} || wp_bad("the form must be a JSON object")
    F = copy(JSON3.read(wp_json(form)))
    for (old, new) in ((:human, :you), (:engine, :net))
        (haskey(F, old) && !haskey(F, new)) && (F[new] = F[old])
    end
    return F
end

function wpos_int(X, x, what; lo = 0, hi = 999, default = 0)
    wpos_blank(x) && return default
    v = x isa Integer ? Int(x) : (x isa AbstractFloat && isinteger(x) && abs(x) < 1e15) ? Int(x) : x isa AbstractString ? tryparse(Int, strip(x)) : nothing
    (v !== nothing && lo <= v <= hi) && return v
    X.bad!("$(what): \"$(x)\" is not a whole number from $(lo) to $(hi)")
    return default
end
function wpos_counts(X, d, what, names)
    v = zeros(Int, maximum(values(names)))
    d === nothing && return v
    d isa AbstractDict || (X.bad!("$(what): give names with numbers"); return v)
    for (k, x) in d
        i = get(names, wpos_norm(k), 0)
        i == 0 ? X.bad!("$(what): unknown name \"$(k)\"") : (v[i] = wpos_int(X, x, "$(what), $(k)"))
    end
    return v
end
function wpos_list(X, d, k, what)
    v = get(d, k, nothing); v === nothing && return nothing
    v isa AbstractVector || (X.bad!("$(what): must be a list"); return nothing)
    return Any[x for x in v if !wpos_blank(x)]
end
function wpos_id(X, x, kind, what)
    tab = kind === :bird ? X.D.name : X.D.bonus; names = kind === :bird ? X.bird : X.bonus
    i = x isa Integer ? Int(x) : x isa AbstractString ? something(tryparse(Int, strip(x)), get(names, wpos_norm(x), 0)) : 0
    haskey(tab, i) && return i
    X.bad!("$(what): there is no $(kind === :bird ? "bird" : "bonus card") \"$(x)\"" * (x isa AbstractString ? ". Nearest names: $(wpos_near(values(tab), x))" : ""))
    return 0
end
function wpos_claim!(X, seen, name, i, place)
    haskey(seen, i) ? X.bad!("$(name[i]) is there twice: $(seen[i]) and $(place)") : (seen[i] = place)
    return i
end
function wpos_cards(X, d, k, kind, place)
    v = wpos_list(X, d, k, place); v === nothing && return nothing
    ids = Int[i for i in (wpos_id(X, x, kind, place) for x in v) if i != 0]
    foreach(i -> kind === :bird ? wpos_claim!(X, X.seen, X.D.name, i, place) : wpos_claim!(X, X.bseen, X.D.bonus, i, place), ids)
    return ids
end
function wpos_goal(X, x, r)
    s = wpos_blank(x) ? "" : string(x); m = match(r"^\s*(\d{1,2})\s*([ABab])\b", s)
    if m !== nothing
        g = (parse(Int, m[1]), uppercase(m[2]) == "A" ? 1 : 2); haskey(X.D.goal, g) && return g
    end
    for (g, n) in X.D.goal
        wpos_norm(n) == wpos_norm(s) && return g
    end
    X.bad!(isempty(s) ? "goals: the goal of round $(r) is missing" : "goals: there is no goal \"$(s)\". Use a code (9A) or a name. Nearest names: $(wpos_near(values(X.D.goal), s))")
    return nothing
end
function wpos_die(X, x)
    fs = Set(get(WPOS_FOODS, p, 0) for p in split(lowercase(string(x)), r"[^a-z]+"; keepempty = false) if p != "or")
    for (i, f) in enumerate(WP_FACE)
        Set(WPOS_FOODS[p] for p in split(f, '/')) == fs && return i
    end
    X.bad!("feeder: there is no die \"$(x)\". Use: $(join(WP_FACE, ", "))")
    return 1
end
function wpos_seat(X, x, what)
    s = get(WPOS_SEATS, wpos_norm(x), nothing); s === nothing && X.bad!("$(what): \"$(x)\" is not \"you\" or \"net\"")
    return s
end

function wpos_side(X, f, w::Symbol)
    C = X.C; D = X.D; own = WPOS_OWNER[w]
    f isa AbstractDict || (X.bad!("$(own) side is missing"); f = Dict{Symbol, Any}())
    g(k) = get(f, k, nothing); raw = NamedTuple[]
    for b in something(wpos_list(X, f, :board, "$(own) board"), Any[])
        b isa AbstractDict || (X.bad!("$(own) board: each bird must be an object"); continue)
        wpos_blank(get(b, :bird, nothing)) && continue
        c = wpos_id(X, b[:bird], :bird, "$(own) board"); c == 0 && continue
        wpos_claim!(X, X.seen, D.name, c, "$(own) board"); s = "$(own) board, $(D.name[c])"
        h = get(WPOS_HABS, wpos_norm(something(get(b, :habitat, nothing), "")), 0)
        h == 0 && (X.bad!("$(s): the habitat must be forest, grassland or wetland"); continue)
        wpos_blank(get(b, :column, nothing)) && (X.bad!("$(s): the column is missing"); continue)
        col = wpos_int(X, b[:column], "$(s), column"; lo = 1, hi = 5); col == 0 && continue
        a = get(b, :history, nothing); a isa AbstractDict || (a = Dict{Symbol, Any}())
        push!(raw, (c = c, s = s, h = h, col = col, eggs = wpos_int(X, get(b, :eggs, nothing), "$(s), eggs"), cached = wpos_counts(X, get(b, :cached, nothing), "$(s), cached food", WPOS_FOODS),
            tucked = wpos_int(X, get(b, :tucked, nothing), "$(s), tucked cards"), side = get(b, :sideways, nothing), dbl = get(b, :double_goal, false) === true,
            pink = get(b, :pink_used, false) === true, hist = [wpos_int(X, get(a, k, nothing), "$(s), history"; hi = 9999) for k in (:activated, :food, :eggs, :cards, :points)]))
    end
    birds = [merge(b, (side = b.side isa Bool ? Int(b.side) : any(o -> o.h == b.h && o.col == b.col + 1, raw) ? 0 : side_at(C, b.c, b.col - 1),)) for b in raw]
    koel = any(b -> b.c in (359, 440), birds)
    for b in birds
        if !has_hab(C, b.c, b.h)
            t = "$(b.s): it cannot live in the $(WP_HAB[b.h])"; b.c in WPOS_ROAMS ? X.note!(t, " (possible only when it copied a bird that moves)") : X.bad!(t)
        end
        lim = cv(C, b.c, C_EGGLIM); t = "$(b.s): $(b.eggs) eggs, the limit is $(lim)"
        b.eggs > lim && (koel && lim > 0 && b.eggs <= lim + 3 ? X.note!(t, " (possible through Asian Koel or Violet Cuckoo)") : X.bad!(t))
        (b.side == 1 && cv(C, b.c, C_SIDE) != 1 && !is_on_top_id(b.c) && !is_cassowary(b.c)) && X.bad!("$(b.s): this bird cannot lie sideways")
    end
    for h in 1:3
        row = [b for b in birds if b.h == h]; cover = sort!(reduce(vcat, [b.side == 1 ? [b.col, b.col + 1] : [b.col] for b in row]; init = Int[]))
        length(cover) > 5 ? X.bad!("$(own) $(WP_HAB[h]): more than 5 places are used (a sideways bird uses 2)") :
            cover == 1:length(cover) || X.bad!("$(own) $(WP_HAB[h]): the birds must fill columns 1, 2, 3 ... with no gap and no overlap; used now: $(join(cover, ", "))")
    end
    hand = wpos_cards(X, f, :hand, :bird, "$(own) hand"); hn = wpos_int(X, g(:hand_size), "$(own) hand size"; hi = 40, default = nothing)
    (hand === nothing && hn === nothing) && X.bad!("$(own) hand: give the cards or the number of cards")
    hand = something(hand, Int[]); hn = something(hn, length(hand))
    hn < length(hand) && (X.bad!("$(own) hand: $(length(hand)) cards are named, but the hand size is $(hn)"); hn = length(hand))
    known = Int[i for i in (wpos_id(X, x, :bird, "$(own) known hand cards") for x in something(wpos_list(X, f, :hand_known, "$(own) known hand cards"), Any[])) if i != 0]
    foreach(i -> i in hand || X.bad!("$(own) known hand cards: $(D.name[i]) is not in the hand"), known)
    bon = wpos_cards(X, f, :bonus_cards, :bonus, "$(own) bonus cards"); bn = wpos_int(X, g(:bonus_count), "$(own) number of bonus cards"; hi = BON_CAP, default = nothing)
    named = bon !== nothing && (bn === nothing || bn == length(bon))
    (bon === nothing && bn === nothing) && (X.note!("$(own) bonus cards are not given: 1 is dealt at random"); bn = 1)
    bon = something(bon, Int[]); bn = something(bn, length(bon))
    bn < length(bon) && (X.bad!("$(own) bonus cards: $(length(bon)) are named, but the number is $(bn)"); bn = length(bon))
    gp = Int[wpos_int(X, x, "$(own) goal points"; hi = 7) for x in something(wpos_list(X, f, :goal_points, "$(own) goal points"), Any[])]
    return (birds = birds, food = wpos_counts(X, g(:food), "$(own) food", WPOS_FOODS), nect = wpos_counts(X, g(:nectar_spent), "$(own) spent nectar", WPOS_HABS), gp = gp,
            rows = g(:cubes) === nothing ? nothing : wpos_counts(X, g(:cubes), "$(own) cubes", WPOS_CUBES), left = wpos_int(X, g(:cubes_left), "$(own) cubes left"; default = nothing),
            hand = hand, hand_n = hn, known = known, bonus = bon, bonus_n = bn, named = named, carry = g(:predator_carry) === true, score = wpos_int(X, g(:score), "$(own) score"; default = nothing))
end

function wpos_dealt(X, rng, mode, r, used, T, goals, gpy)
    foods(n) = merge(Dict(WP_FOOD[f] => 1 for f in shuffle(rng, collect(1:5))[1:n]), Dict("nectar" => 1))
    if mode == "empty"
        k = rand(rng, 1:5)
        return Dict{Symbol, Any}(:board => [], :hand_size => k, :bonus_count => 1, :food => foods(5 - k), :goal_points => zeros(Int, r - 1))
    end
    n = WPOS_BIRDS[r] + round(Int, (WPOS_BIRDS[r + 1] - WPOS_BIRDS[r]) * used / T); cnt = [0, 0, 0]; board = Any[]
    for c in shuffle(rng, [c for c in X.D.ids if !haskey(X.seen, c)])
        length(board) >= n && break
        hs = [h for h in 1:3 if has_hab(X.C, c, h) && cnt[h] < 5]; isempty(hs) && continue
        h = rand(rng, hs); cnt[h] += 1
        push!(board, Dict{Symbol, Any}(:bird => c, :habitat => WP_HAB[h], :column => cnt[h], :eggs => min(1, cv(X.C, c, C_EGGLIM)), :sideways => false))
    end
    gp = [goals[q] == (1, 2) || q > length(gpy) ? 0 : gpy[q] == q + 3 ? q : gpy[q] == q + 1 ? q + 1 : q + 3 for q in 1:r - 1]
    return Dict{Symbol, Any}(:board => board, :hand_size => 3, :bonus_count => 1, :food => foods(3), :goal_points => gp)
end

function wpos_saved(V, id, n)
    isdefined(@__MODULE__, :wl_load_state) || wp_bad("saved games cannot be opened: web_learn.jl is not loaded")
    for m in n:-1:0
        H = wl_load_state(V, id, m)
        (gi(H, 1, F_PHASE) == PH_NORMAL && gi(H, 1, F_OVER) == 0) && return (H, m)
    end
    wp_bad("decision $(n) of $(id) is in the setup: choose a decision after it")
end
wpos_person(V, id) = Int(wl_header(V, id).seats.you)

function wpos_copied(V, X, other, r)
    id = get(other, :id, nothing); n = wpos_int(X, get(other, :decision, nothing), "copied side, decision"; hi = 99_999, default = nothing)
    (id isa AbstractString && n !== nothing) || (X.bad!("copied side: give the id of a saved game and the decision"); return nothing)
    s = wpos_seat(X, something(get(other, :seat, nothing), "net"), "copied side, seat"); s === nothing && return nothing
    H, m = try; wpos_saved(V, String(id), n); catch e; e isa WPBad || rethrow(); X.bad!("copied side: ", e.msg); return nothing; end
    y = wpos_person(V, id); b = copy(JSON3.read(wp_json(wpos_block(H, V.X.C, V.D, s === :you ? y : opp(y)))))
    m == n || X.note!("copied side: taken from decision $(m), the start of that turn")
    for (k, names, seen) in ((:hand, X.bird, X.seen), (:bonus_cards, X.bonus, X.bseen))
        gone = [x for x in b[k] if haskey(seen, names[wpos_norm(x)])]; isempty(gone) && continue
        b[k == :hand ? :hand_size : :bonus_count] = length(b[k]); b[k] = Any[x for x in b[k] if !(x in gone)]
        X.note!("copied side: ", join(gone, ", "), " is named elsewhere in the form; a random card takes its place")
        k == :hand && (b[:hand_known] = Any[x for x in b[:hand_known] if !(x in gone)])
    end
    q = gi(H, 1, F_ROUND); q == r || X.note!("copied side: it is from round $(q), the form is round $(r)")
    b[:goal_points] = Any[i < q ? b[:goal_points][i] : 0 for i in 1:r - 1]
    return b
end

function wpos_base(V, seed)
    H = GS(1); C = V.X.C; from_oracle!(H, C, 1, wp_deal(V.D.ids, seed))
    for _ in 1:20
        gi(H, 1, F_PHASE) == PH_SETUP || break
        step!(H, C, 1, legal_list(H, C, 1)[1])
    end
    gi(H, 1, F_PHASE) == PH_NORMAL || error("the setup of the base position did not end (phase $(gi(H, 1, F_PHASE)))")
    return H
end

function wpos_you(form)
    F = wpos_plain(form); r = get(F, :round, 1); r = r isa AbstractString ? parse(Int, r) : Int(r)
    s = isodd(r) ? 1 : 2; f = get(F, :first_player, nothing)
    return get(WPOS_SEATS, wpos_norm(something(f, "you")), :you) === :you ? s : opp(s)
end

function wpos_build(V, form)
    C = V.X.C; D = V.D; P = String[]; F = wpos_plain(form)
    X = (C = C, D = D, bird = Dict(wpos_norm(n) => i for (i, n) in D.name), bonus = Dict(wpos_norm(n) => i for (i, n) in D.bonus), seen = Dict{Int, String}(),
         bseen = Dict{Int, String}(), bad! = (s...) -> push!(P, string(s...)), note! = (s...) -> push!(P, "note: " * string(s...)))
    dec = wpos_norm(something(get(F, :decision, nothing), "main_action"))
    dec in ("mainaction", "main", "turn") || X.bad!("decision \"$(F[:decision])\": only the start of a main turn can be loaded (main_action)")
    seed = wpos_int(X, get(F, :seed, nothing), "seed"; hi = 10^15, default = 1); rng = MersenneTwister(hash((seed, :position)))
    r = wpos_int(X, get(F, :round, nothing), "round"; lo = 1, hi = 4, default = 0)
    r == 0 && (wpos_blank(get(F, :round, nothing)) && X.bad!("the round is missing"); r = 1)
    gl = something(wpos_list(X, F, :goals, "goals"), Any[]); length(gl) == 4 || X.bad!("goals: give the 4 goals in round order ($(length(gl)) given)")
    goals = Any[wpos_goal(X, x, i) for (i, x) in enumerate(gl)]
    for i in eachindex(goals), j in 1:i - 1
        (goals[i] !== nothing && goals[j] !== nothing && goals[i][1] == goals[j][1]) && X.bad!("goals: tile $(goals[i][1]) is there twice (rounds $(j) and $(i)); the sides A and B are one tile")
    end
    length(goals) < 4 && append!(goals, fill(nothing, 4 - length(goals)))
    nogoal = count(==((1, 2)), goals[1:r - 1]); T = turns_in_round(r) + nogoal
    fd = get(F, :feeder, nothing); fd isa AbstractDict || (fd = Dict{Symbol, Any}())
    din = Int[wpos_die(X, x) for x in something(wpos_list(X, fd, :in, "feeder"), Any[])]; o = get(fd, :out, nothing)
    dout = o isa AbstractVector ? Int[wpos_die(X, x) for x in o if !wpos_blank(x)] : fill(1, wpos_int(X, o, "feeder, dice outside"; hi = 5, default = max(0, 5 - length(din))))
    if isempty(din)
        length(dout) == 5 || X.bad!("feeder: no die inside and $(length(dout)) outside; together they must be 5")
        X.note!("feeder: no die is inside, so all 5 are rolled"); din = rand(rng, 1:6, 5); dout = Int[]
    elseif length(din) + length(dout) != 5
        X.bad!("feeder: $(length(din)) dice inside and $(length(dout)) outside; together they must be 5")
    end
    tl = get(F, :tray, nothing); tl isa AbstractVector || (tl = Any[]); length(tl) <= 3 || X.bad!("tray: $(length(tl)) cards; the tray has 3 places")
    tray = Int[i <= length(tl) && !wpos_blank(tl[i]) ? wpos_id(X, tl[i], :bird, "tray") : 0 for i in 1:3]
    foreach(c -> c == 0 || wpos_claim!(X, X.seen, D.name, c, "the tray"), tray)
    disc = something(wpos_cards(X, F, :known_discards, :bird, "the discard pile"), Int[]); bdisc = something(wpos_cards(X, F, :known_bonus_discards, :bonus, "the discarded bonus cards"), Int[])
    other = get(F, :other, nothing); other isa AbstractDict || (other = Dict{Symbol, Any}())
    mode = lowercase(string(something(get(other, :mode, nothing), "entered")))
    mode in ("entered", "empty", "copy", "random") || (X.bad!("other side: \"$(mode)\" is not entered, empty, copy or random"); mode = "empty")
    Y = wpos_side(X, get(F, :you, nothing), :you); N = nothing
    if mode == "entered"
        N = wpos_side(X, get(F, :net, nothing), :net)
    elseif mode == "copy"
        b = wpos_copied(V, X, other, r); b === nothing || (N = wpos_side(X, b, :net))
    end
    function used(S, w)
        S === nothing && return nothing
        S.rows === nothing && return S.left === nothing ? nothing : T - S.left
        (S.left !== nothing && sum(S.rows) + S.left != T) && X.bad!("$(WPOS_OWNER[w]) cubes: $(sum(S.rows)) placed and $(S.left) left, but round $(r) has $(T) turns" * (nogoal > 0 ? " (with $(nogoal) more for No Goal)" : ""))
        return sum(S.rows)
    end
    uy = used(Y, :you); un = mode == "entered" ? used(N, :net) : nothing
    fp = get(F, :first_player, nothing); fp = wpos_blank(fp) ? (X.note!("first player not given: you"); :you) : something(wpos_seat(X, fp, "first player"), :you)
    mv = get(F, :to_move, nothing)
    mv = !wpos_blank(mv) ? something(wpos_seat(X, mv, "player to move"), :you) : (uy === nothing || un === nothing) ? :you : uy == un ? fp : uy < un ? :you : :net
    um, uo = mv === :you ? (uy, un) : (un, uy); t = wpos_int(X, get(F, :turn, nothing), "turn"; default = nothing)
    t === nothing && (t = um !== nothing ? um + 1 : uo !== nothing ? (mv === fp ? uo + 1 : uo) : nothing)
    if t === nothing
        X.bad!("give the turn, or the cubes that are placed"); t = 1
    elseif !(1 <= t <= T)
        X.bad!("turn $(t) is out of range: round $(r) has turns 1 to $(T)"); t = clamp(t, 1, T)
    else
        for (w, u) in ((:you, uy), (:net, un))
            e = w === mv ? t - 1 : t - 1 + (mv !== fp)
            (u === nothing || u == e) || X.bad!("$(WPOS_OWNER[w]) cubes: $(u) are placed, but it must be $(e) (turn $(t), $(fp) first, $(mv) to move)")
        end
    end
    want = Dict(w => (w === mv ? t - 1 : t - 1 + (mv !== fp)) for w in (:you, :net))
    mode in ("empty", "random") && (N = wpos_side(X, wpos_dealt(X, rng, mode, r, want[:net], T, goals, Y.gp), :net))
    (length(Y.gp) == r - 1 && (N === nothing || length(N.gp) == r - 1)) || X.bad!("goal points: give one number per finished round for each side ($(r - 1) in round $(r))")
    wpos_blocks(P) && return (nothing, P)
    for q in 1:r - 1
        ok = goals[q] == (1, 2) ? ((0, 0),) : ((q + 3, q), (q, q + 3), (q + 3, 0), (0, q + 3), (q + 1, q + 1), (0, 0))
        (mode != "entered" || (Y.gp[q], N.gp[q]) in ok) || X.note!("goal points of round $(q): $(Y.gp[q]) and $(N.gp[q]) cannot come from one goal")
    end
    pool = shuffle(rng, [c for c in D.ids if !haskey(X.seen, c)]); bpool = shuffle(rng, [b for b in sort!(collect(keys(D.bonus))) if !haskey(X.bseen, b)])
    dn = wpos_int(X, get(F, :discard_count, nothing), "discard count"; default = length(disc)); gaps = count(==(0), tray)
    dn < length(disc) && X.bad!("discard count: $(length(disc)) discarded cards are named, but the count is $(dn)")
    free = length(pool) - gaps - (Y.hand_n - length(Y.hand)) - (N.hand_n - length(N.hand)) - max(0, dn - length(disc))
    bfree = length(bpool) - (Y.bonus_n - length(Y.bonus)) - (N.bonus_n - length(N.bonus))
    deckn = wpos_int(X, get(F, :deck_count, nothing), "deck count"; default = max(0, free - sum(b.tucked for S in (Y, N) for b in S.birds; init = 0)))
    (free >= 0 && deckn <= free) || X.bad!("deck count: $(deckn) cards in the deck, but only $(max(0, free)) cards are not placed elsewhere")
    bfree >= 0 || X.bad!("bonus cards: more are asked for than exist")
    wpos_blocks(P) && return (nothing, P)
    gaps > 0 && X.note!("tray: $(gaps) empty place$(gaps == 1 ? "" : "s") filled at random (the tray is full at the start of a turn)")
    deal!(v, n) = splice!(v, 1:n)
    tray = [c == 0 ? popfirst!(pool) : c for c in tray]
    hand = Dict(w => vcat(S.hand, deal!(pool, S.hand_n - length(S.hand))) for (w, S) in (:you => Y, :net => N))
    append!(disc, deal!(pool, dn - length(disc))); deck = pool[1:deckn]
    bon = Dict(w => vcat(S.bonus, deal!(bpool, S.bonus_n - length(S.bonus))) for (w, S) in (:you => Y, :net => N))

    H = wpos_base(V, seed); set(f, v) = si!(H, 1, f, v); sf = isodd(r) ? 1 : 2; you = fp === :you ? sf : opp(sf)
    for (a, n) in ((F_HAND, 2HAND_CAP), (F_BON, 2BON_CAP), (F_DECK, DECK_CAP), (F_DISC, DECK_CAP), (F_BDECKA, BDECK_CAP), (F_BDISC, BDECK_CAP), (F_DICE, 5), (F_DOUT, 5)), j in 1:n
        set(a + j, 0)
    end
    put(a, nf, v) = (foreach(((j, x),) -> set(a + j, x), enumerate(v)); set(nf, length(v)))
    put(F_DECK, F_DECK_N, deck); set(F_DECK_HEAD, 1); put(F_DISC, F_DISC_N, disc); put(F_BDECKA, F_BDECK_N, bpool); put(F_BDISC, F_BDISC_N, bdisc)
    put(F_DICE, F_DICE_N, din); put(F_DOUT, F_DOUT_N, dout); foreach(i -> set(iTRAY(i), tray[i]), 1:3)
    for q in 1:4; set(iGOAL(q), goals[q][1]); set(iGSIDE(q), goals[q][2]); end
    for (w, S, p) in ((:you, Y, you), (:net, N, opp(you)))
        put(iHAND(p, 0), iHLEN(p), hand[w]); put(iBON(p, 0), iBONLEN(p), bon[w]); foreach(c -> hk_set!(H, 1, c), S.known)
        foreach(f -> set(iFOOD(p, f), S.food[f]), 1:6); foreach(h -> set(iNECT(p, h), S.nect[h]), 1:3); foreach(q -> set(iGP(p, q), q < r ? S.gp[q] : 0), 1:4)
        rows = S.rows
        if rows === nothing || (mode == "copy" && w === :net && sum(rows) != want[w])
            rows = [want[w], 0, 0, 0]; want[w] > 0 && X.note!("$(WPOS_OWNER[w]) cubes: the places are not given, so all $(want[w]) are counted as \"gain food\"")
        end
        set(iCUBES(p), T - want[w]); foreach(h -> set(iCBH(p, h), rows[h]), 1:3)
        set(iAU(p), Int(rows[4] > 0) + 2Int(rows[1] > 0) + 4Int(rows[2] > 0) + 8Int(rows[3] > 0))
        set(iNB(p), 0); m = 0
        for b in S.birds
            k = as_board_push!(H, 1, p, b.c, b.h, b.col - 1, b.eggs, b.tucked, b.cached..., b.hist[1], Int(b.dbl), b.side)
            by_set!(H, 1, p, k, b.hist[2], b.hist[3], b.hist[4], b.hist[5]); b.pink && (m |= 1 << (k - 1))
        end
        set(iPINKUSED(p), m); set(iPDISC(p), 0)
    end
    set(F_ROUND, r); set(F_TURN, t); set(F_NOGOAL, nogoal); set(F_FIRST, sf); set(F_CUR, mv === :you ? you : opp(you)); begin_turn_tracking!(H, 1)
    bf_set_order!(H, 1, (p == you ? 1 : V.netorder for p in 1:2)...)
    set(F_PRED_CARRY, sum(S.carry ? 1 << (p - 1) : 0 for (S, p) in ((Y, you), (N, opp(you)))))
    maybe_reshuffle_deck!(H, 1)
    gi(H, 1, F_ERR) == 0 || X.bad!("the engine reports error $(gi(H, 1, F_ERR)) for this position")
    isempty(legal_list(H, C, 1)) && X.bad!("the player to move has no legal action in this position")
    for (w, S, p) in ((:you, Y, you), (:net, N, opp(you)))
        S.score === nothing && continue
        d = wp_breakdown(H, C, p, !S.named); d.total == S.score && continue
        X.note!("$(WPOS_OWNER[w]) score: the form says $(S.score), the engine counts $(d.total)" * (S.named ? "" : " without the bonus cards") * " (" * join(("$(k) $(d[k])" for k in keys(d) if k !== :total && d[k] !== nothing), ", ") * ")")
    end
    return (wpos_blocks(P) ? nothing : H, P)
end

function wpos_block(H, C, D, p)
    byhab(f) = (forest = f(1), grassland = f(2), wetland = f(3)); hd = wp_hand(H, p)
    board = [(cf = wp_cached(H, p, k); c = gi(H, 1, iBCARD(p, k));
              (bird = D.name[c], habitat = WP_HAB[gi(H, 1, iBHAB(p, k))], column = gi(H, 1, iBCOL(p, k)) + 1, eggs = gi(H, 1, iBEGG(p, k)),
               cached = Dict{String, Int}(WP_FOOD[f] => cf[f] for f in 1:6 if cf[f] > 0), tucked = gi(H, 1, iBTUCK(p, k)), sideways = gi(H, 1, iBSIDE(p, k)) == 1,
               double_goal = gi(H, 1, iBDBL(p, k)) == 1, pink_used = (gi(H, 1, iPINKUSED(p)) >> (k - 1)) & 1 == 1,
               history = (activated = gi(H, 1, iBACT(p, k)), food = gi(H, 1, iBYF(p, k)), eggs = gi(H, 1, iBYE(p, k)), cards = gi(H, 1, iBYC(p, k)), points = gi(H, 1, iBYP(p, k)))))
             for k in 1:gi(H, 1, iNB(p))]
    return (cubes = merge(byhab(h -> gi(H, 1, iCBH(p, h))), (play_bird = play_bird_cubes(H, 1, p),)), cubes_left = gi(H, 1, iCUBES(p)), food = Dict(WP_FOOD[f] => gi(H, 1, iFOOD(p, f)) for f in 1:6),
            nectar_spent = byhab(h -> gi(H, 1, iNECT(p, h))), goal_points = [gi(H, 1, iGP(p, q)) for q in 1:gi(H, 1, F_ROUND) - 1], score = nothing, predator_carry = (gi(H, 1, F_PRED_CARRY) >> (p - 1)) & 1 == 1,
            hand = [D.name[c] for c in hd], hand_known = [D.name[c] for c in hd if hk_known(H, 1, c)], bonus_cards = [D.bonus[gi(H, 1, iBON(p, i))] for i in 1:gi(H, 1, iBONLEN(p))], board = board)
end
wpos_fanstate(I) = FANPACKS && (any(r -> I[iFTILE(r)] != 0, 1:4) || I[iFREVB(1)] != 0 || I[F_FAN_WAG] != 0)
function wpos_form(V, H, you::Int; note = "", seed = 1)
    wpos_fanstate(view(H.I, 1, :)) && wp_bad("this position has a cached goal tile, a revealed bonus card or the Wagtail's mark; the form cannot hold it")
    C = V.X.C; D = V.D; side(p) = p == you ? "you" : "net"
    return (decision = "main_action", note = note, seed = seed, round = gi(H, 1, F_ROUND), turn = gi(H, 1, F_TURN), first_player = side(gi(H, 1, F_FIRST)), to_move = side(gi(H, 1, F_CUR)),
            goals = ["$(gi(H, 1, iGOAL(q)))$(gi(H, 1, iGSIDE(q)) == 1 ? "A" : "B")" for q in 1:4],
            feeder = (in = [WP_FACE[gi(H, 1, iDICE(i))] for i in 1:gi(H, 1, F_DICE_N)], out = [WP_FACE[gi(H, 1, iDOUT(i))] for i in 1:gi(H, 1, F_DOUT_N)]),
            tray = [(c = gi(H, 1, iTRAY(i)); c == 0 ? nothing : D.name[c]) for i in 1:3], known_discards = [D.name[c] for c in wp_disc(H)], known_bonus_discards = [D.bonus[gi(H, 1, iBDISC(k))] for k in 1:gi(H, 1, F_BDISC_N)],
            deck_count = gi(H, 1, F_DECK_N), discard_count = gi(H, 1, F_DISC_N), other = (mode = "entered",), you = wpos_block(H, C, D, you), net = wpos_block(H, C, D, opp(you)))
end

function wpos_route(V, method::AbstractString, path::AbstractString, target::AbstractString, b)
    json(x) = (200, "application/json; charset=utf-8", wp_json(x)); D = V.D; C = V.X.C
    if method == "GET" && path == "/api/cards"
        return json((birds = [merge(D.card[c], (sideways = cv(C, c, C_SIDE) == 1,)) for c in sort(D.ids; by = c -> D.name[c])],
                     bonus = [(id = i, name = D.bonus[i], text = D.btext[i]) for i in sort!(collect(keys(D.bonus)); by = i -> D.bonus[i])],
                     goals = [(code = "$(g[1])$(g[2] == 1 ? "A" : "B")", name = D.goal[g]) for g in sort!(collect(keys(D.goal)))], foods = collect(WP_FOOD), dice = collect(WP_FACE)))
    elseif method == "GET" && path == "/api/position/form"
        id = wl_q(target, "id"); id === nothing && wp_bad("id: the id of a saved game")
        n = tryparse(Int, something(wl_q(target, "n"), "")); (n === nothing || n < 0) && wp_bad("n: the number of the decision (0 or more)")
        H, m = wpos_saved(V, id, n)
        return json(wpos_form(V, H, wpos_person(V, id); note = "from $(id), decision $(m)" * (m == n ? "" : " (decision $(n) is inside that turn; this is its start)")))
    elseif method == "POST" && path in ("/api/position/check", "/api/position/load")
        form = get(b, :form, b); form isa AbstractDict || wp_bad("form: a JSON object")
        H, P = wpos_build(V, form)
        path == "/api/position/check" && return json((ok = H !== nothing, problems = P))
        H === nothing && wp_bad("the position has problems: ", join((s for s in P if !startswith(s, "note: ")), "; "))
        isdefined(@__MODULE__, :wl_go_live!) || wp_bad("the position cannot be played: web_learn.jl is not loaded")
        G = wl_go_live!(V, H, wpos_you(form); kind = "position", note = string(something(get(form, :note, nothing), "")))
        write(joinpath(G.dir, "position_form.json"), wp_json(form))
        return json((ok = true, game_id = G.id))
    end
    return nothing
end

const WPOS_SAME = vcat(["phase", "actor", "mask", "round", "turn", "cur", "first", "pcp", "s1", "s2", "game_over", "no_goal_turns", "tray", "feeder", "feeder_out", "deck_len", "discard",
    "bonus_deck_len", "bonus_discard", "goals", "pck", "food_gained_turn", "eggs_laid_turn", "turn_start_tucked", "pink_used_p1", "pink_used_p2", "play_order"],
    ["p$(p)_$(k)" for p in 1:2 for k in ("food", "hand", "bonus", "board", "board_order", "cubes", "nectar", "goal_pts", "pending_discards", "actions_used", "cubes_by_hab")])
function wpos_diff(A, B, C)
    a = digest(A, C, 1); b = digest(B, C, 1); d = [k for k in WPOS_SAME if get(a, k, "") != get(b, k, "")]
    gi(A, 1, F_PRED_CARRY) == gi(B, 1, F_PRED_CARRY) || push!(d, "predator success carried over")
    for p in 1:2
        kn(H) = [hk_known(H, 1, c) for c in wp_hand(H, p)]; kn(A) == kn(B) || push!(d, "p$(p) known hand cards")
        ys(H) = [gi(H, 1, f(p, k)) for f in (iBYF, iBYE, iBYC, iBYP) for k in 1:gi(H, 1, iNB(p))]; ys(A) == ys(B) || push!(d, "p$(p) power history")
    end
    return d
end

function wpos_selftest(V)
    V = merge(V, (games = mktempdir(), net = "none", game = Ref{Any}(nothing))); C = V.X.C; D = V.D; out = String[]; rng = MersenneTwister(4711); n = 0
    chk(k, ok, m = "") = (ok || length(out) >= 40 || push!(out, "position editor: $(k): $(m)"); ok)
    plain(f) = copy(JSON3.read(wp_json(f)))
    function finish(H, k)
        H = wp_copy(H); j = 0
        while gi(H, 1, F_OVER) == 0 && j < 5000
            ll = legal_list(H, C, 1); isempty(ll) && break
            step!(H, C, 1, rand(rng, ll)); j += 1
        end
        chk("$(k): plays to the end", gi(H, 1, F_OVER) == 1 && gi(H, 1, F_ERR) == 0, "$(j) steps, F_ERR $(gi(H, 1, F_ERR)), phase $(gi(H, 1, F_PHASE))")
    end
    for i in 1:4
        G = wp_new(V, 900_000 + i, isodd(i) ? "you" : "net"); wp_advance!(V, G)
        while gi(G.H, 1, F_OVER) == 0 && G.problem === nothing
            wp_apply!(V, G, rand(rng, legal_list(G.H, C, 1)), "person", nothing); wp_advance!(V, G)
        end
        I = reshape(reinterpret(Int16, read(joinpath(G.dir, "states_I.bin"))), NF, :); U = reshape(reinterpret(UInt64, read(joinpath(G.dir, "states_U.bin"))), NU, :)
        turns = [m for m in axes(I, 2) if I[F_PHASE, m] == PH_NORMAL && I[F_OVER, m] == 0 && !wpos_fanstate(view(I, :, m))]
        for (j, m) in enumerate(turns)
            H = GS(1); H.I[1, :] .= view(I, :, m); H.U[1, :] .= view(U, :, m); s = "game $(i) decision $(m - 1)"; n += 1
            J = plain(wpos_form(V, H, G.you)); J[:you][:score] = calculate_score(H, C, 1, G.you); J[:net][:score] = calculate_score(H, C, 1, opp(G.you))
            H2, P = wpos_build(V, J)
            chk("a real position is accepted", H2 !== nothing, "$(s): $(P)") || continue
            d = wpos_diff(H, H2, C); chk("state -> form -> state", isempty(d) && wpos_you(J) == G.you, "$(s): $(d)")
            chk("the scores agree", !any(p -> occursin("score:", p), P), "$(s): $(P)")
            j % 12 == 0 || continue
            finish(H2, s)
            O = copy(J); delete!(O, :net)
            for mode in ("empty", "random")
                O[:other] = Dict{Symbol, Any}(:mode => mode); A, P = wpos_build(V, O); B, _ = wpos_build(V, O)
                chk("one side, $(mode)", A !== nothing && A.I == B.I && A.U == B.U, "$(s): $(P)") && finish(A, "$(s), $(mode)")
            end
            if isdefined(@__MODULE__, :wl_load_state)
                O[:other] = Dict{Symbol, Any}(:mode => "copy", :id => G.id, :decision => m - 1); A, P = wpos_build(V, O)
                chk("one side, copy", A !== nothing && isempty(wpos_diff(H, A, C)), "$(s): $(P) $(A === nothing ? "" : wpos_diff(H, A, C))")
            end
            B = deepcopy(J); w = D.name[148]
            B[:tray] = Any["Malard", "American Robbin", nothing]; B[:turn] = 99; B[:goals] = Any["9A", "9B", "6A", "99Z"]; B[:feeder] = Dict{Symbol, Any}(:in => Any["fish"], :out => Any["fish"])
            B[:you][:hand] = Any[uppercase(w), 148]; B[:you][:board] = Any[Dict{Symbol, Any}(:bird => w, :habitat => "forest", :column => 2, :eggs => 9)]
            A, P = wpos_build(V, B)
            for t in ("Nearest names", "twice", "out of range", "cannot live", "no gap", "the limit is", "feeder:", "there is no goal", "tile 9")
                chk("a broken form reports \"$(t)\"", A === nothing && any(p -> occursin(t, p), P), "$(s): $(P)")
            end
        end
        if i == 1 && isdefined(@__MODULE__, :wl_go_live!)
            _, _, f = wpos_route(V, "GET", "/api/position/form", "/api/position/form?id=$(G.id)&n=$(turns[end ÷ 2] - 1)", Dict{Symbol, Any}())
            _, _, a = wpos_route(V, "POST", "/api/position/load", "/api/position/load", JSON3.read("{\"form\":$(f)}"))
            chk("load over HTTP", JSON3.read(a).ok === true && V.game[] !== nothing && isfile(joinpath(V.game[].dir, "position_form.json")), a)
        end
    end
    chk("positions were tested", n > 50, n)
    return out
end
