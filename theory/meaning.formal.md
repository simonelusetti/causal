# meaning — formal
Target: @D11, @C5, @C6, @C7

### Def D1 — sentence and positions
signature: $V$ finite, $|V|\ge2$ (allowed tokens). $n\ge1$ interior tokens excluding [CLS], [SEP], receiver index $1\le p\le n$. $P=\{1-p,\dots,n-p\}$, $x\in V^P$, $w=x_0$. $A\subseteq P\Rightarrow x_A=x|_A,\ x_{-k}=x_{P\setminus\{k\}}$.

### Def D2 — single-site conditional
uses: @D1
signature: $F=(f_k)_{k\in P}$, $f_k:V^{P\setminus\{k\}}\to\Delta_{>0}(V)$. For encoder $\theta$, $f_k(\cdot\mid x_{-k})=\operatorname{softmax}_V(\operatorname{logits}_{\theta,k}(x[k\gets\mathrm{MASK}]))$. Finite logits, only $k$ masked, normalise over $V$.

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
signature: $\operatorname{Compat}(F,p)\iff p\in\Delta_{>0}(V^P)\ \land\ \forall k,x,\ f_k(x_k\mid x_{-k})=p(x)/\sum_{v\in V}p(x[k\gets v])$. Compatible $F\iff\exists p:\operatorname{Compat}(F,p)$.
Positive conditionals force full support even if compatibility is required only on positive-mass cells. From one supported sentence every single-site replacement has positive mass. Iterate over positions.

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
source: [[agent/log#2026-12-11 · experiment · chord_order|chord_order]]. [[agent/log#2026-12-12 · experiment · chord_reach — stopped at the pilot|P9]] reproduced the three residual ratios from stored artefacts.
status: checked
For BERT-base, on pairs of positions with all others fixed, the residual of the @L3 test relative to the pairwise interaction is about 0.97 overall, 0.81 at distance 1 and 1.13 at distance 8.

### Clm C2 — no joint
uses: @D3 @S1 @O1 @L3
$\text{@O1 genuine nonzero interaction}\Rightarrow\neg\exists p:\operatorname{Compat}(F_{\rm tested},p)$.
proof: Fix $i\ne k$ and remaining tokens $z$. @D3 and @S1 give
$\log f_i(a\mid b,z)-\log f_k(b\mid a,z)=\log\sum_{b'}p(a,b',z)-\log\sum_{a'}p(a',b,z)$.
The mixed difference in $(a,b)$ vanishes on every subgrid, contradicting @O1 (necessary direction of @L3).
lean: Formal.compatible_pair_identity, Formal.not_compatible_of_violation
lean-status: full

### Def D4 — Dobrushin influence
uses: @D2
signature: $i\ne k,\ C_{ik}=\max_{x,x':x_{-i}=x'_{-i}}\|f_k(\cdot\mid x_{-k})-f_k(\cdot\mid x'_{-k})\|_{TV}$. Weak coupling $\iff\max_k\sum_{i\ne k}C_{ik}<1$.

### Def D5 — plausible-swap influence
uses: @D2
signature: $x^{(i)}=x[i\gets\arg\max_{v\ne x_i} f_i(v\mid x_{-i})]$ (fix tie order). $\hat C_{ik}(x)=\|f_k(\cdot\mid x_{-k})-f_k(\cdot\mid x^{(i)}_{-k})\|_{TV}$.

### Obs O2 — strong coupling at real sentences
uses: @D5
source: [[agent/log#2026-12-11 · experiment · influence_profile|influence_profile]]. [[agent/log#2026-12-12 · experiment · chord_reach — stopped at the pilot|P9]] reproduced the fraction and median in (a) from stored artefacts.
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
@O2(a) $\Rightarrow\max_k\sum_{i\ne k}C_{ik}\ge1$ at a tested length. Weak-coupling hypotheses of @L5 and @L6 fail there.
proof: $x_{-i}=x^{(i)}_{-i}$ (@D5) $\Rightarrow \hat C_{ik}(x)\le C_{ik}$ (@D4). Sum at a witness from @O2(a). No mixing-time conclusion.
lean: Formal.not_weakCoupling
lean-status: full

### Def D6 — chord chain
uses: @D1 @D2
signature: $S\subseteq P\setminus\{0\},\ \Phi_S=P\setminus S$. Pin $x_S$. For $k\in\Phi_S$ use $T_k(y,z)=\mathbf1_{\{y_{-k}=z_{-k}\}}f_k(z_k\mid y_{-k})$.
Per sweep draw an independent uniform permutation $\sigma$ of $\Phi_S$. In row-vector convention $K_S=\mathbb E_\sigma\prod_{j=1}^{|\Phi_S|}T_{\sigma_j}$ and $K_S^{\rm pre}=\mathbb E_\sigma\prod_{j<\sigma^{-1}(0)}T_{\sigma_j}$, increasing order, empty product $I$.
Each $T_k$ is nonnegative, row-stochastic and preserves $S$. Products and mixtures preserve all three properties.
lean: Formal.Rule, Formal.Rule.Valid, Formal.Rule.Nonneg
lean-status: partial (Lean takes $K_S$ and $K^{\mathrm{pre}}_S$ as inputs with exactly the properties of the last sentence; the sweep construction is not formalised)

### Obs O3 — chains stay in distinct fillings
uses: @D6 @D5
source: [[agent/log#2026-12-11 · experiment · chord_order|chord_order]] and [[agent/log#2026-12-11 · experiment · influence_profile|influence_profile]]. [[agent/log#2026-12-12 · experiment · chord_reach — stopped at the pilot|P9]] reproduced the spread-to-drift comparison from stored artefacts.
status: checked
Under an earlier rule (chains started at the observed sentence; punctuation and word pieces held fixed), chains leave the observed sentence within about 50–100 sweeps and settle into distinct coherent sentences, with spread across independent chains far larger than drift within a chain; the spread correlates with summed swap influence (rank correlation about 0.55–0.6).

### Def D7 — start
uses: @D6
signature: $\mu_0^{S,x}(y)=\mathbf1_{\{y_S=x_S\}}|V|^{-|\Phi_S|}$.
lean: Formal.start
lean-status: full

### Def D8 — readout
uses: @D6 @D7
signature: $t\ge1,\ \gamma_{S,t}^{x}=\mu_0^{S,x}K_S^{t-1}K_S^{\rm pre},\quad g_t(v;S,x_S)=\sum_y\gamma_{S,t}^{x}(y)f_0(v\mid y_{-0})$.
$\tau_t$ is the instant before the sweep-$t$ receiver update, $\mathcal L(X(\tau_t))=\gamma_{S,t}^{x}$. Lean index $t-1$.
lean: Formal.readout
lean-status: full

### Asm A1 — plateau
uses: @D8 @D9 @D13 @D18
regime: $S\ne\varnothing,\ |\Phi_S|\le15$, fixed $K,\ T_{\max}\ge w_{\min}\ge1,\ \delta\in[0,1]$. For each tested $(x,S)$ let $\mathcal W$ contain exactly the integer intervals $W\subseteq[1,T_{\max}]$ with $|W|\ge w_{\min}$ and $\max_{s,t\in W}\|\pi_K(g_s-g_t)\|_{TV}\le\delta$.
$\forall(x,S),\ \mathcal W\ne\varnothing\ \land\ \forall W,W'\in\mathcal W,\ \|\pi_K(\rho_{S,W}-\rho_{S,W'})\|_{TV}\le\delta$.
Falsifier: no eligible interval or a pair exceeding $\delta$ in population. Extend $\pi_K$ linearly to differences.

### Def D9 — chord distribution
uses: @D8
signature: $\varnothing\ne W\subset\mathbb N_{>0}$ finite, $\rho_{S,W}(v\mid x_S)=|W|^{-1}\sum_{t\in W}g_t(v;S,x_S)$. Suppress fixed $(F,n,p,\mathrm{rule},\mu_0,W)$. $\mathrm{all}=P\setminus\{0\}$. $\rho_\varnothing$ pins no sites.
lean: Formal.chord
lean-status: full

### Clm C5 — inputs and endpoints of the chord
uses: @D9 @D8 @D7 @D6 @D2 @S1
Fix $F,n,p$, rule and nonempty $W$. $x_S=x'_S\Rightarrow\rho_{S,W}^x=\rho_{S,W}^{x'}$. In particular $\rho_\varnothing$ is sentence independent. $\rho_{\rm all}=f_0(\cdot\mid x_{-0})$ and $\forall S,v,\ \rho_S(v)>0$.
proof: $x_S=x'_S\Rightarrow\mu_0^{S,x}=\mu_0^{S,x'}$ (@D7) $\Rightarrow\gamma_{S,t}^x=\gamma_{S,t}^{x'}$ (@D8). By @D6 each law has mass one on $\{y:y_S=x_S\}$. At $S=\mathrm{all}$ the integrand is constant (@D2). At every $S$ it is positive (@S1). Average by @D9.
lean: Formal.chord_congr, Formal.chord_indep_receiver, Formal.prior_indep, Formal.chord_all, Formal.chord_pos
lean-status: full

### Def D10 — log-update
uses: @D9 @D17
signature: $\nu\in\Delta_{>0}(V)$ sentence independent, $I_S(v;\nu)=\log\rho_S(v)-\log\nu(v)$, $I=I_{\rm all}$. Choices $\nu=\rho_\varnothing$ or $\nu=\nu_\omega$ (@D17).
lean: Formal.logUpdate, Formal.total
lean-status: full

### Def D11 — reach profile and local remainder
uses: @D10
signature: $c\in\mathbb N_{\ge1},\ F_c=\{k\in P:|k|\ge c\},\ m_c=I_{F_c}(\nu),\ \mathrm{form}_c=I(\nu)-m_c$ for the same $\nu$. Legacy Lean names: meaning, form.
lean: Formal.far, Formal.meaning, Formal.form
lean-status: full

### Clm C6 — split and endpoints
uses: @D11 @D10 @D9
$I=m_c+\mathrm{form}_c,\quad m_1=I,\quad(F_c=\varnothing\land\nu=\rho_\varnothing)\Rightarrow m_c=0$.
proof: @D11 and $F_1=\mathrm{all}$. For the last implication @D9–@D10 give $m_c=\log\rho_\varnothing-\log\rho_\varnothing$.
lean: Formal.split, Formal.meaning_one, Formal.meaning_empty
lean-status: full

### Std S3 — Gibbs sampling in a joint
source: Gibbs sampler (standard)
If $f_k=p(\cdot\mid x_{-k})$ for a joint $p$, each single-site redraw leaves $p(x_{\Phi_S}\mid x_S)$ invariant.

### Clm C7 — reading in a joint
uses: @S3 @D3 @D8 @D9 @D10 @D11 @C14 @C6
$\operatorname{Compat}(F,p),\ S\subseteq P\setminus\{0\},\ \forall t\in W,\ \gamma_{S,t}^x=p(\cdot\mid x_S)\ \Rightarrow\ \rho_S(v)=p(X_0=v\mid x_S)$.
For $\nu=p_0$ and the visit hypothesis at $S=F_c,\mathrm{all}$,
$$I(v)=\log\frac{p(v\mid x_{F_c})}{p_0(v)}+\log\frac{p(v\mid x_{-0})}{p(v\mid x_{F_c})}.$$
proof: @D8 and @D3 give $g_t(v)=\sum_y p(y\mid x_S)p(v\mid y_{-0})=p(v\mid x_S)$ by total probability. Average (@D9), substitute (@D10–@D11, @C6). For $\nu=\rho_\varnothing$ require the visit hypothesis separately at $\varnothing$. For $\nu_\omega$ use $\omega=p$ (@C14). Starting in the conditional law suffices by @S3. No convergence from uniform starts is assumed.
lean: Formal.chord_joint
lean-status: partial (Lean proves the conditional marginal identity given the visit law. Substitution into the two log identities is on paper.)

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
For a random field with root $\mathrm{o}$: $\Delta(t;x)=\|\mu_{\mathrm{o}\mid\bar B(t)}(\cdot\mid x_{\bar B(t)})-\mu_{\mathrm{o}}\|_{TV}$; reconstruction is solvable if $\mathbb E\,\Delta(t;X)$ stays above some $\varepsilon>0$ for every $t$.

### Lit L9 — what does not imply reconstruction
source: Dembo & Montanari (2009), §5.1
status: V
Failure of uniform decay does not imply reconstruction; slow mixing does not imply reconstruction.

### Lit L10 — trees and chains
source: Dembo & Montanari (2009), §5.1
status: V
For the zero-field Ising model on a tree $T$, reconstruction holds iff $\mathrm{br}(T)\tanh^2\beta>1$; on a tree the root's conditional given generation $t$ satisfies a recursion.

### Clm C8 — coupling and mixing do not decide reach
uses: @D4 @D5 @D6 @D7 @D8 @D9 @D10 @D12 @D11 @S4
$\forall t\ge1,\epsilon>0,\ \exists$ a positive binary joint violating @D4 at the receiver with sweep-$t$ TV distance $>1-\epsilon$ between two starts, yet $\Delta_3=0$ under @D7 and the chain prior for every nonempty window.
proof: Sites $-1,0,1,2$ have joint weights $1$ on unanimity and $a$ elsewhere. Site $3$ is independent fair. Use the joint single-site conditionals. Choose $0<a<\min(1/5,\epsilon/(8t))$.
At all zeros each of three block swaps changes $\Pr(X_0=1)$ from $a/(1+a)$ to $1/2$. Thus $\sum_{i\ne0}\hat C_{i0}=3(1/2-a/(1+a))>1$ (@D5).
From either unanimous block, $\Pr(\text{first flip by sweep }t)\le4ta/(1+a)$ by @D6. The all-zero block event separates starts by $\ge1-8ta/(1+a)$ (@S4).
For $F_3=\{3\}$ and $\varnothing$, bit complementation on the block preserves the start and redraws. Thus $g_t(1)=1/2$ at both, $\rho_{F_3}=\rho_\varnothing=\nu$, $\Delta_3=0$ (@D8–@D12).

### Def D13 — receiver class
uses: @D11
signature: $\mathcal S\subseteq\bigcup_{n\ge1}(V^n\times\{1,\ldots,n\})$ with common $\varnothing\ne K\subseteq V$. At fixed prior, $s\in\mathcal S\mapsto m_c^{(s)}|_K\in\mathbb R^K$.

### Def D14 — small-effect set
uses: @D13
signature: $R_\kappa=\{(s,c):\max_{x\in K}|m^{(s)}_c(x)|\le\kappa\}$, $0<\kappa\le1/2$

### Def D15 — pseudo-log-likelihood
uses: @D2
signature: $\ell(x)=\frac1n\sum_{k\in P}\log f_k(x_k\mid x_{-k})$

### Asm A2 — coherence
uses: @D15 @D8 @A1
regime: Fix the real-sentence law $\omega_n$ at each length $n$ and $q_n=\inf\{u:\Pr_{x\sim\omega_n}[\ell(x)\le u]\ge.05\}$ (@D15). Test every eligible $(x,S,W)$ of @A1.
$\forall(x,S,W),\quad |W|^{-1}\sum_{t\in W}\mathbb E_{\gamma^x_{S,t}}\ell\ge q_n$ (@D8).
Falsifier: one eligible population mean below its $q_n$.

### Asm A3 — fixed functions
uses: @D13 @D14
regime: Fix $\mathcal S,K,\nu,\kappa$ (@D13–@D14), $m\ge1$, $\phi_i:K\to\mathbb R$, non-increasing $r_i:\mathbb N\to\mathbb R$, $B,\eta\ge0$.
$\forall(s,c)\in R_\kappa$ in this regime, $\exists a\in\mathbb R^m,b\in\mathbb R,e\in\mathbb R^K$:
$m_c^{(s)}|_K=\sum_i a_i\phi_i+b\mathbf1+e,\quad |a_i|\le Br_i(c)\ (\forall i),\quad\|e\|_\infty\le\eta$.
Falsifier for fixed parameters: one eligible pair with infeasible constraints. Historical unrestricted version: $\exists(m,\phi,r,B,\eta)\ \forall(s,c)\in R_\kappa\ \exists(a,b,e)$ satisfying the displayed constraints.

### Def D16 — live set and live span
uses: @A3
signature: $L_\varepsilon(c)=\{i:B\,r_i(c)>\varepsilon\}$, $d_\varepsilon(c)=|L_\varepsilon(c)|$, live span $V_c=\mathrm{span}\{\mathbf 1,\phi_i:i\in L_\varepsilon(c)\}\subseteq\mathbb R^K$, $\varepsilon>0$
A distinction at reach $c$ is a direction in $V_c$.
lean: Formal.live, Formal.liveSpan
lean-status: full

### Clm C9 — approximation of the far update by the live span
uses: @A3 @D16 @D11 @D14
Fix @A3, $\varepsilon>0$, $L=L_\varepsilon(c)$, $\beta_c=\eta+\varepsilon\sum_{i\notin L}M_i$, $M_i\ge\|\phi_i\|_\infty$.
$(s,c)\in R_\kappa\Rightarrow\exists u\in V_c,\quad\|\mathrm{form}_c-(I-u)\|_\infty=\|m_c-u\|_\infty\le\beta_c$ on $K$.
$c'\ge c\Rightarrow L_\varepsilon(c')\subseteq L$.
proof: $u=b\mathbf1+\sum_{i\in L}a_i\phi_i\in V_c$ (@D16). $m_c-u=e+\sum_{i\notin L}a_i\phi_i$ with $|a_i|\le Br_i(c)\le\varepsilon$ off $L$. Apply the triangle inequality and @D11. $Br_i(c')\le Br_i(c)$ proves nesting.
lean: Formal.near_liveSpan, Formal.live_antitone, Formal.form_mod_liveSpan
lean-status: full

### Clm C10 — nesting and the common dimension bound
uses: @A3 @D16 @C9 @D14
$c'\ge c\Rightarrow V_{c'}\subseteq V_c,\quad\dim V_c\le d_\varepsilon(c)+1$.
For $(s_j,c_j)\in R_\kappa,\ c_1\le\cdots\le c_J$ sharing @A3 and $\varepsilon$, $\forall j,\ \exists u_j\in V_{c_1},\ \|m^{(s_j)}_{c_j}-u_j\|_\infty\le\beta_{c_j}$.
proof: @C9 gives nested live sets, hence nested spans (@D16). Count generators including $\mathbf1$. Apply @C9 in each smaller span.
lean: Formal.liveSpan_mono, Formal.finrank_liveSpan_le, Formal.grid_liveSpan
lean-status: full

### Clm C16 — the unrestricted representation fits every bounded family
uses: @A3 @D13 @D14
For finite $K\ne\varnothing$ and any family on $R_\kappa$, $\exists(m,\phi,r,B,\eta)$ satisfying @A3.
proof: $m=|K|,\ \phi_v(x)=\mathbf1_{\{v=x\}},\ r_v(c)=1,\ B=\kappa,\ \eta=b=0,\ e=0,\ a_v(s,c)=m_c^{(s)}(v)$. @D14 gives $|a_v|\le\kappa$. Sum over $v$.
lean: Formal.coordinate_representation
lean-status: full

### Std S6 — spectral decomposition of a reversible kernel
source: reversible finite Markov chains (standard)
A kernel $P$ on finite $V$ reversible for a strictly positive law $\pi$ has real eigenvalues $1=\lambda_1\ge|\lambda_2|\ge\ldots$, with $|\lambda_2|<1$ for an ergodic chain, and eigenfunctions $\phi_i$ orthonormal in $L^2(\pi)$, $\phi_1=\mathbf 1$, with $P^c(a,x)=\pi(x)\sum_i\lambda_i^c\phi_i(a)\phi_i(x)$.

### Std S9 — Markov property
source: Markov chains (standard)
In a stationary Markov chain along positions with $c$-step kernel $P^c$, when both boundary sites exist and the conditioning event has positive mass, the conditional of $x_0$ given the words at distance at least $c$ is $\propto P^c(a,x_0)P^c(x_0,b)$, where $a,b$ are the words at offsets $-c$ and $c$.

### Std S10 — conditional independence in a tree model
source: directed graphical models (standard)
For a fixed tree with fresh child-vector draws at each parent conditional on its state and common one-child marginal kernel $P$, given a node $y$, the leaves of $y$'s subtree are independent of all other leaves, and a leaf at depth $h$ below $y$ has law $P^h(y,\cdot)$.

### Std S7 — Bayes
source: elementary probability
For positive joint probabilities, $\log p(x_0\mid x_j,z)-\log p(x_0\mid z)=\log p(x_j\mid x_0,z)-\log p(x_j\mid z)$.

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
uses: @D1 @S6 @D3
signature: Fixed positions of @D1. $\pi\in\Delta_{>0}(V)$, transition matrix $P$ reversible for $\pi$ (@S6), $p(x)=\pi(x_{\min P_{\rm pos}})\prod_{k>\min P_{\rm pos}}P(x_{k-1},x_k)$ where $P_{\rm pos}$ denotes the position set. $f_k=p(\cdot\mid x_{-k})$ on supported cells. Use a strictly positive joint wherever @D3 is required.

### Clm M1 — reach in the Markov model
uses: @R1 @S6 @S9 @C7 @D11 @LB
@R1, @C7 at $F_c$, $\nu=\pi$, both boundaries $(a,b)=(x_{-c},x_c)$ present.
$u_s(v)=\sum_{i\ge2}\lambda_i^c\phi_i(s)\phi_i(v),\ Z=P^{2c}(a,b)/\pi(b)$.
$\rho_{F_c}=\pi(1+u_a)(1+u_b)/Z$.
$\max(\|u_a\|_\infty,\|u_b\|_\infty)\le1/2\Rightarrow m_c=u_a+u_b-\log Z+R,\ |R|\le2(u_a^2+u_b^2)$ pointwise.
proof: @C7 and @S9 give $P^c(a,v)P^c(v,b)/P^{2c}(a,b)$. By @S6 the factors are $\pi(v)(1+u_a(v))$ and $\pi(b)(1+u_b(v))$. Apply @D11 and @LB separately to the two logs.
lean: Formal.markov_bridge, Formal.markov_reach
lean-status: partial (Lean proves the bridge algebra and log bound given the factorisation. The reduction from the stationary visit law and the spectral expansion are on paper.)

### Clm M2 — the Markov model satisfies A3
uses: @M1 @A3 @R1 @S6
Fix @R1 and its eigenbasis, $|V|\ge2$. On any nonempty family of pairs satisfying @M1 including both smallness bounds, the constraints of @A3 hold with
$\phi_i|_K,\ a_i=\lambda_i^c(\phi_i(a)+\phi_i(b)),\ r_i(c)=|\lambda_i|^c$ for $i\ge2$,
$B=2\max_{i,v}|\phi_i(v)|,\ b(s,c)=-\log Z,\ \eta=2\sup_{s,c,v}(u_a(v)^2+u_b(v)^2)$.
proof: Substitute in @M1, restrict to $K$. $|a_i|\le Br_i(c)$ by triangle inequality. $|\lambda_i|\le1$ by @S6, so each rate is non-increasing.
lean: Formal.markov_represents
lean-status: full

### Def R2 — hidden-tree reference model
uses: @D1 @S6
signature: Finite rooted tree $T$ with leaves indexed by @D1, root law $\pi>0$. At node $i$ sample the child vector from $K_i(\cdot\mid y_i)$ with independent randomness across nodes. All one-child marginals equal $P(y_i,\cdot)$, reversible for $\pi$ (@S6). For random shape, draw $T$ first with common $\pi,P$.

### Clm T1 — reach in the hidden tree
uses: @R2 @S6 @S10 @C7 @D11 @LB
Fixed @R2, @C7 for $F_c\ne\varnothing$, $\nu=\pi$. Let $y$ be the highest receiver ancestor, possibly the receiver, whose descendant leaves all have $|k|<c$. Write $h_c$ for its edge distance to the receiver.
$\mu_i=\mathbb E[\phi_i(Y_y)\mid x_{F_c}],\quad u=\sum_{i\ge2}\lambda_i^{h_c}\mu_i\phi_i,\quad\rho_{F_c}=\pi(1+u)$.
$\|u\|_\infty\le1/2\Rightarrow m_c=u+R,\ |R|\le2u^2$ pointwise.
proof: $\pi P=\pi$ gives the leaf marginal. By @S10 and @C7,
$\rho_{F_c}(v)=\sum_t p(Y_y=t\mid x_{F_c})P^{h_c}(t,v)$. Expand via @S6, then apply @D11 and @LB.
lean: Formal.tree_mix, Formal.tree_reach
lean-status: partial (Lean proves mixture and log identities given the transition expansion and normalised weights. Subtree independence and identification of the posterior from the observed law are on paper.)

### Clm T2 — power-law rates
uses: @T1 @R2
In a complete ordered $q$-ary tree of depth $D$ with consecutive leaves, $q\ge2$ and $F_c\ne\varnothing$, $\log_q c-1<h_c\le\log_q(2c-1)$, hence, for $0<|\lambda_i|<1$, $(2c-1)^{-\alpha_i}\le|\lambda_i|^{h_c}<c^{-\alpha_i}/|\lambda_i|$ with $\alpha_i=\log_q(1/|\lambda_i|)$.
proof: A distant leaf implies $c<q^D$, so $\lfloor\log_q c\rfloor\le D$. The ancestor at height $h$ covers $q^h$ consecutive leaves containing $0$; if $q^h\le c$ they all lie at distance below $c$ whatever the alignment, so $h_c\ge\lfloor\log_q c\rfloor$; lying within the $2c-1$ positions at distance below $c$ requires $q^{h}\le2c-1$; then compare powers.
lean: Formal.blockWithin_of_le, Formal.le_of_blockWithin, Formal.tree_height_bounds, Formal.tree_rate_bounds
lean-status: full

### Clm T3 — the hidden tree satisfies A3
uses: @T1 @T2 @A3 @S6
Fix the kernel, eigenbasis and branching factor of @T2 with $|V|\ge2$. Under @T1, on pairs with $\max|u|\le1/2$, the representation in @A3 holds for all nonconstant modes $\phi_i|_K$. Take $a_i=\lambda_i^{h_c}\mu_i$, $B=\max_{i,v}|\phi_i(v)|$, $\eta=2\sup_{s,c,v}|u(v)|^2$ over these pairs and $b=0$. For $0<|\lambda_i|\le1$ take $r_i(c)=c^{-\alpha_i}/|\lambda_i|$ with $\alpha_i=\log_q(1/|\lambda_i|)$. For $\lambda_i=0$ take $r_i(c)=\mathbf1_{\{c<q\}}$. Extend each rate to $c=0$ by its value at one.
proof: The posterior average in @T1 gives $|\mu_i|\le B$. For $0<|\lambda_i|<1$, @T2 bounds the weight by the stated non-increasing rate. At unit magnitude both are one. At zero eigenvalue the weight is one at height zero since $P^0$ is the identity, and zero at positive height. By @T2, $c\ge q$ forces $h_c\ge1$. Restrict the remainder in @T1 to $K$.
lean: Formal.tree_represents, Formal.zero_mode_bound
lean-status: partial (Lean proves the representation for supplied non-increasing majorants, the zero-mode bound and the positive-rate inequalities in @T2. Assembling the rate family and proving its antitonicity for nonzero modes are on paper.)

### Clm T4 — random trees and emissions
uses: @T1 @R2 @C7 @S6 @S10
@C7 for the observed law, finite mixture of @R2 shapes with common eigenbasis. Conditional on latent leaves, independent emissions $E(l,x)$ (identity allowed). Let $f=x_{F_c}$, $\mu_i(T)=\mathbb E[\phi_i(Y_y)\mid T,f]$, $a_i=\sum_{T:p(T\mid f)>0} p(T\mid f)\lambda_i^{h_c(T)}\mu_i(T)$.
$p_X(x)=\sum_l\pi(l)E(l,x)>0\Rightarrow \rho_{F_c}(x)=p_X(x)(1+\sum_{i\ge2}a_i\psi_i(x))$ with $\psi_i(x)=\sum_l\pi(l)\phi_i(l)E(l,x)/p_X(x)$.
proof: For each supported shape, external observations remain independent of the receiver subtree given its ancestor (@S10, emission independence). Expand the latent receiver law by @S6 as in @T1. Sum against $p(T\mid f)$, multiply by $E(l,x)$, sum over $l$ and factor $p_X(x)$. If $F_c=\varnothing$, the ancestor is the root and all nonconstant posterior means vanish.
lean: Formal.tree_random, Formal.emission, Formal.emission_normalized
lean-status: partial (Lean verifies mixture, emission and normalisation algebra. Conditional independence given shape and the observed-data posterior weights are on paper.)

### Lit L11 — hierarchical models give power laws
source: Lin & Tegmark (2017), §III
status: V
In a hierarchical generative model with branching $q$, the mutual information between symbols at distance $\tau$ decays as a power law in $\tau$; Markov chains and hidden Markov models give exponential decay; in natural text, mutual information between characters decays as a power law.

### Clm C11 — receiving and sending in a joint
uses: @S7 @C7 @D9
For $j\ne0$, under @C7 for both clipped sets, $\log\rho_{\text{all}}(x)-\log\rho_{P\setminus\{0,j\}}(x)=\log p(x_j\mid x_0=x,x_{-\{0,j\}})-\log p(x_j\mid x_{-\{0,j\}})$.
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
proof: by @D10 the prior enters every $I_S$ as the same term $-\log\nu$; by @D11 it cancels in $\mathrm{form}_c=I-m_c$ and in differences of far updates across reach.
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
Fix @A3 on $R_\kappa(\nu)$, $B>0$, $\delta=(\log\nu-\log\nu')|_K$ common to the class. On the same pairs append $\phi_{m+1}=\delta/B,\ a_{m+1}=B,\ r_{m+1}\equiv1$, retaining $B,\eta$.
$0<\varepsilon<B\Rightarrow V'_c=V_c+\operatorname{span}\{\delta\}$, unchanged for constant $\delta$.
$\|m_c(\nu')\|_\infty\le\kappa+\|\delta\|_\infty$. Only if the RHS is $\le1/2$ does @D14 define the corresponding enlarged set containing $R_\kappa(\nu)$.
proof: @C12 gives $m_c(\nu')=m_c(\nu)+B(\delta/B)$. $|B|=Br_{m+1}(c)>\varepsilon$ implies the span formula by @D16. Apply triangle inequality and @D14.
lean: Formal.represents_extend, Formal.shift_radius
lean-status: partial (Lean proves the extension and the radius bound. The live-span comparison in (ii) is on paper.)

### Def D18 — candidate coarsening
uses: @D13
signature: for a law $q$ on $V$ and the candidate set $K$, $\pi_Kq$ is the law on $K\cup\{\ast\}$ with $(\pi_Kq)(x)=q(x)$ for $x\in K$ and $(\pi_Kq)(\ast)=\sum_{v\notin K}q(v)$

### Std S11 — coarsening contracts total variation
source: standard (data processing inequality for total variation)
For laws $q,q'$ on a finite set and any map $\pi$ to a finite set, $\|\pi q-\pi q'\|_{TV}\le\|q-q'\|_{TV}$.
