# Narrative

**Current focus:** Establish how much [[modes|persistence]] depends on the [[robustness|choice of redraw order]].

## Open

### Dependence on the construction
For the same BERT predictions, would changing the order of redraws change the conclusions? Separate this from the precision of a measurement within one scan. Decide which scan family and tolerance justify the intended interpretation.

### Precision of the model-only answer
How many paths carry appreciable weight when we retain most of a sentence? Check whether independent lower and upper estimates are close enough to distinguish contrasts. A finite visit is directly accessible. Its distance from the stationary answer needs its own justification.

### Where the split lies
Do contrasts that distinguish word senses retain more of their variation at a distance than contrasts of surface form? Use the same modes to examine what a nearby word adds, including its contribution to a persistent reading. Check whether the ranking survives changes to the chosen reaches and whether there is evidence for a natural cutoff. Keep the spectrum visible even if there is none.

### The prior
The old chord still needs a baseline. Its two candidates are an unconstrained redraw chain and the average prediction over real sentences. The new modes cancel a common prior but depend on which contexts we average over. Compare the free population with a corpus matched for length, position and selection. Check how much the interpretation depends on this choice.

## Later

### Finish Lean coverage
Finish the permutation case and the sampling interval. Complete the proof from covariance matrices through the generalised eigenbasis to reconstruction and ordered bounds. Preserve the existing proofs for the original distance split and finish the remaining gaps in the chord and reference models.

### Fisher pullback
Locate the meaning/form split inside the model's layers.

### Masking-regime sensitivity
How much the results depend on how BERT was masked in training. ([[meaning.formal#Def D2 — single-site conditional|D2]])

## Next step
Check whether the score-specific bound can be made informative for BERT. Compare it with the worst-case bound from local log odds. The paired edit pilot remains a separate check on estimation within one scan.

# Formal

## Open

### Dependence on the construction

- Fix [[robustness.formal#Def D1 — family of constructions|the scan family]], $S,g$ and a tolerance. Bound the [[robustness.formal#Clm C3 — scan sensitivity of persistence|stationary spread]] using [[robustness.formal#Clm C2 — propagate only discrepancies visible to the score|propagated loss differences]] or [[robustness.formal#Clm C1 — a reference from spot odds|local odds defects]]. Control the remaining dependence on initialisation and the variance denominator. Distinguish this from [[meaning.formal#Clm C11 — receiving and sending in a joint|receiving versus sending]].

### Precision of the model-only answer

- Compare [[edits.formal#Clm C1 — fixed lower bound and paired improvement|paired upper bounds]] at even lags. Inspect [[edits.formal#Clm C2 — interpretation of the pilot|precision, actual moves and cost]] before proposing a fresh run.
- Bound the [[conditioning.formal#Clm C13 — persistence from local score changes|remaining score covariance]] at finite lag and account for outer sampling error. Control [[conditioning.formal#Clm C14 — fixed orders can retain unwanted information|order dependence]]. Compare cost per useful bound with the staged pilot.
- Measure [[staged.formal#Clm C1 — precision across the panel|individual and simultaneous widths]] and [[staged.formal#Clm C2 — disagreement and ancestry|disagreement and ancestry]] for the frozen panel.
- Compare [[conditioning.formal#Clm C11 — persistence after resampling|staged resampling]] with the independent batch at fixed $Q_t,S,g$. Track distinct ancestors and normalised disagreement at matched cost. Do not apply the independent-path rate to descendants.
- Measure [[precision.formal#Clm C1 — precision for one finite visit|interval width]] and [[precision.formal#Clm C2 — source of uncertainty|path disagreement]] per budget for the fixed pilot contrast.
- Fix [[conditioning.formal#Def D1 — common receiver visit|$Q_t$ or $Q_*$]], $S,g,m$. Use [[conditioning.formal#Clm C4 — conditional readout|corrected cell means]] for the [[modes.formal#Clm C13 — consistency between successive reaches|successive residuals]]. Compare [[modes.formal#Def D6 — readout before averaging|pinned predictions]] and fresh proposals by [[conditioning.formal#Clm C6 — persistence bracket|held-out bounds]]. Include [[modes.formal#Clm C11 — pinning can change the stationary answer|the stationary pinning counterexample]] as a check.
- For [[conditioning.formal#Clm C7 — finite batch error|the width]], replace the worst-case weight floor by a bound using the distribution of $\sum_i W_i$. Control [[conditioning.formal#Clm C9 — independent outer pairs|outer uncertainty]] separately. For fitted [[conditioning.formal#Clm C10 — ordered mode bounds|spectral bounds]], require simultaneous control over the retained subspace before inferring an ordering from data.
- Bound [[conditioning.formal#Clm C8 — changing the context law|finite-visit drift]] at fixed contrasts. Assess whether [[conditioning.formal#Clm C2 — stationary and finite populations|the contraction bound]] is informative. Quantify sensitivity to scan and visit conventions.

### Where the split lies

- Fix [[modes.formal#Def D4 — reach weighting and support|the analysis inputs]] $K,Q,G,w$, numerical rank, contrasts and evaluation split. Estimate [[modes.formal#Clm C3 — modes ordered by persistence|$(\lambda_i,g_i)$]]. Bound changes in [[modes.formal#Clm C4 — reconstruction and identifiable subspaces|whole spectral blocks]] under resampling, rank and grid changes. Is there a stable gap justifying [[modes.formal#Def D5 — selecting a persistent component|a cutoff]]?
- For [[modes.formal#Asm A1 — linguistic interpretation of persistence|the matched comparison]] $\delta$, bound [[modes.formal#Clm C12 — comparison of two prediction scores|differential prediction error]] $|\Delta_e|$ and sampling error separately. Does the lower bound on $\delta$ exceed zero?
- For fixed $j$, vary $S$ in [[modes.formal#Clm C5 — decomposing a nearby contribution|the increment]] $\Delta_{j\mid S}$. Report contributions, offsets and residual outside $L$. Compare [[meaning.formal#Def D11 — reach profile and local remainder|the far update]] $m_c$ on the same pairs. Invoke [[meaning.formal#Clm C10 — nesting and the common dimension bound|the dimension bound]] only with specified [[meaning.formal#Asm A3 — fixed functions|constraints]] beyond [[meaning.formal#Clm C16 — the unrestricted representation fits every bounded family|the coordinate representation]].

### The prior

- Compare [[modes.formal#Def D1 — full score and reference population|$Q$]] under free visits and corpus selection at matched length, position and receiver selection. Check [[modes.formal#Clm C10 — memorisation under a finite reference law|cell uniqueness and rank]]. The free-path weights require the model's trace law.
- For [[meaning.formal#Def D10 — log-update|the log update]] $I_S$, compare $\rho_\varnothing$ with [[meaning.formal#Def D17 — corpus prior|the corpus prior]] $\nu_\omega$ under [[meaning.formal#Clm C7 — reading in a joint|stationary visits]] and [[meaning.formal#Clm C14 — the corpus prior in a joint|a matched corpus law]] $\omega=p$. Verify the [[meaning.formal#Clm C15 — distinctions under a change of prior|common shift]] required for [[meaning.formal#Clm C12 — what the prior changes|prior cancellation across reaches]] and [[modes.formal#Clm C2 — cancellation of the prior|centred score invariance]].

## Later

### Finish Lean coverage

- Specialise the history sums to permutation prefixes and prove positive cell mass for [[conditioning.formal#Clm C4 — conditional readout|the endpoint identity]]. Apply the range and radius calculations to [[conditioning.formal#Clm C9 — independent outer pairs|all three readings]]. Lift the scalar bounds to [[conditioning.formal#Clm C10 — ordered mode bounds|the ordered spectrum]].
- Encode [[meaning.formal#Def D6 — chord chain|the pinned sweep]] using [[conditioning.formal#Clm C1 — free sweeps|the free-scan lemmas]], [[meaning.formal#Clm C7 — reading in a joint|the log identities]], [[meaning.formal#Clm C11 — receiving and sending in a joint|chord substitution]] and [[meaning.formal#Clm C15 — distinctions under a change of prior|live-span inclusion]].
- Derive the inputs to [[meaning.formal#Clm M1 — reach in the Markov model|the Markov expansion]], [[meaning.formal#Clm T1 — reach in the hidden tree|the subtree mixture]] and [[meaning.formal#Clm T4 — random trees and emissions|the observed mixture]]. Assemble [[meaning.formal#Clm T3 — the hidden tree satisfies A3|the rate family]].
- Prove [[modes.formal#Def D2 — conditional prediction of the full score|cell-mean equivalence]]. Connect [[modes.formal#Def D3 — persistence profile|covariances]] to [[modes.formal#Clm C1 — loss from forgetting context|scalar loss]]. Prove [[modes.formal#Clm C3 — modes ordered by persistence|spectral existence]] on $L$, [[modes.formal#Clm C4 — reconstruction and identifiable subspaces|block invariance and reconstruction]] and [[modes.formal#Clm C6 — error of a chain predictor|the visit-law and normalised error identities]].

### Masking-regime sensitivity

Specify a matched family of training regimes for [[meaning.formal#Def D2 — single-site conditional|the spot predictions]] $F$. Bound or estimate changes in persistence at fixed $Q,K,G,w$.
