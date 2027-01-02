# The smallest ternary trace in a typical Pascal row: two independent marks on Bernoulli runs

For a full row \(n\), let \(m(n)\) be the minimum cardinality of a realized complete ternary borrow trace. The [thin-class theorem](pascal-thin-traces.md) treats fixed small minima and explains why they obstruct a second color from mixing. Here we find the typical size, its *two* fluctuations and a transition in its moments. The statistic is the **smallest** class in each row, not the class of a random column and not the aggregated number of binomials with a given valuation.

## Statements

Let \(N_L\) be uniform in \(0,\ldots,3^L-1\), and write \(m(N_L)=2^{A_L}3^{B_L}\). Then
\[
 {1\over\sqrt L}\left(A_L-L/9,\ B_L-L/9\right)
 \ \Longrightarrow\ {\cal N}\left(0,{1\over27}
     \begin{pmatrix}2&-1\\-1&2\end{pmatrix}\right).
\]
In particular \(\log m(N_L)/\log(3^L)\) tends in probability to
\(\log(6)/(9\log 3)=0.1812144\ldots\), despite the exact existence of exceptionally small rows. The one-trit variance constant for the log is \(2[(\log2)^2+(\log3)^2-\log2\log3]/27\). Both the exponent and the Gaussian limit persist on a fixed residue class modulo any fixed integer coprime to 3, including rows divisible by four. This does not remove lattice restrictions on point probabilities.

For real \(s\), put \(\lambda(s)=(3+\sqrt{1+4(2^s+3^s)})/6\) and \(\rho(s)=3^{s-1}\). The moments have exact exponential scale
\[
 \mathbb E m(N_L)^s\asymp_s
 \begin{cases}
 \max(\lambda(s),\rho(s))^L,&\lambda(s)\ne\rho(s),\\
 (L+1)\lambda(s)^L,&\lambda(s)=\rho(s).
 \end{cases}
\]
There is one crossing, at \(s=1.2858233479\ldots\). Beyond it the rare, long strings of initial low trits 2 dominate the moment sum. The typical exponent is therefore not correctly estimated by high moments.

## Why a minimum over all columns has such a simple law

For a processed length-\(k\) ternary prefix \(r<3^k\), take the minimum digital rectangle volume among sum-words with true value \(r\) or \(r+3^k\). Call these \(C,D\), writing \(+\infty\) for an impossible carry. The exact fiber is the product of the coordinate widths \(1,2,3,2,1\) at raw sum symbols \(0,1,2,3,4\). On appending an observed trit \(0,1,2\) above the processed prefix the new \((C,D)\) is respectively
\[
 (C,\min(2C,3D)),\quad(\min(2C,D),\min(C,2D)),\quad(\min(3C,2D),D).
\]
This follows by conditioning on the preceding carry; it minimizes *within* all realized shapes. At the last digit \(C=m(n)\) because the terminal carry must vanish. From \((1,\infty)\), each initial 2 just multiplies \(C\) by 3. The first non-2 puts the pair in \(z(1,2)\) or \(z(2,1)\). Thereafter exactly four ratios suffice. In the table each entry is (new state, multiplier of \(z\)); omitted multipliers equal one:

|state and pair|0|1|2|
|---|---|---|---|
|\(O_+=(1,2)\)|\(O_+\)|\(O_-\)|\(I_-\)|
|\(O_-=(2,1)\)|\(I_+\)|\(O_+\)|\(O_-\)|
|\(I_+=(2,3)\)|\(O_+\times2\)|\(I_-\)|\(O_-\times3\)|
|\(I_-=(3,2)\)|\(O_+\times3\)|\(I_+\)|\(O_-\times2\)|

For three equally likely trits, the *next* coarse state is inner with probability \(1/3\) regardless of the current precise state. Consequently these coarse labels after entry are independent Bernoulli variables. A multiplier is earned **exactly** when an inner label is followed by an outer one. At each such exit, one trit gives 2 and the other gives 3. Conditional on the whole sequence of coarse labels, these rewards are independent fair choices: read the table sequentially, conditioning on the labels, with all future coarse-label probabilities independent of the detailed state. Thus conditional on \(b\) exits the number of 2 rewards is exactly \({\rm Binomial}(b,1/2)\). The exit count and the number of 2 rewards themselves are not unconditionally independent.

For each color of reward let its indicator at site \(j\) be \(X_j,Y_j\). Apart from the first site, each has mean \(1/9\). Their joint process is 1-dependent: it can be generated from independent Bernoulli site labels and independent fair edge marks. Two rewards cannot occur on consecutive edges. On the same edge the two different colors cannot coexist. These observations give the covariance matrix above by summing lags \(-1,0,1\). The bounded 1-dependent central limit theorem (or elementary independent blocks separated by one site) yields the joint Gaussian. One may use blocks of length \(o(\sqrt L)\) tending to infinity; the centered omitted variables have variance \(o(L)\). The initial run of 2s has a geometric tail. The final factor \(C/z\) is 1, 2, or 3, and changes at most one count. Coupling the missing initial sites with independent labels and marks costs \(O_{\mathbb P}(1)\).

For a fixed progression, expose the low \(L-b\) trits with \(b=\lceil2\log_3 L\rceil\). With an unrestricted uniform high word the prevalence of the progression given any prefix differs from its nominal value by at most \(3^{-b}\), since multiplication by \(3^{L-b}\) is invertible modulo the fixed modulus. Thus the law of the low word conditioned on the progression has vanishing total variation error. Except for the all-2 exceptional prefix, probability \(O(3^{-(L-b)})\), the last \(b=o(\sqrt L)\) steps change \(A_L,B_L\) by \(O(b)\). This yields the stated conditional limits, not a universal local limit theorem.

## Moment proof and the original sparse rows

For the scale \(z\) the two-state normalized weighted matrix is
\[
 T(s)={1\over3}\begin{pmatrix}2&1\\2^s+3^s&1\end{pmatrix}.
\]
Its largest eigenvalue is \(\lambda(s)\); positivity gives upper and lower constant multiples of \(\lambda(s)^j\) for the weighted mass after \(j\) further trits. The possible endpoint factors \(C/z\) stay between 1 and 3. Incorporating a low all-2 run of length \(r\) adds a factor \(3^{(s-1)r}\). The possibility of no entry at all has weight exactly \(\rho(s)^L\). Summing this geometric convolution gives the asserted formula, including the extra factor \(L+1\) at equality. Increasing \(s\) by \(t>0\) increases the post-entry exponential growth by at most \(3^{t/2}\): two rewarded exits cannot be consecutive, so the multiplier across \(j\) steps increases by at most \(3^{t\lceil j/2\rceil}\). Hence \(\rho(s)/\lambda(s)\) strictly increases, and its values at 1 and 2 straddle one.

The same low-word calculation gives a genuinely uniform **lower bound**, not a claimed typical exponent of the WHOLE dyadic row. For \(3\nmid u\) fixed, in any interval of \(H\) consecutive exponents, on a \(1-o(1)\) proportion of the actual rows \(n=4u2^h\), every complete trace has size at least \(H^{0.1812144\ldots-\epsilon}\) for every fixed \(\epsilon>0\) (the exact exponent is \(\log6/(9\log3)\)). Indeed take \(L=\lfloor\log_3 H\rfloor-\lceil2\log_3\log H\rceil\). Cycling modulo \(3^L\) gives total variation \(O(3^L/H)\) from a uniform unit prefix. The first trit is then 1 or 2 instead of all three, which alters only the entry distribution; the right tail of the initial run remains geometric. Every longer true class has size at least the smaller of the two low-prefix minima (interpreting infinity as impossible). After entry these minima differ by at most factor 2. This argument also gives the one-sided Gaussian bound
\[
 \limsup {1\over H}\#\{h:\log m(4u2^h)<\alpha\log H+x\sqrt{\log H}\}
 \le\Phi(x\sqrt{\log3}/\sigma),
\]
where \(\alpha=\log6/(9\log3)\) and \(\sigma^2\) is the one-trit log variance above. High digits can enlarge a class; the reverse inequality is **not** established.

**Evidence.** [PascalMinimumLaw.lean](PascalMinimumLaw.lean) ties true class cardinalities to realized digital shapes, proves the min recurrence after both carries are available, and verifies the four-state automaton on those true minima. The probability and moment limits are paper proofs. [Independent checks](verify/pascal-minimum-law.py) compared low-to-high marked distributions against a high-to-low minimum recurrence on 531,441 exact rows and 13 complete word lengths; 701 rows also had independent literal subtraction-trace enumeration. Previous studies such as [Barat–Grabner](https://doi.org/10.1112/S0024610701002630) and [Spiegelhofer–Wallner](https://arxiv.org/abs/1604.07089) investigate binomial valuation distributions: the random variable minimized over full position traces here is distinct. No priority claim or full Erdős indicator is asserted.