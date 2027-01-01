# How many upper faces can Boolean normalized matching lose?

**Scope (2027-01-01).** A quantitative distinction matters in the [one-face countermodel](one-missing-face.md). The arithmetic conclusion for the *modified* ranks can already fail after deleting one face. The normalized shadow inequality is far more robust: on the relevant middle layers *every* choice of up to $j$ deletions preserves its strict form. We give the exact answer at all pairs of Boolean ranks. This is extremal set theory, not a solution of the number-theoretic conjecture. The normality ingredient is classical.

## The exact chord and its equality cases

Let $1\le k<\ell\le N-1$, let $L=\binom{[N]}k$, $R=\binom{[N]}\ell$, and write
$$
A=|L|,\quad B=|R|,\quad d=\binom{N-k}{\ell-k},\quad h=\binom{\ell}k .
$$
Thus every left vertex has $d$ right neighbors, every right vertex has $h$ left neighbors, and $Ad=Bh$. For a nonempty family $S\subseteq L$, let $s=|S|$ and $w=|\{y\in R:\exists x\in S,\ x\subseteq y\}|$. Then
$$
(A-1)w\ \ge\ (B-d)s+Ad-B. \tag{1}
$$
Equality occurs **exactly** for a singleton or the whole left level. In particular this is the exact affine interpolation between the two endpoint values; it does not claim to give the exact integer shadow at every intermediate size.

**Proof.** Choose $K\in S$. In the Boolean lattice remove the principal filter of $K$. The remaining poset $Q$ is the direct product of the subsets of $K$ of sizes $0,\ldots,k-1$ with the full Boolean lattice on its complement. Its two relevant rank sizes are $A-1$ and $B-d$, both positive. It is a normal poset: this is already [West–Harper–Daykin, Theorem 1](https://dwest.web.illinois.edu/pubs/normatch.pdf) for the single restriction $|X\cap K|\le k-1$. More generally, [M. J. Logan](https://doi.org/10.1016/S0012-365X(02)00509-5) proves normalized matching after deleting an arbitrary Boolean interval. In fact $Q$ is **strictly** normal by [Engel, *Sperner Theory*, §4.6, Corollaries 4.6.3–4.6.4](https://doi.org/10.1017/CBO9780511574719): this is a rank-truncated Boolean block times an unrestricted Boolean block. For $k=1$ it is simply a Boolean lattice.

Let $T=R\setminus\Gamma(S)$. It is in $Q$, and its lower $k$-shadow in $Q$ lies in $L\setminus S$. Normalized matching, composed down from $\ell$ to $k$, gives
$$
\frac{B-w}{B-d}\le \frac{A-s}{A-1}.
$$
This is (1). If $1<s<A$, the right side lies strictly between zero and one. If $T$ is empty, the inequality is already strict; otherwise $T$ is proper by the displayed inequality, and strict normality gives strictness. (The downward version follows from the upward version by taking complements; jumping several ranks preserves strictness.) At $s=1,A$ the asserted equalities are immediate.

**Graph interpretation.** In any bipartite incidence system with $A$ left vertices, $B$ right vertices, and constant left degree $d<B$, inequality (1) for all nonempty $S$ is *equivalent* to each graph obtained by removing one left vertex $K$ and all its neighbors having normalized matching. Indeed, apply the latter graph's shadow inequality to $S\setminus\{K\}$; its shadow has size $w-d$. Conversely use (1) on $\{K\}\cup S'$ for each punctured left family $S'$. No Boolean representation is needed for this equivalence.

## Worst-case upper-vertex faults

Set
$$
M=\frac{Ad-B}{A-1}=\frac{B(h-1)}{A-1}.
$$
For $0\le t<B$, remove *any* $t$ right vertices and all their incident edges. Call the remaining shadow size $w'$. For every nonempty proper $S$,
$$
w'-\frac{s(B-t)}A\ \ge\
w-t-\frac{s(B-t)}A\ \ge\ (1-s/A)(M-t). \tag{2}
$$
The full left level still sees every remaining right vertex.
- Every deletion of $t<M$ preserves strict normalized matching.
- If $t=M$ is an integer, every deletion preserves normalized matching, but strictness can be lost. A defect of strictness occurs **exactly** when all deleted vertices lie among the neighbors of some singleton: otherwise strictness at the interior in (1) and at all the singletons in (2) rules it out.
- If $M<t<B$, some deletion violates even ordinary normalized matching. Fix a singleton and delete $t$ of its neighbors when $t\le d$; its new shadow has size $d-t<(B-t)/A$. When $t>d$, delete all its neighbors and any $t-d$ other vertices. Thus (2) gives the sharp universal threshold, not just a sufficient condition.

**Central specialization.** For $N=2j+1,\ k=j-1,\ \ell=j,\ j\ge3$, one has $d=j+2$, $h=j$ and $B=A(j+2)/j$. Hence
$$
M=\frac{A(j+2)(j-1)}{j(A-1)},\qquad j<M<j+1.
$$
The lower comparison has numerator $A(j-2)+j^2>0$; the upper reduces to $2A>j(j+1)$ and follows from $A\ge\binom{2j+1}{2}=j(2j+1)$. So **any $j$ deletions work strictly; $j+1$ can already destroy weak matching.** Already at $j=3$ the unmodified counts are $21,35$ and the perturbed counts are $21,34$: the arithmetic outcome changes, although even two further arbitrary deletions cannot yet destroy strict normalized matching. This rules out near-Boolean size and shadow-expansion properties as sufficient surrogates for the exact arithmetic ranks; it does not rule out a proof using further information about those actual ranks.

## Independent checks and attribution

[Python verifier](verify_shadow_faults.py); run with Python 3.10 or later, no additional packages. It builds every containment edge from bitmasks, enumerates **12,718,122** nonempty left families in 30 layer pairs on $3\le N\le7$ with $|L|\le21$, and finds 356 equality cases, all singletons or full levels. In smaller pairs with $A+B\le18$, it separately tests actual deletion sets (not just the worst-case formula): **147,646** pairs of a nonempty proper left family and a proper right deletion. It recovers exactly the predicted non-strict and strict fault thresholds. These computations check the paper argument; they are not a substitute for it.

The prior results cited above supply the normality and strict normality of the punctured Boolean poset. The affine inequality and the tolerance calculation are transparent corollaries of those results. No claim that this formulation is the first in the literature. [PuncturedShadow.lean](PuncturedShadow.lean) verifies the graph equivalence, the fault-surplus implication, strictness below threshold and the central endpoint algebra. Five axiom audits on Lean 4.33.1 use only the standard three axioms. The cited Boolean product theorem, its strictness/equality classification, and the entire combinatorial corollary are not claimed as an end-to-end Lean proof. [OneForbiddenFace.lean](OneForbiddenFace.lean) separately certifies the one-face countermodel.
