# How often is the literal boundary \(p=i=3\) sufficient?

This note counts just one **fixed color** in Pascal's array: a coefficient is colored zero when it is divisible by the constant 3. There is no search for other primes. On an original legal pair \((n,j)\), \(4\le j\le \lfloor n/2\rfloor\), two zero entries at columns 3 and \(j\) suffice for the non-strict \(p\ge i\) conclusion at \(i=3\). They do **not** imply that 3 is the only possible common prime or that the stronger strict version fails. An uncolored pair is not a counterexample.

**Main result.** Up to row height \(H\), a fraction tending to **one third** of all legal third-index pairs is covered by this literal boundary alone. There is an exact finite formula, sharp row-wise guarantees and a non-independent overlap with the [geometric exclusions](cubic-lattice-density.md). The row criterion itself is classical; this note analyzes its coverage with the *original* cutoff and no double counting. It does not solve the third index.

## Exact count and sharp row-wise size

Use the exclusive height \(0\le n<H\), \(H=9\cdot3^m\), \(L=3^m\), \(m\ge0\). Let \(T\) count legal slots in rows with \(3\mid B(n,3)\), \(M\) count those slots whose column entry is **nonzero** modulo 3, and \(G=T-M\) the number covered by 3. Then
\[
 T=(L-1)(27L-33)/4,\qquad
 M=(6^{m+1}+2^{m+1})/2-6L+2 .
\]
The whole legal domain at this height is \(((H-7)/2)^2\) pairs. For instance \(H=177147\) gives \(G=2,584,677,560\) of \(7,844,644,900\) (32.9483%); there are 30,115,504 missed slots in the selected rows. These counts do not depend on a hypothesis about the open problem.

Here is a derivation and the **full extremal row classification**. Write \(F(v)=\#\{0\le a\le v:3\nmid B(v,a)\}\), and \(C(v)\in\{0,1\}\) for a nonzero central entry when \(v\) is even (zero otherwise). Lucas' digit theorem gives \(F(3v+s)=(s+1)F(v)\) for \(0\le s<3\); \(C(v)=1\) exactly when every ternary digit of \(v\) is 0 or 2. \(B(n,3)\) vanishes precisely for \(n=9v+s,\ 0\le s<3\). Reflection \(a\leftrightarrow n-a\) accounts for the central term; the number of nonzero slots in the first four columns is exactly \(s+1\) when \(v\ge1\). Consequently the number of **legal** missed slots in that row is exactly
\[
 M_{v,s}=\tfrac12\big[(s+1)F(v)+{\bf1}_{s\ne1}C(v)\big]-(s+1).
\]
In particular
\[
 2M_{v,s}\le (s+1)(v-1)+{\bf1}_{s\ne1}{\bf1}_{2\mid v}.
\]
Equality holds **if and only if** \(v+1\) is \(3^r\) or \(2\cdot3^r\). Indeed \(F(v)\le v+1\), with equality exactly when there is no nonzero-row hole. Once the high-digit prefix is positive, the recurrence and \(F(v)\le v+1\) force every less significant digit to be 2 for equality; the leading digit can be 1 or 2. In a full-support row the center contributes exactly the parity indicator. Hence on selected rows with residue \(s\), the sharp asymptotic worst-case covered proportion is \(1-(s+1)/9\), equal respectively to \(8/9,7/9,2/3\). The global one-third statement does not say that coverage within *every* selected row tends to one.

Summing the exact expression uses \(\sum_{v<L}F(v)=6^m\) and \(\sum_{v<L}C(v)=2^m\). The block \(v=0\) has no valid original slots and accounts for the \(+2\) adjustment in \(M\). Summing the available slots first over blocks \(v=2t+1,2t+2\) gives \(54t+24\) per pair; this yields \(T\) above. In particular \(M=\Theta(H^\alpha)\), \(\alpha=\log_3 6\). For an arbitrary height, periodicity modulo 9 gives \(T=H^2/12+O(H)\), and bracketing between consecutive powers of 3 gives the same two-sided order for \(M\). Thus \(G=H^2/12-\Theta(H^\alpha)\) and the limiting fraction is \(1/3\).

## Overlap: this boundary does *not* cover one third of the cubic exclusions

Let \(E_H\) denote the union of the two published cubic coordinate exclusions, now using the same exclusive height (changing the final row costs \(O(H)\)). Their leading coefficient \(c=(33/100)(10/3)^{1/3}/\zeta(2)\) is computed [separately](cubic-lattice-density.md). For \(Z_H\) the pairs covered by the literal fixed 3,
\[
 |Z_H\cap E_H|=\tfrac7{18}c H^{5/3}+O(H^\alpha),\qquad
 |E_H\setminus Z_H|=\tfrac{11}{18}c H^{5/3}+O(H^\alpha).
\]
The row subset \(4\mid n\) multiplies both leading constants by \(5/12\). In particular the density of \(Z_H\) in the sparse removed lattice tends to **7/18**, not its unconditional density \(1/3\). The error has a relatively small exponent gap: \(6^3=216<243=3^5\), so \(\alpha<5/3\), but only by about 0.036. Limit proportions are not finite-height ground truth.

**Proof.** Use the earlier primitive-coordinate count at each fixed \(d=\gcd(n,j)\), \(n=db,\ j=da\). Eligibility means \(n\equiv0,1,2\bmod9\). If \(9\mid d\), every primitive coordinate pair is eligible. If \(d\equiv3,6\bmod9\), eligibility requires \(3\mid b\), of relative primitive density \(1/4\) (among the eight primitive residue pairs modulo 3, two have \(b=0\)). For a unit \(d\bmod9\), the allowed \(b\) residues are zero and two units. Relative to ordinary primitive density, \(9\mid b\) weighs \(1/12\) and each specified unit residue \(1/8\), for total \(1/3\). Periodic averaging as in the lattice proof gives \((1+2/4+6/3)/9=7/18\). Joint restrictions modulo 4 and 9 factor by the Chinese remainder theorem on these **fixed small moduli** and on the period of \(d\). The fraction with \(4\mid n\) alone was \(5/12\). Passing from row eligibility to actual zero colors costs at most the *entire* missed count \(O(H^\alpha)\); this is smaller than \(H^{5/3}\). These are aggregate estimates, not claims of independence of the original observations. The same argument applies to the full real cubic curve (replace \(c\) by \(C\) from the other note).

**What this buys.** Taken together, these two proven reasons cover
\[
 H^2/12+\tfrac{11}{18}cH^{5/3}+O(H^\alpha)
\]
legal third-index pairs. At \(H=177147\), the cubic inequalities cover 167,285,775; of those 63,346,108 were already covered by the fixed 3, leaving 103,939,667 incremental. The union is 2,688,617,227 (34.2733% of the whole original domain). Neither complement is a list of hypothetical counterexamples, and this is not a tally of all the repository's other theorems.

**Sharper continuation.** [The surviving Pascal oscillation and dyadic row slices](third-index-fractal-discrepancy.md) separates the geometric and digital errors; it includes an exact, independently computed example on the published large-height row window. The two criteria still do not resolve the full third index.

## Provenance and reproducibility

- Lucas' digit criterion and the full-row nonzero count are classical: N. J. Fine, [Binomial Coefficients Modulo a Prime](https://doi.org/10.2307/2304500), *American Mathematical Monthly* **54** (1947); E. Rowland, [The number of nonzero binomial coefficients modulo a prime power](https://ericrowland.github.io/papers/The_number_of_nonzero_binomial_coefficients_modulo_p%5Ealpha.pdf). No priority claim for these or for the elementary full-row equality classification. Here the legal-domain count, its boundary terms and the overlap are derived from these ingredients.
- Lean: [fixed ternary recursion](PascalThreeColors.lean), [symmetry and legal row formula](PascalThreeHalf.lean), [exact total for the actual binomial entries](PascalThreeArchive.lean), and [sharp bounds and both equality families](PascalThreeExtremal.lean). Eleven audited theorem endpoints across the four files use only the standard three axioms. The asymptotics and overlap are paper proofs with independent exact tests; they are not represented as Lean-certified limits.
- From this directory, run `bash verify/replay-third-boundary-colors.sh /path/to/pinned/mathlib4` and `python3 verify/three-color-count.py`. The latter does direct Pascal addition for all 2,187 rows, with 4,524 extra raw-binomial comparisons. For the intersection run:
```sh
c++ -std=c++17 -O2 -Wall -Wextra -Werror verify/third-color-overlap.cpp -o /tmp/third-color-overlap
/tmp/third-color-overlap 177147
```
The [fixed output](verify/third-color-overlap.txt) compares direct Pascal addition plus original-coordinate geometry against a separately implemented fixed ternary digit count and a geometric lattice sum, at each height 8–243 and at 729/2187. No unknown prime or binomial factor is computed.
