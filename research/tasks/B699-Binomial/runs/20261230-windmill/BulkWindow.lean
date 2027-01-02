import Mathlib.NumberTheory.Padics.PadicVal.Basic
set_option autoImplicit false
namespace Windmill.BulkWindow
open Finset
/-- Levels at which both interval endpoints are in one quotient block
strictly to the right of the row's residue.  All intervening columns have
a borrow at each certified level. -/
def levels (p n l u B : ℕ) : Finset ℕ :=
 (Ico 1 B).filter fun e => l/p^e=u/p^e ∧ n%p^e<l%p^e

private theorem middle_remainder (q l u j:ℕ) (hl:l≤j) (hu:j≤u)
 (same:l/q=u/q) : l%q≤j%q := by
 have h1:l/q≤j/q:=Nat.div_le_div_right hl
 have h2:j/q≤u/q:=Nat.div_le_div_right hu
 have sj:l/q=j/q:=by omega
 have lsum:=Nat.div_add_mod l q
 have jsum:=Nat.div_add_mod j q
 rw [sj] at lsum
 omega

theorem common_count (p n l u B j:ℕ) (fixed:p=3 ∨ p=5) (hB:Nat.log p n<B)
 (hl:l≤j) (hu:j≤u) (hj:j≤n) :
 (levels p n l u B).card ≤ padicValNat p (n.choose j) := by
 have hp:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨hp⟩
 rw [padicValNat_choose hj hB]
 apply Finset.card_le_card
 intro e he
 obtain ⟨m,hq,lo⟩:=Finset.mem_filter.mp he
 apply Finset.mem_filter.mpr;refine ⟨m,?_⟩
 have jlo:=lt_of_lt_of_le lo (middle_remainder (p^e) l u j hl hu hq)
 have h : (j%(p^e)+(n-j)%(p^e))%(p^e)=n%(p^e) := by
   rw [←Nat.add_mod,Nat.add_sub_of_le hj]
 by_contra! no
 rw [Nat.mod_eq_of_lt no] at h
 exact (Nat.not_le_of_lt jlo) (h ▸ Nat.le_add_right _ _)

/-- A single tally can certify any finite target depth on the whole
actual interval, including the depth of a specified reference column. -/
theorem entire_interval (p n l u i:ℕ) (fixed:p=3 ∨ p=5) (hu:u≤n)
 (h:padicValNat p (n.choose i)≤(levels p n l u (Nat.log p n+1)).card) :
 ∀ j, l≤j → j≤u → padicValNat p (n.choose i)≤padicValNat p (n.choose j) := by
 intro j hl hj
 exact h.trans (common_count _ _ _ _ _ _ fixed (by omega) hl hj (hj.trans hu))
#print axioms common_count
#print axioms entire_interval
end Windmill.BulkWindow
