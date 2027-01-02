# Entire cubic rows on the critical binary shell, from mixed-radix clusters

There is a difference between a complete *interval* of columns on every
shell row, and a family of actual original rows in which **not a single
legal column remains**. This note obtains the latter by combining a new
interior statement about two prescribed Pascal masks with a **separately
attributed** endpoint result. It does not solve the cubic index.

**Interior theorem (independent paper proof).** There exist constants
\(\xi,\gamma>0\). For each fixed \(C>0\), outside \(O(H^{1-\gamma})\)
integers \(h\in[H,2H]\), the following holds **simultaneously** for
every integer \(1\le U\le h^\xi\), \(N=U3^h\), every row
\(n=N+r,\ 0\le r\le C N^{3/4}\), and every \(r<j\le n/2\):
\[
                3\mid {n\choose j}\quad\text{or}\quad
                5\mid {n\choose j}.
\]
The exceptional exponents therefore have natural density zero. This
statement does not require a binary restriction. If \(n\bmod9<3\)
and \(n\bmod5<3\), both colors are active on the *same* third column,
so each \(j>r\) satisfies the original statement for \(i=3\).
Neither a growing unknown prime nor a factorization procedure is involved.

**Whole-row corollary with public input.** The [Plasma AI cubic guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three)
and [residue groups, §8](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_residue_groups)
state that for each fixed positive rational \(c\), only finitely many
bad cubic pairs have \(j\le c n^{3/4}\). This is presented there as
an unconditional repository deduction, **not** the distinct statement
conditional on abc. Taking this endpoint result as an input (not
reproved or formalized here), every sufficiently large doubly active
row in the interior theorem is completely good at \(i=3\): the
endpoint \(j\le r\) lies in that public range, and the rest was
covered above. There is no claim that the small columns use only
3 and 5, or that reading the public statement independently checks
its proof chain.

This reaches the published *necessary* cubic shell \(n=2^k u\),
\(u\) odd, \(3u^3<2^k\) even where \(u\asymp n^{1/4}\); unlike
[the earlier complete-row examples](third-index-two-fixed-colors.md)
it does not merely overshoot that condition. More precisely, fix any
compatible odd residue class imposing the two activity conditions,
say \(n=1\bmod45\); one can additionally prescribe any fixed compatible
congruences. There is a constant \(C\) large enough that through \(X\)
there are \(\gg(\log X)^{1+\xi}\) **distinct**, completely good rows
in the shell in those classes. The whole shell has order \(X^{1/4}\):
this lower bound does not prove positive density there. Passing these
conditions does not mean a row was previously known to be unresolved
after every other published test.

**Literature correction (2027-01-02).** The [public conductor bound already implies effective finiteness at the critical odd-part scale](cubic-conductor-frontier.md). Our fixed-color interior proof and specific finite certificate remain independent in the senses stated, but the asymptotic complete-row consequence for the displayed $u\asymp n^{1/4}$ family is not an exclusion beyond the literature.

## Why the many disjoint clusters can be erased simultaneously

Write \(P=3^h\); for large \(h\), \(r<P\). Lucas says that a ternary
nonzero column \(j=VP+s,\ 0\le s<P\) has a ternary digit subword of
\(U\) in \(V\) and of \(r\) in \(s\). In particular \(s\le r\).
For legal \(j>r\), \(1\le V\le U/2\). Its entire cluster lies in
\(|j-(V/U)n|\le r\). We show that outside the exceptional exponents
*all* these enlarged intervals miss the quinary nonzero Pascal mask;
the conclusion does not rely on independence of the two masks.
For example, if \(U\ge4,\ U=1\bmod3\), column \(j=3^h\) is genuinely
ternary nonzero. Both \(j\) and \(n-2j\) divided by \(n^{3/4}\)
then diverge even if \(U\) grows here, so the public endpoint theorem
alone does not cover it by its location.

**Uniform translated-slice estimate.** Let \(A,D\) be coprime positive
integers, \(B=A+D\), with arbitrary integral shifts of the two summands
\(Az+a,Dz+d\). Modulo \(5^m\), the number of residues \(z\) on which
their \(m\) low digits add without a carry is at most
\[
 B^\kappa(\sqrt{15})^m,\qquad
 \kappa=2\log_5(5/\sqrt{15})=1-\log_5 3 .
\]
If all three coefficients are units at 5, the exact answer is \(3^m\)
by the [affine carry identity](affine-carry-universality.md). Otherwise
exactly one of \(A,D,B\) is divisible by 5, to order \(l\le\log_5 B\).
Use the digits \(x_i\) of a unit summand as free coordinates. A slow
summand has the form \(5^l t x+b\bmod5^m\) with \(t\) a unit. For
position \(i+l\) its digit is a permutation of \(x_i\) given the
digits below \(i\). Carry-free addition thus requires
\(x_{i+l}\le\pi_i(x_i)\), where the permutation is fixed before
\(x_i\) is read (use digit reversal). When the *row* is slow, the same
statement follows from no borrow in row minus the unit summand,
without reversal. Multipliers and intercepts may be read modulo
\(5^m\); no assumption on their size or signs is needed.

Pair successive blocks of \(l\) digits and retain only the constraints
from the first to the second block of each pair. After fixing the
first block, the second has at most
\(\prod_{i=1}^l(1+\pi_i(x_i))\) choices. Sum this product over the
first block **backwards**: the last permutation depends only on
earlier digits and the sum over its own digit is always \(1+\cdots+5=15\).
Conditional on any earlier history, one pair contributes at most
\(15^l\); an unpaired suffix has length less than \(2l\). This gives
the stated bound even if \(l>m\). Sharpness of the upper constant
\(\sqrt{15}\) is not asserted; the [ternary adaptive envelope](third-index-sharp-envelope.md)
uses a sharper rearrangement. A uniform polynomial cost in \(B\)
is what matters here.

**Counting exceptional phases.** Let
\(\alpha=\log_5 3\). The [fixed real-log and discrepancy argument](cubic-shell-critical-rows.md)
gives interval discrepancy \(O(H^{-\eta})\) for the \(H\) consecutive
phases \(\{h\alpha+\beta\}\), uniformly in \(\beta\), for some
\(\eta>0\). Take \(5^m\asymp H^{\eta/2}\); if \(5^J\le N<5^{J+1}\),
set \(Q=5^{J+1-m}\). It vastly exceeds \(r\). The leading prefix
\(x=\lfloor n/Q\rfloor\) differs by at most one from
\(\lfloor N/Q\rfloor\). For a column from the cluster at \(A/B=V/U\)
in lowest terms, its leading prefix \(y=\lfloor j/Q\rfloor\)
differs by at most two from \(\lfloor Ax/B\rfloor\). A surviving
quinary column has no borrow on *all* prefix digits so the low
\(m\) digits of \(y,x-y\) must add without a carry.

Split \(x=Bz+b\) by \(0\le b<B\). For each of the bounded rounding
errors, the two summands are affine in \(z\) with coefficients \(A,D\).
There are \(O(B^{1+\kappa}(\sqrt{15})^m)\) candidate prefixes by the
preceding bound; an endpoint prefix with one extra digit can simply
be counted separately. Each actual prefix cell translates to at
most a bounded number of intervals of length \(O(5^{-m})\) for
\(\{\log_5 N\}=\{h\alpha+\log_5 U\}\), with the one-cell enlargement
included. Thus, for \(T=(2H)^\xi\), summing over the at most \(T^2\)
choices of \(U,V\), the exceptional fraction is bounded by
\[
 O\!\left(T^{3+\kappa}(\sqrt{15})^m(5^{-m}+H^{-\eta})\right).
\]
Choose \(0<\xi<\eta(1-\log_5\sqrt{15})/[4(3+\kappa)]\) to obtain a
strict power saving. The same conclusion for each fixed \(C\) gives
a density-one set for that \(C\); no uniform assertion over unbounded
\(C=C(h)\) follows.

**Putting actual shell rows in the bands.** Fix an odd modulus \(q\)
and one compatible class (include 45 in \(q\)). Choose the least
dyadic \(M>(3(2N)^3)^{1/4}\). Among the odd \(u\) above \(N/M\)
and spaced by \(2q\), one congruence class makes \(Mu\) the requested
residue. Hence \(N\le n=Mu<N+2qM<N+C(q)N^{3/4}\). Since \(n<2N\)
eventually, \(M^4>3n^3\) and the cubic shell condition is strict,
while \(u\asymp N^{1/4}\). Use \(U=1\bmod3,\ U\ge4\) to make the
centers unique by their exact exponent of 3. Two comparable centers
are separated by at least \(3^{\min h}\gg N/(\log N)^\xi\), so their
thin bands are disjoint for large \(N\). Choose \(h\) in a dyadic
block of length comparable to \(\log X\), for instance near
\((\log X)/(4\log3)\), whose centers remain below \(X/2\).
The good exponents and these \(U\)'s give the claimed lower bound.

## A particular critical-shell row, with no unknown asymptotic cutoff

Take \(h=61,\ U=14\),
\[
 n=1780428651433834238154398236672,\qquad
 r=n-14\cdot3^{61}=3874753690554032042230 .
\]
Its exact dyadic factor is \(2^{76}\) and odd part \(23563777\);
\(3u^3<2^{76}\), \(n\bmod9=1,\ n\bmod5=2\). In the half row, its
five possible nonzero upper ternary labels above the endpoint are
\(V=1,2,3,4,5\). **The same cutoff \(5^{36}\) serves all five**:
\((V3^{61})\bmod5^{36}>n\bmod5^{36}\) and adding any \(s\le r\)
doesn't wrap the former remainder. Thus 5 covers all their columns,
including \(j=3^{61}\), a column that 3 genuinely misses. The
quantitative inequality \(18r^2(r-1)^2\le(n-2)(n-1)^2\) holds.
With [Paul Lee's exact endpoint theorem, pinned source, lines around i3_bound](https://github.com/Paulee314/erdos699-lean/blob/b45542b556275d0dbcd9275ca9b4b341d0f47337/Erdos699/I3.lean#L339),
the original conclusion follows for every single legal column.

**Verification levels.** [Lean](MixedRadixCrown.lean) proves the exact
two-block ternary identity, the general finite cluster cover, the
interval borrow lemma and the unconditional entire interior of this
101-bit row at its actual binomial coefficients. The whole-row Lean
adapter has Lee's endpoint theorem as an **explicit hypothesis** in
the input; neither that independent toolchain nor the analytic density
proof has been compiled here. The five axiom audits contain only the
standard three. No formalization of the analytic theorem is claimed.
[Reproducible arithmetic controls](verify/mixed-radix-crown.py)
use 5,698 direct ordinary-binomial comparisons, 140 small exact
cluster checks and 592 translated-slice bound tests. Of 2,403
doubly active, genuinely cubic-shaped test rows for the stated five
mantissas and \(56\le h\le160\), 2,393 passed the enlarged interior
certificate and 20 also passed the **explicit** Lee radius. These are
counts for the supplied deterministic test, not a global density.
The specific results have no established literature-priority claim.
