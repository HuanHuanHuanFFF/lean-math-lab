# A whole-row finiteness region with no restriction on the column or real direction

Fix a finite set \(S\) of odd rational primes. Write \(n=2^a u\) with \(u\)
odd, and \(u_S=\prod_{p\in S}p^{v_p(u)}\). For every fixed \(\epsilon>0\)
only finitely many actual third-index bad pairs satisfy
\[
                 u_S^{191}\ \ge\ n^{28+\epsilon}u^{43}.                 \tag{1}
\]
Here bad means \(4\le j\le\lfloor n/2\rfloor\) and no prime \(p\ge3\)
divides both original binomial coefficients. In particular, **all sufficiently
large rows in (1) are good at every legal column**, including an odd column
with no prescribed real slope. No restrictions on leading digits occur.

If the odd part is supported on \(S\), the sufficient hypothesis is
\(u\ge n^{7/37+\eta}\) for any fixed \(\eta>0\); \(7/37=0.189189\ldots\).
This goes inside the publicly known necessary region \(u<(n/3)^{1/4}\).
For a particularly simple family, \(n=(2^{13}3^2)^m\): its odd part is
strictly **smaller** than \(n^{1/5}\) but has a fixed exponent strictly
larger than \(7/37\). Indeed \(3^{60}>2^{91}\) and \(3^8<2^{13}\).
Every sufficiently large member is complete. This does **not** decide
all powers of two (\(u=1\)), give a numerical last exceptional row, or
prove that the finite exceptions are empty. The prime set \(S\) is chosen
once, not separately for each row. Its members need not be the primes that
prove any particular column good. No factoring or witness algorithm results.

## 1. Why aggregate local information?

The [rational/algebraic direction result](cubic-weighted-directions.md)
uses a narrow angular window at the real place. Here there is no such
window. Instead keep the ordinary integer evaluation vector, use different
bases adapted to infinity, the prime two, and the origin at the primes of
\(S\), and deliberately **increase** the degree of the numerator: \(7s\)
instead of the individually critical \(6s\). Increasing it costs size but
buys enough independent sections to make the simultaneous gain larger.

Write \(X=J,Y=N-J\); the origin is \(O=(0,0)\). For a positive integer \(s\)
take all ternary homogeneous forms of degree \(7s\) with multiplicity
\(3s\) at \((1,0),(0,1)\) and \(2s\) at \((2,0),(1,1),(0,2)\) in
the chart \(T=1\). Denote the space by \(V\) and its dimension by \(d\).
A common constant multiple (depending on the basis and \(s\), not on \(n,j\))
of each fixed basis value \(F(j,n-j,1)/A(n)^s\) is an integer at every bad pair,
\(A(n)=(n-1)^3(n-2)^2\). This is proved by the two row ideals
[in the arithmetic bridge](cubic-auxiliary-directions.md); its proof does
not assume a bound on the total degree. Fix a rational basis and multiply
through by such a constant to obtain an integer vector \(Z\).
Each coordinate is \(O_s(n^{2s})\), since \(A(n)\asymp n^5\).

### The two parallel-line flags

For a generic row line \(L\) avoiding the five points, division by \(L^t\)
identifies the subspace divisible by \(L^t\) with the same five-point
conditions at degree \(7s-t\). Both \(L=T\) and \(L=X+Y=N\) work. At
degree \(6s\) the dimension is \(d_s=3s(s+1)+1\), by
[the hexagon count](cubic-jet-hexagon.md). At degree \(6s+e,\ e\ge0\), the
dimension is exactly \(d_s+6se+e(e+3)/2\): the total number of Taylor
conditions gives this lower bound; restriction to \(T=0\) lifts the dimension
by at most \(6s+e+1\) at each degree. At degree \(6s-r,\ 1\le r\le s\), it
is \(d_{s-r}\): whenever degree drops by one from the critical level, peel
the two marked row lines in the order \(1,2,1,2,1\); restrictions are
identically zero since assigned multiplicity exceeds remaining degree.
Induction gives the formula. No part below requires the ranks of yet lower
degree.

Consequently \(d=(19/2)s^2+O(s)\). The sum of vanishing orders in a basis
adapted to each parallel-line flag is at least
\[
 H_s=\sum_{r=1}^{s}d_{s-r}
     +\sum_{e=0}^{s-1}\bigl(d_s+6se+e(e+3)/2\bigr)
       =(43/6)s^3+O(s^2).
\]
The first sum is \(s^3\). At infinity a factor \(T^t\) lowers the evaluated
affine degree by \(t\), giving a real product \(O_s(n^{2sd-H_s})\).
At 2, a factor \(N^t\) gains \(2^{-at}\). Badness implies \(4\mid n\),
so \(v_2(A(n))=2\), bounded independently of \(n\); the product at 2
is \(O_s(2^{-aH_s})\).

### The six-point origin flag, by explicit line factors

Let \(M_s\) be the sum of the orders at the origin of an adapted basis;
equivalently it is the sum over \(k\ge1\) of subspace dimensions with
additional vanishing order at least \(k\) at \(O\). We prove
\[
                         M_s\ \ge\ (191/6)s^3-O(s^2).                    \tag{2}
\]
Only a dimension **lower** bound is needed. Put \(z=k/s\), \(0\le z\le6\).
The three useful lines are \(X=0,\ Y=0,\ X-Y=0\). Multiply a residual
form by \(X^b Y^b (X-Y)^f\), with
\(b=\lfloor(k-2s)_+/2\rfloor\), \(f=(k-5s)_+\).
The residual degree is \(7s-2b-f\); multiplicities needed are

| point(s) | residual multiplicity |
|---|---:|
| origin | \(k-2b-f\) |
| two axis points in row 1 | \(3s-b\) each |
| two axis points in row 2 | \(2s-b\) each |
| row 2 midpoint \((1,1)\) | \(2s-f\) |

All are nonnegative. Multiplication is injective. Subtracting the number
of Taylor conditions from the number of monomials at the residual degree
gives a lower bound, **whether or not those conditions are independent**.
Up to \(O(s)\) per \(k\), divide the resulting expression by \(s^2\):
\[
 B(z)=\tfrac{19}{2}-\tfrac{z^2}{2}
              +\tfrac{(z-2)_+^2}{2}+\tfrac{(z-5)_+^2}{2}.
\]
It is nonnegative on \([0,6]\). Integrating gives
\(57-36+64/6+1/6=191/6\). There are \(O(s)\) levels, so rounding and
Riemann-sum errors are \(O(s^2)\), proving (2). In fact the same unrounded count, at integral \(k\), is
\[
 d-\binom{k+1}2+\left\lfloor (k-2s)_+^2/2\right\rfloor
                        +\binom{(k-5s)_+}2 .
\]
Indeed the two axes give \(2b(k-2s-b)\), and the diagonal gives
\(f(k-5s)-f(f+1)/2\). Summing \(1\le k\le6s\) gives the explicit lower
bound \(s(191s^2+78s+19)/6\); the parallel sum is exactly
\(s(43s^2+3s+2)/6\). Thus the finite-\(s\) sufficient smooth-part
threshold (strict logarithmic margin) is
\[
            \frac{4(7s^2+12s+2)}{148s^2+75s+17},
\]
tending to \(7/37\). The Lean module verifies the polynomials and their
finite sums; the independent raw six-point matrix test is separate.
We need neither a classification
of the effective cone nor a claim that these three line factors are optimal.

## 2. From the flags to actual original pairs

Let \(v=u/\gcd(u,3)\). On a bad row \(v\mid n,j\), as proved in
[the weighted-direction note](cubic-weighted-directions.md). Thus, at any
odd \(p\in S\) dividing \(n\), a section vanishing to order \(t\) at the
origin gains \(|v|_p^t\) after evaluation: both \(j,n-j\) are multiples
of \(v\), and the denominator \(A(n)\) is a \(p\)-unit. If \(p\nmid n\)
no gain is needed; the fixed local forms applied to the **integer** vector
are bounded \(p\)-adically even if \(p\) divides the denominator before
normalization. Removing one factor of 3 from \(u\) costs at most a constant
depending on \(s\). The product over \(S\) is \(O_{s,S}(u_S^{-M_s})\).

Set \(\theta=\log u/\log n,\ \phi=\log u_S/\log n\); these may vary by
row and lie in \([0,1]\). Multiply the real, 2-adic, and \(S\)-adic products
of independent linear forms in \(Z\). Its upper bound has logarithm at most
\[
 s^3\log n\left[
    19-\tfrac{43}{6}(2-\theta)-\tfrac{191}{6}\phi
       +O(1/s)+O_{s,S}(1/\log n)\right].
\]
Under (1) the main term is at most \(-\epsilon/6\). Fix \(s\) large first,
then \(n\) large. The bound is a negative power of \(n\) and hence satisfies
the [\(p\)-adic Subspace Theorem, Evertse Theorem 11.1.2](https://pub.math.leidenuniv.nl/~evertsejh/Padicsubspace.pdf)
with a fixed positive exponent in the height of \(Z\). The resulting finite
union of rational proper subspaces pulls back to finitely many **nonzero
fixed polynomial equations** in \(n,j\) (independent fixed-degree basis,
invertible coordinate change). There are only finitely many bad pairs on
each, by [Plasma AI's fixed-curve theorem](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_curves).
The half-row endpoint is impossible already from \(n-1\mid3j(j-1)\).
This proves (1). Neither Diophantine finiteness input is being treated as a Lean theorem.

## 3. Examples, density, limits of the result

- The simpler choice of degree \(6s\) already gives \(u_S^6\ge n^{1+\epsilon}u\);
  the three leading constants are \(d/s^2=3,\ H_s/s^3=1,\ M_s/s^3=6\)
  in the limit. The latter follows by the central symmetry of the hexagon
  (mean origin order \(2s\)). With a smooth odd part it only gives exponent
  \(1/5\). The \(7s\) result is stronger throughout the public surviving
  region \(0\le\theta\le1/4\).
- One need not assume that the **whole** odd part has known support. Fix
  \(7/37<\theta<1/4\), \(0<\beta<(148\theta-28)/191\). At every sufficiently
  large scale \(X\), choose \(2^a\asymp X^{1-\theta}\),
  \(5^b\asymp X^{\theta-\beta}\) and vary an odd multiplier \(w\) coprime
  to 5 in an interval of length \(\asymp X^\beta\) with endpoints
  \(\asymp X^\beta\). Then \(n=2^a5^bw\asymp X,\ u\asymp X^\theta\),
  \(u_{\{5\}}\asymp X^{\theta-\beta}\). Every one of these
  \(\gg X^\beta\) distinct rows is complete for large \(X\), without
  imposing a ternary prefix or a rational slope on \(j\).
- This does not contradict the documented [obstruction to a fixed prime trigger
  list](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_after_cutoff_9).
  \(S\) specifies the row subfamily for an impossibility proof; the theorem
  never says a prime in \(S\) witnesses every pair. In particular
  there is no uniformity in \(S\) that would allow taking all primes of each
  row after inspecting it.
- [Exact finite-integer checks](verify/cubic-smooth-rows.py) audit the two
  coefficient counts, the three residual incidences and the strict exponent
  on the named family. [Lean arithmetic calibration](CubicSmoothFlags.lean)
  checks the exact residual identity, the finite flag sums, their pooled constants and the
  power-family inequalities. The intersection/dimension, Subspace Theorem,
  external fixed-curve input, and final whole-row finiteness remain paper
  arguments. No claim of publication priority or effective threshold is made.
