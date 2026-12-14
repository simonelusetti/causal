# chord_reach — formal

### Set S1 — model and vocabulary
signature: the BERT-base checkpoint recorded in the chord_order artefacts (bert-base-cased if none is recorded); $V$ = its vocabulary without [PAD], [UNK], [CLS], [SEP], [MASK] and [unusedN]; sentences are wordpiece sequences between [CLS] and [SEP]

### Set S2 — receivers and classes
signature: classes = CoarseWSD-20 nouns that are a single wordpiece in $V$; per noun its two most frequent senses; per sense $N_s$ sentences (self-sized, at least 8) with at least 12 wordpieces on each side of the receiver and length $n\le48$; sentences drawn at random with seed 0

### Set S3 — reference corpus
uses: @S2
signature: all CoNLL-2003 train sentences and all CoarseWSD-20 sentences, minus every sentence chosen in @S2; grouped by wordpiece length $n$

### Set S4 — reach grid and clipped sets
uses: @meaning.A1
signature: $c\in\{2,3,4,6,8,10\}$ with clipped set $F_c$; $c=10$ ($2c-1=19$ free positions) lies outside the regime of @meaning.A1 and probes it; the empty clipped set gives the chain prior

### Set S5 — chains
signature: $R$ independent chains per clipped set, split into two halves of $R/2$ with distinct seeds; $R$ self-sized in the pilot between 64 and 512; $T=200$ sweeps; candidate windows $W\in\{[50,150],[100,200]\}$

### Set S6 — thresholds
uses: @meaning.A1 @meaning.D14 @meaning.A2
signature: $\delta=0.05$ (total variation, @meaning.A1); $\kappa=0.5$ (@meaning.D14); 5% quantile (@meaning.A2); subspace dimensions $d\in\{1,2,3,5,8\}$; budget 8 to 10 hours of GPU time in total

### Set S7 — candidate set
signature: per class, $K$ = tokens in the top 20 of $f_0(\cdot\mid x_{-0})$ for at least two sentences of the class, plus the noun itself, capped at 64 by summed probability; fixed before any chain runs

### Set S8 — stored artefacts
signature: `/mnt/storage/simonelusetti/lion/forge/xps/3ac912a4/e8e8f324/chord_order_artefacts.pt` and `/mnt/storage/simonelusetti/lion/forge/xps/218d0066/2a709f10/influence_profile_artefacts.pt`

### Est E1 — readout and chord
uses: @meaning.D8 @meaning.D9 @S5
signature: $\hat g_t=\frac{1}{R}\sum_{r}f_0(\cdot\mid x_S,X^{(r)}(\tau_t))$; $\hat\rho_S=\frac{1}{|W|}\sum_{t\in W}\hat g_t$; half-estimates $\hat\rho^{(1)}_S,\hat\rho^{(2)}_S$ from the two chain halves

### Est E2 — priors
uses: @meaning.D10 @meaning.D17 @E1 @S3
signature: chain prior $\hat\nu_{\text{chain}}=\hat\rho_\varnothing$; corpus prior $\hat\nu_\omega=\frac{1}{M}\sum_{y}f_p(\cdot\mid y_{-p})$ over the $M\ge200$ corpus sentences of the same length $n$, slot at the same position $p$

### Est E3 — meaning on the candidates
uses: @meaning.D11 @meaning.D13 @E1 @E2 @S7
signature: $\hat m^{(h)}_c=(\log\hat\rho^{(h)}_{F_c}-\log\hat\nu)|_K$ for halves $h=1,2$ and each prior; centred $\hat u^{(h)}_c=\hat m^{(h)}_c-\mathrm{mean}_K\,\hat m^{(h)}_c$

### Est E4 — reach summaries
uses: @meaning.D12 @meaning.C12 @E3
signature: energy $\hat E_c=\langle\hat u^{(1)}_c,\hat u^{(2)}_c\rangle/|K|$ per prior; prior-free increment $\hat J_{c,c'}=\langle\hat u^{(1)}_c-\hat u^{(1)}_{c'},\hat u^{(2)}_c-\hat u^{(2)}_{c'}\rangle/|K|$ for consecutive grid reaches; $\hat\Delta_c=\|\hat\rho_{F_c}-\hat\nu\|_{TV}$ over $V$

### Est E5 — plateau statistic
uses: @meaning.A1 @E1
signature: for a window $W$ with halves $W_a,W_b$: drift $=\|\hat\rho_{S,W_a}-\hat\rho_{S,W_b}\|_{TV}$ over $V$; floor $=\|\hat\rho^{(1)}_{S,W}-\hat\rho^{(2)}_{S,W}\|_{TV}$

### Est E6 — coherence statistic
uses: @meaning.A2 @meaning.D15 @S3
signature: mean of $\ell$ over 4 chain states per chain half in $W$, against the 5% quantile of $\ell$ over 200 corpus sentences of the same length

### Est E7 — prior difference
uses: @meaning.C15 @E2 @E4
signature: $\hat\delta=(\log\hat\nu_{\text{chain}}-\log\hat\nu_\omega)|_K$ centred; ratio $\|\hat\delta\|^2/(|K|\,\hat E_8)$, with $\hat E_8$ under the corpus prior

### Est E8 — shared-space capture
uses: @meaning.A3 @meaning.C9 @meaning.C15 @meaning.D16 @E3 @G1
signature: per sentence, with its chain prior if that passed @G1, else its corpus prior (by @meaning.C15 the corpus prior's offset can add one shared direction that never fades); for class sentence $s$ at reach $c$: $U_d$ = top-$d$ principal subspace of $\{\tfrac12(\hat u^{(1)}+\hat u^{(2)})_{s'}\}_{s'\ne s}$; capture $\hat\kappa_d(c)=\sum_s\langle P_{U_d}\hat u^{(1)}_s,\hat u^{(2)}_s\rangle/\sum_s\langle\hat u^{(1)}_s,\hat u^{(2)}_s\rangle$; rotation null: the same with each $\hat u_s$ rotated by an independent random orthogonal map of the centred space

### Est E9 — nesting ratio
uses: @meaning.C10 @E8
signature: $\hat\gamma_d(c,c')$ = capture of reach-$c'$ vectors by $U_d$ fitted at reach $c<c'$, divided by $\hat\kappa_d(c')$; pairs $(c,c')\in\{(4,8),(3,6),(4,6)\}$

### Est E10 — sense share
uses: @meaning.D11 @meaning.D13 @E3 @S2
signature: leave-one-out sense direction $w$ = difference of the two senses' mean $\tfrac12(\hat u^{(1)}+\hat u^{(2)})$ over the other sentences; share $=\sum_s\langle P_w\hat u^{(1)}_s,\hat u^{(2)}_s\rangle/\sum_s\langle\hat u^{(1)}_s,\hat u^{(2)}_s\rangle$; null: sense labels permuted within the class

### Est E11 — stored observations recomputed
uses: @meaning.O1 @meaning.O2 @meaning.O3 @S8
signature: from the stored artefacts: the pairwise-test residual over interaction (overall, distance 1, distance 8); the fraction of positions with summed single-swap influence at least 1 and its median; the ratio of spread across seeds to drift within a chain

### Gate G1 — plateau
uses: @meaning.A1 @E5 @S6
pass: for the unit (sentence, clipped set), some candidate window has drift $\le\delta$; a unit whose floor exceeds $\delta/5$ in every window is inconclusive, not failed; failing and inconclusive units are excluded from every statistic that uses that chord

### Gate G2 — coherence
uses: @meaning.A2 @E6 @G1
pass: for the unit (sentence, clipped set), both chain halves reach at least the 5% quantile; failing units are excluded like those failing @G1

### Gate G3 — fixed functions
uses: @meaning.A3 @E8 @E9 @meaning.D14 @E10
pass: for a class, restricted to units in $R_\kappa$ under the prior used in @E8: $\hat\kappa_5(c)\ge3\times$ its rotation null at every $c\ge4$ with at least 6 units in $R_\kappa$, and $\hat\gamma_5(4,8)\ge0.6$; failing classes are excluded from @E10

### Pred P1 — plateau pass rates
uses: @G1
status: guess
At least 90% of units pass at $c\le8$; fewer at $c=10$; fewer than half of the chain-prior units pass.

### Pred P2 — coherence pass rate
uses: @G2
status: guess
At least 90% of units pass at $c\le8$.

### Pred P3 — small effects
uses: @E3 @meaning.D14 @E8 @meaning.C15
status: guess
Under the prior used in @E8, at most half of the units are in $R_\kappa$ at $c=2$ and at least 80% at $c\ge6$; with the corpus prior everywhere, fewer, by up to the offset $\max_K|\hat\delta|$ (@meaning.C15).

### Pred P4 — reach decay
uses: @E4 @meaning.O2 @G1
status: guess
$\hat J$ decreases with $c$; a power law in $c$ fits its decay at least as well as an exponential (by held-out error), as the influence profile of @meaning.O2 suggests; $\hat E_8$ under the chain prior is detectable (pooled $z\ge3$) and $\hat E_8/\hat E_2$ lies in $[0.03,0.3]$ where the chain prior passes @G1.

### Pred P5 — shared space
uses: @E8 @meaning.A3
hypothesis: under @meaning.A3 with $U_d$ containing the live contrasts, $\hat\kappa_d\ge1-(\text{energy of dead contrasts and error})/\text{energy}$; guessed $\hat\kappa_5\ge0.7$ at $c\ge4$
null: without shared functions the centred vectors are isotropic and $\hat\kappa_d=d/(|K|-1)$, about 0.08 for $d=5$, $|K|=64$; the rotation null reproduces this
noise: numerator and denominator are half-split products whose two factors carry independent noise, so neither is biased by it; noise in the fitted $U_d$ can only lower the capture under the hypothesis and leaves the null unchanged; the bootstrap over sentences gives the standard error, required at most 0.05 pooled

### Pred P6 — nesting
uses: @E9 @meaning.C10
hypothesis: @meaning.C10 gives $V_{c'}\subseteq V_c$, so $\hat\gamma_5(c,c')\approx1$ up to estimation error
null: with no nesting the far vectors behave as rotated, and $\hat\gamma_5=(d/(|K|-1))/\hat\kappa_5(c')$
noise: bootstrap over sentences; standard error at most 0.1 per pair

### Pred P7 — prior difference
uses: @E7 @meaning.C15 @G1
status: guess
The chain prior wanders where it fails @G1, and the non-constant part of $\hat\delta$ is at least 0.2 of the far meaning energy; where it passes, at most 0.2.

### Pred P8 — senses
uses: @E10
status: guess
The sense share rises with $c$, from about 0.1 at $c=2$ to at least 0.25 at $c=8$; the permutation null stays near $1/(|K|-1)$.

### Pred P9 — stored observations reproduce
uses: @E11
hypothesis: the reports were right: residual ratios about 0.97, 0.81 and 1.13; 74% of positions and median 1.94; spread across seeds well above drift within a chain
null: a reporting error: values differ from these by more than the noise
noise: fp16 storage, below 0.02 on each ratio

### Dec X1 — chord usable and A3 holds
uses: @P1 @P2 @P5 @P6 @meaning.A1 @meaning.A2 @meaning.A3
then: record the gates and the A3 test as checked observations; @meaning.A1, @meaning.A2 and @meaning.A3 stand in their regimes; read the reach curve and the senses as results

### Dec X2 — chord not usable
uses: @P1 @P2 @G1 @G2 @meaning.D6 @meaning.D7
then: if fewer than 70% of units pass @G1 or @G2 at $c\le8$, nothing downstream is read; revisit the chain rule and start (@meaning.D6, @meaning.D7) before any rerun

### Dec X3 — chord usable, A3 fails
uses: @P5 @P6 @G3 @meaning.D11 @meaning.A3
then: if most classes fail @G3, distinctions as fixed contrasts do not hold in BERT; meaning (@meaning.D11) stands, and the theory needs a replacement for @meaning.A3

### Dec X4 — prior
uses: @P1 @P7 @G1 @meaning.D10 @meaning.C15
then: if the chain prior fails @G1 for most units, adopt the corpus prior in @meaning.D10; if additionally $\hat\delta$ is nearly constant on $K$, record that the choice does not affect distinctions (@meaning.C15)

### Dec X5 — short reach
uses: @P4 @G3
then: if $\hat E_c$ and $\hat J$ are undetectable beyond $c=3$, meaning is short-range in BERT; read @G3 only where there is signal

### Dec X6 — stored observations
uses: @P9 @meaning.O1 @meaning.O2 @meaning.O3
then: values that reproduce turn @meaning.O1, @meaning.O2, @meaning.O3 to `status: checked`; values that do not are corrected and the cascade runs from them
