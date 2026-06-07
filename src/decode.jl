# decode.jl -- Bit-unpack helpers for GoldenFloat formats.
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# Inverse of encode.jl.  For N <= 128 the bit pattern is a UInt64/UInt128;
# for N > 128 it is a BigInt.
#
# v0.1 uses a Float64 shim.  [\Conj -- accuracy not audited]

"""
    decode(rung::GFRung, bits) -> Float64

Decode a GoldenFloat bit pattern back to the closest Float64.

`bits` may be UInt64 or BigInt (see encode.jl).

Implementation: Float64 shim (v0.1).  [\Conj -- accuracy not audited]
"""
function decode(rung::GFRung, bits)
    N    = rung.N
    e    = rung.e
    m    = rung.m
    bias = rung.bias

    bits = BigInt(bits)  # unify type

    sign_bit = (bits >> N) & 1
    exp_mask = BigInt(2)^e - 1
    man_mask = BigInt(2)^m - 1

    gf_exp_int = Int(( bits >> m ) & exp_mask)
    gf_man_int =     ( bits       & man_mask )

    sign = sign_bit == 1 ? -1.0 : 1.0

    all_ones_exp = Int(exp_mask)

    # Special values
    if gf_exp_int == all_ones_exp
        if gf_man_int == 0
            return sign * Inf
        else
            return NaN
        end
    end

    if gf_exp_int == 0
        # Zero (subnormals not fully modelled in v0.1)
        return 0.0
    end

    # Normal value
    true_exp = gf_exp_int - Int(bias)
    mant_f   = Float64(gf_man_int) / Float64(BigInt(2)^m)
    value    = (1.0 + mant_f) * (2.0^true_exp)

    return sign * value
end
