# Sliding-window entropy, consecutive permutation patterns, and the one-carry phase change

**A question from [the signed-ray analysis](rational-ray-depth-jump.md)
has a general answer.** For every prime \(p\), put
\(A=1+p+p^2,\ B=A+p^3\). Among the ordinary coefficients
\({n\choose\lfloor An/B\rfloor}\), permitting **one** \(p\)-carry
strictly increases the exponential counting base over zero carries;
every further *fixed* allowance has the same one-carry exponential
base. Previously this was known here only for \(p=2,3,5,7\) by
four independent finite calculations. The proof here covers every
integer box capacity, not increasingly many prime samples.

**General structure.** Write \(L=m+1\ge2\) for the number of boxes,
\(K=p-1\) for their capacity, and \(H\) for *hole* mass (the
complement of the earlier digit mass). Let \(\rho_{L,K}(H)\) denote
the within-level Perron root. The sequence in **every integral**
\(H=0,\dots,LK\) is log-concave. Thus, in this repunit family,
successive returns in *logarithmic* growth from allowing one more
carry are nonincreasing; once a further carry produces no exponential
increase, a later fixed carry cannot unlock one. This claim concerns
exponents, not polynomial prefactors or finite rows.

## Sliding words rather than a large signed-state graph

At one step holes \((a,b,c,\dots)\) become
\((b+w,c,\dots,a-w)\) for \(0\le w\le\min(a,K-b)\).
Record \(x_t=a-w\), the newly parked final digit. The other \(L-1\)
parked digits are the previous \(L-1\) letters in order; the first
hole count is \(H\) minus their sum. For \(N\ge L\), the words are
therefore **exactly** those with
\[
 0\le x_i\le K,\qquad
 \sum_{\text{any }L-1\text{ consecutive}}x_i\ge H-K,\qquad
 \sum_{\text{any }L\text{ consecutive}}x_i\le H .
\]
Each initial block of \(L-1\) letters determines the entire initial
state. The upper bound for that first sum follows from extension by
the first \(L\)-th letter; likewise at the right boundary. The
difference between \(N\) letters and \(N-L+1\) transfers does not
affect the root. Most notably the flux is *not* particle-hole
symmetric: for \(K=1,L=4\), hole masses 1 and 3 already have
different roots.

Write the constraints in cumulative integer heights \(z_t=\sum_{i\le
t}x_i,\ z_0=0\). Each is an integer upper bound on a difference
\(z_j-z_i\). Take a viable path at \(H-1\) and another at \(H+1\).
Both the coordinatewise floor and ceiling of the midpoint give
viable paths at \(H\): a difference of rounded midpoints stays
below an integer upper bound on the unrounded difference. This uses
**heights**, not independent rounding of the letters. By the discrete
midpoint inequality ([Halikias, Klartag, Slomka, Theorem 1.2](https://arxiv.org/html/1911.04392),
at weight \(1/2\)), the square of the number of viable length-\(N\)
paths at \(H\) is at least the product for \(H-1,H+1\). Taking
\(N\)-th roots gives the claimed log-concavity. Each sector is
nonempty and has positive root. The earlier exact access theorem
identifies the rate under allowance \(d\) as the running maximum of
these roots at \(H/K=0,1,\ldots,\min(L,d+1)\). A concave sequence
restricted to an arithmetic progression is concave; its running max
is concave too.

## A continuous invariant with a permutation interpretation

For \(0<r<L\) integral take \(H=rK\). Allow real letters in
\([0,1]\) with the same window constraints at unit capacity and
threshold \(r\); write \(V_N(r)\) for their Lebesgue volume. Then
\(\lambda_L(r)=\lim V_N(r)^{1/N}\) exists by submultiplicativity
(discard constraints across a join). It is positive: pick any small
interval of letters strictly between \((r-1)/(L-1)\) and \(r/L\).
More generally \(\lambda_L(\theta)\) is **concave**, not merely
log-concave, for real \(0<\theta<L\), by ordinary Brunn–Minkowski
on the convex finite word polytopes and passage to the limit.

For integral \(r\) there are explicit uniform bounds
\[
        K\lambda_L(r)\le \rho_{L,K}(rK)
                      \le (K+\delta)\lambda_L(r).
\]
For the left bound, round down all cumulative heights after
multiplying by \(K\); this takes every viable continuous path to a
viable integer path, with each fiber of volume at most \(K^{-N}\).
The height coordinate change has determinant one. For the right
bound, choose \(\beta,\delta\) with
\[
 1\le\beta\le\delta-1,\quad L\beta+1\le r\delta,\quad
 (L-1)\beta-1\ge(r-1)\delta .
\]
They exist since \((r-1)/(L-1)<r/L\). At each integer height path
\(z\), vary independently \(z_t+\beta t+\epsilon_t,\ 0\le\epsilon_t<1\),
keeping \(\epsilon_0=0\), then divide by \(K+\delta\). These disjoint
cubes stay inside the continuous word polytope: each relevant
difference takes at most one unit of roundoff. This proves the
right bound. For \(L=4,\ r=1,2,3\), use respectively
\((\beta,\delta)=(1,5),(2,5),(5,7)\).
The same integer rounding gives an exact layer decomposition:
every capacity-\(K\) integer word at mass \(rK\) is a sum of \(K\)
binary words at mass \(r\). Take their height functions to be
\(\lfloor(z_t+a)/K\rfloor,\ 0\le a<K\); they sum to \(z_t\).
This is the elementary consecutive-window instance of the integer
decomposition behavior of alcoved polytopes, not a claim of a new
general polytope theorem.

For a concrete interpretation take independent uniform points
\(w_0,\ldots,w_N\) on the unit circle. The positive circular
increments \(x_t=(w_t-w_{t-1})\bmod1\) are themselves independent
uniform variables (condition successively on the earlier points).
The ceiling of a window sum is the number of **cyclic descents**
of the corresponding \(w\)-word, counting the closing pair from
last to first. Ties have probability zero. Hence \(V_N(r)\) is
exactly the fraction of permutations of \(N+1\) symbols for which
every consecutive block of \(L+1\) has at most \(r\) cyclic descents
and every block of \(L\) has at least \(r\). Equivalently they have
**exactly** \(r\) at both lengths: deleting an entry from a cyclic
word cannot increase its number of descents. These are *consecutive*
patterns in a single permutation, not independently sampled windows.
For \(L=4,N=7\) the three numerators over \(8!\) are respectively
112, 936 and 16. Independently, multiplying these fractions by
\(7!\) gives the seventh finite difference of integer word counts
at capacities 0 through 7: in prefix coordinates the constraint
matrix is a network difference matrix, so the polytope is integral
and this is the leading Ehrhart coefficient check.

## Proving strictness for all four-box capacities

For a physical triple of letters \(a,b,c\) with
\(H-K\le a+b+c\le H\), the transition chooses the following digit
\[
        \max(0,H-K-b-c)\le d\le\min(K,H-a-b-c)
\]
and shifts to \(b,c,d\). For any positive rational test vector \(v\),
the extreme component ratios of \(Mv/v\) bracket its Perron root.
Thus **any** rounded integer iterate that remains positive suffices;
convergence assumptions and floating eigenvalues play no role.

At capacity 64 the [integer certificate](verify/four-box-bounds.cpp)
gives lower bound \(31.819917\) for the middle root, and upper bounds
\(25.971727,17.009552\) for hole masses 64 and 192. The continuous
sandwich then gives, for every \(K\ge40\),
\[
 K\frac{31.819917}{69} >
 \max\left\{(K+5)\frac{25.971727}{64},
            (K+7)\frac{17.009552}{64}\right\}.
\]
It is enough to check these two linear comparisons at 40 and for the
slopes. The left side is a lower bound for \(\rho_{4,K}(2K)\); the
right side bounds the other two nontrivial sectors from above. For
\(1\le K\le39\) the direct finite certificate gives a minimum
separation of 0.020986. Root one at the two extreme sectors cannot
win. Together with the exact access threshold, this proves the
all-prime one-carry result.

For a second proof of the infinite tail entirely in integer words,
choose \(t\) a power of two with \(40\le q=\lfloor K/t\rfloor\le79\).
Dividing all letters by \(t\) and rounding down costs at most \(t\)
per letter. For mass \(K\) this bounds the rate by
\(t\rho_{4,q}(q)\). For mass \(3K\) first complement the letters:
triple sums are at most \(K\) and four-sums at least \(K\).
Coarsening leaves triple sums at most \(q\) and four-sums at least
\(q-3\); adding three to each coarse letter gives the complemented
class at capacity \(q+9\), hence upper bound
\(t\rho_{4,q+9}(3(q+9))\). For the middle lower bound put
\(b=q-6,\ \Delta=K-tb,\ c=\lceil\Delta/3\rceil\).
Replace each coarse middle letter \(x\) independently by
\(tx+c+e,\ 0\le e<t\). Here \(3c\ge\Delta\) and
\(2c+2(t-1)\le\Delta\); the fine letters, triple minima and
four-letter maxima all obey their bounds. This gives lower bound
\(t\rho_{4,b}(2b)\). Across the 40 indicated values of \(q\)
the certified coarse margin before scaling by \(t\) is at least
0.694339. The two infinite-tail arguments have different rounding
mechanisms.

**Evidence.** Compile the C++17 source with `c++ -O3 -std=c++17`
and run without arguments; a capacity argument prints all three
outward-rounded intervals in millionths. [Independent Python](verify/four-box-crosscheck.py)
enumerates 384 word/path counts and 20 permutation/volume tests.
Its optional `--all` uses integer NumPy arrays, a different weight
normalization, and a different iterate to recheck every finite
strict margin (0.020988 direct, 0.690547 after scaling).
[Lean](PascalSlidingBoxes.lean) certifies the exact local hole
transition, midpoint rounding, coarse lower and upper inequalities,
and the two height-layer identities. The midpoint counting theorem,
entropy limits, Perron comparisons and computer-assisted all-capacity
conclusion are paper/replayable results, not a claimed end-to-end
Lean certification. This concerns a prescribed-color Pascal geometry
subproblem; not a solution of Erdős #699 or a verified priority claim.
