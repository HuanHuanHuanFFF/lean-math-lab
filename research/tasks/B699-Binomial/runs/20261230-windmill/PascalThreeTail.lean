import PascalThreeValuation
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

def lowCount (n j : ℕ) (b : Bool) (m : ℕ) := ∑ i ∈ range m, wrap n j b i
theorem actual_length (n j : ℕ) (b : Bool) (m : ℕ) : (actual n j b m).length=m := by
  induction m generalizing n j b with
  | zero => rfl
  | succ m ih => simp [actual,ih]
theorem actual_match (n j : ℕ) (b : Bool) (m : ℕ) : matchPath n j b (actual n j b m)=1 := by
  rw [match_actual,actual_length];simp
theorem actual_count (n j : ℕ) (b : Bool) (m : ℕ) :
    (actual n j b m).count true=lowCount n j b m := by
  have q:=path_counts_wraps n j b _ (actual_match n j b m)
  rw [actual_length] at q;exact q
theorem val_low {n j m : ℕ} (hj:j≤n) (hn:n<3^(m+1)) :
    padicValNat 3 (n.choose j)=lowCount n j false m := by
  have q:=fixed_three_valuation n j (actual n j false m) hj (by simpa only [actual_length] using hn)
    (actual_match n j false m)
  exact q.trans (actual_count ..)

private theorem tail_digit (n j m t : ℕ) (hj:j<3^m) :
    wrap n j false (m+t)= if n%(3^m)<j ∧ 3^(t+1) ∣ n/(3^m) then 1 else 0 := by
  let L:=3^m
  let W:=3^(t+1)
  have lpos : 0<L:=pow_pos (by decide) _
  have wpos : 0<W:=pow_pos (by decide) _
  have p : 3^(m+t+1)=L*W := by dsimp [L,W];rw [←pow_add];congr 1
  have jlt : j<L*W := lt_of_lt_of_le hj (by have t:=Nat.mul_le_mul_left L (show 1≤W by omega);simpa using t)
  unfold wrap;rw [p,Nat.mod_eq_of_lt jlt,Nat.mod_mul];simp only [bit,Bool.false_eq_true,if_false,add_zero]
  simp only [Nat.dvd_iff_mod_eq_zero]
  change (if n%L+L*(n/L%W)<j then 1 else 0)=if n%L<j ∧ n/L%W=0 then 1 else 0
  by_cases k : (n/L)%W=0
  · simp [k]
  · have big : L≤L*((n/L)%W) := by
      have h:=Nat.mul_le_mul_left L (show 1≤(n/L)%W by omega);simpa using h
    change (if n%L+L*(n/L%W)<j then 1 else 0)=if n%L<j ∧ n/L%W=0 then 1 else 0
    split_ifs <;> omega

/-- All higher borrows on a short column are a single terminal run. The run
length is the valuation at the FIXED prime 3 of the high part of the row.
No primality search, no variable modulus. -/
theorem val_tail {n j m : ℕ} (hj:j≤n) (jl:j<3^m) :
    padicValNat 3 (n.choose j) = lowCount n j false m +
       (if n%(3^m)<j then padicValNat 3 (n/3^m) else 0) := by
  let B:=Nat.log 3 n+1
  have nsmall : n<3^B := Nat.lt_pow_succ_log_self (by decide) _
  have sbig : n<3^(m+B+1) := nsmall.trans_le (Nat.pow_le_pow_right (by decide) (by omega))
  rw [val_low hj sbig]
  unfold lowCount;rw [sum_range_add]
  congr 1
  simp_rw [tail_digit n j m _ jl]
  by_cases h : n%(3^m)<j
  · simp only [h,true_and,if_true]
    have hi : 0<n/3^m := Nat.div_pos (by by_contra! z;rw [Nat.mod_eq_of_lt z] at h;omega)
      (pow_pos (by decide) _)
    have lg : n/3^m<3^(B+1) := (Nat.div_le_self _ _).trans_lt
      (nsmall.trans_le (Nat.pow_le_pow_right (by decide) (by omega)))
    rw [←Nat.factorization_def _ (by decide : Nat.Prime 3),Nat.factorization_eq_card_pow_dvd_of_lt
      (by decide) hi lg,Finset.card_filter,sum_Ico_eq_sum_range]
    simp [Nat.add_comm 1]
  · simp [h]

#print axioms val_tail
end Windmill.ThreeColors