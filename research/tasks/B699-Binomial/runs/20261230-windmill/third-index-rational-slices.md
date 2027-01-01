# A finite, translation-uniform fixed-3 bound on rational Pascal slices

Let \(u,v\ge1\), \(s,t\ge0\), and parameterize the two summands of a row by \(j_k=uk+s,\ h_k=vk+t,\ n_k=j_k+h_k\). Only the **specified** prime 3 is studied. For \(L=3^z\ge6(u+v),\ z\ge1,\ 0\le d\le m\), on every block of \(L^m\) parameter values,
\[
 \#\{k: v_3{\binom{n_k}{j_k}}\le d\}\ \le\ 2^d(5L/6)^m. \tag{1}
\]
The bound is uniform in *both* translations, including ones vastly larger than the block. A block beginning at \(k_0\) is a block beginning at 0 with shifted translations. In particular, fixed-depth exceptions have a power saving on every positive rational interior ray; for \(d=\lfloor m/4\rfloor\) the exceptional proportion is at most \((5\sqrt[4]2/6)^m\). On an arbitrary interval of length \(N\ge L^m\), use \(\lceil N/L^m\rceil\) adjacent blocks, overshooting by less than one block; this costs at most a factor of two relative to the interval length. Positivity of both steps is essential: the array boundary \(\binom k0=1\) would refute the claim.

**What was already known.** The qualitative density-one divisibility of fixed, unshifted binomial rays by each fixed prime power is covered by Michael Drmota and Christian Krattenthaler, [Theorem 4 and Corollary 5, arXiv:1803.02178v2](https://arxiv.org/abs/1803.02178). Fixed integer shifts also follow by writing the factorial shifts as products of linear factors (constant multiples can be cleared). We do **not** claim a new density-one theorem. The results recorded here are explicit finite counts, a power-saving uniform even in scale-dependent translations, and Lean certificates. No priority claim is made for them.

**Elementary derivation.** For a block of \(L\) successive parameters write \(g_x=\gcd(L,x)\) and \(r_u=s\bmod g_u,\ r_v=t\bmod g_v,\ r_{u+v}=(s+t)\bmod g_{u+v}\). Let \(H\) count indices where the two low remainders of \(j,h\) sum to at least \(L\). The exact formula is
\[
 2H=L+g_{u+v}-g_u-g_v+2(r_u+r_v-r_{u+v}).
\]
The residue list \((uk+s)\bmod L\) repeats each of \(r_u,r_u+g_u,\ldots,r_u+L-g_u\) exactly \(g_u\) times. The identity follows by summing the elementary remainder-addition formula. In particular \(3H\ge L\) at the stated scale. Ignore carries into each individual digit block: every independently forced wrap gives a genuine carry at that block's last digit, even if a carry enters from below. Let \(F\) count forced blocks. Summing \(2^{m-F}\) over all words gives at most \((5L/3)^m\): whichever low digit was chosen, the higher two coordinates are still a ray with the same two slopes and arbitrary translations. Although the forced events need **not** be independent, the bound is uniform over the updated translations. Equation (1) follows from \(F\le v_3\). [Residue count](PascalThreeResidues.lean) · [full prime-power tail bound for the actual binomial coefficient](PascalThreeForced.lean).

**Other finite classifications.**
- Write the coordinates alternatively as \(n=ak+e,\ j=bk+f\). The exact universal prescribed-borrow-string law in [the central-slice note](third-index-affine-slices.md) holds for every pair of offsets, incoming digit, prescribed path and length **if and only if** \(a,b\) are the opposite nonzero residues modulo 3. A one-digit unshifted test is necessary and suffices to distinguish this case. [Lean equivalence](PascalThreeRationalPaths.lean).
- A shorter independent argument using only two extremal modular positions proves a strict dimension bound whenever \(0<b<a<L=3^z\) and at least one step is a unit modulo 3. At most \((L-1)^m\) supported cells occur in \(L^m\) parameters, independently of translations (even if \(e<f\)). If the row coordinate permutes the block, compare rows 0 and 1; if the column permutes it, compare columns \(L-2,L-1\). If both selected cells satisfy column ≤ row, their step determinant would force \(a\equiv b\), \(a\equiv0\), or \(b\equiv0\bmod L\), contradicting the size assumptions. [Lean proof](PascalThreeRays.lean).

**Relevance to the original index \(i=3\).** For \(n\ge3,\ 3^s\mid\binom n3\) iff \(n\bmod 3^{s+1}\in\{0,1,2\}\) (here \(s\ge1\)), via the unique multiple of 3 in three consecutive integers. On a ray, these row classes are periodic. Outside the exceptional set in (1) with \(d=s-1\), every such row meets the same *fixed* prime power in its other coefficient. Only parameters satisfying \(4\le j\le n/2\) are relevant to #699. For example, for \(n=9k+1,j=4k\), every \(k\ge1\) is legal and every row is eligible at \(s=1\). The uncovered *proportion* tends to zero; this is **not** a proof that every parameter works. Rays with no eligible rows yield no conclusion about the original statement. No previously open full index has been eliminated.

[Independent exact-integer tests](verify/rational-slices.py) · [reproducible output](verify/rational-slices.txt) · [pinned replay](verify/replay-third-boundary-colors.sh). The one-block comparison covers 145,600 parameter values, separate from 6,534 direct integer-binomial valuation comparisons.

[Integer-line growth spectrum: exact distinction between isolated support, logarithmic-polynomial and positive-power growth](third-index-line-spectrum.md).


**Sharp replacement.** The [fixed-direction envelope](third-index-sharp-envelope.md) improves the fixed-depth exponent to the best possible direction-independent one, proves the sharp polynomial factor, and gives a constant-one finite integer-slope comparison.
