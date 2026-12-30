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
