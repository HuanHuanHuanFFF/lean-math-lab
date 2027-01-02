# The pressure law on genuine cubic-shell rows at shrinking physical windows

Instead of choosing an exponent from an arbitrarily long interval **after** fixing a width, count ordinary rows in \([X,2X)\) at width \(n^{1-\delta}\). The two limits cannot be exchanged using Benford's theorem. We obtain a different proof on the actual sparse row set
\[
 {\cal C}=\{n=2^h u:\ u\text{ odd},\ 3u^3<2^h\}.
\]
This is the [existing cubic necessary shape](cubic-shell-local-depth.md) from the \(i=3\) analysis; membership alone is not a counterexample condition. In particular it is not legitimate to infer the same lower bound after imposing *every* additional external necessary condition.

**Theorem.** Fix one of \(p=3,5\), \(2\le i\le p\) (in particular \(i=3\)), a rational \(0<\theta=A/B<1/2\) in lowest terms, a constant \(C>0\), and an integer \(d\ge1\). On each single actual row put
\[
 S(n)=v_p\binom ni,\qquad
 V(n)=\min_{\substack{i<j\le n/2\\|j-\theta n|\le C n^{1-\delta}}}v_p\binom nj .
\]
An empty minimum is infinite. Let \(E_d(X)\) count \(n\in{\cal C}\cap[X,2X)\) with \(S(n)-V(n)\ge d\). Let \(\Lambda\) be the finite [rational-ray pressure](pascal-ray-pressure.md), \(P(s)=\log\Lambda(e^s)\), and set
\[
 \gamma=1-\log_p\Lambda(1/p),\quad
 \beta=P'(-\log p),\quad
 t_*\Lambda(t_*)=1,\quad s_*=-\log_p t_*,\quad
 \delta_*=\frac{1-s_*}{4\gamma}.
\]
For every **fixed** \(0<\delta\le\delta_*\), including the right endpoint,
\[
              E_d(X)\asymp X^{1/4-\delta\gamma}.
\]
For every fixed \(0<\delta\le1/4\) there is the upper bound
\[
 E_d(X)\ll p^{-d}X^{1/4-\delta\gamma}+X^{s_*/4}.
\]
The displayed upper constant is uniform in integer \(d\ge1\). A matching lower bound \(\gg p^{-d} X^{1/4-\delta\gamma}\) holds for each fixed \(d\) throughout \(0<\delta<1/(4(1+\beta))\), with a threshold in \(X\) which may depend on \(d\). Consequently, **strictly below** \(\delta_*\), the conditional proportion of rows with shortfall at least \(d\) among rows with shortfall at least one has liminf/limsup comparable to \(p^{1-d}\), uniformly in the fixed \(d\). On these exceptional rows the two actual depths typically both grow like \(\beta\delta\log_p X\). Loss of the full reference power in this experiment almost never means loss of the prime itself. No independence of different bases and no hypothesis on binary/p-adic digit randomness occur.

Some indicative constants (the checker bounds each defining root by rationals):

| \(p,\theta\) | \(\gamma\) | \(s_*\) | \(\delta_*\) |
|---|---:|---:|---:|
| \(3,13/40\) | .278564 | .759295 | .216023 |
| \(5,31/156\) | .265209 | .767096 | .219548 |
| \(3,1/3\) | .410656 | .695869 | .185150 |
| \(5,1/5\) | .402727 | .698876 | .186928 |

For example width \(n^{4/5}\) lies in the matching regime for \(13/40\) at three and \(31/156\) at five. The *proportion* among the \(\asymp X^{1/4}\) shell rows is \(\asymp X^{-\delta\gamma}\), not the raw row count.

## Why the two thresholds are in the right order

The pressure of the primitive digit graph is strictly log-convex in its exponential parameter, that is, \(P\) is strictly convex. Indeed Hölder applied to the two positive Perron eigenvectors gives the convexity inequality rowwise. Equality forces the two edge systems to differ only by a constant and a vertex coboundary in their logarithms, by equality in Hölder and irreducibility. The self-loops of cost zero and cost one rule out equality for distinct parameters. Also \(\Lambda(1/p)<p=\Lambda(1)\), so \(1/p<t_*<1\) exists uniquely by positivity and monotonicity. Taking chords of \(P\) at \(-\log p,\log t_*,0\) gives
\[
  \frac1{4(1+\gamma)}<\delta_*<\frac1{4(1+\beta)} .
\]
In particular the counting argument below genuinely goes beyond a uniform worst-cell discretization. We do not claim optimality of \(\delta_*\) as an arithmetic transition.

## Mesh, arithmetic tails, and a positive-cost stopping line

Write \(M=2^h,\ N=X/M\). A nonempty shell layer has \(N\ll X^{1/4}\) and \(N>1/2\); successive nonempty scales form a subset of a geometric progression. Upper estimates may enlarge the odd-part range to all \(n=Mu\in[X,2X)\). For \(R\ge1\), \(S(n)\ge R\) means \(n\) lies in one of at most \(i\) residue classes modulo \(p^{R+\nu}\), \(\nu=v_p(i!)\): among \(n,\ldots,n-i+1\) at most one term is divisible by \(p\). This observation includes \(p=i\); the extra factorial depth \(\nu\) must not be dropped. Each residue is one progression in \(u\) since \(p\nmid M\). In any interval of length \(O(Xp^{-\ell})\) the count is therefore \(O(Np^{-\ell-R}+1)\).

Take \(k=\lfloor\delta\log_p X\rfloor\). At any \(0\le\ell\le k\) use the single scale \(Q_\ell=p^{\lfloor\log_p X\rfloor-\ell}\), \(x=\lfloor n/Q_\ell\rfloor\). For every column in the window its prefix \(y=\lfloor j/Q_\ell\rfloor\) differs from \(\lfloor Ax/B\rfloor\) by \(O(1)\). Set \(w=v_p\binom xy\), discarding impossible prefixes. Appending suffixes cannot cancel an existing high-prefix borrow, so \(w\le v_p\binom nj\). The [previous affine pressure estimate](pascal-ray-pressure.md) gives \(\sum z^w\ll\Lambda(z)^\ell\) at every fixed \(z\in[1/p,1]\), and also in a neighborhood of \(1/p\). The sum includes the boundedly many translations. Boundedly many very small \(\ell\) can alternatively be treated separately.

Let \(L=\lfloor\log_p N\rfloor\) (handle \(N<1\) by a direct constant). Rows with \(S>L\) lie in \(O(1)\) positions at a given binary scale, **regardless of the actual maximum depth**. If \(S=R\le L-k\), use \(\ell=k\): the nonconstant lattice-bound term dominates the \(+1\). Sum first over \(R\ge w+d\) and then over prefixes. These rows number \(O(Np^{-k-d}\Lambda(1/p)^k)\).

For the residual depths \(\max(1,L-k+1)\le R\le L\), use the adaptive prefix length \(\ell=L-R\). Each prefix cell and each possible depth residue now contribute only \(O(1)\) rows; the prefix must satisfy \(\ell+w\le L-d\). A single-length Markov inequality followed by summing blindly over lengths would insert a spurious logarithm. Instead we claim
\[
 \sum_{0\le\ell\le L}\#\{\text{candidate prefixes of scale }\ell:
                                  \ell+w\le L\}\ll t_*^{-L}.
\]
For ordinary graph paths give each edge the strictly positive integer cost \(1+g\in\{1,2\}\). At \(t_*\) the matrix of edge weights \(t_*^{1+g}\) has Perron root **one**. Conjugate by its positive eigenvector to obtain a Markov chain on the labelled edges. From any initial vertex, words of **exact** total cost \(r\), regardless of length, have pairwise disjoint cylinders (cost strictly increases). Each such cylinder has probability between constant multiples of \(t_*^r\); their number is \(O(t_*^{-r})\). Summing over costs \(0\le r\le L\) is a geometric series, not \(L\) equal terms.

To apply this to translated prefix pairs, resolve \(x\bmod B\) and shift the quotient by a fixed integer to make both factorial inputs nonnegative affine functions; the finitely many boundary values cost \(O(L+1)\). The quotient has at most \(\ell+O(1)\) digits. Pad it to exactly \(\ell+b\), with the **same** fixed \(b\) throughout. Higher flush carries are nonnegative and can be ignored in an upper bound; the cost ceiling only grows by \(b\). Before first entering an ordinary interval state a translated word has just \(O(1)\) possibilities per length, as in the affine pressure proof (bounded distance from finitely many scaled cutpoints). A first entry at step \(j\) has only \(O(1)\) prefixes, already costs at least \(j\), and contributes \(O(t_*^{-(L+b-j)})\) possible completions. Sum over \(j\) geometrically, allowing also the \(O(L+1)\) words never entering. This proves the claim including bounded offsets. Summing \(N\) and \(N^{s_*}\) over geometric binary layers now proves the upper theorem; the \(O(\log X)\) endpoint count is absorbed.

## Lower bound on actual rows (no random orientation assumption)

Pick \(M\) the least power of two greater than \((3(2X)^3)^{1/4}\). Then \(N\asymp X^{1/4}\); *all* its odd multiples in \([X,2X)\) lie in the genuine shell. Use \(Q=p^{\lfloor(1-\delta)\log_p X\rfloor-b_0}\) with fixed \(b_0\) large enough that \(\theta Q<C X^{1-\delta}\). Retain prefix cells with \(x=Bq,\ y=Aq\) lying wholly inside \([X,2X)\). For every \(n\) in such a cell, \(j=Qy\) is legal for large \(X\) and has **exact** depth \(w=v_p\binom xy\) (the suffix is zero). We can keep an entire aligned base-\(p\) block of \(q\)'s of length \(p^{k-O(1)}\): the interval for \(q\) has length comparable to \(X/Q\), so a bounded leading digit restriction suffices. The free low digits followed by a bounded leading word and bounded flush have total \(p^{-w}\) weight \(\asymp\Lambda(1/p)^k\). By exponential tilting at \(1/p\) all but an exponentially small part of this weight has \(|w/k-\beta|\le\eta\).

Impose the **one** trailing class \(n\equiv1\bmod p^{w+d+\nu}\), which guarantees \(S(n)\ge w+d\) for \(i\ge2\). The odd \(u\) in each prefix interval have spacing \(2p^{w+d+\nu}\). Hence their number is \(\gg Np^{-k-w-d}\) whenever \(N p^{-k-(\beta+\eta)k-d}\to\infty\), i.e. \(\delta<1/(4(1+\beta+\eta))\). The prefix cells are disjoint even though their trailing moduli differ. Sum over them and take \(\eta\) sufficiently small. This also proves \(\#{\cal C}\cap[X,2X)\asymp X^{1/4}\) by dropping both prefix and residue restrictions.

For the typical depths in the strict matching regime, the entire adaptive tail is \(o(E_1(X))\). In the fine-mesh term, Chernoff tilt at \(1/p\) makes prefixes with \(|w/k-\beta|>\eta\) exponentially negligible. Given such a usual \(w\), a large \(S/k\) above \(\beta+2\eta\) costs an additional \(p^{-\eta k+O(1)}\). A low minimum \(V/k<\beta-\eta\) forces a low prefix on the minimizing column. Finally \(V<S\) on the event of interest. These give convergence in conditional probability of both normalized depths without assuming a local limit theorem.

**Independent finite checks.** The [replay](verify/cubic-shell-moving-rows.py) computes interval minima by an endpoint-constrained digit recursion, then independently compares against *every direct binomial* on 21,318 small intervals. It separately checks actual odd-part membership by brute force and records observations for \(X=10^5,10^8,10^{12}\). At the largest shelf there are 447 actual rows: for the two example directions at width \(\lfloor n^{4/5}\rfloor\), 46 and 86 respectively lose at least one reference exponent, but only 4 and 3 lose at least three. Neither these small counts nor the asymptotic constants were inferred from a fitted plot. [Lean](PositiveCostCut.lean) isolates the exact-cost superharmonic recurrence; the pressure exponent, shell asymptotics and the digit-minimum checker are not claimed formally certified. No general common-prime witness is computed.