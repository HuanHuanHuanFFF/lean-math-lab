# Reflection windows in two fixed Pascal colors: exact horizons and a borderline second moment

**Status.** Mixed paper / Lean. The colors are the two predetermined numbers
3 and 5. No asymptotic here is a theorem about an unknown divisor. The
classical special-center reflection is due to [Shiro Ando and Daihachiro
Sato (2000), Theorem 1](https://www.fq.math.ca/Scanned/38-3/ando.pdf);
we study the converse at a variable center, how long two reflections
coexist, and their distribution. Priority of these refinements is not
established.

## Exact single-center obstruction

For \(j\le n\le C\), set
\[
 V(n,j)=v_p {n\choose j}+v_p {2C-n\choose C-j},\qquad
 g(j)=v_p {C\choose j}.
\]
The horizon \(R_p(C)\) is the largest \(H\le C\) for which \(V(n,j)\)
is **constant within each row** \(n\le H\). Different rows may have
different constants. For \(C=p^h-1\) Ando–Sato give a sharper complementary
identity using one *modified* binomial entry; on these rows the ordinary
sum is \(h-v_p(n+1)\). We do not claim this special-center duality as new.

Factorial cancellation at an arbitrary center gives the correction identity
\[
 V(n,j)+g(n)=V(n,0)+g(j)+g(n-j).
\]
Hence a prefix is flat exactly when \(g\) is additive there. On an interval
starting at zero this gives \(g(k)=k g(1)\). For \(H\ge2\) the slope must
vanish: if \(p\mid C\), then \(v_p{C\choose2}=v_p(C)\) for our two odd
colors, inconsistent with twice that positive slope. Thus flatness through
\(H\ge2\) is **equivalent** to every center entry from column 0 to \(H\)
being a unit in the fixed color. The two initial rows are always flat.

Write \(N=C+1\), \(h_p=v_p(N)\), and \(b_p=(N/p^{h_p})\bmod p\), a
number in \(\{1,\ldots,p-1\}\); set \(W_p=b_p p^{h_p}\). The low
\(h_p\) digits of the center are maximal and the next digit is \(b_p-1\).
Lucas gives no failure in columns below \(W_p\); column \(W_p\) fails
if it belongs to the row. When \(W_p=N\) there is no failing entry.
It follows that
\[
 R_p(0)=0,\qquad R_p(C)=\max(1,W_p-1)\quad(C\ge1).
\]
The fully symmetric centers have \(N=Bp^h,\ 1\le B<p\) (including the
automatic initial rows). For both colors simultaneously the only such
\(C\) are 0,1,2. Indeed \(B_3\le2,B_5\le4\); the first family has no
factor 5, so the intersection has \(N=B_5\le4\), and \(N=4\) fails for 3.

## Shared horizon and sharp square-root scale

Let \(R=\min(R_3,R_5)\). Since \(W_3W_5\le 8\cdot3^{h_3}5^{h_5}\le8N\),
\(R(C)+1\le\max(2,\sqrt{8N})\). Moreover
\[
 \limsup_{C\to\infty} R(C)/\sqrt{C+1}=\sqrt8.
\]
Take \(N=3^h5^k\) with \(h\equiv2\pmod4,\ k\) odd, so \(b_3=2,b_5=4\).
Choose these exponents to make \(2\cdot3^h/(4\cdot5^k)\to1\) by
irrational rotation modulo \(2\log5\) with step \(4\log3\).
The numerator and denominator of that frequency ratio cannot be
commensurate since no positive power of 3 is a positive power of 5.
Here the square-root bound is approached from below and does not rest
on an assumed statistical independence of digits.

## Exact tail and moment transition

For integer \(H\ge2\), \(R(C)\ge H\) means \(W_p>H\) for both named
colors. Put \(e_p=\lfloor\log_p H\rfloor,\ m_p=\lfloor H/p^{e_p}\rfloor\).
The exact per-color condition is
\[
 p^{e_p}\mid N,\qquad
 (N/p^{e_p})\bmod p\in\{0,m_p+1,\ldots,p-1\}.
\]
Indeed \(h_p<e_p\) gives \(W_p<p^{e_p}\); at equality one needs
\(b_p>m_p\), and a larger \(h_p\) suffices. CRT gives the exact
natural density and a bounded counting error uniform in the window:
\[
 \delta_H=\prod_{p=3,5}{p-m_p\over p^{e_p+1}},\qquad
 |\#\{1\le N\le X:R(N-1)\ge H\}-X\delta_H|\le8.
\]
There are at most eight residue classes in a single product period, not
an error proportional to the period. In particular \(\delta_H\asymp H^{-2}\).

Average over \(1\le N\le X\). The first moment tends to
\(1+\sum_{H\ge2}\delta_H\) with error \(O(X^{-1/2})\) (the initial
\(R(0)=0\) affects only \(1/X\)). The second moment has the exact leading
term
\[
 {\bf E}_X R^2\sim{2\over\log3\,\log5}\log X .
\]
To prove it, use the tail sum with weights \(2H-1\), cut at
\(\sqrt{8X}\). The uniform counting errors contribute only \(O(1)\).
For one color write \(F_p(H)=H(p-m_p)/p^{e_p+1}\). With
\(u=H/p^{e_p}\) this is \(u(p-\lfloor u\rfloor)/p\), periodic as a
function of \(\log H\) with period \(\log p\). Its mean on a period is
\((p-1)/(2\log p)\) after integration with measure \(du/u\).
Replacing the harmonic sum of \(F_3F_5\) by the logarithmic integral
costs \(O(1)\): between jumps the derivative with respect to \(H\) of
\(F_3(H)F_5(H)/H\) is \(O(H^{-2})\), and there are \(O(1)\) jumps on
each dyadic interval, each of size \(O(1/H)\). The irrational linear
flow on the two period circles equidistributes, so the limiting mean of
the product is the product of the means. Integration to
\(\log\sqrt{8X}\), with weight 2, yields the coefficient above. No
bounded error from the irrational flow is asserted.

For every real \(k>2\), \({\bf E}_X R^k=\Theta_k(X^{k/2-1})\), but the
normalized leading coefficient does **not** converge. For the upper bound
sum the uniform tail with weights \(H^k-(H-1)^k\). For the lower bound use
the single center \(N=3^{\lfloor\log_3\sqrt X\rfloor}
5^{\lfloor\log_5\sqrt X\rfloor}\le X\), with \(R\ge \sqrt X/5-1\).
Write \(A_k(X)=X^{-k/2}\sum_{N\le X}R(N-1)^k\). The upper bound just
proved makes the effect of rescaling the old terms between \(X-1\) and
\(X\) only \(O_k(1/X)\). Along the sharp square-root centers the new
summand contributes \((R(X-1)/\sqrt X)^k\to8^{k/2}\). Therefore
\(\limsup A_k-\liminf A_k\ge 8^{k/2}\). A continuous power-law
extrapolation would miss the spikes.

## Verification and scope

[Lean](PascalReflection.lean) proves the factorial correction identity,
the flatness/zero-prefix equivalence and the full single-color horizon
inequality for actual binomial valuations at 3 and 5, with both boundary
conditions \(2\le H\le C\) explicit. It imports
[the higher-power transfer](PascalDensityIslandTransfer.lean) and Mathlib's
Lucas theorem. All three declared audits used only the standard three
axioms. CRT counting, sharp limsup, and moment asymptotics are paper proofs.
[Python verifier](verify/pascal-reflection.py) independently checks
605,242 identities using \(\texttt{math.comb}\), exhausts all 121 small
centers for each color, and cross-checks 120 full distribution periods
(1,810,680 center trials). The reflection comparison concerns *different*
rows with known colors, not a same-row divisibility witness for Erdős #699.
No additional original index or remaining triple is solved here.