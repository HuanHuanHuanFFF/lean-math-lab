# Exact quotient residues and scale restrictions for supported quartic columns

The [shared-support argument](quartic-support.md) leaves two row classes for a hypothetical counterexample at index four, under the hypothesis that every prime dividing the column $j$ also divides the row $n$. Keep the reduced coordinates $n=bm$, $j=am$, $(a,b)=1$, and
$$S=(n-2)(n-3),\quad W=(b-a)(2b-3a)(j-1).$$
The precise two-row divisibility is $kS=GW$ for a positive integer $k$, and the strict estimate is $mk<2aG$.

## Row class 28: the quotient modulo twelve

Here $G=2$ and $b$ is a power of two. In a bad pair $a>1$ (the divisor-column theorem already excludes $a=1$); since $b\ge2a$ and $(a,b)=1$, $8\mid b$. Since $n\equiv28\pmod{36}$, $n\equiv1\pmod3$ and $3\nmid j$. Consequently $n\equiv16\pmod{24}$, $S\equiv14\pmod{24}$ and
$$k\equiv j-1\pmod{12}.$$

For the last congruence, $P=(b-a)(2b-3a)$ satisfies $P\equiv3\pmod4$ because $4\mid b$ and $a$ is odd. Hence $W\equiv3(j-1)\pmod4$. Modulo three $m\equiv b$, both are nonzero, and $j\ne0$. If $j\equiv1$, $W=0$ modulo three. If $j\equiv2$, then $a\equiv-b$, so $P\equiv1$ and $W\equiv1$ modulo three. Together $W\equiv7(j-1)\pmod{12}$. The equality $kS=2W$ gives $7k\equiv W\pmod{12}$, proving the claim.

Thus the smallest possible positive quotient gives the following necessary scale restrictions, with no upper cutoff on any original input.

| $j\bmod12$ | smallest possible $k$ | necessary inequality |
|---:|---:|---|
|1|12|$3m<a$|
|2|1|$m<4a$|
|4|3|$3m<4a$|
|5|4|$m<a$|
|7|6|$3m<2a$|
|8|7|$7m<4a$|
|10|9|$9m<4a$|
|11|10|$5m<2a$|

In particular, when $m\ge a$, the column residue is forced to be 2 or 4 modulo twelve, and in the latter branch $m<4a/3$.

## Row class 9: the quotient modulo thirty-six

Here $G=6$ and $b$ is a power of three. Again $a>1$; $a$ is odd and coprime to three, hence $a\ge5$, so $b\ge10$ and $27\mid b$. The row obeys $n\equiv81\pmod{108}$, giving $S\equiv6\pmod{108}$. Therefore $k\equiv W\pmod{18}$.

Modulo eighteen, $b\equiv9$ and $a$ is a unit with $a^2\equiv1\pmod6$. The expansion
$P=2b^2-5ab+3a^2$ gives $P\equiv12\pmod{18}$, so $k\equiv12(j-1)\pmod{18}$. Also $4\mid W$ (both $b-a$ and $j-1$ are even), while $S$ is exactly twice an odd integer. The exact equality $kS=6W$ thus gives $4\mid k$. Combining gives:

| $j\bmod3$ | minimum $k$ | necessary inequality |
|---:|---:|---|
|0|24|$2m<a$|
|1|36|$3m<a$|
|2|12|$m<a$|

These are necessary restrictions, not sufficient conditions for a counterexample.

## Formalization

[SupportTwelve.lean](lean/SupportTwelve.lean) contains the exact modulo-twelve quotient theorem and the row-28 bound; [SupportNine.lean](lean/SupportNine.lean) contains the row-9 bound. The finite normalized-variable residue check in the first uses modulo 24 and the second uses modulo 18. Their top-level theorem axiom audits report only propext, Classical.choice, and Quot.sound in Lean 4.33.1. Replay in a fresh output directory using verify/replay-support-floors.sh at the repository root; see the existing replay scripts. No assumptions about a bound on the first failed row, and no factor-discovery algorithm are used.
