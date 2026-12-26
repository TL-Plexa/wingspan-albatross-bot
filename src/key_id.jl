const KID_CAP = 512
const KID_TABLES = (("shared", KB_SHARED, KEYS_SHARED), ("base", KB_BASE, KEYS_BASE), ("eur", KB_EUR, KEYS_EUR),
                    ("oce", KB_OCE, KEYS_OCE), ("asia", KB_ASIA, KEYS_ASIA))
const KID_ROWS = 20 + KID_CAP * length(KID_TABLES)
const KID_SHIFT = 4096
const KID_PFX_N = 8
(KB_SHARED, KB_BASE, KB_EUR, KB_OCE, KB_ASIA) == (100, 1000, 2000, 3000, 4000) || error("key_id.jl: the key table bases moved")
all(t -> length(t[3]) <= KID_CAP, KID_TABLES) || error("key_id.jl: a key table has more than $(KID_CAP) keys (raise KID_CAP: every later row moves, nets must be converted again)")
length(KEYS_SHARED) < KB_BASE - KB_SHARED && KID_ROWS <= KID_SHIFT || error("key_id.jl: row range")

@inline function kid_row(k)
    k <= 0 && return 0
    k < 20 && return k
    (k <= KB_SHARED || k >= K_DONE_PFX) && return -1
    t = k ÷ 1000; i = t == 0 ? k - KB_SHARED : k - 1000 * t
    (t <= 4 && 1 <= i <= KID_CAP) || return -1
    return 20 + t * KID_CAP + i - 1
end
@inline kid_pfx(x) = (x >= PFX_PRED ? 4 : 0) + (x % PFX_PRED) % 4
@inline function kid_val(S, g)
    r = kid_row(Int(gi(S, g, F_PCK)))
    return r < 0 ? Int16(-1) : Int16(r + KID_SHIFT * kid_pfx(Int(gi(S, g, F_PCKP))))
end

kid_attach(T, G::Integer) = merge(T, (kid = CUDA.zeros(Int16, G),))
@inline function kid_put!(S, KID::AbstractArray, g, k)
    @inbounds KID[k] = max(kid_val(S, g), Int16(0))
    return nothing
end

function kid_table()
    names = fill("", KID_ROWS)
    for k in 1:19
        names[k + 1] = (@isdefined(PCK_NAMES) && haskey(PCK_NAMES, k)) ? PCK_NAMES[k] : ""
    end
    for (t, (_, kb, keys)) in enumerate(KID_TABLES), (i, nm) in enumerate(keys)
        r = kid_row(kb + i); r == 20 + (t - 1) * KID_CAP + i - 1 || error("key_id.jl: kid_row($(kb + i)) = $(r)")
        names[r + 1] = nm
    end
    return names
end
function kid_write_table(path)
    open(path, "w") do io
        println(io, "row,name")
        for (i, nm) in enumerate(kid_table())
            println(io, i - 1, ',', nm)
        end
    end
    return KID_ROWS
end
