# Sharp congruence classes for weighted quinary Pascal rows

This is a **computer-assisted extremal theorem about a fixed base**. It
measures how much of a Pascal row retains the entire 3- and 5-depth of
its own third entry. Requiring the row to be divisible by four or eight
changes the sharp fraction. No new uniformly solved index of Erdős #699
follows. All maxima below concern a single named quinary digit statistic;
no search for unprescribed factors or hidden witnesses is involved.

## A quinary theorem independent of the application

For \(5\nmid q\), put
\[
 G(w)=\sum_{j=0}^w5^{-v_5 {w\choose j}},\quad A(q)=G(q-1)/q .
\]
Each limit in the following table is over growing positive \(q\) in the
indicated residue class and coprime to 5.

| residue | \(\limsup A(q)\) | unique extremizing head \(b\) |
|---|---:|---:|
| \(q=0\bmod6\) | \(5/6\) | 1 |
| \(q=6\bmod12\) | \(83/114\) | 19 |
| \(q=6\bmod24\) | \(16663/29850\) | 199 |

**Rigidity.** A sequence in one class has \(A(q)\) converging to its
displayed supremal limit iff eventually \(q=b5^k-1\), with the
corresponding fixed head and growing even \(k\). This is an asymptotic
rigidity assertion, not a claim about finite maxima; for example,
finite values may be larger than the limiting extremum.

### A finite self-contained certificate

Write \(c=5-(q\bmod5),\ k=v_5(q+c),\ b=(q+c)/5^k\). Thus
\(1\le c\le4,\ k\ge1,\ 5\nmid b\). Define
\[
 \phi_c(k)=1-c/6+c/(6\cdot25^k).
\]
By the ordinary subtraction version of Kummer's theorem,
\[
 (1+c/q)(\phi_c(k)-c\,25^{-k})A(b)
 \ \le A(q)\le (1+c/q)\phi_c(k)A(b).                         \tag{1}
\]
Indeed for a uniform \(k\)-digit low column (zeros padded), the row
\(q-1\) has digits \(4-c,4,\ldots,4\) read from the units place. Weight
each outgoing borrow by \(1/5\). The unconditional expected product of
weights through level \(k\) is \(\phi_c(k)\): at level one it is
\(1-4c/25\); the outgoing weighted mass is \(c/25\), and at each further
level a surviving borrow multiplies its mass by \(1/25\), reducing the
total mass by \(4/25\) times the previous outgoing mass. Thus the final
outgoing mass is \(c/25^k\). The no-outgoing branch has upper-block
weight sum exactly \(G(b-1)\); an incoming borrow can only increase
subsequent borrows and can disqualify a column, so its upper-block sum
lies between zero and \(G(b-1)\). Count all padded low blocks and divide
by the actual row length \(q=5^k b-c\), giving (1).

For a modulus \(M=6,12,24\), set \(H_s=\sup_{q=s\bmod M}A(q)\) and
\(U_s=\limsup_{q\to\infty,\ q=s\bmod M}A(q)\), always \(5\nmid q\).
Let \(T=5000\) and \(D_s\) be the direct maximum up to \(T\).
For \(d=1,2\), \(h=(s+c)5^d\bmod M\) is the head class when \(k\)
has the parity of \(d\), since \(5^2=1\bmod M\). Exact rational
vectors \(m,u\) satisfying the following two finite tests bound \(H,U\):
\[
 m_s\ge\max(D_s,\max_{c,d}(1+c/T)\phi_c(d)m_h),\qquad
 u_s\ge\max_{c,d}\max\{(1-c/6)m_h,\ \phi_c(d)u_h\}.           \tag{2}
\]
The first bound follows by strong induction using \(b<q\) for \(q>T\).
For the second, pass to a subsequence in (1) with fixed \(c,d\).
A bounded head can be held constant and then \(k\to\infty\); otherwise
the head tends to infinity. Since \(\phi_c(d)\le21/25<1\), the largest
positive residual \(U_s-u_s\), if positive, would be no larger than
\(21/25\) times itself. This proves the limiting bound.

[Reproduce the complete certificate](verify/quinary-dyadic-envelope.py)
with standard Python 3. It enumerates just 4,000 primitive \(q\le5000\)
per modulus, builds rational tables, and checks **every** inequality (2)
without relying on numerical convergence. The weighted digit evaluation
is also independently checked against ordinary integer binomials, and
(1) checked on all primitive \(q<1500\).
For each target class the sole maximal branch of (2) is \(c=1,d=2\)
with **bounded** head. The table below gives strict rational bounds on
all other limiting branches and on all competitors to the indicated head
in its own residue class (using (2) together with the finite scan).

| \(M\) | \(A(b)\) | other heads | other limiting branches |
|---:|---:|---:|---:|
| 6 | 1 | \(83/95\) | \(521/750\) |
| 12 | \(83/95\) | \(105021/125000\) | \(521/750\) |
| 24 | \(16663/24875\) | \(2605521/3906250\) | \(1042/1875\) |

Conversely each \(q=b5^{2j}-1\) belongs to the required class and
(1) squeezes its values to \(5A(b)/6\). The strict gaps prove rigidity:
a purported extremizing subsequence outside that shape has either a
different branch, an unbounded head, or a different fixed head, all of
which have uniformly smaller limiting bounds.

## Consequence for comparison with column three

Let \(r_3=r_5=2\), that is \(n=2\bmod9\) and \(n=2\bmod5\). Require
**both** depths \(v_3{n\choose3},v_5{n\choose3}\) to tend to infinity.
Let \(F(n)\) be the fraction of columns with
\(v_p{n\choose j}\ge v_p{n\choose3}\) for **both** \(p=3,5\). Full row
or legal lower-half columns \(4\le j\le n/2\) give the same limits.
The sharp lower limits of \(F\) are:

| additional condition | \(\liminf F(n)\) |
|---|---:|
| \(2\mid n\) | \(1/2\) |
| \(4\mid n\) | \(107/190\) |
| \(8\mid n\) | \(33087/49750\) |
| any fixed \(2^H\mid n\), \(H\ge3\), or \(v_2(n)\to\infty\) | \(33087/49750\) |

**Proof.** Write \(n=5^tq+2\), \(5\nmid q\). The other depth diverging
requires \(3^{v_3(n-2)}\mid q\), so \(q\to\infty\). The successive
binary constraints force precisely the indicated necessary classes
0 mod 6, 6 mod 12 and 6 mod 24, respectively; the last uses
\(5\cdot6=6\bmod8\). By the
[full-depth counting identity](third-depth-retention.md), the fraction
of columns losing at least one of the two entire depths is the maximum
of the two individual failure fractions plus \(o(1)\). The quinary
failure fraction is \(3A(q)/5+o(1)\). The ternary failure fraction is
at most \(1/4+o(1)\), by the equal-residue amplitude bound in the same
reference. Since \(3U_s/5>1/4\) in all three classes, the resulting
lower bound is \(1-3U_s/5\).

To attain it, for each \(v\) choose arbitrarily large even \(k\) with
\(b5^k=1\bmod3^v\) for the corresponding \(b=1,19,199\). This exists
because \(b=1\bmod3\) and \(25\) generates the units congruent to 1
modulo 3 in these rings (\(v_3(25^{3^a}-1)=1+a\) by binomial
expansion). Thus \(q=b5^k-1\) has the required class and increasing
ternary depth. For the third row and any \(H\ge3\), \(q/2=3\bmod4\).
The powers of 5 exhaust the units congruent to 1 modulo 4 in
\(\mathbb Z/2^{H-1}\mathbb Z\) (\(v_2(5^{2^a}-1)=a+2\)), hence
\(5^t(q/2)=-1\bmod2^{H-1}\) for arbitrarily large \(t\). This attains
\(2^H\mid n\), even diagonally with \(H\to\infty\), and allows the
reference depth at 5 to tend to infinity. For the first two rows any
growing \(t\) works. Formula (1) proves the claimed limiting fractions.
The same-row lower-half transfer follows from exact reflection and the
removal of at most four endpoints on each side.

**Scope.** The lower bound \(33087/49750\) also holds on any subfamily
meeting these hypotheses, including the published binary odd-part cube
condition where applicable. The examples attaining it are not known to
satisfy \(3(n/2^{v_2(n)})^3<2^{v_2(n)}\); an unbounded binary depth
does not imply that scale-sensitive inequality. This result is an
extremum for the two named depth tests, not an exclusion of all possible
counterexample columns, nor a statement that the conjecture fails on the
fraction not accounted for. The extremum proof and its application combine a paper argument with exact computation. The [Lean kernel certificate](QuinaryEnvelope.lean) independently checks all three finite comparison tables, including strict isolation of the three heads and branches, with a shorter cutoff of 250. It evaluates weighted quinary digit transfers using integer numerators, four padded digits and denominator 625. Its three declarations replay with only `propext`; neither Kummer's interpretation of that checker nor the limiting argument is claimed to be formalized here.