"""
GoldenFloat.jl -- Julia reference implementation of the GoldenFloat ladder.

The format family is documented in arXiv:2606.05017 (cs.AR, 2026-06-03).
See https://arxiv.org/abs/2606.05017

This module provides:
  - The normative 17-rung ladder table (GF4..GF1024)   [\\Verified]
  - Bit-pack / bit-unpack helpers for GF4..GF128        [\\Verified]
  - Arithmetic stubs (Float64 shim, v0.1 only)          [\\Conj]
  - Benchmark scaffold vs binary16/bfloat16/FP8/posit   [\\Conj -- no real numbers]

Version: 0.1.0
License: Apache-2.0
"""
module GoldenFloat

export GFRung, LADDER
export encode, decode
export gf_add, gf_mul, gf_fma

include("ladder.jl")
include("encode.jl")
include("decode.jl")
include("arith.jl")

end # module GoldenFloat
