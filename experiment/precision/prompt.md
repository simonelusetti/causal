# Measure persistence precision at a given budget

Implement and run this pilot on your machine. The only inputs are **m, n, t**. Accept one triple or a list of triples fixed before sampling. If missing, ask for them. Require integers m ≥ 1 (paths per batch), n ≥ 1 (independent pairs), t ≥ 0 (preliminary sweeps). Do not choose extra runs. Return one report.md.

- **precision.C1** — How wide is the 95% interval for persistence at this finite visit? Is its total width at most 0.10?
- **precision.C2** — How much uncertainty appears to come from the paths within each batch, and how much from estimating population moments? What did it cost?

## Fixed setup

Use google-bert/bert-base-uncased with its matching masked-LM tokenizer, one recorded checkpoint revision throughout, evaluation mode, dropout off. Use [CLS], nine interior tokens numbered 1–9, [SEP], attention on, segment 0. Allow every vocabulary ID except tokenizer special IDs and tokens matching the whole pattern \[unused[0-9]+\]. Keep punctuation and word pieces. Verify “is” and “are” are distinct single allowed IDs.

A redraw masks just the site being updated, evaluates its logits and samples from the softmax over allowed IDs. Restore the sampled token before continuing. Use full distributions, no truncation or temperature change. Use deterministic inference, float64 for log probabilities, sampling and statistics, and log-sum-exp for weights. Record model precision and numerical limitations. Stop on nonfinite scores, probability failures or a failed control.

At the end mask site 5 and read z = logit(is) − logit(are). The target is Var(E[z given a])/Var(z), where a is the six visible tokens at sites 1,2,3,7,8,9. The context law is defined by the free path below.

## One independent unit

1. Start every path with nine independent uniform allowed IDs. Perform t full sweeps, redrawing all nine sites in a fresh uniform permutation each time.
2. Draw two more independent uniform permutations. The final schedule consists of the entire first permutation followed by the part of the second strictly before site 5. Mark the last occurrence in this combined schedule of each of the six visible sites. Earlier occurrences remain ordinary draws.
3. Run one **free path** with all draws ordinary. At each mark save the log probability of the token actually drawn, evaluated just before the draw. Their sum is log W. Read a and z at the endpoint.
4. To make a **proposal**, restart from step 1 with fresh independent randomness and fresh orders. At each mark force the corresponding token of a, accumulating its log probability under the current masked prediction. Use that token for all later updates. Read its endpoint score. Check the visible tokens equal a. Only a is shared with the free path.
5. Shuffle the free path together with m−1 proposals. Let d be the weighted average of their scores with weights proportional to W. Separately generate m new proposals for the same a and let b be their weighted average. Never use the free path or any first-batch proposal in b. Use independent random streams across paths, units and triples, with a recorded master seed and stream scheme.

Generate n pairs of two independent units each, including independent visible tokens. Batching independent sequences is fine. Never reuse starting states or prefixes. Budget exactly 4mn paths per triple, at most 4mn(9(t+1)+9) single-sequence masked evaluations including readout. Report that ceiling before running. Count actual evaluations separately from batched forward calls. No adaptive stopping or discarding bad-looking pairs. If interrupted or over machine limits, report partial counts and reason without a pass decision.

## Controls before model runs

Use exact enumeration on tiny synthetic inputs, with numerical tolerance 1e-9. Exercise the same weight and analysis routines.

- With z taking ±1 equally and visible a revealing z, all paths in a cell have the same score. Population persistence and both population bounds equal 1, disagreement is zero.
- With z taking ±1 equally independently of a and constant weights, persistence is zero. At m=2 the population lower and upper bounds are −1/2 and 1/2, mean squared disagreement is 1. Enumerate independent signs for the two batches. Check d=z at m=1.
- For a proposal with equally likely scores +1 and −1 and respective weights 1 and 1/3, the free conditional probabilities are 3/4 and 1/4. Enumerate one free and one proposal draw. Mean d must be 1/2. Unweighted averaging of two proposals has mean zero.
- Test the actual schedule logic with a visible site visited twice. Only its last draw is forced or weighted. Check an empty second prefix too. Feed zero variance to the interval routine and require [0,1].

## Analysis per complete triple

For each pair use primes for the second unit. Save these readings before averaging.

    v = (z-z')²/2
    l = v - ((z-b)² + (z'-b')²)/2
    h = (d-d')²/2
    w = ((d-b)² + (d'-b')²)/2

**precision.C1.** Obtain a valid score range length D. For the standard BERT prediction head verify the final LayerNorm feeds the linear decoder directly. With hidden dimension p, scale γ, decoder row difference r (is minus are), shift β and decoder bias difference e, use centre r·β+e and D = 2√p ‖r ⊙ γ‖₂. The normalised vector before scale and shift has norm at most √p. Check every score against the range. State the exact-arithmetic assumption and any rounding risks. Never substitute the observed range. If the bound cannot be justified, withhold certification and still report diagnostics.

For means V,L,H of v,l,h respectively, use simultaneous two-sided radii within this triple

    (D²/2, 3D²/2, D²/2) × sqrt(3/(4n × 0.05)).

Write minus and plus for mean minus or plus its radius. If Vminus ≤ 0, return [0,1]. Otherwise return [max(0,Lminus)/Vplus, min(1,Hplus/Vminus)]. On reversed limits flag the conflict and return [0,1]. Report endpoints and full width. Pass only with valid controls, justified range, positive Vminus, consistent limits and width ≤ 0.10. Otherwise report unresolved or invalid with reason. This guarantee is per fixed triple. Selecting a winner across trials requires fresh confirmation.

**precision.C2.** Report means and pair-level standard errors (sample SD divided by √n, unavailable for n=1) for v,l,h,w and h−l−w. The last has expectation zero. Report mean(w)/V and raw L/V,H/V when V>0, without clipping. Also report 15 × (D²/(2V))² as the pair count that n would have to exceed merely for Vminus to be positive if the observed V stayed fixed. These diagnostics give no guarantee of future precision. Report median and 10th percentile of 1/Σ(normalised weight²) separately for each batch type. Large disagreement suggests trying larger m. Small disagreement with wide limits calls for inspecting pair variability and range conservatism before increasing n. Changing t changes the target. No stationarity claim follows.

## Return report.md

Give one row per triple with m,n,t, completion, interval, width, decision, mean(w)/V, evaluations and elapsed time. Under **precision.C1** and **precision.C2** give all requested values, controls with expected and actual readings, uncertainties, limitations and any omissions even on failure. Include actual procedure, deviations, model and tokenizer revision, allowed vocabulary size, seeds, hardware, software versions, peak memory, batched calls and run command. Identify retained code and pair-level data by path and checksum. Include enough numbers to recompute the interval from the report alone. Compare only supplied budgets and distinguish precision at a finite visit from proximity to stationarity.
