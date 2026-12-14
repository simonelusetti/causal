# Persistence after editing a free history — formal
Target: @C1, @C2

### Def D1 — matched edit chains
uses: @staged.D1 @staged.D2 @conditioning.D1 @conditioning.D5 @conditioning.C12
signature: Reuse the complete staged $(m,n,t)=(64,4000,1)$ sample, its original iid outer pairs, frozen 32 contrasts, free histories $\omega_0$ and matched ordinary and conditional scores $b,d$. $S=F_2$, $Q=Q_1$. For each unit run @conditioning.D5 from two copies of $\omega_0$ with $\rho\in\{0,1/4\}$ and independent new streams. Observe $z_{\rho,j}$ after $j\in J=\{2,4,8,16,32,64\}$ attempted transitions. Both chains start at $z_0$. All contrasts share the trajectories. Primary comparison is is/are at $(1/4,64)$ against staged. Secondary analyses share observations.

### Def D2 — paired measurements
uses: @D1 @conditioning.C6 @conditioning.C9 @conditioning.C13
signature: For a unit and its independent mate (prime), let $v=(z_0-z_0')^2/2$, $h=(d-d')^2/2$, $e=((z_0-b)^2+(z'_0-b')^2)/2$ and
$$s_{\rho,j}=\big[(z_{\rho,j}-z_0)^2+(z'_{\rho,j}-z'_0)^2\big]/4.$$
Write $V=\mathbb E v>0$, $B=\mathbb E e$, $H=\mathbb E h$, $G_{\rho,j}=\mathbb E s_{\rho,j}$. Count proposals, acceptances, changed hidden endpoints, changed orders and masked sequence evaluations separately. Keep every rejection and self-transition.

### Clm C1 — fixed lower bound and paired improvement
uses: @D1 @D2 @conditioning.C6 @conditioning.C11 @conditioning.C12 @conditioning.C13
For each contrast and even lag,
$$1-B/V\le R\le U_{\rho,j}=1-G_{\rho,j}/V,\qquad
U_{\rho,j}-(1-B/V)=(B-G_{\rho,j})/V.$$
Staged upper minus edit upper is $\mathbb E[h-v+s_{\rho,j}]/V$. Local upper minus mixed upper is $\mathbb E[s_{1/4,j}-s_{0,j}]/V$.
proof: The staged ordinary batch is independent of the free history given the visible words. Apply @conditioning.C6 and @conditioning.C11. Each edit arm has the required conditional initial law by @conditioning.C12, so $G_{\rho,j}=D_{j/2}$ in @conditioning.C13. Subtract the bounds. All readings have unbiased pair means under repeated full sampling. Ratios of sample means need not be unbiased. Holding $b$ fixed isolates changes in the upper bound. A residual gap combines predictor error and remaining conditional covariance.

### Clm C2 — interpretation of the pilot
uses: @D1 @D2 @C1 @precision.C1 @conditioning.C9 @conditioning.C13 @conditioning.C14
For a fresh fixed comparison with score range length $D$, the ranges of $v,e,s$ have widths at most $r=(D^2/2,D^2,D^2/2)$. With limits $(V^\pm,B^\pm,G^\pm)=(\bar v,\bar e,\bar s)\pm r\sqrt{3/(4n\delta)}$ and $V^->0$, a conservative enclosure is
$$[\max(0,1-B^+/V^-),\ \min(1,1-\max(0,G^-)/V^+)].$$
Return $[0,1]$ for unresolved variance or conflicting limits. No fresh confirmation from already inspected data.
proof: The staged predictor lies in the same interval by convexity (@precision.C1). Bound each squared difference, then use the midpoint, independent-pair and union arguments of @conditioning.C9. On simultaneous coverage apply @C1. Pair-level standard errors describe repeat-sampling variability. Reused data make screens exploratory. Improvement of at least $0.10$ is the working decision scale, separate from a total width of $0.10$. Order preservation can leave a strict gap (@conditioning.C14). High acceptance or an empirical plateau cannot certify mixing (@conditioning.C13).
