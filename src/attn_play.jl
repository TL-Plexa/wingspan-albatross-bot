include(joinpath(@__DIR__, "attn_net.jl"))
include(joinpath(@__DIR__, "attn_tokens.jl"))
include(joinpath(@__DIR__, "power_light.jl"))
include(joinpath(@__DIR__, "plan_code.jl"))
include(joinpath(@__DIR__, "key_id.jl"))
include(joinpath(@__DIR__, "bonus_opt.jl"))
include(joinpath(@__DIR__, "card_opt.jl"))
include(joinpath(@__DIR__, "fan_opt.jl"))
include(joinpath(@__DIR__, "gift_opt.jl"))
include(joinpath(@__DIR__, "val_opt.jl"))
include(joinpath(@__DIR__, "form_key.jl"))
include(joinpath(@__DIR__, "rare_opt.jl"))
include(joinpath(@__DIR__, "row_payoff.jl"))

const DP_PLAIN = 1; const DP_ATTN = 2
const DP_MAXREGS = 128
const DP_CKPT = get(ENV, "WINGSPAN_CKPT", normpath(joinpath(@__DIR__, "..", "net")))
dp_path(x) = abspath(dirname(x) == "" ? joinpath(DP_CKPT, x) : x)

struct DevPol
    kind::Int
    spec::String
    W::Any
    B::Any
    N::Any
    T::Any
end

function dev_policy(spec::AbstractString, G::Integer, P, C, Xd)
    kind = String(split(spec, ':'; limit = 2)[1]); rest = length(spec) > length(kind) ? spec[length(kind) + 2:end] : ""
    if kind == "fast"
        path = dp_path(rest)
        Wh = load_fast_weights(path, 1)
        W = PW(CuArray(Wh.w), CuArray(Wh.off), Xd)
        N = nothing; T = at_buffers(1, Int16[0]); B = bp_to_device(bp_build(Wh, P, G))
        return DevPol(DP_PLAIN, String(spec), W, B, N, T)
    elseif kind == "attn"
        pre = dp_path(replace(rest, r"\.(pt|json|f32)$" => ""))
        k = String(get(JSON3.read(read(pre * ".json", String)), :kind, "policy"))
        k == "policy" || error("$(spec): $(pre).json is a $(k) export, not a policy net (a value net goes to --leaf value:EXPORT)")
        N = at_load(pre)
        at_pool_guard(N.card_row, size(N.w["tstatic"], 2), C, pre)
        W = PW(CuArray(Float32[0f0]), CuArray(zeros(Int32, 5, NOFF)), Xd)
        B = bp_to_device(bp_build(no_weights(1), P, 1))
        T = at_buffers(G, N.card_row)
        N.light && (T = pl_attach(T, G))
        N.plan && (T = pln_attach(T, G))
        N.key > 0 && (T = kid_attach(T, G))
        N.bopt && (T = bopt_attach(T, G))
        N.copt && (T = copt_attach(T, G, N.cofix))
        N.fan && (T = fan_attach(T, G, N.fanfix))
        N.gift && (T = gift_attach(T, G))
        N.val && (T = val_attach(T, G, C))
        N.form && (T = form_attach(T))
        N.rare && (T = rare_attach(T, C))
        N.payoff && (T = payoff_attach(T, C))
        return DevPol(DP_ATTN, String(spec), W, B, N, T)
    end
    error("policy spec $(spec): expected fast:NET.json or attn:EXPORT")
end

@inline function dp_mix(x::UInt64)
    z = x + 0x9e3779b97f4a7c15
    z = (z ⊻ (z >> 30)) * 0xbf58476d1ce4e5b9
    z = (z ⊻ (z >> 27)) * 0x94d049bb133111eb
    return z ⊻ (z >> 31)
end
const DP_SLOGN = 16

function dp_soft(G; temp = 0f0, sw = zeros(UInt64, G), log::Bool = false)
    Gl = log ? G : 1
    return (temp = Float32(temp), sw = CuArray(sw), st = CUDA.zeros(Int32, 2), slog = CUDA.zeros(Int16, DP_SLOGN, 2, Gl),
            scnt = CUDA.zeros(Int16, 2, Gl), logon = log)
end

@inline function dp_soft_row(T, g, temp, sw, n)
    r1 = Int(@inbounds T.gp[g, 2]); no = Int(@inbounds T.gp[g, 3])
    h = dp_mix(sw ⊻ dp_mix(UInt64(n)))
    br, best, tr, top = 0, -Inf32, 0, -Inf32; j = 0
    for r in r1:r1 + no - 1
        l = @inbounds T.logit[r]
        l == -Inf32 && continue
        l > top && (top = l; tr = r)
        u = (Float32(dp_mix(h + UInt64(j)) >> 40) + 0.5f0) * 5.9604645f-8; j += 1
        sc = l / temp - log(-log(u))
        sc > best && (best = sc; br = r)
    end
    return br, tr
end

function dp_finish(S, C, P, T, g, SP, n, temp = SP.temp, si = 1)
    no = Int(@inbounds T.gp[g, 3])
    (temp > 0f0 && no > 1) || return at_finish(S, C, P, T, g)
    @inbounds T.gp[g, 1] = Int32(0)
    br, tr = dp_soft_row(T, g, temp, @inbounds(SP.sw[g]), n)
    best_a = br > 0 ? Int(@inbounds T.act[br]) : 0; top_a = tr > 0 ? Int(@inbounds T.act[tr]) : 0
    best_a > 0 || return tuned_action(S, C, P, g, legal_mask(S, C, g))
    CUDA.atomic_add!(pointer(SP.st, si), Int32(1))
    best_a != top_a && CUDA.atomic_add!(pointer(SP.st, si + 1), Int32(1))
    return best_a
end

@inline function dp_step!(S, C, g, a, SP)
    if SP.logon && gi(S, g, F_PHASE) == PH_SETUP
        p = gi(S, g, F_SETUP_P); j = Int(@inbounds SP.scnt[p, g]) + 1
        j <= DP_SLOGN && (@inbounds SP.slog[j, p, g] = Int16(a))
        @inbounds SP.scnt[p, g] = Int16(j)
    end
    step!(S, C, g, a)
end

function dp_play_kernel!(S, C, P, Wa, Ba, Ta, Wb, Bb, Tb, ka, kb, seat, steps, done, nmax, max_steps, SP)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(steps) && return nothing
    @inbounds done[g] != 0 && return nothing
    n = Int(@inbounds steps[g])
    if ka == DP_PLAIN && bp_pending(Ba, g)
        dp_step!(S, C, g, bp_finish(S, C, P, Wa, Ba, g), SP); n += 1
    elseif kb == DP_PLAIN && bp_pending(Bb, g)
        dp_step!(S, C, g, bp_finish(S, C, P, Wb, Bb, g), SP); n += 1
    elseif ka == DP_ATTN && at_pending(Ta, g)
        dp_step!(S, C, g, dp_finish(S, C, P, Ta, g, SP, n), SP); n += 1
    elseif kb == DP_ATTN && at_pending(Tb, g)
        dp_step!(S, C, g, dp_finish(S, C, P, Tb, g, SP, n), SP); n += 1
    end
    s = 0; sp = 1; m = (UInt64(0), UInt64(0), UInt64(0))
    for _ in 1:nmax
        if n >= max_steps || gi(S, g, F_OVER) != 0
            @inbounds done[g] = Int32(1); break
        end
        m = legal_mask(S, C, g)
        if (m[1] | m[2] | m[3]) == 0
            @inbounds done[g] = Int32(1); break
        end
        sp = Int(@inbounds seat[g, acting_player(S, g)])
        if (sp == 1 ? ka : kb) == DP_PLAIN
            s = bp_slot(S, sp == 1 ? Wa : Wb, g)
            s != 0 && break
            xs!(Wa, g, X_SN, 0f0)
            dp_step!(S, C, g, tuned_action(S, C, P, g, m), SP); n += 1
        else
            if count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3]) == 1
                dp_step!(S, C, g, first_legal(m), SP); n += 1
                continue
            end
            s = -1; break
        end
    end
    if s != 0
        a = s > 0 ? (sp == 1 ? bp_submit_net!(S, C, P, Wa, Ba, g, m, s) : bp_submit_net!(S, C, P, Wb, Bb, g, m, s)) :
                    (sp == 1 ? at_submit!(S, C, P, Wa, Ta, g, m) : at_submit!(S, C, P, Wb, Tb, g, m))
        (a == 0 || a == BP_RETRY) || (dp_step!(S, C, g, abs(a), SP); n += 1)
    end
    @inbounds steps[g] = n
    return nothing
end

dp_net!(p::DevPol, G; hook = nothing) = p.kind == DP_PLAIN ? (bp_net!(p.B, G); 0) : at_net!(p.N, p.T; hook)

function dp_play!(Sd, Cd, Pd, pa::DevPol, pb::DevPol, seat, G; max_steps = 20000, nmax = 40, threads = 128, hook = nothing, soft = nothing)
    steps = CUDA.zeros(Int32, G); done = CUDA.zeros(Int32, G); rounds = 0
    SP = soft === nothing ? dp_soft(1) : soft
    ha = hook === nothing ? nothing : (T, nd, R) -> hook("A", T, nd, R)
    hb = hook === nothing ? nothing : (T, nd, R) -> hook("B", T, nd, R)
    while true
        @cuda threads = threads blocks = cld(G, threads) maxregs = DP_MAXREGS dp_play_kernel!(Sd, Cd, Pd, pa.W, pa.B, pa.T, pb.W, pb.B, pb.T,
                                                                                            pa.kind, pb.kind, seat, steps, done, nmax, max_steps, SP)
        val_fill!(pa, Sd, Cd, Pd, G); val_fill!(pb, Sd, Cd, Pd, G)
        dp_net!(pa, G; hook = ha); dp_net!(pb, G; hook = hb)
        rounds += 1
        rounds % 8 == 0 && sum(done) == G && break
        rounds > 10 * max_steps && error("dp_play!: $(rounds) rounds, games not done")
    end
    return Array(steps), rounds
end
