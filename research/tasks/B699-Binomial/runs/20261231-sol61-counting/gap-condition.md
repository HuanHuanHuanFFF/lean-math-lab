# A dimension-free rational binomial mode bound: exact parameter criterion and sharp band seven

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is an independent pure-counting result developed from the earlier transport and Cayley comparisons. **Literature priority is unconfirmed.** It does not prove a new common-prime theorem or solve Erdős #699.

## The finite classification

Let 0<k<j be integers, and set

\[
N=j+1,\quad D=2k(j-k)+j+1,\quad d=|j-2k|.
\]

For a legal integer vector z∈Z^q with Σzₐ=0 and 0≤k+zₐ≤j, put

\[
E=\tfrac12\sum_a z_a^2,\qquad
W=\frac{\prod_a\binom j{k+z_a}}{\binom jk^q}.
\]

The following explicit criterion is sufficient, in **every dimension q**:

\[
\boxed{D(d-1)\le3N^2.}\tag{C}
\]

Under (C),

\[
\boxed{W\ge L(E):=\frac{D-NE}{D+NE}.}\tag{1}
\]

The denominator is positive; no assumption that L(E) is positive is made. The entire finite sufficient theorem is certified as `WindmillGapCondition.gap_condition_bound` in [GapConditionCayley.lean](GapConditionCayley.lean).

Conversely, if 2≤k≤j/2 and (C) fails, the single three-coordinate vector

\[
z=(-2,1,1),\qquad E=3,
\]

already violates (1). This actual binomial-product obstruction, not just a surrogate polynomial, is certified as `WindmillSkewObstruction.general_skew_failure` in [SkewObstruction.lean](SkewObstruction.lean).

Thus, in the stated lower-half domain, (C), validity in all dimensions, validity for every dimension-three vector, and validity at this one fixed dimension-three shape are equivalent. The kernel-certified interfaces `gap_condition_iff_test` and `gap_condition_iff_all_dimensions` now explicitly bundle the single-test and all-dimension equivalences, retaining the true integer-vector legality and zero-sum quantifiers. The dimension-three intermediate formulation follows immediately. Reflection k↦j−k supplies the upper half on paper. The edge column k=1 always satisfies (C): 3N²−D(d−1)=16j for j≥2. `edge_column_condition` and `all_lower_columns_iff` also certify this edge and the full positive lower-half equivalence, so no edge exception is silently dropped.

## Why the earlier local proof stopped too soon

Write a=k, b=j−k. A forward unit transfer from a legal predecessor has nonnegative outward offsets u,v and energy increment e=u+v+1. Its factor is

\[
F=Q/P,\quad P=(a+u+1)(b+v+1),\quad Q=(b-u)(a-v).
\]

Then P−Q=Ne and

\[
R:=P+Q-D=u(b-a+1)+v(a-b+1)+2uv.
\]

Using only R≥0 gave the earlier central/single-column condition |a−b|≤1. That discarded information about the energy **already spent**. The exact accumulated-step identity is

\[
F L(E_0)-L(E_0+e)
=\frac{Ne\,[DR+N^2E_0(E_0+e)]}
 {P(D+NE_0)(D+N(E_0+e))}.\tag{2}
\]

Every denominator is positive on the legal path.

For an integer zero-sum predecessor, E₀ controls every coordinate in absolute value. This follows from t²≥|t| on integers and zero total. Consequently E₀≥u and E₀≥v. Set t=|u−v|. It is an integer, so t=0 or t≥1; also e≥t+1, and hence

\[
E_0(E_0+e)\ge3t.
\]

Meanwhile R≥−(d−1)t. Under (C), the numerator bracket in (2) is at least t[3N²−D(d−1)]≥0. This proves the inductive product step even when L(E₀) is negative. The zero vector starts with equality, and multiplication by the actual nonnegative transfer factor preserves the predecessor comparison. This is the source of the dimension-free criterion, not an enumeration extrapolation.

The integer energy/coordinate lemma, the residual estimate and the finite product induction are all present in the Lean source.

## Why dimension three detects failure

For a=k≤b=j−k and z=(-2,1,1), adjacent-binomial recurrences give

\[
W=\frac{a(a-1)b^2}{(a+1)^2(b+1)(b+2)}.
\]

Exact subtraction yields

\[
W-L(3)=
\frac{N\,[3N^2-D(b-a-1)]}
 {(a+1)^2(b+1)(b+2)(D+3N)}.\tag{3}
\]

All factors in the denominator are positive. Therefore its sign is exactly the sign in (C). This is the formal `three_cayley_defect` identity, followed by the actual binomial ratio identity. In particular the criterion is not merely sufficient for this family of energy-only rational bounds.

Dimension two is different: offsets necessarily occur as (r,−r), so u=v on every step and R=2u(u+1)≥0 regardless of skew. [TwoBlockCayley.lean](TwoBlockCayley.lean) certifies (1) for **every** legal two-block column. This two-block conclusion is also a consequence of the stronger published factorized comparison; it is not an originality claim for that special case.

## Sharp uniform integer band

For integers with d≤7, (C) always holds. Indeed N²−2D=d²−1, so for 1≤d≤7,

\[
3N^2-D(d-1)=D(7-d)+3(d^2-1)\ge0;
\]

d=0 is immediate. The whole direct band-seven product proof is independently certified in [SevenBandCayley.lean](SevenBandCayley.lean).

Seven cannot be replaced by eight. Let j=2k+8, k≥7, and retain z=(-2,1,1). Then

\[
W=\frac{k(k-1)(k+8)^2}{(k+1)^2(k+9)(k+10)},\quad
L(3)=\frac{k^2+6k-9}{k^2+12k+18},
\]

and

\[
L(3)-W=
\frac{(k-6)(k+15)(2k+9)}
 {(k+1)^2(k+9)(k+10)(k^2+12k+18)}>0.
\]

This infinite counterfamily is kernel-certified as `sharp_band_failure`. At k=6, j=20, x=(4,7,7), E=3, W=L(3)=1/2: a genuine non-unit equality case. It is also kernel-certified and explains why (C) is non-strict. The uniform distance seven is sharp; the parameter criterion can still admit particular larger distances.

## Independent exact checks and remaining scope

`verify-gap-condition.py` checks 841 parameter pairs through row 60, all 610,228 legal dimension-three vectors in those pairs, and another 167,678 dimension-four/five vectors. All 612 failed criteria have the predicted fixed-shape witness; 229 passed criteria have no failed tested vector. It also checks 89,525 arbitrary-column two-block terms, 8,000 band-seven pairs, 94 offset-eight witnesses and the boundary equality, entirely with integers. These finite checks support, but do not substitute for, the general proofs.

The finite product theorem, exact obstruction and sharp seven-band result are reliable mathematical conclusions. Their originality and relation to the broader hypergeometric mode/ratio literature need further investigation. Classical Cayley multiplication, gamma-ratio tools and the published two-block estimate retain their prior attribution. No new B699 common-prime domain is inferred.

## Equality classification (paper proof; not yet formalized)

There is one exceptional non-unit equality shape. Under (C), equality in (1) occurs at z=0 or a single unit exchange. In addition, at (j,k)=(20,6), permutations of (-2,1,1,0,…) attain equality; at (20,14) use the reflected shape (2,−1,−1,0,…). The complete classification in this paragraph is **paper-level**, not a claim about a Lean theorem that has not been written. The exceptional concrete value was formally checked earlier.

Here is the argument, including the parameter boundary rather than guessing from the example. Along the monotone path all actual factors F are strictly positive: legality gives b−u≥1 and a−v≥1. Put S=3N²−D(d−1). If t=|u−v|>0, the residual in (2) is at least tS. For S>0 every such step is strict. If t=0, R=2u(u+1)≥0; after the initial move, E₀>0 makes the other residual term strictly positive. Thus a state requiring at least two moves is strict when S>0.

If S=0, equality with t>0 requires E₀(E₀+e)=3t. The integer chain E₀≥t and e≥t+1 forces t=1,E₀=1,e=2. Equality in R≥−(d−1)t then chooses the adverse orientation, giving precisely (-2,1,1) in the lower half. A third move cannot attain equality: integer zero-sum energy dominates positive mass, so its predecessor has E₀≥2. Therefore no larger-support non-unit shapes have been omitted.

It remains to identify S=0. Reflect to a=k≤b=j−k. Write d=b−a. The identity S=D(7−d)+3(d²−1) forces d≥8. Equation S=0 is equivalent to

\[
H=-(a-1)b^2+(a+1)(a+3)b+2(a+1)^2=0.
\]

For a≥7, substitute b=a+d. Then −H equals

\[
(a-1)d^2+(a^2-6a-3)d-7a^2-7a-2.
\]

It increases for d≥8 and is at least a²+9a−90>0 there, a contradiction. Thus 1≤a≤6. For a=1, H=8b+8>0. For a=2,3,4,5 respectively, H=0 would force an integer square to be 297,52,1825,54; each lies strictly between consecutive squares. For a=6, H=−(b−14)(5b+7), so b=14. This proves uniqueness of the parameter boundary and completes the equality argument.

An independent exact pressure test now verifies all 9,434 equality occurrences in the enumerated valid vectors, including 45 non-unit occurrences across dimensions three, four and five; all 45 are permutations/zero embeddings of the stated exceptional shape. This is supportive finite evidence, not a replacement for the paper argument or its future formalization.

## A finite profile reduction beyond the sharp unit coefficient (paper-level)

When (C) fails, the unit-optimal coefficient θ₀=N/D in L(E)=(1−θ₀E)/(1+θ₀E) is too small. The natural next question is the least valid θ for the same rational family in all dimensions. There is a simple exact finite reduction; it is **not yet Lean-formalized** and its priority is unconfirmed.

For a nonzero legal zero-sum state, define

\[
T(z)=\frac{1-W(z)}{E(z)(1+W(z))}.
\]

Since W>0, E>0 and θ≥0, the bound W≥(1−θE)/(1+θE) is equivalent to θ≥T(z). A unit exchange has T=θ₀, so every valid θ is at least θ₀. For E≥1/θ₀, we have T<1/E≤θ₀. Such states cannot determine a larger optimum.

Integer zero sum makes E an integer, because the sum of the coordinate squares is even. Put

\[
M=\lceil D/N\rceil-1.
\]

It follows that the optimal coefficient is exactly the maximum of T(z) over legal nonzero profiles with 1≤E≤M. Remove zero coordinates, which change neither E nor W. Then the number of coordinates is at most 2E≤2M, and each coordinate has absolute value at most √(2M). Thus this is a genuinely finite set, despite the original unbounded dimension. It contains a unit exchange and its maximum is attained. Moreover D/N=1+2k(j−k)/(j+1)<1+2min(k,j−k), so M≤2min(k,j−k).

This reduction does not claim a closed formula for the optimum outside (C). It gives a bounded pure-counting profile problem for a future researcher, without any prime extraction or integer-factorization step. The criterion proved above exactly characterizes when this finite maximum is already attained at the unit profile.
