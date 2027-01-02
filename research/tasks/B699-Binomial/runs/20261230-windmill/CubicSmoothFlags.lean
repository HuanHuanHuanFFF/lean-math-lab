import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

set_option autoImplicit false
namespace Windmill.CubicSmoothFlags
open scoped BigOperators

/-- Doubled leading polynomials come from actual residual degrees and the six
Hasse-jet multiplicities, with two axis lines and the diagonal removed. -/
def residual (s k b f : ℚ) : ℚ :=
  ((7*s-2*b-f+2)*(7*s-2*b-f+1)
    -(k-2*b-f)*(k-2*b-f+1)
    -2*(3*s-b)*(3*s-b+1)-2*(2*s-b)*(2*s-b+1)
    -(2*s-f)*(2*s-f+1))/2

def dim (s : ℚ) : ℚ := (19*s^2+9*s+2)/2

theorem residual_identity (s k b f : ℚ) :
    residual s k b f =
    dim s-k*(k+1)/2+2*b*(k-2*s-b)+f*(k-5*s)-f*(f+1)/2 := by
  unfold residual dim
  ring

/-- The two integer choices at a half-step give the same optimal axis gain. -/
theorem axis_pair (r : ℚ) :
    2*r*r + 2*(r-1)*r = 4*r^2-2*r := by ring

def quad (n : ℕ) (a b c : ℚ) : ℚ :=
  ∑ r ∈ Finset.range n, (a*(r:ℚ)^2+b*r+c)

theorem quad_formula (n : ℕ) (a b c : ℚ) :
    6*quad n a b c = a*(n:ℚ)*(n-1)*(2*n-1)+3*b*n*(n-1)+6*c*n := by
  induction n with
  | zero => simp [quad]
  | succ n ih =>
    unfold quad at *
    rw [Finset.sum_range_succ]
    push_cast
    linear_combination ih

def lineFlag (s : ℕ) : ℚ :=
  (s:ℚ)^3 + quad s (1/2) (6*s+3/2) (3*(s:ℚ)*(s+1)+1)

def originFlag (s : ℕ) : ℚ :=
  6*(s:ℚ)*dim s - quad (6*s) (1/2) (3/2) 1 +
    quad (2*s) 4 6 2 + quad s (1/2) (1/2) 0

theorem line_exact (s : ℕ) :
    6*lineFlag s=(s:ℚ)*(43*s^2+3*s+2) := by
  unfold lineFlag
  linear_combination quad_formula s (1/2) (6*s+3/2) (3*(s:ℚ)*(s+1)+1)

theorem origin_exact (s : ℕ) :
    6*originFlag s=(s:ℚ)*(191*s^2+78*s+19) := by
  have h₁:=quad_formula (6*s) (1/2) (3/2) 1
  have h₂:=quad_formula (2*s) 4 6 2
  have h₃:=quad_formula s (1/2) (1/2) 0
  push_cast at h₁ h₂
  unfold originFlag dim
  linear_combination -h₁+h₂+h₃

theorem height_balance (s : ℕ) (θ φ : ℚ) :
    6*(2*s*dim s-(2-θ)*lineFlag s-φ*originFlag s)=
    (s:ℚ)^3*(28+43*θ-191*φ)+s^2*(48+3*θ-78*φ)+s*(8+2*θ-19*φ) := by
  unfold dim
  linear_combination -(2-θ)*line_exact s-φ*origin_exact s

/-- A concrete family *inside* the old necessary fourth-root region.  Its
odd part is below the fifth root but strictly above the 7/37 power. -/
theorem named_row (m : ℕ) (hm : m ≠ 0) :
    ((2^13*3^2:ℕ)^m)^7 < ((3^2:ℕ)^m)^37 ∧
    ((3^2:ℕ)^m)^5 < (2^13*3^2:ℕ)^m := by
  have lo : (2^13*3^2:ℕ)^7 < (3^2:ℕ)^37 := by decide
  have hi : (3^2:ℕ)^5 < (2^13*3^2:ℕ) := by decide
  have commute (x a b : ℕ) : (x^a)^b = (x^b)^a := by
    rw [← pow_mul, ← pow_mul, Nat.mul_comm]
  rw [commute _ m 7,commute _ m 37,commute _ m 5]
  exact ⟨Nat.pow_lt_pow_left lo hm,Nat.pow_lt_pow_left hi hm⟩

#print axioms residual_identity
#print axioms quad_formula
#print axioms line_exact
#print axioms origin_exact
#print axioms height_balance
#print axioms named_row
end Windmill.CubicSmoothFlags
