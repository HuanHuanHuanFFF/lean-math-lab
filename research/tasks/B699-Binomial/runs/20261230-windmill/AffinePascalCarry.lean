import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
set_option autoImplicit false
open scoped BigOperators
namespace Windmill.AffineCarry

private theorem digit_sum (p : ℕ) [NeZero p] :
    (∑ x : ZMod p, x.val) = p*(p-1)/2 := by
  cases p with
  | zero => exact False.elim (NeZero.ne 0 rfl)
  | succ p =>
    change (∑ x : Fin (p+1), (x:ℕ)) = _
    rw [Fin.sum_univ_eq_sum_range (fun i => i), Finset.sum_range_id]

private theorem perm_sum (p : ℕ) [Fact p.Prime] (a b : ZMod p) (ha:a≠0) :
   (∑ x : ZMod p, (a*x+b).val) = p*(p-1)/2 := by
  calc _ = ∑ x : ZMod p, x.val :=
     ((Equiv.mulLeft₀ a ha).trans (Equiv.addRight b)).sum_comp ZMod.val
       _ = _ := digit_sum _

/-- Entire one-place transition count, including incoming carry 0/1.
Both digit inputs use the *same* variable z; no product-independence assumption. -/
theorem affine_transition (p : ℕ) [Fact p.Prime] (a b u v : ZMod p)
    (ha:a≠0) (hb:b≠0) (hab:a+b≠0) (c:ℕ) (hc:c≤1) :
    p * (∑ z : ZMod p,
      if p ≤ (a*z+u).val + (b*z+v).val + c then 1 else 0) =
    p*(p-1)/2 + p*c := by
  let f := fun z : ZMod p => a*z+u
  let g := fun z : ZMod p => b*z+v
  let h := fun z : ZMod p => (a+b)*z+(u+v+(c : ZMod p))
  have carry z :
      (f z).val + (g z).val + c =
       (h z).val + p * (if p ≤ (f z).val+(g z).val+c then 1 else 0) := by
    have eq : h z = f z + g z + (c : ZMod p) := by dsimp [h,f,g];ring
    have mod : (h z).val = ((f z).val+(g z).val+c)%p := by
      rw [eq,ZMod.val_add,ZMod.val_add,ZMod.val_natCast,Nat.mod_add_mod,Nat.add_mod_mod]
    rw [mod]
    have h1:=(f z).val_lt
    have h2:=(g z).val_lt
    split_ifs with e
    · rw [Nat.mod_eq_sub_mod e,Nat.mod_eq_of_lt (by omega)]
      simp;omega
    · rw [Nat.mod_eq_of_lt (by omega)]
      simp
  have sums := Finset.sum_congr (rfl : (Finset.univ : Finset (ZMod p)) = Finset.univ) (fun z _ => carry z)
  simp only [Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,ZMod.card,
    nsmul_eq_mul,←Finset.mul_sum] at sums
  have h1:=perm_sum p a u ha
  have h2:=perm_sum p b v hb
  have h3:=perm_sum p (a+b) (u+v+(c:ZMod p)) hab
  change (∑ z, (f z).val) = _ at h1
  change (∑ z, (g z).val) = _ at h2
  change (∑ z, (h z).val) = _ at h3
  rw [h1,h2,h3] at sums
  dsimp only [f,g] at sums
  simp only [Nat.cast_id] at sums
  exact (Nat.add_left_cancel (by simpa only [Nat.add_assoc] using sums)).symm

theorem exact_count (p : ℕ) [Fact p.Prime] (even_pred : 2 ∣ p-1)
    (a b u v : ZMod p) (ha:a≠0) (hb:b≠0) (hab:a+b≠0) (c:ℕ) (hc:c≤1) :
    (∑ z : ZMod p, if p ≤ (a*z+u).val + (b*z+v).val + c then 1 else 0)
      = (p-1)/2+c := by
  have eq := affine_transition p a b u v ha hb hab c hc
  rw [Nat.mul_div_assoc p even_pred, ←Nat.mul_add] at eq
  exact Nat.eq_of_mul_eq_mul_left (Fact.out : p.Prime).pos eq

#print axioms exact_count
#print axioms affine_transition
end Windmill.AffineCarry