import PascalThreeRepunit
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem splitQ (g : ℕ→ℕ) (Q w : ℕ) :
  (∑ j∈range (Q*w),g j)=∑ v∈range w,∑ r∈range Q,g (Q*v+r) := by
  induction w with
  | zero => simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

def supportCount (a e N : ℕ):=∑ j∈range N,line a e j

theorem power_recur {d : ℕ} (hd:0<d) (e m : ℕ) (ee:e≤2) :
    supportCount (3^d) e ((3^d)^(m+1)) =
      ∑ r ∈ range (e+1),supportCount (3^d) r ((3^d)^m) := by
  let Q:=3^d
  have qb:2<Q := by
    have :=Nat.pow_le_pow_right (n:=3) (by decide) (show 1≤d by omega)
    dsimp [Q];omega
  unfold supportCount
  rw [pow_succ' (3^d),splitQ,sum_comm]
  have loc (r : ℕ) (rr:r<Q) :
    (∑ v∈range (Q^m),line Q e (Q*v+r)) =
        if r≤e then (∑ v∈range (Q^m),line Q r v) else 0 := by
      have a:=sum_congr (s₁:=range (Q^m)) rfl (fun v _ => lag_block d e v r (by change e<Q;omega) rr)
      change (∑ v∈range (Q^m),line Q e (Q*v+r))=_ at a
      rw [a,←sum_mul]
      by_cases h:r≤e
      · have v:nz e r=1:=by interval_cases e <;> interval_cases r <;> decide
        simp [h,v,Q]
      · simp [h,nz,Nat.choose_eq_zero_of_lt (by omega :e<r)]
  rw [sum_congr rfl (fun r hr=>loc r (mem_range.mp hr)),←sum_filter]
  congr 1
  ext r;simp;omega

theorem power_small_profile {d : ℕ} (hd:0<d) (m : ℕ) :
    supportCount (3^d) 0 ((3^d)^m)=1 ∧
    supportCount (3^d) 1 ((3^d)^m)=m+1 ∧
    supportCount (3^d) 2 ((3^d)^m)=(m+2).choose 2 := by
  induction m with
  | zero=>simp [supportCount,line,nz]
  | succ m ih=>
    rw [power_recur hd 0 m (by decide),power_recur hd 1 m (by decide),power_recur hd 2 m (by decide)]
    obtain ⟨a,b,c⟩:=ih
    simp only [sum_range_succ,sum_range_zero,zero_add,a,b,c]
    rw [Nat.choose_succ_succ (m+2) 1,Nat.choose_one_right]
    rw [show Nat.succ 1=2 by decide]
    constructor; · trivial
    constructor <;> omega

#print axioms power_small_profile
end Windmill.ThreeColors