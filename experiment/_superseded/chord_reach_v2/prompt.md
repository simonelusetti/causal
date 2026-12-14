# chord_reach_v2: prompt for Claude Code

## How to run this
Run end to end without stopping for confirmation, stage after stage. Follow the repository's experiment conventions, as in `experiments/chord_reach` and `experiments/pilot_floor`: code in `experiments/chord_reach_v2/`, report at `experiments/chord_reach_v2/report.md`, artefacts in a fresh directory, nothing overwritten; save after every stage. Compute softmaxes and logarithms in fp32. The total budget is 10 GPU hours ([[chord_reach_v2.formal#Set S6 — thresholds|S6]]). Ids such as [[chord_reach_v2.formal#Cal K1 — the chord recovers the exact conditional|K1]], [[chord_reach_v2.formal#Gate G1 — plateau|G1]] or [[chord_reach_v2.formal#Pred P6 — shared space|P6]] name items of the design, reproduced in full in the last section, Design items; the report uses them as row keys. A reference written like [[chord_reach_v2.formal#...|P6]] is a link in the notes this prompt comes from; read it as the id P6. Ids that start with an @ and the word meaning name items of the theory behind the design; you do not need them, since everything required is defined here. Reuse the code of `experiments/chord_reach` and `experiments/pilot_floor` where it fits, but give every chain its own start and its own scan orders ([[chord_reach_v2.formal#Set S5 — chains|S5]]).

## Objects
A sentence is a wordpiece sequence $x$; the receiver is one position, written 0, and other positions are written by their offset from it. The single-site conditional $f_k(\cdot\mid x_{-k})$ is the model's output distribution at position $k$ when only $k$ is masked, renormalised over the vocabulary ([[chord_reach_v2.formal#Set S1 — model and vocabulary|S1]]). For a set $S$ of kept positions, a chord chain keeps $x_S$ fixed, starts every other position, the receiver included, from an independent uniform draw over the vocabulary, and repeats sweeps: each sweep visits the free positions in a fresh random order and redraws each from its single-site conditional given the current state. The readout at sweep $t$ is $f_0$ at the moment the receiver is visited, averaged over chains; the chord $\rho_S$ is that readout averaged over a window of sweeps ([[chord_reach_v2.formal#Est E1 — readout and chord|E1]]). For reach $c$ the kept set $F_c$ is every position at offset $|k|\ge c$ ([[chord_reach_v2.formal#Set S4 — reach grid|S4]]); the empty kept set gives the chain prior. Grouping: for a class's candidate set $K$ ([[chord_reach_v2.formal#Set S7 — candidate set|S7]]), a distribution over the vocabulary is read as a distribution over $K$ plus one bucket holding all mass outside $K$; total variation between grouped distributions is half the sum of absolute differences over the $|K|+1$ entries. Meaning at reach $c$ is $\log\rho_{F_c}-\log\nu$ on $K$, for a prior $\nu$ ([[chord_reach_v2.formal#Est E3 — meaning on the candidates|E3]]).

## Stage A: calibration on a synthetic model
Build the synthetic model of [[chord_reach_v2.formal#Set S8 — synthetic reference model|S8]]: a Markov chain on 30 states with the kernel given there. Its single-site conditionals are exact: $f_k(x\mid x_{-k})\propto P(x_{k-1},x)P(x,x_{k+1})$ (one-sided at the ends). Run the whole pipeline of Stages D to H on its 64 sentences with these conditionals in place of BERT, at the chain counts of [[chord_reach_v2.formal#Set S9 — noise-stage units|S9]], using the synthetic threshold of [[chord_reach_v2.formal#Set S10 — synthetic thresholds|S10]] wherever a stage below uses $\delta$, and compare with the exact answers: the exact chord $p(x_0\mid x_{F_c})\propto P^c(x_{-c},x)P^c(x,x_c)$, the exact prior (uniform), exact meaning and increments. Evaluate [[chord_reach_v2.formal#Cal K1 — the chord recovers the exact conditional|K1]], [[chord_reach_v2.formal#Cal K2 — the gates pass on the synthetic model|K2]], [[chord_reach_v2.formal#Cal K3 — noise falls as one over root R|K3]], [[chord_reach_v2.formal#Cal K4 — meaning recovered|K4]], [[chord_reach_v2.formal#Cal K5 — shared space and nesting recovered|K5]], [[chord_reach_v2.formal#Cal K6 — no sense structure where there is none|K6]], [[chord_reach_v2.formal#Cal K7 — the two priors agree on a joint|K7]] and [[chord_reach_v2.formal#Cal K8 — the reach summaries recovered|K8]]. If any fails, stop here and report which ([[chord_reach_v2.formal#Dec X0 — calibration fails|X0]]).

## Stage B: data, priors and candidates
Select classes and sentences ([[chord_reach_v2.formal#Set S2 — receivers and classes|S2]]) and the reference corpus ([[chord_reach_v2.formal#Set S3 — reference corpus|S3]]). For each sentence compute the corpus prior ([[chord_reach_v2.formal#Est E2 — priors|E2]]) and, per length, the coherence quantile ([[chord_reach_v2.formal#Est E6 — coherence statistic|E6]]). Build each class's candidate set ([[chord_reach_v2.formal#Set S7 — candidate set|S7]]) before running any chain.

## Stage C: noise stage and sizing
On the units of [[chord_reach_v2.formal#Set S9 — noise-stage units|S9]], run independent pools of 16, 32, 64 and 128 chains, each pool with fresh seeds, and compute the grouped floor and the meaning noise in each pool, and their slopes against the pool size ([[chord_reach_v2.formal#Est E11 — noise scaling|E11]]). Compute the smallest reach effect ([[chord_reach_v2.formal#Est E13 — smallest reach effect|E13]]) and from it the threshold $\delta$ ([[chord_reach_v2.formal#Set S6 — thresholds|S6]]). Report row [[chord_reach_v2.formal#Pred P3 — noise scaling in BERT|P3]]. Then choose the chain count and the number of sentences as in [[chord_reach_v2.formal#Dec X1 — sizing|X1]], and report the choice.

## Stage D: chains and gates
For every chosen sentence, run chains for each $F_c$ and for the empty kept set, $T=200$ sweeps, recording the readout per chain half at every sweep. Apply the plateau gate [[chord_reach_v2.formal#Gate G1 — plateau|G1]] and the coherence gate [[chord_reach_v2.formal#Gate G2 — coherence|G2]] to each unit. Report rows G1, G2, [[chord_reach_v2.formal#Pred P1 — plateau pass rate|P1]], [[chord_reach_v2.formal#Pred P2 — coherence pass rate|P2]].

## Stage E: priors
For units passing both gates, compare the chain prior with the corpus prior on $K$ ([[chord_reach_v2.formal#Est E7 — prior difference|E7]]). Report row [[chord_reach_v2.formal#Pred P8 — prior difference|P8]].

## Stage F: meaning and reach
Compute meaning on $K$ per chain half and prior ([[chord_reach_v2.formal#Est E3 — meaning on the candidates|E3]]), the fraction of units in the small-effect set (row [[chord_reach_v2.formal#Pred P4 — small effects|P4]]), the energies, prior-free increments and the grouped reach summary ([[chord_reach_v2.formal#Est E4 — reach summaries|E4]]). Fit power-law and exponential decays to the increments and compare held-out error. Report row [[chord_reach_v2.formal#Pred P5 — reach decay|P5]].

## Stage G: shared space and nesting
Per class, using each sentence's chain prior if it passed G1 and its corpus prior otherwise, and restricted to units in the small-effect set, compute the capture and its rotation null ([[chord_reach_v2.formal#Est E8 — shared-space capture|E8]]) and the nesting ratios ([[chord_reach_v2.formal#Est E9 — nesting ratio|E9]]). Apply [[chord_reach_v2.formal#Gate G3 — fixed functions|G3]]. Report rows G3, [[chord_reach_v2.formal#Pred P6 — shared space|P6]], [[chord_reach_v2.formal#Pred P7 — nesting|P7]], per class and pooled.

## Stage H: senses
For classes passing G3, compute the sense share and its permutation null ([[chord_reach_v2.formal#Est E10 — sense share|E10]]). Report row [[chord_reach_v2.formal#Pred P9 — senses|P9]].

## Report
Start with a table with one row per id: K1 to K8, G1, G2, G3, P1 to P9. Columns: predicted or required (copied from Design items), measured, interval, verdict (as predicted, not, or inconclusive). Then the sizing choice of Stage C, one short paragraph per stage on exclusions and anything that went wrong, with counts, and every artefact path. Do not interpret beyond the tables.

## Design items
The full design, item by item. Set: a choice fixed for this run. Est: how a number is computed, with its bias and noise. Cal: a check against a known answer. Gate: a check each unit must pass. Pred: a prediction, frozen before the run. Dec: what happens after an outcome.

### Set S1 — model and vocabulary
stage: data
signature: bert-base-cased, as in chord_reach; $V$ = its vocabulary without [PAD], [UNK], [CLS], [SEP], [MASK] and [unusedN]; sentences are wordpiece sequences between [CLS] and [SEP]

### Set S2 — receivers and classes
stage: data
signature: the CoarseWSD-20 nouns that qualified in chord_reach (apple, bass, spring, seal, square, bow, club, crane, arm, mole, chair); per noun its two most frequent senses; per sense $N_s$ sentences with at least 12 wordpieces on each side of the receiver and length $n\le48$, drawn with seed 0; at least 8 classes and $N_s\ge8$, sized by decision X1

### Set S3 — reference corpus
stage: data
uses: @S2
signature: all CoNLL-2003 train sentences and all CoarseWSD-20 sentences, minus every sentence chosen in @S2, grouped by wordpiece length $n$; 300 sentences per $(n,p)$ for the corpus prior, 200 per $n$ for the coherence quantile

### Set S4 — reach grid
stage: calibration
uses: @meaning.A1
signature: $c\in\{2,3,4,6,8,10\}$ with kept set $F_c$, plus the empty kept set (chain prior); $c=10$ lies outside the regime of @meaning.A1 and probes it

### Set S5 — chains
stage: noise
signature: $R$ independent chains per kept set as two halves of $R/2$ with distinct seeds, every chain with its own start and its own scan orders; $R\in\{64,128,256\}$ chosen by decision X1; $T=200$ sweeps; windows $[50,150]$ and $[100,200]$

### Set S6 — thresholds
stage: noise
uses: @E13 @meaning.D14 @meaning.A2
signature: $\delta$ = half the median of @E13 over the noise-stage units, or twice the median grouped floor at the largest pool if that is larger; required floor $\delta/5$; $\kappa=0.5$ (@meaning.D14); 5% quantile (@meaning.A2); $d\in\{1,2,3,5,8\}$; total budget 10 GPU hours

### Set S7 — candidate set
stage: data
signature: per class, $K$ = tokens in the top 20 of $f_0(\cdot\mid x_{-0})$ for at least two sentences of the class, plus the noun itself, capped at 64 by summed probability; fixed before any chain runs

### Set S8 — synthetic reference model
stage: calibration
uses: @meaning.R1
signature: an instance of @meaning.R1 with $|V_{\text{syn}}|=30$ states on a ring, kernel $P=0.7\,L+0.3\,U$ where $L=\tfrac12 I+\tfrac14(\text{step left}+\text{step right})$ and $U$ is uniform, so $\pi$ is uniform and $P$ is positive and reversible; 64 sentences of length 37, receiver at position 18, sampled from the stationary chain with seed 0; $K=V_{\text{syn}}$; each sentence given a random binary label (seed 1) as a stand-in for a sense

### Set S10 — synthetic thresholds
stage: calibration
uses: @E13 @S8
signature: $\delta_{\text{syn}}$ = half the median of @E13 over the synthetic units at the largest pool, or twice the median synthetic grouped floor at that pool if that is larger; required floor $\delta_{\text{syn}}/5$

### Set S11 — calibration tolerance
stage: calibration
signature: $z=3.3$, the two-sided Bonferroni value for about 50 comparisons made in the calibration stage at an overall false-failure rate of 5%; at two standard errors per comparison, about two calibrations would fail by chance alone

### Set S9 — noise-stage units
stage: noise
signature: the four pilot sentences of chord_reach (`apple:train:1714`, `bass:test:862`, `spring:train:817`, `seal:train:25`) with kept sets $F_2$, $F_8$, $F_{10}$ and the empty set; independent pools of $R\in\{16,32,64,128\}$ chains, each pool with fresh seeds

### Est E1 — readout and chord
stage: calibration
uses: @meaning.D8 @meaning.D9 @meaning.D18
signature: $\hat g_t=\frac{1}{R}\sum_{r}f_0(\cdot\mid x_S,X^{(r)}(\tau_t))$; $\hat\rho_S=\frac{1}{|W|}\sum_{t\in W}\hat g_t$; half-estimates $\hat\rho^{(1)}_S,\hat\rho^{(2)}_S$; every comparison is made on $\pi_K$ of these laws
bias: none for the chain law on the window, since chains are independent and the readout is averaged, not sampled; correlation along a chain does not bias the mean
noise: spread across independent chains; measured in pilot_floor: grouped floor 0.0033 to 0.0067 at 32 chains per half for six of eight units, 0.032 to 0.048 for seal; scales as $R^{-1/2}$ if chains are independent and the grouped law has at most 65 entries (checked by calibration K3 and estimate E11)

### Est E2 — priors
stage: calibration
uses: @meaning.D10 @meaning.D17 @E1
signature: chain prior $\hat\nu_{\text{chain}}=\hat\rho_\varnothing$; corpus prior $\hat\nu_\omega=\frac{1}{M}\sum_{y}f_p(\cdot\mid y_{-p})$ over the $M=300$ corpus sentences of the same $(n,p)$
bias: chain prior as @E1; corpus prior none for the law of the sample
noise: chain prior as @E1 (measured grouped floor 0.0002 to 0.0018 for three pilot sentences, 0.069 for seal); corpus prior: standard error over the 300 sentences, reported per candidate

### Est E3 — meaning on the candidates
stage: calibration
uses: @meaning.D11 @meaning.D13 @E1 @E2
signature: $\hat m^{(h)}_c=(\log\hat\rho^{(h)}_{F_c}-\log\hat\nu)|_K$ for halves $h=1,2$ and each prior; centred $\hat u^{(h)}_c=\hat m^{(h)}_c-\mathrm{mean}_K\,\hat m^{(h)}_c$
bias: the log of an average is biased low by about half the relative variance of each candidate's probability; with noise energy about 0.03 of the signal (pilot_floor) this is small, and it is checked against exact values by calibration K4
noise: half-split noise $\hat N=\|\hat u^{(1)}-\hat u^{(2)}\|^2/(4|K|)$; measured 0.015 to 0.059 of the signal at $c=8$, 32 chains per half

### Est E4 — reach summaries
stage: calibration
uses: @meaning.D12 @meaning.C12 @E3
signature: energy $\hat E_c=\langle\hat u^{(1)}_c,\hat u^{(2)}_c\rangle/|K|$ per prior; prior-free increment $\hat J_{c,c'}=\langle\hat u^{(1)}_c-\hat u^{(1)}_{c'},\hat u^{(2)}_c-\hat u^{(2)}_{c'}\rangle/|K|$ for consecutive grid reaches; $\hat\Delta_c=\|\pi_K\hat\rho_{F_c}-\pi_K\hat\nu\|_{TV}$
bias: energies and increments use products of independent halves, so noise adds no bias; $\hat\Delta_c$ is biased up by about the grouped floor
noise: bootstrap over sentences

### Est E5 — plateau statistic
stage: calibration
uses: @meaning.A1 @meaning.D18 @E1
signature: for a window $W$ with halves $W_a,W_b$: drift $=\|\pi_K\hat\rho_{S,W_a}-\pi_K\hat\rho_{S,W_b}\|_{TV}$; floor $=\|\pi_K\hat\rho^{(1)}_{S,W}-\pi_K\hat\rho^{(2)}_{S,W}\|_{TV}$
bias: with no real drift the statistic still returns about the floor, which is why the floor is required to be at most $\delta/5$
noise: as @E1

### Est E6 — coherence statistic
stage: calibration
uses: @meaning.A2 @meaning.D15
signature: mean of $\ell$ over 8 chain states per chain half in $W$, against the 5% quantile of $\ell$ over 200 corpus sentences of the same length
bias: none for the chain law on the window
noise: standard error over the 8 states, and over the 200 sentences for the quantile

### Est E7 — prior difference
stage: calibration
uses: @meaning.C15 @E2 @E4
signature: $\hat\delta=(\log\hat\nu_{\text{chain}}-\log\hat\nu_\omega)|_K$ centred; ratio of its energy $\|\hat\delta\|^2/|K|$ to $\hat E_8$ under the corpus prior
bias: up by the chain prior's half-split noise energy, subtracted using the halves
noise: bootstrap over sentences

### Est E8 — shared-space capture
stage: calibration
uses: @meaning.A3 @meaning.C9 @meaning.C15 @meaning.D16 @E3
signature: per sentence, with its chain prior where the plateau check passed for that sentence, else its corpus prior; $U_d$ = top-$d$ principal subspace of $\{\tfrac12(\hat u^{(1)}+\hat u^{(2)})_{s'}\}_{s'\ne s}$; $\hat\kappa_d(c)=\sum_s\langle P_{U_d}\hat u^{(1)}_s,\hat u^{(2)}_s\rangle/\sum_s\langle\hat u^{(1)}_s,\hat u^{(2)}_s\rangle$; rotation null with each $\hat u_s$ rotated by an independent random orthogonal map of the centred space
bias: noise in the fitted $U_d$ lowers the capture under shared functions and leaves the rotation null unchanged; checked against the exact answer by calibration K5
noise: bootstrap over sentences

### Est E9 — nesting ratio
stage: calibration
uses: @meaning.C10 @E8
signature: $\hat\gamma_d(c,c')$ = capture of reach-$c'$ vectors by $U_d$ fitted at reach $c<c'$, divided by $\hat\kappa_d(c')$; pairs $(4,8)$, $(3,6)$, $(4,6)$
bias: as @E8
noise: bootstrap over sentences

### Est E10 — sense share
stage: calibration
uses: @meaning.D11 @meaning.D13 @E3
signature: leave-one-out sense direction $w$ = difference of the two senses' mean $\tfrac12(\hat u^{(1)}+\hat u^{(2)})$ over the other sentences; share $=\sum_s\langle P_w\hat u^{(1)}_s,\hat u^{(2)}_s\rangle/\sum_s\langle\hat u^{(1)}_s,\hat u^{(2)}_s\rangle$; null: labels permuted within the class
bias: with balanced senses, none beyond that of @E3; the permutation null gives the level for no sense structure, checked by calibration K6
noise: bootstrap over sentences

### Est E11 — noise scaling
stage: calibration
uses: @E1 @E3
signature: for each noise-stage unit, the grouped floor and $\hat N$ in each independent pool; slopes of their logarithms against $\log R$
bias: none, since pools are independent (no resampling of one pool)
noise: spread of slopes over the units; at four pool sizes, about 0.1

### Est E12 — chord error against the exact answer
stage: calibration
uses: @E1 @S8 @meaning.S9
signature: on the synthetic model, $\|\hat\rho_{F_c}-p(x_0\mid x_{F_c})\|_{TV}$, with the exact conditional $\propto P^c(a,x)P^c(x,b)$
bias: none
noise: as @E1, on 30 states

### Est E13 — smallest reach effect
stage: calibration
uses: @E1 @meaning.D18
signature: $\|\pi_K\hat\rho_{F_8}-\pi_K\hat\rho_{F_{10}}\|_{TV}$ on the noise-stage units at the largest pool
bias: up by about the grouped floor, subtracted
noise: half-split, as @E1

### Cal K1 — the chord recovers the exact conditional
stage: calibration
uses: @E1 @E12 @meaning.C7 @meaning.S9 @S11
known: in the synthetic model the conditionals are those of a joint, so on a stationary window the chord equals $p(x_0\mid x_{F_c})$ (@meaning.C7), computed exactly from @meaning.S9
pass: with $z$ of @S11: the error of @E12 is at most $z$ times the floor at every $c$, for at least 95% of synthetic sentences

### Cal K2 — the gates pass on the synthetic model
stage: calibration
uses: @E5 @E6 @S10 @meaning.S3
known: Gibbs sweeps on a compatible joint keep its law (@meaning.S3), so the readout has no drift on the window and chain states are as typical as samples
pass: at least 95% of synthetic units pass the rules of the plateau and coherence checks with the synthetic threshold of @S10 (the 5% quantile of @E6 allows at most a few failures)

### Cal K3 — noise falls as one over root R
stage: calibration
uses: @E1 @E11 @S8 @S11
known: on the synthetic model the chains are independent and the law has 30 entries, so the floor falls as $R^{-1/2}$
pass: with $z$ of @S11: synthetic slope within $z$ standard errors (spread over synthetic units, @E11) of $-0.5$, measured across independent pools of 16, 32, 64 and 128 chains

### Cal K4 — meaning recovered
stage: calibration
uses: @E3 @E4 @meaning.M1 @S11
known: in the synthetic model meaning is exact: $m_c=\log p(x_0\mid x_{F_c})-\log\pi$, by @meaning.M1 before linearisation
pass: with $z$ of @S11: at every $c$, the correlation of $\hat m_c$ with the exact $m_c$ is at least its noise-limited value $\sqrt{E/(E+\hat N)}$ ($E$ the exact energy, $\hat N$ from @E3) minus $z$ bootstrap standard errors; the increments of @E4 lie within $z$ bootstrap standard errors of their exact values

### Cal K5 — shared space and nesting recovered
stage: calibration
uses: @E8 @E9 @meaning.M2 @meaning.C10 @S11
known: in the synthetic model all sentences share the eigenfunctions of $P$ (@meaning.M2) and the live spans are nested (@meaning.C10), so capture and nesting computed from the exact meaning vectors are the true values (computed for this model with seed 0: $\kappa_5$ 0.82 at $c=4$ and 0.89 at $c=8$; $\gamma_5$ 0.96 to 1.00); with the rotation, capture is $d/(|K|-1)$
pass: with $z$ of @S11: at every $c$, $\hat\kappa_5$ and $\hat\gamma_5$ lie within $z$ bootstrap standard errors (@E8, @E9) of the values computed from the exact meaning vectors, and the rotation null within $z$ bootstrap standard errors of $5/29$

### Cal K6 — no sense structure where there is none
stage: calibration
uses: @E10 @S8 @S11
known: the synthetic labels are random, so the sense share is at its permutation null
pass: with $z$ of @S11: share within $z$ bootstrap standard errors of the null at every $c$

### Cal K7 — the two priors agree on a joint
stage: calibration
uses: @E2 @E7 @meaning.C14 @meaning.C7 @S11
known: on the synthetic model both priors equal $\pi$ (@meaning.C7 with the empty kept set, @meaning.C14)
pass: with $z$ of @S11: energy of $\hat\delta$ within $z$ standard errors of zero; each prior within $z$ standard errors of uniform

### Cal K8 — the reach summaries recovered
stage: calibration
uses: @E4 @E13 @meaning.D12 @S11
known: exact $\Delta_c$ and exact increments follow from the exact conditionals of the synthetic model
pass: with $z$ of @S11: each estimate within $z$ bootstrap standard errors of its exact value, after subtracting the floor where @E4 and @E13 say so

### Gate G1 — plateau
stage: main
uses: @meaning.A1 @E5 @S6
pass: for the unit (sentence, kept set), some window has drift at most $\delta$ of @S6; a unit whose floor exceeds $\delta/5$ in every window is inconclusive; failing and inconclusive units are excluded from every statistic that uses that chord

### Gate G2 — coherence
stage: main
uses: @meaning.A2 @E6 @G1
pass: for the unit, both chain halves reach at least the 5% quantile of @E6; failing units are excluded like those failing @G1

### Gate G3 — fixed functions
stage: main
uses: @meaning.A3 @E8 @E9 @meaning.D14
pass: for a class, restricted to units in $R_\kappa$ under the prior used in @E8: at every $c\ge4$ with at least 6 units in $R_\kappa$ (fewer leaves the bootstrap unreliable, a judgement), $\hat\kappa_5(c)$ exceeds its rotation null by at least three bootstrap standard errors of @E8, and $\hat\gamma_5(4,8)$ exceeds its no-nesting value $(5/(|K|-1))/\hat\kappa_5(8)$ by at least three bootstrap standard errors of @E9; failing classes are excluded from the sense analysis

### Pred P1 — plateau pass rate
stage: main
uses: @G1 @E5
status: guess
At least 90% of units pass at $c\le8$, as drift was at or below the floor in every pilot unit; fewer at $c=10$; the chain prior passes for most sentences, as its grouped floor was small in three of four pilot sentences.

### Pred P2 — coherence pass rate
stage: main
uses: @G2
status: guess
At least 90% of units pass at $c\le8$.

### Pred P3 — noise scaling in BERT
stage: noise
uses: @E11
hypothesis: chains are independent and the grouped law has at most 65 entries, so the floor falls as $R^{-1/2}$ and $\hat N$ as $R^{-1}$: slopes $-0.5$ and $-1$
null: a few chains dominate (rare fillings with large readouts), and the slopes are shallower
noise: about 0.1 on each slope, from four units at four pool sizes

### Pred P4 — small effects
stage: main
uses: @E3 @meaning.D14 @E8 @meaning.C15
status: guess
Under the prior used in @E8, at most half of the units are in $R_\kappa$ at $c=2$ and at least 80% at $c\ge6$.

### Pred P5 — reach decay
stage: main
uses: @E4 @meaning.O2
status: guess
$\hat J$ decreases with $c$, and a power law fits its decay at least as well as an exponential (held-out error), as the influence profile of @meaning.O2 suggests.

### Pred P6 — shared space
stage: main
uses: @E8 @meaning.A3
hypothesis: under @meaning.A3 with $U_d$ containing the live contrasts, $\hat\kappa_d$ is close to 1 minus the share of dead contrasts and error; guessed $\hat\kappa_5\ge0.7$ at $c\ge4$
null: without shared functions, $\hat\kappa_d=d/(|K|-1)$, about 0.08 for $d=5$, $|K|=64$; the rotation null reproduces this
noise: bootstrap over sentences, at most 0.05 pooled

### Pred P7 — nesting
stage: main
uses: @E9 @meaning.C10
hypothesis: @meaning.C10 gives $V_{c'}\subseteq V_c$, so $\hat\gamma_5(c,c')$ is close to 1
null: with no nesting, $\hat\gamma_5=(d/(|K|-1))/\hat\kappa_5(c')$
noise: bootstrap over sentences, at most 0.1 per pair

### Pred P8 — prior difference
stage: main
uses: @E7 @meaning.C12
status: guess
The non-constant part of $\hat\delta$ carries at least half of the far meaning energy under the corpus prior, which is why that energy was nearly the same at $c=8$ and $c=10$ in pilot_floor (@meaning.C12).

### Pred P9 — senses
stage: main
uses: @E10
status: guess
The sense share rises with $c$, from about 0.1 at $c=2$ to at least 0.25 at $c=8$; the permutation null stays near $1/(|K|-1)$.

### Dec X0 — calibration fails
stage: calibration
uses: @K1 @K2 @K3 @K4 @K5 @K6 @K7 @K8
then: if any calibration fails, stop before touching BERT and report which; the pipeline is fixed before any rerun

### Dec X1 — sizing
stage: noise
uses: @P3 @E11 @E13 @S6
then: choose the smallest $R$ in $\{64,128,256\}$ whose projected median grouped floor at $c=8$, from the slopes of @E11, meets $\delta/5$ of @S6, then the largest $N_s\ge8$ with at least 8 classes that fits the budget; if no choice fits, apply the plateau check to class-pooled laws instead of single sentences and say so; if even that fails, stop

### Dec X2 — chord usable and A3 holds
stage: main
uses: @P1 @P2 @P6 @P7 @meaning.A1 @meaning.A2 @meaning.A3
then: record the gates and the A3 test as observations; @meaning.A1, @meaning.A2 and @meaning.A3 stand in their regimes; read the reach curve and the senses as results

### Dec X3 — chord not usable
stage: main
uses: @P1 @P2 @G1 @G2 @meaning.D6 @meaning.D7
then: if fewer than 70% of units pass @G1 or @G2 at $c\le8$ (a judgement: with more exclusions the remaining units would no longer represent their classes), nothing downstream is read; revisit the chain rule and start (@meaning.D6, @meaning.D7)

### Dec X4 — chord usable, A3 fails
stage: main
uses: @P6 @P7 @G3 @meaning.D11 @meaning.A3
then: if most classes fail @G3, distinctions as fixed contrasts do not hold in BERT; meaning (@meaning.D11) stands, and the theory needs a replacement for @meaning.A3

### Dec X5 — prior
stage: main
uses: @P1 @P8 @meaning.D10 @meaning.C15 @G1
then: if the chain prior passes @G1 for most units, adopt it in @meaning.D10; otherwise adopt the corpus prior; record how much the non-constant part of $\hat\delta$ changes distinctions (@meaning.C15)

### Dec X6 — short reach
stage: main
uses: @P5 @G3 @E4
then: if $\hat J$ of @E4 is undetectable beyond $c=3$, meaning is short-range in BERT; read @G3 only where there is signal
