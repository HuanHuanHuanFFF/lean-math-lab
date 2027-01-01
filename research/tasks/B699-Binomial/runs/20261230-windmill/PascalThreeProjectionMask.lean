import Mathlib.RingTheory.Polynomial.Cyclotomic.Roots
import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
set_option autoImplicit false
open Polynomial Finset
namespace Windmill.ThreeProjection

private theorem derivative_one_Xn (n : ℕ) :
    (derivative (X^n : ℤ[X])).eval 1=n := by
  simp [derivative_X_pow]

private theorem phi_pair (k : ℕ) :
  (cyclotomic (3^(k+1)) ℤ).eval 1=3 ∧
  (derivative (cyclotomic (3^(k+1)) ℤ)).eval 1=3*(3^k:ℕ) := by
  rw [cyclotomic_prime_pow_eq_geom_sum (by decide:Nat.Prime 3)]
  simp only [Finset.sum_range_succ,Finset.sum_range_zero,zero_add,←pow_mul]
  constructor
  · simp
  · simp [derivative_one_Xn];ring

/-- A simple ternary first-moment obstruction simultaneously rules out
every nontrivial 3-power root of the integer digit mask. -/
theorem no_three_root {K : Type*} [Field K] [CharZero K] (f:ℤ[X]) (k : ℕ)
    (nonzero:¬(3:ℤ)∣(derivative f).eval 1) {z:K} (prim:IsPrimitiveRoot z (3^(k+1))) :
    aeval z f≠0 := by
  intro zero
  have pos:0<3^(k+1):=pow_pos (by decide) _
  have dvd:cyclotomic (3^(k+1)) ℤ ∣ f := by
    rw [cyclotomic_eq_minpoly prim pos]
    exact minpoly.isIntegrallyClosed_dvd (prim.isIntegral pos) zero
  obtain ⟨g,rfl⟩:=dvd
  obtain ⟨a,b⟩:=phi_pair k
  apply nonzero
  rw [derivative_mul,eval_add,eval_mul,eval_mul,b,a]
  exact ⟨(3^k:ℕ)*g.eval 1+(derivative g).eval 1,by push_cast;ring⟩

/-- The shift by 2a removes all negative exponents without changing the
vanishing at any unit. The six terms are the six allowed Pascal digit pairs. -/
noncomputable def mask (a : ℕ) : ℤ[X] :=
 X^(2*a)+X^(2*a+1)+X^(a+1)+X^(2*a+2)+X^(a+2)+X^2

theorem mask_derivative (a : ℕ) :
    (derivative (mask a)).eval 1=8*((a:ℤ)+1) := by
  unfold mask
  simp only [map_add,eval_add,derivative_one_Xn]
  push_cast;ring

theorem slope_mask_nonzero {K : Type*} [Field K] [CharZero K] (a k : ℕ)
    (unbalanced:a%3≠2) {z:K} (prim:IsPrimitiveRoot z (3^(k+1))) :
  aeval z (mask a)≠0 := by
  apply no_three_root _ k _ prim
  rw [mask_derivative]
  omega

#print axioms no_three_root
#print axioms slope_mask_nonzero
end Windmill.ThreeProjection