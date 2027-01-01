# Maximum rank at fixed Möbius number, and what it implies for real-rooted matroids

**Short answer to a published question.** Castillo and Samper [*Finiteness theorems for matroid complexes with prescribed topology*, Question 6.7](https://doi.org/10.1016/j.ejc.2020.103239) ask for the largest rank of a finite geometric lattice with prescribed absolute Möbius number $k>0$ and **no nontrivial Boolean direct factor**. For every $k\ge2$ the answer is **exactly $k$**. A circuit on $k+1$ points attains it. Its lattice is the unique extremizer except at $k=4$, when the product of two three-point lines also attains it. At $k=1$ only the rank-zero lattice survives (or no lattice, if positive rank is required).

There is also a sharp atom bound. For $k\ge2$ the maximum number of atoms is $k+1$, except that at $k=4$ it is six. These facts are **deductions from older matroid theorems**, not a claim that the present argument was the first. The two counts concern different extrema: the lattice with most atoms need not have largest rank.

## Proof by Tutte coefficients

Associate the unique simple matroid to the lattice. A coloop gives a $B_1$ factor and conversely, by the flats/direct-sum decomposition. First take one connected component of rank $r$. A loopless connected matroid has
$$
T(x,0)=\sum_{i=1}^{r}b_i x^i,\qquad b_i\in\mathbb Z_{\ge1}.
$$
This is [E. Swartz, *Lower bounds for h-vectors of k-CM, independence and broken circuit complexes*, Theorems 3.2(b,d) and 3.3(b)](https://arxiv.org/pdf/math/0408343). The coefficient at $r$ is one and $|\mu|=T(1,0)$. Therefore $|\mu|\ge r$ for any loopless connected matroid, whether simple or not. In our simple coloopless lattice setting each component rank is at least two. Rank adds across components; absolute Möbius numbers multiply. For integers $a,b\ge2$, $a+b\le ab$ with equality exactly at $a=b=2$. Hence
$$
\operatorname{rk}L=\sum_j r_j \le \prod_j r_j \le \prod_j k_j = k.
$$
With three or more components the first inequality is strict. With two, equality throughout forces two rank-two components of Möbius number two, hence two three-point lines.

To identify connected equality cases, use $\chi(t)=(-1)^rT(1-t,0)$. In the simple case its coefficient of $t^{r-1}$ is minus the number $v$ of atoms (the rank-one flats), so $v=r+b_{r-1}$ when $r\ge2$. If $k=r$, then all $b_i=1$, so $v=r+1$. A connected rank-$r$ matroid on $r+1$ elements is a circuit: fix a basis; the one element outside it has a unique fundamental circuit, and every element outside that circuit is a coloop. Conversely, $U_{k,k+1}$ is simple, connected and coloop-free for $k\ge2$, and its absolute Möbius number is $k$. For instance, its spanning sets are its $k+1$ bases and the whole ground set; their alternating sum has magnitude $k$. At $k=4$ the disconnected construction is not isomorphic to the circuit.

For the atom maximum, positivity of the other $r-1$ coefficients gives $k\ge (r-1)+b_{r-1}=v-1$ in a connected component. Thus in general $v\le\sum_j(k_j+1)$. If there are two factors, $(a+1)+(b+1)\le ab+1$ except for $(a,b)=(2,2)$, which gives six. When adjoining a new factor $a\ge2$ to a product $b$ of two or more factors we have $b\ge4$, so $(a+1)+(b+2)\le ab+1$; induction finishes the bound. The simple line $U_{2,k+1}$ attains $k+1$. At $k=4$ the product of the two three-point lines attains six.

## An independent proof of the rank inequality

Let $\mathcal F$ be a nonempty pure family of facets of size $r$. Suppose its facet graph, joining two facets differing by one exchange, is connected. Take a spanning tree with a root facet; order facets parent before child. When a child is appended, the *running intersection of all visited facets* can lose at most one element, since it is contained in the parent. If $t$ vertices lie in all facets and $k$ is the number of facets, this proves $r-t\le k-1$.

Apply this to the shellable broken-circuit complex of a connected matroid. The facets are the no-broken-circuit bases, their count is $|\mu|$, and there is exactly one cone vertex. These are classical facts; see Castillo–Samper [§2.3, Proposition 2.9 and §4](https://arxiv.org/abs/1809.00281v2), citing Björner. The resulting inequality is $r\le k$ again. In particular, the traversal uses the one-step loss relative to **the current intersection and the parent**, not a distance back to the root for each removed vertex.

[Lean: RidgeMobius.lean](RidgeMobius.lean) proves the traversal for actual finite set families using the equivalent crossing-cut condition; it also proves the necessary component-product arithmetic, including the exceptional two-factor equality and atom bound. Six audits with Lean/Mathlib 4.33.1 report only the standard axioms. The identifications via the lattice of flats, the broken-circuit complex and the published Tutte theorem are used here as mathematical results, **not formalized in that file**. The stronger independent encoding below proves the sharp matroid statement without them.

### Kernel-checked maximum, without assuming Tutte coefficient bounds

There is also a third proof. For a finite matroid \(N\) put \(E(N)=(-1)^{r(N)}F_N(-1)\), where \(F_N(x)\) counts independent sets by size. This is a nonnegative integer; it is positive if there are no coloops. For a connected nontrivial \(N\), delete or contract any ground element \(e\): one of these minors is connected. Also \(E(N)=E(N\setminus e)+E(N/e)\), with \(E(N/e)\ge1\): contraction preserves the absence of coloops at this step. If deletion is connected, its corank is one less and the contraction contributes the required extra one. If contraction is connected, its corank stays the same. Induction, including the empty/singleton boundary as appropriate, proves \(|N|-r(N)\le E(N)\) for connected \(N\). For loopless \(M\) the signed spanning-subset sum is exactly the incidence-algebra Möbius number of its flat lattice, by Boolean cancellation in each order ideal. Taking complements gives \(|\mu(M)|=E(M^*)\). Dual connectivity and complementary ranks now prove \(r(M)\le|\mu(M)|\). A nonempty simple coloop-free direct summand has rank at least two, so rank additivity, Möbius multiplicativity and \(a+b\le ab\) finish the disconnected case.

The following are **actual finite matroids**, not axioms standing for a coefficient inequality or an abstract score:
* [ClosureMass.lean](ClosureMass.lean): Möbius inversion for a finite closure map.
* [MatroidMobius.lean](MatroidMobius.lean): spanning-set mass equals the Mathlib incidence-algebra value from bottom to top of the actual lattice of flats; complementary-set identity.
* [MatroidCorank.lean](MatroidCorank.lean): the connected induction above, using the kernel-checked connectivity/deletion/contraction library.
* [MatroidLatticeBound.lean](MatroidLatticeBound.lean): the connected bound, direct-sum product and general upper bound.
* [CircuitAttains.lean](CircuitAttains.lean): for every \(k\ge2\) the upper bound and an explicit instance \(U_{k,k+1}\) meeting it; at \(k=1\) the ground must be empty and the empty example has magnitude one. The sharp theorem quantifies over **finite simple coloopless matroids** and uses an actual incidence-algebra Möbius number. The classical equivalence with arbitrary finite abstract geometric lattices is **not reproved in Lean**. The classification of *all* extremizers and the separate atom maximum above remain paper proofs.

Replay with Lean/Mathlib 4.33.1; Python 3, Git and the normal Lean toolchain installation are required. The command must be run in the indicated *mathlib checkout*, not the research repository:

~~~sh
git clone --branch v4.33.1 --depth 1 https://github.com/leanprover-community/mathlib4
cd mathlib4
lake env python3 /absolute/path/to/replay-mobius.py --cache
~~~

The [clean replay driver](replay-mobius.py) validates mathlib commit `0df444a360eaa60ab8c11dca51a86af692955474`, and downloads only the fixed [Peter Nelson *et al.* Matroid source](https://github.com/apnelson1/Matroid/tree/6f5097d228fb09b4efa6f109ace6523107104753) (Apache 2.0), checking SHA-256 `dc4e0fc891e44935427a77c205df5d4ec65dc6a3bb67304e70fe5847b239988b`. With the cache and archive available, `--archive FILE.tar.gz` instead of `--cache` allows offline replay. Only needed native sources are compiled; no project or third-party matroid proof binaries are required. Our clean run compiled 66 modules (59 from the external source tree) and checked 26 explicit local transitive axiom reports. All reported transitive axiom audits allow only `propext`, `Quot.sound`, and `Classical.choice`. No theorem about common prime factors is used or obtained.


## A finite ambiguity core for real-rooted independence profiles

Return to the [real-rooted recovery problem](matroid-real-root-core.md), where $m$ is the number of noncoloops and $\varepsilon=2\delta-m$. Remove all coloops and all rank-one parallel-pair direct summands. Let the remaining ground size be $m_0$. Let $d=m-2r$ with $r$ the rank *after stripping coloops but before stripping pairs*. Removing a pair decreases $m,r$ by two and one respectively, leaving $d$ unchanged. Set $\mu_0=|F_{\rm core}(-1)|$, using the core **after stripping coloops**; stripping a pair leaves its absolute value unchanged. Then
$$
m_0+d\le2\mu_0,\qquad  m_0\le 2\exp(\varepsilon/2).
$$
Thus bounded excess, not just bounded pair deficit, permits only finitely many genuinely different cores. There is no bound on the number of detached pairs or coloops.

Indeed all connected summands are still real-rooted, because their enumerators multiply. Each remaining summand $C$ has $\mu_C\ge2$ by the topological classification in the linked note (a real-rooted coloopless matroid with top $h$-number one is a sum of parallel pairs). Duality gives $\mu_C=T_C(0,1)=T_{C^*}(1,0)$. A connected matroid has connected dual; here the dual is loopless. The positivity inequality in the first proof thus gives $q_C=\operatorname{rk}(C^*)\le\mu_C$. Summing over nonpair summands yields
$$
(m_0+d)/2=\sum_C q_C\le\sum_C\mu_C\le\prod_C\mu_C=\mu_0 .
$$
If no such summand remains the sum is empty, $m_0=d=0$. The weighted AM–GM estimate of the linked note gives $\mu_0\le(1+\varepsilon/m)^{m/2}\le \exp(\varepsilon/2)$ for $m>0$; $d\ge0$.

**Complete first ambiguity.** At excess six there are precisely **two** possible residual cores in all ranks, not merely two known examples. With the notation of the linked trace proof, $6=2d+T$, $T\equiv d\bmod2$, and $d=0$ would force zero excess. Thus $d=T=2$. The nonzero $y_i$ number at most two, have sum two and squared sum two, so they are exactly $1,1$. The $h$-polynomial therefore contains precisely two factors $1+2t$ and otherwise factors $1+t$; $\mu_0=4$. After stripping pairs the remaining rank is at least two, as those two nonunit factors survive. Hence $m_0=2r_0+2\ge6$, while the bound just proved gives $m_0\le2\cdot4-2=6$. The residual matroid has rank two on six vertices with six missing pairs. Its parallel classes partition six and satisfy $\sum\binom{|C_i|}2=6$, with exactly two possible partitions, $(3,3)$ and $(4,1,1)$. In rank two each partition determines the matroid. Both have the claimed profile. This includes the disconnected and the connected possibility; no longer chain of hidden alternatives appears in larger ranks.

## Independent census and literature status

[Royle–Mayhew](https://doi.org/10.5281/zenodo.6825419) give the catalogue of all 385,370 unlabelled matroids through nine elements, including duals as separate types when nonisomorphic; see the [original paper](https://arxiv.org/abs/math/0702316). We used [Macaulay2's fixed catalogue distribution](https://github.com/Macaulay2/M2/tree/79ddd0bd62629a2357a9d6184a33ff5b87dfc2ca/M2/Macaulay2/packages/Matroids). Its two packed basis-incidence files were processed locally, not redistributed. From each incidence line we recover ranks by hypercube distance to a basis, and check every unit rank-increment and submodularity (at each subset, adjoining all individually rank-preserving elements preserves rank). Rank zero and rank one are generated directly; complementary ranks by matroid duality, exactly as in the library. The Möbius magnitude is computed by the alternating subset sum over *spanning subsets*, not from Tutte positivity. The extremizers are checked by comparing every subset rank to the asserted rank function. This census corroborates the proofs and depends on the published catalogue for completeness.

|ground size|all isomorphism classes|nonempty simple, coloop-free|loopless real-rooted|
|---:|---:|---:|---:|
|0|1|0|1|
|1|2|0|1|
|2|4|0|2|
|3|8|1|3|
|4|17|2|5|
|5|38|5|7|
|6|98|17|12|
|7|306|75|17|
|8|1,724|849|26|
|9|383,172|375,517|39|

Across 3,610 distinct loopless face polynomials, the verifier found no profile with excess below six shared by nonisomorphic matroids. All six ambiguous excess-six profiles through nine elements have exactly two types, as proven above. The independent [small labelled enumeration](verify-matroid-core.py) uses no external catalogue and is a separate check through six elements.

### Exact reproduction

Use a C++17 compiler, Python 3 and SymPy. Downloads are the upstream public data; compare their digests **before** running.

~~~sh
BASE=https://raw.githubusercontent.com/Macaulay2/M2/79ddd0bd62629a2357a9d6184a33ff5b87dfc2ca/M2/Macaulay2/packages/Matroids
curl -fLsS "$BASE/SmallMatroids.txt" -o SmallMatroids.txt
curl -fLsS "$BASE/r4n9.txt" -o r4n9.txt
printf '%s\n' 'b418f9f5c6889b0de4137e235d0ee7d1c510e68b66e8ac23cac3dacbf0ec660c  SmallMatroids.txt' \
  '9a955b38ad7571c76fdca3fe0b9594e5b415629923a83f0b33b477740e6df924  r4n9.txt' | sha256sum -c -
c++ -std=c++17 -O3 verify-matroid-catalogue.cpp -o catalogue-check
./catalogue-check SmallMatroids.txt r4n9.txt > matroids09-output.tsv
python3 check-matroid-catalogue.py matroids09-output.tsv
~~~

[Full catalogue check (C++)](verify-matroid-catalogue.cpp); [exact real-root check (Python)](check-matroid-catalogue.py). The intermediate output digest was SHA-256 662a756005db6ef14c15ff00c7271907e9d8871958bc2591a37a6a18f4609379.

On 2027-01-01, searches for the question number, its wording, “Möbius number / maximal rank / atoms / geometric lattices / Boolean factor” and the Castillo–Samper paper located the original question, Swartz's earlier result and the broken-circuit literature. No explicit later resolution of the question was located in those searches. This is **not** a priority determination: Swartz's positivity already implies the connected bound at once. Nothing here changes the unsolved indices of Erdős #699.
