# At the cubic-shell critical width: only polylogarithmically many exceptional rows

Count **rows**, not exponents or pairs. Let \(\mathcal C\) be the actual
public necessary cubic shape \(n=2^h u,\ u\) odd,\( \ 3u^3<2^h\).
We may further restrict \(n\) to **any** fixed nonempty set of residue
classes modulo a fixed odd \(q\). These rows have order \(X^{1/4}\)
up to \(X\), including after this restriction. They are not asserted
to satisfy every known necessary condition or to be counterexamples.

Fix the **named** prime \(p=3\) or \(5\), \(P=p^a\), \(a,S\ge1\),
and \(C>0\). A row is exceptional if some legal \(3<j\le n/2\)
has
\[
 |Pj-n|\le C n^{1-\delta},\qquad v_p{n\choose j}<S .
\]
Let \(E(X)\) count them through \(X\) and \(e=(p-1)(S+a-1)-1\).
Constants may depend on all displayed fixed parameters.

- **Wider than the mesh**, \(0<\delta<1/4\):
  \(E(X)\asymp X^{1/4-\delta}(\log X)^e\), for every \(C>0\).
- **At the mesh**, \(\delta=1/4\):
  \(E(X)=O((\log X)^{e+1})\) for every \(C>0\), and
  \(E(X)\asymp(\log X)^{e+1}\) for all sufficiently large fixed
  \(C=C(p,P,q)\). No lower asymptotic for arbitrary small \(C\) is
  claimed at the transition.
- **Narrower than the mesh**, fixed \(\delta>1/4\): only finitely
  many exceptional rows, by the earlier [Subspace-Theorem strip](binary-rich-pascal-strips.md).
  This third statement, unlike the first two, is not a lattice-counting
  argument and does not provide an effective last exception.

**In particular:** throughout the actual \(i=3\) cubic shape, on
\(n\bmod9\in\{0,1,2\}\), only \(O_C((\log X)^2)\) rows up to \(X\)
can have a legal column in \(|3j-n|\le C n^{3/4}\) that does *not*
share 3 with the third column. For large fixed \(C\) that order is
sharp for the named color alone. If both 3 **and** 5 are active, there
is a further savings:
\[
 \#\{n\le X:\text{some such }{n\choose j}\text{ shares neither 3 nor 5 with }
                       {n\choose3}\}
       =O_C((\log X)^{2-\gamma})\qquad(\gamma>0).
\]
The latter bound even allows the two missing colors to occur at
*different columns* in the window. Among the first-color exceptions
at a sufficiently large fixed width, a proportion tending to one
have **every** column in the window covered by 5. No cross-base
independence assumption is made. Another prime may cover even the
remaining columns. This is not an entire index or an entire row theorem.

## Elementary critical count

On \(N=p^L\le n<pN\), the cubic condition says precisely that
\(2^{v_2(n)}>3^{1/4}n^{3/4}\). Hence every allowed row is a multiple
of a common power of two \(M^-\asymp_p N^{3/4}\); all multiples of
another \(M^+\asymp_p N^{3/4}\) in the block satisfy the condition.
Use the smallest two-powers strictly exceeding \(3^{1/4}N^{3/4}\)
and \(3^{1/4}(pN)^{3/4}\), respectively. Each of the chosen odd
congruence classes is a lattice of spacing \(qM^+\) inside the latter
grid. This proves the asserted \(X^{1/4}\) scale without a heuristic
about the odd part.

Choose \(Q=p^b\) and write \(n=Qx+s,\ 0\le s<Q\). At the coarse
scale \(Q>C(pN)^{1-\delta}\) (least such power), a failing column
implies \(v_p{x\choose\lfloor x/P\rfloor}<S\) by [prefix transport](ScaledPascalWindows.lean).
At the fine scale choose the greatest \(Q\le C N^{1-\delta}/P\);
\(j=Q\lfloor x/P\rfloor\) has the *same* depth as that prefix
and \(0\le n-Pj<PQ\). All such \(j\) are legal for large \(N\).
In both cases \(x\) has \(k=\delta L+O(1)\) digits and the
[fixed-lag count](bulk-lag-spectrum.md) gives \(\asymp k^e\)
eligible prefixes. Each is a separate interval of \(Q\) rows.

At coarse scale each interval has \(O(1+Q/M^-)\) grid points;
at fine scale each has \(\gg Q/(q M^+)\) in any one allowed class
when \(Q\ge2q M^+\). Thus if \(\delta<1/4\) the block count is
\(\asymp N^{1/4-\delta}L^e\). At equality it is \(O_C(L^e)\);
a sufficient uniform lower-width choice is
\(C\ge4qP\,3^{1/4}p^{7/4}\), yielding \(\gg L^e\). Sum disjoint
blocks: a geometric series times a polynomial for \(\delta<1/4\);
the sum of \(L^e\) at equality. The previous complete block supplies
the same order for arbitrary, not only \(p\)-power, endpoints \(X\).
[Lean](PascalShellGrid.lean) checks the bounded-multiplicity grid
injection and the bad-row-to-bad-prefix implication for actual binomials.

## Why the second named color supplies a genuine extra saving

Take \(p=3,a=S=1,\delta=1/4\). On \([3^L,3^{L+1})\) the \(k\)-digit
ternary bad prefixes are exactly the words of 1's then 2's, allowing
one run to be empty (no leading zero). At most \(b\) such words
have an initial run of fewer than \(b\) ones. Each prefix contains
\(O_C(1)\) cubic rows. Outside this \(O_C(b)\) exception, all the
rows under consideration are within \(O(3^{-b})\) **relative** error
of \(X_L=(3/2)3^L\). The window columns remain at relative distance
\(O_C(3^{-L/4})\) from one third of their own row.

For \(K\le L<2K\), take \(l\asymp\log K,\quad
 b=\lceil2l\log_3 5\rceil+2\). Write \(5^J\le X_L<5^{J+1}\)
and use quinary prefix scale \(Q=5^{J+1-l}\). The unknown actual
row prefix \(\lfloor n/Q\rfloor\) differs by \(O(1)\) from
\(\lfloor X_L/Q\rfloor\). The critical width is \(<Q\) for all large
\(K\). A column missing 5 therefore forces a quinary bad prefix
\({x\choose\lfloor x/3\rfloor}\not\equiv0\bmod5\). Among prefixes
of \(l+O(1)\) digits there are only \(O(3^l)\) such possibilities:
write \(x=3z+r\); the summands \(z,2z+r\) have the [three-out-of-five
no-carry transition](affine-carry-universality.md) at every lower site.
Consequently the fractional phase \(\{\log_5 X_L\}\) must lie in
\(O(3^l)\) intervals, each of length \(O(5^{-l})\), allowing the
bounded prefix perturbation. There is no requirement that the same
column witness the two absences.

The phases are exactly one rotation by \(\alpha=\log_5 3\).
By the standard [real logarithm bound](https://doi.org/10.1070/IM2000v064n06ABEH000314),
\(\|h\alpha\|\gg h^{-\nu}\) for some fixed finite \(\nu\).
The geometric-series bound and the Erdős–Turán inequality with
cutoff \(K^{1/(\nu+1)}\) give interval discrepancy \(O(K^{-\eta})\)
uniformly over the starting phase for some \(\eta>0\).
Set \(l=\lfloor\eta\log K/(2\log5)\rfloor\). The relative number
of exceptional exponents \(L\) is then
\(O((3/5)^l+3^l K^{-\eta})=O(K^{-\gamma})\), for instance with
\(\gamma=\tfrac{\eta}{2}\log_5(5/3)\), decreasing \(\eta\) if
needed. On these blocks we lose at most \(O_C(K)\) cubic rows each.
On the other blocks at most \(O_C(\log K)\) ternary-exceptional
rows per block are outside the localized cylinder. Summing the
dyadic \(K\)-blocks up to \(\log_3 X\) proves the displayed estimate.

Even ordinary irrational-rotation equidistribution proves the
qualitative \(o((\log X)^2)\): fix \(l,b\), take the large-block
limit first, then send \(l\) to infinity. Thus using a quantitative
two-logarithm theorem is only needed for the explicit *type* of
saving, not its existence. No numerical optimal value of \(\gamma\)
is claimed. The restricted CRT set where both colors are active is
\(n\bmod9\in\{0,1,2\},\ n\bmod5\in\{0,1,2\}\); it has relative
density \(1/5\) among cubic rows: split into intervals on which the
smallest admissible two-power is constant; the odd classes are
uniform on each such lattice up to bounded rounding error, and there
are only \(O(\log X)\) intervals. These conditions involve only
the prescribed small colors and do not establish sufficiency for
a bad original triple.

**Independent checks.** [Exact standard-library verifier](verify/pascal-critical-shell.py):
17,094 elementary binomial/interval controls; 51 complete shell
scans vs. prefix-pruned scans. E.g. for
\(3^{128}\le n<3^{129}\), both colors active,
\(|3j-n|\le 16\lfloor n^{3/4}\rfloor\), the exhaustive count is
**76** rows missing 3 somewhere but **zero** also missing 5 somewhere.
At coefficient 256 and block \(3^{32}\le n<3^{33}\) there are
143 and 24 respectively (the second count is only an upper bound
on missing both at the same column). These are finite controls,
not proof of a universal two-color covering. The distributional
statements above are paper proofs, not fully formalized or a claim
that questions of literature priority have been resolved.
