# What remains in the merged list of Pascal holes?

**The two lists are not two independent samples.** Take $i=3$ and a row on which **both** named primes divide $\binom n3$. Denote $r=n\bmod9\le2$, $s=n\bmod5\le2$. In any legal numerical interval mark the columns where 3 is absent ($A$), or 5 is absent ($B$), or both ($Z=A\cap B$), always in $\binom nj$. Delete columns where both primes are present and merge the remaining two lists **in numerical order, with shared entries appearing once**. Then:

1. A run consisting entirely of shared holes has length at most $2(1+\min(r,s))$: at most **six** anywhere, even if the original row is extremely sparse or atypical. All nine residue-pair bounds are sharp. Each attainable residue pair on **any fixed-odd-part dyadic progression** has infinitely many attaining rows in that same progression.
2. In every window of $H$ consecutive ranks of the merged list,
   $$
   \#Z\ \le\ c_{r,s}\,H+O(H^{\beta_9}),\qquad
   c_{r,s}=\left({9\over r+1}+{5\over s+1}-1\right)^{-1},\quad
   \beta_9=\log_2(2\cos(\pi/9))<1 .
   $$
   Thus even in this selected list, at least $8/11-o(1)$ of the columns still have a named common prime. The worst limiting proportion $3/11$ is sharp, including on pure powers of two. On doubly active $n=2^h$, $(r,s)=(1,1)$ or $(2,2)$; the sharp leading proportions are respectively $1/6$ and $3/11$.
3. In just **one** list rather than the merge, the earlier general cap of 14 can be improved on pure powers of two: the sharp directional caps are tabulated below. In doubly active power-of-two rows they are 6 or 10. These are one-list, not merged-list, limits.

No assertion that a shared hole is an Erdős counterexample: another prime can work. This result concerns two specified quick colors on the actual legal columns. Inactive rows, individual holes, and all other indices remain open to this method.

## A geometric rigidity in two different digit orders

A subset of the nonnegative integers specified by contiguous digit ranges in base $p$ splits into *packets* of consecutive integers. If the first $t$ low coordinates are full and the next coordinate has width $\ell<p$, each packet has length $L=p^t\ell$. All packet starts are congruent modulo the first varying higher place value $p^e$, $e>t$. If there is no such place there is just one packet. When passing from a start to the next one, the jump is exactly $p^e$ unless its first varying higher digit rolls over. Since that digit has at least two choices, two consecutive transitions cannot both be rollovers.

Take two such boxes in relatively prime bases $p,q$, packet widths $L,R$. A common block **consecutive in both rank orders** has at most $2\min(L,R)$ entries. Indeed a numerical jump greater than one inside that block ends a packet in both boxes and starts the next packet in both. If it crosses two packet boundaries, the packet in between is entire in both and hence $L=R$. The equal widths then identify all three packet starts, the first by its shared end and the last by its shared beginning. Among the two successive jumps of the first box one is exactly $p^e$. The starts in the other box differ by a multiple of $q^f$ with $f>0$, impossible. With at most one boundary the desired bound follows. If one box has just one packet, the other cannot cross a true gap at all. This proof does not require a probabilistic independence hypothesis.

For a zero-borrow mask, allowed digits of $j$ are $0,\ldots,n_k$ by Lucas/Kummer. Under double activity, the ternary low digits are $(r,0)$ and the base-five units digit is $s$. The respective packet lengths are $r+1,s+1$ (in the ternary $r=2$ case the full units trit is immediately followed by zero). A common block of the two lists is exactly a run of shared entries in their ordered union. Restricting to the legal interval cannot create an extra internal gap. This proves (1). The same geometric argument even applies to **arbitrary fixed complete traces** in both bases, since their digit ranges are intervals possibly shifted. Their packet widths can differ from the zero-trace widths. For example on a doubly active row their merged common run is at most eight: the base-five low width is at most four, even for a nonzero trace.

### Sharp in every compatible fixed dyadic orbit

Fix an odd $U$ and an exponent $h_0$ with the specified two active residues; $h$ will remain in $h_0\bmod12$. Write $n_0=U2^{h_0}$. Choose an integer $G>1$ such that $G=-n_0$ modulo $3^{v_3(U)+2}$ and modulo $5^{v_5(U)+1}$. Let $P=3^g$ and $Q=5^k$ exceed these moduli and $G+3$; put $Y=PQ,\ X=Y-G$. Prescribe the low base-three row digits to equal $Y+P-G$ through a power larger than $Y+P$; prescribe the base-five row similarly as $Y+Q-G$. Both residue cylinders are achievable on infinitely many such $h$: the step $2^{12}$ has valuations $v_3(2^{12}-1)=2$, $v_5(2^{12}-1)=1$, and its iterates fill the respective principal residue classes (binomial lifting, then CRT of the two coprime periods). Eventually the row is beyond $2(Y+3)$ and satisfies the public necessary shape $3U^3<2^h$.

For the ternary mask, the packet ending at $X$ starts at $X-r$. Its higher-than-units low digits are the maximum allowed $P-G-r$ after subtracting the units digit; the next upper-digit prefix increases from $Y/P-1$ to $Y/P$. Both prefixes are allowed, since $Y/P$ is a unit modulo 3. It follows that its very next packet starts at $Y$. The identical argument in base five uses $Q-G-s$ and the fact that $Y/Q$ is a unit modulo 5. Thus the last $1+\min(r,s)$ entries ending at $X$, then the first $1+\min(r,s)$ starting at $Y$, are a shared run in **both** orders. Any requested large numerical distance between these two packets is possible by choosing $G$ large in its progression. This establishes sharpness even though their rank separation is tiny.

For instance, at $n=2^{59\,277\,145}$ (millions of exponent units, not a decimal expansion written out), the six legal columns
$$
10080,\ 10081,\ 10082,\ 10125,\ 10126,\ 10127
$$
lack both colors, with **no intervening column in either zero-color list**. At $n=2^{79\,145\,628}$ the four columns $10080,10081,10125,10126$ attain the other pure-dyadic cap. The computation just checks the low digits of the specified row sufficient for **every** column in that short interval, not a sample from the row. Both rows can have other common primes there.

## A sharp linear bound for long windows

Put $\alpha_3=(r+1)/9,\ \alpha_5=(s+1)/5$. If in the chosen window $X_3,X_5$ are the sizes of the two zero lists and $z$ the common count, $H=X_3+X_5-z$. The [uniform rank discrepancy](pascal-rank-gap.md) on each list gives $z\le\alpha_5 X_3+O(X_3^{\beta_5})$ and $z\le\alpha_3 X_5+O(X_5^{\beta_9})$, since a zero of the other prime must pass its first digit cut. Any merged-rank window restricts each constituent list to consecutive ranks. Add the two estimates after division by their respective coefficients and use $X_3,X_5\le H$. This proves (2), including windows very short numerically or tiny relative to the full row. The bound scales with the number of entries actually seen.

To see the constants cannot be improved uniformly, arrange bottom row digits $n=3^K-9+r\bmod3^K$ and $n=5^J-5+s\bmod5^J$ for $3^K,5^J$ exceeding $T$. On columns $4\le j\le T$ absence of the two colors is exactly the pair of periodic events $j\bmod9\le r$, $j\bmod5\le s$. On full periods of length 45 the two counts and their intersection give exactly the claimed limiting proportion. Arbitrarily growing $T$ occur on cubic-envelope rows: choose a fixed odd part with the required first nonzero digits when a residue vanishes and apply the same principal-residue argument using step $2^4$ (or $2^{12}$ after matching the two initial ternary digits). In particular **$U=1$ works for the pure pairs $(1,1),(2,2)$**. For prescribed lists of the nine residues one may simply take $U$ congruent to $r-9$ and $s-5$ modulo sufficiently high fixed initial powers, respectively, and $h=0\bmod12$. Unlike the gap result, the growing-window sharpness assertion is not made for *every* fixed odd part.

## Pure dyadic refinements: when a whole color list is exposed

Take the source-zero, not just an arbitrary, source trace. Its first varying radix on $2^h$ is $L=1+(2^h\bmod p)$ with physical step one. The target mask has $a=1+(2^h\bmod M)$ entries when active. If $L\le a+1$, the sharp missing-run length in a single source list is $2L\,2^{a-L+1}-2$; if $L>a+1$, it is $2a$. For $L\le a$, a complete low block starts in the erosion $\{0,\ldots,a-L\}$; apply the [rank-gap bound](pascal-rank-gap.md) upstairs and add two ends of length $\le L-1$. The case no full block contributes at most $2a$, no larger. For $L\ge a+1$ no block is full and each end has at most $a$ points.

| Source absent | Reference target | Pure exponent class | Sharp single-list loss run |
| --- | --- | --- | ---: |
| 3 | 5 | $h=0\bmod4$ | 6 |
| 3 | 5 | $h=1\bmod4$ | 10 |
| 5 | 3 | $h=0\bmod12$ | 6 |
| 5 | 3 | $h=6\bmod12$ | 4 |
| 5 | 3 | $h=1\bmod12$ | 10 |
| 5 | 3 | $h=7\bmod12$ | 6 |

All are sharp even for *actual target absence*. For $L\le a+1$, allow $a-L+2$ binary upper digits at positions of weight $1\bmod M$, shift by $-1$ via one still higher place, and keep the units width $L$. Each upper word starts at its Hamming weight minus one; precisely the first and last entries of this $L\,2^{a-L+2}$-entry box fall outside the mask. For $L>a+1$ arrange a carry between two upper blocks so the first starts at $-(L-a)$ and the next at zero modulo $M$; their suffix and prefix have length $a$ each. A rollover from $c$ upper binary ones to one at the next digit achieves difference $1-c$, so choose $c=L'$ with $1-L'=L-a\bmod M$, with all these weights 1 and a common offset chosen at higher digits. No other low source digits are free. Arranging the target upper digits all maximal until beyond the largest exhibited column turns the low mask into exact target absence. These digit cylinders recur on each indicated pure orbit since the prescribed low digits match $h$'s residue; for source 3 the second trit can be set zero when double activity is wanted. Events on columns of a selected packet do not certify every column in the row.

[Lean](PascalMergedHoles.lean) verifies the ordinary jump/no-three-starts implication, the packet-boundary criterion, the common-block theorem with explicitly stated hypotheses, and the arithmetic combining the two marginal inequalities. Lucas's application, sharp row realization, and the frequency estimate itself are paper results. [Independent replay](verify/pascal-merged-holes.py) checks all 9 sharp witness classes, both pure-row run witnesses via finite low residues, and compares against exact binomial coefficients on small rows. In the broader finite scan it checks 600 doubly active rows, 153,248 distinct merged ranks. No literature-priority claim.
