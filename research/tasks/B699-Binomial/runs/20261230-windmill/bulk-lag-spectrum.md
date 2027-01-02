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

* At \(1/p^a\), \(a\ge1\) fixed, the exceptional frequency at first
  depth \(S=1\) is \(\asymp\epsilon(\log(1/\epsilon))^{a(p-1)-1}\).
* At \(1/p\), for any fixed \(S\ge1\), it is
  \(\asymp\epsilon(\log(1/\epsilon))^{S(p-1)-1}\).
  Both fixed-depth assertions hold in any fixed arithmetic progression
  of exponents. In particular this describes genuine first-power
  losses on progressions where the reference contains the named color.
* At \(1/p\) put **\(S=v_p{n\choose3}\)** on the original row instead.
  The exceptional frequency is now \(\asymp\epsilon^{\alpha_p}\), where
  \[
  \tau=p^{1/(p-1)},\qquad
  \lambda_p=1+\frac{1-1/p}{\tau-1},\qquad
  \alpha_p=1-\log_p\lambda_p .
  \]
  Numerically \(\alpha_3=0.41065552\ldots,\ \alpha_5=0.40272741\ldots\).
  This holds over all exponents and also **conditionally on \(h=1\bmod60\)**,
  where both colors are active and the public binary odd-part confinement
  holds. The same all-exponent law at 5 holds for reference \(i=4\) and
  for \(i=5=p\), after trimming to \(j>i\).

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