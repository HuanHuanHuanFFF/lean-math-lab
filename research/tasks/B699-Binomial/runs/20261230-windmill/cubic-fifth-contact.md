# An effective fifth-order corridor at both binary units

**Theorem (original third binomial layer).** Write \(n=2^a u\), \(u\) odd.
Take any integer \(r\ge0\) with \(2^r\ge2592u\). For either sign, suppose
\[
  4\le j\le n/2,\qquad 2^r\mid j\pm1,\qquad
                 2^{a+r}\mid(j\pm1)^5 .
\]
Then \(\binom n3\) and \(\binom nj\) have a common prime at least 3.
This is effective for **every** row meeting the conditions: there is no
unknown bound, external curve result, or finite-exception proviso.
[Whole positive and negative statements in Lean](CubicFifthContact.lean).

For \(n=2^a\), take \(r=12\). At either unit the required suffix depth is
\(\max(12,\lceil(a+12)/5\rceil)\). For example at \(a=1000\) this requires
203 low binary places, versus 252 or 253 from the respective fourth-order
bounds. Fixed odd parts similarly have depth \(a/5+O_u(1)\). For a varying
odd part compare this with the **uniform** [fourth-order](cubic-two-unit-jets.md)
bound; neither dominates for every \(u\). The [finite-curve result](cubic-binary-corridors.md)
reaches every strict exponent above \(1/6\) for fixed odd part, but does not
exclude all individual exceptions there. These are exclusions inside the
open index \(i=3\), not a proof for the whole index.

### 1. A fifth-order integer with small absolute value
Set \(x=j\) for the positive unit, \(x=n-j\) for the reflected unit, and
\(A=(n-1)^3(n-2)^2\). When \(a\le r\) the square-suffix theorems already
apply. Otherwise the two divisibilities transfer to \(x-1\) (use the
difference or sum of fifth powers). The original two necessary row
divisibilities transfer to \(x\), and \(v=u/\gcd(u,3)\) divides \(x,n\)
on a hypothetical bad original pair.

In the seven balanced sextic words ordered \(012,021,102,111,120,201,210\)
form
\[
  8W=10G_{012}-243G_{021}-339G_{102}+1326G_{111}
           -729G_{120}+7G_{201}+486nA .
\]
Then \(A\mid3456W\) and \(W=(x-1)S(n,x)\), with the exact expansion
\[
 S(n,x)=4(x-1)^4(x+5)+nT(n,x).
\]
The coefficient polynomials are given in the formal source. Thus
\(2^{a+r}\mid W\). Also \(4\mid n,\ A=4B,\ (n,B)=1\); as \(B\) is odd,
\(B\mid27W\). Positivity of coefficient expansions after \(x=4+X,\,
n=x+4+Y\) proves \(-24nA<W<24nA\). A nonzero \(W\) would give
\(2^{a+r}B\le27|W|<648nA\), contrary to \(2^r\ge2592u\).
So \(S(n,x)=0\). At this point it is **not** valid to invoke a mere
unbounded search for solutions of a quintic.

### 2. The only possible cancellation and its exclusion
Since \(S(0,0)=20\), necessarily \(v\mid20\); the only possible odd
parts \(u\) are \(1,3,5,15\). Write \(x-1=2^k z\) with \(z\) odd. Here
\(64\mid x-1,n\); indeed \(a>r\) and \(2^r\ge2592u\). We have
\(T(n,x)\equiv T(0,1)=-96\equiv32\bmod64\) and \(v_2(x+5)=1\).
For \(S\) to vanish, the two terms in its expansion must therefore have
equal 2-adic order: \(4k+3=a+5\), or \(4n=u16^k\).

The following table is a finite polynomial obstruction, not an exhaustive
check of rows up to some height. For each allowed \(u\) and *every* residue
\(k\bmod h\), at least one listed modulus \(m\) has no root
\(S(4^{-1}u16^k,x)=0\bmod m\), as \(x\) ranges over its entire residue
ring. The period condition \(16^h\equiv1\bmod m\) holds in each case.

| odd part \(u\) | \(h\) | moduli \(m\) |
|---:|---:|---|
| 1 | 5 | 25 |
| 3 | 9 | 7, 19, 37 |
| 5 | 15 | 7, 31, 61 |
| 15 | 9 | 19, 37, 109 |

[Independent pure-Python residue certificate](verify/cubic-fifth-sieve.py);
[exact algebra and positivity control](verify/cubic-fifth-polynomial.py).
The full proof, including the finite table, is checked in Lean with no
external mathematical axioms beyond standard Mathlib use and no native
decision oracle. No claim of solving the entire third layer or of
bibliographic priority.
