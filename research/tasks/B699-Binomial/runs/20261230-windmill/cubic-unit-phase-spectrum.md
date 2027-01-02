# Counting exponent classes certified by a fifth-order row-phase test

Fix \(u=5^b,\ b\ge2\), \(D=2^r>5184\), and \(m=5^{b-1}\). For each
row exponent \(a\), we consider all original legal columns at *either*
binary unit with \(D\mid j\pm1,\ D2^a\mid(j\pm1)^5\). The
[phase identity](cubic-unit-phase.md) has \(v=u\), not \(u/3\), because
\(u\) is coprime to 3. Dividing the necessary congruence by five, an
unexcluded level must give a nonzero integer \(w\) with
\[
      |w|<2592m/D,\qquad 2^{a+r} w\equiv108\pmod m .
\]
The residue class of \(w\) is a unit. If there is no such \(w\), every
specified original column passes. The general [Lean implication](CubicUnitPhasePass.lean)
works for any odd \(u\) not divisible by 3. Small exponents \(a\le r\)
already pass via the square-suffix theorem, even if the test is inconclusive.

**Exact count of this sufficient test.** Write \(P=4m/5\) and
\(M=\lfloor(2592m-1)/D\rfloor\). In one period of \(P\) consecutive
exponents the phase test certifies exactly
\[
                 P-2\big(M-\lfloor M/5\rfloor\big)
\]
classes, hence at least this many have the original simultaneous suffix
guarantee. Indeed 2 has order four modulo five and
\(v_5(16^{5^s}-1)=s+1\): \(16=1+3\cdot5\), and taking a fifth power
raises that valuation exactly once by binomial expansion. Raising additionally
to an exponent coprime to five preserves the valuation (the geometric
sum reduces to that exponent modulo five). Consequently 2 cycles through
all \(4m/5\) units mod \(m\). The class \(108/2^{a+r}\) does likewise.
Since \(M<m/2\), the positive and negative representatives with magnitude
at most \(M\) are disjoint and give exactly \(2(M-\lfloor M/5\rfloor)\)
unit classes. This does not assume random exponents or equidistribution of
unrelated residues.

With \(r=16\) the limiting fraction as \(b\to\infty\) is
\(1-5184/65536=943/1024\), or **92.08984375% of exponent classes**.
This is neither a percentage of all original triples nor a claim of full
coverage of the remaining classes. For \(u=3125\) the exact number is
460 out of 500; for \(u=5^{10}\), 1,438,904 out of 1,562,500.
The first finite-period count **and** its implication for every natural
row exponent under the original predicate are [fully Lean checked](CubicUnitPhasePass.lean),
including the kernel count `count500` and the theorem `original500`.
The all-\(b\) formula is a paper proof; the
[standalone checker](verify/cubic-unit-phase-spectrum.py) directly traverses
the actual periods for \(2\le b\le10\). A very different exponent spectrum
can occur on [Mersenne odd parts](cubic-bounded-gap.md).
