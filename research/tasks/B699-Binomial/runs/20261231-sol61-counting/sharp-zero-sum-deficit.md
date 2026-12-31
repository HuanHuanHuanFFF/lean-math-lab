# A sharp quadratic deficit for zero-sum binomial-product displacements

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is independent pure combinatorics. It makes no common-prime conclusion. The global finite q-coordinate inequality below is fully Lean-certified in [ZeroSumBinomial.lean](ZeroSumBinomial.lean), with constructive zero-sum induction in [ZeroSumTransport.lean](ZeroSumTransport.lean) and exact binomial-product updates in [BinomialProductTransfer.lean](BinomialProductTransfer.lean). The local identity, sharp coefficient, potential increment and negative example are also certified in [SharpExchangePotential.lean](SharpExchangePotential.lean). Independent exact checks provide a separate implementation check, not a substitute for proof.

The result was independently derived in this research batch; priority is unconfirmed. It lies naturally in multivariate hypergeometric probability and discrete log-concave product weights, rather than being a new distribution or a resolution of Erdős #699.

## The theorem

Let q≥2, 0<k<j be integers. For every integer vector z=(z₁,…,z_q) satisfying
\[
\sum_a z_a=0,\qquad -k\le z_a\le j-k,
\]
define
\[
W(z)=\frac{\prod_{a=1}^q\binom j{k+z_a}}{\binom jk^q},\qquad
E(z)=\frac12\sum_a z_a^2,\qquad
C_0=\frac{j+1}{(k+1)(j-k+1)}.
\]
Then
\[
\boxed{W(z)\ge1-C_0 E(z).}
\tag{1}
\]
The coefficient C₀ is the **smallest coefficient** for which this inequality can hold uniformly over the stated displacement class, with fixed j,k,q. For z=(1,−1,0,…,0), E=1 and equality holds:
\[
W(z)=\frac{k(j-k)}{(k+1)(j-k+1)}=1-C_0.
\tag{2}
\]
The statement remains true when the right side of (1) is negative, but it is useful only when C₀E<1.

## Constructive transport proof

Put l=j−k. Starting from the zero vector, construct z by repeatedly adding one to a coordinate whose final displacement is positive, and subtracting one from a coordinate whose final displacement is negative. Never reverse a coordinate's direction. Such a path exists: total positive displacement equals total negative displacement in magnitude; pairing available units terminates after exactly this common total. Every intermediate coordinate stays between zero and its final displacement, hence all intermediate binomial indices remain legal.

Immediately before a move, let the receiving coordinate have displacement u≥0 and the donating coordinate displacement −v≤0. The normalized product weight is multiplied by
\[
F(u,v)=\frac{(l-u)(k-v)}{(k+u+1)(l+v+1)}.
\]
The remaining units in this move imply u<l and v<k, so 0<F<1. Direct expansion gives
\[
1-F(u,v)=\frac{(j+1)(u+v+1)}{(k+u+1)(l+v+1)}
\le C_0(u+v+1).
\tag{3}
\]
The squared-norm increment of the displacement vector is exactly
\[
(u+1)^2-u^2+(v+1)^2-v^2=2(u+v+1).
\tag{4}
\]
Thus the sum of the costs u+v+1 along **any** such monotone transport path is E(z); it is not dependent on an arbitrary choice of pairing.

For factors F_t in [0,1], the elementary product bound is
\[
\prod_t F_t\ge1-\sum_t(1-F_t).
\]
Apply (3), sum (4), and obtain (1). The single-transfer equality (2) proves the claimed sharpness. □

This is a constructive proof of a counting inequality by coordinate transport. It does not construct, search for or extract prime divisors.

## Complete equality cases (Lean-certified)

Equality in (1) holds **if and only if** z=0 or z is a permutation of (1,−1,0,…,0). Equivalently, the positive displacement mass ∑max(zₐ,0) is at most one. This includes dimensions zero and one, in which zero is the only legal zero-sum case.

To see strictness, suppose at least two unit moves are needed. Immediately before the last move, E_prev>0. Every legal outward move has F<1, and C₀>0. Combining the induction estimate with (3), the difference between the transported lower estimate and 1−C₀E_new is

\[
 C_0E_{\rm prev}(1-F)+[C_0(u+v+1)-(1-F)]>0.
\]

The first term is strictly positive and the bracket is nonnegative. Zero and single-move vectors attain equality directly by (2). The complete equivalence, not only the strictness implication, is kernel-certified as `WindmillEqualityCases.equality_iff_at_most_one_move` in [EqualityCases.lean](EqualityCases.lean). □

## Consequences for exchange boxes

The box in [multiblock-box.md](multiblock-box.md) has (2h+1)^(q−1) vectors and average energy
\[
\frac1{|S|}\sum_{z\in S}E(z)=\frac{(q-1)h(h+1)}3.
\]
For (q−1)h≤min(k,j−k), summing (1) in the q-fold Vandermonde convolution gives the improved finite bound
\[
\frac{\binom{qj}{qk}}{\binom jk^q}
\ge(2h+1)^{q-1}
 \left(1-\frac{C_0(q-1)h(h+1)}3\right).
\tag{5}
\]
This replaces the earlier, weaker coefficient (j+1)/((k+1)(j−k)) by a symmetric sharp single-transfer coefficient. The exchange-box bound itself is not claimed optimal: a box wastes part of the Gaussian ellipsoid. Its j^((q−1)/2) scaling and the leading logarithmic comparison-threshold displacement remain unchanged.

For q=2, one also obtains the improved individual-band bound
\[
\frac{\binom j{k-r}\binom j{k+r}}{\binom jk^2}
\ge1-C_0 r^2
\quad(0\le r\le\min(k,j-k)).
\]
The single r=1 case again proves that no smaller universal quadratic coefficient works. This sharp coefficient is distinct from a claim of an optimal nonlinear bound at larger displacements.

## A tempting nonlinear upgrade is false

One might try to replace (1) by the stronger root-correct exponential expression
\[
W(z)\overset{?}{\ge}(1-C_0)^{E(z)}.
\]
This is false, even when the linear bound is strictly positive. An exact example is
\[
q=3,\quad j=12,\quad k=9,\quad z=(2,-1,-1),
\]
with C₀=13/40 and E=3. Here
\[
0<1-3C_0=1/40\le
W(z)=\frac{\binom{12}{11}\binom{12}8^2}{\binom{12}9^3}
=\frac{243}{880}
<\left(\frac{27}{40}\right)^3.
\]
[SharpExchangePotential.lean](SharpExchangePotential.lean) kernel-checks the strict failure and the positive linear lower bound. The precise rational value is also in the reproduction JSON. This prevents extending a sharp unit-move coefficient into an unjustified global exponential estimate.

A simpler **two-coordinate** failure is also available: j=14, k=6, z=(2,−2). Now C₀=5/21 and E=4, so the linear lower bound is still positive (1/21), but

\[
 W(z)=\frac{\binom{14}4\binom{14}8}{\binom{14}6^2}
 =\frac13<\left(\frac{16}{21}\right)^4
 =\frac{65536}{194481}.
\]

This is Lean-certified in `EqualityCases.pair_exponential_upgrade_failure` (full namespace `WindmillEqualityCases`). Thus the nonlinear failure does not depend on having at least three coordinates. The earlier three-coordinate example is retained as original research history.

## Verification boundary

- **Lean-certified:** the entire finite global inequality (1), its complete equality classification, including zero-sum induction by positive mass, legality of predecessors, exact product-update and binomial-ratio identities, and telescoping the quadratic energy; exact one-step deficit (3), C₀ bound, first-transfer equality, increment (4), and the fixed nonlinear-upgrade counterexample. Only standard axioms or their subset.
- **Paper proof:** the general-q box summation (5), positive-part root-lattice summation, volume scaling, and asymptotics are not yet formalized; the sharpness and full equality classification of (1) have complete Lean evidence.
- **Independent exact checks:** `verify-multiblock-box.py` now tests the stronger C₀ bound for 110,694 boxes and 15,191 small-box individual vectors. A separate adversarial search found no counterexample among tested q=3…6, j≤50, coordinates with the first q−1 entries in [−2,2] and the last fixed by zero sum; this is not used as a proof.
- **Not claimed:** global prime existence, factorization methods, a new theorem's priority, a full local CLT formalization, or optimality of the whole box bound.

The Lean construction uses `Fin q → ℤ`, arbitrary q, and induction on the sum of positive coordinates. It preserves the exact interval −k≤zₐ≤j−k and the original zero-sum condition. Its main theorem is `WindmillZeroSumBinomial.sharp_zero_sum_bound`. No fixed dimension, bound on coordinates beyond feasibility, or enumeration oracle is assumed.

## Literature check

A targeted primary-source check on 2026-12-31 also located Xiaoyu Chen, Weiming Feng, Yitong Yin and Xinyuan Zhang, [*Rapid Mixing of Glauber Dynamics via Spectral Independence for All Degrees*](https://doi.org/10.1137/22M1474734), §3.5. Its definition (3.11) confirms the same multivariate hypergeometric mass, and Lemma 3.9 gives a coordinate tail bound via negative association; that is not the pointwise relative-to-mode deficit proved here. No claim about originality follows from this limited comparison, and no sampling algorithms from that article were developed or used in this work.

The geometric next step is [positive-part root-lattice summation](lattice-ball.md): retain every positive quadratic estimate rather than choose one coordinate box. This yields a rigorously controlled prefactor and an exact asymptotic loss relative to the full convolution, without claiming that a sharp local coefficient implies an asymptotically exact global bound.
