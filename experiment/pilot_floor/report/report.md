# Experiment: `pilot_floor`

## Predictions Summary (`[100,200]` headline; `[50,150]` in Stage tables below)

| ID | Predicted | Measured | Interval | Verdict |
|---|---|---|---|---|
| P1 | Grouped floor falls as `m^(-1/2)` (slope `b = -0.5`, spread ~`0.05`); shallower slope over all of `V` | All 12 units grouped med `b = -0.204` (`c=8` med `-0.361`); full-`V` med `b = -0.159` (`c=8` `-0.184`) | grouped unit range `[-0.700, 0.227]`, med 20-sub SD `0.475` | not |
| P2 | At `m = 32` chains per half and `c = 8`: grouped floor in `[0.1, 0.25]`, full-`V` floor in `[0.48, 0.60]` | grouped med `0.0038`, full-`V` med `0.5419` | grouped `[0.0035, 0.0484]`, full-`V` `[0.4936, 0.5973]` | not |
| P3 | At `c = 8` and `m = 32` per half: `N_hat` is about as large as `E_hat` for one sentence | med `N_hat = 0.2014`, med `E_hat = 5.8094`, med `N_hat / E_hat = 0.025` (`N` slope `b_N = -0.497`) | `N_hat / E_hat` range `[0.015, 0.059]` | not |

## Chains Needed per Half (`Est F4`, Window `[100,200]`)

| Unit (`sent_id`, kept set) | `|K|` | Floor@32 (grp) | Slope `b_grp` | `N@32` | `E@32` | `N` slope `b_N` | `R_gate` | `R_mean` | `R_mean / 16` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `apple:train:1714`, `8` | 56 | 0.0035 | -0.187 | 0.1058 | 4.5015 | -0.673 | 0.1 | 1.4 | 0.1 |
| `apple:train:1714`, `10` | 56 | 0.0033 | 0.084 | 0.2686 | 5.5864 | -0.335 | inf | 0.4 | 0.0 |
| `apple:train:1714`, `empty` | 56 | 0.0002 | -0.482 | — | — | — | 0.0 | — | — |
| `bass:test:862`, `8` | 57 | 0.0037 | -0.501 | 0.2630 | 4.4896 | -0.450 | 5.8 | 2.1 | 0.1 |
| `bass:test:862`, `10` | 57 | 0.0006 | -0.700 | 0.1878 | 3.3535 | -0.534 | 0.7 | 3.4 | 0.2 |
| `bass:test:862`, `empty` | 57 | 0.0017 | 0.227 | — | — | — | inf | — | — |
| `spring:train:817`, `8` | 49 | 0.0040 | -0.634 | 0.2123 | 14.1286 | -0.536 | 8.9 | 0.3 | 0.0 |
| `spring:train:817`, `10` | 49 | 0.0067 | -0.118 | 0.1789 | 9.1155 | -0.643 | 1.0 | 0.9 | 0.1 |
| `spring:train:817`, `empty` | 49 | 0.0018 | 0.152 | — | — | — | inf | — | — |
| `seal:train:25`, `8` | 52 | 0.0484 | -0.222 | 0.1904 | 7.1172 | -0.457 | 3.60e+04 | 0.4 | 0.0 |
| `seal:train:25`, `10` | 52 | 0.0318 | -0.623 | 0.2887 | 7.1549 | -0.351 | 179.2 | 0.4 | 0.0 |
| `seal:train:25`, `empty` | 52 | 0.0690 | -0.104 | — | — | — | 3.03e+09 | — | — |
| **Median (`c = 8`)** | — | 0.0038 | -0.361 | 0.2014 | 5.8094 | -0.497 | **7.4** | **0.9** | **0.1** |
| **Maximum (`c = 8`)** | — | 0.0484 | -0.187 | — | — | — | **3.60e+04** | **2.1** | **0.1** |
| **Median (`c = 10`)** | — | — | — | 0.2282 | 6.3707 | — | 90.1 | 0.7 | 0.0 |
| **Maximum (`c = 10`)** | — | — | — | — | — | — | inf | 3.4 | 0.2 |
| **Median / Max (all 12 units)** | — | — | -0.204 | — | — | — | 94.0 / inf | — | — |

## Decision

- **At `c = 8` (median):** **X1** — Dec X1 — per-sentence gates are affordable (`R_gate <= 512` and `R_mean <= 512`): `chord_reach_v2` keeps per-unit gates on grouped laws, sized from these numbers.
- **At `c = 8` (maximum):** **X2** — Dec X2 — only pooled statistics are affordable (`R_gate > 512` and `R_mean/16 <= 512`): `chord_reach_v2` applies its gates to class-pooled statistics, not per sentence.
- **Window `[50,150]` consistency check (`c = 8` median):** `b_grp = -0.337`, grouped floor@32 = `0.0064`, `N/E@32 = 0.026`, `R_gate = 10.1`, `R_mean = 0.7`, `R_mean/16 = 0.0` -> **`X1`**.

## Stage 1–3 Details

- **Stage 1 (R1/R2/R3):** Checked `/mnt/storage/simonelusetti/lion/forge/xps/ff32cfd4/5e5909d9/chord_reach_pilot_diagnostic.pt`: keys=['pilot_summary', 'pool_diag', 'reason', 'stage0'] (lacks per-chain per-sweep readouts); re-ran the exact 4 pilot sentences x {8, 10, empty} at R=64 (two halves of 32), T=200, seeds (11001, 22003). Total runtime `6.19` min.
- **Candidate sets `K` (`16` sentences/class = `8`/sense, seed `0`):** `apple`: `|K|=56` (mean `f_0` mass `0.565`), `bass`: `|K|=57` (mean `f_0` mass `0.840`), `spring`: `|K|=49` (mean `f_0` mass `0.474`), `seal`: `|K|=52` (mean `f_0` mass `0.415`).
- **Corpus priors `M` per `(n, p)`:** `(37, 23)`: `M=300`, `(37, 17)`: `M=300`, `(29, 15)`: `M=300`, `(35, 13)`: `M=300`.

### Subsample Scaling by `m` (`c = 8`, Window `[100,200]`)

| Sentence | `m` | Drift (grp) | Floor (grp) | Drift (full `V`) | Floor (full `V`) | `E_hat` | `N_hat` | `N_hat / E_hat` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `apple:train:1714` | 4 | 0.0042 | 0.0047 | 0.5801 | 0.7145 | 4.1705 | 0.4203 | 0.101 |
| `apple:train:1714` | 8 | 0.0052 | 0.0059 | 0.5316 | 0.6377 | 4.2569 | 0.2938 | 0.069 |
| `apple:train:1714` | 16 | 0.0032 | 0.0040 | 0.4500 | 0.5569 | 4.6359 | 0.1737 | 0.037 |
| `apple:train:1714` | 32 | 0.0026 | 0.0035 | 0.3870 | 0.4936 | 4.5015 | 0.1058 | 0.024 |
| `bass:test:862` | 4 | 0.0074 | 0.0108 | 0.6435 | 0.8215 | 3.8997 | 0.6670 | 0.171 |
| `bass:test:862` | 8 | 0.0070 | 0.0093 | 0.5469 | 0.7218 | 4.4141 | 0.5070 | 0.115 |
| `bass:test:862` | 16 | 0.0050 | 0.0071 | 0.4683 | 0.6103 | 4.2745 | 0.3645 | 0.085 |
| `bass:test:862` | 32 | 0.0031 | 0.0037 | 0.4196 | 0.5322 | 4.4896 | 0.2630 | 0.059 |
| `spring:train:817` | 4 | 0.0150 | 0.0158 | 0.6574 | 0.8233 | 12.9355 | 0.6515 | 0.050 |
| `spring:train:817` | 8 | 0.0095 | 0.0105 | 0.5825 | 0.7712 | 13.7429 | 0.4648 | 0.034 |
| `spring:train:817` | 16 | 0.0066 | 0.0083 | 0.4983 | 0.6865 | 14.3268 | 0.3260 | 0.023 |
| `spring:train:817` | 32 | 0.0030 | 0.0040 | 0.4396 | 0.5973 | 14.1286 | 0.2123 | 0.015 |
| `seal:train:25` | 4 | 0.0473 | 0.0819 | 0.5537 | 0.8212 | 6.8183 | 0.4810 | 0.071 |
| `seal:train:25` | 8 | 0.0311 | 0.0557 | 0.5157 | 0.7458 | 6.8976 | 0.4050 | 0.059 |
| `seal:train:25` | 16 | 0.0300 | 0.0579 | 0.4448 | 0.6685 | 7.0762 | 0.2749 | 0.039 |
| `seal:train:25` | 32 | 0.0243 | 0.0484 | 0.4002 | 0.5516 | 7.1172 | 0.1904 | 0.027 |

## Figures

- [fig1_floor_and_meaning_scaling.png](figures/fig1_floor_and_meaning_scaling.png)

## Artefacts

- `/mnt/storage/simonelusetti/lion/forge/xps/ff32cfd4/5e5909d9/chord_reach_pilot_diagnostic.pt`
- `/mnt/storage/simonelusetti/lion/forge/xps/a746a24e/808c2a74/pilot_floor_artefacts.pt`
- `/home/simonelusetti/lion/experiments/pilot_floor/results.json`
- `/home/simonelusetti/lion/experiments/pilot_floor/resolved_config.yaml`
- `/home/simonelusetti/lion/experiments/pilot_floor/figures/fig1_floor_and_meaning_scaling.png`
