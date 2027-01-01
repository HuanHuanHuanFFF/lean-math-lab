# When all smaller families pass: the first hidden obstruction is a cycle

For the adjacent Boolean levels $k=j-1$, $\ell=j$ on $N=2j+1$ points, the [fault-spectrum theorem](boolean-fault-spectrum.md) gives a short, Lean-certified test at arbitrary cutoffs. It also shows that testing singletons can miss a first global obstruction. Here we classify the first failure invisible to tests **of every size less than an arbitrary $m$**. The witness and even the deleted pattern are rigid up to permuting the ground set. This is about perturbed inclusion graphs, not divisibility or progress on a full Erdős #699 index.

Let $j\ge6$ and $3\le m\le j/2$. Write $A=\binom{2j+1}{j-1}$, $B=\binom{2j+1}j$, $r=j+2$. Delete $t$ members of the upper level. A nonempty proper lower family of size $s$ passes (strictly) if its surviving shadow has size at least (respectively greater than) $\lambda s$, where $\lambda=(B-t)/A$.

**Theorem.** Put $d_m=m(j+1)-\binom m2$.
1. With at most $d_m-1$ deletions, every proper family of size at least $m$ passes **strictly**, regardless of what happens in the smaller tests.
2. With $d_m$ deletions, it is possible for **all** families of size $<m$ to pass strictly and a family of size $m$ to fail even weak matching. Every family of size $>m$ still passes strictly (apart from the identically equal full level).
3. In fact *all* such first failures have the following form. Choose a common $(j-2)$-set $C$, choose $m$ further points, and fix an undirected Hamiltonian cycle on the chosen points. The failing family consists of $C$ plus each single chosen point. Delete its entire upper shadow **except** for $C$ plus the two endpoints of each cycle edge. No other upper face is deleted. In this damaged graph the failing family is **unique**.
4. Thus up to ground-set permutations there is one pattern; the exact number of labelled deletion patterns is
$$\binom{2j+1}{j-2}\binom{j+3}m\,\frac{(m-1)!}{2}.$$

For example, at $(j,m)=(6,3)$ the count is $60{,}060$ patterns with 18 deletions. At $(10,5)$ it is $3{,}142{,}699{,}560$ patterns with 45 deletions. Taking $m=\lfloor j/2\rfloor$ shows that even checking all families up to a size growing linearly with the ground set does not certify global matching: only $O(j^2)$ upper faces need be missing from a level of exponential size. The conclusion concerns **all** lower families up to the test cutoff, not just subfamilies of a known witness.

## Proof of the sharp threshold

For $1\le s\le r+1$ put $w_s=sr-\binom s2$ and $F(s)=(A w_s-Bs)/(A-s)$. As proved in the [spectrum note](boolean-fault-spectrum.md), for $u\le r+1$ the exact strict/weak universal threshold among proper families of size at least $u$ is $\min(F(u),F(r+1))$. In particular this includes families much larger than the first colex block. Put $d_s=w_s-s=s(j+1)-\binom s2$. Since $B/A=1+2/j$,
$$F(m)-d_m=\frac{m(d_m-2A/j)}{A-m}.$$
Here $2A/j>d_m$: $A\ge\binom{2j+1}3$, while $d_m\le j(j+1)/2$ for $m\le j/2$. Also $F(m)-(d_m-1)$ has numerator $A(1-2m/j)+m(d_m-1)>0$, even at $j=2m$. Next
$$F(r+1)>\binom{r+1}2-(r+1)(1+2/j)
=\frac{(j+3)(j+2)(j-2)}{2j}>\frac{j(j+1)}2\ge d_m,$$
where $j-2-6/j>0$. Finally the numerator of $F(m+1)-d_m$ is
$$A\bigl(j+1-m-2(m+1)/j\bigr)+(m+1)d_m>0.$$
So the threshold for size at least $m$ lies strictly between $d_m-1$ and $d_m$, and the threshold for size at least $m+1$ is strictly above $d_m$. This proves 1 and the last assertion of 2. At $t=d_m$,
$$1<\lambda=1+2/j-d_m/A<1+1/m;$$
the lower bound is the same $2A/j>d_m$ and the upper bound uses $2m\le j$.

## Why every first hidden failure looks this way

Assume all sizes $<m$ pass weakly, but a proper family $S$ fails weak matching after $d_m$ faults. The preceding thresholds force $|S|=m$. In the *intact* graph let $w$ be its shadow size and let $h_y$ count its members inside upper face $y$. Distinct $k$-sets can share at most one $(k+1)$-neighbor, so
$$mr-w=\sum_{y:h_y>0}(h_y-1)\le\sum_y\binom{h_y}2\le\binom m2.$$
The damaged shadow has at least $w-d_m\ge m$ members, but it is smaller than $\lambda m<m+1$. All inequalities must therefore be equalities. Every pair of members has a common neighbor, no three share a single neighbor, and all $d_m$ faults occur inside this shadow.

Take two members $C\cup\{a\},C\cup\{b\}$ with $|C|=k-1$. Any other member missing some element of $C$ must, to meet both in $k-1$ elements, be contained in $C\cup\{a,b\}$; then three members share that upper neighbor, contradicted above. Thus every member is $C$ plus a single extra point, and these extra points are distinct.

Exactly $m$ upper neighbors survived. Each singleton retains at least two, as $\lambda>1$. Each survivor meets at most two members. The total incidences are therefore exactly $2m$, every lower member has degree two and every survivor contains exactly two lower members. The survivors now define a *simple 2-regular graph* on the extra points: each pair can have only one common upper face. Any proper connected component of that graph would see only its own edges, giving a smaller failing family since $\lambda>1$. The graph is consequently one cycle. This establishes the asserted necessity without assuming in advance that greedy colex witnesses exhaust all extremizers.

Conversely delete exactly as in 3. The $m$ chosen members see precisely $m$ survivors, so fail. A nonempty proper subset of vertices on a single cycle is incident to at least its size plus one edges: the selected vertices induce disjoint paths, and summing degrees gives the claim. This strictly exceeds $\lambda s$ at all $s<m$. A lower member outside the star family loses at most $m$ neighbors if it contains $C$ (one for each chosen extra), or at most one if it misses some element of $C$ (only a unique missing core element can be added). It retains at least $j+2-m\ge m+2>\lambda m$. This covers **all** families of sizes up to $m$ containing an outside member. All larger proper families were already covered by the sharp all-size threshold. The failing family is unique, its common core is its intersection, and the survivor-pair labels uniquely recover the undirected cycle. Counting choices gives 4. ∎

## Evidence and scope

[Independent checker](verify/hidden-hall-cycle.py): exact rational comparisons for 2,809 parameter pairs through $j=110$; 220 comparisons against the sparse all-rank spectrum checker; 9 explicit damaged graphs (1,078,142 actual lower vertices checked, all proper subfamilies of the chosen star checked); exhaustive residual-graph checks on 121,553 labelled graphs through $m=7$. From this directory run:

    python3 verify/hidden-hall-cycle.py

The universal spectrum used in the first part is [Lean-certified](UpperFaults.lean). The parameter arithmetic, equality classification and undirected-cycle rigidity in this note are paper proofs, not a claim that the entire classification was already formalized. Computing a labelled count is not exhaustive enumeration of every damaged graph. For comparison, M. J. Logan's [*Sperner theory in a difference of Boolean lattices* (2002)](https://doi.org/10.1016/S0012-365X(02)00509-5) removes a full Boolean interval, not arbitrary upper faces with a lower-witness cutoff. Kruskal–Katona and the elementary facts about cycles are old. No global priority claim for the fault classification.

Follow-up: [the cycle-to-bicycle transition](hidden-hall-bicycles.md) completes the first colex block, including the plateau at which three candidate witness sizes are skipped. Open boundaries: classification beyond this first block; which analogous classifications hold for nonadjacent ranks where a pair may share multiple upper neighbors; and whether distributional, rather than worst-case, fault tolerance offers useful information in other settings. No primality or divisibility conclusions are inferred from matching.