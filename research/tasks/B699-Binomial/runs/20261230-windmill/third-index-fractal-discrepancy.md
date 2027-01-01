# A Pascal fractal below the geometric main term

This is one quantitative extension of [the fixed boundary-3 count](third-index-boundary-color.md), not an assertion that the original third index is settled. All colors below are the actual binomial entries modulo **the single constant 3**. Write \(H\) for an exclusive row cutoff, \(Q=2^h\) for a **fixed row stride** (including \(Q=1\)), and impose the original \(4\le j\le\lfloor n/2\rfloor\). The row congruence is about the coordinates, not about the factorization of binomial coefficients.

Let \(Z\) be the pairs for which the entries at both 3 and \(j\) vanish modulo 3. Let \(E\) denote either the pair of geometric exclusions or the uncollapsed real-magnitude exclusion from [the cubic note](cubic-lattice-density.md); use \(c_E=0.299680413979\ldots\) or \(0.364089580579\ldots\), respectively. The finite row qualifications in that note cost \(O(1)\) here. Write
\[
 \Phi(H)=\#\{(n,j):0\le j\le n<H,\ 3\nmid\tbinom nj\},\quad
 \alpha=\log_3 6,\quad \beta=(2\alpha+1)/3,\quad
 \lambda_h=(h+3)/(3Q).
\]
Then the number of **distinct** covered pairs in the rows \(Q\mid n\) is
\[
 |Z\cup E|_Q=\frac{H^2}{12Q}
       +\frac{11}{18}\lambda_h c_E H^{5/3}
       -\frac{\Phi(H)}{12Q}+O_Q(H^\beta). \tag{1}
\]
Here \(5/3>\alpha=1.63092975\ldots>\beta=1.42061983\ldots>4/3\). In particular the third term is real and **not** a constant times \(H^\alpha\): it has the same log-periodic oscillation as ordinary Pascal's triangle. At \(H=3^m\) it equals \(-6^m/(12Q)\). This is a count for these specific sufficient reasons; it is not a frequency or law of possible counterexamples. The constant in \(O_Q\) need not be small for a large stride.

If we also credit the established square-region theorem \(j^2<n\), add \(4H^{3/2}/(9Q)\) to (1), with the same error. Alternatively, to count only \(Z\cup E\) **inside the remaining region** \(j^2\ge n\), subtract \(2H^{3/2}/(9Q)\) from (1). These are different operations. No unknown input-level arithmetic predicate has been replaced by a probabilistic assumption.

## Why a sparse Pascal pattern cannot erase the third term

Color the unrestricted coordinate cell \((n,j)\) when \(3\nmid\tbinom nj\). Lucas' theorem implies that an aligned ternary square of side \(3^t\) either is empty or contains exactly \(6^t\) colored cells. Within it, the number of occupied aligned subsquares of side \(3^s\), \(s\le t\), is at most \(6^{t-s}\). A square of this smaller size contains at most one point of any \(d\)-spaced axis-aligned grid when \(d\ge3^s\). The statement is translation-uniform. This local packing statement on the **actual binomial** entries is [Lean-certified](PascalThreePacking.lean).

Let \(D\) count colored cells in \(E\), with no row restriction or eligibility required for the **upper** bound. For either geometry, except on the line \(n=2j\), one of \(b=j\) or \(b=n-2j\) is positive and
\[
 d^3\gg b,\quad d=\gcd(n,j),\quad d\mid b.
\]
For the box inequalities one always takes \(b=j\): \(3j\le d^3\) or \(6j\le3n\le10d^3\). For the curved exclusion, \(n\,3t(1-t)(1-2t)\gg\min(j,n-2j)\) for \(t=j/n\in[0,1/2]\), and the exact threshold is at least the homogeneous one. The diagonal itself costs \(O(H)\).

Group \(b\) in strips \(Y/3\le b<Y\) and \(d\) in intervals \(3^s\le d<3^{s+1}\), with dyadic or triadic \(Y\) comparable to \(3^t\). There are \(O(H/Y)\) aligned squares of side \(3^t\) meeting a strip: both lines have fixed direction and the width is \(O(Y)\). Since \(d\mid b\) we may take \(s\le t+O(1)\); since \(d^3\gg b\), \(s\ge t/3-O(1)\). For each fixed \(d\) the packing lemma bounds the number of cells in the strip by \(O((H/Y)6^{t-s})\); overcounting different grids only helps an upper bound. Summing at most \(3^{s+1}\) grid strides in the block and then the geometric series in \(s\), the result for a strip is \(O(H\,2^{2t/3})\). Summing strips proves
\[
 D=O(H^\beta). \tag{2}
\]
This improves the earlier bound \(O(H^\alpha)\) obtained by discarding the geometry. The exponent \(\beta\) is **not claimed sharp**. A lower bound \(\gg H^{2\alpha/3}\) holds even counting only colored cells in rows eligible at the third coefficient: take \(n=3^s u,\ j=3^s v\) where \(3^s\asymp H^{1/3}\) is large enough that the entire row cut holds. The color is the color of \((u,v)\); half-triangle reflection and \(\Phi(X)\asymp X^\alpha\) give the lower bound after dropping \(v=0\). Rows here automatically have \(9\mid n\) for large \(H\).

## Why the oscillation coefficient is exactly \(1/(12Q)\)

Let \(f(v)\) denote the count of nonzero entries in row \(v\), \(e(v)\) its nonzero central indicator (zero for odd \(v\)), and \(M(H)\) the number of **misses** in third-coefficient-eligible rows and original legal columns. Set \(H=9w+r,\ 0\le r<9,\ w>0\), \(l=\min(r,3),\ L=l(l+1)/2,\ B=[l>0]+[l=3]\), \(A_r=6L-\Phi(r)\), \(K(w)=\sum_{v<w}e(v)\). Then exactly
\[
 \Phi(H)-12M(H)=72w-12K(w)-24-A_r f(w)+12L-6B e(w). \tag{3}
\]
This follows by summing the exact half-row identity; it includes the central cell and the first four omitted columns. The complete transfer and two sharp subsequences are [Lean-certified](PascalThreeTransfer.lean). In particular \(M(H)=\Phi(H)/12+O(H)\). More sharply:
\[
 \liminf_{H\to\infty}\frac{\Phi(H)-12M(H)}H=\frac{14}3,\qquad
 \limsup_{H\to\infty}\frac{\Phi(H)-12M(H)}H=8.
\]
Indeed \(0\le A_r\le30,\ f(w)\le w+1,\ e(w)\le1\); \(K(w)=O(w^{\log_3 2})\) by the two admissible central digits. At \(w=3^m-1,r=3\) we have \(A_3=30,f(w)=w+1,e(w)=1\), giving the lower limit. At \(w=3^m,r=0\), \(A_0=0\), giving the upper one.

For a fixed row stride \(Q\), let \(M_Q\) be the same misses restricted to \(Q\mid n\). Then
\[
 M_Q(H)=\Phi(H)/(12Q)+O_Q(H^\gamma),\qquad \gamma=\log_3\sqrt{14}<\beta. \tag{4}
\]
Here are details to avoid assuming statistical independence of the row digits. For any residue \(a\bmod Q\),
\(\sum_{v<V,\ v\equiv a} f(v)=\Phi(V)/Q+O_Q(V^\gamma)\).
Use the finite roots-of-unity filter. On a complete block of \(m\) low ternary digits the nonprincipal character sum factors as \(\prod_{j<m}P(z^{3^j})\) with \(P(z)=1+2z+3z^2\) and \(z\) a nontrivial \(Q\)-th root. For order 2 or 4 the moduli per factor are \(2,\sqrt8\). For order \(2^t,\ t\ge3\), the orbit \(\langle 3\rangle\) and its negative partition the odd residues modulo \(2^t\): modulo 8 its residues are 1 or 3; its order is \(2^{t-2}\), since the exact power of 2 in \(3^{2^m}-1\) is \(2^{m+2}\) for \(m\ge1\) by repeated difference of squares. The orbit average of \(|P|^2\) is the full odd-residue average, since conjugation preserves modulus; it is exactly 14 by orthogonality (the only other frequencies are 1 and 2). By geometric/arithmetic mean a complete orbit block thus grows by at most \(\sqrt{14}\) per digit. A bounded incomplete orbit costs a constant depending on \(Q\). Split a general prefix into at most two aligned blocks at each digit size: the high-digit weight is at most \(3^{k-m}\) where \(3^{k-1}\le V\le3^k\). Summing \(3^{k-m}(\sqrt{14})^m\) costs \(O_Q(V^\gamma)\). This proves the stated equidistribution of the **weighted** rows. On a block \(9v+s,\ s=0,1,2\), the legal miss count is \((s+1)f(v)/2+O(1)\). Each \(s\) imposes a single residue of \(v\bmod Q\), giving (4) by \(\Phi(9w)=36\Phi(w)\); a partial last block costs only \(O(H)\). The argument is asymptotic with **fixed** \(Q\), not a uniform finite-height estimate for varying powers.

The ordinary log-periodic function \(\Phi(H)/H^\alpha\) is **known**. See [Brad Wilson (1998)](https://matwbn.icm.edu.pl/ksiazki/aa/aa83/aa8322.pdf) and [H.-K. Hwang, S. Janson, T.-H. Tsai, Theorem 1.1](https://arxiv.org/abs/2408.06817). The latter settles the exact minimum in the ternary case; together with the known maximum 1 its limit range is \([(3/2)^{1-\alpha},1]\). Consequently after removing the \(H^2\) and \(H^{5/3}\) terms in (1), the limiting magnitude divided by \(H^\alpha\) ranges from \((3/2)^{1-\alpha}/(12Q)\) to \(1/(12Q)\). The old pure-digital extremum is not a discovery here. The point of (2) is that this known oscillation remains *observable with its precise coefficient* after the sparse geometric exclusion is added.

## Combining the terms and crediting the square region

For the geometric count at a fixed coordinate gcd \(d\), the relative primitive-coordinate weight of \(Q\mid n\) averages to \(\lambda_h\): exact dyadic order \(s<h\) for \(d\) has frequency \(2^{-s-1}\) and requires a primitive row coordinate divisible by \(2^{h-s}\), relative weight \(2/(3\cdot2^{h-s})\). The remaining \(Q\mid d\) stratum has frequency \(1/Q\) and weight one. The third-coefficient eligibility restriction has separate average \(7/18\) by [the fixed-mod-9 calculation](third-index-boundary-color.md); the fixed moduli 9 and \(Q\) are coprime. The same primitive-area proof gives errors \(O_Q(H^{4/3})\). Subtracting true overlaps rather than just eligible rows changes the answer by (2), so the geometric term beyond \(Z\) is \((11/18)\lambda_h c_E H^{5/3}+O_Q(H^\beta)\). Finally the selected-row slot count is \(H^2/(12Q)+O_Q(H)\) by summing the row lengths over residues modulo \(9Q\). Subtract (4) to obtain (1).

The strip \(j^2<n\) has \(2H^{3/2}/(3Q)+O_Q(H)\) legal cells in the chosen rows, one third of that leading term in eligible rows by period \(9Q\). The strip contains \(O(H^{(1+\alpha)/2})\) colored cells: cover \(j<\sqrt H\) by \(O(\sqrt H)\) ternary squares of comparable side. The geometric exclusions within it cost \(O_Q(H^{4/3})\) as in the cubic note. Since these two exponents are below \(\beta\), subtracting the part of (1) in this strip or adding the entire strip gives the two stated coefficients.

## An exact high-height check in a publicly discussed row window

A [14 December 2026 independent note](https://github.com/techno-optimist/erdos-frontier-atlas/blob/362293db4abfcb2fae1de5ec56234acab7062928/experiments/codex-699-cubic-20261214/README.md) reports the **necessary** conditions \(n>10^{22},\ 2^{56}\mid n\) for a bad row, as part of a stronger analysis. We do not here certify their reduction, rerun their computation, or assume these conditions detect actual bad rows. Instead take these row coordinates literally as a benchmark: \(10^{22}<n\le2\cdot10^{22},\ 2^{56}\mid n\). There are 138,778 rows, of which 46,259 have \(3\mid\binom n3\). Among the 1,040,833,414,395,606,392,569,942,074 pairs also satisfying \(4\le j\le n/2,\ j^2\ge n\), exactly **346,939,469,837,048,659,449,126,942** (33.332852793%) are covered by the literal fixed 3. This is an exact count for the explicitly stated window only, **not** a proportion of the much narrower surviving Atlas candidates.

[Independent verifier and precise original and square-filtered counts](verify/third-color-frontier.py) · [transcript](verify/third-color-frontier.txt). Run `python3 verify/third-color-frontier.py`. It checks 721,800 bounded-digit counts directly by Pascal addition; on large rows it also compares direct lower-half digit counting against the independent central-reflection formula. The finite transfer, sharp subsequence identities and local grid packing have Lean proofs; the full limiting and equidistribution estimates here are paper proofs. None produces an unstated common prime or changes the set of fully resolved indices.

[Affine-slice follow-up](third-index-affine-slices.md) gives exact offset classifications, while [PascalThreeCusp.lean](PascalThreeCusp.lean) now certifies the discrete intersection bound for the two coordinate exclusions: at height \(27^m\) the actual intersection is at most \(64\cdot108^m\). This latter certificate does not assert the entire curved asymptotic.
