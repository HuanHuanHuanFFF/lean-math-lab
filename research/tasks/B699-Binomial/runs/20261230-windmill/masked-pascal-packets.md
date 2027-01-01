# Recovering a Pascal row from two adjacent pairs at *unknown* separation

**Question.** Suppose that an exact record retains four positive Boolean layer sizes in the layout
\[
 (B(n,i),B(n,i+1)\ ;\ B(n,j),B(n,j+1)),\qquad 0\le i<j<n,\quad B(n,t)=\binom nt .
\]
It retains their order and all their ratios (a common unknown scale), but has lost \(n,i,j\), including \(j-i\). Is the original triple identifiable?

**Yes throughout the lower half.** For \(j\le\lfloor n/2\rfloor\) no two distinct triples have proportional packets: equality of the four projective coordinates forces the same \(n,i,j\) and scale one. This includes the uppermost even-row pair and permits the two blocks to overlap. Unlike the [fixed-offset result](pascal-profile-rigidity.md), the two competing records can be from different, unknown separations. These statements concern the provenance of exact counts, **not** whether such packets were previously lost or whether their entries have any divisibility property. There is no reduction in the unresolved indices of Erdős #699.

**Exact full-row exception.** The packets of \((n,i,j)\) and \((m,k,l)\) are proportional if and only if either the triples are identical, or
\[
 i+j+1=n,\qquad k+l+1=m,\qquad (i+1)(m+1)=(k+1)(n+1).
\]
In the exceptional case each packet is of the form \((x,y;y,x)\). For example, \((n,i,j)=(7,1,5)\) and \((11,2,8)\) produce \((7,21;21,7)\) and \((55,165;165,55)\). Reflecting each pair is not an allowed relabelling of the input; the equality here is between the actual ordered packets.

**Missing the last reading can genuinely lose the triple, even in the lower half.** There are infinitely many pairs of legal triples with nonoverlapping blocks for which \((B(n,i),B(n,i+1),B(n,j))\) agrees up to scale but \(j-i\) is 3 in one and 2 in the other. For example \((9,1,4)\) and \((44,8,10)\) both give the projective triple \(1:4:14\). This does not assert that every conceivable three-reading protocol fails. Nor can the two neighboring pairs be rescaled independently: that would discard the ratio between the blocks.

## Why four suffice

The first pair determines \(p=(i+1)/(n+1)\) and the second determines \(q=(j+1)/(n+1)\), since
\[
 \frac{B(n,t)}{B(n,t)+B(n,t+1)}=\frac{t+1}{n+1}.
\]
In a row with the same \(p,q\) and a larger \(m\), the gap is strictly larger because it equals \((m+1)(q-p)\). At offset \(s\) from the start, the adjacent growth factor is
\[
 f\!\left(p+\frac{s}{n+1}\right),\qquad f(z)=\frac{1-z}{z}.
\]
Over the original number of steps the factors in the larger row are no smaller: \(f\) is decreasing. Every remaining step in the larger row has factor strictly greater than one if its endpoint is at most \(\lfloor m/2\rfloor\). The ratio between blocks must then strictly increase rather than remain fixed. Hence the rows are equal; \(p,q\) recover the two positions. This also explains why positivity, a shared scale, and membership in the *same* row are important.

For arbitrary rows, a pair starting at \(t\) can be sorted into lower-half order by folding it to \(u=\min(t,n-1-t)\), using \(B(n,n-t)=B(n,t)\). Packet proportionality preserves which pairs get reversed (a central tie changes nothing). If the two folded starting ranks differ, their order is determined by the adjacent slopes. Apply the lower-half result after sorting. If the folds agree, \(i<j\) forces \(i+j+1=n\); the other row is subject to the same equality. Only the ratio \(x:y\) remains, giving precisely the displayed condition. Conversely it suffices by binomial symmetry. In particular the exceptional locus does not generate distinct *legal lower-half* triples.

There is a signed refinement for anyone investigating near-collisions: at fixed \(p,q\), as the available row grows the ratio \(B(n,j)/B(n,i)\) strictly increases when \(p+q<1\), strictly decreases when \(p+q>1\), and equals \((1-p)/p\) throughout when \(p+q=1\). For \(q\le1/2\) this is the preceding prefix-and-tail argument. When \(p+q<1<2q\), replace the right pair by its reflection; its new starting coordinate is \(1-q>p\). Replacing the numerator back multiplies the growing ratio by the fixed positive number \(q/(1-q)\). For \(p+q>1\), reflect and reverse both pairs: the new cross-block ratio is a constant multiple of the reciprocal of the old one. The orientation refinement has this paper proof and separate exact tests; the Lean statements below certify the full collision classification, not a separately packaged signed comparison theorem.

## Infinite exact three-reading collisions

For integer \(x\ge1\) set \(n=2x+7,\ i=x,\ j=x+3\). Put \(d=(x^2+8x+18)/6\), \(m=(2x+8)d-1,\ k=(x+1)d-1,\ l=k+2\). These are integers: modulo three, the relevant product is \(x(x-1)(x+1)\); the possible factor two in the denominator of \(k+1\) cancels from \(x^2+8x+18\) or \(x+1\). Both triples meet the original lower-half and positivity conditions, and \(m>n\). The first common slope is \((x+7)/(x+1)\). After canceling this factor, equality of the two total growths is exactly
\[
 \frac{(x+6)(x+5)}{(x+2)(x+3)}
 =\frac{d(x+7)-1}{d(x+1)+1}.
\]
Clearing denominators gives \(12d=2x^2+16x+36\), by construction. Thus the endpoints agree up to the *same* scale as the first pair. The alternative row is of cubic order in the original row, so ambiguity is not a small perturbation. The simpler subfamily \(x=6t,\ t\ge1\) already proves infinitude without rational parameter divisibility and is the subfamily certified in Lean.

## Evidence and reproducibility

- [Lower half and exact raw coordinates](MaskedPascal.lean), [full-row if and only if](MaskedPascalFull.lean), [infinite lower-half ambiguity after one erasure](MaskedPascalThree.lean). Run `bash verify/replay-masked-pascal.sh /path/to/pinned/mathlib4` from this directory with Lean 4.33.1 and compiled Mathlib at `0df444a360eaa60ab8c11dca51a86af692955474`; the script checks the dependency revision and builds the five modules into a new directory. No placeholders or additional mathematical axioms.
- Run `python3 verify/verify-masked-pascal.py` (standard library only). Normalizing the **actual four entries** by their common scale across rows 2–100 gives 166,650 packets and 165,721 distinct values. All 929 repeated occurrences are explained by the mirror criterion; all 42,925 lower-half packets are distinct. Independently sorting by the two observed adjacent probabilities gives 12,516 strictly increasing, 929 constant and 12,516 strictly decreasing comparisons between successive realizations. The three-reading family was checked at 5,000 parameters using exact short products and via raw integer binomial counts at the first 18.
- The classical consecutive-case discussion includes [Crux Mathematicorum, Problem 857](https://cms.math.ca/wp-content/uploads/crux-pdfs/Crux_v10n09_Nov.pdf#page=33) and the [1985 follow-up](https://cms.math.ca/wp-content/uploads/crux-pdfs/Crux_v11n03_Mar.pdf#page=17). It asks about two or three **consecutive** entries, not two separated adjacent pairs with a common unknown scale and a missing gap. No broad originality or priority claim is made.
