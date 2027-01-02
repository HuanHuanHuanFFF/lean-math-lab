import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Linarith
set_option autoImplicit false

namespace Windmill.PascalRareFiber

/-- Unweighted support after one free digit. Additional options only increase it. -/
def expand {m : ℕ} [NeZero m] (a : (ZMod m)ˣ) (T : Finset (ZMod m)) :=
  T ∪ T.image (fun x => x + (a : ZMod m))

theorem all_of_closed {m : ℕ} [NeZero m] (a : (ZMod m)ˣ)
    (T : Finset (ZMod m)) (ne : T.Nonempty)
    (closed : ∀ x∈T, x+(a:ZMod m)∈T) : T=Finset.univ := by
  obtain ⟨z,hz⟩ := ne
  have iter (k : ℕ) : z+(k:ZMod m)*(a:ZMod m) ∈ T := by
    induction k with
    | zero => simpa using hz
    | succ k ih =>
      simpa [Nat.cast_succ,add_mul,add_assoc] using closed _ ih
  apply Finset.eq_univ_of_forall
  intro x
  let k : ZMod m := (x-z)*(↑(a⁻¹) : ZMod m)
  have h := iter k.val
  rw [ZMod.natCast_zmod_val] at h
  simpa [k,mul_assoc] using h

theorem grows {m : ℕ} [NeZero m] (a : (ZMod m)ˣ) (T : Finset (ZMod m))
    (ne : T.Nonempty) (proper : T≠Finset.univ) : T.card < (expand a T).card := by
  apply Finset.card_lt_card
  apply Finset.ssubset_iff_subset_ne.mpr
  refine ⟨Finset.subset_union_left,?_⟩
  intro equal
  apply proper
  apply all_of_closed a T ne
  intro x hx
  rw [equal]
  exact Finset.mem_union_right _ (Finset.mem_image.mpr ⟨x,hx,rfl⟩)

def sums {m : ℕ} [NeZero m] : List ((ZMod m)ˣ) → Finset (ZMod m)
  | [] => {0}
  | a::l => expand a (sums l)

theorem zero_mem {m : ℕ} [NeZero m] (l : List ((ZMod m)ˣ)) :
    0∈sums l := by
  induction l with
  | nil => simp [sums]
  | cons a l ih => exact Finset.mem_union_left _ ih

theorem support_lower {m : ℕ} [NeZero m] (l : List ((ZMod m)ˣ)) :
    min m (l.length+1) ≤ (sums l).card := by
  induction l with
  | nil => simp [sums]
  | cons a l ih =>
    by_cases eqn : sums l = Finset.univ
    · have small : (sums l).card ≤ (expand a (sums l)).card := Finset.card_le_card Finset.subset_union_left
      rw [eqn,Finset.card_univ,ZMod.card] at small
      simp only [sums,eqn]
      exact le_trans (min_le_left _ _) small
    · have inc := grows a (sums l) ⟨0,zero_mem l⟩ eqn
      have lt : (sums l).card < m := by
        have st : sums l ⊂ Finset.univ := Finset.ssubset_univ_iff.mpr eqn
        simpa [ZMod.card] using Finset.card_lt_card st
      simp only [sums,List.length_cons]
      omega

theorem full_support {m : ℕ} [NeZero m] (l : List ((ZMod m)ˣ))
    (hn:m≤l.length+1) : sums l=Finset.univ := by
  apply Finset.eq_univ_of_card
  simpa [min_eq_left hn,ZMod.card] using le_antisymm
    (show (sums l).card≤m by simpa [ZMod.card] using Finset.card_le_univ (sums l))
    (show m≤(sums l).card by simpa [min_eq_left hn] using support_lower l)

theorem singleton_branch_unique (p d b : ℕ) (hp : 3≤p)  :
    ¬ (d+1-b=1 ∧ p-(d+1-b)=1) := by omega

#print axioms all_of_closed
#print axioms grows
#print axioms support_lower
#print axioms full_support
#print axioms singleton_branch_unique
end Windmill.PascalRareFiber