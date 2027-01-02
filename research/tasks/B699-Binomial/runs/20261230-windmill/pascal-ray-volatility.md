# Volatility is minimized exactly on the countable rational Pascal rays

Take a reduced lower-half rational slope \(A/B\), \(C=B-A\), and
one prescribed odd prime \(p\). In a complete block \(0\le q<p^k\)
look at the actual depth \(v_p{Bq\choose Aq}\). Its asymptotic mean
is \(k/2+O(1)\) and its variance is \(k\sigma^2+O(1)\).
In particular this is **not** yet the experiment of conditioning
an actual dyadic-window loss: see [where the two experiments
disagree](#variance-and-extreme-weights-can-misorder-the-physical-event).

Put \(F=(p+1)/(12(p-1))\). Then
\[
 \sigma^2=F(3+2T),\qquad
 T=\begin{cases}
 (p^{v_p(A)}-1)/(BC),&p\mid A,\\
 (p^{v_p(C)}-1)/(AB),&p\mid C,\\
 -(p^{v_p(B)}-1)/(AC),&p\mid B,\\
 0,&p\nmid ABC .
 \end{cases}
\]
At most one case of divisibility applies. The homogeneous central
limit theorem and this closed variance coefficient are **corollaries
of the prior Drmota–Krattenthaler theorem**, not a new CLT. Indeed
replace each coefficient \(D\in\{A,C,B\}\) by
\(D'=D/p^{v_p(D)}\) before applying their joint digit-sum covariance:
trailing zero digits make no change. With signs \(+,+,-\) the
off-diagonal correction reduces to
\((B'-A'-C')/(A'B'C')\). See
[Theorem 1, arXiv:1803.02178v2](https://arxiv.org/pdf/1803.02178).
Below are an independent place-by-place proof, the sharp all-slope
ordering and exceptions to an inference from that ordering.

**Minimum, next distinct value, supremum.**
For \(0<A/B<1/2\), \(\sigma^2\ge F\) with equality **exactly** at
\(\theta=1/p^a,\ a\ge1\). These are also exactly the
[countable geometric vertex sections](rational-pascal-rays.md).
Thus an average fluctuation and a zero-carry fractal classification,
which a priori concern different samples, single out the same rays.

Let \(Q\) be the smallest power of \(p\) at least 5. The unique
next slope after these minimizers is \(2/Q\), with
\(\sigma^2=F[3-(Q-1)/(Q-2)]\). At 3 the minimum and runner-up
are \(1/6,13/42\) respectively; at 5 they are \(1/8,5/24\).
The supremum is \(5F\), is not attained, and is approached on
\(1/(p^a+1)\).

For the lower bound use
\(p^{v_p(B)}-1\le B-1\le AC\); equality requires \(B\) a power
and \(A=1\) or \(C=1\). In our open lower half only \(A=1\)
is possible. If \(B\) has a nontrivial factor coprime to \(p\)
then \((p^{v_p(B)}-1)/(AC)<1/2\). If it is a power and \(A\ge2\),
then \(AC\ge2(B-2)\); the resulting
\((B-1)/(2(B-2))\) decreases strictly with \(B\), which must now
be at least \(Q\). The claimed runner-up is admissible since \(p\)
is odd. For the other endpoint each positive correction is \(<1\),
and \(A=1,C=p^a\) approaches 1.

**Accumulation spectrum.** The accumulation points of the set
of *distinct* possible \(T\)'s are exactly
\[
 \{0\}\ \cup\ \{1/a:a\ge1,\ p\nmid a\}
       \ \cup\ \{-1/a:a\ge2,\ p\nmid a\}.
\]
In particular the actual minimum \(-1\), though realized on infinitely
many rays, is isolated **as a value**. The only accumulation point
of this displayed derived set is zero. Proof: along denominators
tending to infinity, a negative correction bounded away from zero
forces the smaller summand \(A\) and the cofactor \(B/p^{v_p(B)}\)
bounded, since \(C>B/2\). Hold them fixed on a subsequence; the
limit is minus the reciprocal of their product. Product one gives
only the identical exact value \(-1\). For a positive nonvanishing
correction, if the divisible summand is \(D=u p^v\) and the other
is \(a\), the expression \((p^v-1)/(a(a+u p^v))\) forces \(au\)
bounded, giving the positive reciprocals. Both factors in either
product are units modulo \(p\). Conversely use \(A=1,\ B=a p^v\)
on the negative side, \(A=1,\ C=a p^v\) on the positive side.
Nonconstant values tend to the stated limits; zero is also a limit.

## Independent stationary calculation

Let \(g(x)=\lfloor Bx\rfloor-\lfloor Ax\rfloor-\lfloor Cx\rfloor\)
on the unit interval. Write \(b(x)=\{x\}-1/2\), so
\(g(x)-1/2=b(Ax)+b(Cx)-b(Bx)\). For positive integers \(D,E\),
\[
 \int_0^1 b(Dx)b(Ex)\,dx=\frac{\gcd(D,E)^2}{12DE}.
\]
To see this directly, remove the common divisor by invariance of
Lebesgue measure under integer multiplication modulo one.
For coprime \(D,E\) write \(DE x=k+u\). The uniform residue
\(k\bmod DE\) has independent residues modulo \(D,E\); the same
independent uniform \(u\in[0,1)\) contributes \(u/E\) and \(u/D\)
to the two fractional parts. The surviving covariance is just
\(\mathrm{Var}(u)/(DE)\). No independence of *different digit
positions* is being assumed.

In the stationary digit process the lag-\(\ell\) correlation of
the carry indicator is
\[
 R_\ell=\operatorname{Cov}(g(x),g(p^\ell x))=
 \frac{3+\tau_\ell}{12p^\ell}.
\]
Here \(\tau_\ell=0\) in the all-unit case; otherwise replace the
numerator \(p^v-1\) in the relevant signed case of \(T\) above by
\(p^{2\min(v,\ell)}-1\). To check: sum the fractional-part covariance
over the nine signed pairs. Diagonals give 3 after scaling;
the unmodified off-diagonal terms cancel because \(A+C=B\).
Only the ordered pairs whose **first** multiplier contains \(p\)
have excess. For instance when \(p\mid C\) that excess is
\((p^{2\min(v,\ell)}-1)(1/A-1/B)/C\).
Thus \(R_0=1/4\); summing \(R_0+2\sum_{\ell\ge1}R_\ell\) gives
the stated \(\sigma^2\), since
\(\sum_{\ell\ge1}(p^{2\min(v,\ell)}-1)p^{-\ell}
=(p+1)(p^v-1)/(p-1)\).
The lag law concerns the stationary core, **not** an asserted
pointwise formula for the first digits of a finite coefficient.

For the \(O(1)\) variance error on complete blocks, use the
[finite positive pressure chain](pascal-ray-pressure.md) near
weight one. Its moment generating polynomial, including the
bounded high-digit flush as a terminal vector, is a simple
Perron term times an analytic positive boundary prefactor plus an
exponentially smaller term. Differentiating the analytic log twice
at one (in log-weight coordinates) gives \(k\sigma^2+O(1)\);
the stationary sum identifies that coefficient. Thus this proof
does not rely on transferring the original paper's displayed error
bound unchanged.

## Variance and extreme weights can misorder the physical event

For ternary slope \(3/11\) the variance is **larger** than on every
all-unit direction, but its actual moving-loss Perron root at weight
\(1/3\) is **smaller**: \(2.21159809\ldots\) rather than
\((4+\sqrt7)/3=2.21525043\ldots\). For a sharper counterexample,
on \(11/35\) both the ordinary variance **and the true zero-depth
homogeneous loop root** exceed their all-unit counterparts, yet
the actual \(1/3\)-weighted root is only \(2.21514688\ldots\).
This reversal cannot be explained away by an inaccessible
all-zero component: the 34-state zero-cost component actually contains
the origin and has root in \((2.000207892,2.000207893)\).
The rarity exponent moves in the opposite direction to the root.

In fact the latter pressure changes its ordering **exactly twice**
as the weight \(0<z<1\) increases. At weights \(1/200,1/3,1/2\)
its signs relative to the all-unit Perron root are \(+,-,+\).
The crossing weights are approximately \(0.017317548953\) and
\(0.365823489288\). For \(3/11\) there is exactly one such crossing,
at \(0.463635596393\ldots\). These are intersections of distinct
analytic positive pressures, not singularities of an individual one.

**Exact uniqueness certificate.** At \(p=3\) parametrize the all-unit
upper root by \(2<t<3,\ z=t(t-2)/(2t-3)\), monotonically. Any
intersection makes
\[
  \det\!\big(t(2t-3)I-(2t-3)M_0-t(t-2)M_1\big)=0
\]
where \(M_0,M_1\) count respectively no-carry/carry edges. The
68-state determinant at \(11/35\) is a polynomial of degree at most
136, reconstructed from **137** exact integer evaluations and checked
at three further integers. Apart from the elementary factors at
\(0,1,3/2,3\), its degree-52 factor has exactly two real roots in
\((2,3)\), independently isolated in disjoint rational intervals.
The certified component-ratio signs above guarantee both roots are
intersections of the **Perron** branches. At \(3/11\) the nontrivial
factor has degree 10 and exactly one root there. See
[SymPy replay](verify/ray-pressure-roots.py); the proof uses exact
rational intervals and integer determinant arithmetic, not plots.

[Finite survey](verify/ray-pressure-survey.cpp): among all reduced
\(A/B\in(0,1/2)\) with \(B\le400\), the sign predicted by the
variance perturbation is reversed at weight \(1/p\) on 7,442 slopes
for 3 and 4,590 for 5 (all-unit exact ties kept separate).
The reciprocal minimizers of the variance also minimized pressure at
this one weight throughout this **finite** survey. No general
extremal pressure theorem follows. [Independent stationary check](verify/pascal-ray-variance.py):
1,920 exact lag calculations and 76,114 reduced-slope tests for the
variance extrema. [Lean](PascalRayVariance.lean) certifies the
independent-outer-residue common-subcell covariance numerator,
the lower-bound equality criterion and the runner-product inequality.
The analytic extremum, pressure crossings and claims about the
unresolved original problem are not thereby Lean-certified.