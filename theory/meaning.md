# Meaning, form and the chord

The question is whether the parts of a word prediction that survive at a distance are also identifiable close up. This note develops the prediction from a chosen context. [[modes|Persistence of candidate contrasts]] develops the decomposition of the full prediction.

## What we start from

A masked language model gives, for each position $k$ of a sentence $x$, its guess at the word there when only that position is masked: a [[meaning.formal#Def D2 — single-site conditional|single-site conditional]] $f_k(\cdot\mid x_{-k})$, a distribution over the vocabulary. These guesses are the only objects we trust. On pairs of positions, the tested BERT-base model [[meaning.formal#Obs O1 — BERT-base violates the test|disagrees with itself]] by about as much as the interaction it models, so [[meaning.formal#Clm C2 — no joint|no single joint distribution can have all these conditionals]]. At 74% of the tested positions, [[meaning.formal#Obs O2 — strong coupling at real sentences|single plausible swaps]] of the other words give a sum of total variation distances of at least one, so [[meaning.formal#Clm C3 — the weak-coupling guarantees do not apply|the weak-coupling guarantees do not apply]]. How far context reaches remains a separate question. The slot under study sits at position 0; positions are counted as distances from it.

## The chord

To ask what a set $S$ of context words says about the slot, keep those words, replace every other position, the slot included, with [[meaning.formal#Def D7 — start|random tokens]], and let the model [[meaning.formal#Def D6 — chord chain|re-guess the free positions]] one at a time, pass after pass. At each pass $t$ the model's guess at the slot is [[meaning.formal#Def D8 — readout|read off]]. Averaging over independent chains estimates the expected prediction $g_t$. The [[meaning.formal#Def D9 — chord distribution|chord]] is its average over a window $W$ of passes,

$$\rho_S=\frac{1}{|W|}\sum_{t\in W}g_t .$$

[[meaning.formal#Clm C5 — inputs and endpoints of the chord|It depends on the sentence only through the kept words]]. The observed word is just one candidate among the others. This requires fixing the window without looking at the hidden words. With every context word kept, it is the model's ordinary full-context guess $f_0(\cdot\mid x_{-0})$.

A chord exists on any nonempty window. Whether it is stable is a different question. We [[meaning.formal#Asm A1 — plateau|assume]] that with some context kept and at most 15 positions free, there is a window where every pair of passes differs by at most $\delta$ in total variation. We compare candidates individually and put all other words in one [[meaning.formal#Def D18 — candidate coarsening|bucket]]. Two flat windows can sit at different levels, so agreement across eligible windows is a separate part of the assumption.

Earlier chains [[meaning.formal#Obs O3 — chains stay in distinct fillings|settled into distinct fillings]] under a different starting rule. That leaves open whether the current chains [[meaning.formal#Asm A2 — coherence|read like real sentences]], measured by their average pseudo-log-likelihood against the fifth percentile for real sentences of the same length. Even if the model's guesses come from one joint law $p$, the [[meaning.formal#Clm C7 — reading in a joint|ordinary conditional]] $p(x_0\mid x_S)$ is guaranteed when the chain has the corresponding conditional law at the receiver visits. A flat readout alone cannot establish that.

## What the distance split measures

What a set of words says about the slot is how far the chord moves the guess away from a [[meaning.formal#Def D10 — log-update|prior]] $\nu$, the guess when nothing about the sentence is known:

$$I_S=\log\rho_S-\log\nu,\qquad I=I_{\text{all context}} .$$

The [[meaning.formal#Def D11 — reach profile and local remainder|original distance split]] keeps positions $F_c$ at distance $c$ or more. We retain the notation used by the earlier experiments and Lean proofs. The first term is the far update. The second records everything added by restoring the nearer words.

$$m_c=I_{F_c},\qquad \mathrm{form}_c=I-m_c .$$

[[meaning.formal#Clm C6 — split and endpoints|The split is exact]]. At reach one the far update is the whole prediction update. With no distant words it vanishes for the chain prior. We can summarise the whole profile by asking at each reach [[meaning.formal#Def D12 — reconstruction summary|how far the prediction moves]] from the prior in total variation. Grouping the other words can only [[meaning.formal#Std S11 — coarsening contracts total variation|reduce that distance]]. This is a finite-window analogue of [[meaning.formal#Lit L8 — reconstruction|reconstruction]]. A chain can spend a long time in one filling because nearby words reinforce one another, even when [[meaning.formal#Clm C8 — coupling and mixing do not decide reach|the distant words carry no information]] about the slot.

The chain prior $\rho_\varnothing$ keeps no words. The [[meaning.formal#Def D17 — corpus prior|corpus prior]] $\nu_\omega=\sum_y\omega(y)f_0(\cdot\mid y_{-0})$ averages the full-context guess over sentences. Under a compatible joint $p$, averaging over $\omega=p$ gives the [[meaning.formal#Clm C14 — the corpus prior in a joint|receiver marginal]] exactly. A finite sample estimates it. The chain prior gives that marginal under the [[meaning.formal#Clm C7 — reading in a joint|visit-law condition]] for the empty set. Either way, changing the prior [[meaning.formal#Clm C12 — what the prior changes|shifts the far update by the same vector]] at every reach. The shift cancels in the local remainder and in differences across reaches.

$$m_c(\nu')=m_c(\nu)+\log\nu-\log\nu' .$$

## What the fixed-function argument established

Take a class of sentences that share a set $K$ of [[meaning.formal#Def D13 — receiver class|candidates]] for the slot, such as occurrences of *bank*. In the earlier [[meaning.formal#Asm A3 — fixed functions|A3]] analysis, the same functions $\phi_i$ of the candidates describe the far updates across this class. Their coefficients can vary by sentence and reach, subject to non-increasing bounds.

$$m_c=\sum_i a_i\,\phi_i+b\,\mathbf 1+e,\qquad |a_i|\le B\,r_i(c),\qquad \max_K|e|\le\eta .$$

If we fix the functions, rates and tolerances in advance, one eligible update that cannot be represented within those bounds falsifies the proposal.

The restriction to [[meaning.formal#Def D14 — small-effect set|small effects]] concerns the size of the log update. Distance alone does not ensure it. There is also a catch. Give each candidate a function that is one on that word and zero elsewhere. Its coefficient can simply be the word's log update. These [[meaning.formal#Clm C16 — the unrestricted representation fits every bounded family|fixed functions fit every bounded family exactly]], with constant rates. To test whether a few shared contrasts suffice, we need to specify how few and how much error we will allow.

For a fixed choice of functions and scales, a contrast is [[meaning.formal#Def D16 — live set and live span|live]] while its coefficient bound $B\,r_i(c)$ exceeds $\varepsilon$. A distinction is a direction in the span $V_c$ of the constant and the live contrasts. Dropping the others gives a [[meaning.formal#Clm C9 — approximation of the far update by the live span|uniform error bound]] of $\eta+\varepsilon\sum_{i\text{ inactive}}\max_K|\phi_i|$. Up to that error, the local remainder carries the whole update outside the span. Near words can also contribute along the live contrasts.

The [[meaning.formal#Clm C10 — nesting and the common dimension bound|spans are nested]]. Across the eligible reaches, one space suffices with the stated errors. Its dimension is at most one plus the live count at the shortest reach. This is informative only when that count and the errors are small. For example, doubling $\phi_i$ and halving both $a_i$ and $r_i$ leaves every prediction unchanged but can move the contrast below the threshold.

On the same pairs, a common change of prior [[meaning.formal#Clm C15 — distinctions under a change of prior|adds at most one direction]], the shift $\log\nu-\log\nu'$ restricted to $K$. A constant shift is already in the span. Different shifts across sentences need not share one direction, and a shift can move a pair outside the small-effect regime.

For example, suppose a distant *fished* favours *shore* over *vault* as readings of *bank*, while nearby agreement settles *bank* versus *banks*. An adjacent *river* can reinforce the distant contrast too. The old split puts this reinforcement in the local remainder. A [[modes.formal#Clm C5 — decomposing a nearby contribution|decomposition by persistence]] can recognise it as a contribution along a long-lived contrast. A3 supplies no rule for finding that contrast. The [[modes.formal#Clm C3 — modes ordered by persistence|mode construction]] does, without assuming A3 or restricting the log update to small effects.

## Two models where A3 holds

Consider a compatible joint at stationarity with its marginal as prior. In a reversible [[meaning.formal#Def R1 — Markov reference model|Markov chain]], the nearest kept words on either side determine the [[meaning.formal#Clm M1 — reach in the Markov model|conditional at the slot]]. When both boundary effects are small, [[meaning.formal#Clm M2 — the Markov model satisfies A3|the expansion]] bounds each coefficient by a constant times $|\lambda_i|^c$. Modes with $0<|\lambda_i|<1$ thus have exponential envelopes.

In a [[meaning.formal#Def R2 — hidden-tree reference model|hidden tree]], distant words inform the receiver through the [[meaning.formal#Clm T1 — reach in the hidden tree|highest ancestor]] whose leaves are all closer than $c$. In a complete ordered tree with branching $q$, the [[meaning.formal#Clm T2 — power-law rates|number of edges]] $h_c$ to that ancestor grows like $\log_q c$. For $0<|\lambda_i|<1$ this gives a power-law envelope.

$$|\lambda_i|^{h_c}<c^{-\alpha_i}/|\lambda_i|,\qquad \alpha_i=\log_q(1/|\lambda_i|).$$

The [[meaning.formal#Clm T3 — the hidden tree satisfies A3|tree expansion]] bounds the log error when the relative change in probability is small. A zero eigenvalue can still contribute at height zero. At positive height it vanishes. [[meaning.formal#Clm T4 — random trees and emissions|Averaging over trees or adding a fixed emission channel]] preserves a common family of functions for probabilities. The rates still require a bound on tree heights, and the logarithm still requires small effects. This distinction matters when comparing the model with [[meaning.formal#Lit L11 — hierarchical models give power laws|power laws observed in text]].

## Interpretation

The Markov and tree expansions above describe the log of an averaged probability. The [[modes.formal#Clm C7 — the two readings of a joint|average of the full log scores]] asks a different question about what survives across contexts. Its [[modes.formal#Clm C8 — a Markov bridge for the full score|Markov]] and [[modes.formal#Clm C9 — checking a hidden tree|tree]] calculations reuse the same reference models.

A grammatical distinction can persist across clauses. A word sense can be settled locally. Calling all persistent variation “meaning” by definition would remove the very [[modes.formal#Asm A1 — linguistic interpretation of persistence|linguistic prediction]] we want to test.
