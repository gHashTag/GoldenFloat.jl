# bench_skeleton.jl -- Benchmark SCAFFOLD for GoldenFloat.jl (v0.1).
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# STATUS: [\Conj] SCAFFOLD ONLY -- no real benchmark numbers are present.
# All comparisons below are placeholders.  Real BenchmarkTools.jl runs
# are planned for v0.2 (see issue #1).
#
# -----------------------------------------------------------------------
# OVERFLOW CAVEAT (CRITICAL)
# -----------------------------------------------------------------------
# phi^1024 ~= 10^214, which overflows binary32 at n ~= 88 and FP8 at
# n ~= 19.  All benchmark regimes below are therefore NORMALISED to
# avoid overflow in any comparator format.  Do NOT use unbounded phi^n
# as a benchmark input without first checking the representable range
# of the target format.
# -----------------------------------------------------------------------
#
# Comparator formats (v0.2 target):
#   - binary16  (Float16,   Julia built-in)
#   - bfloat16  (BFloat16.jl or manually cast from Float32)
#   - FP8-E4M3  (MicroFloatingPoints.jl or manual)
#   - posit<16,1> (SoftPosit.jl)
#
# Three normalized regimes:
#   SMALL  -- values in [2^-10, 2^-1]     (all formats representable)
#   MID    -- values in [1.0,   2^10]      (all formats representable)
#   LARGE  -- values in [2^40,  2^50]      (FP8 and posit may saturate; note caveat)
#
# Placeholder benchmark structure using BenchmarkTools.jl:

# Uncomment to run (requires BenchmarkTools.jl in your Julia environment):
# using BenchmarkTools
# using GoldenFloat

# -- Sample input generation (normalised, [\Conj] placeholder values) --
# SMALL_INPUTS  = [2.0^(-10 + i/100.0) for i in 0:99]
# MID_INPUTS    = [2.0^(0   + i/10.0)  for i in 0:99]
# LARGE_INPUTS  = [2.0^(40  + i/10.0)  for i in 0:99]  # check FP8/posit limits

# gf16 = GoldenFloat.LADDER[:GF16]

# -- GoldenFloat encode/decode round-trip benchmark (SCAFFOLD) --
# bench_gf16_small = @benchmark begin
#     for x in SMALL_INPUTS
#         GoldenFloat.decode(gf16, GoldenFloat.encode(gf16, x))
#     end
# end

# -- binary16 (Float16) baseline (SCAFFOLD) --
# bench_fp16_small = @benchmark begin
#     for x in SMALL_INPUTS
#         Float64(Float16(x))
#     end
# end

# -- bfloat16 baseline (SCAFFOLD) --
# bench_bf16_small = @benchmark begin
#     # Requires BFloat16.jl: using BFloat16s; Float64(BFloat16(x))
#     # placeholder
# end

# -- FP8-E4M3 baseline (SCAFFOLD) --
# bench_fp8_small = @benchmark begin
#     # Requires MicroFloatingPoints.jl or custom implementation
#     # placeholder
#     # NOTE: FP8-E4M3 overflows at ~= 448.0; do not use LARGE_INPUTS without clamping
# end

# -- posit<16,1> baseline (SCAFFOLD) --
# bench_posit_small = @benchmark begin
#     # Requires SoftPosit.jl
#     # placeholder
# end

# -- Accuracy metric scaffold (ULP error, [\Conj]) --
# function ulp_error(rung, inputs)
#     errors = Float64[]
#     for x in inputs
#         decoded = GoldenFloat.decode(rung, GoldenFloat.encode(rung, x))
#         push!(errors, abs(decoded - x) / max(abs(x), 1e-300))
#     end
#     return errors
# end

# -- Results table stub ([\Conj] -- no real numbers) --
# Format   | Regime | Median latency (ns) | Mean ULP err | Max ULP err
# ---------|--------|---------------------|--------------|------------
# GF16     | SMALL  | PLACEHOLDER         | PLACEHOLDER  | PLACEHOLDER
# Float16  | SMALL  | PLACEHOLDER         | PLACEHOLDER  | PLACEHOLDER
# BFloat16 | SMALL  | PLACEHOLDER         | PLACEHOLDER  | PLACEHOLDER
# FP8-E4M3 | SMALL  | PLACEHOLDER         | PLACEHOLDER  | PLACEHOLDER
# posit16  | SMALL  | PLACEHOLDER         | PLACEHOLDER  | PLACEHOLDER
#
# All PLACEHOLDER values are [\Conj].  See issue #1 for the v0.2 plan to
# replace these with real BenchmarkTools.jl measurements.

println("bench_skeleton.jl loaded.  No benchmarks executed (scaffold only).")
println("See issue #1 for the v0.2 benchmark plan.")
println("OVERFLOW CAVEAT: phi^1024 ~= 10^214; use only normalised regimes.")
