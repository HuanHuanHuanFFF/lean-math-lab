import SparsePascalSurvival
import Mathlib.Data.Nat.Log
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.SparsePascal
def cnt (b n : ℕ) := ∑ j ∈ range (n+1),survives b n j
def len (b n : ℕ) := Nat.log b n + 1

private theorem discrete_bernoulli (a d : ℕ) :
 (a+d)*a^d ≤ a*(a+1)^d := by
 induction d with
 | zero => simp
 | succ d ih =>
   calc
    _ = ((a+d+1)*a)*a^d := by rw [pow_succ];ring
    _ ≤ ((a+1)*(a+d))*a^d := Nat.mul_le_mul_right _ (by nlinarith)
    _ = (a+1)*((a+d)*a^d) := by ring
    _ ≤ (a+1)*(a*(a+1)^d) := Nat.mul_le_mul_left _ ih
    _ = _ := by rw [pow_succ];ring

theorem persistent_digit_loss {b n : ℕ} (fixed:b=3 ∨ b=5) (hn:0<n) :
 (b-1+defects b (len b n) n)*cnt b n ≤ b*(b-1)*(n+1) := by
 have hb:1<b:=by rcases fixed with rfl|rfl <;> decide
 let m:=len b n
 let D:=defects b m n
 have h1 : cnt b n*b^D≤b^m*(b-1)^D := full_bound b m n fixed (Nat.lt_pow_succ_log_self hb n)
 have h2:(b-1+D)*(b-1)^D ≤ (b-1)*b^D := by
   simpa only [show b-1+1=b by omega] using discrete_bernoulli (b-1) D
 have h3:b^m≤b*(n+1):=by
   dsimp [m,len]
   rw [pow_succ']
   exact Nat.mul_le_mul_left _ ((Nat.pow_log_le_self b (by omega : n≠0)).trans (by omega))
 have h : ((b-1+D)*cnt b n)*b^D ≤ (b*(b-1)*(n+1))*b^D := by
   calc
    _ = (b-1+D)*(cnt b n*b^D) := by ring
    _ ≤ (b-1+D)*(b^m*(b-1)^D) := Nat.mul_le_mul_left _ h1
    _ = b^m*((b-1+D)*(b-1)^D) := by ring
    _ ≤ b^m*((b-1)*b^D) := Nat.mul_le_mul_left _ h2
    _ ≤ (b*(n+1))*((b-1)*b^D) := Nat.mul_le_mul_right _ h3
    _ = _ := by ring
 exact Nat.le_of_mul_le_mul_right h (pow_pos (by omega : 0<b) D)

def chg (b : ℕ) : ℕ → ℕ → ℕ
 | 0, _ => 0
 | m+1, n => chg b m (n/b) + if m=0 ∨ n%b=(n/b)%b then 0 else 1

def leftloss (b m n : ℕ) := if m=0 ∨ n%b+1=b then 0 else 1

theorem adjacent_change_budget (b m n : ℕ) :
 chg b m n + leftloss b m n ≤ 2 * defects b m n := by
 induction m generalizing n with
 | zero => simp [chg,leftloss,defects]
 | succ m ih =>
   have h:=ih (n/b)
   by_cases z:m=0
   · subst m; simp only [chg,defects,leftloss,Nat.zero_add,
                         Nat.add_one_ne_zero, false_or,true_or, if_true]
     split <;> omega
   · simp only [leftloss,z,false_or] at h
     simp only [chg,defects,leftloss,z,false_or,Nat.add_one_ne_zero]
     split <;> split <;> split at h <;> omega

def digitChange (b n : ℕ) := chg b (len b n) n

/-- Independent input only about changes in the ordinary digits of the same integer.
It assumes no statement about binomial coefficients. -/
def changeDivergence (p q : ℕ) :=
 ∀ k:ℕ,∃ N:ℕ,∀ n≥N, k≤digitChange p n+digitChange q n

theorem pointwise_pascal_from_changes (hc : changeDivergence 3 5) :
 ∀ q:ℕ,∃ N:ℕ,∀ n≥N, q*cnt 3 n ≤ n+1 ∨ q*cnt 5 n ≤ n+1 := by
 intro q
 obtain ⟨N,hN⟩:=hc (52*q)
 refine ⟨N+1,?_⟩
 intro n hn
 have x:=hN n (by omega)
 have u:=adjacent_change_budget 3 (len 3 n) n
 have v:=adjacent_change_budget 5 (len 5 n) n
 unfold digitChange at x
 by_cases h3:6*q≤defects 3 (len 3 n) n
 · left
   have h:=persistent_digit_loss (b:=3) (n:=n) (Or.inl rfl) (by omega)
   have z:6*q*cnt 3 n ≤ (3-1+defects 3 (len 3 n) n)*cnt 3 n := Nat.mul_le_mul_right _ (by omega)
   rw [Nat.mul_assoc] at z
   omega
 · right
   have h5:20*q≤defects 5 (len 5 n) n := by omega
   have h:=persistent_digit_loss (b:=5) (n:=n) (Or.inr rfl) (by omega)
   have z:20*q*cnt 5 n ≤ (5-1+defects 5 (len 5 n) n)*cnt 5 n := Nat.mul_le_mul_right _ (by omega)
   rw [Nat.mul_assoc] at z
   omega

#print axioms adjacent_change_budget
#print axioms persistent_digit_loss
#print axioms pointwise_pascal_from_changes
end Windmill.SparsePascal