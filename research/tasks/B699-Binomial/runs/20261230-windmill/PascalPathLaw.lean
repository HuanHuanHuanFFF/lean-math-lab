import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PascalPathLaw
open scoped BigOperators
/-- One-state observables as functions of the two possible incoming borrow bits. -/
def mix (m : ℝ) (f : Bool → ℝ) : ℝ := (1-m)*f false+m*f true
def bit (b : Bool) : ℝ := if b then 1 else 0
def y (m : ℝ) (b : Bool) : ℝ := bit b-m
def transit (mi mj a : ℝ) (f : Bool → ℝ) (b : Bool) : ℝ :=
  mix (mj+a*y mi b) f
def var (m : ℝ) := m*(1-m)
theorem propagate (mi mj : ℝ) (a : ℝ) (b : Bool) :
    transit mi mj a (y mj) b=a*y mi b := by
  cases b <;> simp [transit,mix,y,bit] <;> ring
theorem four_centered (mi mj mk ml a b c : ℝ) :
    mix mi (fun i => y mi i * transit mi mj a (fun j => y mj j *
      transit mj mk b (fun k => y mk k * transit mk ml c (y ml) k) j) i) =
    a*b*c*(1-2*mk)*(1-2*mj)*var mi + a*c*var mi*var mk := by
  simp [transit,mix,y,bit,var]
  ring
theorem telescoping (α : ℝ) (z : ℕ → ℝ) (k L : ℕ) :
    (1-α)*(∑ i ∈ Finset.range L, z (k+i+1)) =
      (∑ i ∈ Finset.range L, (z (k+i+1)-α*z (k+i))) + α*(z k-z (k+L)) := by
  induction L with
  | zero => simp
  | succ L ih =>
    rw [Finset.sum_range_succ,Finset.sum_range_succ,mul_add,ih,Nat.add_succ,Nat.succ_eq_add_one]
    generalize (∑ i ∈ Finset.range L, (z (k+i+1)-α*z (k+i))) = S
    ring
#print axioms propagate
#print axioms four_centered
#print axioms telescoping
end Windmill.PascalPathLaw