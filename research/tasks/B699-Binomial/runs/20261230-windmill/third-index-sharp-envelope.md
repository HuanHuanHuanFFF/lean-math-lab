# The sharp fixed-direction envelope for ternary Pascal slices

**Question.** Color the single ordinary Pascal lattice by reduction modulo the **fixed** prime 3, or by its fixed-depth color \(v_3\). How large can a one-dimensional intersection be, if its direction is fixed but its intercept may vary at every resolution? The answer is a nonintegral power that is independent of the positive rational direction and is attained. This is a statement about the geometry of a three-color lattice, not about finding a varying prime or solving Erdős #699.

### Exact finite comparison, with constant one

Write \(N_m(a,e)=\#\{0\le j<3^m:3\nmid {aj+e\choose j}\}\), \(a\ge2,e\ge0\). If \(a=2\bmod3\), every intercept has exactly \(2^m\) hits ([balanced directions](third-index-line-spectrum.md)). Otherwise set \(r=v_3(a)>0\) for \(a=0\bmod3\), or \(r=v_3(a-1)>0\) for \(a=1\bmod3\). For \(0\le i<r\) let \(h_i=\lfloor(m+r-1-i)/r\rfloor\). Then
\[
 N_m(a,e)\le N_m(1+3^r,0)=\prod_{i<r} f_{h_i}.
\]
Here \(f_l\) counts words of length \(l\) on \(\{0,1,2\}\) with consecutive digits summing to at most two. Thus the bound is tight **at every length**, not only in its exponent. For a fixed intercept there is the sharper bound \(\prod_i K_{h_i}(b_i)\), with \(b_i=e_i\) in the first slope class and \(b_i=2-e_i\) in the second, where \(e_i\) are ternary digits and
\[
 K_0(b)=1,\qquad K_{l+1}(b)=\sum_{x=0}^{b}K_l(2-x),\qquad f_l=K_l(2).
\]
For \(a=1+3^r\) and \(0\le e<3^r\) this sharper bound is again exact. These finite comparisons are **Lean theorems about genuine binomial coefficients** ([last module](PascalThreeSharpEnvelope.lean), [actual upper bound](PascalThreeIntegerEnvelope.lean), [digit pullback](PascalThreePullback.lean), [combinatorial lemma](PascalThreeAdaptive.lean)). They do not require a heuristic independence assumption.

**Counting mechanism.** Lucas's digit criterion splits the two unbalanced directions into subtraction with no borrow (slow row) and addition with no carry (slow complementary summand). At position \(i+r\) the allowed ternary digit has upper limit \(\pi_i(x_i)\). Once digits strictly below \(i\) are known, \(\pi_i\) is a permutation, fixed *before* \(x_i\) is read: this follows by multiplying by a ternary unit, then optionally reversing the digit. Upper limits at different positions need not be independent. For a chain of \(l+1\) remaining positions with current cap \(b\), induction bounds its leaf total by \(K_{l+1}(b)\): \(K_l\) is nondecreasing and the sum of the largest \(b+1\) values is \(\sum_{x=0}^b K_l(2-x)\). With many chains use the product of remaining potentials. This argument allows future choices of permutation to depend on the whole past. At slope \(1+3^r\), offset zero, addition is simply \(j+3^rj\), so no-carry words are exactly the independent adjacent-sum chains.

**Rate.** The chain transfer matrix has rows \((1,1,1),(1,1,0),(1,0,0)\); it is primitive. Its Perron root is \(\rho=1+2\cos(2\pi/7)=2.2469796037\ldots\), the largest zero of \(X^3-2X^2-X+1\). Consequently \(f_0=1,f_1=3,f_2=6,\ f_{m+3}=2f_{m+2}+f_{m+1}-f_m\), and \(c\rho^l\le f_l\le C\rho^l\) for absolute \(0<c\le1\le C\). This gives the least possible upper exponential rate over all **fixed** positive integer directions: \(\log_3\rho=0.7369177\ldots\) in units of parameter length. The multiplicative constant can depend on the direction. Interchanging the quantifiers would be false: \(r\ge m\) yields \(3^m\) hits for the extremal line.

### Fixed positive rational directions, fixed low colors (paper proof)

In summand coordinates let \(x=uk+s,y=vk+t\), fixed \(u,v\ge1\), arbitrary nonnegative integer translations. For any nonnegative fixed \(d\), on **any** \(3^m\) consecutive parameters,
\[
 \#\{k:v_3 {x+y\choose x}\le d\}=O_{u,v,d}\big((m+1)^d\rho^m\big).
\]
The constant does not depend on where the block starts or on the translations. For arbitrary interval length \(L\ge1\) enclosing it in a block of length \(3^{\lceil\log_3 L\rceil}\) gives \(O_{u,v,d}((1+\log L)^d L^{\log_3\rho})\).

To see this, discard the common power \(3^h\) in the two **steps**: the low \(h\) digits are constant, and create a fixed incoming carry in the addition of the two remaining affine coordinates. Discarding this initial carry can only decrease subsequent carries (induction on digit position), so it suffices to bound the latter sum with initial carry zero. Translate the origin to the block start. At least one new step is a ternary unit; its summand \(x\bmod 3^m\) parametrizes the entire block bijectively. The other coordinates are affine functions of it modulo \(3^m\), with coefficients obtained using the inverse of this *fixed* unit.

If both summand steps are units with the same residue, the other digit is \(x_i+c_i\bmod3\), with \(c_i\) determined by earlier digits. Exactly two of the three digit choices satisfy \(x_i+y_i\le2\), regardless of \(c_i\). If at most \(d\) carries occur, at most \(d\) positions violate this necessary condition. For \(s\) marked exceptions there are at most \(2^{m-s}3^s\) choices. Otherwise exactly one of the two summands or the row \(x+y\) has step divisible by 3. Its positive valuation \(r\) is finite (all steps are positive). Use the other, freely varying, summand as digit variable, and the slow coordinate as either a summand or the row. The no-carry inequality is \(x_i\le 2-y_i\) for a slow summand; for a slow row \(n\) the necessary inequality is \(x_i\le n_i\), by subtracting \(x\) from \(n\). Each failure forces an outgoing carry/borrow, irrespective of the incoming one. These are the same carries by column arithmetic (Kummer). The cap at \(i+r\) is again a permutation of \(x_i\) determined by digits below \(i\). Discarding \(s\le d\) marked cap restrictions splits the \(r\) chains into at most \(r+s\) pieces, each with new root cap at most 2. Conditional dependence across the cuts causes no issue by the product-potential proof. For this choice of marked positions the upper bound is \(C^{r+s}\rho^m\); sum over the at most \(\sum_{s=0}^{d}{m\choose s}\) subsets. The balanced case above satisfies the asserted bound as \(2<\rho\).

**The polynomial factor is really needed.** On \(x=j,y=3j\) the number of parameters with *exactly* \(d\) carries is \(\Theta_d(m^d\rho^m)\) as \(m\to\infty\). For the matching lower bound insert \(d\) disjoint packets of digits \(0,2,1,0\) (low end first), filling each intervening segment with any adjacency-admissible word. The entering and leaving zeros shield the packet. The pair \(2,1\) produces one carry; the following column extinguishes it. Distinct placements have different carry sets; for a given placement each filler tuple gives a different word. There are \({m-3d\choose d}\) placements, and (allowing empty segments) at least \(c^{d+1}\rho^{m-4d}\) fillers per placement. The terminal virtual zero produces no further carry. This is for a single fixed ray, with no optimization over directions or offsets at each \(m\).

### Exact distribution at the extremal ray (paper proof)

Let \(H_{m,d}\) count \(j<3^m\) with \(v_3{4j\choose j}=d\). A six-state transfer records last digit \(x\) and incoming carry \(c\). Start at \((0,0)\); read digit \(y\), move to \((y,c')\), \(c'=\lfloor(x+y+c)/3\rfloor\), weighted by \(z^{c'}\). The terminal evaluation is \(z^{\lfloor(x+c)/3\rfloor}\); omitting it changes even the length-one histogram. Solving the six linear equations (equivalently \(e_{00}^{T}(I-TM(z))^{-1}b(z)\)) yields
\[
 \sum_{m,d\ge0} H_{m,d}T^m z^d =
 \frac{(Tz-1)(T^2+Tz-T-1)}
 {1-2T(1+z)+T^2(-1+4z-z^2)+T^3(1+z+z^2+z^3)-T^4(z+z^2+z^3)}.
\]
Set \(t_0=1/\rho,\ D_0(T)=1-2T-T^2+T^3,\ D_1(T)=-2T+4T^2+T^3-T^4,\ N_0(T)=1+T-T^2\). The primitive transfer at \(z=0\) has a unique dominant simple pole \(t_0\), \(D'_0(t_0)<0,\ D_1(t_0)<0\) (e.g. \(0.444<t_0<0.446\)). The coefficient of \(z^d\) has leading pole \(N_0(-D_1)^d/D_0^{d+1}\); all other terms have pole order at most \(d\). Hence for each fixed \(d\),
\[
 H_{m,d}\sim
 \frac{N_0(t_0)(-D_1(t_0))^d}{d!\,(-t_0D'_0(t_0))^{d+1}}m^d\rho^m .
\]
For \(d\ge1\) this also gives the asymptotic of \(\sum_{h\le d}H_{m,h}\) with the same leading constant. This is a fixed-depth result; it does not assert a uniform asymptotic when \(d/m\) is positive.

### Evidence and positioning

- [Exact standard-library checks](verify/sharp-pascal-envelope.py), [transcript](verify/sharp-pascal-envelope.txt): 10,164 raw materialized binomial valuations; 8,400 finite translated comparisons; independently enumerated distributions; exact generating-function tests. No sampling is used in the finite checks. They do not substitute for the universal proofs.
- [Rebuild the Lean modules](verify/replay-third-boundary-colors.sh), pinned Mathlib. The adaptive inequality, \(f\)-recurrence, fixed-lag exact integer envelope and equality realization are Lean-checked; **the rational-direction/damage argument, Perron/asymptotic analysis, and six-state formula are paper results**, not Lean theorems.
- [Earlier rational-slice bound and sources](third-index-rational-slices.md). Drmota–Krattenthaler's general CLT already implies density-one high valuation on unshifted positive directions; an asymptotic qualitative density statement is not our novelty claim. [Bárány–Rams, generalized Sierpinski carpets](https://www.impan.pl/~rams/gen_Sierpinski_slices.pdf) study related real slices; their Theorems 1.2/1.3 assume the subdivision base does not divide the mask size, whereas \(3\mid6\) here. The exact optimal finite comparison is proved here, but we do **not** claim priority over all Pascal-carpet/slice or binomial-valuation literature. No new full case of Erdős #699 follows.