# The counting inequality in Price's short-domain result

This is an independent formalization of an elementary combinatorial ingredient, not a new common-prime proof. It uses no previous Windmill research module and no prime-divisor computation.

Source: [public account of Liam Price's 2026-07-18 result](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_07_18_price), checked 2026-12-31. The entry relays the curator's proof for the short domain. Its pure counting step asserts the strict comparison

\[
\binom ji^2<\binom n i
\quad (1\le i<j\le \lfloor n/2\rfloor,\quad 2j\le3i).
\]

This inequality alone is neither the original problem nor a proof of it. Its mathematical content is the increase in available selections when two sets of size j are combined into one set of size at least 2j.

## Verification of the purely combinatorial step

Put k=j−i. When 0<k<j, Vandermonde gives
\[
\binom{2j}{2k}=\sum_{r+s=2k}\binom jr\binom js>\binom jk^2.
\]
The term r=s=k is present, and the separate term r=k−1,s=k+1 is strictly positive. This is why the inequality is strict, not merely weak.

Because 2k≤i≤j, the increasing half-row in Pascal's triangle gives
\[
\binom{2j}{2k}\le\binom{2j}{i}\le\binom ni.
\]
Using symmetry \(\binom jk=\binom ji\) proves the displayed counting comparison. No arithmetic condition on factors is involved in this proof.

The Lean file [ShortDomainInequality.lean](ShortDomainInequality.lean) includes the two elementary inequalities and their combination as `WindmillCounting.counting_short`. It also records the precise equality boundary of the diagonal comparison (k=0 or n≤k) and validates necessity of the shortness and half-row hypotheses by two fixed numerical counting examples. A non-vacuous example lies at the closed short-domain endpoint (n,i,j)=(6,2,3).

## Provenance and limitations

The combinatorial argument was already public, and the complete short-domain existence result was already attributed to Price; no originality is claimed for either. This replay only establishes the displayed counting ingredient. The remaining number-theoretic input to the published argument is not proven or assumed here. We have not obtained the full write-up for Price's separate central-domain result, and do not claim to have verified it.

The module was compiled with Lean 4.33.1 and Mathlib commit 0df444a360eaa60ab8c11dca51a86af692955474, in the isolated library environment described in [the literature record](README.md). All eight `#print axioms` outputs are in [the log](ShortDomainInequality.log) and use only the standard axioms or a subset. From the repository root with its pinned Mathlib dependencies:

```sh
lake env lean research/tasks/B699-Binomial/runs/20261231-literature/ShortDomainInequality.lean
```
