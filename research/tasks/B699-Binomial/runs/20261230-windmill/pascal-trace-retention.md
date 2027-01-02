# Typical binary orbits retain a second fixed Pascal color inside every first-color borrow trace

Fix \((p,w)=(3,5)\) or \((5,3)\). On row \(n\), put \(Y_v(n,j)=v_v\binom nj\), \(x_w(n)=Y_w(n,3)\) for \(n\ge3\). Let \(\tau_p(n,j)\) denote the **entire vector** of base-\(p\) outgoing borrows, not its sum. On the legal columns \(4\le j\le n/2\), define
\[
 R_{p,w}(n)=\sup_{\tau\ {\rm realized}}\Pr(Y_w(n,J)<x_w(n)\mid\tau_p(n,J)=\tau).
\]
The columns in each fiber are uniform and only nonempty fibers enter the supremum. Set \(R=0\) if the legal half is empty or the target is inactive. The full-row version uses \(0\le j\le n\).

**Theorem.** There are constants \(C,\delta>0\) depending only on the two fixed colors such that for every positive \(u\) coprime to 15 and **every interval of \(H\) consecutive nonnegative exponents**,
\[
 \frac{1}{H}\sum_{h\in I}R_{p,w}(u2^h)\le C H^{-\delta}.                 \tag{1}
\]
The same holds on the full row. In particular inside almost every doubly active exponent row the second reference depth is kept on almost every column **even after an adversary selects a complete first-color trace after seeing the row**. Precisely the proportion of exponents with \(R>H^{-\delta/2}\) is \(O(H^{-\delta/2})\). The multiplier can vary between samples, but is fixed within each interval. For \(u=1\), double activity holds exactly at \(h=0,1\bmod12\) on the nontrivial rows; the assertion remains true within either class. This result concerns actual reference valuations for \(i=3\), not a fictitious independent-row model. It does not prove that every legal column works or provide a practical exponent \(\delta\).

Unlike the [individual-row conditional bound](pascal-rare-fiber.md), which works on **every** row with enough digits but conditions on a large enough union of traces, (1) allows each individual trace, even one chosen by a distributional or geometric rule. No lower bound on the trace size is assumed. The strengthening is paid for by allowing an exceptional set of exponents. We give the proof because decorrelation of typical fluctuations does not justify conditioning on rare events.

## 1. A source envelope uniform over all traces

Take \(M=w^k\). Consider first a uniform base-\(p\) source word of \(L\) low digits, with the units digit fixed to a nonzero value and all higher digits independent uniform. This is an intermediate finite counting measure; the actual deterministic orbit is handled in §3. For every \(\epsilon>0\) we construct \(L\le C_{p,\epsilon}+T_{p,\epsilon}\log_p M\) and a nonnegative function \(D\) of these low row digits alone such that
\[
  \max_{\tau,a}M\Pr(J\bmod M=a\mid\tau_p=\tau)\le D,\qquad
  \mathbb E_{\rm word}D\le C_{p,\epsilon}M^\epsilon.                    \tag{2}
\]
In the first inequality any compatible higher row digits are allowed, and even the column digits outside the \(L\)-digit block can additionally be fixed, as long as the trace is realizable. Fixing a trace makes its digit choices independent uniform intervals. One may pad the row with leading zeros.

At two consecutive source-row digits \(0,p-1\), at least one corresponding column digit has an interval of length \(\ge2\) on **every** realized trace. At zero a nonfree position must start and end clear; the following maximal digit then has all \(p\) possibilities. This uses \(p\ge3\). An interval of \(l\ge2\) choices at frequency phase \(x\) has normalized Fourier modulus at most \(\exp(-8\|x\|^2/p^2)\), as proved in the [rare-fiber note](pascal-rare-fiber.md). Consequently a source pair with both phases at distance at least \(p^{-3}\) from integers gives contraction \(\lambda=\exp(-8/p^8)<1\), uniformly in the trace.

Choose a fixed integer \(b\ge3\), let \(B=b\lceil(\log_p M)/b\rceil\), and use \(T\) disjoint consecutive blocks of \(B\) source digits starting at position 1, so \(L=1+TB\). For a character \(a\in\mathbb Z/M\), at the start of each \(B\)-block let \(x\) be the fractional part of \(a p^{1+tB}/M\), \(0\le t<T\). Divide its first \(B\) base-\(p\) digits into \(B/b\) subwords of length \(b\). A subword is *good* if its digits at offsets \(2,\ldots,b\) are neither all zero nor all maximal. Call the count \(G(x)\). There are only \(A=2p\) bad subwords. In a good subword some adjacent pair among these trailing digits is neither \(00\) nor \((p-1)(p-1)\). Thus for some position \(j\) the phase \(\|p^j x\|\ge p^{-2}\), and at the preceding position \(\|p^{j-1}x\|\ge p^{-3}\). Choose the first such pair deterministically. The two associated source sites are inside the subword; all pairs chosen across subwords are disjoint. (Base-\(p\) expansions use half-open cylinders, including the all-zero expansion for frequency zero.)

For each character and source word put \(N_a=\) number of these chosen pairs on which the source row actually shows \(0,p-1\). The triangle inequality and finite Fourier inversion give (2)'s pointwise bound with \(D=\sum_{a\bmod M}\lambda^{N_a}\). Other digits or a later conditioned source prefix do not undo any of these contracts. On the auxiliary word measure, the disjoint specified pairs occur independently with probability \(p^{-2}\). Hence, with \(\theta=1-(1-\lambda)/p^2<1\),
\[
 \mathbb E D
 \le\sum_{a\bmod M}\prod_{t<T}\theta^{G(\{ap^{1+tB}/M\})}
 \le\sum_{a\bmod M}\theta^{T G(a/M)}
 \le \left[A+(p^b-A)\theta^T\right]^{B/b}.
\]
The middle inequality is Hölder: multiplication by the indicated powers of \(p\) permutes the characters each time. The last uses \(p^B\ge M\): the \(M\) first-\(B\)-digit words of the distinct frequencies are distinct, so we can sum over all words. First choose \(b\) with \(\log(A+1)/b<\epsilon\log p\), then \(T\) with \(p^b\theta^T\le1\). Since \(B<\log_p M+b\), (2) follows. The source envelope may be much bigger than one on particular rows; the product averaging in §3 is essential.

## 2. The low target mask for losing a possibly unbounded full depth

Put \(r=n\bmod w\). If \(r>2\), the target is inactive; otherwise \(t=v_w(n-r)\) and \(d=\mathbf1_{w=3}\), so \(x_w=t-d\) when positive. On inactive rows set the mask empty. If the available low digits have not determined \(t\) by level \(k\), use the full mask. Otherwise \(1\le t<k\). Within the first \(t\) places let \(A_0\) be the number of levels \(e=1,\ldots,t\) with \(J\bmod w^e\le r\). These are the first \(A_0\) levels, so a uniform \(k\)-digit column word has \(\Pr(A_0\ge a)=(r+1)w^{-a}\) for \(1\le a\le t\). Among sites \(t,\ldots,k-1\) let \(Z\) count column digits strictly exceeding the row digit. Then \(Y_w\ge t-A_0+Z\). The actual failure is contained in the low mask \(A_0\ge d+1+Z\); write \(F\) for its uniform measure (or that of the trivial mask above). Taking a uniformly random low *target row* with specified nonzero units digit and independent free higher digits gives
\[
                       \mathbb EF\ll_w \beta_w^k,\qquad
            \beta_w=1-\frac{(w-1)^2}{2w^2}<1.                           \tag{3}
\]
Indeed the prefix through \(t\) is independent of the column digits counted by \(Z\). For each site strictly above \(t\), the row and column digits are independent uniform, with probability \((w-1)/(2w)\) that the column is larger, so \(\mathbb E(w^{-Z})\le\beta_w^{k-1-t}\). The probability of any specified \(t<k\) is \(O(w^{-t})\); the undetermined case has probability \(O(w^{-k})\). Sum the geometric convolution, noting \(w^{-1}<\beta_w\). These are finite upper bounds, without an assumption of independence between the actual target and the conditioned source column. One may instead use the smaller exact mask in the accompanying finite certificates.

## 3. From the product calculation to the actual same-row assertion

Modulo \(3^a\) and \(5^b\), 2 has orders \(2\cdot3^{a-1}\) and \(4\cdot5^{b-1}\). This follows from the orders mod 3 and 5 and the elementary odd-prime lifting formula applied to \(2^2-1=3\) and \(2^4-1=15\). The orders have gcd 2. Thus across a complete joint period, conditional on the parity of \(h\), the two reduced-residue orbits of \(u2^h\) are independent, by CRT on exponents. In each base, after fixing its nonzero units digit as well, the lifted digits are independent uniform: the selected parity coset consists of complete unit-digit cylinders. This holds for every multiplier coprime to 15. Consequently any nonnegative product of a source-prefix function and a target-prefix function has mean, conditional on parity and the low unit digits, equal to the product of their means in (2)–(3).

On any actual row and every realized source trace the full-row failure probability is \(\le D F\). For the legal half, reflection preserves **the entire source trace** (its level-\(e\) test is \(J\bmod p^e>n\bmod p^e\)) and the target valuation. Each single column has trace-conditional mass \(\le D/M\). If \(D/M\le1/16\), deleting the first four columns from the inclusive lower half leaves mass at least \(1/4\), so the normalized failure probability is \(\le4DF\). If \(D/M>1/16\), the trivial bound 1 suffices. In all cases the bound \(4DF+16D/M\) holds simultaneously, with empty fibers ignored.

Pick \(\epsilon>0\) so \(\beta_w w^\epsilon<1\). The joint period is at most \(p^Lw^k\le C_{p,\epsilon}(w^k)^{T+1}\). Choose \(k\) as the largest integer guaranteed by this bound to have period \(\le H\). Then \(k=\log_w H/(T+1)+O_{p,\epsilon}(1)\). On any exponent interval of length \(H\), the average of a nonnegative periodic majorant of period at most \(H\) is at most twice its full-period average. Apply this to \(4DF+16D/M\), obtaining \(O((\beta_w w^\epsilon)^k+w^{-(1-\epsilon)k})\). This proves (1) with an effective positive but deliberately unoptimized exponent. Row endpoints \(n<3\) can be assigned zero at the outset. Receipt of the highest power of the partner rather than just a prime, arbitrary source traces, arbitrary starting exponents, and the supremum **inside** the average are all part of the conclusion. For grid windows with high source digits fixed and contained wholly in the legal interval, the full-row-style bound \(DF\) still holds whenever the \(L\) source digits used in §1 remain free to vary conditionally on the trace.

## 4. Count the actual cubic-envelope rows, without a coprime-multiplier restriction

There is a second sampling theorem, distinct from varying \(h\) with \(u\) fixed. Fix **any** \(h\ge0\), and let \(u\) range over any \(H\) consecutive positive odd integers. Then the same bound \(CH^{-\delta}\) holds for the average of \(R_{p,w}(2^hu)\), with constants independent of \(h\), the interval, and whether the odd multipliers are units at 3 or 5. Indeed \(2^hu\) is now an arithmetic progression of step \(2^{h+1}\), a unit modulo \(p^Lw^k\). On a complete period the two words are independent and uniformly distributed on *all* residues, not just units. Our source pairs begin above the units place and the target proof works for each fixed units digit, zero included. The same periodic majorant proves the claim.

Consequently let \(\mathcal C(X)\) be the set of all \(n\le X\) of the public necessary shape for a bad \(i=3\) row, \(n=2^h u,\ u\) odd, \(3u^3<2^h\). Without any further restriction on the odd part,
\[
 \frac{1}{|\mathcal C(X)|}\sum_{n\in\mathcal C(X)}R_{p,w}(n)\ll X^{-\delta/4}.
\]
This remains true restricted to the doubly active rows; this is an **envelope statistic**, not an average over the unknown set of genuine bad rows. To see it, the number \(H_h\) of admissible odd parts at a fixed exponent is, up to endpoint rounding, half of \(\min((2^h/3)^{1/3},X/2^h)\). Its maximum is comparable to \(X^{1/4}\) near \(2^h=3^{1/4}X^{3/4}\). On either side the two geometric bounds give \(\sum H_h\asymp X^{1/4}\) and \(\sum_{H_h>0}H_h^{1-\delta}\ll X^{(1-\delta)/4}\) (take \(\delta<1\)); endpoint costs \(O(\log X)\) are harmless. Double activity is nine of 45 residues, counted with error \(O(1)\) in each odd-part interval, and so has relative frequency \(1/5+o(1)\). This extension is specifically within the true published necessary family, unlike the sharp unrestricted constructions in the companion note.

Even in a moving interval \(X\le n\le X+Y,\ Y\le X\), writing \(B=Y/X^{3/4}\), for \(B\) sufficiently large the average is \(O(B^{-\delta}+(\log X)/B)\). The shell forces \(2^h\gg X^{3/4}\); each odd-part interval has length \(O(Y/2^h+1)\). One exponent with \(2^h\) a sufficiently large fixed multiple (up to a factor two) of \(X^{3/4}\) supplies \(\gg B\) rows entirely inside the shell. Sum the same geometric bound. Thus the result applies on every such interval when \(Y\ge X^{3/4+\eta}\) for fixed \(\eta>0\). All conditional fractions still draw an actual column **within its own row and trace**, not by reweighting the rows by an arbitrary, possibly very uneven tail multiplicity.

## Finite pointwise certificates and evidence tiers

For individual rows, [the verification script](verify/pascal-trace-retention.py) replaces the analytic constants with a certified character envelope. If an interval has \(l\) choices, the squared modulus of its normalized character is bounded above by
\[
  1-\frac{16}{l^2 M^2}\sum_{v=1}^{l-1}(l-v)\operatorname{dist}(va,M\mathbb Z)^2.
\]
Expand the squared sum and use \(\sin^2(\pi x)\ge4\|x\|^2\). The code rounds this square root **up** to a rational grid of denominator \(2^{31}\), and maximizes the product in a two-state dynamic program separately for each character, rounding every multiplication **up**. Starting and final borrows are zero. Different characters are even allowed to attain their maxima on different traces, which only weakens the bound. Multiply the resulting Fourier envelope by the exact fraction of initial target words that could still fail.

Run `python3 verify/pascal-trace-retention.py --full --h 600 1200` (NumPy for bounded integer arrays). On 608 small row/parameter combinations the inequalities were independently checked against all 2,920 realized source traces (25,469 trace/residue cells). With `--full`, the two reported rows give the following rigorous upper bounds, rounded **outwards** for display. They apply to *every* realized complete source trace; the true proportions can be smaller.

| row | source trace | target depth that may be lost | full-row cap | original legal-half cap |
|---|---:|---:|---:|---:|
| \(2^{600}\) | 3 | full 5-depth | 0.052165 | 0.052185 |
| \(2^{600}\) | 5 | full 3-depth | 0.000813 | 0.000819 |
| \(2^{1200}\) | 3 | full 5-depth | 0.030195 | 0.030198 |
| \(2^{1200}\) | 5 | full 3-depth | 0.021948 | 0.022128 |

For the legal half use reflection: in a full trace of size \(N\) with \(B\) failures, at most \((B+1)/2\) failures survive and at least \((N-8)/2\) columns survive. If the full cap is \(P\) and \(\kappa=D/M<1/8\), then \(1/N\le\kappa\) and the legal-half cap is \((P+\kappa)/(1-8\kappa)\). Exact fractions are printed by the script. The two finite [Lean](PascalTraceFiber.lean) ingredients are the branch-forcing pair and reflection of every borrow bit (plus the finite digit-pair count); clean source replay through [the pinned tool](verify/replay-jan02.py). The Fourier, averaging, and power-saving theorem are paper proofs. This result builds on Kummer's elementary rule, not on any assertion about finding unknown prime factors. No priority claim or entire-index resolution.
