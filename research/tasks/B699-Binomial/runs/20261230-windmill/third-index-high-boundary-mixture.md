# An exact high-boundary correction and a controlled normal mixture

This extends the [moving-intercept fixed-3 result](third-index-translation-phases.md) from the first \(m\) carries to the **full ordinary binomial coefficient**, even when the translations have arbitrarily many upper ternary digits. A single Gaussian need not survive. A finite mixture does, with an explicit uniform rate.

Use the same \(x=uk+s,\ y=vk+t,\ z=x+y,\ k< P=3^m\); write \(\tau(n)\) for the full ternary digit sum and \(Z=d_m(x)+d_m(y)-d_m(z)\). Let \(a=\lfloor x/P\rfloor,b=\lfloor y/P\rfloor,c=\lfloor z/P\rfloor\). Digit sums give the exact identity
\[
 2v_3{z\choose x}=Z+H,\qquad H=\tau(a)+\tau(b)-\tau(c).
\]
Equivalently, if \(S_m\) is the number of low carries and \(c_m=c-a-b\) the outgoing last carry, \(2v_3{z\choose x}+\tau(c)=2S_m+c_m+\tau(a)+\tau(b)\). This is a [Lean theorem about the actual binomial](PascalThreeHighBoundary.lean). The three upper quotients are piecewise constant in \(k/P\), jointly on at most \(2(u+v)+1\) intervals, because the three affine floors make at most \(u+v+(u+v)\) jumps in a unit interval. Write \(p_j\) for the exact grid fraction and \(H_j\) for the constant signed digit sum on each such interval. \(H_j\) may be arbitrarily large; the **number** of intervals is bounded independently of the shifts.

Let \(\mu=\mathbb E Z\) and let \(s_m^2=2m+4b_*\sum_{i=1}^m\Phi(D/3^i)\), the explicit phase predictor from the companion note. With \(\Psi\) the standard normal CDF and \(m\ge2\), one has
\[
 \sup_{s,t\ge0}\sup_{w\in\mathbb R}
 \left| \Pr\!\left(v_3{z\choose x}\le w\right)-
       \sum_j p_j\,\Psi\!\left(\frac{2w-\mu-H_j}{s_m}\right)\right|
  =O_{u,v}\!\left(\frac{\log^2(m+2)}{\sqrt m}\right). \tag{1}
\]
The bound is asymptotic and not meant as a sharp practical error bar. This is a paper proof, **not** a formal CLT.

### Quantitative proof and the upper boundary

Use the centered martingale differences \(Y_i\) from the [phase proof](third-index-translation-phases.md). Given the new trit \(d_i\), each is a bounded step function of the previously revealed fraction \(b_i=(k\bmod3^i)/3^i\), with \(O_{u,v}(1)\) jumps. Retain only the \(\ell=\lceil 6\log_3(m+2)\rceil\) latest previous trits, replacing the rest with zeros. Call the result \(Y_i^*\); if \(i\le\ell\) no digits are lost. Both are conditionally centered even after a reset because each active unit coordinate still permutes the current trit. The old and new prefix values are in the same half-open cell of length \(3^{-\ell}\). Each such cell has probability \(3^{-\ell}\); only cells containing a jump can change the output. Hence with probability \(1-O_{u,v}(m3^{-\ell})\) all original increments are unchanged. The sum difference is bounded by \(6m\) absolutely, giving \(L^2\) norm \(O_{u,v}(m^{3/2}3^{-\ell/2})\). The truncated increments are \(\ell\)-dependent, because disjoint input-trit windows are independent. Their absolute values are at most 3. Their sum has standard deviation \(\asymp_{u,v}\sqrt m\), by the phase formula and the \(L^2\) comparison. [Chen–Shao, *Normal approximation under local dependence*, Theorem 2.6](https://bpb-us-w2.wpmucdn.com/blog.nus.edu.sg/dist/3/10976/files/2019/01/AOP276-1oz3mtt.pdf) with dimension one and \(p=3\) bounds the Kolmogorov distance by \(75(10\ell+1)^2\sum\mathbb E|Y_i^*|^3/\mathrm{sd}(\sum Y_i^*)^3\). This is \(O_{u,v}(\log^2(m+2)/\sqrt m)\). The coupling failure and replacing the standard deviation by \(s_m\) cost less: the variance main term has a bounded error and normal CDFs at two close scales differ uniformly by \(O(|\sigma_1/\sigma_2-1|)\).

The same approximation holds jointly against any interval \(I\subset[0,1)\) of positions: the probability of \(k/P\in I,\ Z\le w\) is the grid mass of \(I\) times \(\Psi((w-\mu)/s_m)\), up to the same uniform order of error. Indeed approximate \(I\) by whole ternary cylinders specified by the top \(b=\lceil2\log_3(m+2)\rceil\) digits; the at most two discarded boundary cylinders have total mass \(O(3^{-b})\). On *any* union of the whole cylinders the low \(m-b\) parameter digits remain independent and uniform. The corresponding low digit statistic \(Z_{m-b}\) has exactly its unconditional distribution there and differs from \(Z_m\) by at most \(6b\) deterministically. Its mean differs by \(O(b)\), its variance main term by \(O_{u,v}(b)\) (same phase, remove \(b\) summands). The resulting threshold and scale perturbations cost \(O_{u,v}(b/\sqrt m)\). This argument applies for sufficiently large \(m\), enough for the stated bound. Sum the rectangle approximation over the \(O_{u,v}(1)\) disjoint upper-quotient intervals, with the **separate** threshold \(2w-H_j\) in each interval. No bound on \(H_j\) is needed. This proves (1).

### A sharp warning about very large translations

Set \(u=v=1,\ s=0,\ t=3^m(3^L-1)\). For **every** \(0\le j<3^m\),
\[
 v_3 {2j+3^m(3^L-1)\choose j}
   =v_3 {2j\choose j}+ L\,{\bf1}_{2j\ge3^m}.
\]
The lower digits are identical in both additions. If the last low carry equals 1, it propagates through \(L\) upper digits equal to 2; otherwise no high carry occurs. Independently, in the numerator interval \((j,2j]\) of the baseline binomial expansion there is at most one multiple of \(3^m\), namely \(3^m\) itself. Adding \(3^m(3^L-1)\) preserves the fixed 3-valuation of every other numerator term and increases that one by \(L\). The identity itself has been [Lean-checked](PascalThreeHighBoundary.lean), including \(m=0,L=0\) and all threshold conventions.

For \(L=m\), the full valuation divided by \(m\) converges in law to equal masses at \(1/2,3/2\), not to a constant or a normal law. For \(L/\sqrt m\to a>0\), the centered valuation divided by \(\sqrt m\) converges to the half-and-half mixture of \(N(0,1/2)\) and \(N(a,1/2)\), centered here by \(m/2\). The two halves have \((P+1)/2\) and \((P-1)/2\) points; asymptotic independence of the low normal fluctuation and the half-interval indicator is justified by the rectangle argument, not presumed. Thus truncation in the phase theorem was essential.

### Exact moments without traversing the ternary block

[Reference code](verify/ternary-ray-exact-moments.py), [output](verify/ternary-ray-exact-moments.txt). Each centered innovation \(Y_i\) as a function on the residue block \(q=3^{i+1}\) has only \(O_{u,v}(1)\) intervals on which its value is constant: their endpoints are the integer jumps of \(\lfloor3(ak+b)/q\rfloor\) for the active stripped coordinates. Summing the squares over the intervals gives \(\mathbb E Y_i^2\) exactly. For the covariance with either upper correction \(-c_m\) (twice the prefix statistic) or \(H\) (twice the full statistic), integrate \(Y_i\) over each boundary plateau by quotient/remainder counts: full periods contribute exactly zero. Orthogonality across distinct \(i\) then gives both variances and means as **exact rationals**. The algorithm requires \(O_{u,v}(m)\) levels with a bounded number of intervals at each level; bit lengths and the evaluation of high digit sums are not constant costs. It neither iterates over \(3^m\) cells nor uses asymptotics. Cross-checks compare both pairs of moments on 1,620 complete blocks against direct termwise digit summation, then cover \(m=192\), including arbitrary moving phases. These checks do not prove the error rate or the CLT.

**Scope.** Every theorem here concerns the one preassigned ternary observable. It does not identify a varying prime, supply a proof of #699, or narrow its remaining full indicators. Originality of the asymptotic presentation remains open to literature checks and independent mathematical scrutiny.


**Sharp component count.** [Four Gaussian branches suffice, and four occur](third-index-four-peaks.md). The four exact upper corrections are Lean-checked as well.
