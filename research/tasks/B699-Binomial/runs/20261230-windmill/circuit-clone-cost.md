# The exact price of real-rooted layer counts for a single missing face

**中文摘要。** 从一个单纯形中只删去整个顶面，它就是单回路拟阵的独立复形。把顶点替换为若干不能同时选取的平行副本，要使各层计数多项式重新实根，最少要付出多少代价？对 \(n\ge2\) 个原顶点，最优总规模为
\[
 \frac{2}{\pi^2}n^3+O(n^{7/3}).
\]
总规模包含原顶点，新增数须再减 \(n\)。实数松弛中有唯一最优重量谱，而且它同时最小化**每一层**，不是只最小化顶点数；离散层数 \(k=o(n^{2/3})\) 也有统一渐近。一般秩 \(r\) 单纯复形总能只扩大 \(r-1\) 个顶点，单回路表明这个数目不能降低。这解释了布尔层谱对漏面的敏感性：**不增加 Erdős #699 的已解指标或整除覆盖**。此页有纸证、独立有理数检验和部分 Lean 证书，三者范围不同。

## Statement and the exact continuous extremizer

Replace each vertex \(i\) by \(a_i\) parallel copies: a new face chooses at most one per original vertex, and its support must be an old face. For the boundary of the simplex on \(n\) vertices (the circuit matroid \(U_{n-1,n}\)), the face polynomial is
\[
 I(z)=\prod_{i=1}^{n}(1+a_i z)-(\textstyle\prod_i a_i)z^n.
\]
We first allow real \(1=a_1\le\cdots\le a_n\); all assertions about actual clones require **integer** weights. The normalized two-level polynomial is
\[
 P(x)=\prod_i(1-x/a_i).
\]
All zeros of \(I\) are real iff all \(n\) roots of \(P-1\) are real: apart from 0 these roots are \(-1/z\), including multiplicity. The roots of \(P\) are the weights themselves. Roots of \(P-1\) are nonnegative; \(P(x)>1\) for \(x<0\).

Let \(\theta=\pi/(2n),\ B=1/\sin^2\theta\). Form the list
\[
 a^* = \{\,B\sin^2(q\theta):q=1,3,\ldots,\ q\le n\,\},
\]
repeating each weight twice except \(q=n\) (present for odd \(n\)), which occurs once. **Among all admissible positive lists with \(a_1=1\), this is the unique nondecreasing list minimizing each elementary symmetric function \(e_k,\ 1\le k\le n\), separately.** For \(1\le k<n\) these are precisely the coefficients giving the sizes of the original surviving ranks after parallel extension. In particular
\[
 \min\sum_i a_i=\frac{n}{2\sin^2(\pi/(2n))}.
\]
For any normalization \(a_1=t>0\), multiply the bound for the \(k\)-th layer by \(t^k\).

## Why every layer chooses Chebyshev

Call a real list admissible if the two levels \(P=0,1\) are totally real. For any admissible list, \(P'\) has \(n-1\) **distinct** critical points \(\xi_1<\cdots<\xi_{n-1}\), with minima \(\le0\), maxima \(\ge1\). Indeed a real-rooted \(f\) has \((f')^2-ff''>0\) off its zeros when nonconstant (logarithmic derivative, or induction on linear factors). Consecutively apply this to \(P\) and \(P-1\) to rule out a multiple critical point. Rolle and the root count on the resulting monotone branches then give the levels asserted. Also \(P\) is strictly decreasing before its first zero on \([0,1)\); in particular, a critical point at a level other than 0 and 1 has \(\xi>1\). Conversely the indicated alternating heights guarantee \(n\) crossings of each intermediate level, hence the closed limiting levels are totally real.

For any fixed \(k\), a minimizer exists: the admissible set is closed, and bounding \(e_k\) bounds each \(a_i\) since all are at least 1. The explicit Chebyshev list is feasible, so we may restrict to a compact sublevel set.

Suppose the minimizer has a *slack* critical point \(\xi\): its level is strictly below 0 or strictly above 1. Perturb by the **polynomial**
\[
 P_\tau=P+\tau x(x-1)\frac{P'(x)}{x-\xi},\qquad \tau>0\text{ sufficiently small}.
\]
It fixes both \(P(0)=1,P(1)=0\) and all other old critical-point values. At \(\xi\) the change has the sign of \(P''(\xi)\), so the slack can be reduced without violating any required alternating sign. The old points need not remain critical. The same intermediate-level crossings prove admissibility. Moreover the smallest root is still 1: on \([0,1)\), \(P_\tau/P=1+\tau x(x-1)(P'/P)/(x-\xi)\) is positive for small \(\tau\), since the apparent pole at 1 cancels even for a multiple zero. Alternatively positivity of all roots follows by continuity from the old list.

Now put \(M(s)=\prod_i(s+a_i)\), monic. Converting \(P_\tau\) back to the monic positive-coefficient polynomial gives
\[
 M_\tau(s)=\frac{M(s)+\tau s(s+1)M'(s)/(s+\xi)}{1+n\tau}.
\]
The polynomial \(M'(s)/(n(s+\xi))\) is the product of the \(n-2\) factors \(s+\xi_i\) with \(\xi_i\ne\xi\). Interlacing matches each remaining \(\xi_i\) to the distinct \(a_{i+1}\ge\xi_i\). There are two unmatched weights, each at least 1, to match with 0 and 1. Hence
\[
 M(s)\ \ge_{\rm coeff}\ s(s+1)\prod_{\xi_i\ne\xi}(s+\xi_i),
\]
strictly at every coefficient except the leading one: replacing 0 by a positive root already increases all those coefficients, since the other matched factors have positive constants. Thus a single feasible perturbation **strictly lowers every \(e_k,\ k\ge1\)**. For the trace alone the drop is explicitly \(\tau[\sum a_i+n(\xi-1)]/(1+n\tau)>0\). No flow convergence or assumption that other gaps stay shut is needed.

At a minimizer all critical levels are consequently 0 or 1. Each of the \(n-1\) simple critical points contributes a double root of \(P(P-1)\). The two remaining simple endpoints are 0 and some \(b>0\). Leading coefficients give
\[
       n^2 P(P-1)=x(x-b) P'^2.
\]
To see the location of the endpoints, the outer two monotone branches start/end at boundary levels in the full inverse image of \([0,1]\); the first is 0. With \(t=1-2x/b\) and \(T=2P-1\), the equation becomes \((1-t^2)T'^2=n^2(1-T^2)\). Differentiation and polynomial cancellation yield the Chebyshev differential equation; its normalized degree-\(n\) solution is \(T_n(t)=\cos(n\arccos t)\). Its first negative extremum occurs at \(x=b\sin^2\theta\); this is the first zero of \(P\), namely 1. Thus \(b=B\), and the full displayed list \(a^*\) follows with its multiplicities. Conversely this polynomial explicitly meets both levels in \(n\) real roots, so the bound and equality assertions are sharp.

The minimum values can be read directly from
\[
 \sum_{k=0}^n e_k(a^*)s^{n-k}
       =2(B/4)^n[1+T_n(1+2s/B)] .
\]
In particular for \(0\le k<n\) the exact coefficient is \(2(B/4)^k\frac{n}{2n-k}\binom{2n-k}{k}\). For \(k=n\) the product is \(4(B/4)^n\), the extra factor arising from the added constant. The exceptional \(e_n\) is not an actual face of the circuit complex.

## Integer classes without sacrificing the leading constant

Write \(A_q=\sin^2(q\theta)/\sin^2\theta\) for the **distinct** odd \(q\le n\). Starting from \(b_1=1\), choose
\[
       b_q=\left\lceil b_{q-2}A_q/A_{q-2}\right\rceil \quad(q=3,5,\ldots).
\]
Give the distinct \(b_q\) the same multiplicities as the Chebyshev nodes. By construction \(b_q/A_q\) is nondecreasing. Stretching logarithmic distances in this order preserves admissibility: at a positive interior peak \(x\) of the original \(P\) between consecutive pairs choose \(y=tx\) where \(t\) is any intermediate dilation ratio. For old roots below \(x\), \(y/b_i-1\ge x/a_i-1\); for old roots above \(x\), \(1-y/b_i\ge1-x/a_i\). The even number of lower factors makes their whole product positive and at least 1. Together with 0 and the outer branch this supplies every root of \(P_{\rm new}-1\), counting a tangency twice. Equivalently first use levels \(0<\lambda<1\), then take limits. No global conditioning of high-degree polynomial root finding is assumed.

Uniformly in all odd \(q\le n\),
\[
         1\le b_q/A_q\le 1+O(n^{-2/3}).
\]
Here are details sometimes missed in rounding: plain independent rounding of each weight does **not** prove this result. For \(0<v\le\pi/2\),
\[
 0\le 1/v-\cot v
  =\frac{\int_0^v u\sin u\,du}{v\sin v}
  \le\pi v/6 .
\]
Therefore, if \(b_{q-2}=(q-2)^2\), the gap between \(q^2\) and the quantity rounded up is nonnegative and at most \((2\pi/3)q^3\theta^2\); apply \(1-e^{-t}\le t\) to the squared sinc ratio between \((q-2)\theta\) and \(q\theta\). For \(q\le n^{2/3}/2\) the gap is below one. The first \(O(n^{2/3})\) nodes therefore round to the **exact odd squares** \(q^2\); at the last such node the ratio is \(1+O((q\theta)^2)=1+O(n^{-2/3})\). At each remaining node the ratio grows by less than \(1/A_q\). Since \(A_q\ge(2q/\pi)^2\), their tail sum is \(O(n^{-2/3})\). This establishes the claim including the upper edge, where distinct real nodes can lie near each other.

Let \(m_{n,k}\) be the least integer \(e_k\) permitting real-rootedness. A single constructed integer list bounds every objective simultaneously:
\[
 e_k(a^*)\le m_{n,k}\le (1+O(n^{-2/3}))^k\,e_k(a^*).
\]
The lower bound also holds when the smallest integer class exceeds 1, by rescaling. For \(k=o(n^{2/3})\) the ratio tends to 1, uniformly along such sequences. The least integer total size is consequently \(2n^3/\pi^2+O(n^{7/3})\). These asymptotics do not claim integer minimizers have equal pairs or coincide for all \(k\). In fact simple ceiling of the continuous optimum already fails at \(n=7\).

An alternative integer-only certificate uses \(1,1,9,9,25,25,\ldots\). Between neighboring duplicated odd squares use the even square \(x=4j^2\). With \(m\) pairs,
\[
 \left|\prod_{i=1}^m\left(1-\frac{4j^2}{(2i-1)^2}\right)\right|
 =\frac{(2(m-j)-1)!!(2(m+j)-1)!!}{((2m-1)!!)^2}>1
 \quad(1\le j\le m)
\]
by cancellation and strict log-convexity; \((-1)!!=1\). Odd-length lists are prefixes of even ones; dividing by one factor strictly between 0 and 1 improves the required positive peaks. This gives strict rather than merely weak real-rootedness of \(I\), and a simple \(O(n^3)\) construction, but not the sharp leading constant.

## Number of vertices changed: sharp for arbitrary complexes

Every finite simplicial complex of positive rank \(r\) can be given a **simple negative-rooted** face polynomial by enlarging at most \(r-1\) suitable vertices. Choose \(e\) in a size-\(r\) face. Its link has rank \(r-1\); first apply induction there, with its choices extended to the whole complex. Write the weighted face polynomial as \(F_{\setminus e}(z)+t z F_{\mathrm{link}(e)}(z)\). Dividing by \(t\) tends to a degree-\(r\) polynomial with \(r\) distinct real roots, including zero. By sign changes about these simple roots, large positive integer \(t\) gives \(r\) distinct real roots and none can be nonnegative. The rank-one case needs no changes. Alternatively, sufficiently separated integer weights on \(r-1\) vertices of a maximal face satisfy [Kurtz's strict coefficient criterion](https://doi.org/10.1080/00029890.1992.11995845).

The circuit on \(n=r+1\) shows this support budget is sharp **even for weak real-rootedness**. Three unchanged unit weights would give \(P-1=-1+(x-1)^3Q(x)\) while \(P-1\) is nonconstant and real-rooted. Its first two derivatives would vanish at a nonroot, impossible by the strict Laguerre inequality above. Thus at least \(n-2=r-1\) vertices must be enlarged; the odd-square construction attains exactly that number. The two budgets (modified vertices and total copies) must not be confused.

## Evidence and relation to the problem

- [Lean 4 certificate](CircuitBlowup.lean) proves the strict Laguerre/nonroot contact obstruction for actual real split polynomials, the layer-by-layer coefficient monotonicity for matched real linear factors with a strict extra factor, the trace perturbation arithmetic, and the two dilation inequalities. It does **not** certify the full analytic minimization, root interpolation, or the asymptotic rounding theorem. [Replay entry](verify/replay-jan02.py).
- [Standard-library exact verification](verify/circuit-blowup.py) uses integer sign products and an independently implemented rational Sturm chain with multiplicity. It checks 990 exact peak identities, 49 exact feasible gap-closing perturbations (each decreases all four coefficients), 119 rounded constructions, and 4,995 small weight multisets; it certifies least total sizes \(2,6,14,27,45\) for \(n=2,\ldots,6\). Floating trigonometry can only propose integer inputs or rational sample points. It cannot certify a real root.
- [Extended exact minima and pruning certificates](verify/circuit-blowup-minima.py): the first integer optimum above the rounded continuous bound is \(n=7\): \(73\), not \(71\); \(n=8\) gives \(108\), not \(106\); \(n=9\) gives \(153\); \(n=10\) gives \(207\), attained by \((1,1,8,9,20,21,32,34,40,41)\). Smallest integer lists can be taken with first two entries 1: decreasing either of the first two weights to 1 increases all required positive interior peaks to their right. Every initial prefix remains admissible: deleting tail factors \(1-x/a_i\in(0,1]\) at its interior positive peaks cannot reduce them. This gives a valid lower-cost pruning bound for every prefix, as does strict failure on a gap proved by a rational interval upper bound; neither uses floating-point exclusion.
- Classical context: polynomial inverse images of \([-1,1]\) and the alternation/band geometry are standard; see [V. Totik, *Polynomial inverse images and polynomial inequalities*](https://archive.ymsc.tsinghua.edu.cn/pacm_download/117/6613-11511_2006_Article_BF02392833.pdf). Our finite search for the joint layer minimizer and integer asymptotic found no matching statement, but is **not** a priority claim. This result answers a follow-up to [Boolean real-root rigidity](matroid-real-root-core.md) and [the single missing face obstruction](one-missing-face.md). It quantifies what one has to change to restore spectral regularity; it asserts no prime-divisibility inference for the unmodified Pascal layers.