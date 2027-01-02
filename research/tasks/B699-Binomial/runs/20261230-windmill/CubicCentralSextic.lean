import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Lemmas
import Mathlib.Data.Nat.Sqrt
set_option autoImplicit false
namespace Windmill.CubicCentralSextic
def F (n y : ℤ) := (y-3*n+2)*((y+n-2)*(y-3*n+2)+4*(n-2)*(n-1)^2)
theorem split_center (s v : ℤ) :
 F (2+s) (s^2*v^2) =
 (s^2*v^2-3*s-4)*s^2*((s*v^2+1)*(s*v^2-3)-4*v^2+8+4*s) := by unfold F;ring
theorem split_outer (s v : ℤ) :
 F (2+s) (4+s*v) =
 s^2*(v-3)*((4+s*v+s)*(v-3)+4*(s+1)^2) := by unfold F;ring
def G (k y : ℚ) := y^3-2*y^2-(5*k+4)*y+k^2+10*k+8
theorem square_identity (k z x : ℚ) :
 (k*z-2*(x-3))^2-(x-3)^2*(4+k*(x+1))=
 k*(k*z^2-(x-3)^2*(x+1)-4*z*(x-3)) := by ring
theorem curve_identity (k y : ℚ) :
 (((y+2)*(y^2-4-4*k)+k^2)*(y^2-4-k)+k^3)=(y+2)^2*G k y := by unfold G;ring
theorem cubic_discriminant (k : ℚ) :
 let a := (-2:ℚ);let b:=-(5*k+4);let c:=k^2+10*k+8
 a^2*b^2-4*b^3-4*a^3*c-27*c^2+18*a*b*c =
 -k^2*(27*k^2-140*k-144) := by ring
theorem parameters_nonsingular (k : ℚ) (hk:k≠0) :
 -k^2*(27*k^2-140*k-144)≠0 := by
 have h13 : ¬ IsSquare (13:ℚ) := by
   change ¬ IsSquare ((13:ℕ):ℚ)
   rw [Rat.isSquare_natCast_iff]
   rintro ⟨m, hm⟩
   by_cases h : m ≤ 3
   · nlinarith [Nat.mul_self_le_mul_self h]
   · have h4 : 4 ≤ m := by omega
     nlinarith [Nat.mul_self_le_mul_self h4]
 intro h
 have hq : 27*k^2-140*k-144=0 := (mul_eq_zero.mp h).resolve_left (neg_ne_zero.mpr (pow_ne_zero 2 hk))
 apply h13
 refine ⟨(27*k-70)/26, ?_⟩
 nlinarith
#print axioms split_center
#print axioms split_outer
#print axioms square_identity
#print axioms curve_identity
#print axioms cubic_discriminant
#print axioms parameters_nonsingular
end Windmill.CubicCentralSextic
