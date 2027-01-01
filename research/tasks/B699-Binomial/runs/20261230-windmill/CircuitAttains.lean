import MatroidLatticeBound
import Matroid.Uniform.Basic
set_option autoImplicit false
open Matroid Finset Polynomial
open Windmill.MatroidCone Windmill.MatroidMobius Windmill.MatroidLatticeBound
namespace Windmill.CircuitAttains
variable {α : Type*} [Fintype α] [DecidableEq α]
open scoped Classical

/-- The independence enumerator of a rank-one uniform matroid has just two terms. -/
theorem uniform_one_poly : F (Matroid.unifOn (Set.univ : Set α) 1)=1+(Fintype.card α:ℤ[X])*X := by
  classical
  let u : Finset α := univ
  let s : α → Finset α := fun i => {i}
  have inj : Function.Injective s := by intro a b; simp [s]
  have miss : ∅∉u.image s := by simp [s,u]
  have fac : faces (unifOn (Set.univ : Set α) 1)=insert ∅ (u.image s) := by
    ext T
    rw [mem_faces,Matroid.unifOn_indep_iff,Set.encard_coe_eq_coe_finsetCard]
    simp only [Set.subset_univ,and_true,ENat.natCast_one,mem_insert,mem_image,mem_univ,true_and,u,s]
    constructor
    · intro ht
      have small : T.card≤1 := by exact_mod_cast ht
      rcases Nat.eq_zero_or_pos T.card with hh|hh
      · exact Or.inl (Finset.card_eq_zero.mp hh)
      · obtain ⟨x,hx⟩ := Finset.card_eq_one.mp (by omega : T.card=1)
        exact Or.inr ⟨x,hx.symm⟩
    · rintro (rfl|⟨x,rfl⟩) <;> simp
  unfold F
  rw [fac,sum_insert miss,sum_image inj.injOn]
  simp [s,u,nsmul_eq_mul]

omit [Fintype α] [DecidableEq α] in
theorem uniform_one_rank [Nonempty α] : MatroidCone.rk (unifOn (Set.univ : Set α) 1)=1 := by
  obtain ⟨e⟩ := ‹Nonempty α›
  have hk : (1:ℕ)≤(Set.univ : Set α).encard := by
    have hc := Set.encard_le_encard (Set.subset_univ ({e}:Set α))
    simpa only [Set.encard_singleton,ENat.natCast_one] using hc
  have base : (unifOn (Set.univ : Set α) 1).IsBase {e} :=
    (Matroid.unifOn_isBase_iff hk (Set.subset_univ _)).mpr (by simp)
  simp [rk_eq base]

/-- Every prescribed k>=2 is attained, on k+1 actual atoms. All class assumptions 
are exhibited explicitly, not passed in as hypotheses. -/
theorem circuit_attains (a : ℕ) :
    ∃ M : Matroid (Fin (a+3)), M.Simple ∧ M.coloops=∅ ∧
      MatroidCone.rk M=a+2 ∧ |muFlat M|=(a+2:ℤ) := by
  let E : Set (Fin (a+3)) := Set.univ
  let M := Matroid.circuitOn E
  have hp : E.Nonempty := Set.univ_nonempty
  have card : E.ncard=a+3 := by simp [E, Nat.card_eq_fintype_card]
  have ec : E.encard=(a+3:ℕ) := by rw [←Set.Finite.cast_ncard_eq (Set.toFinite E),card]
  have si : M.Simple := by
    apply Matroid.simple_iff_forall_isCircuit.mpr
    intro C hc
    have ce := (Matroid.circuitOn_isCircuit_iff hp).mp hc
    rw [ce,ec]
    exact_mod_cast (by omega : 2<a+3)
  have cf : M.coloops=∅ := by
    apply Set.eq_empty_iff_forall_notMem.mpr
    intro e he
    exact (show M.IsColoop e from he).notMem_isCircuit (Matroid.circuitOn_ground_isCircuit hp) (Set.mem_univ _)
  have du : M✶=unifOn E 1 := circuitOn_dual E
  have rr : MatroidCone.rk M✶=1 := by rw [du]; exact uniform_one_rank
  have comp := complementary_rank M
  change MatroidCone.rk M+MatroidCone.rk M✶=E.ncard at comp
  have rank : MatroidCone.rk M=a+2 := by omega
  refine ⟨M,si,cf,rank,?_⟩
  rw [abs_mu_eq_dual_euler,euler,rr,du]
  change (-1:ℤ)^1 * (F (unifOn (Set.univ : Set (Fin (a+3))) 1)).eval (-1)=_
  rw [uniform_one_poly]
  simp
  ring

/-- Maximum rank for prescribed Mobius magnitude at least two (matroid presentation
of Boolean-factor-free finite geometric lattices). -/
theorem sharp_rank_bound (a : ℕ) :
    (∀ {β : Type} [Fintype β] [DecidableEq β] (M : Matroid β) [M.Simple],
      M.coloops=∅ → |muFlat M|=(a+2:ℤ) → MatroidCone.rk M≤a+2) ∧
      ∃ M : Matroid (Fin (a+3)), M.Simple ∧ M.coloops=∅ ∧
        MatroidCone.rk M=a+2 ∧ |muFlat M|=(a+2:ℤ) := by
  refine ⟨?_,circuit_attains a⟩
  intro β _ _ M _ free hm
  have h := rank_le_mu free
  omega

/-- Positive-rank matroids in this class cannot have Möbius number one. -/
theorem rank_zero_of_mu_one {β : Type*} [Fintype β] [DecidableEq β]
    {M : Matroid β} [M.Simple] (free : M.coloops=∅) (hm : |muFlat M|=1) :
    M.E=∅ ∧ MatroidCone.rk M=0 := by
  by_cases ne : M.Nonempty
  · have hi := rank_two ne free
    have hu := rank_le_mu free
    omega
  · have eg : M.E=∅ := by
      by_contra hn
      exact ne ⟨Set.nonempty_iff_ne_empty.mpr hn⟩
    obtain ⟨B,b⟩ := M.exists_isBase
    have be : B=∅ := Set.subset_empty_iff.mp (eg ▸ b.subset_ground)
    exact ⟨eg,by simp [rk_eq b,be]⟩

theorem empty_fits_one : let M := Matroid.emptyOn (Fin 0);
    M.Simple ∧ M.coloops=∅ ∧ MatroidCone.rk M=0 ∧ |muFlat M|=1 := by
  dsimp only
  refine ⟨inferInstance,by simp,?_,?_⟩
  · rw [rk_eq (show (Matroid.emptyOn (Fin 0)).IsBase ∅ by simp)]
    simp
  · rw [←spanning_eq_mu]
    simp [spanningMass,groundFin]
end Windmill.CircuitAttains
#print axioms Windmill.CircuitAttains.uniform_one_poly
#print axioms Windmill.CircuitAttains.sharp_rank_bound
#print axioms Windmill.CircuitAttains.rank_zero_of_mu_one
#print axioms Windmill.CircuitAttains.empty_fits_one