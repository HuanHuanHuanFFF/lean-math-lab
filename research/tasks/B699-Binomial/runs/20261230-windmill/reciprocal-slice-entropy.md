# Reciprocal-direction entropy dichotomy for the Pascal gasket

**Question.** At slope \(1/M\), how sparse are the row prefixes \(x\)
for which the *named* color \(p\) is absent from
\({x\choose\lfloor x/M\rfloor}\)? Can the polynomial exceptional
language used for the [dyadic tubes](dyadic-pascal-tubes.md) extend
unchanged to other integer reciprocals?

**Answer.** Fix a prime \(p\), integer \(M\ge2\), and fixed depth
\(S\ge1\). Write \(\lambda_{p,M}\) for the spectral radius of the
explicit zero-depth word graph below. Among \(k\)-digit rows
the number with depth \(<S\) has exponential rate \(\lambda_{p,M}\),
independent of \(S\). There is a dichotomy:
\[
 \lambda_{p,M}=1\iff M\text{ is a power of }p;
 \qquad 1<\lambda_{p,M}<p\quad\text{otherwise}.
\]
At powers of \(p\) the count is [polynomial in \(k\)](bulk-lag-spectrum.md).
At all other integer reciprocals even the zero-depth prefixes grow
exponentially. This rules out the same polynomial-list explanation;
it does **not** disprove a dyadic-center statement at other slopes.
The graph and its branching argument are fixed-base symbolic
combinatorics, with no unknown prime or witness search.

## Prefix graph and upper bounds

Read the row in base \(p\), most significant first, starting at
remainder \(r=0\). Digit \(d\in[0,p-1]\) emits the quotient digit
\(b=\lfloor(pr+d)/M\rfloor\) and moves to \(s=(pr+d)\bmod M\).
Retain the edge if \(b\le d\), counting parallel edges with distinct
digits separately. By Lucas this reads precisely the zero-depth words.
Every state \(r<M\) is reachable by spelling \(r\) from zero.

There is a uniform forbidden word length: choose \(L\) with
\(p^L\ge pM\). From any state one of the continuations has
\(rp^L+A\equiv-p\bmod pM\), \(0\le A<p^L\). The last row digit is
zero while the last quotient digit is \(p-\lceil p/M\rceil\ge1\).
Thus at most \(p^L-1\) of the \(p^L\) continuations are retained.
In particular \(\lambda<p\). There is an all-max-digit cycle, so
\(\lambda\ge1\).

For depth \(<S\), at most \(S-1\) positions may have \(b>d\), since
each such position forces a distinct outgoing Kummer borrow. Break a
word at these positions: each intervening accepted block of length
\(l\) has \(O((l+1)^M\lambda^l)\) possibilities, uniformly in its
start, by the Jordan bound for this finite matrix. There are polynomially
many splits and boundedly many choices for the exceptional digits.
Conversely inside a recurrent component of radius \(\lambda\) the
number of length-\(l\) paths from any fixed vertex is at least
\(c\lambda^l\), by comparing the all-ones vector with a positive
Perron eigenvector. Reach it by a fixed prefix with nonzero leading
digit: any positive remainder can be spelled directly; if the optimal
component contains only state zero, either a nonzero internal digit
is available (prepend its returning loop), or \(\lambda=1\) and a
positive all-max prefix of each length suffices. These bounds give the
claimed exponential rate with polynomial factors. No independence of
individual digits of a dyadic power is asserted.

## The branching proof

For \(M=p^a\), the zero-depth condition says the \(a\) digit
subsequences in residue classes of place are nondecreasing; only
polynomially many words qualify. If \(p\nmid M\), the zero state
has the zero loop and the distinct returning loop spelling \(M\):
the quotient is 1 and the last digit of \(M\) is positive. Iterating
two aligned loops gives exponential growth.

It remains to prove branching for \(M=P m,\ P=p^a,\ a\ge1,\ m>1,\
p\nmid m\). Write \(y=r+1\), using representatives \(1,\dots,M\)
(so residue 0 is written \(M\)). Writing the input as
\(d=p-1-j\), an edge is allowed exactly when
\[
 j(M-1)\le p(M-y),\qquad y'\equiv py-j\pmod M .
\]
Max digits (\(j=0\)) permute the states \(y=Pk,\ 1\le k<m\) by
multiplication by \(p\bmod m\). From **each** nonzero cycle of this
permutation we can take a non-max edge or short path and return to
one of these nonzero cycles. It suffices to end with \(m\nmid y'\):
another \(a\) max digits restore divisibility by \(P\) while keeping
\(m\nmid y'\).

Here are the details of that assertion. Along the cycle consider the
periodic base-\(p\) digits of \(k/m\); the next digit is
\(\lfloor pk/m\rfloor\). At any digit \(\le p-2\), the decrement
\(j=1\) is admissible. It works unless \(pPk=1\bmod m\), which
can hold for at most one \(k\) on the cycle. At a digit \(\le p-3\),
both \(j=1,2\) work as edges and at least one gives a nonzero residue.
Every cycle has a non-max digit. Therefore the only exceptional
possibility is a repetend containing a single \(p-2\) and only
\(p-1\) elsewhere, with \(pPk=1\bmod m\) at that position.
If its period is \(\ell\), then
\[
 k/m=1-p^{\ell-1}/(p^\ell-1).
\]
The congruence forces \(\gcd(k,m)=1\); the fraction is reduced, so
\(m=p^\ell-1\) and \(p^a=-1\bmod m\). Among
\(1,p,\dots,p^{\ell-1}\) this is impossible except for
\((p,m)=(3,2)\) or \((2,3)\) with odd \(a\) in the latter case.
Indeed reflection would require \(p^j=p^\ell-2\) for some \(j<\ell\).

For \(p=3,m=2\), start at \(y=M/2\), take decrements \(1,1\);
the intermediate value is \(M/2-1\), hence both choices are allowed,
and the final residue is nonzero mod 2. For \(p=2,m=3\), start
at \(M/3\). If \(a=1\) the values for \(1,1\) are \(2,3,5\).
If odd \(a\ge3\), the choices \(1,0,1\) visit
\(2M/3-1,\ M/3-2\), then a value nonzero mod 3. All are admissible.

Choose one connector for every nonzero max-digit orbit. Only finitely
many orbits exist, hence some form a directed cycle of connectors.
Connect their endpoints by max digits within the orbits. This gives
a closed walk containing a non-max digit, based in a max-only cycle.
Repeat the two closed walks to equal length; arbitrary concatenations
give \(2^t\) distinct words of the resulting block length times \(t\).
This completes the paper proof, including mixed denominators with an
arbitrarily large \(p\)-power factor.

## Consequences on the original dyadic rows, with the correct quantifiers

Take \(p=3\) or \(5\) and \(n=2^h\). For *fixed* \(S\ge1\), in every
fixed progression of exponents, the upper and lower limiting
frequencies of seeing some legal \(j\) with
\(|j-n/M|\le\epsilon n,\ v_p{n\choose j}<S\), as
\(\epsilon\downarrow0\), are both
\[
   \epsilon^{\,1-\log_p\lambda_{p,M}+o(1)}.
\]
This follows from the already proved [coarse/fine prefix sandwich
and Benford rotation](bulk-lag-spectrum.md). For \(M=2\) the lower
witness \(j=p^e\lfloor x/2\rfloor\) is still on the permitted side of
the central boundary. This is a **frequency in exponents**, not an
eventual assertion, or a variable-reference-depth estimate.

At the central slope, for odd \(p\) put \(h_0=(p+1)/2\).
The two-state zero-depth matrix has rows
\((h_0,h_0-1),(0,1)\). There are exactly \(2h_0^k-1\) accepted
length-\(k\) strings allowing leading zeros.

**Why even an exact center is not interchangeable with the tube at
one third.** Kummer gives
\(3\nmid {2x\choose x}\) iff every ternary digit of \(x\) is 0 or 1.
In particular the exceptional exact dyadic centers have exponents
shifted by 1 from the classical Erdős ternary-digit set. The November
2026 preprint by [Han Yu, arXiv:2611.35742v1](https://arxiv.org/abs/2611.35742v1)
improves the counting exponent to \(\log_3 2-\delta\) for some
\(\delta>0\), not a finiteness theorem. See also [J. C. Lagarias,
JLMS 2009](https://doi.org/10.1112/jlms/jdn080).

Even insisting on the very same active congruence from the one-third
tube does not remove this obstacle: put \(x=2^{H-1}\),
\(q=9\lfloor x/9\rfloor+1,\ n=2q,\ j=q\).
Then \(|n-2^H|\le14,\ n=2\bmod9\), so \(3\mid {n\choose3}\).
If the digits of \(x\) above the last two places are all 0 or 1, then
\(3\nmid {n\choose j}\). Consequently an **all-large-\(H\)** central
analogue, even with row half-width just 14 and only the exact central
column tested, would imply that every sufficiently large power of 2
has a ternary 2 above its last two places, in particular the weak
Erdős ternary-digit conjecture. This is not an equivalence with #699:
the original question allows other primes on the same triple.

**Evidence and placement.** [Independent checker](verify/reciprocal-slice-entropy.py)
uses ordinary integer binomials (91,000 tests), exact strongly
connected components for 596 graphs, and 10,504 explicit orbit
connectors for bases 2, 3, 5, 7 versus the proof criteria. The new
dichotomy is a paper argument, not a Lean certification; priority is
not established. Related classical work on typical sections of a
different, usually binary gasket includes [Bárány–Ferguson–Simon
(2012)](https://doi.org/10.1088/0951-7715/25/6/1753); we do not
identify a typical-slice theorem with this specified finite-prefix
direction.