import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
set_option autoImplicit false
namespace Windmill.PascalJointLaw
open scoped BigOperators
theorem one_partition {ι κ : Type*} (I : Finset ι) (J : Finset κ)
    (w : ι → κ → ℂ) (a : ι → ℂ) (b : ι → κ → ℂ) (c : ℂ)
    (bound : ∀i∈I, ‖a i‖≤1) :
    ‖(∑ i ∈ I, ∑ j ∈ J, w i j*a i*b i j) -
      (∑ i ∈ I, ∑ j ∈ J, w i j*a i)*c‖ ≤
      ∑ i ∈ I, ‖∑ j ∈ J, w i j*(b i j-c)‖ := by
  have eq : (∑ i ∈ I, ∑ j ∈ J, w i j*a i*b i j) -
      (∑ i ∈ I, ∑ j ∈ J, w i j*a i)*c =
      ∑ i ∈ I, a i*(∑ j ∈ J, w i j*(b i j-c)) := by
    rw [Finset.sum_mul,←Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro i hi
    rw [Finset.sum_mul,←Finset.sum_sub_distrib,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro j hj;ring
  rw [eq]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum ?_)
  intro i hi
  rw [norm_mul]
  simpa using mul_le_mul_of_nonneg_right (bound i hi) (norm_nonneg (∑ j ∈ J, w i j*(b i j-c)))

def chain (c : ℕ → ℂ) : ℕ → ℂ
  | 0 => 1
  | k+1 => chain c k*c k
theorem cumulative (z c : ℕ → ℂ) (e : ℕ → ℝ) (z0:z 0=1)
    (ec:∀i,‖c i‖≤1) (ez:∀i,‖z (i+1)-z i*c i‖≤e i) (n : ℕ) :
    ‖z n-chain c n‖≤∑i∈Finset.range n,e i := by
  induction n with
  | zero => simp [chain,z0]
  | succ n ih =>
    have id : z (n+1)-chain c n*c n=(z (n+1)-z n*c n)+(z n-chain c n)*c n := by ring
    rw [chain,id,Finset.sum_range_succ]
    calc
      _ ≤ ‖z (n+1)-z n*c n‖+‖(z n-chain c n)*c n‖ := norm_add_le _ _
      _ ≤ e n + ‖z n-chain c n‖ := by
        rw [norm_mul];exact add_le_add (ez n) (by simpa using mul_le_mul_of_nonneg_left (ec n) (norm_nonneg _))
      _ ≤ _ := by linarith
#print axioms one_partition
#print axioms cumulative
end Windmill.PascalJointLaw