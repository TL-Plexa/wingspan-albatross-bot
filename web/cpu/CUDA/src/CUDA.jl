module CUDA

export CuArray, @cuda, threadIdx, blockIdx, blockDim

const CuArray = Array

zeros(T::Type, dims...) = Base.zeros(T, dims...)
fill(x, dims...) = Base.fill(x, dims...)
synchronize() = nothing
reclaim() = nothing
device() = :cpu
name(_) = "CPU (no NVIDIA card)"

@inline function atomic_add!(p::Ptr{T}, x::T) where {T}
    old = unsafe_load(p); unsafe_store!(p, old + x)
    return old
end

const THREAD = Ref(1); const BLOCK = Ref(1); const NTHREAD = Ref(1)
@inline threadIdx() = (x = THREAD[],)
@inline blockIdx() = (x = BLOCK[],)
@inline blockDim() = (x = NTHREAD[],)

function launch(f::F, args::Vararg{Any, N}; threads::Integer = 1, blocks::Integer = 1, maxregs = nothing) where {F, N}
    NTHREAD[] = threads
    for b in 1:blocks, t in 1:threads
        BLOCK[] = b; THREAD[] = t
        f(args...)
    end
    return nothing
end

macro cuda(ex...)
    call = ex[end]
    (call isa Expr && call.head == :call) || error("@cuda stand-in: a kernel call is needed")
    kw = [Expr(:kw, e.args[1], esc(e.args[2])) for e in ex[1:end - 1]]
    return Expr(:call, launch, Expr(:parameters, kw...), map(esc, call.args)...)
end

macro device_override(_)
    return nothing
end

macro elapsed(ex)
    return :(Base.@elapsed $(esc(ex)))
end

module Adapt
macro adapt_structure(_)
    return nothing
end
end

module CUBLAS
using LinearAlgebra: mul!
function gemm_strided_batched(ta::Char, tb::Char, alpha::Float32, A::Array{Float32, 3}, B::Array{Float32, 3})
    op(t, M) = t == 'N' ? M : t == 'T' ? transpose(M) : error("gemm_strided_batched stand-in: $(t)")
    C = Array{Float32}(undef, size(A, ta == 'N' ? 1 : 2), size(B, tb == 'N' ? 2 : 1), size(A, 3))
    for i in axes(A, 3)
        @views mul!(C[:, :, i], op(ta, A[:, :, i]), op(tb, B[:, :, i]), alpha, 0f0)
    end
    return C
end
end

end
