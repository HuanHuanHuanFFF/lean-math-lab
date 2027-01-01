# Two missing edges: a polynomial Boolean core need not be a geometric core

**The distinction.** A cone vertex in a simplicial complex is a vertex that can be adjoined to every face. Such a vertex supplies a factor $1+x$ in the face polynomial $F(x)=\sum_S x^{|S|}$. The converse is false, even for complexes with real-rooted $F$ all of whose rank sizes are known. A *minimal nonface* is a set which is not a face although every proper subset is. No member of a minimal nonface is a cone vertex.

**Separation theorem.** For every $N\ge4$ there are two complexes on $N$ vertices with exactly the same real-rooted face polynomial
$$
(1+x)^{N-4}(1+2x)^2.
$$
The first is the independence complex of a matching with two disjoint edges. It has $N-4$ actual cone vertices and no minimal nonface larger than two. The second has a minimal nonface of size $k_N>N/2$. In fact $k_N/N\to(\sqrt5-1)/2$. Consequently there is **no bound depending only on the number of missing edges** for the number of noncone vertices of an arbitrary real-rooted complex, even if that number of missing edges is fixed to two. This does not contradict the [polynomial divisibility theorem](real-root-boolean-core.md); the distinction is exactly between a polynomial factor and freely usable actual coordinates.

**Why two is sharp.** With zero missing edges the previous real-rootedness result gives the full simplex. With one missing edge, the same result gives $F=(1+x)^{N-2}G$; because $\deg G\le2$, the constant, linear and quadratic coefficients force $G=1+2x$. The complex is a subfamily of the one forbidding *only* its unique missing edge. Both have identical rank sizes, so they are identical families. Thus unbounded geometric ambiguity first becomes possible at two missing edges. Real-rootedness is used here, not as a substitute for the comparison by inclusion.

## Proof and the exact obstruction rank

On $[N]$, start with the family $A$ of subsets containing neither of two fixed disjoint pairs. Write $f_k$ for the number of faces of size $k$. On each rank keep instead the first $f_k$ sets in colex order (order by the largest index in the symmetric difference). The set family $C$ obtained this way is again downward closed: the classical Kruskal–Katona theorem says the lower shadow of a colex initial segment is an initial segment of the smallest possible size. Since the original $A$ was downward closed, each compressed shadow fits inside the previous compressed layer. No approximation enters: the entire face vector, and hence real-rootedness, is unchanged.

All $k$-sets not containing the last vertex precede those containing it. The first rank with a nonface that avoids that vertex is therefore the least $k$ with $f_k<\binom{N-1}{k}$. Any such nonface at that first rank is inclusion-minimal: all its proper subsets still avoid the last vertex and have smaller rank. Inclusion–exclusion gives the forbidden count
$$
b_k=\binom Nk-f_k=2\binom{N-2}{k-2}-\binom{N-4}{k-4},
$$
where a negative lower index means zero. The criterion is $b_k>\binom{N-1}{k-1}$. For $k\le N/2$, $2\binom{N-2}{k-2}\le\binom{N-1}{k-1}$; for $k=N-1$ no face is possible, since removing one vertex cannot break both edges.

For the exact answer put $q=N-1$ and $t=k-1$. For $1\le k<N$, multiply $b_k/\binom{N-1}{k-1}-1$ by $q(q-1)(q-2)>0$ to get
$$
(q-t)\bigl(t^2+(q-3)t-(q-1)(q-2)\bigr).
$$
The positive root of the quadratic yields
$$
k_N=2+\left\lfloor\frac{3-q+\sqrt{5q^2-18q+17}}2\right\rfloor .
$$
The strict inequality is important if the quadratic vanishes at an integer. This determines the **first off-last minimal nonface** for this colex family, not the largest possible minimal nonface among all realizations.

## Beyond a matching (paper argument)

Fix a finite simplicial complex with all vertices present. Suppose its $m$ minimal nonfaces have size at least $r\ge2$ and that no single vertex hits all of them. Adjoin cone vertices to obtain any sufficiently large $N$ and colex-compress its ranks as above. For a uniform $k$-set the probability of containing a specified $s$-set is at most $(k/N)^s$ (zero if $s>k$). Hence the entire forbidden fraction is at most $m(k/N)^r$. Throughout $k/N\le m^{-1/(r-1)}$ this is at most $k/N$, the fraction containing the last vertex. But *every* $(N-1)$-set is forbidden by the no-single-hitting-vertex hypothesis. Thus the compressed complex has a minimal nonface of size strictly greater than $N\,m^{-1/(r-1)}$. No real-rootedness assumption is needed for this general statement; if the original face polynomial is real-rooted it stays so. This is a consequence of standard colex compression and a union bound, not a claim of historical priority.

## Verification and use

[ColexNonfaces.lean](ColexNonfaces.lean) constructs colex-compressed families of the actual prescribed sizes, proves they remain hereditary using Mathlib's [Kruskal–Katona theorem](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/Combinatorics/SetFamily/KruskalKatona.lean), proves existence of the large minimal nonface for two disjoint pairs in **every** ground-set size, and proves the exact integral sign test. Six reported declarations replayed without warnings, using only the three standard axioms. The displayed radical/asymptotic, one-edge sharpness, and general union-bound extension above are paper arguments, not additionally claimed as Lean theorems. [Independent direct verification](verify_colex_nonfaces.py) enumerates actual subsets, checks every deletion for downward closure and every minimal nonface through $N=18$, and independently compares the binomial criterion, quadratic and radical cutoff through $N=300$.

~~~sh
# In a Lean/Mathlib v4.33.1 checkout, with source paths substituted:
lake env lean /absolute/path/to/ColexNonfaces.lean
python3 verify_colex_nonfaces.py --direct 18 --arithmetic 300
~~~

**Relation to Windmill.** Matching all Boolean-like rank sizes, and even obtaining an algebraic Boolean factor of multiplicity $N-4$, does not justify treating $N-4$ original vertices as independent parameters. This is a structural limitation on a possible combinatorial inference. It says nothing adverse about actual Boolean rows, and does not reduce the open indices of Erdős #699.
