# arith.jl -- GoldenFloat arithmetic stubs (v0.1 Float64 shim).
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# ALL functions here are [\Conj] -- they round-trip via Float64 and have
# not been audited for accuracy against the GF bit-exact specification.
#
# v0.2 goal: replace with native ladder arithmetic for GF16 matching
# gamma RTL src/gf16_v2_mul.v bit-exact (see issue #1).

"""
    gf_add(rung::GFRung, a_bits, b_bits) -> bits

Add two GoldenFloat values (given as bit patterns) and return the result
as a GoldenFloat bit pattern in the same rung.

Implementation: Float64 shim.  [\Conj -- accuracy not audited]
"""
function gf_add(rung::GFRung, a_bits, b_bits)
    a = decode(rung, a_bits)
    b = decode(rung, b_bits)
    return encode(rung, a + b)
end

"""
    gf_mul(rung::GFRung, a_bits, b_bits) -> bits

Multiply two GoldenFloat values (given as bit patterns) and return the
result as a GoldenFloat bit pattern in the same rung.

Implementation: Float64 shim.  [\Conj -- accuracy not audited]
"""
function gf_mul(rung::GFRung, a_bits, b_bits)
    a = decode(rung, a_bits)
    b = decode(rung, b_bits)
    return encode(rung, a * b)
end

"""
    gf_fma(rung::GFRung, a_bits, b_bits, c_bits) -> bits

Fused multiply-add: compute a*b + c and return as a GoldenFloat bit pattern.

Implementation: Float64 shim (uses Julia built-in fma on Float64).
[\Conj -- accuracy not audited]
"""
function gf_fma(rung::GFRung, a_bits, b_bits, c_bits)
    a = decode(rung, a_bits)
    b = decode(rung, b_bits)
    c = decode(rung, c_bits)
    return encode(rung, fma(a, b, c))
end
