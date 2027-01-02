# A singular distribution hiding in full-depth Pascal windows

In [the reciprocal-slope window theorem](bulk-lag-spectrum.md), a row
\(n=2^h\) is exceptional when *some* legal column in
\(\lvert j-n/p^a\rvert\le\epsilon n\) loses part of the actual
\(p\)-power of its third binomial coefficient. Here \(p=3\) or 5 and
\(a\ge1\) is fixed. Unconditioned, the leading significand
\(X=n/p^{\lfloor\log_p n\rfloor}\in[1,p)\) is Benford and has a smooth
density. Conditioned on exact first- or other fixed-depth failures,
it concentrates at one point. What happens with the *actual*,
row-dependent threshold? The answer is neither of those distributions.

**Statement.** All iterated weak subsequential limits of the significand
distribution conditional on an exceptional window are nonatomic,
singular with respect to length, have full support on \([1,p]\), and
are exact-dimensional, of dimension
\[
    \beta_p=-\sum_{d=0}^{p-1}w_d\log_p w_d,\qquad
    w_d=\frac{\xi^d}{\sum_{c=0}^{p-1}\xi^c},\qquad
    \xi=p^{-1/(p-1)}.
\]
Numerically \(\beta_3=0.9148868471\ldots,\ \beta_5=0.9089692657\ldots\).
These are dimensions of **probability measures**, not of their
topological supports (intervals have dimension 1) or of subsets of
integer exponents. The dimensions do not depend on lag \(a\).
The statements hold for all exponents and on \(h=1\bmod60\). At 5
the all-exponent version also holds for the fourth and fifth reference
columns, with test columns restricted to \(j>i\). This is a distribution
of losses at one *named* color, not a distribution of counterexamples
to Erdős 699.

The two limiting operations are important: for each fixed width,
take any weak accumulation point of empirical distributions over
exponents \(h\le H\) as \(H\to\infty\); then let the widths go to zero
and again take a weak accumulation point. We do not claim a unique
limit for the actual window or a uniform theorem in a coupled
\(H,\epsilon\) regime.

## Exact prefix limit, including its change of variable

More generally set \(P=p^a,\ c=1-1/P,\ I=[c/p,c]\),
\(t\in(0,1),\ \xi=t^{1/(p-1)},\ Z=\sum_{d=0}^{p-1}\xi^d\), and let
\(\mu_\xi\) be the law of \(\sum_{j\ge1}D_jp^{-j}\) with independent
digits \(\Pr(D_j=d)=\xi^d/Z\). For a bounded continuous \(F\) and
\(R(x)=v_p {x\choose\lfloor x/P\rfloor}\), one has
\[
 Z^{-k}\sum_{p^{k-1}\le x<p^k} t^{R(x)} F(x/p^{k-1})
 \longrightarrow \bar g\int_I F(py/c)\,d\mu_\xi(y), \tag{1}
\]
where
\(\bar g=(P-1)^{-1}\sum_{s=0}^{P-1}\xi^{-\sigma_p(s)}\).
Limits with a fixed interval cut inside \(F\) also hold, since the
limiting measure has no atoms.

To prove this, write \(x=Pq+s,\ z=x-q=(P-1)q+s=cx+s/P\).
By the [balanced digit identity](ScaledPascalWindows.lean),
\(t^{R(x)}=\xi^{\sigma_p(z)}\xi^{-\sigma_p(s)}\).
Except for \(O(1)\) boundary integers at either end of \(p^k I\),
every admissible \(z\) receives the periodic multiplicity
\[
       g(z)=\sum_{\substack{0\le s<P\\s\equiv z\ (\mathrm{mod}\,P-1)}}
                     \xi^{-\sigma_p(s)}.
\]
Each possible \(s\) determines its single preimage; \(x/p^{k-1}\)
can be uniformly replaced by \(p(z/p^k)/c\), by continuity. The
\(O(1)\) exceptional integer weights vanish after division by \(Z^k\).

It remains to average \(g\). With digit weights \(\xi^d/Z\), the
residue of the last \(m\) digits mod \(L=P-1\) approaches the uniform
distribution independently of a fixed leading prefix. Indeed the
\(a\)-digit blocks give an additive walk on \(\mathbb Z/L\) since
\(p^a=1\bmod L\). The block values 0 and 1 both have positive
probability. Convolution of \(L\) blocks therefore has positive mass
in every state (use zeros and ones), giving contraction to uniform in
successive groups of \(L\) blocks. A leftover partial block does not
affect this conclusion since multiplication by \(p\) permutes the
residues. Thus \(g\) averages to \(\bar g\) on every fixed digit cylinder.
Cylinder approximation and the absence of atoms prove (1), including
the restriction to \(I\).

## From prefix words to actual exceptional exponents

Let \(X_h\) be the significand of \(2^h\). For fixed \(k\),
\(\Pr(\lfloor X_h p^{k-1}\rfloor=x)=\log_p(1+1/x)\).
This holds on each fixed exponent progression. The event
\(v_p{2^h\choose3}>R(x)\) depends only on a finite congruence: its
density is \(b p^{-R(x)}\), exactly over all exponents (\(b=1/3\)
at 3, \(b=1/2\) at 5). On \(h=1\bmod60\) this identity holds for
all \(R\) sufficiently large with \(b=1,5\), respectively;
any exceptions have fixed bounded \(R\). The all-exponent constants
at 5 for reference columns four and five are \(3/4,1/5\).
Here and below \(R\) is the prefix-depth threshold, not the full
binomial depth of a test column. There is no mixing assumption between
bases 3 and 5.

Consequently if \(E_k\) is the prefix failure and \(F\) is continuous,
then
\[
  (p/Z)^k\lim_{H\to\infty}\frac{1}{\#\{h\le H\}}
  \sum_{h\le H}1_{E_k}(h)F(X_h)
  \longrightarrow \frac{bp\bar g}{\log p}
       \int_I \frac{F(py/c)}{py/c}\,d\mu_\xi(y), \tag{2}
\]
where here \(t=1/p\), and the sums and denominator are restricted to
the chosen progression if appropriate. Indeed the Benford weights are
\((1+O(p^{-k}))/(x\log p)\); replacing the continuous function by its
prefix value introduces \(o(1)\) in the normalized sum. The finitely
many exceptional values of \(R\) contribute only \(O(k^B/Z^k)\)
for some fixed \(B\), by the fixed-depth prefix count.

Let \(\nu\) be the normalized measure on the right in (2). The fine
and coarse prefix tests in the [deterministic scale comparison](bulk-lag-spectrum.md)
sandwich the actual window failure, pointwise in \(h\), with lengths
\(k_\pm=\log_p(1/\epsilon)+O_{p,a}(1)\). For each nonnegative
continuous \(F\), this bounds its unnormalized actual-window integral
by the corresponding integrals at \(k_+\) and \(k_-\).
Normalizing by the window count, using the opposite bounds for the
denominator and (2), shows that **every limiting actual-window
probability \(\tau\) obeys \(C^{-1}\nu\le\tau\le C\nu\)** as measures,
with one constant depending on the fixed parameters, not on \(F\) or
the subsequence. This is stronger than saying every open interval has
positive mass. It does not identify a unique density of \(\tau\)
relative to \(\nu\).

## Why its measure dimension is strictly less than one

The biased Bernoulli digit measure visits digit \(d\) with limiting
frequency \(w_d\) almost surely; Lebesgue-typical points instead have
frequencies \(1/p\). The two are singular, while every open interval
contains a positive-probability digit cylinder. Its almost-sure local
dimension is \(-\sum w_d\log_p w_d\): the log mass of a length-\(k\)
cylinder is the sum of the log weights. At almost every point its
terminal runs of zero or \(p-1\) are \(o(k)\), by geometric tails and
Borel–Cantelli. The immediately adjacent cylinders thus have log masses
within \(o(k)\) of it, so taking intervals rather than digit cylinders
does not change local dimension. The restriction to \(I\), its linear
change of scale and the bounded positive weight \(1/X\) preserve these
properties, as does two-sided comparison by constants. This proves the
statement. The digit-frequency/entropy principle is classical, not a
claim of novelty; see H. G. Eggleston,
[*The fractional dimension of a set defined by decimal properties*,
1949](https://doi.org/10.1093/qmath/os-20.1.31).

**Checks.** [Standalone verifier](verify/bulk-significand-law.py):
24 finite cylinder equalities checked against ordinary integer
binomials at an exactly rational tilt, plus independent residue mixing
and the two entropy evaluations. These tests and the Lean finite
digit identity are not formal proofs of the measure limits.
