# All quartic columns dividing the square of their row

**Lean-verified theorem, paper proof and independent exact residue check, 2026-12-30.** If $4<j\le n/2$ and $j\mid n^2$, some prime $p\ge4$ divides both $\binom n4$ and $\binom nj$. This strictly extends the divisor-column hypothesis: for example $n=d(3d+1)$, $j=d^2$ is admissible, divides $n^2$, but does not divide $n$ for every $d\ge3$. There is no row, ratio, or prime-power search cutoff in this proof. This does not settle the unrestricted quartic index. No claim of priority.

## Reduction

Assume a bad pair, and write $n=bm,j=am$, with $(a,b)=1$. Then $am\mid b^2m^2$ implies $a\mid m$. Thus $m=ca$, $j=ca^2$, and $n=cab$, with $c\ge1$, $b\ge2a>0$. Every prime dividing $j$ divides $n$. The [preceding quartic proof](quartic-height.md) already excludes $n\le100$, and every safe $n$ (where safe means $4\nmid n$ and $9\nmid n$).

At a positive safe shift $w\le3$, each prime-power component of $n-w$ above three gives a label $r=j\bmod q\le w$. Here **$r=0$ is impossible**: the prime would divide $j$, hence $n$, and hence $w\le3$. Consequently the shared factor $a$ for zero labels, paid in the unrestricted argument, disappears. As before $br\equiv aw\bmod q$. If $n-1,n-2$ are safe, their coprime rough parts both divide $(b-a)(j-1)$; hence
$$
 (n-1)(n-2)\le6(b-a)(j-1)\le6bj=6an.
$$
Here $G=\gcd(n-1,6)\gcd(n-2,6)\le6$: the two are consecutive. Since $6n^2\le7(n-3)^2$ for $n>100$, this gives $n\le7a$. But $n=cab\ge2a^2$, implying $a\le3$ and $n\le21$, impossible. If instead $\gcd(n-1,6)=1$, every component at shift one has label one, hence $n-1\mid j-1$, also impossible.

Among the 36 row classes, only $n\equiv9$ or $28\bmod36$ survive these alternatives. Now $n-2,n-3$ are safe and the product $G$ of their small parts is respectively $6$ or $2$. At residue 9, additionally $3\mid b$ and $3\nmid a$: from the zero-shift lemma $b$ has no prime divisor above three, while $b\ge2$ and $n$ is odd.

## The small quotient and its rigidity

For $S=(n-2)(n-3)$ and $W=(b-a)(2b-3a)(j-1)$, the two safe rows give $S\mid GW$. In fact the nonzero labels $r=1$ cost $j-1$, the endpoints $r=w$ cost $b-a$, and the only remaining cell $(w,r)=(3,2)$ costs $2b-3a$. The parts above three in the two consecutive shifts are coprime. Thus $kS=GW$ for a positive integer $k$.

In these quadratic coordinates, the decisive inequality is **$ck<2G$**. Indeed
$$
 (b-a)(2b-3a)+3ab\le2b^2
$$
because the difference is $a(2b-3a)\ge0$. Multiplying by $cj$ shows $cW+3nj\le2n^2$. Since $j\ge5$, this is strictly below $2S+3nj$, giving $cW<2S$. The quotient is bounded independently of every input.

Put $r_0=n\bmod36$. Enumerating $a,b\bmod36$ and $1\le c,k$ with $ck<2G$, subject to the row class, the residue-9 restriction above, and the exact equation $kS=GW$ reduced modulo 36, gives:

| $r_0$ | $G$ | all remaining $(c,k)$ |
|---:|---:|:---|
|9|6|(1,6)|
|28|2|(2,1)|

In both cases $ck=G$, so $S=cW$. Direct expansion gives
$$
 S-cW=-(j-2)\,[c(b^2-5ab+3a^2)+3].
$$
Since $j>4$, the bracket vanishes. For $c=2$ this is impossible modulo two. For $c=1$ at residue 9, $3\nmid a$ and $9\mid ab$ imply $9\mid b$; the bracket modulo nine would give $a^2\equiv-1\bmod3$, impossible. Equivalently, imposing the bracket identity modulo 36 in the preceding table leaves **no rows**.

Pure Python, standard library: [quartic_squares.py](verify/quartic_squares.py). The table is over residues of the *reduced* variables and a rigorously bounded integer quotient, not a search over a finite prefix of the claimed unbounded family. The existing Lean results used for the initial finite base, the safe-row criterion, and the two-row divisibility are in [FourBase](lean/FourBase.lean) and [FourCell](lean/FourCell.lean).


## Formal certificate

The complete statement is theorem `Windmill699.quartic_of_column_dvd_square` in [SquareClose.lean](lean/SquareClose.lean). Its hypotheses are exactly `4 < j`, `j ≤ n / 2`, and `j ∣ n^2`; `Good n 4 j` is the original existential simultaneous divisibility predicate. It is proved by a contradiction of a hypothetical bad pair, not by providing an algorithm for discovering prime factors.

The exact row reduction is in [SquareRows.lean](lean/SquareRows.lean), the bounded quotient and the expansion identity in [SquareQuot.lean](lean/SquareQuot.lean). Every finite residue obligation, including the exceptional branches, is checked by Lean's kernel. Under the repository's pinned Lean 4.33.1 and Mathlib revision, the theorem compiled with axiom report `[propext, Classical.choice, Quot.sound]`.

From the repository root, replay into a **new** output directory (the pinned toolchain and dependencies must already be available):

```sh
python3 research/tasks/B699-Binomial/runs/20261230-windmill/verify/quartic_squares.py
bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-square.sh /tmp/windmill-square-replay
```
