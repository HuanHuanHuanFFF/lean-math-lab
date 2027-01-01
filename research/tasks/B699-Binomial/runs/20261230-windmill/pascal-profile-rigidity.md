# Recovering Boolean coordinates from sparse Pascal profiles

**Question.** If two pieces of rank data look the same, is that enough to identify the *original* Boolean row and its ranks? For applications that require a single original triple, recovery from ratios must be distinguished from recovery from raw integers, and from establishing any arithmetical property of those integers. This note answers the first two questions for prescribed forward offsets. It does not prove any further case of Erdős #699. The identification proofs do not factor any input.

Write $B(n,k)=\binom nk$ for $0\le k\le n$. All entries below are positive. 

**Theorem 1 (two exact observations).** Fix $h\ge1$. The ordered pair $(B(n,k), B(n,k+h))$, $0\le k\le n-h$, uniquely determines $(n,k)$. Neither coordinate has to lie in the lower half.

**Theorem 2 (three proportional observations).** Fix *any* positive offsets $h,g$, not necessarily equal. The ordered triple $(B(n,k), B(n,k+h), B(n,k+h+g))$, taken up to a positive scalar, uniquely determines $(n,k)$. In particular any proportionality between two such triples has scalar one. Thus shifted Pascal profiles from different rows can meet a common positive scale at at most two common offsets. Positivity excludes the trivial coincidences from padding rows with zeros. Reflection changes the order of the observations and is not silently quotiented out.

**Why the hypotheses matter.** With just a ratio, $(5,10)$ in row 5 and $(165,330)$ in row 11 look identical. More generally for positive integers $a,b$ the consecutive ratio $a/b$ is shared at $k=bq-1,\ n=(a+b)q-1$ for every positive integer $q$ (no coprimality needed). Without prescribed offsets even the exact triple $(1,120,1)$ occurs in rows 10 and 16 at different ranks. Neither theorem says an arbitrary prescribed data set is realized.

## Proof of Theorem 2: a single linear sign change

The one-step growth at offset $t$ equals
$
s_{n,k}(t)=\frac{n+1}{k+t+1}-1.
$
Compare it to $s_{m,l}(t)$ with $m>n$. After multiplying by positive denominators, the sign of $s_{m,l}(t)-s_{n,k}(t)$ is the sign of
$
(m+1)(k+t+1)-(n+1)(l+t+1).
$
This is affine in $t$ with strictly positive slope $m-n$. Once a step for the larger row is no smaller, every later step is strictly larger. If growth over the first block of length $h$ ties (equality of the products of its positive steps), at least one step for the larger row is no smaller. All steps of the next block are then strictly larger, so growth cannot tie twice. Within a fixed row each step strictly decreases with the starting rank; a single nonempty block tie forces the starting ranks equal. Since entries are positive, common scaling is then one.

For $h=g=1$ the recovery is explicit: if $r=B(n,k+1)/B(n,k)$ and $s=B(n,k+2)/B(n,k+1)$, then $k+1=(s+1)/(r-s)$ and $n=(r+1)(k+1)-1$. Values obtained thus still need domain checks for an existence assertion.

## Proof of Theorem 1: ordered growth and reflection

First assume the starts of both records lie in their lower halves. If one start is zero, its value one forces the other lower-half start to be zero; at fixed $h>0$, $B(n,h)$ strictly increases for $n\ge h$. Otherwise, if two records agree at their starts and $m>n$, then $l<k$: increasing the row strictly increases any fixed positive in-range column, and the lower half increases strictly within a row. Now $s_{m,l}(t)>s_{n,k}(t)$ for *all* steps to the endpoint: the numerator $m+1$ is larger and the denominator $l+t+1$ is smaller. Multiplying shows the second exact entries cannot tie. If the rows are equal, strict increase in their lower halves identifies the starts.

For any nondecreasing observed pair, the start necessarily lies in the lower half because the upper half strictly decreases. For a decreasing pair reverse it and reflect both rows: the new starting ranks are $n-k-h$ and $m-l-h$, and the observations now increase. Reflection is invertible. This also covers equal endpoints, including $(1,1)$.

## Relation to earlier work and verification

Leroy F. Meyers already posed and solved the *consecutive* cases, [Crux Mathematicorum 10 (1984), Problem 857, pp. 304–306](https://cms.math.ca/wp-content/uploads/crux-pdfs/Crux_v10n09_Nov.pdf#page=33); his consecutive-triple formula is invariant under common scaling and his consecutive-pair proof includes uniqueness. The fixed-gap formulation here gives one comparison principle for arbitrary positive separations; no priority claim is made. Results on repeated *single* entries do not imply coincidence of two entries in a specified order and separation.

[PascalProfiles.lean](PascalProfiles.lean) proves both results directly for `Nat.choose`; no shape assumption about unverified inputs is used. The rational-scalar statement suffices even for real proportionality between positive integer triples, since the first pair fixes the scalar as a rational. Replayed with Lean 4.33.1 and Mathlib v4.33.1 (commit `0df444a360eaa60ab8c11dca51a86af692955474`):

```sh
lake env lean /absolute/path/to/PascalProfiles.lean
python3 verify_pascal_profiles.py 64
```

Six explicitly audited theorems used only `propext`, `Classical.choice`, `Quot.sound`. The independent equal-key census [verify_pascal_profiles.py](verify_pascal_profiles.py) used exact integer entries, not the sign-change proof. In rows zero through 64 it checked **45,760 raw pairs** and **720,720 triples up to scaling**, without collisions for fixed offsets. This is a regression check, not the infinite proof.
