import Mathlib.Combinatorics.SetFamily.KruskalKatona
import Mathlib.Combinatorics.SetFamily.LYM
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Native families for block chords of the restricted Boolean fault spectrum. -/
set_option autoImplicit false
namespace Windmill.ColexBlocks
open Finset
variable {α : Type*} [DecidableEq α]

/-- All b-sets below some member of a family. No ambient Fintype is needed. -/
def down (b : ℕ) (T : Finset (Finset α)) : Finset (Finset α) := T.biUnion (powersetCard b)

@[simp] theorem mem_down {b : ℕ} {T : Finset (Finset α)} {y : Finset α} :
    y ∈ down b T ↔ ∃ x ∈ T, y ⊆ x ∧ y.card=b := by
  simp [down, mem_powersetCard]

/-- Double count the b-incidences from a family supported in an arbitrary finite V. -/
theorem down_incidence {V : Finset α} {r b : ℕ} {T : Finset (Finset α)}
    (hT : T ⊆ V.powersetCard r) :
    T.card*r.choose b ≤ (down b T).card*(V.card-b).choose (r-b) := by
  classical
  apply card_mul_le_card_mul (fun x y : Finset α => y ⊆ x)
  · intro x hx
    obtain ⟨_,xc⟩ := mem_powersetCard.mp (hT hx)
    rw [← xc, ← x.card_powersetCard]
    apply card_le_card
    intro y hy
    obtain ⟨ys,yc⟩ := mem_powersetCard.mp hy
    exact (mem_bipartiteAbove _).mpr ⟨mem_down.mpr ⟨x,hx,ys,yc⟩,ys⟩
  · intro y hy
    obtain ⟨x,hx,hyx,yc⟩ := mem_down.mp hy
    have yV := hyx.trans (mem_powersetCard.mp (hT hx)).1
    let U := T.bipartiteBelow (fun x y : Finset α => y ⊆ x) y
    have im : U.image (fun x => x \ y) ⊆ (V \ y).powersetCard (r-b) := by
      intro z hz
      obtain ⟨a,ha,rfl⟩ := mem_image.mp hz
      obtain ⟨ha,hy⟩ := (mem_bipartiteBelow _).mp ha
      obtain ⟨haV,hac⟩ := mem_powersetCard.mp (hT ha)
      exact mem_powersetCard.mpr ⟨sdiff_subset_sdiff haV (Subset.rfl), by
        rw [card_sdiff_of_subset hy,hac,yc]⟩
    have inj : Set.InjOn (fun x : Finset α => x \ y) (U : Set (Finset α)) := by
      intro a ha c hc he
      have asu := ((mem_bipartiteBelow _).mp ha).2
      have csu := ((mem_bipartiteBelow _).mp hc).2
      simpa [sdiff_union_of_subset asu,sdiff_union_of_subset csu] using
        congrArg (fun x : Finset α => x ∪ y) he
    simpa only [card_image_of_injOn inj,card_powersetCard,card_sdiff_of_subset yV,yc] using card_le_card im

/-- The all-ranks local LYM inequality, denominator-free. -/
theorem local_chord {V : Finset α} {r b : ℕ} {T : Finset (Finset α)}
    (hT : T ⊆ V.powersetCard r) (hr : r ≤ V.card) (hb : b ≤ r) :
    T.card*V.card.choose b ≤ (down b T).card*V.card.choose r := by
  have inc := down_incidence (b:=b) hT
  have deg : 0 < (V.card-b).choose (r-b) := Nat.choose_pos (by omega)
  apply Nat.le_of_mul_le_mul_right _ deg
  calc
    _ = T.card*(V.card.choose r*r.choose b) := by rw [Nat.choose_mul hb]; ring
    _ = T.card*r.choose b*V.card.choose r := by ring
    _ ≤ ((down b T).card*(V.card-b).choose (r-b))*V.card.choose r := Nat.mul_le_mul_right _ inc
    _ = _ := by ring


/-- A complete level on V, followed by a tail on a disjoint new element x. -/
def block (x : α) (V : Finset α) (r : ℕ) (T : Finset (Finset α)) :=
  V.powersetCard (r+1) ∪ T.image (insert x)

private theorem image_tail_card {x : α} {V : Finset α} {T : Finset (Finset α)}
    (hx : x ∉ V) (hT : ∀ a ∈ T, a ⊆ V) :
    (T.image (insert x)).card=T.card := by
  apply card_image_of_injOn
  intro a ha b hb eq
  have ea : x ∉ a := fun h => hx (hT a ha h)
  have eb : x ∉ b := fun h => hx (hT b hb h)
  simpa [ea,eb] using congrArg (fun s : Finset α => s.erase x) eq

theorem block_card {x : α} {V : Finset α} {r : ℕ} {T : Finset (Finset α)}
    (hx : x ∉ V) (hT : ∀ a ∈ T, a ⊆ V) :
    (block x V r T).card=V.card.choose (r+1)+T.card := by
  have dis : Disjoint (V.powersetCard (r+1)) (T.image (insert x)) := by
    rw [Finset.disjoint_left]
    intro a ha hb
    obtain ⟨c,_,rfl⟩ := mem_image.mp hb
    exact hx ((mem_powersetCard.mp ha).1 (mem_insert_self x c))
  rw [block,card_union_of_disjoint dis,card_powersetCard,image_tail_card hx hT]

/-- Taking a nonzero-rank lower shadow splits into a complete block and the
lower shadow one rank down on the tail. This holds even if the tail is not colex. -/
theorem down_block {x : α} {V : Finset α} {r b : ℕ} {T : Finset (Finset α)}
    (hx : x ∉ V) (hT : T ⊆ V.powersetCard r) (hb : b ≤ r) (hr : r+1 ≤ V.card) :
    down (b+1) (block x V r T) = block x V b (down b T) := by
  ext y
  constructor
  · intro hy
    obtain ⟨a,ha,ys,yc⟩ := mem_down.mp hy
    obtain ha | ha := mem_union.mp ha
    · exact mem_union_left _ (mem_powersetCard.mpr ⟨ys.trans (mem_powersetCard.mp ha).1,yc⟩)
    obtain ⟨c,hc,rfl⟩ := mem_image.mp ha
    have cV := (mem_powersetCard.mp (hT hc)).1
    by_cases hyx : x ∈ y
    · apply mem_union_right
      refine mem_image.mpr ⟨y.erase x, mem_down.mpr ⟨c,hc,?_,?_⟩,insert_erase hyx⟩
      · intro z hz
        exact (mem_insert.mp (ys (mem_erase.mp hz).2)).resolve_left (mem_erase.mp hz).1
      · rw [card_erase_of_mem hyx,yc]; omega
    · apply mem_union_left
      apply mem_powersetCard.mpr
      refine ⟨?_,yc⟩
      intro z hz
      exact cV ((mem_insert.mp (ys hz)).resolve_left (fun e => hyx (e ▸ hz)))
  · intro hy
    obtain hy | hy := mem_union.mp hy
    · obtain ⟨yV,yc⟩ := mem_powersetCard.mp hy
      obtain ⟨a,ys,avs,ac⟩ := exists_subsuperset_card_eq yV (by omega : y.card ≤ r+1) hr
      exact mem_down.mpr ⟨a,mem_union_left _ (mem_powersetCard.mpr ⟨avs,ac⟩),ys,yc⟩
    obtain ⟨c,hc,rfl⟩ := mem_image.mp hy
    obtain ⟨a,ha,ca,cc⟩ := mem_down.mp hc
    have cV := ca.trans (mem_powersetCard.mp (hT ha)).1
    have xc : x ∉ c := fun h => hx (cV h)
    exact mem_down.mpr ⟨insert x a,mem_union_right _ (mem_image_of_mem _ ha),
      insert_subset_insert _ ca,by rw [card_insert_of_notMem xc,cc]⟩

/-- Native-family chord over a complete binomial block. T is arbitrary. -/
theorem complete_block_chord {x : α} {V : Finset α} {r b : ℕ} {T : Finset (Finset α)}
    (hx : x ∉ V) (hT : T ⊆ V.powersetCard r) (hb : b ≤ r) (hr : r+1 ≤ V.card) :
    T.card*V.card.choose b + V.card.choose (b+1)*V.card.choose r ≤
      (down (b+1) (block x V r T)).card*V.card.choose r := by
  rw [down_block hx hT hb hr,block_card hx]
  · have h := local_chord (b:=b) hT (by omega) hb
    rw [add_mul]
    omega
  · intro a ha
    obtain ⟨z,hz,az,_⟩ := mem_down.mp ha
    exact az.trans (mem_powersetCard.mp (hT hz)).1

#print axioms down_incidence
#print axioms down_block
#print axioms complete_block_chord

end Windmill.ColexBlocks
