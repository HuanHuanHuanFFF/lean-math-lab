# Fixed-color Pascal tails: what survives inside an arbitrarily rare exception?

Let \(J\) be uniform on the **actual** columns \(0,\ldots,n\), and write \(Y_p=v_p\binom nJ\). There is a substantial difference between an absolute error in a joint distribution and an error *conditional on* \(Y_p\le K\). The latter can refer to a fraction \(10^{-88}\) of the row. For the two fixed colors \(3,5\) we obtain a relative estimate even there, without assuming independence of all valuations. No conclusion here asserts that every column works, nor is any unprescribed prime sought.

## A residue theorem uniform down to the zero-borrow population

For \(p=3,5\), let \(s\) be the number of nonzero digits of \(n\) in base \(p\). For any fixed modulus \(M\ge2\) coprime to \(p\),
\[
 \sup_{K\in\mathbb Z_{\ge0}}
 \left\|\mathcal L(J\bmod M\mid Y_p\le K)-\mathrm{Unif}(\mathbb Z/M)\right\|_{\rm TV}
 \le C_{p,M}e^{-c_{p,M}s}. \tag{1}
\]
The constants do not depend on the positions of the nonzero digits, the row length, or the possibly moving cutoff. More generally the same estimate holds for any union of complete borrow traces of size at least \(2^s\). It need not hold for an arbitrary subset of that size.

**Proof.** In the subtraction of \(J\) from \(n\), read digits from the units upwards with incoming borrow \(b=0\) or \(1\) and row digit \(d\). For a specified outgoing borrow the choices are respectively the intervals \(0,\ldots,d-b\) and \(d-b+1,\ldots,p-1\), intersected with \(0,\ldots,p-1\). Use only realized traces, ending with borrow 0. Given the trace, digits are independent and uniform on their intervals. A site is *free* if the chosen interval has length at least two; write \(F\) for the number of such sites. Kummer's theorem identifies \(Y_p\) with the sum of the outgoing borrows (see also [Rowland](https://arxiv.org/abs/1001.1783)).

For every \(f\ge0\) there are at most
\[
 p^f {\,2s+1+f\choose f} \tag{2}
\]
columns having \(F\le f\). Indeed, at a nonfree site there is at most one digit consistent with being nonfree: the two branch widths sum to \(p\ge3\). On a run of zero row digits, free sites form a suffix: in the clear state only the digit zero retains it; starting a borrow allows \(p-1\ge2\) digits; once started it persists throughout the run. If already borrowed at the start of the run, the entire run is free. Thus a free-site mask is determined by \(s\) binary choices at nonzero digits and one suffix length on each of at most \(s+1\) zero runs. Stars and bars bounds the number of masks of total size at most \(f\). For each mask, revealing digits in order gives at most \(p^f\) possibilities. Every lower tail contains all \(\prod(d+1)\ge2^s\) zero-borrow columns. Taking \(f=\lfloor s/32\rfloor\) gives relative mass \(O(e^{-c s})\) for the low-freedom traces, by (2) and the elementary binomial bound \({N\choose f}\le(eN/f)^f\) (or its monotone extension to \(s/32\)).

On any other trace, each block of \(M-1\) free digits, in arbitrary positions, gives every residue positive probability at least \(p^{1-M}\): keep the first two options at each site. Modulo \(M\) these are a translate of choosing \(0\) or a unit \(p^e\). For a nonempty proper subset \(T\) of the cyclic group, \(T\cup(T+u)\) has at least one more element if \(u\) is a unit; otherwise \(T\) is invariant under a generator. Starting from a point, \(M-1\) steps suffice. The resulting block distribution thus contains at least \(Mp^{1-M}\) times the uniform distribution. Independence on a fixed trace and convolution give an error at most \((1-Mp^{1-M})^{\lfloor F/(M-1)\rfloor}\). Mix over the traces to prove (1). This elementary argument does not assume a positive limiting relative size of the event being conditioned on.

## Relative retention in the same row, including the legal half

Write \(w\) for the other named prime, \(r=n\bmod w\le2\), \(t=v_w(n-r)\), \(d=1\) for \(w=3\) and \(d=0\) for \(w=5\). Assume \(t>d\), so \(x_w=v_w\binom n3=t-d>0\). The genuine deficit is \(L_w=(x_w-Y_w)_+\). For each fixed integer \(\ell\ge1\), uniformly in \(K\ge0\),
\[
 \Pr(L_w\ge\ell\mid Y_p\le K)
 \le (r+1)w^{-d-\ell}+O_{p,\ell}(e^{-c_{p,\ell}s}). \tag{3}
\]
Indeed, if \(x_w<\ell\) there is nothing to prove. Otherwise \(J\bmod w^{d+\ell}>r\) forces an outgoing borrow at every level \(d+\ell,\ldots,t\), so \(L_w<\ell\). Apply (1) to this explicit mask. This is an upper bound on **actual** loss, not an equality on most rows. For \(\ell=1\) a ternary active reference is therefore retained in at least \(2/3-o(1)\) of any quinary lower tail, and an active quinary reference in at least \(2/5-o(1)\) of any ternary lower tail. For a fixed residue \(r\) use the sharper stated coefficient. If both reference depths are active, the conditioning event may be failure of the *entire moving depth* of the first color.

The same claims hold on the original legal half \(4\le J\le\lfloor n/2\rfloor\), with an additional \(O(2^{-s})\). Reflection preserves both valuations. When \(d+\ell\le t\), it preserves the stated low mask too: subtraction from \(r\) mod \(w^{d+\ell}\) preserves its initial segment \(0,\ldots,r\). The midpoint and the at most eight deleted endpoints change reflected counts by \(O(1)\) out of at least \(2^s\). On the public \(i=3\) necessary envelope \(n=2^h u,\ 3u^3<2^h,\ u\) odd, \(s\to\infty\) **for each** of the two named bases: apply the [one-base low-word input](cubic-shell-local-depth.md) to a power comparable to \(n\). Unbounded adjacent digit changes force unboundedly many nonzero digits. This step is qualitative; (1) itself is a finite estimate in measured \(s\).

**Sharpness beyond the restricted cubic envelope.** Fix the two named colors, \(r\le2\), \(\ell\ge1\), \(D=d+\ell\), and take \(n=w^m-w^D+r\), \(m>D\). Here \(x_w=\ell\); by the zero-borrow/Lucas test every actual column has \(Y_w=0\) iff \(J\bmod w^D\le r\): the upper row digits are all maximal and the low block equals \(r\). Choose \(m-D\) tending to infinity through multiples of \(\varphi(p^b)\), \(b\to\infty\). Then \(n\equiv r\bmod p^b\), so both references are active, and the \(p\)-reference depth even tends to infinity. The \(w\)-word has bounded digit changes; the multiplicatively independent two-base digit-change theorem (Stewart; see [Allen–Chow–Yu, Theorem 1.13](https://doi.org/10.1007/s00029-022-00814-x)) implies \(s_p(n)\to\infty\). Consequently (3) attains equality up to \(o(1)\), uniformly over cutoffs. This does **not** establish sharpness on the binary cubic envelope.

## Which limiting rows can retain appreciable conditional lower tails?

Along any sequence with \(s_p(n)\to\infty\), pass to a subsequence on which the low \(w\)-digits of \(n\) converge (equivalently \(n\to z\) \(w\)-adically). If \(z\) is not a negative ordinary integer, for every fixed \(a\) the conditional probability \(\Pr(Y_w<a\mid Y_p\le K)\to0\), uniformly in \(K\ge0\). Indeed each fixed initial segment of column digits converges to Haar-uniform digits by (1). If infinitely many limit row digits are nonmaximal, each has an independent probability at least \(1/w\) to force a borrow regardless of the incoming state. Let the segment grow after taking the row limit. The exceptions \(z=-1,-2,\ldots\) are exactly the digit strings eventually all maximal.

For any \(z\), the same finite-segment argument bounds the limsup by the probability of fewer than \(a\) borrows on the infinite Haar-digit subtraction from \(z\). For \(z=-k<0\), this boundary probability is a finite cylinder: after the last nonmaximal digit no borrow can start, and a borrow surviving another \(a\) places already exceeds the cutoff. On \(n=w^m-k\), for large \(m\) the whole-row event agrees exactly with that cylinder among legal columns. Thus the cap is sharp on these rows as \(s_p(n)\to\infty\), again by the two-base result.

For moving *reference* depths on an active limiting residue \(r\), the only additional potentially exceptional limit is \(z=r\) itself: off this point \(v_w(n-r)\) stabilizes, so the fixed-depth statement applies. The exception is real on unrestricted rows \(n=w^m+r\). Here the digits between units and the top position are all zero; hence \(L_w\ge\ell\) iff \(J\bmod w^{d+\ell}\le r\) for \(1\le\ell\le m-d\). These examples describe limitations, not obstructions on every original admissible row.

## Sharp growing moduli and local windows

The square-root scale is the sharp **uniform** threshold for (1): for \(M=o(\sqrt s)\), even the relative point probabilities satisfy
\[
 \sup_{a,K}\left|M\Pr(J\equiv a\bmod M\mid Y_p\le K)-1\right|=o(1).
\]
Here \(M\) can vary through arbitrary integers coprime to the named base. At every scale \(M\), every individual conditional residue atom is \(O_p(M^{-1}+s^{-1/2})\). In particular
\(\Pr(L_w\ge\ell\mid Y_p\le K)\ll_p w^{-d-\ell}+s^{-1/2}\) simultaneously for all integer depths \(\ell\ge1\); when \(w^{d+\ell}=o(\sqrt s)\), the relative upper bound is \((r+1)w^{-d-\ell}(1+o(1))\). If the depth exceeds the reference the probability is zero.

To prove this, on a fixed trace let \(F\) sites be free. The modulus of the characteristic function of a uniform interval of \(l\ge2\) digits at frequency \(x\) is at most \(\exp(-8\|x\|^2/p^2)\), where \(\|x\|\) is distance to an integer: expand its squared modulus and retain one adjacent pair, using \(|\sin(\pi x)|\ge2\|x\|\). For a nonzero character \(a\), the \(i\)-th free site is evaluated at \(ap^{e_i}/M\). By Hölder over nonzero characters, since each multiplier permutes them,
\[
 \sum_{a=1}^{M-1}|\widehat\mu(a)|
 \le\sum_{a=1}^{M-1} e^{-8F\|a/M\|^2/p^2}
 \le 2\sum_{j\ge1}e^{-8Fj^2/(p^2M^2)}.
\]
Fourier inversion bounds the conditional relative point errors by this quantity; in absolute mass, each atom is \(\le 1/M+O_p(1/\sqrt F)\). Discard the \(O(e^{-cs})\) relative low-freedom mass in (2). This derivation does not use the group-block lower bound of the first proof.

For sharpness even with \(M=w^k\), choose a row with \(s\) ones at positions \(e\ge2\) all divisible by the order of the fixed residue \(p\bmod M\). In its zero-borrow fiber the residue is exactly \(\mathrm{Binomial}(s,1/2)\bmod M\). The modulus of its first Fourier coefficient is \(|\cos(\pi/M)|^s\), bounded away from zero if \(M/\sqrt s\) tends to a positive constant; if the ratio tends to infinity, concentration in an \(o(M)\)-length arc gives total variation tending to one. Taking \(s=2M\) makes the zero residue have probability \(\gg1/\sqrt s\) by its central atom. Both reference colors are then active for \(k\) large, but sharpness here is for the **low residue mask**, not necessarily for the actual partner depth or for cubic-envelope rows.

**Aligned windows.** All residue statements above hold with \(s\) replaced by the number of nonzero digits in the *lowest \(k\)* row digits, on any nonempty \(p\)-adic block where the higher column digits are fixed and \(Y_p\le K\). Indeed the admissible low words are still a union of complete low traces. If any word is admissible then every zero-low-borrow word is admissible with these high digits: changing an incoming high borrow from one to zero can only remove later outgoing borrows, and cannot spoil legality. Thus their count again exceeds \(2^s\). One can take any such block contained in the legal half. On the cubic envelope this yields relative, not just absolute, retention in every nonempty aligned block of length at least \(n^{1/4+\epsilon}\). On arbitrary numerical intervals containing at least \(n^{1/4+2\epsilon}\) members of the *conditioned population*, tile by aligned blocks of length comparable to \(n^{1/4+\epsilon}\): the two partial blocks have negligible relative size. For \(n=2^h\) replace \(1/4\) by zero. Statements of nonemptiness alone do **not** extend to arbitrary unaligned intervals.

In fact take \(n=2^h\), \(h\) a multiple of 12, with \(1.25\cdot3^k<n<1.5\cdot3^k\), \(k\) a multiple of four. Such exponents occur infinitely often by irrational rotation of \(12\log_3(2)\) modulo four. Both third-column colors are active. With \(R=n-3^k\), the legal interval from \(R\) to \(\lfloor n/2\rfloor\) has length comparable to \(n\) but contains **exactly one** ternary zero-borrow column, \(R\): before the next top digit all its digits must be individually dominated by those of \(R\). Its residue mod 5 is zero. This refutes unconditional local equidistribution in every macroscopic interval; it makes no claim about the actual quinary valuation of this lone column.

## Replay and scope of verification

- [Exact integer independent check](verify/pascal-rare-fiber.py): run with Python 3, no third-party package. It compares a borrow/residue DP against literal binomial coefficients on 1,374 tables, checks 1,374 freedom bounds and 82,464 sharp-mask columns. For \(n=2^{600}\), the subset failing to retain the full quinary depth is \(5.22834\,10^{-74}\) of the row; inside it the ternary sufficient success mask has frequency \(7/9\) to \(7.63\,10^{-97}\). The subset failing to retain the full ternary depth is \(1.59720\,10^{-88}\) of the row; there the quinary sufficient success mask has frequency \(3/5\) to \(6.04\,10^{-94}\). These are rounded displays of integer counts, **not** estimates for the exact conditional success rate.
- [Lean](PascalRareFiber.lean) certifies arbitrary unit-step support growth in the cyclic group and uniqueness of a singleton branch in an odd base. The probability, entropy, asymptotic and conditional-retention statements above are paper proofs, not presented as complete Lean proofs. Replay with [the pinned source tool](verify/replay-jan02.py).
- The [absolute asymptotic product result](pascal-joint-gaussian.md), [single-color retention](third-depth-retention.md) and [uniform-in-window retention](cubic-shell-local-depth.md) do not give (3): their absolute errors may be much larger than the rare population. The conclusion still does not eliminate a single exceptional legal triple. No claim of literature priority.
