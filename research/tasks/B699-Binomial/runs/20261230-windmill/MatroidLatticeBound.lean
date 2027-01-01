import MatroidMobius
import MatroidCorank
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-! Möbius bounds for actual finite lattices of flats. -/
set_option autoImplicit false
open Matroid Finset Polynomial
open Windmill.MatroidCone Windmill.MatroidMobius Windmill.MatroidCorank
namespace Windmill.MatroidLatticeBound
variable {α : Type*} [Fintype α] [DecidableEq α]

/-- Connected loopless matroids, including a single point, require no simplicity assumption. -/
theorem connected_rank_le_mu {M : Matroid α} [M.Loopless] (c : M.Connected) :
    (MatroidCone.rk M:ℤ) ≤ |muFlat M| := by
  rw [abs_mu_eq_dual_euler]
  have h := connected_corank_le c.to_dual
  rw [Matroid.dual_ground] at h
  have r := complementary_rank M
  omega

omit [DecidableEq α] in
theorem rk_sum (M N : Matroid α) (h : Disjoint M.E N.E) :
    MatroidCone.rk (M.disjointSum N h)=MatroidCone.rk M+MatroidCone.rk N := by
  obtain ⟨A,a⟩ := M.exists_isBase
  obtain ⟨B,b⟩ := N.exists_isBase
  rw [rk_eq (a.disjointSum_isBase_union (h:=h) b),rk_eq a,rk_eq b]
  exact Set.ncard_union_eq (h.mono a.subset_ground b.subset_ground)

theorem polynomial_sum (M N : Matroid α) (h : Disjoint M.E N.E) :
    F (M.disjointSum N h)=F M*F N := by
  classical
  let G : Finset α := M.E.toFinite.toFinset
  let H : Finset α := N.E.toFinite.toFinset
  have gd : Disjoint G H := by simpa [G,H,Finset.disjoint_left,Set.disjoint_left] using h
  have fg {U : Finset α} (u : U∈faces M) : U⊆G := by
    intro x hx; simpa [G] using (mem_faces.mp u).subset_ground hx
  have fh {V : Finset α} (v : V∈faces N) : V⊆H := by
    intro x hx; simpa [H] using (mem_faces.mp v).subset_ground hx
  let join : Finset α × Finset α → Finset α := fun p => p.1∪p.2
  let cut : Finset α → Finset α × Finset α := fun T => (T∩G,T∩H)
  have left (S) (hs : S∈faces M ×ˢ faces N) : join S∈faces (M.disjointSum N h) := by
    rcases mem_product.mp hs with ⟨u,v⟩
    apply mem_faces.mpr
    simpa [join] using (mem_faces.mp u).disjointSum_indep_union (h:=h) (mem_faces.mp v)
  have right (T) (ht : T∈faces (M.disjointSum N h)) : cut T∈faces M ×ˢ faces N := by
    obtain ⟨u,v,-⟩ := Matroid.disjointSum_indep_iff.mp (mem_faces.mp ht)
    apply mem_product.mpr
    exact ⟨mem_faces.mpr (by simpa [G,cut] using u),mem_faces.mpr (by simpa [H,cut] using v)⟩
  unfold F
  rw [sum_mul]
  simp_rw [mul_sum]
  rw [←sum_product']
  symm
  apply sum_nbij' join cut left right
  · rintro ⟨U,V⟩ hUV
    rcases mem_product.mp hUV with ⟨u,v⟩
    have a := fg u
    have b := fh v
    dsimp [join,cut]; congr 1 <;> ext x <;> simp only [mem_inter,mem_union]
    all_goals have hd := (show x∈G → x∉H from fun hx => Finset.disjoint_left.mp gd hx)
    all_goals grind
  · intro T ht
    have te := (mem_faces.mp ht).subset_ground
    ext x; simp only [cut,join,mem_union,mem_inter]
    constructor
    · rintro (⟨hx,-⟩|⟨hx,-⟩) <;> exact hx
    · intro hx
      have hh : x∈M.E ∨ x∈N.E := by simpa using te hx
      simpa [G,H,hx] using hh
  · rintro ⟨U,V⟩ hUV
    rcases mem_product.mp hUV with ⟨u,v⟩
    simp [join,card_union_of_disjoint (gd.mono (fg u) (fh v)),pow_add]

theorem euler_sum (M N : Matroid α) (h : Disjoint M.E N.E) :
    euler (M.disjointSum N h)=euler M * euler N := by
  simp only [euler,rk_sum,polynomial_sum,eval_mul,pow_add]
  ring

theorem abs_mu_sum (M N : Matroid α) (h : Disjoint M.E N.E)
    [(M.disjointSum N h).Loopless] [M.Loopless] [N.Loopless] :
    |muFlat (M.disjointSum N h)|=|muFlat M| * |muFlat N| := by
  rw [abs_mu_eq_dual_euler,Matroid.disjointSum_dual,abs_mu_eq_dual_euler M,abs_mu_eq_dual_euler N]
  exact euler_sum M✶ N✶ h

omit [Fintype α] [DecidableEq α] in
private theorem simple_left {M N : Matroid α} {h : Disjoint M.E N.E}
    (s : (M.disjointSum N h).Simple) : M.Simple := by
  apply Matroid.simple_iff_forall_pair_indep.mpr
  intro e f he hf
  have hi := (M.disjointSum N h).pair_indep (e:=e) (f:=f) (by simp [he]) (by simp [hf])
  have hleft := (Matroid.disjointSum_indep_iff.mp hi).1
  have hs : ({e,f}:Set α)⊆M.E := Set.pair_subset he hf
  simpa [Set.inter_eq_self_of_subset_left hs] using hleft

omit [Fintype α] [DecidableEq α] in
private theorem cofree_left {M N : Matroid α} {h : Disjoint M.E N.E}
    (c : (M.disjointSum N h).coloops=∅) : M.coloops=∅ := by
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro e ce
  have col := (Matroid.isColoop_iff_forall_mem_isBase.mp (show M.IsColoop e from ce))
  have csum : (M.disjointSum N h).IsColoop e := by
    apply Matroid.isColoop_iff_forall_mem_isBase.mpr
    intro B hb
    exact (col (Matroid.disjointSum_isBase_iff.mp hb).1).1
  have mem : e∈(M.disjointSum N h).coloops := csum
  simp [c] at mem

omit [DecidableEq α] in
theorem rank_two {M : Matroid α} [M.Simple] (ne : M.Nonempty) (cofree : M.coloops=∅) :
    2≤MatroidCone.rk M := by
  have nt : M.E.Nontrivial := by
    by_contra small
    obtain ⟨e,he⟩ := M.ground_nonempty
    have sub : M.E ⊆ {e} := by
      intro x hx
      exact Set.mem_singleton_iff.mpr (Set.not_nontrivial_iff.mp small hx he)
    have ind : M.Indep M.E := (M.isNonloop_of_loopless he).indep.subset sub
    have c : M.IsColoop e := by
      apply Matroid.isColoop_iff_forall_mem_isBase.mpr
      intro B b
      rw [b.eq_of_subset_indep ind b.subset_ground]
      exact he
    have mem : e∈M.coloops := c
    simp [cofree] at mem
  obtain ⟨e,he,f,hf,hef⟩ := nt
  obtain ⟨B,b,s⟩ := (M.pair_indep he hf).exists_isBase_superset
  rw [rk_eq b]
  simpa [Set.ncard_pair hef] using Set.ncard_le_ncard s

/-- The rank bound of Castillo--Samper Question 6.7 on every nonempty simple,
coloop-free finite matroid, including disconnected ones. -/
theorem rank_le_mu_nonempty {M : Matroid α} [M.Simple] (ne : M.Nonempty)
    (cofree : M.coloops=∅) : (MatroidCone.rk M:ℤ) ≤ |muFlat M| := by
  classical
  induction heq : M.E.ncard using Nat.strong_induction_on generalizing M with
  | h n ih =>
    by_cases con : M.Connected
    · exact connected_rank_le_mu con
    obtain ⟨A,B,h,na,nb,rfl⟩ := Matroid.eq_disjointSum_of_not_connected con
    have sa : A.Simple := simple_left (inferInstance : (A.disjointSum B h).Simple)
    have sb : B.Simple := simple_left (by rw [←Matroid.disjointSum_comm (h:=h)]; infer_instance)
    have ca := cofree_left cofree
    have cb : B.coloops=∅ := cofree_left (N:=A) (h:=h.symm) (by rwa [←Matroid.disjointSum_comm (h:=h)])
    have card : A.E.ncard+B.E.ncard = n := by
      simpa [Set.ncard_union_eq h] using heq
    have apos : 0<A.E.ncard := (Set.ncard_pos).mpr A.ground_nonempty
    have bpos : 0<B.E.ncard := (Set.ncard_pos).mpr B.ground_nonempty
    have ia := ih _ (by omega : A.E.ncard<n) na ca rfl
    have ib := ih _ (by omega : B.E.ncard<n) nb cb rfl
    have ra := rank_two na ca
    have rb := rank_two nb cb
    rw [rk_sum,abs_mu_sum,Nat.cast_add]
    have aa : (2:ℤ) ≤ |muFlat A| := by omega
    have bb : (2:ℤ) ≤ |muFlat B| := by omega
    nlinarith only [ia,ib,aa,bb,mul_nonneg (by omega : 0≤|muFlat A|-2) (by omega : 0≤|muFlat B|-2)]

/-- Includes the empty rank-zero lattice. -/
theorem rank_le_mu {M : Matroid α} [M.Simple] (cofree : M.coloops=∅) :
    (MatroidCone.rk M:ℤ) ≤ |muFlat M| := by
  by_cases ne : M.Nonempty
  · exact rank_le_mu_nonempty ne cofree
  · have eg : M.E=∅ := by
      by_contra hn
      exact ne ⟨Set.nonempty_iff_ne_empty.mpr hn⟩
    obtain ⟨B,b⟩ := M.exists_isBase
    have be : B=∅ := Set.subset_empty_iff.mp (eg ▸ b.subset_ground)
    simp [rk_eq b,be]

end Windmill.MatroidLatticeBound
#print axioms Windmill.MatroidLatticeBound.connected_rank_le_mu
#print axioms Windmill.MatroidLatticeBound.abs_mu_sum
#print axioms Windmill.MatroidLatticeBound.rank_le_mu