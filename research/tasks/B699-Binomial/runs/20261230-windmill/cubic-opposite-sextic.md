# An effective sixth-power exclusion at the binary end of a Pascal row

Write \(n=2^a u\) with \(u\) odd. For the original index \(i=3\) we prove
\[
 4\le j\le n/2,\quad 2^a\mid j^6
 \quad\Longrightarrow\quad
 \exists\,p\ge3\text{ prime}:\quad p\mid {n\choose3},\quad p\mid {n\choose j}.
                                                                    \tag{1}
\]
This is [fully proved in Lean on the original `Good` predicate](CubicExactBinaryEnd.lean), for **every** exponent \(a\ge0\) with no exceptional rows. There is **no smoothness hypothesis, no restriction on the real slope**, and
no ineffective Diophantine input in (1). Equivalently, a bad column on any
such row must have \(6v_2(j)<a\). For powers of two this improves the known
quartic scale at even columns to a strict sixth-root cutoff. Odd columns on even rows remain untouched. It is not a proof for every column, row, or index.

Independently, a uniform effective necessary inequality holds for **every**
original bad pair, with no lower bound on \(a\). Put \(g=\gcd(n,j)\). Then
\[
                         g^2\gcd(n,g^4)\ \le\ 512n .                \tag{2}
\]
The constant is deliberately round. This inequality and its actual-original-
predicate connection have a [complete Lean proof](CubicOppositeSextic.lean).
Distinguish (2) from the sharper exact critical exclusion (1). No integer
of unspecified factorization is factored by the argument.

## 1. A three-section sextic with the opposite critical jet

Put \(t=j(n-j)\), \(A=(n-1)^3(n-2)^2\) and
\[
 Q=4t^3-2n(n-1)t^2+n(n-1)^2(n-2)t .
\]
It is \(G_{120}+G_{201}-6G_{210}\) in the [five-point connector basis](CubicAuxiliaryJets.lean).
On the affine line \(n=0\) its restriction is **exactly** \(-4j^6\):
it has sixth-order contact at \(j=0\). The real-midpoint sextic uses
sixth-order contact on a different line. The sign here is positive on every
legal pair: the derivative in \(t\) is
\[
 12(t-n(n-1)/6)^2+\tfrac23 n(n-1)^2(n-3)>0,\qquad Q(n,0)=0 .
\]
As \(t\le n^2/4\), direct substitution gives
\[
 0<16Q \le n^3(n-2)^2(3n-2),\qquad
 \frac{Q}{nA}\le\frac{n^2(3n-2)}{16(n-1)^3}<\frac15\quad(n\ge40).       \tag{3}
\]
For the last inequality subtract the cross-products: the nontrivial cubic
is \(n^3-38n^2+48n-16>0\) for \(n\ge40\).

The [proven arithmetic bridge](CubicAuxiliaryJets.lean) gives \(A\mid432Q\)
on any bad pair. For (2), \(g^2\mid t\), so
\(g^2\gcd(n,g^4)\mid Q\) term by term. Write \(A=4B\) for \(4\mid n\);
\(B=(n-1)^3(n/2-1)^2\) is coprime to \(n\). The column denominator
\(D=g^2\gcd(n,g^4)\) divides \(n^3\); hence \(AD\mid1728Q\).
Using (3) and \(108n^2(3n-2)\le512(n-1)^3\) for \(n\ge8\) proves (2).
This last numerical inequality also follows by expanding at \(n=8+x\) with
\(x\ge0\). The proof and all constants in (2) are fully effective.

## 2. A lattice with just five possible levels

Suppose now (1) fails. Set \(H=2^a,\ v=u/\gcd(u,3)\), so \(u=e v\) with
\(e\in\{1,3\}\). Badness gives \(v\mid j\) as well as \(v\mid n\): \(u\mid
3{n\choose3}\) gives \(v\mid{n\choose3}\); being odd, \(v\) is then coprime
to \({n\choose j}\), and \(n\mid j{n\choose j}\). This uses the original
coefficients from the same row. In the division \(u\mid3{n\choose3}\),
cancel 3 directly when \(3\mid u\); if not, use coprimality.

A hypothetical bad pair has \(n>100\) and \(4\mid n\), by the already certified base case. Since \(H\mid j^6\), also \(2\mid j\). We first have \(4n\mid Q+4j^6\); if \(8\mid n,j\), the stronger relation is
\[
                       Q\equiv -4j^6\pmod{128n}.                    \tag{4}
\]
To check this directly, expand \((Q+4j^6)/n\):
\[
  4j^3n^2-12j^4n+12j^5-2(n-1)j^2(n-j)^2+(n-1)^2(n-2)j(n-j).
\]
Every term is divisible by 4 when both variables are even, and by 128 when both are divisible by 8. In particular \(4H\mid Q\). Since \(B\)
is odd, \(A\mid432Q\) implies \(B\mid27Q\). Also \(v^3\mid Q\) (use \(v^2\mid t\));
as \(e\mid27\), \(u v^2\mid27Q\). The three divisors \(4H,B,uv^2\) are
pairwise coprime, and so \(nAv^2\mid27Q\). By (3),
\[
             K=\frac{27Q}{nA}\ \in\{1,2,3,4,5\},\qquad v^2\mid K.         \tag{5}
\]
The odd positive integer \(v\) is necessarily 1. Hence \(u=1\) or \(3\).
If \(u=3\), then \(B\) is coprime to 3 (it is coprime to \(n\)); therefore
\(B\mid Q\). This would give \(4HB\mid Q\), contrary to \(0<Q/(4HB)<3/5\).
Only the pure power \(n=2^a\) remains.

## 3. Two elementary local contradictions at the last level

For the finitely many remaining pure powers with \(0\le a<13\) there is no integer \(4\le j\le 2^a/2\) simultaneously satisfying \(2^a\mid j^6\), \(2^a-1\mid3j(j-1)\), and \(2^a-2\mid12j(j-1)(j-2)\). This finite statement is reduced by the Lean kernel, with a separate Python loop supplied. It is not an external finite-coverage assumption.

For \(a\ge13\), write \(j=2^k z,\ z\) odd, \(d=6k-a\ge0\). Thus \(k\ge3\) and the stronger congruence (4) applies. Since \(128\mid n\),
\(B=(n-1)^3(n/2-1)^2\equiv-1\bmod32\). Divide (4) by \(4H\) in
\(27Q=4HB K\) to obtain
\[
                         K\equiv 27\cdot2^d z^6\pmod{32}.
\]
For \(d=0,1,2,3,4\) the possible residues respectively are
\(\{3,11,19,27\},\{6,22\},\{12\},\{24\},\{16\}\); for \(d\ge5\) only 0.
Thus the only intersection with (5) is \(d=0,\ K=3\).
In particular \(a=6k\) and \(n=2^{6k}\equiv1\bmod3\).

But \(y=3t/(n-1)\) is an **integer**: \(n-1\mid3j(j-1)\) on bad pairs,
and \(t\equiv-j(j-1)\bmod(n-1)\). Substitute in the identity for \(Q\):
\[
 \frac{27Q}{(n-1)^3}=4y^3-6ny^2+9n(n-2)y
                    =3n(n-2)^2 .
\]
Reduction modulo 3 gives \(3\mid y\). The left side in the polynomial
expression is therefore divisible by 27, whereas the right side is not
divisible by 9, since \(n\equiv1\bmod3\). This contradiction proves (1).

## Scope and evidence

- The proof only used two low-row divisibilities, the odd part's column
  divisibility, positivity, and the two displayed congruences. It does not
  use the public fixed-curve finiteness theorem or any ineffective height
  bound. The finite small-exponent cut is internal, over explicit divisibilities, not borrowed from an external search. [`original`](CubicExactBinaryEnd.lean) verifies (1), the finite table, and the entire connection to the same original index pair. No extra mathematical axioms or native decision oracle are used.
- [Exact independent checks](verify/cubic-opposite-sextic.py): modular
  possibilities, integer sextic identities, the global maximum, and the
  lattice implication on direct integer controls. Finite consistency checks
  are not substituted for the proof.
- Compare the [public quartic discriminant bound](https://erdosproblems.ai/wiki/research/erdos_699/proofs/details/cutoff_and_cubic)
  with this different, column-sensitive sextic. Neither the conclusion
  here nor the [unrestricted-column smooth-row theorem](cubic-smooth-rows.md)
  gives global finiteness. No journal or priority claim is made.
