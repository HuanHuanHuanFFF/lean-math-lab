# The exact fault spectrum of normalized matching on Boolean levels

**2027-01-01.** On the two middle levels of an odd Boolean lattice, the earliest normalized-matching failure is a damaged singleton. How many deleted sets does it take to conceal a genuine global failure from *every* singleton test? The answer is generally **three times the middle index**, rather than the index plus one. We give an exact restricted-witness-size theorem for arbitrary pairs of levels and a construction attaining the first nonlocal failure. This is about the **inclusion graph after upper-level deletions**; deleted upper sets do not delete lower sets. It does not establish any divisibility claim about binomial coefficients or solve a new index of Erdős #699.

## All pairs of ranks: only the carries matter

Fix $1\le k<\ell<N$. Let $A=\binom Nk$, $B=\binom N\ell$. Delete $t$ of the upper sets, $0\le t<B$. Write $s$ for the size of a lower family, $w'$ for its surviving upper shadow. The normalized inequality is $Aw'\ge (B-t)s$. For each lower cutoff $1\le u<A$, consider all proper families $u\le s<A$ (the whole level gives equality identically). Write $r=N-k$, $p=N-\ell$, $g=r-p$, and $W(s)$ for the **minimum** intact shadow size of an $s$-set family.

**Theorem.** There is a sharp rational threshold $T(u)$: all these families in all $t$-deletions satisfy the weak inequality exactly when $t\le T(u)$, and all satisfy the strict inequality exactly when $t<T(u)$. Define $F(s)=(AW(s)-Bs)/(A-s)$. In the canonical binomial expansion
$$u=\sum_{j=q}^{r}\binom{a_j}j,\qquad a_r>\cdots>a_q\ge q,$$
form the carry sizes
$$D_j=\sum_{i>j}\binom{a_i}i+\binom{a_j+1}j.$$
Then
$$T(u)=\min\{F(s):s\in\{u,D_q,\ldots,D_r\},\;s<A\}.$$
At **most $r+1$ sizes** need evaluation, not all $A-u$. The shadow $W(s)$ from the corresponding expansion of $s$ equals $\sum_j\binom{a_j}{j-g}$ (negative lower index gives zero). Distinct displayed carry sizes may coincide; no assertion that all minimizing families or even all minimizing sizes are listed.

**Proof.** For fixed $s$, the least surviving shadow is $\max(W(s)-t,0)$: delete into the shadow of an attaining family first. Since $s>0,t<B$, testing the normalized inequality is equivalent to $A(W(s)-t)\ge (B-t)s$, even if $t>W(s)$. The strict case is identical. It remains to minimize $F$ efficiently. By complementation and the iterated Kruskal–Katona theorem, $W$ is the lower $p$-shadow size of the initial colex segment in rank $r$.

For detail on the block argument, first work locally at rank $h$ with target rank $b=h-g$. Consider colex sizes from $\binom vh$ to $\binom{v+1}h$, with $v\ge h\ge1$. At the left endpoint all $h$-sets on $[v]$ are present. The rest are $z$ initial $(h-1)$-sets of $[v]$ with a common new largest element added. For $b\ge1$ the new $b$-faces containing this element are precisely the $(b-1)$-shadow of the $z$ sets. Double-counting inclusions in the complete $(h-1)$- to $(b-1)$-levels gives at least $z\binom v{b-1}/\binom v{h-1}$ new faces. Thus the shadow graph is at least the straight chord of the two complete-block endpoints. At $b=0$ the nonempty block already has the empty face, so its chord is constant; at $b<0$ its contribution is zero. As $v$ increases the chord slopes $\binom v{b-1}/\binom v{h-1}$ do not increase (quotient of successive slopes $(v+2-h)/(v+2-b)\le1$). Hence any run of consecutive complete blocks lies above the single chord joining the run's endpoints.

Fixing a prefix of larger colex digits translates this argument in the horizontal and vertical directions. This follows by splitting off the largest element successively: a completed block supplies all $b$-faces without that element on the block ground; the new lower faces are exactly the tail shadow with the element added. This splitting also gives the stated numeric formula for $W(s)$, including the $b=0$ last contribution. From $u$ to $D_q$ there is one complete $q$-block. From $D_j$ to $D_{j+1}$ one keeps the prefix through rank $j+1$ fixed and runs through complete rank-$j$ blocks from ground size $a_j+1$ to $a_{j+1}$. This is Pascal's identity at the endpoint; the interval can have length zero. From $D_r$ to $A$ run through complete rank-$r$ blocks. On each of these intervals $W$ lies above the endpoint chord. For a proposed lower bound $L$ on $F$, the inequality $AW(s)-Bs-L(A-s)\ge0$ consequently follows from the endpoints. At $s=A$, $W(A)=B$ and the expression equals zero for every $L$; one never divides by $A-s=0$. The smallest eligible endpoint score gives the claimed exact minimum. ∎

Kruskal–Katona, local LYM and colex expansion are classical, not claimed here. See [Keevash, *Shadows and intersections: stability and new proofs*](https://arxiv.org/abs/0806.2023); a [pinned Mathlib source](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/Combinatorics/SetFamily/KruskalKatona.lean) gives the iterated initial-segment extremality theorem. We use the complete-block chord reduction to answer the fault question; no priority claim for this deduction.

## Central adjacent ranks: non-singletons survive twice the original budget

Take $N=2j+1,k=j-1,\ell=j$, $j\ge3$, and $r=j+2$. Every singleton has degree $r$ and $B/A=r/j$. [Previously](boolean-shadow-faults.md) strict matching survived every $t\le j$ and could already fail at $t=j+1$. Now exclude singletons. At every $2\le s<A$ strict matching survives any $2j$ faults, while some pair fails even weak matching at $t=2j+1$.

Indeed $W(s)=sr-\binom s2$ for $1\le s\le r+1$: the first $s$ distinct $r$-sets on $r+1$ points each miss a different element. Two such sets share one $(r-1)$-face and no three share one. For $1\le u\le r+1$ the only candidate sizes needed are $u$ and $r+1$: for $u<r+1$, all digits are successive diagonal ones, so $D_h=(r-h)+\binom{h+1}h=r+1$ for every digit. Equivalently $W$ is concave on the first block. From $r+1$ to $A$ the graph lies above the chord through this run of complete rank-$r$ blocks, including when $u=r+1$. Thus $T(2)=F(2)$ and $2j<F(2)<2j+1$. For the comparison with $F(r+1)$: for $j\ge5$ one has $F(r+1)>3j$, since even $\binom{r+1}2-(r+1)r/j>3j$ follows from $j^3-3j^2-4j-12>0$. At $j=3,4$ evaluate the two endpoints directly. The numerators of $F(2)-2j$ and $(2j+1)-F(2)$ over $A-2$ are $A(1-4/j)+4j$ and $4A/j-4j-2$, respectively; use $A\ge\binom{2j+1}{2}$ and check $j=3$ separately for the first. A colex pair with as many of its upper neighbors as possible deleted attains the failure. This last example is not required to pass singleton tests.

## First failure invisible to every singleton

Suppose every singleton passes its normalized test in the damaged graph. The **least $t$** for which weak normalized matching can nevertheless fail is:
| $j$ | 3 | 4 | 5 | $\ge6$ |
|---|---:|---:|---:|---:|
| least deletions | 8 | 11 | 14 | $3j$ |
| size of a failing family in the construction | 6 | 3 | 3 | 3 |

In fact the examples have **strict** margin at every singleton.

**Lower bound.** Write $\lambda=(B-t)/A$. Throughout $t\le3j$ we have $\lambda>1$, since $B-A=2A/j>3j$. So if singleton tests hold, each retains at least two upper neighbors. Distinct $(j-1)$-sets have at most one common $j$-neighbor, hence every pair retains at least three, sufficient when $\lambda\le3/2$. This applies at every $j\ge4$, and at $j=3$ from $t=4$ onwards; at smaller $t$ the unrestricted bound already applies.

For families of size at least three, $T(3)=\min(F(3),F(r+1))$. The first three values for $j=3,4,5$ are $7,\;98/9,\;1518/109$. At $j\ge6$ the minimum is $F(3)$ with $3j-1<F(3)<3j$: over $A-3$ the difference from $3j-1$ has numerator $A(1-6/j)+3(3j-1)>0$; the difference from $3j$ has numerator $-6A/j+9j<0$. Together these cover all smaller $t$. For $j=3,t=7$, the guaranteed inequality for large families is only weak, not strict.

**Sharp examples.** At $j\ge4$ fix a $(j-2)$-set $C$ and three points $x,y,z$ outside. Take the three lower sets obtained by adding one of these points to $C$; their upper shadow has $3r-3=3j+3$ members. Keep its three pair unions and delete the rest, except that at $j=4,5$ also keep one private upper neighbor of the first member. All upper sets outside this shadow are untouched. The three lower sets each keep at least two neighbors. Any other lower set containing $C$ loses at most three; one not containing $C$ loses at most one (a missing core element, if unique, determines the only possible extension). The remaining degrees are strictly larger than $\lambda<2$. The retained shadow size is $3$ (respectively $4$); substituting the numbers above gives a strict violation for the three-set family.

At $j=3$ take all six two-sets containing a fixed point of $[7]$. Their fifteen three-set neighbors correspond to the edges of $K_6$ on the six other points. Retain a six-cycle and a chord, delete the other eight; all exterior upper sets are untouched. Each interior singleton retains at least two neighbors and outside pairs each lose at most one. The family retains seven, less than $6(35-8)/21$. Retaining a second chord instead gives equality at $t=7$. ∎

## Independent checks and evidence scope

The [Python checker](verify/boolean-fault-spectrum.py) evaluates the short carry list using exact fractions. It independently constructs the full explicit colex shadows and exhausts **36,593 cutoff thresholds** ($N\le12$), testing **110,384 candidate sizes**. A separate graph enumerator, not relying on compression, checked **134,564 actual lower families** wherever $N\le6$ and the lower level has size at most 16. The central arithmetic is checked through $j=63$ and the explicit damaged graphs, including every singleton, through $j=6$. Run from this directory:

    python3 verify/boolean-fault-spectrum.py --selftest --max-n 12
    python3 verify/boolean-fault-spectrum.py 13 5 6 3

### Lean evidence

The exact fixed-size extremum, including attainment after up to $t$ deletions and the family attaining every iterated shadow minimum, is now kernel-checked. [ColexBlocks.lean](ColexBlocks.lean) proves the complete-block split and chord for actual set families. [ColexDigits.lean](ColexDigits.lean) proves and attains the **numerical binomial-digit form of iterated Kruskal–Katona**. The pinned Mathlib source already establishes the initial-segment theorem; it lists the numeric cascade as a TODO. We are formalizing that classical result, not claiming a new mathematical theorem or priority. [FaultThreshold.lean](FaultThreshold.lean) realizes the worst allowed deletion set, and [ColexUnrank.lean](ColexUnrank.lean) supplies an executable proper-size unranking function and the general theorem `exact_faults`. These modules work natively with finite families of subsets, not an assumed list of extremal shadow sizes. Four small evaluation examples also reduce inside Lean. Replay the four modules in dependency order against Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`, Lean 4.33.1:

    bash verify/replay-colex-spectrum.sh /path/to/mathlib4

A clean replay of all four modules produced 14 named transitive axiom audits with only `propext`, `Classical.choice`, and `Quot.sound`, no warnings or extra axioms. The further carry-list reduction across *all* eligible sizes and the singleton-invisible central classification above have paper proofs, not yet full Lean certification. No new case of the original Erdős conjecture follows.