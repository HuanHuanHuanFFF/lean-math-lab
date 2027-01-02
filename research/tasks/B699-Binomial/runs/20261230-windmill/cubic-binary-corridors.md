# Fixed binary suffixes in odd as well as even Pascal columns

Write \(n=2^a u\) with \(u\) odd. Fix a rational number \(b\) of odd
denominator, a constant \(C\), and \(\beta>1/5\). Among the original
\(i=3,\ 4\le j\le n/2\) pairs satisfying
\[
                  v_2(j-b)\ \ge\ \beta a-C,                        \tag{1}
\]
only finitely many can lack a common prime at least 3. In particular \(b\)
may be **odd**, and there are no restrictions on the odd part or on the real
slope \(j/n\). For example, this applies to integer columns ending in
sufficiently many binary ones (\(b=-1\)). The suffix is fixed in advance;
choosing \(b=j\) separately for each pair is not allowed. This paper
finiteness theorem uses [Plasma AI's fixed-curve result](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_curves);
it is not an effective cutoff or a complete case of Erdős 699. We take
\(v_2(0)=+\infty\).

There are two different critical exponents:

* **Unknown, unrestricted odd part:** \(1/5\) is approached uniformly, and
  is sharp for the single-polynomial jet criterion below when \(b\ne0\).
* **Fixed odd part** (in particular \(n=2^a\)): \(1/6\) is approached for
  every fixed \(b\), also sharp for the corresponding nonzero-center
  single-polynomial criterion. These are not optimality claims about the original problem.
* **Exactly \(b=0\):** a special sextic beats the universal criterion:
  \(v_2(j)\ge a/6\) excludes every bad pair, effectively, for every odd part,
  without an external curve theorem. See the [paper and full Lean proof](cubic-opposite-sextic.md).

## 1. An integer lattice that works at both ends of the odd part

Use the degree-\(6s\) [five-point form space](cubic-auxiliary-directions.md)
\(V_s\) with original row multiplicities \(3s,2s\), and write
\(A(n)=(n-1)^3(n-2)^2\). Impose multiplicity \(s\) also at the affine point
\(O=(n,j)=(0,0)\); call the result \(W_s\). Its dimension is
\[
 d_s=3s(s+1)+1-\binom{s+1}2=\tfrac52s(s+1)+1
\]
by the [hexagon origin filtration](cubic-jet-hexagon.md). The lower bound
needed for existence follows even by simply counting the extra conditions.
For every fixed rational form \(G\), the original two row divisibilities
on bad pairs imply \(A(n)^s\mid M G(n,j,1)\) for a fixed integer \(M\)
after clearing coefficients. Also \(v=u/\gcd(u,3)\) divides \(n,j\) at
a bad pair, so \(v^s\mid M G(n,j,1)\) on \(W_s\).

At \((0,b)\), write \(G(n,j,1)=\sum c_{i\ell}n^i(j-b)^\ell\).
Kill coefficients with \(i+\beta\ell<s\); call this the **jet criterion**.
On (1), every remaining term has 2-adic valuation at least \(as-O_{G,C}(1)\).
The fixed rational denominator of \(b\) causes no varying loss. On a bad
pair \(4\mid n\); hence \(v_2(A(n))=2\), and every odd prime dividing \(n\)
is coprime to \(A(n)\). Combining the three divisibilities gives
\[
               \frac{G(n,j,1)}{n^s A(n)^s}\in M'^{-1}\mathbb Z             \tag{2}
\]
for a fixed \(M'\). This combination is why the answer is uniform in \(u\);
no factorization of arbitrary integers is used in choosing the form.

The quotient is bounded at the real place on the entire legal interval,
since numerator and denominator have the same degree \(6s\) and
\(A(n)\asymp n^5\). Put
\(D_0=N(N-T)^3(N-2T)^2\) in homogeneous row/column coordinates \(N,J,T\).
The form \(D_0^s\) always satisfies both sets of conditions and its
quotient in (2) is 1. An independent second form, fixed before seeing
the pair, forces the pair onto one of finitely many **nonzero fixed
polynomial** levels \(G(n,j,1)-c\,n^s A(n)^s=0\). The fixed-curve theorem
applies to each level. As in the [original integrality note](cubic-auxiliary-directions.md),
the strict-half-row endpoint in that theorem can be removed by the first
row divisibility. Without that external theorem we still obtain
containment in finitely many fixed curves, not just a numerical pattern.

## 2. Finite-degree staircases and a sharp obstruction for this method

At \(\beta_s=s/(5s-1)\), the number of required suffix cancellations is
\((5s-1)+\sum_{i=1}^{s-1}5(s-i)=5s(s+1)/2-1=d_s-2\).
Therefore a second form exists for this rate at every rational \(b\).
Let \(s\) increase to obtain (1) for every strict \(\beta>1/5\). If \(u\)
is fixed or ranges over a fixed finite list, omit the origin cut; (2)
still holds by absorbing its bounded odd-part factor. The very same count
with 6 instead of 5 and \(\dim V_s=3s(s+1)+1\) gives the stronger rates
\(\beta_s=s/(6s-1)\).

Here is why one cannot lower these finite-degree rates *within the stated
jet test* at a nonzero \(b\). On the affine line \(n=0\), the coefficients
of \(j^{6s}\) and \(j^{6s-1}\) in \(G(0,j,1)\) are \(c,0\) respectively:
at \(n=1,2\), the restrictions are \(c j^{3s}(j-1)^{3s}\) and
\(c j^{2s}(j-1)^{2s}(j-2)^{2s}\); the next coefficient is affine in \(n\)
and takes values \(-3sc,-6sc\). With the origin cut and any
\(\beta<s/(5s-1)\), a nonzero restriction would have to be
\(c j^s(j-b)^{5s}\). Its next coefficient is \(-5sbc\ne0\), a contradiction.
Without the origin cut use \(c(j-b)^{6s}\) at \(\beta<s/(6s-1)\) instead.
Thus \(N\) divides \(G\). The residual loses one degree but none of the five
marked multiplicities. Restrict successively to rows 1,2,1,2,1; at each step
the prescribed zeros exceed the remaining degree on that line. This peels
the line factors and yields \(G=D_0 H\) with \(H\in V_{s-1}\).
At \((0,b)\) the stripped factor is \(n\) times a nonvanishing unit, so the
criterion descends with \(s-1\); at the origin one order is also stripped
when it is prescribed. Inductively only \(D_0^s\) survives below threshold.

At equality with the finite-degree rate, the leading restriction has at
most one degree of freedom: the two available coefficients multiplying
\(j^s(j-b)^{5s-1}\) (or just \((j-b)^{6s-1}\)) satisfy the nontrivial
next-coefficient relation. Its kernel has dimension one by the lower-level
threshold. Thus exactly two forms survive. This is a statement about a
precise rational vector space, not a lower bound on the number of genuine
counterexamples or a claim that every method must fail at \(1/5\).

## 3. A continuous tradeoff between a real prefix and a binary suffix

There is a useful strengthening when real information and a lower bound
on the odd-part size are simultaneously available. Put
\(\theta=\log u/\log n\), and define on \(0\le\theta\le1/4\)
\[
 c(\theta)=
 \begin{cases}1/6-\theta^2&0\le\theta\le1/6,\\
 2\theta-7\theta^2&1/6\le\theta\le1/4.
 \end{cases}
\]
Fix rational \(\rho,b\), a real constant \(C>0\), and fixed exponents
\(0\le\delta,\gamma\le1\), not both zero. Impose
\[
 |j/n-\rho|\le C n^{-\delta},\qquad |j-b|_2\le C n^{-\gamma}.
\]
There are only finitely many bad pairs obeying
\(\delta+(1-\theta)\gamma\ge c(\theta)+\epsilon\) for any fixed
\(\epsilon>0\), on this range of \(\theta\). The original known quartic
cutoff already confines large bad rows to \(\theta<1/4\).
The real condition is vacuous for a suitable \(C\) when \(\delta=0\);
the binary one is vacuous for integral \(j,b\) when \(\gamma=0\).

**Proof.** At a temporarily fixed \(\theta_0\) use
\(W_{s,k}\), \(k=\lfloor\lambda s\rfloor\), from the [weighted-direction note](cubic-weighted-directions.md);
dimension \(A(\lambda)s^2+O(s)\). The integer to be controlled is
\(Z=M G/(v^k A(n)^s)\). Its real size before new vanishing constraints is
\(O_s(n^{s-\theta k})\); its 2-adic size costs at most \(O_s(1)\).
At \((N,J,T)=(1,\rho,0)\) impose zeros of weight below \(t_\infty\)
in coordinates \(1/n,j/n-\rho\), of weights \(1,\delta\).
At the distinct affine point \((0,b)\) impose zeros of weight below \(t_2\)
in \(n,j-b\), of weights \(1-\theta_0,\gamma\). The two codimensions
**add as upper bounds**; their independence is not assumed. The triangular
counts give
\[
 \frac{t_\infty^2}{2\delta}+\frac{t_2^2}{2(1-\theta_0)\gamma}+O(s).
\]
Use zero threshold and zero cost for an absent place. For a prescribed
sum \(t_\infty+t_2\), minimize by taking the two thresholds proportional
to \(\delta\) and \((1-\theta_0)\gamma\), respectively. Choose the sum
strictly above \(s-\theta_0 k\). A nonzero form remains when
\[
 \delta+(1-\theta_0)\gamma>
     \frac{(1-\lambda\theta_0)^2}{2 A(\lambda)} .
\]
The minimum on the right is the displayed \(c(\theta_0)\), by the exact
hexagon calculation. Then \(|Z|_\infty|Z|_2<1\) for large \(n\), impossible
for a nonzero ordinary integer. Thus the fixed nonzero numerator vanishes.
The strict margin holds on a neighborhood of \(\theta_0\): changes in the
real exponent and in the finitely many binary monomial weights depend
continuously on \(\theta\). First choose finitely many such neighborhoods
covering the compact admissible set, then fix the corresponding finite
collection of polynomials. Apply the same fixed-curve result. No Subspace
Theorem is needed for rational directions and suffixes.

As checks, \(\gamma=0\) recovers the earlier rational angular theorem.
For a suffix of depth \(\beta a\), the effective absolute exponent is
\(\gamma=\beta(1-\theta)\): the worst value of
\(c(\theta)/(1-\theta)^2\) is exactly \(1/5\), at \(\theta=1/6\).
Part 1 proves that uniform case directly without varying exponents,
and additionally identifies its finite-degree staircase.

[Independent finite-field jet matrices and arithmetic checks](verify/cubic-binary-corridors.py)
test dimensions at, below, and above the predicted breakpoints. The original
arithmetic bridge is Lean-verified; the finite-dimensional interpolation and
fixed-curve application in this note remain paper mathematics. No assertion
of bibliographic priority.
