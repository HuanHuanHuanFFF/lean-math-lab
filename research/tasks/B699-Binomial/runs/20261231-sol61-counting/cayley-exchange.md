# A published rational mode bound, an elementary proof, and finite reuse

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is a **reuse and finite Lean certification of known mathematics**, not a new originality claim. It is a pure binomial comparison; no common-prime conclusion follows.

## Source and boundary

Neven Elezović, *Asymptotic expansions of gamma and related functions, binomial coefficients, inequalities and means*, Journal of Mathematical Inequalities 9(4) (2015), 1001–1054, [DOI 10.7153/jmi-09-81](https://doi.org/10.7153/jmi-09-81), [publisher PDF](https://files.ele-math.com/articles/jmi-09-81.pdf), §7.8, equation (7.41) and Theorem 7.8, reproduces a Burić–Elezović (2013) bound for the ratio to the central binomial coefficient. The survey also develops gamma-ratio asymptotics and shifted expansions; centered moment expansions should therefore not be presented as an original general technique. We use the finite non-strict inequality below, independently proved; r=0 and r=1 are exact, so we do not import a displayed strict sign without its boundary qualifications. We have not audited all continuous-parameter claims of that source.

For integers 0≤r≤x, put

\[
F(x,r)=\prod_{t=0}^{r-1}\frac{x-t}{x+t+1}
=\frac{\binom{2x}{x-r}}{\binom{2x}x}.
\]

The known rational estimate is

\[
\boxed{F(x,r)\ge\frac{2x+1-r^2}{2x+1+r^2}.}\tag{1}
\]

We independently certify its finite-product version, including all legal endpoints, in [CayleyExchange.lean](CayleyExchange.lean).

## Elementary proof, avoiding gamma functions

Write C_d(a)=(d−a)/(d+a). For d>0 and a,b≥0,

\[
C_d(a)C_d(b)-C_d(a+b)
=\frac{2ab(a+b)}{(d+a)(d+b)(d+a+b)}\ge0.\tag{2}
\]

The t-th factor in F(x,r) is C_(2x+1)(2t+1). All these factors are nonnegative in the legal range. Iterating (2), and using the sum of the first r odd numbers, gives (1). The induction remains valid when its proposed lower bound becomes negative. This proof uses neither Stirling approximation nor real-parameter continuation.

## Noncentral two-block exchange

Let 0≤k≤j and 0≤r≤min(k,j−k). Exact recurrence gives

\[
\frac{\binom j{k-r}\binom j{k+r}}{\binom jk^2}=F(k,r)F(j-k,r).
\]

Define B(x,r)=max(0,(2x+1−r²)/(2x+1+r²)). Nonnegative multiplication now yields the useful finite estimate

\[
\boxed{\frac{\binom j{k-r}\binom j{k+r}}{\binom jk^2}\ge B(k,r)B(j-k,r).}\tag{3}
\]

**Clip each factor before multiplying.** Clipping just the final product is false: for j=10,k=5,r=5, both un-clipped factors are negative, their product is 49/324, but the true ratio is 1/63504. The Lean theorem uses the separate maxima, not an implicit small-radius assumption.

At r=1, (3) is exact and reproduces the sharp quadratic coefficient. At larger radii it can be much stronger than the linear quadratic-potential estimate. For j=14,k=6,r=2 it gives 39/119, below the true 1/3 but above the clipped quadratic bound 1/21.

Summing (3) over a legal Vandermonde band is valid. At j=28,k=10, the full positive rational margin is 42621533739/9662190175>4; it supplies another explanation of the strict comparison previously certified by the interval-curvature band. It does not overturn the sharpness of the linear coefficient: a nonlinear bound contains more information.

## Verification and limits

`verify-cayley-exchange.py` checks 4,950 parameter pairs and 89,525 legal terms, using exact integers and fractions. It records 19,809 strict improvements over the clipped sharp quadratic estimate; this is a finite comparison, not a dominance theorem. The finite-product bound, exact normalized-exchange splitting, endpoint equality and a strict-advantage example are Lean-certified. The general band sum in this note is a paper consequence plus exact rational evaluation, not a separate general Lean band theorem.

This discovery changes how we assess today's evidence: some useful nonlinear strength is already published and should be reused rather than counted as a novel breakthrough. Priority of the other newly assembled finite certificates remains unconfirmed.
