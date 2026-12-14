# Conditioning the free chain — formal
Target: @C1, @C2, @C3, @C4, @C5, @C6, @C7, @C8, @C9, @C10, @C11, @C12, @C13, @C14

### Def D1 — common receiver visit
uses: @meaning.D1 @meaning.D2 @meaning.D6 @modes.D1
signature: Fix @modes.D1. On $E=V^P$, let $T=K_\varnothing,\ H_0=K_\varnothing^{\rm pre}$ (@meaning.D6). Independent uniform orders. For boundary law $\eta\in\Delta(E)$ set
$$Q_\eta=(\eta T H_0)_J,\qquad J=P\setminus\{0\}.$$
Default $Q_*=Q_{\pi_*}$ with $\pi_*T=\pi_*$. Finite alternative $Q_t=Q_{\mathrm{Unif}(E)T^t}$, $t\ge0$ integer (receiver visit in sweep $t+2$). Fix one law for all retained sets. A fixed mixture over finite times uses the same mixture of boundary laws.

### Clm C1 — free sweeps
uses: @D1 @meaning.D2 @meaning.D3 @meaning.S1
Any probability mixture of finite site schedules gives a stochastic kernel. Index the mixture by its positive support. Coverage of $P$ by every schedule implies strict positivity. For compatible $p$ every such mixture preserves $p$ (coverage unnecessary).
proof: Empty list gives $I$. Prepending $i$ sums suffix probabilities over $v$ with weights $f_i(v\mid x_{-i})$ (@meaning.D2). Induct for normalisation. To reach $y$ prescribe $y_i$ at every visit, positive by @meaning.S1. Summing $p$ over the previous token and multiplying by its conditional recovers $p$ (@meaning.D3). Iterate and average.
lean: Formal.scanMass, Formal.scan_nonneg, Formal.scan_total, Formal.scan_positive, Formal.scan_compatible, Formal.orderMixture, Formal.mixture_stochastic, Formal.mixture_positive, Formal.mixture_compatible
lean-status: full

### Clm C2 — stationary and finite populations
uses: @D1 @C1 @meaning.D3 @meaning.S11
$\exists!\pi_*\in\Delta(E):\pi_*T=\pi_*$. Put $b(y)=\min_x T(x,y),\ \alpha=\sum_y b(y)\in(0,1]$.
$$\operatorname{TV}(Q_t,Q_*)\le(1-\alpha)^{t+1}.\qquad p\text{ compatible}\Rightarrow\pi_*=p,\ Q_*=p_J.$$
proof: @C1 for the complete scan and prefix. For probability rows $u,v$, $(u-v)T=(u-v)(T-\mathbf1b^\top)$, hence $\|(u-v)T\|_1\le(1-\alpha)\|u-v\|_1$. Successive iterates have summable gaps. The limit is invariant by continuity and unique by contraction. Apply $t+1$ steps from initial gap $\le2$, then the stochastic prefix and marginalise (@meaning.S11). Apply @C1 to $p$.
lean: Formal.probRow, Formal.propagate, Formal.rowGap, Formal.propagate_prob, Formal.common_minorant, Formal.row_contraction, Formal.iterated_row_bound, Formal.free_stationary, Formal.stationary_context_bound, Formal.projected_gap, Formal.invariant_visit
lean-status: full

### Def D2 — final redraw proposal
uses: @D1 @modes.D1 @modes.D2
signature: $\mathsf P$ draws $x^0\sim\eta$, both orders, then tokens in the concatenated full sweep and prefix. Trace $\omega=(x^0,\sigma,\tau,(i_k,v_k)_{k=1}^n)$, $x^k=x^{k-1}[i_k\gets v_k]$, $X=x^n_J$, $Z=Z(X)$ from @modes.D1.
Fix $S\subseteq J,\ a\in V^S$. Mark $M=\{\max\{k:i_k=i\}:i\in S\}$. Under $R_a$ replace each marked draw by $\delta_{a_{i_k}}$. All other factors unchanged, evaluated on the realised history.
$$W_a(\omega)=\prod_{k\in M} f_{i_k}(a_{i_k}\mid x^{k-1}_{-i_k}),\qquad q_a=Q_\eta(X_S=a).$$

### Clm C3 — path factorisation
uses: @D2 @meaning.S1
For each start and schedule covering $S$, the conditional trace masses satisfy
$$0<W_a\le1,\qquad R_a(\omega)W_a(\omega)=\mathsf P(\omega)\mathbf1_{\{X_S=a\}}.$$
proof: Induct on the draw list. An unmarked draw contributes the same factor on both sides. A marked draw contributes $\mathbf1_{\{v_k=a_{i_k}\}}f_{i_k}(a_{i_k}\mid x^{k-1}_{-i_k})$. Its site is unchanged thereafter. Use @meaning.S1. The identity survives multiplication by any common start and schedule mass.
lean: Formal.lastState, Formal.untouched, Formal.pathFree, Formal.pathProposal, Formal.pathWeight, Formal.pathWeight_pos, Formal.pathWeight_le_one, Formal.last_draw_factor
lean-status: full

### Clm C4 — conditional readout
uses: @D1 @D2 @C1 @C3 @modes.D1 @modes.D2 @modes.C5 @modes.C13
$\forall S,a,\ \mathbb E_{R_a} W_a=q_a>0$. For any scalar endpoint score $z$,
$$u_S(a)=\mathbb E_{R_a}[W_a z]/q_a=\mathbb E_{\mathsf P}[z\mid X_S=a],\qquad S'\subseteq S\Rightarrow\mathbb E[u_S\mid X_{S'}]=u_{S'}.$$
proof: Sum @C3 against $1,z$ on the finite trace space. The complete sweep covers $S$ and $H_0$ includes the empty prefix with positive mass, hence positivity by @C1. Sum zero residuals over finer cells and subtract the coarse residual. With $z=g^\top(Z-\mu)$ obtain $g^\top U_S$ (@modes.D2), zero @modes.C13 residual, and both terms of @modes.C5 by separate queries.
lean: Formal.path_cell_sum, Formal.weighted_readout, Formal.corrected_cell, Formal.conditional_tower, Formal.draws, Formal.draws_sites, Formal.draws_sum, Formal.proposal_total, Formal.draws_readout, Formal.corrected_scan, Formal.scan_append, Formal.mixture_visit
lean-status: partial (Lean proves proposal normalisation, the weighted scan identity, composition, independent mixtures, the scalar cell identity and the tower law. Specialising to the permutation prefix and deriving positive cell mass from its empty case are on paper.)

### Def D3 — hidden free path
uses: @D2 @C4
signature: Given $a=X_S$ on a free trace, retain that trace and draw $m-1$ independent proposals $R_a$, $m\ge1$. Shuffle uniformly. Write $R=R_a,\ W=W_a,\ q=q_a,\ u=u_S(a)$, $W_i=W(\omega_i)$, $z_i=z(\omega_i)$. For a batch $\boldsymbol\omega$ define
$$d_m=\frac{\sum_i W_i z_i}{\sum_i W_i},\qquad r_m(\boldsymbol\omega)=R^{\otimes m}(\boldsymbol\omega)\frac{\sum_i W_i}{mq}.$$

### Clm C5 — shuffled batch moments
uses: @D3 @C3 @C4
The shuffled law is $r_m$. On its support $\Pr(i\text{ free}\mid\boldsymbol\omega,a)=W_i/\sum_j W_j$.
$$\mathbb E_{r_m}d_m=u,\qquad \mathbb E_{r_m}d_m^2\le\mathbb E_R[Wz^2]/q.$$
proof: Conditional on free index $i$, @C3 gives density $W_i/q$ relative to $R^{\otimes m}$. Average with weight $1/m$ and normalise. Multiply $d_m$ by $r_m$, cancel the sum of weights and sum each coordinate using @C4. Apply the same identity to $z^2$ after bounding $d_m^2$ by its weighted second moment.
lean: Formal.iidMass, Formal.iid_marginal, Formal.iid_sum, Formal.batchMean, Formal.batchMass, Formal.hidden_index, Formal.batch_posterior, Formal.batch_total, Formal.batch_expect, Formal.weighted_residual, Formal.batch_jensen, Formal.batch_second
lean-status: full

### Clm C6 — persistence bracket
uses: @D1 @D3 @C4 @C5 @modes.D1 @modes.D2 @modes.D3 @modes.C6
Take $z=g^\top Z,\ d=d_m,\ b=b(a,\xi)$ with $\xi$ finite and independent of the free and proposal traces. Under $a\sim Q_\eta|_S$ and @D3, set
$$V=\operatorname{Var}z,\quad M=\operatorname{Var}u,\quad L=V-\mathbb E(z-b)^2,\quad H=\operatorname{Var}d,$$
where $z$ outside the batch denotes its free score. Then
$$L\le M\le H\le V,\qquad H-L=\mathbb E(d-b)^2.$$
proof: Subtract $\mathbb Ez$ from all four scores. Given $(a,\xi)$, $z,d$ have the same conditional mean $u$ by @C4–@C5. Apply @modes.C6 to $z,b$ and to $d,b$ to obtain $M-L=\mathbb E(u-b)^2,\ H-M=\mathbb E(d-u)^2$ and the width. Integrate the second moment inequality of @C5 for $H\le V$.
lean: Formal.cell_energy, Formal.score_bracket
lean-status: full

### Clm C7 — finite batch error
uses: @D3 @C3 @C4 @C5 @C6
Fix $a$, $0<\ell\le\min W$, $f=W(z-u)$. For any batch law $r\le C R^{\otimes m}$,
$$\mathbb E_r(d_m-u)^2\le C\,\mathbb E_R f^2/(m\ell^2).$$
For $b$ the same ratio on an independent proposal batch of size $m$,
$$H-L\le\frac1m\sum_a q_a(1+1/q_a)\mathbb E_{R_a}[W_a^2(z-u_S(a))^2]/\ell_a^2.$$
proof: $\sum_i W_i\ge m\ell$. Under the product law $\mathbb E(\sum_i f_i)^2=m\mathbb E_R f^2$ since $\mathbb E_R f=0$ (@C4). Dominate the nonnegative loss. Use $C=1$ for $b$ and $C=1/q$ for @D3 by @C3. Add the two excesses in @C6 and average over the finite cells. For fixed inputs $\ell_a>0$ exists by finiteness. No uniform bound over input sizes.
lean: Formal.iid_cross_zero, Formal.iid_square, Formal.tilted_domination, Formal.weighted_mse_bound, Formal.averaged_width
lean-status: full

### Clm C8 — changing the context law
uses: @C2 @C4 @modes.D3 @modes.C6
Fix the same $z=g^\top Z\in[c,c+D]$ and $S$ under $Q,Q'$ with $\operatorname{TV}(Q,Q')\le\epsilon$. For $V=\operatorname{Var}_Q z$, $N=\mathbb E_Q(z-\mathbb E_Q[z\mid X_S])^2$ and primed analogues,
$$\max(|V-V'|,|N-N'|)\le D^2\epsilon.$$
For $V,V'>0$,
$$|R_Q-R_{Q'}|\le\min\{1,2D^2\epsilon/\max(V,V')\},\qquad R_Q=1-N/V.$$
proof: Conditional means minimise squared loss by @modes.C6. Choose versions in the score interval even on unsupported cells. Compare each minimiser under both laws. Loss in $[0,D^2]$ gives change at most $D^2\epsilon$ by summing positive and negative mass differences separately. Use the empty observation for $V$. If $V\ge V'$, multiply the ratio difference by $V$ and bound by $|N-N'|+(N'/V')|V-V'|$. Exchange laws otherwise. Apply @C2 to $Q_t,Q_*$.
lean: Formal.squared_loss_tv, Formal.residual_tv, Formal.persistence_tv
lean-status: full

### Clm C9 — independent outer pairs
uses: @C5 @C6 @modes.D3
Fix $g,S$ independently of evaluation, $V>0$. Use $n\ge1$ independent pairs of independent replicates of @C6. Assume $z,b$ in a known common interval of length $D>0$. Pair readings for $(V,L,H)$ are
$$v=(z-z')^2/2,\quad l=v-((z-b)^2+(z'-b')^2)/2,\quad h=(d-d')^2/2.$$
They are unbiased with range widths bounded by $r=(D^2/2,3D^2/2,D^2/2)$. For $0<\delta<1$, put $(V^\pm,L^\pm,H^\pm)=(\bar v,\bar l,\bar h)\pm r\sqrt{3/(4n\delta)}$ componentwise. With probability at least $1-\delta$,
$$M/V\in[\max(0,L^-)/V^+,\min(1,H^+/V^-)]\quad(V^->0).$$
Use $[0,1]$ if $V^-\le0$ or limits conflict.
proof: Expand independent squared differences. $d$ is a convex combination. $v,h\in[0,D^2/2],\ l\in[-D^2,D^2/2]$. For each reading $j$, the midpoint gives variance $\le r_j^2/4$. The centred sum has second moment $\le nr_j^2/4$. Its square exceeds or equals $3nr_j^2/(4\delta)$ with probability $\le\delta/3$. Union over the three readings, then divide @C6 with the respective opposite variance limits.
lean: Formal.pair_variance, Formal.midpoint_variance, Formal.iid_tail, Formal.reading_tail, Formal.three_tails, Formal.ratio_interval
lean-status: partial (Lean proves the pair identity, midpoint and tail bounds, union bound and ratio enclosure. The range calculations and substitution of the three readings and radii are on paper.)

### Clm C10 — ordered mode bounds
uses: @C6 @modes.D3 @modes.D4 @modes.C3 @modes.C4 @modes.S1
Take common vector predictors $\widehat Z_c$ and vector shuffled means $D_{m,c}$ at each reach. Set
$$B_-=\sum_c w_c[B-\mathbb E(Z-\widehat Z_c)(Z-\widehat Z_c)^\top],\qquad B_+=\sum_c w_c\operatorname{Cov}D_{m,c}.$$
$B_-\preceq A\preceq B_+\preceq B$. On $L=\operatorname{range} B$ let $\lambda_i^\pm$ be the descending eigenvalues of the two forms restricted to $L$ and whitened by $B|_L$. Then $\max(0,\lambda_i^-)\le\lambda_i\le\lambda_i^+$ for every $i\le\dim L$.
proof: Apply @C6 to every projection, average with @modes.D4 and substitute $g=B|_L^{-1/2}v$. For any symmetric form the $i$th eigenvalue equals the maximum over $i$-dimensional subspaces of the minimum unit quotient. Its first $i$ eigenvectors attain this value and every such subspace meets the span from $i$ onward (@modes.S1). Apply monotonicity and @modes.C3. Tied axes retain the ambiguity of @modes.C4.
lean: Formal.variationalValue, Formal.ordered_form_bound
lean-status: partial (Lean transfers pointwise inequalities to ordered values given the variational characterisation, including reach weights. Whitening, the covariance interpretation and the eigenbasis argument are on paper.)

### Obs O1 — exact binary traces
uses: @D1 @C2 @C3 @C4 @C5 @C6 @C7 @C8 @modes.C11
source: [[agent/log#2026-12-13 · decision · Conditioning the free chain|enumeration]], agent/check_conditioning.py
status: checked
Binary triples $(0,1,2)$ in receiver, near, far order. Models are @modes.C11, its variant $f_2(1\mid x)=(1+3x_1+x_0)/6$, and the conditionals of lexicographic masses $(1,3,7,5,4,8,2,6)/36$.
For $Q_*,Q_0$, every $(S,a)$, exact weighted endpoint mass agrees with direct restriction (54 cases). For $z=2X_1-1$, $m=1,\ldots,4$, 216 moment and rate checks. For each model and retained set, 12 comparisons in total check @C8 between the two laws, with @C2 checked for each model. At stationarity $\Pr(X_1=1\mid X_2=1)$ rounds to $(0.625,0.760360,0.5)$ versus $(0.625,0.625,0.533746)$ under unweighted proposals. In @modes.C11, $V=1,\ M=1/16,\ H=1/16+15/(16m)$ since the weights are constant and the conditional variance is $15/16$.

### Def D4 — resampling at retained draws
uses: @D2 @C3 @D3
signature: Fix observation $a$ and integer $m\ge1$. Factor $R_a=\prod_{j=1}^k K_j$ into successive history extensions, $k=|S|>0$. Block 1 includes the start and orders. Block $j$ ends at the $j$th marked draw in that history's time order, with the remaining suffix included in block $k$. $G_j$ is that mark's probability, $W_a=\prod_j G_j$. For $S=\varnothing$ use one block with $G_1=1$.
Ordinary batch law $\Psi$: draw $m$ first blocks independently. At each $j<k$, each child independently selects parent $i$ with probability $G_j^i/s_j$, $s_j=\sum_i G_j^i$, copies its entire prefix including orders, then independently extends by $K_{j+1}$. Return $B_m=\sum_i G_k^i z_i/s_k$.
Conditional batch: take a genuine free trace with $X_S=a$. Independently assign it uniform slots $I_1,\ldots,I_k$ in the blocks. Insert its actual blocks and fix its parent links $I_{j+1}\gets I_j$. All other children follow $\Psi$ including access to the inserted parent. Return the same terminal average $D_m$. Compute $b=B_m$ independently given $a$. No further multiplication by earlier weights. For $k=1$ this is @D3.

### Clm C11 — persistence after resampling
uses: @D3 @D4 @C3 @C4 @C6 @C9
Let $Y$ denote the entire batch including all parent indices, excluding the distinguished slots. Write $q=q_a$, $\widehat q=\prod_j(s_j/m)$. Then
$$\Pr(Y,I_k=i\mid a)=\Psi(Y)\frac{\widehat q}{q}\frac{G_k^i}{s_k},\qquad \mathbb E[D_m\mid a]=u_S(a),\qquad \mathbb E[D_m^2\mid a]\le\mathbb E[z^2\mid a].$$
proof: Given $Y,i$, tracing parents fixes the inserted lineage. Replace its ordinary probability $(\prod_j K_j)\prod_{j<k}(G_j^{I_j}/s_j)$ by $m^{-k}(\prod_j K_j G_j)/q$ using @C3–@C4. All other factors cancel. The ratio is $\widehat q G_k^i/(q s_k)$. Thus $D_m$ is the conditional expectation of the free score given $Y,a$. Apply total expectation and Jensen. With independent ordinary-batch randomness, @C6 applies to $d=D_m,b=B_m$. Both scores remain in the original range so @C9 applies to independent outer pairs. No independence of descendants, finite-batch rate or improvement over @D3 follows.

### Def D5 — edits of an observed history
uses: @D1 @D2 @C3 @C4 @modes.D3
signature: Draw a free trace $\omega_0\sim\mathsf P$, observe $a=X_S$. Its conditional law is $\pi_a=R_a W_a/q_a$ on the finite matching support. Fix $0\le\rho\le1$. Each step of $K_a$ uses fresh randomness and retains $a$.
- With probability $1-\rho$ choose uniformly a site in $J\setminus S$ (hold if empty). At its last draw $h$ propose a token from the original spot distribution at $x^{h-1}$. Keep the start, orders and every other realised token. Replay states with this substitution. Let $F_h$ be the product of free probabilities of all later realised draws, including marked ones, evaluated along the given history. Accept $\omega'$ with probability $\min(1,F_h(\omega')/F_h(\omega))$.
- With probability $\rho$ propose a fresh complete trace $\omega'\sim R_a$, including new start and orders. Accept with $\min(1,W_a(\omega')/W_a(\omega))$.
On rejection retain the current trace. Read $z_j=g^\top Z(X(\omega_j))$. For $Q_t$ each fresh start includes independent preliminary sweeps. For $Q_*$ the construction presumes an exact stationary start.

### Clm C12 — conditional invariance
uses: @D5 @C3 @C4 @meaning.S1
$K_a$ is reversible under $\pi_a$. Every $\omega_j\mid a\sim\pi_a$ from step zero. With $w_a^*=\max_{\operatorname{supp}R_a} W_a$,
$$K_a(x,y)\ge \rho\,q_a\,\pi_a(y)/w_a^*.$$
proof: For each local site the pre-draw history is unchanged in either direction. The two probabilities at $h$ cancel against the reverse and forward proposals. The remaining target ratio is the suffix ratio by @C3. For the complete proposal the ratio is $W_a(y)/W_a(x)$. In each branch accepted flow is the minimum of the two proposed flows, hence symmetric. For the complete branch acceptance is at least $W_a(y)/w_a^*$, including self proposals. Apply @C4. Positivity by @meaning.S1.

### Clm C13 — persistence from local score changes
uses: @D5 @C12 @C4 @modes.D3 @modes.C1
Fix $V=\operatorname{Var}z_0>0$, $u(a)=\mathbb E[z_0\mid a]$, $f_a=z-u(a)$, $N=\sum_a q_a\|f_a\|_{\pi_a}^2=V(1-R)$ with squared norm $\mathbb E_{\pi_a}f_a^2$. For $k\ge1$ put
$$D_k=\tfrac12\mathbb E(z_{2k}-z_0)^2,\quad U_k=1-D_k/V.$$
Then $N-D_k=\sum_a q_a\|K_a^k f_a\|_{\pi_a}^2$, hence $1\ge U_k\ge U_{k+1}\ge R$. For $0<\beta\le\rho\min_a q_a/w_a^*$,
$$\max\{0,1-D_k/[V(1-(1-\beta)^{2k})]\}\le R\le U_k,\qquad U_k-R\le(1-R)(1-\beta)^{2k}.$$
proof: @modes.C1 gives the variance split. Expand the square given $a$. By @C12 the two squared terms average to $\|f_a\|^2$ and the cross moment is $\langle f_a,K_a^{2k} f_a\rangle=\|K_a^k f_a\|^2$. Jensen and invariance give contraction. By @C12 write $K_a=\beta\mathbf1\pi_a^\top+(1-\beta)T_a$ with $T_a$ stochastic and invariant for $\beta<1$. On centred functions the first term vanishes. Iterate contraction of $T_a$ and rearrange. For $\beta=1$ the remainder vanishes immediately. Thus $\rho>0$ gives exact recovery in the limit. The inequalities concern population moments. A sample ratio needs separate uncertainty control.

### Clm C14 — fixed orders can retain unwanted information
uses: @D5 @C12 @C13 @modes.C11
For @modes.C11 at stationarity with $z=B'$, $S=\{2\}$ and $\rho=0$, $U_k-R\ge1/96$ for every $k$.
proof: Let $E$ be the event that the prefix is empty and site 2 precedes site 1 in the full sweep. Each far sign is fair for every order, so $\Pr(E\mid a)=1/6$. On $E$, $\mathbb E[B'\mid a,E]=a/2$ whereas $u(a)=a/4$ by @modes.C11. The local move preserves $E$ and @C12 preserves the conditional distribution there. Jensen on $E$ gives $\|K_a^k f_a\|^2\ge(1/6)(1/4)^2$. Apply @C13 with $V=1$.

### Obs O2 — exact trace edits
uses: @O1 @D5 @C12 @C13
source: [[agent/log#2026-12-13 · decision · Local score differences|trace enumeration]], agent/check_local.py
status: checked
Use @O1 model order, $Q_0$, $S=\{2\}$, $z=2X_1-1$. Exact rational enumeration checks local detailed balance, proposal normalisation, the variance identity, monotonicity and contraction at $k=1,2,3$ for $\rho=0,1/4$. Rounded $R=(.062500,.267463,.018977)$. At lag six $U_3=(.288966,.373779,.197408)$ for local edits alone and $(.102806,.300431,.068890)$ for the mixture.
