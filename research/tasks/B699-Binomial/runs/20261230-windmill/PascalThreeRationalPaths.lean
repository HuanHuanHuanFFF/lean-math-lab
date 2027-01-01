import PascalThreeBorrow
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

/-- Opposite nonzero ternary residues. Equivalently, neither affine coordinate
step nor their difference vanishes modulo 3. -/
def opposite (a b : ℕ) := (a%3=2 ∧ b%3=1) ∨ (a%3=1 ∧ b%3=2)

private def raySel (a b e f r : ℕ) (start stop : Bool) :=
  if (decide ((a*r+e)%3 < (b*r+f)%3+bit start) : Bool)=stop then 1 else 0

private theorem ray_mult (a b e f : ℕ) (hop:opposite a b) (start stop : Bool) :
  raySel a b e f 0 start stop+raySel a b e f 1 start stop+raySel a b e f 2 start stop=
  if start=stop then 2 else 1 := by
  unfold opposite at hop
  cases start <;> cases stop <;>
    simp only [raySel,bit,mul_zero,mul_one,zero_add,Bool.false_eq_true,
      Bool.true_eq_false,if_true,if_false,decide_eq_true_eq,decide_eq_false_iff_not] <;>
    split_ifs <;> omega

private theorem split_ray_path (a b e f v r : ℕ) (start stop : Bool) (rest : List Bool) :
    matchPath (a*(3*v+r)+e) (b*(3*v+r)+f) start (stop::rest)=
    raySel a b e f r start stop * matchPath (a*v+(a*r+e)/3) (b*v+(b*r+f)/3) stop rest := by
  have form (a e : ℕ) : a*(3*v+r)+e=3*(a*v)+(a*r+e) := by ring
  simp only [matchPath,raySel,borrow,form,Nat.mul_add_mod_self_left,Nat.mul_add_div (by decide : 0<3)]
  split_ifs <;> simp

theorem rational_path_law (a b e f : ℕ) (hop:opposite a b) (start : Bool) (l : List Bool) :
   (∑ k∈range (3^l.length), matchPath (a*k+e) (b*k+f) start l)=weight start l := by
  induction l generalizing e f start with
  | nil => simp [matchPath,weight]
  | cons stop l ih =>
    simp only [List.length_cons,pow_succ',sum_three]
    have zero (v : ℕ):=split_ray_path a b e f v 0 start stop l
    simp only [Nat.add_zero,Nat.mul_zero,Nat.zero_add] at zero
    simp_rw [zero,split_ray_path _ _ _ _ _ 1,split_ray_path _ _ _ _ _ 2]
    rw [sum_add_distrib,sum_add_distrib,←mul_sum,←mul_sum,←mul_sum,ih,ih,ih]
    unfold weight
    rw [←Nat.add_mul,←Nat.add_mul,ray_mult a b e f hop start stop]
    cases l <;> rfl

theorem rational_path_law_iff (a b : ℕ) :
  (∀ e f start l,(∑ k∈range (3^l.length),matchPath (a*k+e) (b*k+f) start l)=weight start l)
  ↔ opposite a b := by
  refine ⟨?_,fun hop e f start l=>rational_path_law a b e f hop start l⟩
  intro h
  have one:=h 0 0 false [false]
  simp only [List.length_cons,List.length_nil,zero_add,add_zero,pow_one] at one
  rw [show 3=2+1 by decide] at one
  simp only [sum_range_succ,sum_range_zero,zero_add,mul_zero,mul_one,add_zero,matchPath,
     borrow,bit,weight,Bool.false_eq_true,if_true,if_false,decide_eq_false_iff_not, mul_one] at one
  unfold opposite
  rw [Nat.mul_mod a 2 3,Nat.mul_mod b 2 3] at one
  generalize he : a%3=A at *
  generalize ht : b%3=B at *
  have ea:A<3:=by omega
  have eb:B<3:=by omega
  interval_cases A <;> interval_cases B <;> norm_num at *

#print axioms rational_path_law
#print axioms rational_path_law_iff
end Windmill.ThreeColors