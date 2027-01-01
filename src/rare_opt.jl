const RR_N = 6; const RR_K = 11; const RR_LIM = 110
const RR_LAYERS = (("rr_row", RR_N), ("rr_give", 0), ("rr_gnum", BO_F + 1))
const RR_HUNT = 1; const RR_HAND = 2; const RR_TUCK = 3; const RR_GIVE = 4
function rare_table(C)
    ids = [c for c in 1:size(C, 1) if C[c, C_HAB] != 0]
    return UInt8[round(UInt8, 100 * count(c -> t + C[c, C_WING] >= RR_LIM, ids) / length(ids)) for t in 0:RR_LIM-1]
end
rare_attach(T, C) = merge(T, (rrt = CuArray(rare_table(C)),))
@generated rare_buf(T::NamedTuple{N}) where {N} = (:rrt in N) ? :(T.rrt) : :(nothing)

@inline rare_put!(::Nothing, S, C, VD, g, k) = nothing
function rare_put!(RT::AbstractArray, S, C, VD, g, k)
    gi(S, g, F_PHASE) == PH_SETUP && return nothing
    ky = gi(S, g, F_PCK); x = gi(S, g, F_PCKP); ct = gi(S, g, F_PCT); kind = 0; pc = 0; n = 0
    if ct == CT_BINARY
        if KA_DRAW0 <= ky <= KA_DRAW0 + 2
            c0, n = copt_list(S, g, KA_DRAWN_CARDS, x); n = min(n, 3); t = 0
            for i in 1:n
                c = gi(S, g, c0 + i)
                1 <= c <= size(C, 1) && (t += cv(C, c, C_WING))
            end
            kind = RR_HUNT; pc = Int(@inbounds RT[clamp(t, 0, RR_LIM - 1) + 1])
        elseif ky == KO_HAND_OR_TUCK
            kind = RR_HAND
        elseif ky == KO_ACTION && (pc_find_exact(S, g, KO_IBIS_SINGLE, x, 0) > 0 || pc_find_exact(S, g, KO_IBIS_CARDS, x, 0) > 0)
            kind = RR_TUCK
        end
    elseif ct == CT_NUMERIC
        (ky == KO_DISCARD_BONUS || ky == KO_DISCARD_BONUS1 || ky == KO_DISCARD_BONUS1 + 1 || ky == KO_DISCARD_DRAWN1 || ky == KO_DISCARD_DRAWN1 + 1) && (kind = RR_GIVE)
    end
    @inbounds VD[RR_K, k] = val_u8(kind); @inbounds VD[RR_K + 1, k] = val_u8(pc); @inbounds VD[RR_K + 2, k] = val_u8(n)
    return nothing
end

function rare_row_kernel!(X, ID, Y, VD, bi, bx, og, act, nd, r0, nr)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        for j in 1:RR_N
            X[j, i] = 0f0
        end
        for j in 1:BO_F
            Y[j, i] = 0f0
        end
        ID[i] = Int32(0)
        k = clamp(Int(og[r0 + i]), 1, nd); a = Int(act[r0 + i]); kind = Int(VD[RR_K, k]); yes = a == A_YES; no = a == A_NO
        if kind == RR_HUNT && (yes || no)
            q = Float32(VD[RR_K + 1, k]) / 100f0; n = Float32(VD[RR_K + 2, k])
            X[1, i] = 1f0
            yes && (X[2, i] = q; X[4, i] = (1f0 - q) * (n + 1f0) / 3f0)
            no && (X[3, i] = n / 3f0)
        elseif (kind == RR_HAND || kind == RR_TUCK) && (yes || no)
            X[(kind == RR_HAND) == yes ? 5 : 6, i] = 1f0
        elseif kind == RR_GIVE && A_NUMERIC <= a <= A_NUMERIC + BO_N - 1
            v = a - A_NUMERIC + 1; id = Int(bi[v, k])
            if id > 0
                ID[i] = Int32(id)
                for j in 1:BO_F
                    Y[j, i] = Float32(bx[j, v, k])
                end
            end
        end
    end
    return nothing
end
function rare_rows(A, T, nd, r0, nr)
    vd = val_need(A, T)[2]; bi, bx = bopt_need(A, T)
    X = CuArray{Float32}(undef, RR_N, nr); ID = CuArray{Int32}(undef, nr); Y = CuArray{Float32}(undef, BO_F, nr)
    @cuda threads = 256 blocks = cld(nr, 256) rare_row_kernel!(X, ID, Y, vd, bi, bx, T.og, T.act, nd, r0, nr)
    return A.w["rr_give.W"] * bopt_vec(A, ID, Y), A.w["rr_row.W"] * X .+ A.w["rr_gnum.W"] * vcat(reshape(Float32.(ID .> Int32(0)), 1, nr), Y)
end
