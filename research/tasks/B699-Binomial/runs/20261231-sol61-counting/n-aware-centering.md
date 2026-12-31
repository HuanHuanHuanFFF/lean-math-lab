# An n-aware chord correction removes the fixed-column constant loss

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is pure combinatorial comparison research, extending [variance-centering.md](variance-centering.md). The general result is paper-proved with independent integer checks, not claimed fully Lean-certified. Classical inputs are reflection pairing, AM–GM and the chord inequality for the concave logarithm; priority is unconfirmed.

Use i≥2, i<j≤n and the same s=(i−1)/2, J=j−s, N=n−s, a=(i!)^(1/i), V=(i²−1)/12. Set α=V/(2s²)=(i+1)/(6(i−1)). Then

\[
\boxed{\frac{\binom ji^2}{\binom ni}
\le\left[\frac{J^2-V}{aN}\left(1-\frac{s^2}{N^2}\right)^{-\alpha}\right]^i.}
\tag{1}
\]

All bases are positive. Unlike the previous variance bound, this retains the actual n-dependent denominator correction instead of replacing it by the j-side denominator.

## Proof and exactness at i=2

For t_r=r−s, reflection pairing writes the normalized ratio as

\[
\frac{J^{2i}}{a^iN^i}
\frac{\prod_r(1-t_r^2/J^2)}{\left[\prod_r(1-t_r^2/N^2)\right]^{1/2}}.
\]

AM–GM bounds the numerator product by (1−V/J²)^i. On 0≤x≤s², concavity gives the **lower chord** bound

\[
\log(1-x/N^2)\ge\frac{x}{s^2}\log(1-s^2/N^2).
\]

Summing yields a denominator product at least (1−s²/N²)^(iV/s²), proving (1). The AM–GM step is strict for i≥3. For i=2, t_r²=s²=V for both samples, and **every step is an equality**. Hence this correction gives the exact original square-comparison threshold at i=2, not just an asymptotic estimate. □

Strict comparison follows if the bracket in (1) is <1. Equality must not be silently accepted for i=2: e.g. binom(4,2)²=binom(9,2)=36.

## A finite integer criterion

With A=2j−i+1, B=2n−i+1 and D=3A²−i²+1, a sufficient condition is

\[
\boxed{
(6^i i!)^{6(i-1)} B^{4i(i-2)}
 [B^2-(i-1)^2]^{i(i+1)}
 > D^{6i(i-1)}.}
\tag{2}
\]

This is obtained by raising the strict bracket comparison to 6i(i−1); all factors are positive. A common gcd of the four exponents may be removed before evaluating, so its exact integer implementation need not construct unnecessarily large powers. The factor 6 arises from the ratio between denominators 12 and 2, not a fitted constant.

For i=2 it reduces exactly to 2n(n−1)>j²(j−1)². For i=3 it reduces to

\[
162(n-1)[(n-1)^2-1]>[3(j-1)^2-2]^3.
\]

For i≥3 one can also allow equality by the strict AM–GM step, but (2) keeps a uniform strict criterion to avoid a boundary mistake. No statement about prime factors follows from either low-column criterion.

This criterion and the previous variance criterion need not be ordered at every finite parameter. Keep either certificate when it succeeds; the asymptotic advantage below does not justify deleting a complementary finite tool.

## Vanishing fixed-column slack and the mesoscopic transition

Let N_ch be the continuous row-offset threshold where the bracket in (1) equals one, and N_true=ρ_i(j)−s. The bracket is strictly decreasing in N>s: its logarithmic derivative is −1/N−2αs²/[N(N²−s²)]<0. Thus the threshold is unique in the relevant range, and is an upper bound for the true comparison root.

Using the uniform expansion already derived in the variance note,

\[
N_{\rm ch}=\frac{J^2}a-\frac Va+\frac{aV}{2J^2}
+O\left(\frac{i^6}{aJ^4}\right),
\]

whereas

\[
N_{\rm ch}-N_{\rm true}
 =\frac{M_4-V^2}{2aJ^2}+O\left(\frac{i^6}{aJ^4}\right)
 =\frac{(i^2-1)(i^2-4)}{360aJ^2}
  +O\left(\frac{i^6}{aJ^4}\right).
\tag{3}
\]

These expansions are uniform for i=o(j), with fixed i≥2 included. For i=2 the gap is identically zero, which is stronger than its expansion. For fixed i≥3 the remaining continuous gap is O_i(j^(−2)), removing the nonzero constant loss of both older centered criteria.

If i→∞ and i=o(j), Stirling gives the leading gap ei³/(360j²). In particular it tends to zero when i=o(j^(2/3)); it is not uniformly o(1) throughout the much larger domain i=o(j). This explicitly locates the scaling transition rather than extrapolate a fixed-column result without its quantifier.

Integer rounding can still cost one row when a root lies close to an integer; a vanishing continuous slack does not prove that both integer thresholds are eventually identical for every j. For i=2 exactness avoids this ambiguity; equality cases must still be handled strictly.

## Evidence

`verify-n-aware-centering.py` checks (2) with exact integers, compares it with the exact binomial threshold and the variance criterion, and preserves the strict triangular-square tie example. The general chord/AM–GM theorem and uniform asymptotics remain paper proofs. A low-column algebraic Lean certification is recorded separately if completed; it must not be advertised as a full arbitrary-i proof.

The low-column statements now have a complete algebraic Lean check in [LowColumnCounting.lean](LowColumnCounting.lean): the exact i=2 strict polynomial equivalence, its equality counterexample, the centered i=3 binomial identity, and the i=3 chord sufficient criterion (allowing equality there because the remaining polynomial gap is strict). These are counting results only. They do not certify the general AM–GM/chord theorem for arbitrary i.

Complementarity is real, not hypothetical: at (j,i)=(101,100), the exact first strict row is 103, the variance criterion certifies 108, and this chord criterion certifies only 109. At (201,200) they give 203, 213, and 216 respectively. These examples lie outside the mesoscopic regime and prevent overgeneralizing its asymptotic advantage.
