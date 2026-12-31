# A variance-refined centered comparison and a uniform mesoscopic limit

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. Independent pure counting work reusing the earlier centered-factor method. The finite integer criterion (2), including its non-strict hypothesis and strict conclusion on 2≤i<j≤n, is fully Lean-certified in [VarianceRefinement.lean](VarianceRefinement.lean). The real-root asymptotics below remain paper-proved with exact integer checks; no formal asymptotic claim is made. Its inputs are classical reflection pairing, AM–GM and finite Taylor expansions; priority is unconfirmed. No prime-divisor conclusion is inferred.

## A finite improvement of the old centered criterion

Let 2≤i<j≤n, and put

\[
s=(i-1)/2,\quad J=j-s,\quad N=n-s,\quad
a=(i!)^{1/i},\quad V=(i^2-1)/12.
\]

Then

\[
\boxed{\frac{\binom ji^2}{\binom ni}
 \le\left[\frac{J\sqrt{J^2-V}}{aN}\right]^i.}
\tag{1}
\]

In particular N≥J√(J²−V)/a is sufficient for the strict square comparison. This is strictly less demanding than the earlier sufficient threshold N≥J²/a.

Proof: write t_r=r−s, 0≤r<i. Reflection symmetry gives

\[
\prod_r(j-r)=J^i\left[\prod_r(1-t_r^2/J^2)\right]^{1/2}
\]

and the analogous identity with N. All factors are positive. Since N≥J,

\[
\frac{\prod_r(1-t_r^2/J^2)}{\left[\prod_r(1-t_r^2/N^2)\right]^{1/2}}
\le\left[\prod_r(1-t_r^2/J^2)\right]^{1/2}
\le(1-V/J^2)^{i/2}.
\]

The last step is AM–GM and the exact central second moment i^(−1)∑t_r²=V. It is strict for i≥3 because the squared t_r are not all equal. For i=2, the first comparison is strict if n>j. If n=j and i=2<j, (1) need not be strict, but the sufficient condition cannot then hold: J²−V=j(j−1)>2=a², so its required N exceeds J. Consequently the sufficient criterion still implies the strict square comparison for all 2≤i<j≤n. We retain this boundary distinction. □

A completely rational/integer version avoids evaluating roots. Set A=2j−i+1 and B=2n−i+1. The sufficient condition is

\[
\boxed{(i!)^2(12B^2)^i\ge[A^2(3A^2-i^2+1)]^i.}
\tag{2}
\]

The expression in parentheses is positive on the stated domain. All checks can be performed with integers. Squaring the old centered condition and multiplying by 3^i shows that it implies (2), strictly on the right because i²−1>0. Thus this is an actual dominance improvement, not just a different scaling criterion.

## What fixed-column asymptotics do not imply

Let ρ_i(j) be the real root of binom(n,i)=binom(j,i)² using the falling-factorial polynomial for real n≥i−1. The exact integer strict-success row is floor(ρ_i(j))+1.

The earlier O_i(1) gap of the old centered threshold is a **fixed i** assertion. If i→∞ while i=o(j), the absolute gap grows linearly in i; it is not uniformly bounded. Here is a uniform expansion that explains the transition.

Let

\[
M_4=\frac{(i^2-1)(3i^2-7)}{240},\qquad
B_0=J^2/a,\qquad \Delta=B_0-(\rho_i(j)-s).
\]

Uniformly when i≥2 and i/j→0,

\[
\boxed{\Delta=\frac Va+
\frac{M_4-V^2-a^2V}{2aJ^2}
+O\left(\frac{i^6}{aJ^4}\right).}
\tag{3}
\]

For fixed i this improves the former root remainder to O_i(j^(−4)) after the displayed correction; there is no unaccounted 1/J term. In particular, if also i→∞, Stirling gives

\[
\Delta\sim\frac{ei}{12}.
\tag{4}
\]

### Derivation and uniformity

The symmetric t_r eliminate odd Taylor terms. For X≥2s,

\[
\frac1i\log\prod_r(X-t_r)
=\log X-\frac{V}{2X^2}-\frac{M_4}{4X^4}
+O(i^6/X^6),
\]

with an absolute remainder constant because |t_r/X|≤1/2. Coarse falling-factor bounds first give ρ_i(j)−s~B₀, so the same expansion is applicable at the root N. Set N=B₀(1−u). The root equation then gives

\[
\log(1-u)=-V/J^2+(a^2V-M_4)/(2J^4)+O(i^6/J^6).
\]

Initially u=O(i²/J²); expanding the left side once more yields

\[
u=V/J^2+(M_4-V^2-a^2V)/(2J^4)+O(i^6/J^6),
\]

which is (3). The constants are uniform once i/J is sufficiently small. This is not an assertion for i proportional to j.

### An explicit remainder control

The uniformity above can be checked without a formal power-series oracle. For 0≤u≤1/4,

\[
0\le-\log(1-u)-u-u^2/2
=\int_0^u\frac{t^2}{1-t}\,dt\le4u^3/9.
\]

Reflecting the t_r and taking u=t_r²/X² therefore gives, for X≥2s,

\[
0\le\log X-\frac{V}{2X^2}-\frac{M_4}{4X^4}
-\frac1i\sum_r\log(X-t_r)
\le\frac{i^6}{288X^6}.
\]

Here |t_r|≤i/2 supplies the final coarse absolute constant. The derivative of the averaged falling-factor logarithm at N lies between 1/(N+s) and 1/(N−s). Thus the residual O(i⁶/J⁶) in the normalized root equation changes N by O(B₀i⁶/J⁶)=O(i⁶/(aJ⁴)); it is not magnified by an uncontrolled vanishing derivative. The same compact small-i/J range bounds every preceding Taylor remainder uniformly. For the chord equation its derivative is (1−2α)/N+2αN/(N²−s²), between 1/N and 4/(3N) on N≥2s, since 0<α≤1/2. This likewise justifies inversion of the chord expansion in the companion note.

`verify-centered-asymptotics.py` separately pressure-tests both expansions with 90-digit Decimal arithmetic and 180 bisections on 22 fixed/mesoscopic parameter pairs. It is **numerical, not certified interval arithmetic**, and is not the proof of these remainder bounds. The JSON preserves this distinction and normalized residuals.

The correction coefficient can be rewritten as

\[
M_4-V^2-a^2V=V[(i^2-4)/15-a^2].
\]

It is negative: the integral bound log(i!)≥i log i−i+1 gives a≥i/e, and e²<9<15. Thus for each fixed i the old centered gap approaches V/a from below at the displayed order; no global monotonicity in j is asserted.

## How much the variance refinement recovers

The new continuous threshold is

\[
B_{\rm var}=\frac{J\sqrt{J^2-V}}a
=B_0-\frac{V}{2a}-\frac{V^2}{8aJ^2}+O(i^6/(aJ^4)).
\]

It recovers half of the leading old gap. In the mesoscopic regime, the old-to-new threshold saving and the remaining new-to-true gap are both asymptotic to ei/24. This does not make it optimal, but it is a uniform finite improvement obtained by reusing the exact reflection pairing and one AM–GM step.

For integer thresholds, rounding contributes O(1). Therefore the old centered criterion can lose an unbounded number of rows when i grows even though its relative error tends to zero. Fixed-column test tables alone must not be interpreted as a uniform bounded-slack theorem.

## Evidence boundary

`verify-variance-centering.py` compares the exact integer criterion (2) with exact `math.comb` strict-success thresholds and with the original centered criterion, without floating-point decisions. Decimal root approximations, if shown, are explanatory only. The finite checks do not replace the AM–GM proof or the uniform asymptotic analysis. The general finite criterion has now been migrated to the pinned [Mathlib AM–GM library](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/Analysis/MeanInequalities.lean). The proof includes reflection reindexing, the exact second moment, normalized falling-factorial comparison, the i<j strictness boundary, and literal integer powers. The main theorem is `WindmillVarianceRefinement.variance_integer_criterion_nonstrict`; it has no unproved AM–GM assumption and uses only standard axioms. The ratio/square-root presentation and all asymptotic expansions remain paper-level statements unless separately certified.

## It still does not replace the balanced-scale tool

When n=2j and i/j→r, Stirling reduces (2) to

\[
(r/e)^2(2-r/2)^2\ge(1-r/2)^2[(1-r/2)^2-r^2/12].
\]

Its crossing is approximately 0.680518455 (the reproducible numerical root is in the JSON), still larger than the true 2/3 comparison threshold. Thus it improves the old centered constant near 0.69787 but remains complementary to Vandermonde and interval-curvature certificates in the balanced regime. The numerical crossing is explanatory, not an exact finite certificate.

A finite strict-advantage witness in the original short-domain range is (n,i,j)=(15,4,7): the variance criterion certifies the strict square comparison while the old centered condition fails. It obeys 1≤i<j≤n/2, and is included in the Lean theorem `variance_strict_advantage`. This still certifies only the counting comparison, not a new common-prime domain.
