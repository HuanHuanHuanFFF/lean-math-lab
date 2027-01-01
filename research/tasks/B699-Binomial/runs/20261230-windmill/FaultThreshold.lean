import ColexDigits

/-! Sharp adversarial deletion loss, for finite families and actual shadows. -/
set_option autoImplicit false
namespace Windmill.FaultThreshold
open Finset Windmill.ColexBlocks Windmill.ColexDigits
open scoped FinsetFamily
variable {α : Type*} [DecidableEq α]

/-- A worst deletion set can be taken inside W, or covered by it in the opposite
case. This is an existence statement, not just a lower estimate. -/
theorem min_survival {R W : Finset α} {t : ℕ} (hW : W ⊆ R) (ht : t ≤ R.card) :
    (∃ D ⊆ R, D.card=t ∧ (W \ D).card = W.card-t) ∧
     ∀ D : Finset α, D.card=t → W.card-t ≤ (W \ D).card := by
  constructor
  · by_cases fits : t ≤ W.card
    · obtain ⟨D,ds,dc⟩ := exists_subset_card_eq fits
      exact ⟨D,ds.trans hW,dc,by rw [card_sdiff_of_subset ds,dc]⟩
    · obtain ⟨D,wd,dr,dc⟩ := exists_subsuperset_card_eq hW (by omega : W.card ≤ t) ht
      exact ⟨D,dr,dc,by simp [sdiff_eq_empty_iff_subset.mpr wd,Nat.sub_eq_zero_of_le (by omega : W.card ≤ t)]⟩
  · intro D dc
    rw [← dc]
    exact le_card_sdiff D W

/-- After deleting t vertices of the lower p-level, a fixed-size family of
r-sets has minimum surviving lower shadow exactly the cascade value minus t
(truncated at zero), with both the family and the deletion set realized. Upper
shadows follow by complementation. -/
theorem sharp_deletion {N : ℕ} (X : Finset (Fin N)) {g t : ℕ} (hg : g ≤ X.card)
    (ht : t ≤ N.choose (X.card-g)) :
    let R := (univ : Finset (Fin N)).powersetCard (X.card-g)
    (∃ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized X.card ∧
      T.card=code X 0 ∧ ∃ D ⊆ R, D.card=t ∧ ((∂^[g] T) \ D).card=code X g-t) ∧
    (∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized X.card →
      code X 0 ≤ T.card → ∀ D : Finset (Finset (Fin N)), D.card=t →
      code X g-t ≤ ((∂^[g] T) \ D).card) := by
  dsimp only
  let W := ∂^[g] (before X)
  have eq : W.card=code X g := by
    rw [← down_before_card X g hg,down_eq_iterated (before_initial X).1 hg]
  have sub : W ⊆ (univ : Finset (Fin N)).powersetCard (X.card-g) := by
    intro y hy
    change y ∈ ∂^[g] (before X) at hy
    rw [←down_eq_iterated (before_initial X).1 hg] at hy
    obtain ⟨_,_,_,yc⟩ := mem_down.mp hy
    exact mem_powersetCard.mpr ⟨subset_univ _,yc⟩
  constructor
  · obtain ⟨D,ds,dc,de⟩ := (min_survival sub (by simpa using ht)).1
    exact ⟨before X,(before_initial X).1,before_card X,D,ds,dc,eq ▸ de⟩
  · intro T hr hs D hd
    have h := Nat.sub_le_sub_right (numeric_KK X hr hg hs) t
    exact h.trans (by rw [← hd];exact le_card_sdiff D (∂^[g] T))

/-- Sharp test for all same-size families and all deletions. Strictness can be
handled without division by choosing a strict cut-point on the integer value. -/
theorem uniform_iff {N : ℕ} (X : Finset (Fin N)) {g t a h : ℕ} (hg : g ≤ X.card)
    (ht : t ≤ N.choose (X.card-g)) :
    (∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized X.card →
      T.card=code X 0 → ∀ D ⊆ (univ : Finset (Fin N)).powersetCard (X.card-g),
        D.card=t → h ≤ a*((∂^[g] T) \ D).card) ↔ h ≤ a*(code X g-t) := by
  have z := sharp_deletion X hg ht
  constructor
  · intro all
    obtain ⟨T,tr,tc,D,ds,dc,de⟩ := z.1
    simpa [de] using all T tr tc D ds dc
  · intro hh T tr tc D _ dc
    exact hh.trans (Nat.mul_le_mul_left _ (z.2 T tr tc.ge D dc))

#print axioms min_survival
#print axioms sharp_deletion
#print axioms uniform_iff
end Windmill.FaultThreshold
