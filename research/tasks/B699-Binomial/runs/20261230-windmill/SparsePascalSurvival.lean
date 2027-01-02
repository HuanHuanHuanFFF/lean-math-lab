import FixedRowMixture
import Mathlib.Tactic.GCongr
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.SparsePascal
open Windmill.FixedRowMixture

def defects (b : ℕ) : ℕ → ℕ → ℕ
| 0, _ => 0
| m+1,n => if n%b+1=b then defects b m (n/b) else defects b m (n/b)+1

/-- Exact finite, denominator-free exponential bound with arbitrary integer base. -/
theorem digit_penalty (b m n : ℕ) (hb:0<b) :
 mass b m n * b^(defects b m n) ≤ b^m*(b-1)^(defects b m n) := by
 induction m generalizing n with
 | zero => simp [mass,defects]
 | succ m ih =>
   rw [mass,defects]
   by_cases good:n%b+1=b
   · rw [if_pos good,good,pow_succ' b]
     have h:=Nat.mul_le_mul_left b (ih (n/b))
     simpa only [Nat.mul_assoc] using h
   · rw [if_neg good]
     have h:n%b+1≤b-1:=by have := Nat.mod_lt n hb;omega
     calc
     _ = ((n%b+1)*b)*(mass b m (n/b)*b^(defects b m (n/b))) := by rw [pow_succ];ring
     _ ≤ ((b-1)*b)*(b^m*(b-1)^(defects b m (n/b))) := by
       exact Nat.mul_le_mul (Nat.mul_le_mul_right b h) (ih _)
     _ = _ := by rw [pow_succ b,pow_succ (b-1)];ring

def survives (b n j : ℕ) : ℕ := if b∣n.choose j then 0 else 1

/-- Applies to the counts of the actual coefficients, not only to digit strings. -/
theorem full_bound (b m n : ℕ) (fixed:b=3 ∨ b=5) (hn:n<b^m) :
 (∑ j ∈ range (n+1),survives b n j)*b^(defects b m n)
       ≤ b^m*(b-1)^(defects b m n) := by
 have hb:0<b:=by rcases fixed with rfl|rfl <;> decide
 have h : (∑ j ∈ range (n+1),survives b n j)≤ mass b m n := by
   calc
   _ ≤ ∑ j ∈ range (n+1),mask b m n j := by
     apply sum_le_sum
     intro j _
     by_cases e:b∣n.choose j
     · simp [survives,e]
     · simp [survives,e,passive_mask b fixed m n j e]
   _ ≤ ∑ j ∈ range (b^m),mask b m n j := by
     apply sum_le_sum_of_subset_of_nonneg (range_mono hn)
     intro _ _ _;omega
   _ = _ := by simpa using column_block b m n 0 hb
 exact le_trans (Nat.mul_le_mul_right _ h) (digit_penalty b m n hb)

private theorem one_digit {b r s:ℕ} (fixed:b=3 ∨ b=5) (rb:r<b) (sb:s<b) :
 (¬ b∣r.choose s) ↔ s≤r := by
 rcases fixed with hv|hv <;> subst b <;> interval_cases r <;> interval_cases s <;> decide

/-- The exact full-row Fine count at the two named colors. -/
theorem actual_mass (b m n : ℕ) (fixed:b=3 ∨ b=5) (hn:n<b^m) :
 (∑ j ∈ range (n+1),survives b n j)=mass b m n := by
 have hb:0<b:=by rcases fixed with rfl|rfl <;> decide
 have pr:b.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact b.Prime:=⟨pr⟩
 have eqv (k x y : ℕ) (hx:x<b^k) (hy:y<b^k) : survives b x y=mask b k x y := by
   induction k generalizing x y with
   | zero =>
     simp only [pow_zero] at hx hy
     have xx:x=0:=by omega
     have yy:y=0:=by omega
     simp [xx,yy,mask,survives,pr.not_dvd_one]
   | succ k ih =>
     have part:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=x) (k:=y) (p:=b)
     have d:(b∣x.choose y) ↔ (b∣(x%b).choose (y%b) ∨ b∣(x/b).choose (y/b)) := by
       rw [←pr.dvd_mul,Nat.dvd_iff_mod_eq_zero,Nat.dvd_iff_mod_eq_zero];exact iff_of_eq (congrArg (·=0) part)
     have dd:=one_digit fixed (Nat.mod_lt x hb) (Nat.mod_lt y hb)
     rw [pow_succ'] at hx hy
     have hi:=ih (x/b) (y/b) ((Nat.div_lt_iff_lt_mul hb).mpr (by simpa [mul_comm] using hx))
            ((Nat.div_lt_iff_lt_mul hb).mpr (by simpa [mul_comm] using hy))
     by_cases dig:y%b≤x%b
     · rw [mask,if_pos dig,←hi];simp [survives,d,dd.mpr dig]
     · have dl:b∣(x%b).choose (y%b):=by_contra fun h=>dig (dd.mp h)
       simp [survives,mask,d,dig,dl]
 calc
 _ = ∑ j ∈ range (b^m),survives b n j := by
   apply sum_subset_zero_on_sdiff (range_mono hn)
   · intro j hj
     simp only [mem_sdiff,mem_range] at hj
     simp [survives,Nat.choose_eq_zero_of_lt (by omega : n<j)]
   · intro _ _;rfl
 _ = ∑ j ∈ range (b^m),mask b m n j := by
   apply sum_congr rfl
   intro j h;exact eqv _ _ _ hn (mem_range.mp h)
 _ = _ := by simpa using column_block b m n 0 hb

theorem all_maximal (b k:ℕ) (hb:0<b) : mass b k (b^k-1)=b^k := by
 induction k with
 | zero => simp [mass]
 | succ k ih =>
   have a:0<b^k:=pow_pos hb _
   have id:b^(k+1)-1=b*(b^k-1)+(b-1):=by
     rw [pow_succ',Nat.mul_sub_left_distrib,Nat.mul_one]
     have z : b≤b*b^k := by simpa using Nat.mul_le_mul_left b a
     omega
   rw [id,mass,Nat.mul_add_mod,Nat.mod_eq_of_lt (by omega),Nat.mul_add_div hb,
       Nat.div_eq_of_lt (by omega)]
   simp only [Nat.add_zero,ih,show b-1+1=b by omega,pow_succ']

theorem example_three (k:ℕ) :
 (∑ j ∈ range (9*(3^k-1)+2+1),survives 3 (9*(3^k-1)+2) j)=3*3^k := by
 have pos:0<(3:ℕ)^k:=by positivity
 have hn:9*(3^k-1)+2 < 3^(k+2) :=by rw [pow_add];norm_num;omega
 rw [actual_mass 3 (k+2) _ (Or.inl rfl) hn,mass,mass]
 rw [show (9*(3^k-1)+2)%3=2 by omega,
     show (9*(3^k-1)+2)/3=3*(3^k-1) by omega,
     show (3*(3^k-1))%3=0 by omega,show (3*(3^k-1))/3=3^k-1 by omega,
     all_maximal 3 k (by decide)]
 simp

theorem example_five (k:ℕ) :
 (∑ j ∈ range (5*(5^k-1)+2+1),survives 5 (5*(5^k-1)+2) j)=3*5^k := by
 have pos:0<(5:ℕ)^k:=by positivity
 have hn:5*(5^k-1)+2 < 5^(k+1) :=by rw [pow_succ'];omega
 rw [actual_mass 5 (k+1) _ (Or.inr rfl) hn,mass,Nat.mul_add_mod,Nat.mul_add_div (by decide),
   show 2/5=0 by decide]
 simp only [Nat.add_zero,all_maximal 5 k (by decide)]

#print axioms actual_mass
#print axioms example_three
#print axioms example_five
#print axioms digit_penalty
#print axioms full_bound
end Windmill.SparsePascal