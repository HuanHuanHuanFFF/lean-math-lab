# Sharp quadratic loss around non-integral balanced binomial modes

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is a new independent counting extension of the equal-column theorem, not a number-theoretic witness construction. The arbitrary-q product inequality (2), its exact energy, normalizer and available-pair coefficient maximum are now Lean-certified in MixedModeBound.lean, with an independent exhaustive integer check. The sharpness argument is paper-proved; its general fixed-base pairwise necessity mechanism is also Lean-certified in OrderedSharpness.lean. Priority is unconfirmed.

## Why a different energy is necessary

A q-fold binomial convolution can have total N not divisible by q. Write N=qs+r with 0≤r<q. A balanced mode has q−r coordinates s and r coordinates s+1; there is no common integer coordinate center. The energy relative to such a mode is

\[
E(x)=\frac12\left[\sum_{a=1}^q x_a^2-(q-r)s^2-r(s+1)^2\right],
\tag{1}
\]

not simply half the squared displacement from an arbitrary labeling. The linear correction from unequal base coordinates cannot be omitted. Let

\[
W(x)=\frac{\prod_a\binom j{x_a}}{\binom js^{q-r}\binom j{s+1}^r},
\qquad 0\le x_a\le j,\quad\sum_a x_a=N.
\]

E is a nonnegative integer, and E=0 exactly at permutations of the balanced mode. The product denominator is independent of that permutation.

## The sharp constant

Assume q≥2 and 1≤s<s+1<j, so every first outward move used below is feasible. If r=0, the previous homogeneous theorem applies with coefficient

\[
C_s=\frac{j+1}{(s+1)(j-s+1)}.
\]

For 0<r<q form the following list, retaining an item only under its indicated condition:

\[
\begin{array}{c|c}
\text{coefficient}&\text{availability}\\\hline
C_s=(j+1)/[(s+1)(j-s+1)]&q-r\ge2\\
C_{s+1}=(j+1)/[(s+2)(j-s)]&r\ge2\\
C_\times=(j+1)/[(s+2)(j-s+1)]&\text{always}.
\end{array}
\]

Let C* be the maximum of the available coefficients. Then for every legal x of the stated total,

\[
\boxed{W(x)\ge1-C_*E(x).}
\tag{2}
\]

Moreover C* is the **smallest uniform coefficient** for this exact energy and parameter class. For q≥3, at least one equal-level pair is available and C× is smaller than either equal-level coefficient. For q=2,r=1, C× is the sharp coefficient and the first nonzero energy is two, not one.

## Proof by an aligned balanced mode

Choose a balanced base vector b by assigning its r high entries s+1 to r largest coordinates of x. Put z=x−b. If zₐ>0 and z_b<0, then bₐ≥b_b. Otherwise a has low base s and xₐ≥s+1, while b has high base s+1 and x_b≤s, contradicting the choice of high positions among the largest x. Ties cause no problem.

Move from b to x monotonically, transferring units from negative-final to positive-final displacement coordinates. At a step let the receiving/donating base levels be A≥B, with current outward displacements u≥0 and −v≤0. The product factor and its deficit are

\[
F=\frac{(j-A-u)(B-v)}{(A+u+1)(j-B+v+1)},
\qquad
1-F=\frac{(j+1)(A-B+u+v+1)}{(A+u+1)(j-B+v+1)}.
\tag{3}
\]

The remaining units ensure positive numerator factors, so 0<F<1. The energy increment is exactly

\[
\Delta E=A-B+u+v+1.
\tag{4}
\]

There are only three allowed base pairs: (s,s), (s+1,s+1), and (s+1,s). Their base denominators in (3) are precisely the three denominators in the list. A same-level pair exists only when that level has at least two coordinates. Hence

\[
1-F\le C_*\Delta E.
\]

Summing increments from the base gives (1); applying ∏F≥1−∑(1−F) proves (2), with no enumeration assumption. It also proves E≥0, with equality only if the final vector is another balanced permutation (or directly by the elementary squared-sum balancing argument).

To prove sharpness, use a single feasible outward unit move of the type attaining the maximum coefficient. For a same-level pair, ΔE=1 and its exact deficit is C_s or C_{s+1}. For a high-receiving/low-donating pair, ΔE=2 and its exact deficit is 2C×. All other coordinates stay at their base values. Thus the ratio (1−W)/E attains C* exactly. □

This proof deliberately selects the base mode **after** x is given, which is allowed because both W's denominator and the base squared norm are permutation-invariant. Keeping a poorly aligned fixed labeling would introduce zero-cost plateau moves and obscure the sharp coefficient; it must not be silently assumed that every such labeling has only the three pairs above.

## Odd two-block convolution

For q=2,r=1, write x=(s−t,s+1+t), 0≤t≤min(s,j−s−1), after possibly interchanging coordinates. The theorem becomes

\[
\frac{\binom j{s-t}\binom j{s+1+t}}{\binom js\binom j{s+1}}
\ge 1-\frac{j+1}{(s+2)(j-s+1)}t(t+1).
\tag{5}
\]

The t=1 coefficient is sharp. Inequality (5), its exact first-move equality, adjacent recurrence, and a finite odd-band sum are now Lean-certified in [OddExchange.lean](OddExchange.lean). The whole arbitrary-q mixed-mode theorem (2) remains paper-proved, not Lean-certified. This fills the odd-total case omitted by a normalization around two identical binomial indices. General-q mixed totals similarly concern a lattice coset rather than the zero-centered root lattice; fixed-dimensional leading volume scaling remains the same, but this note does not claim a uniform asymptotic error bound in growing q.

## Two necessary safeguards, with exact counterexamples

1. **Do not replace E by half the squared displacement alone.** With q=2,j=8,s=3,r=1, take base (3,4) and final (2,5). The sharp coefficient is C×=3/10, the true energy is 2, and W=2/5=1−2C×. The naive displacement energy is only one; its proposed bound 1−C×=7/10 is false. `OddExchange.lean` certifies this fixed failure.

2. **Do not assume every fixed labeling is aligned.** With q=3,j=8,s=5,r=1, the sharp global coefficient is C_s=3/8. Start at the poorly chosen base (5,5,6), make the low-to-low move to (6,4,6), then transfer from its last coordinate to its first to reach (7,4,5). The second local factor is 4/7 and its energy increment is one, so its local deficit 3/7 exceeds 3/8. That invalidates a proof which applies the local coefficient to this path. It does **not** invalidate the theorem: final W=5/14≥1−2·3/8=1/4. Selecting the high base position at the largest final coordinate, as in the proof, avoids the erroneous path. These exact rational comparisons are also Lean-certified.

## Independent verification and limits

`verify-balanced-mode.py` uses no transport-path code: it enumerates bounded integer compositions, evaluates all binomial products with `math.comb`, and checks (2) by integer cross multiplication. It independently checks every sharpness-witness type and the integrality/nonnegativity of energy. The first full run covered q=2…5, j=3…12, all interior s, and every 0<r<q. These checks corroborate, but do not replace, the paper proof.

The equal-mode theorem and equality classification remain fully Lean-certified in the earlier modules; (5) also has a full finite Lean proof. The general mixed-mode extension (2) is explicitly separate; no claim that a conditional core or finite enumeration constitutes a full formal proof of (2) is made. No prime-divisor conclusion follows from it.

For the q=2 odd convolution, any h≤min(s,j−s−1) gives the paper Vandermonde consequence

\[
\frac{\binom{2j}{2s+1}}{\binom js\binom j{s+1}}
\ge2(h+1)-\frac{2C_\times}{3}h(h+1)(h+2).
\]

The right side's comparison with twice the partial sum of normalized terms, and the exact identity ∑_{t=0}^h t(t+1)=h(h+1)(h+2)/3, are Lean-certified; insertion into the whole Vandermonde sum is the explicit paper step. This distinction prevents labeling an unformalized convolution identity as certified.

## Finite formalization of the alignment mechanism

[ModeSelection.lean](ModeSelection.lean) proves that a set H of r largest target coordinates exists (ties arbitrary), that its balanced base has the exact sum and sum of squares, and that every positive-receiver/negative-donor pair has ordered base levels. It also proves the exact zero-sum shift and that the binomial normalizer is independent of coordinate labels. The next step is now complete: MixedModeBound.lean combines this alignment with OrderedBaseTransport.lean, proves all three coefficient cases including pair availability, removes the selected base from the statement, and certifies the literal arbitrary-q inequality (2). This is a finite product theorem, not just a statement that enumerated cases passed. Its coefficient optimality is justified by the paper first-exchange witnesses and the formal necessary-and-sufficient fixed-base theorem in OrderedSharpness.lean.
