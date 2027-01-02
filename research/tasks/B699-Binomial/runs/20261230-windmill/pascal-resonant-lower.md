# A sharp iterated-logarithm envelope for whole-row Pascal covariances

Here \(C(n)=\operatorname{Cov}_{0\le j\le n}(v_3\binom nj,v_5\binom nj)\), with all legal columns equally weighted. The [upper-bound companion](pascal-global-covariance.md) proves \( |C(n)|\ll 1+\log^*(n+2)\) and vanishing full-row Pearson correlations. Can the *unnormalized* covariance nevertheless be unbounded? **Yes: that iterated-logarithm envelope has the correct order.**

**Theorem.** On an unbounded sequence \(C(n)\ge c\log^*(n+2)-C\) and \(C(n)\to+\infty\). The same holds with \(n\) in **any prescribed fixed arithmetic progression**. In particular the third column may have the fixed depths \(v_3\binom n3=1,\ v_5\binom n3=2\) (take \(n\equiv2^{61}\pmod{27\cdot125}\)). It is the possibility of building an arbitrarily tall finite stack of different resonant scales that matters; this is not a numerically fast-growing bound. The theorem does **not** require hitting any particular progression of *exponents*, does not assert the lower envelope on powers of two, and says nothing about pointwise B699 exceptions.

## 1. A positive kernel hiding behind signed complete-row contributions

For each positive integer \(N=n+1\), odd scale \(a\), let \(f_a(j;N)\) be the periodic borrow indicator centered by its one-period mean, not by its row mean, as in the upper-bound proof. At \(r=N\bmod a=0\) use the zero centered function. Discrete Fourier inversion about the actual midpoint \((N-1)/2\) gives the exact series
\[
 f_a(j;N)=-\frac2a\sum_{k=1}^{(a-1)/2}
 \frac{\sin(\pi kN/a)}{\sin(\pi k/a)}
 \cos\!\left(2\pi k(j-(N-1)/2)/a\right).
\]
Sum the finite geometric progression of residues \(r,\ldots,a-1\) to verify this, including \(r=0\). In a single row either sign of cross-covariance is possible; one cannot drop off-diagonal terms indiscriminately.

Now choose the integer \(N\ge1\) with probability \(N(1-z)^2 z^{N-1}\), \(0<z<1\), then choose \(j\) uniformly in that row. Equivalently \(j,N-1-j\) are independent zero-based geometrics. For two fixed scales \(a,b\) and positive harmonics let \(A=\pi k/a,\ B=\pi l/b,\ S=A+B,\ D=A-B\); \(0<A,B<\pi/2\). Put \(u=(1-z)^2,\ v=4z,\ T(x)=u+v\sin^2 x\). The smoothed product contribution of this **single harmonic pair** is exactly
\[
 \boxed{\quad
 \frac{2u}{ab}\left(\frac1{T(S)}
 +\frac{2v\cos D\cos A\cos B}{T(D)T(S)}
 +\frac{u+v}{T(A)T(B)}\right)>0 .
 \quad} \tag{1}
\]
It is crucial to use the integer-row kernel, not its continuous approximation. To check (1), averaging the two cosines over \(j\) yields sine kernels at \(D\) and \(S\), with denominators \(N\sin D,N\sin S\). The \(N\) in the mixing weight cancels them. Use
\[
 \sum_{N\ge1}z^{N-1}\sin(2Nt)=2\sin t\cos t/T(t),
\]
and the products \(\sin NA\sin NB\sin ND=(\sin 2ND-\sin 2NA+\sin 2NB)/4\), \(\sin NA\sin NB\sin NS=(\sin 2NA+\sin 2NB-\sin 2NS)/4\).
Finally,
\[
 \cos D-\cos S=2\sin A\sin B,\quad
 T(S)-T(D)=4v\sin A\cos A\sin B\cos B,\quad
 \frac{\cos^2 B}{T(B)}-\frac{\cos^2 A}{T(A)}
 =\frac{(\sin^2 A-\sin^2 B)(u+v)}{T(A)T(B)}.
\]
Cancel \(\sin^2A-\sin^2B=\sin D\sin S\). For the powers of distinct odd primes here exact positive-harmonic equality is impossible; the kernel also has a continuous diagonal limit. The resulting three summands are positive or nonnegative. [Lean algebra/sign certificate](PascalPositiveKernel.lean); [24 independent exact rational checks against whole-period summation](verify/pascal-positive-kernel.py).

Take \(X=(1-z)^{-1}\) large. If \(a\asymp b\le X/10\) and \(X|1/a-1/b|\le c_0\) for a fixed small \(c_0\), (1) at \(k=l=1\) is bounded below by an absolute positive constant. Indeed \(T(D)\ll X^{-2}\), \(T(S)\ll a^{-2}\), and the three cosines are bounded away from zero for sufficiently large \(a,b\). All other pairs, including unmatched ones, have nonnegative *smoothed* product by (1).

Truncate the two periodic families to scales \(a,b\le X\). Passing from the mixed product to the mixed genuine **covariance** costs only \(O(1)\). Within each row, the sum of the absolute per-period-mean corrections is \(O(1+\log^+(X/N))\) for each prime: \(O(a/N)\) for \(a\le N\), at most one per extra scale \(N<a\le X\). Their product therefore has bounded negative-binomial expectation, uniformly in \(X\). For example \(\Pr(N\le X/2^k)\ll 4^{-k}\). The scales just included above \(N\) are constant on that row and do not change covariance. In the other direction, restoring missing scales \(X<a\le N\) costs \(O(1+\log^+(N/X))\) in genuine row covariance: each added scale has total opposite-family covariance \(O(1)\) by geometric summation of \(\min(a/b,b/a)\) (the product-of-means costs obey the same bound). The mixed expectation of this cost is also bounded. Thus if there are \(K\) distinct matched scale pairs at that \(X\),
\[
 E_N C(N-1)\ \ge\ cK-O(1). \tag{2}
\]

## 2. Arbitrarily many simultaneous scale matches, with a height bound

Set \(\alpha=\log3/\log5\), irrational. Start with a large fixed positive integer offset \(r_1\). Recursively take positive \(d_h\) with
\[
 \|d_h\alpha\|\le\varepsilon\,3^{-r_h},\qquad
 d_h\le 2\varepsilon^{-1}3^{r_h},\qquad r_{h+1}=r_h+d_h
\]
by elementary Dirichlet approximation; choose a small fixed \(\varepsilon>0\). For a requested \(K\), put \(I=r_{K+1}, X=3^I\); put \(a_h=3^{I-r_h}\) and \(b_h=5^{\mathrm{nearest}((I-r_h)\alpha)}\), \(1\le h\le K\). Summing the geometric tail of the approximation errors,
\[
 \|(I-r_h)\alpha\|\le (3/2)\varepsilon\,3^{-r_h},\qquad
 X|1/a_h-1/b_h|\ll\varepsilon .
\]
All designated pairs are distinct; \(a_h,b_h\le X/10\) and are large after choosing \(r_1\). For clarity, the last \(d_h\)'s cannot stay small as the tolerance tends to zero; finitely many small positive multiples of an irrational have positive minimum distance to the nearest integer. The size recurrence \(r_{h+1}\le r_h+O(3^{r_h})\) gives \(\log^*X\le C K+C\) by iterating the exponential bound (for large \(r\), two ordinary logarithms more than undo one such growth step).

By (2) some integer \(N\le X^2\) has \(C(N-1)\ge cK-O(1)\): the omitted \(N>X^2\) expectation tends to zero even against the trivial \(O(\log^2 N)\) covariance bound, by the geometric tail. Such rows cannot stay bounded as \(K\to\infty\); \(\log^*N\le CK+C\) supplies the claimed matching subsequence. This does not say every large row comes near the envelope.

## 3. Moving the row into any fixed congruence class

In fact \(|C(n+1)-C(n)|\ll1\). Over the old columns \(j=0,\ldots,n\), the change in a named valuation is
\[
 v_p\binom{n+1}{j}-v_p\binom nj=v_p(n+1)-v_p(n+1-j).
\]
The constant does not affect covariance. With \(N=n+1\), the second term is a sum of periodic **single-residue spikes**, \(1_{j\equiv N\bmod{p^i}}\), \(p^i\le N\). Each spike centered by \(1/a\) has partial-sum discrepancy at most one. Against a bounded centered opposite-color threshold of period \(b\ge a\), the product average is therefore \(O(1/b)\) by summing over constant intervals of the second factor. If \(b<a\), use the \(O(1/a)\) mean absolute spike size over \(N\ge a\). Summing \(1/\max(a,b)\) over two geometric families converges absolutely. The individual mean corrections also sum to \(O(1)\). Covariance between the two added valuation terms is bounded by Cauchy–Schwarz, since the second moments of \(v_p\) on \(1,\ldots,N\) are uniformly bounded (geometric tails). Finally including the one new endpoint changes covariance by \(O(\log^2(N+1)/N)\). This proves the bounded row shift. A uniformly bounded number of shifts suffices to reach any given fixed arithmetic progression, hence the last part of the theorem.

**Evidence status.** The asymptotic extremal theorem and the geometric smoothing proof are mathematical arguments written here, **not** an all-Lean certification. Lean certifies the real kernel factorization and its positivity; the rational check compares a separate exact representation rather than estimating the limiting claim from small rows. The construction concerns an unbounded but extraordinarily slow envelope for two named fixed-prime **population statistics**. It gives no general factor-finding result, individual #699 counterexample, or test of a cryptographic scheme. Priority outside this repository has not been established.