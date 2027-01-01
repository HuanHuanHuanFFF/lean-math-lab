import MatroidCone
import ClosureMass
import Matroid.Flat.Lattice

set_option autoImplicit false
open Finset Polynomial
open scoped BigOperators
namespace Windmill.MatroidMobius
open Windmill.MatroidCone
variable {α : Type*} [Fintype α] [DecidableEq α]
open scoped Classical

private noncomputable def flatFin (M : Matroid α) (q : M.FlatOf) : Finset α :=
  (q : Set α).toFinite.toFinset
omit [DecidableEq α] in
@[simp] private theorem coe_flatFin (M : Matroid α) (q : M.FlatOf) :
    ↑(flatFin M q)=(q : Set α) := Set.Finite.coe_toFinset _
omit [DecidableEq α] in
@[simp] theorem coe_groundFin (M : Matroid α) : ↑(groundFin M)=M.E := Set.Finite.coe_toFinset _

private instance finiteFlats (M : Matroid α) : Finite M.FlatOf := by
  unfold Matroid.FlatOf; infer_instance

/-- The actual bottom-to-top Mathlib incidence-algebra Möbius function of the flat lattice. -/
noncomputable def muFlat (M : Matroid α) : ℤ := by
  classical
  letI : Fintype M.FlatOf := Fintype.ofFinite _
  letI : LocallyFiniteOrder M.FlatOf := Fintype.toLocallyFiniteOrder
  exact IncidenceAlgebra.mu ℤ (⊥:M.FlatOf) ⊤

noncomputable def spanningMass (M : Matroid α) : ℤ :=
  ∑ S∈(groundFin M).powerset, if M.Spanning (S:Set α) then (-1:ℤ)^S.card else 0

/-- Direct crosscut formula on actual flats and actual spanning subsets. -/
theorem spanning_eq_mu (M : Matroid α) [M.Loopless] : spanningMass M=muFlat M := by
  classical
  let _ : Fintype M.FlatOf := Fintype.ofFinite _
  let _ : LocallyFiniteOrder M.FlatOf := Fintype.toLocallyFiniteOrder
  let cl : Finset α → M.FlatOf := fun S => M.flatClosure (S:Set α)
  have small (q : M.FlatOf) : flatFin M q⊆groundFin M := by
    intro x hx
    change x ∈ M.E.toFinite.toFinset
    simpa [flatFin] using q.coe_subset_ground (by simpa [flatFin] using hx)
  have emp (q : M.FlatOf) : flatFin M q=∅ ↔ q=⊥ := by
    rw [←Matroid.FlatOf.coe_inj]
    change _ ↔ (q:Set α)=M.loops
    simp [flatFin]
  have gc (q : M.FlatOf) (S : Finset α) (hS : S⊆groundFin M) :
      cl S≤q ↔ S⊆flatFin M q := by
    have hg : (S:Set α)⊆M.E := by simpa using (show (S:Set α)⊆↑(groundFin M) from hS)
    change M.closure (S:Set α)⊆(q:Set α) ↔ _
    constructor
    · intro h x hx
      have hq := h (M.subset_closure _ hg hx)
      simpa [flatFin] using hq
    · intro h
      apply q.coe_isFlat.closure_subset_of_subset
      intro x hx
      simpa [flatFin] using h hx
  have eq := ClosureMass.fiber_is_mobius (groundFin M) cl (flatFin M) small emp gc ⊤
  change _=IncidenceAlgebra.mu ℤ (⊥:M.FlatOf) ⊤
  rw [←eq]
  unfold ClosureMass.fiber spanningMass
  apply sum_congr rfl
  intro S hS
  have hg : (S:Set α)⊆M.E := by
    simpa using (show (S:Set α)⊆↑(groundFin M) from mem_powerset.mp hS)
  have iff : M.Spanning (S:Set α) ↔ cl S=⊤ := by
    rw [Matroid.spanning_iff_closure_eq hg,←Matroid.FlatOf.coe_inj]
    rfl
  simp [iff]

omit [Fintype α] in
private theorem sdiff_twice {U S : Finset α} (h : S⊆U) : U\(U\S)=S := by
  ext x; simp only [mem_sdiff]; by_cases hx : x∈S
  · simp [hx,h hx]
  · simp [hx]

omit [Fintype α] in
private theorem sign_compl {U S : Finset α} (h : S⊆U) :
    (-1:ℤ)^S.card=(-1:ℤ)^U.card * (-1:ℤ)^(U\S).card := by
  have c := card_sdiff_add_card_eq_card h
  rw [←c,pow_add]
  have sq : ((-1:ℤ)^(U\S).card)^2=1 := by
    rw [←pow_mul,mul_comm,pow_mul]; simp
  nlinarith only [congrArg (fun z : ℤ => z*(-1)^S.card) sq]

theorem spanning_eq_dual_eval (M : Matroid α) :
    spanningMass M=(-1:ℤ)^M.E.ncard * (F M✶).eval (-1) := by
  classical
  let E := groundFin M
  let A := E.powerset.filter fun S : Finset α => M.Spanning (S:Set α)
  let B := faces M✶
  have left (S) (h : S∈A) : E\S∈B := by
    rcases mem_filter.mp h with ⟨hs,hsp⟩
    have hg : (S:Set α)⊆M.E := by simpa [E] using (show (S:Set α)⊆↑(groundFin M) from mem_powerset.mp hs)
    have ico := (Matroid.spanning_iff_compl_coindep hg).mp hsp
    rw [mem_faces]
    change M.Coindep ↑(E\S)
    simpa [E] using ico
  have right (I) (h : I∈B) : E\I∈A := by
    apply mem_filter.mpr
    refine ⟨mem_powerset.mpr sdiff_subset,?_⟩
    have co : M.Coindep (I:Set α) := mem_faces.mp h
    simpa [E] using co.compl_spanning
  unfold spanningMass F
  rw [←sum_filter,eval_finsetSum,mul_sum,←ground_card M]
  apply sum_nbij' (fun S => E\S) (fun I => E\I) left right
  · intro S hs; exact sdiff_twice (mem_powerset.mp (mem_filter.mp hs).1)
  · intro I hi
    have sub := (mem_faces.mp hi).subset_ground
    apply sdiff_twice
    change (I:Set α)⊆↑(groundFin M)
    simpa using sub
  · intro S hs
    simpa only [eval_pow,eval_X] using sign_compl (mem_powerset.mp (mem_filter.mp hs).1)

theorem abs_mu_eq_dual_euler (M : Matroid α) [M.Loopless] :
    |muFlat M|=euler M✶ := by
  rw [←spanning_eq_mu,spanning_eq_dual_eval,abs_mul,abs_pow]
  have := (euler_sign M✶).1
  calc
    _ = |(F M✶).eval (-1)| := by simp
    _ = |euler M✶| := by simp [euler,abs_mul,abs_pow]
    _ = euler M✶ := abs_of_nonneg this

omit [DecidableEq α] in
theorem complementary_rank (M : Matroid α) :
    Windmill.MatroidCone.rk M + Windmill.MatroidCone.rk M✶=M.E.ncard := by
  obtain ⟨B,h⟩ := M.exists_isBase
  rw [rk_eq h,rk_eq h.compl_isBase_dual,Set.ncard_sdiff h.subset_ground]
  have le := Set.ncard_le_ncard h.subset_ground
  omega
end Windmill.MatroidMobius
#print axioms Windmill.MatroidMobius.spanning_eq_mu
#print axioms Windmill.MatroidMobius.abs_mu_eq_dual_euler
