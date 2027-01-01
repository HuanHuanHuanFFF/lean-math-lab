import Mathlib.Combinatorics.Enumerative.IncidenceAlgebra
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic.Linarith

/-! Crosscut evaluation for any finite closing map. No matroid axioms are assumed.
The hypotheses express which inputs close below a given flat and isolate the bottom fiber.
-/
set_option autoImplicit false
open Finset IncidenceAlgebra
open scoped BigOperators
namespace Windmill.ClosureMass
variable {α β : Type*} [DecidableEq α] [PartialOrder β] [OrderBot β]
  [LocallyFiniteOrder β] [DecidableEq β]

def fiber (U : Finset α) (cl : Finset α → β) (q : β) : ℤ :=
  ∑ S∈U.powerset, if cl S=q then (-1:ℤ)^S.card else 0

/-- Alternating size weights over all subsets cancel unless the ground set is empty. -/
theorem alternating_subsets (U : Finset α) :
    (∑ S∈U.powerset,(-1:ℤ)^S.card)=if U=∅ then 1 else 0 := by
  classical
  by_cases e : U=∅
  · simp [e]
  · have z := Finset.sum_pow_mul_eq_add_pow (-1:ℤ) 1 U
    simpa [e,show U.card≠0 by simpa using e] using z

theorem fiber_is_mobius (U : Finset α) (cl : Finset α → β) (supp : β → Finset α)
    (small : ∀ q,supp q⊆U) (hb : ∀ q,supp q=∅ ↔ q=⊥)
    (gc : ∀ q S,S⊆U → (cl S≤q ↔ S⊆supp q)) (q : β) :
    fiber U cl q=mu ℤ (⊥:β) q := by
  classical
  let delta : β → ℤ := fun b => if b=⊥ then 1 else 0
  have cum : ∀ b,delta b=∑ t∈Iic b,fiber U cl t := by
    intro b
    unfold fiber
    rw [sum_comm]
    have clear : ∀ S∈U.powerset,
        (∑ t∈Iic b, if cl S=t then (-1:ℤ)^S.card else 0)
          =if S⊆supp b then (-1:ℤ)^S.card else 0 := by
      intro S hS
      simp [gc b S (mem_powerset.mp hS)]
    rw [sum_congr rfl clear,←sum_filter]
    have filterEq : {S∈U.powerset | S⊆supp b}=(supp b).powerset := by
      ext S
      simp only [mem_filter,mem_powerset]
      exact ⟨And.right,fun h=>⟨h.trans (small b),h⟩⟩
    rw [filterEq,alternating_subsets]
    simp [delta,hb]
  have inv := moebius_inversion_bot (fiber U cl) delta cum q
  simpa [delta,mul_ite] using inv
end Windmill.ClosureMass
#print axioms Windmill.ClosureMass.fiber_is_mobius
