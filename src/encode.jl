# encode.jl -- Bit-pack helpers for GoldenFloat formats.
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# For GF4..GF128 (N <= 128): encode/decode use UInt64 or UInt128 containers.
# For GF256..GF1024 (N > 128): BigInt is used (symbolic; no hardware target).
#
# v0.1 uses a Float64 shim: the input Float64 is reinterpreted via the
# IEEE 754 exponent/mantissa decomposition, then re-biased to GF format.
# This is a best-effort approximation only.  [\Conj -- accuracy not audited]
#
# Round-trip fidelity for GF16 on a small test set is checked in
# test/runtests.jl.  Full accuracy validation is a v0.2 task.

"""
    encode(rung::GFRung, x::Float64) -> UInt64 or BigInt

Encode a Float64 value into the GoldenFloat bit pattern for `rung`.

For N <= 64:  returns UInt64 (only lower N+1 bits are significant).
For N <= 128: returns UInt64 (only lower N+1 bits; upper bits zero).
For N >  128: returns BigInt.

Sign bit is stored in the MSB (bit N of the returned integer).

Implementation: Float64 shim (v0.1).  [\Conj -- accuracy not audited]
Behaviour on NaN/Inf: propagated as all-ones exponent pattern (best-effort).
"""
function encode(rung::GFRung, x::Float64)
    N    = rung.N
    e    = rung.e
    m    = rung.m
    bias = rung.bias

    # Special cases
    if isnan(x)
        # All-ones exponent, non-zero mantissa -- canonical NaN pattern
        if N <= 128
            nan_exp  = UInt64((1 << e) - 1)
            nan_mant = UInt64(1)
            sign_bit = UInt64(0)
            return (sign_bit << N) | (nan_exp << m) | nan_mant
        else
            nan_exp  = BigInt(2)^e - 1
            nan_mant = BigInt(1)
            return (nan_exp << m) | nan_mant
        end
    end

    sign = x < 0.0 ? 1 : 0
    x    = abs(x)

    if x == 0.0
        return N <= 128 ? UInt64(0) : BigInt(0)
    end

    if isinf(x)
        # All-ones exponent, zero mantissa -- canonical Inf pattern
        if N <= 128
            inf_exp  = UInt64((1 << e) - 1)
            sign_bit = UInt64(sign)
            return (sign_bit << N) | (inf_exp << m)
        else
            inf_exp  = BigInt(2)^e - 1
            sign_bit = BigInt(sign)
            return (sign_bit << N) | (inf_exp << m)
        end
    end

    # Normal value: decompose via IEEE 754 frexp
    # frexp returns (f, k) such that x = f * 2^k, 0.5 <= f < 1.0
    (frac, k) = frexp(x)
    # True exponent (IEEE convention): x = 1.mant * 2^(k-1)
    true_exp = k - 1

    # Re-bias for GF format
    gf_exp_int = true_exp + Int(bias)

    # Clamp to representable range
    max_gf_exp = (1 << e) - 2  # all-ones reserved for Inf/NaN
    if gf_exp_int < 1
        # Underflow: flush to zero (subnormals not fully modelled in v0.1)
        return N <= 128 ? UInt64(0) : BigInt(0)
    end
    if gf_exp_int > max_gf_exp
        # Overflow: flush to Inf
        if N <= 128
            inf_exp  = UInt64((1 << e) - 1)
            sign_bit = UInt64(sign)
            return (sign_bit << N) | (inf_exp << m)
        else
            inf_exp  = BigInt(2)^e - 1
            sign_bit = BigInt(sign)
            return (sign_bit << N) | (inf_exp << m)
        end
    end

    # Extract mantissa bits: (frac - 0.5) * 2 gives the fraction after
    # the implicit leading 1, scaled to [0, 1).
    mant_f   = (frac * 2.0 - 1.0)
    mant_int = round(Int64, mant_f * (Float64(1) * (1 << m)))
    mant_int = clamp(mant_int, 0, (1 << m) - 1)

    if N <= 128
        gf_exp_bits = UInt64(gf_exp_int)
        gf_mant_bits = UInt64(mant_int)
        sign_bit     = UInt64(sign)
        return (sign_bit << N) | (gf_exp_bits << m) | gf_mant_bits
    else
        gf_exp_bits  = BigInt(gf_exp_int)
        gf_mant_bits = BigInt(mant_int)
        sign_bit     = BigInt(sign)
        return (sign_bit << N) | (gf_exp_bits << m) | gf_mant_bits
    end
end
