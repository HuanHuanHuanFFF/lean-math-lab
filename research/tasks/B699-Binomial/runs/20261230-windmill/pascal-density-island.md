# The entire near-full island of Pascal rows modulo a fixed prime power

**Question.** Among rows of Pascal's triangle in which *some* entry
vanishes modulo \(Q=p^a\), how close to 100% can the nonvanishing
fraction be? Which rows lie above the limiting cutoff \(1-1/Q\)?

Fix a prime \(p\) and \(a\ge1\). Let \(C_a(n)=\#\{0\le j\le n:Q\nmid
\binom nj\}\), and \(s_a(n)=C_a(n)/(n+1)\). Remove trailing maximal digits
by writing \(n+1=p^h N,\ p\nmid N\). This leaves the fraction unchanged:
on passing from a row to \(p(n+1)-1\), its low digit is maximal, hence
each column of the old row has \(p\) copies with the same carry count.
All powers here are of a *given* prime, including in our two named colors 3,5.

**Classification.**
1. \(s_a(n)=1\) iff \(N<Q\).
2. For \(N\ge Q\), one has \(s_a(n)>1-1/Q\) iff
   \(N+1=Bp^t\), with \(1\le B<p,\ t\ge a,\ Bp^t>Q\).
   In exactly these nonfull rows,
   \[
     s_a(n)=1-\frac{\lfloor N/Q\rfloor}{N}
            =1-\frac1Q+\frac{Q-1}{QN}.
   \]
3. The largest nonfull fraction is \(1-1/(2Q-1)\); equality holds iff
   \(n+1=(2Q-1)p^h\). The finite fractions in the entire open interval
   \((1-1/Q,1)\) are precisely those in item 2. The endpoint \(1-1/Q\)
   itself is approached, but never occurs in a finite row for \(a\ge1\)
   because the reduced denominator of any finite row fraction is coprime
   to \(p\).

Example: for \(Q=9\) the maximal nonfull fraction is \(16/17\), attained
on row 16 and its rescalings. The next fractions on the island, in descending
order, have reduced row sizes \(N=26,53,80,161,\ldots\), and tend to \(8/9\).
Rows outside the classified island have at least the fraction \(1/9\)
of their entries divisible by 9. The endpoint distinction matters: a
missing coefficient is not necessarily a missing **prime** divisor if
only its square is tested.

### The forced class and its reflection

Work on the reduced row \(N-1\). If \(N<Q\), the canonical base-\(p\)
row has at most \(a\) digits, and a legal subtraction cannot borrow out of
the highest one. Hence no column has \(a\) borrows. If \(N\ge Q\), every
column \(j=kQ-1\) with \(1\le k\le\lfloor N/Q\rfloor\) is divisible
by \(Q\) in its binomial entry. Indeed
\[
    N {N-1\choose j}=(j+1){N\choose j+1}, \qquad \gcd(N,Q)=1 .
\]
This proves item 1. The same full-support criterion is also an immediate
consequence of [Bakir Farhi's row LCM identity](https://arxiv.org/abs/0906.2295)
and is not claimed as a new theorem.

If the vanished fraction is strictly smaller than \(1/Q\), the number of
vanished entries is **exactly** \(\lfloor N/Q\rfloor\); the forced class
exhausts them. Reflection \(j\mapsto N-1-j\) takes this nonempty class
into the residue \(N\bmod Q\). It must be the same residue class, so
\(N\equiv-1\pmod Q\). This is a necessary condition, not yet a sufficient one.

### Exact transfer from the upper word

Put \(N=vQ-1\). The reduced row is \(Q(v-1)+(Q-2)\). For \(0\le x<Q-1\),
the low block in column \(Qy+x\) incurs exactly \(e=v_p(x+1)\) borrows
and leaves no outgoing borrow: the low row digit is \(p-2\), all other
low digits are \(p-1\), and the first nonmaximal column digit ends any run.
The remaining high block is an independent subtraction of \(y\) from \(v-1\).
There are \((p-1)p^{a-1-e}\) choices of \(x\) of a given \(0\le e<a\).
The remaining low residue \(x=Q-1\) is already a zero of the row modulo \(Q\).
Kummer's theorem now yields the exact identity
\[
 C_a(vQ-2)=\sum_{\ell=1}^a (p-1)p^{\ell-1} C_\ell(v-1).
\]
This specializes the classical borrow-count description (see [Eric Rowland](https://arxiv.org/abs/1001.1783));
it does not replace that theory or assert priority for an independent counting formula.

All coefficients in the sum are positive and sum to \(Q-1\). Consequently
there are **no extra zeros** outside the forced class iff \(C_1(v-1)=v\):
full support at the first power implies it for every higher power, and the
\(\ell=1\) term detects every first-power failure. By item 1 applied to the
upper word at exponent one, this is equivalent to \(v=Bp^k\) with
\(1\le B<p\). Hence \(N+1=Bp^{a+k}\), and conversely every such \(N\ge Q\)
has exactly the forced zeros. Substitution gives item 2. The smallest possible
\(Bp^t>Q\) is \(2Q\) (for \(p=2\), take \(t=a+1\)). The displayed density
strictly decreases with \(N\); this proves item 3. Taking \(t\to\infty\)
also proves that the unattained left endpoint is a limit.

**Relation to the sparse spectrum and Erdős #699.**
This describes the uppermost isolated layer of the [entire rational
accumulation spectrum](pascal-density-spectrum.md). The classification is a
single-color row theorem, not a statement about an unknown prime or every
legal column of a pair. It adds no fully solved index to Erdős #699.

**Evidence.** [Lean](PascalDensityIsland.lean) checks, for the actual binomial
coefficients at \(p=3,5\) and arbitrary exponent, the inclusion and
cardinality of the forced class, the sharp upper bound on the reduced row
when \(N\ge Q\), and the reflection necessity \(N\equiv-1\bmod Q\) under
strict supercriticality. [Lean transfer and classification](PascalDensityIslandTransfer.lean),
importing that first module, proves trailing-block replication of the exact count,
the termwise higher-power valuation identity, the first-power full-support
classification, and the complete strict near-full equivalence on reduced
nonfull rows at **both fixed colors** and every positive exponent. Six
kernel declaration audits use only `propext`, `Classical.choice`, and
`Quot.sound`. The displayed aggregated convolution and statements for
arbitrary primes are paper results, not claimed formalized. Compile after
SparsePascalSurvival in the pinned environment. [Python reproduction](verify/pascal-density-spectrum.py)
checks 96,000 full/near-full classifications and 960 direct upper-word
identities using a separate finite carry automaton; the companion checks
3,608 counts against ordinary binomial coefficients. This finite evidence
does not substitute for the universal proof. A targeted literature search
found the classical count and the LCM identity, but did not establish
priority for the full near-island classification.
