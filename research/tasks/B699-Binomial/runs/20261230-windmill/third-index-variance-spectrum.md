# Where the fixed-3 variance can lie on an unshifted Pascal ray

Let \(k\) be uniform on \(0\le k<3^m\), let \(u,v\) be fixed positive integers, and set \(X=v_3 { (u+v)k\choose uk}\). This note concerns only the specified prime 3.

**External input and contribution.** The joint CLT and explicit GCD covariance are Theorem 1, equation (2.4), of [Drmota–Krattenthaler, arXiv:1803.02178v2](https://arxiv.org/pdf/1803.02178). They are **not** our discoveries. The deductions below classify the sharp endpoints, an isolated gap and the full set of accumulation points for the resulting family of binomial rays. We do not assert literature priority.

Divide \(u,v\) by their common gcd to obtain \(U,V\); put \(W=U+V\). Write \(A,B,C\) for the positive factors remaining in \(U,V,W\) after removing their respective powers of 3. They are pairwise coprime. Put
\[
 \lambda(U,V)=\tfrac12+\frac{C-A-B}{3ABC}.
\]
Then \(\mathrm{Var}(X)/m\longrightarrow\lambda(U,V)\), and \((X-m/2)/\sqrt{m\lambda(U,V)}\) is asymptotically standard normal. Indeed, twice \(X\) is the sum of the two ternary digit sums of the summands minus that of the row. Multiplying an argument by a power of 3 does not change its digit sum. By the cited theorem a pair of unit steps \(a,b\) gives limiting covariance per digit \(\frac23\gcd(a,b)^2/(ab)\). Any shared unit factor cancels in this ratio. Hence the variance coefficient is \((3+2/(AB)-2/(AC)-2/(BC))/6\) as above; repeated steps can also be combined before applying the CLT. A fixed nonnegative translation of either summand leaves the CLT and limiting variance unchanged: adding the fixed integer changes only boundedly many low digits plus a possible carry through a run of 2s. After stripping the fixed power of 3 the unit progression is uniform modulo each \(3^i\) up to \(3^m\); beyond the \(m\)-th digit there are \(O_{u,v,s,t}(1)\) further digits. The difference in digit sums thus has bounded second moment. This argument does **not** justify shifts that vary arbitrarily with \(m\).

### The sharp endpoints and outer rays

At most one of \(U,V,W\) is divisible by 3. If none is, then \(\lambda=1/2\). Otherwise put \(Q=3^r\), \(r\ge1\), for its exact power of 3.
- Slow **row** \(W=QC\): \(\lambda=\frac12-\frac{Q-1}{3UV}\).
- Slow **summand** \(U=QA\), with ordinary summand \(b=V\): \(\lambda=\frac12+\frac{Q-1}{3b(QA+b)}\), or the symmetric case.

In particular \(1/6\le\lambda<5/6\). The minimum occurs exactly on reduced unordered steps \(\{1,Q-1\}\), i.e. one summand divides the row with quotient a power of three. Indeed \(UV\ge U+V-1=QC-1\ge Q-1\); equality requires both inequalities to be equalities. The supremum is not attained: on \(\{1,Q\}\) the coefficients tend upward to \(5/6\).

**The minimum is isolated.** The next smallest coefficient is exactly \(13/42\), only on reduced slopes \(\{2,7\}\). In the negative case sort \(U\le V\). If \(C\ge2\), \(UV\ge2Q-1\), giving coefficient \(>1/3\). In the remaining case \(C=1,U\ge2\), one has \(Q\ge9\) and \(UV\ge2(Q-2)\). Thus \(7(Q-1)\le4UV\), with equality only for \(Q=9,\{U,V\}=\{2,7\}\). More generally \(\lambda<1/3\) iff \(C=1\) and the smaller of \(U,V\) is 1 or 2: for both at least 3 we have \(UV\ge2(Q-1)\) (if \(U\ge3\) and \(Q\ge9\), then \(V\ge 5\)). The value \(1/3\) is not attained: \(U=1,2\) give strict inequality, \(U\ge3,\ V\ge5\) give \(UV>2(Q-1)\) by \((U-2)(V-2)>2\). In the positive case \(\lambda\ge2/3\) iff \(A=b=1\) (otherwise \(b(QA+b)>2(Q-1)\)), with equality only for \(Q=3\).

### Accumulation points of the spectrum

Take limits of **distinct values**, not just distinct rays that may have identical values. The full derived set of the fixed-shift spectrum is
\[
 \{1/2\}\;\cup\;\{1/2+1/(3h):h\ge1,\ 3\nmid h\}\;
 \cup\;\{1/2-1/(3h):h\ge2,\ 3\nmid h\}.
\]
In particular the second derived set is \(\{1/2\}\) and the third is empty.

Proof: on the positive side a sequence bounded away from \(1/2\) has \(Ab\) bounded, so on a subsequence \(A,b\) are fixed and \(Q\to\infty\). Its limit is \(1/2+1/(3Ab)\). Every admissible \(h\) occurs nontrivially on \(A=1,b=h\). On the negative side, with \(U\le V\), \(V\ge QC/2\), so \(UC\) is bounded when separated from \(1/2\). The analogous limit is \(1/2-1/(3UC)\). The case \(UC=1\) gives identical minima, not an accumulation. Every remaining \(h\) occurs by \(U=1,C=h\), \(V=Qh-1\). The limits themselves approach \(1/2\). No further accumulation is possible.

The elementary endpoint inequalities and equality tests are [Lean-checked](PascalThreeSpectrumEdges.lean). The external covariance theorem, probabilistic application and derived-set argument are paper proofs. [Further translated-ray analysis](third-index-translation-phases.md) explains why the isolated gap above disappears once the intercept is allowed to change with the resolution.
