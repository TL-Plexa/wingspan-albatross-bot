root = normpath(joinpath(@__DIR__, ".."))
for f in ("state.jl", "rules.jl", "digest.jl", "serialize.jl", "playout.jl", "leaf_text.jl", "attn_play.jl")
    include(joinpath(root, "src", f))
end
using Sockets, Printf, Dates

aplog(s...) = (println(Dates.format(now(), "HH:MM:SS"), " ", s...); flush(stdout))

function ap_kernel!(S, C, P, W, T, M, out)
    threadIdx().x == 1 || return nothing
    m = (@inbounds(M[1]), @inbounds(M[2]), @inbounds(M[3]))
    p = acting_player(S, 1)
    st, key, _, n = at_status(S, 1, p, m)
    @inbounds out[1] = Int32(st); @inbounds out[2] = Int32(key); @inbounds out[3] = Int32(n); @inbounds out[4] = Int32(p)
    @inbounds out[5] = Int32(at_submit!(S, C, P, W, T, 1, m))
    return nothing
end

function ap_setup(net)
    C = load_card_table()
    set_enabled!(C, [id for id in 1:size(C, 1) if C[id, C_PFILE] > 0])
    P = load_policy_tables(load_tuned_params(dp_path("tuned_tags.json")), size(C, 1))
    PA = dev_policy(net, 1, P, C, CUDA.zeros(Float32, XWB, 1))
    PA.kind == DP_ATTN || error("--net: an attention export (attn:EXPORT)")
    return (C = C, Cd = CuArray(C), P = P, Pd = policy_to_device(P), PA = PA, H = GS(1), Sd = to_device(GS(1)),
            Md = CUDA.zeros(UInt64, 3), out = CUDA.zeros(Int32, 5))
end

ap_mask(cands) = (m = zeros(UInt64, 3); for a in cands; m[(a - 1) >> 6 + 1] |= UInt64(1) << ((a - 1) & 63); end; m)

function ap_pick(X, leaf::AbstractString, cands::Vector{Int})
    load_leaf!(X.H, X.C, 1, leaf)
    m0 = match(r"(?m)^actor,(\d+)", leaf)
    a, info, _ = ap_pick_state(X, X.H, cands; actor = m0 === nothing ? 0 : parse(Int, m0[1]))
    return a, info
end

function ap_pick_state(X, H, cands::Vector{Int}; actor = 0, dump = false)
    (!isempty(cands) && all(a -> 1 <= a <= NUM_ACTIONS, cands)) || error("bad candidate list $(cands)")
    C = X.C; T = X.PA.T
    info = String[]; D = nothing
    gl = legal_list(H, C, 1)
    sort(gl) == sort(cands) || push!(info, "NOTE engine disagreement: GPU legal set $(join(gl, ',')) vs play tool $(join(cands, ','))")
    m = ap_mask(cands)
    copyto!(X.Sd.I, H.I); copyto!(X.Sd.U, H.U); copyto!(X.Md, m)
    fill!(T.gp, Int32(0)); fill!(T.cnt, Int32(0))
    @cuda threads = 1 blocks = 1 maxregs = DP_MAXREGS ap_kernel!(X.Sd, X.Cd, X.Pd, X.PA.W, T, X.Md, X.out)
    o = Array(X.out); st, key, n, p, a = Int.(o)
    (actor == 0 || actor == p) || push!(info, "NOTE actor differs: leaf $(actor), GPU engine $(p)")
    push!(info, "decision: player $(p), phase $(gi(H, 1, F_PHASE)), key $(key), options $(n), round $(gi(H, 1, F_ROUND))")
    if a == 0
        val_fill!(X.PA, X.Sd, X.Cd, X.Pd, 1)
        at_net!(X.PA.N, T)
        gp = Array(T.gp); r1 = Int(gp[1, 2]); nr = Int(gp[1, 3])
        lg_ = Array(T.logit)[r1:r1 + nr - 1]; ac = Int.(Array(T.act)[r1:r1 + nr - 1])
        any(isnan, lg_) && error("NaN logit from the net")
        ib = argmax(lg_)
        a = ac[ib]
        tk = Array(T.tokid); nc = Int(Array(T.ncard)[1])
        push!(info, "source net ($(X.PA.N.prefix), layout $(X.PA.N.layout)); card tokens $(nc); played-card slot " *
                    (tk[AT_PSLOT, 1] == 0 ? "empty" : string(tk[AT_PSLOT, 1])))
        for j in sortperm(lg_; rev = true)
            push!(info, @sprintf("option %d: logit %.4f%s", ac[j], lg_[j], j == ib ? "  <- pick" : ""))
        end
        dump && (D = (cards = Array(T.cards)[:, :, 1], glob = Array(T.glob)[:, 1], goal = Array(T.goal)[:, 1], bonus = Array(T.bonus)[:, 1],
                      gx = Array(T.gx)[:, 1], ids = (Array(T.goalid)[:, 1], Array(T.bonusid)[:, 1], Array(T.pendtok)[1], Array(T.ncard)[1]),
                      opt = Array(T.opt)[:, r1:r1 + nr - 1], opttok = Array(T.opttok)[r1:r1 + nr - 1], act = ac, logit = lg_))
        fill!(T.gp, Int32(0))
    elseif a == BP_RETRY
        error("row pool full ($(n) options)")
    else
        push!(info, st == 1 ? "source forced (one legal action)" : st == 3 ? "source tuned (more than $(AT_MAXOPT) options; the net's own fall-through)" :
                    a < 0 ? "source tuned (an option has no encoding; the net's own fall-through)" : "source tuned (no option row)")
        a = abs(a)
    end
    a in cands || error("pick $(a) is not a candidate")
    return a, info, D
end

function ap_handle(X, sock, netdesc)
    line = readline(sock); f = split(line)
    try
        if !isempty(f) && f[1] == "PING"
            print(sock, "PONG ", netdesc, "\nEND\n")
        elseif length(f) == 3 && f[1] == "PICK"
            nb = parse(Int, f[2]); 0 < nb <= (1 << 20) || error("bad leaf size $(nb)")
            leaf = String(read(sock, nb)); sizeof(leaf) == nb || error("connection closed inside the leaf")
            cands = parse.(Int, split(f[3], ','))
            t0 = time(); a, info = ap_pick(X, leaf, cands); t = time() - t0
            for l in info; print(sock, l, "\n"); end
            print(sock, @sprintf("time %.3f s\n", t), "ACTION ", a, "\nEND\n")
            aplog("pick ", a, " of ", f[3], @sprintf(" (%.3f s) ", t), info[findfirst(l -> startswith(l, "source"), info)])
            foreach(l -> startswith(l, "NOTE") && aplog(l), info)
        else
            error("unknown request: $(first(line, 80))")
        end
    catch e
        msg = first(replace(sprint(showerror, e), '\n' => ' '), 400)
        aplog("ERR ", msg)
        try; print(sock, "ERR ", msg, "\nEND\n"); catch; end
    end
    try; close(sock); catch; end
end

function ap_warm(X)
    S = GS(1); from_oracle!(S, X.C, 1, read_deal(joinpath(root, "data", "tables", "m0", "seed_1.deal.csv")))
    ap_pick(X, "leaf,1\n" * leaf_body(S, X.C, 1), legal_list(S, X.C, 1))
end

function main(args)
    o = Dict("--net" => "attn:" * joinpath(DP_CKPT, "attn_upF_r18"), "--port" => "9378")
    i = 1
    while i <= length(args)
        haskey(o, args[i]) || error("unknown argument $(args[i])"); o[args[i]] = args[i + 1]; i += 2
    end
    X = ap_setup(o["--net"])
    t = @elapsed ap_warm(X)
    desc = "net $(X.PA.N.prefix) layout $(X.PA.N.layout) device $(CUDA.name(CUDA.device()))"
    port = parse(Int, o["--port"])
    server = listen(ip"127.0.0.1", port)
    aplog(@sprintf("READY port %d %s hidden-information %s (warm-up %.1f s)", port, desc, HIDDEN_INFO, t))
    while true
        ap_handle(X, accept(server), desc)
    end
end

abspath(PROGRAM_FILE) == (@__FILE__) && main(ARGS)
