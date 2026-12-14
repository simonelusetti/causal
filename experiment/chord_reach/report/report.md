# Experiment: `chord_reach`

> [!WARNING]
> **Stopped at Stage 2 pilot sizing:** No (R, N_cls>=8, N_s>=8) plan fits within 10.0 GPU-hours (eff_steps/s=4244.8, c8_floor_med=0.5248, R_from_med=512, R_from_max=512).

## Master Table (G1–G3, P1–P9)

| ID | What was predicted | What was measured | Interval | Verdict |
|---|---|---|---|---|
| P9 | Residual ratios ~0.97, 0.81, 1.13; 74% >=1, med 1.94; spread >> drift | ratios 0.971, 0.811, 1.129; 73.7% >=1, med 1.938; spread/drift 9.1x–16.9x | tol <=0.02 | as predicted |
| G1 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| G2 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| G3 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P1 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P2 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P3 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P4 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P5 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P6 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P7 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |
| P8 | — | not run (stopped at Stage 2 sizing) | — | inconclusive |

## Stage 2 Pilot Diagnostic
- Elapsed: `13.77` min (`3,507,200` forward steps across 12 pilot units at `R = 64`, `T = 200`), throughput `4,244.8` steps/sec.
- Qualifying S2 classes from CoarseWSD-20 (`|V| = 28,890`, `n <= 48`, `>= 12` WPs on each side, `>= 200` S3 corpus sentences per length): `11` classes (`apple`, `bass`, `spring`, `seal`, `square`, `bow`, `club`, `crane`, `arm`, `mole`, `chair`); S3 raw corpus pool = `36,310` sentences (`12,250` from CoNLL-2003 train + `24,060` from CoarseWSD-20).
- `c = 8` TV floor (`||rho^(1) - rho^(2)||_TV` over `V`) at `R = 64`: median `0.5248`, max `0.5915` (target `delta/5 = 0.01`, i.e. `52.5x` above cap; reaching `0.01` via `1/sqrt(R)` scaling requires `R ~ 1.76e5` chains, far above the `R_max = 512` cap where projected floor is still `~0.186`).
- Even capped at `R = 512`, projected cost is `2,369.9 s/sentence` (`84.3` GPU-hours for the minimum `8 classes x 2 senses x 8 sentences = 128` sentences, exceeding the `8–10` GPU-hour budget).

| Setting | Sentence (`n`, `K_free`) | `[50,150]` drift | `[50,150]` floor | `[100,200]` drift | `[100,200]` floor |
|---|---|---:|---:|---:|---:|
| `c = 8` | `apple:train:1714` (`37`, `15`) | 0.3668 | 0.4797 | 0.3870 | 0.4936 |
| `c = 8` | `bass:test:862` (`37`, `15`) | 0.3778 | 0.4979 | 0.4196 | 0.5322 |
| `c = 8` | `spring:train:817` (`29`, `15`) | 0.4848 | 0.5915 | 0.4396 | 0.5973 |
| `c = 8` | `seal:train:25` (`35`, `15`) | 0.4175 | 0.5713 | 0.4002 | 0.5516 |
| `c = 10` | `apple:train:1714` (`37`, `19`) | 0.4402 | 0.5692 | 0.4437 | 0.5893 |
| `c = 10` | `bass:test:862` (`37`, `19`) | 0.4158 | 0.5798 | 0.3543 | 0.6025 |
| `c = 10` | `spring:train:817` (`29`, `19`) | 0.4777 | 0.5890 | 0.4927 | 0.6712 |
| `c = 10` | `seal:train:25` (`35`, `19`) | 0.3472 | 0.5850 | 0.3632 | 0.5839 |
| `empty` | `apple:train:1714` (`37`, `37`) | 0.4593 | 0.6327 | 0.4275 | 0.6359 |
| `empty` | `bass:test:862` (`37`, `37`) | 0.5146 | 0.7073 | 0.4370 | 0.7228 |
| `empty` | `spring:train:817` (`29`, `29`) | 0.4228 | 0.7213 | 0.4930 | 0.7480 |
| `empty` | `seal:train:25` (`35`, `35`) | 0.4785 | 0.6467 | 0.4884 | 0.6699 |

## Artefacts
- `/mnt/storage/simonelusetti/lion/forge/xps/3ac912a4/e8e8f324/chord_order_artefacts.pt`
- `/mnt/storage/simonelusetti/lion/forge/xps/218d0066/2a709f10/influence_profile_artefacts.pt`
- `/mnt/storage/simonelusetti/lion/forge/xps/ff32cfd4/5e5909d9/chord_reach_pilot_diagnostic.pt`
