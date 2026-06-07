# GoldenFloat.jl -- Claim-Status Ledger

This file records the verification status of claims made in this package.
All claims carry one of the following tags:

  [\Verified] -- confirmed by closed-form rule, test suite, or hardware test
  [\Efit]     -- empirically fit, not fully derived
  [\Conj]     -- conjecture, not yet validated
  [\Risk]     -- known risk or limitation flagged
  [\Retr]     -- retracted / superseded
  [\Fpath]    -- forward path / planned work

arXiv:2606.05017 -- https://arxiv.org/abs/2606.05017

---

## Package-Level Claims

| Claim                                                        | Status       |
|--------------------------------------------------------------|--------------|
| Closed-form rule (e, m, bias) derivable from phi^2           | [\Verified]  |
| All 17 (e,m,bias) triples match the closed-form rule         | [\Verified]  |
| GF16 is 1+6+9 bias=31 (frozen silicon)                       | [\Verified]  |
| GF128 is 1+49+78 (not 1+48+79)                               | [\Verified]  |
| encode/decode round-trip is accurate for GF16 on test set    | [\Conj]      |
| gf_add / gf_mul / gf_fma accuracy (Float64 shim)             | [\Conj]      |
| GoldenFloat accuracy vs Float16/BFloat16/FP8/posit           | [\Conj]      |
| Benchmark numbers vs comparator formats                      | [\Conj] (placeholders only; no real runs yet) |
| phi^2 + phi^(-2) == 3 at 500-digit BigFloat precision        | [\Verified]  |

---

## Retracted / Superseded

| Claim                           | Status   | Notes                                    |
|---------------------------------|----------|------------------------------------------|
| GF128 is 1+48+79                | [\Retr]  | Corrected to 1+49+78 in v1.3 of preprint |

---

## Forward Path

| Item                                                        | Status    |
|-------------------------------------------------------------|-----------|
| GF16 native add/mul bit-exact vs gamma RTL                  | [\Fpath]  |
| GF8/GF12 native arithmetic                                  | [\Fpath]  |
| Real BenchmarkTools.jl sweep in normalised regimes          | [\Fpath]  |
| Numerical comparison vs Float16, BFloat16, FP8, posit16     | [\Fpath]  |
| CI gate                                                     | [\Fpath]  |

See issue #1 in this repository for the full v0.2 task list.
