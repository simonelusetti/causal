# Precision with staged resampling — formal
Target: @C1, @C2

### Def D1 — frozen contrasts
uses: @precision.D1 @modes.D1 @modes.C2
signature: Retain @precision.D1 except for $K$. Fix 32 ordered pairs before sampling. First eight are is/are, was/were, has/have, does/do, this/these, that/those, he/she, him/her. Each token must round-trip as one allowed ID.
For the remaining pairs sort allowed IDs excluding the first 16 by (SHA-256 of ASCII “staged-v1/” concatenated with unpadded decimal ID, ID), keeping only raw lowercase ASCII alphabetic tokens encoding back to themselves. Pair the first 48 consecutively. Freeze across triples.
For each $(i,j)$, $K=(i,j)$, uniform prior, $z_{ij}=\log f_0(i)-\log f_0(j)$, $R_{ij}=\operatorname{Var}_{Q_t}(\mathbb E[z_{ij}\mid X_{F_2}])/\operatorname{Var}_{Q_t}z_{ij}$ for positive denominator. One masked readout per endpoint.

### Def D2 — two staged batches
uses: @D1 @conditioning.D4 @precision.D2 @conditioning.C9
signature: $n$ iid pairs of iid units as in @precision.D2. Replace both independent-path batches by @conditioning.D4 with $k=6$, $m$ particles each, conditional $d=D_m$, independently seeded ordinary $b=B_m$. Share all trajectories across contrasts. Retain the readings $v,l,h,w$ of @precision.D2 separately for each contrast. Record per stage $j$ and batch the inverse sum of squared normalised stage weights and the count of distinct stage-one ancestors.
Budget $4mn$ terminal slots including inserted paths. Each block contains one mark and at most $9+8-6=11$ other draws. With saved free-path evaluations the ceiling is $4mn(9t+72+1)$ masked sequence evaluations.

### Clm C1 — precision across the panel
uses: @D1 @D2 @precision.C1 @conditioning.C11 @conditioning.C9
Per fixed triple and contrast use @precision.C1 with pair-specific decoder difference and $\delta=.05$. Keep its pass criterion. For simultaneous intervals within one triple use $\delta=.05/32$ per contrast.
proof: @conditioning.C11 gives the required moments. Both scores remain convex combinations in the range from @precision.C1. Apply @conditioning.C9 across independent outer pairs for each positive-variance contrast with justified range. Sum failure probabilities across the fixed panel, at most $.05$ regardless of dependence. Withhold certification for invalid cases. No simultaneous claim across budgets.

### Clm C2 — disagreement and ancestry
uses: @D1 @D2 @conditioning.C6 @conditioning.C9 @conditioning.C11
For each contrast $\mathbb E w=H-L$ and $\mathbb E(h-l-w)=0$. Terminal weight count $m$ permits a single distinct initial ancestor.
proof: Apply @conditioning.C6 and @conditioning.C9 with the moments of @conditioning.C11. For the ancestry example take equal weights everywhere. All second-stage children can select one parent with positive probability, including the forced link in the conditional batch. Subsequent generations preserve that single ancestor. Equal terminal weights give inverse squared mass $m$. No independent-path rate or causal comparison with the old pilot follows.
