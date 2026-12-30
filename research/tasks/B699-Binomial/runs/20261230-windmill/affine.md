# Elementary height and separation bounds, at every fixed index

**Status, 2026-12-30: theorem (1), its two refinements and the strengthened smooth-part height theorem below have been stated and proved in pinned Lean 4.33.1. This is not a full solution or a claim of priority.** Let a *bad* triple mean exactly a failure of the original common-prime assertion with its weak threshold. Let
\[
 s=i-1\ge1,\quad L=\operatorname{lcm}(1,\ldots,s),\quad
 m=\pi(s),\qquad H=\begin{cases}i&i\text{ prime},\\1&\text{otherwise}.\end{cases}
\]
The proof only uses exact prime-power divisibility, the elementary no-carry rule, and counting. In particular its effective constants do not depend on an S-unit theorem.

**Affine height theorem.** Suppose \((n,i,j)\) is bad. Choose any reduced fraction \(0<a/b<1\), \(b\ge2\), not necessarily \(j/n\). Write \(z=bj-an\) (signed). Then
\[
 n\le s+HL(bs+|z|)^{s+1}. \tag{1}
\]
If \(b\ge m+2\) one may replace every \(s\) in the right side **except those defining** \(H,L,m\) by \(m+1\). If \(|z|>bm\), the analogous better choice is \(m\). Thus, at any fixed rational slope, all but finitely many bad triples lie outside every fixed-width parallel strip. Quantitatively, as \(n\to\infty\) along bad triples, for each fixed \(a/b\),
\[
 |bj-an|\ \ge\ ((n-m)/(HL))^{1/(m+1)}-bm
\]
eventually. The constants are explicit, regardless of whether any such sequence exists. This conclusion concerns **each fixed** rational; it does not exclude irrational limiting slopes.

### One tame, nonresonant position

Call \(x>0\) *tame* if its part supported on primes \(p\le s\) divides \(L\). For each such prime, the least power of it strictly exceeding \(s\) can divide at most one member of \(n,n-1,\ldots,n-s\). Thus at most \(m\) positions are non-tame. We claim that at least one tame position \(x=n-t\) is not a multiple of \(b\).

- For \(b=2\), there are at least \(\lfloor(s+1)/2\rfloor\) odd positions. When \(s\ge2\), at most \(m-1\) of them are blocked, since 2 blocks none; \(m\le\lceil s/2\rceil=\lfloor(s+1)/2\rfloor\), by counting 2 and the odd integers from 3 through \(s\). For \(s=1\), there is no blocking prime.
- For \(b\ge3\), at least \(s+1-\lceil(s+1)/3\rceil=\lfloor2(s+1)/3\rfloor\) positions are nonmultiples. For \(s=1,2\) or \(s\ge4\) this is strictly greater than \(m\). For the last assertion, check \(s=4,5\) directly and use \(\lfloor2(s+1)/3\rfloor>\lceil s/2\rceil\) for \(s\ge6\), checked by writing \(s=6q+r\). For \(s=3,b=3\), only the prime 2 can block a nonmultiple of 3; if \(s=3,b\ge4\), there are at least three nonmultiples and two primes.

If \(b\ge m+2\) and \(m+1\le s\), the first \(m+2\) positions already suffice: at most one is a multiple of \(b\). The inequality \(m+1\le s\) holds for all \(s\ge1\).

### Transfer and the prime-index boundary

Fix the resulting shift \(0\le t\le s\); throughout \(x=n-t>0\) since the triple is legal. For each prime \(p\ge i\) with \(p^e\Vert x\), except possibly \(p=i,e=1\), the prime divides \(\binom ni\). Indeed if \(p>i\), the least row digit is \(t<i\). If \(p=i\) and \(e\ge2\), the least **two** row digits represent the integer \(t<i\), while the same block of \(i\) represents \(i\); the binomial is not carry-free. Badness forces \(p\nmid\binom nj\). Consequently \(r=j\bmod p^e\le n\bmod p^e=t\) and
\[
 p^e\mid b(j-r)-a(n-t)=z+at-br.
\]
There is no cancellation of the whole prime-power component at the prime index. Only the possibly inactive **first** power costs \(H\).

Because \(z+at\equiv-a(n-t)\pmod b\) and \((a,b)=1\), our nonmultiple condition guarantees *every* determinant \(z+at-br\), \(0\le r\le t\), is nonzero. Tameness and the transfer show
\[
 x\ \mid\ H L\ \operatorname{lcm}_{0\le r\le t}|z+at-br|.
\]
All \(t+1\) factors are at most \(bt+|z|\). Bounding their lcm by their product proves (1) and its shorter-window variant. In the case \(|z|>bm\), use the \(m+1\) positions \(0\le t\le m\); at least one is tame, and no determinant can vanish even without the nonmultiple condition. This proves the second improvement and the asserted asymptotic statement, since the general bound excludes all bounded offsets as \(n\) grows.

### A consequence for the smooth part of the original row

Write \(S(n)\) for the part of \(n\) supported on primes \(<i\), and now take \(a/b=j/n\) in lowest terms, so \(z=0\). At shift zero the same transfer gives \(n\mid H S(n)j\) and hence \(b\mid H S(n)\). For \(b\ge m+2\),
\[
 n\le m+1+HL\big((m+1)H S(n)\big)^{m+2}. \tag{2}
\]
For \(b<m+2\), (1) gives the fixed cutoff \(s+HL((m+1)s)^{s+1}\). This proves, in particular, a fully explicit polynomial height bound in the smooth part of the *original* row, hence a positive-power lower bound for that part on any infinite sequence of bad triples. It does **not** bound \(S(n)\) itself or prove finiteness at any whole index.

**Sharper exponent on the original row.** Let \(Q=\max(m,HL)\). If \(b>Q\), the original row is itself non-tame: otherwise the shift-zero divisibility above would give \(b\mid HL\). Among shifts \(0,\ldots,m\) at least one is tame, hence it is at a nonzero \(t\le m<b\). The reduced denominator divides \(n\), so it cannot divide \(n-t\). The same determinant argument with \(z=0\) now gives \(n\le m+HL(bm)^{m+1}\), saving a whole power. Combining both regimes gives the single bound
\[
 n\le\max\{s+HL(Qs)^i,\; m+HL(mH S(n))^{m+1}\}.
\]
In particular on every infinite sequence of distinct bad triples at fixed index, \(S(n)\gg_i n^{1/(m+1)}\). Lean's `bad_row_height` states the explicit bound with no auxiliary fraction in the hypotheses; the proof constructs the reduced representation from the original triple.

**Comparison.** Plasma AI's [effective row-zero reduction](https://erdosproblems.ai/wiki/research/erdos_699/methods/details/row_zero_effective) already proves effective finiteness for bounded \(S(n)\) and supplies the exact-slope determinant reduction with the \(p=i\) factor. That proof invokes the Bugeaud–Evertse–Győry bound on S-parts of polynomial values. Here the simultaneous tame/nonmultiple lemma avoids that invocation, makes the power in (2) explicit and handles every signed affine offset, not just a ray. Earlier [September work in this repository](../../../../external-results/20260910-web-results-c1bf7a69/previous-reviews/B699-shifted-slope-review-20260909.md) treats shifted slopes at index three; [Plasma's cubic midpoint estimate](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_residue_groups) is stronger than this theorem at that particular index and slope. No improvement over either in its strongest specialist regime, or literature-first claim, is asserted.

**Formal replay.** From the repository root, use the locked toolchain and dependencies, then run `bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-affine.sh /tmp/windmill-affine`. The printed `bad_row_height`, `original_small_part_height`, `exact_non_tame_height`, `row_zero_general`, `affine_height`, `affine_height_short`, and `affine_height_offset` depend only on standard `propext`, `Classical.choice`, `Quot.sound`. The first two assumptions `a ≤ b`, `a.Coprime b` even permit endpoint cases when applicable. The code uses natural absolute difference, exactly equal to the unsigned magnitude of the signed determinant.
