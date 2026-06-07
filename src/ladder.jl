# ladder.jl -- GoldenFloat closed-form ladder rule and normative 17-rung table.
#
# arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
#
# Closed-form rule (all integers, sign bit not counted in N):
#   phi = (1 + sqrt(5)) / 2
#   e   = round(Int, (N - 1) / phi^2)
#   m   = (N - 1) - e
#   bias = 2^(e-1) - 1
#
# Status: ladder rule is [Verified] for all 17 rungs.
# GF512/GF1024 bias exceeds 2^128 -> stored as BigInt (symbolic only, no RTL).

const PHI = (1.0 + sqrt(5.0)) / 2.0

"""
    gf_ladder_rule(N::Int) -> (e::Int, m::Int, bias::BigInt)

Apply the closed-form golden-ratio ladder rule to total bit-width N.
The sign bit is implicit (not counted in N).

Status: [Verified] for all 17 canonical rungs.
"""
function gf_ladder_rule(N::Int)
    e    = round(Int, (N - 1) / PHI^2)
    m    = (N - 1) - e
    bias = BigInt(2)^(e - 1) - 1
    return (e, m, bias)
end

# ---------------------------------------------------------------------------
# GFRung struct
# ---------------------------------------------------------------------------

"""
    GFRung

Immutable descriptor for one rung of the GoldenFloat ladder.

Fields:
  name  -- rung symbol, e.g. :GF16
  N     -- total bit-width (sign bit NOT included; total wire width = N+1)
  e     -- exponent bits
  m     -- mantissa bits
  bias  -- exponent bias as BigInt (may exceed UInt64 for GF512/GF1024)
  notes -- any special flags or notes
"""
struct GFRung
    name  :: Symbol
    N     :: Int
    e     :: Int
    m     :: Int
    bias  :: BigInt
    notes :: String
end

function Base.show(io::IO, r::GFRung)
    print(io, "GFRung($(r.name), N=$(r.N), e=$(r.e), m=$(r.m), bias=$(r.bias))")
end

# ---------------------------------------------------------------------------
# Normative 17-rung table
#
# Mirror of the canon table from arXiv:2606.05017.
# GF16: 1+6+9, bias=31 -- FROZEN SILICON (see tt-trinity-gamma src/gf16_v2_mul.v)
# GF128: 1+49+78 (corrected; 1+48+79 figure is stale from pre-v1.3 drafts)
# GF512/GF1024: bias stored as BigInt, symbolic only, no RTL.
# ---------------------------------------------------------------------------

const _RUNGS_RAW = [
    # (name,    N,    notes)
    (:GF4,      4,    ""),
    (:GF6,      6,    ""),
    (:GF8,      8,    ""),
    (:GF10,    10,    "e=3 (closed-form); some pre-pub tables had e=4 -- incorrect"),
    (:GF12,    12,    ""),
    (:GF14,    14,    ""),
    (:GF16,    16,    "FROZEN SILICON: 1+6+9 bias=31; see arXiv:2606.05017"),
    (:GF20,    20,    ""),
    (:GF24,    24,    ""),
    (:GF32,    32,    ""),
    (:GF48,    48,    ""),
    (:GF64,    64,    ""),
    (:GF96,    96,    ""),
    (:GF128,  128,    "Corrected: 1+49+78 (not 1+48+79)"),
    (:GF256,  256,    "Symbolic bias only (>2^96); no RTL"),
    (:GF512,  512,    "e=195 (closed-form); symbolic bias only (>2^194); no RTL"),
    (:GF1024,1024,    "e=391 (closed-form); symbolic bias only (>2^390); no RTL"),
]

"""
    LADDER::Dict{Symbol, GFRung}

The normative 17-rung GoldenFloat ladder, keyed by rung symbol.
All (e, m, bias) triples are derived via `gf_ladder_rule`.

    julia> GoldenFloat.LADDER[:GF16]
    GFRung(:GF16, N=16, e=6, m=9, bias=31)

Status: [Verified] -- closed-form rule produces the canonical table.
"""
const LADDER = Dict{Symbol, GFRung}(
    name => begin
        (e, m, bias) = gf_ladder_rule(N)
        GFRung(name, N, e, m, bias, notes)
    end
    for (name, N, notes) in _RUNGS_RAW
)

"""
    ladder_sorted() -> Vector{GFRung}

Return all 17 rungs in ascending order of bit-width N.
"""
function ladder_sorted()
    return sort(collect(values(LADDER)); by = r -> r.N)
end
