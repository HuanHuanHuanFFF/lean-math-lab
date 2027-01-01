# Moving-intercept ternary Pascal slices: a phase formula, uniform CLT and the exact variance interval

These are **paper theorems** for a finite digit observable, with a separately identified Lean part and reproducible checks. They address a subtle point not decided by the fixed-slope, fixed-offset CLT: the direction is held fixed, but the intercept can change arbitrarily at every resolution. There is a **single phase variable**, and moving the intercept can fill a gap in the set of limiting variances. The analytic claims here have not been formalized or externally reviewed; literature priority is not established.

Fix positive steps \(u,v\). For \(P=3^m\), take \(k\) uniformly in \([0,P)\), put \(x=uk+s,\ y=vk+t,\ z=x+y\). The translations \(s,t\) are arbitrary nonnegative integers, possibly depending on \(m\); a translated parameter interval is incorporated into them. \(S_m(k)\) counts the outgoing carries from the **lowest \(m\) columns** in the ternary addition \(x+y\); \(c_m\) is the single carry out of the last of these columns. In particular \(S_m\le v_3 {z\choose x}\), but equality need not hold at the upper edge.

Let \(g=\gcd(u,v)\), \(U=u/g,V=v/g,W=U+V\). Let \(A,B,C\) be \(U,V,W\) stripped of their respective powers of 3. Define \(D=V s-U t,\ b_*=(C-A-B)/(2ABC)\), and define an even one-periodic tent with a flat bottom by
\[
 \Phi(\theta)=\max\{-1/3,\ 2/3-3\,\mathrm{dist}(\theta,\mathbb Z)\}.
\]
Our variance formula is
\[
 \mathrm{Var}(S_m)=m/2+b_*\sum_{j=1}^{m}\Phi(D/3^j)+O_{u,v}(1). \tag{1}
\]
The remainder is uniform in *both* translations, including ones much larger than \(P\). The mean is \(m/2+O_{u,v}(1)\) uniformly. Moreover
\[
  \sup_{s,t\ge0}\sup_{a\in\mathbb R}
  \left|\Pr\left(\frac{S_m-m/2}{\sqrt{m/2+b_*\sum_{j=1}^m\Phi(D/3^j)}}\le a\right)
               -\Phi_{\rm G}(a)\right|\longrightarrow0, \tag{2}
\]
where \(\Phi_{\rm G}\) is the usual standard normal CDF (not the tent). For the **full** valuation, both (1) and (2) hold if \(0\le s,t\le LP\) for a fixed \(L\), with constants also depending on \(L\). They are not asserted for arbitrary-size high digits. A uniform lower-tail consequence for the full valuation is given below.

**Full, unbounded high translations.** The [upper-boundary mixture theorem](third-index-high-boundary-mixture.md) gives a uniform quantitative approximation, an exact finite compressed-moment algorithm, and a certified example where the full valuation splits into two macroscopically separated groups.

### What does the phase change?

Let \(\lambda_0=1/2+(2/3)b_*\), the fixed-offset variance from [the unshifted-ray calculation](third-index-variance-spectrum.md). For one fixed direction, the set of attainable limiting normalized variances over varying translations is the entire closed interval with endpoints
\[
       \lambda_0,\qquad 3/4-\lambda_0/2 .
\]
In particular the reduced steps \((1,2)\) have fixed-offset variance \(1/6\), **but** allowing translations produces every value in \([1/6,2/3]\). It does not change the mean coefficient \(1/2\) or destroy Gaussianity. Directions with \(\lambda_0=1/2\) are exactly phase-insensitive at this order. Across all directions the union for moving translations is \([1/6,5/6)\), whereas fixed translations leave an open gap \((1/6,13/42)\).

Proof: the tent lies in \([-1/3,2/3]\). With \(D=0\), every term is \(2/3\). Put the lowest \(\lfloor\alpha m\rfloor\) ternary digits of \(D\) equal to zero and all remaining \(m-\lfloor\alpha m\rfloor\) digits to one. For the first block the terms equal \(2/3\); after \(j\) more digits the phase is \((1-3^{-j})/2\), with limiting value \(-1/3\) (in fact this begins at the first new digit). Hence the average tends to \(\alpha-1/3\). Every such \(D\) is achieved as \(Vs-Ut\) with \(0\le t<V\), \(s=(D+Ut)/V\) nonnegative: use coprimality of \(U,V\) only to choose the fixed residue of \(t\). These offsets are \(O_{u,v}(P)\). The global union follows from \((1,2)\) and \((1,3^r)\), whose fixed-offset coefficients increase to \(5/6\).

### Proof of the mean and a finite concentration inequality

Write \(d_m(w)\) for the sum of the first \(m\) ternary digits of \(w\). Summing the digit conservation laws, including the terminal carry, gives
\[
 Z:=d_m(x)+d_m(y)-d_m(z)=2S_m+c_m. \tag{3}
\]
For an affine coordinate \(ak+b\), let \(r=\min(m,v_3(a)), h=m-r\). The first \(r\) digits are fixed, and the remaining \(h\) digits are jointly uniform independent ternary digits **within that coordinate**. This is the bijectivity of the unit affine map on the shorter residue block, with each residue attained \(3^r\) times. In particular \(\mu_{a,b}:=\mathbb E d_m(ak+b)=d_r(b)+h\) and its centered moment generating function is \(M(\theta)^h\), where \(M(\theta)=(1+2\cosh\theta)/3\). [An additional Lean certificate](PascalThreeConcentration.lean) bounds the finite signed triple exponential moment by the corresponding single-trit transform at the third power, raised to the block length; the sharper mixed-depth Hölder bound and its exp simplification below are paper deductions. These coordinate marginals need not be jointly independent across coordinates. The exact digit identity and marginal generating functions over any commutative semiring are [Lean-checked](PascalThreeMoments.lean).

Put \(\mu=\mu_{u,s}+\mu_{v,t}-\mu_{u+v,s+t}\), and \(H=h_u+h_v+h_{u+v}\). Hölder with exponents 3,3,3 gives
\[
 \mathbb E e^{\theta(Z-\mu)}\le M(3\theta)^{H/3}\le e^{H\theta^2}.
\]
Indeed \(M(w)\le e^{w^2/3}\) by termwise comparison of the even power series (\(2\cdot3^{n-1} n!\le(2n)!\) for \(n\ge1\)). Thus if \(H>0\), each one-sided deviation \(Z-\mu\ge a\) or \(\le-a\) has probability at most \(e^{-a^2/(4H)}\) for \(a\ge0\). If \(H=0\), \(Z\) is constant. The mean of \(S_m\) is \((\mu-\mathbb E c_m)/2=m/2+O_{u,v}(1)\), since each frozen digit contributes at most one unit of bias relative to its central digit. As \(S_m\le v_3\), the proportion with the full valuation at most \(\delta m\) decays exponentially in \(m\) for every fixed \(\delta<1/2\), uniformly over all translations. For bounded scaled translations \(\delta>1/2\) gives proportion tending to one. For fixed depth the sharper exponential rate and polynomial factor are [different results](third-index-sharp-envelope.md).

### Proof of (1): why one phase, not three?

For \(i\ge0\) set \(p=3^{i+1}\), \(G(t)=\lfloor3\{t\}\rfloor-1\). A centered digit of a unit progression with step \(a\) and offset \(b\) is \(G((ak+b)/p)\). Its conditional expectation given the lowest \(i\) input digits is zero, since the new input digit permutes the three output digits. Hence distinct free input levels are pairwise orthogonal, even across two coordinates. Strip the fixed digits off each coordinate before aligning their input levels. Each nonconstant marginal digit has variance \(2/3\).

At equal input level the discrete expectation of the product of two digits, for unit steps \(a,c\) and offsets \(b,d\), differs by \(O((a+c)/p)\) from
\[
 I=\int_0^1 G(az+b/p)G(cz+d/p)\,dz.
\]
The uniform grid sees a bounded step function with at most \(3(a+c)+O(1)\) jumps, independently of the offsets. Put \(g'=\gcd(a,c)\). Fourier orthogonality gives
\[
 I=\frac{g'^2}{ac}\,\Phi\!\left(\frac{(c/g')b-(a/g')d}{p}\right).
\]
For detail, \(G\) has zero constant coefficient, and its \(n\)-th Fourier coefficient is \(-3/(2\pi\mathrm i n)\) if \(3\nmid n\), zero otherwise, by its three jumps. Pair equal Fourier frequencies using \(L^2\) inner products. Surviving frequencies are indexed by \(h\ne0,\ 3\nmid h\) and the resulting series is absolutely convergent. With the factor \(g'^2/(ac)\) removed it is \(9/(4\pi^2)\sum_{3\nmid h,h\ne0}e^{2\pi\mathrm i h\theta}/h^2\), or \((9/2)(B_2(\{\theta\})-B_2(\{3\theta\})/9)\), \(B_2(x)=x^2-x+1/6\). Evaluating the three intervals yields exactly the tent above.

To recombine the coordinates without spuriously giving each pair its own phase, take any original steps \(a_0,c_0\) among \(u,v,u+v\), with offsets \(b_0,d_0\), and let \(r_a=v_3(a_0),r_c=v_3(c_0),r_g=v_3(g)\). After stripping, the steps are \(a=a_0/3^{r_a},c=c_0/3^{r_c}\); their gcd is \(g'=g/3^{r_g}\), since *each* pair of original steps has gcd \(g\). The offsets become \(b=\lfloor b_0/3^{r_a}\rfloor,d=\lfloor d_0/3^{r_c}\rfloor\). Thus
\[
 (c/g')b-(a/g')d=\frac{(c_0/g)b_0-(a_0/g)d_0}{3^{r_a+r_c-r_g}}+O_{u,v}(1)
                   =\frac{\pm D}{3^{r_a+r_c-r_g}}+O_{u,v}(1).
\]
The tent is even and Lipschitz, so the errors after division by \(3^{i+1}\) sum to \(O_{u,v}(1)\). A fixed shift of the scale indices, or finitely many unavailable digits at the top of a coordinate, costs only \(O_{u,v}(1)\), irrespective of \(D\). Summing equal-level covariances therefore gives the same phase sum for all three pairs, with respective prefactors \(1/(AB),1/(AC),1/(BC)\). The three diagonal contributions total \(2m+O_{u,v}(1)\). Expanding \(\mathrm{Var}(Z)\) with signs \(+,+,-\) yields (1) for \(\mathrm{Var}(Z)/4\).

It remains to remove \(c_m\) at an **\(O(1)\)** cost, not merely \(O(\sqrt m)\). As a function of \(k/P\), \(c_m\) is the difference of the floors of the three affine forms \(z/P,x/P,y/P\); it has bounded size and \(O_{u,v}(1)\) jumps. Given the first \(i+1\) input digits, the remaining grid is evenly spaced with mesh \(3^{-(m-i-1)}\) and arbitrary displacement inside each cell. Therefore the conditional mean of \(c_m\) differs from its unconditional mean by \(O_{u,v}(3^{-(m-i-1)})\). Multiply this bound by the bounded centered digit innovation at level \(i\), and sum the geometric series to get \(\mathrm{Cov}(Z,c_m)=O_{u,v}(1)\). This proves (1). Under bounded scaled offsets only \(O_{u,v,L}(1)\) high columns occur, and each of their outgoing carries is a bounded step function of \(k/P\) with \(O_{u,v}(1)\) jumps. The same argument applies to their sum.

### Proof of (2): a triangular-array martingale, not independence across coordinates

Let \(\mathcal F_i\) reveal the lowest \(i\) input digits. Group the active centered output digits of the three **stripped** coordinates by their common free input level \(i\), with signs \(+,+,-\), obtaining \(Y_i\). Then \(Z-\mu=\sum_iY_i,\ |Y_i|\le3,\ \mathbb E[Y_i|\mathcal F_i]=0\). Write \(V_i=\mathbb E[Y_i^2|\mathcal F_i]\). As a function of \(w=(k\bmod 3^i)/3^i\), \(V_i\) has \(O_{u,v}(1)\) jumps and is bounded by 9: for each candidate next digit the only previous-digit dependence from a unit coordinate is through \(\lfloor a w+b/3^i\rfloor\bmod3\), with \(a\) its fixed stripped step. This holds uniformly even for huge \(b\). For \(j>i\), conditional on \(\mathcal F_i\), the prefix entering \(V_j\) again ranges over a uniform displaced grid of mesh \(3^{-(j-i)}\). Thus \(|\mathbb E[V_j|\mathcal F_i]-\mathbb E V_j|=O_{u,v}(3^{-(j-i)})\). In particular \(\mathrm{Var}(\sum_i V_i)=O_{u,v}(m)\).

Set \(s_m^2=\mathrm{Var}(Z)=\sum_i\mathbb E V_i\). Formula (1) and the [endpoint bounds](third-index-variance-spectrum.md) give \(s_m^2\ge(2/3)m-O_{u,v}(1)\). Consequently \(\sum V_i/s_m^2\to1\) in \(L^2\), uniformly over all translations. The conditional Lindeberg condition for \(Y_i/s_m\) is automatic from boundedness. Apply the standard [triangular-array martingale CLT, Theorem 4 in Lalley's notes](https://galton.uchicago.edu/~lalley/Courses/383/Lindeberg.pdf). This proves convergence along **every** sequence of offsets, even if the variance coefficient has no limit; normalization uses the actual phase sum. Uniformity over offsets follows by contradiction (otherwise select a bad subsequence); uniformity in the CDF argument follows from continuity of the limiting CDF. The bounded end carry, mean correction, and bounded scaled high-digit case are already accounted for. No independence of \(Y_i\) is claimed.

**Evidence.** [Finite exact checks](verify/translated-pascal-variance.py), [replay transcript](verify/translated-pascal-variance.txt). The integral was checked against exact rational breakpoint integration, independent of its Fourier derivation. Finite corrected variances in that script are diagnostics only, not an empirical proof of the CLT. See also the full [sharp fixed-depth result](third-index-sharp-envelope.md); a central limit theorem by itself does **not** prove fixed-depth sharpness. No global Erdős #699 case is resolved by this analysis.
