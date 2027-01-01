# What excludes the nearly Boolean countermodel? Real-rooted rank rigidity

The [one-forbidden-face example](one-missing-face.md) agrees with the Boolean complex at every rank below $j\ge3$, yet loses the arithmetic feature under study. It even satisfies [strict shadow expansion](boolean-shadow-faults.md). There is a natural hypothesis it **cannot** retain: real-rootedness of the rank-generating polynomial. The obstruction is quantitative.

**Theorem.** Let $F(x)\in\mathbb Z[x]$ split over $\mathbb R$, with $F(0)=1$, $[x]F=N$, and $\deg F\le N$. Define the pair deficit $\delta=\binom N2-[x^2]F$. Then $\delta\ge0$ and
$$
(1+x)^{\max(0,N-2\delta)}\ \mid\ F(x)\quad\text{in }\mathbb Z[x].
$$
In the sharp equality case where the multiplicity at $-1$ is exactly $N-2\delta\ge0$,
$$
F(x)=(1+x)^{N-2\delta}(1+2x)^\delta .
$$
Thus a simplicial complex with every pair present and a real-rooted face polynomial is the **entire simplex**. If exactly one pair is missing, its only possible real-rooted face polynomial is $(1+x)^{N-2}(1+2x)$, forcing precisely the complex of all faces not containing that pair. A matching of $\delta$ forbidden pairs realizes equality for every $N\ge2\delta$. For larger deficits the polynomial alone does not identify a realizing complex with this example.

### Proof in two observations

1. Write $F(x)=\prod_{i=1}^N(1+a_i x)$, padding with zeros as needed. There are no zero *polynomial roots* since $F(0)=1$; a padded parameter $a_i=0$ merely contributes the constant $1$. From its first two coefficients,
$$
\sum_i a_i=N,\qquad \sum_i(1-a_i)^2=2\delta .
$$
2. Put $I=\{i:a_i\ne1\}$ and $r=|I|$. The coefficient of $x^{N-r}$ in the integral polynomial $F(x-1)$ is $\prod_{i\in I}(1-a_i)$, a **nonzero integer**. Its square is at least one. For $r>0$, AM–GM on $(1-a_i)^2$, $i\in I$, gives $r\le\sum_{i\in I}(1-a_i)^2=2\delta$. The $r=0$ case is immediate. The other $N-r$ factors are $(1+x)$; division is integral since this factor is monic.

Equality $r=2\delta>0$ forces every squared deviation to equal one: both the product bound and AM–GM must be tight. Active parameters are $0$ or $2$; $\sum_i(1-a_i)=0$ forces exactly $\delta$ copies of each. For $\delta=1$ the only other candidate is $r=1$, impossible since one nonzero deviation cannot sum to zero. For complexes with every edge or exactly one absent edge, containment in the claimed extremal family and its matching rank counts give equality as set systems.

Neither hypothesis is cosmetic. Without real-rootedness the one-face example has $\delta=0$ but differs from the simplex. Without integral **higher** coefficients, take $N=2q^2$, $q\ge2$, with $q^2$ copies each of $a_i=1-1/q$ and $1+1/q$. The first two rank coefficients have $[x]F=N,\ \delta=1$, yet no parameter equals one; the leading coefficient lies strictly between zero and one.

### Fixed-deficit cores

For positive integer coefficients and fixed $\delta$, removing every $(1+x)$ leaves a unique core $G$ with $[x]G=r\le2\delta$, constant one and the same deficit. Its parameters are nonnegative since the polynomial has no nonnegative roots. Padding to $r$ parameters of mean one gives $[x^k]G\le\binom rk$ by the elementary symmetric mean inequality. Thus only finitely many cores occur at fixed $\delta$, independently of vertex count. This factors the **polynomial**; a realizing complex need not itself decompose as a join.

| $\delta$ | distinct cores | linear terms $r$, with multiplicity |
|---:|---:|:---|
| 0 | 1 | 0 |
| 1 | 1 | 2 |
| 2 | 2 | 3, 4 |
| 3 | 3 | 3, 5, 6 |
| 4 | 6 | 4, 5, 5, 6, 7, 8 |
| 5 | 9 | 4, 5, 6, 6, 7, 7, 8, 9, 10 |

These are **all** real-rooted positive integral candidate cores, not just selected complexes. Each passes the ordinary Kruskal–Katona shadow tests. At deficit two the cores are $1+3x+x^2$ and $1+4x+4x^2$. In this positive-coefficient setting the degree hypothesis is automatic even without a known complex: the positive nonzero parameters have product equal to the positive integral leading coefficient, so AM–GM gives $\deg F\le\sum_i a_i=N$.

[Verification code](verify_face_core.py) enumerates integral coefficients up to the proved cutoff, applies Newton and Rolle only for necessary pruning, then counts real roots of each square-free factor by exact Sturm arithmetic. The independent six-vertex mode generates every Boolean ideal from deletion and link. Of 7,828,354 ideals (including the void ideal), 7,785,062 contain all six actual vertices, giving 457 distinct face vectors. The real-rooted ones represent 327,469 labelled complexes. The bound, its equality case and the overlapping finite-core census all agree.

### Evidence, context and limitations

- [Lean 4 proof](RealRootCore.lean): `boolean_factor_of_splits` starts with an integral polynomial, three coefficient identities, the usual real splitting assumption, and a degree bound. It derives integral divisibility, including padding the root parameters internally. `equality_spectrum` proves the $0,1,2$ restriction. The displayed matching realization, the equal multiplicities and the finite table are justified separately above, not claimed as an end-to-end Lean classification. Verified on Lean 4.33.1 / repository-pinned Mathlib: `lake env lean research/tasks/B699-Binomial/runs/20261230-windmill/RealRootCore.lean`. Nine axiom audits were clean. Reproduce the table and six-vertex cross-check with SymPy 1.14: `python verify_face_core.py --limit 5 --six`.
- [Bell–Skandera (2007)](https://www.sciencedirect.com/science/article/pii/S0012365X06006169) and [Mu–Welker (2026)](https://doi.org/10.1016/j.aam.2026.103041) study realizations of real-rooted integral polynomials as face polynomials. The December 15, 2026 [Liu–Zhang preprint, v1](https://arxiv.org/abs/2612.23850v1) claims a general balanced-complex realization. It is not a proof of Erdős #699 and we did not independently verify its full argument. The result here instead bounds the multiplicity of the Boolean factor from two low-order coefficients. Its proof uses elementary integrality and AM–GM; no first-priority claim is made.
- **#699 scope.** Exact pair counts and real-rootedness explain which abstract perturbations the earlier counterexample can and cannot realize. They recover the unmodified polynomial at deficit zero. They do **not** imply the desired arithmetic conclusion about its rank coefficients and do not reduce the outstanding indices of #699.
