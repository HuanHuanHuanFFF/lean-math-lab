# Large gaps of scale in the two-color Pascal row density theorem

Fix \(r,s\in\{0,1,2\}\), and restrict to \(n\bmod9=r,\ n\bmod5=s\).
Both 3 and 5 divide \(\binom n3\). A *miss* in this note means only that
**neither fixed color** divides \(\binom nj\); it is not an Erdős #699
counterexample. The [whole-row theorem](third-index-pointwise-sparse-pascal.md)
gives \(o(n)\) misses. How uniformly can one localize it in the column variable?

**Results.** Any interval of \(H\) legal columns has at most
\(\beta H+O(45)\) misses, where
\(\beta=(r+1)(s+1)/45\). This elementary local ceiling is **sharp** on
intervals of length \(\Theta(n^{1/8})\) even when \(n=2^h u\), \(u\)
odd, \(3u^3<2^h\), \(h\ge56\). In a different construction without the
odd-part restriction, intervals at \(j\asymp\sqrt n\), entirely on the
\(j^2\ge n\) side, have length \((1+o(1))\sqrt n\) and a fixed positive
miss density. Conversely every interval somewhat shorter than a fixed
fraction of the row still has uniformly vanishing miss density, by a
low-digit estimate given below. The exponents \(1/8\) and \(1/2\) are
achieved scales, not claimed to be optimal localization thresholds.

### 1. A sharp local ceiling, even on the public cubic row shape

By Lucas, a miss must satisfy \(j\bmod9\le r,\ j\bmod5\le s\). The
coprime moduli leave exactly \((r+1)(s+1)\) admissible residues in each
45 entries. This proves the universal interval ceiling.

For \(H\to\infty\) let \(A,B\) be the least powers of 3 and 5 respectively
that are at least \(H\); assume \(H\ge9\). Let \(P=AB\) and choose \(h\)
minimal with \(2^h\ge200P^3\). Prescribe
\[
 n\equiv r-9\pmod A,\qquad n\equiv s-5\pmod B,\qquad n=2^h u.
\]
CRT gives a residue for \(u\bmod P\) since 2 is a unit. Exactly one odd
representative occurs in \([P,3P)\). Then
\(3u^3<81P^3<2^h\), and \(h\ge56\) for sufficiently large \(H\).
As \(H^2\le P<15H^2\), the resulting \(n\) is bounded above and below
by positive constants times \(H^8\).

The low ternary word of \(n\) ends in the two digits of \(r\), and from
there to the \(A\)-cut all digits are maximal; the quinary word has just
the prescribed final digit \(s\) below a maximal run to the \(B\)-cut.
Every \(4\le j<H\) has no nonzero digits above either cut. Hence **all**
admissible low residues and no others are misses there. This realizes
\(\beta H+O(45)\). These particular columns have \(j^2<n\) for large
\(n\), a domain already treated by other approaches; we are measuring
what the two fixed colors can and cannot do, not refuting those results.
The public odd-part condition is necessary, not sufficient for a
counterexample, and no omitted column is claimed to be one.

### 2. A positive fraction of misses just beyond the square-root boundary

Choose \(d\in\{1,\dots,45\}\) with \(-d\equiv r\pmod9,\ -d\equiv s\pmod5\).
There are unbounded pairs \(L=1\bmod4,\ K=1\bmod2\) with
\(A=3^L,\ B=5^K\) and \(A/B\to1\). Indeed the fractional parts of
\(m\log81/\log25+\log(3/5)/\log25\) are dense since 81 and 25 are
multiplicatively independent; choose these fractions approaching zero
and the corresponding integers. Let \(n=AB-d\). On
\[
               \max(A,B)\ \le j<2\min(A,B)
\]
both high column quotients are 1, and both high row quotients are \(B-1\)
(base 3) and \(A-1\) (base 5). The high binomial tests pass since
\(5^K\equiv2\bmod3,\ 3^L\equiv3\bmod5\). Within the low block of base
\(p\), the row digits are the complements of the fixed digits of \(d-1\);
all sufficiently high digits in that block are maximal. If \(D_p\)
is the least \(p\)-power at least \(d\), exactly
\[
 b_p=\prod_{k=0}^{\log_p D_p-1}\frac{p-e_k}{p}
\]
of the low residues survive, where \(e_k\) are the padded low digits of \(d-1\) (an empty product is one). Together the surviving residues
have fixed period \(D_3 D_5\) and positive fraction \(b_3 b_5\), by CRT.
The interval has asymptotic length \(\sqrt n\), its columns satisfy
\(j^2\ge n\), and \(j\le n/2\) for large \(n\).
No claim that these rows satisfy \(3u^3<2^h\); combining the row and
column restrictions in the same example would be a different result.

### 3. A uniform positive result on slowly shrinking windows

Let \(\Lambda(n)\) be the total number of adjacent digit changes in the
canonical base-3 and base-5 words. In base \(p\) put \(k_p=\lfloor\log_p H\rfloor\).
An arbitrary interval of \(H\le n+1\) consecutive columns intersects at most
\(p+1\) aligned blocks of \(p^{k_p}\) columns. On each such block the
low \(k_p\) column digits range freely when the block is completed. Every
low mismatching digit forces a borrow, and the high digits cannot rescue a
failed first-power digit. Write \(D_p^{\rm lo}\) for the number of nonmaximal
row digits among these low positions. Uniformly in the interval's start,
the fraction surviving a named prime is at most
\((p+1)(1-1/p)^{D_p^{\rm lo}}\). For a fixed power \(p^a\) replace the
exponential by \(\Pr(\mathrm{Bin}(D_p^{\rm lo},1/p)<a)\), using
independent low digits in each complete *single-base* block.

Each digit change touches a nonmaximal digit and each such digit can touch
at most two changes. In discarding the high digits one loses at most
\(2+\log_p((n+1)/H)\) positions per base (if \(H=n+1\) is a pure
power the harmless padding is also covered). Thus if
\[
 \Lambda(n)/2-\log_3((n+1)/H)-\log_5((n+1)/H)-4\longrightarrow\infty
\]
one of the two low defect counts diverges in the sense that their maximum
tends to infinity. The fraction missing **both** fixed divisibilities
therefore tends uniformly to zero, even for any two fixed positive powers
in the two column tests. This is not a claim that both tests succeed individually.
The digit-change lower bound in [Allen–Chow–Yu, Theorem 1.13](https://doi.org/10.1007/s00029-022-00814-x)
ensures this sufficient condition for example for
\(H=\lceil n\exp[-\log\log n/(\log\log\log n)^2]\rceil\) once all iterated
logs are positive. Such windows are \(o(n)\), but much larger than the
adversarial power-law windows above.

**Evidence.** [Lean](PascalColorWindows.lean) checks the exact two fixed
residue tests for actual coefficients under the indicated low-block
hypotheses, their unconditional necessity on active rows, and the
period count. The CRT, irrational-rotation and asymptotic constructions
are paper proofs. [Python](verify/pascal-color-windows.py) checks 2,403
cubic-shaped prefix columns directly against ordinary binomial coefficients
and 14,463 positions in square-root windows with independent Lucas/period
tests (including ordinary coefficients on the small example). For Lean,
compile after FixedRowMixture in the repository's pinned environment.
This does not resolve a complete original index, and no priority claim is made.


[Bulk-window theorem](bulk-benford-windows.md): fixing any real slope strictly above zero makes a density-one statement possible on actual fixed-odd-part cubic rows, simultaneously for all columns in a shrinking relative window. This is a different order of quantifiers from the adverse examples above.
