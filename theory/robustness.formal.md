# Does persistence depend on the scan? — formal
Target: @C1, @C2, @C3, @C4

### Def D1 — family of constructions
uses: @meaning.D2 @meaning.D6 @conditioning.D1 @conditioning.C1 @conditioning.C2 @modes.D1 @modes.D3
signature: Fix positive spot laws $F$, sites $P$, receiver $0$, candidates, scalar score $z=g^\top Z\in[l,l+D]$, retained sites $S$. A scan $r$ draws an independent permutation each sweep from a fixed distribution independent of the sentence. Write $T_r,H_r$ for the complete sweep and independent prefix before site 0, $\pi_rT_r=\pi_r$, $Q_r=(\pi_r H_r)_J$ with $J=P\setminus\{0\}$. Existence and uniqueness by @conditioning.C1–@conditioning.C2. For $A\in\{\varnothing,S\}$ put
$$h_{A,b}(x)=(z(x_J)-b(x_A))^2,\quad b:V^A\to[l,l+D],\quad M_r(A)=\min_b\pi_r H_r h_{A,b}.$$
$V_r=M_r(\varnothing)>0,\ N_r=M_r(S),\ R_r=1-N_r/V_r$.

### Def D2 — single-site discrepancy
uses: @D1 @meaning.D3 @meaning.D6
signature: Choose one full-support reference row $p$ on sentences, common to all scans. For site kernel $T_i$ and test $h$, set
$$d_i(h)=p(T_i-I)h=\mathbb E_{p_{-i}}\sum_v[f_i(v\mid X_{-i})-p(v\mid X_{-i})]h(X_{-i},v).$$
$\epsilon_i=\sup_{x_{-i}}\operatorname{TV}(f_i,p_i)$ where $p_i$ is the corresponding conditional. Thus $|d_i(h)|\le\epsilon_i\,\operatorname{osc}h$ with $\operatorname{osc}h=\max h-\min h$. One draw from $p$ and a redraw at $i$ give an unbiased paired difference for a fixed test.

### Clm C1 — a reference from spot odds
uses: @D1 @D2 @meaning.D2 @meaning.S1 @meaning.L3
Fix anchor tokens and an order of the sites. For a single-site change $x\to y$ at $i$ assign edge value $\log[f_i(y_i\mid x_{-i})/f_i(x_i\mid x_{-i})]$. Let $c_{ij}$ be the largest absolute difference of path sums for changing $i,j$ in opposite orders, over backgrounds and old and new values. Set $p(x)\propto\exp L(x)$ where $L(x)$ sums the edges from the anchor to $x$ in the fixed order. Then
$$\epsilon_i\le\min(1,\tfrac14\sum_{j\text{ after }i} c_{ij}).$$
proof: Append an $i$-change to the canonical path. Move it left across every later site at cost at most $c_{ij}$ per swap and combine the two consecutive $i$-changes by addition of log odds. Thus at fixed background the oscillation of $\log(p_i/f_i)$ is at most that sum. Tilt $f_i$ by $\exp(s\log(p_i/f_i))$ and normalise for $0\le s\le1$. The derivative of any event probability is its indicator's covariance with the log ratio, bounded by the event probability times its complement times the oscillation (condition on the event). Integrate and maximise. The squares test the interaction in @meaning.L3. Sampled squares alone do not upper-bound their maximum.

### Clm C2 — propagate only discrepancies visible to the score
uses: @D1 @D2 @conditioning.C1 @conditioning.C2
For $m\ge0$ let $(i_1,\ldots,i_L)$ be the random schedule of $m$ complete sweeps then a fresh prefix under scan $r$. Write $P_{>j}=T_{i_{j+1}}\cdots T_{i_L}$, empty product $I$. For any test $h$,
$$|\pi_r H_r h-p h|\le B_r(h;m):=\left|\mathbb E_{\rm schedule}\sum_{j=1}^L d_{i_j}(P_{>j}h)\right|+\operatorname{osc}(T_r^m H_r h).$$
Also, for $\alpha_r=\sum_y\min_x T_r(x,y)>0$,
$$|\pi_r H_r h-p h|\le\operatorname{osc}(h)(1+1/\alpha_r)\sum_i\epsilon_i.$$
proof: Expand the product minus $I$ as $\sum_j(T_{i_j}-I)P_{>j}$. Its average against $p$ gives $p(T_r^m H_r-I)h$. The remaining term $(\pi_r-p)T_r^m H_r h$ is bounded by the oscillation. For the second bound apply @D2 within a prefix and within one sweep. Expand $p(T_r^m-I)H_r h$ by whole sweeps. By the common row mass in @conditioning.C2, $\operatorname{osc}(T_r^j H_r h)\le(1-\alpha_r)^j\operatorname{osc}h$. Sum the geometric series and let $m\to\infty$.

### Clm C3 — scan sensitivity of persistence
uses: @D1 @C1 @C2 @conditioning.C8 @modes.C6
Let $E_r(A)$ bound $\sup_b|\pi_r H_r h_{A,b}-p h_{A,b}|$. Valid choices include $\sup_b B_r(h_{A,b};m)$ or $D^2(1+1/\alpha_r)\sum_i\epsilon_i$ with @C1. For scans $r,s$,
$$|R_r-R_s|\le\min\left(1,\frac{\sum_{A=\varnothing,S}(E_r(A)+E_s(A))}{\max(V_r,V_s)}\right),$$
counting both terms even for empty $S$. Thus if all $E_r(A)\le e$ and all $V_r\ge v>0$, the spread is at most $4e/v$.
proof: The conditional mean minimises each risk by @modes.C6 and lies in the prescribed interval. A uniform change of at most $E_r(A)$ changes the minimum by at most that amount. Compare the two minima through the same reference. If $V_r\ge V_s$, multiply the ratio difference by $V_r$ and bound by $|N_r-N_s|+(N_s/V_s)|V_r-V_s|$ as in @conditioning.C8. Exchange scans otherwise. The first certificate compares only score losses. It needs no small total variation between the two populations.

### Clm C4 — dependence and irrelevance in the same model
uses: @D1 @D2 @C2 @C3 @modes.C11
Use the binary triple $(0,1,2)$ of @modes.C11 with signs $(R,B,A)$, $S=\{2\}$, $z=B$ (receiver log odds divided by $\log3$). Keep the fair far redraw and receiver copying $B$ with probability $3/4$. Let site 1 copy $A$ with probability $1/2+\eta$, $0\le\eta<1/2$. For repeated orders $r=(0,1,2)$ and $s=(0,2,1)$,
$$R_r=0,\quad R_s=4\eta^2.$$
proof: Both read before the sweep. In $r$ the new far sign is fair and independent of the new near sign. In $s$ the near sign copies the new far sign. At stationarity both signs are marginally fair, $V_r=V_s=1$, and the conditional near means are $0,2\eta A$. At $\eta=1/4$ this gives $0,1/4$ versus $1/16$ for the uniform random scan in @modes.C11.
For uniform reference $p$ and $m=2$, the final law of $(B,A)$ forgets its start for both orders. Hence the oscillation remainder vanishes. The constant-prediction losses agree, as do all $r$ losses with $p$. For $s$ the change in loss is $-4\eta\,\mathbb E_p[A b(A)]$, so @C3 gives $\min(1,4\eta)$. At $\eta=0$ the receiver still depends on the near sign while the reverse conditional ignores the receiver, yet this discrepancy has no effect on persistence.
