# Index eight: all reduced denominators dividing 88,200

**Theorem (paper plus two exact finite replays).** For every legal triple at index eight with the denominator of \(j/n\) dividing \(B=88200=2^3 3^2 5^2 7^2\), at least one prime \(p\ge8\) divides both original binomial coefficients. Equivalently this family includes every column with \(n\mid88200j\). In particular **all columns** of a row are good unless at least one of \(16,27,125,343\) divides \(n\). This is strictly stronger than the [420-denominator result](row8.md). The 88,200-denominator finite replay is not presently a Lean certification.

**Proof.** The equivalence is just cancellation in the reduced fraction. For the consequence on rows, [shift zero](affine.md) implies that the reduced denominator of a bad triple divides the \(2,3,5,7\)-part of \(n\); index 8 is composite, so there is no prime-index cancellation. If none of the four higher powers divides \(n\), that small part divides \(B\). This row statement alone covers the natural density \((1-1/16)(1-1/27)(1-1/125)(1-1/343)\) of all rows, not merely a finite set of small integers.

For the main claim, write \(j=am, n=bm\) in lowest terms, with \(1\le a\le b/2\), \(b\mid B\). At \(1\le t\le7\) with \(b\nmid t\), each of the integers \(at-br\) for \(0\le r\le t\) is nonzero. Let \(K_t\) be the lcm of their positive magnitudes stripped of all four small primes. By the full-prime-power transfer in [the first cover](row8.md), a bad pair requires the **rough part** of \(n-t\) (its component coprime to 210) to divide \(K_t\). If \(x=n-t\) is tame (none of 8,9,25,49 divides it), its small part \(g\) divides 420. Hence every such row arises as
\[
 n=t+g d,\qquad g\mid420,\ d\mid K_t,\qquad b\mid n.
\]
The set of tame positions depends only on \(n\bmod B\); for each divisor \(b\), the replays explicitly check that every row multiple of \(b\) in one complete period has a nonresonant tame position. The divisor parametrization then covers **all heights**. There is no assumption that checking up to the largest observed row suffices.

**Two replays, different candidate sets.** Run from this directory with ordinary Python 3.9+, without `-O`:
```sh
python3 verify/wide8.py
python3 verify/wide8_independent.py
```
The first implementation works by exact reduced denominator, computes an economical set of shifts hitting all patterns, constructs lcms from bounded integers at most \(7B\), and checks the stronger rough-component divisibility after generating all legal candidates. There are 44,100 slopes, 2,908 coarse (row,column) pairs, the largest row is 1,330,781,543,000, and zero survive. The second starts independently from \(k/B\), \(1\le k\le44,100\); each row is assigned its **first** applicable shift in its actual residue. It uses no prime table or lcm optimizer. The rough parts of the individual determinants are pairwise coprime: a common prime \(p\ge11\) would divide \(b(r-r')\), impossible since \(b\) has only small prime factors and \(0<|r-r'|\le7\). Thus all divisors are obtained by independently choosing divisors of the bounded integers. The second verifier eliminates the 571 canonically assigned pairs (largest row 1,944,810,000) using divisibility by the full signed products at all shifts, again with zero survivors. The differing intermediate counts are intentional: only the second enforces canonical residue/shift assignment before counting.

An infinite-family exclusion is not an index-wide proof. Large small-prime exponents at position zero remain possible, including rows where the precise reduced denominator exceeds these finite budgets. See [external and local context](frontier.md).
