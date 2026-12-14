import Mathlib.Algebra.Ring.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
An algebraic ingredient in the local (2,3,p) modular-route obstruction.
This file makes no assertion of global primitive solutions or Fermat-Catalan
finiteness.  The scaling identity is unconditional and valid over any
commutative ring.  The arithmetic equation `s * p = 12 * t + 1` is explicit.
-/

namespace JSP000031.Independent

theorem weighted_frey_power_realization
    {R : Type*} [CommRing R] (a b : R) (p s t : ℕ)
    (hps : s * p = 12 * t + 1) :
    (a * (a ^ 2 + b ^ 3) ^ (6 * t)) ^ 2 +
        (b * (a ^ 2 + b ^ 3) ^ (4 * t)) ^ 3 =
      ((a ^ 2 + b ^ 3) ^ s) ^ p := by
  have h6 : 6 * t * 2 = 12 * t := by ring
  have h4 : 4 * t * 3 = 12 * t := by ring
  simp only [mul_pow, ← pow_mul]
  rw [h6, h4, hps, pow_succ]
  ring

theorem weighted_frey_unit_realization
    {R : Type*} [CommRing R] (a b : R) (p s t : ℕ)
    (hps : s * p = 12 * t + 1) (hunit : IsUnit (a ^ 2 + b ^ 3)) :
    ((a * (a ^ 2 + b ^ 3) ^ (6 * t)) ^ 2 +
        (b * (a ^ 2 + b ^ 3) ^ (4 * t)) ^ 3 =
      ((a ^ 2 + b ^ 3) ^ s) ^ p) ∧
      IsUnit ((a ^ 2 + b ^ 3) ^ s) :=
  ⟨weighted_frey_power_realization a b p s t hps, hunit.pow s⟩

theorem integer_weighted_scaling_common_divisor (a b t : ℕ)
    (hα : 1 < a ^ 2 + b ^ 3) (ht : 0 < t) :
    (a ^ 2 + b ^ 3) ∣ a * (a ^ 2 + b ^ 3) ^ (6 * t) ∧
      (a ^ 2 + b ^ 3) ∣ b * (a ^ 2 + b ^ 3) ^ (4 * t) ∧
      ¬ Nat.Coprime (a * (a ^ 2 + b ^ 3) ^ (6 * t))
        (b * (a ^ 2 + b ^ 3) ^ (4 * t)) := by
  have hleft : (a ^ 2 + b ^ 3) ∣ a * (a ^ 2 + b ^ 3) ^ (6 * t) :=
    dvd_mul_of_dvd_right
      (dvd_pow_self _ (Nat.mul_ne_zero (by decide) (Nat.ne_of_gt ht))) a
  have hright : (a ^ 2 + b ^ 3) ∣ b * (a ^ 2 + b ^ 3) ^ (4 * t) :=
    dvd_mul_of_dvd_right
      (dvd_pow_self _ (Nat.mul_ne_zero (by decide) (Nat.ne_of_gt ht))) b
  refine ⟨hleft, hright, ?_⟩
  intro hcop
  exact (Nat.ne_of_gt hα) (Nat.eq_one_of_dvd_coprimes hcop hleft hright)

theorem positive_scaled_solution_is_nonprimitive :
    (2 : ℕ) ^ 24 > 1 ∧ 2 ^ 16 > 1 ∧ 2 ^ 7 > 1 ∧
      ((2 : ℕ) ^ 24) ^ 2 + (2 ^ 16) ^ 3 = (2 ^ 7) ^ 7 ∧
      ¬ Nat.Coprime (2 ^ 24) (2 ^ 16) := by
  norm_num [Nat.Coprime]
  decide

-- These audits fail if the transitive axiom lists change.
/-- info: 'JSP000031.Independent.weighted_frey_power_realization' depends on axioms: [propext] -/
#guard_msgs in
#print axioms weighted_frey_power_realization

/-- info: 'JSP000031.Independent.weighted_frey_unit_realization' depends on axioms: [propext] -/
#guard_msgs in
#print axioms weighted_frey_unit_realization

/-- info: 'JSP000031.Independent.integer_weighted_scaling_common_divisor' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms integer_weighted_scaling_common_divisor

/--
info: 'JSP000031.Independent.positive_scaled_solution_is_nonprimitive' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms positive_scaled_solution_is_nonprimitive

-- Repeat after the guards so a successful log also shows the exact lists.
#print axioms weighted_frey_power_realization
#print axioms weighted_frey_unit_realization
#print axioms integer_weighted_scaling_common_divisor
#print axioms positive_scaled_solution_is_nonprimitive

end JSP000031.Independent
