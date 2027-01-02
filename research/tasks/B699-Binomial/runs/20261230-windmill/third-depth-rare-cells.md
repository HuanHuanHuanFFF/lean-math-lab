# Rare cells in Pascal's triangle that lose the depth of column three

**Question.** A fixed modulus already divides almost all entries of
large Pascal triangles (Singmaster and subsequent work). What if the
reference power is not fixed at all, but is taken from the *same* row?
Fix \(p=3\) or \(5\); put \(d=1\) or 0 respectively. For
\(3\le n<p^m,\ 0\le j\le n,\ n=r\bmod p,\ r=0,1,2\), let
\[
 t=v_p(n-r),\quad x=v_p {n\choose3}=t-d,\quad
 L=\max(0,x-v_p {n\choose j}).
\]
Only \(n\ne r\) occurs. We give an exact law in the full triangle and a
quantitative average result for arithmetic progressions of rows and
adaptively placed column windows. Neither establishes every legal column.

## An exact depth shift, a growth constant and two limit laws

Choose a cell uniformly among the indicated triangular cells with
\(L\ge1\), at fixed \(p,r\). Then:

* For every integer \(\ell\ge1\), the number of cells with \(L\ge\ell\)
  at size \(m\) is exactly the first-tail count at size \(m-\ell+1\)
  (zero for a negative size). The joint count at depth \(t\) translates
  by the same shift in \(t\).
* The count grows as a positive constant times \(\rho_p^m\), where
  \(\rho_p\) is the largest root of
  \[
  X^3-aX^2-aX+p^3,\qquad a=p(p+1)/2.
  \]
  The proportion of all cells in that residue class losing depth
  decays as \(\Theta(p^{-\eta_p m})\), with
  \(\eta_p=2-\log_p\rho_p\).
* Conditionally on losing any depth, \(L\) tends to a geometric variable
  on \(1,2,\ldots\) with tail \(\rho_p^{1-\ell}\). The row depth
  \(t\), normally of bounded mean for a uniformly sampled cell,
  instead grows linearly in \(m\) here. After centering by \(\mu_p m\)
  and scaling by \(\sigma_p\sqrt m\), it tends to a standard normal
  **independent** of that limiting geometric variable.

| \(p\) | \(\rho_p\) | \(\eta_p\) | \(\mu_p\) | \(\sigma_p^2\) |
|---|---:|---:|---:|---:|
| 3 | 6.27015032 | .32898253 | .04615165 | .04978819 |
| 5 | 15.44719549 | .29914068 | .02909433 | .02847192 |

The Gaussian and geometric limits also hold in the legal lower half
\(4\le j\le n/2\): reflection gives identical pairs except for at most
a constant times \(p^m\) deleted or fixed columns across the triangle,
which is negligible compared with \(\rho_p^m\gg p^m\). The exact shift
itself is stated on the full triangle, not across the trimmed endpoints.

**An explicit bijection.** Insert a zero digit just above the units digit
in both \(n\) and \(j\) in base \(p\): send \(w\) to
\(p(w-(w\bmod p))+(w\bmod p)\). A positive-loss cell has \(j\bmod p\le r\),
since otherwise it already has \(t\) low borrows. Thus the inserted zero
causes no borrow, all previous ones are preserved and the reference
depth grows by one. Conversely a cell in the enlarged triangle whose
loss is at least two has \(j\bmod p^2\le r\): a first or second digit
exceeding that threshold would produce at least \(t-1\) borrows,
precluding loss two. Its row satisfies \(t\ge2\), so it has the same
zero slot. Delete those slots to obtain the unique preimage. Inverse
deletion leaves \(n\ge3\), since the shorter coefficient has genuine
positive reference depth. Iterate this bijection.

### Bivariate counting proof

Put \(b=p(p-1)/2\), \(h=(p-1)(p-2)/2\) and \(D=d+\ell\).
Let \(N_m(y)=\sum_{n,j:L\ge\ell} y^t\), for one prescribed residue \(r\).
Writing \(Q(z,y)=1-az-ayz^2+p^3yz^3\), define
\[
 A(z,y)=\frac{z\,b(1-pyz^2)}{Q(z,y)},\qquad
 B(z,y)=\frac{z\,[a-1+(bh-a(a-1))yz^2]}{Q(z,y)} .
\]
The full series, including its initial zeros, is
\[
 \boxed{\quad \sum_{m\ge0}N_m(y)z^m
 =(r+1)\frac{(yz)^D}{1-yz}
  \left[\frac{(p-1)yz}{1-pyz}A(z,y)+B(z,y)\right].\quad}       \tag{1}
\]
To see it, write \(n=p^tq+r,\ p\nmid q,\ 1\le q<p^{m-t}\).
From the [finite third-column formula](third-depth-retention.md),
the contribution at fixed \(q,t\), divided by \(r+1\), is
\[
 \sum_{k<q}(p^{t-D-v_p{q-1\choose k}}-1)_+
 +\#\{k\le q:v_p{q\choose k}\le t-D\}.
\]
Sum \((yz)^t\) over \(t\) first. For a depth \(e\) the two sums give
\((yz)^{D+e}((1-pyz)^{-1}-(1-yz)^{-1})\) and
\((yz)^{D+e}/(1-yz)\), respectively. The remaining upper digits are
unrestricted, padded to length \(m-t\); count the digit pairs for the
two outgoing-borrow states, tagging every borrow by \(w=yz\).
Their one-digit matrix (columns = incoming states) is
\(\left(\begin{smallmatrix}a&b\\wb&wa\end{smallmatrix}\right)\).
Initial vectors are \((b,wb)\) for \(q-1\) and \((a-1,wh)\) for \(q\):
their low row digits range through \(0,\dots,p-2\) and \(1,\dots,p-1\).
The legal upper column has no final borrow. Summing all positive digit
lengths is the first coordinate of \(z(I-zM)^{-1}\) times the appropriate
initial vector, exactly \(A\) and \(B\). This proves (1) independently
of the explicit bijection.

At \(y=1\), the cubic has one root in \((-p,0)\), one in \((0,p)\),
and the third in \((a,p^2)\), by evaluating at \(-p,0,p,a,p^2\).
The positive pole \(1/\rho_p\) is genuine (positive initial vectors,
strictly positive transfer matrix at that pole). All other reciprocal
poles have absolute value at most \(p\). Thus the leading term in size
\(m\) has error \(O(p^m)\), and the shift in (1) gives the geometric
tail without an independence assumption.

For \(y\) in a complex neighborhood of 1 the dominant root
\(\rho(y)\) remains simple and separated and its residue is analytic and
nonzero. Partial fractions give
\(N_m(y)=c(y)\rho(y)^m(1+O(\theta^m))\) uniformly on a smaller
neighborhood with \(0<\theta<1\). From \(Q(1/\rho(y),y)=0\),
\[
 y=\frac{\rho(y)^2(\rho(y)-a)}{a\rho(y)-p^3}.
\]
Let \(\rho=\rho(1)\), \(v=\rho b^2/((\rho-a)(a\rho-p^3))>0\).
The first two derivatives of \(\log\rho(e^u)\) at \(u=0\) are
\[
 \mu=\frac1{2+v},\qquad
 \sigma^2=\frac{v}{(2+v)^3}
 \left(\frac{\rho}{\rho-a}+\frac{a\rho}{a\rho-p^3}-1\right)>0 .
\]
Substitution \(u=is/(\sigma\sqrt m)\) and Taylor expansion gives the
Gaussian characteristic function after centering. For each fixed
\(\ell\), (1) shifts both \(m\) and \(t\) by \(\ell-1\); this bounded
shift does not alter the Gaussian limit. Multiplying by the limiting
tail mass \(\rho^{1-\ell}\) proves the claimed joint independence.

## Uniform transfer to progressions and moving column windows

Select a row uniformly from \(N\) consecutive members of *any* positive
arithmetic progression of step coprime to \(p\), all rows \(n\ge3\).
Given \(n\), choose \(j\) uniformly from an arbitrary row-dependent
interval of at least \(J\) consecutive legal full-row columns. Then
\[
 \Pr\!\left[v_p{n\choose j}<v_p{n\choose3}\right]
     =O_p\!\left(\min(N,J)^{-\eta_p}\right).                   \tag{2}
\]
There is no assumption that progressions start near zero or that window
positions are independent of the row. This is an upper estimate, not
a sharpness assertion for every sparse progression. The exponent **cannot be improved uniformly** under the stated assumptions: take \(P=p^m\) consecutive rows \(n=2P+u,\ 0\le u<P\), all with the same legal lower-half window \(4\le j<P\). For every original bad cell \((u,j)\) in the smaller triangle with \(u>r\) and \(j\ge4\), the low digits and the reference depth are unchanged and no borrow reaches the new top digit. This retains \(\gg\rho_p^m\) bad cells among \(\asymp P^2\) equally weighted choices after dropping \(O(P)\) endpoints. This example has unit row step, so it does not imply sharpness on the odd-part cube specifically.

Take \(P=p^m\) the largest power not exceeding \(\min(N,J)\).
Each row residue has probability at most \(2/P\); each column residue
conditionally on the row also has probability at most \(2/P\). Hence
each low digit pair has mass at most \(4/P^2\). The exceptional low rows
\(n\bmod P\in\{0,1,2\}\) have total probability at most \(6/P\).
For every other low pair with positive reference depth, place it in the
ordinary triangular cell \(n'=P+(n\bmod P),\ j'=j\bmod P\).
The reference depth at \(n'\) equals that at \(n\), and the column
depth at \(n'\) counts just the borrows in the lower \(m\) positions,
since its single top row digit absorbs any incoming borrow. These
borrows also occur at the original cell, so original failure implies
failure of the padded cell. There are \(O_p(\rho_p^{m+1})\) such low
pairs by (1). The exceptional \(O(1/P)\) term is smaller, which proves
(2). For \(P\le p\) absorb the finitely many sizes in the implied constant.

**Connection to the public odd-part envelope.** At a fixed binary
exponent \(h\), write \(n=2^h u\) with \(u\) running through all positive
odd integers satisfying \(3u^3<2^h\). Their number \(N\) grows as a
constant times \(2^{h/3}\). The row step \(2^{h+1}\) is coprime to
both named colors. The legal lower-half intervals each have length
at least \(N\) for sufficiently large \(h\). Consequently the probability that **at least one** of the two entire
reference depths is lost is \(O(N^{-\eta_3}+N^{-\eta_5})\); both
entire depths survive simultaneously outside that event. Conditional
on genuine activation of both reference colors, the same power saving
holds (their row residues occupy a fixed positive fraction). Across all rows, the unconditional fraction of sampled cells yielding
a *genuine* retained 3 or 5 depth (so that this reference color is
active, rather than trivially of depth zero) is
\(11/15+O(N^{-\min\eta_p})\): the active rows occupy \(11/15+O(1/N)\)
by the two elementary residue tests, and (2) costs at most the stated
error. No conclusion that **every** column succeeds, that each individual
row meets this rate, or that any full original index is settled.

**Verification and scope.** [Python integer cross-check](verify/third-depth-rare-cells.py)
covers the triangle of side \(3^7\) and \(5^5\) (2,392,578 and 4,884,375
cells represented). It counts directly in the active rows by the
successive-column binomial identity, cross-checks against ordinary integer
binomials through row 99 and tests (1) on enough integer arguments
\(y\) to identify every finite coefficient polynomial exactly. There
are 1,884 comparisons. These limit laws and the formula are presently
paper proofs, not a full Lean proof. For established carry/valuation
enumerators see [Rowland, *The number of nonzero binomial coefficients
modulo a prime power*](https://arxiv.org/abs/1001.1783). We do not
claim this literature check establishes original priority.

## Reuse on original indices four and five, including the boundary \(p=i\)

With the same **prescribed** color 5, replace the reference column \(3\)
by \(i=4\) or \(5\). For \(n=5N+r\), the fourth column has depth
\(1+v_5(N)\) on \(r<4\), zero on \(r=4\). The fifth column has depth
\(v_5(N)\), for every \(r=0,\dots,4\); here \(p=i\) is an admissible
witness exactly as in the original statement. Only rows \(n\ge i\)
are included, so an active row has \(N>0\). On the specified residues
the same definitions and proofs apply, with \(d=0\) for column four,
\(d=1\) for column five, and the *unchanged* quinary cubic and normal
and geometric limit parameters. Thus (1) with these substitutions is
an exact identity, not just a rate analogy. For residue 4 with reference
4 the loss count is simply zero.

In the progression-window model (2) with \(J,N\to\infty\), the fractions
of sampled cells where **both** the specified original coefficient
and the column retain a genuine complete 5-depth are respectively
\(4/5+O(\min(N,J)^{-\eta_5})\) and \(1/5+O(\min(N,J)^{-\eta_5})\);
the latter activation is \(n\bmod25<5\). These are statements about this
one fixed color, not about what happens on the remaining cells, and do
not establish a new completely solved index. For either index one may
restrict to legal \(j>i,\ j\le n/2\) whenever the window remains long.

[Lean module](ThirdRareDigits.lean) proves the two genuine binomial
valuation identities for deleting a low digit without/with an outgoing
borrow, invariance when inserting a borrow-free zero, and the reference
depth formulas for a short column and the boundary column \(i=p\).
Five declarations were kernel-replayed using only the standard axioms.
The bivariate enumerator and limit theorems remain paper proofs. The
independent verifier additionally checks 900 coefficient identities for
the fourth and fifth columns through \(5^4\).