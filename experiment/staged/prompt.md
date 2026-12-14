# Measure precision with staged resampling across 32 word pairs

Implement and run this pilot on your machine. The only inputs are **m, n, t**. Accept one triple or a list of triples fixed before sampling. If missing, ask for them. Require integers m ≥ 1 (particles per batch), n ≥ 1 (independent pairs), t ≥ 0 (preliminary sweeps). Do not choose extra runs. Return one report.md.

- **staged.C1** — How wide is the 95% interval for persistence at this finite visit? Is its total width at most 0.10?
- **staged.C2** — How much uncertainty appears to come from the paths within each batch, and how much from estimating population moments? What did it cost?

## Fixed setup

Use google-bert/bert-base-uncased with its matching masked-LM tokenizer, one recorded checkpoint revision throughout, evaluation mode, dropout off. Use [CLS], nine interior tokens numbered 1–9, [SEP], attention on, segment 0. Allow every vocabulary ID except tokenizer special IDs and tokens matching the whole pattern \[unused[0-9]+\]. Keep punctuation and word pieces.

Use these eight ordered pairs in order: (is, are), (was, were), (has, have), (does, do), (this, these), (that, those), (he, she), (him, her). Verify each word encodes as exactly one allowed ID without special tokens. Add 24 pseudorandom pairs before sampling. Take all remaining allowed IDs whose raw token fully matches [a-z]+ and encodes back to that single ID. Exclude all 16 fixed IDs. Sort by the SHA-256 digest of the ASCII string “staged-v1/” followed by the decimal ID without leading zeros (no quotes or newline), breaking ties by ID. Pair the first 48 consecutively, left first. Freeze this panel across triples. Stop on any validation failure. Save words and IDs.

A redraw masks just the site being updated, evaluates its logits and samples from the softmax over allowed IDs. Restore the sampled token before continuing. Use full distributions, no truncation or temperature change. Use deterministic inference, float64 for log probabilities, sampling and statistics, and log-sum-exp for weights. Record model precision and numerical limitations. Stop on nonfinite scores, probability failures or a failed control.

At each endpoint mask site 5 once. From that single logits vector read z = logit(left) − logit(right) for every pair. Use identical histories, weights and parent choices across contrasts. Never resample separately by contrast. The target is Var(E[z given a])/Var(z), where a is the six visible tokens at sites 1,2,3,7,8,9. The context law is defined by the free path below.

## One independent unit

Each unit produces the 32-component vectors z, d, b. Use independent random streams for fresh draws, units and triples. Record a master seed and stream scheme.

1. For each fresh start draw nine independent uniform allowed IDs. Perform t full sweeps with fresh uniform permutations. Then draw two independent uniform permutations. The final schedule is the first in full followed by the second strictly before site 5. Mark the last occurrence in that schedule of each visible site. Earlier occurrences are ordinary draws. Split the schedule at the six marks in chronological order. Block 6 includes all trailing draws. Mark order can differ between particles.
2. Run one free path using ordinary draws everywhere. Save a, z and the complete trajectory, including both orders, block boundaries and log probability of the actual token at each mark just before drawing it.
3. For an ordinary batch, start m independent particles and run through block 1. In every block force the marked site's value from a. Its probability under the current masked prediction is the block weight G. Update the sentence with that token. At each of stages 1 through 5, wait for every particle to reach its own mark. Normalise the current G values across particles. Each of m children independently samples a parent with replacement from these weights. Copy that parent's history, state and remaining schedule, reset the weight and use fresh independent randomness for the next block. Never copy a parent's future random draws. At stage 6 use only G from mark 6, finish the trailing draws, check every endpoint agrees with a and compute b as the normalised weighted mean of endpoint scores. No final resampling.
4. For a separate conditional batch, independently choose one uniform slot among m at each stage. Insert the actual free path's block and weight there, with its parent fixed to the previous free slot from stage 2 onward. Reuse its saved endpoint logits. Generate every other slot exactly as in step 3, including the free slot among eligible parents. An ordinary child of the free slot generates its own continuation. Compute d by the same final weighted average. Never use the product of past weights. Only a is shared with the ordinary batch. Check d=z for m=1.

Generate n pairs of two independent units each. Batch independent evaluations when possible. Budget 4mn terminal particles, counting the saved free path once per unit. Count actual single-sequence masked evaluations and batched calls separately. A safe ceiling is 4mn(9t+6×12+1) evaluations. Each scheduled block contains one mark and at most 11 unmarked draws. Inherited schedules can change the total work relative to independent paths. Report this ceiling before running. No adaptive stopping or discarding bad-looking pairs. If interrupted or over machine limits, report partial counts and reason without a pass decision.

## Controls before model runs

Use exact enumeration on tiny synthetic inputs, with numerical tolerance 1e-9. Exercise the same weight and analysis routines. Use one stage for the first three controls.

- With z taking ±1 equally and visible a revealing z, all paths in a cell have the same score. Population persistence and both population bounds equal 1, disagreement is zero.
- With z taking ±1 equally independently of a and constant weights, persistence is zero. At m=2 the population lower and upper bounds are −1/2 and 1/2, mean squared disagreement is 1. Enumerate independent signs for the two batches. Check d=z at m=1.
- For a proposal with equally likely scores +1 and −1 and respective weights 1 and 1/3, the free conditional probabilities are 3/4 and 1/4. Enumerate one free and one proposal draw. Mean d must be 1/2. Unweighted averaging of two proposals has mean zero.
- Test the actual schedule logic with a visible site visited twice. Only its last draw is forced or weighted. Check an empty second prefix too. Feed zero variance to the interval routine and require [0,1].

- Test two stages at m=2. Each block draws a fresh fair bit and assigns weight 0.9 for one or 0.1 for zero. The inserted free path has independent Bernoulli(0.9) bits. Score the first and last bits separately. Enumerate the resampling choices too. Both ordinary children resample independently. Only the conditional batch fixes one parent link. Both means of d must equal 0.9. Expected (d−b)² must equal 0.3094 for the first bit and 0.25 for the last. Verify a child inherits its parent's remaining order even when marks occur in different site orders.
- Verify vector scoring equals scalar scoring on the same saved paths. Reversing a contrast flips its scores and leaves v,l,h,w unchanged.

## Analysis per complete triple and contrast

For each independent pair of units use primes for the second unit. Save these readings before averaging.

    v = (z-z')²/2
    l = v - ((z-b)² + (z'-b')²)/2
    h = (d-d')²/2
    w = ((d-b)² + (d'-b')²)/2

**staged.C1.** Obtain a valid score range length D. For the standard BERT prediction head verify the final LayerNorm feeds the linear decoder directly. With hidden dimension p, scale γ, decoder row difference r (left minus right), shift β and decoder bias difference e, use centre r·β+e and D = 2√p ‖r ⊙ γ‖₂. The normalised vector before scale and shift has norm at most √p. Check every score against the range. State the exact-arithmetic assumption and any rounding risks. Never substitute the observed range. If the bound cannot be justified, withhold certification and still report diagnostics.

For means V,L,H of v,l,h respectively, use simultaneous two-sided radii for this contrast within this triple

    (D²/2, 3D²/2, D²/2) × sqrt(3/(4n × 0.05)).

Write minus and plus for mean minus or plus its radius. If Vminus ≤ 0, return [0,1]. Otherwise return [max(0,Lminus)/Vplus, min(1,Hplus/Vminus)]. On reversed limits flag the conflict and return [0,1]. Report endpoints and full width. Pass only with valid controls, justified range, positive Vminus, consistent limits and width ≤ 0.10. Otherwise report unresolved or invalid with reason. This guarantee is per fixed contrast and triple. Also report simultaneous 95% intervals across all 32 contrasts within the triple by repeating the calculation with 0.05/32 in place of 0.05. Keep the original per-contrast decision separate. No joint inference across triples. Selecting a winner across trials requires fresh confirmation.

**staged.C2.** Report means and pair-level standard errors (sample SD divided by √n, unavailable for n=1) for v,l,h,w and h−l−w. The last has expectation zero. Report mean(w)/V and raw L/V,H/V when V>0, without clipping. Also report 15 × (D²/(2V))² as the pair count that n would have to exceed merely for Vminus to be positive if the observed V stayed fixed. These diagnostics give no guarantee of future precision. For each batch type and stage report median and 10th percentile across units of 1/Σ(normalised stage weight²) and number of distinct stage-1 ancestors. These shared diagnostics are computed once per triple. A high terminal weight count may hide duplicated ancestors. No independent-path convergence rate is assumed. Large disagreement suggests trying larger m. Small disagreement with wide limits calls for inspecting pair variability and range conservatism before increasing n. Changing t changes the target. No stationarity claim follows.

## Return report.md

Give one resource row per triple with m,n,t, completion, evaluations and elapsed time. Include the frozen word and ID list and a table per triple with all 32 contrasts, both intervals and widths, per-contrast decision, mean(w)/V and raw bounds. Keep is/are first for comparison to the original pilot. No baseline rerun. Under **staged.C1** and **staged.C2** give all requested values, controls with expected and actual readings, uncertainties, limitations and any omissions even on failure. Include actual procedure, deviations, model and tokenizer revision, allowed vocabulary size, seeds, hardware, software versions, peak memory, batched calls and run command. Identify retained code and pair-level data by path and checksum. Include enough numbers to recompute the interval from the report alone. Treat contrasts as correlated. Compare only supplied budgets and distinguish precision at a finite visit from proximity to stationarity.
