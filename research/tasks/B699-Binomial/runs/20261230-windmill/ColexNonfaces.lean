import Mathlib.Combinatorics.SetFamily.KruskalKatona
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-! Colex completion, and the first rank containing a minimal nonface off the last vertex.
Separates a polynomial Boolean factor from actual Boolean directions in a simplicial complex. -/
set_option autoImplicit false
open Finset
open Finset.Colex
open scoped FinsetFamily
namespace Windmill.ColexNonfaces

abbrev Family (n : ℕ) := Finset (Finset (Fin n))
def Hereditary {n : ℕ} (A : Family n) : Prop :=
  ∀ ⦃s t : Finset (Fin n)⦄, s∈A → t⊆s → t∈A

private theorem init_card_exists {n k : ℕ} (v : ℕ) (bound : v≤n.choose k) :
    ∃ C : Family n, IsInitSeg C k ∧ C.card = v := by
  classical
  induction v with
  | zero => exact ⟨∅,isInitSeg_empty,rfl⟩
  | succ v ih =>
    obtain ⟨C,hC,hv⟩ := ih (by omega)
    let all := (univ : Finset (Fin n)).powersetCard k
    have allcard : all.card=n.choose k := by simp [all]
    have ne : (all \ C).Nonempty := by
      obtain ⟨x,hx,hxc⟩ := exists_mem_notMem_of_card_lt_card (s:=C) (t:=all) (by omega)
      exact ⟨x,mem_sdiff.2 ⟨hx,hxc⟩⟩
    obtain ⟨x,hx,hmin⟩ := exists_min_image _ (fun y => toColex y) ne
    obtain ⟨hxa,hxc⟩ := mem_sdiff.mp hx
    have hxk : x.card=k := (mem_powersetCard.mp hxa).2
    refine ⟨insert x C, ⟨?_,?_⟩, by simp [hxc,hv]⟩
    · intro s hs
      rcases mem_insert.mp hs with rfl|hs
      · exact hxk
      · exact hC.1 hs
    · intro s t hs ht
      rcases mem_insert.mp hs with rfl|hs
      · by_cases hc : t∈C
        · exact mem_insert_of_mem hc
        · obtain ⟨hlt,htk⟩ := ht
          have ha : t∈all := mem_powersetCard.mpr ⟨subset_univ _,htk⟩
          exact False.elim ((not_lt_of_ge (hmin t (mem_sdiff.mpr ⟨ha,hc⟩))) hlt)
      · exact mem_insert_of_mem (hC.2 hs ht)

private theorem layer_bound {n : ℕ} (A : Family n) (k : ℕ) :
    (A.slice k).card ≤ n.choose k := by
  have s : A.slice k ⊆ (univ : Finset (Fin n)).powersetCard k := by
    intro t ht
    exact mem_powersetCard.mpr ⟨subset_univ _,(mem_slice.mp ht).2⟩
  simpa using card_le_card s

noncomputable def layer {n : ℕ} (A : Family n) (k : ℕ) : Family n :=
  Classical.choose (init_card_exists _ (layer_bound A k))

theorem layer_init {n : ℕ} (A : Family n) (k : ℕ) : IsInitSeg (layer A k) k :=
  (Classical.choose_spec (init_card_exists _ (layer_bound A k))).1

theorem layer_card {n : ℕ} (A : Family n) (k : ℕ) :
    (layer A k).card=(A.slice k).card :=
  (Classical.choose_spec (init_card_exists _ (layer_bound A k))).2

private theorem initial_inclusion {n k : ℕ} {A B : Family n}
    (a : IsInitSeg A k) (b : IsInitSeg B k) (h : A.card≤B.card) : A⊆B := by
  rcases a.total b with inc|rev
  · exact inc
  · exact (eq_of_subset_of_card_le rev h).ge

theorem shadow_layer {n : ℕ} {A : Family n} (a : Hereditary A) (k : ℕ) :
    (layer A (k+1)).shadow ⊆ layer A k := by
  have old : (A.slice (k+1)).shadow ⊆ A.slice k := by
    intro t ht
    obtain ⟨s,hs,x,hx,rfl⟩ := mem_shadow_iff.mp ht
    obtain ⟨ha,hc⟩ := mem_slice.mp hs
    exact mem_slice.mpr ⟨a ha (erase_subset _ _),by rw [card_erase_of_mem hx,hc]; omega⟩
  apply initial_inclusion (by simpa using (layer_init A (k+1)).shadow) (layer_init A k)
  rw [layer_card A k]
  exact (kruskal_katona sized_slice (layer_card A (k+1)).le (layer_init A (k+1))).trans (card_le_card old)

noncomputable def compress {n : ℕ} (A : Family n) : Family n := by
  classical exact univ.filter fun s => s∈layer A s.card

@[simp] theorem mem_compress {n : ℕ} {A : Family n} {s : Finset (Fin n)} :
    s∈compress A ↔ s∈layer A s.card := by classical simp [compress]

theorem compress_slice {n : ℕ} (A : Family n) (k : ℕ) : (compress A).slice k = layer A k := by
  ext s
  simp only [mem_slice,mem_compress]
  constructor
  · rintro ⟨hx,eq⟩
    simpa [eq] using hx
  · intro hx
    have hk := (layer_init A k).1 hx
    exact ⟨by simpa [hk] using hx,hk⟩

theorem compress_hereditary {n : ℕ} {A : Family n} (a : Hereditary A) : Hereditary (compress A) := by
  classical
  intro s
  induction s using Finset.strongInductionOn with
  | _ s ih =>
    intro t hs ts
    rcases eq_or_ne t s with eq|ne
    · rwa [eq]
    · have miss : ¬s⊆t := fun st => ne (Subset.antisymm ts st)
      obtain ⟨x,hx,nxt⟩ := Finset.not_subset.mp miss
      have drop : (s.erase x).card+1 = s.card := card_erase_add_one hx
      have sh : s.erase x∈(layer A ((s.erase x).card+1)).shadow := by
        rw [drop]
        exact erase_mem_shadow (mem_compress.mp hs) hx
      exact ih (s.erase x) (erase_ssubset hx) (mem_compress.mpr (shadow_layer a _ sh))
        (subset_erase.mpr ⟨ts,nxt⟩)

def avoid {n : ℕ} (k : ℕ) : Family (n+1) :=
  ((univ : Finset (Fin (n+1))).erase (Fin.last n)).powersetCard k

theorem avoid_card {n : ℕ} (k : ℕ) : (avoid (n:=n) k).card=n.choose k := by
  simp [avoid]

@[simp] theorem mem_avoid {n k : ℕ} {s : Finset (Fin (n+1))} :
    s ∈ avoid k ↔ Fin.last n ∉ s ∧ s.card=k := by
  simp [avoid,subset_erase]

theorem avoid_init {n : ℕ} (k : ℕ) : IsInitSeg (avoid (n:=n) k) k := by
  refine ⟨fun _ hs => (mem_avoid.mp hs).2, ?_⟩
  intro s t hs ht
  obtain ⟨hn,-⟩ := mem_avoid.mp hs
  obtain ⟨lt,ct⟩ := ht
  refine mem_avoid.mpr ⟨?_,ct⟩
  intro mem
  obtain ⟨b,hb,-,e⟩ := toColex_le_toColex.mp lt.le mem hn
  exact hn ((le_antisymm (Fin.le_last b) e) ▸ hb)

/-- At the first rank where the number of faces falls below the number of sets avoiding the
last vertex, the compressed complex has a minimal nonface of exactly that size avoiding it. -/
theorem first_deficient_rank {n k : ℕ} (A : Family (n+1))
    (lo : ∀j<k, n.choose j ≤ (A.slice j).card)
    (hi : (A.slice k).card<n.choose k) :
    ∃ S : Finset (Fin (n+1)), S.card=k ∧ Fin.last n ∉ S ∧ S∉compress A ∧
      ∀ T, T ⊂ S → T∈compress A := by
  have e : (layer A k).card < (avoid (n:=n) k).card := by rwa [layer_card,avoid_card]
  obtain ⟨S,hS,nS⟩ := exists_mem_notMem_of_card_lt_card e
  obtain ⟨avo,ck⟩ := mem_avoid.mp hS
  refine ⟨S,ck,avo, ?_, ?_⟩
  · simpa [ck] using nS
  · intro T tS
    have ct : T.card<k := ck ▸ card_lt_card tS
    have atT : T∈avoid T.card := mem_avoid.mpr ⟨fun v => avo (tS.le v),rfl⟩
    apply mem_compress.mpr
    apply initial_inclusion (avoid_init _) (layer_init A T.card) ?_ atT
    rw [avoid_card,layer_card]
    exact lo _ ct

/-- The rank family obtained by forbidding two specified faces (later: two disjoint pairs). -/
def twobar {n : ℕ} (E D : Finset (Fin n)) : Family n :=
  univ.filter fun s => ¬E⊆s ∧ ¬D⊆s

theorem twobar_hereditary {n : ℕ} (E D : Finset (Fin n)) : Hereditary (twobar E D) := by
  intro s t hs ts
  simp only [twobar,mem_filter,mem_univ,true_and] at hs ⊢
  exact ⟨fun bad => hs.1 (bad.trans ts),fun bad => hs.2 (bad.trans ts)⟩

def up {n : ℕ} (E : Finset (Fin n)) (k : ℕ) : Family n :=
  ((univ : Finset (Fin n)).powersetCard k).filter (E⊆·)

def supersets (n k d : ℕ) : ℕ := if d≤k then (n-d).choose (k-d) else 0

theorem up_card {n : ℕ} (E : Finset (Fin n)) (k : ℕ) :
    (up E k).card=supersets n k E.card := by
  by_cases h : E.card≤k
  · simp [up,supersets,h,card_filter_powersetCard_subset _ _ _ (subset_univ E) h]
  · have em : up E k=∅ := by
      apply eq_empty_iff_forall_notMem.mpr
      intro t ht
      obtain ⟨ha,he⟩ := mem_filter.mp ht
      exact h ((mem_powersetCard.mp ha).2 ▸ card_le_card he)
    simp [em,supersets,h]

theorem twobar_slice_count {n : ℕ} (E D : Finset (Fin n)) (k : ℕ) :
    ((twobar E D).slice k).card + supersets n k E.card + supersets n k D.card =
    n.choose k + supersets n k (E∪D).card := by
  classical
  let U := (univ : Finset (Fin n)).powersetCard k
  have part : (twobar E D).slice k = U \ (up E k ∪ up D k) := by
    ext s
    simp [twobar,mem_slice,U,up]
    tauto
  have inter : up E k ∩ up D k = up (E∪D) k := by
    ext s
    simp [up,union_subset_iff]
    tauto
  have sub : up E k ∪ up D k ⊆ U := union_subset (filter_subset _ _) (filter_subset _ _)
  have c := card_union_add_card_inter (up E k) (up D k)
  rw [inter] at c
  have cu : U.card=n.choose k := by simp [U]
  have csub := card_le_card sub
  rw [←up_card,←up_card,←up_card,part,card_sdiff_of_subset sub]
  omega

private theorem nondeficient_lower {n : ℕ} {E D : Finset (Fin (n+1))}
    (e : E.card=2) (d : D.card=2) {k : ℕ} (hk : k ≤ (n+1)/2) :
    n.choose k ≤ ((twobar E D).slice k).card := by
  have c := twobar_slice_count E D k
  rw [e,d] at c
  match k with
  | 0 =>
    rw [show supersets (n+1) 0 2=0 by simp [supersets], Nat.choose_zero_right] at c
    rw [Nat.choose_zero_right]
    omega
  | 1 =>
    simp [supersets] at c
    simpa using (show n ≤ ((twobar E D).slice 1).card by omega)
  | k+2 =>
    have hn : 0<n := by omega
    have rc : n.choose (k+1) = (n-1).choose k+(n-1).choose (k+1) := by
      have v := Nat.choose_succ_succ (n-1) k
      simpa [Nat.succ_eq_add_one,show n-1+1=n by omega] using v
    have inc := Nat.choose_le_succ_of_lt_half_left (n:=n-1) (r:=k) (by omega)
    have row : (n+1).choose (k+2)= n.choose (k+1)+n.choose (k+2) := Nat.choose_succ_succ _ _
    simp only [supersets,show 2≤k+2 by omega,if_true,show n+1-2=n-1 by omega,
      show k+2-2=k by omega] at c
    omega

private theorem deficient_top {n : ℕ} {E D : Finset (Fin (n+1))}
    (h : Disjoint E D) : ((twobar E D).slice n).card < n.choose n := by
  classical
  have em : (twobar E D).slice n=∅ := by
    apply eq_empty_iff_forall_notMem.mpr
    intro t ht
    obtain ⟨ha,ct⟩ := mem_slice.mp ht
    obtain ⟨a,b⟩ := (show ¬E⊆t ∧ ¬D⊆t from by simpa [twobar] using ha)
    obtain ⟨u,hu,ut⟩ := Finset.not_subset.mp a
    obtain ⟨v,hv,vt⟩ := Finset.not_subset.mp b
    have uv : u≠v := fun eq => disjoint_left.mp h (eq ▸ hu) hv
    have comp : tᶜ.card=1 := by simp [card_compl,ct]
    have pair : ({u,v}:Finset (Fin (n+1))) ⊆ tᶜ := insert_subset_iff.mpr ⟨mem_compl.mpr ut,singleton_subset_iff.mpr (mem_compl.mpr vt)⟩
    have w := card_le_card pair
    simp [uv,comp] at w
  simp [em]

/-- A fixed pair of disjoint missing edges can be colex-realized with the very same
f-vector and a minimal nonface of size strictly greater than half the vertex set. -/
theorem giant_nonface {n : ℕ} {E D : Finset (Fin (n+1))}
    (e : E.card=2) (d : D.card=2) (h : Disjoint E D) :
    let A := twobar E D
    Hereditary (compress A) ∧ (∀ k, ((compress A).slice k).card = (A.slice k).card) ∧
      ∃ S : Finset (Fin (n+1)), (n+1)/2 < S.card ∧ S∉compress A ∧
        (∀ T, T⊂S → T∈compress A) := by
  classical
  dsimp only
  refine ⟨compress_hereditary (twobar_hereditary E D),fun k => ?_, ?_⟩
  · rw [compress_slice,layer_card]
  · have ex : ∃ k, ((twobar E D).slice k).card<n.choose k :=
      ⟨n,deficient_top h⟩
    let k:=Nat.find ex
    have hi : ((twobar E D).slice k).card<n.choose k := Nat.find_spec ex
    have lo : ∀ j<k, n.choose j ≤ ((twobar E D).slice j).card := by
      intro j hj
      exact Nat.le_of_not_gt (Nat.find_min ex hj)
    obtain ⟨S,cs,-,bad,minimal⟩ := first_deficient_rank (twobar E D) lo hi
    have large : (n+1)/2<k := by
      by_contra! sm
      exact (Nat.not_le_of_gt hi) (nondeficient_lower e d sm)
    exact ⟨S,cs ▸ large,bad,minimal⟩

private theorem incidence_supersets (n k d : ℕ) :
    n.choose d * supersets n k d = n.choose k * k.choose d := by
  by_cases kd : d≤k
  · simpa [supersets,kd] using (Nat.choose_mul (n:=n) kd).symm
  · simp [supersets,kd,Nat.choose_eq_zero_of_lt (by omega : k<d)]

private theorem six_choose_three (r : ℕ) :
    6*(r.choose 3 : ℤ)=(r:ℤ)*(r-1)*(r-2) := by
  rcases r with _|r
  · decide
  rcases r with _|r
  · decide
  rcases r with _|r
  · decide
  have h := Nat.descFactorial_eq_factorial_mul_choose (r+3) 3
  simp [Nat.descFactorial, Nat.factorial] at h
  push_cast
  have cast := congrArg (fun a : ℕ => (a:ℤ)) h
  push_cast at cast
  linarith

/-- Exact signed transition for a colex-compressed two-pair family; q=N-1, t=k-1. -/
theorem two_pair_threshold {q t : ℕ} {E D : Finset (Fin (q+1))}
    (e : E.card=2) (d : D.card=2) (dis : Disjoint E D) (large : 3≤q) (pos : t<q) :
    ((twobar E D).slice (t+1)).card < q.choose (t+1) ↔
      (t:ℤ)^2+((q:ℤ)-3)*t > ((q:ℤ)-1)*(q-2) := by
  have un : (E∪D).card=4 := by rw [card_union_of_disjoint dis,e,d]
  have raw := twobar_slice_count E D (t+1)
  rw [e,d,un,Nat.choose_succ_succ] at raw
  have shift₁ : supersets (q+1) (t+1) 2=supersets q t 1 := by
    unfold supersets
    by_cases a : 1≤t <;> simp [a,show (2≤t+1) ↔ 1≤t by omega]
  have shift₃ : supersets (q+1) (t+1) 4=supersets q t 3 := by
    unfold supersets
    by_cases a : 3≤t <;> simp [a,show (4≤t+1) ↔ 3≤t by omega]
  rw [shift₁,shift₃] at raw
  let C : ℤ := ((twobar E D).slice (t+1)).card
  let W : ℤ := q.choose (t+1)
  let Z : ℤ := q.choose t
  let E₁ : ℤ := supersets q t 1
  let E₃ : ℤ := supersets q t 3
  have hr : C+E₁+E₁=Z+W+E₃ := by
    dsimp [C,E₁,E₃,Z,W]; exact_mod_cast raw
  have r₁ := incidence_supersets q t 1
  simp only [Nat.choose_one_right] at r₁
  have h₁ : (q:ℤ)*E₁=Z*t := by dsimp [E₁,Z]; exact_mod_cast r₁
  have h₃ : (q:ℤ)*(q-1)*(q-2)*E₃=Z*t*(t-1)*(t-2) := by
    have r₃ : (q.choose 3:ℤ)*E₃=Z*(t.choose 3:ℤ) := by
      dsimp [E₃,Z]; exact_mod_cast incidence_supersets q t 3
    calc
      _ = 6*(q.choose 3 : ℤ)*E₃ := by rw [six_choose_three]
      _ = Z*(6*(t.choose 3:ℤ)) := by linear_combination 6*r₃
      _ = _ := by rw [six_choose_three]; ring
  have key : ((q:ℤ)*(q-1)*(q-2))*(W-C) =
      (Z*(q-t))*(t^2+((q:ℤ)-3)*t-(q-1)*(q-2)) := by
    linear_combination -((q:ℤ)*(q-1)*(q-2))*hr + 2*((q:ℤ)-1)*(q-2)*h₁ - h₃
  have q3 : (3:ℤ)≤q := by exact_mod_cast large
  have tq : (t:ℤ)<q := by exact_mod_cast pos
  have left : (0:ℤ)<(q:ℤ)*(q-1)*(q-2) := by exact mul_pos (mul_pos (by omega) (by omega)) (by omega)
  have z : 0<Z := by dsimp [Z]; exact_mod_cast Nat.choose_pos pos.le
  have right : 0<Z*((q:ℤ)-t) := mul_pos z (sub_pos.mpr tq)
  have sgn := congrArg (fun x : ℤ => 0<x) key
  have eqv : (0 < W-C) ↔ 0 < (t:ℤ)^2+((q:ℤ)-3)*t-(q-1)*(q-2) := by
    simpa [left,right] using Iff.of_eq sgn
  change (((twobar E D).slice (t+1)).card < q.choose (t+1)) ↔ _
  simpa only [sub_pos,C,W,Int.ofNat_lt] using eqv

#print axioms Windmill.ColexNonfaces.two_pair_threshold

#print axioms Windmill.ColexNonfaces.twobar_slice_count
#print axioms Windmill.ColexNonfaces.giant_nonface

#print axioms Windmill.ColexNonfaces.compress_hereditary
#print axioms Windmill.ColexNonfaces.compress_slice
#print axioms Windmill.ColexNonfaces.first_deficient_rank
end Windmill.ColexNonfaces