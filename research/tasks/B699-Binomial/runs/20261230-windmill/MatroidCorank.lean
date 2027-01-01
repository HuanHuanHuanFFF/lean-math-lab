import MatroidCone
import Matroid.Connectivity.Connected

/-! A direct induction on a classical connectivity theorem, not a re-use of Tutte-coefficient positivity. -/
set_option autoImplicit false
namespace Windmill.MatroidCorank
open Matroid Windmill.MatroidCone
variable {α : Type*} [Fintype α] [DecidableEq α]

theorem connected_corank_le {M : Matroid α} (c : M.Connected) :
    (M.E.ncard:ℤ) - (Windmill.MatroidCone.rk M:ℤ) ≤ euler M := by
  classical
  induction heq : M.E.ncard using Nat.strong_induction_on generalizing M with
  | h n ih =>
    by_cases nt : M.E.Nontrivial
    · have free : M.coloops=∅ := by
        apply Set.eq_empty_iff_forall_notMem.mpr
        intro e ce
        exact (show M.IsColoop e from ce).not_connected nt c
      obtain ⟨e,eg⟩ := nt.nonempty
      have : M.Loopless := c.loopless nt
      have nl : M.IsNonloop e := M.isNonloop_of_loopless eg
      have nc : ¬M.IsColoop e := by change e∉M.coloops; simp [free]
      let D := M ＼ {e}
      let C := M ／ {e}
      have ground : ((M.E\{e}).ncard)+1=n := by simpa only [←heq] using Set.ncard_sdiff_singleton_add_one eg
      have dg : D.E.ncard=(M.E\{e}).ncard := rfl
      have cg : C.E.ncard=(M.E\{e}).ncard := by simp [C]
      have rd : Windmill.MatroidCone.rk D=Windmill.MatroidCone.rk M := rk_delete eg nc
      have rc : Windmill.MatroidCone.rk C+1=Windmill.MatroidCone.rk M := rk_con nl
      have add : euler M=euler D+euler C := euler_delete_contract nl nc
      have minC : 0<euler C := (euler_sign C).2 (cofree_contract free)
      have minD : 0≤euler D := (euler_sign D).1
      rw [add]
      rcases c.delete_or_contract nt e with cd|cc
      · have ind := ih (D.E.ncard) (by omega) cd rfl
        change (D.E.ncard:ℤ) - (MatroidCone.rk D:ℤ) ≤ euler D at ind
        omega
      · have ind := ih (C.E.ncard) (by omega) cc rfl
        change (C.E.ncard:ℤ) - (MatroidCone.rk C:ℤ) ≤ euler C at ind
        omega
    · have small : M.E.ncard≤1 := by
        by_contra! large
        exact nt (Set.one_lt_ncard_iff_nontrivial.mp large)
      by_cases no : M.coloops=∅
      · have pos := (euler_sign M).2 no
        omega
      · obtain ⟨e,ce⟩ := Set.nonempty_iff_ne_empty.mpr no
        obtain ⟨B,b⟩ := M.exists_isBase
        have eb := (Matroid.isColoop_iff_forall_mem_isBase.mp (show M.IsColoop e from ce)) b
        have br : 0<Windmill.MatroidCone.rk M := by
          rw [rk_eq b]; exact (Set.ncard_pos).mpr ⟨e,eb⟩
        have val := (euler_sign M).1
        omega
end Windmill.MatroidCorank
#print axioms Windmill.MatroidCorank.connected_corank_le