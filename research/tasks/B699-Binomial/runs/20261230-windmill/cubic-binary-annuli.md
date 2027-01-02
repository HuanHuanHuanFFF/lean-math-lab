# Two additional binary annuli on rows that are powers of two

For \(n=2^a,\ 4\le j\le n/2\), the two original coefficients have a
common odd prime whenever
\[
                              2^a\mid4j^6 .                          \tag{1}
\]
There are **no exceptional small rows** and no ineffective finiteness
assumptions. [Complete Lean proof on the original predicate](CubicBinaryAnnulus.lean).
For arbitrary odd parts [the earlier theorem](cubic-opposite-sextic.md)
assumes \(2^a\mid j^6\). Here writing \(j=2^k z,\ z\) odd, the two new
cases are \(a=6k+1\) and \(a=6k+2\); they are actual infinite families
outside the previously certified region. Neither is an assertion for all
columns of an arbitrary power of two. No new complete index.

Use \(t=j(n-j)\), \(A=(n-1)^3(n-2)^2\),
\(P=4t^3-2n(n-1)t^2+n(n-1)^2(n-2)t\), \(B=A/4\). The earlier integral,
positive sextic gives \(B\mid27P,\ 0<5P<nA\) on a bad pair (\(n>100\),
\(4\mid n\)). Put \(H=2^{6k}\), \(D=n/H\in\{2,4\}\).
When \(a\ge15\) we have \(8\mid n,j\). The exact congruence
\(128n\mid P+4j^6\) yields \(4H\mid P\); \(B\) is coprime to \(4H\).
Consequently
\[
 27P=4HBK,\qquad 0<5K<27D,\qquad K\equiv27z^6\pmod{32}.
\]
The last follows by division by \(4H\), since \(B\equiv-1\bmod32\).
Thus \(K=3\) for \(D=2\), or \(K\in\{3,11,19\}\) for \(D=4\).

## A local obstruction that no fixed congruence table sees

For \(D=2\) the remaining equation is \(18P=nA\), with \(n\equiv2\bmod3\).
In fact it has **no solutions in integer \(j\) for any integer \(n>2\)
of that class**. This is strictly stronger than testing the pairs modulo
a chosen list of small integers. For any finite set of fixed odd moduli
\(m\), exponents \(k\) can be chosen so that \(2\cdot64^k\equiv2\bmod m\)
for all of them, and \(n=2,j=1\) is a degenerate solution to the polynomial
equation. It would be wrong to read the survival of those residue classes
as evidence of an actual bad pair.

Write \(h=n-2>0\). We use the elementary anisotropy fact
\[
   A_0X^2+3B_0Xh=C_0 h^2,\quad A_0\equiv1,\ C_0\equiv2\pmod3
\]
is impossible for integer \(X\). Reduction gives \(X^2+h^2=0\bmod3\),
forcing both divisible by 3. Divide by 9 and descend in the positive
integer \(h\). All coefficients are fixed throughout this descent.

If \(j\not\equiv1\bmod3\), then \(t\equiv0\bmod3\). The purported equation
has the displayed quadratic shape with
\[
 X=3t,\quad A_0=2(4t-2n(n-1)),\quad B_0=2n(n-1)^2,\quad C_0=n(n-1)^3 .
\]
The required residues follow from \(n\equiv2\bmod3\).
If \(j\equiv1\bmod3\), put \(x=j-1\). Since \(P(n,1)=A(n)\),
\[
 P-A=x(h-x)E,\quad
 E=4(t^2+t(n-1)+(n-1)^2)-2n(n-1)(t+n-1)+n(n-1)^2(n-2).
\]
Now \(E\equiv1\bmod3\). The same quadratic obstruction applies with
\(X=3x,\ A_0=-2E,\ B_0=2E,\ C_0=(n-18)(n-1)^3\).
This proves the first annulus.

## The adjacent annulus needs compatibility of two congruences

For \(D=4\), \(n=4\cdot64^k\equiv4\bmod9\).
Badness gives \(n-1\mid3j(j-1)\), so \(y=3j(n-j)/(n-1)\) is integral.
Clearing the sextic as in [the first critical proof](cubic-opposite-sextic.md)
requires simultaneously
\[
 (n-1)y=3j(n-j),\qquad
 4(4y^3-6ny^2+9n(n-2)y)=K n(n-2)^2 .
\]
Modulo 9, the second alone has no \(y\) when \(K=3,19\); when \(K=11\)
it allows \(y=2,5,8\bmod9\), none compatible with the first for any \(j\).
The kernel checks the whole finite table. This is not three unrelated
single-column witnesses.

Finally \(a<15\) in these annuli means \(a\in\{1,2,7,8,13,14\}\).
Up to \(a=8\) the two original row divisibilities already exclude all
legal columns by a tiny kernel check. At \(a=13\), \(8191=2^{13}-1\)
is prime (trial divisibility only through 90), so the first row divisibility
is impossible for \(4\le j\le 4096\). At \(a=14\), \(8191\mid n-2\),
so the second forces \(j=8191\) or \(8192\); the first excludes both.
No external database, prime oracle, or unbounded search is involved.

[Independent elementary verification](verify/cubic-binary-annuli.py)
checks the finite tables, the two quadratic identities and the integer
conditions on the exceptional rows. Lean checks the descent, the arithmetic
bridge, and the final original-pair implication. We make no priority claim.
