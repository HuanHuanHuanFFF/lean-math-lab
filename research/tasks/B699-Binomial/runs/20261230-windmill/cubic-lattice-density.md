# How much of the third-index parameter space do the cubic envelopes exclude?

This is a counting result about the **input lattice**, not a new criterion for finding a common prime or an assertion about how counterexamples are distributed. Use only the two previously [proved coordinate inequalities](cubic-envelope.md): a hypothetical original \(i=3\) counterexample with \(d=\gcd(n,j)\) must satisfy \(d^3<3j\) and \(10d^3<3n\). Their deterministic exclusion set in the height box is
\[
 E_N=\{(n,j): 4\le j,\ 2j\le n\le N,\quad d^3\ge3j\text{ or }10d^3\ge3n\}.
\]

**Theorem.** With \(c=(33/100)(10/3)^{1/3}/\zeta(2)=0.299680413979\ldots\),
\[
 |E_N|=cN^{5/3}+O(N^{4/3}),\qquad
 |\{(n,j)\in E_N:4\mid n\}|=\tfrac5{12}cN^{5/3}+O(N^{4/3}).
\]
The row inequality \(10d^3\ge3n\) alone accounts asymptotically for \(10/11\) of the union; the column inequality adds \(1/11\) beyond it. The same proportions and constants hold after imposing \(n\le j^2\). In particular, although these bounds exclude infinitely many inputs of unbounded height and slope, their proportion among all \(i=3\) inputs tends to **zero**, of order \(N^{-1/3}\). Conversely, the row condition \(4\mid n\) cannot be treated as an independent one-quarter subsample of the cuts: it contains \(5/12\) of their leading mass.

At \(N=10^6\) the union removes **2,996,200,374 of 249,997,000,009** legal pairs (1.1985%); among multiples-of-four rows it removes **1,248,467,976 of 62,499,500,001** (1.9976%). These are exact coordinate counts, **not** counts of all already settled cases. The restrictions can overlap numerous other known results; no status for any surviving pair can be inferred by these counts alone.

## Proof: count primitive lattice points and integrate the tail of the coordinate gcd

Write \(n=db,\ j=da\), where \(a,b\) are positive coprime integers. Temporarily allow \(j=1,2,3\); removing them at the end costs \(O(N)\). In the real triangle \(0<y\le x/2,\ x\le N\) of original row and column coordinates, the union at fixed \(d\) is cut out by \(d\ge T(x,y)\), where
\[
 T(x,y)=\min(3y,3x/10)^{1/3}.
\]
After scaling both coordinates by \(1/d\), this domain is a union of at most two polygons with uniformly bounded number of sides and perimeter \(O(N/d)\).

We detail the primitive-point estimate to avoid a smooth-boundary assumption. Put \(B=N/d\ge1\). The number of integer points in any of these polygons within a rectangular sublattice of bounded fixed index differs from scaled area by \(O(B+1)\): only cells intersecting the boundary can change the count; each segment of length \(L\) intersects \(O(L+1)\) unit cells (using a consistent half-open cell convention). Möbius inversion applied to coprimality therefore gives area divided by \(\zeta(2)\), with error \(O(B\log(2B))\). More explicitly, for \(k\le B\) remove a common scale \(k\), apply the area estimate with error \(O(B/k+1)\), and extend the main-term sum to infinity at cost \(O(B)\). The same error applies when imposing a fixed congruence on \(b\), with its local density in the leading term. All constants are uniform in the position of the polygon cuts. Summing over \(d\le N\) costs \(O(N\log^2(2N))\).

In the unrestricted case the leading area is consequently the integral of \(\zeta(2)^{-1}\sum_{d\ge T}d^{-2}\). Extending from \(d\le N\) in this integral costs \(O(N)\). For all \(T>0\), the sum is \(T^{-1}+O(T^{-2})\): for \(T\ge1\) compare to the integral, and for \(0<T<1\) the same error dominates. Since \(T^{-2}\ll y^{-2/3}\), its integrated error is \(O(N^{4/3})\). Put \(y=xt\); the leading coefficient is
\[
 \frac{3^{-1/3}}{\zeta(2)}\frac35\int_0^{1/2}\min(t,1/10)^{-1/3}\,dt
 =\frac{33}{100\zeta(2)}(10/3)^{1/3}.
\]
Keeping only the row cut amounts to replacing the minimum by \(1/10\); the integral then gives \(30/33=10/11\) times the union coefficient.

In the stratum of fixed \(d\), \(4\mid db\) requires \(4\mid b\) if \(d\) is odd, \(2\mid b\) if \(d\equiv2\bmod4\), and nothing if \(4\mid d\). Relative to the ordinary primitive-point density these weights are \(1/6,1/3,1\) respectively: at the fixed prime 2 the allowed pairs among the four parity classes are all but even/even; \(4\mid b\) further requires odd \(a\) and one of four residues for \(b\). Equivalently these factors follow by performing the previous Möbius sum separately on odd moduli and including zero or one factor of two. The other primes contribute the same absolutely convergent factor to every class. The average of the period-four weight is \(5/12\). For a bounded periodic weight \(w\), \(\sum_{d\ge T}w(d)/d^2=\overline w/T+O_w(T^{-2})\), by summation by parts of its bounded-discrepancy partial sums. This proves the second formula.

The omitted parabola \(j^2<n\) lies in \(j<\sqrt N\). Intersect the original polygon with this *strip* and reuse the upper-bound proof: \(T^{-1}\ll y^{-1/3}\), so the contribution is \(O(N\int_0^{\sqrt N}y^{-1/3}\,dy+N^{4/3}+N\log^2(2N))=O(N^{4/3})\). It cannot change either leading constant.

A sampling consequence follows from the same integral: among lattice points in \(E_N\), the limiting distribution of \(u=n/N\) is \(P(u\le s)=s^{5/3}\); independently its column slope \(t=j/n\in(0,1/2)\) has density proportional to \(\min(t,1/10)^{-1/3}\). Restricting to a fixed rectangle in \((u,t)\) only adds finitely many linear boundaries. Fixed-window experiments need not reproduce either distribution. This law is for the **excluded** set, not for unresolved cases or putative counterexamples.

## Independent exact counting

[The C++17 implementation](verify/cubic-lattice-count.cpp) computes no binomial coefficients. A brute-force scan calls only the two original-coordinate predicates and is compared against an independent geometric sum at **every cutoff \(1\le N\le512\)** for all rows and for \(4\mid n\); it checks the union, each cubic cut and the old square cut separately.

For the second computation, at fixed \(d\) the Möbius term \(z\) changes primitive coordinates into unrestricted positive \(b',a'\) with \(B=\lfloor N/(dz)\rfloor\). Put \(H=\min(B,\lfloor10d^2/(3z)\rfloor)\), \(C=\lfloor d^2/(3z)\rfloor\), and \(q=1\) or \(4/\gcd(4,dz)\). For \(b'\le H\) count all \(a'\le b'/2\); above \(H\) count exactly \(C\). Sum only over positive \(b'\) divisible by \(q\), then remove \(j<4\) in the original coordinates. This implements inclusive inequalities at equality, without floating point. [Fixed outputs](verify/cubic-lattice-count.txt).

From this directory:
```sh
c++ -O2 -std=c++17 -Wall -Wextra verify/cubic-lattice-count.cpp -o /tmp/cubic-lattice-count
/tmp/cubic-lattice-count 1000000
```
The executable uses \(O(N\log(2N))\) integer operations and \(O(N)\) memory. Both asymptotics and the limiting distribution above are **paper proofs**, not Lean claims. Primitive-point density and Möbius inversion are classical; the specific constants concern the two repository envelopes, not a new general principle. No claim of first publication is made.

## What was lost by collapsing the actual cubic to two linear cutoffs?

The earlier paper inequality, used here as already established, says that a bad pair must satisfy
\[
 (n-1)(n-2) \le 3a(b-a)(b-2a),\quad (b,a)=(n/d,j/d).
\]
We count **only this real magnitude condition**, not any stronger arithmetic statement. For rows \(n>100\), let \(F_N\) denote its strict failure set. The elementary rational polynomial inequality [in Lean](CubicDomain.lean) verifies \(E_N\subseteq F_N\) on these rows. Then
\[
 |F_N|=CN^{5/3}+O(N^{4/3}),\qquad
 C=\frac{3\pi}{10\sqrt3\,\zeta(2)}(4/3)^{1/3}
 =0.364089580579\ldots.
\]
Thus the uncollapsed inequality already excludes \(C/c=1.2149261800\ldots\) times as many points as the two simple cutoffs in their leading term. Conversely the box omissions are about 17.69% of the full geometric exclusion set. **Both** still exclude a vanishing share of the full triangle. These are input-geometric consequences of earlier results and constitute no new prime-divisor test.

At \(N=10^6\) and \(101\le n\le N\), the full curve rejects **3,640,104,614** pairs compared to **2,996,199,824** for the box. The corresponding counts imposing both \(4\mid n\) and \(j^2\ge n\) are **1,497,156,824** versus **1,229,031,329**. The lower row cutoff matters when comparing tables.

**Derivation.** For \(t=y/x\), define \(f(t)=3t(1-t)(1-2t)\). The exact magnitude cutoff is \(d^3>x f(t)/[(1-1/x)(1-2/x)]\). Start with \(d^3>xf(t)\) and repeat the primitive-area argument above. At fixed \(d\), the new boundary has the parametrization \(x=d^3/f(t),\ y=d^3t/f(t)\). The first coordinate is monotone on either side of the one interior maximum of \(f\); the second is increasing. Clipping to the box therefore leaves at most a fixed number of monotone arcs of total length \(O(N)\), enough for the same cell discrepancy after scaling. Strict versus non-strict cuts do not affect the error estimate, including the terms at an integral threshold. The integrated \(O(T^{-2})\) error is \(O(N^{4/3})\) since \(f^{-2/3}\) is integrable at both simple zeros, \(0\) and \(1/2\).

For \(x<\sqrt N\) the entire lattice triangle contains only \(O(N)\) points. In the remaining rows the exact denominator changes the homogeneous threshold by a factor \(1+O(N^{-1/2})\). Squeeze between two fixed (for that \(N\)) homogeneous cuts. The primitive-cell bounds are uniform under these dilations and the main-term difference is \(O(N^{7/6})\), proving the assertion for the exact finite-row condition.

The leading coefficient is \((3/5)\zeta(2)^{-1}\int_0^{1/2}f(t)^{-1/3}\,dt\). Substitution \(u=1-2t,\ v=u^2\) gives
\[
 \int_0^{1/2}f(t)^{-1/3}\,dt
 =\tfrac14(4/3)^{1/3}\mathrm B(1/3,2/3)
 =\frac{\pi}{2\sqrt3}(4/3)^{1/3}.
\]
[The actual interval integral and endpoint handling](CubicAngular.lean) were independently checked by the Lean kernel with Mathlib's Beta function and Euler reflection; this does **not** certify the entire lattice-point asymptotic. The \(4\mid n\) leading coefficient is again \(5C/12\) by periodic weighting. Removing \(j^2<n\) again changes only the error: above \(x=4\sqrt N\) this strip has \(t\le1/4\) and \(xf(t)\gg y\); smaller \(x\) accounts for \(O(N)\) points. As for \(E_N\), counting the enclosing strip rather than a parabola suffices.

[An independent exact count](verify/cubic-curve-count.cpp) checks the full inequality on literal coordinates, then compares an independent Möbius count with two monotone portions of the column cubic. Every cutoff to 512 and each hundredth cutoff to 2,000 agree for the unrestricted, mod-four, parabola-complement and joint subpopulations. It uses integer arithmetic, checks the strict direction at equality, and never evaluates a binomial coefficient. [Fixed output](verify/cubic-curve-count.txt).

```sh
c++ -O2 -std=c++17 -Wall -Wextra -Werror verify/cubic-curve-count.cpp -o /tmp/cubic-curve-count
/tmp/cubic-curve-count 1000000
bash verify/replay-cubic-geometry.sh /path/to/pinned/mathlib4
```
