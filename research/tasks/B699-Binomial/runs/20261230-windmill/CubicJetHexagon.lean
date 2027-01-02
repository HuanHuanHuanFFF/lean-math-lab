import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

set_option autoImplicit false
namespace Windmill.CubicJetHexagon
open Polynomial

/-- Bezout's two restrictions leave at most three and two units of row
deficiency, respectively, per unit of excess degree. -/
theorem forced_rows (m d s a b : ℤ) (hd : d ≤ 2*m+s)
    (hl : 2*(m-a) ≤ d-a-b) (hr : 3*(m-b) ≤ d-a-b) :
    m-3*s ≤ a ∧ m-2*s ≤ b ∧ d-a-b ≤ 6*s := by omega

def roots (n : ℤ) (i j k u v w : ℕ) : Multiset ℤ :=
  Multiset.replicate i (n-1) + Multiset.replicate j 0 +
  Multiset.replicate k (2*(n-1)) + Multiset.replicate u 1 +
  Multiset.replicate v (2-n) + Multiset.replicate w n

/-- Actual row-restricted connector polynomials, not just the hexagon count. -/
theorem row_nextCoeff (n : ℤ) (s i j k u v w : ℕ)
    (hi : i+u=2*s) (hj : j+v=2*s) (hk : k+w=2*s) (h : i+j+k=3*s) :
    (((roots n i j k u v w).map fun x : ℤ => X-C x).prod).nextCoeff = -3*s*n := by
  have ai : (i : ℤ)+u=2*s := by exact_mod_cast hi
  have aj : (j : ℤ)+v=2*s := by exact_mod_cast hj
  have ak : (k : ℤ)+w=2*s := by exact_mod_cast hk
  have ah : (i : ℤ)+j+k=3*s := by exact_mod_cast h
  rw [multiset_prod_X_sub_C_nextCoeff]
  simp [roots]
  linear_combination -ai + (n-2)*aj - n*ak - (n-2)*ah

#print axioms forced_rows
#print axioms row_nextCoeff
end Windmill.CubicJetHexagon
