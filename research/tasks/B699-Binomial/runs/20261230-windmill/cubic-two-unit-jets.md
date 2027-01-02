# The reflected fourth-order binary corridor: a complementary pencil

Let \(n=2^a u\) with \(u\) odd, \(4\le j\le n/2\).
If \(2048\mid j+1\) and \(2^{a+11}\mid(j+1)^4\), the original
two binomial coefficients share a prime \(\ge3\), without exceptions
or restrictions on \(u\). The [positive-sign result](cubic-fourth-contact.md)
needs only 128 and \(a+7\). Thus the two odd terminal patterns require
asymptotically just one quarter of the \(a\) binary places.
[Complete Lean proof](CubicTwoUnitJets.lean).

The half-row positivity of the first quartic lift \(J\) is lost on reflection.
Instead write \(x=n-j\), so either side of the row is allowed. The two
necessary row divisibilities are invariant under this substitution, by
polynomial subtraction. Set
\[
  2Q=-G_{012}+6G_{102}-3G_{111}+2G_{201}.
\]
One has \(Q=2(x-1)^4(x+2)^2+n(x-1)T(n,x)\), with integral \(T\).
Consequently the two lifts \(J,Q\) are both multiples of
\(2048\cdot2^a\) if \(2048\mid x-1,\ 2048\cdot2^a\mid(x-1)^4\).
These hypotheses in the reflected coordinate follow from the stated ones by
the difference of fourth powers for \(a\ge11\); for \(a<11\) the earlier
[square-suffix theorem](cubic-minus-unit.md) already applies.

With \(A=(n-1)^3(n-2)^2\), elementary coefficient positivity on
\(x=4+X,\ n=x+4+Y\) gives \(-6nA<J<6nA\) and \(0<Q<6nA\).
For a bad pair write \(A=4B,\ (B,n)=1\) and \(u=e v\), \(e\in\{1,3\}\),
\(v\mid n,x\). The second divisibility for \(J\) is \(A\mid864J\).
Its additional factor \(x\) implies \(u\mid27J\), so \(2048nA\mid108J\).
The size bound forces \(J=0\), **not by itself a contradiction**.
But \(J=2x(x-1)R\) and \(R(0,0)=-8\); hence \(v\mid8\), so \(v=1\)
and \(u=1\) or \(3\). The second connector has \(A\mid864Q\), so
\(2048\cdot2^aB\mid27Q\). Thus \(2048nA\le108uQ<1944nA\), impossible.
Neither a finite curve theorem nor an assumed lack of integral roots is
needed. The [executable coefficient check](verify/cubic-two-unit-jets.py)
is independent of the Lean kernel proof.
