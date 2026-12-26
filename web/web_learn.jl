const WL_TRUST_FILE = joinpath(@__DIR__, "trust_table.json")
const WL_PAGES = Dict("/review" => "web_review.html", "/editor" => "web_editor.html")
const WL_CHUNK = 200
const WL_ACTS = ("Play a bird", "Gain food", "Lay eggs", "Draw cards")

function wl_q(target::AbstractString, name::AbstractString)
    i = findfirst('?', target); i === nothing && return nothing
    for kv in split(target[i + 1:end], '&')
        p = split(kv, '='; limit = 2); p[1] == name || continue
        length(p) == 2 || return ""
        return replace(replace(String(p[2]), '+' => ' '), r"(%[0-9A-Fa-f]{2})+" => h -> String(UInt8[parse(UInt8, h[j + 1:j + 2]; base = 16) for j in 1:3:length(h)]))
    end
    return nothing
end

function wl_game_dir(V, id)
    s = string(id); occursin(r"^web_[A-Za-z0-9_\-]+$", s) || wp_bad("not a saved game: \"", first(s, 80), "\"")
    d = joinpath(V.games, s); isdir(d) || wp_bad("there is no saved game ", s)
    return d
end
function wl_header(V, id)
    f = joinpath(wl_game_dir(V, id), "game.json"); isfile(f) || wp_bad("the saved game ", id, " has no game.json")
    return JSON3.read(read(f, String))
end
wl_lines(f) = isfile(f) ? [l for l in eachline(f) if startswith(l, '{') && endswith(l, '}')] : String[]
function wl_decisions(V, id)
    L = [JSON3.read(l) for l in wl_lines(joinpath(wl_game_dir(V, id), "decisions.jsonl"))]
    return sort!([d for d in L if !get(d, :undone, false)]; by = d -> d.index)
end
wl_ndecisions(V, id, J) = J.over ? Int(J.decisions) : count(l -> !occursin("\"undone\":true", l), wl_lines(joinpath(wl_game_dir(V, id), "decisions.jsonl")))

wl_loadable(V, id) = wl_loadable_header(wl_header(V, id))
function wl_loadable_header(J)
    c = get(J.engine, :state_columns, 0); w = get(J.engine, :state_words, 0); s = string(get(get(J.engine, :env, Dict{Symbol, Any}()), :WZ_FANPACKS, ""))
    (try; fan_parse(s); catch; nothing; end) == FAN_PACKS || return "view only: played with WZ_FANPACKS=\"$(s)\", this server runs with WZ_FANPACKS=\"$(get(ENV, "WZ_FANPACKS", ""))\"; start it with the game's value"
    return c == NF && w == NU ? nothing : "view only: saved with $(c) state columns and $(w) words, this engine has $(NF) and $(NU)"
end

wl_rows(dir) = min(filesize(joinpath(dir, "states_I.bin")) ÷ (2NF), filesize(joinpath(dir, "states_U.bin")) ÷ (8NU))
function wl_load_state(V, id, n)
    r = wl_loadable(V, id); r === nothing || wp_bad(r)
    dir = wl_game_dir(V, id); m = wl_rows(dir)
    (n isa Integer && 0 <= n < m) || wp_bad("position ", n, " is not in this game (0 to ", m - 1, ")")
    H = GS(1)
    for (f, A, w) in (("states_I.bin", H.I, 2NF), ("states_U.bin", H.U, 8NU))
        open(io -> (seek(io, n * w); read!(io, A)), joinpath(dir, f))
    end
    return H
end

function wl_switches(J)
    env = J.engine.env
    on = sort!([String(k) for (k, v) in env if v == "1"])
    return on, [k for (k, v) in WP_SWITCHES if get(env, Symbol(k), k == "WZ_HIDDEN_INFO" ? v : k == "WZ_FANPACKS" ? "" : "0") != v]
end

function wl_goal_counts(J, H, you)
    gc = J === nothing ? nothing : get(J, :goal_counts, nothing); out = Any[nothing, nothing, nothing, nothing]
    gc === nothing && return out
    for q in 1:min(4, length(gc))
        g = gc[q]; (g === nothing || !wp_scored(H, q)) && continue
        out[q] = J.seats.you == you ? (you = Int(g.you), net = Int(g.net)) : (you = Int(g.net), net = Int(g.you))
    end
    return out
end

function wl_view(V, H, you::Int, reveal::Bool; id = "", seed = 0, n = 0, gc = Any[nothing, nothing, nothing, nothing])
    G = WPGame(H, Int(seed), you, String(id), "", (0, 0), Int(n), Any[], "", nothing, nothing, Any[], 0, gc, nothing, Any[], NamedTuple())
    return wp_state(V, G, reveal)
end

function wl_go_live!(V, H, you::Int; parent = nothing, kind = "branch", note = "")
    you in (1, 2) || wp_bad("seat: 1 or 2")
    occursin(r"^[a-z][a-z0-9_]*$", kind) || wp_bad("kind: small letters, digits and _ only")
    gi(H, 1, F_OVER) == 0 || wp_bad("the game is over in this position: there is nothing to play")
    isempty(legal_list(H, V.X.C, 1)) && wp_bad("this position has no legal move")
    J = parent === nothing ? nothing : wl_header(V, parent[1]); H = wp_copy(H)
    base = "web_$(Dates.format(now(), "yyyy-mm-dd_HHMM"))_$(kind)"; id = base; j = 1
    while ispath(joinpath(V.games, id)); j += 1; id = "$(base)_$(j)"; end
    dir = joinpath(V.games, id); mkpath(joinpath(dir, "leaves"))
    from = parent === nothing ? nothing : (id = String(parent[1]), decision = Int(parent[2]))
    extra = (kind = kind, parent = from, note = String(note), deal = "none: the game starts from row 0 of states_I.bin / states_U.bin (seed = the deal of the parent game, 0 = no parent)")
    G = WPGame(H, J === nothing ? 0 : Int(J.seed), you, id, dir, (Int(bird_first(H, 1, 1)), Int(bird_first(H, 1, 2))), 0, Any[], Dates.format(now(), "yyyy-mm-ddTHH:MM:SS"),
               nothing, nothing, Any[], 0, wl_goal_counts(J, H, you), nothing, Any[], extra)
    wp_header(V, G); V.game[] = G
    aplog("new game ", id, ", you are seat ", you, from === nothing ? "" : ", from $(from.id) decision $(from.decision)")
    return wp_advance!(V, G)
end

function wl_net_scores(V, H, ll)
    (V.net == "none" || length(ll) < 2) && return nothing
    (gi(H, 1, F_PHASE) in (PH_BIRD_SEL, PH_HAB_SEL) && bird_first(H, 1, acting_player(H, 1)) != (V.netorder == 1)) && return nothing
    P = ap_pick_state(V.X, wp_copy(H), collect(Int, ll); dump = true)[3]
    P === nothing && return nothing
    s = Dict(zip(P.act, P.logit))
    return Union{Float64, Nothing}[(v = get(s, a, NaN); isfinite(v) ? Float64(v) : nothing) for a in ll]
end
function wl_net_pick(V, H, ll)
    length(ll) == 1 && return Int(ll[1])
    V.net == "none" && return Int(rand(MersenneTwister(hash((H.I, H.U))), ll))
    return ap_pick_state(V.X, wp_copy(H), collect(Int, ll))[1]
end

wl_save_view(V, dir, n, ll, lg; more...) = wp_jsonl(joinpath(dir, "netview.jsonl"), (; index = n, net = V.net, logits = lg, legal = ll, more...))
wl_live_view(V, G, ll) = (V.net == "none" || wl_save_view(V, G.dir, G.n, ll, wl_net_scores(V, G.H, ll)); nothing)

wl_choice(d) = d.seat == "you" && length(d.legal) > 1
wl_fits(v, d) = v !== nothing && (haskey(v, :legal) ? v.legal == d.legal : v.logits !== nothing && length(v.logits) == length(d.legal))
function wl_views(V, id)
    out = Dict{Int, Any}()
    for l in wl_lines(joinpath(wl_game_dir(V, id), "netview.jsonl"))
        v = JSON3.read(l); i = Int(v.index); o = get(out, i, nothing)
        (o === nothing || v.net == V.net || o.net != V.net) && (out[i] = v)
    end
    return out
end

function wl_net_view(v, d, c)
    (wl_choice(d) && wl_fits(v, d) && v.logits !== nothing) || return nothing
    s = Float64[x === nothing ? -Inf : x for x in v.logits]; t = argmax(s); isfinite(s[t]) || return nothing
    bare(i) = replace(String(d.texts[i]), r" \(no\. \d+ of \d+\)$" => "")
    (s[c] == s[t] || bare(c) == bare(t)) && (t = c)
    return (net = v.net, logits = v.logits, first_ix = t - 1, gap = isfinite(s[c]) ? s[t] - s[c] : nothing, agree = t == c)
end

function wl_entry(d, v)
    c = findfirst(==(d.chosen), d.legal)
    return (index = d.index, round = d.round, turn = d.turn, seat = d.seat, key = d.key, question = d.question, texts = d.texts, chosen_ix = c - 1, source = d.source,
            logits = d.logits, net_view = wl_net_view(v, d, c), trust = wl_trust(d.key, d.question))
end

function wl_fill_views(V, id)
    todo = [d for d in wl_decisions(V, id) if wl_choice(d)]; total = length(todo)
    why = V.net == "none" ? "no net is loaded" : wl_loadable(V, id)
    why === nothing || return (added = 0, total = total, skipped_reason = why, done = true, failed = 0, other_options = 0)
    have = wl_views(V, id); dir = wl_game_dir(V, id)
    filter!(d -> (v = get(have, Int(d.index), nothing); !(wl_fits(v, d) && v.net == V.net)), todo)
    failed = 0; other = 0; part = todo[1:min(end, WL_CHUNK)]
    for d in part
        n = Int(d.index); H = wl_load_state(V, id, n); ll = collect(Int, d.legal)
        ll == legal_list(H, V.X.C, 1) || (other += 1)
        try
            wl_save_view(V, dir, n, ll, wl_net_scores(V, H, ll))
        catch e
            failed += 1; msg = first(sprint(showerror, e), 200); aplog("net view of ", id, " decision ", n, " failed: ", msg)
            wl_save_view(V, dir, n, ll, nothing; error = msg)
        end
    end
    return (added = length(part) - failed, total = total, skipped_reason = nothing, done = length(part) == length(todo), failed = failed, other_options = other)
end

const WL_TRUST = Ref{Any}((time = -1.0, json = nothing, rows = nothing))
function wl_trust_table()
    isfile(WL_TRUST_FILE) || wp_bad("missing file: ", WL_TRUST_FILE)
    t = mtime(WL_TRUST_FILE); WL_TRUST[].time == t && return WL_TRUST[]
    J = try; JSON3.read(read(WL_TRUST_FILE, String)); catch e; wp_bad("trust_table.json is not valid JSON: ", first(sprint(showerror, e), 200)); end
    rows = [(key = Regex(get(r, :key, "")), question = Regex(get(r, :question, "")), tag = String(r.tag), why = String(r.why)) for r in J.rows]
    for r in rows; r.tag in ("reliable", "weak", "blind") || wp_bad("trust_table.json: unknown tag \"", r.tag, "\""); end
    WL_TRUST[] = (time = t, json = J, rows = rows)
    return WL_TRUST[]
end
function wl_trust(key::AbstractString, question::AbstractString)
    for r in wl_trust_table().rows
        occursin(r.key, key) && occursin(r.question, question) && return (tag = r.tag, why = r.why)
    end
    return (tag = "weak", why = "No row of the trust table fits this decision.")
end

function wl_games(V)
    out = Any[]
    for id in readdir(V.games)
        (occursin(r"^web_[A-Za-z0-9_\-]+$", id) && isfile(joinpath(V.games, id, "game.json"))) || continue
        try
            J = wl_header(V, id); dir = joinpath(V.games, id); on, diff = wl_switches(J); r = wl_loadable_header(J); f = J.final
            push!(out, (id = id, started = J.started, ended = J.ended, net = J.net, kind = get(J, :kind, "game"), parent = get(J, :parent, nothing), over = J.over, winner = J.winner,
                you_total = f === nothing ? nothing : f.you.total, net_total = f === nothing ? nothing : f.net.total, decisions = wl_ndecisions(V, id, J), undos = get(J, :undos, 0),
                notes = length(wl_lines(joinpath(dir, "reports.jsonl"))), hints = length(wl_lines(joinpath(dir, "hints.jsonl"))), switches_on = on, switch_diff = diff,
                loadable = r === nothing, view_only_reason = r))
        catch e
            aplog("saved game ", id, " is left out of the list: ", first(sprint(showerror, e), 200))
        end
    end
    return sort!(out; by = g -> String(g.started), rev = true)
end

function wl_game(V, id)
    J = wl_header(V, id); r = wl_loadable_header(J); W = wl_views(V, id)
    return (header = J, loadable = r === nothing, view_only_reason = r, reports = [JSON3.read(l) for l in wl_lines(joinpath(wl_game_dir(V, id), "reports.jsonl"))],
            decisions = [wl_entry(d, get(W, Int(d.index), nothing)) for d in wl_decisions(V, id)])
end

function wl_position(V, id, n, reveal)
    J = wl_header(V, id); H = wl_load_state(V, id, n); you = Int(J.seats.you); dec = wl_decisions(V, id)
    d = n < length(dec) ? wl_entry(dec[n + 1], get(wl_views(V, id), n, nothing)) : nothing
    return (state = wl_view(V, H, you, reveal; id = id, seed = J.seed, n = n, gc = wl_goal_counts(J, H, you)), decision = d)
end

function wl_branch(V, id, n)
    J = wl_header(V, id); H = wl_load_state(V, id, n); you = Int(J.seats.you); diff = wl_switches(J)[2]; w = String[]
    isempty(diff) || push!(w, "This game was saved with other rule switches ($(join(diff, ", "))); from here the switches of this server hold.")
    J.net == V.net || push!(w, "This game was played against $(J.net); from here $(V.net) plays.")
    bird_first(H, 1, opp(you)) == (V.netorder == 1) || push!(w, "The net's seat chooses bird and habitat in the order of the saved game, which this net was not trained for.")
    G = wl_go_live!(V, H, you; parent = (id, n), kind = "branch")
    return (ok = true, game_id = G.id, warning = isempty(w) ? nothing : join(w, " "))
end

function wl_hint(V)
    G = V.game[]; G === nothing && wp_bad("no game yet: start a new game")
    V.net == "none" && wp_bad("no net is loaded")
    H = G.H; C = V.X.C; ll = legal_list(H, C, 1)
    (gi(H, 1, F_OVER) == 0 && acting_player(H, 1) == G.you && length(ll) > 1) || wp_bad("a hint needs a choice of yours")
    x = wp_ctx(H, C); os = wp_options(H, C, V.D, x, ll, G.you); s = wl_net_scores(V, H, ll); pick = wl_net_pick(V, H, ll)
    v = s === nothing ? [a == pick ? 0.0 : -Inf for a in ll] : [y === nothing ? -Inf : y for y in s]
    ix = sortperm(v; rev = true)
    r = [(id = ll[i], text = os[i]["text"], logit = s === nothing ? nothing : s[i], rank = isfinite(v[i]) ? k : nothing) for (k, i) in enumerate(ix)]
    key = isempty(x.kn) ? pck_string(H, 1) : pfx_string(gi(H, 1, F_PCKP)) * x.kn
    t = wl_trust(key, wp_question(H, C, V.D, x)[1])
    wp_jsonl(joinpath(G.dir, "hints.jsonl"), (decision = G.n, time = Dates.format(now(), "yyyy-mm-ddTHH:MM:SS")))
    return (options = r, trust = t, net = V.net)
end

const WL_STATS = Dict{String, Any}()
function wl_game_stats(V, id, J)
    get!(WL_STATS, wl_game_dir(V, id)) do
        A = zeros(Int, 2, 4, 4); B = zeros(Int, 2, 4)
        for d in wl_decisions(V, id)
            s = d.seat == "you" ? 1 : 2; r = Int(d.round); a = Int(d.chosen)
            d.phase == PH_NORMAL && 1 <= a <= 4 && (A[s, r, a] += 1; a == A_PLAY_BIRD && (B[s, r] += 1))
            occursin(r"(^|_)additional_bird_card$", d.key) && a != A_DECLINE && (B[s, r] += 1)
        end
        gc = get(J, :goal_counts, nothing); gp = nothing
        if wl_loadable_header(J) === nothing
            H = wl_load_state(V, id, wl_rows(wl_game_dir(V, id)) - 1); gp = [gi(H, 1, iGP(p, r)) for p in (Int(J.seats.you), Int(J.seats.net)), r in 1:4]
        elseif gc !== nothing && all(!isnothing, gc)
            gp = [s == 1 ? wp_goalpts(gc[r].you, gc[r].net, r) : wp_goalpts(gc[r].net, gc[r].you, r) for s in 1:2, r in 1:4]
        end
        (A = A, B = B, gp = gp)
    end
end

function wl_stats(V)
    Js = [(g.id, wl_header(V, g.id)) for g in wl_games(V) if g.over && g.kind == "game"]; n = length(Js)
    n == 0 && return (tables = Any[],)
    S = [wl_game_stats(V, id, J) for (id, J) in Js]; r1(x) = round(x; digits = 1); seat = ("You", "Net"); won(k) = count(t -> t[2].winner == k, Js)
    A = sum(s.A for s in S); B = sum(s.B for s in S); gs = [s.gp for s in S if s.gp !== nothing]
    acts = [Any[r, seat[s], (r1(100 * A[s, r, a] / max(1, sum(A[s, r, :]))) for a in 1:4)..., r1(sum(A[s, r, :]) / n)] for r in 1:4 for s in 1:2]
    row(name, y, o) = Any[name, r1(y), r1(o), r1(y - o)]
    per(M, k) = [[row("Round $(r)", M[1, r] / k, M[2, r] / k) for r in 1:4]; [row("All rounds", sum(M[1, :]) / k, sum(M[2, :]) / k)]]
    cols = ["", "You", "Net", "Difference"]
    av(s, k) = sum(t[2].final[s][k] for t in Js) / n
    parts = [row(String(k), av(:you, k), av(:net, k)) for k in (:birds, :bonus, :goals, :eggs, :cached, :tucked, :nectar, :total)]
    T = Any[(title = "Final score, average of $(n) finished games", columns = cols, rows = parts,
             note = "You won $(won("you")), the net won $(won("net")), $(won("tie")) tied. Nets: $(join(sort!(unique(String(t[2].net) for t in Js)), ", ")). Branches and loaded positions are not counted; games with hints are."),
            (title = "Main actions, share of the turns (%)", note = "Without the actions a power gives.", columns = ["Round", "Player", WL_ACTS..., "Turns per game"], rows = acts),
            (title = "Birds played per game", note = "By the main action and by powers, counted from the choices.", columns = cols, rows = per(B, n))]
    k = length(gs)
    k == 0 || push!(T, (title = "Round goal points per game", note = k == n ? "" : "$(k) of the $(n) games: the others hold no goal points this engine can read.", columns = cols, rows = per(sum(gs), k)))
    return (tables = T,)
end

function wl_route(V, method::AbstractString, path::AbstractString, target::AbstractString, b)
    json(x) = (200, "application/json; charset=utf-8", wp_json(x)); id() = something(wl_q(target, "id"), "")
    if method == "GET"
        if haskey(WL_PAGES, path)
            f = joinpath(@__DIR__, WL_PAGES[path])
            return isfile(f) ? (200, "text/html; charset=utf-8", read(f, String)) : (404, "text/plain; charset=utf-8", "This page is not there yet: $(WL_PAGES[path])")
        end
        path == "/api/games" && return json((games = wl_games(V),))
        path == "/api/game" && return json(wl_game(V, id()))
        path == "/api/stats" && return json(wl_stats(V))
        path == "/api/trust" && return json(wl_trust_table().json)
        if path == "/api/position"
            n = tryparse(Int, something(wl_q(target, "n"), "")); n === nothing && wp_bad("n: the number of a decision")
            return json(wl_position(V, id(), n, wl_q(target, "reveal") == "1"))
        end
    elseif method == "POST"
        path == "/api/netview" && return json(wl_fill_views(V, get(b, :id, "")))
        path == "/api/hint" && return json(wl_hint(V))
        if path == "/api/branch"
            n = get(b, :n, nothing); n isa Integer || wp_bad("n: the number of a decision")
            return json(wl_branch(V, string(get(b, :id, "")), Int(n)))
        end
    end
    return nothing
end

function wl_selftest(V)
    bad = String[]; chk(k, ok) = (ok || push!(bad, k); ok); C = V.X.C; live = V.game[]; rng = MersenneTwister(77)
    refused(f) = try; f(); false; catch e; e isa WPBad; end
    geta(t) = JSON3.read(wl_route(V, "GET", first(split(t, '?')), t, Dict{Symbol, Any}())[3])
    post(p; kw...) = JSON3.read(wl_route(V, "POST", p, p, Dict{Symbol, Any}(kw))[3])
    try
        chk("wl_q", wl_q("/a?id=x%C3%A9+y&n=3", "id") == "xé y" && wl_q("/a?id=x&n=3", "n") == "3" && wl_q("/a?id=x", "n") === nothing && wl_q("/a", "n") === nothing)
        for (k, q, t) in (("keep_bonus", "", "blind"), ("white_white_keep_bonus", "", "blind"), ("copy_card", "", "blind"), ("copy_card_to_tuck", "", "weak"), ("keep_card", "Little Grebe: Choose the card to keep", "weak"),
                          ("keep_card", "Choose the discarded bonus card to keep", "blind"), ("copy_activate_coop", "", "weak"), ("food_1_die", "", "reliable"), ("white_pb_pay_food", "", "reliable"),
                          ("", "Round 4, turn 2: choose your action", "reliable"), ("", "Round 1, turn 1: choose your action", "weak"))
            chk("trust of $(k) / $(q)", wl_trust(k, q).tag == t)
        end
        chk("a bad game id is refused", refused(() -> wl_game_dir(V, "..")) && refused(() -> wl_game_dir(V, "web_none")))
        G = wp_new(V, 900_001, "net"); V.game[] = G; wp_advance!(V, G); back = false
        while gi(G.H, 1, F_OVER) == 0 && G.problem === nothing
            wp_apply!(V, G, rand(rng, legal_list(G.H, C, 1)), "person", nothing); wp_advance!(V, G)
            back || wp_undo_block(V, G) !== nothing || (wp_undo!(V, G); back = true)
        end
        id = G.id; dec = wl_decisions(V, id); n = Int(first(d for d in dec if wl_choice(d) && d.round == 2).index)
        chk("kept decisions are 0, 1, 2, ... after a go back", back && [d.index for d in dec] == 0:G.n - 1)
        fin = wl_load_state(V, id, G.n); chk("the last row is the end state", fin.I == G.H.I && fin.U == G.H.U)
        chk("a row out of range is refused", refused(() -> wl_load_state(V, id, G.n + 1)) && refused(() -> wl_load_state(V, id, -1)))
        H = wl_load_state(V, id, n); H0 = wp_copy(H)
        ll = legal_list(H, C, 1); chk("the loaded state has the recorded options", ll == dec[n + 1].legal)
        s = wl_net_scores(V, H, ll); a = wl_net_pick(V, H, ll); chk("net calls: a legal pick, the state unchanged", a in ll && H.I == H0.I && H.U == H0.U)
        s === nothing || chk("the net's pick has the top score", s[findfirst(==(a), ll)] == maximum(v for v in s if v !== nothing))
        R = wp_copy(H); foreach(d -> step!(R, C, 1, Int(d.chosen)), dec[n + 1:end]); chk("the loaded state played on with the recorded choices gives the same end", R.I == fin.I && R.U == fin.U)
        p = geta("/api/position?id=$(id)&n=$(n)&reveal=0"); chk("/api/position", p.state.decision == n && length(p.state.options) == length(ll) && p.decision.index == n && isempty(p.state.players.net.hand) && !p.state.can_undo)
        z = geta("/api/position?id=$(id)&n=$(G.n)&reveal=1"); chk("/api/position, the end row", z.decision === nothing && z.state.final.you.total == wp_final(G.H, C, G.you).total)
        g = first(g for g in geta("/api/games").games if g.id == id); chk("/api/games", g.over && g.loadable && g.kind == "game" && g.decisions == G.n && isempty(g.switch_diff))
        fill_ = post("/api/netview"; id = id); chk("/api/netview", V.net == "none" ? fill_.skipped_reason isa String : fill_.done && fill_.added == 0)
        z = geta("/api/game?id=$(id)"); chk("/api/game", length(z.decisions) == G.n && all(d -> 0 <= d.chosen_ix < length(d.texts), z.decisions))
        V.net == "none" || chk("the net's view is saved in play and shown", any(d -> d.net_view !== nothing, z.decisions) && all(d -> d.net_view === nothing || d.net_view.agree == (d.net_view.first_ix == d.chosen_ix), z.decisions))
        T = geta("/api/stats").tables; chk("/api/stats", length(T) == 4 && all(t -> all(r -> length(r) == length(t.columns), t.rows), T))
        chk("/api/branch at the end is refused", refused(() -> post("/api/branch"; id = id, n = G.n)))
        q = post("/api/branch"; id = id, n = n); B = V.game[]; J = wl_header(V, q.game_id)
        chk("/api/branch: the same position is live", B.id == q.game_id && B.n == 0 && B.H.I == H0.I && B.H.U == H0.U)
        chk("game.json of a branch", J.parent.id == id && J.parent.decision == n && J.kind == "branch" && J.seed == 900_001 && J.seats.you == G.you && J.net == V.net && haskey(J.engine, :env))
        if V.net == "none"
            chk("a hint without a net is refused", refused(() -> wl_hint(V)))
        else
            h = post("/api/hint"); chk("hint", length(h.options) == length(ll) && h.options[1].id == a && h.options[1].rank == 1 && length(wl_lines(joinpath(B.dir, "hints.jsonl"))) == 1)
        end
        wp_apply!(V, B, ll[1], "person", nothing); wp_advance!(V, B); chk("the branch plays on and has its own record", length(wl_decisions(V, B.id)) == B.n > 0)
        chk("an unknown address is left to others", wl_route(V, "GET", "/api/none", "/api/none", Dict{Symbol, Any}()) === nothing)
    catch e
        push!(bad, "stopped: " * first(sprint(showerror, e, catch_backtrace()), 1500))
    finally
        V.game[] = live
    end
    return bad
end
