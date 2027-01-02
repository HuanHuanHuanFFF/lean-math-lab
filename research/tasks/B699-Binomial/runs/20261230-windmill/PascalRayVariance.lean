import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
set_option autoImplicit false
open scoped BigOperators
namespace Windmill.RayVariance

def center (n i:ℕ):ℤ := 2*(i:ℤ)+1-n

theorem central_sum (n:ℕ):∑ i∈Finset.range n,center n i=0 := by
 induction n with
 | zero => simp
 | succ n ih =>
   rw [Finset.sum_range_succ]
   have L (i:ℕ):center (n+1) i=center n i-1:=by simp [center];ring
   simp_rw [L]
   rw [Finset.sum_sub_distrib,ih]
   simp [center]
   ring

theorem central_sq (n:ℕ):
  3*(∑ i∈Finset.range n,(center n i)^2)+(n:ℤ)=(n:ℤ)^3 := by
 induction n with
 | zero => simp
 | succ n ih =>
   rw [Finset.sum_range_succ]
   have L (i:ℕ): (center (n+1) i)^2=(center n i)^2-2*center n i+1:=by
     simp only [center,Nat.cast_add,Nat.cast_one];ring
   simp_rw [L];rw [Finset.sum_add_distrib,Finset.sum_sub_distrib,←Finset.mul_sum,central_sum]
   simp only [mul_zero,sub_zero,Finset.sum_const,Finset.card_range,nsmul_eq_mul,mul_one]
   have E:center n n=(n:ℤ)+1:=by unfold center;ring
   rw [E,Nat.cast_succ];nlinarith

theorem split_center (a D i t:ℕ):
 center (a*D) (i*D+t)=(D:ℤ)*center a i+center D t:=by
 simp only [center,Nat.cast_mul,Nat.cast_add];ring

theorem conditional_sum (a D t:ℕ):
 (∑ i∈Finset.range a,center (a*D) (i*D+t))=(a:ℤ)*center D t:=by
 simp_rw [split_center]
 rw [Finset.sum_add_distrib,←Finset.mul_sum,central_sum];simp

/-- Exact discrete numerator for the covariance of two fractional parts
with independent outer residues and the same fine subdivision digit. -/
theorem shared_subcell (a b D:ℕ):
  3*(∑ t∈Finset.range D,
      (∑ i∈Finset.range a,center (a*D) (i*D+t))*
      (∑ j∈Finset.range b,center (b*D) (j*D+t)))+
       (a:ℤ)*b*D=(a:ℤ)*b*(D:ℤ)^3 := by
 simp_rw [conditional_sum]
 have E (t:ℕ):(a:ℤ)*center D t*((b:ℤ)*center D t)=(a:ℤ)*b*(center D t)^2:=by ring
 simp_rw [E];rw [←Finset.mul_sum]
 have eq:=congrArg (fun u:ℤ => (a:ℤ)*b*u) (central_sq D)
 linear_combination eq

theorem extremal (a c Q:ℕ) (ha:0<a) (hc:0<c) (hQ:0<Q) (hs:Q≤a+c):
 Q-1≤a*c ∧ (Q-1=a*c ↔ Q=a+c ∧ (a=1 ∨ c=1)) := by
 obtain ⟨x,rfl⟩:=Nat.exists_eq_succ_of_ne_zero (by omega:a≠0)
 obtain ⟨y,rfl⟩:=Nat.exists_eq_succ_of_ne_zero (by omega:c≠0)
 simp only [Nat.succ_mul,Nat.mul_succ,Nat.succ_eq_add_one]
 constructor
 · omega
 · constructor
   · intro h
     have z:x*y=0:=by omega
     rcases Nat.mul_eq_zero.mp z with e|e <;> omega
   · rintro ⟨h,e|e⟩
     · have z:x=0:=by omega
       subst x;simp at *;omega
     · have z:y=0:=by omega
       subst y;simp at *;omega

theorem runner_product (a c:ℕ) (ha:2≤a) (hc:a≤c):
 2*(a+c-2)≤a*c := by
 obtain ⟨x,hx⟩:=Nat.exists_eq_add_of_le ha
 obtain ⟨y,hy⟩:=Nat.exists_eq_add_of_le (ha.trans hc)
 subst a;subst c
 simp only [Nat.add_mul,Nat.mul_add]
 omega
#print axioms central_sum
#print axioms central_sq
#print axioms shared_subcell
#print axioms extremal
#print axioms runner_product
end Windmill.RayVariance