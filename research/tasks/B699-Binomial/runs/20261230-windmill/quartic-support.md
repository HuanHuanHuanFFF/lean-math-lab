# The quartic index when the column's prime support is contained in the row

**2026-12-30; Lean-verified necessary conditions, not a complete solution of index four.** Assume $4<j\le n/2$ and every prime dividing $j$ divides $n$. In particular, this includes every $j\mid n^s$, with **arbitrary** nonnegative exponent $s$. Put
$$
m=\gcd(n,j),\qquad a=j/m,\qquad b=n/m.
$$
If no common prime at least four divides the two binomial coefficients, then one of the two following alternatives is necessary:

| row class | normalized denominator | common gcd |
| --- | --- | --- |
| $n\equiv9\pmod{36}$ | $b=3^v$, $v\ge1$ | $m<a$ |
| $n\equiv28\pmod{36}$ | $b=2^v$, $v\ge1$ | $m<4a$; if $j$ is odd, $m<a$ |

Here $b\ge2a>0$ by the original order condition. Thus all other row classes are excluded without bounding $n,j,s$, as are all such pairs with $m^2\ge4j$; in the odd-column case $m^2\ge j$ suffices. The Lean theorem states the equivalent prime-support restriction on $b>1$ (every prime divisor equals the indicated prime), rather than requiring a particular exponent witness. The results are purely existential and necessary conditions on the given triple, not algorithms for finding integer factors.

## Why the support condition matters

It removes the zero residue label at positive safe shifts, as in [the divisor-of-square proof](quartic-squares.md), without requiring $a\mid m$. Now every prime dividing $a$ must divide $m$: otherwise, by $n=bm$ it would divide $b$, contradicting coprimality.

If rows 1 and 2 are safe, the same two-row argument gives $n\le7a$. Since $b\ge2a$, $m\le3$. Also $a>1$ (because $j>4$). Choose a prime divisor $p$ of $a$; it must divide $m$.
- $m=1$ is impossible.
- If $m=2$, $p=2$, so $b$ is odd. Now $4\mid n-2$, contradicting the second safe row.
- If $m=3$, $p=3$, so $3\nmid b$. Thus $3\mid n$ but $9\nmid n$. If $n$ is odd the zero row is safe; if $n$ is even then $n-1$ is coprime to six. Both alternatives were already ruled out.

The first clean row condition needs only the support hypothesis: if $n-1$ is coprime to six, then $(n-1,j)=1$, and the first row criterion gives $n-1\mid j-1$, impossible. The original classification of 36 row classes therefore again leaves only residues 9 and 28.

The zero-row smooth-part lemma implies that every prime of $b$ belongs to $\{2,3\}$. In the first class $n$ is odd, leaving only three; in the second $n\equiv1\pmod3$, leaving only two.

## Bound on the common gcd

Let $W=(b-a)(2b-3a)(j-1)$, $S=(n-2)(n-3)$, and $G=6$ or $2$ in the two row classes. The two safe rows give $kS=GW$ for some positive integer $k$. Use
$$
(b-a)(2b-3a)+3ab\le2b^2
$$
to get $mW+3anj\le2an^2$. Since $j\ge5$, $mW<2aS$; consequently $mk<2aG$.

Moreover, $S\equiv G\pmod{36}$, so $k\equiv W\pmod{36/G}$. In class 9, $a,b$ are odd and $3\mid b$. Hence $6\mid W$ and $6\mid k$, giving $m<2a$. In class 28, positivity gives $m<4a$ immediately. If $m$ is odd, $a$ is odd (because $b$ is a positive power of two), so $j$ is odd. Then $W$ and $k$ are even, giving $m<2a$.

## Sharper odd-column bound and a fully unbounded sufficient condition

In the residue-9 branch, suppose $m\ge a$. The preceding quotient bound gives $k<12$, and divisibility by six gives $k=6$. This forces $S=W$. But $n\equiv1\pmod4$ gives $S\equiv2\pmod4$, whereas both $b-a$ and $j-1$ are even by support inclusion, giving $4\mid W$. Contradiction. Thus $m<a$, without any extra size hypothesis.

In the residue-28 branch, suppose $j$ is odd and $m\ge a$. Then $W$ and $k$ are even, while $k<4$, so $k=2$ and again $S=W$. This is impossible modulo three, independently of parity: since $bm=n\equiv1\pmod3$, both $b,m$ are units, and $m\equiv b\pmod3$. Therefore $(b-a)(2b-3a)(am-1)\equiv0$ or $1\pmod3$ (the three cases $a\equiv0,b,-b$ exhaust the possibilities). In contrast, $S\equiv2\pmod3$. Hence $m<a$ in this odd-column branch as well.

In particular:

> For every odd $j$ with prime support contained in that of $n$, $4<j\le n/2$ and $\gcd(n,j)^2\ge j$ imply the required common prime exists.

To exhibit a strict enlargement of the odd divisor-of-square subfamily, take $a=3^2,\ m=3\cdot5^2,\ b=2^v$ with $v\ge5$. Then $j=675,\ n=75\cdot2^v$, the support condition holds, $m^2\ge j$, but $j\nmid n^2$. This is an infinite family with unbounded row and no imposed quotient cutoff.

Finally, if $n\equiv28\pmod{36}$ and $j\equiv1\pmod3$, then $3\mid j-1$ forces $3\mid W$ and $3\mid k$, hence $3m<4a$. If $j$ is odd as well, $6\mid k$ and $3m<2a$.

## Lean

- [SupportedQuartic.lean](lean/SupportedQuartic.lean): `quartic_supported_row`, `quartic_of_column_dvd_power_off_classes`.
- [SupportShape.lean](lean/SupportShape.lean): `quartic_supported_shape` (the initial necessary-condition disjunction, with weaker bounds).

[SupportGapSharp.lean](lean/SupportGapSharp.lean) gives the improved shape and the full odd-column large-gcd theorem, with only a 27-cell kernel check for the modulo-three identity.

All five compile in the pinned environment, with axiom reports `[propext, Classical.choice, Quot.sound]`. The proof examines 36 fixed row residues, with no cutoff on the actual triple or on the exponent. A remaining failure within the necessary shape is not proved to exist. No external priority claim.

Replay the latter with the pinned toolchain from the repository root: `bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-support-sharp.sh /tmp/windmill-support-sharp-replay`.
