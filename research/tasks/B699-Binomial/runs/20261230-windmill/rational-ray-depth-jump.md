# How one carry unlocks a different Pascal ray

On the rational ray \(j=\lfloor13n/40\rfloor\), counting ternary
depth **exactly zero** gives exponential base \(1.76689\ldots\);
allowing **even one** ternary carry raises it to \(1.84992\ldots\).
Every fixed positive allowance has that latter base. Thus the
fixed-depth entropy invariance proved for reciprocal rays and
all-unit affine slopes [does not extend to every rational slope](rational-pascal-rays.md).
This concerns a prescribed small prime only; it is not an exceptional
triple of Erdős #699.

## A general digit-mass theorem explaining where the jump comes from

Let \(p\) be prime, \(m\ge1,\ K=p-1,\ C=p^m,\ A=(C-1)/K,\ B=A+C\).
Then \(pA=B-1\). In a completed carry-free segment use the signed
residual \(t=A x-B y\), for a row prefix \(x\) and column prefix \(y\).
A recurrent state lies in \([-A,C]\). Encode it by the \(m+1\)
base-\(p\) digits of \(T=K(t+A)\); their sum is \(rK\),
\(0\le r\le m+1\). This is a bijection onto all the digit vectors
whose sum is a multiple of \(K\), including the two distinct
endpoints (all zero and all max).

**Level theorem.**
1. Each level is one strongly connected component of the zero-carry
   transition graph; it never moves downward under zero-carry transitions.
2. The **minimum** number of carries needed to reach level \(r\)
   from the origin at a complete prefix \(y\le x\) is exactly
   \(\max(0,m-r)\).
3. Write \(\rho_r\) for the Perron root of the elementary within-level
   transition matrix described below. The exponential growth base for
   floor rows \(0\le n<p^k\) with \(v_p{n\choose\lfloor An/B\rfloor}\le D\),
   for every fixed \(D\ge0\), is
   \[
      \max_{\max(0,m-D)\le r\le m+1}\rho_r .
   \]
   In particular it stabilizes after at most \(m\) carries. Equality
   of consecutive rates is allowed; strict growth at every step would
   be false. These are ordinary binomial entries, not merely prescribed
   digit words.

**Transitions.** Name the old digits from most significant downwards
\((a,b,c_1,\ldots,c_{m-1})\). For row digit \(d\) set \(w=K-d\).
The next digits on a zero-carry edge are
\[
 (b-w+p e,\ c_1,\ldots,c_{m-1},\ w+a-e),\qquad
 e=\mathbf1_{w>b}.
\]
The emitted column digit is \(a-e\). Keep only valid digits; this
follows by expanding \(T'=pT-p^m w-p^{m+1}u+w+u\), where
\(u\) is that column digit. There is no modular identification of the two endpoint vectors: use
the actual integer \(T'\) in the closed digit interval. Within a level, \(0\le w\le\min(b,K-a)\) and \(e=0\): transfer \(w\)
units from the second box into the first, then rotate left.
For \(e=1\) the total digit mass increases by \(K\).

Rotations (\(w=0\)) and single-unit allowed transfers show each
level is irreducible. To justify directed reachability, use rotational
conjugation to allow a unit to move along any one edge of the directed
cycle of boxes, subject to the capacity \(K\). Ignoring directions,
these states at fixed mass are connected (move balls into vacant
places along the ring). No directed edges join distinct strongly
connected components: give state \(z\) weight
\(\mu(z)=\prod_i{K\choose z_i}>0\), and its edge moving one unit
from \(b\) to the preceding box \(a\) flux \(\mu(z)b(K-a)\).
Summing the incoming flux at \(z\) gives
\(\mu(z)\sum a(K-b)=\mu(z)\sum b(K-a)\), the outgoing total.
A finite strictly positive circulation forbids edges in the condensation
graph. This proves the assertion, including the singleton extremes.

**Why \(m-r\) is necessary.** Let \(s(z)\) denote the sum of the
base-\(p\) digits. At a completed prefix write \(q=x-py\); it is
nonnegative if \(t\ge-A\) and \(x,y\ge0\), since \(t=Aq-y\).
With \(z=x-y\), the key identity is
\[
            z+T=p^m q+(p^m-1).
\]
Digit-sum subadditivity and \(x=py+q\) now give
\[
 s(z)+s(T)\ge s(q)+mK\ge s(x)-s(y)+mK.
\]
Kummer's digit-sum identity gives \(s(T)+K\,v_p{x\choose y}\ge mK\).
In fact there is an **exact slack identity**: if \(c_p(u,v)\)
is the number of carries in the ordinary addition \(u+v\), then
\[
       r+v_p{x\choose y}-m=c_p(py,q)+c_p(z,T).
\]
Thus equality requires and suffices that *both* of these actual
additions have no carries. [Lean](PascalCarryMass.lean) certifies
the parameter-free digit inequality, the exact slack identity and
the repunit-prefix equality against Mathlib's real binomial valuation.
No separate assumption about independent digits is involved.

**Why the bound is attained.** For \(0\le h\le m\), take
\(y=(p^h-1)/K,\ x=py\). Then \(t=-y,\ T=p^m-p^h\) has digit mass
\((m-h)K\), and \(z=p^h-1\) yields exactly \(h\) carries by Kummer.
This is a *prefix*, not generally a floor row yet. From any negative interior state one can append a bounded carry-free
suffix to reach a nonnegative residual, by the [ray lemma](rational-pascal-rays.md).
At the negative endpoint
\(t=-A\) the only bounded continuation stays there; its root is one
and so it cannot increase the maximum. The top endpoint is reachable without a carry: start with a level-\(m\) word obtained by
rotating \(T=p^m-1\), with second digit zero and all others max;
take \(w=1\). The formula gives all digits max and \(u=K-1\),
landing at \(C\) without a carry. Thus the endpoint assertion does
not depend on terminal floor conventions.

For the upper count, in a word with at most \(D\) carries discard
at most \(2D\) places incident to a carry. Between them are ordinary
zero-carry paths. At every cut with no incoming carry from the
unread tail, the already read row and column have exactly their
own binomial carry count, no more than \(D\). A long zero segment
can therefore visit recurrent components only at levels \(r\ge m-D\).
Outside \([-A,C]\) zero edges push a state strictly outward and cannot
cycle; all genuine floor paths have a bound depending only on \(B\).
The finite adjacency matrix and the polynomially many splits give
an upper bound polynomial in \(k\) times the stated root to power \(k\).
For a lower bound reach a maximizing nontrivial component by the
explicit prefix; append zero-carry paths in it, then a bounded
zero-carry exit to an accepting state. The Perron eigenvector bounds
the number of long paths below, and boundedly many exit lengths
cost only a constant factor when counting rows below \(p^k\).
For fixed endpoints and row block the column block is unique. Endpoint
root one also has the trivial row \(0\). This establishes the rate
as an actual limit of \(k\)-th roots, not just a limsup.

## Four independent-size certificates for \(m=3\)

At \(p=3,m=3\) the zero-depth starting level 3 has 10 states.
The high two-digit block (row \(10_3\), column \(01_3\)) has one
carry and reaches residual \(-1\) in the 19-state level 2. The
level-2 matrix has larger spectral radius than *every* other level.
This is certified with positive integer vectors, not floating-point
eigenvalues: if \(M\) is any of the five small matrices and
\(w=M^{40}\mathbf1\), the minimum and maximum component ratios
\((Mw)_i/w_i\) bracket its Perron root. Exact millirate enclosures:

|base|slope|zero carries|at most any fixed \(D\ge1\)|
|---:|:---|:---|:---|
|2|7/15|(1.380,1.381)|(1.401,1.402)|
|3|13/40|(1.766,1.767)|(1.849,1.850)|
|5|31/156|(2.544,2.545)|(2.790,2.791)|
|7|57/400|(3.324,3.325)|(3.747,3.748)|

[Reproduce using Python standard library](verify/pascal-one-carry-jump.py).
The script independently builds the signed digit graph, verifies the
level decomposition, checks exact rational bounds for all its recurrent
components, compares 4,321 additional ordinary-integer binomials and checks minimum
costs at 6,408 states in other sizes by an independent shortest-path calculation.
The component/entropy theorem is a paper result, with its arithmetic
barrier and its attainment Lean-certified; numeric enclosures use
replayable integer arithmetic. The [sliding-window sector theorem](pascal-sector-entropy.md) now proves the strict four-box jump for every prime (including via an all-integer capacity argument); a closed spectral formula for general capacity remains open.
