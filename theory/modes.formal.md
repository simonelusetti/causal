# Persistence of candidate contrasts — formal
Target: @C1, @C3, @C4, @C5, @C6, @C7, @C8, @C9, @C11, @C12, @C13

### Def D1 — full score and reference population
uses: @meaning.D1 @meaning.D2 @meaning.S1 @meaning.D10 @meaning.D13 @meaning.C5
signature: Fix @meaning.D1–@meaning.D2, $J=P\setminus\{0\}$, $\Omega=V^J$, $Q\in\Delta(\Omega)$, $K\subseteq V$, $|K|\ge2$, common $\nu\in\Delta_{>0}(V)$ (@meaning.D10), $X\sim Q$. For a compatible positive joint $p$ take $Q=p_J$ unless selection is specified.
$I(x)=(\log f_0(v\mid x)-\log\nu(v))_{v\in K}$, finite by @meaning.S1. Full-context identity by @meaning.C5. Keep $K$ fixed across contexts (@meaning.D13).
$\bar I(x)=\mathbf1^\top I(x)/|K|,\ H=I_{|K|}-\mathbf1\mathbf1^\top/|K|,\ Z(x)=HI(x),\ \mu=\mathbb E_Q Z,\ Y(x)=Z(x)-\mu$.
For a selected sample take $Q$ to be the selected context law. The argument $x$ excludes that receiver.

### Def D2 — conditional prediction of the full score
uses: @D1 @meaning.D11
signature: $S\subseteq J$, $a\in V^S$, $C_a=\{x\in\Omega:x_S=a\}$, $q_a=Q(C_a)>0$. $U_S(a)=q_a^{-1}\sum_{x\in C_a}Q(x)Y(x)$. Write $U_S=U_S(X_S)$, $U_c=U_{F_c}$ for @meaning.D11.
Scalar form for $z:\Omega\to\mathbb R$ and $u:V^S\to\mathbb R$ after multiplication by $q_a>0$:
$u(a)=\mathbb E_Q[z\mid X_S=a]\iff\sum_{x\in C_a}Q(x)(z(x)-u(a))=0$.
lean: Formal.CellMean
lean-status: partial (Lean defines the scalar zero-residual condition. Its equivalence to the supported conditional mean and the coordinatewise vector construction are on paper.)

### Def D3 — persistence profile
uses: @D1 @D2
signature: $B=\mathbb E_Q[YY^\top],\ A_c=\mathbb E_Q[U_cU_c^\top],\ z=g^\top Y,\ u_c=g^\top U_c,\ g\in\mathbb R^K$.
$g^\top Bg=\mathbb E_Q z^2>0\ \Rightarrow\ R_c(g):=g^\top A_cg/(g^\top Bg)=\mathbb E_Q u_c^2/\mathbb E_Q z^2$.
lean: Formal.scoreEnergy
lean-status: partial (Lean defines the scalar second moment. Identifying the two covariance quadratic forms with the corresponding score energies is on paper.)

### Clm C1 — loss from forgetting context
uses: @D1 @D2 @D3
$\forall\,1\le c\le d,\quad A_c-A_d=\mathbb E_Q[(U_c-U_d)(U_c-U_d)^\top]\succeq0$.
$g^\top Bg>0,\ t\ne0\ \Rightarrow\ 1=R_1(g)\ge R_c(g)=R_c(tg)\ge R_d(g)\ge0$. $F_d=\varnothing\Rightarrow R_d(g)=0$.
proof: @D2 $\Rightarrow\mathbb E_Q[(Y-U_S)h(X_S)^\top]=0$ for every vector function $h$ (sum over cells).
$F_d\subseteq F_c\Rightarrow\mathbb E_Q[(Y-U_c)U_d^\top]=\mathbb E_Q[(Y-U_d)U_d^\top]=0$.
Subtract, transpose and expand the outer product. Apply @D3 with $U_1=Y$, $U_\varnothing=\mathbb E_Q Y=0$ (@D1). Both quadratic forms scale by $t^2$.
lean: Formal.cell_orthogonal, Formal.nested_loss, Formal.persistence_antitone
lean-status: partial (Lean proves the finite scalar loss identity and ratio inequality for any nested observations. The matrix reading, endpoints and scale invariance are on paper.)

### Clm C2 — cancellation of the prior
uses: @D1 @D2 @D3 @meaning.C12
Fixed $Q,K,f_0$, common $\nu,\nu'>0\ \Rightarrow\ (Y',U'_S,B',A'_c,R'_c)=(Y,U_S,B,A_c,R_c)$ on the common domain.
proof: $Z'-Z=H(\log\nu-\log\nu')|_K=\mu'-\mu$ (@meaning.C12, @D1). Substitute $Y'=Y$ in @D2–@D3.

### Std S1 — finite real spectral theorem
source: finite-dimensional spectral theorem for real symmetric matrices, Mathlib Matrix.IsHermitian.eigenvectorBasis and mulVec_eigenvectorBasis
A real symmetric matrix has an orthonormal eigenbasis. A positive definite matrix therefore has an invertible symmetric positive square root, obtained by taking square roots of its eigenvalues.

### Def D4 — reach weighting and support
uses: @D3
signature: $\varnothing\ne G\subset\mathbb N_{>0}$ finite, $w\in\Delta(G)$ fixed before fitting. $A=\sum_{c\in G}w_c A_c,\ L=\operatorname{range}B,\ r=\dim L$. $r=0\Rightarrow$ empty spectrum. Any numerical rank threshold is a separate input.

### Clm C3 — modes ordered by persistence
uses: @D2 @D3 @D4 @C1 @S1
$r>0\Rightarrow\exists$ basis $(g_i)_{i=1}^r$ of $L$ with $Ag_i=\lambda_i Bg_i,\ g_i^\top Bg_j=\delta_{ij},\ 1\ge\lambda_1\ge\cdots\ge\lambda_r\ge0$ and
$$\lambda_i=\sum_c w_cR_c(g_i)=\max_{g\in L\setminus\{0\},\ \forall j<i:\ g^\top Bg_j=0}\sum_c w_cR_c(g).$$
proof: @C1 gives $0\preceq A_c\preceq B$. $v\in\ker B\Rightarrow v^\top Y=0$ $Q$-a.s. (@D3) $\Rightarrow v^\top U_c=0$ (@D2) $\Rightarrow A_cv=0$. By symmetry $A_c L\subseteq L$.
On $L$, $B\succ0$. $T=B^{-1/2}AB^{-1/2}$ satisfies $0\preceq T\preceq I_L$ (@D4). Take ordered orthonormal eigenpairs $(\lambda_i,u_i)$ by @S1. $g_i=B^{-1/2}u_i$ gives both identities.
$g=\sum_j t_jg_j\Rightarrow\sum_c w_cR_c(g)=\sum_j\lambda_j t_j^2/\sum_j t_j^2$. The constraints set $t_j=0$ for $j<i$. Equality at $g_i$. No simultaneous diagonalisation of the $A_c$ is assumed.

### Def D5 — selecting a persistent component
uses: @C3 @D4
signature: $d_i=Bg_i$, $h:[0,1]\to[0,1]$ fixed, $P_h=\sum_{i=1}^r h(\lambda_i)d_ig_i^\top$. Hard selection $h(t)=\mathbf1_{\{t\ge\tau\}}$. Graded selection allows $0<h(t)<1$.

### Clm C4 — reconstruction and identifiable subspaces
uses: @D1 @D3 @D4 @D5 @C3
$P_h+P_{1-h}=\Pi_L$ (Euclidean projector). For any eigenvalue $\lambda$, $\sum_{\lambda_i=\lambda}d_i g_i^\top$ is basis independent.
$\forall x\in\operatorname{supp}Q,\ I(x)=\bar I(x)\mathbf1+\mu+P_hY(x)+P_{1-h}Y(x)$.
proof: $B|_L$ invertible $\Rightarrow (d_i)$ spans $L$, $g_i^\top d_j=\delta_{ij}$ (@C3). Thus $P_1d_j=d_j$ and $P_1L^\perp=0$. @D5 gives $P_h+P_{1-h}=P_1$ including $r=0$.
Within a tied block with column matrices $D,G$, a basis change gives $(DO)(GO)^\top=DG^\top$ since both bases are $B$-orthonormal and $OO^\top=I$.
$v\in\ker B\Rightarrow\sum_x Q(x)(v^\top Y(x))^2=0$ (@D3) $\Rightarrow Y(x)\in L$ on support. Substitute @D1. Outside $L$ the discarded residual is $(I_{|K|}-\Pi_L)y$.
lean: Formal.mode_reconstruct
lean-status: partial (Lean checks synthesis from duality and membership in the synthesis span. Constructing the dual family, support, block invariance and restoring offsets are on paper.)

### Clm C5 — decomposing a nearby contribution
uses: @D1 @D2 @D4 @D5 @C4
$S\subseteq J,\ j\in J\setminus S,\ x\in\operatorname{supp}Q,\ \Delta_{j\mid S}=U_{S\cup\{j\}}(x_{S\cup\{j\}})-U_S(x_S)$.
$\Delta_{j\mid S}=(P_h+P_{1-h})\Delta_{j\mid S}$. For any permutation $(j_t)$ of $J$, $S_t=\{j_1,\ldots,j_t\}$ and $k\in\{h,1-h\}$,
$\sum_{t=1}^{|J|}P_k\Delta_{j_t\mid S_{t-1}}=P_kY(x)$.
proof: @D2 and @C4 give $U_S\in L$ for every supported cell, hence $\Delta_{j\mid S}\in L$. Apply @C4, then telescope by linearity (@D5) using $U_J=Y$ and $U_\varnothing=0$. No invariance of individual increments across backgrounds follows.

### Def D6 — readout before averaging
uses: @D1 @D2 @meaning.D6 @meaning.D7 @meaning.D8 @meaning.D9
signature: $S\subseteq J,\ a=x_S$. Fix the rule, start and finite nonempty window $W$ of @meaning.D6–@meaning.D9 independently of $x_{J\setminus S}$ and $x_0$. Let $C_t\in\Omega$ be the context immediately before the receiver update in sweep $t$.
$L_{S,a}=|W|^{-1}\sum_{t\in W}\mathcal L_{\mathrm{chain}}(C_t\mid \mathrm{pin}(S,a))$.
$\widetilde U_S(a)=\sum_x L_{S,a}(x)Z(x)-\mu$. The same $K,\nu,Q,\mu$ apply at every $S$.

### Clm C6 — error of a chain predictor
uses: @D1 @D2 @D3 @D6 @meaning.C7
$q_a>0,\ Q_a=Q(\cdot\mid X_S=a)\ \Rightarrow$
$$\widetilde U_S(a)=U_S(a)\iff\sum_x[L_{S,a}(x)-Q_a(x)]Z(x)=0.$$
In particular $L_{S,a}=Q_a$ suffices. Under @meaning.C7 with $Q=p_J$, project the visit law onto $J$ to obtain this equality.
$S=F_c,\ z=g^\top Y,\ u=g^\top U_c,\ \mathbb E_Qz^2>0,\ b:V^S\to\mathbb R\ \Rightarrow$
$$1-\frac{\mathbb E_Q[(z-b(X_S))^2]}{\mathbb E_Q z^2}=R_c(g)-\frac{\mathbb E_Q[(u-b(X_S))^2]}{\mathbb E_Q z^2}.$$
proof: @D6 minus @D2 cancels $\mu$ and gives the displayed moment condition. @D2 implies $\mathbb E_Q[(z-u)(u-b)]=0$, with $b=b(X_S)$.
$\mathbb E_Q[(z-b)^2]=\mathbb E_Q[(z-u)^2]+\mathbb E_Q[(u-b)^2]$. At $b=0$, $\mathbb E_Q[(z-u)^2]=\mathbb E_Q z^2-\mathbb E_Q u^2$. Substitute and divide (@D3).
lean: Formal.prediction_excess
lean-status: partial (Lean proves scalar excess error. The visit-law criterion, projection from a joint and normalisation are on paper.)

### Clm C7 — the two readings of a joint
uses: @D1 @D2 @D6 @meaning.C7 @meaning.D10 @meaning.S8
Assume @meaning.C7, $Q=p_J,\ \nu=p_0,\ v\in K$. Write $P_v=p(v\mid X_J)$ and $E_a=\mathbb E_Q[\cdot\mid X_S=a]$ for $q_a>0$.
$I_S(v)=\log(E_aP_v/\nu(v))=\log[p(X_S=a\mid v)/p(X_S=a)]$.
$I_S(v)-E_aI(v)=\log E_aP_v-E_a\log P_v\ge0$ before $H$.
proof: @meaning.C7 and Bayes give the first line. @meaning.S8 gives $E_a\log(P_v/E_aP_v)\le E_a(P_v/E_aP_v-1)=0$. For equally likely contexts with binary predictions $(.8,.2),(.4,.6)$ and $S=\varnothing$, the gaps are $\log(.6/\sqrt{.32})$ and $\log(.4/\sqrt{.12})$. Thus $H$ need not cancel the difference.

### Clm C8 — a Markov bridge for the full score
uses: @D1 @D2 @meaning.R1 @meaning.S9
@meaning.R1 with $P>0,\ Q=p_J,\ \{-c,c\}\subseteq J,\ (a,b)=(X_{-c},X_c)$. Set $Y(l,r)$ to the centred score for neighbours $(l,r)$.
$$U_c(a,b)=\sum_{l,r}\frac{P^{c-1}(a,l)P^2(l,r)P^{c-1}(r,b)}{P^{2c}(a,b)}Y(l,r).$$
proof: @meaning.S9 gives $f_0(v\mid l,r)=P(l,v)P(v,r)/P^2(l,r)$. Condition on the boundary pair. Exterior factors cancel. Summing transition products over paths through $l,r$ gives the numerator, summing over $l,r$ gives the denominator. Apply @D2. $P^0=I$ covers $c=1$.

### Clm C9 — checking a hidden tree
uses: @D1 @D2 @meaning.R2
Fixed @meaning.R2, positive leaf law $q$, $Q=q_J$, $n=x_{J\setminus F_c}, f=x_{F_c}$. For receiver state $v$,
$$U_c(f)=\sum_n\frac{\sum_v q(v,n,f)}{\sum_{v,n'}q(v,n',f)}Y(n,f),\qquad f_0(v\mid n,f)=\frac{q(v,n,f)}{\sum_{v'}q(v',n,f)}.$$
proof: For leaf $i$, $m_i(t)=\mathbf1_{\{t=x_i\}}$. At internal node $i$ with children $D_i$ and child-vector law $K_i$, $m_i(t)=\sum_y K_i(y\mid t)\prod_{j\in D_i}m_j(y_j)$ by fresh draws (@meaning.R2). $q=\sum_t\pi(t)m_{\rm root}(t)$. Normalise on $v$ for $f_0$ and on $n$ after summing out $v$ for @D2.

### Clm C10 — memorisation under a finite reference law
uses: @D1 @D2 @D3 @D4
$N=|\operatorname{supp}Q|\Rightarrow r\le\min(N-1,|K|-1)$.
$x\mapsto x_{F_c}$ injective on $\operatorname{supp}Q\Rightarrow\forall g:g^\top Bg>0,\ R_c(g)=1$.
proof: $\sum_xQ(x)Y(x)=0$ and $\mathbf1^\top Y(x)=0$ (@D1). $L\subseteq\operatorname{span}\{Y(x):Q(x)>0\}$ (@D3–@D4). Singleton cells imply $U_c=Y$ (@D2), hence $A_c=B$.

### Clm C11 — pinning can change the stationary answer
uses: @D1 @D2 @D3 @D6 @C6 @meaning.D6 @meaning.D7
$P=\{0,1,2\},\ V=K=\{-1,+1\},\ (X_0,X_1,X_2)=(R,B',A')$. Independent random orders (@meaning.D6), uniform start (@meaning.D7), $W\subseteq\{2,3,\ldots\}$ finite nonempty.
$f_2(+1\mid R,B')=1/2,\quad f_1(A'\mid R,A')=3/4,\quad f_0(B'\mid B',A')=3/4$.
Take $Q$ to be the free chain's stationary context law immediately before the receiver update. For $S=F_2=\{2\}$, $a=\pm1$,
$$Q(B'=a\mid A'=a)=5/8,\qquad L_{S,a}(B'=a)=3/4$$
at stationarity. With $g$ reading the log odds of $+1$ against $-1$, $R_2(g)=1/16$, whereas $\operatorname{Var}_Q(g^\top\widetilde U_S)/(g^\top Bg)=1/4$.
proof: A sweep uses each site once. The far bit is fair initially and after every free sweep. If $A'$ updates before $B'$, the match probability at sweep end is $3/4$. Otherwise the new $A'$ is independent of $B'$, giving $1/2$. Thus the end probability is $5/8$.
Before the next receiver visit, the context has undergone zero, one or two updates with equal probabilities. Zero and two give $5/8$. One gives $(1/2+3/4)/2=5/8$. Sign symmetry gives the same conditional match for either sign of $A'$. With $A'$ pinned, after the first sweep every visit has match probability $3/4$. Thus any window starting at sweep two suffices for both context laws.
By @D1 the centred log odds are $z=B'\log3$. @D2 gives $u=A'\log3/4$ and @D6 gives $b=A'\log3/2$. Divide both second moments by $(\log3)^2$ (@D3). The prediction score of @C6 is $1/16-1/16=0$.

### Clm C12 — comparison of two prediction scores
uses: @C6 @D3 @D4
Fix matched pairs $(s_i,f_i)_{i=1}^m$ of positive-variance contrasts, $m>0$. For each $g,c$ let $b_{gc}$ depend only on $X_{F_c}$. Define $T_{gc}=1-\mathbb E_Q[(g^\top Y-b_{gc})^2]/(g^\top Bg)$, $e_{gc}=\mathbb E_Q[(g^\top U_c-b_{gc})^2]/(g^\top Bg)$.
For $M\in\{R,T,e\}$ put $\Delta_M=m^{-1}\sum_{i=1}^{m}\sum_{c\in G}w_c[M(s_i,c)-M(f_i,c)]$, where $R(g,c)=R_c(g),\ T(g,c)=T_{gc},\ e(g,c)=e_{gc}$.
$\Delta_R=\Delta_T+\Delta_e$. If $|\Delta_e|\le\epsilon$ then $\Delta_T>\epsilon\Rightarrow\Delta_R>0$.
proof: @C6 gives $R_{gc}=T_{gc}+e_{gc}$. Sum with signed weights. $e_{gc}\ge0$ alone imposes no ordering on the two errors.

### Clm C13 — consistency between successive reaches
uses: @D1 @D2 @D6 @C6
Fix $J=S_0\supset S_1\supset\cdots\supset S_m$, $g\in\mathbb R^K$. Put $E_j h=\mathbb E_Q[h\mid X_{S_j}]$, $z=g^\top Y$, $b_j=g^\top\widetilde U_{S_j}$, $d_j=b_j-E_j b_{j-1}$ for $1\le j\le m$.
$$b_j-E_j z=\sum_{i=1}^j E_j d_i,\qquad
\max_{\operatorname{supp}Q}|b_j-E_j z|\le\sum_{i=1}^j\max_{\operatorname{supp}Q}|d_i|.$$
Thus $(\forall j,\ b_j=E_jz)\iff(\forall j\ge1,\ d_j=0)$ on support.
proof: $b_0=z$ since pinning $J$ fixes the full context (@D6). For $i\le j$, $E_j E_i=E_j$ by regrouping the finer cells of @D2 inside each coarser cell. Hence $E_jd_i=E_jb_i-E_jb_{i-1}$. Telescope using $E_jb_j=b_j$. Each conditional mean is a convex combination. Conversely $b_i=E_i z$ at every step implies $d_i=0$. All $E_j$ use the same $Q$, even when the predictors come from different chains (@C6).

### Asm A1 — linguistic interpretation of persistence
uses: @D1 @D3 @D4 @C6 @C12
regime: Fix $Q,K,G,w$ and $m\ge1$ matched pairs $(s_i,f_i)$ of sense and surface-form contrasts independently of measured persistence. Require positive $B$-variance for each contrast. Use evaluation sentences disjoint from fitting and selection.
$\delta=m^{-1}\sum_{i=1}^m\sum_{c\in G}w_c[R_c(s_i)-R_c(f_i)]>0$.
Falsifier: population $\delta\le0$. For inference via prediction scores, control differential prediction error (@C12) and sampling uncertainty.

### Obs O1 — finite ring calculation
uses: @C1 @C3 @C4 @C7 @C8
source: [[agent/log#2026-12-13 · decision · Persistence of candidate contrasts|population checks]], `agent/check_modes.py`, ring()
status: checked
Use all 30 candidates, a uniform stationary law and $P=0.7(I/2+(L+L^\top)/4)+0.3\,\mathbf1\mathbf1^\top/30$ with $L$ a cyclic shift. Weight reaches $2,4,8$ equally. Summation over the $30^2$ boundary pairs at each reach in float64 gives a leading pair with common eigenvalue $0.24924182$ and span of $\sin(2\pi v/30),\cos(2\pi v/30)$. The cosine profile is $(0.58193329,0.15720103,0.00859114)$. For $\cos(22\pi v/30)$ at reach two, persistence is $0.02865919$ while the variance ratio for the log of the averaged probabilities is $3.03561641$, relative to the same full score.

### Obs O2 — finite tree calculation
uses: @C1 @C3 @C4 @C5 @C9
source: [[agent/log#2026-12-13 · decision · Persistence of candidate contrasts|population checks]], `agent/check_modes.py`, tree()
status: checked
Use eight ordered leaves with the fourth as receiver, independent children given the parent, three states, uniform root and transition rows $(.84,.12,.04),(.12,.60,.28),(.04,.28,.68)$. Weight reaches $2,3,4$ equally. Summing all $3^8$ leaf assignments in float64 gives eigenvalues $0.35004927$ and $0.01221082$. The two modes reconstruct the update from revealing the left neighbour given $F_2$ to numerical precision.
