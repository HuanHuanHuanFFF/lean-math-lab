# Binary-rich Pascal rows: an adaptive interior strip and its sharp exponent

Write \(B(n)=2^{v_2(n)}\) for \(n\ge1\); **this is a single fixed
prime**, not the full factorization of a row. Fix the prescribed
color \(p\in\{3,5\}\), \(a\ge1\), and \(P=p^a\).

**Theorem (paper proof, ineffective starting height).** For each
\(\varepsilon>0\) and each fixed \(S\ge1\), all sufficiently large
rows satisfy, simultaneously for every \(0\le j\le n\),
\[
       1+|Pj-n|\ \le B(n)n^{-\varepsilon}
       \quad\Longrightarrow\quad v_p{n\choose j}\ge S.        \tag{1}
\]
There is no fixed odd part, no prescribed dyadic center, no
exponent-density exception, and no assumption on the digits of \(j\).
As \(n\to\infty\) the minimum prescribed depth in these nonempty
strips diverges. This does not assert it dominates a moving reference
depth \(v_p{n\choose3}\).

**Original \(i=3\) consequence.** The [public cubic necessary shape](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three)
is \(n=2^h u,\ u\) odd, \(3u^3<2^h\), equivalently
\(B(n)>3^{1/4}n^{3/4}\). On **every** sufficiently large row of this
shape on which 3 is active (\(n\bmod9\in\{0,1,2\}\)), every legal
column satisfying \(|3j-n|\le n^{3/4-\varepsilon}\) shares the
prescribed prime 3 with the third column. The same holds around
\(n/3^a\) for each fixed \(a\). On rows where 5 is active
(\(n\bmod5\in\{0,1,2\}\)), it holds around each \(n/5^a\) with the
prescribed prime 5. The analogous fixed-quinary-depth estimates
can of course be used for specific other active reference columns;
the public guide already records qualitatively different eventual
existence results at every fixed \(i\ge4\).

The exponent \(3/4\) here measures **transverse distance** to a fixed
interior rational direction. This is not the previously known
\(n^{3/4}\) endpoint strip, nor just finiteness directly on that
rational line. The [earlier elementary signed affine bound](affine.md)
covers \(O(\sqrt n)\) at any fixed rational slope for \(i=3\),
without requiring activity of a particular odd prime. The result
above yields every fixed exponent \(3/4-\varepsilon\) on the stated active slices.
The [near-dyadic tubes](dyadic-pascal-tubes.md) can be much wider on
selected rows; (1) applies to all rows satisfying its single inequality.
No claim that the result is globally new in the literature, or
that a complete indicator has been removed.

## Proof of (1)

Suppose \(n\to\infty\) along counterexamples for fixed \(p,a,S,\varepsilon\).
Take the least \(Q=p^e>|Pj-n|\), so
\(Q\le p(1+|Pj-n|)\ll B(n)n^{-\varepsilon}\).
Write
\[
 n=Qx+s,\quad x=Pq+r,\quad y=x-q,\qquad 0\le s<Q,\quad 0\le r<P .
\]
The [scale inequality](ScaledPascalWindows.lean) and [digit identity
and margin](DyadicPascalTube.lean) give
\[
 \sigma_p(y)\le (p-1)(S-1+a),\qquad
 (P-1)n=PQy+R,\quad R=(P-1)s-Qr,\quad |R|<PQ .
\]
Consequently \((P-1)n\) is a sum of boundedly many fixed-coefficient
powers of the specified \(p\), all \(O(n)\), plus **one arbitrary
integer** \(R\) with \(|R|\ll B(n)n^{-\varepsilon}\). We may pass to
an infinite subsequence so the number of powers and their initial
nonzero digit coefficients are fixed. If \(R=0\) infinitely often,
drop that coordinate along that subsequence.

Here is the only nonelementary input: the rational \(S\)-adic
Subspace Theorem (Schmidt–Schlickewei); see the explicit integer
linear-forms version in [Y. Bugeaud, Osaka J. Math. 55 (2018),
§2, Theorem 2.1](https://doi.org/10.18910/68354)
or [J.-H. Evertse, The \(p\)-adic Subspace Theorem, §1](https://pub.math.leidenuniv.nl/~evertsejh/dio2011-padicsubspace.pdf).
We only use the fixed places \(\infty,2,p\). Bugeaud's related digit
applications are prior art; the result asserted here is an application
to this binomial strip, not a new subspace theorem.

For clarity, descend on the number of terms of the representation.
At a given stage write
\[
  (P-1)n=L(\mathbf z)=\sum_i c_i p^{k_i}+c_0 R
\]
with nonzero **fixed rational** coefficients; the residual term may
be absent. The norm \(H=\max(1,|z_i|)\) is comparable to \(n\),
by the representation and the upper bounds. Use all coordinate forms
at \(\infty\) and at \(p\). At 2 replace the residual coordinate by
\(L\); if the residual coordinate is absent, replace any power
coordinate by \(L\). All form systems are independent. Multiplying
fixed forms by denominators if needed changes only a constant.
Powers \(p^{k_i}\) cancel exactly between \(\infty\) and \(p\),
and each is a 2-adic unit. With the residual present the product of
all these absolute values is therefore at most
\[
             C\,|R|\,|R|_p/B(n)\ \ll n^{-\varepsilon}.
\]
Without it the product is \(O(1/B(n))\ll n^{-\varepsilon}\) since
(1)'s antecedent implies \(B(n)\ge n^\varepsilon\).
For large \(n\) the product is below \(H^{-\varepsilon/2}\).
The theorem puts the vectors in finitely many proper rational
subspaces. Along an infinite subsequence obtain a **fixed** nonzero
rational linear relation, substitute one coordinate out of \(L\),
and discard any vanishing coefficients. The same representation
properties hold with fewer terms; this accounts also for exact
cancellations or fixed gaps between power exponents. In dimension
one, a fixed rational multiple of \(p^k\) has bounded 2-adic
valuation, whereas \(B(n)\to\infty\). A fixed multiple of \(R\) has
size \(O(n^{1-\varepsilon})\), too small to equal \((P-1)n\).
A zero-term representation is impossible. The resulting contradiction
proves (1). This argument is non-effective; we give no numerical
starting height or effective rate of depth divergence.

## The power \(B(n)\) cannot be enlarged for a single prescribed color

For arbitrarily large \(k\), take \(T=p^k,\ j=T/P\), and choose the
smallest \(h\) for which \(2^{4h}>3T^3\). Then \(2^h\asymp T^{3/4}\).
Choose the largest \(n<T\) of the form \(2^h v\), \(v\) odd, and
\(n=2\bmod 9\) at 3 or \(n=2\bmod5\) at 5. A fixed progression of
odd \(v\)'s gives
\[
 0<T-n\le 18\cdot2^h,\quad B(n)=2^h,\quad
 3v^3<2^h,\quad n\sim T,\quad v\to\infty .
\]
For large \(k\), \(T-j\le n<T\), so the row digit in the
\(j=p^{k-a}\) place is \(p-1\). Lucas gives
\({n\choose j}\equiv p-1\bmod p\), although \(p\mid{n\choose3}\).
Thus prescribed first-depth failures exist at transverse distance
\(O(B(n))=O(n^{3/4})\) on actual legal cubic-shape rows with active
reference. One cannot replace the exponent \(3/4-\varepsilon\) by
a statement for **every** fixed constant times \(n^{3/4}\). We do not
settle the optimal constant, or widths \(B(n)/\log n\), or assert
these examples fail the original conjecture with all primes allowed.
The same construction with \(2^h\asymp T^\delta\) gives the sharp
exponent for binary-rich rows of any fixed strength \(0<\delta<1\)
without imposing the cubic shape if \(\delta<3/4\).

**Verification split.** [Lean single-digit upper obstruction and its
uniform interval](BinaryPascalShell.lean) checks the actual coefficient,
with both axiom audits standard. The upper transport/digit bounds
are already Lean-certified. The subspace invocation and descent are
paper mathematics, not a compiled Lean proof of (1).
[Independent integer checker](verify/pascal-binary-shell.py)
replays 112,614 signal/Kummer cases and 966 exact active counterfamilies
to a blanket boundary-color claim. For \((p,a,k)=(3,1,100)\) the
constructed row has \(v_2(n)=120\); at \((5,1,100)\) it is 175.
These finite examples test the sharpness mechanism, not the asymptotic
cutoff.