const BO_N = 10
const BO_F = 7
const BO_IDS = 43

bopt_attach(T, G::Integer) = merge(T, (boid = CUDA.zeros(Int8, BO_N, G), bonum = CUDA.zeros(Float16, BO_F, BO_N, G)))

@inline function bopt_list(S, g, key, pfx)
    i = pc_find_exact(S, g, key, pfx, 0)
    (i > 0 && gi(S, g, iPCT(i)) == T_LBONUS) || return 0, 0
    return iPCL(gi(S, g, iPCV(i))), gi(S, g, iPCLEN(i))
end

@inline function bopt_src(S, g, p)
    k = gi(S, g, F_PCK)
    (k > KB_BASE && gi(S, g, F_PCT) == CT_NUMERIC) || return 0, 0
    x = gi(S, g, F_PCKP)
    if k == K_KEEP_BONUS
        c, n = bopt_list(S, g, K_DRAWN_BONUS, x)
        n > 0 && return c, n
        return bopt_list(S, g, KE_BONUS_CARDS, x)
    elseif k == KO_KEEP_BONUS
        return bopt_list(S, g, KO_DRAWN_BONUS, x)
    elseif k == KO_KEEP_BONUS_CARD
        c, n = bopt_list(S, g, KO_TEMP_BONUS, x)
        n > 0 && return c, n
        return bopt_list(S, g, KO_DRAWN_BONUS, x)
    elseif k == KA_KEEP_BONUS
        c, n = bopt_list(S, g, KA_DRAWN_BONUS, x)
        n > 0 && return c, n
        return bopt_list(S, g, KA_BONUS_CARDS, x)
    elseif k == KA_OPP_KEEP_BONUS
        return bopt_list(S, g, KA_OPP_BONUS, x)
    elseif k == KA_COPY_CARD
        return iBON(opp(p), 0), gi(S, g, iBONLEN(opp(p)))
    elseif k == KA_SCORE_CARD || k == KO_DISCARD_BONUS || k == KO_DISCARD_BONUS1 || k == KO_DISCARD_BONUS1 + 1
        return iBON(p, 0), gi(S, g, iBONLEN(p))
    elseif k == KO_DISCARD_DRAWN1 || k == KO_DISCARD_DRAWN1 + 1
        i = pc_find_exact(S, g, KO_NUM_DRAWN, x, 0)
        i > 0 || return 0, 0
        r = gi(S, g, iPCV(i)) - (k - KO_DISCARD_DRAWN1); l = gi(S, g, iBONLEN(p))
        (1 <= r <= l) || return 0, 0
        return iBON(p, l - r), r
    elseif k == KO_KEEP_CARD
        pc_find_exact(S, g, KO_AVAILABLE_COUNT, x, 0) > 0 || return 0, 0
        return iBDISC(0), gi(S, g, F_BDISC_N)
    end
    return 0, 0
end

@inline function bopt_kept(S, g)
    gi(S, g, F_PCK) == KO_KEEP_BONUS_CARD || return 0
    x = gi(S, g, F_PCKP)
    pc_find_exact(S, g, KO_DRAWN_BONUS, x, 0) > 0 || return 0
    i = pc_find_exact(S, g, KO_KEEP_BONUS, x, 0)
    (i > 0 && gi(S, g, iPCT(i)) == T_INT) || return 0
    return gi(S, g, iPCV(i)) + 1
end
@inline function bopt_fit(S, P, g, p, b)
    nh = 0; nt = 0
    for i in 1:gi(S, g, iHLEN(p))
        qual_bonus(P, hand_card(S, g, p, i), b) && (nh += 1)
    end
    for i in 1:3
        c = gi(S, g, iTRAY(i))
        (c != 0 && qual_bonus(P, c, b)) && (nt += 1)
    end
    return nh, nt
end

@inline function bopt_nums!(S, C, P, BX, g, k, p, v, b)
    need, pts = at_btier(S, C, P, g, p, b); nh, nt = bopt_fit(S, P, g, p, b)
    @inbounds begin
        BX[1, v, k] = at_f16(Float32(fp_bonus_count(S, C, g, p, b)) / 8f0); BX[2, v, k] = at_f16(Float32(bonus_score(S, C, g, p, b)) / 8f0)
        BX[3, v, k] = at_f16(Float32(need) / 8f0); BX[4, v, k] = at_f16(Float32(pts) / 8f0)
        BX[5, v, k] = at_f16(Float32(pbv(P, b, PB_SMUL)) / 3f0)
        BX[6, v, k] = at_f16(Float32(nh) / 5f0); BX[7, v, k] = at_f16(Float32(nt) / 3f0)
    end
    return nothing
end
function bopt_put!(S, C, P, BI::AbstractArray, BX, g, k, p)
    @inbounds for v in 1:BO_N
        BI[v, k] = Int8(0)
        for j in 1:BO_F
            BX[j, v, k] = zero(Float16)
        end
    end
    c0, n = bopt_src(S, g, p)
    n > 0 || return nothing
    cp = gi(S, g, F_PCK) == KA_COPY_CARD; m = vca_mask(S, g); kv = bopt_kept(S, g)
    for v in 1:min(n, BO_N)
        on = lg(m, A_NUMERIC + v - 1)
        (on || v == kv) || continue
        b = gi(S, g, c0 + v)
        (1 <= b <= BO_IDS) || continue
        @inbounds BI[v, k] = (on ? b : -b) % Int8
        held = false
        if cp
            for i in 1:gi(S, g, iBONLEN(p))
                gi(S, g, iBON(p, i)) == b && (held = true)
            end
        end
        held && continue
        bopt_nums!(S, C, P, BX, g, k, p, v, b)
    end
    return nothing
end

function bopt_vec(A, id, x)
    w = A.w
    u = ((w["stem_bonus.W"][:, 1:2] * x[1:2, :] .+ w["stem_bonus.b"]) .+ at_cols(w["bonus_emb"], id .+ Int32(1))) .+ w["stem_btier.W"] * x[3:5, :]
    return u .* reshape(Float32.(id .> Int32(0)), 1, length(id))
end
function bopt_row_kernel!(ID, X, bi, bx, og, act, nd, r0, nr)
    i = (blockIdx().x - 1) * blockDim().x + threadIdx().x
    i > nr && return nothing
    @inbounds begin
        k = clamp(Int(og[r0 + i]), 1, nd); v = Int(act[r0 + i]) - A_NUMERIC + 1
        id = 1 <= v <= BO_N ? max(Int32(bi[v, k]), Int32(0)) : Int32(0)
        ID[i] = id
        for j in 1:BO_F
            X[j, i] = id > Int32(0) ? Float32(bx[j, v, k]) : 0f0
        end
    end
    return nothing
end
bopt_need(A, T) = (b = bopt_bufs(T); b[1] === nothing && error("$(A.prefix): a bonus-option net needs token buffers with the bonus options (src/attn_play.jl dev_policy, bopt_attach)"); b)
function bopt_global(A, T, lo, hi)
    bi, bx = bopt_need(A, T); n = hi - lo + 1
    id = vec(Int32.(bi[:, lo:hi]))
    u = bopt_vec(A, abs.(id), reshape(Float32.(bx[:, :, lo:hi]), BO_F, BO_N * n))
    part(on) = reshape(sum(reshape(u .* reshape(Float32.(on), 1, BO_N * n), A.d, BO_N, n); dims = 2), A.d, n)
    return A.w["bopt_glob.W"] * part(id .> Int32(0)) .+ A.w["bopt_kept.W"] * part(id .< Int32(0))
end
function bopt_rows(A, T, nd, r0, nr)
    bi, bx = bopt_need(A, T)
    ID = CuArray{Int32}(undef, nr); X = CuArray{Float32}(undef, BO_F, nr)
    @cuda threads = 256 blocks = cld(nr, 256) bopt_row_kernel!(ID, X, bi, bx, T.og, T.act, nd, r0, nr)
    return A.w["bopt_link.W"] * bopt_vec(A, ID, X), A.w["bopt_num.W"] * vcat(reshape(Float32.(ID .> Int32(0)), 1, nr), X)
end
