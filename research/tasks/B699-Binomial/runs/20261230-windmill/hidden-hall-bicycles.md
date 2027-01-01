# The cycle-to-bicycle transition for hidden Boolean matching failures

Follow the [cycle classification](hidden-hall-cycles.md). On the adjacent levels $j-1,j$ of $[2j+1]$, what is the least number of deleted upper faces that permits weak normalized matching to fail **while every nonempty family of size below $m$ still passes**? Here we finish the classification through **the entire first colex block**, not merely fixed $m$ as $j$ grows. One extra surviving edge changes the answer from a cycle to a circuit of the bicircular matroid; at the end of the block three consecutive witness sizes are skipped.

Write $j\ge6$, $h=\lfloor j/2\rfloor$, $r=j+2$, $A=\binom{2j+1}{j-1}$, $B=\binom{2j+1}j$, $q=B/A=1+2/j$, $d_s=s(j+1)-\binom s2$. After $t$ deletions write $\lambda=(B-t)/A$; only proper lower families can fail strictly. For each line below, the examples have **strict** margin at every smaller family, not only weak margin.

| tests required below size $m$ | first possible $t$ | size $v$ of the failing family | survivors on its star |
|---|---:|---:|---|
| $3\le m\le h$ | $d_m$ | $m$ | one cycle |
| $h<m\le j-1$ | $d_m-1$ | $m$ | a bicircular circuit, girth at least $m-h$ |
| $j\le m\le j+3$ | $d_j-2$ | $j+3$ | a simple graph of excess two with the density conditions below |

The first row is proved [separately](hidden-hall-cycles.md). The singleton-only cutoff $m=2$ at $j\ge6$ already has the same first hidden obstruction as $m=3$, since two surviving degree-two singletons share at most one neighbor. These statements classify the first fault, not all possible fault patterns at arbitrarily larger budgets. No property of prime factors is used or implied.

## Global cutoffs including every large family

Let $w_s=sr-\binom s2$ for $s\le r+1$. By the [sparse shadow theorem](boolean-fault-spectrum.md) the best all-size fault threshold at such a cutoff $s$ is
$$T(s)=\min(F(s),F(r+1)),\qquad F(s)=\frac{A w_s-Bs}{A-s}.$$
For $s=r+2$ the proper carries are $r+2,\,2r+1,\,\binom{r+2}2$, with shadow sizes respectively $\binom{r+1}2+r-1,\;\binom{r+1}2+\binom r2,\;\binom{r+2}3$. This follows by taking the first extra $(r-1)$-set after the complete $[r+1]$ block. The full endpoint, if present, is identically normalized.

The elementary strict estimate
$$A\ge\binom{2j+1}4>j(h+1)d_j$$
follows from $h+1\le(j+2)/2$ and $5j^3-23j^2-20j+2>0$ for $j\ge6$ after clearing the denominators. In particular, at either listed new fault budget $t\le d_j$ the effective density increment $\epsilon=2/j-t/A$ satisfies
$$0<\epsilon h<1<\epsilon(h+1),\qquad \epsilon j<2<\epsilon(j+1),\qquad \epsilon(j+3)<3.$$
For the lower inequalities use $2(h+1)-j\ge1$ and $2(h+1)\ge j+1$. The strict upper estimates use $t>0$.

For $h<m\le j-1$ a family of size $m$ with minimal shadow at $t=d_m-1$ retains $m+1<\lambda m$ faces. With one fewer deletion it retains at least $m+2>qm$. Since $d_{m+1}-d_m=j+1-m$, we have $w_{m+1}-q(m+1)>d_m-1$. Also $F(r+1)>w_{r+1}-q(r+1)=d_j-2-6/j\ge d_{j-1}-1$. Thus $T(m+1)>d_m-1$. Combining these inequalities proves the sharp threshold for families of size at least $m$ and shows that, at the first hidden failure, only size $m$ is possible.

For the terminal row put $v=r+1=j+3$, $t_0=d_j-2$. Then $d_v=d_j$; the complete star retains $v+2<\lambda v$ at $t_0$, and $F(v)>t_0-1$. At sizes $s=j,j+1,j+2$ one has $F(s)>t_0$: $w_s-qs$ respectively equals $t_0,\ t_0+1-2/j,\ t_0+1-4/j$. All sizes **above** $v$ pass strictly at $t_0$ as well. At the first two proper carries for $v+1$, subtracting $q$ times size from shadow gives $t_0-6/j$ plus $r-1-q$ or $\binom r2-qr$, respectively, both greater than $t_0$. At the last carry it gives $\binom{r+2}2(r/3-r/j)>t_0$ since $j\ge6$. Dividing these positive surpluses by $1-s/A$ only increases them. This establishes the plateau and rules out missing competing large witnesses.

## The extremal graph

In both new regimes any failing $v$-family must attain the minimal intact shadow $w_v$; all deletions must occur inside this shadow. Indeed at the indicated $t$, $w_v-t=v+1$ or $v+2$, respectively, and this is the **only integer** between $w_v-t$ and $\lambda v$ (strict upper endpoint). Incidence counting as in the [cycle proof](hidden-hall-cycles.md) forces pairwise common neighbors but no triple common neighbor. All members therefore have the form $C+x$ for a single $(j-2)$-set $C$ and $v$ distinct selected extra points $x$. An upper face in the shadow is $C$ plus a pair of extras. A surviving face meeting two selected vertices is represented by an ordinary edge; a face meeting exactly one is represented by a loop at its selected vertex, retaining the label of the outside extra when decoding the actual deletion pattern. There are no parallel ordinary edges; loops from different external labels can coexist. Write $G$ for this graph on selected vertices, $e(W)$ for the number of survivor edges wholly supported in $W$ (including a loop at its vertex). The number incident to a subfamily $U$ of selected vertices is exactly $|E(G)|-e(V\setminus U)$.

**Bicycle regime.** Here $v=m$, $|E(G)|=v+1$. Every nonempty proper subset of the star passes iff
1. $e(W)\le |W|$ on every proper vertex subset; and
2. $e(W)<|W|$ on every nonempty $W$ with $|W|<v-h$.

Indeed a proper subfamily with $s\le h$ needs $s+1$ neighbors, and one with $s>h$ needs $s+2$. The conditions are exactly the complement inequalities; weak and strict agree because $\epsilon s$ lies strictly between consecutive integers in both ranges. Condition 2, given 1, says equivalently that **girth is at least $v-h$**, counting a loop as a cycle of length one. A cycle on fewer vertices would violate it, and a graph with at least as many edges as vertices contains a cycle.

Condition 1 is equivalent here to the edge set being a **circuit of the bicircular matroid** on the incident labelled multigraph. Recall: an independent edge set of this matroid is a pseudoforest (each connected component has at most one cycle); see [L. R. Matthews, *Bicircular Matroids* (1977)](https://doi.org/10.1093/qmath/28.2.213). To check this equivalence directly, $e(V)=v+1$ and condition 1 imply connectedness: components that are all proper cannot together exceed the total vertex count. Deleting a nonbridge edge then leaves a connected unicyclic graph. Deleting a bridge leaves two proper components each with at most as many edges as vertices. Thus every one-edge deletion is a pseudoforest, but the original graph is not. Conversely, a minimal nonpseudoforest of $v+1$ edges on $v$ vertices has no isolated vertices: all edges must lie in one offending connected component, which can have at most one edge more than its vertex count (delete an edge on a cycle). Every proper vertex subset misses an edge, and the remaining edge set is contained in a pseudoforest. This proves 1. Only realizable loop labels are allowed when encoding a pattern.

**Terminal regime.** Here $v=j+3$ uses every extra point, so $G$ is simple without loops, with exactly $v+2$ edges. All its proper subfamilies pass iff
$$e(W)\le |W|+1\quad(W\subsetneq V),\qquad
e(W)\le |W|\quad(|W|<v-h).$$
For $s\le h$ or $h<s\le j$ these are the preceding complement tests shifted by one extra edge. The two sizes $s=j+1,j+2$ additionally require $e(W)\le |W|-1$, automatic for **nonempty** $W$ of size one or two in a simple graph. In particular the terminal behavior need not be a cycle or even a bicycle.

**Existence.** In the bicycle regime take two distinct vertices joined by three internally disjoint paths of lengths as equal as possible, with sum $v+1$. At most one path has length one, so the graph is simple. It is minimally nonpseudoforest, and its shortest cycle (two shortest paths) has length $v+1-\lceil(v+1)/3\rceil\ge\lceil v/2\rceil\ge v-h$. In the terminal regime join the two vertices by four almost equal paths whose lengths sum to $v+2$. Any component containing two cycles must include three full paths, hence at least $v+1-\lceil(v+2)/4\rceil\ge v-h$ vertices. The last inequality follows from $v=j+3$ and $\lceil(j+5)/4\rceil\le h+1$ for $j\ge6$. A component containing three independent cycles must contain all four paths and thus all vertices; distinct cyclic components cannot occur because every cycle uses the same two branch vertices. Both required terminal conditions follow.

**Other lower faces.** In the bicycle regime there are at least four unselected extras. All edges among those extras survive and are disjoint from the counted edges incident to selected vertices. Any nonempty subfamily of unselected extras receives at least $(j+3-m-1)/2\ge3/2>\lambda$ such edges per vertex in the normalized count (internal edges may be counted twice by degrees). In either regime each lower member that does not contain $C$ has at least $j+1$ upper neighbors **outside** the affected upper star: at most one added point can complete $C$. Pairwise overlaps among these neighbors have size at most one. For $z\le v$ such members their outside shadow has size at least $z(j+1)-\binom z2>\lambda z$, since $j+1-(v-1)/2\ge j/2>\lambda$. These three disjoint sources of neighbors certify every mixed test of size at most $v$; if any outside member occurs, the selected component has size less than $v$ and passes separately. For larger families the global bounds above apply. Thus all the characterized patterns really have exactly one failing family under the smaller-test requirement.

## Verification and limits

[Verification script](verify/hidden-hall-bicycles.py): **6,510 exact arithmetic cutoff checks** through $j=110$, **775** crosschecks against the sparse colex algorithm, **16** explicit damaged graphs checking every core-containing subfamily and **479,412** actual off-core lower vertices. For the residual classification it tested **34,004** labelled multigraph cases (some exhaustive, larger cases seeded samples), independently comparing all proper subsets with edge-deletion pseudoforest tests and shortest alternate paths; 312 passed. Run from this directory:

    python3 verify/hidden-hall-bicycles.py

The general sparse normalized-matching checker is [Lean-certified](UpperFaults.lean). The special phase formulas, bicircular and terminal classifications are mathematical proofs in this note with separate exact tests, not yet complete Lean theorems. Classic bicircular-matroid structure is credited, not claimed new; we make no global priority claim for the fault application. Nothing here proves or refutes a new index of the number-theoretic conjecture.