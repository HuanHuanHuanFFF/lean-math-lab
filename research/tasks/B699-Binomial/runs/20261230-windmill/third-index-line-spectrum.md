# Exactly which shifted integer lines have a sparse ternary Pascal support?

**Object.** Write \(F_{a,e}(j)=[\binom{aj+e}{j}\not\equiv0\pmod3]\) and \(N_{a,e}(m)=\sum_{j<3^m} F_{a,e}(j)\), where \(a\ge2,e\ge0\) are fixed integers and \(j\ge0\). This is a question about the geometry of a single, fixed coloring of Pascal's triangle. A vanishing proportion is compatible with bounded, polynomial, or exponential growth **in the digit length** \(m\). Which behavior really occurs?

## The three growth types

| Condition | Exact qualitative behavior as \(m\to\infty\) |
|---|---|
| \(3\mid a,\ e=0\) | \(N(m)=1\), with only column zero colored. |
| \(a=3^r,\ r\ge1,\ e>0\) | Eventually a quasi-polynomial of period dividing \(r\), of an explicitly determined degree \(1\le D\le 2r\). Its leading coefficient is independent of the phase. |
| All remaining pairs | Exponential in digit length: there exist \(L,T>0\) with \(N(L+Tm)\ge2^m\) for all \(m\). The earlier [uniform interior-ray bound](third-index-rational-slices.md) also gives \(N(m)=O(\lambda^m)\) for some \(\lambda<3\). |

The table classifies growth type; it does **not** assert that all nonexceptional slopes have the same exponential rate. The qualitative zero-density statement on each such line follows already from [Drmota–Krattenthaler (2018)](https://arxiv.org/abs/1803.02178); the trichotomy and degree here come with separate proofs. [Bárány–Ferguson–Simon](https://arxiv.org/abs/1301.7077) study dimension of sections of a real Sierpiński gasket, a related but different problem. No priority claim.

### Branching versus a solitary state

In little-endian ternary, at an intercept state \(q\) a low digit \(x\in\{0,1,2\}\) is admissible iff \(x\le (ax+q)\bmod3\). Its successor is \(\lfloor(ax+q)/3\rfloor\). This follows directly from Lucas's theorem (and all terminating high rows at column zero are supported). A length-\(t\) low word returning to the same state can be prefixed to *every* supported continuation. Two distinct equal-length such words give the \(2^m\) lower bound by concatenation. This is a counting statement about ordinary binomial coefficients, not an assumed independence of adjacent digits.

If \(3\nmid a\), leading zero choices reduce any intercept to zero; at zero, both the all-zero block and the block representing 1 return to zero for any block length \(t\) with \(3^t>a\). If \(a=3b\), zero intercept permits only digit 0 indefinitely. For positive intercept \(q\), let \(h=\lfloor\log_3 q\rfloor\). Reading \(h\) zeros followed by 1 returns to state \(b\). At \(b\) this is a loop. Unless \(b\) is a power of three, there is another way back with a different prefix: if its top digit is 2, choose 2 in place of 1 and then return from the positive successor; otherwise there is a lower nonzero digit, where one can first choose 1 and then return. Concatenating the two loops in opposite orders makes their lengths equal without identifying their distinct first prefixes. These arguments are [Lean-certified](PascalThreeBranching.lean), including the count lower bound, with the nonmultiple case in [PascalThreeCycles](PascalThreeCycles.lean) and the isolated-zero case in [PascalThreeSeeds](PascalThreeSeeds.lean).

### The quasi-polynomial and its degree

Put \(Q=3^r\). If \(0\le e<Q\) has digits \(d_0,\ldots,d_{r-1}\), writing \(j<Q^k\) pads \(j\) with zeroes; addition of \(e\) to \(Qj\) simply prefixes the digits of \(e\). Consequently the digits of a supported \(j\) in each residue class \(i\bmod r\) are weakly decreasing, start at most \(d_i\), and can be chosen independently. If \(\ell_i=\lfloor(m+r-1-i)/r\rfloor\), stars and bars gives the **exact** answer for every \(m\ge0\):
\[
 N_{Q,e}(m)=\prod_{i=0}^{r-1}\binom{\ell_i+d_i}{d_i}.
\]
Its degree is the ternary digit sum \(s_3(e)\), with leading coefficient \(r^{-s_3(e)}/\prod d_i!\), independent of \(m\bmod r\).

For \(e\ge Q\), an admissible digit \(x\le e\bmod3\) gives \(q'=\lfloor e/3\rfloor+Qx/3<e\): strict for \(e>Q\) by \(q'\le(e+2Q)/3\), and at \(e=Q\) only \(x=0\) is allowed. States below \(Q\) stay below \(Q\). After a bounded common prefix length \(H\), *every* surviving path is in a small state. The count for \(m\ge H\) is the sum of small-state formulas at \(m-H\), with their low-prefix multiplicities. There can be no cancellation of positive leading terms. Its degree is the largest small-state digit sum thus reached. A maximizing small-state digit sum remains reachable at any subsequent length (rotate the digits without dropping the last one); from any positive intercept a positive small state is reachable by the return above. This proves both the quasi-polynomial assertion and \(1\le D\le2r\). Furthermore the leading coefficient exists as an ordinary limit \(N_{Q,e}(m)/m^D\), even if the lower coefficients fluctuate.

### A state-free expression for the exact degree (paper proof)

Let \(S(e)\) consist of the nonnegative integers whose ternary digits are at most the corresponding digits of \(e\). Define \(\rho(0)=0,\ \rho(z)=1+((z-1)\bmod(Q-1))\) when \(z>0\); the two representatives 0 and \(Q-1\) must **not** be identified. Then
\[
 \boxed{\displaystyle D_Q(e)=\max_{z\in S(e)} s_3(\rho(z)).}
\]
This describes geometric growth without enumerating the state graph. For example \(Q=9,e=11=(102)_3\) gives degree 2, not the naive \(\min(s_3(e),2r)=3\). For \(e=Q-1\) the maximum possible degree \(2r\) is achieved.

Here is the key setwise identity for \(P=3^h\), any \(X,d\ge0\):
\[
 S(X)+\{0,P,\ldots,dP\}=\bigcup_{v=0}^d S(X+vP).
\]
For \(d=1\), if the indicated digit is below 2, increasing it by one immediately gives the equality. Otherwise let \(t\) be the length of the run of twos starting at that digit, and \(u<2\) the next digit (leading zeros allowed). For each choice of lower digits below \(h\) and higher digits above \(h+t\), the intervening shadow of \(X\), in units of \(P\), is the full interval \(0,\dots,(u+1)3^t-1\). Adding an optional \(P\) appends its right neighbor. In \(X+P\) the run is zero and the next digit is \(u+1\), so its shadow adds that endpoint and nothing else. Induct on \(d\) by stability under Minkowski addition and distribution over union. There is an even shorter algebraic proof: the support of \(f\) together with that of \((1+X^P)f\) is the support of \(f\) together with its translate by \(P\); at coefficients where \(f=0\), cancellation is impossible. In characteristic three \((1+X)^P=1+X^P\). The [formal proof](PascalThreeShadow.lean) uses Pascal's recurrence for \(P=1\), Lucas block factorization for \(P=3^h\), and induction on \(d\), and refers directly to the integer binomial residues.

Now write \(e=3w+d_0\), \(P=Q/3\). Every \(z\in S(e)\) has the form \(3y+t\) with \(y\in S(w)\) and \(0\le t\le d_0\). Since \(3(y+Pt)\equiv 3y+t\bmod(Q-1)\), both sides being zero simultaneously, multiplication by 3 rotates the \(r\) digits of the positive representative and preserves their sum. Thus the boxed maximum at \(e\) equals the largest boxed maximum at \(w+Pt,\ 0\le t\le d_0\), by the setwise identity just proved. For \(e<Q\) its value is exactly \(s_3(e)\); descent for \(e\ge Q\) proves the claim. This also shows why digit saturation, not merely the sum of the digits, sometimes limits the true degree.

### Exact supports in two small translates

With \(R_h=1+Q+\cdots+Q^{h-1}\), \(R_0=0\), the supported columns for \(e=1\) are exactly \(R_h\), and for \(e=2\) exactly \(R_h+R_k\). There are respectively \(m+1\) and \(\binom{m+2}{2}\) of these in \([0,Q^m)\). [Formal support proofs](PascalThreeRepunit.lean) · [formal count proofs](PascalThreeSmallProfile.lean). Distinct unordered pairs are distinct: in the active digit class the digits start with 2, then 1, then 0, recording both run lengths.

One may also *measure* the first support on the already-specified row stride \(2^{56}\mid Qj+1\). Such columns are exactly \(j=R_h\) with \(2^{56}\mid h+1\) for even \(r\), or \(2^{55}\mid h+1\) for odd \(r\). [Lean equivalence](PascalThreeStride.lean). The first is therefore \(R_{2^{56}-1}\) or \(R_{2^{55}-1}\) respectively, by strict increase. This statement about two **specified** congruences is unconditional. It does not validate another author's use of that stride and says nothing about other rows or other primes. For \(r\ge2\) all these rows have residue 1 modulo 9.

For general affine lines there is also a short [Lean-certified exact test](PascalThreeSeeds.lean) for existence of a column \(j\ge4,\ 2j\le aj+e\) with an eligible row \((aj+e)\bmod9<3\) and \(F_{a,e}(j)=1\). It is necessary and sufficient that some \(v\in\{0,1,2\}\) have \((av+e)\bmod9<3\), \(v\le (av+e)\bmod9\), and \(3\nmid a\) or \(av+e\ge9\) (the last disjunction is one parenthesized condition). Reading the first two ternary digits enforces the first two tests; the last test ensures a **positive** continuation, not an illegal seed at column 0, 1 or 2.

**Evidence level.** Branching lower bounds, isolated support, this seed test, the two exceptional profiles and the stated stride equivalence have Lean proofs. The setwise shadow identity also has a Lean proof. The exact small-state product and the all-offset finite positive mixture now have [Lean proofs](PascalThreeMixture.lean). The degree interpretation and cyclic maximum are derived from those expressions in the paper proofs above; not every inference is separately formalized. No unresolved complete index of Erdős #699 is resolved here. [Independent state-graph / direct binomial / digit checks](verify/third-line-spectrum.py) · [output](verify/third-line-spectrum.txt) · [clean replay](verify/replay-third-boundary-colors.sh).

[Full folded-shadow inequalities, sharp capacity bounds and the distribution of degrees across all offsets](third-index-cyclic-capacity.md).

[Uniform versus cell-weighted translations: exact mean and exponential separation](third-index-translation-projection.md).
