# meaning — formal
Target: @D11, @C5, @C6, @C7, @C9, @C10

### Def D1 — sentence and positions
signature: $x=(x_k)_{k\in P}\in V^{P}$, $P=\{1-p,\ldots,n-p\}$
$V$ is the model's vocabulary without special tokens; $n$ is the number of tokens between [CLS] and [SEP]; positions are offsets from the receiver, which sits at offset $0$ (absolute position $p$); $w=x_0$ is the observed receiver. For $A\subseteq P$, $x_A$ is the restriction of $x$ to $A$, and $x_{-k}=x_{P\setminus\{k\}}$.

### Def D2 — single-site conditional
uses: @D1
signature: $f_k(\cdot\mid x_{-k};\theta)$ on $V$, $k\in P$
The output softmax of the model $\theta$ at position $k$ when position $k$ alone holds the mask token and every other position holds $x_{-k}$, renormalised over $V$. $F=\{f_k\}_{k\in P}$.

### Std S1 — positivity
uses: @D2
source: softmax with finite logits
$f_k(v\mid x_{-k})>0$ for every $v\in V$, $k\in P$, $x$.

### Lit L2 — several masks
source: Torroba Hennigen & Kim (2023)
status: V
Masking several positions at once yields a product of per-position outputs, which treats the masked tokens as conditionally independent given the rest.

### Def D3 — compatibility
uses: @D2
$F$ is compatible if a joint law $p$ on $V^P$ has $p(x_k\mid x_{-k})=f_k(x_k\mid x_{-k})$ for all $k$ and $x$.

### Lit L3 — two-variable compatibility test
source: Arnold & Press (1989), Thms 3.1, 4.1
status: V
Positive $f(x\mid y)$ and $g(y\mid x)$ on a finite product come from one joint iff $\log f(x\mid y)-\log g(y\mid x)=u(x)+v(y)$ for some $u,v$.

### Lit L4 — masked models are inconsistent
uses: @L3
source: Young et al. (2024), §2, §5
status: V
Distributions for the same target under different mask patterns disagree; RoBERTa's bigram conditionals violate the test of @L3 by a log-probability difference of about 0.84.

### Obs O1 — BERT-base violates the test
uses: @L3 @D2
source: experiment chord_order; recomputed from its stored artefacts by [[chord_reach.formal|chord_reach]] (prediction P9, reproduced within 0.02)
status: checked
For BERT-base, on pairs of positions with all others fixed, the residual of the @L3 test relative to the pairwise interaction is about 0.97 overall, 0.81 at distance 1 and 1.13 at distance 8.

### Clm C2 — no joint
uses: @D3 @O1 @L4
$F$ is not compatible for BERT-base.
proof: if $F$ is compatible with a joint $p$, then for every pair $i\ne k$ and fixed rest $z$, $\log f_i(a\mid b,z)-\log f_k(b\mid a,z)=u(a)+w(b)$ with $u(a)=\log\sum_{b'}p(a,b',z)$ and $w(b)=-\log\sum_{a'}p(a',b,z)$ (the necessary direction of the Arnold–Press test, proven here). @O1 measures residuals from this form of the size of the interaction itself, so no such $p$ exists. @L4 reports the same for RoBERTa.
lean: Formal.compatible_pair_identity, Formal.not_compatible_of_violation
lean-status: full

### Def D4 — Dobrushin influence
uses: @D2
signature: $C_{ik}=\max\ \tfrac12\|f_k(\cdot\mid x_i,z)-f_k(\cdot\mid x_i',z)\|_1$, maximum over $x_i,x_i'\in V$ and $z\in V^{P\setminus\{i,k\}}$
Weak-coupling condition: $\max_k\sum_{i\ne k}C_{ik}<1$.

### Def D5 — plausible-swap influence
uses: @D2
signature: $\hat C_{ik}(x)=\tfrac12\|f_k(\cdot\mid x_{-k})-f_k(\cdot\mid x^{(i)}_{-k})\|_1$
$x^{(i)}$ is $x$ with $x_i$ replaced by $\arg\max_{v\ne x_i}f_i(v\mid x_{-i})$.

### Obs O2 — strong coupling at real sentences
uses: @D5
source: experiment influence_profile; recomputed from its stored artefacts by [[chord_reach.formal|chord_reach]] (prediction P9, reproduced within 0.02)
status: checked
(a) With the swap of @D5, $\sum_{i\ne k}\hat C_{ik}(x)\ge1$ at 74% of positions, median 1.94. (b) With rank-based top-K swaps (which include punctuation and word-piece swaps), the adjacent median change is 0.91 in total variation, the profile over distance fits $|i-k|^{-b}$ with $b=0.97$ ($R^2$ 0.99), and about 30% of a position's summed influence comes from distance greater than 5. The exponent for the swap of @D5 was not extracted.

### Lit L5 — weak coupling: fast mixing
uses: @D4
source: Pedersen (2007), Thm 2
status: V
Under the weak-coupling condition, a fixed-order single-site scan forgets its start within $O(\log n)$ sweeps.

### Lit L6 — weak coupling: decay of correlations
uses: @D4
source: Föllmer (1982)
status: V
Under the weak-coupling condition, covariances decay along chains of positions at a rate set by sums of products of influences.

### Clm C3 — the weak-coupling guarantees do not apply
uses: @D4 @D5 @O2 @L5 @L6
The weak-coupling condition fails for BERT-base, so @L5 and @L6 give nothing.
proof: $\hat C_{ik}(x)\le C_{ik}$, because the maximum in @D4 ranges over all pairs and contexts, including $(x_i,x^{(i)}_i,x_{-\{i,k\}})$. By @O2(a), $\sum_{i\ne k}C_{ik}\ge1$ for most $k$; one such position already violates the condition.
lean: Formal.not_weakCoupling
lean-status: full

### Def D6 — chord chain
uses: @D1 @D2
signature: for $S\subseteq P\setminus\{0\}$: free set $\Phi_S=P\setminus S$ (receiver included); chain $X(t)\in V^{\Phi_S}$ with $x_S$ held fixed
Each sweep visits $\Phi_S$ in a uniformly random order, drawn independently for each sweep; at a visit to $k$, $X_k$ is redrawn from $f_k(\cdot\mid x_S,X_{\Phi_S\setminus\{k\}})$. As kernels on full sentences: $K_S$ is one sweep, and $K^{\mathrm{pre}}_S$ is the part of a sweep before the receiver's visit, averaged over orders. Both are nonnegative, sum to one and leave the positions in $S$ unchanged.
lean: Formal.Rule, Formal.Rule.Valid, Formal.Rule.Nonneg
lean-status: partial (Lean takes $K_S$ and $K^{\mathrm{pre}}_S$ as inputs with exactly the properties of the last sentence; the sweep construction is not formalised)

### Obs O3 — chains stay in distinct fillings
uses: @D6 @D5
source: experiment chord_order; recomputed from its stored artefacts by [[chord_reach.formal|chord_reach]] (prediction P9, reproduced within 0.02)
status: checked
Under an earlier rule (chains started at the observed sentence; punctuation and word pieces held fixed), chains leave the observed sentence within about 50–100 sweeps and settle into distinct coherent sentences, with spread across independent chains far larger than drift within a chain; the spread correlates with summed swap influence (rank correlation about 0.55–0.6).

### Def D7 — start
uses: @D6
signature: $\mu_0=\bigotimes_{k\in\Phi_S}\mathrm{Unif}(V)$, with $x_S$ at the clipped positions
lean: Formal.start
lean-status: full

### Def D8 — readout
uses: @D6 @D7
signature: $g_t(x;S,x_S)=\mathbb E\,f_0\big(x\mid x_S,X_{\Phi_S\setminus\{0\}}(\tau_t)\big)$, $t\ge1$
$\tau_t$ is the moment of the receiver's visit in sweep $t$; the expectation is over chains of @D6 started from @D7. Equivalently $g_{t+1}=\sum_y(\mu_0K_S^{t}K^{\mathrm{pre}}_S)(y)\,f_0(\cdot\mid y_{-0})$.
lean: Formal.readout
lean-status: full

### Asm A1 — plateau
uses: @D8 @D13 @D18
regime: $|\Phi_S|\le15$; not expected for $S=\varnothing$
For each clipped set $S$ used, with $K$ the candidate set of its class, there is a window $W=\{T_1,\ldots,T_2\}$ with $T_2\le T_{\max}$ and $T_2-T_1\ge w_{\min}$ such that $\|\pi_Kg_t-\pi_Kg_{t'}\|_{TV}\le\delta$ for all $t,t'\in W$; on such windows the choice of $W$ changes $\pi_K\rho_S$ by at most $\delta$. $T_{\max}$, $w_{\min}$ and $\delta$ are set by the experiment.

### Def D9 — chord distribution
uses: @D8
signature: $\rho_S(x;\,S,x_S,n,p,\text{rule},\mu_0,W)=\frac1{|W|}\sum_{t\in W}g_t(x)$, $W$ a nonempty set of sweeps
Defined for every nonempty $W$. $\rho_{\text{all}}=\rho_{P\setminus\{0\}}$ and $\rho_\varnothing$ ($S=\varnothing$).
lean: Formal.chord
lean-status: full

### Clm C5 — inputs and endpoints of the chord
uses: @D9 @D8 @D7 @D6 @D2
(i) $\rho_S$ depends on $x$ only through $x_S$ (besides $n$, $p$); in particular $w=x_0$ enters no $\rho_S$, and $\rho_\varnothing$ does not depend on the sentence. (ii) If $V\ne\varnothing$ and the kernels of @D6 sum to one and keep $S$, then $\rho_{\text{all}}=f_0(\cdot\mid x_{-0})$ for every nonempty $W$. (iii) If moreover the kernels are nonnegative, then $\rho_S(x)>0$ for every $x\in V$, every $S$ and every nonempty $W$, so $\log\rho_S$ and $I_S$ are finite.
proof: (i) @D7 depends on $x$ only through $x_S$, and the kernels of @D6 take only chain states; induction over sweeps. (ii) the chain's law stays on sentences agreeing with $x$ off the receiver and keeps total mass one; $f_0$ does not depend on the receiver's own value. (iii) the chain's law stays nonnegative with mass one, so each readout averages $f_0(x\mid\cdot)>0$ (softmax values, @D2) against a probability law; the chord averages positive readouts over a nonempty window.
lean: Formal.chord_congr, Formal.chord_indep_receiver, Formal.prior_indep, Formal.chord_all, Formal.chord_pos
lean-status: full

### Def D10 — log-update
uses: @D9 @D17
signature: $I_S(x;\nu)=\log\rho_S(x)-\log\nu(x)$, with $\nu$ a prior: a positive law on $V$ fixed without reference to the sentence; $I=I_{P\setminus\{0\}}$
Two priors are defined: the chain prior $\nu=\rho_\varnothing$, and the corpus prior $\nu_\omega$ of @D17.
lean: Formal.logUpdate, Formal.total
lean-status: full

### Def D11 — meaning and form at reach c
uses: @D10
signature: $F_c=\{k\in P:|k|\ge c\}$, $c\ge1$; meaning $m_c=I_{F_c}$; form $\mathrm{form}_c=I-m_c$, both with the same prior $\nu$
lean: Formal.far, Formal.meaning, Formal.form
lean-status: full

### Clm C6 — split and endpoints
uses: @D11 @D10 @D9
$I=m_c+\mathrm{form}_c$; $m_1=I$; $m_c=0$ when $F_c=\varnothing$ and $\nu=\rho_\varnothing$.
proof: the first is the definition @D11. $F_1=P\setminus\{0\}$, so $m_1=I$. When $F_c=\varnothing$, $\rho_{F_c}$ is $\rho_\varnothing$ by @D9, so $I_{F_c}=\log\rho_\varnothing-\log\nu=0$.
lean: Formal.split, Formal.meaning_one, Formal.meaning_empty
lean-status: full

### Std S3 — Gibbs sampling in a joint
source: Gibbs sampler (standard)
If $f_k=p(\cdot\mid x_{-k})$ for a joint $p$, each single-site redraw leaves $p(x_{\Phi_S}\mid x_S)$ invariant.

### Clm C7 — reading in a joint
uses: @S3 @D3 @D9 @D10 @D11 @C14
If $F$ is compatible with $p$, and on the windows of @D9 the chain states (at every visit) have law $p(x_{\Phi_S}\mid x_S)$, then $\rho_S(x)=p(x_0=x\mid x_S)$. If moreover $\nu=p(x_0=\cdot)$, which holds for the chain prior (the case $S=\varnothing$) and for the corpus prior with $\omega=p$ (@C14), then $I_S(x)=\log p(x_0=x\mid x_S)-\log p(x_0=x)$, and $I=m_c+\mathrm{form}_c$ is the pointwise chain rule $\log\frac{p(x\mid x_{-0})}{p(x)}=\log\frac{p(x\mid x_{F_c})}{p(x)}+\log\frac{p(x\mid x_{-0})}{p(x\mid x_{F_c})}$.
proof: averaging $p(x_0\mid x_S,X_{\Phi_S\setminus\{0\}})$ over $p(x_{\Phi_S}\mid x_S)$ gives $p(x_0\mid x_S)$; @S3 keeps the law at every visit. Needs $0\notin S$, $V\ne\varnothing$ and a nonempty window. For the prior: the case $S=\varnothing$ gives $\rho_\varnothing=p(x_0=\cdot)$; @C14 gives it for $\nu_p$.
lean: Formal.chord_joint
lean-status: partial (Lean proves $\rho_S=p(x_0\mid x_S)$; the two log identities follow by subtraction on paper)

### Std S4 — total variation
source: Levin, Peres & Wilmer, Markov Chains and Mixing Times, ch. 4
$\|\mu-\nu\|_{TV}=\max_{A}|\mu(A)-\nu(A)|$ for laws on a finite set.

### Def D12 — reconstruction summary
uses: @D9 @D10 @D11 @D13 @D18 @S4 @S11
signature: $\Delta_c=\|\pi_K\rho_{F_c}-\pi_K\nu\|_{TV}$
By @S11, $\Delta_c\le\|\rho_{F_c}-\nu\|_{TV}$.

### Lit L8 — reconstruction
source: Dembo & Montanari (2009), Def. 5.1, eq. 5.2
status: V
For a random field with root $\o$: $\Delta(t;x)=\|\mu_{\o\mid\bar B(t)}(\cdot\mid x_{\bar B(t)})-\mu_\o\|_{TV}$; reconstruction is solvable if $\mathbb E\,\Delta(t;X)$ stays above some $\varepsilon>0$ for every $t$.

### Lit L9 — what does not imply reconstruction
source: Dembo & Montanari (2009), §5.1
status: V
Failure of uniform decay does not imply reconstruction; slow mixing does not imply reconstruction.

### Lit L10 — trees and chains
source: Dembo & Montanari (2009), §5.1
status: V
For the zero-field Ising model on a tree $T$, reconstruction holds iff $\mathrm{br}(T)\tanh^2\beta>1$; on a tree the root's conditional given generation $t$ satisfies a recursion.

### Clm C8 — coupling and mixing do not decide reach
uses: @L9 @D12 @O2 @O3
The strong coupling of @O2 and the slow mixing of @O3 imply no lower bound on $\Delta_c$.
proof: @L9.

### Def D13 — receiver class
uses: @D11
signature: class $\mathcal S$ of (sentence, receiver) pairs with a common candidate set $K\subseteq V$
For $s\in\mathcal S$ and a fixed prior, $m^{(s)}_c$ denotes meaning at reach $c$ restricted to $K$, a vector in $\mathbb R^K$.

### Def D14 — small-effect set
uses: @D13
signature: $R_\kappa=\{(s,c):\max_{x\in K}|m^{(s)}_c(x)|\le\kappa\}$, $0<\kappa\le1/2$

### Def D15 — pseudo-log-likelihood
uses: @D2
signature: $\ell(x)=\frac1n\sum_{k\in P}\log f_k(x_k\mid x_{-k})$

### Asm A2 — coherence
uses: @D15 @D8 @A1
regime: the windows $W$ of @A1
For each $S$ used, the mean of $\ell$ over chain states $(x_S,X(\tau_t))$, $t\in W$, is at least the 5% quantile of $\ell$ over real sentences of length $n$.

### Asm A3 — fixed functions
uses: @D13 @D14
regime: pairs $(s,c)\in R_\kappa$
For the class $\mathcal S$ there are $m\ge1$, functions $\phi_1,\ldots,\phi_m:K\to\mathbb R$, non-increasing $r_i:\mathbb N\to\mathbb R$, and constants $B,\eta\ge0$ such that for every $(s,c)\in R_\kappa$: $m^{(s)}_c=\sum_{i}a_i(s,c)\,\phi_i+b(s,c)\,\mathbf 1+e(s,c)$ with $|a_i(s,c)|\le B\,r_i(c)$ and $\max_{x\in K}|e(s,c)(x)|\le\eta$.

### Def D16 — live set and live span
uses: @A3
signature: $L_\varepsilon(c)=\{i:B\,r_i(c)>\varepsilon\}$, $d_\varepsilon(c)=|L_\varepsilon(c)|$, live span $V_c=\mathrm{span}\{\mathbf 1,\phi_i:i\in L_\varepsilon(c)\}\subseteq\mathbb R^K$, $\varepsilon>0$
A distinction at reach $c$ is a direction in $V_c$.
lean: Formal.live, Formal.liveSpan
lean-status: full

### Clm C9 — meaning lives on the live functions; the rest of the update is form
uses: @A3 @D16 @D11 @D14
For $(s,c)\in R_\kappa$, with $V_c$ from @D16 and $\beta=\eta+\varepsilon\sum_{i\notin L_\varepsilon(c)}\max_K|\phi_i|$: (i) $\min_{u\in V_c}\max_K|m_c-u|\le\beta$; (ii) $L_\varepsilon(c')\subseteq L_\varepsilon(c)$ for $c'\ge c$; (iii) $\min_{u\in V_c}\max_K|\mathrm{form}_c-(I-u)|\le\beta$: modulo $V_c$, form equals the whole update $I$, up to $\beta$.
proof: (i) take $u=\sum_{i\in L_\varepsilon(c)}a_i\phi_i+b\mathbf 1$; the remainder is $e+\sum_{i\notin L_\varepsilon(c)}a_i\phi_i$, with $|a_i|\le Br_i(c)\le\varepsilon$ off the live set. (ii) $r_i$ is non-increasing and $B\ge0$. (iii) $\mathrm{form}_c=I-m_c$ (@D11), and $m_c$ is within $\beta$ of $u$. Needs only $\varepsilon\ge0$, $B\ge0$, non-increasing $r_i$ and bounds $M_i\ge\max_K|\phi_i|$.
lean: Formal.near_liveSpan, Formal.live_antitone, Formal.form_mod_liveSpan
lean-status: full

### Clm C10 — the live spans are nested and small
uses: @A3 @D16 @C9
For $c\le c'$: $V_{c'}\subseteq V_c$, and $\dim V_c\le d_\varepsilon(c)+1$. Hence, for a grid $c_1<\ldots<c_J$ of pairs in $R_\kappa$, every column $m_{c_j}$ lies within $\beta_j$ (@C9) of $V_{c_1}$, a space of dimension at most $d_\varepsilon(c_1)+1$.
proof: @C9(ii) gives $L_\varepsilon(c')\subseteq L_\varepsilon(c)$, so the spanning family of $V_{c'}$ lies in $V_c$; $V_c$ is spanned by $d_\varepsilon(c)+1$ vectors; the last sentence combines both with @C9(i).
lean: Formal.liveSpan_mono, Formal.finrank_liveSpan_le
lean-status: partial (Lean proves nesting and the dimension bound; the last sentence, combining them with @C9(i), is on paper)

### Std S6 — spectral decomposition of a reversible kernel
source: reversible finite Markov chains (standard)
A kernel $P$ on $V$ reversible for $\pi$ has real eigenvalues $1=\lambda_1\ge|\lambda_2|\ge\ldots$, with $|\lambda_2|<1$ for an ergodic chain, and eigenfunctions $\phi_i$ orthonormal in $L^2(\pi)$, $\phi_1=\mathbf 1$, with $P^c(a,x)=\pi(x)\sum_i\lambda_i^c\phi_i(a)\phi_i(x)$.

### Std S9 — Markov property
source: Markov chains (standard)
In a stationary Markov chain along positions with $c$-step kernel $P^c$, the conditional of $x_0$ given the words at distance at least $c$ is $\propto P^c(a,x_0)P^c(x_0,b)$, where $a,b$ are the words at offsets $-c$ and $c$.

### Std S10 — conditional independence in a tree model
source: directed graphical models (standard)
In a tree-generated model, given a node $y$, the leaves of $y$'s subtree are independent of all other leaves, and a leaf at depth $h$ below $y$ has law $P^h(y,\cdot)$.

### Std S7 — Bayes
source: elementary probability
In any joint law: $\log p(x_0\mid x_j,z)-\log p(x_0\mid z)=\log p(x_j\mid x_0,z)-\log p(x_j\mid z)$.

### Std S8 — two logarithm inequalities
source: standard (Mathlib: Real.log_le_sub_one_of_pos, Real.one_sub_inv_le_log_of_pos)
For $y>0$: $\log y\le y-1$ and $1-1/y\le\log y$.

### Clm LB — the logarithm bound
uses: @S8
For real $u$ with $|u|\le1/2$: $|\log(1+u)-u|\le2u^2$. More precisely, for $u>-1$: $0\le u-\log(1+u)\le u^2/(1+u)$.
proof: @S8 at $y=1+u$; then $1+u\ge1/2$.
lean: Formal.log_one_add_bounds, Formal.abs_log_one_add_sub_le
lean-status: full

### Def R1 — Markov reference model
uses: @D1 @S6
signature: joint $p$ on $V^P$: a stationary Markov chain along positions with kernel $P$ reversible for $\pi$, eigenpairs $(\lambda_i,\phi_i)$ of @S6; $f_k=p(\cdot\mid x_{-k})$

### Clm M1 — reach in the Markov model
uses: @R1 @S6 @S9 @C7 @D11 @LB
Under the hypotheses of @C7, with $\nu=p(x_0=\cdot)$, if positions $-c$ and $c$ exist, with $a=x_{-c}$, $b=x_c$ and $u_a=\sum_{i\ge2}\lambda_i^c\phi_i(a)\phi_i$, $u_b$ likewise: $\rho_{F_c}=\pi(1+u_a)(1+u_b)/Z$; and if $\max|u_a|,\max|u_b|\le1/2$, $m_c=u_a+u_b-\log Z+R$ with $|R|\le2(u_a^2+u_b^2)$.
proof: by @C7, $\rho_{F_c}=p(x_0\mid x_{F_c})$, which by @S9 is proportional to $P^c(a,x)P^c(x,b)$; expand both by @S6, using reversibility for $P^c(x,b)$; the marginal $p(x_0=\cdot)$, hence $\nu$, is $\pi$; @LB for each factor.
lean: Formal.markov_reach
lean-status: full

### Clm M2 — the Markov model satisfies A3
uses: @M1 @A3 @R1 @S6
Under the hypotheses of @M1, on pairs where $\max|u_a|,\max|u_b|\le1/2$, the representation of @A3 holds with $\phi_i|_K$ ($i\ge2$), $a_i=\lambda_i^c(\phi_i(a)+\phi_i(b))$, $r_i(c)=|\lambda_i|^c$, $B=2\max_{i,v}|\phi_i(v)|$, $\eta=2\sup(u_a^2+u_b^2)$.
proof: read off @M1; $|\lambda_i|\le1$ (@S6) makes the rates non-increasing.
lean: Formal.markov_represents
lean-status: full

### Def R2 — hidden-tree reference model
uses: @D1 @S6
signature: a rooted tree of hidden nodes whose leaves are the positions, drawn independently of node values; root $\sim\pi$; each node's children generated jointly or one by one, each child on its own following the same kernel $P$ (reversible for $\pi$) from its parent; words are the leaf values

### Clm T1 — reach in the hidden tree
uses: @R2 @S6 @S10 @C7 @D11 @LB
Under the hypotheses of @C7, with $\nu=p(x_0=\cdot)$, let $y$ be the highest ancestor of the receiver whose leaves all lie at distance below $c$, $h_c$ its height, and suppose $F_c\ne\varnothing$. Then $\rho_{F_c}=\pi(1+u)$ with $u=\sum_{i\ge2}\lambda_i^{h_c}\mu_i\phi_i$, $\mu_i=\mathbb E[\phi_i(y)\mid x_{F_c}]$; and if $\max|u|\le1/2$, $m_c=u+R$ with $|R|\le2u^2$.
proof: every node has law $\pi$, so $\nu=p(x_0=\cdot)=\pi$; by @S10, given $y$ the receiver is independent of all leaves outside $y$'s subtree, which include $F_c$; so $p(x_0\mid x_{F_c})=\sum_y p(y\mid x_{F_c})P^{h_c}(y,x_0)$; expand by @S6; $\sum\pi\phi_i=0$ keeps the expression normalised; @LB for the logarithm.
lean: Formal.tree_mix, Formal.tree_reach
lean-status: full

### Clm T2 — power-law rates
uses: @T1 @R2
In a complete $q$-ary tree, $\log_q c-1<h_c\le\log_q(2c-1)$, hence, for $0<|\lambda_i|<1$, $(2c-1)^{-\alpha_i}\le|\lambda_i|^{h_c}<c^{-\alpha_i}/|\lambda_i|$ with $\alpha_i=\log_q(1/|\lambda_i|)$.
proof: the ancestor at height $h$ covers $q^h$ consecutive leaves containing $0$; if $q^h\le c$ they all lie at distance below $c$ whatever the alignment, so $h_c\ge\lfloor\log_q c\rfloor$; lying within the $2c-1$ positions at distance below $c$ requires $q^{h}\le2c-1$; then compare powers.
lean: Formal.blockWithin_of_le, Formal.le_of_blockWithin, Formal.tree_height_bounds, Formal.tree_rate_bounds
lean-status: full

### Clm T3 — the hidden tree satisfies A3
uses: @T1 @T2 @A3 @S6
Under the hypotheses of @T1, in a complete $q$-ary tree, on pairs where $\max|u|\le1/2$, the representation of @A3 holds with $\phi_i|_K$ for the $i\ge2$ with $\lambda_i\ne0$, $a_i=\lambda_i^{h_c}\mu_i$, $r_i(c)=c^{-\alpha_i}/|\lambda_i|$ with $\alpha_i=\log_q(1/|\lambda_i|)$, $B=\max_{i,v}|\phi_i(v)|$, $\eta=2\sup u^2$, $b=0$.
proof: @T1 with $|\mu_i|\le\max|\phi_i|$ (the ancestor law is nonnegative and sums to one); terms with $\lambda_i=0$ vanish. By @S6, $|\lambda_i|\le1$, so $\alpha_i\ge0$ and $r_i$ is non-increasing; $|\lambda_i|^{h_c}\le r_i(c)$ by @T2 when $|\lambda_i|<1$, and both sides equal 1 when $|\lambda_i|=1$.
lean: Formal.tree_represents
lean-status: partial (Lean proves it for any non-increasing rates with $|\lambda_i|^{h_c}\le r_i(c)$; that the stated $r_i$ qualify follows from @T2 on paper)

### Clm T4 — random trees and emissions
uses: @T1
If the tree is random and unobserved, $\rho_{F_c}=\pi\big(1+\sum_i\mathbb E_T[\lambda_i^{h_c(T)}\mu_i(T)\mid x_{F_c}]\,\phi_i\big)$, with the same $\phi_i$. If each leaf emits its word through a channel, $\phi_i$ is replaced by $\psi_i(x)=\mathbb E[\phi_i(\text{leaf})\mid\text{word }x]$, the same at every reach.
proof: condition on the tree and average @T1; for emissions, sum @T1 against the emission channel.
lean: Formal.tree_random, Formal.emission
lean-status: full

### Lit L11 — hierarchical models give power laws
source: Lin & Tegmark (2017), §III
status: V
In a hierarchical generative model with branching $q$, the mutual information between symbols at distance $\tau$ decays as a power law in $\tau$; Markov chains and hidden Markov models give exponential decay; in natural text, mutual information between characters decays as a power law.

### Clm C11 — receiving and sending in a joint
uses: @S7 @C7 @D9
Under the hypotheses of @C7: $\log\rho_{\text{all}}(x)-\log\rho_{P\setminus\{0,j\}}(x)=\log p(x_j\mid x_0=x,x_{-\{0,j\}})-\log p(x_j\mid x_{-\{0,j\}})$.
proof: @C7 gives both chord distributions as conditionals of $p$; apply @S7 with $z=x_{-\{0,j\}}$.
lean: Formal.receive_eq_send
lean-status: partial (Lean proves the identity between conditionals of $p$; identifying them with the chord distributions via @C7 is on paper)

### Def D17 — corpus prior
uses: @D2
signature: $\nu_\omega(v)=\sum_{y\in V^P}\omega(y)\,f_0(v\mid y_{-0})$, with $\omega$ a law on $V^P$ fixed without reference to the sentence studied (in practice, the empirical law of a sample of real sentences of length $n$)
lean: Formal.corpusPrior
lean-status: full

### Clm C12 — what the prior changes
uses: @D10 @D11
For priors $\nu,\nu'$ and all $c,c'$: $m_c(\nu')=m_c(\nu)+\log\nu-\log\nu'$; $\mathrm{form}_c(\nu')=\mathrm{form}_c(\nu)$; $m_c(\nu')-m_{c'}(\nu')=m_c(\nu)-m_{c'}(\nu)$.
proof: by @D10 the prior enters every $I_S$ as the same term $-\log\nu$; by @D11 it cancels in $\mathrm{form}_c=I-m_c$ and in differences of meaning across reach.
lean: Formal.meaning_swap, Formal.form_swap, Formal.meaning_sub_swap
lean-status: full

### Clm C13 — the corpus prior is a prior
uses: @D2 @D17
$\nu_\omega(v)>0$ for every $v\in V$, and $\sum_{v}\nu_\omega(v)=1$.
proof: each $f_0(\cdot\mid y_{-0})$ is a softmax (@D2), so positive and summing to one; $\omega\ge0$ has mass one, so some $\omega(y)>0$.
lean: Formal.corpusPrior_pos, Formal.corpusPrior_sum
lean-status: full

### Clm C14 — the corpus prior in a joint
uses: @D3 @D17
If $F$ is compatible with $p$ (@D3) and $\omega=p$, then $\nu_\omega(v)=p(x_0=v)$.
proof: $\sum_y p(y)\,p(x_0=v\mid y_{-0})=\sum_{y_{-0}}p(y_{-0})\,p(x_0=v\mid y_{-0})=p(x_0=v)$.
lean: Formal.corpusPrior_joint
lean-status: full

### Clm C15 — distinctions under a change of prior
uses: @A3 @C12 @D14 @D16
Let @A3 hold with prior $\nu$ and data $(\phi_i,r_i,B,\eta)$, $B>0$, and let $\delta=(\log\nu-\log\nu')|_K$. Then (i) with prior $\nu'$, on the same pairs, the representation of @A3 holds with the functions $\phi_1,\ldots,\phi_m,\delta/B$, rates $r_1,\ldots,r_m$ and $r_{m+1}\equiv1$, and the same $B,\eta$; (ii) for $\varepsilon<B$ the added function is live at every reach, so every live span gains at most the direction $\delta$, and none when $\delta$ is constant on $K$; (iii) $R_\kappa(\nu)\subseteq R_{\kappa+\max_K|\delta|}(\nu')$.
proof: (i) by @C12, $m_c(\nu')=\sum_ia_i\phi_i+B\cdot\delta/B+b\mathbf 1+e$, and $|B|\le B\cdot1$. (ii) $B\,r_{m+1}=B>\varepsilon$ (@D16); the live span with prior $\nu'$ is the one with prior $\nu$ plus $\delta$, and $\delta\in\mathrm{span}\{\mathbf 1\}$ when it is constant. (iii) $\max_K|m_c(\nu')|\le\max_K|m_c(\nu)|+\max_K|\delta|$ (@D14).
lean: Formal.represents_extend
lean-status: partial (Lean proves (i); (ii) and (iii) are on paper)

### Def D18 — candidate coarsening
uses: @D13
signature: for a law $q$ on $V$ and the candidate set $K$, $\pi_Kq$ is the law on $K\cup\{\ast\}$ with $(\pi_Kq)(x)=q(x)$ for $x\in K$ and $(\pi_Kq)(\ast)=\sum_{v\notin K}q(v)$

### Std S11 — coarsening contracts total variation
source: standard (data processing inequality for total variation)
For laws $q,q'$ on a finite set and any map $\pi$ to a finite set, $\|\pi q-\pi q'\|_{TV}\le\|q-q'\|_{TV}$.
