import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Algebra.Order.BigOperators.Group.Finset

namespace WindmillExchangeCounting
open Finset

/-- A local two-block exchange loses at most a linear reciprocal-size amount. -/
theorem exchange_factor_lower {a b r : ℚ} (ha : 0<a) (hb : 0<b) (hr : 0≤r) :
    1-(2*r+1)*(1/a+1/b) ≤
      ((a-r)*(b-r))/((a+r+1)*(b+r+1)) := by
  have hda : 0<a+r+1 := by linarith
  have hdb : 0<b+r+1 := by linarith
  have hnum : 0≤2*r+1 := by linarith
  have hu0 : 0≤(2*r+1)/(a+r+1) := div_nonneg hnum hda.le
  have hw0 : 0≤(2*r+1)/(b+r+1) := div_nonneg hnum hdb.le
  have hu : (2*r+1)/(a+r+1)≤(2*r+1)/a :=
    div_le_div_of_nonneg_left hnum ha (by linarith)
  have hw : (2*r+1)/(b+r+1)≤(2*r+1)/b :=
    div_le_div_of_nonneg_left hnum hb (by linarith)
  have hident : ((a-r)*(b-r))/((a+r+1)*(b+r+1)) =
      (1-(2*r+1)/(a+r+1))*(1-(2*r+1)/(b+r+1)) := by
    field_simp [ne_of_gt hda,ne_of_gt hdb]
    all_goals ring
  rw [hident]
  have heq : (2*r+1)*(1/a+1/b)=(2*r+1)/a+(2*r+1)/b := by ring
  rw [heq]
  simp only [div_eq_mul_inv] at *
  nlinarith only [hu,hw,mul_nonneg hu0 hw0]

/-- Quadratic accumulated loss from linear one-step deficits.
The theorem assumes a scalar recurrence, not any number-theoretic method. -/
theorem quadratic_deficit {h : ℕ} {v : ℚ} (hv : 0<v) (hh : (h:ℚ)^2≤v)
    {t : ℕ→ℚ} (ht0 : t 0=1)
    (hstep : ∀ r<h, (1-(2*(r:ℚ)+1)/v)*t r ≤ t (r+1)) :
    ∀ r≤h, 1-(r:ℚ)^2/v≤t r := by
  intro r
  induction r with
  | zero => intro _; simp [ht0]
  | succ r ih =>
    intro hr
    have hrh : r≤h := by omega
    have hri := ih hrh
    have hp : (r:ℚ)+1≤(h:ℚ) := by exact_mod_cast hr
    have hs : ((r:ℚ)+1)^2≤v := by nlinarith only [hh,hp,show (0:ℚ)≤r by positivity]
    have hc : 0≤1-(2*(r:ℚ)+1)/v := by
      apply sub_nonneg.mpr
      rw [div_le_one₀ hv]
      nlinarith only [hs,sq_nonneg (r:ℚ)]
    have hm := mul_le_mul_of_nonneg_left hri hc
    have hexp : 1-((r:ℚ)+1)^2/v ≤
        (1-(2*(r:ℚ)+1)/v)*(1-(r:ℚ)^2/v) := by
      field_simp [ne_of_gt hv]
      nlinarith only [mul_nonneg (show (0:ℚ)≤2*(r:ℚ)+1 by positivity) (sq_nonneg (r:ℚ))]
    have ht := hstep r (by omega)
    simpa only [Nat.cast_add,Nat.cast_one] using hexp.trans (hm.trans ht)

/-- Sum of squares in the precise rational normalization used by the band. -/
theorem square_sum (h : ℕ) :
    (∑ r ∈ range (h+1), (r:ℚ)^2) = (h:ℚ)*(h+1)*(2*h+1)/6 := by
  induction h with
  | zero => norm_num
  | succ h ih =>
    rw [show h+1+1=(h+1)+1 by omega, sum_range_succ, ih]
    push_cast
    ring

/-- A symmetric-band lower bound, conditional only on the stated scalar recurrence. -/
theorem band_from_pointwise {h : ℕ} {v : ℚ} {t : ℕ→ℚ}
    (hquad : ∀ r≤h, 1-(r:ℚ)^2/v≤t r) :
    1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*v) ≤
      2*(∑ r ∈ range (h+1),t r)-1 := by
  have hsum := Finset.sum_le_sum (s:=range (h+1))
    (f:=fun r : ℕ => 1-(r:ℚ)^2/v) (g:=t)
    (fun r hr => hquad r (by have := mem_range.mp hr; omega))
  simp only [sum_sub_distrib, sum_const, card_range, nsmul_eq_mul, mul_one, div_eq_mul_inv, ← sum_mul] at hsum
  rw [square_sum] at hsum
  push_cast at hsum
  have heq : (h:ℚ)*(h+1)*(2*h+1)/(3*v)=
      2*((h:ℚ)*(h+1)*(2*h+1)/6/v) := by ring
  rw [heq]
  simp only [div_eq_mul_inv] at *
  linarith only [hsum]

/-- The scalar recurrence implies the full symmetric-band deficit estimate. -/
theorem band_from_recurrence {h : ℕ} {v : ℚ} (hv : 0<v) (hh : (h:ℚ)^2≤v)
    {t : ℕ→ℚ} (ht0 : t 0=1)
    (hstep : ∀ r<h, (1-(2*(r:ℚ)+1)/v)*t r ≤ t (r+1)) :
    1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*v) ≤
      2*(∑ r ∈ range (h+1),t r)-1 := by
  exact band_from_pointwise (quadratic_deficit hv hh ht0 hstep)

/-- The exact incremental benefit determines the optimal integer band width. -/
theorem margin_increment (h : ℕ) (v : ℚ) :
    (1+2*((h:ℚ)+1)-((h:ℚ)+1)*(h+2)*(2*(h:ℚ)+3)/(3*v))-
      (1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*v)) =
      2-2*((h:ℚ)+1)^2/v := by ring

#print axioms exchange_factor_lower
#print axioms quadratic_deficit
#print axioms square_sum
#print axioms band_from_pointwise
#print axioms band_from_recurrence
#print axioms margin_increment
end WindmillExchangeCounting
