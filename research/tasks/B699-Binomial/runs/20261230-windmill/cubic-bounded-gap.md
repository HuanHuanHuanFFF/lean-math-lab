# Fifth-order suffixes on at least one row in every logarithmic exponent window

**Original statement.** Fix any positive odd \(u\), with **no alignment,
smoothness or size assumption**. Set \(D=2^{23}\). Say that exponent \(a\)
*passes* if every legal \(4\le j\le 2^au/2\) satisfying, for either sign,
\[
          D\mid j\pm1,\qquad D2^a\mid(j\pm1)^5
\]
has a prime \(\ge3\) dividing both \(\binom{2^a u}3\) and
\(\binom{2^a u}j\). If \(D2^L\ge2592u\), then **for every \(b\ge0\)
at least one of \(b,b+1,\ldots,b+L\) passes**, simultaneously for both
signs and all the indicated columns. This is not the claim that a
different row can be substituted for an arbitrarily prescribed original
triple. It is a new quantifier about the distribution of rows with a
certified, growing set of original columns. [Complete Lean statement:
`bounded_gap`](CubicBoundedGaps.lean).

**Proof.** If \(D\ge2592u\), all rows pass by the
[effective fifth-order theorem](cubic-fifth-contact.md). For larger \(u\),
a failing row gives an integer \(z_a\) by the
[unit-phase identity](cubic-unit-phase.md):
\[
       D|z_a|<2592u,\qquad
       u\mid 3\big(D2^a z_a-540\big).
\]
Here the factor three allows the odd component of the argument to be
\(u\) or \(u/3\); both signs give the **same** phase. Also \(z_a\ne0\),
since otherwise \(u\mid1620\), impossible for \(u>D/2592\).
Two adjacent failures imply \(u\mid3(z_a-2z_{a+1})\), since \(u\) is odd.
The integer on the right has absolute value less than
\(9\cdot2592u/D<u\), hence \(z_a=2z_{a+1}\) *as integers*.
If all \(L+1\) rows fail, then \(|z_b|=2^L|z_{b+L}|\ge2^L\),
contradicting \(D|z_b|<2592u\). Neither the two signs nor the columns
that witness different failures need agree between rows.

**Exactly sharp for this inference, not for Erdős #699.** Let \(t\) tend
to infinity and \(u=2^t-135\), an odd integer coprime to 3. Choose a large
\(B\) such that \(B+23\) differs from \(t+2\) by a multiple of the period
of 2 modulo \(u\) (it suffices that some positive period exists).
Then \(D2^B\equiv540\bmod u\).
For \(h=0,\ldots,L-1\), with \(L\) the least width satisfying
\(D2^L\ge2592u\), the integer \(z_{B-h}=2^h\) satisfies **both**
the strict size bound and the *stronger* congruence modulo \(u\)
without the factor three. Thus exactly \(L\) consecutive rows can
pass the *necessary level tests for failure*. This does not provide a
single actual counterexample. The shifted finite construction is also
checked by the Lean lemma `compatible_run`.

**A second sharpness check: uniform positive density cannot follow from
these level tests.** Let \(u=2^t-1\), odd \(t\ge25\), so \(3\nmid u\).
Use the stronger congruence \(D2^az\equiv540\bmod u\).
For \(\ell=1,\ldots,t\) representing \(a+23\bmod t\), the normalized
least absolute level is
\[
  \left\|\,\frac{540}{2^\ell(1-2^{-t})}\,\right\|_{\mathbb R/\mathbb Z}.
\]
It meets or exceeds \(2592/D=81/2^{18}\) exactly for \(\ell=3,\ldots,20\).
For \(\ell=1,2\) the unperturbed argument is integral; its perturbation
is at most \(270/(2^{25}-1)\). For \(3\le\ell\le10\) the unperturbed
distance is at least \(1/256\) and the perturbation is at most
\(68/(2^{25}-1)\). For \(11\le\ell\le20\) the argument lies between
\(540/2^{20}\) and \(1/2\). For \(\ell\ge21\) it is below threshold.
So the *exact certificate rate* on these families of exponents is \(18/t\),
which tends to zero. This says nothing adverse about the actual truth
rate of the original assertion. Contrast the [powers-of-five phase spectrum](cubic-unit-phase-spectrum.md).
This exact Mersenne spectrum and optimal-length family are paper proofs with
[independent integer controls](verify/cubic-unit-bounded-gaps.py).
