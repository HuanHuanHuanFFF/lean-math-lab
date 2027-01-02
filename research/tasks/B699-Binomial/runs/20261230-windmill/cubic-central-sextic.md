# A central sextic: the effective midpoint exponent rises from \(3/4\) to \(5/6\)

**Original problem, \(i=3\).** For every fixed \(C>0\) there are effectively
finitely many hypothetical bad pairs satisfying
\[
                0\le d=n-2j\le C n^{5/6}.
\]
Equivalently, along any infinite sequence of distinct bad pairs,
\(d/n^{5/6}\to\infty\). Here bad means that \(4\le j\le n/2\) and the two
original binomials have no common prime \(p\ge3\). The result is unconditional,
does **not** bound every possible row, and does not convert the effective
height into a numerical height. A separate finite polynomial criterion below
*can* be used immediately; its implication from the original proposition is
checked in Lean, not assumed from the public literature.

The [published residue-group note, §8](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_residue_groups)
gives effective exponent \(3/4\) at both the edge and midpoint.
We improve the **midpoint** exponent using the second-order information left
by the reflection \(j\leftrightarrow n-j\); this does not change that
paper's endpoint assertion. The [five-point sextic geometry](cubic-jet-hexagon.md)
suggested looking for a sextic with highest homogeneous part exactly \(d^6\).

## The integer obstruction (including a direct finite test)

Put \(r=n-1,\ z=n-2,\ y=d^2\), and define
\[
 A=y-3n+2,\qquad
 F=A\left[(y+z)A+4zr^2\right],\qquad k=F/(r^3z^2).
\]
For every bad pair \(4\mid n,\ r\mid3(y-1)\), and \(z\mid6d(y-4)\).
For the last fact the existing original-index endpoint lemma gives
\(z\mid6j(n-j)d\), whereas \(d^2=n^2-4j(n-j)\).
The first row follows from \(r\mid3j(j-1)\).
**Then \(108 k\) is a nonzero integer.** To see the first-row divisibility,
\(27F\) is a multiple of \(r^3\) by the substitution \(3(y-1)=r a\).
For the second row expand
\[
 F=d^2(y-4)^2-5z\,y(y-4)
       +z^2[11y-20+(4y-31)z-12z^2].
\]
Thus \(z^2\mid36F\); the two row factors are coprime. Also \(A\ne0\)
by reduction modulo 4, and the other factor equals
\((y-n)^2+4(n-3)(n-1)^2>0\).
In particular **if \(108|F|<r^3z^2\), the original pair is good**.
This implication uses only already-formalized residue consequences and
integer polynomial identities. It needs neither field-discriminant tables
nor the elliptic theorem used below.

Geometrically, on \(n=1\) the squared centered coordinate \(y\) has the
single label 1. On \(n=2\) the labels are 0 and 4. At the first of these,
divisibility of \(d\) by a full component makes \(y\) divisible by its **square**;
at the second, the two factors give the square. See the separately formalized
factorizations at both labels; no distribution of residues is assumed.

## Effective finiteness for every fixed \(C\)

Write \(x=(d^2-1)/r\). The exact quotient is
\[
 k z^2=(x-3)^2(x+1)+4z(x-3).                     \tag{1}
\]
In the indicated band \(|x|=O_C(n^{2/3})\). Equation (1) bounds \(|k|\) by
an effective constant, and \(108k\in\mathbb Z\setminus\{0\}\), so there are
finitely many specified levels. Their integral points are effectively finite
for a reason special to this sextic, not by misreading the qualitative
fixed-curves theorem.

Indeed \(x\ne3,\ k z\ne0\), so put \(Y=kz/(x-3)-2\).
Equation (1) gives \(Y^2=4+k(x+1)\). Eliminating \(x,z\) now gives
\[
 \begin{split}
 k^2 n&=(Y+2)(Y^2-4-4k)+2k^2,\\
 k^3 d^2&=(Y+2)^2 G_k(Y),\\
 G_k(Y)&=Y^3-2Y^2-(5k+4)Y+k^2+10k+8 .
 \end{split}
\]
Here \(Y+2\ne0\). The cubic discriminant is
\(-k^2(27k^2-140k-144)\). Its last factor cannot vanish for rational \(k\):
otherwise \(((27k-70)/26)^2=13\). Hence **every nonzero rational level is
nonsingular**. Put \(V=k^3d/(Y+2)\); then \(V^2=k^3G_k(Y)\).
For fixed \(k\), the denominators of \(Y^2=4+k(x+1)\) are bounded since
\(3x\in\mathbb Z\), so the denominators of \(Y\) are bounded.
The displayed square likewise bounds those of \(V\). Scale these two
coordinates by fixed integers to get a square equal to a fixed separable
cubic with integral coefficients. Effective finiteness of its integral
points is classical ([A. Baker, *Bounds for the solutions of the
hyperelliptic equation*](https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/abs/bounds-for-the-solutions-of-the-hyperelliptic-equation/11DFBD7521F4AE6888016B955C73089D)).
The formula for \(n\) recovers a finite effective set of original pairs.
No conjecture on elliptic curves, generic discrete-log computation, or
solution of the full Erdős problem is involved.

## A further spacing in the level

This refinement uses the [public row restrictions](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_irreducibility).
Let \(n=2^h u,\ t=\nu_2j,\ g=\gcd(u,3),\ v=u/g\).
They give \(v\mid n,j,\ \nu_2d=t+1\). For the remaining possible rows
\(h>2t+2\), by \(8\mid n\) and \((2^tu)^4<n\) from the [discriminant
bound](cubic-order-cap.md). Then
\[
 \nu_2(k)=1,\quad \nu_2(k-6)=2t+2,\quad
 v\mid27(k-6),\qquad 4\cdot4^t v\mid27(k-6)\ne0 .          \tag{2}
\]
In fact \(x\equiv1\bmod4\), so the two numerator terms in (1) have
valuations 3 and 4; dividing by \(z^2\) gives the first identity, and
\(27k\) is an integer. For the second, expand \(F-6r^3z^2\) in \(n,d^2\).
The terms of degree one in those two variables are \(-4n-12d^2\); at \(n=0\)
the higher terms are \(2d^4+d^6\). All other terms either contain \(n^2\)
or \(nd^2\) (the coefficient of \(n^2\) is 28). Under \(h>2t+2\),
\(-12d^2\) is the unique term of least dyadic valuation \(2t+4\).
For odd \(v\) the numerator vanishes modulo \(v\) and the denominator is
a unit modulo \(v\). This proves (2).

For all sufficiently large bad rows, \(x>3\) already follows from the public
midpoint bound, or from the finite test above by \(F=O(n^4)\) when \(d^2\le3n\).
Hence \(k>0\). By (2), either \(4\cdot4^tv>162\), in which case \(27k\ge
162+4\cdot4^tv\), or \(4^tu\) is bounded and \(27k\ge2\). Thus uniformly
\(k\gg 4^t u\). From (1),
\(kz^2<x^3+4zx\). For \(n\) large and \(k\ge2/27\), this implies
\(x\gg k^{1/3}z^{2/3}\) (if \(4zx\) supplies at least half the sum
then \(x\ge kz/8\), which is stronger). In particular
\[
                d\gg (4^t u)^{1/6} n^{5/6}.
\]
This is a pointwise order bound. It does **not** assert that the
ratio to this larger variable scale tends to infinity.

**Evidence.** [Original-to-quotient Lean bridge](CubicCentralOriginal.lean)
and [exact sextic and genus-one identities](CubicCentralSextic.lean).
The row divisibility and nonvanishing are kernel checked in terms of the
original \(\mathrm{Good}\) predicate. The genus-one finiteness and the
valuation argument are paper proofs, not a full Lean certificate.
[Independent rational and congruence controls](verify/cubic-central-sextic.py):
5,632 central and 11,264 outer second-order local checks; 780 exact curve
identities; 5,320 dyadic valuations. These are controls, not bad pairs.
No claim of publication priority; no complete indicator gained.
