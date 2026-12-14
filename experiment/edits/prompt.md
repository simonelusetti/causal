# Paired pilot of local history edits

Implement and run this fixed pilot on the machine with the staged resampling run. Return report.md. Preserve the earlier run unchanged. No extra BERT training, particle batches, tuning or fresh outer sentences.

- **edits.C1** — Does the edit upper bound move toward the same lower bound? Measure the improvement relative to staged resampling and the change from adding whole-history proposals.
- **edits.C2** — How much does that improvement cost? Do proposals actually change the history and its score? Report uncertainty and what the pilot leaves unresolved.

## Inputs and matching

Use all 4,000 original independent pairs (8,000 units) of the staged m=64, n=4000, t=1 run in /mnt/storage/simonelusetti/lion/forge/xps/1ea9451d/f709adb1/. Its code is in /home/simonelusetti/lion/experiments/staged_precision/. A relocated copy with matching hashes is fine. Verify SHA-256 and chunk integrity.

- artifact_SHA256.json — 3620afde40504b645cbe0e349e214f57112b44da12f51dceea057f050d9c71fb
- triple_0_pairs.csv — b0c2b6ac7d3e1b8df1abf7e83fc2a57db60333c40e362faf16d8af984de090e8

For each unit load its actual free trajectory, both final orders, all drawn tokens, endpoint logits and staged scores b (independent ordinary batch) and d (conditional batch containing the free path). Match original unit and pair IDs. If a necessary trajectory field is missing, deterministic replay from the original code and seeds is allowed only if the saved draws and scores can be verified within the budget. No substitutes, selective omissions or new outer draws. If matching fails, stop and report the missing data.

Use google-bert/bert-base-uncased model and tokenizer revision 86b5e0934494bd15c9632b12f734a8a67f723594. Match the staged evaluation mode, float32 deterministic inference, eager attention, dropout, TF32 and autocast off. Use float64 for log probabilities, sampling and statistics. Nine interior tokens numbered 1–9 between [CLS] and [SEP], segment zero, attention on. Allow all vocabulary IDs except tokenizer special IDs and full matches of \[unused[0-9]+\]. A spot prediction masks only the updated site. Use full softmax over allowed IDs. No truncation. Read all 32 scores from one mask at site 5 as left logit minus right logit. Verify the panel against the tokenizer and original run.

|#|Left word|Left ID|Right word|Right ID|
|---|---|---|---|---|
|1|is|2003|are|2024|
|2|was|2001|were|2020|
|3|has|2038|have|2031|
|4|does|2515|do|2079|
|5|this|2023|these|2122|
|6|that|2008|those|2216|
|7|he|2002|she|2016|
|8|him|2032|her|2014|
|9|township|3545|restricting|26996|
|10|fatima|27596|fabrication|25884|
|11|avid|18568|strawberry|16876|
|12|serbs|16757|relevance|21923|
|13|ethernet|26110|sociologist|25106|
|14|utilization|27891|mike|3505|
|15|instrumental|6150|vary|8137|
|16|kicking|10209|cleanup|27686|
|17|hides|17382|darkly|27148|
|18|rancho|18123|coconut|16027|
|19|attend|5463|ecclesiastical|12301|
|20|homogeneous|24854|drown|19549|
|21|rodriguez|9172|thousands|5190|
|22|luggage|17434|desmond|16192|
|23|series|2186|altitude|7998|
|24|reinstated|18671|duly|25073|
|25|brasil|21133|dared|15048|
|26|eastern|2789|contracted|11016|
|27|megan|12756|ghost|5745|
|28|citizenship|9068|fingertips|12206|
|29|medication|14667|retaliation|18695|
|30|massive|5294|primarily|3952|
|31|disconnected|23657|varying|9671|
|32|chopra|28826|chunk|20000|

The target per contrast is Var(E[z given a])/Var(z) at the original finite visit. The six visible tokens a are sites 1,2,3,7,8,9. The hidden neighbours are sites 4 and 6. The receiver is 5.

## Trace and transition rules

A free path starts with nine independent uniform allowed IDs, makes one preliminary sweep, then a complete sweep followed by the prefix of a third sweep strictly before site 5. Each sweep has a fresh uniform permutation and draws from current spot predictions. Save the state just after the preliminary sweep. The **schedule** is the complete second sweep plus third prefix. Mark only the last occurrence in that schedule of each visible site. The log weight log W is the sum of the six log probabilities of the actual tokens at marks immediately before their draws. Keep the free path's actual values, including overwritten tokens. Cache each realised log probability, including unmarked draws.

From identical copies of each free history run two separate chains. Use 64 attempted steps per chain, with refresh probability 0 in the local arm and 1/4 in the mixed arm. Use a fresh independent coin each step. Use master seed 20261215 with independently derived streams keyed by original pair, unit, arm, step and purpose. Save the derivation. No burn-in. At each step draw an independent uniform U in (0,1) and accept if log U ≤ min(0, proposed log ratio). On rejection keep the complete old trace. Count self-proposals and rejections as steps.

1. **Local move.** Choose site 4 or 6 uniformly. Find its last draw h in the current schedule. Propose a token from the spot distribution at the state immediately before h. Keep every other realised token and the current orders fixed. Replay the subsequent states with that substitution, scoring the existing later draws under their changed contexts. The log ratio is the sum of proposed minus current log probabilities strictly AFTER h, including both marked and unmarked draws. An empty suffix gives zero. The probability at h cancels. On acceptance update the entire affected cache, including the realised probability at h and all later marked contributions to log W.
2. **Whole-history move.** Start afresh, including the uniform start, preliminary sweep and both new final orders. Use the same free procedure except at the six newly marked draws, where the corresponding value from a is forced. Earlier draws of those sites remain ordinary. Compute log W for the new path under the unforced spot predictions. The log ratio is new log W minus current log W. On acceptance replace the entire history and cache. No particle resampling in either arm.

Keep visible tokens fixed at every endpoint. Read scores at attempted lags 2,4,8,16,32,64. Use the same chain for all lags and words. Reuse unchanged endpoint logits safely. Save per-attempt move type, log ratio, acceptance, whether the hidden endpoint changed, whether the schedule changed, and per-lag scores. A changed schedule means a different ordered list of actual updates, ignoring the unused third-sweep tail.

## Checks and resource ceiling

Before model work, exercise the actual transition and analysis routines on tiny enumerated cases, tolerance 1e-9.

- A hidden fair sign is drawn, then a visible sign copies it with probability 3/4. The score is the hidden sign. Given the visible sign, order states as match, mismatch. For this one-hidden-site test, local and whole proposals both draw a fair sign. Both transition matrices must equal the matrix with rows (5/6, 1/6) and (1/2, 1/2). Verify detailed balance for (3/4,1/4), persistence 1/4 and upper bound 1/4 + (3/4) × (1/3)^j at even lag j. Check a stale current weight after an accepted local edit would fail the reverse whole-history ratio.
- With a fair sign independent of the visible tokens and independently refreshed each step, the upper bound is zero at every positive even lag. With a fair sign revealed by the visible words, score differences vanish and persistence is one. A frozen hidden sign independent of the evidence has upper bound one but true persistence zero. Verify zero variance returns an unresolved interval.
- Check empty suffix, repeated sites, a changed prefix length, self-proposals, and rejection retaining every old cache entry. For a schedule with an unmarked draw after h, check the implemented ratio against the full free-path probability times the reverse proposal divided by the forward counterpart. Check reversal of a word pair preserves all squared readings.

Recompute the original is/are means of v, l, h below before any edits. Match 3.4510346775, −0.2447335868, 2.8127144871 within 1e-6 from saved values. On the first 16 units replay every original log probability and audit caches against full recomputation after each step in both arms. Check saved scores and recomputed per-token log probabilities within 1e-4 absolute, record maximum discrepancies. Check all visible endpoints, finite logits, probabilities and complete pair counts. Stop on failure, document the failing case and withhold affected conclusions.

Cap production at 8,000 × 2 × 64 attempted edits. With cached current terms each proposal needs at most 26 masked sequence evaluations (9 preliminary + 17 scheduled), plus at most 12 checkpoint readouts per unit and 18 initial cache/readout evaluations. Allow up to 100,000 extra evaluations for validation or replay. State the total ceiling of 26,964,000 evaluations before running. Count actual single-sequence evaluations separately from batched calls, validation, time and peak memory. Batch across independent units. No extra runs or stopping based on scores. On interruption preserve exact stream states for resumption. Report incomplete work without extrapolating a pass.

## Analysis

For each original pair, primes denote the mate. For each contrast let z be the free score, z_j the current score in one arm. Compute

    v = (z-z')²/2
    e = ((z-b)² + (z'-b')²)/2
    l = v-e
    h = (d-d')²/2
    s = ((z_j-z)² + (z'_j-z')²)/4

**edits.C1.** With V = mean(v) > 0, report raw staged lower L = 1−mean(e)/V and upper A = mean(h)/V, edit upper U = 1−mean(s)/V, raw gap U−L, and improvement A−U. Positive improvement favours edits. Report local U minus mixed U at the same lag and change since the preceding checkpoint. Do not clip raw estimates or enforce monotonicity. The population upper decreases weakly at even lags. Finite estimates may fluctuate. If V ≤ 0, mark ratios unresolved.

Primary screen fixed before edits: is/are, mixed arm at lag 64 versus the staged upper. A drop of at least 0.10 with a primary diagnostic half-width at most 0.05 is worth a fresh matched check. Otherwise defer a follow-up decision if noise is large. Separately flag a raw gap in [0,0.10]. Negative gaps signal estimation noise or error, never success. Other lags and contrasts are descriptive. A wide gap cannot distinguish a weak lower predictor from slow exploration by itself.

**edits.C2.** Use original outer pairs as the independent units for uncertainty. For each mean report sample SD over pairs divided by √4000. For a ratio mean(x)/V report approximate paired SE as sample SD of x−(mean(x)/V)v divided by V√4000. Use x=h−v+s for improvement, e−s for the gap, and s_mixed−s_local for the arm difference. Use the same pairing for lag changes. Give estimate ±1.96 SE for the primary improvement as an exploratory diagnostic. Flag a half-width above 0.05 as too noisy to resolve small gains. No claims of independent replications across contrasts, lags or arms.

For continuity report the conservative range calculation for the primary comparison's persistence only. With final prediction-head LayerNorm dimension p, scale γ and decoder row difference r, verify the score range length D = 2√p ‖γ ⊙ r‖₂ applies as in the original run. For V, B=mean(e), G=mean(s) use plus/minus radii (D²/2,D²,D²/2) × √(3/(4n × 0.05)), n=4000. For Vminus > 0 the limits are max(0,1−Bplus/Vminus) and min(1,1−max(0,Gminus)/Vplus). On conflict or unresolved variance return [0,1]. Withhold if the range cannot be justified. These are nominal fresh-sample limits. Previous inspection of this sample makes this an exploratory study. Do not certify a selected contrast or infer stationarity.

For each arm and checkpoint give cumulative attempted, accepted and hidden-endpoint-changing moves by type, accepted schedule changes and fraction of units with no hidden endpoint change so far. Distinguish self-proposals from real changes. Give actual cumulative evaluation cost per unit and wall time. Compare arms at like lag and at the largest measured checkpoints within the smaller final per-unit evaluation budget. Include the two actual costs. If none fit, state that. The staged reference cost was 23,576,370 masked evaluations for both old batches and the free paths combined. Keep sunk work separate. Do not call the old and new methods cost-matched without a cost breakdown.

## Return report.md

Under edits.C1 include the primary result first, full is/are trajectory, all 32 final comparisons, and a compact table for every word pair and checkpoint with moment means, SEs, raw bounds, paired improvements, gaps and arm differences. Under edits.C2 include all controls with expected and observed values, the range calculation and inputs, acceptance and cost tables, deviations, uncertainty, numerical limitations and anything missing even on early termination. State what the observations support and what remains unresolved. Include model, tokenizer, panel and data verification, seed scheme, hardware, software versions, code and result paths and hashes, run command and counts. Keep raw paired readings and traces available for audit. The report must be interpretable without the other machine.
