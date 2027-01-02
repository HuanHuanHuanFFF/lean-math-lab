# Sharp local rank gaps for two fixed Pascal colors / 两种固定颜色的尖锐局部秩间隙

**Status: proved for the two specified colors.** Ordered-rank upper theorem in Lean; applications, sharpness and Fourier exponent proved below, with six independent integer witnesses. No new complete index, unknown prime search, or universal resolution. Unless stated otherwise, “consecutive” below refers to the sorted ranks **within a selected source trace**, not neighboring integer column indices.

## An original-domain consequence

Take a legal third-index row, and either (source prime, target prime, first target cut)
$(p,w,M)=(3,5,5)$ or $(5,3,9)$. Assume the reference target is active, i.e. $r=n\bmod M\in\{0,1,2\}$. Fix **any one actual complete source borrowing trace** (including no source borrows); restrict to the legal columns $4\le j\le n/2$. Among every $3,7,15$ consecutive entries of this list, for $r=0,1,2$ respectively, at least one has
$$
v_w {n\choose j} \;\ge\; v_w {n\choose3}>0.
$$
This remains true on the *whole* trace, before conditioning on the legal interval. If fewer entries exist it is vacuous. Each run limit $2,6,14$ is attained, in each direction, on true cubic-envelope rows $n=U2^h,\ U\$ odd,$\ 3U^3<2^h$, even replacing “fails full retention” by the stronger “has no target prime at all.” This is a spacing result, not a claim that individual entries missed by both colors fail the original assertion.

**Why these colors.** A fixed source borrow path makes each digit of $j$ independently range over a contiguous interval; see [the exact digital rectangles](pascal-thin-traces.md), or just fix the incoming and outgoing borrow at each position in base $p$. In sorted order the resulting box has mixed-radix ranks; after its constant shift the steps mod $M$ are the units $p^e$. Its intersection with any numerical interval gives consecutive ranks in this order. If $j\bmod M>r$, the initial target borrow continues across every zero digit until the first nonzero digit of $n-r$. For $w=5$ this gives at least $v_5(n-r)$ borrows; for $w=3$, at least $v_3(n-r)-1$. These are exactly the reference depths (by the three consecutive factors in ${n\choose 3}$); see also [the existing retention lemma](ThirdDepthRetention.lean). Therefore failure entails membership in the mask $A=\{0,\ldots,r\}$.

## General digit-box interval lemma

In a cyclic group of size $m$, take any finite ordered digit box: coordinate $i$ takes $0,\ldots,\ell_i-1$ and contributes its value times a generator $u_i$. Allow a fixed translation. If a consecutive interval of these lexicographically ordered ranks has all its sums in a **proper** subset $A$ of cardinality $a$, its length is at most $G(a)=2^{a+1}-2$. For the initial or final ranks the separate bound is $P(a)=2^a-1$. All three bounds can be sharp already for binary coordinates. For a prefix, take $a$ unit-weight coordinates and mask $0,\ldots,a-1$; only the very last word is excluded. For an unrestricted interval take $a+1$ such coordinates and translate by $-1$: every word except the all-zero/all-one endpoints has value $0,\ldots,a-1$, provided $m>a$.

**Interval proof (formalized).** Peel off the lowest radix $\ell=d+1$ with step $u$. The starting residues of complete blocks fitting in $A$ form its erosion $E=\{x:x,x+u,\ldots,x+du\in A\}$. One-step erosion removes at least one point of every nonempty proper mask (otherwise it is closed under a cyclic generator and hence full). Thus $|E|\le\max(0,a-d)$. Split the interval into partial end-blocks and consecutive complete blocks; each partial has at most $d$ elements. If there are no complete blocks, the interval has at most two runs of length $a$ along the generator, and $2a\le G(a)$. If there are $q>0$ complete blocks, their upper-digit ranks stay inside $E$; by induction $q+2\le2^{|E|+1}$. Therefore
$$
N+2\le(d+1)(q+2)\le2^d 2^{|E|+1}\le 2^{a+1}.
$$
This handles an interval contained in a single block as well. For a prefix there is at most one partial tail, giving $N+1\le(d+1)(q+1)\le2^a$ if $q>0$; otherwise $N\le a$. Reverse the ordered box for a suffix. Translation moves the mask without changing its size.

**What attaining 14 forces.** More generally if $a\ge2$ and the maximum $G(a)$ occurs, the first nonconstant radix must be binary and one-step erosion must lose exactly one point: $2a<G(a)$, $d+1<2^d$ for $d\ge2$. Equality continues recursively on the eroded proper mask down to size one. Losing exactly one point means that the mask forms one consecutive arc along the corresponding unit. For $a=3$ and the actual $(M,A)=(5,[0,2])$ or $(9,[0,2])$, this forces the two lowest free positions to be binary and both steps to equal $\pm1\pmod M$ (check the length-two or length-three arcs). In the source-zero trace the two lowest nonzero row digits must thus equal 1, at even positions for source 3 and positions divisible by 3 for source 5 (positions count from zero). These are necessary, not sufficient.

## Sharpness on genuine rows, not just in an abstract box

Set $a=r+1$. Take $a+1$ distinct positive positions $e_i$ multiples of the order of $p\bmod M$ (4 or 6); take $f>e_{a+1}$ with $p^f=-1\bmod M$. Prescribe the low base-$p$ row as
$$
n\equiv 2p^f+\sum_i p^{e_i}\pmod {p^{f+1}} .
$$
The $2^{a+1}$ columns $j=p^f+\sum_i\epsilon_i p^{e_i}$, in increasing order, are consecutive in the complete zero-source trace: no other digit choices between its endpoints are allowed by the base-$p$ digits of $n$. Their residues are Hamming weights minus one. Choose $T=w^K$ greater than all these columns, $T>M$, and prescribe $n\equiv T-M+r\pmod T$. Between the initial target cut and position $K-1$ all row digits are $w-1$; above that cut the column is zero. (Below the first cut the units digit is $r$, with an additional zero digit when $M=9$.) Thus exactly the interior entries have **zero** target depth, whereas the endpoint depths are positive. This gives exact gaps $2,6,14$.

Both finite cylinders can occur on infinitely many cubic-envelope rows with a *single fixed odd* $U$ for each directional witness. In the first cylinder the source valuation is $e_1$, leading unit digit 1. In the target cylinder the valuation is zero with digit $r$ if $r>0$, or $v_w(M)$ with leading unit $-1\bmod w$ otherwise. Choose odd $U$ having these required valuations and first nonzero digits via the Chinese remainder theorem. For $h=4k$, $16^k$ runs over every principal residue modulo each of the needed powers of 3 and 5: $v_q(16^{q^j}-1)=1+j$ for $q=3,5$, by binomial expansion/induction. The two periods are coprime powers, so both cylinders recur for arbitrarily large $h$. Eventually $2j\le n$ and $3U^3<2^h$. No claim about primes besides 3 and 5 is needed.

[Independent Python replay](verify/pascal-rank-gap.py) checks all unit-direction choices at the necessary low levels (585 and 14,425 source shapes in the largest cases) and independently tests six explicit original rows by Legendre's three factorial sums, including every entry in the ordered zero-source packet. For $r=2$:
- $p=3,w=5$: $h=196,U=2191203596741606577$; 14 interior columns between $387420489$ and $431005293$, both endpoints positive.
- $p=5,w=3$: $h=400,U=566825439562671082630683746056011734375$; 14 interior columns between $7450580596923828125$ and $7510189056640640625$, both endpoints positive.

## Sharp sublinear discrepancy in any local rank window

Let $I$ contain $N\ge1$ consecutive ranks of any such complete source trace. Uniformly in row, trace, and interval,
$$
\left|\#\{j\in I:j\bmod M\in A\}-N|A|/M\right|
 \ll_{p,M} N^{\beta_M},\qquad
 \beta_M=\log_2(2\cos(\pi/M)).
$$
In particular, each such window has at least $N(1-(r+1)/M)-O(N^{\beta_M})$ columns retaining the entire reference target exponent. This is an *upper bound* on the actual failures; the centered two-sided discrepancy here concerns residues, not the unknown actual failure density on an arbitrary row.

For a complete aligned lower-digit packet of volume $V$, each nontrivial Fourier coefficient (unnormalized) is at most $V^{\beta_M}$. Indeed each radix factor $\left|\sum_{j=0}^{\ell-1}e^{2\pi i k u j/M}\right|\le\ell^{\beta_M}$. For $M=5$ the nontrivial widths 2 and 3 have maximum $2\cos(\pi/5)$. For $M=9$, width 2 has maximum $2\cos(\pi/9)$, width 3 at most $1+2\cos(2\pi/9)<2.6$, widths 4 and 5 at most $1/\sin(\pi/9)<3$; use $\beta_9>7/8,\ 3^{7/8}>2.6,\ 4^{7/8}>3$. These inequalities include the imprimitive nontrivial characters modulo 9. Any rank interval splits into at most $2(p-1)$ complete aligned packets **per depth** by taking maximal contained boxes; the full root packet is allowed. Ignoring width 1, packet volumes for increasing depths grow at least geometrically by 2 and no included one exceeds $N$. Sum these bounds and apply character orthogonality. One may take the crude constant $2(p-1)|A|/(1-2^{-\beta_M})$.

The exponent cannot be reduced even on original cubic-envelope rows with zero source depth. Repeat the low-box construction without the offset $p^f$, now using $F\to\infty$ free binary digits of weight 1 mod $M$, each at a positive position, with row low digits zero elsewhere through the highest prescribed position. Choose the same compatible $U$ for the successive cylinders $fix the least position$, leaving $h$ unbounded. The bottom $2^F$ columns have exact target absence iff their Hamming weight mod $M$ is in $A$. All but the initial zero column are legal if $h$ is large enough. For $F$ multiples of $2M$, the conjugate leading characters contribute
$$
\frac{2}{M}\sum_{j=0}^r\cos(2\pi j/M)\ (2\cos(\pi/M))^F .
$$
The coefficient equals $\tfrac{2}{M}\cos(\pi r/M)\sin((r+1)\pi/M)/\sin(\pi/M)>0$; all other nontrivial characters have strictly smaller exponential rate. Removing one column costs $O(1)$. Thus the exponent is sharp for positive excess failures over $(r+1)N/M$, not just for an abstract norm.

**Verification.** The clean pinned replay of this module and its import compiled 2 modules, 8 axiom audits (7 use all three standard Lean axioms, 1 a subset); no additional axioms.

**Evidence and prior art.** [Lean upper-bound proof](PascalRankGap.lean), [replay driver](verify/replay-jan02.py), [finite integer witnesses](verify/pascal-rank-gap.py). Root-of-unity filtering and digital exponential sum arguments are classical; compare [Drmota & Stoll, *Newman's phenomenon for generalized Thue–Morse sequences* (2008)](https://doi.org/10.1016/j.disc.2007.03.069) for related digital sums, not the specific rank-window or original-row assertion above. No literature-priority claim. The Fourier estimate, family sharpness, equality restrictions and source/target application are paper arguments, not reported as Lean formalizations.
