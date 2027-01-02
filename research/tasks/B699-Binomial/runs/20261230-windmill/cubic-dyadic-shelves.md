# Whole dyadic rows at the third index: the one-fifth shelves

**Result at the original predicate.** For every sufficiently large \(X\), at least
\(cX^{2/15}\) distinct \(n\le X\) have odd part comparable to \(n^{1/5}\)
and satisfy the third-index assertion for **every** \(4\le j\le n/2\).
This is an infinite family of whole rows, not a density-one claim and not a solution of \(i=3\).
There is no conditional input to the integer-parametrized Lean theorem. A more general
counting statement and the limitation of this construction are paper proofs below.

## Two intervals with no gap between them

Write \(\operatorname{good}(n,j)\) for the original assertion at \(i=3\), i.e.
\(\exists p\) prime, \(p\ge3\), with \(p\mid {n\choose3}\) and \(p\mid{n\choose j}\).
If \(u\mid n,\ \gcd(u,6)=1\), an actual bad column would have to satisfy
\[
             u^4 n^2\le 24^3 j^3. \tag{1}
\]
No search or selection of an unknown divisor is part of the result. For an elementary
integer proof, put \(c=n-j,\ a=n-1,\ b=n-2,\ F=j^2c^2(j-1)(c-1)>0\).
The previously formalized necessary relations give \(a\mid3j(j-1)\) and \(b\mid6jc(n-2j)\).
Modulo \(a\), also \(a\mid3jc\) and \(a\mid3c(c-1)\). Multiply these three statements
to get \(a^3\mid27F\). Write \(T=12jc(j-1)\); then \(b\mid T\) and
\(144F=b(12jc)T-T^2\), so \(b^2\mid144F\).
The two row factors are coprime. Further \(n\mid j{n\choose j}\) and \(u\mid{n\choose3}\);
on badness \(\gcd(u,{n\choose j})=1\), whence \(u\mid j,c\). Since \(u\) is odd,
\(\gcd(u,ab)=1\). Therefore
\[
        a^3 b^2 u^4\ \mid\ 432F.
\]
All factors are positive on the legal range, \(n^5\le 32a^3b^2\), and \(F\le j^3n^3\).
These give (1), including the even central column.

Suppose now \(n=P+r,\ P=3^k,\ 0\le r<P,\ n\bmod9<3\). The latter condition makes
\(3\mid{n\choose3}\) (for the rows at issue). A base-three submask of \(n\) representing a
legal \(j\le n/2<P\) is a submask of \(r\), hence is at most \(r\). Lucas's theorem
therefore gives the **named** common prime \(3\) for every \(j>r\).
If \(24^3r^3<u^4n^2\), (1) rules out every remaining bad column. Both steps and the
common conclusion are checked in [CubicDyadicShelves.lean](CubicDyadicShelves.lean);
the fixed-three part is [PascalThreeRowCrown.lean](PascalThreeRowCrown.lean).

**Public prior result:** the positive integer cubic discriminant in
[Plasma AI, cubic conductor, equation (5)](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_conductor)
implies the *stronger* endpoint \(w^4n^2\le384j^3\) under its bad-pair notation,
\(w\ge u\) when \(u\) is the odd part. Our coarser (1) is a short direct formalization,
**not** a claim to have discovered or improved that endpoint exponent. The contribution
here is the whole-row digit/endpoint synthesis and its scale analysis. A prior
[Lee-endpoint adapter](PascalThreeRowCrown.lean) did not use this odd-part gain.
For comparison, the 203-bit row
\[
 n=2^{162}\cdot2016792912961
  =3^{128}+60867538352347327778867035395346060978092330550783
\]
fails the old single-endpoint sufficient inequality \(18r^2(r-1)^2\le(n-2)(n-1)^2\),
but all its legal columns are certified by \(\texttt{original_E}\). This does
not claim that **no other** published method can certify this row.

## Counting a fully formalized one-fifth family

For any \(B=2^m\) put \(D=B^{12}\), take \(P\) to be the first power of three
strictly above \(B^{15}\), and set
\[
  u_t=18(\lfloor P/(18D)\rfloor+1+t)+1,\qquad n_t=D u_t .
\]
For every \(t\ge0\) with \(512(t+1)\le B^2\), all legal columns in \(n_t\) are good.
Indeed \(P<n_t\), \(r=n_t-P\le19(t+1)D\), so \(24r<B^{14}\).
Also \(B^{15}<n_t\le4B^{15}\), \(B^3\le u_t\le4B^3\), \(u_t\) is odd
and \(n_t=1\bmod9\). Cubing the strict inequality proves \(24^3r^3<u_t^4n_t^2\).
The range statements, the original quantified conclusion, and injectivity in \(t\)
are actual Lean theorems \(\texttt{shelf_family}\) and \(\texttt{shelf_inj}\).
For \(m\ge5\) this gives \(2^{2m-9}\) different rows for that \(m\). They have
different exact binary valuations for different \(m\). With \(B\) the largest power
of two satisfying \(4B^{15}\le X\), one block alone proves the headline count.
In particular \(u_t^4/n_t\to0\), so these are not merely rows with anomalously
large odd part ruled out by the size test \(u^4\gg n\).

## General exponents, and where this mechanism stops (paper proofs)

Fix \(1/7<\theta<1/4\). For \(D=2^{6m}\) take \(Y=D^{1/(1-\theta)}\), and let
\(P\) be the first power of three above \(Y\). In
\((P,P+R]\), \(R=Y^2/(25D^{4/3})\), choose all \(n=Du,\ u=1\bmod18\).
For large \(D\), \(R=o(Y)\), \(R/D=Y^{(7\theta-1)/3}/25\to\infty\).
Thus there are \(\gg_\theta Y^{(7\theta-1)/3}\) choices. Since \(u=n/D\),
\(24r<Y^2/D^{4/3}\le u^{4/3}n^{2/3}\). The previous theorem applies to each,
with exact odd part \(u\asymp_\theta n^\theta\). As contiguous \(Y\)-scales have
bounded ratios, at least \(\gg_\theta X^{(7\theta-1)/3}\) such rows lie below every
sufficiently large \(X\). At \(\theta=1/7\), take \(Y=100D^{7/6}\); the window
then has length \(400D\) and therefore contains a row in the indicated progression.
This gives infinitely many whole rows at the critical exponent as well.
The exponents here concern a sufficient construction: they do not count *all* good rows.

There is a matching, ineffective obstruction below \(1/7\) **for this particular way
of combining a near-power with the fixed endpoint scale**. Let \(n=2^a u\) with
\(u\) odd, \(P=3^k,\ 3\nmid n,\ 0<n-P\le C u^{4/3}n^{2/3}\).
For every \(\epsilon>0\) only finitely many such pairs can have
\(u\le n^{1/7-\epsilon}\). Apply the classical \(p\)-adic Subspace Theorem to
\((x,y)=(P,n)\). At infinity use \(x,y-x\); at 2 and 3 use \(x,y\).
The product of the local factors is
\[
 P(n-P)2^{-a}3^{-k}=(n-P)u/n
        \le C u^{7/3}n^{-1/3}\le C n^{-7\epsilon/3}.
\]
For large \(n\) it is smaller than \(n^{-\epsilon}\). The theorem leaves finitely
many rational lines. On each, \(\gcd(P,n)=1\) leaves at most one positive primitive
point. See [J.-H. Evertse, *The p-adic Subspace Theorem I*, Theorem 11.1.2](https://www.math.leidenuniv.nl/~evertse/Padicsubspace.pdf).
The proof also tolerates a factor \(n^{o(1)}\) on the remainder bound.
This is **not** evidence for counterexamples or an obstruction to different methods
below \(1/7\). Only the positive one-fifth construction and finite endpoint implication
are Lean-verified here; the general exponent calculations and the Diophantine
converse are separately identified paper proofs.

## Verification

- Locked Lean 4.33.1 / Mathlib as described in [the replay driver](verify/replay-jan02.py).
  Use `--targets CubicDyadicShelves` for just this result. A clean replay compiled 18 modules;
  42 axiom reports used only standard Lean foundations (41 used the full standard trio).
- [Exact arithmetic checker](verify/cubic-dyadic-shelves.py): 93 small rows,
  12,450 original columns checked by integer arithmetic; 3,180 independent constructor
  checks across 96 exponent blocks, including every parameter in the first six blocks.
  The big-row claims are proved symbolically, not inferred from these tests.
- Individual theorem ordering or global publication priority has not been established.
