# When does one Pascal row have a Gaussian valuation histogram?

**Fixed prime; every sequence of rows, not a random-row asymptotic.** Write \(V_p(n,j)=v_p\binom nj\). We describe exactly which individual rows approach a normal law, what can replace it, and how much spatial zoom the row law tolerates. These are distributional statements: they do not control every entry of the row and do not solve Erdős #699.

## Digit complexity and the dichotomy

Fix a prime \(p\) and write the canonical word for \(n>0\) from least to most significant, \(d_1,\ldots,d_L\); put \(\alpha=1/p\). Let
\[
 h=\#\{i:0<d_i<p-1\}+
 \#\{i\ge2:(d_{i-1},d_i)\in\{(0,p-1),(p-1,0)\}\}.
\]
Constants in this note can depend on \(p\). For the genuine uniform column \(J\in[0,n]\cap\mathbb Z\) let \(\mu_c,\sigma_c^2\) be the mean and variance of \(V_p(n,J)\).

**Theorem 1.** \(c_ph-C_p\le\sigma_c^2\le C_p(h+1)\). On any sequence of rows with \(h\to\infty\),
\[
 \sup_{m\in\mathbb Z}\left|\sigma_c\,\Pr(V_p(n,J)=m)-
        \phi\big((m-\mu_c)/\sigma_c\big)\right|\longrightarrow0
\]
with the usual standard normal density \(\phi\); the standardized variables converge weakly to the standard normal. Conversely, for any sequence on which the variances are positive, standardized weak convergence to a standard normal forces \(h\to\infty\).

**Theorem 2.** On a sequence of bounded \(h\), pass to a subsequence on which the lengths of all constant extreme-digit runs converge in \(\mathbb N\cup\{\infty\}\). Center the valuation by the *integer* number of zero digits, not the mean. The resulting laws converge in total variation and in exponential moments on compact subannuli of \(1/p<|z|<p\). Every such limiting Laurent generating function is rational, with no finite poles outside \(\{0,p,1/p\}\). There is an explicit finite product below. A long word \(0^t(p-1)^t\) gives the bilateral geometric law \((1-\alpha)\alpha^{|k|}/(1+\alpha)\), not a Gaussian.

### First-principles proof, including conditioning on legality

Temporarily sample independent uniform digits \(x_1,\ldots,x_L\), not just legal columns. Initialize the borrow \(B_0=0\) and put \(B_i=[x_i>d_i]+[x_i=d_i]B_{i-1}\), \(S=\sum B_i\). The column is legal exactly if \(B_L=0\), an event of probability \((n+1)/p^L\ge 1/p\). On this event Kummer's theorem gives \(S=V_p(n,J)\). Put \(m_i=E B_i,\ a_i=m_i(1-m_i)\). The contraction \(x\mapsto (p-1-d_i+x)/p\) is exact, and
\[
 m_i=1-\frac{(n\bmod p^i)+1}{p^i},\quad
 \mu=E S=L-\frac{s_p(n)+m_L}{p-1},\quad
 \sigma^2=\mathrm{Var}(S)=\sum_i a_i\left(1+2\sum_{j=1}^{L-i}\alpha^j\right).
\]
Indeed the centered conditional mean after \(j-i\) steps is multiplied by \(\alpha^{j-i}\). For \(i\le j\le k\), the centered third mixed moment is exactly \(\alpha^{k-i}(1-2m_j)a_i\): apply this contraction to \(k\), then use \((B_j-m_j)^2=(1-2m_j)(B_j-m_j)+a_j\), including repeated sites. In particular, with \(T=B_L,\ q=1-m_L\),
\[
 \mu_c=\mu-\mathrm{Cov}(S,T)/q,\qquad
 \sigma_c^2=\sigma^2-\mathrm{Cum}(S,S,T)/q-[\mathrm{Cov}(S,T)/q]^2.
\]
The corrections are bounded uniformly in the row: use the geometric sums \(\sum_{u\ge0}\alpha^u\) and \(\sum_{u\ge0}(2u+1)\alpha^u\), and \(q\ge1/p\).

An interior digit puts \(m_i\) in \([\alpha,1-\alpha]\). At a switch between opposite extreme digits \(m_i\) is at least \(\alpha(1-\alpha)\) from both endpoints. Thus \(\sum a_i\gg_p h\). On a constant run of extreme digits the distance to its attracting endpoint decays geometrically. There are at most \(2h+1\) such runs plus at most \(h\) interior digits, so \(\sum a_i\ll_p h+1\). The same unconditional comparison holds for words with padded leading zeros.

For the weak limit apply [Dobrushin's nonhomogeneous Markov-chain CLT, Sethuraman–Varadhan Thm 1.1](https://arxiv.org/abs/math/0404231) to the outputs \(B_i\): observations are bounded by one, transition rows have total-variation distance exactly \(\alpha\), and the sum of individual variances tends to infinity. The terminal state asymptotically decouples on the normal scale, even when a label becomes rare. Remove the final \(\ell=\lfloor h^{1/4}\rfloor\) outputs from the characteristic function at argument \(u/\sigma\), costing \(O_u(\ell/\sigma)\). Given the bit before the removed suffix, the probability of the terminal label varies by at most \(\alpha^\ell\). Thus for either \(b\),
\[
 E[e^{iu(S-\mu)/\sigma}1_{B_L=b}]
       - \Pr(B_L=b)e^{-u^2/2}\longrightarrow0.
\]

For the *local* limit, at least \((h-2)/3\) disjoint digit triples can be chosen with middle digit interior or with first two digits opposite extremes (discard endpoints and greedily choose disjoint triples). In each triple designate two column words with the same first and last digit, the same exiting bit, and total cost differing by exactly one, independent of the incoming bit. Take the last digit unequal to its row digit. In the interior case take the first unequal as well, then the two middle digits \(d-1,d+1\). At \(0,p-1\) take first digit 1, middle \(p-2,p-1\); at \(p-1,0\) take first digit \(p-2\), middle \(0,1\). The remaining exterior can be revealed along with the flags identifying the triples where a designated word occurs. Each flagged pair leaves an independent fair coin in the sum, invisible to the endpoint. Hence
\[
 \left|E[e^{itS}1_{B_L=b}]\right|
 \le (1-2p^{-3}(1-|\cos(t/2)|))^{(h-2)/3}\qquad(h\ge2).
\]
On \([-\pi,\pi]\) this is bounded by \(C_p e^{-c_p h t^2}\). Fourier inversion and dominated convergence after rescaling give the uniform *joint* statement
\[
 \sup_m|\sigma\Pr(S=m,B_L=b)-\Pr(B_L=b)\phi((m-\mu)/\sigma)|\to0 .
\]
Take \(b=0\), divide by \(q\), and use the bounded corrections above. For necessity, a bounded-variance subsequence has standardized lattice spacings bounded below; a continuous nondegenerate Gaussian cannot be its weak limit (take a bounded interval with more separated positive-mass subintervals than the lattice can visit).

For Theorem 2, the weighted transition matrices (state order \(0,1\)) are
\[
 T_d(z)=p^{-1}\begin{pmatrix}d+1&(p-1-d)z\\d&(p-d)z\end{pmatrix}.
\]
Set \(e=(1,0)^t\). Center by dividing each \(T_0\) by \(z\). The legal generating function is \(e^t\prod_i T_{d_i}(z)e\) after these divisions, normalized at \(z=1\). With bounded complexity, only finitely many exceptional digits and extreme runs need be specified. Taking a subsequence fixes their order and makes every run length fixed or divergent. For the two infinite runs the limits are respectively
\[
 T_{p-1}(z)^\ell\to
 \begin{pmatrix}1&0\\(1-\alpha)/(1-\alpha z)&0\end{pmatrix},\qquad
 [T_0(z)/z]^\ell\to
 \begin{pmatrix}0&(1-\alpha)/(1-\alpha/z)\\0&1\end{pmatrix}.
\]
These follow by summing geometric progressions, locally uniformly on the annulus. The finite product has denominator at \(1\) at least \(1/p\); Cauchy's coefficient bound on two circles strictly inside the annulus gives summable two-sided exponential tails and the asserted convergence. For the displayed bilateral example the product is the generating function of the difference of two independent zero-based geometrics.

## Spatial robustness and its sharp order

**Theorem 3 (row-calibrated local law, on every large interval).** Suppose \(h\to\infty\). Take any interval of \(W\) consecutive legal columns, with \(\log_p((n+1)/W)=o(\sqrt h)\). Its uniform-column histogram obeys Theorem 1 with the **same** center and scale as the full row. This includes every bulk interval of fixed positive relative length, and many intervals of relative density tending to zero. It also gives weak convergence on those intervals.

*Proof.* Use aligned blocks of length \(Q=p^{L-k}\), where \(k\) is the ceiling of \(\log_p(p^L/W)+4\log_p(h+2)\) (clamp to \(L\) only for the finitely many initial cases). Two end pieces have combined mass \(O(Q/W)=o(1/\sigma_c)\). Removing the \(k=o(\sqrt h)\) highest digits from the row changes complexity by \(O(k)\). For a full legal block, sample the remaining digits freely. The whole cost equals \(S_{\rm low}+f(B_{\rm low})\) for some fixed \(0\le f(0),f(1)\le k\), because the top column word is fixed and the whole block is legal. Apply the unconditional joint local limit above to the two labels of this *same* low word. The low mean differs by at most \(k+O_p(1)\) from the full-row center and its variance differs by \(O_p(k+1)\), by the covariance formula. All block-specific shifts are \(o(\sigma_c)\), so the rescaled Gaussian errors vanish uniformly over the complete blocks. The same argument with bounded Lipschitz test functions, or weak convergence and endpoint decoupling, gives the weak statement.

**Sharpness of the zoom for a theorem uniform in the row.** Take a long low word with \(h_0\to\infty\) and terminal-borrow probability tending to \(0<\beta<1\) (all middle digits for odd \(p\), or alternating binary digits of a fixed parity). Append \(k-1\) maximal row digits and one final nonzero digit. The mean and variance of the full row differ from those of the low word by \(O_p(1)\): the extra maximal run has geometrically decaying borrow probability, and there is just one last digit. On the aligned legal window whose appended column digits are all maximal followed by zero, the high borrow count is exactly \((k-1)B_{\rm low}\). Choose \((k-1)/\sigma_{\rm low}\to a>0\). After full-row standardization the window limit is the mixture \((1-\beta)N(0,1)+\beta N(a,1)\) by terminal decoupling. Thus already at logarithmic zoom of order \(\sqrt h\) a single full-row Gaussian can fail; this is not just an artifact of discarding interval endpoints.

## A consequence on the original third-column family

Only **named small colors** are used. Suppose \(n\ge 6\), \(n\bmod9\in\{0,1,2\}\), and \(n\bmod5\in\{0,1,2\}\); these make both named primes 3 and 5 present in \(\binom n3\). For either, write \(r=n\bmod p\) and \(t=v_p(n-r)\); the third-column valuation is \(t-1\) for \(p=3\) and \(t\) for \(p=5\). Choose the color having larger \(h\). The sum of the numbers of adjacent digit changes in bases 3 and 5 tends to infinity as \(n\to\infty\), by Stewart's two-base theorem, e.g. [Allen–Chow–Yu, Thm 1.13](https://doi.org/10.1007/s00029-022-00814-x); a change is either an opposite-extreme transition or touches an interior digit. Hence this color has \(h\to\infty\).

There exist constants \(c,C>0\), independent of the row and of the choice between the two colors, such that at most \(Ce^{-ch}\) of the legal columns have fewer than \(ch\) **extra powers** of that color above the exact third-column depth. Indeed the first \(t\) digits are \(r,0,\ldots,0\). The number \(b\) of these positions before the first outgoing borrow, counting all \(t\) if none occurs, satisfies \(\Pr(b\ge u)=(r+1)p^{-u}\) for \(1\le u\le t\). Once started the borrow persists until position \(t\). Of the higher digits let \(D\) be the number different from \(p-1\); \(h\le 3D+O(1)\) because the low part contributes \(O(1)\) complexity and opposite extreme transitions touch a nonmaximal digit. Among these \(D\) high positions the independent events \(x_i=p-1\) force an outgoing borrow with probability \(1/p\) each. Thus in the padded box \(S\ge t-b+\mathrm{Bin}(D,1/p)\) on the actual sample space. The probability that \(b>D/(4p)\) or that the binomial count is below \(D/(2p)\) is exponentially small in \(D\); conditioning on legality costs at most \(p\). The legal lower half with \(3<j\le n/2\) has the same conclusion up to an absolute multiplicative constant for large \(n\). For powers of two, Stewart with bases 2 and \(p\) gives \(h_p\to\infty\) for each of \(p=3,5\), so the two marginal Gaussian statements both hold; **no joint independence** follows. Neither a tail statement nor a limit law removes the exceptional individual columns.

## Scope, sources and replay

The weak/local limits, sharpness examples, conditional moment formulas and rational subsequential limits here are **paper proofs**, not fully formalized. [PascalRowLaw.lean](PascalRowLaw.lean) proves an exact integer bridge
\[
 V_p(HQ+r,AQ+v)=V_p(H,A)+V_p(Q+r,v)+[r<v]v_p(H-A)
\]
for \(Q=p^t,\;0\le r,v<Q,\;0\le A<H\), as well as the adjacent-block balance, digit-block splitting, exact forgetting, telescoping mean identity, and the centered binary-square identity. Six named axiom audits; [clean replay](verify/replay-jan02.py). [Independent Python verification](verify/pascal-row-gaussian.py) compares 1,350 exact conditioned moments, 300 complete rows of literal binomial coefficients, 14,025 block decompositions and 726 smoothing certificates. Numeric normal-approximation diagnostics are illustrations only.

Classical context: [Rowland's matrix enumeration](https://sites.hofstra.edu/wp-content/uploads/sites/84/2020/01/A_matrix_generalization_of_a_theorem_of_Fine.pdf) and Kummer underlie the finite model. [Spiegelhofer–Wallner](https://arxiv.org/abs/1710.10884) give a binary CDF result for almost all rows with a typical explicit normalization; our criterion is per row using its own variance and does not imply their exceptional-row rate. [Hosten–Janvresse–de la Rue](https://arxiv.org/abs/2111.05030) give a quantitative block-count CLT in all bases for sum-of-digits variation under a fixed shift and Haar sampling. The weak carry mechanism is closely related. We isolate the actual legal row, the local masses, spatial cutoff and the compact low-complexity cases, without claiming priority for general digital CLTs.