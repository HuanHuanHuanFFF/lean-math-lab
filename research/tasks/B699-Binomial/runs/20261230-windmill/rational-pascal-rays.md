# Rational rays of the Pascal gasket: which vertex slices are countable?

Fix a prime base \(p\), and write \(0<A/B\le1/2\) in lowest terms,
\(C=B-A\). In the unit triangle with coordinates (row, column), take
the closed Pascal gasket: digit pairs \((d,u)\) satisfy
\(0\le u\le d\le p-1\) in common base-\(p\) expansions. This is the
geometric limit of entries of Pascal's triangle nonzero modulo the
**prescribed** prime \(p\).

**Vertex-ray dichotomy (paper proof).** Its intersection with the
line \(y=(A/B)x\) is countable exactly when \(A/B=p^{-a}\),
\(a\ge1\). Every other rational lower-half ray has a compact subset
of strictly positive Hausdorff dimension; the whole slice has
dimension strictly less than one. Reflection gives the upper-half
geometric statement. In the finite Pascal lattice let \(N_k(S)\)
count \(0\le n<p^k\) such that
\(v_p{n\choose\lfloor An/B\rfloor}<S\), for fixed \(S\ge1\).
The count is polynomially bounded in \(k\) precisely for the same
reciprocal-power rays; otherwise it is bounded below by an exponential
with base \(>1\), and above by an exponential of base \(<p\) times
a polynomial. **The growth rate need not be independent of \(S\)**:
see the [one-ternary-carry example](rational-ray-depth-jump.md).

The [earlier envelope](third-index-sharp-envelope.md) is an **upper**
bound for translated ternary slices. This is a **lower-rate and
countability classification at a fixed vertex**, not a sharpening of
its worst-case constant. [Bárány–Ferguson–Simon (2012)](https://doi.org/10.1088/0951-7715/25/6/1753)
study dimensions and multifractal spectra of rational-direction slices
of the binary gasket. We make no claim to priority for this fixed-ray
classification. None of the claims decides Erdős #699.

## The signed-prefix graph

For a row prefix \(x\) and column prefix \(y\), set \(t=Ax-By\).
A digit pair (column \(u\), complement \(v\)) with \(u+v=d<p\)
takes \(t\) to \(pt+Av-Cu\). Infinite paths starting at zero with
bounded residuals give exactly points on the indicated ray. Every
infinite path on that ray has \(-A\le t\le C\): use remaining
fractional tails in \(Av-Cu\). A finite path describes a floor
column exactly when its final state belongs to \([0,B-1]\). Given
the initial state, final state and row word of length \(k\), its
column is unique, by \(t'=p^k t+A x-B y\).

A reachable state with two different equal-length returning words
thus gives two *different row words* and a genuine self-similar
Cantor subset of the slice (overlaps at endpoints cause no dimension
loss). It also gives exponentially many floor rows if an accepting
state is reachable afterwards. Every interior negative state can
reach a nonnegative one: while \(t<0\) use \(u=0\) and the largest
\(v\le p-1\) if the result stays negative; this increases \(t>-A\).
At the first crossing use the smallest such \(v\) to land in
\([0,A)\). Nonnegative geometric states are already accepting.
At \(t=-A\) only a single loop can remain in the interval.

For a uniformly strict upper bound at any fixed \(S\), every
prefix of **any** floor row has \(-A\le t<B\), by splitting
\(Ax-By\) into prefix and bounded suffix. A row digit 0 in a
carry-free segment forces both summand digits to vanish, hence
multiplies \(t\) by \(p\). For \(p^K>B\), no carry-free segment
can have row word \(0^K1\,0^K\): the first zero block forces
its starting state to be zero, then digit 1 leads to \(A\) or
\(-C\), and the second zero block exceeds the state bound. A row
of depth \(<S\) has at most \(2(S-1)\) places incident to an incoming
or outgoing carry. Divide the word into disjoint blocks of
\(L=2K+1\) digits. Apart from a bounded number of marked blocks all
must avoid the indicated word. This proves
\(N_k(S)\ll_{A,B,p,S}(k+1)^{2S}(p^L-1)^{k/L}\).
It also gives the strict dimension upper bound for the real slice
by its \(p^{-k}\) cylinder covers.

## Proving branching, not just detecting it numerically

1. If \(A/B=p^{-a}\), in the real slice the column digits are the
row digits shifted by \(a\), apart from countably many ambiguous
endpoints. In each of the \(a\) residue classes of positions the
row digits are therefore nondecreasing and eventually constant.
This class is countable. The [lag-spectrum bound](bulk-lag-spectrum.md)
also gives polynomial finite counts at every fixed carry depth.

2. If \(p\nmid B\), take \(F=p^\ell=1\bmod B\). The all-max
row \(F-1\) and column \(A(F-1)/B\) are carry-free and end at
state zero. Its row word differs from the all-zero returning block
of the same length. If \(A=1\) and \(p\mid B\) but \(B\) is mixed,
the [reciprocal branching proof](reciprocal-slice-entropy.md) gives
a reachable returning max-digit cycle with an alternative circuit;
the bounded division remainders describe both the finite floor
rows and the genuine limiting geometric slice.

3. Suppose \(p\mid B,\ A>1\); then \(A,C\) are units modulo \(p\).
Read a zero-carry transition *backwards* from a terminal residual
\(t\). Its row digit is fixed: \(d=(A^{-1}t)\bmod p\). We may choose
any \(0\le u\le d\) and move to \((t-Ad+Bu)/p\). The strict
interval \((-A,C)\) is invariant under these moves. Two useful long
moves use only one summand digit per place:
 - A pure-\(v\) block with \(p^\ell=1\bmod A\) sends \(t>-A\)
   to its representative in \((-A,0]\) modulo \(A\).
 - A pure-\(u\) block with \(p^\ell=1\bmod C\) sends \(t<C\)
   to its representative in \([0,C)\) modulo \(C\).

Take \(\ell\) large enough in each instance; solving the one
linear digit congruence proves the assertion, as detailed in the
[disjoint-place completion lemma](affine-carry-universality.md).
Each \(t\in(-A,0)\) has a pure-\(v\) returning block. It also has
a different route to a negative state: first go by pure \(u\) to
\(t+C>0\). If the resulting positive residual is not a multiple of
\(A\), pure \(v\) returns to a *nonzero* negative representative.
If it equals \(Az\), while \(p\mid z\) take the forced row digit
zero (divide by \(p\)). Once \(z\bmod p=d>0\), take \(u=1\):
the new residual \((Az-Ad+B)/p\) is not divisible by \(A\) since
\(A>1,\ (A,Bp)=1\). It is still interior, so a pure-\(v\) block
again returns to a nonzero negative representative.

Iterate these connectors among the finitely many negative representatives.
On a returning circuit there is a pure-\(v\) loop and a different loop
containing a nonzero \(u\). Repeat each to give equal lengths. For
forward accessibility, each such state also reaches zero in reverse:
from a negative representative the two long canonical block moves
add \(C\) modulo \(A\), allowing the representative zero; coprimality
gives termination. Reversing gives the required forward access from
zero, and the preceding accepting argument finishes the finite proof.
For exponential lower bounds at **all** sufficiently large \(k\), zero
leading digits may be padded when counting rows \(n<p^k\). In fact
one may attain every sufficiently large *exact* length here: start in
reverse at \(t=C\), use a pure-\(v\) block to reach a nonzero negative
representative (\(A\nmid C\)), then the above connectors. In forward
order the branch thus reaches \(C\), which has a self-loop with
\(u=p-1,v=0\). The initial path to a negative state has a nonzero
row digit; strip initial zeros. The standard fixed-return padding
argument applies in the mixed reciprocal graph as well; only the
cumulative statement is needed for the dichotomy.

**Checks.** [Independent graph and exact-binomial verifier](verify/pascal-rational-rays.py)
checks geometric and floor graph predictions for all reduced
lower-half slopes of denominator at most 80 in bases 2,3,5,7:
7,864 graph decisions, 1,216 exact floor-count tables and 91,328
integer binomial controls. These finite tests are not the proof.
[Lean core](PascalRationalRay.lean) checks the zero-block obstruction
and uniqueness of column words from endpoints and row labels.
The general branching and Hausdorff-dimension arguments are paper
proofs, not Lean-certified.
