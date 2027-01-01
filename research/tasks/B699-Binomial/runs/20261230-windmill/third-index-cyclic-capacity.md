# Cyclic digit capacities: the full shadow, the sharp degree threshold, and the distribution of offsets

This refines the [integer-line growth spectrum](third-index-line-spectrum.md). Fix \(Q=3^r,\ r\ge1\). The exceptional slopes have a quasi-polynomial count on the \(3^m\)-column blocks. Which intercepts attain each possible degree? At what cost can a large ternary digit sum still yield a small degree?

## All cyclic cuts describe the shadow exactly

Sum the ternary digits of the intercept \(e\) according to their position modulo \(r\), giving nonnegative capacities \(B_0,\ldots,B_{r-1}\). Every independent choice \(0\le z_i\le B_i\) can be obtained by choosing subdigits of \(e\) in those positions. Reduce \(Z=\sum z_i3^i\) by \(\rho(0)=0,\ \rho(Z>0)=1+((Z-1)\bmod(Q-1))\). Call the set of outputs the **folded shadow**. This is exactly the set appearing in the preceding degree formula, since \(3^{i+r}\equiv3^i\bmod(Q-1)\), with zero mapped separately. For a vector \(v\), let \(W_u(v)=\sum_{i=0}^{r-1}3^i v_{u+i}\) (indices cyclic).

**Theorem.** A word \(y=(y_i)\in\{0,1,2\}^r\) belongs to the folded shadow if and only if
\[
                    W_u(y)\le W_u(B)\qquad(0\le u<r).
\]
Thus what initially looks like a union of many digit boxes is precisely the integer points specified by \(r\) rotated linear cuts, together with the coordinate bounds. In particular it is a down-set (no modular downward-order assumption is needed).

**Proof.** Put \(L=Q-1\). Attainability is equivalent to nonnegative integers \(z_i,c_i\) satisfying
\[
 0\le z_i\le B_i,\qquad z_i+c_i=y_i+3c_{i+1}.
\]
Indeed, for a positive target \(Y=W_0(y)\), a generating \(Z\) gives \(Z=Y+Lc_0\) with \(c_0\ge0\). Ordinary ternary addition of \(c_0\) to the unnormalized digit sums \(z_i\) has output digits \(y_i\) and final carry \(c_0\), by \(Z+c_0=Y+Qc_0\). Conversely such balances imply \(Z=Y+Lc_0\); if \(Y=0\), the all-zero choice already supplies it. Rotating the balances gives \(W_u(z)=W_u(y)+Lc_u\), proving necessity.

For sufficiency put \(g_u=W_u(B)-W_u(y)\ge0\) and \(w_u=\lfloor g_u/L\rfloor\). The exact rotation identity \(3g_{u+1}=g_u+L(B_u-y_u)\) gives \(3w_{u+1}\le w_u+B_u-y_u\). Start at the zero vector and iterate the monotone map \(F(c)_u=\max(0,y_u+3c_{u+1}-B_u)\). The iterates increase and remain bounded by \(w\), so stabilize to a fixed point \(c\). Set \(z_u=\min(B_u,y_u+3c_{u+1})\); the required balances follow. Notice that the cut theorem for **local balances** does not need the upper bound 2 on the target; this part works for arbitrary nonnegative targets. [Lean: cyclic cut / balance equivalence](PascalThreeAllCuts.lean) · [capacity lemmas](PascalThreeCapacity.lean). The numeric normalization-to-digits bridge above is a paper proof unless separately indicated.

## Stabilization, the exact degree, and every maximizing word

Repeatedly replace three units at site \(i\) by one at \(i+1\) whenever the capacity at \(i\) is **at least five**. This threshold matters: 3 at a single site cannot be treated as if it were only 1 at the next site. Each move preserves the full folded shadow, because
\([0,b]=[0,b-3]+\{0,3\}\) for \(b\ge5\); a group of three at the last site is a positive cyclic equivalent at the first site. No positive choice becomes zero in this replacement. Total mass decreases by 2 per move. The final stable vector \(C\in\{0,1,2,3,4\}^r\) is independent of order: take any stabilizing schedule of firing counts \(v\); before a legal schedule could first exceed \(v_i\) at site \(i\), its capacity there is at most the final stable capacity, because it has already fired that site \(v_i\) times and received at most the scheduled number of incoming tokens. So every legal schedule fires no more often than any completed one. Apply this in both directions.

The exact growth degree is now just
\[
                  D(B)=\sum_i\min(2,C_i).
\]
For a feasible digit word, put \(b_i=\min(2,C_i)\). If \(c_{i+1}=0\), then \(y_i\le b_i+c_i\). If \(c_{i+1}>0\), use \(z_i\le C_i\le b_i+2\) in the balance equation to get \(y_i+c_{i+1}\le b_i+c_i\). Sum cyclically. The clipped word \(y_i=b_i\) realizes equality. These upper-bound and attainability arguments are [formalized](PascalThreeCapacity.lean).

**All maximal-degree words.** Equality forces \(z_i=b_i+2c_{i+1}\) at every site. Thus a positive outgoing carry is exactly 1 and is allowed only at \(C_i=4\); the output is \(y_i=b_i+c_i-c_{i+1}\). A run of carries must terminate at a site with \(C_i\le1\). For each such site \(u\), let \(\ell_u\) be the length of its immediately preceding run of fours. Independently choose no transfer, or move one unit of the clipped output from any one of these \(\ell_u\) fours to the terminal site. The resulting words are distinct and exhaustive, so their number is \(\prod_{u:C_u\le1}(1+\ell_u)\). With no deficient site the only top word is all twos, even if all sites are fours and an alternative circulating carry describes the same word. This is about maximal *degree*, not all maximal elements in the digit partial order.

## A sharp extremal law and a second quasi-polynomial

For \(0\le d<2r\), write \(d=2k+c,\ c\in\{0,1\}\), and define \(F(d)=(2+c)3^k-2\). Then
\[
 D(B)=d\ \Longrightarrow\ \sum_i B_i\le F(d).
\]
The bound is sharp; for \(d>0\) equality holds **only** for a concentration of all \(F(d)\) units at one site. In particular \(s_3(e)\ge3^r-1\) guarantees full degree \(2r\), and this universal threshold cannot be lowered.

**Proof.** A stable configuration of deficient degree has a site of capacity at most 1. Partition the cycle into blocks, each consisting of \(k'\) consecutive sites of capacity at least 2 followed by one deficient site of capacity \(c'\in\{0,1\}\). In a reversed firing sequence every terminal deficient site always remains at most 1: it can lose an incoming reverse token but cannot start receiving the three reverse tokens, because that would require its current count to be at least 2. No forward transfer crossed its outgoing boundary. On each resulting block the weighted mass \(\sum_{j=0}^{k'}3^j B_{i+j}\) is unchanged by internal moves. Ordinary mass before stabilization is at most this weighted mass, which in the stable block is at most \(4\sum_{j<k'}3^j+c'3^{k'}=F(2k'+c')\). Sum over blocks; the degrees add. Since \(F(0)=0\) and \(F(s+1)-F(s)=3^{\lceil s/2\rceil}\), \(F\) is strictly superadditive on positive arguments. Equality therefore needs one positive-degree block, all its nonterminal stable sites equal to 4, and no original mass at any but its first (weight-one) site. For an achievable equality example concentrate \(F(d)\) at the first site. Its folded shadow contains exactly the consecutive representatives from 0 through \(F(d)\) (up to cyclic digit rotation), as \(F(d)<Q-1\). The smallest integer having digit sum \(d+1\) is \(F(d)+1\), by filling low-order digits with twos first, and some smaller integer has sum \(d\). The \(d=0\) case is just zero mass.

**Distribution of offsets.** Let \(A_d(m)=\#\{0\le e<3^m:D_Q(e)=d\}\), \(0\le d<2r\). This is itself an exact quasi-polynomial in \(m\), period dividing \(r\); its degree is not \(d\) but \(F(d)\). Write \(\ell_i=\lfloor(m+r-1-i)/r\rfloor\). The exact expression is the finite sum
\[
 A_d(m)=\sum_{\substack{\sum_iB_i\le F(d)\\D(B)=d}}\ \prod_{i<r}
      [X^{B_i}](1+X+X^2)^{\ell_i}.
\]
For fixed \(b\), the coefficient equals \(\sum_{v=0}^{\lfloor b/2\rfloor}\binom{\ell}{b-v}\binom{b-v}{v}\), a polynomial in \(\ell\) of degree \(b\) and leading coefficient \(1/b!\). There is no cancellation. For \(d>0\) the \(r\) concentrated extremizers therefore give
\[
 A_d(m) \sim \frac{r^{1-F(d)}}{F(d)!}\ m^{F(d)}.
\]
For \(d=0\), \(A_0(m)=1\). In particular almost every intercept (in natural cutoffs) has maximum degree; among \(3^m\) offsets, the exceptional count is asymptotic to \(r^{\,3-Q}m^{Q-2}/(Q-2)!\) for \(r\ge1\). For general cutoffs, sandwich between adjacent powers of three to conclude density one, not this exact asymptotic constant.

**Scope and checks.** The small-shift product and the finite mixture for *every* shift have independently compiled [Lean coordinate](PascalThreeTensor.lean) and [mixture](PascalThreeMixture.lean) proofs. The all-cuts local balance theorem and stable clipping bound have separate formal proofs. The complete firing classification, equality characterization, sharp mass law and distribution-of-offsets asymptotics here have written proofs and [direct independent enumeration](verify/cyclic-capacity.py), not a claim of full Lean verification. [Recorded output](verify/cyclic-capacity.txt). Neither this count nor its asymptotic gives a solution of Erdős #699; no assertion of publication priority.