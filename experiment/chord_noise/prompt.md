# chord_noise: prompt for Claude Code

## How to run this
Run end to end without stopping for confirmation. This run only calibrates the measurement pipeline and measures its noise; it decides nothing about the theory. Expect about 2 GPU hours for the BERT stage; the synthetic stage is small. Follow the repository's experiment conventions (as in `experiments/chord_reach` and `experiments/pilot_floor`): code in `experiments/chord_noise/`, report at `experiments/chord_noise/report/report.md`, artefacts in a fresh directory, nothing overwritten; save after each stage. Compute softmaxes and logarithms in fp32. Store every chain's window-average readout on the candidate set plus the lumped bucket (and, for the synthetic model, on all states), per window half, and its one-readout value, so that later analyses need no rerun. Ids such as [[chord_noise.formal#Cal K1 — the chord is unbiased|K1]] or [[chord_noise.formal#Pred P1 — BERT chains are independent|P1]] name items of the design, reproduced in full in the last section, Design items; the report uses them as row keys. A reference written like [[chord_noise.formal#...|K1]] is a link in the notes this prompt comes from; read it as the id K1. Ids that start with an @ and the word meaning name items of the theory behind the design; you do not need them. Record the GPU seconds of every BERT unit and pool, for a cost model.

## Objects
A sentence is a token sequence $x$; the receiver is one position, written 0, and others are named by their offset from it. A single-site conditional $f_k(\cdot\mid x_{-k})$ is the distribution at position $k$ given all other positions. A chord chain keeps a set $S$ of positions fixed, starts every other position (the receiver included) from an independent uniform draw, and repeats sweeps; each sweep visits the free positions in a fresh random order and redraws each from its single-site conditional given the current state. The readout at sweep $t$ is $f_0$ at the moment the receiver is visited. For reach $c$, $F_c$ is the set of positions at offset $|k|\ge c$; the empty set gives the chain prior. Grouping: for a candidate set $K$, a distribution is read on $K$ plus one bucket for all other tokens. Every statistic below uses two independent halves of each pool of chains ([[chord_noise.formal#Set S2 — chains and windows|S2]]), so that products across the halves are free of noise bias.

## Stage 1: calibration on a synthetic model
Build the synthetic model ([[chord_noise.formal#Set S1 — synthetic model|S1]]), its labels and corpus ([[chord_noise.formal#Set S3 — synthetic labels and corpus|S3]]). Compute the exact answers: the exact chord $\rho_{F_c}(x)\propto P^c(x_{-c},x)P^c(x,x_c)$; the exact prior, uniform for both the chain prior and the corpus prior; exact meaning $\log\rho_{F_c}-\log\pi$; the exact label share from the exact meaning vectors; the exact corpus-prior variance from the pair law $\pi(a)P^2(a,b)$ of the receiver's neighbours; and, for [[chord_noise.formal#Cal K3 — the drift statistic|K3]], the exact readouts of the early variant, by propagating the law of the three free positions at $c=2$ ($30^3$ states) through each sweep, averaged over the six scan orders, starting from uniform. Run chains with the synthetic conditionals at every pool size and variant of [[chord_noise.formal#Set S2 — chains and windows|S2]], compute [[chord_noise.formal#Est E1 — chord per pool|E1]] to [[chord_noise.formal#Est E9 — residual log bias|E9]], and evaluate [[chord_noise.formal#Cal K1 — the chord is unbiased|K1]], [[chord_noise.formal#Cal K2 — noise falls as one over R|K2]], [[chord_noise.formal#Cal K3 — the drift statistic|K3]], [[chord_noise.formal#Cal K4 — meaning energy recovered|K4]], [[chord_noise.formal#Cal K5 — a planted label recovered|K5]], [[chord_noise.formal#Cal K6 — corpus prior noise as predicted|K6]], [[chord_noise.formal#Cal K7 — reach effect recovered|K7]] and [[chord_noise.formal#Cal K8 — per-unit standard errors|K8]] with the tolerance of [[chord_noise.formal#Set S4 — calibration tolerance|S4]]. The 512 extra sentences of [[chord_noise.formal#Set S1 — synthetic model|S1]] need only what [[chord_noise.formal#Cal K5 — a planted label recovered|K5]] and [[chord_noise.formal#Est E9 — residual log bias|E9]] use. For [[chord_noise.formal#Cal K3 — the drift statistic|K3]] (i), also run chains started from the exact conditional of the free positions (forward filtering, backward sampling). For [[chord_noise.formal#Est E9 — residual log bias|E9]], run each pool twice with independent seeds, one replicate giving the error and the other the covariate. Standard errors per unit follow [[chord_noise.formal#Est E4 — half-window drift|E4]] and [[chord_noise.formal#Est E5 — meaning energy and noise|E5]]; [[chord_noise.formal#Cal K8 — per-unit standard errors|K8]] checks them. If any check fails, stop and report which ([[chord_noise.formal#Dec X0 — calibration fails|X0]]).

## Stage 2: noise on BERT
For the units of [[chord_noise.formal#Set S5 — BERT units|S5]], run independent pools at every BERT pool size of [[chord_noise.formal#Set S2 — chains and windows|S2]]. Compute the floor and its slopes per kept set ([[chord_noise.formal#Est E2 — floor|E2]], [[chord_noise.formal#Est E3 — scaling slope|E3]]), the drift ([[chord_noise.formal#Est E4 — half-window drift|E4]]) with its per-unit null standard error, for every kept set including the empty one, meaning energy and noise with both priors split by halves ([[chord_noise.formal#Est E5 — meaning energy and noise|E5]]), the reach-effect energies ([[chord_noise.formal#Est E6 — reach effect energy|E6]]), and the corpus prior's noise in both spaces at both corpus sizes of [[chord_noise.formal#Set S6 — BERT corpus|S6]] ([[chord_noise.formal#Est E7 — corpus prior noise|E7]]). Report each unit's mean relative variance $\bar r$ as [[chord_noise.formal#Dec X4 — log bias in doubt|X4]] specifies. Report rows [[chord_noise.formal#Pred P1 — BERT chains are independent|P1]], [[chord_noise.formal#Pred P2 — BERT meaning noise falls as one over R|P2]] and [[chord_noise.formal#Pred P3 — corpus prior noise|P3]] with the tolerances of [[chord_noise.formal#Set S7 — BERT tolerances|S7]], and say which branch of [[chord_noise.formal#Dec X1 — sizing law|X1]], [[chord_noise.formal#Dec X2 — choice of prior|X2]], [[chord_noise.formal#Dec X3 — plateau in doubt|X3]] and [[chord_noise.formal#Dec X4 — log bias in doubt|X4]] applies.

## Report
Start with a table with one row per id: K1 to K8 (one line per reach, variant or prior as the item lists) and P1 to P3. Columns: required or predicted (copied from Design items), measured, interval, verdict (pass or fail for K rows; as predicted, not, or inconclusive for P rows). Then the [[chord_noise.formal#Est E9 — residual log bias|E9]] table by bins of $\bar r$, per prior and variant, with intervals. Then, per BERT unit and pool size: floor, drift and its standard error, meaning energy, its standard error and noise for each prior, $\bar r$, reach-effect energies, corpus-prior noise, and GPU seconds. Then which branch of each decision applies, and every artefact path. Do not interpret beyond the tables.

## Design items
The full design, item by item. Set: a choice fixed for this run. Est: how a number is computed, with its bias and noise. Cal: a check against a known answer. Pred: a prediction, frozen before the run. Dec: what happens after an outcome.

### Set S1 — synthetic model
stage: calibration
uses: @meaning.R1
signature: an instance of @meaning.R1: 30 states on a ring, kernel $P=0.7\,L+0.3\,U$ with $L=\tfrac12I+\tfrac14(\text{step left}+\text{step right})$ and $U$ uniform, so $\pi$ is uniform and $P$ is positive and symmetric; sentences of length 37, receiver at position 18, sampled from the stationary chain with numpy default_rng(0): 64 sentences, plus 512 more used only by K5 and E9 (for these, only the pools that K5 and E9 need) single-site conditionals $f_k(x\mid x_{-k})\propto P(x_{k-1},x)P(x,x_{k+1})$ (one-sided at the ends); candidate set $K$ = all 30 states (so the lumped bucket is empty); reaches $c\in\{2,4,8\}$; $\phi_2(v)=\sqrt2\cos(2\pi v/30)$, fixed explicitly because the second eigenvalue of $P$ is double (rotation symmetry), so "the" second eigenfunction is not unique

### Set S2 — chains and windows
stage: calibration
signature: for every unit, independent pools of $R\in\{16,32,64,128,256\}$ chains (synthetic) or $R\in\{16,32,64,128\}$ (BERT), each pool split into two halves of $R/2$, every chain with its own seed, start and scan orders; $T=200$ sweeps; window $W=$ sweeps 101 to 200, with halves $W_a=$ 101–150 and $W_b=$ 151–200; one-readout variant: the readout of sweep 200 only; early variant (synthetic, $c=2$): $T=12$, window sweeps 3–12, halves 3–7 and 8–12

### Set S3 — synthetic labels and corpus
stage: calibration
uses: @S1
signature: planted label at reach $c$: 1 if $\phi_2(x_{-c})+\phi_2(x_c)>0$, else 0; synthetic corpus: 100 independent draws of $M$ stationary sentences for each $M\in\{300,20000\}$, each draw split into halves of $M/2$; the first draw of each size supplies the corpus prior wherever a single one is needed

### Set S4 — calibration tolerance
stage: calibration
signature: $z=3.22$, the two-sided Bonferroni value at overall level 5% for the 38 comparisons of the calibration stage: K1 at three reaches in two variants (6), K2 at three reaches (3), K3 at three reaches plus its positive control (4), K4 at three reaches with three priors (9), K5 at three reaches (3), K6 three times (3), K7 at two reach pairs in two variants (4), K8 at three reaches for two statistics (6); standard errors are treated as normal (64 or more sentences, or 100 corpus draws)

### Set S5 — BERT units
stage: noise
signature: model and vocabulary as in chord_reach (bert-base-cased without [PAD], [UNK], [CLS], [SEP], [MASK] and [unusedN]; lengths in wordpieces between [CLS] and [SEP]); 8 sentences, two per class for apple, bass, spring and seal: chord_reach's four pilot sentences (apple:train:1714, bass:test:862, spring:train:817, seal:train:25) and, per class, the first sentence, after shuffling with numpy default_rng(0) the list in the order chord_reach's loader yields it, among CoarseWSD-20 sentences (all splits) of that noun labelled with its most frequent sense other than the pilot sentence's sense, with at least 12 wordpieces on each side of the noun and length at most 48 (if none qualifies, the same rule with the pilot sentence's sense, flagged); kept sets $F_2$, $F_4$, $F_8$, $F_{10}$ and the empty set (40 units); candidate sets $K$ loaded from pilot_floor's artefact, /mnt/storage/simonelusetti/lion/forge/xps/a746a24e/808c2a74/pilot_floor_artefacts.pt

### Set S6 — BERT corpus
stage: noise
signature: for each unit's length $n$ and receiver position $p$: corpus sentences of length $n$ from CoNLL-2003 train and CoarseWSD-20, excluding the units' sentences; $M=300$ and $M=M_{\max}$, all such sentences (reported per length; where fewer than 300 exist, all of them, flagged), subsample and halves drawn with numpy default_rng(0)

### Set S7 — BERT tolerances
stage: noise
signature: slope comparisons (P1 once over all 40 units, P2 at four reaches over 8 units each: 5 comparisons, two-sided Bonferroni at 5%) use jackknife standard errors over units with Student quantiles: $t_{39}=2.71$ for P1 and $t_{7}=3.50$ for P2; $z_{\text{drift}}=2.96$, one-sided Bonferroni at 5% for the 32 units of X3 (the 24 with $c\le8$ and the 8 empty-set units), on the per-unit null standard error of E4

### Est E1 — chord per pool
uses: @meaning.D8 @meaning.D9 @meaning.D18
stage: calibration
signature: in each pool, $\hat\rho^{(h)}_S$ = mean over chain half $h$ of each chain's window-average readout, $\hat\rho_S=\tfrac12(\hat\rho^{(1)}_S+\hat\rho^{(2)}_S)$; all comparisons on $\pi_K$ of these laws
bias: none, since $\hat\rho^{(h)}_S$ averages independent copies of the quantity whose expectation defines $\rho_S$ in @meaning.D9
noise: measured by the floor, the next item

### Est E2 — floor
uses: @E1
stage: calibration
signature: $F=\|\pi_K\hat\rho^{(1)}_S-\pi_K\hat\rho^{(2)}_S\|_2^2$ (and the same in total variation, reported)
bias: $\mathbb E F=2\sum_v\mathrm{Var}\,\hat\rho^{(h)}_S(v)=4\sum_v\sigma^2_v/R$, with $\sigma^2_v$ the variance of one chain's window average; and $\mathbb E\|\hat\rho_S-\rho_S\|_2^2=\tfrac14\mathbb E F$
noise: spread over units

### Est E3 — scaling slope
uses: @E2
stage: calibration
signature: slope of $\log\bar F(R)$ against $\log R$, with $\bar F(R)$ the mean of $F$ over the units of one reach (synthetic) or one kept set (BERT), each unit with its own independent pool at each $R$
bias: $\mathbb E\bar F(R)\propto1/R$ exactly for independent chains with bounded readouts, whatever the tail of the readouts; the log of a finite mean adds a Jensen term, constant across $R$ while the relative spread of $\bar F$ is
noise: standard error by bootstrap over units

### Est E4 — half-window drift
uses: @meaning.A1 @meaning.D18 @E1
stage: calibration
signature: $D=\langle\Delta^{(1)},\Delta^{(2)}\rangle$ with $\Delta^{(h)}=\pi_K\hat\rho^{(h)}_{S,W_a}-\pi_K\hat\rho^{(h)}_{S,W_b}$; it estimates $\|\pi_K\rho_{S,W_a}-\pi_K\rho_{S,W_b}\|_2^2$; since total variation is at least half the $L_2$ distance and, by convexity, the distance between two window-half averages is at most the largest distance between two sweeps, $\tfrac12\sqrt{\max(D,0)}$ estimates a lower bound on the $\delta$ of @meaning.A1: $D$ well above zero refutes a flat window, $D$ near zero does not prove one
bias: none for the squared distance, since the two halves are independent
noise: per unit, the null variance $\mathrm{tr}(\hat\Sigma^{(1)}\hat\Sigma^{(2)})$, with $\hat\Sigma^{(h)}$ the sample covariance of the per-chain differences $\pi_K(\text{average over }W_a-\text{average over }W_b)$ in half $h$ divided by the chains in the half: under no drift it is exactly $\mathrm{Var}\,D$, and its estimate is unbiased because the halves are independent; over units, their spread

### Est E5 — meaning energy and noise
uses: @meaning.D11 @meaning.D10 @E1
stage: calibration
signature: $\hat u^{(h)}_c=\widetilde{\log}\,\pi_K\hat\rho^{(h)}_{F_c}-\widetilde{\log}\,\pi_K\hat\nu^{(h)}$ restricted to $K$ and centred (its plain mean over $K$ subtracted), with the prior split by the same halves (chain prior $\hat\rho^{(h)}_\varnothing$, or the corpus prior from corpus half $h$); $\widetilde{\log}\,\hat q(v)=\log\hat q(v)+\hat s^2_v/(2\hat q(v)^2)$, with $\hat s^2_v$ the sample variance (ddof 1) of the per-chain window averages at $v$ in that half divided by the number of chains in the half (for the corpus prior: of the per-sentence $f_p(v\mid y_{-p})$, divided by the sentences in the half); energy $\hat E_c=\langle\hat u^{(1)}_c,\hat u^{(2)}_c\rangle/|K|$; noise $\hat N_c=\|\hat u^{(1)}_c-\hat u^{(2)}_c\|^2/(4|K|)$
bias: the log of an average is biased low by about half its relative variance; the correction removes this to second order and the halves are independent, so $\hat E_c$ is unbiased up to higher-order terms in the relative noise; what those terms leave is measured by E9
noise: $\hat N_c$ per entry; the variance of $\hat E_c$ as for any product of independent halves, $\big(\hat u^{(2)\top}\hat\Sigma^{(1)}\hat u^{(2)}+\hat u^{(1)\top}\hat\Sigma^{(2)}\hat u^{(1)}-\mathrm{tr}(\hat\Sigma^{(1)}\hat\Sigma^{(2)})\big)/|K|^2$, floored at its last term, with $\hat\Sigma^{(h)}$ the first-order (delta-method) covariance of $\hat u^{(h)}$: the centred covariance of the per-chain values $a_v/\hat q(v)$, divided by the chains in the half, plus the same for the prior

### Est E6 — reach effect energy
uses: @meaning.D12 @meaning.C12 @E1
stage: calibration
signature: $Q(c,c')=\langle d^{(1)},d^{(2)}\rangle$ with $d^{(h)}=\pi_K\hat\rho^{(h)}_{F_c}-\pi_K\hat\rho^{(h)}_{F_{c'}}$, for $(c,c')\in\{(2,4),(4,8),(8,10)\}$ (BERT) and $\{(2,4),(4,8)\}$ (synthetic); prior-free
bias: none for $\|\pi_K\rho_{F_c}-\pi_K\rho_{F_{c'}}\|_2^2$, halves independent
noise: bootstrap over chains within halves, and over units

### Est E7 — corpus prior noise
uses: @meaning.D17 @E5
stage: calibration
signature: in probability space, $H_M=\|\pi_K\hat\nu^{(1)}_\omega-\pi_K\hat\nu^{(2)}_\omega\|_2^2$ for the two corpus halves of $M/2$ sentences; in log space, $G_M=\sum_{v\in K}(\widetilde{\log}\,\hat\nu^{(1)}_\omega(v)-\widetilde{\log}\,\hat\nu^{(2)}_\omega(v))^2/(4|K|)$ with $\widetilde{\log}$ of @E5, the corpus prior's share of $\hat N_c$ in the same units as $\hat E_c$
bias: $\mathbb EH_M=\tfrac4M\sum_v\sigma^2_v$ exactly, with $\sigma^2_v$ the variance of $f_p(v\mid y_{-p})$ over sentences; $\mathbb EG_M\approx\frac1{|K|}\sum_v\sigma^2_v/(M\nu(v)^2)$ to first order (delta method)
noise: spread over units, or over corpus draws (synthetic)

### Est E8 — label share
uses: @meaning.D13 @E5
stage: calibration
signature: for sentence $s$, directions $w^{(h)}_s$ = difference of the two label groups' means of $\hat u^{(h)}$ over the other sentences, $h=1,2$; share $=\sum_s\langle w^{(1)}_s,\hat u^{(1)}_s\rangle\langle w^{(2)}_s,\hat u^{(2)}_s\rangle/\langle w^{(1)}_s,w^{(2)}_s\rangle\big/\sum_s\langle\hat u^{(1)}_s,\hat u^{(2)}_s\rangle$
bias: the four factors of a numerator term come from independent halves, so noise in the direction does not shrink the projection, as it would with one direction from the same half; a ratio bias remains, of second order in the noise of $\langle w^{(1)}_s,w^{(2)}_s\rangle$
noise: bootstrap over sentences, paired with the exact share

### Est E9 — residual log bias
uses: @E5 @E7 @S1 @S2 @S3
stage: calibration
signature: on the synthetic model, the relative error of @E5 as a ratio of sums within bins, $\sum(\hat E_c-E_c^{\text{exact}})/\sum E_c^{\text{exact}}$, against the covariate $\bar r=\bar r_{\text{chord}}+\bar r_{\text{prior}}$, where $\bar r_\bullet=\frac1{|K|}\sum_{v\in K}\hat s^2_v/\hat q(v)^2$ for one half of that estimate; $\bar r$ taken from an independent replicate pool of the same size (so the covariate shares no noise with the error); on the 512 sentences of @S1, over every pool size of @S2, in the window and one-readout variants, with the chain prior and with the corpus prior at $M=300$; reaches pooled (at equal $\bar r$ the relative error does not depend on the reach in pre-checks); reported as a table by bins of $\bar r$, per prior and variant, each bin with its confidence interval
bias: none for the error itself, since the exact energy is computed; carrying the table to BERT assumes that $\bar r$ captures what drives the residual, a judgement
noise: bootstrap over sentences within each bin

### Cal K1 — the chord is unbiased
uses: @E1 @E2 @S1 @S2 @S4 @meaning.C7 @meaning.S9
stage: calibration
known: if the chord estimate is unbiased, $\sum_s\|\hat\rho_{F_c}-\rho_{F_c}\|_2^2/\sum_sF=\tfrac14$ in expectation (@E2), with the exact conditional $\rho_{F_c}\propto P^c(x_{-c},\cdot)P^c(\cdot,x_c)$ (@meaning.S9, @meaning.C7); a bias $b$ raises it to $\tfrac14+\|b\|^2/\mathbb EF$
pass: at $R=128$, in the window and the one-readout variants of @S2, the ratio within $z$ of @S4 bootstrap standard errors (over the 64 sentences) of 0.25, at each $c$ of @S1

### Cal K2 — noise falls as one over R
uses: @E2 @E3 @S1 @S2 @S4
stage: calibration
known: chains are independent, so the slope of @E3 is $-1$; a common bias cancels in $F$, so this checks independence (no shared seeds or state), not bias
pass: in the window variant, the slope within $z$ of @S4 standard errors of $-1$, at each $c$ of @S1

### Cal K3 — the drift statistic
uses: @E4 @S1 @S2 @S4
stage: calibration
known: (i) chains started from the exact conditional law of the free positions given the kept ones (forward filtering, backward sampling) stay in that law at every visit (Gibbs invariance), so $\mathbb ED=0$ exactly; (ii) in the early variant of @S2 at $c=2$ from the uniform start, the free block has $30^3$ states, so the law of the chain through each sweep, averaged over the six scan orders, and hence the exact readouts $g_t$ and the exact $\mathbb ED=\|\bar g_{3..7}-\bar g_{8..12}\|_2^2$, are computable
pass: (i) at $R=128$, mean of $D$ over the 64 sentences within $z$ of @S4 standard errors of 0, at each $c$ of @S1; (ii) at $R=128$, the mean paired difference between $D$ and its exact value within $z$ of @S4 standard errors of 0; $D$ for the uniform start on the main window is reported beside (i)

### Cal K4 — meaning energy recovered
uses: @E5 @K1 @S1 @S3 @S4 @meaning.M1 @meaning.C7
stage: calibration
known: exact meaning on the synthetic model is $\log\rho_{F_c}-\log\pi$ with $\rho_{F_c}$ as in @K1 (@meaning.M1 before linearisation), centred on $K$; the corpus prior of this model is exactly $\pi$ (@meaning.C7 with $\omega$ the model's own law)
pass: at $R=128$ in the window variant, the mean over sentences of $\hat E_c-E_c^{\text{exact}}$ (paired) within $z$ of @S4 bootstrap standard errors of 0, at each $c$ of @S1, with the chain prior and with the corpus prior at $M=20000$ and $M=300$ (where the correction is not negligible); the uncorrected estimator is reported beside it

### Cal K5 — a planted label recovered
uses: @E8 @S1 @S3 @S4
stage: calibration
known: with the planted labels of @S3 on the 512 sentences of @S1, the share of @E8 computed from the exact meaning vectors (both halves set to the exact vector)
pass: at $R=128$, the paired difference between the estimated and the exact share within $z$ of @S4 bootstrap standard errors of 0, at each $c$ of @S1

### Cal K6 — corpus prior noise as predicted
uses: @E7 @S1 @S3 @S4
stage: calibration
known: $\mathbb EH_M=\tfrac4M\sum_v\sigma^2_v$ (@E7), with $\sigma^2_v$ the variance of $f_{18}(v\mid y_{-18})\propto P(a,v)P(v,b)$ under the exact pair law $\pi(a)P^2(a,b)$ of the receiver's neighbours (a sum over 900 pairs); for $G_M$, the first-order value of @E7, accurate when $M$ is large
pass: mean of $H_M$ over the 100 draws of @S3 within $z$ of @S4 standard errors of its exact expectation, for each $M$ of @S3; mean of $G_M$ at $M=20000$ within $z$ standard errors of its first-order value; $G_{300}$ is reported against its first-order value

### Cal K7 — reach effect recovered
uses: @E6 @K1 @S1 @S2 @S4
stage: calibration
known: exact $\|\rho_{F_c}-\rho_{F_{c'}}\|_2^2$ per sentence from the exact conditionals of @K1
pass: at $R=128$, in the window and the one-readout variants, the mean over sentences of $Q(c,c')$ minus its exact value (paired) within $z$ of @S4 bootstrap standard errors of 0, for each synthetic pair of @E6

### Cal K8 — per-unit standard errors
uses: @E4 @E5 @K3 @K4 @S1 @S4
stage: calibration
known: if a per-unit standard error is right, the unit's error divided by it has standard deviation 1 over units; for $n=64$ units the standard deviation of a sample standard deviation is about $1/\sqrt{2\cdot63}=0.089$
pass: at $R=128$, (i) for chains started from the exact conditional on the main window, $D$ divided by its null standard error (@E4), and (ii) in the window variant with the chain prior, $(\hat E_c-E_c^{\text{exact}})$ divided by its standard error (@E5): the standard deviation over the 64 sentences within $z$ of @S4 times 0.089 of 1, at each $c$ of @S1

### Pred P1 — BERT chains are independent
uses: @E3 @S5 @S2 @S7
stage: noise
hypothesis: the slope of @E3, with $\bar F$ averaged over all 40 units of @S5, is $-1$, since $\mathbb E\bar F\propto1/R$ exactly for independent chains
null: chains share state or seeds, and the slope is shallower than $-1$
noise: jackknife over units

### Pred P2 — BERT meaning noise falls as one over R
uses: @E5 @E3 @P1 @S5 @S2 @S7
stage: noise
hypothesis: with the chain prior, $\hat N_c$ falls as $1/R$ (slope computed as in @E3, over the 8 units of each $c\in\{2,4,8,10\}$; the per-kept-set floor slopes are reported beside it), since to first order (delta method) the variance of a log of a mean is the relative variance of the mean
null: shallower, where second-order terms are large at small $R$
noise: jackknife over units

### Pred P3 — corpus prior noise
uses: @E7 @E5 @S6
stage: noise
status: guess
At $M=300$, $G_M$ is at least a tenth of the median over units of $\hat E_8$ with the corpus prior; on the synthetic model the first-order $G_{300}$ is 0.030 against an exact $E_8$ averaging 0.019.

### Dec X0 — calibration fails
uses: @K1 @K2 @K3 @K4 @K5 @K6 @K7 @K8
stage: calibration
then: if any check of @K1 to @K8 fails, stop before running BERT and report which; the estimator at fault is repaired and re-calibrated before any BERT run

### Dec X1 — sizing law
uses: @P1 @P2 @E2 @E5 @S7
stage: noise
then: if the five slopes of @P1 and @P2 are within their quantiles of @S7 (in jackknife standard errors) of $-1$, the main design extrapolates the measured floor and meaning noise by $1/R$; otherwise it uses the values measured at $R=128$ without extrapolation, and its pilot measures noise at the target chain count directly

### Dec X2 — choice of prior
uses: @P3 @E7 @E5 @E4 @S6 @X3 @meaning.C12
stage: noise
then: if $G_M$ at $M=M_{\max}$ of @S6 exceeds a tenth of $\hat E_8$ with the corpus prior for more than half of the 8 sentences (each sentence's length compared with its own $\hat E_8$; the tenth is a judgement: above it the prior's noise would distort far meaning), the main design tests only prior-free quantities, form and meaning increments across reach (@meaning.C12), and uses the chain prior only for sentences whose empty-set unit @X3 does not flag; otherwise it uses the corpus prior at $M_{\max}$

### Dec X3 — plateau in doubt
uses: @E4 @S7
stage: noise
then: units with $c\le8$ and empty-set units whose $D$ at $R=128$ exceeds zero by more than $z_{\text{drift}}$ of @S7 null standard errors (@E4) are not treated as on a plateau in the main design; if more than a quarter of the 24 units with $c\le8$ are flagged (a judgement: then the window cannot be trusted for most sentences), the main design first measures a later and longer window

### Dec X4 — log bias in doubt
uses: @E9 @E5 @S5
stage: noise
then: for each BERT unit and each prior, $\bar r$ at $R=128$ (chord plus that prior) is taken from its $R=64$ pool halved ($\bar r$ falls as one over the chains per half), and the residual bias is the upper end of the @E9 interval for that prior, the window variant and that $\bar r$, times $\hat E_c$; where it exceeds the standard error of $\hat E_c$ (@E5), the main design raises the chain count until it does not; where $\bar r$ lies outside the range covered by @E9, or the bin's interval alone is wider than that standard error, the unit is inconclusive and the main design first extends the synthetic calibration there
