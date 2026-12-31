import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Algebra.Order.Ring.Defs

namespace WindmillMidpointCounting

/-- Exact algebraic gap behind the centered two-sample bound. -/
theorem midpoint_gap (a b d : ℤ) :
    (a+b)^4*((a+d)*(b+d)) - 4*(a+b+2*d)^2*a^2*b^2 =
      (a-b)^2*((a+b)^2*(a*b)+(d*(a+b)+d^2)*((a+b)^2+4*a*b)) := by ring

/-- Centering two positive selection sizes cannot decrease their product ratio. -/
theorem midpoint_pair {a b d : ℤ} (ha : 0<a) (hb : 0<b) (hd : 0≤d) :
    4*(a+b+2*d)^2*a^2*b^2 ≤ (a+b)^4*((a+d)*(b+d)) := by
  have hx : 0≤(a-b)^2*((a+b)^2*(a*b)+(d*(a+b)+d^2)*((a+b)^2+4*a*b)) := by positivity
  have h := midpoint_gap a b d
  omega

/-- Equality occurs exactly at a=b, for positive selection sizes. -/
theorem midpoint_pair_strict {a b d : ℤ} (ha : 0<a) (hb : 0<b) (hd : 0≤d)
    (hne : a≠b) :
    4*(a+b+2*d)^2*a^2*b^2 < (a+b)^4*((a+d)*(b+d)) := by
  have hab : 0<(a-b)^2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hne)
  have hx : 0<(a-b)^2*((a+b)^2*(a*b)+(d*(a+b)+d^2)*((a+b)^2+4*a*b)) := by positivity
  have h := midpoint_gap a b d
  omega

#print axioms midpoint_gap
#print axioms midpoint_pair
#print axioms midpoint_pair_strict
end WindmillMidpointCounting
