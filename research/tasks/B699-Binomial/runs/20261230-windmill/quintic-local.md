# The first-shift obstruction also works at index five

**2026-12-30; Lean verified.** For $5<j\le n/2$, assume no prime $p\ge5$ divides both $j$ and $n-1$. If the pair is bad at index five, then
$$n\equiv9\quad\hbox{or}\quad64\pmod{72}.$$
In particular, no assumptions on the column's other primes or its prime exponents are needed, and no bound on the original row or column is imposed. This is a local hypothesis, in contrast to the global row-position confinement discussed in [Plasma AI's remaining-indices guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining). No claim of originality priority.

## Proof

For this index, call $x$ safe when its 2,3-part divides 12, equivalently $(x,72)=(x,12)$. The previously verified fixed-slope theorem already excludes a safe zero row ("$n\mid60j$" case; the zero-row necessary condition is known externally).

Suppose the first positive shift $n-1$ is safe; set $g=(n-1,12)$ and $u=(n-1)/g$. The exact first-shift divisibility is $n-1\mid60j(j-1)$. The factor $u$ is coprime to twelve and by the local hypothesis also to $j$. Therefore $u\mid5(j-1)$, or $n-1\mid5g(j-1)$.

There is a positive integer $k$ with
$$5g(j-1)=k(n-1),\qquad 2k<5g.$$
The strict inequality follows by comparing $2(j-1)<n-1$. For each row class $r=n\bmod72$, the first-shift small part $g$ is fixed; there are only 14 row classes for which the zero row is unsafe and the first shift safe, and the inequality permits exactly 49 pairs $(r,k)$.

For each pair select $t=2$ if that shift is safe, otherwise $t=3$. The 49 cases all have a safe selected shift. Apply the existing affine row lemma with coefficients $k,5g$. The label $s\in\{0,\dots,t\}$ gives a fixed absolute difference
$$|5g(j-s)-k(n-t)|=|5g(1-s)+k(t-1)|.$$
Hence
$$n-t\ \mid\ C_{r,k}:=60\prod_{s=0}^t |5g(1-s)+k(t-1)|.$$
The constant is positive in every case, and its largest value is 172,260. Thus one needs only the bounded arithmetic in each fixed residue class, with $j=1+k(n-1)/(5g)$ an integer satisfying the original half-row and strict index inequalities.

An independent standard-library certificate [quintic_local.py](verify/quintic_local.py) checks the 49 affine cases, with only two surviving original pairs: $(n,j)=(16,7),(16,8)$. The fixed prime 13 divides both coefficients in each. The Lean proof separately checks all multiplier intervals, the affine identities and their divisibility, and the two direct cases. No arbitrary prime-factor discovery procedure is involved.

Therefore the first positive shift also cannot be safe. Adjacent integers cannot have the same prime as a cause of unsafety; one contains a multiple of 8 and the other of 9. Their two possible CRT classes are exactly 9 and 64 modulo 72.

## Formalization and replay

[LocalQuintic.lean](lean/LocalQuintic.lean) contains theorems quintic_local_first_obstruction and quintic_local_row. Both compile with only propext, Classical.choice and Quot.sound. In the pinned environment, from the repository root:

    python3 research/tasks/B699-Binomial/runs/20261230-windmill/verify/quintic_local.py
    bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-local-quintic.sh /tmp/windmill-quintic-local

The replay generates the already-certified fixed-slope modules before checking this result. These restricted row classes are not a proof that every quintic pair is good.
