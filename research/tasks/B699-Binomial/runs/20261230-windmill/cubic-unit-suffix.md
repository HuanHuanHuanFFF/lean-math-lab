# An effective exclusion at a nonzero binary suffix

Let \(n=2^a u\) with \(u\) odd. For **every** \(a,u\) and every legal original
third-index column \(4\le j\le n/2\),
\[
                   2^a\mid(j-1)^2\quad\Longrightarrow\quad
          \exists\,p\ge3\ {\rm prime},\ p\mid{n\choose3},\ p\mid{n\choose j}.
\]
[Full Lean proof](CubicUnitSuffix.lean), without an external curve-finiteness
assumption or a finite bad-pair database. Unlike the [zero suffix](cubic-opposite-sextic.md),
this **does cover odd columns**: on a row with a large power of 2, it covers
every \(j\equiv1\bmod2^{\lceil a/2\rceil}\). It is not a proof of the
unrestricted \(i=3\) case. The [qualitative suffix theorem](cubic-binary-corridors.md)
covers more columns asymptotically but cannot tell whether a finite exceptional
set is empty.

On a bad pair take \(A=(n-1)^3(n-2)^2,\ H=2^a,\ v=u/\gcd(u,3)\).
The row congruences give \(A\mid432F\) for the individual connector
\[
   F=j^2(j-1)^2(n-j)(2n-2-j).
\]
It is strictly positive on the whole legal interval. The elementary bounds
\(4j(n-j)\le n^2,\ 4j(2n-2-j)\le3n^2,\ 4(j-1)^2\le(n-2)^2\)
give \(64F\le3n^4(n-2)^2\). Since badness already forces \(n>100\),
this implies \(108F<6nA\).

Write \(A=4B\) with \(B\) odd and coprime to \(n\).
The assumption gives \(H\mid F\). Also \(v\mid n,j\), so
\(v^3\mid F\) directly from the three column factors.
Here \(uv^2\mid27F\), \(B\mid27F\), and \(H,B,uv^2\) are pairwise
coprime. Therefore \(K=108F/(nA)\) is an integer in \(\{1,\ldots,5\}\)
divisible by \(v^2\). It follows that \(v=1\) and \(u=1\) or \(3\).
If \(u=3\), then \(B\mid F\) since it is also coprime to 3.
Now \(HB\mid F\), contradicting \(0<108F<6nA=72HB\).

For \(u=1\), \(n=H=2^a>100\), so \(a\ge7\).
Put \(j-1=2^k z,\ z\) odd, \(d=2k-a\ge0\). We have \(k\ge4\).
Modulo 16, \(j\equiv1,\ n\equiv0,\ B\equiv-1\), and
\(j^2(n-j)(2n-2-j)\equiv3\). Dividing the exact level equation by
\(4n\) gives
\[
                         K\equiv-81\cdot2^d z^2\pmod {16}.
\]
For \(d=0,1,2,3\) the possible residues are \(\{7,15\},\{14\},\{12\},\{8\}\)
respectively; thereafter only 0. None is a possible \(K\). This contradiction
is wholly effective. The chosen connector, its interval bound, combination
of the coprime divisors, finite table, and original-pair conclusion are
kernel-checked; [independent integer controls](verify/cubic-unit-suffix.py)
do not substitute for that proof. No claim of bibliographic priority.
