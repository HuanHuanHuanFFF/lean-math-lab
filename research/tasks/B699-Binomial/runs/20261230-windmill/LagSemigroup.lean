import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Ring.Finset

set_option autoImplicit false
namespace Windmill.LagSemigroup
open Finset

def digit (p x r : ℕ) := x / p^r % p

private theorem small (p A B:ℕ) (hp:p=3 ∨ p=5) (hA:A<p) (hB:B<p) :
    (¬ p ∣ A.choose B) ↔ B≤A := by
  rcases hp with rfl|rfl <;> interval_cases A <;> interval_cases B <;> decide

/-- In little-endian coordinates, a zero-depth shifted column is
exactly a word decreasing along its given forward displacement. -/
theorem nondiv_lag (p x k a:ℕ) (fixed:p=3 ∨ p=5) (len:x<p^k) :
 (¬p ∣ x.choose (x/p^a)) ↔ ∀ r<k, digit p x (a+r)≤digit p x r := by
 have prime:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨prime⟩
 have eq:=Choose.lucas_theorem_nat (p:=p) len ((Nat.div_le_self x (p^a)).trans_lt len)
 have prod : (p ∣ x.choose (x/p^a)) ↔
   p ∣ ∏ r ∈ range k, (digit p x r).choose (digit p x (a+r)) := by
    simp only [digit,pow_add,Nat.div_div_eq_div_mul] at *
    rw [←Nat.modEq_zero_iff_dvd,←Nat.modEq_zero_iff_dvd]
    exact ⟨fun h=>eq.symm.trans h,fun h=>eq.trans h⟩
 have unfold_prod (g:ℕ→ℕ) (K:ℕ): (¬p ∣ ∏ r ∈ range K, g r) ↔ ∀r<K, ¬p ∣ g r := by
   induction K with
   | zero => simp [prime.not_dvd_one]
   | succ K ih =>
     rw [prod_range_succ,prime.dvd_mul,not_or,ih]
     constructor
     · rintro ⟨z,w⟩ r hr
       by_cases u:r<K
       · exact z r u
       · have e:r=K:=by omega
         simpa [e] using w
     · intro h
       exact ⟨fun r hr=>h r (by omega),h K (by omega)⟩
 rw [prod,unfold_prod]
 constructor
 · intro h r hr
   exact (small _ _ _ fixed (Nat.mod_lt _ prime.pos) (Nat.mod_lt _ prime.pos)).mp (h r hr)
 · intro h r hr
   exact (small _ _ _ fixed (Nat.mod_lt _ prime.pos) (Nat.mod_lt _ prime.pos)).mpr (h r hr)

/-- Every generator inequality automatically propagates along generated
sums. This is purely a theorem about ordered words, without divisibility. -/
theorem additive_shifts (f:ℕ→ℕ) (k a b:ℕ)
 (ha:∀r,r+a<k→f (r+a)≤f r) (hb:∀r,r+b<k→f (r+b)≤f r) :
 ∀m n r, r+m*a+n*b<k → f (r+m*a+n*b)≤f r := by
 intro m n
 induction n with
 | zero =>
    simp only [Nat.zero_mul,Nat.add_zero]
    induction m with
    | zero => simp
    | succ m ih =>
      intro r h
      rw [Nat.succ_mul,←Nat.add_assoc] at h ⊢
      exact (ha _ h).trans (ih r (by omega))
 | succ n ih =>
    intro r h
    rw [Nat.succ_mul,←Nat.add_assoc] at h ⊢
    exact (hb _ h).trans (ih r (by omega))


/-- Counts finite ternary words by their last three letters. The zero state
is length three (first digit nonzero, and first <= third). Growing a word
imposes respectively the new lag-two and lag-three inequalities. -/
def start23 (x _y z:Fin 3):ℕ:=if 0<x ∧ x≤z then 1 else 0
def step23 (v:Fin 3→Fin 3→Fin 3→ℕ) (x y z:Fin 3):ℕ:=
 if x≤z then (if (0:Fin 3)≤z then v 0 x y else 0)+
   (if (1:Fin 3)≤z then v 1 x y else 0)+(if (2:Fin 3)≤z then v 2 x y else 0) else 0
def words23 :ℕ→Fin 3→Fin 3→Fin 3→ℕ
 | 0=>start23
 | k+1=>step23 (words23 k)
def delta23 (x y z:Fin 3):ℕ:=if x=2 ∧ y=2 ∧ z=2 then 4 else 0
def total23 (v:Fin 3→Fin 3→Fin 3→ℕ):ℕ:=∑ x, ∑ y, ∑ z, v x y z

theorem step_add (v w:Fin 3→Fin 3→Fin 3→ℕ) (x y z:Fin 3):
 step23 (fun i j k=>v i j k+w i j k) x y z=step23 v x y z+step23 w x y z := by
 unfold step23
 split_ifs <;> simp only <;> omega

private theorem initial_delta :
 ∀x y z,words23 4 x y z=words23 3 x y z+delta23 x y z := by decide
private theorem fixed_delta :∀x y z,step23 delta23 x y z=delta23 x y z:=by decide

theorem affine_tail (k:ℕ) :∀x y z, words23 (k+4) x y z=words23 (k+3) x y z+delta23 x y z:= by
 induction k with
 | zero => exact initial_delta
 | succ k ih =>
   intro x y z
   change step23 (words23 (k+4)) x y z=step23 (words23 (k+3)) x y z+delta23 x y z
   rw [show words23 (k+4)=(fun i j l=>words23 (k+3) i j l+delta23 i j l) by funext i j l; exact ih i j l,
       step_add,fixed_delta]

/-- At actual length k+3, the number 4*(k+3)-3 equals 4*k+9. -/
theorem exact_total (k:ℕ): total23 (words23 k)=4*k+9 := by
 have small:(∀ i:Fin 4,total23 (words23 i)=4*(i:ℕ)+9):=by decide
 induction k with
 | zero => exact small 0
 | succ k ih =>
   by_cases low:k<3
   · exact small ⟨k+1,by omega⟩
   · obtain ⟨h, rfl⟩:=Nat.exists_eq_add_of_le (by omega:3≤k)
     have form:words23 (3+h+1)=(fun x y z=>words23 (3+h) x y z+delta23 x y z):=by
       funext x y z
       simpa only [Nat.add_comm 3 h,Nat.add_assoc] using affine_tail h x y z
     rw [form]
     have inc : total23 (fun x y z=>words23 (3+h) x y z+delta23 x y z) =
                total23 (words23 (3+h))+total23 delta23 := by simp [total23,Finset.sum_add_distrib]
     rw [inc,ih,show total23 delta23=4 by decide]
     omega
#print axioms exact_total

#print axioms nondiv_lag
#print axioms additive_shifts
end Windmill.LagSemigroup
