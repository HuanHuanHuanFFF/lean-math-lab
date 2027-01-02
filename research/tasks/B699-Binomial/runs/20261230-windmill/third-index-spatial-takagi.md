# A classical Takagi function determines the optimal spatial thresholds

Let \(C_m(k)\) count carries out of the lowest \(m\) trits in doubling \(k\), \(0\le k<P=3^m\). Let \(B_m(K)\) denote the largest variance in \(C_m\) explained by observing which of \(K\) consecutive intervals contains the uniform parameter. This companion to the [finite variance comparisons](third-index-rare-variance.md) identifies the **limit for each fixed \(K\)** and solves the two-interval optimization exactly in that limit. These are paper deductions, not formalized probability results.

The function
\[
 T(t)=\sum_{r\ge0}3^{-r}\operatorname{dist}(3^rt,\mathbb Z)
\]
is the classical ternary Takagi–van der Waerden function, not a new function; see Pieter Allaart, [*On the level sets of the Takagi–van der Waerden functions*](https://arxiv.org/abs/1312.2119). We do not claim priority for the relation to digital summatory functions or for the extremal inequality below without a separate literature review.

For fixed \(K\),
\[
 \lim_{m\to\infty} B_m(K)
 =\frac14\max_{0=t_0\le t_1\le\cdots\le t_K=1}
   \sum_{j=1}^K\frac{(T(t_j)-T(t_{j-1}))^2}{t_j-t_{j-1}},
\tag{1}
\]
with a collapsed interval contributing zero. In particular \(\lim B_m(2)=9/16\), and any sequence of optimal one-cut positions converges to \(1/2\).

**Summatory limit.** For a grid position \(t=n/P\), let
\(F_m(t)=P^{-1}\sum_{k<n}(C_m(k)-\mathbb E C_m)\).
The \(j\)-th outgoing bit has period \(3^j\) and equals one on the final \((3^j-1)/2\) positions. Its contribution to \(F_m\) after removing complete periods is
\[
 3^{-r}g_{\theta_j}(\{3^rt\}),\quad
 r=m-j,\quad\theta_j=(1+3^{-j})/2,\quad
 g_\theta(x)=(x-\theta)_+-(1-\theta)x.
\]
At \(\theta=1/2\) this tent is \(-\operatorname{dist}(x,\mathbb Z)/2\); changing its breakpoint by \(\varepsilon\) changes it uniformly by at most \(2|\varepsilon|\). Thus
\(\sup_{t\ {\rm on\ grid}}|F_m(t)+T(t)/2|=O((m+1)/P)\). The infinite tail contributes \(O(1/P)\).

For an interval \([s,t)\) of grid mass \(h=t-s>0\), its contribution to the explained variance is exactly \((F_m(t)-F_m(s))^2/h\). There is no hidden singularity at zero width: the Lipschitz and boundedness estimates on the individual tents give uniformly \(|F_m(t)-F_m(s)|\ll h(1+\log(1/h))\), by summing \(\min(h,3^{-r})\); the tents extend periodically and continuously. The same estimate holds for \(T\). Each contribution at width at most \(\delta\) tends uniformly to zero as \(\delta\downarrow0\). Compactness for the remaining endpoints yields the upper limit in (1), and approximating a maximizing partition by grid endpoints gives the lower limit. This proof is only for **fixed \(K\)**; the preceding note treats the regime of growing \(K\) separately.

**Two intervals.** The expression to maximize is \(T(t)^2/[4t(1-t)]\). We claim
\[
 T(t)\le\tfrac32\sqrt{t(1-t)},\qquad 0\le t\le1,
\]
with strict inequality inside away from \(t=1/2\). By symmetry restrict to \([0,1/2]\). The envelope \(G(t)=\tfrac32\sqrt{t(1-t)}\) is a supersolution of the contraction \(A f=\operatorname{dist}(t,\mathbb Z)+f(\{3t\})/3\): for \(0<t\le1/3\), Cauchy–Schwarz gives
\[
 \sqrt t+\tfrac12\sqrt{3(1-3t)}
 \le\sqrt{5/4}\sqrt{1-t}<\tfrac32\sqrt{1-t};
\]
multiply by \(\sqrt t\). For \(1/3\le t\le1/2\), the second term \(G(\{3t\})/3\le1/4\); the concave function \(G(t)-t-1/4\) is positive at \(1/3\) and zero at \(1/2\). The positive operator \(A\) preserves order, and its iterates converge uniformly to \(T\); hence \(T\le G\), strictly at each interior point where \(A G<G\). At \(1/2\), every digit tent is \(1/2\), so \(T(1/2)=3/4\) and equality is achieved. The endpoint energies tend to zero by the modulus just established; the maximizer is unique. Compactness then forces any optimizing finite-grid cuts to converge to \(1/2\). This spatial split explains a bounded amount of *absolute* variance, not \(9/16\) of all the variance.

**In fact the optimal finite cut is also explicit.** For \(m\ge1\), put \(P=3^m,\ \theta=(P+1)/(2P)\). Among all single cuts on the \(P\)-point grid the *unique* optimum is \(n=(P+1)/2\), and
\[
 B_m(2)=\left(\frac{3P-1}{4P}\right)^2\frac{P-1}{P+1}.
\tag{2}
\]
Here is a finite proof rather than an extrapolation of the checks. Each term of \(-F_m\) is a nonnegative tent, and at \(n=(P+1)/2\) **all** reach their individual maxima since \(n\bmod 3^j=(3^j+1)/2\). The raw maximum is therefore
\(A_m=\sum_{j=1}^m 3^{j-m}(1-3^{-2j})/4=(3P-1)(P-1)/(8P^2)\).
Its normalized central height is \(J_m^*=A_m/\sqrt{\theta(1-\theta)}=(3P-1)\sqrt{(P-1)/(P+1)}/(4P)<3/4\), increasing with \(P\). The denominator depends on the cut; the raw maximum alone does **not** prove (2).

Write \(S_m=-F_m\) and \(h_\theta=-g_\theta\). The exact recursion on the grid is \(S_m(t)=h_\theta(t)+S_{m-1}(\{3t\})/3\). For \(m=1\) check the two possible cuts directly. On the middle band \(1/3\le t\le2/3\), majorize the second term by \(c=A_{m-1}/3\). For \(1/3\le t\le\theta\), the majorant divided by \(\sqrt{t(1-t)}\) is \((a t+c)/\sqrt{t(1-t)}\) with \(a=1-\theta\); its derivative has the sign of \((a+2c)t-c\), strictly positive here since \(a>c\). On \([\theta,2/3]\) the reflected calculation with \(a=\theta\) gives strict decrease. The majorant is attained at the central cut.

For \(0<t\le1/3\), apply induction \(S_{m-1}(w)\le J^*_{m-1}\sqrt{w(1-w)}\) at \(w=3t\) (at \(w=1\) use periodicity and zero). Divide the resulting inequality by \(\sqrt t\); Cauchy–Schwarz on \(\sqrt{2t},\sqrt{1-3t}\) gives the normalized upper bound
\[
 \frac{S_m(t)}{\sqrt{t(1-t)}}
 \le \sqrt{(1-\theta)^2/2+(J_{m-1}^*)^2/3}.
\]
The reflected outer band uses \(\theta\) in place of \(1-\theta\), with the same inductive bound. For \(m\ge2\), \(\theta\le5/9\), so the squared bound in either outer band is at most \(25/162+3/16<169/405=(J_2^*)^2\le(J_m^*)^2\). This finishes the induction and proves uniqueness and (2). It also independently recovers the two-bin limit in (1).

The fixed-\(K\) formula leaves a concrete question: what are its optimal breakpoints for three intervals, and does the excess above \((\log_3 K)/2\) remain bounded as \(K\) grows? The [rational checks](verify/ternary-rare-boundary.py) include the discrete tent identity and finite exact two- and three-interval optima; no continuum optimum for \(K=3\) is asserted.

**2027-01-02 update:** the [bounded-remainder theorem](spatial-information-bounded-remainder.md) answers the growing-\(K\) question affirmatively, uniformly even in the radix. It does not assume optimal cut locations.

**Three bins:** the [exact continuum maximum and all eight optimizers](takagi-three-bins.md) are now proved with a finite interval certificate.
