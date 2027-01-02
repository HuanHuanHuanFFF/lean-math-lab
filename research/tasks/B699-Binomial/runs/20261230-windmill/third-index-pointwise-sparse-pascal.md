# Every large Pascal row loses density in at least one of bases 3 and 5

**Pointwise result.** Let \(s_{p,a}(n)\) be the fraction of \(0\le j\le n\) for which \(p^a\nmid\binom nj\), for the two fixed primes \(p=3,5\). For any fixed positive \(a,b\),
\[
       \lim_{n\to\infty}\min\bigl(s_{3,a}(n),s_{5,b}(n)\bigr)=0.
\]
There is no averaging over rows. In particular, the proportion of positions failing both divisibilities tends to zero in **every** sufficiently large row. The minimum statement is stronger: along each row, one of the two individual survival proportions is small. The identity of that color need not settle down.

**Sparse binary rows.** On *any* sparse binary automatic set, both proportions separately tend to zero, not just their minimum. Examples include all \(n=2^hu\) for any fixed positive \(u\), or all rows with at most \(K\) runs in the canonical binary expansion for fixed \(K\). Thus a proportion \(1-o(1)\) of the entries in **each** such row is divisible by \(3^a5^b\). The odd part \(u\) need not stay fixed in the bounded-run example. These statements remain valid in any interval of columns of length at least a fixed positive fraction of the row, simply by comparing counts.

## Why automatic sets apply

Write \(k\) for the length of the canonical base-\(p\) expansion of \(n>0\), and \(D_p(n)\) for the number of digits different from \(p-1\). Since \(n+1\ge p^{k-1}\), the digit product for row support gives
\[
 s_{p,1}(n)=\frac{\prod_{d\text{ digit of }n}(d+1)}{n+1}
       \le p(1-1/p)^{D_p(n)} .
\]
Use ordinary, not padded, expansions for this bound. For each fixed \(K\) the set \(D_p(n)\le K\) is \(p\)-automatic (a saturating counter on nonmaximal digits), and sparse (only \(O_{p,K}((\log X)^{K+1})\) words representing numbers up to \(X\)). Leading zero conventions do not affect regularity: start with canonical words and adjoin optional padding. By [Seda Albayrak and Jason Bell, Theorem 1.1](https://arxiv.org/abs/2304.09223), sparse automatic sets in multiplicatively independent bases have finite intersection. This is **not** an application of the elementary statement of Cobham's theorem to an intersection assumed automatic; no such assumption is available. Hence \(\max(D_3,D_5)\to\infty\). Along any sparse binary automatic set, both \(D_3,D_5\) separately tend to infinity by applying the same theorem twice. Fixed odd-part rows have binary language given by a fixed word followed by arbitrarily many zeros; boundedly many digit runs also give a sparse regular language.

**Why fixed powers also work.** Sample all \(p^k\) independent uniform \(k\)-digit strings for a column (including \(j>n\) only to upper-bound a count). Each of the \(D=D_p(n)\) nonmaximal row digits independently has probability at least \(1/p\) of being exceeded by its column digit. Each such raw mismatch forces an outgoing borrow when subtracting a *legal* \(j\) from \(n\), even if there is already an incoming borrow. By Kummer, \(v_p(\binom nj)\) counts these outgoing borrows. Coupling with \(D\) independent Bernoulli\((1/p)\) indicators therefore gives
\[
 s_{p,a}(n)\le p\sum_{r=0}^{\min(a-1,D)} {D\choose r}
            (1/p)^r(1-1/p)^{D-r}.
\]
For fixed \(a\) the right side tends to zero with \(D\), proving the statements above. No assumption of statistical independence between the two different bases is made.

**Effective rate when there is a digit-change bound.** A second, quantitative route uses the classical digit-change result of Stewart and Bugeaud–Cipu–Mignotte, stated precisely in [Allen–Chow–Yu, Theorem 1.13](https://doi.org/10.1007/s00029-022-00814-x). For multiplicatively independent bases \(r,s\) their total number of equal-base adjacent digit *changes* is at least
\[
 L_{r,s}(n)=\frac{\log\log n}{\log\log\log n+C_{r,s}}-1
\]
for sufficiently large \(n\), with effective constant. Each change has at least one endpoint different from the maximal digit, so the number of changes for base \(p\) is at most \(2D_p(n)+2\) (the harmless \(+2\) permits endpoint conventions). Thus
\[
 \min(s_{3,1},s_{5,1})\le 5(4/5)^{(L_{3,5}(n)-4)/4}.
\]
On rows with at most \(K\) binary changes one has \(D_p(n)\ge (L_{2,p}(n)-K-2)/2\) in each named base, up to a fixed endpoint adjustment if \(K\) itself omits endpoints. The general sparse-automatic qualitative result covers sparse languages with unbounded binary changes too, e.g. prefixes of a fixed periodic word; bounded changes are not necessary. The effective **cardinality** bound in Albayrak–Bell alone would not give an upper bound for the *largest* exception; do not confuse the two arguments.

## Exact consequence and sharp limitation for the cubic index

Restrict to \(n\bmod9<3,\ n\bmod5<3\), so the same two fixed primes already divide the actual third column. For \(4\le j\le n/2\) the share of columns certified by **at least one** of them tends to **one along every such row**. For each single color the survival fraction in this legal half-row differs by \(O(1/n)\) from the full-row fraction by complement symmetry and deletion of \(0,1,2,3\).

For **both** colors on the same legitimate column, the sharp lower limiting share (liminf over all growing doubly active rows) is instead **\(2/5\)**. Indeed nonzero ternary positions must have \(j\bmod9\le n\bmod9\le2\); nonzero quinary positions must have \(j\bmod5\le n\bmod5\le2\). Thus their survival shares are at most \(1/3+O(1/n)\) and \(3/5+O(1/n)\). The smaller survival tends to zero by the theorem; the union of the two survival sets has limsup at most \(3/5\). This proves the lower bound on simultaneous certification.

It is attained in the limit by \(n=5^{6t+1}-3,\ t\ge1\), doubly active since \(5^6\equiv1\bmod9\). All quinary digits except the units digit are 4 and the units digit is 2, so the quinary survival share tends to \(3/5\). The ternary survival then tends to zero. Conversely \(n=3^{4t+3}-7\) is also doubly active, but its ternary survival tends to \(1/3\) (exactly one digit 0, the rest 2), so a fixed choice of color cannot always supply the density-one conclusion. On doubly active sparse binary rows the **intersection** share tends to one. In particular on fixed \(n=2^hu\) with \(45\mid u\) the density-one conclusion holds along **all** exponents and both colors, sharpening the [averaged two-color law](third-index-fixed-row-mixture.md).

**What this does not do.** An \(o(n)\) exceptional set of columns can still contain a counterexample. This article proves neither that some globally unresolved index is settled nor that all columns are covered. The two sharpness families are not claimed to satisfy the public cubic counterexample constraints. The sparse-binary hypothesis is not implied merely by \(3u^3<2^h\), which allows increasing odd parts with many binary changes.

## Evidence and attribution

[Lean finite core](SparsePascalSurvival.lean): whole-row product for the actual coefficients at 3 and 5, denominator-free exponential bound, exact mass formula for both extremal digit patterns; depends on [FixedRowMixture.lean](FixedRowMixture.lean). Standard Lean axioms only. The sparse-automatic intersection theorem and effective digit-change theorem are used as **published mathematics**; their proofs and the limiting argument have not been formalized in this repository. [Python finite checks](verify/sparse-pascal-survival.py) compare 2,000 exact full-row fixed-power bounds and print bounded extrema; no search is a substitute for the uniform proof.

This is an application of existing theorems, not a new Cobham theorem, digit-change bound, or Lucas/Kummer identity. Fine's full-row formula and Kummer's interpretation are discussed in [Rowland's paper](https://ericrowland.github.io/papers/The_number_of_nonzero_binomial_coefficients_modulo_p%5Ealpha.pdf). Distinguish [Jelinek's 2026 preprint](https://arxiv.org/abs/2608.08098), on a *total triangular count* for coprimality to six. [Kangda Shen's Dec 29 version 2 metadata](https://api.datacite.org/dois/10.5281/zenodo.25748572) also concerns two-dimensional windows and states that its Lean supplement has six explicit literature hypotheses; we did not replay it. Neither a bound for a total nor a square-window exponent is automatically a bound of this form on each single row. No claim of priority for the pointwise consequence is made.
