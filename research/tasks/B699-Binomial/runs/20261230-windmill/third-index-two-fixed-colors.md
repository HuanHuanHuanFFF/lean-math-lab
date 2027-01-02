# Complete cubic rows from two fixed Pascal colors, and where the gain stops

**Scope.** For \(i=3\), we prove infinite row families of the original statement, i.e. **every** \(3<j\le n/2\) is covered, without searching for an unknown prime. Both allowed colors in our unconditional proof are constants, 3 and 5. These are not a solution for the entire index. In particular a known stronger necessary condition already excludes the large explicitly constructed rows below. There is a useful distinction between a structural proof that certifies actual triples and a reduction of the worldwide open range.

## Disjoint column ranges

If \(P=3^k,\ n=P+r,\ 0\le r<P\), then throughout \(0\le j\le n/2\) the ternary nonzero mask for \(\binom nj\) equals that for \(\binom rj\): all such columns are below \(P\), so Lucas drops the leading trit. The last nonzero column is **exactly** \(r\), not merely at most \(r\). If \(n\bmod9<3\), the third column vanishes modulo 3. Thus color 3 handles every \(j>r\). Independently, if \(5^a\mid n\), then every \(0<j<5^a\) has a nonzero low base-five digit against a zero row digit, so its coefficient vanishes modulo 5. Consequently
\[
  n\bmod9<3,\quad 5^a\mid n,\quad \max(3,r)<5^a
\]
together with the above shape imply the original conclusion for **every** legal \(j\). These claims about the actual ordinary binomial coefficients, plus the separate unconditional family \(n=3^{h+4t+2}+3^h,\ h\ge2,\ t\ge0\), are Lean-certified in [PascalThreeRowCrown.lean](PascalThreeRowCrown.lean).

A different consequence uses Paul Lee's [fixed-index theorem `i3_bound`](https://github.com/Paulee314/erdos699-lean/blob/b45542b556275d0dbcd9275ca9b4b341d0f47337/Erdos699/I3.lean): replace the five conditions by \(18 r^2(r-1)^2\le (n-2)(n-1)^2\), interpreting natural predecessors as truncated. The published necessary inequality rules out a bad \(j\le r\). We have compiled the **conditional adapter** `row_from_lee`, not replayed the author's different Lean toolchain; this corollary is not a new independent proof of Lee's inequality.

## A positive-frequency family in exponent space

Set \(M=2^{61}, L=5^{60m}, n=ML\). For a positive natural density of \(m\ge1\) there is an integer \(k\ge0\) with
\[
  L/4 < r=n-3^k < 3L/4 .
\]
Indeed \(\{\,\log_3 M +60m\log_3 5\,\}\) is equidistributed modulo one by the elementary irrational-rotation theorem: rationality of \(\log_3 5\) would equate positive powers of 3 and 5. With \(k=\lfloor\log_3 n\rfloor\) the interval for its fractional part is
\[
 \left(\log_3\frac M{M-1/4},\,\log_3\frac M{M-3/4}\right),
\]
strictly inside \((0,1)\). The density in **exponents**, not integers or triples, is its length. Now \(r<3^k\), \(n\bmod9=2\) and \(5^{60m}\mid n\); the two-color theorem covers each complete row. The column \(j=r\) is nonzero modulo 3 and is a fixed positive fraction of \(n\), so for sufficiently large members it falls outside unconditionally small-column criteria of order \(O(n^{3/4})\). The density step is paper mathematics, not formalized here.

**Nonvacuous exact example.** For \(m=11744783379365907685261\), \(k=1032347799440344092633813\), the [rational certificate](verify/three-five-row-phase.py) proves \(4999/10000 < r/L < 1/2\). It does not expand the giant integers. Bound each of \(\log2,\log3,\log5\) by 180 positive terms of the log/atanh series and its geometric tail; then for \(z=\log(n/3^k)\) use \(z-z^2/2\le1-e^{-z}\le z\). This is a verified numerical witness in Python, not a claim that the giant row was enumerated or kernel-reduced in Lean.

**Comparison with actual public constraints.** These \(n\) eventually exceed \(10^{22}\), have \(2^{61}\mid n\), and satisfy \(7\cdot11\cdot13\mid(n-2)/2\) because \(2^{60}\) and \(5^{60}\) are 1 modulo each of 7,11,13. Passing these three filters does **not** place the rows on the frontier. The [Plasma cubic guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three) also requires \(3u^3<2^h\) for a bad row \(n=2^hu\) with \(u\) odd. Our displayed family fails that condition for every \(m\ge1\).

More generally, **on the public confinement itself**, \(5^a\mid n\) implies \(5^a\le u\), as 5 is odd. A column sheltered solely by the zero low block has \(j<5^a\le u\) and \(3u^4<n\), hence \(j^2<n\): [Lee's earlier square criterion](https://github.com/Paulee314/erdos699-lean/tree/b45542b556275d0dbcd9275ca9b4b341d0f47337) *already* covers it. The numerical implication `residual_inside_square` is Lean-verified. This is a general reason **not** to expect the simple low-block repair to shrink the remaining worldwide range; higher digits in the other color are a different question.

## The units-only rule is exactly a zero-sum question

For \(5\mid n,\ n\bmod9<3,\ n>0\), replace the five-block test by merely \(j\not\equiv0\bmod5\). This rule and the fixed ternary Lucas test cover the entire admissible half-row iff the multiset with \(n_h\) copies of \(3^h\bmod5\) for each ternary digit \(n_h\) of \(n\) is a **minimal zero-sum sequence** in \(\mathbb Z/5\). In fact ternary-admissible columns are exactly selections of these place weights. A nonempty proper zero-sum selection gives \(0<j<n\) divisible by 5; switching to the complementary selection if necessary gives \(5\le\min(j,n-j)\le n/2\). The converse is the same correspondence in reverse. In [PascalThreeFiveAtoms.lean](PascalThreeFiveAtoms.lean) the selection is expressed as a bounded digitwise relation; `exact_rule` proves the equivalence and `atomic_original` derives the original same-column conclusion.

For completeness the unordered residue types have length \(2,3,4,5\), respectively \(2,4,4,4\) patterns. Up to multiplication by a nonzero residue each type is \((1,4),(1,1,3),(1,1,1,2),(1,1,1,1,1)\) respectively. Any 5 chosen terms already contain a zero-sum subsequence by the six prefix sums (including zero); thus an atom has at most 5 terms. The remaining finite classification simply enumerates nondecreasing tuples of length at most five, deleting those with a proper zero-sum. This elementary instance of classical cyclic zero-sum theory is **not** a discovery about Davenport constants; cf. [Savchev–Chen, *Long zero-free sequences in finite cyclic groups*](https://arxiv.org/abs/math/0602568).

For \(0<n<3^d\), retain positions \(0\le h<d,\ h\ne1\) (digit 1 must vanish), and let \(c_\alpha\) count retained positions with \(3^h\bmod5=\alpha\). For each of the fourteen residue types with counts \(t_\alpha\), its exact number of rows is
\[
 \prod_{\alpha=1}^4 [x^{t_\alpha}](1+x+x^2)^{c_\alpha}.
\]
Summing gives \(d^5/30720+O(d^4)\): only the four identical-residue quintuples contribute to degree five and \(c_\alpha=d/4+O(1)\). These are complete rows, not a count of primes or of solutions of the original problem. Every odd-length type has odd \(n\); both even-length types give \(n\equiv2\bmod4\) by the parity of the exponents in the four-cycle \(1,3,4,2\bmod5\). In particular the units-only rule is entirely outside the published large two-adic region. Nor is it necessary for full 3/5 coverage: \(n=100\) already separates the tests. [Exact enumeration and independent binomial checks](verify/three-five-row-atoms.py).

**Reproduction and epistemic boundary.** Run the two Python files with Python 3 (no dependencies). The [Lean replay script](verify/replay-jan2-row-colors.sh) compiles the two January 1 dependencies plus the two new files, from an empty output directory in pinned Mathlib. No generic modulus choice or unknown factor computation is used. Mathematical building blocks (Lucas, finite cyclic sequences, irrational rotations, published column bounds) are standard or externally attributed. The [external cubic guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three) already gives the obstruction that a bad column is at most the distance from the row to a suitable prime power. Our ternary upper band alone should therefore be read as a specialized Lucas consequence, not as an independently novel general theorem. The contributions here are the exact fixed-color specializations and row families, the minimal-zero-sum classification for the units-only rule, machine-checked details, and the explicit limitation against an already published filter. No exhaustive priority investigation or new fully resolved value of \(i\) is claimed.
