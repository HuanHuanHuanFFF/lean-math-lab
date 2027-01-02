# All large dyadic centers have thick two-dimensional Pascal exclusion tubes

**Original-problem consequence (no averaging).** Write \(N=2^H\) and
\(W=N\exp[-(\log(H+2))^3]\) (natural logarithms). For **every**
sufficiently large integer \(H\), **every** row \(n\) with
\(|n-N|\le W,\ n\equiv2\bmod9\), and **every** legal column
\(|j-n/3|\le W\), the two binomials \({n\choose3},{n\choose j}\)
are both divisible by 3. This uses the allowed equality \(p=i=3\)
in the original statement. Both the row and column vary, and the
width is \(N^{1-o(1)}\), although \(W/N\to0\). No exceptional
subsequence of dyadic centers is removed. The modulus ensures the
reference is active; we do not claim preservation of its entire
possibly unbounded depth on this whole tube.

This complements the [Benford-window conclusion](bulk-benford-windows.md).
That gives a potentially wider window and both full reference depths,
but permits a density-zero set of bad centers and keeps the exact row
on the dyadic sequence. Neither subsumes all claims of the other.

## General fixed-color theorem

Fix \(p\in\{3,5\},\ a,S,u\ge1,\ P=p^a,\ N=u2^H\).
Write \(D=(p-1)(S-1+a)\). For any fixed \(\eta>0\), put
\(W=N\exp[-(\log(H+2))^{D+\eta}]\). At every sufficiently large
\(H\), for every integer \(n,j\) with
\[
 |n-N|\le W,\quad |j-n/P|\le W,\quad 0\le j\le n\quad\Longrightarrow\quad v_p{n\choose j}\ge S .
\]
Here the valuation inequality is the **conclusion** from the three
displayed hypotheses. More quantitatively, replace the two widths by
\(W=N^{1-\delta}\) for any fixed \(0<\delta<1\). Uniformly in those
cells, one obtains
\[
 v_p{n\choose j}
 \ \ge\ \frac1{p-1}
     \frac{\log H-O_{p,a,u,\delta}(1)}
          {\log\log(H+2)+O_{p,a,u}(1)}-a .
\]
In particular the minimum depth on the whole tube tends to infinity.
These are assertions about one prescribed color and one fixed
reciprocal place-value slope. We make no cross-base mixing assumption.

### Reduction to approximation by a sparse digit signal

Choose the least power \(Q=p^e>PW\) and write
\(n=Qx+s,\ 0\le s<Q,\ x=Pq+r,\ 0\le r<P,\ y=x-q\).
For the stated scales \(W\to\infty,\ W/N\to0\).
The [finite prefix inequality](ScaledPascalWindows.lean) gives
\(R=v_p{x\choose q}\le v_p{n\choose j}\), and
\(\sigma_p(y)=(p-1)R+\sigma_p(r)\le(p-1)(R+a)\).
The balanced equation and its perturbation margin are
\[
   P Q y+(P-1)s=(P-1)n+Qr,\qquad
   |(P-1)N-PQy|\le 2P Q .
\]
Thus \(z=PQy\) approximates \(Y=(P-1)u2^H\) to \(O_{P}(Q)\),
while the digit sum bounds the number \(m\) of nonzero base-\(p\)
places of \(z\). They all lie at positions at least \(e+a\).
This statement applies to the prefix of each perturbed row separately;
there is no assumption that all perturbed rows have identical digits.

### A fixed logarithmic-forms input controls every leading gap

Here the only non-elementary ingredient is an established theorem
on **ordinary real logarithms**. We use Matveev's lower bound in the
positive-rational case, [original paper, 2000](https://doi.org/10.1070/IM2000v064n06ABEH000314);
see also the statement in Bugeaud–Luca–Mignotte–Siksek,
[§8.2, Theorem 3](https://www.numdam.org/item/10.5802/jtnb.642.pdf).
In the specialization needed below, for fixed \(A=(P-1)u\), a positive
integer \(c\), \(t\le C_0H\), and \(A2^H/(cp^t)\ne1\), it yields
\[
       \log|A2^H/(cp^t)-1|\ge
          -C(1+\log c)\log(H+2).
\]
Indeed the positive rational factors are \(2,p,A/c\) with exponents
\(H,-t,1\); omit a factor equal to 1. The first two heights are fixed,
and the height and absolute logarithm of \(A/c\) are
\(O_A(1+\log c)\). This is an application of a classical bound,
not a claimed improvement to linear-forms theory.

Write the nonzero terms of \(z\) in descending order
\(\sum_{i=1}^m d_i p^{t_i}\), and append the sentinel \(t_{m+1}=e+a\)
(which can equal \(t_m\)). Since \(z\asymp N\), \(t_1=O(H)\).
The first \(i\) terms have sum \(c_i p^{t_i}\), where
\(1\le c_i<p^{t_1-t_i+1}\). None equals \(Y\) for large \(H\):
then \(e+a>v_p(A)\), whereas \(v_p(Y)=v_p(A)\).
The discarded terms and the perturbation satisfy
\[
   \left|Y/(c_i p^{t_i})-1\right|
           \le C_1 p^{-(t_1-t_{i+1})}.
\]
For \(i=m\) this uses the perturbation alone. The preceding logarithmic
bound now gives, with \(G_i=1+t_1-t_i\),
\(G_{i+1}\le K\log(H+2)\,G_i\), where \(K\) is independent of \(m,i,H\).
As \(G_1=1\), this yields
\[
        1+t_1-e-a\le(K\log(H+2))^m .
\]
The left side is \(\log_p(N/Q)+O_{p,a,u}(1)\).
If the depth were \(<S\), then \(m\le D\), contradicting the first
width formula for large \(H\). For the second width the left side is
\(\gg_\delta H\); take logs and use \(m\le(p-1)(R+a)\).
All constants can in principle be made effective. We have not
computed a numerical universal starting exponent; isolated finite
certificates below do **not** establish one.

## Unbounded odd parts in the public cubic confinement regime

Let \(H=4t\) and use the first consequence above, at \(i=3\). In this
box select \(n=2^{3t+1}v\) with \(v\) odd. Then
\(v=(1+o(1))2^{t-1}\), so \(3v^3<2^{3t+1}\); the odd part goes to
infinity, rather than being fixed. Impose
\[
 n\equiv2\bmod9,\quad n\equiv2\bmod(7\cdot11\cdot13),\quad
 n\equiv1\bmod(17\cdot19).
\]
These are compatible fixed congruences on \(v\), along with oddness.
Hence this box contains \(2^{t-o(t)}\) such distinct rows, and each
contains \(2^{4t-o(t)}\) cubic columns in the interior tube.
The excluded pairs thus number \(2^{5t-o(t)}\) at these scales.
For context the whole magnitude shell \(2^{4t-1}\le n\le2^{4t+1}\)
subject just to \(n=2^h v,\ v\) odd, \(3v^3<2^h\) contains at most
\(O(2^t)\) rows: \(2^{4h}>3n^3\) forces \(h\ge3t-O(1)\).
So the pair counts have the same **leading exponential order**, not
a proved positive fraction.

The congruences keep three distinct odd factors of \((n-2)/2\) and two
of \(n-1\); we do not claim all further necessary conditions on their
prime powers and the column are satisfied. Both \(j,n-2j\) are of
order \(n\), and the tube cannot be covered by finitely many fixed
algebraic curves: on nonvertical rows each such curve allows only
boundedly many columns. Compare the [public cubic
guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three).
This explains the distinction from the stated endpoint and fixed-curve
results, not priority against every possible consequence of the literature.
There is still no whole-index solution or global finiteness result.

## Exact finite certificates independent of the asymptotic input

As a separate, explicit illustration, choose integer width
\(W=2^{H-\mathrm{bitlength}(H)^2}\). There is no claim that the
asymptotic argument already applies at this illustrative width.
At \(H=512\), \(W=2^{412}\), the two possible ternary prefix rows have
depth 28 at the corresponding one-digit shift. Consequently **every**
column in each perturbed window has ternary depth at least 28. There
are exactly 46 of the selected cubic-shape rows above; since
\(n\equiv2\bmod9\) each has exactly \(2W\) legal columns in that
window sharing the prime 3. At \(H=1024\), width \(2^{903}\), one
prefix certifies depth at least 31 and the same row count is
7,484,112,544,813,309,037,593,289,021,138,190. These are counts
of explicitly bounded subfamilies, not a number of newly solved indices.

[Integer verifier](verify/pascal-dyadic-tube.py): reconstructs the
prefixes, all fixed congruences and counts with integer arithmetic,
and separately checks 13,419 small cells against ordinary binomials.
[Lean module](DyadicPascalTube.lean) formalizes the exact sparse-signal
and perturbation bounds for actual binomial coefficients; the
logarithmic-forms transfer, asymptotics and counting argument are
paper proofs, not Lean certifications.
## More than isolated powers: sparse signed binary heads, uniformly

There is an effective extension in which the binary exponents can
vary independently; the center is no longer a fixed multiple of a
power of 2. Say \(X>0\) has \(l\) nonzero binary digits, or more
generally an expansion in \(l\) signed digits \(\pm2^v\) with no
two exponents adjacent. Let \(U\ge1,\ |n-X|\le U,\
|Pj-n|\le U,\ 0\le j\le n\), and \(n\) large. Write
\(d=v_p{n\choose j}\). With a constant \(C\) depending only on the
prescribed \(p,P\), the following tradeoff holds when \(U\le c_P n\):
\[
  1+\log(n/U)\ \le\
     (C\log\log(3n))^{\,l+(p-1)(d+a)-1}.                 \tag{2}
\]
For \(U\) comparable to \(n\) the inequality is vacuous after
enlarging \(C\). In fact only the nonzero terms of the binary head
above \(U\) need be counted, provided its omitted tail is \(O(U)\).
Thus the row's lower binary digits need not be sparse.

For example, fix \(l,S\). Every sufficiently large such center has
the entire two-dimensional box at prescribed depth at least \(S\)
for width
\[
  U=X\exp[-(\log\log(3X))^{\,l+(p-1)(S-1+a)-1+\eta}]
\quad(\eta>0).
\]
At the polynomial width \(U=X^{1-\delta}\), (2) even permits an
**unbounded** number of signed binary places: if
\(l\le(1-\eta)\log\log X/\log\log\log X\), the minimum depth in the
box is at least \((\eta/(p-1)-o(1))\log\log X/\log\log\log X\).
The original i=3 consequence requires that the reference is active
on the *actual* row \(n\). This is not a statement about all binary
rows, nor is a finite sparse-prefix check a proof of an asymptotic.

**Proof of (2).** Take the least \(Q=p^e>U\) and the same signal
\(z=PQy\) as before. Then \(|(P-1)X-z|\ll_P U\), and \(z\)
has \(m\le(p-1)(d+a)\) nonzero base-\(p\) places. Discard terms
\(\le U\) in either head, at a total additional cost \(O_P(U)\)
by geometric summation. Denote the two lists of place powers by
\(2^{h_1}>\dots,\ p^{k_1}>\dots\), suppressing coefficients in
the notation. Both top terms are comparable to \(n\); every partial
sum starting from the top remains comparable to \(n\). For signed
non-adjacent binary digits this follows because the complete
opposite-sign lower tail has magnitude at most \(2^{h_1}/3\).
For an unsigned binary or positive base-\(p\) head it is immediate.
If \(U\) is so large that one of these heads disappears, \(\log(n/U)\)
is already bounded.

Start with both leading places exposed. At any stage write the two
partial sums as \(A2^{h_i},Bp^{k_j}\), with positive integers \(A,B\)
and \(\log\max(A,B)\ll_P G\), where
\(G=1+\max(\log(n/2^{h_i}),\log(n/p^{k_j}),0)\).
Let \(V\) be the largest unexposed place or \(U\) if none remain,
and \(G'=1+\max(0,\log(n/V))\). Geometric tails give
\(|A2^{h_i}/(Bp^{k_j})-1|\ll_P V/n\).
When the ratio is not one, the same classical real logarithmic-forms
bound as above yields \(G'\le C G\log\log(3n)\):
the third rational height is \(\log\max(A,B)\) and the two exponents
are \(O(\log n)\). **Exact coincidence cannot invalidate the
argument**: \(p^{k_j}\mid A\) since \(p\) is odd, whence
\(\log n\le \log A+G+O(1)\ll_P G\) and the same inequality follows
without logarithmic forms. If any place remains, expose one attaining
\(V\); the new \(G\) is at most the maximum of the two preceding
values. There are at most \(l+m-1\) steps including the final
comparison to \(U\). The initial \(G\) is bounded independently of
\(l,m\) and of all place gaps. This proves (2).

This is a robust window adaptation of the classical two-base
digit-gap method, not an assertion that the underlying representation
principle is new. See C. L. Stewart, [On the representation of an
integer in two different bases](https://uwaterloo.ca/pure-mathematics/sites/default/files/uploads/documents/j-reine-ange-math-1980.pdf),
J. reine angew. Math. 319 (1980), and the Matveev source above.
