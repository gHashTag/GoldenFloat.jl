# GoldenFloat Ladder Table

arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017

## Closed-Form Rule

For a GoldenFloat format with total bit-width N (sign bit excluded):

    phi  = (1 + sqrt(5)) / 2  ~= 1.6180339887...
    e    = round( (N-1) / phi^2 )
    m    = (N-1) - e
    bias = 2^(e-1) - 1

The sign bit is always 1 bit (IEEE 754 convention).
Total wire width = N + 1.

Status: [\Verified] for all 17 canonical rungs.

---

## Normative 17-Rung Table

| Rung    | N    | e   | m   | bias (exact)                     | Notes                                   |
|---------|------|-----|-----|----------------------------------|-----------------------------------------|
| GF4     |    4 |   1 |   2 | 0                                |                                         |
| GF6     |    6 |   2 |   3 | 1                                |                                         |
| GF8     |    8 |   3 |   4 | 3                                |                                         |
| GF10    |   10 |   4 |   5 | 7                                |                                         |
| GF12    |   12 |   4 |   7 | 7                                |                                         |
| GF14    |   14 |   5 |   8 | 15                               |                                         |
| GF16    |   16 |   6 |   9 | 31                               | FROZEN SILICON (arXiv:2606.05017)       |
| GF20    |   20 |   7 |  12 | 63                               |                                         |
| GF24    |   24 |   9 |  14 | 255                              |                                         |
| GF32    |   32 |  12 |  19 | 2047                             |                                         |
| GF48    |   48 |  18 |  29 | 131071                           |                                         |
| GF64    |   64 |  24 |  39 | 8388607                          |                                         |
| GF96    |   96 |  36 |  59 | 34359738367                      |                                         |
| GF128   |  128 |  49 |  78 | 281474976710655                  | Corrected (not 1+48+79)                 |
| GF256   |  256 |  97 | 158 | 2^96  - 1 (BigInt)               | Symbolic bias only; no RTL              |
| GF512   |  512 | 194 | 317 | 2^193 - 1 (BigInt)               | Symbolic bias only; no RTL              |
| GF1024  | 1024 | 388 | 635 | 2^387 - 1 (BigInt)               | Symbolic bias only; no RTL              |

### Notes

- GF16 (1+6+9, bias=31) is the first GoldenFloat rung at frozen-silicon status.
  RTL source: tt-trinity-gamma `src/gf16_v2_mul.v`.

- GF128 uses 1+49+78 (49 exponent bits, 78 mantissa bits).
  The figure 1+48+79 appearing in pre-v1.3 drafts is stale and superseded.

- GF256, GF512, GF1024: the bias value exceeds UInt128.
  In this package they are stored as Julia `BigInt`.
  No RTL targets exist for these rungs.

- phi^1024 ~= 10^214.  This overflows binary32 at n ~= 88 and FP8 at n ~= 19.
  Benchmark regimes must be normalised to the in-range window of the
  comparator format with the smallest dynamic range.

---

## Derivation Verification

The table can be independently verified with the Julia function:

    using GoldenFloat
    for r in GoldenFloat.ladder_sorted()
        (e, m, bias) = GoldenFloat.gf_ladder_rule(r.N)
        println("$(r.name)  N=$(r.N)  e=$e  m=$m  bias=$bias")
    end
