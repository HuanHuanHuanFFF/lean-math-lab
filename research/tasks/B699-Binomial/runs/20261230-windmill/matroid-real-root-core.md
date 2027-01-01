# When a Boolean factor represents actual coordinates: a sharp matroid recovery threshold

**Question.** From all face counts of a complex, when do numerical Boolean factors certify genuine free coordinates? For [arbitrary simplicial complexes](colex-nonfaces.md) even a fixed deficit of two missing edges allows unboundedly many noncone vertices. For **matroid independence complexes**, the opposite conclusion holds. Moreover the first ambiguities can be located exactly.

Let $M$ be a finite loopless matroid, $N=|E|$, $F(z)=\sum_{I\ {\rm independent}}z^{|I|}$, and $\delta=\binom N2-[z^2]F$, the number of unordered dependent pairs. A coloop is an element in every basis; as a vertex of the independence complex it is a cone. Write $m$ for the number of **noncoloops**.

1. For every finite matroid, even with loops, the multiplicity of $-1$ as a root of $F$ is **exactly** the number of coloops. If the matroid is loopless and $F$ is real-rooted, then $m\le 2\delta$. **Both assertions are Lean-certified for Mathlib's actual Matroid type.** No representability hypothesis is used.
2. Assume looplessness and real-rootedness. Set $\varepsilon=2\delta-m$. Up to isomorphism the entire matroid is determined by its face counts whenever $\varepsilon<6$. The only possibilities are:
   * $\varepsilon=0$: after stripping coloops, a direct sum of rank-one parallel **pairs**;
   * $\varepsilon=3$: after stripping coloops, a direct sum of **one parallel triple** and parallel pairs.
   The thresholds $1,2,4,5$ are impossible. Both displayed cases are attained, with arbitrarily many pairs and coloops.
3. At $\varepsilon=6$ identifiability already fails: rank-two matroids with parallel-class sizes $(3,3)$ and $(4,1,1)$ both have $F=1+6z+9z^2$, no coloops, and six missing pairs. Their parallel classes have different sizes. Adding a common parallel-pair summand preserves $\varepsilon$; adding coloops preserves it too. Thus this ambiguity persists at unbounded rank and ground size. In fact these are the only two residual cores at excess six in all ranks; see the [fixed-Möbius rank bound and complete classification](geometric-lattice-mobius-rank.md). Parts 2 and 3 below are paper proofs, **not** claims of complete Lean certification.

### Genuine noncoloops, not just a polynomial quotient

For a coloop $e$, deleting it takes out one factor $1+z$. Deleting all coloops leaves a coloopless core with nonzero $F(-1)$. One standard reason for nonvanishing is that the top $h$-number is positive precisely for a coloopless matroid; see [Castillo–Samper, §1 and §3](https://doi.org/10.1016/j.ejc.2020.103239). Our Lean proof derives the sign $\;(-1)^{\operatorname{rk}M}F(-1)\ge0$ directly by induction, including strict positivity in the coloopless case. For an ordinary element, deletion and contraction contribute additively to the signed value. Deletion need only have nonnegative value; contraction in a coloopless matroid remains coloopless, hence contributes positively. Loops can simply be deleted. This proves the multiplicity statement without invoking shellability. Now apply [the real-split integral-polynomial lemma](real-root-boolean-core.md) to get the claimed bound. The empty core causes no exception.

### The small-excess classification

Work on the coloopless core. No dependent pair is lost on deleting coloops. Let $r$ be its rank. The degree-$r$ independence polynomial splits as
$$
F(z)=\prod_{i=1}^r(1+a_i z),\quad a_i>0 .
$$
Its $h$-polynomial is $H(t)=(1-t)^r F(t/(1-t))=\prod_i(1+x_it)$, $x_i=a_i-1$. All coefficients of $H$ are nonnegative (deletion–contraction gives $H_M=H_{M\setminus e}+tH_{M/e}$ for a nonloop, noncoloop; loops and coloops contribute no change). And $H$ has degree $r$, since the signed $F(-1)$ is positive. Thus all $x_i>0$: no positive zero of $H$ is possible and none of its linear factors is constant. Its top coefficient $\mu=\prod x_i$ is a positive integer; for the empty core take $\mu=1$.

Expanding the first two coefficients of $F$ gives $\sum a_i=m$ and $\sum a_i^2=m+2\delta$. Hence, on writing $y_i=x_i-1$ and $d=m-2r$,
$$
\sum_i x_i=m-r,\qquad \sum_i y_i=d,\qquad
\varepsilon=2d+T,\qquad T=\sum_i y_i^2 .
$$
AM–GM on the $x_i$ gives $m-r\ge r$ (for $r>0$). Equality forces every $x_i=1$. The polynomial $\prod_i(X-y_i)$ is monic integral, since it is a translate of the reversed $H$. Therefore $T\equiv d\pmod 2$ by the second Newton identity. Moreover if $s$ of the $y_i$ are nonzero, their product is a nonzero integer (up to sign a coefficient of this polynomial after cancelling zero roots). AM–GM on their squares gives $s\le T$. Each $y_i>-1$.

If $d=0$, $H=(1+t)^r$ and $\mu=1$. If $d>0$ then $T>0$. Under $\varepsilon<6$, $d\ge2$ is impossible: $d=2$ needs positive even $T$, and $d\ge3$ already exceeds the allowance. Thus $d=1$ and $T$ is 1 or 3.
* $T=1$: exactly one nonzero $y_i$, equal to 1. Hence $H=(1+t)^{r-1}(1+2t)$ and $\mu=2$.
* $T=3$: there can be at most three nonzero $y_i$. One term would instead have square 1. With three terms equality in AM–GM forces absolute value 1 for each; all would be $+1$, contradicting their sum 1. With two terms $y,z$, the prescribed first and second moments give $y+z=1,\ yz=-1$, so $(1+y)(1+z)=1$ and $\mu=1$.

For the *geometric* last step use a known classification, not a new spectral assumption. By Castillo–Samper [§3, first proof of Theorem 1.1; see also Theorem 1.2 and §2.2](https://arxiv.org/abs/1809.00281v2), a loopless coloopless matroid with top $h$-number one has independence complex a PS sphere (a join of simplex boundaries): all facets lie in one covering PS sphere. A boundary on $\ell\ge2$ points contributes $(1+z)^\ell-z^\ell$. For $\ell\ge3$ this has a nonreal root $1/(\zeta-1)$, taking a primitive $\ell$-th root $\zeta$. Consequently a real-rooted core with $\mu=1$ consists only of parallel pairs, so $d=0$, excluding the spurious $T=3$ possibility. In the $\mu=2$ case our $H=(1+t)^r+t(1+t)^{r-1}$ attains the entire upper $h$-vector in their Theorem 3.3. Their Corollary 3.4 identifies the unique maximizer as $V_{r,2}$, exactly a triple and $r-1$ pairs. This also covers $r=1$ directly.

An independent quantitative bound, valid for $m>0$, is $(2\delta/m)^m\ge\mu^2$. Pad the list $a_i$ to length $m$ by zeros, then apply AM–GM to $(1-a_i)^2$: their sum is $2\delta$ and their product is $\mu^2$. This weighted estimate alone does not yield the sharp isomorphism threshold.

### Reproduction and status

* [MatroidCone.lean](MatroidCone.lean) and its dependency [RealRootCore.lean](RealRootCore.lean) were checked in Lean 4.33.1 with Mathlib [0df444a](https://github.com/leanprover-community/mathlib4/commit/0df444a360eaa60ab8c11dca51a86af692955474). Six declared axiom audits in the matroid module return only the usual propositional extensionality, classical choice and quotient soundness. Given a Mathlib checkout of that revision with its matching toolchain/cache, from its root run (D is the absolute path to this archive directory):

~~~sh
OUT=$(mktemp -d)
cp "$D/RealRootCore.lean" "$D/MatroidCone.lean" "$OUT/"
lake env lean --root="$OUT" -o "$OUT/RealRootCore.olean" "$OUT/RealRootCore.lean"
LEAN_PATH="$OUT${LEAN_PATH:+:$LEAN_PATH}" lake env lean "$OUT/MatroidCone.lean"
~~~

* [verify-matroid-core.py](verify-matroid-core.py) enumerates every nonempty family of equicardinal candidate bases for each ground set through six elements and tests the basis-exchange axiom. No canonicalization is needed: counts are **labelled**. For each loopless matroid it builds all independent sets from bases and compares root multiplicity to the intersection of bases. SymPy's exact isolating intervals (including multiplicities) screen for real-rootedness. It independently verifies the weighted bound, forbidden excess values, extremal structures and first ambiguous profile. Run with Python 3, SymPy and any C++17 compiler:

~~~sh
python3 verify-matroid-core.py
~~~

| labelled ground size | all matroids, including loops | loopless | loopless real-rooted |
|---:|---:|---:|---:|
|0|1|1|1|
|1|2|1|1|
|2|5|2|2|
|3|16|6|5|
|4|68|27|15|
|5|406|185|52|
|6|3,807|2,135|218|

At size six, 25 labelled examples have excess six; for the indicated common profile the two reported class multisets are exactly the ones above. The program independently encountered 93 distinct loopless face polynomials overall. Finite enumeration is a cross-check and is not the infinite proof.

This is a result about recovering combinatorial structure from layer counts, **not** a proof of an arithmetic case of Erdős #699. The topological ingredients are classical and the specific identification of the maximizers is explicitly due to Castillo–Samper building on Chari and Björner. The deduction with pair deficit and the threshold calculation are supplied with proofs here; no claim of literature priority is made.
