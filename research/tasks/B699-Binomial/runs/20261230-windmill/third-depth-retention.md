# When Pascal columns retain the entire fixed-color depth of column three

**What changes.** Earlier [pointwise estimates](third-index-pointwise-sparse-pascal.md)
treat each *fixed* power of 3 and 5 separately. This result compares a
column to the **actual exponent in the same row's third coefficient**,
with no fixed upper bound on that exponent. Only the two predetermined
colors 3 and 5 are compared. This is not a common-factor algorithm and
does not eliminate every column or an entire open Erdős #699 index.

Put \(x_p(n)=v_p\binom n3,\ y_p(n,j)=v_p\binom nj\), and
\(L_p(n,j)=(x_p-y_p)_+\), for \(n\ge3,\ 0\le j\le n\). A zero deficit
means all the reference coefficient's depth in that named color survived.
When \(x_p=0\) this alone says nothing about the conjecture.

* On any sparse binary automatic family of rows tending to infinity,
  both deficits vanish **on a proportion tending to one in each row**.
  In fact every fixed positive moment of each deficit tends to zero.
  This includes \(n=2^h u\) with fixed odd \(u\), even when the reference
  depths are unbounded along the chosen exponents.
* On arbitrary growing rows, the **smaller of the two row-averaged positive
  moments** tends to zero. On doubly active rows this guarantees that
  nearly all columns retain at least one genuine reference depth. On a
  general row the better-concentrated color can be inactive; this is not
  a coverage theorem on every singly active row.
* These statements hold also for the legal columns \(4\le j\le n/2\), or
  any window occupying a fixed positive fraction of the row. The fixed
  odd-part rows eventually meet the public cubic envelope \(3u^3<2^h\);
  we do **not** infer the sparse-binary conclusion for *all* variable
  odd parts in that envelope, nor that every residual column is settled.

## Exact switches and finite counts

Write \(d=1\) for \(p=3\), \(d=0\) for \(p=5\). If \(n\bmod p>2\),
the reference is inactive. Otherwise put \(r=n\bmod p\le2\) and write
\(n=Qq+r,\ Q=p^t,\ p\nmid q,\ t\ge1\). Since \(n\ge3\), \(q>0\).
In the three consecutive factors defining \(\binom n3\) the only
multiple of \(p\) is \(n-r\); hence \(x_p=t-d\).

At level \(e\) an outgoing borrow occurs precisely when
\(j\bmod p^e>n\bmod p^e\), by Kummer. In particular, on an active row
**all** reference borrow positions are also borrow positions for the new
column iff
\[
 j\bmod p^{d+1}>r .
\]
Indeed the reference incurs a borrow at \(d+1\); at every reference
borrow one has \(e\ge d+1,\ n\bmod p^e=r\), and the column residue can
only grow with \(e\). This gives full-depth domination, stronger than
the previous first-power mask. It is not necessary for domination of the
*total count*: different borrow positions may compensate.

For a column \(j=Qk+s,\ 0\le s<Q\), the exact value is
\[
 y_p=
 \begin{cases}
    v_p\binom qk,&0\le s\le r,\\
    t-b(s)+v_p\binom{q-1}{k},&r<s<Q,\quad
    b(s)=\max_{0\le z\le r}v_p(s-z).
 \end{cases}
\]
In the second branch \(k<q\); the valuations defining \(b\) are of
positive integers. Among the first \(t\) levels the no-borrow positions
are exactly the initial \(b(s)\): residue at most \(r<p\) means
congruence to one of \(0,\ldots,r\), and any nonzero level singles out
the same \(z\). In the upper block a borrow is determined by comparing
\(k\bmod p^e\) to \(q\bmod p^e\), strictly in the first branch, weakly
in the second. Because \(p\nmid q\), subtracting one changes this latter
comparison to the strict comparison with \((q-1)\bmod p^e\). This also
proves the formula for the shortened final block.

Define \(a_k=v_p\binom{q-1}{k}\), \(c_k=v_p\binom qk\),
\(G_p(v)=\sum_{k=0}^v p^{-v_p\binom vk}\). For \(\ell\ge1,\ T=t-d-\ell\),
the number of columns with \(L_p\ge\ell\) is exactly
\[
 (r+1)\left\{\sum_{k=0}^{q-1}(p^{T-a_k}-1)_+
            +\#\{0\le k\le q:c_k\le T\}\right\}.
\]
In a full low block the residues for \(b\ge d+\ell+a_k\) are the \(r+1\)
disjoint classes modulo \(p^{d+\ell+a_k}\), excluding their initial
representatives \(0,\ldots,r\); this gives the first sum including its
positive-part cutoff. Those initial representatives in all blocks give the
second term. The formula is valid even when \(T<0\).

## Pointwise vanishing with moving reference depth

Divide the finite count by \(n+1\). Each positive part is at most its
exponential term, and \({\bf1}_{c_k\le T}\le p^{T-c_k}\), so
\[
 \Pr_j[L_p\ge\ell]\le (r+1)p^{-d-\ell}
            \frac{G_p(q-1)+G_p(q)}q .                         \tag{1}
\]
This is uniform in \(q,t,\ell\). In particular every fixed positive
moment is controlled by a constant times the same normalized sum:
sum the geometric tail against \(\ell^a-(\ell-1)^a\).

Write \(D_p(v)\) for the number of nonmaximal digits, and
\(\Delta_p(v)\) for the number of changes between adjacent digits
in the ordinary base-\(p\) representation. For \(v>0\), compare
the legal columns to a full padded digit block. At each of the \(D\)
nonmaximal digits, the probability of the column digit alone already
forcing a borrow is at least \(1/p\), independently across those
digits *before* restricting to the legal row. Bounding the legal sum
by that full-block sum gives
\[
 G_p(v)/(v+1)\le p\bigl(1-(p-1)/p^2\bigr)^{D_p(v)}.
\]
Thus the normalized transform tends to zero if the digit changes grow
(\(\Delta_p(v)\le2D_p(v)\)). In forming \(n=p^tq+r\) the appended low
word consists of zeros with at most one nonzero units digit and adds at
most two changes. Passing from \(q\) to \(q-1\) changes only one digit,
since \(p\nmid q\); \(q=1\) cannot occur along growing digit complexity.
Both transforms in (1) therefore vanish whenever \(\Delta_p(n)\to\infty\).
Inactive rows have identically zero deficit.

For bounded \(K\), words with at most \(K\) changes form a sparse regular
language. [Albayrak–Bell, Theorem 1.1](https://arxiv.org/abs/2304.09223)
gives finite intersection for sparse automatic sets in multiplicatively
independent bases. It follows that \(\max(\Delta_3,\Delta_5)\to\infty\)
on arbitrary growing rows, and both change counts grow along any sparse
binary automatic set. This proves the pointwise claims. The quantitative
digit-change bound cited in the [earlier note](third-index-pointwise-sparse-pascal.md)
can also be inserted in (1). Neither a formalization of the external
theorem nor a full Lean proof of these limits is claimed.

## The opposite regime: exact geometric depth loss

Fix \(q,r\), and let \(t\to\infty\). For each fixed \(\ell\), eventually
\(T\ge\max(a_k,c_k)\), and the finite count simplifies exactly to
\[
 (r+1)(p^{T}G_p(q-1)+1).
\]
Consequently \(\Pr(L_p\ge\ell)\to
(r+1)p^{-d-\ell}G_p(q-1)/q\). Conditional on a positive deficit, its
limiting tail at \(\ell\) is \(p^{1-\ell}\), independent of the upper word.
Thus nonzero losses can persist on these different row families; there
is no uniform all-rows version of the single-color conclusion.

The largest normalized amplitude \(G_p(q-1)/q=1\) occurs exactly for
the primitive multipliers \(1\le q<p\). Among \(q\ge p\) coprime to
\(p\), the next largest is
\[
 1-\frac{p-1}{p(2p-1)},\qquad q=2p-1\text{ only}.
\]
Indeed in a nonfull primitive row the fraction of first-power zeros is at
least \(1/(2p-1)\), with equality only at \(q=2p-1\), by the
[near-full classification](pascal-density-island.md). Each such zero
lowers the transform by at least \(1-1/p\). In the extremal row
\(2p-2\) its single zero column \(p-1\) has depth exactly one.


## Sharp two-color phase change when both reference depths grow

Fix \(r_3,r_5\in\{0,1,2\}\) and any loss thresholds
\(\ell_3,\ell_5\ge1\). Range over rows
\(n\equiv r_3\bmod9,\ n\equiv r_5\bmod5\), with **both**
\(x_3(n),x_5(n)\to\infty\). Let \(F(n)\) be the actual fraction with
\(L_3<\ell_3\) **and** \(L_5<\ell_5\). Set
\[
 a_3=(r_3+1)3^{-1-\ell_3},\qquad a_5=(r_5+1)5^{-\ell_5}.
\]
Then the sharp lower limit is
\[
 \liminf F(n)=
 \begin{cases}
 1-\max(a_3,a_5),&r_3\ne r_5,\\
 1-\max(3a_3/4,\,5a_5/6),&r_3=r_5.
 \end{cases}                                                   \tag{2}
\]
The upper limit is 1 in all nine cases. Sampling the legal lower half
gives the same limits by exact reflection \(j\leftrightarrow n-j\) and
removal of only \(O(1)\) endpoints. Here the liminf takes the infimum
over all sequences with the stated residues and two diverging depths.
In particular, for exact retention (\(\ell_3=\ell_5=1\)), equal low
residue \(r\) gives respectively **\(5/6,2/3,1/2\)**. Without requiring
depths to diverge the older sharp lower limits are \(4/5,3/5,2/5\) in
these three residue classes: the low-mask theorem gives the lower inequality
for full retention as well, and full retention is contained in the old
first-power event. Thus retaining *growing powers* can give a stronger
worst-case guarantee under the joint deep-row hypothesis, not a weaker one.

**Proof.** In the finite count above, replacing each positive part by
\(p^{T-a_k}\) costs at most one per term. Uniformly even in a moving
upper word \(q\) and threshold \(\ell\) this gives
\[
 \Pr(L_p\ge\ell)=(r+1)p^{-d-\ell}G_p(q-1)/q+O((r+1)p^{-t}).
\]
Indeed the count error is in \([-(r+1)q,(r+1)(q+1)]\) before the
\(n+1\) normalization, and replacing that normalization by \(p^t q\)
in the leading term only adds another bounded multiple of \(p^{-t}\).
At least one of the two color failure probabilities tends to zero in
the sense that their minimum tends to zero, by (1) and cross-base digit
changes. Therefore \(1-F\) differs from the larger failure probability
by \(o(1)\); no independence of the column tests is needed.

For \(p\nmid q\) the elementary binomial identity gives
\[
 v_p{q-1\choose j}=v_p(j+1)+v_p{q\choose j+1},\qquad
 \frac{G_p(q-1)}q\le\frac1q\sum_{k=1}^q p^{-v_p(k)}
                  \in[p/(p+1),\,p/(p+1)+1/q).
\]
The interval describes the **right-hand average**, not a lower bound on
\(G_p(q-1)/q\). Expand \(p^{-v_p(k)}\) as
\(1-(1-1/p)\sum_{a=1}^{v_p(k)}p^{1-a}\); after summation the floor
errors have total weight strictly less than one. Equality in the first
inequality occurs iff all coefficients in row \(q\) are \(p\)-units.
In particular for \(q=p^m-1\) it is exact. These are fixed-color digit
facts, not estimates for unprescribed prime factors.

If \(r_3=r_5=r\), both specified powers divide the *same* number
\(n-r\). Thus the upper word \(q=(n-r)/p^t\) contains an unbounded power
of the other fixed color and tends to infinity. The last display bounds
its amplitude by \(p/(p+1)+o(1)\). If the residues differ we have only
the general bound 1. This gives the lower inequalities of (2).

For sharpness choose the color \(p\) giving the larger indicated
amplitude and write \(w\) for the other color. In the equal-residue case
take \(q=p^m-1\), \(n=p^t q+r\), with \(m\to\infty\) multiples of
\(\varphi(w^b)\) for \(b\to\infty\), and \(t\to\infty\). Both depths
grow and the upper-word amplitude tends to \(p/(p+1)\).
In the unequal case take \(q=1\) and \(n=p^t+r_p\). The unit
\(r_w-r_p\bmod w^b\) occurs among powers of \(p\) for each \(b\):
3 generates the units modulo \(5^b\) and 5 those modulo \(3^b\).
Indeed the order is maximal in the first residue field, and
\(v_5(3^4-1)=v_3(5^2-1)=1\); the elementary binomial lifting argument
successively multiplies the order by \(w\). There are arbitrarily
large eligible exponents. Consequently both depths grow while the
selected upper-word amplitude is exactly 1. None of the sharp examples
is asserted to meet the separate public cubic *binary odd-part*
condition. To attain the upper limit 1, impose increasing fixed
powers in the two residue congruences via CRT. For each resulting
arithmetic progression the number of rows with bounded digit-change
count in either base is polylogarithmic up to height \(X\), so that the
progression contains rows of arbitrarily large complexity in both.
Use a diagonal sequence and (1).

[Independent exact automaton and center checks](verify/two-deep-pascal.py)
check the full fixed-row valuation polynomial coefficients against
ordinary binomials through row 160 for both colors and verify both-color
enclosures throughout \(3\le n<280\). On the equal-residue rows
\(n=5^m(5^m-1)+2,\ m=2\cdot3^k\), the rigorous enclosures for
\(F\) converge to \(1/2\); on \(n=5^{2\cdot3^k}+1\) the unequal-residue
enclosures converge to \(3/5\). The printed decimal endpoints are
rounded displays; the checker uses exact rationals. The upper-word
valuation identity is also kernel-verified in the companion Lean file;
the sharp double-depth theorem itself is a paper proof.

## Evidence

[Lean](ThirdDepthRetention.lean) checks the coordinatewise support
equivalence and the actual third-column depth comparison on its residue
mask, plus both low- and high-level borrow switches. Its five audited
declarations use only the usual three kernel axioms or a subset. The
aggregate count, geometric law, moment and automatic-set consequences
above are paper proofs. [Independent Python reconstruction](verify/third-depth-retention.py)
uses ordinary integer binomials on 32,106 entries and an independent
digit-subtraction routine on larger rows; it checks 2,475 finite tail
counts, of which 813 are already in the exact saturated regime, as well
as the second-amplitude extremizers through multiplier 700.
For general background on fixed-row valuation distributions see
[Eric Rowland, *The number of nonzero binomial coefficients modulo a
prime power*](https://arxiv.org/abs/1001.1783). No historical priority
is claimed.

For new sharp binary-divisibility refinements in the equal-2 class, including the exact extremizing quinary words, see [Quinary envelopes](quinary-dyadic-envelope.md).

For an exact whole-triangle rare-cell law, its Gaussian/geometric limits and a power-saving estimate on the published odd-part envelope, see [Rare cells](third-depth-rare-cells.md).
