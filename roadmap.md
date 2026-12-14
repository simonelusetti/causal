# Narrative

**Current focus:** run [[chord_noise.formal|chord_noise]], the calibration and noise run that the main step-4 design will be sized from.

## Open

### Where the split lies
How do we find the split between meaning and form? The working answer: a word's form is what its immediate neighbours already settle; its meaning is what can still be told about it from further away, and acts on the near words too. Meaning at a distance is built in the theory; step 4 tests whether it behaves as the theory needs. ([[meaning.formal#Def D11 — meaning and form at reach c|D11]], [[meaning.formal#Asm A3 — fixed functions|A3]])

### The prior
Meaning is measured against a prior: what the model predicts at the slot when nothing about the sentence is known. Two candidates: the scramble with nothing pinned, which may never settle and so can depend on an arbitrary choice; and the model's full-context prediction averaged over real sentences, which depends on the sample. The choice never changes form, nor how meaning changes with distance. For distinctions it can add at most one contrast that never fades, and step 4 can measure whether it does. ([[meaning.formal#Def D10 — log-update|D10]], [[meaning.formal#Clm C12 — what the prior changes|C12]], [[meaning.formal#Clm C15 — distinctions under a change of prior|C15]])

### Step 4: chord_reach
Check the theory in BERT: whether the scramble settles, how far meaning reaches, whether the far contrasts are a fixed set, and whether they track word senses. The first design, [[chord_reach.formal|chord_reach]], stopped at its pilot: its plateau check, read over the whole vocabulary, was far too noisy to size. The plateau is now read on the candidate words, and a short re-analysis of the pilot, [[pilot_floor.formal|pilot_floor]], found that 64 chains already meet the plateau check's noise target for most sentences. A second design was withdrawn before running: an independent review found thresholds set by convention and noise sources left unmeasured. Step 4 is now split. First [[chord_noise.formal|chord_noise]], about an hour: it runs every estimator on a synthetic Markov model where each answer is known, and measures BERT's noise across independent pools of chains, the drift on the window, how much the reach changes the chord, and the noise of the corpus prior. It decides nothing about the theory. Then the main design, written from those measured numbers. It also re-checked the three stored observations, which reproduced. The design fixes the [[meaning.formal#Def D13 — receiver class|candidate set]] the far contrasts are read over; taking the top of the full-context guess truncates the vocabulary, which affects rank estimates. ([[meaning.formal#Asm A1 — plateau|A1]], [[meaning.formal#Asm A2 — coherence|A2]], [[meaning.formal#Asm A3 — fixed functions|A3]])

## Later

### Finish Lean coverage
Six results are machine-checked only in part; the rest of each is a short argument on paper: [[meaning.formal#Def D6 — chord chain|D6]], [[meaning.formal#Clm C7 — reading in a joint|C7]], [[meaning.formal#Clm C10 — the live spans are nested and small|C10]], [[meaning.formal#Clm T3 — the hidden tree satisfies A3|T3]], [[meaning.formal#Clm C11 — receiving and sending in a joint|C11]], [[meaning.formal#Clm C15 — distinctions under a change of prior|C15]].

### Fisher pullback
Locate the meaning/form split inside the model's layers.

### Masking-regime sensitivity
How much the results depend on how BERT was masked in training. ([[meaning.formal#Def D2 — single-site conditional|D2]])

## Next step
Run [[chord_noise.formal|chord_noise]] (about an hour); then write the main step-4 design from its numbers.

# Formal

## Open

### Where the split lies
Construction: meaning at reach $c$, [[meaning.formal#Def D11 — meaning and form at reach c|D11]]; tested through [[meaning.formal#Asm A3 — fixed functions|A3]] and [[meaning.formal#Def D12 — reconstruction summary|D12]].

### The prior
Choose $\nu$ in [[meaning.formal#Def D10 — log-update|D10]]: the chain prior $\rho_\varnothing$ or the corpus prior [[meaning.formal#Def D17 — corpus prior|D17]]. What the choice changes is bounded by [[meaning.formal#Clm C12 — what the prior changes|C12]] and [[meaning.formal#Clm C15 — distinctions under a change of prior|C15]]; in a joint both equal the marginal ([[meaning.formal#Clm C7 — reading in a joint|C7]], [[meaning.formal#Clm C14 — the corpus prior in a joint|C14]]).

### Step 4: chord_reach
Calibration and noise: [[chord_noise.formal]]. On [[meaning.formal#Def R1 — Markov reference model|R1]] it checks the chord ([[chord_noise.formal#Cal K1 — the chord is unbiased|K1]]), its $1/R$ noise ([[chord_noise.formal#Cal K2 — noise falls as one over R|K2]]), the drift statistic for [[meaning.formal#Asm A1 — plateau|A1]] ([[chord_noise.formal#Cal K3 — the drift statistic|K3]]), meaning energy ([[chord_noise.formal#Cal K4 — meaning energy recovered|K4]]), a planted label ([[chord_noise.formal#Cal K5 — a planted label recovered|K5]]), corpus-prior noise for [[meaning.formal#Def D17 — corpus prior|D17]] ([[chord_noise.formal#Cal K6 — corpus prior noise as predicted|K6]]) and the reach effect behind [[meaning.formal#Def D12 — reconstruction summary|D12]] ([[chord_noise.formal#Cal K7 — reach effect recovered|K7]]); on BERT it measures noise ([[chord_noise.formal#Pred P1 — BERT chains are independent|P1]], [[chord_noise.formal#Pred P2 — BERT meaning noise falls as one over R|P2]]) and feeds the main design through [[chord_noise.formal#Dec X1 — sizing law|X1]] to [[chord_noise.formal#Dec X4 — log bias in doubt|X4]]. The main design, testing [[meaning.formal#Asm A1 — plateau|A1]], [[meaning.formal#Asm A2 — coherence|A2]] and [[meaning.formal#Asm A3 — fixed functions|A3]] on grouped laws ([[meaning.formal#Def D18 — candidate coarsening|D18]]), is not yet written.

## Later

### Finish Lean coverage
[[meaning.formal#Def D6 — chord chain|D6]], [[meaning.formal#Clm C7 — reading in a joint|C7]], [[meaning.formal#Clm C10 — the live spans are nested and small|C10]], [[meaning.formal#Clm T3 — the hidden tree satisfies A3|T3]], [[meaning.formal#Clm C11 — receiving and sending in a joint|C11]], [[meaning.formal#Clm C15 — distinctions under a change of prior|C15]]: from `lean-status: partial` to `full`.

### Masking-regime sensitivity
Dependence of [[meaning.formal#Def D2 — single-site conditional|D2]] on the masking regime; not formalised.
