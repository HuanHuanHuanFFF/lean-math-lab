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
