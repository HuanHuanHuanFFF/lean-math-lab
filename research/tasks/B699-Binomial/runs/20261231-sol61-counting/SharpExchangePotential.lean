import ExchangeDeficit

namespace WindmillSharpExchange

/-- Exact deficit of transferring one selection from a negative to a positive displacement. -/
theorem transfer_deficit_identity {a b u v : ℚ} (ha : 0<a) (hb : 0<b)
    (hu : 0≤u) (hv : 0≤v) :
    1-((b-u)*(a-v))/((a+u+1)*(b+v+1)) =
      (a+b+1)*(u+v+1)/((a+u+1)*(b+v+1)) := by
  have hp : 0<a+u+1 := by linarith
  have hq : 0<b+v+1 := by linarith
  field_simp [ne_of_gt hp,ne_of_gt hq]
  ring

/-- A uniform sharp-base quadratic-potential coefficient for one monotone unit transfer. -/
theorem sharp_transfer_bound {a b u v : ℚ} (ha : 0<a) (hb : 0<b)
    (hu : 0≤u) (hv : 0≤v) :
    1-((a+b+1)/((a+1)*(b+1)))*(u+v+1) ≤
      ((b-u)*(a-v))/((a+u+1)*(b+v+1)) := by
  have hp : 0<(a+1)*(b+1) := by positivity
  have hden : (a+1)*(b+1)≤(a+u+1)*(b+v+1) := by
    nlinarith only [mul_nonneg hu hv,mul_nonneg hu (show 0≤b+1 by linarith),
      mul_nonneg hv (show 0≤a+1 by linarith)]
  have hn : 0≤(a+b+1)*(u+v+1) := by positivity
  have hdiv := div_le_div_of_nonneg_left hn hp hden
  have hid := transfer_deficit_identity ha hb hu hv
  have heq : ((a+b+1)/((a+1)*(b+1)))*(u+v+1)=
      (a+b+1)*(u+v+1)/((a+1)*(b+1)) := by ring
  rw [heq]
  linarith only [hdiv,hid]

/-- The coefficient cannot be decreased uniformly: the first unit exchange is an equality. -/
theorem first_exchange_exact {a b : ℚ} (ha : 0<a) (hb : 0<b) :
    (b*a)/((a+1)*(b+1)) = 1-(a+b+1)/((a+1)*(b+1)) := by
  field_simp
  ring

/-- The change in squared norm is twice the path cost. -/
theorem potential_increment (u v : ℤ) :
    ((u+1)^2-u^2)+((v+1)^2-v^2)=2*(u+v+1) := by ring

/-- A tempting root-correct exponential upgrade is false even when the linear bound is informative. -/
theorem exponential_upgrade_failure :
    (0:ℚ)<1-3*(13/40:ℚ) ∧
    (((12:ℕ).choose 11:ℚ)*((12:ℕ).choose 8:ℚ)^2)/((12:ℕ).choose 9:ℚ)^3 <
      (1-(13/40:ℚ))^3 := by norm_num [Nat.choose]

#print axioms transfer_deficit_identity
#print axioms sharp_transfer_bound
#print axioms first_exchange_exact
#print axioms potential_increment
#print axioms exponential_upgrade_failure
end WindmillSharpExchange
