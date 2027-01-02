import ThirdDepthRetention
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.LocalDepthMix
open Finset

def lowHits (p t r j:ℕ) : Finset ℕ :=
   (Icc 1 t).filter fun e => r<j%p^e

def highHits (p t k n j:ℕ) : Finset ℕ :=
   (Ioc t k).filter fun e => (n/p^(e-1))%p < (j/p^(e-1))%p

/-- A strict digit dominance forces a borrow independently of the lower digits. -/
theorem digit_forces (p n j e:ℕ) (he:0<e)
    (h:(n/p^(e-1))%p < (j/p^(e-1))%p) : n%p^e<j%p^e := by
  have powid : p^e=p^(e-1)*p := by rw [←pow_succ];congr 1;omega
  by_contra! no
  have E : (j%p^e)/p^(e-1) ≤ (n%p^e)/p^(e-1) := Nat.div_le_div_right no
  rw [powid,Nat.mod_mul_right_div_self,Nat.mod_mul_right_div_self] at E
  omega

/-- Separate disjoint positions in a known low zero block and forced
higher digits. The upper word of j may be chosen adversarially. -/
theorem local_depth_floor (p t k q r j : ℕ) (fixed:p=3 ∨ p=5)
    (hr:r<p) (hj:j≤p^t*q+r) :
    (lowHits p t r j).card + (highHits p t k (p^t*q+r) j).card ≤
       padicValNat p ((p^t*q+r).choose j) := by
  have hp:p.Prime :=by rcases fixed with rfl|rfl <;> decide
  let _ : Fact p.Prime := ⟨hp⟩
  let n:=p^t*q+r
  let hbound:=Nat.log p n+k+t+2
  have hlog:Nat.log p n<hbound:=by dsimp [hbound];omega
  have hd:Disjoint (lowHits p t r j) (highHits p t k n j):=by
    apply Finset.disjoint_left.mpr
    intro e h1 h2
    have le:=(Finset.mem_Icc.mp (Finset.mem_filter.mp h1).1).2
    have lt:=(Finset.mem_Ioc.mp (Finset.mem_filter.mp h2).1).1
    omega
  change _+(highHits p t k n j).card≤padicValNat p (n.choose j)
  rw [←Finset.card_union_of_disjoint hd, padicValNat_choose hj hlog]
  apply Finset.card_le_card
  intro e he
  apply Finset.mem_filter.mpr
  rcases Finset.mem_union.mp he with hl|hh
  · obtain ⟨hs,hit⟩:=Finset.mem_filter.mp hl
    obtain ⟨lo,hi⟩:=Finset.mem_Icc.mp hs
    refine ⟨Finset.mem_Ico.mpr ⟨lo,by dsimp [hbound];omega⟩,?_⟩
    apply (ThirdDepth.residue_borrow p n j e fixed hj).mpr
    have c:= (ThirdDepth.lower_switch p t e q 0 r j fixed lo hi hr).mpr hit
    simpa [n] using c
  · obtain ⟨hs,hit⟩:=Finset.mem_filter.mp hh
    obtain ⟨lo,hi⟩:=Finset.mem_Ioc.mp hs
    refine ⟨Finset.mem_Ico.mpr ⟨by omega,by dsimp [hbound];omega⟩,?_⟩
    apply (ThirdDepth.residue_borrow p n j e fixed hj).mpr
    exact digit_forces p n j e (by omega) hit

#print axioms digit_forces
#print axioms local_depth_floor
end Windmill.LocalDepthMix
