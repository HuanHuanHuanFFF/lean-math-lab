import Mathlib.RingTheory.Radical.NatInt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

namespace JSP031

open UniqueFactorizationMonoid

/-- One constant and one exponent must work for every primitive sum. -/
def RadicalBound (K κ : ℝ) : Prop :=
  ∀ A B C : ℕ, 0 < A → 0 < B → 0 < C → A.Coprime B → A + B = C →
    (C : ℝ) ≤ K * ((radical (A * B * C) : ℕ) : ℝ) ^ κ

/-- Removing the powers costs no prime factors, even when a base is one. -/
theorem radical_power_product_le {a b c p q r : ℕ}
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (hp : 0 < p) (hq : 0 < q) (hr : 0 < r) :
    radical (a ^ p * b ^ q * c ^ r) ≤ a * b * c := by
  apply Nat.le_of_dvd (by positivity)
  calc
    radical (a ^ p * b ^ q * c ^ r) ∣ radical (a ^ p * b ^ q) * radical (c ^ r) :=
      radical_mul_dvd
    _ ∣ (radical (a ^ p) * radical (b ^ q)) * radical (c ^ r) :=
      mul_dvd_mul_right radical_mul_dvd _
    _ ∣ a * b * c := by
      rw [radical_pow _ hp.ne', radical_pow _ hq.ne', radical_pow _ hr.ne']
      exact mul_dvd_mul (mul_dvd_mul radical_dvd_self radical_dvd_self) radical_dvd_self

end JSP031
