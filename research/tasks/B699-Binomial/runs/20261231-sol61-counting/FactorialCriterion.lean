import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorial.BigOperators
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset

namespace WindmillFactorialCounting
open Finset

theorem linear_factor {n j r : ℕ} (hrow : j≤n) (hr : r≤j) :
    n*(j-r) ≤ j*(n-r) := by
  have hj := Nat.sub_add_cancel hr
  have hn := Nat.sub_add_cancel (hr.trans hrow)
  have h := Nat.mul_le_mul_right r hrow
  nlinarith only [congrArg (fun x : ℕ => n*x) hj,
    congrArg (fun x : ℕ => j*x) hn, h]

theorem square_factor {n j r : ℕ} (hrow : j≤n) (hr : r≤j) :
    n*(j-r)^2 ≤ j^2*(n-r) := by
  calc
    n*(j-r)^2 = (n*(j-r))*(j-r) := by ring
    _ ≤ (j*(n-r))*(j-r) := Nat.mul_le_mul_right _ (linear_factor hrow hr)
    _ ≤ (j*(n-r))*j := Nat.mul_le_mul_left _ (Nat.sub_le _ _)
    _ = j^2*(n-r) := by ring

theorem square_factor_strict {n j r : ℕ} (hrow : j≤n) (hr0 : 0<r) (hr : r<j) :
    n*(j-r)^2 < j^2*(n-r) := by
  calc
    n*(j-r)^2 = (n*(j-r))*(j-r) := by ring
    _ ≤ (j*(n-r))*(j-r) := Nat.mul_le_mul_right _ (linear_factor hrow hr.le)
    _ < (j*(n-r))*j := Nat.mul_lt_mul_of_pos_left (by omega) (Nat.mul_pos (by omega) (by omega))
    _ = j^2*(n-r) := by ring

/-- Falling-factorial comparison; i≥2 supplies a strictly smaller factor at r=1. -/
theorem falling_square_strict {n j i : ℕ} (hi : 2≤i) (hij : i≤j) (hrow : j≤n) :
    n^i*(j.descFactorial i)^2 < (j^2)^i*n.descFactorial i := by
  have h := Finset.prod_lt_prod (s:=range i)
    (f:=fun r => n*(j-r)^2) (g:=fun r => j^2*(n-r))
    (fun r hr => Nat.mul_pos (by omega) (pow_pos (by have := mem_range.mp hr; omega) _))
    (fun r hr => square_factor hrow (by have := mem_range.mp hr; omega))
    (by refine ⟨1, by simp; omega, square_factor_strict hrow (by omega) (by omega)⟩)
  simp only [prod_mul_distrib, prod_const, card_range] at h
  rw [Finset.prod_pow, ← Nat.descFactorial_eq_prod_range, ← Nat.descFactorial_eq_prod_range] at h
  exact h

/-- A purely combinatorial exact sufficient condition using factorials, not factors. -/
theorem square_factorial_criterion {n j i : ℕ} (hi : 2≤i) (hij : i≤j) (hrow : j≤n)
    (hcriterion : (j^2)^i≤n^i*i.factorial) :
    (j.choose i)^2<n.choose i := by
  have h := falling_square_strict hi hij hrow
  rw [Nat.descFactorial_eq_factorial_mul_choose, Nat.descFactorial_eq_factorial_mul_choose] at h
  have hle := Nat.mul_le_mul_right (i.factorial*n.choose i) hcriterion
  have hfinal : (n^i*i.factorial^2)*(j.choose i)^2 < (n^i*i.factorial^2)*n.choose i := by
    calc
      (n^i*i.factorial^2)*(j.choose i)^2 = n^i*(i.factorial*j.choose i)^2 := by ring
      _ < (j^2)^i*(i.factorial*n.choose i) := h
      _ ≤ (n^i*i.factorial)*(i.factorial*n.choose i) := hle
      _ = (n^i*i.factorial^2)*n.choose i := by ring
  exact Nat.lt_of_mul_lt_mul_left hfinal

#print axioms linear_factor
#print axioms square_factor
#print axioms square_factor_strict
#print axioms falling_square_strict
#print axioms square_factorial_criterion
end WindmillFactorialCounting
