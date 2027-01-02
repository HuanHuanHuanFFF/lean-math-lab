import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

set_option autoImplicit false
open scoped BigOperators
namespace Windmill.PositiveCostCut

/-- A directed finite weighted network whose edges cost one or two.
The exact-cost partition recurrence never exceeds the same superharmonic
weight. No factor equal to the number of possible word lengths is needed. -/
theorem exact_cost_bound {S : Type*} [Fintype S] (A B : S → S → ℝ)
    (v : S → ℝ) (Z : ℕ → S → ℝ)
    (a0 : ∀ x y, 0 ≤ A x y) (b0 : ∀ x y, 0 ≤ B x y)
    (z0 : ∀ x, Z 0 x ≤ v x) (z1 : ∀ x, Z 1 x ≤ v x)
    (row : ∀ x, ∑ y, (A x y + B x y) * v y ≤ v x)
    (step : ∀ n x, Z (n+2) x = ∑ y, (A x y * Z (n+1) y + B x y * Z n y)) :
    ∀ n x, Z n x ≤ v x := by
  have bound : ∀ n, (∀ x, Z n x ≤ v x) ∧ (∀ x, Z (n+1) x ≤ v x) := by
    intro n
    induction n with
    | zero => exact ⟨z0,z1⟩
    | succ n ih =>
      refine ⟨ih.2, ?_⟩
      intro x
      rw [show n+1+1=n+2 by omega,step]
      apply le_trans _ (row x)
      apply Finset.sum_le_sum
      intro y _
      rw [add_mul]
      exact add_le_add (mul_le_mul_of_nonneg_left (ih.2 y) (a0 x y))
        (mul_le_mul_of_nonneg_left (ih.1 y) (b0 x y))
  exact fun n => (bound n).1

/-- Converting exact-cost estimates into a cumulative bound by geometric
summation, including the endpoint; x≤1 is the normalized exponential factor. -/
theorem cumulative_cost_bound (t C : ℝ) (u : ℕ → ℝ) (t0 : 0 ≤ t)
    (u0 : u 0 ≤ C)
    (rec : ∀ n, u (n+1) ≤ t * u n + (1-t)*C) : ∀ n, u n ≤ C := by
  intro n
  induction n with
  | zero => exact u0
  | succ n ih =>
    apply le_trans (rec n)
    have h := mul_le_mul_of_nonneg_left ih t0
    linarith

#print axioms exact_cost_bound
#print axioms cumulative_cost_bound
end Windmill.PositiveCostCut
