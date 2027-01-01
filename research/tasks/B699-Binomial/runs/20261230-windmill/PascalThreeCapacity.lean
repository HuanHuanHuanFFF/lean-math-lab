import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.CyclicShadow

/-- Counts flowing around a finite system of sites, deliberately separate
from any arithmetic use: every capacity is just a number of unit tokens. -/
def realized {ι : Type*} (nxt:ι→ι) (B y : ι→ℕ) :=
    ∃ z c : ι→ℕ, ∀ i,z i≤B i ∧ z i+c i=y i+3*c (nxt i)

/-- A fractional or near-overflow upper certificate is useful because one can
lower all carries to eliminate overdrafts exactly. -/
theorem realize_of_cap {ι : Type*} [Fintype ι] (nxt:ι→ι) (B y w : ι→ℕ)
    (bound:∀ i, y i+3*w (nxt i)≤B i+w i) : realized nxt B y := by
  classical
  let F:(ι→ℕ)→(ι→ℕ):=fun c i=>y i+3*c (nxt i)-B i
  have mono : Monotone F:=by
    intro a b le i;dsimp [F];have l:a (nxt i)≤b (nxt i):=le (nxt i);omega
  have lower (c : ι→ℕ) (hc:F c≤c) : ∃ b : ι→ℕ,F b=b := by
    generalize hs:(∑ i,c i)=s
    induction s using Nat.strong_induction_on generalizing c with
    | h s ih=>
      by_cases fixed:F c=c
      · exact ⟨c,fixed⟩
      · have diff:∃ i,F c i<c i:=by
          by_contra! no
          apply fixed
          funext i
          exact Nat.le_antisymm (hc i) (no i)
        have drop:(∑ i,F c i)<∑ i,c i := by
          obtain ⟨i,ii⟩:=diff
          exact sum_lt_sum (fun j _=>hc j) ⟨i,mem_univ _,ii⟩
        exact ih _ (by omega) (F c) (mono hc) rfl
  have hw:F w≤w:=by intro i;dsimp [F];have :=bound i;omega
  obtain ⟨c,fpc⟩:=lower w hw
  refine ⟨fun i=>min (B i) (y i+3*c (nxt i)),c,fun i=>⟨Nat.min_le_left ..,?_⟩⟩
  have q:=congrFun fpc i
  change y i+3*c (nxt i)-B i=c i at q
  change min (B i) (y i+3*c (nxt i))+c i=y i+3*c (nxt i)
  omega

/-- If the cyclic inequality is certified at every site by integral gaps
g_i >=0 obeying 3*g_next = g_i + L*(capacity - desired), it is jointly attainable.
No guess of source tokens or witness axioms is assumed. -/
theorem rotated_sufficient {ι : Type*} [Fintype ι] (nxt:ι→ι) (B y gap : ι→ℕ)
    (L : ℕ) (positive:0<L)
    (law:∀ i,3*gap (nxt i)+L*y i=gap i+L*B i) : realized nxt B y := by
  let w:=fun i=>gap i/L
  apply realize_of_cap nxt B y w
  intro i
  have low:=Nat.div_mul_le_self (gap (nxt i)) L
  have hi:=Nat.lt_mul_div_succ (a:=gap i) positive
  have eq:=law i
  have scaled:L*(3*w (nxt i)+y i)<L*(w i+B i+1) := by
    dsimp [w] at *
    nlinarith
  have small:= (Nat.mul_lt_mul_left positive).1 scaled
  omega

/-- Linear stable mass bound for all realizations on a permutation of finite sites. -/
theorem stable_degree_bound {ι : Type*} [Fintype ι] (nxt:Equiv.Perm ι) (B y : ι→ℕ)
   (stable:∀ i,B i≤4) (digit:∀ i,y i≤2) (feasible:realized nxt B y) :
    (∑ i,y i)≤∑ i,min 2 (B i) := by
  classical
  obtain ⟨z,c,h⟩:=feasible
  have localbound (i : ι) : y i+c (nxt i)≤min 2 (B i)+c i := by
    obtain ⟨l,balance⟩:=h i;have s:=stable i;have d:=digit i
    by_cases h:c (nxt i)=0 <;> omega
  have both:=sum_le_sum (s:=univ) (fun i _=>localbound i)
  simp only [sum_add_distrib] at both
  have shift:(∑ i,c (nxt i))=∑ i,c i:=Equiv.sum_comp nxt c
  omega

/-- The clipped vector itself attains the stable upper bound. -/
theorem stable_top_attained {ι : Type*} (nxt:ι→ι) (B : ι→ℕ) :
   realized nxt B (fun i=>min 2 (B i)) := by
  exact ⟨fun i=>min 2 (B i),fun _=>0,fun i=>⟨Nat.min_le_right ..,by simp⟩⟩

#print axioms realize_of_cap
#print axioms rotated_sufficient
#print axioms stable_degree_bound
end Windmill.CyclicShadow