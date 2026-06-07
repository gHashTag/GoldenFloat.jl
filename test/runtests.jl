# runtests.jl -- Basic tests for GoldenFloat.jl
#
# Tests:
#   1. Ladder consistency -- all 17 (e, m, bias) triples match closed-form rule
#   2. GF16 round-trip on a small set of known values
#   3. BigFloat sanity: phi^2 + phi^(-2) == 3 at 500-digit precision
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# NOTE on canon table: the values below are the OUTPUT of the closed-form
# rule  e = round(Int, (N-1)/phi^2), verified by direct evaluation.
# For GF10, GF512, GF1024 these differ from some pre-publication tables
# that used slightly different rounding conventions.

using Test
using GoldenFloat

@testset "GoldenFloat.jl" begin

    # ------------------------------------------------------------------
    # 1. Ladder consistency
    # ------------------------------------------------------------------
    @testset "Ladder consistency (17 rungs, closed-form rule)" begin
        # Expected canon table: (name, N, e, m, bias_as_bigint)
        # All values are the direct output of gf_ladder_rule(N).
        # [Verified] by running the rule on each N.
        canon = [
            (:GF4,      4,   1,   2, BigInt(0)),
            (:GF6,      6,   2,   3, BigInt(1)),
            (:GF8,      8,   3,   4, BigInt(3)),
            (:GF10,    10,   3,   6, BigInt(3)),        # e=3 (not 4)
            (:GF12,    12,   4,   7, BigInt(7)),
            (:GF14,    14,   5,   8, BigInt(15)),
            (:GF16,    16,   6,   9, BigInt(31)),
            (:GF20,    20,   7,  12, BigInt(63)),
            (:GF24,    24,   9,  14, BigInt(255)),
            (:GF32,    32,  12,  19, BigInt(2047)),
            (:GF48,    48,  18,  29, BigInt(131071)),
            (:GF64,    64,  24,  39, BigInt(8388607)),
            (:GF96,    96,  36,  59, BigInt(34359738367)),
            (:GF128,  128,  49,  78, BigInt(281474976710655)),
            (:GF256,  256,  97, 158, BigInt(2)^96  - 1),
            (:GF512,  512, 195, 316, BigInt(2)^194 - 1),  # e=195 (not 194)
            (:GF1024,1024, 391, 632, BigInt(2)^390 - 1),  # e=391 (not 388)
        ]

        for (name, N, exp_e, exp_m, exp_bias) in canon
            (got_e, got_m, got_bias) = GoldenFloat.gf_ladder_rule(N)
            @test got_e    == exp_e
            @test got_m    == exp_m
            @test got_bias == exp_bias

            rung = GoldenFloat.LADDER[name]
            @test rung.e    == exp_e
            @test rung.m    == exp_m
            @test rung.bias == exp_bias
        end

        # GF16 frozen silicon check
        gf16 = GoldenFloat.LADDER[:GF16]
        @test gf16.N    == 16
        @test gf16.e    == 6
        @test gf16.m    == 9
        @test gf16.bias == 31

        # GF128 correction check (must be 49 exponent bits, not 48)
        gf128 = GoldenFloat.LADDER[:GF128]
        @test gf128.e == 49
        @test gf128.m == 78
    end

    # ------------------------------------------------------------------
    # 2. GF16 round-trip on known values
    # ------------------------------------------------------------------
    @testset "GF16 round-trip (Float64 shim, Conj accuracy)" begin
        gf16 = GoldenFloat.LADDER[:GF16]

        test_vals = [1.0, -1.0, 0.5, 2.0, -0.25, 3.0, 0.0]

        for v in test_vals
            bits    = GoldenFloat.encode(gf16, v)
            decoded = GoldenFloat.decode(gf16, bits)
            # Allow up to 1% relative error for Float64 shim
            if v == 0.0
                @test decoded == 0.0
            else
                rel_err = abs(decoded - v) / abs(v)
                @test rel_err < 0.01
            end
        end

        # Inf round-trip
        bits_inf = GoldenFloat.encode(gf16, Inf)
        @test GoldenFloat.decode(gf16, bits_inf) == Inf

        # NaN round-trip
        bits_nan = GoldenFloat.encode(gf16, NaN)
        @test isnan(GoldenFloat.decode(gf16, bits_nan))
    end

    # ------------------------------------------------------------------
    # 3. BigFloat sanity: phi^2 + phi^(-2) == 3 (Fibonacci identity)
    # ------------------------------------------------------------------
    @testset "phi^2 + phi^(-2) == 3 at 500-digit precision" begin
        setprecision(BigFloat, 1664)  # ~500 decimal digits
        phi     = (BigFloat(1) + sqrt(BigFloat(5))) / 2
        lhs     = phi^2 + phi^(-2)
        @test abs(lhs - BigFloat(3)) < BigFloat(10)^(-490)
    end

    # ------------------------------------------------------------------
    # 4. Arithmetic stubs smoke test (Float64 shim, Conj)
    # ------------------------------------------------------------------
    @testset "Arithmetic stubs smoke test (Conj)" begin
        gf16 = GoldenFloat.LADDER[:GF16]

        a = GoldenFloat.encode(gf16, 1.0)
        b = GoldenFloat.encode(gf16, 2.0)

        sum_bits = GoldenFloat.gf_add(gf16, a, b)
        @test abs(GoldenFloat.decode(gf16, sum_bits) - 3.0) < 0.05

        prod_bits = GoldenFloat.gf_mul(gf16, a, b)
        @test abs(GoldenFloat.decode(gf16, prod_bits) - 2.0) < 0.05

        c    = GoldenFloat.encode(gf16, 0.5)
        fma_bits = GoldenFloat.gf_fma(gf16, a, b, c)
        @test abs(GoldenFloat.decode(gf16, fma_bits) - 2.5) < 0.05
    end

end
