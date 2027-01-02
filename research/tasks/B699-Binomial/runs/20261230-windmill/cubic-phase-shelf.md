# A row-dependent quadratic-spacing test for the cubic midpoint

At original index three, a bad column would force a particular central sextic to
lie on a much coarser lattice than plain integrality detects. The position of that
lattice depends on the actual row. It gives a second infinite family of complete
rows: at least \(cX^{1/10}\) below \(X\) with odd part \(\asymp n^{1/5}\), now
just **above twice** a power of three. An explicit 242-bit row, including both
of its clusters of columns missed by Lucas's base-three test, is completely
certified in Lean. No height cutoff from an ineffective finiteness theorem is
used for these claims. This does not settle every row or every third-index pair.

## The level has an exact phase

Use [the central sextic](cubic-central-sextic.md):
\(d=n-2j,\ A=(n-1)^3(n-2)^2,\ y=d^2\), and
\(F=(y-3n+2)[(y+n-2)(y-3n+2)+4(n-2)(n-1)^2]\).
For a bad column \(K=108F/A\) is an integer. Fix \(u\mid n\) coprime to 6.
The [whole-row divisor lemma](CubicDyadicShelves.lean) implies \(u\mid j,d\).
Then in ordinary integers
\[
 \begin{split}
      K&\equiv 108(6+n)                    &&\pmod{u^2},\\
      K&\equiv 108(6+n-3(n^2-d^2))         &&\pmod{u^3}.
 \end{split}
\]
Indeed the constant and linear parts of \(F-(6+n)A\) vanish, with quadratic part
\(12(n^2-d^2)\); also \(A(0)=-4\). Thus the two numerator differences vanish to
orders two and three at \((0,0)\). Since \(\gcd(A,u)=1\), divide the congruences
by \(A\). This is a refinement of the earlier row-independent spacing of order
\(u\); it does not imply a distance of order \(u^2\) in **every** row.

Let \(T=\min(a,u^2-a)\) for \(a=108(6+n)\bmod u^2\), \(0\le a<u^2\).
Then every actual bad level has \(|K|\ge T\). If \(d\le r\), use the entirely
explicit bound
\[
 |F|\le H(n,r)=(r^2+3n+2)[(r^2+n+2)(r^2+3n+2)+4n^3].
\]
Consequently \(108H(n,r)<AT\) rules out **all** these central columns,
simultaneously. [Lean](CubicPhaseShelf.lean) proves the two congruences, this
inequality and its direct connection to the original predicate.

## A complete row with two clusters

Let \(n=2P+r,\ P=3^k,\ 0\le r<P,\ n\bmod9<3\). Legal columns below \(P\)
which do not have the common prime 3 must be at most \(r\), by the low-digit
Lucas mask. Those at least \(P\) have \(d\le r\). Therefore the pair of tests
\[
          24^3 r^3<u^4n^2,\qquad 108H(n,r)<AT
\]
covers the entire row. The first is the separate [endpoint test](cubic-dyadic-shelves.md).
For example \(n=2^{192}\cdot1060966193161105\), \(P=3^{152}\), passes.
At \(d=r\) we even have \(108F/A>150u\) and \(T>0.4u^2\): plain nonzero
integrality would not make the uniform midpoint test there. This is not a
claim that every other known column-by-column test fails. The theorem for
**every** legal column in this 242-bit row is \(\texttt{example242}\).

## Why this is not a single lucky row (paper proof)

Take \(B=2^m,\ D=B^{12}\), and the first ternary power \(P>B^{15}\).
Choose sufficiently small fixed \(\eta>0\) and set \(R=\eta B^{27/2}\).
In \(2P+R/2<n\le2P+R\), take \(n=Du,\ u=18v+1\); there are
\(L\asymp_\eta B^{3/2}\) such integers \(v\), with \(u\asymp B^3\).
The fractions \(108D/u\pmod1\) on this interval become uniformly distributed.
Indeed, for each fixed positive Fourier frequency \(b\), the fourth derivative
of \(108bD/(18v+1)\) is positive and comparable to \(B^{-3}\asymp L^{-2}\).
The classical fourth derivative estimate (see [D. R. Heath-Brown, eq. (1)](https://arxiv.org/abs/1601.04493))
bounds the normalized exponential sum by \(O_b(L^{-1/7}+L^{-3/28})=o(1)\);
negative frequencies follow by conjugation. Weyl's criterion proves the claim.
Adding \(648/u^2=o(1)\) does not change the limit. Thus a proportion tending
to \(2/3\) has \(T/u^2\ge1/6\).

For these rows \(n\bmod9=1\), and the endpoint test follows from
\(r=O(B^{27/2})=o(B^{14})\). At the midpoint,
\(108H/A\ll\eta^6 B^6+o(B^6)\), since its leading term is \(108r^6/A\)
and \(n\asymp B^{15}\). As \(u^2\gg B^6\), first choose \(\eta\) small,
then \(m\) large, to get \(108H/A<T\). Every such row is good.
Here \(r/(u^{1/6}n^{5/6})\asymp_\eta B^{1/2}\to\infty\), so it matters
that the new uniform midpoint test extends past the previous *typical
order of the pointwise lower bound*. There are \(\gg B^{3/2}\) different
certified rows per block; choosing a block with \(B^{15}\asymp X\) and \(n\le X\)
gives the stated count. The counting and analytic step are paper, not Lean.

[Signed integer controls and finite phase samples](verify/cubic-phase-shelf.py)
test 13,671 Taylor identities, the 242-bit example and whole short-u windows
up to 1,820 rows. These are checks, not the proof of the limiting density.
