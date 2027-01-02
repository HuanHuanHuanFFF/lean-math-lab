# After complete trace disclosure: a sharp threshold for certifying a growing prefix of Pascal columns

This note uses only the two prescribed colors \(p,w=3,5\) in either order. Take rows \(n=u2^h\) with \(u\) fixed and coprime to 15, and let \(h\) vary in an interval of \(H\) consecutive exponents. The second model fixes any \(h\) and varies \(u\) over \(H\) consecutive odd integers without a coprimality condition. All probabilities within a fixed row refer to uniform actual columns with a specified, realized *complete* \(p\)-borrow trace; the trace may be chosen after seeing the row. “Typical” refers to the uniform row sample in **one of these two models**, not to uniformly random integers of the same size.

Place a cut after \(k\) low base-\(w\) digits. Let \(S_k(n,J)=\#\{1\le e\le k:J\bmod w^e>n\bmod w^e\}\), a lower bound on \(Y_w(n,J)=v_w\binom nJ\). As a benchmark take the maximum **full untruncated** target depth among \(0\le i<w^a\) in the same actual row. Denote this by \(Q_a(n)\). For the statements about exact growth, rows below \(w^a\) are immaterial (or intersect the reference set with legal columns).

### A deterministic prefix maximum

The maximizing reference is always \(i=w^a-1\) when it is legal. Its borrow bit dominates every earlier column at every level: for \(e\le a\) its remainder is \(w^e-1\), and for \(e>a\) it is the whole index. For \(n\ge w^a\), put \(\lambda=v_w(n+1)\) and \(z=v_w(\lfloor n/w^a\rfloor)\). Then
\[
 Q_a(n)=\begin{cases}0,&\lambda\ge a,\\a-\lambda+z,&\lambda<a.\end{cases}
\]
Only the first \(\lambda\) low levels avoid a borrow in the latter case; the borrow then survives another \(z\) upper zero digits before it clears. In particular, if the target row prefix satisfies \(w^a-1\le n\bmod w^b\), then \(Q_a\le b-1\). These facts are about actual integers, not estimates from a digit model.

### 1. Positive margin with a power saving

There are constants \(c,c',\delta>0\) such that, taking \(k=\lfloor c\log H\rfloor\), \(a=\lfloor k/32\rfloor\), the following holds. Averaged over the rows, the **largest** conditional probability across source traces that \(S_k<Q_a+a\) is \(O(H^{-\delta})\). This holds on full rows and on their legal halves \(4\le J\le n/2\). Thus for almost all such rows, even inside each trace of the other color, almost all columns contain *at least \(a\) more powers* of the named target than **every** reference in an exponentially growing initial packet \(0\le i<w^a\). Here \(a\ge c'\log H\) for large \(H\). This is an assertion about a predetermined prime's powers; when \(i>w\) it does not supply a prime at the original threshold \(p\ge i\).

Use the source density envelope (2) of the [trace-retention proof](pascal-trace-retention.md), with \(M=w^k\). On a uniform target-row prefix the probability that all digits in positions \(a,\ldots,2a-1\) are zero is \(w^{-a}\) once \(a\ge1\). Otherwise \(n\bmod w^{2a}\ge w^a\), so \(Q_a\le2a-1\). At the sites \(2a,\ldots,k-1\), independent uniform target row and column digits strictly favor the column with probability \((w-1)/(2w)\ge1/3\); every such win forces a borrow. The fraction of pairs with fewer than \(3a\) wins is exponentially small in \(k\), by the ordinary binomial tail bound. For fixed target words use the upper mask based on these two tests. Its average is \(O(e^{-c_0k})\); multiply by the independent source envelope of mean \(O(M^\epsilon)\) with \(\epsilon\log w<c_0\). Joint-period counting now works exactly as in the cited proof. To pass to the legal half use **the reflection-invariant actual event** \(S_k<Q_a+a\), not the sufficient mask based on individual digit wins, which need not be invariant. The same summation yields polynomial average improvement over the entire public cubic envelope, with \(k,a\) selected on each odd-part interval. Alternatively, using \(k,a\) proportional to \(\log X\), discard exponents with fewer than \(X^{1/8}\) available odd parts among \(n\le X\): their total is \(O(X^{1/8}\log X)\) out of \(\asymp X^{1/4}\) rows.

The power-saving certificate is robust even to fixing values of \(\eta\log H\) additional source digits, with \(\eta>0\) sufficiently small. At a character, at most that many disjoint forced pairs can be damaged, multiplying its envelope by at most \(\lambda^{-\eta\log H}\), still absorbed in the power saving. Fixings must leave a nonempty cylinder within the specified trace; the conclusion is uniform over which positions and values are chosen. This statement holds on full rows; for the legal half one can fix unordered digit pairs \(\{J_i,(n-J)_i\}\) instead, retaining reflection symmetry by mixing over their oriented choices. It does not apply to arbitrary information leaked about the target event.

### 2. Almost uniform target digits after observing every source borrow

For any fixed \(A>0\) there is \(c_A>0\) such that for \(k=\lfloor c_A\log H/\log\log H\rfloor\), \(M=w^k\), on **full rows** we have
\[
 \mathbb E_{\rm rows}\ \sup_{\tau,a_0}
   \left|M\Pr(J\bmod M=a_0\mid\tau)-1\right|
        = O_A((\log H)^{-A}).
\]
The supremum over realized traces is **inside** the average. This is a relative estimate on every residue cell, not just an upper bound on a likely event. Reflection-invariant statistics of these low digits transfer to the legal half with an additional vanishing error. Raw residues on a half are not claimed to have that invariance.

Here are details, including nearly constant frequency words that otherwise spoil the estimate. In the source Fourier proof put \(B=\lceil\log_p M\rceil+3\) and take \(T\) successive blocks of \(B\) source digits starting at position 1. For the first \(B\) digit string \(x_1,\ldots,x_B\) of \(a_0/M\), set \(g\) equal to the number of \(j=1,\ldots,B-2\) for which \(x_{j+1},x_{j+2}\) are not the constant pair \(00\) or the constant pair of maximal digits. At such an index both the phase \(p^j a_0/M\) and its predecessor have distances from the integers at least \(p^{-3}\). Greedily select at least \(g/2\) disjoint pairs of source sites. On a uniform source word each realizes the branch-forcing \(0,p-1\) with probability \(p^{-2}\), independently. With \(\theta<1\) from the earlier proof the expected modulus is bounded by \(\theta^{g/2}\) per block. Hölder and the permutation of nonzero frequencies give
\[
 \mathbb E(D-1)\ \le\ \sum_{0<t<M} \theta^{Tg(t/M)/2}
   \ \le\ p^2\{(1+p\theta^{T/2})^{B-2}-1\}.                         
\]
The same \(D-1\) bounds absolute **relative** errors by Fourier inversion. For the last bound: the first two digits have at most \(p^2\) choices; each marked pair costs at most \(p\) additional options, and each unmarked pair uniquely repeats the previous extreme digit. Distinct grid points have distinct words. A nonzero frequency cannot have \(g=0\), because it would be within \(p^{-B}<1/(pM)\) of a multiple of \(1/p\), contrary to coprimality. Take \(T\) a sufficiently large constant times \(\log B\), then choose \(c_A\) small enough that \(p^{1+TB} w^k\le H^{1/2}\). Period counting proves the claim, for either sampling model and uniformly in the start of the interval. This \((\log M)\log\log M\) argument has classical relatives; see [Chung–Diaconis–Graham](https://fanchung.ucsd.edu/mypaps/fanpap/88walks.pdf), [Eberhard–Varjú](https://arxiv.org/abs/2003.08117) and [Ullberg, §10](https://aixiv.online/html/2612.01791v3). Their fixed-digit or iid-step estimates are not assertions about the worst **conditioned Pascal trace**.

### 3. The half-depth transition and its nonconstant critical limit

With the \(k\) of §2, take \(a=\lfloor\alpha k\rfloor\), \(0<\alpha<1\). On typical rows and uniformly in the selected first-color trace,
\[
                    (S_k-Q_a)/k\longrightarrow 1/2-\alpha
\]
in column probability. Thus \(\alpha=1/2\) is a sharp threshold for the **cut-prefix certificate**. Above the transition, failure of this certificate is not failure of the full target valuation; later borrows may still suffice.

There is more information at the critical scale. Set \(a=\lfloor k/2+z\sqrt k\rfloor\), \(z\in\mathbb R\). On each row choose **any** realized source trace (even based on the full row) and let \(P_h\) be its conditional probability of \(S_k\ge Q_a\). Over the uniform row sample,
\[
 P_h\ \Longrightarrow\
 \Phi\!\left(\frac{\sigma_{\rm row}Z-z}{\sigma_{\rm col}}\right),
 \quad
 \sigma_{\rm row}^2=\frac{w+1}{12(w-1)},\qquad
 \sigma_{\rm col}^2=\frac{w+1}{6(w-1)},\quad Z\sim N(0,1).
\]
This holds on full rows and on legal halves for this reflection-invariant event. At \(z=0\) the average is \(1/2\), **but typical rows do not all have rate \(1/2\)**. The limiting across-row variance is \(\arcsin(1/3)/(2\pi)=0.05408672\ldots\): apply the bivariate normal orthant formula to two independent column noises sharing the same row noise. In general the averaged rate tends to \(\Phi(-z/\sqrt{\sigma_{\rm row}^2+\sigma_{\rm col}^2})\). It is not a prediction about the exact success of Erdős #699 on a specific column.

**Proof.** By §2 replace the source-conditioned target prefix by uniform column digits, with vanishing error uniformly over traces on all but a vanishing fraction of rows. Under either row sampling model the target row digits at sites above the units place can themselves be replaced by independent uniform digits for this distributional calculation: their period is \(O(w^k)=o(H)\). The units digit can have a different distribution without affecting the limit. Independently of higher digits \(Q_a=a+O_{\mathbb P}(1)\), since the initial maximal run and the zero run beginning at site \(a\) have geometric tails; the rare case in which the latter exceeds the measured prefix has probability \(O(w^{-(k-a)})\).

For a fixed target row let \(B_i\) be the level-\(i\) borrow and \(m_i\) its mean under the uniform column prefix; \(m_0=0\). Writing \(d_{i-1}\) for the row digit,
\[
 m_i=(w-1-d_{i-1}+m_{i-1})/w,\qquad
 \mathrm{Cov}(B_i,B_j\mid n)=w^{-(j-i)}m_i(1-m_i)\quad(i\le j).
\]
Summing the first recursion gives \(\mu_n=\sum m_i=k-\sum d_i/(w-1)+O(1)\) (the digit sum here runs over the \(k\) low places). Thus \((\mu_n-k/2)/\sqrt k\Rightarrow N(0,\sigma_{\rm row}^2)\). Also \(k^{-1}\sum m_i(1-m_i)\to1/6\) in row probability: truncate to the last \(r\) digits at cost \(O(w^{-r})\), take the finite-dependent law of large numbers, then \(r\to\infty\); the infinite uniform-radix tail is uniform on \([0,1]\). The covariance formula now gives \(k^{-1}\mathrm{Var}(S_k\mid n)\to\sigma_{\rm col}^2\), since \(\sum_{h\ge1}w^{-h}=1/(w-1)\).

For clarity the conditional Gaussian step needs no assumption that a selected row is itself random. For any sequence of row words whose conditional variance is asymptotic to a positive constant times \(k\), truncate each borrow to the last \(\lceil4\log_w k\rceil\) digits, starting the truncated state at zero. A mismatch requires that every intervening column digit equals the corresponding row digit, so the joint error probability is \(O(k^{-3})\), uniformly in the fixed row. Mean-square error of the sum is \(o(1)\). Split the bounded, finite-dependent variables into blocks of size \(\lfloor k^{1/4}\rfloor\) separated by gaps of the dependence length. Centered discarded gaps have variance \(O(k^{3/4}(\log k)^2)=o(k)\); the remaining centered blocks are independent and uniformly \(o(\sqrt k)\), so Lindeberg's theorem applies. The resulting standardized distribution functions converge uniformly because the limiting normal CDF is continuous. Combine with the random row shift and \(Q_a-a=O_{\mathbb P}(1)\), and adjust integer thresholds by at most one. These arguments also prove the two off-critical directions.

**Evidence and attribution.** [PascalTraceBoundary.lean](PascalTraceBoundary.lean) proves true-prefix support/valuation dominance, the finite row-prefix ceiling and the additive whole-row margin certificate for all early columns. The exact mean telescoping identity was separately certified in [PascalRowLaw.lean](PascalRowLaw.lean). The Fourier transfer, power savings and critical law above are paper proofs. [Independent Python controls](verify/pascal-trace-boundary.py) compared 113,845 literal binomial valuations, 900 whole finite borrow histograms and 22,176 exact joint-period cells. The seeded auxiliary-row simulation illustrates the critical variance; simulations of this auxiliary model are **not** independent tests across all source traces. [Spiegelhofer–Wallner](https://arxiv.org/abs/1710.10884) already treat normal laws for typical binary Pascal rows; [Emme–Hubert](https://arxiv.org/abs/1810.11234) treat digital correlation measures. The transfer through a complete trace in another base and the chosen initial-packet threshold are distinct statements. No priority claim.
