function bf_net_order(prefix::AbstractString)
    man = JSON3.read(read(prefix * ".json", String))
    return Int(get(man.cfg, :bird_first, 0))
end

function bf_check!(pol, order::Integer)
    order in (0, 1) || error("play order $(order): 0 (habitat first, today's) or 1 (bird first)")
    if pol.kind == DP_ATTN
        n = bf_net_order(pol.N.prefix)
        n == order || error("$(pol.spec): a $(n == 1 ? "bird-first" : "habitat-first") net (cfg bird_first $(n)) told to play order $(order) (--order flags)")
    else
        order == 0 || error("$(pol.spec): a plain net plays today's order only")
    end
    return nothing
end

bf_set_order!(S, g, o1::Integer, o2::Integer) = si!(S, g, F_ORDER, o1 + 2 * o2)

function bf_order_arg(args, k)
    i = findfirst(==(k), args)
    v = i === nothing ? "0" : args[i + 1]
    v in ("0", "1") || error("$(k) $(v): 0 or 1")
    return parse(Int, v)
end

const BC_G = 1; const BC_STEP = 2; const BC_KIND = 3; const BC_ANS = 4; const BC_R0 = 5; const BC_NR = 6; const BC_PL = 7
const BC_RND = 8; const BC_OK = 9; const BC_NF = 9
const BCS_OVF_DEC = 1; const BCS_OVF_ROW = 2; const BCS_ONE_BIRD = 3; const BCS_ONE_HAB = 4; const BCS_NOROW = 5
const BCS_ANS_ILLEGAL = 6; const BCS_NOENC = 7; const BCS_PLAYS = 8; const BCS_N = 8

function bc_buffers(G::Integer, card_row::Vector{Int16})
    T = at_buffers(2 * G, card_row; cap = max(12 * G, 256))
    return (T = T, M = CUDA.zeros(Int32, BC_NF, 2 * G), st = CUDA.zeros(Int32, BCS_N))
end

@noinline function bc_copy!(S, C, P, W, BC, g, a, n)
    gi(S, g, F_PHASE) == PH_BIRD_SEL || return nothing
    p = gi(S, g, F_CUR)
    bird_first(S, g, p) && return nothing
    (A_BIRD_SEL <= a <= A_BIRD_SEL + 39) || return nothing
    h0 = gi(S, g, F_PPB_HAB); i0 = gi(S, g, F_PPB_HIDX); o0 = gi(S, g, F_ORDER)
    CUDA.atomic_add!(pointer(BC.st, BCS_PLAYS), Int32(1))
    si!(S, g, F_ORDER, o0 | (1 << (p - 1)))
    si!(S, g, F_PPB_HAB, 0); si!(S, g, F_PPB_HIDX, -1)
    bc_put!(S, C, P, W, BC, g, n, p, 1, a)
    si!(S, g, F_PPB_HIDX, a - A_BIRD_SEL); si!(S, g, F_PHASE, PH_HAB_SEL)
    bc_put!(S, C, P, W, BC, g, n, p, 2, A_HAB_SEL + h0 - 1)
    si!(S, g, F_PHASE, PH_BIRD_SEL); si!(S, g, F_PPB_HAB, h0); si!(S, g, F_PPB_HIDX, i0); si!(S, g, F_ORDER, o0)
    return nothing
end

function bc_put!(S, C, P, W, BC, g, n, p, kind, ans)
    T = BC.T
    m = legal_mask(S, C, g)
    lg(m, ans) || (CUDA.atomic_add!(pointer(BC.st, BCS_ANS_ILLEGAL), Int32(1)); return nothing)
    if count_ones(m[1]) + count_ones(m[2]) + count_ones(m[3]) < 2
        CUDA.atomic_add!(pointer(BC.st, kind == 1 ? BCS_ONE_BIRD : BCS_ONE_HAB), Int32(1)); return nothing
    end
    key = at_key(gi(S, g, F_PHASE)); nr = bp_count(S, g, p, m, at_slot(key))
    (2 <= nr <= AT_MAXOPT) || (CUDA.atomic_add!(pointer(BC.st, BCS_NOROW), Int32(1)); return nothing)
    r0 = Int(CUDA.atomic_add!(pointer(T.cnt, 2), Int32(nr)))
    r0 + nr > length(T.act) && (CUDA.atomic_add!(pointer(BC.st, BCS_OVF_ROW), Int32(1)); return nothing)
    k = Int(CUDA.atomic_add!(pointer(T.cnt, 1), Int32(1))) + 1
    k > size(BC.M, 2) && (CUDA.atomic_add!(pointer(BC.st, BCS_OVF_DEC), Int32(1)); return nothing)
    o = opp(p)
    nc = at_tokens!(S, C, P, W, T, g, k, p, o)
    ok = at_rows!(S, C, P, W, T, g, m, p, o, key, k, r0, nr, nc)
    ok || CUDA.atomic_add!(pointer(BC.st, BCS_NOENC), Int32(1))
    @inbounds begin
        BC.M[BC_G, k] = Int32(g); BC.M[BC_STEP, k] = Int32(n); BC.M[BC_KIND, k] = Int32(kind); BC.M[BC_ANS, k] = Int32(ans)
        BC.M[BC_R0, k] = Int32(r0); BC.M[BC_NR, k] = Int32(nr); BC.M[BC_PL, k] = Int32(p); BC.M[BC_RND, k] = Int32(gi(S, g, F_ROUND))
        BC.M[BC_OK, k] = Int32(ok ? 1 : 0)
    end
    return nothing
end
