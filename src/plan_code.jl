const PLN_N = 9
const PLN_IN = 2 * PLN_N
const PLN_COND = 2
@inline pln_round(e) = e <= 4 ? e : e <= 8 ? e - 4 : 5
const PLN_NAMES = Dict("allfour1" => 1, "allfour2" => 2, "allfour3" => 3, "allfour4" => 4, "ppow1" => 5, "ppow2" => 6, "ppow3" => 7, "ppow4" => 8, "ppowend" => 9)

pln_attach(T, G::Integer) = merge(T, (pcg = CUDA.zeros(Int8, PLN_IN, 2, G), pc = CUDA.zeros(Float16, PLN_IN, G), pcl = CUDA.zeros(Int8, 4, 2, G)))

function pln_put!(S, PCG::AbstractArray, PC, PCL, g, k, p)
    r = clamp(Int(gi(S, g, F_ROUND)), 1, 5)
    @inbounds for e in 1:PLN_N
        re = e == PLN_N ? 5 : r + (e <= 4 ? e - 1 : e - 5)
        on = false; val = zero(Float16)
        if e == PLN_N || re <= 4
            src = e == PLN_N ? PLN_N : (e <= 4 ? re : 4 + re)
            kn = Int(PCG[PLN_N + src, p, g])
            if kn == PLN_COND
                kn = 0
                if re <= 4 && r == re
                    l = Int(PCL[re, p, g])
                    if l == 0
                        l = 1
                        for kb in 1:gi(S, g, iNB(p))
                            is_all4_id(gi(S, g, iBCARD(p, kb))) && (l = 2)
                        end
                        PCL[re, p, g] = Int8(l)
                    end
                    kn = l == 2 ? 1 : 0
                end
            end
            on = kn == 1
            on && (val = Float16(Float32(PCG[src, p, g])))
        end
        PC[e, k] = val
        PC[PLN_N + e, k] = on ? Float16(1) : zero(Float16)
    end
    return nothing
end

function pln_parse(spec::AbstractString)
    v = zeros(Int8, PLN_IN)
    for it in split(spec, ','; keepempty = false)
        kv = split(it, '='); length(kv) == 2 || error("plan code '$(it)': name=value")
        n = String(kv[1]); x = String(kv[2])
        e = get(PLN_NAMES, n, 0); e > 0 || error("plan code '$(it)': names allfour1..4, ppow1..4, ppowend")
        if x == "teal"
            5 <= e <= 8 || error("plan code '$(it)': teal only for ppow1..4")
            v[e] = 1; v[PLN_N + e] = PLN_COND
        else
            q = tryparse(Int, x); (q !== nothing && 0 <= q <= 100) || error("plan code '$(it)': value 0..100 or teal")
            v[e] = q; v[PLN_N + e] = 1
        end
    end
    return v
end

function pln_set!(pol, spec::AbstractString, G::Integer)
    v = pln_parse(spec)
    pcg = pln_bufs(pol.T)[1]
    if pcg === nothing
        any(!=(0), v) && error("$(pol.spec): a plan code '$(spec)' for a net without cfg plan_code 1")
        return v
    end
    copyto!(pcg, repeat(v, 2 * G)); fill!(pol.T.pcl, Int8(0))
    return v
end

pln_obs(G::Integer) = CUDA.zeros(Int8, PLN_N, 2, G)
@inline pln_pre!(::Nothing, S, g, a) = nothing
@inline pln_post!(::Nothing, S, g, z) = nothing
@inline function pln_pre!(PO, S, g, a)
    ph = gi(S, g, F_PHASE); r = gi(S, g, F_ROUND)
    if ph == PH_NORMAL && 1 <= a <= 4 && 1 <= r <= 4
        p = gi(S, g, F_CUR)
        (p == 1 || p == 2) && (@inbounds PO[r, p, g] |= Int8(1 << (a - 1)))
    end
    return (ph, r, gi(S, g, iNB(1)), gi(S, g, iNB(2)))
end
@inline function pln_post!(PO, S, g, z)
    ph, r, n1, n2 = z
    (ph == PH_WHITE || ph == PH_BROWN || ph == PH_PINK || ph == PH_END_ROUND || ph == PH_END_GAME) || return nothing
    e = ph == PH_END_GAME ? 9 : (1 <= r <= 4 ? 4 + r : 0)
    e == 0 && return nothing
    for p in 1:2
        d = gi(S, g, iNB(p)) - (p == 1 ? n1 : n2)
        d > 0 && (@inbounds PO[e, p, g] = Int8(min(Int(PO[e, p, g]) + d, 100)))
    end
    return nothing
end
@inline pln_step!(S, C, g, a, ::Nothing) = (step!(S, C, g, a); nothing)
@inline function pln_step!(S, C, g, a, PO)
    z = pln_pre!(PO, S, g, a); step!(S, C, g, a); pln_post!(PO, S, g, z)
    return nothing
end
pln_cols(pre = "") = join(vcat(["$(pre)au_r$(r)" for r in 1:4], ["$(pre)ppow_r$(r)" for r in 1:4], ["$(pre)ppow_end"]), ',')
pln_vals(Ph, g, p) = join((Int(Ph[e, p, g]) for e in 1:PLN_N), ',')
