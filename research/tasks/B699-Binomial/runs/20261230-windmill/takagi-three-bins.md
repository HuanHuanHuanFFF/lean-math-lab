# Three spatial bins for the ternary Takagi function: exact optimum and eight optimizers

For the uniform central low carry count and \(B_m(K)\) of the [previous note](third-index-spatial-takagi.md),
\[
 \lim_{m\to\infty} B_m(3)=5/8 .
\]
The optimal **continuum** breakpoints are precisely the midpoint and one of \(1/18,1/6,1/3,4/9\), or the reflection of one of these four pairs about \(1/2\). In particular, optimizers need not be equally spaced and their continuum limit need not be unique. Every sequence of optimal finite-grid pairs approaches this eight-point set. The lattice-pinning argument below strengthens this: exactly two configurations survive on all sufficiently fine grids.

This is a paper proof with one finite, exact-arithmetic interval certificate. It concerns a continuous variational problem arising from a fixed ternary Pascal statistic. No consequence for unresolved indices of Erdős #699, no new special function and no priority claim. The finite certificate here has not been ported to Lean.

## Normalize the variational problem

Write \(T(t)=\sum_{j\ge0}3^{-j}\|3^jt\|\) (distance to the nearest integer), \(H=1/2,\ M=T(H)=3/4,\ c=M/H=3/2\). For \(0\le x\le y\le1\), let \(E(x,y)\) be the sum of squared increments of \(T\) divided by span over the three intervals determined by \(x,y\). Collapsed intervals contribute zero by the known modulus \(O(h(1+\log(1/h)))\). The [previous summatory and compactness proof](third-index-spatial-takagi.md) gives the limiting explained variance as \(\frac14\max E(x,y)\). Inserting a point in a segment of lengths \(a+b\) increases its energy by \(ab/(a+b)\) times the squared difference of the two resulting slopes. This identity underlies both relocations below.

On \([0,H]\), \(T(H-t)=M-T(t)\), term by term because every power of three is odd. On the entire line \(T\) is period one and \(|T(a)-T(b)|\le T(a-b)\) by the triangle inequality on the circle. Also \(T(t)\le M\).

## The half-interval hull and a sharp anchored cut

Set \(t_j=1/(2\cdot3^j)\). At these points \(T(t_j)=(j+c)t_j\). On \([t_{j+1},t_j]\) the line interpolating these endpoint values is an upper bound: indeed globally on \([0,H]\), \(T(t)\le (j+1)t+M/3^{j+1}\) by bounding the first \(j+1\) tents by \(t\) and the remaining sum by its maximum. Thus the indicated broken line is the exact upper concave envelope. Its reflection around \((H/2,M/2)\) is the lower convex envelope.

Two consequences:
1. \(T(t)^2\le (9/8)t\) on \([0,H]\). By convexity of the quadratic-over-linear energy it suffices to check the upper vertices, where \(T(t_j)^2/t_j=(j+c)^2/(2\cdot3^j)\) is largest at \(j=0\). The bound also holds for all \(t\ge0\), by periodic reflection for the smaller fractional part, or by \(T(t)\le M\) for \(t\ge H\).
2. If the midpoint is already a breakpoint, the largest gain from a new breakpoint in one half is \(1/4\) in unscaled energy, exactly at \(t_1,t_2,H-t_1,H-t_2\) in the left half. In fact put \(u=2t,\ F(u)=2T(t)-cu\). The gain is \(F(u)^2/[2u(1-u)]\). The upper vertices of \(F\) are \((3^{-j},j3^{-j})\); the lower ones are their reflected negatives. The strict concavity of \(\sqrt{u(1-u)}\) reduces the bound \(|F(u)|\le\sqrt{u(1-u)/2}\) to the vertices and excludes equality between distinct vertices. At upper interior vertices the required ratio is \(j^2/(3^j-1)\le1/2\), with equality exactly for \(j=1,2\) (induction from \(j=2\)). Endpoints are collapsed. The midpoint alone has energy \(9/4\), hence the anchored maximum is \(5/2\).

## Opposite halves: it is better to use the midpoint

Take strictly interior cuts \(x=H-a,\ y=H+b,\ 0<a,b<H\), and write \(L_t=T(t)/t\). Temporarily insert \(H\). Relative to the anchored energy \(9/4\), the enlarged partition has gains \(G(a),G(b)\) with \(G(t)=t(L_t-c)^2/(1-2t)\). Removing \(H\) costs \(D=\frac{ab}{a+b}(L_a+L_b)^2\). We have \(G(t)\le tL_t^2\): this reduces to
\[
 (M-T(t))^2\le(9/8)(H-t),
\]
which is consequence 1 at \(H-t\). Since both slopes are positive, \(D>\min(aL_a^2,bL_b^2)\); divide by the smaller quantity and use \((\sqrt a+\sqrt b)^2>a+b\). Thus removing the midpoint costs strictly more than removing at least one of the proposed cuts. No such pair is optimal.

## Same half: relocating the outer cut

By symmetry take \(x=H-a,\ y=H-b\) with \(0<b<a<H\). Insert \(H\). If \(y\) is then removed instead of \(H\), the energy increases provided
\[
       (L_b-L_a)^2(1+2b)<(1-b/a)(L_b+c)^2.                 \tag{*}
\]
Indeed the cost of removing \(y\) is \(ab(L_b-L_a)^2/(a-b)\), the cost of removing \(H\) is \(b(L_b+c)^2/(1+2b)\). We verify (*) as follows.

*Scale.* If \(a<1/6\), multiply both inputs by \(3\) until \(1/6\le a\le H\). On each such step \(L_t=1+L_{3t}\) for both inputs. A strict inequality at the larger scale implies it at the smaller scale: the difference of slopes is unchanged, the left multiplier decreases and the right slope sum increases. We may therefore use \(1/6\le a\le1/2\).

*Small \(b\).* If \(b\le1/100\), then \(L_b\ge3\) using the first three linear tents, whereas \(L_a\le1+M/(3a)\le5/2\). Also \(T(b)+cb\le\sqrt{9b/8}+cb<1/6\le T(a)+ca\). This last strict inequality gives \((L_b-L_a)/(L_b+c)<1-b/a\). Since \(2a\le1\) implies \((1-b/a)(1+2b)\le1\), (*) follows.

*Near the diagonal.* Put \(h=a-b\le1/216\). We have \(b\ge35/216,\ L_b\le1+1/(4b)<3\) and \(L_b\ge1\). The modulus after removing three terms gives \(T(h)\le3h+\sqrt{h/24}\) by consequence 1 applied to \(27h\). Thus
\[
 {a|L_b-L_a|\over\sqrt{ah}}
 \le {hL_b+T(h)\over\sqrt{ah}}
 \le \sqrt6(6/\sqrt{216}+1/\sqrt{24})=3/2
 < (L_b+c)/\sqrt{1+2b},
\]
as required.

*Compact remainder: reproducible integer certificate.* For \(1/6\le a\le1/2,\ 1/100\le b<a,\ a-b\ge1/216\), subdivide both coordinates with mesh \(1/M_0,\ M_0=2\cdot3^6\). The six-term truncated sum \(T_6\) is affine on every mesh cell. If \(k\) is a grid index, \(d_k=M_0T_6(k/M_0)\) is the sum of the distances of \(k\) to the nearest multiples of \(M_0/3^j,\ j=0,\ldots,5\). Consequently \(2M_0 T\) on cell \(k\) lies between \(l_k=2\min(d_k,d_{k+1})\) and \(u_k=2\max(d_k,d_{k+1})+3\); the last 3 bounds the full tail.

After clearing positive denominators, (*) becomes \((aT(b)-bT(a))^2(1+2b)<a(a-b)(T(b)+cb)^2\). For the cell pair \(i,j\) containing \(a,b\) respectively, a rigorous sufficient check is
\[
 \max\{|(i+1)u_j-jl_i|,\, |i l_j-(j+1)u_i|\}^2
 (M_0+2(j+1))
 < M_0 i (i-j-1)(l_j+3j)^2 .
\]
The [standalone Python certificate](verify/takagi-three-relocation.py) checks all **226,719** boxes in a slight superset of the compact region using integers only; the greatest ratio of its left bound to its right bound is \(115591591/262822239<1\). Run `python3 verify/takagi-three-relocation.py`. The boxes enclose *every real input*, not a test of the inequality only at grid points. This completes the same-half relocation argument.

Collapsed cuts have energy at most the known two-segment maximum \(9/4\). All unanchored distinct pairs have now been strictly improved, so the anchored list is exhaustive. Sharp localization and exact finite three-bin formulae are not implied. The underlying function and its connection to digital summation are classical; see the references in the preceding note. The optimum reported here is a new addition to this repository, not an established claim of historical priority.


**Kernel-checked finite component.** [TakagiThreeCertificate.lean](TakagiThreeCertificate.lean) verifies a second, coarser mesh (1/486) with Lean kernel reduction; `compact_certificate` does not use native evaluation, an oracle, or `sorry`. It proves the integer box inequalities only. The analytic comparison between real points and these boxes, and the full continuum classification, are not claimed as Lean theorems here.

## Exact lattice pinning: only two of the eight continuum optima survive

For **all sufficiently large** \(m\), exactly two pairs of finite cut
indices maximize the actual explained variance:
\[
 \left(\frac{P+1}2,\frac{2P}3\right),\qquad
 \left(\frac{P+1}2,\frac{5P+3}6\right),\qquad P=3^m.
\]
In particular
\[
 B_m(3)=\frac{(P-1)^2(5P+1)}{8P^2(P+1)}
       =\frac58-\frac{14P^2-3P-1}{8P^2(P+1)} .
\]
The loss has leading term \(7/(4P)\), not a logarithmically inflated
grid error. The same pair assertion was checked exhaustively for
\(2\le m\le8\); no explicit threshold for the eventual analytical argument
below is claimed, so this is **not** a proof for every \(m\ge2\).

**Why rounding is forced, before comparing candidates.** Write
\(S_m=-F_m\) as in the [finite tent formula](third-index-spatial-takagi.md),
so that \(S_m\to T/2\) uniformly on the grid. At an integer cut \(n\)
each scale \(N=3^j\), \(1\le j\le m\), contributes \(1/P\) times a
periodic tent. On one period its value is \((1-1/N)k/2\) up to
\(k=(N+1)/2\), and \((1+1/N)(N-k)/2\) afterwards. The opposite
heights at a peak and at a trough therefore need different rounding.

* At a reduced triadic cut \(\alpha=u/3^l\), use \(n_0=P\alpha\):
  it is an exact trough at every scale \(j\le m-l\).
* At a reduced half-triadic cut \(\alpha=u/(2\cdot3^l)\), \(u\) odd,
  use \(n_0=P\alpha+1/2\): it is an exact peak at those same scales.

For any nonzero offsets \(d\) with \(|d|/P\to0\), let \(J\) count the
scales \(j\le m-l\) satisfying \(3^j\ge4|d|+3\). Then \(J\to\infty\).
At each of these scales displacement from the pinned extremum costs at
least \(|d|/(3P)\) of oriented ordinate, since it stays on the adjacent
linear branch and both absolute slopes are at least \(1/3\).
Every shorter fine scale also contributes with the favorable sign;
the at most \(l\) coarse scales cost at most \(l|d|/P\) in the opposite
direction. Thus correcting the ordinate towards its peak/trough has a
gain of at least \((J/3-l)|d|/P\). This holds even for a single-grid-step
displacement and does not follow from a continuum approximation alone.

Any subsequence of grid maximizers has a further subsequence converging
to one of the eight known continuum pairs, with all segment lengths
bounded below. The energy is smooth as a function of its two abscissae
and two ordinates on such a neighborhood. At an interior ordinate its
derivative is twice the left secant slope minus twice the right one.
At the midpoint this is strictly positive. At the left supplementary
cut its sign is that of \(T(x)-cx\): positive at \(t_1,t_2\), negative
at \(1/2-t_1,1/2-t_2\), with the corresponding reflected signs on the
right. Thus all eight configurations prefer exactly the peaks and
troughs specified above, with absolute ordinate derivative bounded
away from zero in a sufficiently small neighborhood. When a nonpinned
cut is replaced by \(n_0\), the abscissa change costs only \(O(|d|/P)\)
(the other ordinates and the segment lengths stay bounded). The
favorable ordinate gain exceeds this cost. The argument treats the
other cut as fixed; no joint stationarity or independence is assumed.
A nonpinned global optimum on infinitely many grids would therefore
give a contradiction. Eventually the eight pinned pairs exhaust all
candidates.

**How the lattice removes the six ties.** For a pinned cut as above put
\(D=P/3^l\). The fine scales contribute zero at a trough and
\((3D-1)(D-1)/(8DP)\) at a peak, by summing their maxima. Evaluate the
at most two remaining coarse tents directly. Let \(W\) be the displayed
winning value; the exact margins \(W-B\), for \(P\ge27\), are:

| Pinned continuum pair (with the rounding above) | Margin |
|---|---|
| left supplementary \(1/18\) or \(4/9\), then \(1/2\) | \((P-3)(9P^2-14P+9)/(8P^2(P+1)(P+9))\) |
| left supplementary \(1/6\) or \(1/3\), then \(1/2\) | \((P-3)(P-1)/(2P(P+1)(P+3))\) |
| \(1/2\), then \(17/18\) or \(5/9\) | \(3(P-1)/(8P^2)\) |
| \(1/2\), then \(5/6\) or \(2/3\) | zero |

[Lean cleared-margin certificate](TakagiPinnedMargins.lean) checks every
polynomial factorization, all denominators' positivity, the strict six-way
comparison and the winning rational expression for the eight explicit
candidate ordinates. This does not formalize the analytic pinning lemma.
[Symbolic reconstruction](verify/takagi-pinned-margins.py) derives the
ordinates and margins directly from the tents;
[exhaustive cut-pair checker](verify/takagi-finite-three.py) tests the
unrestricted discrete problem using the raw carry statistics and integer
cross-products (pass \(\texttt{--extended}\) for \(m=8\)). The continuum
symmetry \(x\mapsto1-x\) is broken by the one-sided integer carry threshold.
This is a result about finite digit statistics, not further original-index
coverage.
