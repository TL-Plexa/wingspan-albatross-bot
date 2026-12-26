include(joinpath(@__DIR__, "policy.jl"))
include(joinpath(@__DIR__, "policy_batched.jl"))
include(joinpath(@__DIR__, "line_plan.jl"))

const PLAYOUT_STATE = Int32(0)
const SKIP_ONE = get(ENV, "WZ_SKIP_ONE", "0") == "1"
SKIP_ONE && println(stderr, "play-out slots: one-option decisions skip the net (WZ_SKIP_ONE)")

@inline function reshuffle_game_rng!(S, g)
    return nothing
end

function resample_hidden!(S, g, p)
    o = opp(p)
    oc = FANPACKS ? offered_card(S, g) : 0
    (oc > 0 && hk_known(S, g, oc)) && (oc = 0)
    oc > 0 && hk_set!(S, g, oc)
    n = gi(S, g, F_DECK_N); h0 = gi(S, g, F_DECK_HEAD); nh = 0
    for k in 1:n
        si!(S, g, iDECK(k), gi(S, g, iDECK(h0 + k - 1)))
    end
    for k in n+1:h0+n-1
        si!(S, g, iDECK(k), 0)
    end
    for k in 1:gi(S, g, iHLEN(o))
        c = gi(S, g, iHAND(o, k))
        hk_known(S, g, c) && continue
        nh += 1; si!(S, g, iDECK(n + nh), c)
    end
    nt = 0
    if TEMP_CARDS && gi(S, g, F_CUR) == o
        for j in 1:TEMP_CAP
            c = gi(S, g, iTEMP(j)) & TEMP_ID
            c == 0 && break
            hk_known(S, g, c) && continue
            nt += 1
            si!(S, g, iDECK(n + nh + nt), c)
        end
    end
    nl = lists_to_pool!(S, g, o, T_LCARD, n + nh + nt)
    m = n + nh + nt + nl
    K = m - n
    t = FANPACKS && gi(S, g, F_FAN_TOPP) == p ? min(gi(S, g, F_FAN_TOPN), n) : 0
    for x in t:-1:1
        a = gi(S, g, iDECK(x)); si!(S, g, iDECK(x), gi(S, g, iDECK(K + x))); si!(S, g, iDECK(K + x), a)
    end
    for i0 in m-t:-1:2
        j = rng_range!(S, g, U_RNG, 1, i0)
        i = i0 <= K ? i0 : i0 + t; j > K && (j += t)
        a = gi(S, g, iDECK(i)); si!(S, g, iDECK(i), gi(S, g, iDECK(j))); si!(S, g, iDECK(j), a)
    end
    u = 0
    for k in 1:gi(S, g, iHLEN(o))
        hk_known(S, g, gi(S, g, iHAND(o, k))) && continue
        u += 1; si!(S, g, iHAND(o, k), gi(S, g, iDECK(u)))
        si!(S, g, iDECK(u), 0)
    end
    if nt > 0
        for j in 1:TEMP_CAP
            v = gi(S, g, iTEMP(j)); c = v & TEMP_ID
            c == 0 && break
            hk_known(S, g, c) && continue
            u += 1; si!(S, g, iTEMP(j), v - c + gi(S, g, iDECK(u)))
            si!(S, g, iDECK(u), 0)
        end
    end
    nl > 0 && lists_from_pool!(S, g, o, T_LCARD, nh + nt)
    si!(S, g, F_DECK_HEAD, nh + nt + nl + 1); si!(S, g, F_DECK_N, n)
    nb = gi(S, g, F_BDECK_N); nbo = 0
    for k in 1:gi(S, g, iBONLEN(o))
        FANPACKS && fan_bonus_known(S, g, gi(S, g, iBON(o, k))) && continue
        nbo += 1; si!(S, g, iBDECKA(nb + nbo), gi(S, g, iBON(o, k)))
    end
    nlb = lists_to_pool!(S, g, o, T_LBONUS, nb + nbo)
    m = nb + nbo + nlb
    for i in m:-1:2
        j = rng_range!(S, g, U_RNG, 1, i)
        a = gi(S, g, iBDECKA(i)); si!(S, g, iBDECKA(i), gi(S, g, iBDECKA(j))); si!(S, g, iBDECKA(j), a)
    end
    u = 0
    for k in 1:gi(S, g, iBONLEN(o))
        FANPACKS && fan_bonus_known(S, g, gi(S, g, iBON(o, k))) && continue
        u += 1; si!(S, g, iBON(o, k), gi(S, g, iBDECKA(u)))
    end
    nlb > 0 && lists_from_pool!(S, g, o, T_LBONUS, nbo)
    for k in 1:nb
        si!(S, g, iBDECKA(k), gi(S, g, iBDECKA(nbo + nlb + k)))
    end
    for k in nb+1:m
        si!(S, g, iBDECKA(k), 0)
    end
    oc > 0 && hk_clear!(S, g, oc)
    return nothing
end

function random_policy_dev(S, C, g)
    m = legal_mask(S, C, g)
    n = count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3])
    n == 0 && return 0
    r = rng_range!(S, g, U_RNG, 0, n)
    for w in 1:3
        x = @inbounds m[w]
        c = count_ones(x)
        if r < c
            for b in 0:63
                if (x >> b) & 1 == 1
                    r == 0 && return 64 * (w - 1) + b + 1
                    r -= 1
                end
            end
        end
        r -= c
    end
    return 0
end

mutable struct FastPolicy
    P::Any; Wh::Any; gpu::Bool
    cap::Int; Pd::Any; W::Any; B::Any
end
const CKPT_DIR = get(ENV, "WINGSPAN_CKPT", normpath(joinpath(@__DIR__, "..", "net")))
fp_weights_path(w) = abspath(dirname(w) == "" ? joinpath(CKPT_DIR, w) : w)
function fast_policy(gpu = false; weights = joinpath(CKPT_DIR, "fast_policy_v4_ctx74_h256.json"),
                     tuned = joinpath(CKPT_DIR, "tuned_tags.json"))
    C = load_card_table()
    P = load_policy_tables(load_tuned_params(tuned), size(C, 1))
    fp = FastPolicy(P, load_fast_weights(weights, 1), gpu, 0, gpu ? policy_to_device(P) : P, nothing, nothing)
    return ensure_slots!(fp, 1)
end
function ensure_slots!(fp::FastPolicy, n)
    n <= fp.cap && return fp
    fp.cap = n
    W = PW(fp.Wh.w, fp.Wh.off, zeros(Float32, fp.gpu ? XWB : XW, n))
    fp.W = fp.gpu ? weights_to_device(W) : W
    fp.gpu && (fp.B = bp_to_device(bp_build(fp.Wh, fp.P, n)))
    return fp
end
function (fp::FastPolicy)(S, C, g)
    m = legal_mask(S, C, g)
    (m[1] | m[2] | m[3]) == 0 && return 0
    return fast_action(S, C, fp.P, fp.W, g, m)
end

const DEVICE_POLICIES = Dict{String, Any}("random" => (gpu; kw...) -> random_policy_dev, "fast" => fast_policy)
function device_policy(name, gpu = false; kw...)
    haskey(DEVICE_POLICIES, name) || error("no device policy \"$(name)\" (registered: $(join(keys(DEVICE_POLICIES), ", ")))")
    return DEVICE_POLICIES[name](gpu; kw...)
end

function start_job!(S, C, LS, g, l, p, a, s)
    for f in 1:NF
        @inbounds S.I[g, f] = LS.I[l, f]
    end
    for w in 1:NU
        @inbounds S.U[g, w] = LS.U[l, w]
    end
    @inbounds S.U[g, U_RNG] = s
    if a != PLAYOUT_STATE
        resample_hidden!(S, g, p)
        if a > 0
            apply!(S, C, g, a)
            reshuffle_game_rng!(S, g)
        end
    end
    return nothing
end

function playout_job!(S, C, LS, g, l, p, a, s, pol, max_steps, L = nothing)
    start_job!(S, C, LS, g, l, p, a, s)
    L === nothing || line_reset!(L, g)
    n = 0
    while gi(S, g, F_OVER) == 0 && n < max_steps
        b = L === nothing ? pol(S, C, g) : line_policy(S, C, L, g, pol)
        b == 0 && break
        apply!(S, C, g, b)
        n += 1
        reshuffle_game_rng!(S, g)
    end
    L === nothing || line_final!(S, C, L, g, p)
    return calculate_score(S, C, g, p) - calculate_score(S, C, g, opp(p)), n
end

function playout_kernel!(S, C, LS, JL, JP, JA, JS, M, NS, pol, max_steps)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(JL) && return nothing
    m, n = playout_job!(S, C, LS, g, Int(JL[g]), Int(JP[g]), Int(JA[g]), JS[g], pol, max_steps)
    @inbounds M[g] = m; @inbounds NS[g] = n
    return nothing
end

function bp_start_kernel!(S, C, LS, JL, JP, JA, JS, steps, done, B, L = nothing)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(JL) && return nothing
    start_job!(S, C, LS, g, Int(JL[g]), Int(JP[g]), Int(JA[g]), JS[g])
    L === nothing || line_reset!(L, g)
    @inbounds steps[g] = 0; @inbounds done[g] = 0; @inbounds B.gp[g, 1] = 0
    return nothing
end

function bp_playout_kernel!(S, C, P, W, B, steps, done, nmax, max_steps, L = nothing)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(steps) && return nothing
    @inbounds done[g] != 0 && return nothing
    bp_playout_slot!(S, C, P, W, B, steps, done, g, nmax, max_steps, L)
    return nothing
end

@inline function bp_playout_slot!(S, C, P, W, B, steps, done, g, nmax, max_steps, L = nothing)
    n = Int(@inbounds steps[g])
    if bp_pending(B, g)
        apply!(S, C, g, bp_finish(S, C, P, W, B, g)); reshuffle_game_rng!(S, g); n += 1
    end
    s = 0; m = (UInt64(0), UInt64(0), UInt64(0))
    for _ in 1:nmax
        if n >= max_steps || gi(S, g, F_OVER) != 0
            @inbounds done[g] = Int32(1); break
        end
        m = legal_mask(S, C, g)
        if (m[1] | m[2] | m[3]) == 0
            @inbounds done[g] = Int32(1); break
        end
        if L !== nothing
            fa, m = line_decide!(S, C, L, g, m)
            if fa != 0
                apply!(S, C, g, fa); reshuffle_game_rng!(S, g); n += 1
                continue
            end
        end
        if SKIP_ONE && count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3]) == 1
            apply!(S, C, g, first_legal(m)); reshuffle_game_rng!(S, g); n += 1
            continue
        end
        s = bp_slot(S, W, g)
        s != 0 && break
        xs!(W, g, X_SN, 0f0)
        apply!(S, C, g, tuned_action(S, C, P, g, m)); reshuffle_game_rng!(S, g); n += 1
    end
    if s != 0
        a = bp_submit_net!(S, C, P, W, B, g, m, s)
        (a == 0 || a == BP_RETRY) || (apply!(S, C, g, abs(a)); reshuffle_game_rng!(S, g); n += 1)
    end
    @inbounds steps[g] = n
    return nothing
end

function bp_score_kernel!(S, C, JP, steps, M, NS, L = nothing)
    g = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    g > length(JP) && return nothing
    p = Int(JP[g])
    L === nothing || line_final!(S, C, L, g, p)
    @inbounds M[g] = calculate_score(S, C, g, p) - calculate_score(S, C, g, opp(p)); @inbounds NS[g] = steps[g]
    return nothing
end

const PO_CHUNK = 40
const PO_MAXREGS = 128

function playout_batched!(S, C, LS, JL, JP, JA, JS, M, NS, fp::FastPolicy, max_steps, threads, L = nothing)
    n = length(JL)
    ensure_slots!(fp, n)
    B = fp.B
    copyto!(view(B.bo, :, B_CAP), Int32[bp_caps(n)...])
    steps = CUDA.zeros(Int32, n); done = CUDA.zeros(Int32, n)
    nb = cld(n, threads)
    @cuda threads = threads blocks = nb bp_start_kernel!(S, C, LS, JL, JP, JA, JS, steps, done, B, L)
    rounds = 0
    while true
        @cuda threads = threads blocks = nb maxregs = PO_MAXREGS bp_playout_kernel!(S, C, fp.Pd, fp.W, B, steps, done, PO_CHUNK, max_steps, L)
        bp_net!(B, n)
        rounds += 1
        rounds % 4 == 0 && sum(done) == n && break
    end
    @cuda threads = threads blocks = nb bp_score_kernel!(S, C, JP, steps, M, NS, L)
    CUDA.synchronize()
    return M
end

function playout_batch!(S, C, LS, JL, JP, JA, JS, M, NS; pol = random_policy_dev, max_steps = 20000, threads = 128, L = nothing)
    n = length(JL)
    n <= ngames(S) || error("batch of $(n) jobs needs $(n) game slots, S has $(ngames(S))")
    (L === nothing || (pol isa FastPolicy && size(L, 1) == n && size(L, 2) == NL)) || error("plans need a FastPolicy and an n x $(NL) plan matrix")
    if S.I isa CuArray
        n == 0 && return M
        if pol isa FastPolicy
            pol.gpu || error("a FastPolicy built for the CPU cannot run a GPU batch")
            return playout_batched!(S, C, LS, JL, JP, JA, JS, M, NS, pol, max_steps, threads, L)
        end
        @cuda threads = threads blocks = cld(n, threads) playout_kernel!(S, C, LS, JL, JP, JA, JS, M, NS, pol, max_steps)
        CUDA.synchronize()
    else
        pol isa FastPolicy && ensure_slots!(pol, n)
        for g in 1:n
            M[g], NS[g] = playout_job!(S, C, LS, g, JL[g], JP[g], JA[g], JS[g], pol, max_steps, L)
        end
    end
    return M
end
