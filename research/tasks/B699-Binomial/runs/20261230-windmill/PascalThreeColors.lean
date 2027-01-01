import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
/-! Exact counts of two colors of the ordinary Pascal array modulo the fixed number 3.
There is no parameter for choosing or searching for a modulus. -/
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
def nz (n j : ℕ) : ℕ := if n.choose j%3=0 then 0 else 1
def row (n : ℕ) : ℕ := ∑ j ∈ range (n+1), nz n j
def ctr (n : ℕ) : ℕ := if n%2=0 then nz n (n/2) else 0
def low (n : ℕ) : ℕ := ∑ j ∈ range (n/2+1), nz n j
def miss (n : ℕ) : ℕ := ∑ j ∈ range (n/2+1), if j<4 then 0 else nz n j
def hit (n : ℕ) : ℕ := ∑ j ∈ range (n/2+1), if 4≤j ∧ n.choose j%3=0 then 1 else 0

theorem nz_digit (v w s t : ℕ) (hs : s<3) (ht : t<3) :
    nz (3*v+s) (3*w+t) = if t≤s then nz v w else 0 := by
  have a:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=3*v+s) (k:=3*w+t) (p:=3)
  have ar : (3*v+s)%3=s := by omega
  have br : (3*w+t)%3=t := by omega
  have aq : (3*v+s)/3=v := by omega
  have bq : (3*w+t)/3=w := by omega
  rw [ar,br,aq,bq] at a
  change (3*v+s).choose (3*w+t)%3=(s.choose t*v.choose w)%3 at a
  unfold nz
  rw [a,Nat.mul_mod]
  interval_cases s <;> interval_cases t <;> norm_num [Nat.choose]
  have dd : v.choose w%3≤2 := by omega
  split_ifs <;> omega

theorem sum_three (f : ℕ → ℕ) (L : ℕ) :
    ∑ n ∈ range (3*L), f n =
      ∑ v ∈ range L, (f (3*v)+f (3*v+1)+f (3*v+2)) := by
  induction L with
  | zero => simp
  | succ L ih =>
      rw [Nat.mul_succ, show 3*L+3=(3*L+2)+1 by omega, sum_range_succ,sum_range_succ,
          sum_range_succ,sum_range_succ,ih]; omega

theorem padded_row (n T : ℕ) (h : n<T) : (∑ j ∈ range T, nz n j)=row n := by
  unfold row
  symm
  apply sum_subset_zero_on_sdiff (by apply range_mono; omega) <;> intro j hj
  · simp only [mem_sdiff,mem_range] at hj
    simp [nz,Nat.choose_eq_zero_of_lt (by omega : n<j)]
  · rfl

theorem base_row (v s : ℕ) (hs : s<3) : row (3*v+s)=(s+1)*row v := by
  rw [←padded_row (3*v+s) (3*(v+1)) (by omega),sum_three]
  unfold row
  rw [Finset.mul_sum]
  apply sum_congr rfl
  intro w hw
  have a:=nz_digit v w s 0 hs (by decide)
  have b:=nz_digit v w s 1 hs (by decide)
  have c:=nz_digit v w s 2 hs (by decide)
  simp only [Nat.add_zero,zero_le,if_true] at a
  rw [a,b,c]
  interval_cases s <;> simp <;> omega

theorem base_ctr (v s : ℕ) (hs : s<3) : ctr (3*v+s)=(if s=1 then 0 else ctr v) := by
  have even_odd : v%2=0 ∨ v%2=1 := by omega
  unfold ctr
  rcases even_odd with e|e
  · interval_cases s
    · have h : (3*v+0)/2=3*(v/2)+0 := by omega
      have z:=nz_digit v (v/2) 0 0 (by decide) (by decide)
      rw [h]; simp [show (3*v)%2=0 by omega,e] at *
      exact z
    · simp [show (3*v+1)%2=1 by omega]
    · have h : (3*v+2)/2=3*(v/2)+1 := by omega
      rw [h,nz_digit _ _ _ _ hs (by decide)]
      simp [show (3*v+2)%2=0 by omega,e]
  · interval_cases s
    · simp [show (3*v)%2=1 by omega,e]
    · have h : (3*v+1)/2=3*(v/2)+2 := by omega
      rw [h,nz_digit _ _ _ _ hs (by decide)]
      simp
    · simp [show (3*v+2)%2=1 by omega,e]

theorem sum_rows (m : ℕ) : (∑ v ∈ range (3^m), row v)=6^m := by
  induction m with
  | zero => decide
  | succ m ih =>
    rw [pow_succ',sum_three]
    calc
      _=∑ v ∈ range (3^m), 6*row v := by
        apply sum_congr rfl; intro v _
        simpa only [Nat.add_zero] using (show row (3*v+0)+row (3*v+1)+row (3*v+2)=6*row v by
          rw [base_row _ _ (by decide),base_row _ _ (by decide),base_row _ _ (by decide)]; omega)
      _=_ := by rw [←Finset.mul_sum,ih,pow_succ']

theorem sum_ctrs (m : ℕ) : (∑ v ∈ range (3^m), ctr v)=2^m := by
  induction m with
  | zero => decide
  | succ m ih =>
    rw [pow_succ',sum_three]
    calc
      _=∑ v ∈ range (3^m), 2*ctr v := by
        apply sum_congr rfl; intro v _
        simpa only [Nat.add_zero] using (show ctr (3*v+0)+ctr (3*v+1)+ctr (3*v+2)=2*ctr v by
          rw [base_ctr _ _ (by decide),base_ctr _ _ (by decide),base_ctr _ _ (by decide)]; simp; omega)
      _=_ := by rw [←Finset.mul_sum,ih,pow_succ']
#print axioms nz_digit
#print axioms sum_rows
#print axioms sum_ctrs
end Windmill.ThreeColors