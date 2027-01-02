# Optimal spatial information in a digit carry count: a uniform additive error

This settles the **bounded-remainder question** left in the [ternary Takagi note](third-index-spatial-takagi.md). It concerns an independent, unshifted finite digit statistic, **not** the complete valuation under arbitrary shifts and not a new solved index of Erdős #699. The statements below are paper proofs, not claims of Lean verification or literature priority. For ternary connection to the original Pascal slice see the [existing moment and boundary analysis](third-index-rare-variance.md).

## Statement, including the base dependence

Let \(s\ge2\) be an integer radix. Choose an \(m\)-digit word uniformly, including leading zeros. Let \(C_m(k)\) be the number of outgoing carries when doubling \(k\) in its lowest \(m\) digits with initial carry zero. For \(1\le K\le s^m\), let \(B_m(K)\) be the greatest variance of the conditional mean of \(C_m\) given the bin of \(k\), over all partitions into at most \(K\) consecutive intervals. Set
\[
v_s=\begin{cases}1/4&s\ {\rm even},\\ (s+1)/(4(s-1))&s\ {\rm odd}.\end{cases}
\]
Then **uniformly in all three parameters**
\[
 v_s\log_s K-9/8\ \le\ B_m(K)\ \le\ v_s\log_s K+11/4.
\]
In particular even an adaptively selected set of cuts cannot beat aligned equal blocks by an unbounded additive amount. The additive constants are not asserted optimal. For \(s=3\) this removes the previous \(O(\log(1+\log K))\) remainder. Via the fixed-\(K\) limit in the preceding note this also bounds the optimal \(K\)-segment ternary Takagi secant energy divided by four within constant distance of \(\frac12\log_3 K\).

## Moment and concatenation facts

Put \(\rho=0\) for even \(s\), \(1/s\) for odd \(s\). A digit below the middle forces the next carry to zero, one above forces it to one; exactly the middle digit of an odd radix preserves the incoming carry. Thus the mean of the \(j\)-th outgoing bit is \(p_j=(1-\rho^j)/2\) for \(j\ge1\), \(p_0=0\); its covariance with bit \(j+t\) is \(p_j(1-p_j)\rho^t\). Summing covariances gives \(V_b=\operatorname{Var} C_b\le b v_s\), since \(v_s=(1+\rho)/(4(1-\rho))\). The deficit relative to stationary infinite covariance sums is at most
\[
 v_s\sum_{j\ge1}\rho^{2j}+\tfrac12\sum_{h\ge1}h\rho^h
 \le \tfrac12/8+\tfrac12(3/4)=7/16 .
\]

Write \(m=a+b,\ k=s^a q+\ell\), and let \(Y\) be the last low carry (zero if \(a=0\)). The upper word reads that bit. Changing its entry from zero to one changes its carry count by \(R(q)\), the length of its initial run of middle digits from the least significant end (zero for even \(s\)). Hence
\[
 C_m=C_a(\ell)+C_b(q)+Y R(q).
\]
The complementary upper word \(q'=s^b-1-q\) has \(R(q')=R(q)\) and \(C_b(q')+C_b(q)+R(q)=b\): the two complementary words with complementary entry states have complementary outgoing bits at every position. Thus \(C_b+R/2-b/2\) is odd and \(R\) is even under the uniform reflection. With \(Q=s^b\), the exact variance after observing \(q\) is
\[
 V_{\rm align}=V_b-p_a(1-p_a)\operatorname{Var} R .
\]
For odd \(s\), \(R\) is a geometric run with tail \(\rho^j\) truncated at \(b\); its second moment is at most \(\rho(1+\rho)/(1-\rho)^2\le1\), and its variance at most \(\rho/(1-\rho)^2\le3/4\) by the independent-copy variance formula and the Lipschitz truncation. Taking \(b=\lfloor\log_s K\rfloor\) proves the lower bound since \(v_s\le1/2\).

## An interval at any hidden resolution has bounded energy

On a low word of length \(a\), for an interval \(I\) of normalized mass \(h>0\), define
\(D(I)=\mathbb E[(C_a-\mathbb EC_a){\bf1}_I]\).
The bit at level \(j\) records whether the residue mod \(s^j\) is at least \(\lceil s^j/2\rceil\). Its centered partial sums form a periodic tent: their full range, after normalization by \(s^a\), is \(s^{j-a}p_j(1-p_j)\le s^{j-a}/4\). The partial sum across an arbitrary interval, including one crossing a period boundary, is a difference of two values of that tent. It is also bounded by \(h\). Using \(\min(x,y)\le\sqrt{xy}\) and summing a geometric progression gives
\[
 |D(I)|\le{\sqrt h\over 2(1-s^{-1/2})},\qquad
 {D(I)^2\over h}\le A_s={1\over4(1-s^{-1/2})^2}.
\]
Here \(A_s<3\) always and \(A_s<3/2\) for \(s\ge3\).

## Why refinement removes the logarithmic loss

Refine *any* proposed partition at the boundaries of **all** aligned \(Q\) blocks. This only increases its explained variance. The aligned part already contributes at most \(v_s b\); by orthogonality of nested conditional expectations it suffices to bound the additional variance *within* the aligned blocks. No square-root-sized cross term with the aligned part is necessary.

At most \(K-1\) cuts lie strictly inside blocks. A block with \(u>0\) such cuts contains \(u+1\le 2u\) refined pieces; an unsplit block explains no further variance. For the centered low count, the squared norm gained within blocks is consequently at most \(2A_s(K-1)/Q\), by the single-interval estimate, averaging over equiprobable blocks. For the entry term \((Y-p_a)R(q)\), contraction gives squared norm at most \(p_a(1-p_a)\mathbb E R^2\le1/4\) for odd radix and zero for even. The constant upper count makes no contribution within a block. Thus, without any independence assertion about these two residuals,
\[
 B_m(K)\le b v_s+
 \left(\sqrt{2A_s(K-1)/s^b}+\tfrac12{\bf1}_{s\ {\rm odd}}\right)^2.
\]
Choose \(b=\lceil\log_s K\rceil+2\). If \(b>m\) just use \(B_m(K)\le V_m\le v_s m\). Otherwise \(Q\ge s^2K\). For odd radix the square is at most \((\sqrt{1/3}+1/2)^2<5/4\) and rounding/oversampling costs at most \(3/2\). For even radix the square is at most \(6/4\) and rounding costs at most \(3/4\). This proves the upper bound.

## Evidence and limitations

[Standard-library-only Python checker](verify/spatial-bounded-remainder.py): `python3 verify/spatial-bounded-remainder.py`. It cross-checks carry iteration against periodic thresholds, all aligned conditioning identities, and exact rational dynamic programming over *all* bin counts on selected small even/odd/composite grids. Exhaustive small-grid agreement is not used to infer the theorem. The earlier Lean concatenation identities are ternary only; the full uniform theorem above is not a Lean theorem. The mathematical relation to classical Takagi–van der Waerden functions is inherited; we do not ascribe novelty to the function or to digital carry identities. The new step relative to this repository's earlier estimate is joint refinement at deterministic coarse boundaries before bounding residual energy. Sharp additive constants, the optimal three-bin configuration, and existence of a limiting second-order profile remain separate questions.
