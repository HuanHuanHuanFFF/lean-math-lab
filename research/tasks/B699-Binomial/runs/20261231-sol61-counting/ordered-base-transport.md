# Ordered-base binomial transport

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This finite pure-counting theorem is completely Lean-certified in [OrderedBaseTransport.lean](OrderedBaseTransport.lean), independently of enumeration. Mathematical priority is unconfirmed.

Let q be any nonnegative integer, j a row size, and let the base entries mₐ be interior integers, 0<mₐ<j. Let z be an integer vector with zero sum and 0≤mₐ+zₐ≤j. Assume the **alignment condition**

\[
z_a>0, z_b<0\quad\Longrightarrow\quad m_b\le m_a.
\]

Take any C≥0 satisfying the finitely many explicit rational inequalities

\[
\frac{j+1}{(m_a+1)(j-m_b+1)}\le C
\quad(a\ne b,\ m_b\le m_a).
\]

Then, with

\[
E=\frac12\sum_a[(m_a+z_a)^2-m_a^2],\qquad
W=\frac{\prod_a\binom j{m_a+z_a}}{\prod_a\binom j{m_a}},
\]

we have E≥0 and W≥1−CE. All hypotheses, exact denominators and the whole product induction are checked by Lean, with no unproved mathematical assumption hidden in an imported axiom. The coefficient condition is finite rational data of a supplied base, not a conjectural theorem or a conclusion about primes.

## Proof mechanism

The zero-sum transport engine removes one unit from a positive displacement and adds it to a negative displacement. This preserves legality and alignment: moving toward zero only shrinks the positive and negative supports. Reversing a predecessor edge has exact product deficit

\[
1-F=\frac{(j+1)(m_a-m_b+u+v+1)}
 {(m_a+u+1)(j-m_b+v+1)},
\]

where u,v≥0. The energy increment is mₐ−m_b+u+v+1≥1. The denominator is at least the base denominator, so 1−F≤CΔE. The inductive estimate retains the nonnegative cross term CE_previous(1−F); it never assumes that 1−CE is positive. This proves the bound even in large-displacement cases where its right side is negative.

For a balanced base m∈{s,s+1}, [ModeSelection.lean](ModeSelection.lean) supplies an aligned labeling by assigning high base entries to largest target coordinates. The three possible coefficient types are exactly those in [the mixed-mode note](balanced-mode.md). MixedModeBound.lean now certifies that closed available-pair maximum and the full arbitrary-q mixed-mode specialization, including the actual unlabelled energy and binomial normalizer.

For a nonbalanced base, alignment is a genuine restriction and cannot be silently omitted. The theorem is not a universal local-to-global claim about arbitrary base labelings. It does not infer any number-theoretic witness or a solution of Erdős #699.

## Necessity, not just sufficiency

[OrderedSharpness.lean](OrderedSharpness.lean) proves that a first outward unit move at any distinct ordered pair (a,b) has exact energy mₐ−m_b+1 and exact deficit (j+1)(mₐ−m_b+1)/[(mₐ+1)(j−m_b+1)]. It is legal, zero-sum and aligned. Consequently every uniform coefficient on the class in this note must dominate each pair coefficient. The formal theorem `coefficient_bound_iff` states the complete equivalence between the finite pair inequalities and the uniform product bound for all aligned legal zero-sum vectors, for C≥0. This is an exact characterization; no enumeration cutoff is involved.
