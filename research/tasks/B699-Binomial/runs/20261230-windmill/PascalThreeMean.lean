import PascalThreeShift
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem split_paths (f : List Bool → ℕ) (m : ℕ) :
   (∑ l ∈ paths (m+1),f l)=
   (∑ l ∈ paths m, f (false::l)) + ∑ l ∈ paths m, f (true::l) := by
  rw [paths, sum_union (by
    apply disjoint_left.mpr
    intro l h g
    obtain ⟨l₁,_,rfl⟩:=mem_image.mp h
    obtain ⟨l₂,_,eq⟩:=mem_image.mp g
    simp at eq)]
  rw [sum_image (by intro x hx y hy h;simpa using h),sum_image (by intro x hx y hy h;simpa using h)]

private def mass (b : Bool) (m : ℕ) := ∑ l ∈ paths m,weight b l
private def moment (b : Bool) (m : ℕ) := ∑ l ∈ paths m,l.count true * weight b l

private theorem norm_mass (b : Bool) (m : ℕ) : mass b m=3^m := by
  have z:=low_test (fun _=>1) 2 0 m (by decide) b
  simpa [mass] using z.symm

private theorem moment0 (m : ℕ) :
  moment false (m+1)=2*moment false m + moment true m + 3^m := by
  unfold moment
  rw [split_paths]
  have hw : (∑ l ∈ paths m, weight true l)=3^m := norm_mass true m
  simp [weight,add_mul,Nat.mul_left_comm _ 2,Finset.sum_add_distrib,←mul_sum,hw,add_assoc]
  
private theorem moment1 (m : ℕ) :
  moment true (m+1)=moment false m + 2*moment true m + 2*3^m := by
  unfold moment
  rw [split_paths]
  have hw : (∑ l ∈ paths m, weight true l)=3^m := norm_mass true m
  simp [weight,add_mul,Nat.mul_left_comm _ 2,Finset.sum_add_distrib,←mul_sum,hw,add_assoc]
  exact Nat.mul_add ..
  

private theorem moment_value (m : ℕ) :
  4*moment false m+3^m=2*m*3^m+1 ∧
  4*moment true m+1=(2*m+1)*3^m := by
  induction m with
  | zero => simp [moment,paths,weight]
  | succ m ih =>
    rw [moment0,moment1,pow_succ']
    obtain ⟨a,b⟩:=ih
    constructor <;> nlinarith

theorem full_shift_mean (m q r : ℕ) (hr:r<3^m) :
  4*total m (3^m*q+r)+3^m=2*m*3^m+1+4*excess (3^m) q r := by
  have t : total m 0=moment false m := by
    unfold total moment
    calc
      _=∑ j∈range (3^m),lowCount (2*j+0) j false m := by
        apply sum_congr rfl;intro j hj;apply val_low (by omega)
        rw [pow_succ'];have :=mem_range.mp hj;omega
      _=_ := low_test id _ _ _ (by decide) _
  rw [shift_total _ _ _ hr,t]
  have h:=(moment_value m).1
  omega

#print axioms full_shift_mean
end Windmill.ThreeColors