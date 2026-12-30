# A symmetric trace and an effective bounded-numerator theorem

**Status (2026-12-30).** The general trace divisibility, height elimination and the original-row consequence below compile in the pinned Lean toolchain. Nothing here proves the conjecture at an entire index.

Write the reduced original coordinates as `n=bm, j=am`, with `m=gcd(n,j)`. Suppose a legal original triple has no required common prime. Put `s=i−1`, `C=H·lcm(1,…,s)`, where `H=i` if i is prime and 1 otherwise. A number is *tame* if every prime power supported on primes <i which divides it is at most s. For t=1 or 2 with t<i and n−t tame:
```
               n−t | C a [b + a j − (t+1)a].                  (1)
```
This is a symmetric trace in the variables b and aj. In particular it is **linear**, even at shift two where the raw elimination polynomial has three factors.

For an active full component q=p^e in n−t (p≥i, q>i), the original no-carry condition forces j mod q to be at most t. Since p>t and bm≡t mod q, m is invertible mod q. Residue zero thus gives q|a. Every nonzero residue is **either 1 or t**, precisely because t≤2. In the first case b≡at and aj≡a. In the second case bt≡at and cancellation gives b≡a while aj≡at. Both make the same bracket vanish mod q. The remaining small powers divide the lcm and the only possible inactive large power is exactly p=i, charged to H. This proves (1), retaining the full powers and the equality boundary. The grouping of the nonzero residues stops working this way at t=3.

Here is a useful height consequence whenever b>ta. Set x=b, y=aj, l=a, u=ta, K=Ca³. The quotient k from (1) is a positive integer and
```
              k(xy−lu)=K(x+y−l−u).
```
Both x and y exceed u. Writing S=x+y−l−u>0 gives
`(kx−K)S=k(x−l)(x−u)`, its y analogue, and
`(K−ku)S=k(x−u)(y−u)`. Consequently
`kx−K`, `ky−K`, `K−ku` are positive integers. The split identity
```
             (kx−K)(ky−K)=(K−kl)(K−ku) ≤ K²
```
implies `k(x+y) ≤ (K+1)²` (the sum of two positive integers is at most their product plus one). Returning to (1) yields
```
                   n ≤ t + C a (C a³+1)².                    (2)
```

**Original-coordinate theorem.** At every i∈{3,4,5}, every hypothetical bad row with a=j/gcd(n,j) satisfies
```
 n ≤ max{s + C [s·max(C,2a)]^i,  2 + C a (C a³+1)²}.
```
Indeed, b≤max(C,2a) is controlled by the denominator height from [the affine argument](affine.md). Otherwise n cannot be tame: the zero-shift lemma would give b|C. Among n,n−1,n−2 at least one is tame because there are at most two small primes and each has at most one oversized power position. This leaves a nonzero t≤2, with b>ta, so (2) applies. Thus a bounded reduced numerator gives a uniform elementary last possible row, **without** a bound on b or m. The assertion `a=O(1)` is not a consequence; this is not an absolute height bound.

**Comparison.** The [September low-index note](../20260909-low-index-structure-b41a5a63/notes/low-index/reduced-slope-structure.md) already proves the stronger `n<9a³` at i=3, an O(a⁹) height at i=4 and both corresponding reciprocal families a=1. The [September cubic certificate](../20260911-leader-intake-b-6e18713b/receipts/reduced-numerator/REPORT.md) covers a≤2²⁰ at i=3 on paper. The present elementary O(a⁷) estimate improves the exponent of that **particular** i=4 comparison, not the cubic exponent. The same symmetric trace yields an explicit i=5 bounded-numerator result, without requiring effective global finiteness. Plasma AI’s [row-zero bounds](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/indices_4_5_row_zero) concern bounded small-prime parts of n and thereby the **denominator**, a different direction. These are comparisons with identified sources, not a claim of publication priority.

**Replay.** See `lean/SymmetricStrip.lean`, in particular `original_numerator_height`, `symmetric_trace_dvd` and `hyperbola_sum`. Run `verify/replay-affine.sh` as in [the affine note](affine.md). The theorem uses a contradiction in Prop, and is not a witness-extraction routine.
