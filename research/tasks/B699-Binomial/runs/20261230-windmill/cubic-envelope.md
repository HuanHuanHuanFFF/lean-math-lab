# A gcd threshold and a cubic envelope at the third index

**Theorem.** Put \(m=\gcd(n,j)\). If \(3<j\le \lfloor n/2\rfloor\) and \(j\le m^2\), then the original common-prime assertion holds for this triple at index 3. Neither variable is bounded. The hypothesis is not claimed necessary. For example, \(j=t^2, n=4t^3+t\) for \(t\ge2\) has gcd \(t\), so the endpoint covers an infinite family with unbounded reduced numerator. No statement for the whole third index follows.

## Argument

Suppose the pair is bad, write \(n=bm, j=am\) and \(S=(n-1)(n-2)\). The [two-row argument](cubic-farey.md) gives \(4\mid n\), \(n>100\), \(b>2a\) and \(S\mid6a(b-a)(b-2a)\). In fact **\(S\mid3a(b-a)(b-2a)\)**: \(S\equiv2\pmod4\), whereas at least one of \(a,b-a,b-2a\) is even. The old integral quotient must therefore be even.

The positive multiple bounds \(S\le 3a(b-a)(b-2a)\). Multiplying by \(m^2\), the right side becomes \(3a(n-j)(n-2j)<3aS\). Hence every bad pair has **\(m^2<3a\)**, equivalently **\(m^3<3j\)**. If \(j\le m^2\), then \(a\le m\) so \(m<3\) and \(j=4\). But the previous endpoint height bound gives \(n\le1+3j^2\le49\), contradicting \(n>100\).

There is also a sharper row-coordinate envelope. With \(d=b-2a\),
\[
4b^6-48[3a(b-a)d]^2=(b^2-3d^2)^2(4b^2-3d^2)\ge0 .
\]
Consequently \(12S^2\le b^6\), and since \(n>100\) implies \(30S>29n^2\), one gets **\(10m^3<3n\)**. The underlying continuous cubic profile peaks at \(d/b=1/\sqrt3\); this is *not* an attainability claim for exceptional binomial pairs. These necessary conditions sharpen yesterday's \(m^2\le7a\) and \(m^3\le n\). No full solution or priority claim.

## Verification

[Lean source](lean/CubicEnvelope.lean); [clean replay script](verify/replay-cubic-envelope.sh). From the repository root in the pinned Lake environment: `bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-cubic-envelope.sh /tmp/windmill-envelope-fresh` (use a new directory for independent replay). The original-coordinate theorem is `cubic_of_column_le_gcd_sq`, not a theorem about an arbitrary input's factorization. Top-level assertions are in Prop. Lean 4.33.1; transitive axioms: propext, Classical.choice, Quot.sound.
