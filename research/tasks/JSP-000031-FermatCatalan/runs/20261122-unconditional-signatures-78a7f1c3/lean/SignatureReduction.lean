import Consumers
import Mathlib.Tactic.IntervalCases

namespace JSP031.Unconditional

/-- The fixed-signature hyperbolicity condition. -/
def Hyperbolic (p q r : ℕ) : Prop :=
  0 < p ∧ 0 < q ∧ 0 < r ∧ reciprocalSum p q r < 1

/-- All prime divisors of the exponent are bounded; valuations may be arbitrarily large. -/
def PrimeBound (P n : ℕ) : Prop := ∀ ℓ : ℕ, ℓ.Prime → ℓ ∣ n → ℓ ≤ P

theorem first_exponent_two_le {p q r : ℕ} (h : Hyperbolic p q r) : 2 ≤ p := by
  rcases h with ⟨hp,hq,hr,hs⟩
  by_contra! hsmall
  have heq : p = 1 := by omega
  subst p
  unfold reciprocalSum at hs
  norm_num only [Nat.cast_one, div_one] at hs
  linarith [show 0 ≤ 1 / (q : ℝ) by positivity, show 0 ≤ 1 / (r : ℝ) by positivity]

theorem two_reciprocals_le {p q : ℕ} (hp : 0 < p) (hq : 0 < q)
    (h : 1 / (p : ℝ) + 1 / (q : ℝ) < 1) :
    1 / (p : ℝ) + 1 / (q : ℝ) ≤ 5 / 6 := by
  have hp2 : 2 ≤ p := by
    by_contra! hsmall
    have : p = 1 := by omega
    subst p
    simp only [Nat.cast_one, div_one] at h
    linarith [show 0 ≤ 1 / (q : ℝ) by positivity]
  have hq2 : 2 ≤ q := by
    by_contra! hsmall
    have : q = 1 := by omega
    subst q
    simp only [Nat.cast_one, div_one] at h
    linarith [show 0 ≤ 1 / (p : ℝ) by positivity]
  by_cases hp3 : 3 ≤ p
  · have hx := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 3)
      (show (3 : ℝ) ≤ p by exact_mod_cast hp3)
    have hy := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 2)
      (show (2 : ℝ) ≤ q by exact_mod_cast hq2)
    linarith
  have he : p = 2 := by omega
  have hq3 : 3 ≤ q := by
    by_contra! hsmall
    have heq : q = 2 := by omega
    norm_num [he, heq] at h
  have hx := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 3)
    (show (3 : ℝ) ≤ q by exact_mod_cast hq3)
  rw [he]
  norm_num only [Nat.cast_ofNat]
  linarith

theorem replace_large_left {p q r d : ℕ} (h : Hyperbolic p q r) (hd : 7 ≤ d) :
    Hyperbolic d q r := by
  rcases h with ⟨hp, hq, hr, hsum⟩
  have hpair : 1 / (q : ℝ) + 1 / (r : ℝ) < 1 := by
    unfold reciprocalSum at hsum
    linarith [show 0 < 1 / (p : ℝ) by positivity]
  have htwo := two_reciprocals_le hq hr hpair
  have hone := one_div_le_one_div_of_le (by norm_num : (0 : ℝ) < 7)
    (show (7 : ℝ) ≤ d by exact_mod_cast hd)
  exact ⟨by omega, hq, hr, by unfold reciprocalSum; linarith⟩

/-- A long exponent with bounded prime divisors has a divisor in (6,6P]. -/
theorem bounded_divisor {P n : ℕ} (hn : 7 ≤ n) (hs : PrimeBound P n) :
    ∃ d : ℕ, d ∣ n ∧ 7 ≤ d ∧ d ≤ 6 * P := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hsmall : n ≤ 6 * P
    · exact ⟨n, dvd_refl n, hn, hsmall⟩
    obtain ⟨ℓ, hl, hln⟩ := Nat.exists_prime_and_dvd (show n ≠ 1 by omega)
    have hlP := hs ℓ hl hln
    have hquot : 7 ≤ n / ℓ := by
      have hid := Nat.div_mul_cancel hln
      by_contra! hh
      have hmul : n / ℓ * ℓ ≤ 6 * P := Nat.mul_le_mul (by omega) hlP
      omega
    obtain ⟨d, hdn, hd, hbound⟩ := ih (n / ℓ)
      (Nat.div_lt_self (by omega) hl.one_lt) hquot
      (fun k hk hkd => hs k hk (hkd.trans (Nat.div_dvd_of_dvd hln)))
    exact ⟨d, hdn.trans (Nat.div_dvd_of_dvd hln), hd, hbound⟩

theorem reduce_left {P p q r : ℕ} (hP : 1 ≤ P) (h : Hyperbolic p q r)
    (hs : PrimeBound P p) :
    ∃ d : ℕ, d ∣ p ∧ d ≤ 6 * P ∧ Hyperbolic d q r := by
  by_cases hsmall : p ≤ 6
  · exact ⟨p, dvd_refl p, by omega, h⟩
  obtain ⟨d, hdp, hd, hb⟩ := bounded_divisor (by omega) hs
  exact ⟨d, hdp, hb, replace_large_left h hd⟩

/-- A constructive uniform reduction. It makes no radical-bound assumption. -/
theorem bounded_signature {P p q r : ℕ} (hP : 1 ≤ P) (h : Hyperbolic p q r)
    (hp : PrimeBound P p) (hq : PrimeBound P q) (hr : PrimeBound P r) :
    ∃ u v w : ℕ, u ∣ p ∧ v ∣ q ∧ w ∣ r ∧
      u ≤ 6 * P ∧ v ≤ 6 * P ∧ w ≤ 6 * P ∧ Hyperbolic u v w := by
  obtain ⟨u, hup, hub, hu⟩ := reduce_left hP h hp
  have hvu : Hyperbolic q r u := by
    rcases hu with ⟨hu, hq, hr, hh⟩
    exact ⟨hq, hr, hu, by simpa [reciprocalSum, add_comm, add_left_comm, add_assoc] using hh⟩
  obtain ⟨v, hvq, hvb, hv⟩ := reduce_left hP hvu hq
  have hwv : Hyperbolic r u v := by
    rcases hv with ⟨hv, hr, hu, hh⟩
    exact ⟨hr, hu, hv, by simpa [reciprocalSum, add_comm, add_left_comm, add_assoc] using hh⟩
  obtain ⟨w, hwr, hwb, hw⟩ := reduce_left hP hwv hr
  refine ⟨u,v,w,hup,hvq,hwr,hub,hvb,hwb,?_⟩
  rcases hw with ⟨hw, hu, hv, hh⟩
  exact ⟨hu, hv, hw, by simpa [reciprocalSum, add_comm, add_left_comm, add_assoc] using hh⟩

end JSP031.Unconditional
