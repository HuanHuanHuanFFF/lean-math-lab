# A nonlinear energy-only bound at central binomial columns

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. Independent pure-counting extension prompted by the published rational two-block bound. **Priority is unconfirmed.** The finite theorem and its comparison with the earlier sharp linear estimate are fully Lean-certified in [CentralCayley.lean](CentralCayley.lean). This is not a prime-divisor result or a solution of Erdős #699.

**Later refinement:** [the exact gap-condition note](gap-condition.md) replaces the initial central restriction by a sharp all-dimension parameter criterion, proves the universal band seven, and supplies infinite offset-eight counterexamples. The present theorem remains a separately certified base case.

## Statement

Let q≥0, 0<k<j and |j−2k|≤1. For any legal integer vector z∈Z^q satisfying Σzₐ=0 and 0≤k+zₐ≤j, set

\[
E=\tfrac12\sum_a z_a^2,\quad
W=\frac{\prod_a\binom j{k+z_a}}{\binom jk^q},\quad
D=2k(j-k)+j+1,\quad N=j+1.
\]

Then

\[
\boxed{W\ge\frac{D-NE}{D+NE}.}\tag{1}
\]

The denominator is always positive, and the assertion remains valid when the numerator is negative. Equivalently, W≥(1−θE)/(1+θE), with θ=N/D. This coefficient is best possible for an energy-only bound of this rational form whenever a unit exchange exists: E=1 attains equality, and the rational expression decreases strictly with θ. q=0 or q=1 are degenerate and do not support that optimality claim.

## Why centrality is an actual hypothesis

The local forward transfer factor at a common base k is

\[
F=\frac{(b-u)(a-v)}{(a+u+1)(b+v+1)},
\quad a=k,\ b=j-k,\ u,v\ge0,
\]

and its energy increment is e=u+v+1. Put P=(a+u+1)(b+v+1), Q=(b−u)(a−v). We have P−Q=Ne and

\[
P+Q-D=u(b-a+1)+v(a-b+1)+2uv.
\]

The last expression is nonnegative when |a−b|≤1. Hence

\[
F-\frac{D-Ne}{D+Ne}
=\frac{Ne(P+Q-D)}{P(D+Ne)}\ge0.
\]

The common center may be even or odd; exact equality j=2k is not needed.

The restriction cannot simply be dropped. At j=17,k=3,q=3 and final coordinates x=(1,4,4), E=3 and W=49/160, but the proposed unrestricted right side is 4/13>49/160. This counterexample is independently checked by exact arithmetic and Lean. It disproves the naive unrestricted extension, not every possible refinement for skew columns.

## The global product step

For C_D(t)=(D−t)/(D+t), nonnegative a,b satisfy

\[
C_D(a)C_D(b)\ge C_D(a+b).
\]

Use the existing zero-sum transport induction, but keep this rational information rather than discarding the product cross terms. If NE≥D, (1) follows from W≥0. Otherwise every predecessor has smaller energy and a nonnegative rational lower bound; multiplication preserves the comparisons, and the displayed inequality sums the local energy costs. This proves (1) without an assumption about small displacements or dimension. The Lean proof handles the sign split explicitly.

## It strictly improves the linear estimate

Write C=N/[(k+1)(j−k+1)]. Exact algebra gives

\[
\frac{D-NE}{D+NE}-(1-CE)
=\frac{N^2E(E-1)}{(k+1)(j-k+1)(D+NE)}.
\]

Every nonzero integer zero-sum vector has E≥1. Thus the rational bound never loses the previous sharp linear bound on legal states; it is strictly stronger if E>1. At E=0 or E=1 they agree. The coefficient of the first-order loss was already optimal; improvement comes from retaining nonlinear information, not from claiming a smaller linear coefficient.

## One-dimensional convolution consequence (paper-level)

When j=2k and q=2, E=r². Summing the positive part of (1), with both signs of r, gives a valid Vandermonde lower certificate. A Riemann sum gives

\[
\sum_{r\in\mathbb Z}\left(\frac{D-Nr^2}{D+Nr^2}\right)_+
\sim\sqrt{k}(\pi-2),
\]

while the exact convolution ratio is asymptotic to √(πk/2). The retained fraction is therefore √(2/π)(π−2), approximately 0.911, compared with 1/Γ(5/2), approximately 0.752, for the positive sharp-linear ball. This asymptotic consequence is paper-proved, not Lean-certified, and is not an optimal two-block theorem: the known factorized bound B(k,r)^2 in [the literature-reuse note](cayley-exchange.md) can be stronger. The value of (1) is its single energy formula in **all dimensions**, with a sharp unit-exchange parameter.

## Evidence and provenance

`verify-central-cayley.py` independently checks 140,290 legal vectors, including deterministic dimensions 8,16,32. It records 137,726 strict gains over the linear estimate and the explicit noncentral counterexample. These finite tests do not establish the general theorem; the kernel-checked transport proof does.

The Cayley multiplication identity and the two-block rational ratio are classical tools; no novelty is claimed for them. Targeted searches for binomial product/Cayley, multivariate hypergeometric rational mode lower bounds and energy/sum-of-squares ratios did not identify this exact arbitrary-q statement in the sources inspected. That negative search does **not** establish originality. Further probability/combinatorial-inequality literature review would be needed before an originality or publication claim.
