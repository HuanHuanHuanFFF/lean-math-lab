import FaultThreshold

/-! Executable proper colex boundary and exact shadow cardinalities, with
finite-family extremality certificates. Induction is on the finite ground size. -/
set_option autoImplicit false
namespace Windmill.ColexUnrank
open Finset Windmill.ColexDigits Windmill.FaultThreshold
open scoped FinsetFamily

/-- Next face after the first s faces. Computation outside s<N.choose r is not specified. -/
def unrank : (N r s : ℕ) → Finset (Fin N)
  | 0, _, _ => ∅
  | _+1, 0, _ => ∅
  | N+1, r+1, s =>
    if s<N.choose (r+1) then (unrank N (r+1) s).map Fin.castSuccEmb
    else insert (Fin.last N) ((unrank N r (s-N.choose (r+1))).map Fin.castSuccEmb)

theorem code_lift {N : ℕ} (X : Finset (Fin N)) (g : ℕ) :
    code (X.map Fin.castSuccEmb) g=code X g := by
  have pp (x : Fin N) : pos (X.map Fin.castSuccEmb) x.castSucc=pos X x := by
    simp [pos,filter_map,Function.comp_def]
  simp [code,pp]

theorem unrank_exact {N r s : ℕ} (hs : s < N.choose r) :
    (unrank N r s).card=r ∧ code (unrank N r s) 0=s := by
  induction N generalizing r s with
  | zero =>
    cases r with
    | zero =>
      simp at hs
      simp [unrank,code,hs]
    | succ r => simp at hs
  | succ N ih =>
    cases r with
    | zero =>
      simp at hs
      simp [unrank,code,hs]
    | succ r =>
      rw [unrank]
      split
      next h =>
        obtain ⟨c,d⟩ := ih h
        simp [c,code_lift,d]
      next h =>
        have ss : s-N.choose (r+1)<N.choose r := by
          rw [Nat.choose_succ_succ] at hs
          simp only [Nat.succ_eq_add_one] at hs h ⊢
          omega
        have rel : N.choose (r+1)+(s-N.choose (r+1))=s := by omega
        let X := (unrank N r (s-N.choose (r+1))).map Fin.castSuccEmb
        obtain ⟨c,d⟩ := ih ss
        have xc : X.card=r := by simpa [X] using c
        have xd : code X 0=s-N.choose (r+1) := (code_lift _ _).trans d
        have lt : ∀ z ∈ X, z < Fin.last N := by
          intro z hz;obtain ⟨a,_,rfl⟩ := mem_map.mp hz
          exact Fin.castSucc_lt_last _
        have lx : Fin.last N ∉ X := fun h => (lt _ h).false
        change (insert (Fin.last N) X).card=_ ∧ code (insert (Fin.last N) X) 0=_
        rw [card_insert_of_notMem lx,code_insert lt,xc,xd]
        simp only [Fin.val_last,Nat.zero_le,true_and,and_true,Nat.sub_zero,true_and]
        by_cases hn : r+1 ≤ N
        · simp [hn,rel]
        · simp [hn,Nat.choose_eq_zero_of_lt (by omega : N < r+1)]

/-- An executable exact bound on the surviving shadow of every proper-sized
level family, and an actual family of this size and t deleted faces attaining it. -/
theorem exact_faults {N r s g t : ℕ} (hs : s<N.choose r) (hg : g≤r)
    (ht : t≤N.choose (r-g)) :
    let minimum := code (unrank N r s) g-t
    (∃ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized r ∧ T.card=s ∧
      ∃ D ⊆ (univ : Finset (Fin N)).powersetCard (r-g), D.card=t ∧ ((∂^[g] T) \ D).card=minimum) ∧
    (∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized r → s ≤ T.card →
      ∀ D : Finset (Finset (Fin N)), D.card=t → minimum ≤ ((∂^[g] T) \ D).card) := by
  obtain ⟨c,d⟩ := unrank_exact hs
  simpa only [c,d] using sharp_deletion (unrank N r s) (by simpa only [c] using hg) (by simpa only [c] using ht)

-- Independent kernel evaluation at the first exceptional singleton-invisible case.
example : code (unrank 7 5 6) 1=15 := by decide
example : code (unrank 9 6 3) 1=15 := by decide
example : code (unrank 5 3 0) 3=0 := by decide
example : code (unrank 5 3 1) 3=1 := by decide

#print axioms code_lift
#print axioms unrank_exact
#print axioms exact_faults

end Windmill.ColexUnrank
