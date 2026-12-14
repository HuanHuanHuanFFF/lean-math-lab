import PowerValues
import Mathlib.Tactic.NormNum

namespace JSP031

open scoped Function

private theorem reciprocal_antitone {a b : ℕ} (ha : 0 < a) (hab : a ≤ b) :
    1 / (b : ℝ) ≤ 1 / (a : ℝ) :=
  one_div_le_one_div_of_le (by exact_mod_cast ha) (by exact_mod_cast hab)

private theorem sum_antitone {a b c p q r : ℕ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (hp : a ≤ p) (hq : b ≤ q) (hr : c ≤ r) :
    reciprocalSum p q r ≤ reciprocalSum a b c :=
  add_le_add (add_le_add (reciprocal_antitone ha hp) (reciprocal_antitone hb hq))
    (reciprocal_antitone hc hr)

private theorem ordered_gap {p q r : ℕ} (hp : 0 < p) (hpq : p ≤ q) (hqr : q ≤ r)
    (h : reciprocalSum p q r < 1) : reciprocalSum p q r ≤ 41 / 42 := by
  have hq : 0 < q := by omega
  have hr : 0 < r := by omega
  have hp2 : 2 ≤ p := by
    by_contra! hsmall
    have he : p = 1 := by omega
    subst p
    simp only [reciprocalSum, Nat.cast_one, div_one] at h
    linarith [show 0 ≤ 1 / (q : ℝ) by positivity, show 0 ≤ 1 / (r : ℝ) by positivity]
  have hq3 : 3 ≤ q := by
    by_contra! hsmall
    have he : p = 2 := by omega
    have he' : q = 2 := by omega
    subst p; subst q
    norm_num [reciprocalSum] at h
    linarith [show 0 ≤ 1 / (r : ℝ) by positivity]
  -- Every hyperbolic ordered signature dominates one of three minimal signatures.
  by_cases h7 : 7 ≤ r
  · exact (sum_antitone (a := 2) (b := 3) (c := 7) (by decide) (by decide) (by decide)
      hp2 hq3 h7).trans (by norm_num [reciprocalSum])
  by_cases h4 : q ≤ 3 ∧ p ≤ 2
  · have bad := sum_antitone hp hq hr h4.2 h4.1 (show r ≤ 6 by omega)
    exact ((not_le_of_gt h) ((by norm_num [reciprocalSum] : 1 ≤ reciprocalSum 2 3 6).trans bad)).elim
  by_cases hp3 : 3 ≤ p
  · have hr4 : 4 ≤ r := by
      by_contra! hsmall
      have bad := sum_antitone hp hq hr (show p ≤ 3 by omega) (show q ≤ 3 by omega)
        (show r ≤ 3 by omega)
      exact (not_le_of_gt h) ((by norm_num [reciprocalSum] : 1 ≤ reciprocalSum 3 3 3).trans bad)
    exact (sum_antitone (a := 3) (b := 3) (c := 4) (by decide) (by decide) (by decide)
      hp3 hq3 hr4).trans (by norm_num [reciprocalSum])
  have hq4 : 4 ≤ q := by omega
  have hr5 : 5 ≤ r := by
    by_contra! hsmall
    have bad := sum_antitone hp hq hr (show p ≤ 2 by omega) (show q ≤ 4 by omega)
      (show r ≤ 4 by omega)
    exact (not_le_of_gt h) ((by norm_num [reciprocalSum] : 1 ≤ reciprocalSum 2 4 4).trans bad)
  exact (sum_antitone (a := 2) (b := 4) (c := 5) (by decide) (by decide) (by decide)
    hp2 hq4 hr5).trans (by norm_num [reciprocalSum])

theorem reciprocal_gap {p q r : ℕ} (hp : 0 < p) (hq : 0 < q) (hr : 0 < r)
    (h : reciprocalSum p q r < 1) : reciprocalSum p q r ≤ 41 / 42 := by
  have sorted (x y z : ℕ) (hx : 0 < x) (hxy : x ≤ y) (hyz : y ≤ z)
      (perm : reciprocalSum p q r = reciprocalSum x y z) : reciprocalSum p q r ≤ 41 / 42 := by
    rw [perm]
    exact ordered_gap hx hxy hyz (perm ▸ h)
  rcases le_total p q with hpq | hqp <;> rcases le_total q r with hqr | hrq <;>
    rcases le_total p r with hpr | hrp <;>
    first
    | exact sorted p q r hp hpq hqr rfl
    | exact sorted p r q hp hpr hrq (by unfold reciprocalSum; ac_rfl)
    | exact sorted q p r hq hqp hpr (by unfold reciprocalSum; ac_rfl)
    | exact sorted q r p hq hqr hrp (by unfold reciprocalSum; ac_rfl)
    | exact sorted r p q hr hrp hpq (by unfold reciprocalSum; ac_rfl)
    | exact sorted r q p hr hrq hqp (by unfold reciprocalSum; ac_rfl)

/-- Source-shaped target, including the original finite sum indexed by Fin 6. -/
def fermatCatalanSet : Set (ℕ × ℕ × ℕ) :=
  (fun f : Fin 6 → ℕ => (f 0 ^ f 3, f 1 ^ f 4, f 2 ^ f 5)) ''
    {f | (∀ i, 0 < f i) ∧ ({0, 1, 2} : Set (Fin 6)).Pairwise (Nat.Coprime on f) ∧
      f 0 ^ f 3 + f 1 ^ f 4 = f 2 ^ f 5 ∧ ∑ i ∈ Finset.Icc 3 5, (1 / f i : ℝ) < 1}

theorem fermat_catalan_of_radical_bound {K κ : ℝ} (hK : 0 < K) (hκ : 0 < κ)
    (bound : RadicalBound K κ) (hk : κ < 42 / 41) : fermatCatalanSet.Finite := by
  have h := finite_power_values (E := fun p q r => reciprocalSum p q r < 1)
    (s := 41 / 42) hK hκ bound (by linarith) (fun _ _ _ => reciprocal_gap)
  have indices : Finset.Icc (3 : Fin 6) 5 = {3, 4, 5} := by decide
  simpa [fermatCatalanSet, powerValues, solutions, indices, reciprocalSum,
    add_assoc] using h

theorem finite_large_exponents {K : ℝ} (hK : 0 < K) (bound : RadicalBound K (24 + 1/6)) :
    (powerValues (fun p q r => 73 ≤ p ∧ 73 ≤ q ∧ 73 ≤ r)).Finite := by
  apply finite_power_values (s := 3 / 73) hK (by norm_num) bound (by norm_num)
  rintro p q r _ _ _ ⟨hp, hq, hr⟩
  exact (sum_antitone (by decide) (by decide) (by decide) hp hq hr).trans
    (by norm_num [reciprocalSum])

end JSP031
