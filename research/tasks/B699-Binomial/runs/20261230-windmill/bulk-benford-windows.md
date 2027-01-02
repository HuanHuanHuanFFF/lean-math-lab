# A whole bulk window on almost every fixed-odd-part row

This result has **three quantifiers** that a whole-row average does not
give: fix a slope first, take almost every exponent, then **every** legal
column in that exponent's window. It works inside the published cubic
odd-part restriction, arbitrarily far from the small-column and
near-center endpoints. It does not cover every slope at once or every
exponent, and is not a full solution of any original index.

Fix a positive odd \(u\) and \(n_h=u2^h\). Fix a real number
\(0<\theta\le1/2\) and nonnegative widths \(w_h=o(n_h)\). For a set of
exponents \(h\) of natural density one, **every** legal integer
\[
             |j-\theta n_h|\le w_h,\qquad 4\le j\le n_h/2
\]
satisfies both
\[
 v_3{n_h\choose j}\ge v_3{n_h\choose3},\qquad
 v_5{n_h\choose j}\ge v_5{n_h\choose3}.                    \tag{1}
\]
A color of reference depth zero is not a witness to the original
problem. More strongly, the minimum column depth throughout the
window tends to infinity **in density** separately for each named
color (take the minimum to be \(+\infty\) when the window is empty).
The same results hold in relative density on any fixed nonempty
arithmetic progression of exponents, and for any finite list of fixed
slopes simultaneously. The theorem does not apply to a slope chosen
adversarially anew from the digits of each row.

**Concrete original subfamily.** On \(u=1,\ h=1\bmod60\), both reference
colors are genuine: \(2^h=2\bmod9,\ 2^h=2\bmod5\). Every such
sufficiently large row has \(h\ge56,\ 3u^3<2^h,\ n>10^{22}\).
Moreover \(7,11,13\) all divide \((n-2)/2\) for \(h>1\) in this
progression; these are three specific divisors the example possesses,
**not** necessary primes for all bad rows. For relative density one
of these exponents (1) holds on the *entire* window
\[
           |j-n/3|\le n/\log(n+1).
\]
In this window both \(j\) and \(n-2j\) are proportional to \(n\);
the public bounded-\(Cn^{3/4}\) endpoint results
([Plasma, cubic research guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three))
do not imply this window statement by merely comparing its location.
Passing some necessary filters does not show that any row or omitted
column is a counterexample. For unrestricted \(h\) at \(u=1\), at least
one of the two reference colors is active on \(8/12=2/3\) of exponents
(\(h\bmod6\in\{0,1\}\) for 3 or \(h\bmod4\in\{0,1\}\) for 5).
Thus (1) yields genuine original witnesses throughout these windows
apart from a zero-density set of exponents.

## Why leading digits can cover an interval at once

At a power \(P=p^e\), if
\(\lfloor l/P\rfloor=\lfloor v/P\rfloor\) and \(l\bmod P>n\bmod P\),
every \(l\le j\le v\) has a borrow at that level in the subtraction
\(n-j\). Kummer counts them in \(v_p{n\choose j}\).
[Lean](BulkWindow.lean) establishes directly for the actual coefficient
that the common level count is a lower bound throughout the entire
interval; this does not replace an all-column minimum by a point sample.

Write \(n=p^L X,\ 1\le X<p\). At level \(P=p^{L-k}\) a **robust carry**
for the central real positions \(\theta n,(1-\theta)n\) occurs if their
fractional residues \(A=\{\theta Xp^k\}, B=\{(1-\theta)Xp^k\}\) both
lie between \(\delta\) and \(1-\delta\) and \(A+B>1+\delta\).
Indeed \(\{n/P\}=A+B-1<A-\delta/2\) when \(B\le1-\delta\).
Every integer \(j\) with \(|j-\theta n|/P<\delta/2\) then has the same
strict borrow. For finitely many top levels and widths \(w_h=o(n_h)\)
this perturbation bound eventually holds simultaneously.

For Lebesgue-almost every \(X\in[1,p)\), infinitely many top indices
\(k\) have robust carries, for some fixed \(\delta>0\) depending on
the slope. Here \(k\) indexes the *limiting significand* word; it is
not taken past the available digits of a finite row. If
\(\theta=a/b\) is rational in lowest terms, write
\(T=\{p^k X/b\}\). The residues are \(\{aT\},\{(b-a)T\}\).
On the unit circle the carry region has measure exactly \(1/2\) since
\(\{aT\}+\{(b-a)T\}-\{bT\}\) is its indicator a.e. and each summand
has mean \(1/2\). Its boundary is finite, so a compact interior
subinterval produces robust carries. The sequence \(T\) is uniformly
distributed for almost every \(X\).

For irrational \(\theta\), the pair of residues is uniformly distributed
on the square for almost every \(X\); the same positive-measure
robust region works. For a direct metric proof in either case,
for any nonzero frequency \(\lambda\) the integral over \(1\le X<p\)
of the squared modulus of
\(K^{-1}\sum_{k<K}e^{2\pi i\lambda p^kX}\) is \(O_{p,\lambda}(1/K)\).
The diagonal contributes \(O(1/K)\); each off-diagonal integral is
bounded by a constant times \(1/(|\lambda||p^k-p^l|)\), whose double
sum over \(l<k\) converges. Use Chebyshev and Borel–Cantelli at squares,
fill the gaps between squares, and apply Weyl's criterion. For the
irrational pair every nonzero integer frequency vector has nonzero
projection \(a\theta+b(1-\theta)\). This proves the required metric
claim without assuming that the digits of \(2^h\) form random strings.

Fix any integer \(B>0\). The set of significands lacking \(B\) robust
levels among the first \(K\) has Lebesgue measure tending to zero as
\(K\to\infty\) and has boundary of measure zero for each fixed \(K\).
The actual significands \(X_h=u2^h/p^{\lfloor\log_p(u2^h)\rfloor}\)
are Benford-distributed in \([1,p)\), including along every fixed
arithmetic progression of exponents: \(\log_p2\) is irrational and a
nonzero integer multiple remains irrational. The limiting density has
a bounded density \(1/(X\log p)\) with respect to Lebesgue measure.
Fix large \(K\) *before* sending \(h\) to infinity; then let \(K\)
increase. This proves that the whole window's minimum depth tends to
infinity in density. It does not assume joint Benford equidistribution
of the significands in the two different bases.

The reference depths remain bounded in probability over the exponents:
if \(p\mid u\) the depth is fixed, otherwise a large depth requires
\(2^hu\) to occupy at most three specified residues modulo a high power
of \(p\). For the fixed colors 3 and 5, 2 generates their unit groups
(the elementary lifting check is \(v_3(2^2-1)=v_5(2^4-1)=1\)).
The tail past \(B\) therefore has frequency \(O_{p,u,M}(p^{-B})\)
even on one fixed exponent class of step \(M\). Restrict the reference
to depth at most \(B\), apply the conclusion about the minimum, then
increase \(B\). A union bound over the two colors proves (1).
Using exactly the same argument and the [short- and boundary-column
identities](ThirdRareDigits.lean), (1)'s single-color assertion at 5
holds relative to the fourth or fifth reference column as well.

## Quantitative form at each fixed rational slope

There are constants \(C,\gamma>0\) depending on \(u\), the fixed
rational slope and the fixed exponent progression such that, for
\(H\le h<2H\) in that progression, the proportion not certified in
a window of width \(\epsilon n_h\) is at most
\[
 C\left[(\epsilon+(\log H)^{-1/2})^\gamma+(\log H)^{-1/2}\right].
                                                               \tag{2}
\]
Here failure of certification is not the assertion of a counterexample.
The estimate only claims some positive exponent. It does not substitute
a varying scale into a nonuniform asymptotic.

Indeed choose a base-\(p\) cylinder word of length \(t\) whose closure
is inside the rational robust set above, and inspect the nonoverlapping
positions \(0,t,2t,\ldots<K\) in \(X/b\bmod1\). Under uniform Lebesgue
measure their occurrences are independent with probability \(p^{-t}\);
the actual limiting Benford distribution on this circle has bounded
density. By the elementary binomial lower-tail bound, fewer than \(cK\)
occurrences has limiting measure \(O(e^{-c'K})\) for suitable
\(c,c'>0\). For the finite exponent block this set is a union of at most
\(O_{p,b}(p^{K+t})\) intervals in the Benford coordinate.

For completeness, the irrational rotation by \(\beta=M\log_p2\)
on a block of \(\asymp_M H\) steps has interval discrepancy
\(O_{p,M}(1/\log H)\). For each integer \(s\ge1\),
\(\|s\beta\|\gg_{p,M}2^{-Ms}\) by the nonzero integer separation
\(|2^{Ms}-p^k|\ge1\) at the closest \(k\) and the mean value theorem.
The finite geometric sum and the classical
[Erdős–Turán discrepancy inequality](https://combinatorica.hu/~p_erdos/1948-02.pdf)
with cutoff \(\lfloor(\log H)/(2M\log2)\rfloor\) prove the bound.
The finite-block probability of insufficient top carries is thus
\(O(e^{-c'K}+p^K/\log H)\). Reference depth exceeding \(cK\) costs
\(O_{p,u,M}(p^{-\lfloor cK\rfloor}+1/H)\) by periodicity. Restrict
\(p^K\le\min(\delta/(2p\epsilon),\sqrt{\log H})\) so width perturbations
are harmless, take maximal such \(K\) (small sizes absorbed by \(C\)),
and combine the estimates for the two specified bases. This proves (2).
For instance at slope \(1/3\) an interior word can be chosen as the
interval \([7/9,8/9]\) in base 3 or \([19/25,20/25]\) in base 5 for
\(T\), both with margin \(1/12\).

**Evidence.** [Independent exact verifier](verify/bulk-window.py)
compares 59,008 integer interval counts to ordinary binomial valuations;
a singleton interval gives equality. On \(60\le h\le6500,\ n=2^h\),
at slope \(1/3\), width \(n/h^2\), the simple common-level check certifies
both complete reference depths on 6,317 of 6,441 full windows, and
97 of 108 windows at \(h=1\bmod60\). A missed certificate is
inconclusive. These finite counts neither prove nor estimate a universal
asymptotic error constant. The density and discrepancy arguments are
paper proofs, with the actual finite local-to-interval step verified in
Lean; no full original index or worldwide priority claim follows.

[Sharp small-window laws at reciprocal place-value slopes](bulk-lag-spectrum.md) give a rate for genuine window exceptions, not just a bound on failure of a certificate. The moving reference depth changes the power exponent.
