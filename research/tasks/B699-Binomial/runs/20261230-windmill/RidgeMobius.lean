import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Linarith

/-! An elementary ridge-traversal bound that does not use matroid theory.
Ridge connectivity is stated in the finite cut formulation, including the singleton case.
The last lemmas implement the rank/product step for components of rank at least two. -/
set_option autoImplicit false
open Finset
namespace Windmill.RidgeMobius

variable {α : Type*} [DecidableEq α]
def core (b : Finset α) (S : Finset (Finset α)) : Finset α := b.filter (fun x => ∀ a ∈ S, x∈a)

@[simp] theorem mem_core {b : Finset α} {S : Finset (Finset α)} {x : α} :
    x∈core b S ↔ x∈b ∧ ∀ a∈S,x∈a := by simp [core]

@[simp] theorem core_singleton (b : Finset α) : core b {b}=b := by ext; simp

theorem core_insert (b a : Finset α) (S : Finset (Finset α)) :
    core b (insert a S)=core b S ∩ a := by
  ext
  simp [and_left_comm,and_comm]

/-- Every nonempty proper subfamily has an outward neighbor differing by at most one loss. -/
def RidgeCut (F : Finset (Finset α)) : Prop := ∀ S⊆F, S.Nonempty → S≠F →
    ∃ p∈S,∃ a∈F,a∉S ∧ (p\a).card≤1

theorem ridge_traversal {b : Finset α} {F : Finset (Finset α)} (hb : b∈F)
    (HC : RidgeCut F) : b.card+1 ≤ (core b F).card + F.card := by
  classical
  let Good (S : Finset (Finset α)) := b∈S ∧ b.card+1 ≤ (core b S).card+S.card
  let Q := F.powerset.filter Good
  have sqm : ({b} : Finset (Finset α)) ∈ Q := by simp [Q,Good,hb]
  obtain ⟨S,hs,hmax⟩ := Q.exists_max_image Finset.card ⟨{b},sqm⟩
  have hh : S⊆F ∧ Good S := by simpa [Q] using hs
  by_cases sf : S=F
  · subst S
    exact hh.2.2
  obtain ⟨p,hp,a,af,na,hstep⟩ := HC S hh.1 ⟨b,hh.2.1⟩ sf
  have sub : core b S\a ⊆ p\a := by
    intro x hx
    obtain ⟨hc,hn⟩ := mem_sdiff.mp hx
    exact mem_sdiff.mpr ⟨(mem_core.mp hc).2 p hp,hn⟩
  have lim := (card_le_card sub).trans hstep
  have cnt := card_sdiff_add_card_inter (core b S) a
  have ic := card_insert_of_notMem na
  have qs : insert a S ∈ Q := by
    apply mem_filter.mpr
    refine ⟨mem_powerset.mpr (insert_subset af hh.1),mem_insert_of_mem hh.2.1,?_⟩
    rw [core_insert,ic]
    have before := hh.2.2
    omega
  have := hmax _ qs
  omega

/-- On a nontrivial ridge-connected family with exactly one cone, facets outnumber
or equal the size of each facet. Equality is allowed. -/
theorem facets_ge_rank {b : Finset α} {F : Finset (Finset α)}
    (hb : b∈F) (hc : RidgeCut F) (one : (core b F).card=1) :
    b.card≤F.card := by have := ridge_traversal hb hc; omega

theorem sum_pair_le_product {a b : ℕ} (ha : 2≤a) (hb : 2≤b) :
    a+b≤a*b := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_add_of_le ha
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le hb
  nlinarith

theorem sum_pair_eq_product_iff {a b : ℕ} (ha : 2≤a) (hb : 2≤b) :
    a+b=a*b ↔ a=2 ∧ b=2 := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_add_of_le ha
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le hb
  constructor
  · intro eq
    have eq' : c+d+c*d=0 := by nlinarith
    omega
  · rintro ⟨h,k⟩
    have : c=0 := by omega
    have : d=0 := by omega
    simp_all

theorem component_rank_le_product (L : List ℕ) (h : ∀ n∈L,2≤n) :
    L.sum≤L.prod := by
  induction L with
  | nil => simp
  | cons a L ih =>
    have ha := h a (by simp)
    have hl : ∀ n∈L,2≤n := fun n hn => h n (by simp [hn])
    cases L with
    | nil => simp
    | cons b T =>
      have hb := hl b (by simp)
      have hp := ih hl
      simp only [List.sum_cons,List.prod_cons] at hp ⊢
      have htwo : 2≤b+T.sum := by omega
      exact (sum_pair_le_product ha htwo).trans (Nat.mul_le_mul_left a hp)


theorem component_equality_classification (L : List ℕ) (h : ∀ n∈L,2≤n)
    (eq : L.sum=L.prod) : L.length=1 ∨ L=[2,2] := by
  rcases L with _|⟨a,T⟩
  · simp at eq
  rcases T with _|⟨b,T⟩
  · simp
  have ha := h a (by simp)
  have hb := h b (by simp)
  rcases T with _|⟨c,T⟩
  · simp only [List.sum_cons,List.sum_nil,add_zero,List.prod_cons,List.prod_nil,mul_one] at eq
    obtain ⟨rfl,rfl⟩ := (sum_pair_eq_product_iff ha hb).mp eq
    simp
  · have hc := h c (by simp)
    let K := b::c::T
    have hk : ∀ n∈K,2≤n := fun n hn => h n (by simp [K] at hn; simp [hn])
    have bound := component_rank_le_product K hk
    have size : 4≤K.sum := by dsimp [K]; omega
    change a+K.sum=a*K.prod at eq
    have lo := sum_pair_le_product ha (by omega : 2≤K.sum)
    have hi := Nat.mul_le_mul_left a bound
    have := (sum_pair_eq_product_iff ha (by omega : 2≤K.sum)).mp (show a+K.sum=a*K.sum by omega)
    omega

private theorem pair_atom_bound {a b : ℕ} (ha : 2≤a) (hb : 2≤b) (h : ¬(a=2 ∧ b=2)) :
    (a+1)+(b+1)≤a*b+1 := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_add_of_le ha
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le hb
  have z : 1≤c+d := by omega
  nlinarith [Nat.zero_le (c*d)]

private theorem larger_pair_bound {a b : ℕ} (ha : 2≤a) (hb : 4≤b) :
    (a+1)+(b+2)≤a*b+1 := by
  obtain ⟨c,rfl⟩ := Nat.exists_eq_add_of_le ha
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le hb
  nlinarith [Nat.zero_le (c*d)]

private theorem component_prod_pos (L : List ℕ) (h : ∀ n∈L,2≤n) : 1≤L.prod := by
  induction L with
  | nil => simp
  | cons a L ih =>
    have ha := h a (by simp)
    have ht := ih (fun n hn => h n (by simp [hn]))
    change 0<a*L.prod
    exact Nat.mul_pos (show 0<a by omega) (show 0<L.prod by omega)

theorem sharp_atom_bound (L : List ℕ) (h : ∀ n∈L,2≤n) :
    (L.map (·+1)).sum≤ L.prod+1+(if L.prod=4 then 1 else 0) := by
  induction L with
  | nil => simp
  | cons a L ih =>
    have ha := h a (by simp)
    have hl : ∀ n∈L,2≤n := fun n hn => h n (by simp [hn])
    have bound := ih hl
    rcases L with _|⟨b,L⟩
    · simp
    have hb := hl b (by simp)
    rcases L with _|⟨c,T⟩
    · simp only [List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,add_zero,List.prod_cons,
        List.prod_nil,mul_one]
      by_cases ab : a=2 ∧ b=2
      · rcases ab with ⟨rfl,rfl⟩; decide
      · have q := pair_atom_bound ha hb ab
        omega
    · let K := b::c::T
      have hc := hl c (by simp)
      have posT := component_prod_pos T (fun n hn => h n (by simp [hn]))
      have big : 4≤K.prod := by
        dsimp [K]
        exact le_trans (by decide : 4≤2*(2*1)) (Nat.mul_le_mul hb (Nat.mul_le_mul hc posT))
      have ee := larger_pair_bound ha big
      change (K.map (·+1)).sum ≤ K.prod+1+(if K.prod=4 then 1 else 0) at bound
      change (a+1)+(K.map (·+1)).sum≤a*K.prod+1+(if a*K.prod=4 then 1 else 0)
      split_ifs at bound ⊢ <;> omega

end Windmill.RidgeMobius
#print axioms Windmill.RidgeMobius.ridge_traversal
#print axioms Windmill.RidgeMobius.facets_ge_rank
#print axioms Windmill.RidgeMobius.component_rank_le_product
#print axioms Windmill.RidgeMobius.sum_pair_eq_product_iff
#print axioms Windmill.RidgeMobius.component_equality_classification
#print axioms Windmill.RidgeMobius.sharp_atom_bound