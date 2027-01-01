import ColexBlocks
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Data.Finset.Sort

/-! A numeric Kruskal–Katona formula derived from the native colex initial
segment theorem. A digit is represented by the element immediately *after*
the segment; saturated low digits are omitted, not counted as 0-sets. -/
set_option autoImplicit false
namespace Windmill.ColexDigits
open Finset Finset.Colex Windmill.ColexBlocks
open scoped FinsetFamily
variable {N : ℕ}

def before (X : Finset (Fin N)) : Finset (Finset (Fin N)) :=
  univ.filter fun z => z.card=X.card ∧ toColex z < toColex X

@[simp] theorem mem_before {X Y : Finset (Fin N)} :
    Y ∈ before X ↔ Y.card=X.card ∧ toColex Y < toColex X := by simp [before]

theorem before_initial (X : Finset (Fin N)) : IsInitSeg (before X) X.card :=
  ⟨fun _ hy => (mem_before.mp hy).1,fun _ _ hs ht =>
     mem_before.mpr ⟨ht.2, ht.1.trans (mem_before.mp hs).2⟩⟩

@[simp] theorem before_empty : before (∅ : Finset (Fin N)) = ∅ := by
  ext z; simp [before]

theorem below_max {x : Fin N} {X : Finset (Fin N)} (hX : ∀ z ∈ X, z < x) :
    before X ⊆ (Iio x).powersetCard X.card := by
  intro a ha
  obtain ⟨ac,ale⟩ := mem_before.mp ha
  exact mem_powersetCard.mpr ⟨fun z hz => mem_Iio.mpr (forall_lt_mono ale.le hX z hz),ac⟩

private theorem insert_cancel_lt {x : Fin N} {a b : Finset (Fin N)}
    (ha : x ∉ a) (hb : x ∉ b) :
    toColex (insert x a) < toColex (insert x b) ↔ toColex a < toColex b := by
  have z := toColex_sdiff_lt_toColex_sdiff
    (singleton_subset_iff.mpr (mem_insert_self x a))
    (singleton_subset_iff.mpr (mem_insert_self x b))
  simpa [sdiff_singleton_eq_erase,ha,hb] using z.symm

theorem before_split {x : Fin N} {X : Finset (Fin N)} (hX : ∀ z ∈ X, z < x) :
    before (insert x X) = block x (Iio x) X.card (before X) := by
  have hx : x ∉ X := fun h => (hX x h).false
  have top : ∀ z ∈ insert x X, z ≤ x := by
    intro z hz
    rcases mem_insert.mp hz with he|hm
    · exact le_of_eq he
    · exact (hX z hm).le
  ext y
  constructor
  · intro hy
    obtain ⟨yc,lt⟩ := mem_before.mp hy
    rw [card_insert_of_notMem hx] at yc
    have yl := forall_le_mono lt.le top
    by_cases xy : x ∈ y
    · apply mem_union_right
      refine mem_image.mpr ⟨y.erase x, mem_before.mpr ⟨?_,?_⟩,insert_erase xy⟩
      · rw [card_erase_of_mem xy,yc];omega
      · apply (insert_cancel_lt (notMem_erase x y) hx).mp
        rwa [insert_erase xy]
    · apply mem_union_left
      exact mem_powersetCard.mpr ⟨fun z hz => mem_Iio.mpr ((yl z hz).lt_of_ne (fun e => xy (e ▸ hz))), yc⟩
  · intro hy
    obtain hy|hy := mem_union.mp hy
    · obtain ⟨ys,yc⟩ := mem_powersetCard.mp hy
      apply mem_before.mpr
      refine ⟨by rwa [card_insert_of_notMem hx],toColex_lt_toColex_iff_exists_forall_lt.mpr ?_⟩
      exact ⟨x,mem_insert_self _ _,fun hm => (mem_Iio.mp (ys hm)).false,
        fun z hz _ => mem_Iio.mp (ys hz)⟩
    obtain ⟨a,ha,rfl⟩ := mem_image.mp hy
    have ax : x ∉ a := fun hm => (mem_Iio.mp ((mem_powersetCard.mp (below_max hX ha)).1 hm)).false
    obtain ⟨ac,ale⟩ := mem_before.mp ha
    exact mem_before.mpr ⟨by rw [card_insert_of_notMem ax,card_insert_of_notMem hx,ac],
      (insert_cancel_lt ax hx).mpr ale⟩

def pos (X : Finset (Fin N)) (x : Fin N) := (X.filter fun z => z ≤ x).card

/-- One-based digit positions; a minimal digit value j−1 contributes nothing
even for a target rank zero. A target of negative rank contributes nothing. -/
def code (X : Finset (Fin N)) (g : ℕ) :=
  ∑ x ∈ X, if pos X x ≤ x.val ∧ g ≤ pos X x then x.val.choose (pos X x - g) else 0

theorem code_insert {x : Fin N} {X : Finset (Fin N)} (hX : ∀ z ∈ X, z < x) (g : ℕ) :
    code (insert x X) g =
      (if X.card+1 ≤ x.val ∧ g ≤ X.card+1 then x.val.choose (X.card+1-g) else 0) + code X g := by
  have hx : x ∉ X := fun h => (hX x h).false
  have hf : X.filter (fun z => z ≤ x) = X := filter_true_of_mem (fun z hz => (hX z hz).le)
  have px : pos (insert x X) x=X.card+1 := by simp [pos,filter_insert,hf,card_insert_of_notMem hx]
  have pz : ∀ z ∈ X, pos (insert x X) z=pos X z := by
    intro z hz
    simp [pos, filter_insert,not_le.mpr (hX z hz)]
  unfold code
  rw [sum_insert hx,px]
  congr 1
  apply sum_congr rfl
  intro z hz;rw [pz z hz]


theorem before_card (X : Finset (Fin N)) : (before X).card=code X 0 := by
  induction X using Finset.induction_on_max with
  | empty => simp [code]
  | insert x X hX ih =>
    have xv : x ∉ Iio x := by simp
    have support := below_max hX
    rw [before_split hX,block_card xv (fun _ ha => (mem_powersetCard.mp (support ha)).1),
      Fin.card_Iio,ih,code_insert hX]
    by_cases h : X.card+1 ≤ x.val
    · simp [h]
    · simp [h,Nat.choose_eq_zero_of_lt (by omega : x.val < X.card+1)]

theorem code_above (X : Finset (Fin N)) {g : ℕ} (hg : X.card < g) : code X g=0 := by
  apply sum_eq_zero
  intro x _
  have p : pos X x < g := (card_le_card (filter_subset _ _)).trans_lt hg
  simp [not_le.mpr p]

theorem before_Iio (x : Fin N) : before (Iio x)=∅ := by
  apply eq_empty_iff_forall_notMem.mpr
  intro y hy
  obtain ⟨yc,yl⟩ := mem_before.mp hy
  obtain ⟨ys,_⟩ := mem_powersetCard.mp (below_max (fun z hz => mem_Iio.mp hz) hy)
  have e := eq_of_subset_of_card_le ys yc.ge
  exact yl.ne (congrArg toColex e)

private theorem down_at_zero {α : Type*} [DecidableEq α] {T : Finset (Finset α)}
    (h : T.Nonempty) : down 0 T={∅} := by
  ext y
  simp only [mem_down,card_eq_zero,mem_singleton]
  constructor
  · rintro ⟨_,_,_,rfl⟩;rfl
  · rintro rfl;obtain ⟨a,ha⟩ := h;exact ⟨a,ha,empty_subset _,rfl⟩

/-- Complete numeric rank of the iterated shadow of an initial segment,
including saturated minimal digits and target rank zero. -/
theorem down_before_card (X : Finset (Fin N)) (g : ℕ) (hg : g ≤ X.card) :
    (down (X.card-g) (before X)).card=code X g := by
  induction X using Finset.induction_on_max with
  | empty => simp [down,code]
  | insert x X hX ih =>
    have hx : x ∉ X := fun h => (hX x h).false
    have xv : x ∉ Iio x := by simp
    have sub : X ⊆ Iio x := fun z hz => mem_Iio.mpr (hX z hz)
    have support := below_max hX
    rw [card_insert_of_notMem hx] at hg ⊢
    rw [before_split hX,code_insert hX]
    by_cases full : X.card+1 ≤ x.val
    · have fv : X.card+1 ≤ (Iio x).card := by simpa using full
      rw [if_pos ⟨full,hg⟩]
      by_cases tail : g ≤ X.card
      · have shift : X.card+1-g=(X.card-g)+1 := by omega
        rw [shift,down_block xv support (Nat.sub_le ..) fv,block_card xv,Fin.card_Iio,ih tail]
        intro z hz
        obtain ⟨a,ha,za,_⟩ := mem_down.mp hz
        exact za.trans (mem_powersetCard.mp (support ha)).1
      · have e : X.card+1-g=0 := by omega
        have hn : ((Iio x).powersetCard (X.card+1)).Nonempty := by
          rw [← card_pos, card_powersetCard]; exact Nat.choose_pos fv
        obtain ⟨c,hc⟩ := hn
        have bf : (block x (Iio x) X.card (before X)).Nonempty := ⟨c,mem_union_left _ hc⟩
        rw [e,down_at_zero bf,code_above X (by omega)]
        simp
    · have e : X=Iio x := eq_of_subset_of_card_le sub (by rw [Fin.card_Iio];omega)
      have pre : before X=∅ := e ▸ before_Iio x
      have nolevel : (Iio x).powersetCard (X.card+1)=∅ := by
        rw [← card_eq_zero,card_powersetCard,Fin.card_Iio]
        exact Nat.choose_eq_zero_of_lt (by omega)
      have cz : code X g=0 := by
        by_cases tail : g ≤ X.card
        · rw [← ih tail,pre];simp [down]
        · exact code_above X (by omega)
      simp [full,block,pre,nolevel,down,cz]

/-- Relate native rank-b shadow families to Mathlib's iterated one-step shadow. -/
theorem down_eq_iterated {α : Type*} [DecidableEq α] {T : Finset (Finset α)}
    {r g : ℕ} (ht : (T : Set (Finset α)).Sized r) (hg : g ≤ r) :
    down (r-g) T=∂^[g] T := by
  ext y
  rw [mem_down,mem_shadow_iterate_iff_exists_sdiff]
  refine exists_congr (fun a => and_congr_right (fun ha => and_congr_right (fun ys => ?_)))
  have ac := ht ha
  have yc := card_le_card ys
  rw [card_sdiff_of_subset ys,ac]
  omega

/-- Numeric Kruskal–Katona bound in the actual finite ambient ground set. -/
theorem numeric_KK (X : Finset (Fin N)) {T : Finset (Finset (Fin N))} {g : ℕ}
    (ht : (T : Set (Finset (Fin N))).Sized X.card) (hg : g ≤ X.card)
    (hs : code X 0 ≤ T.card) :
    code X g ≤ (∂^[g] T).card := by
  have br := before_initial X
  rw [← down_before_card X g hg,down_eq_iterated br.1 hg]
  exact Finset.iterated_kk ht (by rwa [before_card]) br

#print axioms before_card
#print axioms down_before_card
#print axioms numeric_KK


/-- Every size in the proper range has exactly one next r-set in colex.
An omitted face encodes each proper cutoff; the entire level is the separate final endpoint. -/
theorem exists_boundary {r s : ℕ} (hs : s < N.choose r) :
    ∃ X : Finset (Fin N), X.card=r ∧ code X 0=s := by
  classical
  let L : Finset (Colex (Finset (Fin N))) :=
    ((univ : Finset (Fin N)).powersetCard r).map toColex.toEmbedding
  have hc : L.card=N.choose r := by simp [L]
  let e := L.orderEmbOfFin hc
  let i : Fin (N.choose r) := ⟨s,hs⟩
  let X : Finset (Fin N) := ofColex (e i)
  have memL (a : Finset (Fin N)) : toColex a ∈ L ↔ a.card=r := by simp [L]
  have xr : X.card=r := (memL X).mp (L.orderEmbOfFin_mem hc i)
  use X,xr
  rw [← before_card]
  let f : Fin (N.choose r) ↪ Finset (Fin N) := e.toEmbedding.trans ofColex.toEmbedding
  have eq : before X = (Iio i).map f := by
    ext y
    constructor
    · intro hy
      obtain ⟨yc,yl⟩ := mem_before.mp hy
      have ym : toColex y ∈ L := (memL y).mpr (yc.trans xr)
      have yr : toColex y ∈ Set.range e := by rw [L.range_orderEmbOfFin hc];exact ym
      obtain ⟨j,hj⟩ := yr
      have ji : j < i := e.lt_iff_lt.mp (by change e j < e i;rw [hj];exact yl)
      exact mem_map.mpr ⟨j,mem_Iio.mpr ji,congrArg ofColex hj⟩
    · intro hy
      obtain ⟨j,hj,rfl⟩ := mem_map.mp hy
      have yc : (f j).card=r := (memL _).mp (L.orderEmbOfFin_mem hc j)
      exact mem_before.mpr ⟨yc.trans xr.symm,e.strictMono (mem_Iio.mp hj)⟩
  rw [eq,card_map,Fin.card_Iio]

theorem unique_boundary {X Y : Finset (Fin N)} (hr : X.card=Y.card)
    (hs : code X 0=code Y 0) : X=Y := by
  have c : (before X).card=(before Y).card := by rwa [before_card,before_card]
  rcases lt_trichotomy (toColex X) (toColex Y) with h|e|h
  · exfalso
    have sub : before X ⊂ before Y := by
      refine Finset.ssubset_iff_subset_ne.mpr ⟨?_,?_⟩
      · intro z hz
        exact mem_before.mpr ⟨(mem_before.mp hz).1.trans hr,(mem_before.mp hz).2.trans h⟩
      · intro eq
        have hm : X ∈ before Y := mem_before.mpr ⟨hr,h⟩
        rw [← eq] at hm
        exact (mem_before.mp hm).2.false
    exact (card_lt_card sub).ne c
  · exact toColex.injective e
  · exfalso
    have sub : before Y ⊂ before X := by
      refine Finset.ssubset_iff_subset_ne.mpr ⟨?_,?_⟩
      · intro z hz
        exact mem_before.mpr ⟨(mem_before.mp hz).1.trans hr.symm,(mem_before.mp hz).2.trans h⟩
      · intro eq
        have hm : Y ∈ before X := mem_before.mpr ⟨hr.symm,h⟩
        rw [← eq] at hm
        exact (mem_before.mp hm).2.false
    exact (card_lt_card sub).ne c.symm

/-- For every size there is a unique boundary r-set whose binomial-digit
formula simultaneously gives all minimum shadow sizes. Minimums are attained. -/
theorem sharp_all_ranks {r s : ℕ} (hs : s < N.choose r) :
    ∃! X : Finset (Fin N), X.card=r ∧ code X 0=s ∧
      ∀ g ≤ r, (∃ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized r ∧
        T.card=s ∧ (∂^[g] T).card=code X g) ∧
        ∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized r →
          s ≤ T.card → code X g ≤ (∂^[g] T).card := by
  obtain ⟨X,hx,hc⟩ := exists_boundary hs
  refine ⟨X,⟨hx,hc,?_⟩,?_⟩
  · intro g hg
    have hg' : g ≤ X.card := hx ▸ hg
    have hseg := (before_initial X).1
    constructor
    · exact ⟨before X,hx ▸ hseg,(before_card X).trans hc,by
        rw [← down_eq_iterated hseg hg',down_before_card X g hg']⟩
    · intro T ht ht'
      exact numeric_KK X (hx ▸ ht) hg' (hc ▸ ht')
  · intro Y hy
    exact unique_boundary (hy.1.trans hx.symm) (hy.2.1.trans hc.symm)

#print axioms exists_boundary
#print axioms sharp_all_ranks

end Windmill.ColexDigits
