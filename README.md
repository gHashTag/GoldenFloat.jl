# GoldenFloat.jl

Julia reference implementation of the GoldenFloat ladder.
The format family is documented in arXiv:2606.05017 (cs.AR, 2026-06-03).

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)

---

## Overview

GoldenFloat is a family of floating-point formats whose exponent/mantissa
widths are determined by a closed-form rule derived from the golden ratio
phi = (1 + sqrt(5)) / 2.

For a total bit-width N (excluding sign):

    e = round((N-1) / phi^2)
    m = (N-1) - e
    bias = 2^(e-1) - 1

This package provides:
- The normative 17-rung ladder table (GF4 through GF1024)  [Verified]
- Bit-pack / bit-unpack helpers for GF4..GF128              [Verified]
- Arithmetic stubs (Float64 shim, v0.1)                     [Conj]
- Benchmark scaffold vs binary16 / bfloat16 / FP8-E4M3 / posit<16,1>

All benchmark numbers in this package are placeholders ([Conj] only).
No accuracy claims are made in v0.1.

---

## 17-Rung Ladder Table

All values are the direct output of the closed-form rule above. [Verified]

| Rung    | N    | e   | m   | bias (symbolic)    | Status     |
|---------|------|-----|-----|--------------------|------------|
| GF4     |    4 |   1 |   2 | 0                  | [Conj]     |
| GF6     |    6 |   2 |   3 | 1                  | [Conj]     |
| GF8     |    8 |   3 |   4 | 3                  | [Conj]     |
| GF10    |   10 |   3 |   6 | 3                  | [Conj]     |
| GF12    |   12 |   4 |   7 | 7                  | [Conj]     |
| GF14    |   14 |   5 |   8 | 15                 | [Conj]     |
| GF16    |   16 |   6 |   9 | 31                 | [Verified] FROZEN SILICON |
| GF20    |   20 |   7 |  12 | 63                 | [Conj]     |
| GF24    |   24 |   9 |  14 | 255                | [Conj]     |
| GF32    |   32 |  12 |  19 | 2047               | [Conj]     |
| GF48    |   48 |  18 |  29 | 131071             | [Conj]     |
| GF64    |   64 |  24 |  39 | 8388607            | [Conj]     |
| GF96    |   96 |  36 |  59 | 34359738367        | [Conj]     |
| GF128   |  128 |  49 |  78 | 281474976710655    | [Conj]     |
| GF256   |  256 |  97 | 158 | 2^96-1 (BigInt)    | [Conj] symbolic bias only |
| GF512   |  512 | 195 | 316 | 2^194-1 (BigInt)   | [Conj] symbolic bias only |
| GF1024  | 1024 | 391 | 632 | 2^390-1 (BigInt)   | [Conj] symbolic bias only |

GF16 (1+6+9, bias=31) is frozen silicon -- see arXiv:2606.05017.
GF128 is 1+49+78 (not 1+48+79; the 1+48+79 figure is stale).
GF512 and GF1024 have bias > 2^128; symbolic representation only, no RTL.

---

## Claim-Status Discipline

Each claim in this codebase carries one of:

- [Verified] -- confirmed by closed-form rule or hardware test
- [Efit]     -- empirically fit, not fully derived
- [Conj]     -- conjecture, not yet validated
- [Risk]     -- known risk or limitation flagged
- [Retr]     -- retracted / superseded
- [Fpath]    -- forward path / planned work

---

## Quick Start

```julia
using GoldenFloat

# Look up a rung
gf16 = GoldenFloat.LADDER[:GF16]
# GFRung(name=:GF16, N=16, e=6, m=9, bias=31)

# Encode a value (Float64 shim, [Conj] accuracy)
bits = GoldenFloat.encode(gf16, 1.5)

# Decode back
val  = GoldenFloat.decode(gf16, bits)
```

---

## Repository Layout

```
GoldenFloat.jl/
  src/
    GoldenFloat.jl      # main module
    ladder.jl           # closed-form rule + 17-rung table
    encode.jl           # bit-pack helpers
    decode.jl           # bit-unpack helpers
    arith.jl            # add/mul/fma stubs (Float64 shim, [Conj])
  test/
    runtests.jl         # ladder consistency, GF16 round-trip, BigFloat sanity
  bench/
    bench_skeleton.jl   # benchmark scaffold (no real numbers yet, [Conj])
  docs/
    ladder_table.md     # full normative table
    STATUS.md           # claim-status ledger
```

---

## v0.2 Roadmap  [Fpath]

- GF16 native add/mul matching gamma RTL bit-exact
- GF8/GF12 native arithmetic
- Real BenchmarkTools.jl sweep in normalized regimes
- Numerical comparison vs Float16, BFloat16, FP8-E4M3, posit<16,1>
- CI gate

See issue #1 for the full task list.

---

## Reference

arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017
