# A two-color density law on the cubic two-adic row profile

## What is sampled?

Set \(i=3\) in Erdős #699. For \(p=3,5\) let \(F_p(n)\) be the **fraction** of integers \(4\le j\le n/2\) for which \(p\) divides both \(\binom n3\) and \(\binom nj\). The denominator is the actual count of those columns. Write \(A_p(n)=1\) if \(p\mid\binom n3\), zero otherwise. Use no other colors. Let \(F_\cup(n)\) and \(F_\cap(n)\) be the corresponding actual union and intersection fractions; these are not inferred by multiplying single-color fractions.

An external necessary condition for a bad cubic row, recorded in [Plasma's cubic guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three), is \(n=2^h u\), \(u\) odd and \(3u^3<2^h\). We sample the **envelope defined just by this condition**, not a population already known to satisfy all of the published necessary conditions. We also examine individual odd-part families \(u=\text{constant}\). Neither statement below asserts that every column of any particular large row is covered.

**Horizontal law (odd parts within a dyadic slice).** Fix \(h\), with \(2^h\to\infty\), and choose \(u\) uniformly amongst odd positive integers with \(3u^3<2^h\). Write \(R\) for their number. Then the joint law of \((F_3,F_5)\) tends to two independent Bernoulli variables of means \(1/3,3/5\). In particular, the limiting masses for **both**, **only 3**, **only 5**, **neither** being nearly full are \(1/5,2/15,2/5,4/15\), respectively. The mean actual union fraction tends to **\(11/15\)**; the mean intersection fraction tends to **\(1/5\)**. These two means are unchanged if one chooses uniformly among all legal \((u,j)\) within a slice instead. With \(\delta_p=\log_p(2p/(p+1))\), the mean-error bounds are \(O(R^{-\delta_3}+R^{-\delta_5})\), with absolute constants for the two fixed colors.

**Vertical law (exponents for one odd part).** Choose an exponent \(h\) uniformly among the integers \(H\le h<2H\) and then choose a legal column uniformly within that row. For fixed odd \(u>0\) the same joint Bernoulli conclusion holds, with means
\[
 a_3(u)=\begin{cases}1&9\mid u,\\0&3\mid u,\;9\nmid u,\\1/3&3\nmid u,\end{cases}
 \qquad
 a_5(u)=\begin{cases}1&5\mid u,\\1/2&5\nmid u.\end{cases}
\]
The mean union is \(a_3+a_5-a_3a_5+O(H^{-\delta_3}+H^{-\delta_5})\), and the mean intersection is \(a_3a_5\) up to the same error. The estimates are uniform in the **single positive multiplier \(u\)** shared by the exponents in that block, even if it varies between blocks. The public odd-part inequality holds eventually for each fixed \(u\), not for every varying multiplier. On \(u=1\) the union limit is **\(2/3\), not \(11/15\)**; on \(u=3\) it is \(1/2\); on \(45\mid u\) almost all exponents have almost every column covered **twice**. Weighting all individual pairs across an *exponent* block is a different operation (the last rows are exponentially larger); no such vertical conclusion is asserted.

## Proof: complete low-digit boxes suffice

1. **Counts within each row.** Lucas' theorem identifies \(A_3=1\) with \(n\bmod 9<3\), and \(A_5=1\) with \(n\bmod5<3\). For \(p=3,5\) and \(B=p^m\) put
   \[
   W_p(n;m)=\prod_{r=0}^{m-1}(1+d_r(n)),\quad d_r(n)=\lfloor n/p^r\rfloor\bmod p.
   \]
   A necessary condition for the column to be nonzero modulo \(p\) is that each of its \(m\) low digits is at most the corresponding row digit. In each aligned block of length \(B\) the truncated condition has exactly \(W_p(n;m)\) solutions. More generally, in *any* interval of \(L\) consecutive columns, each residue occurs at most \(\lceil L/B\rceil\) times; so the fraction surviving is at most \((1+B/L)W_p(n;m)/B\). This uses no independence assumption on the upper digits or on the two colors. In particular if \(L\ge B\),
   \[
   0\le A_p(n)-F_p(n)\le 2W_p(n;m)/B .
   \]
   On a complete row-digit box every positive integral moment factors:
   \[
   \sum_{v<B} W_p(v;m)^k=\left(\sum_{d=0}^{p-1}(1+d)^k\right)^m.
   \]
   Thus the mean of \(W_p/B\) on that box is \(\rho_p^m\) where \(\rho_p=(p+1)/(2p)\). The full-row product itself goes back to N. J. Fine; cf. [Eric Rowland's paper](https://ericrowland.github.io/papers/The_number_of_nonzero_binomial_coefficients_modulo_p%5Ealpha.pdf). Novelty of this particular application to two sampling laws has not been established.

2. **Horizontal averaging.** Choose \(B=p^m\le R<pB\), so \(B\le L=2^{h-1}u-3\) for sufficiently large \(h\). The residues \(2^h(2r+1)\bmod B\) over \(0\le r<R\) traverse complete periods; each residue occurs at most \(2R/B\) times. Consequently
   \[
      \mathbb E(A_p-F_p)\le 4\rho_p^m=O(R^{-\delta_p}).
   \]
   Modulo \(45\) the same odd-parts progression traverses all classes, and the conditions modulo 9 and 5 occupy fractions \(1/3\) and \(3/5\) independently by CRT. The period-remainder error is \(O(1/R)\). If rows are weighted by their count of legal columns, the maximal row weight divided by the mean weight is at most \(2+O(1/R)\). A linear weight on each complete residue class of an arithmetic progression changes its relative frequency from \(1/45\) by \(O(1/R)\) (sum the progression, or sum by parts). Both estimates therefore remain valid for that weighting.

3. **Vertical averaging.** Choose \(B=p^m\le H<pB\); again \(B\le L\) once \(H\) is large. Let \(a\) be the number of initial zero base-\(p\) digits of \(u\), capped at \(m\), and \(b=m-a\). If \(b=0\) then \(W_p/B=p^{-m}\le\rho_p^m\). For \(b>0\) discard the \(a\) zero digits and consider the residues of \(2^h(u/p^a)\bmod p^b\). Their period is the whole unit group, \(T=(p-1)p^{b-1}\): for \(p=3,5\) the order of 2 modulo \(p\) is \(p-1\), and \(2^{p-1}-1\) is a multiple of \(p\) but not \(p^2\). Raising \(1+p^k e\) with \(p\nmid e\) to the \(p\)th power raises its distance-to-one valuation by precisely one, by the binomial theorem. These standard facts give the displayed period by induction. Multiplication by the unit multiplier permutes that group. Since \(T\le H\), each residue in it occurs at most \(2H/T\) times. Using the complete-box moment on all residues, an upper bound for its nonnegative sum on units, gives
   \[
      \mathbb E\frac{W_p}{B}
      \le \frac{2p}{p-1}\,p^{-a}\rho_p^{\,m-a}
      \le \frac{2p}{p-1}\rho_p^{\,m}.
   \]
   This is uniform in \(u\). The actual activation frequencies have period dividing 12 in \(h\). If \(3\nmid u\) the two active residues modulo 6 are consecutive; if \(5\nmid u\) the two active residues modulo 4 are consecutive. The two periods share a factor 2, so an unqualified appeal to CRT independence would be wrong. Each of those consecutive pairs has one representative of each parity. Among twelve exponents this gives two joint hits out of twelve, the product \( (1/3)(1/2)\). The constant-activation cases give the other products immediately.

4. **Joint interpretation.** Couple the true fractions with their own activation indicators. Their expected \(\ell^1\) difference tends to zero with the displayed rates. Hence the joint weak limits follow, and outside a set of \(O((R^{-\delta_3}+R^{-\delta_5})/\eta)\) rows in *proportion* (or replace \(R\) by \(H\)), every active fraction is at least \(1-\eta\). An inactive color covers exactly zero columns. The deficit of an actual union or intersection relative to the Boolean combination of its two activation indicators is bounded by the **sum** of the two deficits. This is why the argument establishes the asserted means without claiming the two column events are independent on a given row.

## What is certified, and what is not

[FixedRowMixture.lean](FixedRowMixture.lean) kernel-checks the finite aligned-block identity, prefix bound, all integral moments, the necessary masks for the actual binomial coefficients at the two named colors, both third-column activation tests, the four masses on a complete 45-class block, and the period-12 activation counts for every multiplier class. The sampling-limit theorems and error estimates are **paper proofs**, not claimed as Lean-certified.

[Independent reproducible checks](verify/fixed-row-mixture.py) compare 29,584 ordinary small column values with the exact single-color formula. For \(h=30\), the 355 odd parts in the confinement give union coverage between 0.73228875 and 0.73239437 to rounding. Large-row examples report a rigorous single-color-derived enclosure, not an exact evaluation of the two-color overlap. All fractions concern coverage by the fixed choices 3 and 5 only. A remaining column may still satisfy Erdős #699 for a different reason; and even a density-one statement can miss infinitely many counterexamples. No entire outstanding index has been resolved.

**Pointwise follow-up.** [Sparse-base intersections and the sharp simultaneous lower limit](third-index-pointwise-sparse-pascal.md) removes exponent averaging on fixed odd parts; it also gives union coverage tending to one on every doubly active growing row, without a binary restriction.
