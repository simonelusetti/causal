# pilot_floor — formal

### Set R1 — data
signature: the four pilot sentences of chord_reach (`apple:train:1714`, `bass:test:862`, `spring:train:817`, `seal:train:25`), their classes, and the kept sets $F_8$, $F_{10}$ and the empty set; the pilot artefact `/mnt/storage/simonelusetti/lion/forge/xps/ff32cfd4/5e5909d9/chord_reach_pilot_diagnostic.pt`; if it lacks each chain's readout at every sweep, the pilot is re-run with the same settings ($R=64$ as two halves of 32, $T=200$, same seeds) storing them

### Set R2 — candidate sets
signature: per class, $K$ = tokens in the top 20 of $f_0(\cdot\mid x_{-0})$ for at least two sentences of the class (from chord_reach's chosen sentences of that class), plus the noun itself, capped at 64 by summed probability; reused from chord_reach if stored

### Set R3 — subsamples and windows
signature: per half, subsamples of $m\in\{4,8,16,32\}$ chains, 20 random subsamples per $m$; windows $[50,150]$ and $[100,200]$; corpus prior as computed by chord_reach (recomputed if not stored)

### Est F1 — grouped drift and floor
uses: @meaning.A1 @meaning.D18 @R1 @R2 @R3
signature: as the plateau statistic of chord_reach, with every law read through $\pi_K$: drift $=\|\pi_K\hat\rho_{S,W_a}-\pi_K\hat\rho_{S,W_b}\|_{TV}$, floor $=\|\pi_K\hat\rho^{(1)}_{S,W}-\pi_K\hat\rho^{(2)}_{S,W}\|_{TV}$, each at every subsample size $m$; the same over all of $V$ for comparison

### Est F2 — scaling of the floor
uses: @F1
signature: slope $b$ of $\log(\text{mean floor})$ against $\log m$ over $m\in\{4,8,16,32\}$, per unit, grouped and over $V$

### Est F3 — meaning signal and noise on the candidates
uses: @meaning.D11 @meaning.D13 @meaning.D17 @R1 @R2 @R3
signature: at $c\in\{8,10\}$ with the corpus prior, centred half-estimates $\hat u^{(1)},\hat u^{(2)}$ on $K$; signal $\hat E=\langle\hat u^{(1)},\hat u^{(2)}\rangle/|K|$; noise $\hat N=\|\hat u^{(1)}-\hat u^{(2)}\|^2/(4|K|)$, each at every $m$

### Est F4 — chains needed
uses: @F1 @F2 @F3
signature: extrapolating with the fitted slopes: $R_{\text{gate}}$, the number of chains per half at which the grouped floor reaches 0.01; $R_{\text{mean}}$, the number at which $\hat N\le\hat E/5$ for one sentence; and $R_{\text{mean}}/16$, the same for a class of 16 sentences pooled

### Pred P1 — the grouped floor falls as one over root m
uses: @F2
hypothesis: chains are independent and the grouped readout has $|K|+1\le65$ categories, so each category's average has variance proportional to $1/m$ and the floor falls as $m^{-1/2}$: slope $b=-0.5$
null: a few chains dominate (heavy-tailed readouts), and the slope is shallower than $-0.5$; over all of $V$ a shallower slope is expected at small $m$ because many tokens are seen by too few chains
noise: spread of the slope over the 20 subsamples, about 0.05 (guess)

### Pred P2 — grouped floor at 32 chains
uses: @F1
status: guess
Between 0.1 and 0.25 at $c=8$, against 0.48 to 0.60 over all of $V$.

### Pred P3 — meaning at 32 chains per half
uses: @F3
status: guess
At $c=8$, $\hat N$ is about as large as $\hat E$ for one sentence.

### Dec X1 — per-sentence gates are affordable
uses: @P1 @P2 @P3
then: if $R_{\text{gate}}\le512$ and $R_{\text{mean}}\le512$, chord_reach_v2 keeps per-unit gates on grouped laws, sized from these numbers

### Dec X2 — only pooled statistics are affordable
uses: @P1 @P2 @P3
then: if $R_{\text{gate}}>512$ but $R_{\text{mean}}/16\le512$, chord_reach_v2 applies its gates to class-pooled statistics, not per sentence

### Dec X3 — the chord is not estimable at this scale
uses: @P1 @P2 @P3
then: if even $R_{\text{mean}}/16>512$, no rerun; first look in the theory for a lower-variance estimator of the chord
