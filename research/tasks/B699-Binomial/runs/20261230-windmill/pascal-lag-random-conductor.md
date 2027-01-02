# A typical Pascal lag semigroup: two exact border laws

The [inverse theorem](pascal-lag-semigroups.md) allows every numerical
semigroup as the set \(Z(x)\) of zero-depth lags \(a\) of one positive
ternary or quinary row \(x\). Possibility is not typicality. Choose \(x\)
uniformly among the \(k\)-digit base-\(p\) integers, \(p=3,5\). The
leading digit is uniform on \(1,\ldots,p-1\); all others are independent
uniform on \(0,\ldots,p-1\). Unless specified this is **not** a random
dyadic exponent \(h\), nor a conditional distribution on candidate
rows of Erdős 699.

Write \(c(x)=\min\{c:[c,\infty)\cap\mathbb N\subset Z(x)\}\), with
\(c=0\) for the whole half-line. Let \(C_k=k-c(x)\), and write
\(B_k=\{d\in\{1,\ldots,k-1\}:k-d\in Z(x)\}\). The latter records
*all* nontrivial zero lags, by overlap length, not merely the consecutive
ones from the end.

| \(p\) | limiting mean deficit \(E C_k\) | limiting mean \(\#B_k\) | tail base for limiting \(C\) | tail base for limiting longest overlap |
|---|---:|---:|---:|---:|
| 3 | \(19/20\) | \(3/2\) | \(4/9\) | \(2/3\) |
| 5 | \(66721/73984\) | \(5/4\) | \(9/25\) | \(3/5\) |

In particular exactly half of all \(k\)-digit rows have conductor \(k\)
for \(k\ge2\) (last digit smaller than the leading digit). Although the
other half have smaller conductor, the deficit remains bounded in mean.
The tail bases concern exponentials in the overlap length, not in the
value of the row itself.

## A single random finite set encodes the limit

Let \(A_0,A_1,\ldots\) and \(D_0,D_1,\ldots\) be independent sequences
of uniform digits except for \(A_0\ne0\) as above. Put
\[
 B=\{d\ge1:\ A_i\le D_{d-1-i}\ \text{for all }0\le i<d\}.
\]
Then \(B_k\) converges in **total variation** to the almost surely
finite random set \(B\), with error \(O(q^{k/4})\) where
\(q=(p+1)/(2p)<1\). Indeed Lucas identifies the lag-\((k-d)\) test
with coordinatewise dominance of the prefix of length \(d\) by the
suffix of that length. Couple \(A,D\) to the leading and reverse
trailing halves, which are independent. All events for
\(d\le\lfloor k/2\rfloor\) hence agree simultaneously. For a larger
\(d<k\), the \(d\) comparison edges form chains (step \(k-d>0\));
they contain at least \(d/2\) vertex-disjoint comparisons. Their joint
success probability is at most \(q^{d/2}\), including the leading
comparison whose probability is \(1/2\le q\). A union bound controls
the probability of *any* long overlap. In the independent-ends model
\(\Pr(d\in B)=q^{d-1}/2\) exactly. This proves the total-variation
bound, the claimed mean \(p/(p-1)\) of the total number of proper
zero lags, and \(\Pr(\max B\ge m)=\Theta(q^m)\) by the one-term
lower bound and the geometric union upper bound. Use \(\max\varnothing=0\).
Uniform geometric tails imply convergence of every fixed positive
moment of \(\#B_k\) and of the longest proper overlap.
The classical equality-based word-correlation setting is treated by
Guibas and Odlyzko, [JCTA 30 (1981), 183–208](https://doi.org/10.1016/0097-3165(81)90005-4);
here coordinatewise inequality, not string equality, is essential.

## Short overlaps interact; their simultaneous survival is not a product

For \(1\le m\le k/2\), \(C_k\ge m\) iff \(1,\ldots,m\) all lie in \(B_k\).
In the independent-end coupling this is the triangular family
\(A_i\le D_j\) whenever \(i+j<m\). Conditional on the prefix, there
are exactly \(p-M_i\) choices for the matched suffix digit, where
\(M_i=\max(A_0,\ldots,A_i)\).
Let \(V_m(t)\) count admissible endpoint pairs with final maximum
\(t\), \(1\le t<p\). Then
\[
 V_1(t)=p-t,\qquad
 V_{m+1}(t)=(p-t)\bigl((t+1)V_m(t)+\sum_{u<t}V_m(u)\bigr),
 \qquad
 \Pr(C_k\ge m)=\frac{\sum_t V_m(t)}{(p-1)p^{2m-1}} .
\]
Thus the finite-\(k\) probabilities **equal** the limiting ones
already when \(k\ge2m\). The upper triangular (up to transposition)
transfer has diagonal \((t+1)(p-t)\); at odd \(p\ge3\) its unique
largest entry is \((p+1)^2/4\). The maximal component is fed at the
start and positively contributes to the total. The tail is asymptotic
to a positive constant times \(((p+1)^2/(4p^2))^m\).

For auditability put \(W(z)=\sum_{m\ge1}(\sum_t V_m(t))z^{m-1}\).
By triangular substitution it is respectively
\[
 W_3(z)=\frac4{1-4z}-\frac1{1-3z},\qquad
 W_5(z)=\frac{225}{4(1-9z)}-\frac{392}{9(1-8z)}
          -\frac8{3(1-8z)^2}-\frac1{36(1-5z)}.
\]
The mean deficit tends to \(W(1/p^2)/(p(p-1))\), giving the table.
The exceptional all-zero-lag profile has \(C_k=k\), not \(k-1\);
it is included in the finite convention and does not affect the limit.
The contribution of \(m>k/2\) to the mean is bounded by
\(k\Pr(C_k\ge\lfloor k/2\rfloor)\), which vanishes exponentially.

[Verifier](verify/pascal-random-lag-conductor.py): exhaustive counts
on 137,172 distinct positive words; 1,924 comparisons to ordinary
integer binomials; closed formulas checked against integer transfer
for \(0\le m<50\). These are finite cross-checks of paper proofs;
the [Lean bridge from the actual binomial to words](LagSemigroup.lean)
does not certify the probability limits.
