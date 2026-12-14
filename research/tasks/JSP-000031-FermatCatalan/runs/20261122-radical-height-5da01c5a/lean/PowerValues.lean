import RadicalHeight
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Tactic.Linarith

namespace JSP031

open UniqueFactorizationMonoid
open scoped Function

noncomputable def reciprocalSum (p q r : ℕ) : ℝ := 1 / (p : ℝ) + 1 / (q : ℝ) + 1 / (r : ℝ)

/-- The same positive six coordinates and pairwise base condition as the fixed source. -/
def solutions (E : ℕ → ℕ → ℕ → Prop) : Set (Fin 6 → ℕ) :=
  {f | (∀ i, 0 < f i) ∧ ({0, 1, 2} : Set (Fin 6)).Pairwise (Nat.Coprime on f) ∧
    f 0 ^ f 3 + f 1 ^ f 4 = f 2 ^ f 5 ∧ E (f 3) (f 4) (f 5)}

def powerValues (E : ℕ → ℕ → ℕ → Prop) : Set (ℕ × ℕ × ℕ) :=
  (fun f : Fin 6 → ℕ => (f 0 ^ f 3, f 1 ^ f 4, f 2 ^ f 5)) '' solutions E

private theorem base_le_root {a p C : ℕ} (hp : 0 < p) (h : a ^ p ≤ C) :
    (a : ℝ) ≤ (C : ℝ) ^ (1 / (p : ℝ)) := by
  rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) (by positivity) (by positivity),
    Real.rpow_natCast]
  exact_mod_cast h

/-- The bound depends only on the common family parameters. -/
theorem height_le {K κ s : ℝ} (hK : 0 < K) (hκ : 0 < κ)
    (bound : RadicalBound K κ) (hgap : κ * s < 1) {a b c p q r : ℕ}
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hp : 0 < p) (hq : 0 < q) (hr : 0 < r)
    (hab : a.Coprime b) (heq : a ^ p + b ^ q = c ^ r) (hs : reciprocalSum p q r ≤ s) :
    ((c ^ r : ℕ) : ℝ) ≤ K ^ (1 - κ * s)⁻¹ := by
  let C : ℕ := c ^ r
  have hC : 0 < C := pow_pos hc _
  have hC' : 0 < (C : ℝ) := by exact_mod_cast hC
  have hone : 1 ≤ (C : ℝ) := by exact_mod_cast hC
  have hx := base_le_root hp (show a ^ p ≤ C by dsimp [C]; omega)
  have hy := base_le_root hq (show b ^ q ≤ C by dsimp [C]; omega)
  have hz := base_le_root hr (show c ^ r ≤ C from le_rfl)
  have hrad : ((radical (a ^ p * b ^ q * C) : ℕ) : ℝ) ≤ (C : ℝ) ^ s := by
    calc
      _ ≤ ((a * b * c : ℕ) : ℝ) := by exact_mod_cast radical_power_product_le ha hb hc hp hq hr
      _ = (a : ℝ) * b * c := by simp only [Nat.cast_mul]
      _ ≤ (C : ℝ) ^ (1 / (p : ℝ)) * (C : ℝ) ^ (1 / (q : ℝ)) * (C : ℝ) ^ (1 / (r : ℝ)) :=
        mul_le_mul (mul_le_mul hx hy (by positivity) (by positivity)) hz
          (by positivity) (by positivity)
      _ = (C : ℝ) ^ reciprocalSum p q r := by rw [reciprocalSum, Real.rpow_add hC', Real.rpow_add hC']
      _ ≤ _ := Real.rpow_le_rpow_of_exponent_le hone hs
  have habc := bound _ _ C (pow_pos ha _) (pow_pos hb _) hC
    ((hab.pow_left p).pow_right q) heq
  have hpow : (C : ℝ) ≤ K * (C : ℝ) ^ (κ * s) := by
    calc
      _ ≤ _ := habc
      _ ≤ K * ((C : ℝ) ^ s) ^ κ :=
        mul_le_mul_of_nonneg_left (Real.rpow_le_rpow (by positivity) hrad hκ.le) hK.le
      _ = _ := by rw [← Real.rpow_mul hC'.le, mul_comm s κ]
  apply (Real.le_rpow_inv_iff_of_pos hC'.le hK.le (sub_pos.mpr hgap)).2
  rw [Real.rpow_sub hC', Real.rpow_one]
  exact (div_le_iff₀ (Real.rpow_pos_of_pos hC' _)).2 hpow

theorem finite_power_values {E : ℕ → ℕ → ℕ → Prop} {K κ s : ℝ}
    (hK : 0 < K) (hκ : 0 < κ) (bound : RadicalBound K κ) (hgap : κ * s < 1)
    (hfamily : ∀ p q r : ℕ, 0 < p → 0 < q → 0 < r → E p q r → reciprocalSum p q r ≤ s) :
    (powerValues E).Finite := by
  obtain ⟨N, hN⟩ := exists_nat_gt (K ^ (1 - κ * s)⁻¹)
  apply (Set.finite_Icc (0, 0, 0) (N, N, N)).subset
  rintro _ ⟨f, ⟨hpos, hcop, heq, hE⟩, rfl⟩
  have hab : (f 0).Coprime (f 1) := hcop (by simp) (by simp) (by decide : (0 : Fin 6) ≠ 1)
  have h := height_le hK hκ bound hgap (hpos 0) (hpos 1) (hpos 2)
    (hpos 3) (hpos 4) (hpos 5) hab heq
    (hfamily _ _ _ (hpos 3) (hpos 4) (hpos 5) hE)
  have htop : f 2 ^ f 5 ≤ N := by exact_mod_cast h.trans hN.le
  refine ⟨⟨Nat.zero_le _, Nat.zero_le _, Nat.zero_le _⟩, ?_⟩
  change f 0 ^ f 3 ≤ N ∧ f 1 ^ f 4 ≤ N ∧ f 2 ^ f 5 ≤ N
  exact ⟨by omega, by omega, htop⟩

end JSP031
