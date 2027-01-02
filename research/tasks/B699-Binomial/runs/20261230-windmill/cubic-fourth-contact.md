# Effective fourth-order contact at a nonzero binary suffix

Let \(n=2^a u\) with \(u\) odd. Suppose \(4\le j\le n/2\),
\(128\mid j-1\), and \(2^{a+7}\mid(j-1)^4\). Then the original two
coefficients \(\binom n3,\binom nj\) share a prime at least three.
There are no finite exceptions and no uniformity restriction on \(u\).
For \(a\ge18\) the second divisibility alone implies the first.
In particular the required number of terminal binary digits is asymptotically
\(a/4+O(1)\), instead of \(a/2\) for the [quadratic proof](cubic-unit-suffix.md).
The quadratic result is still sometimes stronger at small heights. This is
not a proof of the entire third index. [Complete Lean proof](CubicFourthContact.lean).

**Construction.** Write \(A=(n-1)^3(n-2)^2\). The seven balanced
connectors \(G_{abc}\) in [the jet basis](CubicAuxiliaryJets.lean)
satisfy \(A\mid432G_{abc}\) for any hypothetical bad pair. At \(n=0\)
their span is the space of sextics with zero degree-five coefficient.
One such polynomial has the crucial restriction \(4j(j-1)^4(j+4)\):
it has a fourth-order zero at the desired unit and retains a factor \(j\)
for the odd part. Lift this polynomial off that line so that the
\(n\)-derivative at \(j=1,n=0\) vanishes:
\[
 2J=-27G_{021}-31G_{102}+144G_{111}-81G_{120}+3G_{201}+54nA .
\]
The lift actually factors as \(J=2j(j-1)R(n,j)\) and has exact expansion
\[
 J=4j(j-1)^4(j+4)-2nj(j-1)E(n,j).
\]
The quartic \(R\) and cubic \(E\) are printed in the proof source
(\(E\) has total degree three). For even \(n\), odd \(j\), \(E\) is even.
Consequently \(512\cdot2^a\mid J\), and by construction \(A\mid864J\).
The row necessity gives \(4\mid n\), so \(A=4B\), with \(B\) coprime to \(n\).
Also \(u=e v\) for \(e=1\) or 3 and \(v\mid j\), hence \(u\mid27J\).
Combining the coprime parts gives \(512nA\mid108J\). On the other hand
\(0<J<4nA\) everywhere in the legal half row: after substituting
\(j=4+X,\ n=2j+Y\), \(R\) and \(4nA-J\) have nonnegative coefficients
and a positive constant. This is impossible. No assumption about
approximating a generic integer or computing any prime divisor is used.

[Independent exact polynomial checks](verify/cubic-fourth-contact.py).
