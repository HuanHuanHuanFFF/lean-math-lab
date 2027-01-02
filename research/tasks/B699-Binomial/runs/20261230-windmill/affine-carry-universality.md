# Affine correlations invisible to the Pascal carry chain

Take a fixed odd prime \(p\), and two affine summands \(Aq+u,Cq+v\)
driven by the **same** base-\(p\) variable \(q\).
If \(p\nmid AC(A+C)\), their complete sequence of low carry bits has
**exactly the same joint distribution** as adding two independent
uniform digit strings. The intercepts are arbitrary fixed integers;
only their low digits matter. Independence of the summands themselves
would be false.

This gives sharp, universal exponents for the *actual* moving-depth
windows in the original binomial rows \(2^h\), for every rational
slope \(A/B\) satisfying \(p\nmid AB(B-A)\); it is not restricted to
reciprocals. In particular at the *same physical interior slope*
\(1/8\), the exceptional frequency for **simultaneously** keeping
both full reference depths (3 and 5 at \(i=3\)) has exponent
\(0.258802889\ldots\) on \(h=1\bmod60\); no assumption about joint
Benford behavior is used. This is a frequency, not universal coverage.

## The finite exact law

Write \(H=(p+1)/2,\ L=(p-1)/2\).
For uniformly random \(q\bmod p^k\), given the entire sequence of
previous digits of \(q\), the next carry changes state \(0\leftrightarrow1\)
with probability \(L/p\), otherwise staying put with probability \(H/p\).
Start at 0. Every specified carry trace of length \(k\), with \(c\)
changes including the transition from the initial state, occurs exactly
\(H^{k-c}L^c\) times among the \(p^k\) residues. By CRT these whole
low traces for \(p=3\) and \(5\) are independent on a complete joint
period of the *same* \(q\), when the unit conditions hold for both.
This CRT assertion is not used for the dyadic-exponent conclusion.

Indeed, at any place the fresh digit \(z\) runs through the residues.
The two input digits \(x=(Az+u')\bmod p,\ y=(Cz+v')\bmod p\) are
both permutations, and so is their sum plus the fixed incoming carry
\(c_0\) modulo \(p\). Sum
\[
 x+y+c_0=((x+y+c_0)\bmod p)+p\,\mathbf1_{x+y+c_0\ge p}
\]
over \(z\). The three residue sums are identical, giving
\(L+c_0\) outgoing carries. This works for the remainders \(u',v'\)
at **every** history. Conversely if a coefficient vanishes mod \(p\),
take its intercept zero: there is no first carry from initial zero
at that step. If just the sum coefficient vanishes, choose intercepts
summing to \(p-1\); then the two digits always sum to \(p-1\).
Thus the condition is necessary for the universal two-summand
law for *all intercepts*. The independent-addend carry chain is
classical (Holte; [Diaconis–Fulman](https://arxiv.org/abs/0806.3583));
the same-input affine identification is the point of this calculation.
We have not established priority for it.

## Ending the computation without accidentally charging the high digits

Write \(A,C>0\) coprime and both units mod \(p\). The following
integer fact handles sharp *fixed* depths, where even a constant
number of unpaid extra carries would matter.

**Disjoint-place completion.** For every integer \(t\) there exist
nonnegative \(U,V\) with \(AV-CU=t\) and with disjoint nonzero
base-\(p\) positions in \(U,V\). A zero carry-free homogeneous
relation is not assumed nontrivial. The proof even works for any
base coprime to \(AC\).

Swap \(A,C\) and negate \(t\) if necessary so \(A\le C\).
Using a sufficiently long block \(F=p^l\equiv1\bmod A\), spend digits
only on \(V\), choosing \(0\le V_0<F\) with
\(t'=(t-A V_0)/F\) integral. When \(t>-A\), necessarily
\(-A<t'\le0\) for \(F\) large, and \(t'=t\bmod A\) as a congruence.
Dually a block with \(F=1\bmod C\) spent only on \(U\) takes any
\(t<C\) to the representative in \([0,C)\) congruent to it mod \(C\).
If initially \(t\le-A\), apply the latter move first. From a negative
representative \(t\in(-A,0)\), going positive then negative adds \(C\)
to its residue mod \(A\); the intermediate value is exactly \(t+C\).
Because \((A,C)=1\), the cycle hits zero. Concatenating these blocks
yields the stated finite disjoint-place representation.

If also \(p\nmid A+C\), there is a **positive** homogeneous pair
\(U=Aq_*,V=Cq_*\) with no carries on addition. Of the \(H\ge2\)
choices of a first digit of \(q\) causing no carry, at least one
is nonzero. Its \(U,V\) digits have \(AV-CU=0\bmod p\).
Complete the remaining signed quotient with disjoint places as above.
The resulting positive integers obey the equality exactly, hence
come from the same positive \(q_*\). Appending a shifted copy of
this homogeneous pair can make any disjoint-place solution arbitrarily
large without introducing carries between blocks (the homogeneous
block is carry-free, though its two supports need not be disjoint).

## The two exponents on an affine slice

Set \(B=A+C\). On \(p^{k-1}\le x<p^k\) let
\(R(x,d)=v_p {x\choose \lfloor A x/B\rfloor+d}\) for a fixed
integer shift \(d\); endpoints eventually pose no issue.
For each fixed \(S\ge1\), and each \(0<t<1\),
\[
\begin{split}
 \#\{x:R(x,d)<S\}&\asymp_{p,A,C,d,S} k^{S-1} H^k,\\
 \sum_x t^{R(x,d)}&\asymp_{p,A,C,d,t} \lambda(t)^k,\\
 \lambda(t)&=\tfrac12\{H(1+t)+
        \sqrt{H^2(1-t)^2+4L^2t}\}.
\end{split}
\]
The constants need not be equal on different slices. These expressions
are for the **full** coefficient, not just a truncated carry count.

Write \(x=Bq+r,\ 0\le r<B\); the summands are
\(Aq+u,Cq+v\), with \(u=\lfloor Ar/B\rfloor+d,\ v=r-u\).
Past \(k+O(1)\) positions there can be no further carries.
At each full low block the weight transfer is
\(\left(\begin{smallmatrix}H&Lt\\ L&Ht\end{smallmatrix}\right)\);
its positive Perron root is the displayed \(\lambda(t)\).
For upper count bounds extend the \(q\) range to a complete
base-\(p\) block: any \(m<S\) carries have at most
\({k+O(1)\choose m}\) position choices and weight at most
\(H^{k+O(1)}\) per trace. For the weighted upper bound use the
positive transfer; for its lower bound choose an aligned block of
length \(p^{k-O(1)}\) inside the \(q\) range, since the at most
\(O(1)\) further carries cost only a fixed positive factor.

For the fixed-depth lower bound take \(l=k-K\) low positions, where
\(K\) is a sufficiently large fixed constant. Select \(S-1\)
isolated outgoing carries, not at the last position. There are
\(\gg l^{S-1}\) such traces, with
\(H^{l-2(S-1)}L^{2(S-1)}\) words each and terminal carry zero.
After any such low word the affine remainders \(\alpha,\beta\)
fall in a fixed finite set, even for a negative original intercept.
Complete the high part by finding \(U',V'\) with
\(A V'-C U'=A\beta-C\alpha\) as above, so
\(U'=Aq'+\alpha,\ V'=Cq'+\beta\) with integer \(q'\); use the
positive homogeneous block if necessary to make \(q'\ge0\).
These finitely many corrections fit in a bounded number of extra
places and add **no** carries. Finally attach the same nonzero
homogeneous pair sufficiently high, with its top place exactly at
the requested row length \(k\). Choose \(K\) large enough to keep
the displays disjoint, inserting zeros between blocks. The low
\(q\bmod p^l\) still determines distinct rows. This proves the lower
bound for every sufficiently large \(k\), rather than just for an
unknown subsequence of digit lengths.

## From the fixed line to a whole window of original columns

Fix \(0<A/B\le1/2,\ \gcd(A,B)=1,\ p\nmid AB(B-A)\).
On \(n=2^h\) declare an exponent exceptional if some legal \(j\)
with \(|j-An/B|\le\epsilon n\) has depth below a threshold.
For fixed \(S\), taking exponent density first and then
\(\epsilon\downarrow0\), the upper and lower limiting frequencies
are both
\[
  \asymp \epsilon^{1-\log_p H}
              (\log(1/\epsilon))^{S-1}.
\]
On the actual reference threshold \(S=v_p{n\choose3}\),
for \(p=3,5\) they are both
\[
  \asymp \epsilon^{\,\beta_p},\qquad
  \beta_p=1-\log_p\lambda(1/p).
\]
For the first statement any fixed progression of exponents is allowed;
the second holds on all exponents and on \(h=1\bmod60\).
The actual reference in the latter progression is active for both
colors. The constants are slice-dependent, the exponents are not.

Here one must not simply apply the exact reciprocal sandwich to an
arbitrary numerator. Instead take \(Q=p^e,\ n=Qx+s\) and write
\(j=Qb+t_0\), \(0\le s,t_0<Q\). Every borrow in the subtraction
\(x-b\) persists in the full subtraction \(n-j\): an incoming low
borrow can only increase the higher borrows. At a coarse prefix
length with \(\epsilon n\le Q\), the relevant \(b\)'s differ from
\(\lfloor Ax/B\rfloor\) by only boundedly many integer offsets.
At the fine prefix with \(Q\le\epsilon n/2\), the column
\(j=Q\lfloor Ax/B\rfloor\) has exactly the prefix depth and is
within the window (also legal at the central boundary). Both prefix
lengths are \(\log_p(1/\epsilon)+O(1)\). Each \(k\)-digit word has
Benford exponent density \(\log_p(1+1/x)\asymp p^{-k}\). For a
moving threshold the conditional tail on each fixed prefix is
comparable to \(p^{-R}\), by the [trailing fixed-progression
calculation](bulk-lag-spectrum.md). A finite union bound at the
coarse end and the one exact-depth witness at the fine end suffice.

At a slope generic modulo **both** 3 and 5 (examples: \(1/2,1/8\)),
failure to retain both named full powers throughout the same window
is the **union** of the two exceptional events. Its frequency on
\(h=1\bmod60\) is therefore \(\asymp\epsilon^{0.258802889\ldots}\),
the smaller of the exponents
\(\beta_3=0.276027158\ldots,\ \beta_5=0.258802889\ldots\).
No cross-base independence is necessary; nothing here states that
a single column has both depths deficient, or that a lost depth
removes the underlying prime. This is not a proof of the whole cubic
indicator.

**Evidence.** The single-place affine theorem and exact count have
[Lean proofs](AffinePascalCarry.lean), with standard axioms only.
The multi-place law, steering, asymptotics and original-window
consequences are paper proofs. The [independent Python checks](verify/affine-carry-universality.py)
cover 225,144 words, 2,480 exact trace-histogram cells, all 64 cells of
a two-color joint histogram, 23,751 signed disjoint-place completions
and 8,450 direct integer binomials.