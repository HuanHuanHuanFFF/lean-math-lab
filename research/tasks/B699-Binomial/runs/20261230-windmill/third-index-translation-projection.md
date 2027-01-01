# Uniform translations versus cell-weighted translations of the ternary Pascal set

Fix an integer \(a\ge2\) and let \(N_m(e)=\#\{j<3^m: \binom{aj+e}{j}\not\equiv0\bmod3\}\). This is periodic in \(e\) modulo \(3^m\). Sampling a slope with a *fixed* intercept, sampling intercepts uniformly at the observation scale, and sampling an intercept by picking a supported cell are **three different experiments**.

### The mean is slope-independent, even conditionally

For \(m,k,E\ge0\),
\[
 \sum_{t<3^k}N_{m+k}(E+3^m t)=6^k N_m(E).
\]
In particular the mean across one full period is \(2^m\). In one refinement the low block is unchanged; each allowed parent has exactly six choices in total for the next pair of column and translation digits. [Lean proof](PascalThreeAverage.lean). Thus for a random consistent sequence of uniform translation digits the counts divided by \(2^m\) form a mean-one nonnegative martingale. This is compatible with every individual fixed translate at slope \(a=3^r\) growing only polynomially in \(m\) ([exact formulas](third-index-line-spectrum.md)).

### Complete finite-scale uniformity/singularity dichotomy (paper, with formal algebraic components)

If \(a\equiv2\bmod3\), then \(N_m(e)=2^m\) for *every* \(m,e\), [already formalized](PascalThreeLines.lean). Otherwise the two sampling laws separate at an **exponential** rate. Write \(H_m=3^m\), \(U_m(e)=1/H_m\), \(P_m(e)=N_m(e)/6^m\), and \(X_m(e)=N_m(e)/2^m=P_m(e)/U_m(e)\). There exist \(\eta,c,C>0\), depending only on \(a\), such that
\[
 U_m\{X_m\ge e^{-\eta m}\}\le C e^{-cm},
 \qquad P_m\{X_m\le e^{\eta m}\}\le C e^{-cm}.
\]
Here the exponential function has its usual meaning (the intercept is a separate variable). The uniform observer and the typical supported cell see exponentially different occupancies; a comparison of a fixed handful of intercepts with the mean can be very misleading. This separates the projective-limit laws as well: by Borel–Cantelli their typical sets are disjoint. It does not assert anything about a prescribed deterministic intercept on the basis of an almost-everywhere statement.

**Finite digit proof.** Take independent pairs \((u_i,v_i)\) uniform on \(0\le v_i\le u_i\le2\). The projection \(\sum_i3^i(u_i-a v_i)\bmod H_m\) has law \(P_m\): given an intercept residue and a column there is exactly one possible low row, and admissible digit pairs are precisely the nonzero Pascal cells. The normalization carry in this projection always belongs to \(\{1-a,\ldots,0\}\), since the one-digit increments range from \(2-2a\) to 2. Choose \(t\) with \(H=3^t>a\). Conditional on any previous output digits with positive probability, the next \(t\)-digit block has law \(P_t*K\) on the cyclic group of \(H\) residues, where \(K\) is some distribution on these at most \(a<H\) carries. The new input digits themselves are independent of the carry and past output.

In the unbalanced case convolution by \(P_t\) is invertible. Here is a short certificate for *every* block length. After shifting by \(2a\) to remove negative exponents the one-digit mask is
\[
 F_a(X)=X^{2a}+X^{2a+1}+X^{a+1}+X^{2a+2}+X^{a+2}+X^2 .
\]
It has \(F_a(1)=6,\ F'_a(1)=8(a+1)\not\equiv0\bmod3\). A primitive \(3^{k+1}\)-th root cannot annihilate it: its integer minimal polynomial is \(1+X^{3^k}+X^{2\cdot3^k}\), whose value and derivative at 1 are both multiples of 3. Divisibility would force \(3\mid F'_a(1)\). [Lean: nonvanishing at every such root](PascalThreeProjectionMask.lean). Every Fourier coefficient of \(P_t\) is a product of these nonzero single-digit factors (including the value at 1), times harmless shifts and normalizations. Diagonalization of convolution on this finite cyclic group proves invertibility.

Convolution preserves the uniform distribution. Hence a mixture with \(K\) supported on that proper subset can *never* be uniform: its unique uniform preimage is the full uniform law. Compactness of the closed carry simplex gives a common positive lower bound \(\tau\) on its total variation distance from uniform. This bound applies even though the mixing distribution can change at every observation and spread out over the entire allowed carry set. An exact finite certificate is available: solve \(\mathbb E[g(c+Y)]=\mathbf1_{\{1-a,\ldots,0\}}(c)\) for \(Y\sim P_t\) at every residue \(c\). The linear system is invertible over the rationals. Then \(\tau=(1-a/H)/(\max g-\min g)>0\) works. For \(a=3,\ t=2\) this construction gives **\(1/36\)**; no optimality claim for this constant.

For finite probability vectors \(p,u\), Cauchy–Schwarz applied to \(|\sqrt{p_i}-\sqrt{u_i}|(\sqrt{p_i}+\sqrt{u_i})\) gives the affinity bound \(\sum\sqrt{p_i u_i}\le\sqrt{1-\mathrm{TV}(p,u)^2}\le1-\mathrm{TV}(p,u)^2/2\). Thus every full conditional block has affinity at most \(\gamma=1-\tau^2/2<1\). Sum over prefixes to multiply these bounds: \(\sum_e\sqrt{P_m(e)U_m(e)}\le\gamma^{\lfloor m/t\rfloor}\) (additional digits cannot increase affinity). This is at once \(\mathbb E_U\sqrt X\) and \(\mathbb E_P(1/\sqrt X)\) on the support. Markov proves the two displayed inequalities for any sufficiently small positive \(\eta\).

**Scope beyond integer graph coordinates.** The finite-grid proof applies to the primitive ternary linear projections \(\alpha n+\beta j\bmod3^m\): assume \(\alpha,\beta\) not both divisible by 3. The balanced directions are exactly \(\alpha\equiv\beta\not\equiv0\bmod3\); all have exactly two admissible pairs for each next output digit, even given any incoming carry. Otherwise the six exponents have first moment \(8\alpha+4\beta\not\equiv0\bmod3\); a common exponent shift adds a multiple of six. Carries are bounded by \(\lvert\alpha\rvert+\lvert\beta\rvert\) in absolute value. The same proof separates the sampling laws. This extension and the probability argument are written proofs rather than a claim of end-to-end formalization.

**Literature and evidence.** This concerns lattice residues of the specific six-cell digit set. [Bárány–Rams, *Dimension of slices of Sierpiński-like carpets*, Theorems 1.2–1.3](https://www.impan.pl/~rams/gen_Sierpinski_slices.pdf) compare natural-measure- and Lebesgue-typical slices of real carpets; their sufficient condition \(N\nmid\#\Omega\) is **not** satisfied here (\(3\mid6\)). This comparison is not a priority assertion or a claim about Euclidean Hausdorff dimension. [Direct binomial checks and rational block-observable certificates](verify/translation-projection.py) · [outputs](verify/translation-projection.txt). For \(m=7\), slope 3 has minimum/median/maximum \(1/122/353\), mean 128; slope 2 gives 128 at all 2,187 intercepts. These finite samples illustrate but do not establish the asymptotics. No new complete index of #699 follows.