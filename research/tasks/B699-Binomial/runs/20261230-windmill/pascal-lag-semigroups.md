# Joint Pascal windows and normalized ideals of numerical semigroups

Two different geometric windows on the **same row** need not behave
independently. Fix a named color \(p=3\) or 5 and a nonempty finite set
of positive lags \(A\). At lag \(a\) look near the interior slope
\(p^{-a}\) on \(n=2^h\). Ask that *every* one of these windows contain
*some* legal test column whose binomial is **not divisible by \(p\)**;
the test columns in different windows need not be the same. This is
a first-depth question about one color, not a statement that two
different potential prime witnesses simultaneously fail.

Put \(g=\gcd A\), let \(S\) be the cofinite semigroup of nonnegative
integer combinations of \(A/g\), and write \(\ell=p-1\).
Let \(\mathcal E(S)\) consist of the 0-normalized semimodules:
\(0\in E\subseteq\mathbb N_0,\ E+S\subseteq E\). Every such \(E\)
contains \(S\). Write \(J=|\mathcal E(S)|\). These are classical
objects, not newly defined semigroups; \(E\) need not be closed under
addition of its own elements.

**Joint exception law.** With common relative half-width \(\epsilon\)
and the [iterated exponent-density convention](bulk-lag-spectrum.md),
the frequency of joint failure is
\[
       \asymp_{p,A}\epsilon(\log(1/\epsilon))^{g(p-1)-1}.
\]
This holds on any fixed exponent progression, in particular on
\(h=1\bmod60\) where both reference colors at \(i=3\) are genuine.
The polynomial exponent depends on the **gcd, not the largest or
the smallest of the lags**. The leading constant for the finite prefix
count contains the number \(J\); it need not be a product of the
individual rare-event constants.

**The new resonance set.** In the small-width limit the joint
exceptional significands concentrate on the finite set
\[
       \left\{X_E=\sum_{t\in E}p^{-g t}:E\in\mathcal E(S)\right\}.
\]
Every one of the \(J\) distinct points has positive share in every
iterated weak subsequential limit. We do not claim the exact relative
weights of the actual window event. For lags 2 and 3, \(J=2\) and the
new points are \(p/(p-1)\) and \(p/(p-1)-1/p\), **neither** equal to
either individual resonance \(1/(1-p^{-2}),1/(1-p^{-3})\) at
\(p=3,5\). The exceptional intersection is therefore much larger than
an independence model would predict, yet lies asymptotically away
from either marginal's typical exceptional point.

## Count of jointly admissible words

For a length-\(k\) prefix \(x\), Lucas's criterion for all lags is
exactly \(d_i\le d_{i+a}\) for its most-significant-first digits and
all \(i,i+a<k,\ a\in A\). Digits in each residue class of positions
modulo \(g\) obey the normalized \(S\) shifts. The leading digit of
class zero must be positive. Let \(N(k)\) be the number of such words:
\[
 N(k)=\frac{J^{g\ell}}{(\ell-1)!(\ell!)^{g-1}}
             (k/g)^{g\ell-1}+O_{p,A}(k^{g\ell-2}).            \tag{1}
\]
Indeed, on one class of length \(m\), a weakly increasing word along
\(S\) is specified by its nested upper level sets
\(I_j=\{i:d_i\ge j\},\ 1\le j\le\ell\).
A nonempty level set with first occupied index \(u\) is \(u+E\)
truncated at the right boundary for \(E\in\mathcal E(S)\):
extend the finite tail by including all later indices. After the
conductor \(c\) of \(S\), every normalized tail is full. If the
\(\ell\) starting indices are increasing, separated by at least
\(\max(1,c)\), and far from the right boundary, the \(J^\ell\) choices
of tails are independent and distinct. Every position within a fixed
end interval, missing level, collision or near collision costs one
degree in \(m\); even there each choice has at most \(J^\ell\) tails.
Thus unrestricted classes contribute
\(J^\ell m^\ell/\ell!+O(m^{\ell-1})\).
For the leading class the first starting index is fixed at zero; its
normalized tail is still independently selectable. This gives
\(J^\ell m^{\ell-1}/(\ell-1)!+O(m^{\ell-2})\).
Multiplication over the \(g\) classes, each of length \(k/g+O(1)\),
proves (1).

These counts are actually eventually quasipolynomial of period dividing
\(g\). For a normalized class, use the transfer graph of the last \(b\)
digits, \(b=\max(A/g)\). Any directed cycle produces a periodic word
monotone along every generator. On a period, a cyclic list of weak
inequalities must be all equalities. Since the normalized generators
have gcd one, the word is constant. Every recurrent component is
therefore a single constant word with a self-loop. There are only
finitely many possibilities for the transient path between successive
loops, and the possible times spent on a fixed list of loops have an
eventually polynomial count by stars and bars. The initial-end
conditions can be enforced in this finite graph. Multiplying the
class polynomials gives the stated quasipolynomial.

## Why these same constants and points govern a geometric question

Under uniform word counting, each choice of the **first tail \(E\)**
of the leading class has asymptotic share \(1/J\). If the other
free starting positions are all much larger than a fixed number \(B\),
then the first \(B\) digits coincide with the indicator of that tail
in positions \(0,g,2g,\ldots\), and zeros elsewhere. The exceptional
configs with a free start among those first \(B\) places cost a degree
in \(k\). Letting \(B\) grow after \(k\to\infty\) gives the equally
weighted atomic limit at the \(X_E\). Distinct tails give distinct
values (digits zero or one, \(p\ge3\)). Under Benford rather than
uniform prefix weights the limiting weights are proportional to
\(1/X_E\). Finally use one common fine and one common coarse prefix
length \(\log_p(1/\epsilon)+O_A(1)\) for **all** the windows.
The [deterministic scale sandwich](bulk-lag-spectrum.md) applies
separately at each lag, hence also to the conjunction. The sizes
are comparable by (1); applying the same bounds to nonnegative
continuous functions proves the assertions about weak subsequential
limits. No cross-base equidistribution is used.

## Ternary example and established combinatorial connections

For \(S=\langle2,3\rangle\) the only gap is 1, so a nonempty normalized
tail is either full or lacks its second position. At \(p=3\) there are
exactly **\(4k-3\)** jointly admissible \(k\)-digit prefixes for every
\(k\ge3\). The first of the two level sets has the two choices just
described. In a word of length \(k\) there are \(2k\) possible second
level sets including empty: choose their first index, and whether
its successor is present when one exists. For the nonfull first set,
exactly three choices contain its forbidden index 1 and must be
discarded. Thus the count is \(2k+(2k-3)\).

More generally, for two coprime normalized generators \(u,v\) the
existing bijection of semimodules and rational Dyck paths gives
\(J=\binom{u+v}{u}/(u+v)\). See Gorsky and Mazin,
[*Compactified Jacobians and \(q,t\)-Catalan Numbers, I*](https://arxiv.org/abs/1105.1151).
This use of rational Catalan enumeration is not an independent claim
to a new semimodule count. It is the joint Pascal rare-window
asymptotic and the positions of the resonance atoms that are being
studied here; literature priority for that specialization is unverified.

**Verification and scope.** [Lean module](LagSemigroup.lean):
actual nondivisibility iff the digit inequalities, composition of shifts,
and the \(4k-3\) count for the explicit ternary last-three-digit
transfer recurrence each compile (three standard axioms or subsets).
The word/transfer bijection and the general asymptotics are paper
arguments, not claimed as fully formalized.
[Independent standard-library verifier](verify/pascal-lag-semigroup.py):
70 true-binomial counts, 144 finite-difference checks against the
general leading coefficient, and independent gap-ideal enumeration.
No full index or unresolved counterexample space is eliminated by
these distributions.

## Inverse result: which zero-lag spectra can a single row have?

Here the variable is the displacement, not the unknown prime in the
Erdős problem. Fix \(p=3\) or 5 and define
\(R_a(x)=v_p{x\choose\lfloor x/p^a\rfloor}\) and
\(Z(x)=\{a\ge0:R_a(x)=0\}\). For a positive \(k\)-digit row:

1. **Depths are subadditive:** \(R_{a+b}(x)\le R_a(x)+R_b(x)\)
   simultaneously for all \(a,b\). Hence \(Z(x)\) is a numerical
   semigroup, with all \(a\ge k\) present.
2. **No other zero-set restriction is possible.** For every numerical
   semigroup \(S\) and every \(k\ge1\) at least its conductor, there
   is one \(k\)-digit row with \(Z(x)=S\), using only the base-\(p\)
   digits zero and one. Consequently the shortest length is exactly
   \(\max(1,\operatorname{conductor}(S))\).
3. For fixed \(S\), let \(A(E)=\{t:t+E\subseteq E\}\) be the atom
   monoid. The number of \(k\)-digit rows with **exact** zero set \(S\)
   is eventually a polynomial with leading term
   \[
    \frac{k^{p-2}}{(p-2)!}
     \#\{(E_1,\ldots,E_{p-1})\in\mathcal E(S)^{p-1}:
                   A(E_1)\cap\cdots\cap A(E_{p-1})=S\}.
   \]
   This positive coefficient is distinct from the count \(J^{p-1}\)
   testing only containment. For ternary rows and
   \(S=\langle2,3\rangle\), the exact count is \(3k-4\) for \(k\ge3\):
   subtract the \(k+1\) positive-leading, nondecreasing ternary words
   from \(4k-3\).

For (1) put \(u=\lfloor x/p^a\rfloor,\ v=\lfloor u/p^b\rfloor\).
The two ways to count \(v\)-subsets of a \(u\)-subset give
\({x\choose u}{u\choose v}={x\choose v}{x-v\choose u-v}\).
Furthermore deleting the same low digits from the row and column
cannot create extra borrows in any surviving high position. Applied
to \((x,\lfloor x/p^b\rfloor)\), this bounds the depth of
\({u\choose v}\) by \(R_b(x)\). The binomial product gives the claim.
The constant in the inequality cannot be reduced: on
\(x=p^K,\ a+b\le K\), one has \(R_a=a,\ R_b=b,\ R_{a+b}=a+b\)
by counting the single borrow chain (including the zero-lag case).

For (2), write the digits of \(x\) from the most significant end as
\(d_i=1_{i\in S}\) for \(0\le i<k\). The first digit is one.
Every \(a\in S\) preserves all digit inequalities by addition. For
\(a\notin S\), necessarily \(a<k\), and the pair
\(d_0=1>d_a=0\) witnesses failure on that very row. Shorter lengths
cannot realize a missing shift at the Frobenius number because the
shifted column is then zero.

For (3), take the separated, boundary-free threshold starts used in
(1) of the preceding section, with separation larger than twice the
conductor plus two. Testing a gap \(a\notin S\) amounts to testing
whether every one of its independent tails is preserved by shift
\(a\): any failure occurs within a bounded distance of that tail's
starting point, so it survives clipping. The complementary bad
configurations cost one degree in \(k\). The exact-set coefficient
counts precisely the displayed ordered tuples. It is positive:
\(E_1=S\) by itself detects every gap. Eventual polynomiality also
follows directly by finite inclusion-exclusion over the gaps, since
adjoining any gaps to the generators of \(S\) still gives gcd one.

**Known correspondence and what is being transferred.** For binary-valued
digits the inverse construction amounts to the classical atom monoid
of a numerical set: extend its ones by all positions past the word,
so the permitted shifts are exactly its stabilizer. For general
bounded digits, intersect the stabilizers of the threshold sets
(extend each by all positions past the word, and translate its
minimum to zero when needed). See Chen, Kaplan, Lawson, O'Neill and
Singhal, [*Enumerating numerical sets associated to a numerical
semigroup*, v2](https://arxiv.org/abs/2211.17090v2),
[Discrete Applied Mathematics 341 (2023)](https://doi.org/10.1016/j.dam.2023.08.010).
The atom monoid and inverse enumeration problem are existing
mathematics; the base-\(p\) Pascal encoding, subadditive *positive*
depths and weighted multi-threshold enumeration here should not be
confused with inventing those objects.

[Full Lean realization and subadditivity](LagSpectrumInverse.lean):
the theorem produces one actual integer with the declared number of
digits and simultaneously the required nondivisibility equivalence
for every shift, plus the length obstruction and the full-valuation
subadditivity theorem. Four clean axiom audits use standard axioms or
subsets. The eventual counting polynomial is a paper proof. The
[verifier](verify/pascal-lag-semigroup.py) also checks 110 different
cutoff/semigroup combinations through length nine, 2,044 coordinates
(including 210 evaluations by ordinary binomials), and the predicted
exact-profile leading coefficients at five example semigroups in each
of the two named bases.
