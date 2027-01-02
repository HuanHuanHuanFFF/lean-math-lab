import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Int.ModEq
set_option autoImplicit false
namespace Windmill.CubicRationalCorridors
/-- Polarized third Newton identity; coefficients are six times the original
binomial orbit weights, so no divisions or truncating subtraction occur. -/
theorem polarized (j c v w : ℤ) :
 j*(j-1)*(j-2)*v^3 + 3*j*(j-1)*c*v^2*w +
 3*j*c*(c-1)*v*w^2 + c*(c-1)*(c-2)*w^3 =
 (j*v+c*w)^3 - 3*(j*v+c*w)*(j*v^2+c*w^2) + 2*(j*v^3+c*w^3) := by ring
theorem direction (a b j c : ℤ) : j*(b-a)+c*(-a)=b*j-a*(j+c) := by ring
def label (a b r : ℤ) := (b*r-a)*(b*r-a-b)
def roots (a b l x : ℤ) := (x-l*label a b 0)*(x-l*label a b 1)*(x-l*label a b 2)
theorem third_row_value (a b l : ℤ) :
 roots a b l (l*a*(b-a)) = 8*l^3*a^3*(b-a)^3 := by unfold roots label; ring
theorem label_gaps (a b : ℤ) :
 label a b 0-label a b 1=2*a*b ∧ label a b 2-label a b 0=2*b*(b-2*a) := by
 unfold label;constructor <;> ring
theorem integer_shift (a b j k : ℤ) :
 (b*j-a*k)*(b*(j-1)-a*k)-b^2*j*(j-1) =
 k*(a^2*k-a*b*(2*j-1)) := by ring
theorem uniform_margin (x : ℝ) (hx : 8 ≤ x) :
 x^2*(1/2:ℝ)+x^2/8 < (x-1)*(x-2) := by
 nlinarith [sq_nonneg (x-8)]
#print axioms polarized
#print axioms direction
#print axioms third_row_value
#print axioms label_gaps
#print axioms integer_shift
#print axioms uniform_margin
end Windmill.CubicRationalCorridors
