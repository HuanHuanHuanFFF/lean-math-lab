import RealRootCore
import Mathlib.Data.Finset.Slice
import Mathlib.Combinatorics.Matroid.Minor.Contract
import Mathlib.Algebra.Polynomial.RingDivision
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Data.Set.Card
import Mathlib.Tactic.Ring

/-! For the ordinary independence enumerator of an actual finite matroid, the multiplicity
at -1 is geometric: it counts exactly the coloops. The sign proof uses deletion and contraction
on the matroid ground set, permitting loops and ambient elements outside the ground set. -/
set_option autoImplicit false
open Finset Polynomial Matroid
open scoped BigOperators Polynomial
namespace Windmill.MatroidCone
variable {α : Type*} [Fintype α] [DecidableEq α]

noncomputable def faces (M : Matroid α) : Finset (Finset α) := by
  classical exact univ.filter fun s => M.Indep (s : Set α)

omit [DecidableEq α] in
@[simp] theorem mem_faces {M : Matroid α} {s : Finset α} :
    s∈faces M ↔ M.Indep (s : Set α) := by classical simp [faces]

noncomputable def F (M : Matroid α) : ℤ[X] := ∑ s∈faces M, X^s.card

noncomputable def rk (M : Matroid α) : ℕ := M.exists_isBase.choose.ncard

omit [Fintype α] [DecidableEq α] in
theorem rk_eq {M : Matroid α} {B : Set α} (hB : M.IsBase B) : rk M=B.ncard :=
  M.exists_isBase.choose_spec.ncard_eq_ncard_of_isBase hB

omit [DecidableEq α] in
private theorem del_face (M : Matroid α) (e : α) (s : Finset α) :
    s∈faces (M ＼ {e}) ↔ s∈faces M ∧ e∉s := by
  simp [Matroid.delete_indep_iff]

private theorem con_face {M : Matroid α} {e : α} (he : M.IsNonloop e) (s : Finset α) :
    s∈faces (M ／ {e}) ↔ e∉s ∧ insert e s∈faces M := by
  simp [he.contractElem_indep_iff]

theorem deletion_contraction {M : Matroid α} {e : α} (he : M.IsNonloop e) :
    F M=F (M ＼ {e})+X*F (M ／ {e}) := by
  classical
  let A := faces (M ＼ {e})
  let B := faces (M ／ {e})
  have nid : ∀ s∈B, e∉s := fun s hs => (con_face he s).mp hs |>.1
  have E : faces M = A ∪ B.image (insert e) := by
    ext s
    constructor
    · intro hs
      by_cases es : e∈s
      · apply mem_union_right; apply mem_image.mpr
        refine ⟨s.erase e, (con_face he _).mpr ⟨notMem_erase _ _,?_⟩, insert_erase es⟩
        rwa [insert_erase es]
      · exact mem_union_left _ ((del_face M e s).mpr ⟨hs,es⟩)
    · intro h
      rcases mem_union.mp h with a|b
      · exact ((del_face M e s).mp a).1
      · obtain ⟨t,ht,rfl⟩ := mem_image.mp b
        exact ((con_face he t).mp ht).2
  have dis : Disjoint A (B.image (insert e)) := by
    apply disjoint_left.mpr
    intro s ha hb
    obtain ⟨t,ht,rfl⟩ := mem_image.mp hb
    exact ((del_face M e _).mp ha).2 (mem_insert_self _ _)
  unfold F
  rw [E,sum_union dis, Finset.mul_sum]
  congr 1
  rw [Finset.sum_image]
  · apply sum_congr rfl
    intro t ht
    rw [card_insert_of_notMem (nid t ht),pow_succ,mul_comm]
  · intro a ha b hb eq
    have eq' := congrArg (fun s : Finset α => s.erase e) eq
    simpa [nid _ ha,nid _ hb] using eq'

omit [DecidableEq α] in
theorem loop_delete {M : Matroid α} {e : α} (he : M.IsLoop e) : F M = F (M ＼ {e}) := by
  have same : faces M=faces (M ＼ {e}) := by
    ext s
    rw [del_face]
    exact ⟨fun hs => ⟨hs,he.notMem_of_indep (mem_faces.mp hs)⟩,And.left⟩
  simp only [F,same]

theorem coloop_factor {M : Matroid α} {e : α} (he : M.IsColoop e) :
    F M=(1+X)*F (M ／ {e}) := by
  have minor := Matroid.contract_eq_delete_of_subset_coloops (M:=M)
    (X:={e}) (Set.singleton_subset_iff.mpr he)
  rw [deletion_contraction he.isNonloop,←minor]
  ring

omit [Fintype α] [DecidableEq α] in
private theorem coindep_not_coloop {M : Matroid α} {e : α} (eg : e∈M.E) (he : ¬ M.IsColoop e) :
    M.Coindep {e} := by
  rw [Matroid.isColoop_iff_forall_mem_isBase] at he
  push Not at he
  obtain ⟨B,hB,ne⟩ := he
  exact Matroid.coindep_iff_subset_compl_isBase.mpr ⟨B,hB,Set.singleton_subset_iff.mpr ⟨eg,ne⟩⟩

omit [Fintype α] [DecidableEq α] in
theorem rk_delete {M : Matroid α} {e : α} (eg : e∈M.E) (he : ¬ M.IsColoop e) :
    rk (M ＼ {e})=rk M := by
  obtain ⟨B,hB⟩ := (M ＼ {e}).exists_isBase
  have hb := ((coindep_not_coloop eg he).delete_isBase_iff.mp hB).1
  rw [rk_eq hB,rk_eq hb]

omit [DecidableEq α] in
theorem rk_con {M : Matroid α} {e : α} (he : M.IsNonloop e) :
    rk (M ／ {e})+1=rk M := by
  obtain ⟨B,hB⟩ := (M ／ {e}).exists_isBase
  obtain ⟨hb,dis⟩ := he.indep.contract_isBase_iff.mp hB
  have ne : e∉B := Set.disjoint_singleton_right.mp dis
  rw [rk_eq hB,rk_eq hb,Set.union_singleton,Set.ncard_insert_of_notMem ne]

omit [DecidableEq α] in
private theorem empty_val {M : Matroid α} (h : M.E=∅) : F M=1 ∧ rk M=0 := by
  have fam : faces M={∅} := by
    ext s
    constructor
    · intro hs
      have sub := (mem_faces.mp hs).subset_ground
      rw [h] at sub
      simpa using (show s=∅ from Finset.eq_empty_iff_forall_notMem.mpr (fun x hx => sub hx))
    · intro hs
      have : s=∅ := by simpa using hs
      subst s; simp
  have rb := M.exists_isBase.choose_spec.subset_ground
  rw [h] at rb
  simp [F,fam,rk,Set.subset_empty_iff.mp rb]

noncomputable def euler (M : Matroid α) : ℤ := (-1)^rk M * (F M).eval (-1)

omit [Fintype α] [DecidableEq α] in
theorem cofree_contract {M : Matroid α} {e : α} (hc : M.coloops=∅) :
    (M ／ {e}).coloops=∅ := by simp [Matroid.contract_coloops_eq,hc]

theorem euler_delete_contract {M : Matroid α} {e : α}
    (hn : M.IsNonloop e) (hc : ¬ M.IsColoop e) :
    euler M=euler (M ＼ {e})+euler (M ／ {e}) := by
  have rd := rk_delete hn.mem_ground hc
  have rc := rk_con hn
  simp only [euler,deletion_contraction hn,eval_add,eval_mul,eval_X,rd,←rc,pow_succ]
  ring

/-- The signed specialization is always nonnegative and is positive without coloops.
This is the elementary deletion–contraction form of the Tutte specialization T(0,1). -/
theorem euler_sign (M : Matroid α) :
    0≤euler M ∧ (M.coloops=∅ → 0<euler M) := by
  classical
  induction h : M.E.ncard using Nat.strong_induction_on generalizing M with
  | h n ih =>
    by_cases ex : M.coloops.Nonempty
    · obtain ⟨e,ce⟩ := ex
      have val : (F M).eval (-1)=0 := by rw [coloop_factor (show M.IsColoop e from ce)]; simp
      exact ⟨by simp [euler,val], fun no => False.elim (by simp [no] at ce)⟩
    · have no := Set.not_nonempty_iff_eq_empty.mp ex
      by_cases em : M.E=∅
      · obtain ⟨f,r⟩ := empty_val em
        simp [euler,f,r]
      · obtain ⟨e,eg⟩ := Set.nonempty_iff_ne_empty.mpr em
        have nc : ¬ M.IsColoop e := by change e∉M.coloops; simp [no]
        have rd := rk_delete eg nc
        have small : (M.E \ {e}).ncard<n := by
          have := Set.ncard_sdiff_singleton_add_one eg
          omega
        have sd : (M ＼ {e}).E.ncard<n := small
        have sc : (M ／ {e}).E.ncard<n := by rwa [Matroid.contract_ground]
        obtain ⟨dn,dp⟩ := ih _ sd _ rfl
        obtain ⟨cn,cp⟩ := ih _ sc _ rfl
        have cc := cp (cofree_contract (e:=e) no)
        have pos : 0<euler M := by
          rcases M.isLoop_or_isNonloop e eg with lp|nl
          · have eq := Matroid.contract_eq_delete_of_subset_loops (M:=M)
              (X:={e}) (Set.singleton_subset_iff.mpr lp)
            rw [eq] at cc
            simpa [euler,rd,←loop_delete lp] using cc
          · rw [euler_delete_contract nl nc]
            omega
        exact ⟨pos.le,fun _ => pos⟩

omit [DecidableEq α] in
theorem eval_zero (M : Matroid α) : (F M).eval 0=1 := by
  classical
  unfold F
  rw [eval_finsetSum]
  rw [sum_eq_single (∅ : Finset α)]
  · simp
  · intro b hb ne
    have nz : b.card≠0 := by simpa using ne
    simp [nz]
  · simp

omit [DecidableEq α] in
theorem F_ne_zero (M : Matroid α) : F M ≠ 0 := by
  intro f
  have h := eval_zero M
  simp [f] at h

/-- In contrast to arbitrary simplicial complexes, the multiplicity of -1 in the
independence enumerator of a finite matroid counts its actual ground-set coloops. -/
theorem multiplicity_exact (M : Matroid α) :
    (F M).rootMultiplicity (-1)=M.coloops.ncard := by
  classical
  induction h : M.coloops.ncard using Nat.strong_induction_on generalizing M with
  | h n ih =>
    by_cases ex : M.coloops.Nonempty
    · obtain ⟨e,ce⟩ := ex
      have m := Set.ncard_sdiff_singleton_add_one ce
      have c : (M ／ {e}).coloops.ncard+1=n := by rw [Matroid.contract_coloops_eq,m,h]
      have ihmult := ih _ (by omega : (M ／ {e}).coloops.ncard<n) _ rfl
      rw [coloop_factor (show M.IsColoop e from ce)]
      have form : (1+X:ℤ[X])=X-C (-1:ℤ) := by simp [add_comm]
      rw [form,rootMultiplicity_mul (mul_ne_zero (X_sub_C_ne_zero _) (F_ne_zero _)),
        rootMultiplicity_X_sub_C_self,ihmult]
      omega
    · have no := Set.not_nonempty_iff_eq_empty.mp ex
      rw [no,Set.ncard_empty] at h
      rw [←h]
      apply rootMultiplicity_eq_zero
      intro isroot
      have positive := (euler_sign M).2 no
      simp [euler,isroot.eq_zero] at positive

/-- Any certified algebraic Boolean factor supplies the same number of genuine coloop vertices. -/
theorem power_gives_coloops {M : Matroid α} {c : ℕ} (h : (1+X:ℤ[X])^c ∣ F M) :
    c≤M.coloops.ncard := by
  rw [←multiplicity_exact M,le_rootMultiplicity_iff (F_ne_zero M)]
  simpa [add_comm] using h

omit [DecidableEq α] in
theorem coefficient_layer (M : Matroid α) (k : ℕ) :
    (F M).coeff k = ((faces M).slice k).card := by
  classical
  simp [F,finsetSum_coeff,coeff_X_pow,Finset.slice,eq_comm]

noncomputable def groundFin (M : Matroid α) : Finset α := M.E.toFinite.toFinset

omit [DecidableEq α] in
theorem ground_card (M : Matroid α) : (groundFin M).card = M.E.ncard :=
  (Set.ncard_eq_toFinset_card _).symm

omit [DecidableEq α] in
theorem natDegree_le_ground (M : Matroid α) : (F M).natDegree≤M.E.ncard := by
  apply natDegree_sum_le_of_forall_le
  intro s hs
  have sub := (mem_faces.mp hs).subset_ground
  simpa using Set.ncard_le_ncard sub

theorem layer_one {M : Matroid α} (hl : ∀e∈M.E,M.IsNonloop e) :
    ((faces M).slice 1).card=M.E.ncard := by
  classical
  have fam : (faces M).slice 1=(groundFin M).image (fun e => ({e}:Finset α)) := by
    ext s
    constructor
    · intro mem
      obtain ⟨hs,one⟩ := mem_slice.mp mem
      obtain ⟨v,rfl⟩ := card_eq_one.mp one
      have gv := (mem_faces.mp hs).subset_ground (by simp : v∈(({v}:Finset α):Set α))
      exact mem_image.mpr ⟨v, by simpa [groundFin] using gv,rfl⟩
    · intro mem
      obtain ⟨v,gv,rfl⟩ := mem_image.mp mem
      have ind := (hl v (by simpa [groundFin] using gv)).indep
      exact mem_slice.mpr ⟨mem_faces.mpr (by simpa using ind),by simp⟩
  rw [fam,card_image_of_injective _ Finset.singleton_injective,ground_card]

/-- Counts the unordered rank-two nonfaces among *actual ground vertices*. -/
noncomputable def missingPairs (M : Matroid α) : ℕ :=
    M.E.ncard.choose 2 - ((faces M).slice 2).card

private theorem two_choose_two (r : ℕ) :
    2*(r.choose 2:ℤ)=(r:ℤ)*(r-1) := by
  rcases r with _|r
  · decide
  rcases r with _|r
  · decide
  have eq := Nat.descFactorial_eq_factorial_mul_choose (r+2) 2
  simp [Nat.descFactorial,Nat.factorial] at eq
  have val := congrArg (fun a : ℕ => (a:ℤ)) eq
  push_cast at val ⊢
  linarith

omit [DecidableEq α] in
theorem coeff_two_identity (M : Matroid α) :
    2*(F M).coeff 2=(M.E.ncard:ℤ)*((M.E.ncard:ℤ)-1)-2*(missingPairs M:ℤ) := by
  have sub : (faces M).slice 2 ⊆ (groundFin M).powersetCard 2 := by
    intro s hs
    obtain ⟨ind,two⟩ := mem_slice.mp hs
    have ground := (mem_faces.mp ind).subset_ground
    apply mem_powersetCard.mpr
    exact ⟨fun e he => by simpa [groundFin] using ground he,two⟩
  have le := card_le_card sub
  rw [card_powersetCard,ground_card] at le
  rw [coefficient_layer,missingPairs,Nat.cast_sub le,←two_choose_two]
  ring

/-- Real-rootedness and only delta invalid ground pairs leave at most 2 delta genuine
noncoloops. No assertion about simplicity, representability, or source of splitting. -/
theorem real_split_geometric_core {M : Matroid α} (hl : ∀ e∈M.E,M.IsNonloop e)
    (hs : ((F M).map (Int.castRingHom ℝ)).Splits) :
    (M.E \ M.coloops).ncard ≤ 2*missingPairs M := by
  have zero : (F M).coeff 0=1 := by rw [coeff_zero_eq_eval_zero,eval_zero]
  have one : (F M).coeff 1=(M.E.ncard:ℤ) := by rw [coefficient_layer,layer_one hl]
  have b := Windmill.RealRootCore.boolean_factor_of_splits M.E.ncard (missingPairs M) (F M)
    zero one (coeff_two_identity M) hs (natDegree_le_ground M)
  have := power_gives_coloops b
  rw [Set.ncard_sdiff (M.coloops_subset_ground)]
  omega

#print axioms Windmill.MatroidCone.real_split_geometric_core

#print axioms Windmill.MatroidCone.power_gives_coloops
#print axioms Windmill.MatroidCone.multiplicity_exact

#print axioms Windmill.MatroidCone.deletion_contraction
#print axioms Windmill.MatroidCone.coloop_factor
#print axioms Windmill.MatroidCone.euler_sign
end Windmill.MatroidCone