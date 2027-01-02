# The accumulation spectrum of individual Pascal row densities

Fix \(p=3\) or \(5\) and an integer \(a\ge1\). Write
\[
 s_{p,a}(n)=\frac{\#\{0\le j\le n:p^a\nmid {n\choose j}\}}{n+1},
 \qquad \mathcal S_{p,a}=\{\lim_i s_{p,a}(n_i): n_i\to\infty\}.
\]
This is a statement about densities of entire rows, not a test for any
particular column. All arguments below for a single color also work for a
fixed prime \(p\ge2\).

**Spectrum theorem (paper proof).** \(\mathcal S_{p,a}\) is a countable compact
subset of the rationals. Its \(\omega\)-th Cantor–Bendixson derivative is exactly
\(\{0\}\); its next derivative is empty. Thus individual row densities do not
fill any interval, even after taking all subsequential limits. Zero is the only
point surviving arbitrarily many successive deletions of isolated points.
For \(a=1\) the two largest values are \(1\) and \(2(p-1)/(2p-1)\). The latter
is attained precisely in rows \(n=(2p-1)p^t-1,\ t\ge0\); a full row is precisely
\(n+1=b p^t,\ 1\le b<p\). The gap includes **all** finite rows, not merely their limits. The [near-full island theorem](pascal-density-island.md) sharpens this: for every fixed power the second level is \(1-1/(2p^a-1)\), and the complete interval above \(1-1/p^a\) has an explicit classification.

For instance, at \(p=3\) no row can have first-power survival between \(4/5\)
and 1, and \(4/5\) occurs in rows \(4,14,44,\ldots\). At \(p=5\) the
second level is \(8/9\), in rows \(8,44,224,\ldots\). These statements
about individual rows have no counterpart in an unconditioned triangular
average. No priority is asserted for the topological characterization.

### Counting by a finite borrow process

Read the \(L\) ordinary digits of \(n\) from bottom to top. First draw \(j\)
as a uniform string of \(L\) independent base-\(p\) digits allowing leading
zeroes. Keep the incoming borrow bit and the cumulative number of outgoing
borrows; discard a path after \(a\) outgoing borrows and require a final bit of
zero. By Kummer, the surviving probability is \(P=C_{p,a}(n)/p^L\), where
\(C_{p,a}=(n+1)s_{p,a}\). The final-bit condition is essential: it means \(j\le n\).
For a digit \(d\), an incoming bit \(b\in\{0,1\}\) gives probabilities
\((d+1-b)/p\) to clear and \(1-(d+1-b)/p\) to borrow. This finite rational
matrix description is classical; see [Eric Rowland, *The number of nonzero
binomial coefficients modulo \(p^\alpha\)*](https://arxiv.org/abs/1001.1783).
It is not a new formula for computing a single row.

A run of **maximal** digits \(p-1\) cannot start a borrow. Until an existing
borrow clears, every step at which it persists consumes one unit of budget.
Therefore after \(a\) consecutive maximal digits every still admissible path
is in state zero for the incoming bit. Additional maximal digits act as the
identity on these surviving states. This is an **exact** stabilization of the
normalized transition matrix, not a decay estimate. Appending maximal digits
at the least-significant end also leaves \(s_{p,a}\) unchanged: no borrow has
yet started, and both numerator (count) and denominator multiply by \(p\)
per digit. Every finite row density is consequently realized along an unbounded
sequence, so \(\mathcal S_{p,a}\) is the closure of the set of finite densities.

### Compactifying sparse defects

A digit different from \(p-1\) is a defect. With \(D\) defects, the probability
that fewer than \(a\) of their independent column digits exceed the respective
row digits is at most
\(\Pr(\mathrm{Bin}(D,1/p)<a)\). Every raw mismatch forces an outgoing borrow,
whether or not there was an incoming one. Since \(p^L/(n+1)\le p\) for a
canonical nonzero row, \(s_{p,a}\le p\,\Pr(\mathrm{Bin}(D,1/p)<a)\).
In particular all rows with density bounded away from zero have a uniformly
bounded *number* of defects (not a uniform bound on their positions).

Fix \(D\) and their ordered deficiencies \(\delta_i=p-1-d_i>0\), now listed
**most-significant first**. Strip an arbitrary trailing maximal run. The
remaining word is encoded by \(D\) gaps \(g_0,\ldots,g_{D-1}\): the leading
maximal run and the maximal runs between successive defects. The \(i\)-th
defect has position \(r_i=i+\sum_{j<i}g_j\) starting at the leading position 1
(\(1\le i\le D\)). The high end must not be a leading zero; if \(g_0=0\),
require \(\delta_1<p-1\). The all-maximal word and the zero row are harmless.
Then
\[
 (n+1)/p^L=1-\sum_{i=1}^D\delta_i p^{-r_i}.
\]
Compactify each gap by adding \(\infty\) as the only accumulation point.
The denominator extends continuously (use \(p^{-\infty}=0\)) and stays at
least \(1/p\). The numerator \(P\) above depends only on the finitely valued
\(\min(g_i,a)\) by exact stabilization, hence is continuous on the same
compactification and always rational. The denominator is rational there too:
only finitely many summands occur, including at the boundary. Every valid
compactified word is approximated by finite valid words, so these prescriptions
give the entire bounded-defect spectrum, not just a superset. In particular,
for \(a=1\) the box numerator is simply \(\prod_i(1-\delta_i/p)\), including
for defects escaping arbitrarily far from the leading end.

There are countably many bounded-defect words with gaps in
\(\mathbb N\cup\{\infty\}\), and countably many choices of \(D,\delta_i\). The
earlier binomial tail therefore proves the assertion about rational positive
limits. Also \(0\) is a limit, e.g. rows with arbitrarily many deficient
digits. Compactness follows either from closure or the sequential definition.

### Exact derivative height

For a compact space \(X\) write \(X'\) for its nonisolated points and
iterate this operation (intersection at the first limit ordinal). In
\((\mathbb N\cup\{\infty\})^D\), after \(k\) deletions any surviving vector
has at least \(k\) infinite coordinates, so derivative \(D+1\) is empty.
Restricting the leading-digit condition does not introduce any accumulation.
For a continuous map \(f\) from a compact metric space,
\(f(X)'\subseteq f(X')\): lift distinct approaching values, take a convergent
subsequence and use continuity. Iteration gives the same finite upper bound
for image derivatives and for finite unions of such images. In a neighborhood
of every positive density a common finite \(D\) suffices (use half its value
in the tail bound). No positive point can survive all derivatives.

For the matching lower bound, put \(D\) **unit** deficits into a long word,
with at least \(a\) maximal digits between successive defects and above the
highest one. One isolated defect under a uniform column starts a borrow with
probability \(1/p\); the subsequent maximal run clears it geometrically.
For computing probability of fewer than \(a\) total borrows its cost has law
\[
 \Pr(Y=0)=1-1/p,\qquad \Pr(Y=k)=(p-1)/p^{k+1}\quad(k\ge1).
\]
The truncated costs of separated defects are independent for this event:
give each defect its own independent digit and next \(a\) higher digits;
a still unresolved path has already exceeded the budget. Equivalently
convolve these truncated distributions. Thus \(A_D=\Pr(\sum_{i=1}^D Y_i<a)>0\)
is the box survival probability, regardless of the actual sufficiently
separated positions. Increasing \(D\) strictly decreases \(A_D\) (there is
positive mass at zero and at cost at least \(a\)); \(A_D\to0\) by the same
binomial tail.

For fixed \(D\), and any \(k\) fixed well-separated defect positions
\(r_1<\cdots<r_k\) with the required leading padding, the value
\[
 A_D/(1-\textstyle\sum_{i=1}^k p^{-r_i})
\]
belongs to derivative \(D-k\). For \(k=D\) it is an actual density. Descend
in \(k\) by taking the next fixed position to infinity: the preceding-level
values are distinct and converge to the displayed one. Therefore
\(A_D\in\mathcal S_{p,a}^{(D)}\). As these distinct positive points tend to
zero, zero survives every finite deletion. This proves both derivative claims.
This proof does not declare the denominator of a finite row to be constant.

### Exact first-power derivatives, not just their height

Write \(\mathcal F_p\) for the finite first-power row fractions (including
1). For \(k\ge0\) define \(T_k\) to consist of 0 and all numbers
\[
      f\prod_{i=1}^m (b_i/p),\qquad f\in\mathcal F_p,\quad m\ge k,
      \quad 1\le b_i<p .
\]
Then \(\mathcal S_{p,1}^{(k)}=T_k\) for each finite \(k\).
The distinction between limits along increasing **row indices** and
derivatives of a set of **distinct values** matters here.

The bounded-defect formula proves \(\mathcal S_{p,1}=T_0\):
retain the defects that stayed at finite positions to obtain a finite
row fraction \(f\); each escaping defect contributes exactly its
factor \(b_i/p\). Conversely these escaping factors can be placed
in any increasingly remote positions. For the successor step, a sequence
of distinct elements of \(T_k\) tending to \(x>0\) has bounded \(m\)
since each factor is at most \((p-1)/p\). Pass to a subsequence with a
common product. The remaining finite row fractions are distinct. At
least one of their boundedly many defects must escape; otherwise their
high digit words stabilize up to harmless trailing maximal digits and
the fractions are constant. Thus \(T_k'\subset T_{k+1}\).
Conversely, append an increasingly long run of maximal digits and one
nonmaximal digit \(b-1\) to a finite row \(n\), at its low end.
The new fraction is
\[
  \frac{p^t C_{p,1}(n)\,b}{p^{t+1}(n+1)-(p-b)}.
\]
These are distinct and tend to \(f b/p\). Leave the other \(m-1\)
factors in place to see that every positive member of \(T_{k+1}\)
is in \(T_k'\); zero is approached by positive products of arbitrarily
many factors. This proves the derivative formula.

**Binary closed form.** The positive binary spectrum consists exactly of
\(2^e/N\) with \(N\) odd and positive, \(e\) integral, and
\(e\le\operatorname{popcount}(N)-1\). Its exact Cantor–Bendixson rank
(the last derivative containing it) is
\(\operatorname{popcount}(N)-1-e\). Indeed every reduced finite binary
row \(N-1\) has fraction \(2^{\operatorname{popcount}(N)-1}/N\) by
Glaisher's count. All escape factors equal \(1/2\), and the form with
odd \(N\) is unique. Consequently every finite binary row fraction
has rank zero, despite repeating along infinitely many rows.
This last property fails for base 3: the finite fraction \(1/2\) on
row 3 also equals \((3/4)(2/3)\) from row 7 and one escaping defect.
Its rank is exactly one since \((2/3)^2<1/2\).

**Finite rank test for rational input.** For any fixed prime \(p\)
the formula does not require enumerating unbounded row lengths. Given
\(0<x\le1\), choose a representation and remove trailing maximal digits
in the finite row (so its row size \(N=n+1\) is prime to \(p\)).
If its canonical word has length \(L\), \(D\) defects, and \(m\) extra
factors, then
\[
 x\le p\big((p-1)/p\big)^{D+m},\qquad
 \nu_p(x)=L-D-m .
\]
The second equality uses the fact that only a maximal digit has multiplier
divisible by the fixed prime \(p\). The empty word can represent row zero.
The first inequality bounds \(D+m\); the second bounds \(L\).
Consequently membership and the last derivative containing a positive
rational reduce to finite checks. The [exact rational verifier](verify/pascal-density-rank.py)
uses small-digit products instead of enumerating all words, checking each
resulting potential row directly with Fine's formula. For example the base-5
finite fraction \(1/3\) has rank one as well, with a distinct-value limit
from row 23 and the factor \(2/5\). This is a fixed-base spectrum test, not
an input factorization or an algorithm for the Erdős problem.

### An elementary largest-gap certificate

For \(a=1\), discard trailing maximal digits without changing the fraction.
A one-digit remainder always has full support. Otherwise write the reduced
row \(n=pk+d,\ k\ge1,\ 0\le d\le p-2\). By Fine,
\[
 s_{p,1}(n)\le (d+1)(k+1)/(pk+d+1)\le 2(p-1)/(2p-1).
\]
After clearing denominators the slack in the second inequality is exactly
\((p-1)(k-1)+(p-2-d)((2p-1)k+1)\). It vanishes only at \(k=1,\ d=p-2\),
where the first inequality is also an equality. This proves the claimed
finite realizations. No new larger accumulation value appears since the
interval is already empty of finite values.

### Consequence for the two fixed colors in the cubic index

Combine the single-base result with the [independent pointwise density theorem](third-index-pointwise-sparse-pascal.md):
for fixed powers \(a,b\), all limiting pairs \((s_{3,a},s_{5,b})\)
belong to the two coordinate axes, and each axial value from the corresponding
one-color spectrum is realized. A positive first coordinate forces the
second to vanish along its realizing sequence, and conversely; both coordinates
vanish together on \(n=2^h\). Hence the joint limit set is exactly the union
of the two axial copies of the spectra.

On a fixed doubly active residue progression \(n\bmod9,n\bmod5\in\{0,1,2\}\),
the progression's individual spectra are subsets of these countable rational
sets. Along it, every limiting fraction of legal cubic columns certified by
**both** named primes is rational: it is \(1-\max(s_3,s_5)+o(1)\) on each row,
with the same full-row fractions as above. The [nine sharp endpoints](third-index-pointwise-sparse-pascal.md#sharp-bounds-on-every-active-congruence-class)
do **not** delimit a continuously filled interval. No conclusion rules out a
particular exceptional legal column, and no unresolved index is settled.

**Verification and scope.** [Lean](PascalDensitySpectrum.lean) verifies
maximal-run saturation for an arbitrary continuation, the arithmetic gap
inequality and the resulting dichotomy for the actual whole-row coefficients
at 3 and 5; it does not formalize the Cantor–Bendixson argument or the full
Kummer interpretation. [Independent Python](verify/pascal-density-spectrum.py)
compares 3,608 row/prime-power counts with ordinary binomial coefficients,
50,000 first-gap/equality cases, and 60 exact separated-defect convolutions.
For Lean, compile FixedRowMixture then SparsePascalSurvival first in the
repository's pinned Mathlib environment. The classical finite row count is
not being claimed as original, and the topology statement has not been
submitted or peer-reviewed.
