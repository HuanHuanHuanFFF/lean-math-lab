# A strictly local test ruling out most quartic rows

For $4<j\le n/2$, suppose no prime $p\ge5$ dividing $n-1$ divides $j$. If the pair fails the original existence statement, then necessarily $n\equiv9$ or $28\pmod{36}$.

This condition needs no restriction on the prime divisors of the column at unrelated row positions. In particular, it holds if every prime above three dividing $j$ also divides $n$, with no condition at all on the exponents or support of two and three.

## Proof

As before, call $x$ safe if $4\nmid x$ and $9\nmid x$. The zero row cannot be safe in a bad pair, by the fixed-denominator argument. Suppose the first positive shift $n-1$ is safe. Put $g=(n-1,6)$ and $u=(n-1)/g$. The first-shift criterion gives $n-1\mid6j(j-1)$. Here $u$ is coprime to six and, by hypothesis, coprime to $j$; hence $u\mid j-1$, or $n-1\mid g(j-1)$.

The original size restriction $j\le n/2$ forces $g>2$, so $g=3$ or $6$ and $n\equiv1\pmod3$. Since the zero row is not safe, $4\mid n$. Therefore $n-1$ is odd, and $g=3$. The divisibility and size restriction now force
$$n-1=3(j-1),\qquad n+2=3j.$$
But $n-2$ is safe (it is twice an odd number and is not divisible by three). For a prime-power component above three of that shift, the row relation gives $3(j-r)-(n-2)=4-3r$ for the possible labels $r=0,1,2$. Their absolute values are 4, 1, 2. The tame-row lemma thus implies $n-2\mid6\cdot8=48$. The previously certified finite base up to $n=100$ excludes all such rows. Contradiction.

So both $n$ and $n-1$ are not safe. Since the forbidden small-prime powers are 4 and 9 and these adjacent integers are coprime, the only row residues modulo 36 are 9 and 28. This argument removes the earlier global support restriction for the row classification and uses the exact positions of the first two numerator shifts.

The proof is formalized in [LocalQuartic.lean](lean/LocalQuartic.lean), theorem quartic_local_first_support and its corollary quartic_support_above_three. Both compile with only the standard three axioms. Fresh replay: verify/replay-local-quartic.sh into an explicit new output directory. The results are purely nonconstructive existence implications for the original binomial coefficient problem.

## Large common gcd and all three positive shifts

The local condition can be exploited further. Suppose no prime above three divides both $j$ and any of $n-1,n-2,n-3$. With $m=\gcd(n,j)$, assume $m^2\ge j$. A bad quartic pair then must obey one of
$$
(n\bmod36,j\bmod12)\in\{(9,0),(28,2),(28,4),(28,6)\}.
$$
Thus every other row-column residue pair is excluded, including **all odd columns** in this family. This uses a strictly weaker condition than requiring every prime of $j$ to occur in $n$, or even requiring every prime of $j$ above three to occur in $n$.

Here is an infinite family illustrating the distinction: $j=175$, $n=25(7t+1)$ for $t\ge2$. The column is odd, $m=25$, so $m^2\ge j$. Its primes are five and seven, and neither can divide any of the three positive shifts (the row is zero mod five and four mod seven). However seven does **not** divide the row, so the earlier support-containment condition fails.

### Proof

Write $n=bm$, $j=am$, $(a,b)=1$. The condition on $m$ is $m\ge a$. A bad pair has $a>1$, from the divisor-column theorem, and $b\ge2a$. By the zero-row smooth-part lemma every prime dividing $b$ is two or three. The first-shift theorem above restricts the row to 9 or 28 mod 36. The second and third shifts are both safe.

Local exclusion of common rough primes permits cancellation of the zero-label factor $a$ from these two shifts, whether or not $a$ divides any power of $n$. Exactly as in the shared-support proof, $kS=GW$ with $S=(n-2)(n-3)$, $W=(b-a)(2b-3a)(j-1)$ and $G=6$ or $2$. The estimate $mk<2aG$, together with $m\ge a$, gives $k<2G$.

- **Class 9:** $b$ is an odd power of three, hence $9\mid b$, and $3\nmid a$. Regardless of parity of $a$, one of $b-a$ and $2b-3a$ is even, and the latter is divisible by three. Thus $6\mid W$ and $6\mid k$. Consequently $k=6$ and $S=W$. Since $S\equiv2\pmod4$, an odd $a$ or $a\equiv2\pmod4$ would make $W$ divisible by four, impossible. So $4\mid a$, hence $4\mid j$. Also $S\equiv6\pmod9$ and $(b-a)(2b-3a)\equiv3\pmod9$, which forces $j\equiv0\pmod3$. Therefore $j\equiv0\pmod{12}$.
- **Class 28:** $b$ is a power of two, $a$ odd, and $a>1$ forces $8\mid b$. Thus $n\equiv16\pmod{24}$ and $7k\equiv W\pmod{12}$. Modulo four $W\equiv3(j-1)$, giving $k\equiv j-1\pmod4$. Modulo three, $bm\equiv1$; the relation between $a,b,m$ gives $W\equiv0$ when $j\equiv1$, and $W\equiv1$ otherwise, including when $j$ is divisible by three. Combining with $1\le k<4$ leaves exactly $(j\bmod12,k)=(2,1),(4,3),(6,1)$.

[LocalLargeGcd.lean](lean/LocalLargeGcd.lean) proves the complete shape and the sufficient existence conditions, without imposing the support of two or three or demanding a particular witness. Final theorem names: quartic_local_large_gcd_shape, quartic_local_large_gcd_good, quartic_local_odd_large_gcd, quartic_rough_support_odd_large_gcd. All compile with only propext, Classical.choice, and Quot.sound. The exact modulo tables are checked in the kernel. Replay using verify/replay-local-large-gcd.sh in the pinned environment.
