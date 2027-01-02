# A binary phase alignment removes the odd-size cost in a fifth-order corridor

In addition to \(n=2^a u,\ u\) odd, assume \(u\mid 2^{a+20}-1\).
Then for either sign **uniformly in the unbounded odd part**
\[
  2^{23}\mid j\pm1,\quad 2^{a+23}\mid(j\pm1)^5,\quad
  4\le j\le n/2
  \quad\Longrightarrow\quad
  \exists p\ge3\text{ prime},\quad p\mid{n\choose3},{n\choose j}.
\]
[Both complete statements, as well as the 580-bit example, in Lean](CubicUnitPhase.lean).
The awkward constant 23 was chosen for a short uniform argument, not claimed
optimal. No restriction on the ratio \(j/n\) and no unknown finite exceptions.

**Why an alignment matters.** Take \(x=j\) or \(n-j\) in the
[fifth-order proof](cubic-fifth-contact.md). If \(D=2^r\), \(H=2^a\),
\(D\mid x-1\), \(DH\mid(x-1)^5\), then any bad original pair has an
integer \(z\) satisfying
\[
  27W=DHBz,\qquad |Dz|<2592u,\qquad DH z\equiv540\pmod v,
  \qquad v=u/\gcd(u,3).
\]
The last equation adds information not present in the size-only argument:
\(v\mid n,x\), so \(W\equiv-20\bmod v\). Since \(n=4m\) and \(v\) is odd,
\(v\mid m\), and \(B=(4m-1)^3(2m-1)^2\equiv-1\bmod v\).
Thus the allowed integer levels lie in a *specific* phase; they do not
fill all integers in an interval.

For \(r=23\) and the stated alignment, \(DH\equiv8\bmod v\).
If \(2592u\le D\), the preceding theorem already excludes this case.
Otherwise \(u>D/2592,\ v\ge u/3\), and the size bound gives
\(-v<8z-540<v\). But the only multiple of \(v\) in that interval is zero
and \(8\nmid540\). This contradiction does not require the odd part to
come from a fixed finite prime support. When \(a\le r\) the earlier
square-suffix theorem suffices directly.

**A genuinely varying-odd-part family.** Take \(u=2^t-1,\ a=5t-20\),
for any \(t\ge23\). Alignment follows from \(t\mid a+20=5t\). At both
ends exactly \(t+1\) low binary places suffice. The odd part has
\(\log u/\log n\to1/6\); the unrestricted size-only fifth-order criterion
would require \(6t/5+O(1)\) places on these same rows, and the
fourth-order criterion would require \(5t/4+O(1)\). These are comparisons
of sufficient conditions, not claims that all columns in the difference
were previously unknown by every method. When \(t=100\), the 580-bit row
\(2^{480}(2^{100}-1)\) now needs 101 places, versus 119 in the size-only
criterion and 122/123 from positive/negative fourth contact. This is
a theorem for whole arithmetic progressions of legal columns of that row,
not for all columns. Their relative density still tends to zero on the family.

[Independent integer and symbolic checks](verify/cubic-unit-phase.py).
