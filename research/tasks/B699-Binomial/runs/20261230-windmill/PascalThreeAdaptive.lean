import PascalThreeAverage
import Mathlib.Algebra.BigOperators.Group.List.Basic
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.DigitChain

/-- Exact continuation counts on one anticorrelated digit chain with b+1
possible first digits. Depth = actual number of still-unread digits. -/
def K : ℕ→ℕ→ℕ
 | 0,_=>1
 | l+1,b=>∑ x∈range (b+1), K l (2-x)

theorem K_mono (l : ℕ) : Monotone (K l) := by
  cases l with
  | zero=>intro a b _;rfl
  | succ l=>
    intro a b le
    exact sum_le_sum_of_subset_of_nonneg (range_mono (by omega)) (fun _ _ _=>Nat.zero_le _)

def trit (x : ℕ) : Fin 3:=⟨x%3,Nat.mod_lt _ (by decide)⟩

theorem rearrange (g : ℕ→ℕ) (b : ℕ) (bb:b<3) (p : Equiv.Perm (Fin 3))
    (mon:Monotone g) :
 (∑ x∈range (b+1),g (p (trit x)).val)≤∑ x∈range (b+1),g (2-x) := by
  let a:ℕ:=(p 0).val;let c:ℕ:=(p 1).val;let d:ℕ:=(p 2).val
  have ab:a<3:=(p 0).isLt;have cb:c<3:=(p 1).isLt;have db:d<3:=(p 2).isLt
  have ac:a≠c:=fun h=>by have z:=p.injective (Fin.ext h);exact (by decide : (0:Fin 3)≠1) z
  have ad:a≠d:=fun h=>by have z:=p.injective (Fin.ext h);exact (by decide : (0:Fin 3)≠2) z
  have cd:c≠d:=fun h=>by have z:=p.injective (Fin.ext h);exact (by decide : (1:Fin 3)≠2) z
  have m01:=mon (show 0≤1 by decide)
  have m12:=mon (show 1≤2 by decide)
  have vs (n : ℕ): (∑ x∈range (n+1),g (p (trit x)).val)=
      (∑ x∈range n,g (p (trit x)).val)+g (p (trit n)).val:=sum_range_succ ..
  interval_cases b <;> simp only [vs,sum_range_succ,sum_range_zero,zero_add]
  · change g a≤g 2;exact mon (by omega)
  · change g a+g c≤g 2+g 1
    interval_cases a <;> interval_cases c <;> omega
  · change g a+g c+g d≤g 2+g 1+g 0
    interval_cases a <;> interval_cases c <;> interval_cases d <;> omega

/-- Each pending chain has (unread length, available upper digit). -/
abbrev State := List (ℕ × Fin 3)
def potential (s:State):ℕ:=(s.map fun p=>K p.1 p.2).prod

/-- This relation describes *any* sequential strategy for the digit choices.
The next permutation may depend on the whole earlier history and future
policies may differ at every branch. Reordering pending chains is allowed. -/
inductive Count : State → ℕ → Prop
 | finish : Count [] 1
 | drop {s : State} {b:Fin 3} {n : ℕ} : Count s n→Count ((0,b)::s) n
 | reorder {s t : State} {n : ℕ} : s.Perm t→Count s n→Count t n
 | branch {s : State} {l : ℕ} {b:Fin 3} (p:Equiv.Perm (Fin 3)) (f:ℕ→ℕ)
   (children:∀ x,x<b.val+1→Count ((l,p (trit x))::s) (f x)) :
   Count ((l+1,b)::s) (∑ x∈range (b.val+1),f x)

/-- A uniform theorem about finite rooted adaptive digit chains, rather than
a separate fit for each slope: opposite digits maximize the number of leaves. -/
theorem adaptive_bound {s : State} {n : ℕ} (c:Count s n) : n≤potential s := by
  induction c with
  | finish=>simp [potential]
  | drop _ ih=>simpa [potential,K] using ih
  | reorder perm _ ih=>
    have eq:potential _=potential _:=(perm.map _).prod_eq
    exact ih.trans_eq eq
  | @branch s l b p f h ih=>
    change _≤K (l+1) b.val*potential s
    have one:=sum_le_sum (s:=range (b.val+1)) (g:=fun x=>K l (p (trit x)).val*potential s)
       (fun x hx=>ih x (mem_range.mp hx))
    apply one.trans
    rw [←sum_mul]
    exact Nat.mul_le_mul_right _ (rearrange (K l) b.val b.isLt p (K_mono l))

theorem K_step (m : ℕ) :
    K (m+1) 0=K m 2 ∧ K (m+1) 1=K m 2+K m 1 ∧
    K (m+1) 2=K m 2+K m 1+K m 0 := by
  simp [K,sum_range_succ]

/-- The exact full-chain totals have characteristic polynomial X^3-2X^2-X+1. -/
theorem chain_recurrence (m : ℕ) :
    K (m+3) 2+K m 2=2*K (m+2) 2+K (m+1) 2 := by
  obtain ⟨a,b,c⟩:=K_step m
  obtain ⟨d,e,f⟩:=K_step (m+1)
  obtain ⟨_,_,i⟩:=K_step (m+2)
  change K (m+2+1) 2+K m 2=_
  change K (m+2) 0=_ at d
  change K (m+2) 1=_ at e
  change K (m+2) 2=_ at f
  omega

#print axioms adaptive_bound
#print axioms chain_recurrence
end Windmill.DigitChain