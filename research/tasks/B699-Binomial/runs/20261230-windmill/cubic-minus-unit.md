# Two signed nonzero binary suffixes in the third Pascal layer

For \(n=2^a u\), \(u\) odd, and every legal \(4\le j\le n/2\), **either**
\(2^a\mid(j-1)^2\) **or** \(2^a\mid(j+1)^2\) suffices for the original
Erdős #699 assertion on \((n,3,j)\). There are no exceptional rows and no
restriction on the odd part. The first sign has its [own proof](cubic-unit-suffix.md).
The second sign is [proved end to end in Lean](CubicMinusUnit.lean), using
kernel-reduced integer residue checks, not an external curve theorem.

**Why the second sign is not automatic by symmetry.** Put \(x=n-j\). The
divisibility is now \(2^a\mid(x-1)^2\), but \(x\) is in the *upper* half.
The positive connector \(F=x^2(x-1)^2(n-x)(2n-2-x)\) on that half is
larger. Put \(A=(n-1)^3(n-2)^2\), \(v=u/\gcd(u,3)\).
If the original assertion fails, the two row divisibilities imply
\(K=108F/(nA)\) is a positive integer divisible by \(v^2\).
For \(n>100\) it is \(<12\): use \(256j(n-j)^3\le27n^4\),
\(n(n-j-1)\le(n-1)(n-j)\), \(n(n+j-2)\le(n-1)(n+j)\), and
\((n+j)(n-j)\le n^2\). The first inequality follows by expanding
\((4j-n)^2((4j-5n)^2+2n^2)\); the smaller rows are already excluded by
the original row criterion. Thus \(v=1\) or \(3\).
If \(3\mid u\), coprimality with \((n-1)^3(n/2-1)^2\) strengthens the
condition to \(27v^3\mid uK\). Hence \(u=1\), or \(u=3,K=9\).

The row divisibilities directly exclude \(a<9\) for these two odd parts.
For larger \(a\), write \(x-1=2^kz\), \(z\) odd, \(d=2k-a\ge0\).
Since \(k\ge5\), reducing modulo 32 gives
\(uK\equiv-81\cdot2^dz^2\pmod{32}\); the only surviving case is
\(u=1,K=7,d=0\), whence \(n=4^k\equiv1\pmod3\).
Now \(y=3j(j-1)/(n-1)\) is integral, and substitution rewrites the
remaining identity exactly as
\[
4(y+3j)(y-6j+3n)^2=7n(n-2)^2 .
\]
It is incompatible with \((n-1)y=3j(j-1)\) modulo 27 whenever
\(n\equiv1\pmod3\). The [independent control](verify/cubic-minus-unit.py)
tests all residues; the Lean proof reduces to 729 kernel cases by periodicity.
This excludes a new infinite subfamily of columns from a possible
counterexample; it does **not** settle all columns of \(i=3\).
