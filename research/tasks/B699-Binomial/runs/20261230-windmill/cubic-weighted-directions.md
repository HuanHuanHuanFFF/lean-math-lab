# Weighted rational directions and a degree-independent theorem for algebraic directions

Let “bad” have its original third-index meaning: \(4\le j\le n/2\) and the two
original binomial coefficients have no common prime at least three. These are
**paper finiteness theorems**, using the published fixed-curve theorem and, in
Part II, the classical nonarchimedean Subspace Theorem. Neither conclusion
gives a numeric cutoff, an algorithm for a witness, finiteness of all bad
pairs, or a complete index. The [five-point space and its integral evaluation](cubic-auxiliary-directions.md)
are the starting point.

## I. A wider rational corridor when there is a large common row/column divisor

Fix \(0\le\theta\le1/4\), positive constants \(c,C\), and a rational direction
\(0\le\rho\le1/2\). Impose \(\gcd(n,j)\ge c n^\theta\).
Then, for every **strict** \(\alpha<\alpha_*(\theta)\), there are only finitely
many bad pairs satisfying \(|j-\rho n|\le Cn^\alpha\), where
\[
 \alpha_*(\theta)=
 \begin{cases}
 5/6+\theta^2,&0\le\theta\le1/6,\\
 1-2\theta+7\theta^2,&1/6\le\theta\le1/4 .
 \end{cases}                                                     \tag{1}
\]
This is an attainable bound from a dimension count, not a proof of optimality
among all weighted approaches. For example at \(\theta=1/5\) it gives **every**
fixed rational direction and every exponent below \(22/25=0.88\). The
restriction on \(\gcd(n,j)\) holds, up to a constant, whenever the exact odd
part of a bad row has that size: if \(n=2^a u\), \(u\) odd, then
\(v=u/\gcd(u,3)\) divides \(j\). Indeed \(n\mid 3{n\choose3}\) implies
\(v\mid{n\choose3}\), and badness implies \(\gcd(v,{n\choose j})=1\);
now use \(n\mid j{n\choose j}\). For the first implication cancel 3 if
\(3\mid u\), and use coprimality otherwise.

**Proof.** Within \(V_s\) impose order at least \(k=\lfloor\lambda s\rfloor\)
at the additional affine origin, obtaining \(W_{s,k}\).
By the [hexagon basis and its distinct lowest origin monomials](cubic-jet-hexagon.md)
its dimension is precisely the number of integer points
\[
       0\le b,w\le2s,\quad |b-w|\le s,\quad b+w\ge k.
\]
Write this as \(A(\lambda)s^2+O(s)\). Intersecting the hexagon with a half-plane gives
\[
 A(\lambda)=
 \begin{cases}3-\lambda^2/2&0\le\lambda\le1,\\
 7/2-\lambda&1\le\lambda\le3,\\
 (4-\lambda)^2/2&3\le\lambda\le4 .
 \end{cases}
\]
In the endpoint coordinates of the original basis the map from a triple to
\((b,w)\) is \(w=2s-c\). This is a count of polynomial coefficients, not a
heuristic count of independent congruences.

Set \(g=\gcd(n,j)\). Every integral form in \(W_{s,k}\) has value divisible
by \(g^k\). On bad pairs its value also has the five-point denominator
\(A(n)^s=(n-1)^{3s}(n-2)^{2s}\), up to a fixed factor. These two divisibilities
combine up to a further \(2^{2s}\): no odd divisor of \(g\) divides the
denominator, and \(4\mid n\) at a bad pair implies \(\nu_2(n-2)=1\).
Consequently a fixed multiple of \(G/(g^k A(n)^s)\) is an integer.

At infinity use \(h=1/n,\ x=j/n-\rho,\ \delta=1-\alpha\).
A term \(h^a x^b\) is \(O(n^{-a-\delta b})\) in the normalized chart.
To have \(G(n,j,1)=o(n^{5s+\theta k})\), impose zero coefficients through
weight \(s-\theta k\), **including equality**. This costs at most
\((s-\theta k)^2/(2\delta)+O_\delta(s)\) rational linear conditions.
If \(\delta>(1-\theta\lambda)^2/(2A(\lambda))\), then large fixed \(s\)
leaves a nonzero rational form. Its normalized integer value must be zero
on all sufficiently large bad points of the stated type. The form itself
is a fixed nonzero polynomial in \(n,j\); no variable \(g\) is left in
the equation. Plasma AI's [fixed-curve finiteness theorem](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_curves)
therefore applies. Minimizing the ratio gives \(\lambda=6\theta\) for
\(\theta\le1/6\), and \(\lambda=7-1/\theta\) for \(1/6\le\theta<1/4\).
At \(1/4\), \(\lambda=3\) works. Substitution gives (1).

For a real algebraic direction of degree \(d\), the same elementary argument
works with \(\alpha<1-d(1-\alpha_*(\theta))\): one zero coefficient over
\(\mathbb Q(\rho)\) imposes at most \(d\) rational linear conditions. The next
result avoids that degree penalty. These two calculations are different;
one must not silently use a nonrational coefficient to claim rational
lattice-valuedness.

## II. A uniform algebraic-direction corridor, regardless of degree or odd part

Let \(\lambda\in(0,1)\) be the smaller positive solution of
\(\lambda^3-9\lambda+3=0\), and set
\[
 A=3-\lambda^2/2,\qquad
 \alpha_{\rm alg}=1-\frac{9(1-\lambda)^2}{8A}
                  =0.832278138386\ldots .
\]
For **any fixed real algebraic** \(\rho\in[0,1/2]\), of arbitrary degree,
every \(\alpha<\alpha_{\rm alg}\) and every \(C>0\), there are only
finitely many bad pairs with \(|j-\rho n|\le C n^\alpha\).
There is **no odd-part restriction** here. For a simple strict rational number
one can take \(\alpha=104/125=0.832\). These constants are from one choice
of filtrations; no claim of optimality is made.

The point is to keep coordinates **ordinary integers** while allowing
algebraic linear forms at infinity. Fix large \(s\), \(k=\lfloor\lambda s\rfloor\),
and a rational basis \(G_1,\ldots,G_d\) of \(W_{s,k}\),
\(d=A s^2+O(s)\). For a bad pair write \(n=2^a u,\ v=u/\gcd(u,3)\).
Choose a common, fixed positive integer \(M_s\) so that all
\[
         Z_i=M_s\,G_i(n,j,1)/(v^k A(n)^s)
\]
are integers. This is possible by Part I: \(v\mid n,j\) is odd and coprime
to \(A(n)\). Put \(\theta=\log u/\log n\); this may vary with the pair and
\(\log v/\log n=\theta+O(1/\log n)\).

**Real-place gain.** Let \(\delta=1-\alpha>0\). On the infinity chart,
the subspace whose coefficients of \(h^a x^b\) vanish for \(a+\delta b<t\)
has codimension at most \(t^2/(2\delta)+O_\delta(t+1)\).
It is defined over \(\mathbb Q(\rho)\). Adapt an independent linear basis to
this nested filtration; let its vanishing weights be \(r_1,\ldots,r_d\).
Summing dimensions (equivalently integrating the step function over
\(0<t<\sqrt{2\delta d}\)) gives
\[
     \sum r_i\ \ge\ \tfrac23 d\sqrt{2\delta d}-O_\delta(d).
\]
For fixed \(s\) each corresponding real linear form in \(Z\) is bounded by
a constant times \(n^{s-\theta k-r_i}\). Bounds and forms are fixed once
\(s,\rho,\alpha,C\) are fixed; they do not depend on \(n\) or on its odd part.

**Two-adic gain.** At 2 use a possibly different rational basis adapted to
divisibility of forms by \(N^t\). For \(1\le t\le s\), this subspace contains
\[
 N^t(N-T)^{3t}(N-2T)^{2t} W_{s-t,\,(k-t)_+}.
\]
At the affine origin \(N^t\) supplies the required \(t\) units of vanishing;
at the five marked points the two other factors provide their correct
multiplicities. Hence the sum of basis orders \(t_i\) is at least
\[
 \sum_{t=1}^s \dim W_{s-t,(k-t)_+}
 =\bigl(1-\lambda^3/6\bigr)s^3+O(s^2)=J s^3+O(s^2).
\]
Here \(k\le s\), so each origin cut in the sum is in the initial triangular
regime; the formula also follows by summing \(\dim V_m-\binom{\ell+1}{2}\).
On our integer vector the corresponding 2-adic linear form is \(O_s(2^{-a t_i})\):
\(v\) is odd, the denominator \(A(n)^s\) has 2-adic valuation \(2s\),
and all polynomial coefficients have fixed denominators.

**Conclusion.** Multiply these \(d\) real and \(d\) two-adic values. The
coefficient of \(ds\log n\) in the logarithmic upper bound is at most
\[
  1-\theta\lambda-\tfrac23\sqrt{2\delta A}
        -(1-\theta)J/A+O_{\delta,\lambda}(1/s)+O_s(1/\log n).
\]
The cubic defining \(\lambda\) is exactly \(\lambda=J/A\). Thus the
unknown, varying \(\theta\) cancels. For \(\alpha<\alpha_{\rm alg}\)
the result is strictly negative; first fix large \(s\), then take large \(n\).
The product is \(O(n^{-\gamma})\) for some positive \(\gamma\).
The sup norm of the integer vector \(Z\) is at most \(O_s(n^{6s})\).
Apply the [nonarchimedean Subspace Theorem, Evertse's statement,
Theorem 11.1.2](https://pub.math.leidenuniv.nl/~evertsejh/Padicsubspace.pdf)
with places infinity and 2. The vectors lie in finitely many proper rational
subspaces (the zero vector is harmless). Each rational relation among the
coordinates becomes a **nonzero fixed polynomial** on clearing their common
denominator: the basis polynomials are rationally linearly independent and
dehomogenization at \(T=1\) is injective at a fixed degree. Apply the public
fixed-curve theorem, separately on the finitely many curves. This proves II.

The Subspace Theorem and the public fixed-curve theorem both give qualitative
finiteness here. In particular, a proof that there are finitely many bad pairs
in the tube does not say whether an individual unscreened pair in it is good.
No global solution or claim of literature priority follows.

## Whole-row interpretation with an arbitrary fixed ternary prefix

As an example, fix any positive integer \(q\) not divisible by 3 and any
\(\epsilon>0\) less than \(2/25\). For \(u\asymp n^{1/5}\), Part I gives
finiteness in the tubes \(|j-\ell n/q|\le C n^{22/25-\epsilon}\) for
each fixed \(\ell=0,\ldots,\lfloor q/2\rfloor\); badness would imply
\(\gcd(n,j)\ge u/3\). Write \(n=q\,3^b+r,\ 0\le r<3^b,\ n\bmod9<3\).
A legal column not covered by the named 3 has the form \(j=\ell 3^b+t\)
with \(0\le t\le r\), by Lucas. For \(r=o(n)\) and large \(n\), the listed
range of \(\ell\) suffices. Thus for \(r\le n^{22/25-\epsilon}\) only
finitely many such rows can be incomplete. More concretely let \(D=B^{12}\)
with \(B=2^m\), take \(3^b\asymp B^{15}\), and \(n=Du,\ u=1\bmod18\)
in the indicated one-sided interval at \(q\,3^b\). It contains
\(\gg_{q,\epsilon} X^{2/25-\epsilon}\) distinct rows \(n\le X\) in a block
of height comparable to \(X\); all but a fixed finite set are complete.
Unlike the specific [one-leading-trit](cubic-dyadic-shelves.md) and
[two-leading-trit](cubic-phase-shelf.md) certificates, this corollary does not
supply a numeric cutoff or an individual Lean certificate for every selected row.

**Status:** the finite-dimensional calculations, two-place application and
whole-row asymptotics are paper proofs. [Arithmetic/filtration checks](verify/cubic-weighted-directions.py)
are finite independent controls. Lean certifies the five-point algebra's
integrality connection, not either external Diophantine theorem.
