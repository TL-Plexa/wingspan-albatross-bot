const WPO_CAP = 512
const WPO_SPEED_N = 64
const WPO_DEFAULT_N = 128
const WPO_MAX_STEPS = 20000
const WPO_POL = Ref{Any}(nothing)
const WPO_CACHE = Dict{Any, Any}()

function wpo_ready(V)
    V.net == "none" && return "the server runs without a net (--net none)"
    CuArray === Array && return "this PC has no NVIDIA card (play-outs run only as GPU batches)"
    return nothing
end

function wpo_stat(v)
    x = Float64[a for a in v if a !== nothing]; n = length(x)
    n == 0 && return (mean = nothing, se = nothing, n = 0)
    m = sum(x) / n
    return (mean = m, se = n > 1 ? sqrt(sum(abs2, x .- m) / (n - 1) / n) : nothing, n = n)
end

wpo_words(seed, k) = (w = dp_mix(UInt64(1_000_003) * (seed % UInt64) + UInt64(k)); (w, dp_mix(w ⊻ 0x5bd1e9955bd1e995)))

function wpo_check(V, H, move)
    C = V.X.C
    gi(H, 1, F_OVER) == 0 || wp_bad("play-outs: the game is over in this position")
    gi(H, 1, F_ERR) == 0 || wp_bad("play-outs: this position has the engine error flag $(gi(H, 1, F_ERR))")
    gi(H, 1, F_ORDER) == 3 * V.netorder ||
        wp_bad("play-outs: the seats of this position do not both play in the order of the net $(V.net) (F_ORDER $(gi(H, 1, F_ORDER)), net order $(V.netorder))")
    move === nothing && return nothing
    move in legal_list(H, C, 1) || wp_bad("play-outs: option $(move) is not legal in this position")
    gi(H, 1, F_PCK) == KA_COPY_CARD &&
        wp_bad("play-outs cannot compare these options: they are the other player's bonus cards, and those cards are dealt again in every play-out")
    return nothing
end

function wpo_many(V, items, n::Int)
    why = wpo_ready(V); why === nothing || wp_bad("play-outs are not available: ", why)
    n >= 1 || wp_bad("play-outs: the number of games must be 1 or more")
    foreach(((H, a, _),) -> wpo_check(V, H, a), items)
    X = V.X; C = X.C
    WPO_POL[] === nothing && (WPO_POL[] = dev_policy(V.spec, WPO_CAP, X.P, C, CUDA.zeros(Float32, XWB, WPO_CAP)))
    PA = WPO_POL[]
    out = [(leads = Union{Int, Nothing}[nothing for _ in 1:n], wins = Union{Float64, Nothing}[nothing for _ in 1:n]) for _ in items]
    for part in Iterators.partition([(q, k) for q in eachindex(items) for k in 1:n], WPO_CAP)
        G = length(part); S = GS(G)
        for (g, (q, k)) in enumerate(part)
            H, a, seed = items[q]
            S.I[g, :] .= view(H.I, 1, :); S.U[g, :] .= view(H.U, 1, :)
            S.U[g, U_RNG], S.U[g, U_RESH] = wpo_words(seed, k)
            resample_hidden!(S, g, acting_player(H, 1))
            a === nothing && continue
            a in legal_list(S, C, g) || wp_bad("play-outs: option $(a) is not legal once the hidden cards are dealt again")
            step!(S, C, g, a)
        end
        Sd = to_device(S)
        fill!(PA.T.gp, Int32(0)); fill!(PA.T.cnt, Int32(0))
        dp_play!(Sd, X.Cd, X.Pd, PA, PA, CUDA.ones(Int8, G, 2), G; max_steps = WPO_MAX_STEPS)
        F = host_copy(Sd)
        for (g, (q, k)) in enumerate(part)
            (gi(F, g, F_OVER) == 1 && gi(F, g, F_ERR) == 0) || continue
            p = acting_player(items[q][1], 1); w = gi(F, g, F_WINNER)
            out[q].leads[k] = calculate_score(F, C, g, p) - calculate_score(F, C, g, opp(p))
            out[q].wins[k] = w == 0 ? 0.5 : w == p ? 1.0 : 0.0
        end
    end
    return out
end

function wpo_playout(V, H, first, n::Int; seed::Int = 0)
    return get!(WPO_CACHE, (vec(Array(H.I)), vec(Array(H.U)), first, n, seed)) do
        t = @elapsed r = wpo_many(V, [(H, first, seed)], n)[1]
        s = wpo_stat(r.leads); s.n == 0 && wp_bad("play-outs: none of the $(n) games finished cleanly")
        (lead = s.mean, lead_se = s.se, win = wpo_stat(r.wins).mean, games = s.n, seconds = t)
    end
end

wpo_deal(V, seed) = (H = GS(1); from_oracle!(H, V.X.C, 1, wp_deal(V.D.ids, seed)); bf_set_order!(H, 1, V.netorder, V.netorder); H)

wpo_sw() = join(("$(k)=$(v)" for (k, v) in WP_SWITCHES if !(k in ("WZ_FANPACKS", "WZ_CACHE_PAY_CHOICE") && v in ("", "0"))), ' ')
wpo_num(x) = x === nothing ? "?" : string(round(x; digits = 1))
wpo_time() = Dates.format(now(), "yyyy-mm-ddTHH:MM:SS")

wpo_saved(V, path) = isfile(path) ? [r for r in (JSON3.read(l) for l in eachline(path) if !isempty(strip(l))) if r.net == V.net && r.switches == wpo_sw()] : Any[]

function wpo_games(b, cap)
    n = get(b, :games, nothing); n === nothing && return min(WPO_DEFAULT_N, cap)
    n isa Integer && n >= 2 || wp_bad("games: a whole number of 2 or more")
    return Int(min(n, cap))
end

function wpo_game(V, b)
    isdefined(@__MODULE__, :wl_load_state) || wp_bad("play-outs of saved games need web_learn.jl, which did not load")
    id = get(b, :id, nothing); id isa AbstractString || wp_bad("id: the id of a saved game")
    h = wl_header(V, id)
    return String(id), h, wl_decisions(V, id), Int(h.seats.you)
end

function wpo_state(V, id, d)
    H = wl_load_state(V, id, Int(d.index)); ll = legal_list(H, V.X.C, 1)
    ll == Int.(collect(d.legal)) || wp_bad("decision $(d.index): the engine now offers other options than when the game was played; no play-outs")
    return H, ll
end

function wpo_limits(V, h)
    env = h.engine.env
    dif = [k for (k, v) in WP_SWITCHES if String(get(env, Symbol(k), v)) != v]
    return "The net $(V.net) plays both seats to the end, so this is blind where the net is blind. In every play-out the cards that the deciding player cannot see " *
           "(the other hand, the other bonus cards, the order of the deck) are dealt again; cards seen when they were taken stay. " *
           "The lead is from your side; the noise is one standard error. One request runs at most $(WPO_CAP) play-outs, and the play page waits meanwhile." *
           (isempty(dif) ? "" : " This game was played with other rule switches ($(join(dif, ", "))).")
end

function wpo_top(V, H, ll, d, h)
    nv = get(d, :net_view, nothing)
    lg = nv !== nothing && nv.net == V.net ? nv.logits : d.seat == "net" && h.net == V.net ? get(d, :logits, nothing) : nothing
    lg === nothing && (lg = wl_net_scores(V, H, ll))
    lg === nothing && return nothing
    return argmax([v === nothing ? -Inf : Float64(v) for v in lg]) - 1
end

function wpo_http_playout(V, b)
    id, h, ds, you = wpo_game(V, b)
    n = get(b, :n, nothing); n isa Integer || wp_bad("n: the number of a decision")
    i = findfirst(d -> d.index == n, ds); i === nothing && wp_bad("game $(id) has no decision $(n)")
    d = ds[i]; H, ll = wpo_state(V, id, d); mine = acting_player(H, 1) == you
    made = findfirst(==(Int(d.chosen)), ll) - 1; o = get(b, :options, nothing)
    if o === nothing
        ixs = length(ll) <= 4 ? collect(0:length(ll) - 1) : unique(filter(!isnothing, [made, wpo_top(V, H, ll, d, h)]))
    else
        (o isa AbstractVector && !isempty(o) && all(x -> x isa Integer && 0 <= x < length(ll), o)) || wp_bad("options: places 0 to $(length(ll) - 1) of the decision's options")
        ixs = unique(Int[made; o])
        length(ixs) <= 16 || wp_bad("options: at most 15 besides the choice that was made")
    end
    N = wpo_games(b, WPO_CAP ÷ length(ixs)); f = joinpath(wl_game_dir(V, id), "playouts.jsonl")
    R = Dict{Int, Any}()
    for r in wpo_saved(V, f)
        (r.index == n && r.ix in ixs && r.games >= N) || continue
        (haskey(R, r.ix) && length(R[r.ix].leads) >= r.games) || (R[Int(r.ix)] = (leads = collect(r.leads), wins = collect(r.wins)))
    end
    todo = [x for x in ixs if !haskey(R, x)]
    t = @elapsed got = isempty(todo) ? [] : wpo_many(V, [(H, ll[x + 1], Int(n)) for x in todo], N)
    for (x, r) in zip(todo, got)
        R[x] = mine ? r : (leads = [v === nothing ? nothing : -v for v in r.leads], wins = [v === nothing ? nothing : 1 - v for v in r.wins])
        wpo_stat(r.leads).n > 0 || wp_bad("play-outs of \"$(d.texts[x + 1])\": none finished cleanly")
        wp_jsonl(f, (index = n, ix = x, text = d.texts[x + 1], net = V.net, switches = wpo_sw(), games = N, leads = R[x].leads, wins = R[x].wins, time = wpo_time()))
    end
    A = R[made]; results = Any[]; cmp = String[]; lost = 0
    for x in ixs
        r = R[x]; s = wpo_stat(r.leads); lost += length(r.leads) - s.n
        q = x == made ? (mean = nothing, se = nothing) :
            wpo_stat([(r.leads[k] === nothing || A.leads[k] === nothing) ? nothing : r.leads[k] - A.leads[k] for k in 1:min(length(r.leads), length(A.leads))])
        x == made || push!(cmp, "\"$(d.texts[x + 1])\" $(wpo_num(q.mean)) (noise $(wpo_num(q.se)))")
        push!(results, (ix = x, text = d.texts[x + 1], lead = s.mean, lead_se = s.se, win = wpo_stat(r.wins).mean, games = s.n, diff = q.mean, diff_se = q.se))
    end
    tr = wl_trust(d.key, d.question)
    note = (isempty(cmp) ? "Only the $(d.seat == "you" ? "choice you made" : "net's choice") was played out$(o === nothing && length(ll) > 1 ? ": the net's top option is the same one, or it has no scores here" : "")." :
            "Lead compared with $(d.seat == "you" ? "your" : "the net's") choice \"$(d.texts[made + 1])\", from the same starting luck: $(join(cmp, "; ")).") *
           " Trust in the net for this kind of decision: $(tr.tag) ($(tr.why)). " * wpo_limits(V, h) * (lost == 0 ? "" : " $(lost) play-outs did not finish cleanly and are left out.")
    return (results = results, seconds = t, trust = tr, note = note, cap = WPO_CAP, games_per_option = N, from_file = length(ixs) - length(todo))
end

function wpo_turns(ds)
    seen = Set{Tuple{Int, Int}}(); out = Any[]
    for d in ds
        (d.seat == "you" && d.phase == PH_NORMAL && !((d.round, d.turn) in seen)) || continue
        push!(seen, (d.round, d.turn)); push!(out, d)
    end
    return out
end

function wpo_http_curve(V, b)
    id, h, ds, you = wpo_game(V, b); N = wpo_games(b, WPO_CAP); f = joinpath(wl_game_dir(V, id), "curve.jsonl")
    from = get(b, :from, nothing); (from === nothing || from isa Integer) || wp_bad("from: the number of a decision or null")
    turns = [d for d in wpo_turns(ds) if d.index >= something(from, 0)]
    P = Dict{Int, Any}()
    for r in wpo_saved(V, f)
        r.games >= N && (P[Int(r.index)] = (lead = r.lead, lead_se = r.lead_se, win = r.win))
    end
    todo = [d for d in turns if !haskey(P, d.index)]; t = 0.0
    if from !== nothing || length(todo) == length(turns)
        now_ = todo[1:min(end, WPO_CAP ÷ N)]
        items = [(H = wpo_state(V, id, d)[1]; acting_player(H, 1) == you || wp_bad("decision $(d.index) is not yours in the saved state"); (H, nothing, Int(d.index))) for d in now_]
        t = @elapsed got = isempty(items) ? [] : wpo_many(V, items, N)
        for (d, r) in zip(now_, got)
            s = wpo_stat(r.leads); s.n > 0 || wp_bad("play-outs of decision $(d.index): none finished cleanly")
            P[Int(d.index)] = x = (lead = s.mean, lead_se = s.se, win = wpo_stat(r.wins).mean)
            wp_jsonl(f, merge((index = d.index, round = d.round, turn = d.turn, net = V.net, switches = wpo_sw(), games = N, finished = s.n, time = wpo_time()), x))
        end
        todo = todo[length(now_) + 1:end]
    end
    points = [merge((index = d.index, round = d.round, turn = d.turn), P[Int(d.index)], (trust = wl_trust(d.key, d.question),)) for d in turns if haskey(P, d.index)]
    return (points = points, done = isempty(todo), next = isempty(todo) ? nothing : todo[1].index, seconds = t, net = V.net, cap = WPO_CAP, games = N,
            note = "Forecast at the start of each of your turns. The trust tag of each point is the one of that turn's decision. " * wpo_limits(V, h))
end

function wpo_http_speed(V)
    H = wpo_deal(V, 1)
    w = @elapsed wpo_many(V, [(H, nothing, 1)], 8)
    t = @elapsed r = wpo_many(V, [(H, nothing, 2)], WPO_SPEED_N)[1]
    n = wpo_stat(r.leads).n
    return (games = n, seconds = t, games_per_second = n / t, warmup_seconds = w, gpu_memory_mb = (m = CUDA.used_memory(); m === missing ? nothing : Int(m) ÷ 2^20), cap = WPO_CAP,
            note = "Whole games from a fresh deal; from a later turn they are shorter. The warm-up is long only at the first call after the start of the server. " *
                   "This measures batches of $(WPO_SPEED_N); one request of the review runs up to $(WPO_CAP) at once.")
end

function wpo_route(V, method::AbstractString, path::AbstractString, target::AbstractString, b)
    a = (String(method), String(path))
    a in (("GET", "/api/playout/speed"), ("POST", "/api/playout"), ("POST", "/api/curve")) || return nothing
    why = wpo_ready(V); why === nothing || wp_bad("play-outs are not available: ", why)
    x = a[2] == "/api/playout/speed" ? wpo_http_speed(V) : a[2] == "/api/playout" ? wpo_http_playout(V, b) : wpo_http_curve(V, b)
    return 200, "application/json; charset=utf-8", wp_json(x)
end

function wpo_selftest(V)
    bad = String[]; chk(ok, s) = (ok || push!(bad, "play-outs: " * s); ok)
    s = wpo_stat([1, nothing, 3]); chk(s.mean == 2 && s.se ≈ 1 && s.n == 2, "mean and noise of 1 and 3: $(s)")
    chk(wpo_words(3, 1) == wpo_words(3, 1) != wpo_words(3, 2), "the random words of a play-out")
    T = [(index = i, seat = s, phase = p, round = 1, turn = t) for (i, s, p, t) in ((0, "you", PH_SETUP, 1), (1, "you", PH_NORMAL, 1), (2, "net", PH_NORMAL, 1), (3, "you", PH_NORMAL, 1), (4, "you", PH_NORMAL, 2))]
    chk([d.index for d in wpo_turns(T)] == [1, 4], "the first decision of each turn")
    why = wpo_ready(V)
    V.net == "none" && chk(why isa String && !isempty(why), "wpo_ready gives no reason without a net")
    why === nothing || return bad
    try
        H = wpo_deal(V, 1); I0 = copy(H.I); U0 = copy(H.U); a = legal_list(H, V.X.C, 1)[1]
        r = wpo_many(V, [(H, nothing, 1), (H, a, 1)], 8)
        chk(all(x -> wpo_stat(x.leads).n == 8, r), "not every game from a fresh deal finished: $(r)")
        chk(r == wpo_many(V, [(H, nothing, 1), (H, a, 1)], 8), "the same batch with the same seeds gives another result")
        p = wpo_playout(V, H, nothing, 8; seed = 1)
        chk(p.games == 8 && isfinite(p.lead) && 0 <= p.win <= 1, "wpo_playout: $(p)")
        chk(H.I == I0 && H.U == U0, "the position was changed")
    catch e
        push!(bad, "play-outs: " * first(sprint(showerror, e), 400))
    end
    return bad
end
