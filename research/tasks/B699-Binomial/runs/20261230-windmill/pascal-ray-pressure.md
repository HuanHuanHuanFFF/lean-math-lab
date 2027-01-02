# How often does a physical window on a dyadic row lose the actual reference depth?

**Quantifiers.** Fix \(p=3\) or 5, \(2\le i\le p\), a positive fixed
odd \(u\) with \(p\nmid u\), and **any** rational
\(0<\theta=A/B<1/2\) in lowest terms. Write \(C=B-A\), \(n=u2^h\),
\(S_h=v_p{n\choose i}\). Let \(V_h(\epsilon)\) be the minimum of
\(v_p{n\choose j}\) over all *legal* columns \(i<j\le n/2\) within
\(\lvert j-\theta n\rvert\le\epsilon n\) (an empty minimum is
infinite). This scans the physical window: it does not just sample its
central column. Densities below are over \(h\to\infty\) at fixed
\(\epsilon\), **then** \(\epsilon\downarrow0\).

**Window law.** There is an explicitly defined exponent
\(0<\gamma_p(\theta)<1/2\) such that for every integer \(d\ge1\)
both the upper and lower densities of
\[
                   S_h-V_h(\epsilon)\ge d
\]
are bounded between positive constant multiples of
\(p^{-d}\epsilon^{\gamma_p(\theta)}\). The constants do not depend
on \(d,\epsilon\). No joint independence between different bases
is assumed. The same \(\gamma\) works for all the indicated \(i,u\).
The earlier [reciprocal-direction law](bulk-lag-spectrum.md) is a
special case. We do not claim density exists at every boundary width.

**What a typical loss is.** Conditional on a loss, the shortfall is
uniformly tight with a two-sided geometric tail. Nevertheless the
actual depths on *both* sides of that small shortfall typically
increase proportionally to \(k=\log_p(1/\epsilon)\):
\[
    S_h/k\ \longrightarrow\ \beta,\qquad V_h(\epsilon)/k\
    \longrightarrow\ \beta,\quad
    \beta=\left.\frac{d}{ds}\log\Lambda(e^s)\right|_{s=-\log p}>0 .
\]
Here convergence is in the iterated conditional-frequency sense:
the upper density violating either bound by any fixed positive tolerance
is \(O(e^{-c k}\epsilon^\gamma)\). In particular an exception to
*full-power* preservation almost never loses the prime itself in a
sufficiently narrow window. This is **not** a statement that an
original Erdős counterexample exists, or that all rows are covered.

| prescribed color and slope | moving \(\gamma\) | typical \(\beta\) |
|---|---:|---:|
| 3, \(13/40\) | .278564 | .1360 |
| 5, \(31/156\) | .265209 | .1181 |
| 3, \(1/3\) | .410656 | .3255 |
| 5, \(1/5\) | .402727 | .3117 |
| 3, **any** \(p\nmid ABC\) | .276027 | .1220 |
| 5, **any** \(p\nmid ABC\) | .258803 | .0991 |

The last two rows each represent infinitely many directions. Neither
a fixed-depth exponent nor a uniformly random row can substitute for
the moving benchmark of an actual dyadic row.

## The pressure is finite, reflection-symmetric, and nonsingular

Use the half-open subintervals \(I\) into which the multiples of
\(1/A,1/B,1/C\) divide \([0,1)\). The vector
\(s(x)=(\lfloor Ax\rfloor,\lfloor Cx\rfloor,\lfloor Bx\rfloor)\)
is constant on each \(I\), as is
\(g(x)=s_3-s_1-s_2\in\{0,1\}\), the ordinary factorial-ratio
floor difference. Each map \(x\mapsto(x+a)/p,\ 0\le a<p\),
takes an entire interval into one interval \(J\): multiplying a
cutpoint by \(p\) modulo one yields a cutpoint. For weight \(z>0\)
give this edge mass \(z^{g(J)}\), adding parallel edges. Define
\(\Lambda(z)\) as the Perron root. The finite graph is primitive:
a long zero suffix reaches the interval at zero, a suitable digit
word from zero reaches the inside of any interval, and zero loops at
zero. Thus the total weight of length \(k\) paths from **any** state
is between fixed positive multiples of \(\Lambda(z)^k\).

Reflecting \(x\mapsto1-x\) in interval interiors reverses digit
labels and changes \(g\) to \(1-g\). In particular
\(\Lambda(z)=z\Lambda(1/z)\). The stationary masses at \(z=1\) of
the digit-uniform chain are the interval lengths (not uniform over
states); \(\int g=1/2\). For \(0<z<1\), Jensen applied rowwise to
a positive Perron vector, then averaged using these stationary
masses, gives \(\Lambda(z)>p\sqrt z\). Indeed Jensen could be an
equality only if every edge had \(z^{g(J)}v(J)/v(I)=\Lambda(z)/p\).
The self-loops near zero and one force different values. Likewise
\(\Lambda(z)<p\) by strict Perron monotonicity and the existence of
a carry edge. Hence
\[
             \gamma_p(\theta)=1-\log_p\Lambda(1/p)\in(0,1/2).
\]
This is a statement about actual *frequencies*, not a formula for
the Hausdorff dimension of all bad triples. The tilted derivative
\(\beta\) is strictly positive: simple Perron differentiation is a
positive weighted sum over edges, including carry edges.

If \(p\nmid ABC\), the previous [uniform digit-count identity](AffinePascalCarry.lean)
lumps the weighted matrix by the incoming carry into
\(\left(\begin{smallmatrix}t+1&tz\\t&(t+1)z\end{smallmatrix}\right)\),
\(t=(p-1)/2\). Indeed the same digit is multiplied by \(A,C,B\),
all permutations modulo \(p\); exactly \(t+e\) next digits carry
when the present carry is \(e\). A strictly positive eigenvector
lifts from the smaller chain. In particular at \(z=1/p\) the
determinant is 1 and the trace is \((p+1)^2/(2p)\).

## Why translations and leading digit blocks do not change the pressure

For integers of the form \(n=Bq+a+c,\ j=Aq+a\) with fixed
\(a,c\ge0\), let \(q_t=q\bmod p^t\). Track the three quotients
\[
 \left\lfloor\frac{Aq_t+a}{p^t}\right\rfloor,\quad
 \left\lfloor\frac{Cq_t+c}{p^t}\right\rfloor,\quad
 \left\lfloor\frac{Bq_t+a+c}{p^t}\right\rfloor .
\]
The last minus the first two is exactly the level's outgoing carry.
On reading the next digit \(b\) each coordinate becomes
\(\lfloor(D b+s_D)/p\rfloor\). Thus agreement with an ordinary
interval state at **any** point couples all subsequent digits.
Starting at the origin with zero intercepts has exactly the interval
dynamics above. A final bounded number of zero digits flushes the
three quotients and yields the true valuation by Kummer.

A non-interval state after \(t\) places can arise for only \(O(1)\)
prefix words, uniformly in \(t\). Otherwise one could not have
crossed a cutpoint on adding the bounded intercepts to the numerators:
\(q_t\) must be within a fixed integer distance of one of finitely many
numbers \(p^t j/D\). Weights at \(0<z\le1\) of all such prefixes
are at most one individually. Classifying paths by the **first**
entry to an interval state bounds
\[
 \sum_{q<p^k} z^{v_p {Bq+a+c\choose Aq+a}}
       \ll \Lambda(z)^k+\sum_{t=1}^k O(1)\Lambda(z)^{k-t}
       \ll \Lambda(z)^k
\]
whenever \(\Lambda(z)>1\), in particular in a neighborhood of
\(1/p\). Finite signed intercepts with legal large arguments are
handled by translating \(q\) by a fixed integer and harmlessly
enlarging the range by a bounded number of places. The homogeneous
sum has a matching lower bound, even requiring \(p^k\le q<2p^k\):
process the \(k\) free digits first, then the single leading 1
and bounded flush. All extra weights are bounded away from zero.

## From the triangular lattice to genuine exponent frequencies

Choose a coarse digit length \(k_-=\lfloor\log_p(1/\epsilon)\rfloor-O(1)\)
and let \(Q\) be the place immediately below that leading block of
\(n\), so \(x=\lfloor n/Q\rfloor\) has \(k_-\) digits. For each
admissible \(j\), \(y=\lfloor j/Q\rfloor=\lfloor Ax/B\rfloor+O(1)\);
only boundedly many intercepts occur. Every borrow of the higher
prefix survives in the full coefficient: the lower digits may **add**
borrows but cannot cancel an existing one. Thus
\(v_p{n\choose j}\ge v_p{x\choose y}=w\). Resolving \(x\bmod B\)
put these pairs in the preceding translated families.

For \(u2^h\) the limiting frequency of the prefix \(x\) is
\(\log_p((x+1)/x)\asymp p^{-k_-}\), also within any fixed
progression of exponents, by irrational rotation. Independently of
this prefix test, for every integer \(R\ge0\)
\[
 \operatorname{dens}(S_h>R)=
        \frac{i-1}{(p-1)p^{\,R+v_p(i!)}} .
\]
In fact \(2\) generates the units modulo each power of 3 or 5;
the \(i-1\) unit residues \(1,\ldots,i-1\) are disjoint modulo \(p\).
Each fixed trailing test is a union of exponent progressions on which
the leading-digit law is unchanged. Finite two-dimensional averaging
suffices; no unjustified uniformity in a simultaneous \(h,k\) limit.
Therefore a given prefix event needing \(S_h\ge w+d\) costs
\(\asymp p^{-k_--d}p^{-w}\). Summing gives the upper bound.

For the lower bound use homogeneous integer pairs \(x=Bq,\ y=Aq\)
with \(p^{k_+}\le q<2p^{k_+}\), where
\(k_+=\lceil\log_p(1/\epsilon)\rceil+O(1)\). Their length lies
among a fixed number of possibilities. One length retains a constant
fraction of their weighted sum, and the prefix cylinders of that
length are disjoint. At **every** occurrence of one of these prefixes
the legal column \(j=Qy\) lies within \(\epsilon n\): its distance
from \(\theta n\) is \(\theta(n\bmod Q)<Q\). Its complete valuation
is precisely the prefix valuation because its suffix is all zero.
This proves the matching lower bound at every sufficiently small
width, not only on a selected sequence of widths. Keep \(d\) in both
bounds to obtain the uniform geometric tail.

Finally set \(s=-\log p,\ P(s)=\log\Lambda(e^s)\). Primitivity
makes \(P\) differentiable there. The total \(e^{s w}\)-weight of
coarse prefixes with \(\lvert w/k-P'(s)\rvert>\eta\) is
\(O(e^{-c_\eta k}\Lambda(e^s)^k)\): apply the preceding translated
upper bound at \(s\pm t\) for sufficiently small fixed \(t>0\)
(Chernoff). Cases with \(S_h/k>\beta+\eta\) either have a large
\(w\) or pay an additional geometric tail of order \(p^{-\eta k/2}\);
small \(S_h\) or a small true minimum similarly forces a small \(w\).
Together with the lower loss-frequency bound this proves both
concentration assertions. For any fixed reference depth the rate
uses only boundedly many carry edges: its exponential base cannot
exceed the spectral radius of the zero-weight graph \(M(0)\), up to
polynomial factors. Non-interval prefixes add only bounded counts
per length, as above. Since \(M(1/p)\) is irreducible with genuine
carry edges, its Perron root is strictly larger. Thus no finite
depth cap reproduces the moving-depth exponent on any rational ray.

**Certification and limits.** [Lean](PascalRayPressure.lean) proves
monotonicity for the actual higher Pascal prefix at 3/5, the affine
quotient recurrence, the floor-carry identity, and complementarity
of non-boundary floors; zero-suffix equality was previously compiled.
[Independent integer checks](verify/pascal-ray-pressure.py) compare
10,000 exact binomials, 160 full histograms and 9,600 translated
integer coefficients, then prove rational Collatz bounds on each
positive root used in the table. Derivative numbers are rounded
secant estimates, not identities. The density, transfer and pressure
arguments are paperside, not an end-to-end Lean proof or a claim
of priority. For related work on digit sums along multiples see
[Drmota–Krattenthaler, Theorem 1](https://arxiv.org/abs/1803.02178);
a normal limit for ordinary unweighted samples by itself does not give
the dyadic window frequencies here.