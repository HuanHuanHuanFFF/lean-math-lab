# All complete Pascal rows decorrelate between two fixed primes

**Whole-row theorem, not a statement about short windows.** On a uniformly chosen actual column \(J\in\{0,\ldots,n\}\), set \(V_p=v_p\binom nJ\). For two different fixed primes \(p,q\), let \(C_{p,q}(n)=\operatorname{Cov}(V_p,V_q)\). Write \(\log^* x\) for the number of iterated natural logarithms needed to reach at most 2 (changing cutoff affects an additive constant).

1. Uniformly in \(n\), \(\lvert C_{p,q}(n)\rvert\ll_{p,q}1+\log^*(n+2)\). An elementary version, without the logarithmic-forms theorem used below, is \(O_{p,q}(1+\log\log(n+3))\).
2. **The actual Pearson correlation tends to zero on every sequence of complete rows on which both variances are positive.** No typical-row assumption, randomness of \(n\), or power-of-two restriction. Constant marginals are excluded because their correlations are undefined.
3. For the matched lower-envelope argument and the distinction between correlation and covariance, see the [geometric-endpoint companion](pascal-resonant-lower.md). These are distributional results, not a solution of an individual common-divisor question.

On the **same row** \(n=2^{961}\) where length-25 windows have correlations [\(+0.9982501\) and \(-0.9984615\)](pascal-window-correlation.md), the whole-row covariance is about \(0.138966353199\), the variances are \(205.279867393,\ 103.089558564\), and the whole-row correlation is about **\(+0.0009552766\)**. The whole row has \(2^{961}+1\) columns. [Exact numerators](verify/pascal-covariance-961.txt) and [standard-library calculation](verify/pascal-global-covariance.py) do not enumerate that many entries.

## Spectral packing: a bound uniform in the thresholds

We give details since using vanishing covariance of two independent digit streams would be incorrect: both statistics see the *same* column. Let \(N=n+1\). For any \(a=p^i\le N\), the borrow on its cut is the indicator \(j\bmod a>(N-1)\bmod a\). Subtract its mean over one period. This gives the mean-zero step function
\[
 f_a(x)=1_{\{\{x/a\}\ge r/a\}}-(1-r/a),\qquad r=N\bmod a .
\]
If \(r=0\), the centered function is zero. It is constant on each unit cell \([j,j+1)\), so continuous averaging over \(0\le x<N\) is exactly the desired discrete average. Kummer gives the sum of the actual borrows. Use \(g_b\) with \(b=q^j\le N\) for the other prime. All estimates hold uniformly on any averaging interval of length \(N\), for any chosen subfamilies of the two scales and for arbitrary one-period threshold locations or translated intervals. Constants below are independent of those choices.

Each periodic primitive of a mean-zero centered indicator is \(O(a)\). Pairing with the \(O(1+N/b)\) jumps of a second indicator on the averaging interval gives \(|E(f_a g_b)|\ll\min(a/b,b/a)\) for \(a,b\le N\) (summation by parts, or partition into constant runs). Also \(\sum_a |E f_a|=O_p(\sum a/N)=O_p(1)\), so changing product moment to covariance costs only \(O_{p,q}(1)\).

For \(a=p^i\), put \(d=1+\log(N/a)\), \(R=(10+d)^2,\ H=\lceil(10+d)^4\rceil\). Scales \(b\notin[a/R,aR]\) cost \(O_{q}(1/R)\) in total at this \(i\); summing over \(i\) costs \(O(1)\). In the remaining \(O_q(\log(10+d))\) pairs replace both indicators by their order-\(H\) Fejér polynomials. These are bounded by one in absolute value, have zero constant term, and coefficients \(O(1/|k|)\) independent of the threshold. The one-period \(L^1\) approximation error is \(O(\log(2H)/H)\): shifting an indicator by \(u\) costs \(O(|u|)\), then integrate against the Fejér kernel bounded by \(C\min(H,1/(H u^2))\) for \(|u|\le1/2\). Over the observation interval add \(O((a+b)/N)\) for incomplete periods. Both total errors are summable over \(d\), since \(a/N=e^{1-d},\ b\le aR\) and successive \(d\)'s are spaced by \(\log p\). Depths \(d\) below any fixed constant may simply be discarded at bounded cost.

Integrating the remaining Fourier characters costs at most \(\min(1,C/(N|k/a\pm l/b|))\) for \(1\le k,l\le H\). Equal signs have no resonance. For opposite signs write
\[
 z=(a\,l)/(b\,k).
\]
Unless \(|z-1|\le e^{-d/2}\), the character contribution, before the coefficient weights, is \(O(e^{-d/2})\). The sum over these nonresonant terms is bounded: per depth there are \(O(\log(10+d))\) possible \(b\)'s and \(O(\log^2(2H))\) total weight.

**All terms of one exact rational label \(z\) cost only a constant**, not a constant per scale. For fixed \(a,b,z\), reduce \(k/l=a/(bz)\) to \(K/L\). The total harmonic weight is at most \(C\sum_{m\ge1}(m^2KL)^{-1}\). Moreover
\[
 KL\ \ge\ p^{|i-v_p(z)|}\,q^{|j+v_q(z)|},
\]
where here \(v_p,v_q\) are just the ordinary signed valuations of this proof's explicit rational label. The two geometric sums in \(i,j\) are bounded independently of \(z\). This includes the exact label \(z=1\). No assertion of statistical independence has been used.

**Different labels are sparse across depths.** Select one occurrence for each distinct resonant label at sufficiently large depth. For two such occurrences write \(d_1\ge d_2\), \(z_1\ne z_2\). Their ratio is \(p^u q^v w\), with \(|u|+|v|\ll_{p,q}d_1+\log(10+d_1)\) and \(w>0\) rational whose reduced numerator and denominator are at most \((10+d_1)^{O(1)}\). Indeed the scale exponents differ by the difference of depths, up to \(O(\log R)\) for the other base. Resonance implies
\[
 0<|\log(z_1/z_2)|\le 4e^{-d_2/2}.
\]
Use the classical [Baker–Wüstholz lower bound for a nonzero linear form in real logarithms of positive rationals](https://doi.org/10.1515/crll.1993.442.19) on \(u\log p+v\log q+\log w\). For fixed \(p,q\) it gives
\[
 -\log|\log(z_1/z_2)|\ll_{p,q}
 (1+\log \max(\operatorname{num}w,\operatorname{den}w))
 (1+\log(2+|u|+|v|)).
\]
Omit absent terms or a unit argument; equal labels were grouped **before** this step. Hence \(d_2\le C_{p,q}(1+\log(10+d_1))^2\). Sort the representative depths in decreasing order. Above a fixed large constant **two such steps reduce the depth below its logarithm**, since \(C(1+\log(10+C(1+\log(10+x))^2))^2\le\log x\) eventually. Starting from at most \(1+\log N\) gives only \(O_{p,q}(1+\log^*N)\) distinct labels. This proves the first assertion.

For the elementary variant, write \(a_1\le a_2\) and \(a_2/a_1=p^u\). For distinct near-1 labels \(z_2/z_1\), the denominator of this rational is at most \(C p^u(10+d_1)^{C'}\): the factor \(q^{\max(j_2-j_1,0)}\) is \(\ll p^u(10+d_1)^{O(1)}\), as follows by comparing the two near-1 ratios and their harmonic indices. Integer separation gives \(d_2/2\le d_1-d_2+O(\log(10+d_1))\). If \(d_2\ge 0.9d_1\) and \(d_1\) large this is impossible. Hence distinct representatives are geometrically spaced, enough for the stated elementary \(O(1+\log\log N)\).

## Why normalized correlation vanishes even on highly irregular rows

Write \(N=p^a u,\ p\nmid u\). Removing the \(a\) least-significant maximal digits of \(n=N-1\) simply repeats each entry of the valuation list for \(u-1\) exactly \(p^a\) times. This follows by digit subtraction without a borrow from the removed suffix; the one-digit identity for actual coefficients is Lean-certified below. If \(u-1<p\), the valuation is identically zero. Otherwise take the \(\lfloor(u-1)/p\rfloor\) disjoint adjacent-column pairs \((j,j+1)\) with \(j+1\equiv0\bmod p,\ j+1\le u-1\). Since \(p\nmid u\), \(p\nmid (u-1)-j\), and the binomial neighbor ratio gives
\[
 V_p(u-1,j+1)<V_p(u-1,j).
\]
Across each such pair the sum of the squared deviations from any common real number is at least \(1/2\). Consequently **every nonconstant row has variance at least \(1/(4p)\)**. This avoids dividing by a potentially disappearing variance.

Let \(h_p\) be the digit complexity from the [single-row theorem](pascal-row-gaussian-dichotomy.md). That theorem gives \(\mathrm{Var}(V_p)\gg_p h_p-O_p(1)\). [Stewart's two-base digit-change bound, Allen–Chow–Yu Thm 1.13](https://doi.org/10.1007/s00029-022-00814-x), implies \(h_p+h_q\gg_{p,q}\log\log n/(\log\log\log n+C_{p,q})\). An adjacent change is either between opposite extremes or touches an interior digit. At least one variance therefore grows at this rate and the other, if nonconstant, stays bounded below. The covariance bound divided by the product of standard deviations tends to zero. Quantitatively one obtains \(O_{p,q}((1+\log^* n)\sqrt{(\log\log\log n+C)/\log\log n})\). No bivariate independence follows just from zero correlation; that requires a further argument.

## Computing a genuinely complete large row

For \(a=p^i,\ b=q^j\) let \(r=N\bmod a,\ s=N\bmod b,\ A=\lfloor N/a\rfloor,\ B=\lfloor N/b\rfloor\). If \(r,s>0\) the number of simultaneous borrows is
\[
 2\sum_{k=1}^{A} C_b(ak)-AB(b-s),\qquad
 C_b(x)=(b-s)\lfloor x/b\rfloor+(x\bmod b-s)_+.
\]
Indeed the first borrow holds on the \(A\) intervals \([ak+r,a(k+1))\), \(0\le k<A\), and the second indicator is symmetric about \((N-1)/2\); hence \(C_b(N-x)=C_b(N)-C_b(x)\). If either remainder is zero the actual joint count is zero. For coprime moduli complete periods may be peeled first. The remaining sum reduces to the classical Euclidean floor-sum moments \(\sum y_i,\sum i y_i,\sum y_i^2\) by writing \(y_i=\lfloor ai/b\rfloor,\ y'_i=\lfloor(ai+b-s)/b\rfloor\): \(y'_i-y_i\) selects the positive-part term and \(2y_i(y'_i-y_i)=y_i'^2-y_i^2-(y'_i-y_i)\). The implementation uses integers throughout; decimal conversion is only for display.

[Source and tests](verify/pascal-global-covariance.py) independently compare 12,000 weighted floor-moment cases, 5,000 simultaneous-borrow counts and 220 whole rows with literal binomial coefficients. [Lean](PascalGlobalCovariance.lean) proves actual maximal-digit replication, the strict adjacent drops, the pairwise squared loss, and exact borrow reflection. The spectral bound, transcendence-theorem application, and asymptotic decorrelation are **paper proofs**, not end-to-end formalizations. The estimate is for these additive observables; it does not establish independence of arithmetic predicates or a witness for any particular column. Related background on [digit functions in different bases](https://www.impan.pl/shop/publication/transaction/download/product/83506) and [sum-of-digits variation](https://arxiv.org/abs/2111.05030); no priority claim.