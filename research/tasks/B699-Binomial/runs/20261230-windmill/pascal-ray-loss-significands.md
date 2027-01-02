# The leading digits of real loss events on every rational Pascal ray

Continue with the assumptions and notation of the
[physical-window pressure theorem](pascal-ray-pressure.md). Before
selection, \(X_h=u2^h/p^{\lfloor\log_p(u2^h)\rfloor}\) follows the
smooth Benford law. Condition instead on **an actual legal column
losing at least \(d\) of the reference's powers of the named prime**.
The resulting law of the leading significand is neither smooth nor
concentrated on a finite exceptional set.

**Theorem.** All iterated weak accumulation measures (first over
exponents, then over widths tending to zero) after this conditioning
are nonatomic, singular, exact-dimensional, and have **full support**
on \([1,p]\). Their common dimension is
\[
       \mathcal D= \log_p\Lambda(1/p)+\beta
                  =1-\gamma_p(\theta)+\beta\quad\in(0,1).
\]
More precisely they are uniformly bounded above and below by constant
multiples of the **same** equilibrium-measure restriction specified
below. This also holds if the integer \(d=d(\epsilon)\ge1\) varies with
width: take the exponent-density limit for each fixed pair
\((d,\epsilon)\) first. We neither assert a unique limiting law nor
interchange these limits.

For \(p=3,\theta=13/40\), \(\mathcal D\approx .85746\);
for \(p=5,\theta=31/156\), \(\mathcal D\approx .85286\).
For unit slopes \(p\nmid AB(B-A)\) the dimensions are respectively
about .8460 and .8403. Equal dimensions do not imply the measures
are the same. The [reciprocal case](bulk-exception-significands.md)
previously gave .9149 and .9090. Here nonreciprocal slopes are also
included. In the exponent \(\gamma=(1-\mathcal D)+\beta\), the
first term quantifies the reduced supply of typical leading words;
the second quantifies the geometric cost of an unusually deep
benchmark on this **same** row.

## Constructing the reference measure

In the finite interval graph of the window theorem set \(z=1/p\).
Let \(v>0\) be a right Perron vector, and from \(I\) choose digit
\(a\) (hence next state \(J\)) with probability
\[
             Q_I(a)=\frac{z^{g(J)}v(J)}{\Lambda(z)v(I)} .
\]
Keep parallel edges as **distinct digits**. Run this finite primitive
chain in stationarity with an infinite past. The most recent digit,
then the preceding one, and so on form the base-\(p\) fractional
expansion of \(Y\in[0,1]\). Call its law \(\mu\). It is invariant and
ergodic for multiplication by \(p\) modulo one (time shift).
Every specified word has positive probability and no one infinite
word has positive probability, since all \(p\) digit probabilities
are uniformly bounded away from zero. In particular interval boundaries
carry zero mass. The state holding \(Y\) is its actual geometric
interval: a path of \(k\) digits locates \(Y\) in an interval of
length \(p^{-k}\) by the affine maps, regardless of its earlier past.

For a forward word of length \(k\) its probability from a specified
state differs from \(\Lambda^{-k}z^{\sum g}\) by the ratio of two
Perron-vector entries, uniformly bounded in both directions.
For any start state, the distribution of the last \(\ell\) digit
transitions converges to its stationary distribution as \(k\to\infty\)
with \(\ell\) fixed. Those last digits approximate the final real
coordinate to \(p^{-\ell}\). Consequently every weak accumulation
measure of the unnormalized-by-probability sums
\[
        \Lambda^{-k}\sum_{q<p^k}z^{v_p{Bq\choose Aq}}\,
                                      \delta_{q/p^k}
\]
lies between constant multiples of \(\mu\). Flushing high digits changes
weights by a bounded factor. The upper domination persists for any
fixed affine numerator offsets by conditioning on first entry to an
ordinary interval state: the deferred-entry contribution past time
\(T\) is \(O(\Lambda^{-T})\) by the bounded count of exceptional
prefixes at each time. Entry before \(T\) leaves a bounded prefix
whose effect on the final real coordinate vanishes. These are
measure inequalities, equivalently tested against nonnegative
continuous functions, not just inequalities of total masses.

The measure on \([1,p]\) in the theorem is the normalized image of
\[
     \mu\big|_{[\,1/(pB),\,1/B\,]}
                    \quad\text{under}\quad y\mapsto p B y .
\]
Indeed an exact length-\(k\) row prefix \(x=Bq+r\) has significand
\(x/p^{k-1}=pB(q/p^k)+O(p^{-k})\). The shelf interval in this display
has positive mass and null boundary. The rational-ray pressure proof's
upper cylinder bound sums finitely many fixed offsets; its matching
lower bound may take \(x=Bq\) **on this very shelf**, not merely
somewhere inside \([1,p]\). The Benford cell weight contributes a
density bounded above and away from zero there. The two bounding
prefix lengths differ by only a constant, so after dividing by
\(p^{-d}\epsilon^\gamma\) the bounds are uniform over widths and
shortfall thresholds. For continuous test functions replacing an
actual significand by the prefix approximation costs its modulus of
continuity at \(O(p^{-k})\), which vanishes after conditioning.

## Dimension and interpretation

The entropy per digit in stationarity is
\[
 -\sum_I\pi_I\sum_a Q_I(a)\log Q_I(a)
       =\log\Lambda(z)-\beta\log z .
\]
Here \(\beta\) is the stationary carry frequency of this tilted
chain, by differentiating its simple Perron eigenvalue. Endpoint
vector terms in the entropy cancel by stationarity. Passing from
states plus digits to just the digit sequence loses **no entropy
rate**: the initial state and the digit word determine the state
word, and the initial state costs at most the logarithm of the
finite number of states. Reversing the order of a stationary word
does not change its entropy. The generating base-\(p\) partition
therefore yields almost-sure local dimension of \(\mu\) equal to the
displayed entropy divided by \(\log p\) (Shannon–McMillan–Breiman
and the integer-base expanding map's entropy/dimension formula).
For the ball-versus-cylinder point, an alternative is to note that
a run of identical boundary digits of length \(\eta k\) has
exponentially small probability uniformly in its position; by
Borel–Cantelli cylinder and ball dimensions agree.

Entropy is positive since every state has \(p\) positive digit
choices. If entropy were \(\log p\), the digit process would have
to be iid uniform, hence \(\mu\) would be Lebesgue and \(\beta=1/2\).
The entropy identity would then force
\(\Lambda(z)=p\sqrt z\), contrary to the strict two-loop Jensen bound.
Hence \(\mathcal D<1\). Restriction to a positive-measure interval
and equivalence with densities bounded above and below preserve the
almost-sure dimension; full support follows from positivity of
every cylinder. In particular almost-sure **singularity** and full
topological support are perfectly compatible. This proof uses classical
finite-state Perron/ergodic tools. It does not claim a closed formula
for each limiting density, affect the status of Erdős #699, or establish
literature priority.