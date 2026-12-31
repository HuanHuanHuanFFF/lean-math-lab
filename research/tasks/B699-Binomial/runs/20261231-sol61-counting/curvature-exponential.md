# A valid exponential replacement using interval curvature

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. Pure combinatorial inequalities. This reuses the zero-sum transport argument to replace a false nonlinear guess by a statement with explicit, verifiable hypotheses. The finite semiconvex Jensen theorem is Lean-certified in [DiscreteCurvature.lean](DiscreteCurvature.lean) over any linearly ordered field. The two-block binomial exponential bound, endpoint curvature reduction, full finite convolution/column certificate and a strict-advantage example are also fully Lean-certified in [CurvatureExchange.lean](CurvatureExchange.lean), directly with rational powers and no logarithms. The arbitrary-q real-logarithm application and asymptotic summation below remain paper proofs, not claimed Lean-certified. The mechanism is a classical discrete-convexity consequence; no new local CLT or priority is claimed.

## The interval hypothesis that the false upgrade lacked

Let a_m>0 for integer lo≤m≤hi, and choose an integer k in that interval. Suppose

\[
\frac{a_{m-1}a_{m+1}}{a_m^2}\ge\rho>0
\quad(\mathrm{lo}<m<\mathrm{hi}).
\tag{1}
\]

For any legal zero-sum integer vector z, define E=∑z²/2. Then

\[
\boxed{\frac{\prod_a a_{k+z_a}}{a_k^q}\ge\rho^E.}
\tag{2}
\]

E is an integer, but the paper proof also interprets the power through real exponentiation. Unlike the disproved guess, (1) controls **every curvature point in the visited interval**, not only m=k.

Proof: set f(t)=log a_{k+t} and L=−log ρ. Condition (1) is exactly f(t+1)−2f(t)+f(t−1)≥−L. The finite semiconvex Jensen inequality gives

\[
\sum_a f(z_a)-qf(0)\ge-L\sum_a z_a^2/2.
\]

Exponentiation proves (2). A direct discrete proof subtracts (log ρ)t²/2 from f(t), obtaining a convex sequence, then takes its piecewise-linear convex extension and applies Jensen at mean zero. The Lean proof instead telescopes finite slope differences along the existing zero-sum transport induction, so it does not assume a globally defined convex extension. □

## Explicit binomial curvature, including endpoint choices

For a_m=binom(j,m), 1≤m<j,

\[
\rho_m=\frac{\binom j{m-1}\binom j{m+1}}{\binom jm^2}
 =\frac{m(j-m)}{(m+1)(j-m+1)}
 =1-\frac{j+1}{(m+1)(j-m+1)}.
\tag{3}
\]

For an integer radius R≥1, 0<k<j, let

\[
a=\max(1,k-R+1),\qquad b=\min(j-1,k+R-1),\qquad
\rho_* = \min(\rho_a,\rho_b).
\]

The interval contains k, so a≤b. The denominator D(m)=(m+1)(j−m+1) is concave; D(m)≥min(D(a),D(b)) on a≤m≤b. Therefore ρ_m≥ρ* at every required interior point, and every legal zero-sum vector with |zₐ|≤R satisfies

\[
W(z)\ge\rho_*^{E(z)}.
\tag{4}
\]

This remains valid when some selected indices are zero or j: only interior curvature points occur. One must not substitute ρ_k for ρ* unless its lower-curvature condition is actually true on the whole interval. The earlier q=2 counterexample j=14,k=6,z=(2,−2) violates precisely that substitution, not (4).

## Finite convolution certificate

Any finite set S of legal zero-sum vectors with |zₐ|≤R gives

\[
\frac{\binom{qj}{qk}}{\binom jk^q}\ge\sum_{z\in S}\rho_*^{E(z)}.
\tag{5}
\]

Both ρ* and E are exact rational/integer quantities. For q=2, S={(r,−r):−h≤r≤h} with h≤min(k,j−k) gives the readily reproducible expression

\[
1+2\sum_{r=1}^h\rho_*(j,k,h)^{r^2}.
\]

Unlike the positive-part quadratic estimate, (5) retains a genuine exponential profile, while paying explicitly for the interval's worst curvature. It is not uniformly stronger than the linear estimate for every small parameter choice; compare actual certificates rather than assume dominance.

### A fully certified finite advantage over every quadratic band

Take j=28, i=18, k=10 and h=3. The endpoint curvature is ρ*=160/189. Its exponential margin is

\[
M_{\exp}=1+2[(160/189)+(160/189)^4+(160/189)^9]>4.
\]

Column transport costs exactly ((2j−i)/(i+1))^δ=2²=4 for δ=2. Thus it certifies

\[
\binom{28}{18}^2<\binom{56}{18}.
\]

In contrast the **best** sharp quadratic-band margin, over every nonnegative integer width h, is only

\[
1+2h-\frac{29}{209}\frac{h(h+1)(2h+1)}3
\le\frac{755}{209}<4,
\]

with its maximum at h=2. The entire exponential derivation, endpoint checks, transported comparison, and the all-width quadratic obstruction are kernel-certified, not inferred from a finite width search. This is a strict improvement of that counting certificate, not a new common-prime theorem. It does not show that the exponential certificate dominates every other proof method.

## Recovering the full fixed-dimensional prefactor

Fix q≥2 and k/j→α∈(0,1), and put v=k(j−k)/j. For fixed H>0 choose R=⌈H√v⌉. Uniformly on that interval,

\[
\log\rho_*=-1/v+O_{\alpha,H}(j^{-3/2}).
\]

Indeed D(k)=k(j−k)+j+1=jv+O(j), changing m by O(√j) changes D by O(j^(3/2)), and log(1−u)=−u+O(u²) with u=O(1/j). Consequently, for ‖z‖≤H√v,

\[
\rho_*^{E(z)}=\exp[-\|z\|^2/(2v)](1+O_{q,\alpha,H}(j^{-1/2}))
\]

uniformly. Summing on the root lattice, whose covolume is √q, and taking a Riemann sum yields a lower prefactor equal to the Gaussian integral truncated at radius H. First take liminf as j→∞, then let H→∞. This proves

\[
\liminf\frac{\binom{qj}{qk}/\binom jk^q}{(2\pi v)^{(q-1)/2}/\sqrt q}\ge1.
\tag{6}
\]

The complementary limit follows independently from Stirling. Thus the curvature certificate recovers the **full** fixed-dimensional leading constant, unlike the linear positive-part certificate, whose limiting retained fraction is only 1/Γ((q−1)/2+2). No exchange of growing-dimension limits is asserted. No quantitative finite cutoff is inferred from the two successive limits without an additional error analysis.

## Sources and evidence

Classical background: [Saumard and Wellner, *Log-concavity and strong log-concavity: a review*, Statistics Surveys 8 (2014), 45–114, DOI 10.1214/14-SS107](https://projecteuclid.org/journals/statistics-surveys/volume-8/issue-none/Log-concavity-and-strong-log-concavity-A-review/10.1214/14-SS107.full). This primary review distinguishes ordinary and strong log-concavity; our hypothesis is a **lower** bound on log second differences, the reverse direction from the usual strong-log-concavity upper-curvature assumption. The exact statement (2) here is independently derived from elementary discrete convexity, not attributed verbatim to that review. [NIST DLMF §5.11](https://dlmf.nist.gov/5.11) supplies Stirling for the independent asymptotic comparison.

`verify-curvature-exponential.py` checks exact integer/rational binomial curvatures, endpoint minima, and (4) without using logarithms or the Lean slope proof. It preserves explicit failures of replacing the interval minimum by the center curvature. These finite checks do not certify all real-logarithm or asymptotic steps.

## An explicit growing window, not merely successive limits

There is also an explicit sequence of exact finite certificates that is asymptotically sharp. Let ℓ_j=⌊log₂j⌋+1 (integer bit length), and choose

\[
R_j=\left\lceil\sqrt{v\ell_j}\right\rceil,\qquad
S_j=\{z\in\Lambda:|z_a|\le R_j\},\qquad
L_j=\sum_{z\in S_j}\rho_*(j,k,R_j)^{E(z)}.
\]

For large j all of S_j is legal. If necessary for small j, simply intersect S_j with the legal domain. Then, for fixed q and k/j→α∈(0,1),

\[
\boxed{L_j\sim\frac{(2\pi v)^{(q-1)/2}}{\sqrt q}.}
\tag{7}
\]

The uniform logarithmic error on S_j is now

\[
\left|E(z)\bigl(\log\rho_*+1/v\bigr)\right|
 =O_{q,\alpha}\left(\frac{(\log j)^{3/2}}{\sqrt j}\right)=o(1).
\]

Indeed R_j=O(√(j log j)), curvature changes by O(R_j/j²), and E≤qR_j²/2. Hence every summand is its Gaussian counterpart times 1+o(1), uniformly. The mesh v^(−1/2) tends to zero and the rescaled coordinate window tends to infinity. Standard Gaussian lattice Riemann sums converge to the full integral; alternatively, fixed compact windows give the liminf, while (5) and Stirling give the matching limsup. This proves (7). All selected radii and finite summands are integers/rationals; real logarithms occur only in the asymptotic analysis.

For comparison with binom(qj,i)/binom(j,i)^q, put k=j−i and δ=qk−i≥0. The exact finite sufficient certificate is

\[
L_j\left(\frac{i+1}{qj-i}\right)^\delta>1.
\tag{8}
\]

This uses the existing column-transport inequality, already Lean-certified separately. In the threshold window δ=O(log j), the transport bound differs from the true column ratio by 1+O((log j)²/j). Consequently the lower estimate in (8) divided by the true comparison ratio tends to one uniformly in a bounded window about its crossing.

An implication stronger than an unspecified O(1) threshold error follows: if T_q(j) is the first true strict-success column, and T_cert(j) is the first column certified by this growing-window rule (using the elementary short-domain theorem beyond δ=0), then

\[
T_q(j)\le T_{\rm cert}(j)\le T_q(j)+1
\quad\text{for all sufficiently large j, fixed q}.
\tag{9}
\]

The first inequality holds because the certificate is sound. For the second, the exact adjacent comparison ratio near the crossing tends to q^(q+1)>1. Thus the column after T has a fixed positive multiplicative margin, while the certificate's relative loss tends to zero. This is an eventual assertion, not a computed universal cutoff, and it does not guarantee hitting T itself when the true ratio at T is arbitrarily close to one. It concerns only the binomial counting comparison, not an expanded common-prime domain.
