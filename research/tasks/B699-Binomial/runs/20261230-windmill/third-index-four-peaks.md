# At most four Gaussian branches, and four are necessary

The [unbounded-upper-offset theorem](third-index-high-boundary-mixture.md) expresses the full ternary valuation as a mixture with at most \(2(u+v)+1\) preliminary plateaus. There is a **sharp bound independent of the direction**: for every fixed pair of positive steps \(u,v\), four Gaussian components suffice to the same \(O_{u,v}(\log^2(m+2)/\sqrt m)\) Kolmogorov accuracy, uniformly in arbitrarily large translations. Already \(u=v=1\) needs four separated components. This is a global statement about the geometry of one fixed ternary observable. It does not narrow the original Erdős conjecture.

### Why only four?

Use the notation of the companion note. The three high quotients \(\lfloor x/P\rfloor,\lfloor y/P\rfloor,\lfloor z/P\rfloor\), \(P=3^m\), increase by at most \(u,v,u+v\), respectively, across the block. For an integer \(q\ge1\), the digit-sum jump at \(q\) is
\[
 \tau(q)-\tau(q-1)=1-2v_3(q).
\]
Choose \(B\) with \(3^B>u+v\). In the range of each high quotient, at most one crossed integer is divisible by \(3^B\). All its other digit-sum jumps are bounded by \(2B+1\). Split the parameter interval at the crossing of each of these at most three exceptional integers. On every resulting interval the exact full-boundary correction \(H=\tau(\lfloor x/P\rfloor)+\tau(\lfloor y/P\rfloor)-\tau(\lfloor z/P\rfloor)\) stays within \(O_{u,v}(1)\) of a representative value \(H_j\). When an integer jump falls between grid points, use the first grid point after the crossing; intervals with zero grid mass are simply omitted. Apply the previous theorem, merging its elementary plateaus within each of these at most four groups. A bounded change of center in an unscaled Gaussian of width \(\asymp_{u,v}\sqrt m\) changes its CDF uniformly by \(O_{u,v}(1/\sqrt m)\). Thus the four-group approximation has the claimed rate. The number four is uniform; the implied error constant is not.

### An actual four-peak ordinary-binomial family

Put \(P=3^m,\ a=\lfloor P/4\rfloor,\ b=P-a\). Choose integers \(h\ge1,\ L>h\), and
\[
 Q_x=3^h,\qquad Q_z=3^L,\qquad Q_y=Q_z-Q_x .
\]
On \(0\le k<P\) use the two summands \(x=PQ_x-a+k,\ y=PQ_y-b+k\). Their steps are both 1. The three exceptional thresholds occur at \(a,\lceil P/2\rceil,b\). On the four successive parameter segments the **exact** high correction to twice the valuation is
\[
      H=2h-1,\qquad 0,\qquad 2L-1,\qquad 2(L-h).
\]
Indeed the first high quotient crosses \(Q_x\), the sum crosses \(Q_z\), and the second crosses \(Q_y\). Just before these crossings the digit sums are respectively \(2h,2L,2L-1\); just after they are \(1,1,2(L-h)\). The finite four-height identity is [Lean-checked](PascalThreeFourPeaks.lean), and the bridge to ordinary binomials is [Lean-checked separately](PascalThreeHighBoundary.lean). The probabilistic consequences below are paper deductions.

Take \(h=m,\ L=3m\). The normalized full valuation \(v_3{z\choose x}/m\) converges to the uniform distribution on \(\{1/2,3/2,5/2,7/2\}\). In spatial order the four values are \(3/2,1/2,7/2,5/2\). All four component widths before dividing by \(m\) are \(\asymp\sqrt m\) whereas their centers are separated by \(\asymp m\). Therefore no approximation with three such Gaussian components can have vanishing Kolmogorov error. Even allowing the three approximating components arbitrary widths cannot produce this weak limit: along a subsequence each nonvanishing-weight component of a tight mixture converges to either a point or a genuine Gaussian; a discrete four-atom limit allows no genuine Gaussian and at most three atoms. Taking \(h,\ L-h\) of order \(\sqrt m\) instead gives four overlapping normals with distinct limiting centers for generic choices of their ratios.

### Rigidity of genuinely four-way splitting

There are restrictions on the component weights; four Gaussians with arbitrary weights and locations cannot be inferred. Suppose all three exceptional heights \(t_x,t_y,t_z\) tend to infinity and the three thresholds lie in \([0,1]\) at asymptotically distinct locations. These hypotheses are necessary if four groups of positive mass stay separated by an unbounded amount in unscaled height. Write \(J_x,J_y,J_z\) for the crossed integers. Then \(J_z=J_x+J_y\) for all sufficiently large \(m\). Indeed, writing the spatial thresholds as \(\theta_x=(J_x-s/P)/u,\theta_y=(J_y-t/P)/v,\theta_z=(J_z-(s+t)/P)/(u+v)\), the difference \(J_z-J_x-J_y\) has magnitude at most \(u+v\), but it is divisible by arbitrarily high powers of 3.

Thus \(\theta_z=(u\theta_x+v\theta_y)/(u+v)\); the two **interior** spatial weights have ratio \(v:u\) if \(\theta_x<\theta_y\), or \(u:v\) if reversed (exact for continuous lengths, limiting for grid weights). For example the equal two middle quarters in the construction above were not an accident. If \(t_x<t_y\), then \(t_z=t_x\), and if \(t_y<t_x\), then \(t_z=t_y\). In either case two of the four centers agree up to \(O_{u,v}(1)\): the \(+t_z\) jump cancels the smaller negative summand jump. Consequently four diverging heights require \(t_x=t_y=h\) and a larger \(t_z=L\), with both \(L-h\) and \(|L-2h|\) diverging as well; the jump sizes in the full valuation are \(-h,+L,-h\), up to bounded errors. This explains the equal input heights and unequal sum height in the example. Conversely the displayed construction gives four separated centers if \(h,L-h,|L-2h|\) all diverge, and four macroscopically separated *Gaussian components* if these separations dominate \(\sqrt m\). Bounded geometric errors cannot justify claiming four resolved peaks at much smaller separation.

### A criterion for a single Gaussian under an arbitrary sequence of shifts

Let \(H(k)\) be the actual signed high correction, \(s_m\asymp_{u,v}\sqrt m\) the phase-dependent standard deviation of the signed lower statistic \(Z\), \(\mu=\mathbb EZ\). The existence of **some** centering and scaling under which the full valuation has a standard normal limit is equivalent to the existence of constants \(h_m\) with
\[
                  (H(k)-h_m)/s_m\ \longrightarrow\ 0
                  \quad\text{in probability}.
\]
If this holds, use center \((\mu+h_m)/2\) and scale \(s_m/2\). Conversely apply the uniform four-component approximation along subsequences. For a normal limit, any candidate scale must be comparable to \(s_m/2\): if much smaller, an interval of bounded normalized length receives vanishing mass (the component densities are uniformly bounded at the original scale); if much larger, every surviving component shrinks to a point and there are at most four points. Along a comparable-scale subsequence, tightness bounds all nonvanishing-weight normalized centers. Pass to limits of weights, centers and common width. A finite location mixture of normals of common width can equal a single normal only if its location distribution is a point and its width equals the target width: the characteristic functions imply the finite location distribution would itself be a Gaussian if the target is wider, and are incompatible with bounded characteristic functions if the target is narrower. Thus the candidate scale divided by \(s_m/2\) tends to 1, and taking \(h_m\) to be twice its center minus \(\mu\) yields the asserted convergence in probability. No assertion is made that the full **variance-based** implicit normalization is safe when components of vanishing mass are sent arbitrarily far away.

Cross-check: [exact-moment/plateau program](verify/ternary-ray-exact-moments.py). The quantitative mixture proof and the at-most-four classification are paper results, not claims of Lean certification of a CLT.
