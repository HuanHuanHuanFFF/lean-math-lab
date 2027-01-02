# How often does a tiny macroscopic window meet a bad Pascal column?

The earlier [bulk-window result](bulk-benford-windows.md) proves almost
sure coverage in exponent-density for any prescribed interior slope.
At the special slopes \(1/p^a\), we can measure the **sharp rate** at
which uncovered windows disappear. A key distinction: every fixed-depth
test has a near-linear power of the window width, but the test against
the *actual* same-row reference depth has a strictly smaller exponent.

Throughout \(p=3,5\) are named colors, \(n=2^h\), and \(\epsilon>0\)
is a relative half-width. For a depth \(S\ge1\), call an exponent
exceptional if some legal \(4\le j\le n/2\) with
\(|j-n/p^a|\le\epsilon n\) satisfies \(v_p{n\choose j}<S\).
Take lower and upper natural densities as \(h\to\infty\) first, then
\(\epsilon\downarrow0\). The notation \(\asymp\) below bounds **both**
densities between positive constant multiples of the expression; no
existence of a density at every boundary width is assumed.

* At **every** reciprocal place-value \(1/p^a,\ a\ge1\), and for
  **every fixed depth** \(S\ge1\), the exceptional frequency is
  \(\asymp \epsilon(\log(1/\epsilon))^{(p-1)(S+a-1)-1}\).
  This holds in any fixed arithmetic progression of exponents.
* At the same slopes, with the **actual reference depth**
  \(S=v_p{n\choose3}\), the exceptional frequency is instead
  \(\asymp\epsilon^{\alpha_p}\) independently of \(a\), where
  \(\lambda_p=\sum_{d=0}^{p-1}p^{-d/(p-1)}\) and
  \(\alpha_p=1-\log_p\lambda_p\):
  \(\alpha_3=0.41065552\ldots,\ \alpha_5=0.40272741\ldots\).
  This holds over all exponents and conditionally on \(h=1\bmod60\),
  where both colors are active. The all-exponent law at 5 extends
  to references \(i=4,5\) after trimming to \(j>i\).
* Fixed-depth exceptions concentrate at one base-\(p\) significand
  \(p^a/(p^a-1)\); moving-depth exceptions have a positive limiting
  lower share in **every** open significand interval.

A cell lost to a named color is not necessarily a counterexample. In
particular losing full depth need not even mean losing divisibility by
that color. These are all-column, fixed-slope distributional results,
not a bound on the last possible counterexample or a uniform assertion
over all exponent sequences.

## The deterministic comparison that makes the rate sharp

The following prefix comparison does not even require a reciprocal
prime-power slope. Write \(n=Qx+s,\ Q=p^e,\ 0\le s<Q\); take **any**
integer \(M\ge1\) and \(b=\lfloor x/M\rfloor\). Then
\[
 |Mj-n|<Q\ \Longrightarrow\
 v_p{n\choose j}\ \ge\ v_p{x\choose b}.                    \tag{1}
\]
Conversely the column \(j=Qb\) is within distance \(Q\) of \(n/M\)
and has **exactly** the latter depth: no low borrow is possible in its
zero suffix. Thus two nested windows, with scales differing by a fixed
factor, sandwich the existence question using the same prefix statistic.

For a proof of (1), take any borrow of the prefix at modulus \(P=p^d\).
Put \(A=x\bmod MP,\ B=x\bmod P\); then
\(\lfloor A/M\rfloor=b\bmod P>B\). In particular \(A-MB\ge M\)
and \(A\le MP-2\), since \(A=MP-1\) would force \(B=P-1\).
Now \(n\bmod MQP=QA+s\) and \(n\bmod QP=QB+s\). Their two useful margins are
\[
 QA+s-M(QB+s)\ge Q,\qquad MQP-(QA+s)\ge Q .
\]
Consequently \(Mj\), within strict distance \(Q\) of \(n\), stays in
the same \(MQP\) quotient block and its residue exceeds \(M(n\bmod QP)\).
Dividing by \(M\) gives \(j\bmod QP>n\bmod QP\), a genuine borrow in
the longer row. Distinct prefix levels lift to distinct longer levels.

For an exponent progression, any prescribed leading \(k\)-digit word
\(x\in[p^{k-1},p^k)\) of \(2^h\) has density
\(\log_p((x+1)/x)\asymp_p p^{-k}\), by an irrational rotation.
Use a coarse length \(k_-=\lfloor\log_p(1/\epsilon)\rfloor-O_M(1)\)
so \(\epsilon n<Q/M\) and a fine length
\(k_+=\lceil\log_p(1/\epsilon)\rceil+O(1)\) so \(Q\le\epsilon n\).
Equation (1) bounds the exceptional frequencies between the probabilities
of the finite prefix tests \(v_p{x\choose\lfloor x/M\rfloor}<S\)
at those two lengths. For large \(h\) the exhibited column is legal for
the slopes in question: \(p\ge3\), the slopes lie strictly below one half,
and the fixed endpoints are negligible.

## First depth at a lag of \(a\) digits

Take \(M=p^a\) and write the \(k\) row digits in **most-significant-first**
order \(d_0,\ldots,d_{k-1}\), with \(d_0\ne0\).
The prefix column digits are shifted by \(a\) places with zero padding.
Lucas says the prefix test has depth zero iff \(d_{j-a}\le d_j\) for
all \(j\ge a\). Each of the \(a\) subsequences of digits in a fixed
position class modulo \(a\) is weakly increasing. Their lengths \(l_t\)
give the exact word count (for \(k\ge a\))
\[
 {l_0+p-2\choose p-2}\prod_{t=1}^{a-1}{l_t+p-1\choose p-1}
 \asymp_{p,a} k^{a(p-1)-1}.
\]
The first chain starts at least at 1, the other chains may start at 0.
Multiplication by \(p^{-k}\) and use of the sandwich prove the first rate.

## All fixed depths at lag one

For \(M=p\) write the word as maximal constant runs. Its prefix valuation
is exactly \(R=\) **the sum of lengths of those runs immediately followed
by a descent**. Indeed subtract the one-place shifted word: a descending
adjacent pair starts a borrow, which propagates left through all earlier
equal digits of that run; an ascending pair clears it. The disjoint
segments counted this way exhaust the borrows.

With \(R<S\) there are at most \(d=S-1\) descents and each run ending in
one is of bounded length. For exactly \(d\) descents, split into \(d+1\)
increasing sequences of distinct run heights. At most \((d+1)(p-1)\)
run lengths are free: if \(d>0\) the first sequence has at most \(p-2\)
free lengths, each intermediate at most \(p-1\), and the last at most
\(p\). With no descent the leading digit excludes 0 and there are at
most \(p-1\). There are only finitely many patterns for fixed \(p,S\).
A pattern with \(F\) positive free lengths and prescribed short runs
gives \({k-O(1)\choose F-1}\) choices at sufficiently large \(k\).
The unique maximal pattern has \(S-1\) descents, each from \(p-1\) to 0
with a departing run of length one, and uses every available ascending
height in each sequence (first height 1). This also describes the
no-descent case when \(S=1\). Thus the count is eventually polynomial
in \(k\), with degree \(S(p-1)-1\) and leading coefficient
\(1/(S(p-1)-1)!\). The sandwich proves the second rate.

**Localization of the rare exceptions.** In the fixed-depth lag-one
law, conditioned on a hit as \(\epsilon\downarrow0\), the leading
base-\(p\) significand concentrates at \(p/(p-1)\): almost all leading
fixed-length prefixes start with any prescribed number of ones.
In the maximal run pattern the first freely growing length is the
initial run of ones; bounding it by a constant loses one polynomial
degree. Other patterns already have smaller degree. The upper and lower
cylinder sandwiches differ by only a constant number of places, so
the conditional conclusion carries over. In the first-depth lag-\(a\)
law the analogous concentration point is \(1/(1-p^{-a})\), whose
beginning is the repeated block \(1,0,\ldots,0\) of length \(a\):
a bounded initial run in any of the \(a\) weakly increasing chains
again costs a degree. These are statements about relative frequency,
not restrictions on each exceptional row.

## Why the moving-depth exponent is different

For \(n=2^h\) the frequencies of \(v_p{n\choose3}>R\), for \(R\ge0\),
are exactly \(3^{-R}/3\) at 3 and \(5^{-R}/2\) at 5. The active
unit residues are 1,2; the exponents of 2 cycle through the units modulo
each fixed power, and the third-column reference loses one factor at 3.
At 5 the constants for columns four and five are \(3/4,1/5\), respectively.
On \(h=1+60s,\ s>0\), the third-column depths are
\(1+v_3(s)\) and \(2+v_5(s)\), by the elementary lifting identity;
in both cases the tail is comparable to \(p^{-R}\) uniformly in \(R\).
For a fixed prefix length all these trailing tests are finite unions
of exponent progressions, so they are independent of the limiting
leading-word distribution: irrational rotation still holds in each
progression. **This uses just one base at a time**, not independence
of the leading significands in bases 3 and 5. The prefix hit probability
is therefore comparable to \(p^{-k}\sum_x p^{-R(x)}\).

Read the prefix from the units side. The previous lower row digit minus
the current incoming borrow is a state \(z\). Choosing the next upper
digit \(w\) generates a new borrow precisely when \(w>z\) and changes
the state to \(w-{\bf1}_{w>z}\). The initial state is the units digit,
with no incoming borrow. State \(p-1\) has only a single self-loop
of weight one before departure, and cannot be entered from the
core \(0,\ldots,p-2\). With general borrow weight \(0<t<1\), the
strictly positive core matrix, rows=current and columns=next, is
\[
 T_{z,v}= {\bf1}_{v\le z}+t\,{\bf1}_{v\ge z}.
\]
The leading digit must be positive: this changes just the last step
and leaves a nonzero completion from every initial core state.
For a positive right eigenvector \(V\), subtract two consecutive row
equations to get \((\lambda-1)V_{z+1}=(\lambda-t)V_z\).
Writing \(V_z=\tau^z\), the first row gives
\(\tau^{p-1}=1/t,\ \lambda=1+(1-t)/(\tau-1)>1\).
One can bound powers of the matrix above and below by constant
multiples of \(\lambda^k\) just by comparing positive vectors
entrywise with \(V\); paths lingering in the transient state add only
a geometric factor. Substituting \(t=1/p\) gives the announced exponent
by the same coarse/fine sandwich. In particular, summing fixed-depth
asymptotics without controlling their dependence on \(S\) would give
the wrong power.

**Evidence.** [Exact verification script](verify/pascal-bulk-lag.py):
5,379 scale inequalities/equalities were checked against ordinary
integer binomials; direct word valuations agree with the run rule,
lag-chain counts and rational weighted transfer. The first four
thresholds in both colors independently produce eventual polynomial
counts with top finite difference 1. The scale and spectral arguments
are mathematical proofs; numerical roots are for orientation only.
The self-similarity and borrow-count ingredients are classical (Lucas,
Kummer). We do not claim priority for the specialization or a full
resolution of the original problem.

## All powers and all thresholds: a digit-sum compression

There is a simpler mechanism that subsumes both fixed-depth special
cases above and removes the lag-one restriction from the moving-depth
result. Write \(P=p^a,\ x=Pq+s,\ 0\le s<P,\ y=x-q=(P-1)q+s\).
Write \(\sigma\) for the base-\(p\) digit sum. The balanced identity
\[
       (p-1)R+\sigma(s)=\sigma(y),\qquad R=v_p{x\choose q},
\]
is immediate from the factorial digit-sum formula and
\(\sigma(x)=\sigma(q)+\sigma(s)\). Hence all the complicated borrow
overlaps of the lagged word have disappeared in favor of one digit sum
and a bounded residue correction.

**The fixed-depth count.** For \(S\ge1\), put \(D=(p-1)(S+a-1)\).
The number of \(k\)-digit prefixes with \(R<S\) is
\[
    C_{p,a,S} k^{D-1}+O_{p,a,S}(k^{D-2}),\qquad
    C_{p,a,S}=
      \frac{\Pr(1+\sum_{i=1}^{D-1}p^{Z_i}\equiv0\bmod(P-1))}{(D-1)!}>0 ,
\]
where the \(Z_i\) are independent uniform residues \(0,\dots,a-1\).
Consequently the exceptional frequency for the **whole original
window** at \(1/P\) is
\(\asymp\epsilon(\log(1/\epsilon))^{D-1}\), on any fixed progression.
The displayed constant is for raw prefix counts; we do not assert it
as the leading constant of the window density.

Indeed \(R<S\) is \(\sigma(y)\le (p-1)(S-1)+\sigma(s)\).
For each \(s\), there is a unique \(q\) for each admissible
\(y\equiv s\bmod(P-1)\). The upper bound on the digit sum is at most
\(D\), with equality only for \(s=P-1\). Since
\((1-1/P)p^{k-1}\le y<p^k\), at least one of the two leading
positions is nonzero. A bounded digit sum \(d\) with this constraint
has \(O(k^{d-1})\) choices (represent by at most \(d\) unit tokens).
If \(y<p^{k-1}\), its leading digit must be at least \(p-1\ge2\);
this costs at least one more free position. So do any repeated token
or a leading digit greater than one. The main term therefore has
\(s=P-1,\ y=p^{k-1}+\sum_{\nu=1}^{D-1}p^{j_\nu}\), the lower
positions all distinct. Excluding a bounded number of positions just
below the top costs only \(O(k^{D-2})\) and ensures the recovered
\(x\) has length \(k\). (For \(k\) large, \(x/p^{k-1}\) is then
arbitrarily close to \(P/(P-1)\) up to that bounded prefix tolerance.)
Counting ordered lower positions by their residue classes mod \(a\),
each class has \(k/a+O(1)\) choices; divide by \((D-1)!\).
The leading position may be rotated to class zero, since
\(p^a\equiv1\bmod(P-1)\). This proves the constant.
For positivity, start with \(p-1\) tokens of each of the \(a\) classes
(their total value is \(P-1\)). Cyclically split any token of value
\(p^{b+1}\) into \(p\) of value \(p^b\), \(S-1\) times. Rotate the
classes so one token lies in class zero and reserve it for the leading
position. The remaining \(D-1\) tokens witness positive probability.

**Location of fixed-depth exceptions.** For every fixed neighborhood
of \(P/(P-1)\) in significand space \([1,p)\), the fraction of bad
prefixes outside it tends to zero, with relative bound \(O(1/k)\):
one of the free positions would have to lie a bounded distance from
the top. By the deterministic sandwich this concentration also holds
for actual exceptional exponents, with error \(O(1/\log(1/\epsilon))\)
relative to their frequency. It is a concentration law, not a necessary
condition on any individual exponent.

**Moving depths: no such localization.** For \(0<t<1\) let
\(\xi=t^{1/(p-1)},\ \lambda(t)=1+\xi+\cdots+\xi^{p-1}\).
The same identity gives
\[
       \sum_{p^{k-1}\le x<p^k} t^R\asymp_{p,a,t}\lambda(t)^k .
\]
Indeed \(t^R=\xi^{\sigma(y)}\xi^{-\sigma(s)}\) with a uniformly
bounded positive correction. The monotone map \(x\mapsto x-\lfloor
x/P\rfloor\) takes successive steps zero or one, with multiplicity at
most two. Its image includes a fixed leading-digit cylinder with the
remaining digits free; it is contained in all \(k\)-digit strings with
leading zeros allowed. The full weight of \(j\) free digits is exactly
\(\lambda(t)^j\). Both comparisons remain valid when
\(x/p^{k-1}\) is in **any prescribed open interval** of \([1,p)\):
the image of a smaller interior interval has positive relative length
and contains a full fixed-prefix cylinder for every sufficiently large
\(k\). The lower constant depends on the interval.

Combine the periodic reference-depth tail above, \(t=1/p\), leading
Benford weights comparable to \(p^{-k}\), and the two deterministic
prefix lengths. For **every fixed \(a\ge1\)**, the actual moving-depth
exceptional frequency is \(\asymp\epsilon^{1-\log_p\lambda(1/p)}\),
even after restriction to any fixed nonempty open significand interval.
This holds for the same reference columns and exponent progressions as
the lag-one moving-depth claims above. In particular every such
interval keeps a positive lower share of the moving-depth exceptions,
in contrast to the fixed-depth concentration at one point. There is
no assertion of an exact limiting conditional distribution of the
exceptional **windows**.

**Independent checks and formal scope.** The [pinned Lean module](ScaledPascalWindows.lean)
certifies preservation of each prefix borrow, the corresponding inequality
for actual binomial valuations, equality at the zero-suffix column, and
the balanced digit-sum identity (four axiom audits; standard axioms only).
The density and asymptotic counting results are paper proofs, not Lean
certificates. The [Python check](verify/pascal-bulk-lag.py) compares
ordinary binomials, direct digit borrowing, a separate residue/digit-sum
counter and the top-degree coefficient: at \(p=3,a=S=2\), the predicted
fifth difference at step two is 6, agreeing at all six successive tested
starting lengths. No literature priority is claimed for these counting
specializations.
