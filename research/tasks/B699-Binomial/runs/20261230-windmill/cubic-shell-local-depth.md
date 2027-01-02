# Local retention of the full depth: every cubic row, even in adversarial short intervals

Here a window need not be placed at a chosen slope. After seeing the
entire row an adversary chooses **any interval** of legal column
indices. The conclusion concerns **almost all columns within every
such window**, not every column in a window. This exchanges the two
quantifiers of the [specific complete strips](binary-rich-pascal-strips.md).

Write \(B(n)=2^{v_2(n)}\), \(x_p=v_p{n\choose3}\),
\(L_p(n,j)=(x_p-v_p{n\choose j})_+\) for the two prescribed small
colors \(p=3,5\). Fix \(\epsilon,s>0\). For an interval \(I\) write
\(\langle L_p^s\rangle_I=|I|^{-1}\sum_{j\in I}L_p(n,j)^s\).

**One color.** For either prescribed \(p\), as \(n\to\infty\),
\[
 \sup_{|I|\ge n^\epsilon n/B(n)}\langle L_p^s\rangle_I=o(1).
\]
**Two colors.** At the shorter scale,
\[
 \min_{p\in\{3,5\}}\ 
 \sup_{|I|\ge n^\epsilon\sqrt{n/B(n)}}\langle L_p^s\rangle_I=o(1).
\]
The same better-concentrated color works for **all** windows of that
row; it need not be the same color in different rows. A vacuous
supremum over no windows is read as zero. No effective convergence
rate or starting size is asserted. The comparison is to the **actual,
possibly unbounded full depth** of the same row's third coefficient,
not merely to a prechosen exponent.

**Original \(i=3\) implication.** On *every* sufficiently large row
of the public necessary shape \(n=2^h u,\ 3u^3<2^h\) (odd \(u\)),
\(B(n)>3^{1/4}n^{3/4}\).
Where at least one of 3,5 is active, on every legal interval of length
at least \(n^{1/4+\epsilon}\) all but a proportion tending uniformly
to zero share an active prescribed prime with the original third
column. Where **both** are active the same holds on every interval
of length at least \(n^{1/8+\epsilon}\), even if its start depends
on the digits of the row. These are respectively \(11/15\) and \(1/5\)
of cubic-shaped rows by fixed odd residue classes, not proportions
of counterexamples. For \(n=2^h\) even the one-color full-depth
conclusion applies in every \(n^\epsilon\)-length interval.

This strengthens the [earlier fixed-odd-part result](third-depth-retention.md):
the odd part may vary all the way to the cubic boundary, no exponent
is discarded, and the interval need not occupy a fixed proportion
of the row. It is **not** a proof of the whole indicator, since a
single exceptional column suffices to keep the original question open.

## The arithmetic input: two sparse low words cannot occupy too much information

Pad the \(k\) least significant digits with leading zeros if necessary,
and count adjacent **changes**. Here is the precise pair of facts used.
Write \(Q_3=3^k,Q_5=5^\ell\le n\); all cut lengths below are powers
of the indicated base, not searches over possible primes.
For each fixed \(\eta>0\):

1. If \(B(n)Q_p\ge n^{1+\eta}\), the change count of that low
   \(p\)-word tends to infinity.
2. If \(Q_3,Q_5\ge n^\eta\) and
   \(B(n)Q_3Q_5\ge n^{1+\eta}\), the **larger** of the two low-word
   change counts tends to infinity.

We give the argument since a full-word digit-change theorem alone
would not justify truncating both words. The inputs are the rational
\(S\)-adic Subspace Theorem [integer-forms statement, §2](https://doi.org/10.18910/68354)
and the classical [Evertse–Schlickewei–Schmidt unit equation
theorem](https://annals.math.princeton.edu/2002/155-3/p04).
Full-word antecedents include Senge–Straus, Stewart, and later
[Bugeaud's surveys/applications](https://arxiv.org/abs/1704.00432);
we do not claim the general digit-complexity phenomenon or these
Diophantine inputs as new.

Suppose first both change counts stay bounded on an infinite sequence.
Writing the digits from the units up as \(d_i\) gives
\[
 (p-1)n\equiv -d_0+\sum_{i=1}^{k-1}(d_{i-1}-d_i)p^i\pmod {Q_p}.
\]
Thus the two right sides \(S_3,S_5\) have boundedly many terms.
Take a subsequence with fixed coefficients and number of terms.
Consolidate same-base terms at bounded exponent distance (making
that distance fixed), retain just one coordinate \(1\) for bounded
powers, and retain a basis list of pure powers \(v_i\) including
that constant. Within either base all remaining distinct exponents
separate to infinity and nonconstant coordinates tend to infinity.

**Independence on infinite subsequences.** No nontrivial fixed
rational homogeneous relation between this list can hold infinitely
often. Otherwise pass to a minimal vanishing subsum on a subsequence
and divide by one term. The unit equation theorem gives finitely many
nondegenerate tuples of ratios because the coordinates belong to
\(\langle3,5\rangle\). Two powers of the same base could then have
a fixed ratio only at bounded exponent distance; a power of 3 and
a power of 5 can have a fixed rational ratio infinitely often only
if both exponents are fixed. A single constant coordinate introduces
no exception.

Apply the Subspace Theorem to the integer vector \((n,1,\{v_i\}_{v_i\ne1})\)
at \(\infty,2,3,5\). At all places use coordinate forms, except
that at \(p=3,5\) the \(n\)-coordinate is replaced by
\((p-1)n-S_p\). Its coefficient of \(n\) is nonzero, so the local
systems are independent. Every pure-power coordinate contributes
one to the product across the places. The \(n\)-coordinate contributes
at most \(n/[B(n)Q_3Q_5]\le n^{-\eta}\); heights are \(O(n)\).
Some fixed rational relation must therefore hold on an infinite
subsequence. By the independence just proved it must express \(n\)
as a rational combination of pure coordinates. At least one growing
coordinate has nonzero coefficient. Suppose it is a power of 3.
Now at **5 alone** replace that pure coordinate by \(4n-S_5\), using
the expression for \(n\). This form has nonzero coefficient on the
chosen power of 3, which has 5-adic norm one. All other forms may
remain coordinate forms. On the pure vector the new product is
\(O(Q_5^{-1})\ll n^{-\eta}\), so another application forces a
pure relation, a contradiction (if the new form vanishes this
contradiction is immediate). If the chosen power belongs to 5,
use the 3-adic form instead. This proves (2).
For (1) use only \(\infty,2,p\) with the single sparse low word.
The first application expresses \(n\) in powers of \(p\); at 2
replace any participating coordinate by \(n\), since all such
coordinates are odd. The product is \(O(1/B(n))\), and
\(B(n)\ge n^\eta\) follows from \(Q_p\le n\). This gives the same
contradiction. Both arguments are qualitative.

## The uniform finite tail estimate

For active \(p\), write \(r=n\bmod p\le2,\ t=v_p(n-r)\) and
\(d=1\) if \(p=3\), otherwise \(d=0\). Then \(x_p=t-d\).
Take the largest \(Q=p^k\) not exceeding the prescribed minimum
window length (rounded up to an integer and bounded by \(n\)).
For one-color windows the first arithmetic fact applies, after
shrinking the exponent margin to absorb rounding. For the two-color
windows use both such powers; each is at least \(n^{\epsilon/2}\)
and \(B(n)Q_3Q_5\ge n^{1+\epsilon}\) for all large \(n\).
If a threshold exceeds the length of any interval there is nothing
to show. In the good low word the change count grows. This ensures
\(t<k\) and that the number \(D\) of nonmaximal digits from positions
\(t,\ldots,k-1\) grows: the first \(t\) digits are zero apart
from the units digit, and every higher change touches a nonmaximal
digit. Inactive colors have identically zero deficit.

For a uniform column residue modulo \(Q\), let \(b\) count initial
low positions through \(t\) before its residue first exceeds \(r\).
Then \(\Pr(b\ge h)\le(r+1)p^{-h}\) for \(1\le h\le t\), zero for
\(h>t\). The first \(t\) positions contribute \(t-b\) borrows.
Independently let \(Z\) count the higher positions before \(k\)
at which the column digit alone is strictly above the row digit.
They force \(Z\) more borrows, regardless of all still higher digits.
The [Lean proof](PascalLocalDepthMix.lean) certifies this disjoint
lower bound for the actual binomial in every legitimate column.
In particular for uniform residues and \(h\ge1\) the fraction of
residues that could give \(L_p\ge h\) is at most
\[
 (r+1)p^{-d-h}\,\mathbb E[p^{-Z}]
  \le (r+1)p^{-d-h}\bigl(1-(p-1)/p^2\bigr)^D .
\]
Every interval of length at least \(Q\) multiplies this upper bound
by at most two (each residue occurs at most \(\lceil |I|/Q\rceil\)
times). Summing the geometric tail against \(h^s-(h-1)^s\) proves
all fixed positive moments, uniformly in the interval.

## Why the powers \(1/4\) and \(1/8\) cannot just be removed

These sharpness statements concern **the prescribed colors**, not
counterexamples to Erdős or lower bounds for arbitrary shared primes.

For a single color fix \(p=3\) or 5 and let \(W=p^k\). Set \(t_0=2\)
for 3, \(t_0=1\) for 5, and prescribe
\(n\equiv 2-p^{t_0}\bmod W\). Then the third column has depth one,
but all digits from \(t_0\) to \(k-1\) are maximal. Take
\(2^h\asymp W^3\) with a sufficiently large fixed implied factor and
choose \(u\) odd in \([W,3W]\) giving the prescribed residue for
\(n=2^h u\). The cubic condition holds, \(W\asymp n^{1/4}\),
and in \(4\le j\le W/2\) a positive fraction
(\(j\bmod p^{t_0}\le2\)) have depth zero. The construction can
also be placed **in the bulk** for one color: choose
\(D_0=\lceil\log_p(100\,2^h W)\rceil\) and take the odd \(u\)
in the same residue class nearest \(2.5p^{D_0}/2^h\). Now
\(u\asymp_p W\), and increasing the initially fixed dyadic factor
guarantees the same cubic condition. The leading row digit is 2,
so the interval starting at \(p^{D_0}\) of length \(\lfloor W/2\rfloor\)
lies below \(n/2\), and the same positive fraction still has depth
zero. These intervals are around \(0.4n\), not an endpoint effect.

For both colors set \(W=3^k,\ W\le5^\ell<5W,\ U=W5^\ell\).
Take \(2^h\asymp U^3\) with a sufficiently large fixed factor.
By the elementary CRT choose odd \(u\in[U,3U]\) so \(n=2^h u\)
is \(2-9\bmod3^k\) and \(2-5\bmod5^\ell\). These are cubic rows
with both reference depths exactly one and \(W\asymp n^{1/8}\).
In \([4,W/2]\) every \(j\) that is \(0,1,2\bmod9\) **and**
\(0,1,2\bmod5\) has both named depths of \({n\choose j}\) zero;
that fraction tends to \(1/5\). Thus at the critical *constant*
scale even the same-column two-color loss can have positive density.
This last example is near an endpoint; it does not prove optimality
restricted to bulk two-color windows.

**Evidence.** [Exact small and boundary controls](verify/pascal-local-depth-mixing.py):
433 finite local-tail checks, 22,932 ordinary integer binomial
comparisons, and five simultaneous boundary rows up to 116 bits.
The two local positional lemmas compile in the locked Lean environment.
The asymptotic Diophantine and moment conclusions above are paper
theorems, not Lean proofs of the Subspace or unit equation theorem.
No literature priority or resolution of the original index is claimed.
