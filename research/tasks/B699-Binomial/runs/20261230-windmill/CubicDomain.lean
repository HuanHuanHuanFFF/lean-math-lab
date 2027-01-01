import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.CubicDomain
/-- A rational majorant of the half-row cubic. The proof uses the tangent to the
convex function z³ at 26 n / 45. -/
theorem cubic_majorant {n j : ℝ} (hj : 0≤j) (h : 2*j≤n) :
    3*j*(n-j)*(n-2*j) ≤ (29/100)*n^3 := by
  let z:=n-2*j
  let q:=(26/45:ℝ)*n
  have zp : 0≤z := by dsimp [z]; linarith
  have np : 0≤n := by linarith
  have qp : 0≤q := by dsimp [q]; positivity
  have tang:=mul_nonneg (sq_nonneg (z-q)) (show 0≤z+2*q by linarith)
  have term:=mul_nonneg (sq_nonneg n) zp
  have vol:=pow_nonneg np 3
  have id : 3*j*(n-j)*(n-2*j)=(3/4)*(n^2*z-z^3) := by dsimp [z]; ring
  rw [id]
  dsimp [q] at tang
  nlinarith only [tang,term,vol]

theorem boxed_strict {n j d : ℝ} (hbig : 100<n) (hj : 3<j) (hl : 2*j≤n)
    (cut : 3*j≤d^3 ∨ 3*n≤10*d^3) :
    3*j*(n-j)*(n-2*j)<(n-1)*(n-2)*d^3 := by
  have np : 0<n := by linarith
  have pp : 0<3*j := by linarith
  have sp : 0<(n-1)*(n-2) := mul_pos (by linarith) (by linarith)
  rcases cut with cut|cut
  · have ca : (n-j)*(n-2*j)<(n-1)*(n-2) := by
      have h₁:=mul_nonneg (show 0≤j-1 by linarith) (show 0≤n-2*j by linarith)
      have h₂:=mul_pos (show 0<n-1 by linarith) (show 0<2*j-2 by linarith)
      nlinarith only [h₁,h₂]
    exact lt_of_lt_of_le (show 3*j*(n-j)*(n-2*j)<(n-1)*(n-2)*(3*j) by linarith only [mul_lt_mul_of_pos_left ca pp])
      (mul_le_mul_of_nonneg_left cut sp.le)
  · have u:=cubic_majorant (by linarith : 0≤j) hl
    have s : (29/100:ℝ)*n^3<(n-1)*(n-2)*(3*n/10) := by
      nlinarith only [mul_pos (sq_pos_of_pos np) (show 0<n-90 by linarith),np]
    exact lt_of_le_of_lt u (s.trans_le (mul_le_mul_of_nonneg_left (by linarith) sp.le))

#print axioms cubic_majorant
#print axioms boxed_strict
end Windmill.CubicDomain