# Affine slices and shifted central diagonals of Pascal's array at the fixed prime 3

## Nonzero cells on every line of slope −1 modulo 3

Fix nonnegative integers \(a,e\), write \(n=aj+e\), and call a cell colored when \(\binom nj\not\equiv0\bmod3\). If \(a\equiv2\bmod3\), **exactly \(2^m\)** of the \(3^m\) columns \(0\le j<3^m\) are colored, independently of \(a,e\). Conversely, no other slope has this count simultaneously for every intercept and scale; the one-digit unshifted test already separates them. This is a statement about coordinates in Pascal's array, not about unknown prime factors.

For the index \(i=3\) in Erdős #699, rows where the boundary prime 3 is eligible are exactly \(n\bmod9<3\). In each such row a colored cell is missed by this one prime, not necessarily missed by the original assertion. On \(0\le j<9\cdot3^m\), the number of eligible colored cells is \(B_{a,e}2^m\), where the nine entries in each row below are \(e\bmod9=0,\ldots,8\).

| \(a\bmod9\) | \(B_{a,e}\) |
|---|---|
|2|2,1,1,0,0,0,0,1,1|
|5|1,2,1,0,0,1,1,0,0|
|8|1,1,2,1,1,0,0,0,0|

For example on \(n=2j+3\), *all* eligible legal pairs are covered; on \(n=2j+2\), \(B=1\) and eligible misses are unbounded in number. A zero entry is necessary and sufficient even after removing the illegal columns \(j<4\). It makes **no assertion about ineligible rows or the complete index**. [All six conclusions, Lean](PascalThreeLines.lean).

## Prescribing the whole low-digit path

Subtract \(j\) from \(aj+e\) in base three. Fix an incoming borrow flag. For any prescribed list of \(m\) successive outgoing bits, **exactly \(2^{\#\text{stays}}\)** columns \(j<3^m\) realize it; a stay includes equality to the incoming flag at the first position. For each old flag, direct inspection gives two digit choices for a stay and one for a flip. Removing that digit changes the intercept to \(\lfloor(ar+e)/3\rfloor\) but not the slope. Induct on the remaining digits. The flips are thus independent with probability \(1/3\); the borrow bits themselves are not independent. [Path law in Lean](PascalThreeBorrow.lean).

Kummer's classical digit theorem at the **specified** prime 3 identifies the number of borrow bits with \(v_3\binom nj\), after including the high digits. If \(L=3^m,j<L,j\le n\), the entire high-digit correction is
\[
 v_3{\binom nj}=C_m(n,j)+[\,n\bmod L<j\,]\,v_3(\lfloor n/L\rfloor),
\]
where \(C_m\) counts the first \(m\) outgoing borrows from initial state zero. Indeed positions \(m+t\) have a borrow exactly when the final low block wraps and \(3^{t+1}\mid\lfloor n/L\rfloor\). When the high part is zero this wrap cannot occur. [Lean proof of the tail formula](PascalThreeTail.lean). It implies that for \(a=2\) and \(0\le e\le L+1\) the histogram over \(j<L\) of the **full** valuation equals the unshifted central-binomial histogram. [Direct Lean proof](PascalThreeValuation.lean).

## Complete classification of equivalent central shifts

Let \(m\ge1,\ L=3^m,\ e=Lq+r,\ 0\le r<L\). The unshifted histogram of \(v_3{\binom{2j}{j}}\) over \(0\le j<L\) is preserved under replacing the row by \(2j+e\) **if and only if**
\[
 e\bmod(3L)\le L+1\quad\text{or}\quad e\bmod(3L)=3L-1 .
\]
The isolated last residue is necessary: for \(m=3\) shifts \(e=79,80,81\) give valuation sums \(35,34,34\), respectively, against the unshifted 34. The exact total for *all* shifts is
\[
 \sum_{0\le j<L}v_3{\binom{2j+e}{j}}
 ={(2m-1)L+1\over4}
 +\lfloor(L-r)/2\rfloor\,v_3(q+1)+\lfloor r/2\rfloor\,v_3(q+2).
\]

**Proof.** By the digit path law the low counts have the same histogram for every intercept. The probability that the \(t\)-th outgoing bit (one-indexed) is one, starting in state zero, is \((1-3^{-t})/2\) by the two-state recurrence. Summing these probabilities and multiplying by \(L\) gives the first term. A terminal wrap with high quotient \(q+s\) occurs exactly when \(j+r<sL\le2j+r\), for \(s=1,2\); no other quotient contributes. These intervals contain respectively \(\lfloor(L-r)/2\rfloor\) and \(\lfloor r/2\rfloor\) columns. This proves the total. All the terminal additions are nonnegative; hence the histogram is unchanged exactly when both additions vanish (equality of sums already suffices). If \(q\bmod3=0\) this always holds; if it is 1 we need \(r\le1\); if it is 2 we need \(r=L-1\). These are precisely the stated residues. When \(m=0\) all shifts work trivially. **Complete Lean certification:** [necessary and sufficient condition for every shift](PascalThreeShift.lean) and [exact full first moment](PascalThreeMean.lean). Both are statements about the actual integer binomial coefficients, not just an auxiliary digit automaton. The latter theorem is stated after multiplying by 4, to avoid natural-number truncation.

[Independent direct binomial tests](verify/third-color-lines.py) · [recorded output](verify/third-color-lines.txt) · [pinned clean replay](verify/replay-third-boundary-colors.sh). The tests cover 22,896 raw nonzero comparisons, 5,616 path frequencies, and 15,147 raw valuation comparisons in 399 shifted histograms. The earlier [area discrepancy](third-index-fractal-discrepancy.md) concerns the two-dimensional distribution; in particular its finite geometric error estimate for the two earlier coordinate exclusions now also has a [Lean proof](PascalThreeCusp.lean).

Lucas/Kummer phenomena and central-binomial valuation distributions are classical; compare [Barat–Grabner, *Distribution of binomial coefficients and digital functions*](https://www.cambridge.org/core/journals/journal-of-the-london-mathematical-society/article/abs/distribution-of-binomial-coefficients-and-digital-functions/59BEA01A925CA294F5A691D50F634A75). The fixed-prime slice and shift statements above are supplied with their own proofs, with no claim of first publication.

[Every positive rational interior ray: uniform finite bounds and the exact scope of the path law](third-index-rational-slices.md).
