# Precision at a fixed budget — formal
Target: @C1, @C2

### Def D1 — pilot population
uses: @meaning.D1 @meaning.D2 @meaning.D11 @conditioning.D1 @modes.D1 @modes.D3
signature: $m,n\in\mathbb N_{>0}, t\in\mathbb N_0$. Fix google-bert/bert-base-uncased in evaluation mode, $V$ all token IDs except tokenizer special IDs and unused placeholders, $P=\{-4,\ldots,4\}$, $S=F_2$, $K=(\mathrm{is},\mathrm{are})$. $Q=Q_t$ (@conditioning.D1). With uniform prior $z=Z_1-Z_2=\log(f_0(\mathrm{is})/f_0(\mathrm{are}))$. $V_z=\operatorname{Var}_Q z>0$ required for $R=\operatorname{Var}_Q(\mathbb E[z\mid X_S])/V_z$.

### Def D2 — independent readings
uses: @D1 @conditioning.D2 @conditioning.D3 @conditioning.C4 @conditioning.C5 @conditioning.C6 @conditioning.C9
signature: $n$ iid pairs of iid units. Unit = one free path yielding $(a,z)$, $m-1$ fresh $R_a$ paths for the shuffled ratio $d$ including the free path, and $m$ separate $R_a$ paths for the ratio $b$. Condition only on $a$. Use @conditioning.C9 readings $v,l,h$ and $w=((d-b)^2+(d'-b')^2)/2$ per pair. Fix $\delta=.05$, desired total width $\tau=.10$ per triple. $4mn$ paths, each $9(t+1)+k+1$ single-site evaluations, $0\le k\le8$ prefix draws.

### Clm C1 — precision for one finite visit
uses: @D1 @D2 @conditioning.C6 @conditioning.C9
For a verified common score range of length $D$, the @conditioning.C9 interval $I$ covers $R$ with probability at least $.95$ per prespecified triple. Pass iff $V^->0$, limits consistent and $|I|\le\tau$. Otherwise precision is unresolved. No simultaneous or post-selection guarantee.
proof: With final prediction-head LayerNorm dimension $p$, scale $\gamma$, bias $\beta$, decoder row difference $r$ and bias difference $e$, $z=r^\top\beta+e+(r\odot\gamma)^\top u$. For positive normalisation epsilon, $\|u\|_2^2=p\sigma^2/(\sigma^2+\epsilon)\le p$. Cauchy–Schwarz gives $D=2\sqrt p\|r\odot\gamma\|_2$. Both ratios are convex combinations. Apply @conditioning.C9 under independent sampling and exact model arithmetic. If the range cannot be justified, withhold certification.

### Clm C2 — source of uncertainty
uses: @D1 @D2 @conditioning.C6 @conditioning.C7 @conditioning.C8 @conditioning.C9
$\mathbb E w=H-L$, $\mathbb E(h-l-w)=0$. At fixed $t,m$, increasing $n$ reduces moment uncertainty only. At fixed $t$, @conditioning.C7 bounds $\mathbb E w$ by a constant times $1/m$. No monotone sample trend follows. Varying $t$ changes $Q_t$.
proof: Apply @conditioning.C6 to the independent predictor seed and @conditioning.C9 to each pair. The two batches meet @conditioning.C7. Without a drift bound as in @conditioning.C8, even a narrow interval targets only @D1. Weight concentration and empirical width are diagnostics only.
