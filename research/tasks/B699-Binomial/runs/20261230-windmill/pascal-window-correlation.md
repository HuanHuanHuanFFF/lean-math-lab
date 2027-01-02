# Same row, same window: both signs of correlation in Pascal's triangle

For \(p=3,5\) put \(V_p(n,j)=v_p\binom nj\). On a finite window \(j=a,\ldots,a+W-1\), measure the ordinary sample Pearson correlation of the two *actual* valuation lists (the sample/population variance convention cancels). Measuring the two marginal histograms on different windows would answer a different question.

**Main result (paper).** There is a single infinite sequence of doubly active binary-power rows \(n=2^h\), and lengths \(W\asymp\sqrt{\log n}\to\infty\), on which the observed correlations over window starts converge in distribution to an explicit law with **support the entire interval \([-1,1]\)**. In particular, for any real target in this interval and fixed positive tolerance, a positive limiting lower proportion of windows have correlation within that tolerance. This holds within every fixed interior band \(0<\theta_1 n\le a\le\theta_2n<n/2\) (\(0<\theta_1<\theta_2<1/2\)), and even in much smaller bands described below. The *same* sequence works for all targets. The limiting law has no atom at either endpoint. The mean of its **unnormalized covariance** is zero; this does not say its mean Pearson correlation is zero.

The row third-column valuations are always exactly \(V_3(n,3)=1,\ V_5(n,3)=2\), and \(h\equiv1\bmod60\). On these same rows the two separate whole-row valuation histograms obey the [marginal local Gaussian theorem](pascal-row-gaussian-dichotomy.md). Neither a Gaussian marginal nor a chance near-perfect local correlation establishes an independence law, a fixed sign, or coverage of every column. **No original indicator is settled.**

### A direct, Lean-checked pair on one row

On row \(2^{961}\), take two length-25 windows near \(n/3\). Their actual Pearson correlations are respectively \(+\sqrt{12718443/12763072}\approx0.9982501\) and \(-\sqrt{89624089/89900496}\approx-0.9984615\).
[PascalWindowCoupling.lean](PascalWindowCoupling.lean) gives the two exact starts as integers and certifies the complete centered traces against actual binomial valuations. The certified triples \((25^2\operatorname{Var}X,25^2\operatorname{Var}Y,25^2\operatorname{Cov}(X,Y))\) are \((111600,77196,92655)\) and \((111600,80556,-94670)\), respectively, using uniform weights \(1/25\). No giant binomial coefficient or external evaluator is entrusted with a proof: neighboring actual coefficients obey the proved exact balance in [PascalRowLaw.lean](PascalRowLaw.lean); small-prime remainders certify its adjacent increments in the kernel. [Python replay](verify/pascal-window-correlation.py) also computes the absolute traces independently, both by digit sums and by adjacent ratios. The asymptotic theorem below is a paper proof, separate from these finite certificates.

## 1. One sparse suffix, many actual powers of two

Take \(t,s\to\infty\) with \(Q_3=3^t\), \(Q_5=5^s\) and \(Q_3/Q_5\to1\) (e.g. convergents to the irrational \(\log 3/\log 5\)); \(W=\min Q_p\). Use \(t_p=t,s\) respectively, \(\gamma_3=2/3,\gamma_5=3/5\), and prescribe
\[
 r_p=\gamma_p Q_p-(p^3-(2^{61}\bmod p^3)),\qquad
 n\equiv Q_p+r_p\pmod {pQ_p}.
\]
The low word of \(r_p\) consists of the three prescribed bottom digits, \(t_p-4\) maximal digits, and a last digit \(\gamma_p p-1\). Write \(H_p=\lfloor n/Q_p\rfloor\), so \(H_p\equiv1\bmod p\). We may and do assume \(t,s\ge 4\). For \(p=3,5\), \(v_p(2^{900}-1)=3\) by elementary lifting (orders 2 and 4 modulo \(p\)). Thus the powers of \(2^{900}\) exhaust the \(p^{t_p-2}\) units equal to 1 modulo \(p^3\) in the modulus \(p^{t_p+1}\): lifting gives exactly that many distinct powers. The prescribed value divided by \(2^{61}\) is one of these units. The two exponent periods are coprime. By the Chinese remainder theorem there is an \(m\in[M,2M]\), \(M=3^{t-2}5^{s-2}\), with \(n=2^{61+900m}\) satisfying both prescriptions. In particular \(\log n\asymp Q_3Q_5\). The third-column claims follow from \(n\equiv20\bmod27,\ 77\bmod125\). Optionally \(n\equiv2\bmod7,11,13\); we do **not** claim these rows meet every necessary condition in the outside literature.

## 2. A limiting profile with two independent microscopic noises

Fix one of the primes. For a start \(a=AQ+v_0\) let \(x=v_0/Q\), and write
\[
 A_*=v_p(H-A),\quad D_*=v_p(A+1),\quad C_*=v_p(H-A-1).
\]
Only windows strictly in the lower half are needed, so all integers inside these valuations are positive for the rows at issue. For \(u\in[0,1)\) set \(I=\lfloor x+u\rfloor,\ w=\{x+u\}\), and define
\[
 F_p(u;x,A_*,D_*,C_*)=I(A_*-D_*)+
 [w>\gamma_p]\big(1+(1-I)A_*+IC_*\big).
\]
Let \(U\) denote uniform position in the window. Up to a constant depending on the start and row, the two observed traces have the limiting profiles
\[
 X_p=Y_p+F_p(U;x_p,A_{*,p},D_{*,p},C_{*,p}),
\]
where \(Y_3,Y_5,U\) are independent. This assertion concerns convergence over columns *within* a window, conditionally on the limiting macroscopic phases/marks of the window start; it includes second moments when the three marks of each color stay bounded.

Here is a direct proof. For \(j\) in the window, write \(j=(A+I)Q+v\). By the exact rectangle and adjacent-coefficient identities,
\[
 V_p(n,j)-V_p(H,A)
 = I(A_*-D_*)+[v>r]\big((1-I)A_*+IC_*\big)+V_p(Q+r,v).
\]
In the last summand the top extra digit stops any borrow. In its low block, let \(S_3,B_3\) be the borrow count and final bit on the bottom three positions (the subscript here means three digits, not prime 3). In the middle run a borrow persists until the first nonmaximal column digit, so
\[
 V_p(Q+r,v)=S_3+B_3\min(G_p,t_p-4)+[v>r].
\]
Here the truncated \(G_p\) is the length of the initial maximal-digit run following the first three column digits. For independent uniform infinite column digits \(G_p\) is independent of \((S_3,B_3)\) with \(\Pr(G_p\ge k)=p^{-k}\); take \(Y_p=S_3+B_3G_p\). Direct enumeration of the first three digits gives
\[
 (EY_3,\mathrm{Var}Y_3)=(1,1),\qquad
 (EY_5,\mathrm{Var}Y_5)=(7/4,401/400).
\]
For example the three ternary pairs \((S_3,B_3)=(0,0),(1,0),(2,1)\) occur \(9,12,6\) times out of 27.

To justify independence for actual *consecutive* \(j\), truncate the two runs after \(k\) digits. The two microscopic quantities have joint period \(3^{3+k}5^{3+k}\) with exactly the product distribution over a period, by CRT. Every interval inside the window differs from its period-average count by at most two incomplete periods. For fixed \(k\) divided by \(W\), this tends to zero, even after partitioning at the finitely many profile breakpoints. The squared-error cost of removing either truncation is \(O_p((k+1)^2p^{-k})\) uniformly up to \(o(1)\): the window sees each residue in the short block at most once (and has size asymptotic to that full block); for each run length up to \(t_p-4\) the complete-block count has the geometric bound. Finally \(W/Q_p\to1\) and \(r_p/Q_p\to\gamma_p\), so the finitely many discontinuity positions cause \(o(1)\) error for bounded marks. This proves the profile, including joint second moments. It explains why the random components relevant to correlation are not the two small-scale noises but the *shared physical position* \(U\).

## 3. Which starts? An exact beat-period criterion

For an interval of \(L\) consecutive allowed starts, put \(\delta=|Q_3^{-1}-Q_5^{-1}|\). The two phases \(x_3,x_5\) and every fixed number of digits of their upper block indices become jointly uniform and independent if
\[
 \left|\frac{\sin(\pi L\delta)}{\pi L\delta}\right|\longrightarrow0. \tag{B}
\]
This is **necessary and sufficient for equidistribution of these inputs**, irrespective of origin, not asserted necessary for every statistic of the inputs. It covers many beat periods \(L\delta\to\infty\), and even precisely one beat, \(L=\lfloor1/\delta\rfloor\). Every bulk band of positive relative length satisfies (B), since \(1/\delta\le Q_3Q_5\asymp\log n\).

For fixed \(k\), use the torus coordinates \(a/(3^kQ_3),a/(5^kQ_5)\bmod1\). Their \(p^k\)-coarse boxes give \(A_p\bmod p^k\), and the fractional parts after multiplication by \(p^k\) give \(x_p\). The average Fourier character \((b,c)\ne(0,0)\) is a geometric progression of frequency \(b/(3^kQ_3)+c/(5^kQ_5)\). Off the resonance \(b/3^k+c/5^k=0\), its order is \(1/Q_3\) and (B) implies \(L/Q_3\to\infty\). At resonance the frequency is \(m\delta\) up to sign, for an integer \(m\ne0\) because the denominators \(3^k,5^k\) are coprime. The inequality \(|\sin(mx)|\le |m\sin x|\) handles every such character, while the character with \(m=1\) proves necessity. The Weyl criterion proves the claim; boundaries of all digit boxes have Haar measure zero. Residue translations \(H_p\bmod p^k\) may vary but constitute only finitely many translations.

Consequently for each prime the three marks have the following law, independent between primes and independent of the two independent uniform phases:
- all three zero with probability \(1-3/p\);
- for each of the three positions and integer \(b\ge1\), just that position equals \(b\), with probability \((1-1/p)p^{-b}\).
Indeed the three marked residues for \(A\) are \(H,-1,H-1\), all distinct modulo \(p\). First prove this for valuations censored at \(k\); the limiting probability of an uncensored value exceeding \(k\) goes to zero geometrically. The observable Pearson coefficient is bounded, so this truncation suffices to pass to its limiting distribution. There is no uncontrolled unbounded-moment passage here.

In this ensemble the limiting Pearson coefficient is the following explicit real random variable (variances/covariances in this expression are *only over the common* \(U\)):
\[
 R=\frac{\mathrm{Cov}_U(F_3,F_5)}
 {\sqrt{(1+\mathrm{Var}_U F_3)(401/400+\mathrm{Var}_U F_5)}} .
\]
The formulas remain well-conditioned even when a macroscopic step has zero variance, because each independent microscopic variance is positive. For fixed bounded marks convergence of the first two moment integrals is uniform in the two starting phases (a bounded number of breakpoints, uniformly small endpoint displacements); potential undefined finite-sample correlations have asymptotically zero frequency. Since \(E_{\rm marks} F_p(u;x,\cdot)=\frac p{p-1}[\{x+u\}>\gamma_p]\), integrating over uniform independent \(x\)'s gives a constant in \(u\) for each color. Independence and Fubini therefore give \(E_{\rm starts}\mathrm{Cov}_U(F_3,F_5)=0\).

## 4. Why every correlation is actually in the support

Take large but *fixed* \(b\). A mark triple \((b,0,0)\) and \(x=\gamma_p-\eta\), \(0<\eta<\gamma_p\), gives \(F_p=b[U>\eta]+O(1)\): at the later wrap the shifted baseline preserves the jump. A triple \((0,b,0)\) and \(x=1-\eta\) instead gives \(F_p=-b[U>\eta]+O(1)\). The remainders and microscopic second moments stay bounded independently of \(b\). For thresholds \(0<a\le d<\min\gamma_p\) the correlation of two increasing indicators is exactly \(\sqrt{a(1-d)/(d(1-a))}\). Moving \(a\) continuously covers \((0,1]\); changing one sign reflects it. Given any open neighborhood, choose thresholds and then a finite \(b\) so that its interior is attained. All sufficiently close phases keep it in that neighborhood, by continuity of the moment integrals. Those phase intervals and the specified finite marks jointly have positive probability. This shows support \([-1,1]\); independent strictly positive microscopic variances exclude actual endpoint atoms.

**Slow beat, a signed bias one can compute.** Suppose instead \(L/Q_3\to\infty,\ L\delta\to0\) and the initial difference \(x_5-x_3\bmod1\to\xi\). The same Fourier calculation leaves the resonant characters unchanged; equivalently the phases are uniform along \(x_5=x_3+\xi\) and the finite upper digits remain independent uniform. This last description follows either by Fourier coefficients or by disintegrating Haar measure on the two coordinate circles over the fractional-part difference: the two coarse digit labels are independent even on the fixed-difference subtorus. In the limiting profile ensemble the expected raw covariance is
\[
 \frac{15}{8}\left(
 |I_3\cap(I_5-\xi)|-\frac{2}{15}\right),\qquad
 I_3=(2/3,1),\quad I_5=(3/5,1)
\]
on the unit circle. It is \(+3/8\) for \(\xi=0\) and \(-1/4\) for \(\xi=1/2\). Such phase origins can be achieved in any bulk band: as the start moves by one the phase difference rotates by \(\pm\delta\), and a full beat fits there. This is an expectation of the **limiting** profile law, or the iterated limit of bounded/clipped empirical covariance and then removal of the clip. Ordinary untrimmed moments on arbitrary tiny bands could be affected by a very rare huge upper digit run; we do not infer their uniform convergence from a weak limit.

## Verification and context

[Standard-library verifier](verify/pascal-window-correlation.py): 104,148 exact finite profile checks against independent digit-sum evaluations; elementary microscopic variance computations; two exact 25-column witnesses; optional seeded illustration of the limiting law (not an inferential sample from all Pascal rows). [Formalized actual centered traces and covariance numerators](PascalWindowCoupling.lean); [locked-source Lean replay](verify/replay-jan02.py). Only the two fixed colors are used. Arithmetic ingredients are Kummer's formula, elementary prime-power lifting for these two fixed primes, CRT and the classical Weyl criterion. For broader context on multibase additive-function limit laws see Drmota, [*The joint distribution of q-additive functions*](https://www.impan.pl/shop/publication/transaction/download/product/83506); its centered digit-sum observables and sampling regime are not the short-window Pearson statistic studied here. No literature priority is asserted.