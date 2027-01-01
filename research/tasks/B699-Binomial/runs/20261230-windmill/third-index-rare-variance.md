# Spatial information, exact variance normalization, and a one-point exception

Work throughout at the **single fixed base 3**. This is about the distribution of central/affine Pascal entries on a finite grid; it supplies no unknown common prime or new full index in Erdős #699.

Use the [moving-phase notation](third-index-translation-phases.md): \(P=3^m,\ k\) uniform on \(0,\ldots,P-1\), \(x=uk+s,\ y=vk+t,\ z=x+y\) with fixed positive \(u,v\). Let \(Z\) be the low signed digit sum (sum of the low \(m\) digits of \(x,y\) minus those of \(z\)), \(s_m^2=\operatorname{Var}Z\asymp_{u,v} m\), and \(H\) the signed **high** digit sum. The full value \(W=v_3{z\choose x}\) satisfies \(2W=Z+H\).

## How much variation can a spatial partition explain?

For any partition \(\Pi\) of the parameter block into \(K\) intervals of successive integers,
\[
       \operatorname{Var}\big(\mathbb E[Z\mid\Pi]\big)
                  \ \le\ C\big(1+\log K\big).
\tag{1}
\]
Here \(C\) is absolute, independent even of the steps and translations. The logarithm cannot be replaced by any smaller order uniformly in \(K,m\). Thus \(K\) spatial labels reveal very little of a statistic whose variance grows linearly in the number of trits.

**Proof.** Write \(Z-\mathbb E Z=\sum_{i=0}^{m-1}Y_i\) as in the linked digit proof. The \(Y_i\) are centered martingale differences of absolute value at most 3, measurable in the lowest \(i+1\) parameter trits. If \(I\) is an interval of grid mass \(p\), counting equally spaced residues inside an interval gives
\[
 |\mathbb E[Y_i{\bf1}_I]|\le 3\min\{p,\,2\cdot3^{i+1-m}\}.
\]
Indeed conditioning on these digits changes the interval probability by at most two endpoint grid cells in the coarser sampling grid. Set \(b=\min(m,\lceil\log_3 K\rceil)\), \(\delta=3^{-b}\), and split into the highest \(b\) innovations and the remaining sum \(S\). The former have total \(L^2\) norm at most \(3\sqrt b\) by orthogonality. Summing the geometric bound above gives
\[
 |\mathbb E[S{\bf1}_I]|\ll
 \begin{cases}\delta,&p\ge\delta,\\p(1+\log(\delta/p)),&p<\delta.\end{cases}
\]
In both cases its square divided by \(p\) is \(O(\delta)\), since \(q(1+\log(1/q))^2\) is bounded on \(0<q\le1\). The squared norm of \(\mathbb E[S\mid\Pi]\) is the sum of these terms, \(O(K\delta)=O(1)\); we count nonempty intervals, so \(K\le3^m\). Contract the other summand by conditional expectation and use the triangle inequality. This proves (1). For sharp order take \(x=y=k\), \(m=b\), and split into \(K=3^b\) singletons. The full \(Z\) is then revealed and \(\operatorname{Var} Z=2b+O(1)\), by the fixed-direction variance formula (or the elementary two-state computation below, since \(Z\) differs from twice the low count by at most one; that comparison alone gives \(2b+O(\sqrt b)\), still sufficient).

## Criterion for standardization by the true mean and standard deviation

The exact \(H\) is constant on at most \(K=2(u+v)+1\) intervals: each quotient crosses at most its slope many integer boundaries. Let \(\sigma_H^2=\operatorname{Var}H\). By (1) and Cauchy–Schwarz,
\[
 \left|\,4\operatorname{Var}W-s_m^2-\sigma_H^2\,\right|
       =2|\operatorname{Cov}(Z,H)|
       \le C\sqrt{1+\log K}\,\sigma_H.
\tag{2}
\]
Consequently \(4\operatorname{Var}W/(s_m^2+\sigma_H^2)=1+O_{u,v}(m^{-1/2})\), uniformly in the offsets, regardless of their sizes.

For a sequence of such (possibly changing) translations, the following are equivalent:
1. \((W-\mathbb E W)/\sqrt{\operatorname{Var} W}\) tends to the standard normal law;
2. \(\operatorname{Var}H=o(s_m^2)\).

For sufficiency use (2) and the low-digit CLT; \(H-\mathbb EH=o_{L^2}(s_m)\). For necessity use the [finite location-mixture criterion](third-index-four-peaks.md): if any centering and scale give a standard normal limit, that scale must be asymptotic to \(s_m/2\). Apply this to the actual standard deviation and then (2). Thus convergence of \(H\) to a constant in **probability** on the low scale suffices for a Gaussian after a suitable normalization, but the **variance** condition is necessary when using its own moments. The conditional-variance bound, implication (2), and limit-law criteria are paper proofs.

## Exact information in an aligned spatial observation

The logarithm in (1) is not an artifact of allowing singletons. Here is a finite counterpart for the **low carry count** in the central direction, valid even with arbitrarily many unseen trits. Put \(m=a+b\), write \(k=3^a q+\ell\), and reveal only the \(b\) most significant trits \(q\), i.e. one of \(3^b\) consecutive equal blocks. Let \(R_b(q)\) be the number of consecutive ones starting at the **least** significant end of the word \(q\), truncated at \(b\). With \(p_a=(1-3^{-a})/2\), one has exactly
\[
 \mathbb E[C_{a+b}\mid q]=\mu_a+C_b(q)+p_a R_b(q),
 \qquad
 \operatorname{Var}(\mathbb E[C_{a+b}\mid q])
       =V_b-p_a(1-p_a)\operatorname{Var}R_b.
\tag{4}
\]
Here and only here \(C_{a+b}\) means the unshifted central count at \(k\); \(\mu_a,V_b\) are the moments in the following section (also valid at zero). The left side therefore differs from the variance of the visible word viewed on its own by at most \(3/16\). In particular it is \(b/2+O(1)\) with an absolute error, independent of how many lower trits are hidden. Since \(Z\) differs from \(2C_{a+b}\) by at most one, this also gives the matching order in (1) even along sequences for which \(a,b\) separately tend to infinity.

To see (4), supplying the initial carry 1 instead of 0 changes the total upper count by exactly \(R_b\): at a trit 1 the carry is copied, and at either other trit the two trajectories coalesce. The lower word is uniform and independent of \(q\), and its last carry has probability \(p_a\). For the variance, reflect \(q\) digitwise as \(\bar q=3^b-1-q\). The run length \(R_b\) does not change and \(C_b(q)+C_b(\bar q)+R_b(q)=b\), since complementary trits and complementary entries produce complementary outgoing carries. Thus \(C_b+R_b/2-b/2\) is odd under reflection whereas \(R_b\) is even; their covariance is zero. Expanding the variance gives (4). Moreover \(\Pr(R_b\ge j)=3^{-j}\) for \(1\le j\le b\), so \(R_b\) is a truncated geometric variable with variance at most \(3/4\) (truncation cannot increase variance by the independent-copy squared-distance formula). The [entry, digitwise reflection and exact block-concatenation identities](PascalThreeSpatialPartition.lean) are Lean-verified. The finite-moment consequences are paper deductions checked with exact rationals.

## Leading constant for the best arbitrary spatial bins

For the central **low carry count** let \(B_m(K)\) be the supremum of the explained variance over *any* partition into at most \(K\) consecutive intervals, \(1\le K\le3^m\). Write \(d=\log_3 K\). Uniformly in the total word length,
\[
 \tfrac12 d-O(1)\ \le\ B_m(K)\
 \le\ \tfrac12 d+\tfrac12\log_3(1+d)+O(1).
\tag{5}
\]
Thus uniformly as \(K\to\infty\) the optimal leading constant is \(1/2\) per trit of spatial resolution, even allowing nonuniform, data-informed cut locations. This is a paper theorem, not an exact finite optimizer or a Lean claim.

For the lower bound use the \(3^{\lfloor d\rfloor}\) equal bins in (4). For the upper bound set \(b=\min(m,\lceil d+\log_3(1+d)\rceil)\) in the proof of (1), so the projected lower part has norm \(O(1/\sqrt{1+d})\), or is zero if \(b=m\). In this central case the moment identities below give \(\operatorname{Var} Z_j=2j+O(1)\) with absolute additive error: \(Z_j=2C_j+c_j\), and \(|\operatorname{Cov}(C_j,c_j)|\le\sum_{\ell=1}^j 3^{\ell-j}/4\le3/8\). The centered part of \(Z_m\) after the bottom \(m-b\) innovations has variance exactly \(\operatorname{Var}Z_m-\operatorname{Var}Z_{m-b}=2b+O(1)\) by orthogonality, with exactly the same bottom innovations as the shorter word. Consequently the norm of the projection of \(Z_m-\mathbb E Z_m\) is at most \(\sqrt{2b+O(1)}+O(1/\sqrt{1+d})\).

For the **carry count** the bounded terminal bit cannot just be subtracted by the triangle inequality here: doing so would artificially introduce an \(O(\sqrt d)\) variance error. Instead observe \(c_m={\bf1}_{2k\ge3^m}\). Refine the given partition at its single threshold to at most \(K+1\) intervals, so \(c_m\) is measurable. For that refined partition the cross covariance \(\operatorname{Cov}(\mathbb E[Z_m\mid\Pi],c_m)=\operatorname{Cov}(Z_m,c_m)\) is bounded absolutely by \(2(3/8)+1/4=1\). Since the refinement can only increase the explained variance of \(C_m\), using \(2C_m=Z_m-c_m\) now costs only \(O(1)\) in variance. Apply the preceding bound for \(K+1\) (or all grid points if \(K=3^m\)) and square; replacing \(\log_3(K+1)\) by \(d\) costs \(O(1)\). This proves (5).

Aligned bins need not be the *best finite* bins. On the 9-point word \(m=2\), the aligned three intervals explain only \(14/81\) of absolute variance, but cutting after grid positions \(4,7\) (zero-based inclusive) gives \(184/405\); these cut values are optimal by all 28 choices of two cuts. The accompanying [exact rational dynamic program and checks](verify/ternary-rare-boundary.py) do not assume where to cut. Whether the second-order term in (5) can be made uniformly bounded is left open here; no claim about prior literature.

The [Takagi variational formula](third-index-spatial-takagi.md) complements this growing-\(K\) estimate: it gives the fixed-\(K\) limit and, when \(K=2\), the exact unique **finite** best cut at \((3^m+1)/2\) and limiting absolute variance \(9/16\).

## One rare central binomial can carry almost the entire variance

Let \(m,L\ge1,\ P=3^m,\ A=(3^L-1)/2,\ S=PA-(P-3)/2,\ x=y=S+k\). If \(C_m(k)\) is the number of carries coming out of the lowest \(m\) trits in adding \(x+x\), then at **every** grid cell
\[
          W(k)=v_3{2x\choose x}=C_m(k)+L{\bf1}_{k=P-1}.
\tag{3}
\]
This is an [independently compilable Lean theorem about the actual binomial](PascalThreeRareBoundary.lean), with positive indices encoded by successors. Below \(k=(P-3)/2\), both high summands are \(A-1\) and the entry carry is 1; their units trit is zero, so it stops. In the middle both high summands are \(A\), whose digits are all ones, but there is no incoming carry. At \(k=P-1\) the entry carry traverses all \(L\) ones. The lower word there is \(11\ldots12\) (just \(2\) when \(m=1\)), so \(C_m(P-1)=m\). The spatial shift permutes the lower words exactly.

The low carries form a two-state Markov chain starting at zero. A fresh trit of the repeated equal summand is uniform, giving transition probabilities \(1/3,2/3\) to carry 1 from states 0 and 1. Hence the probability at step \(j\) is \((1-3^{-j})/2\), and the covariance of bits \(j,\ell\) for \(j\le\ell\) is \(3^{j-\ell}(1-9^{-j})/4\) by iterating the affine conditional mean. Therefore for the uniform grid
\[
 \mu_m=\mathbb EC_m=m/2-(1-P^{-1})/4,\qquad
 V_m=\operatorname{Var}C_m=\tfrac14\sum_{j=1}^m(1-9^{-j})(2-3^{j-m})
      =m/2+O(1).
\]
Formula (3) gives the **exact** full moments
\[
 \mathbb EW=\mu_m+L/P,\qquad
 \operatorname{Var}W=V_m+2L(m-\mu_m)/P+L^2(P-1)/P^2.
\]
For \(L/\sqrt{mP}\to\gamma<\infty\), the natural low-digit CLT survives (3) since the exceptional cell has probability \(1/P\). But after centering and dividing by its **own** moments the limiting Gaussian has variance \(1/(1+2\gamma^2)\), not 1 except at \(\gamma=0\). With \(L=P\), the full variance is asymptotic to \(P\), while the central fluctuation still has width of order \(\sqrt m\); the variable normalized by its own moments converges in law to the **point mass at zero**, even though each finite standardized variance equals one. An arbitrarily thin region of macroscopic digit length defeats moment-based validation of a histogram.

[Independent exact tests](verify/ternary-rare-boundary.py) use direct digit sums, low-to-high carry iteration, direct ordinary integer binomials in the small range, exact rational variance identities, plus finite sharp-diameter witnesses. The exact finite identity (3) is Lean-certified; no probabilistic limit theorem is claimed as formalized or as having established literature priority.
