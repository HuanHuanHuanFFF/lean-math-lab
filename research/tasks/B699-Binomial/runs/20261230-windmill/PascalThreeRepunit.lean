import PascalThreeSeeds
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

def rep (Q : ℕ) : ℕ → ℕ
  | 0 => 0
  | h+1 => Q*rep Q h+1

theorem lag_block (d e k r : ℕ) (he:e<3^d) (hr:r<3^d) :
    line (3^d) e (3^d*k+r)=line (3^d) r k * nz e r := by
  unfold line
  exact nz_block d _ _ _ _ he hr

private theorem small_flag {e r : ℕ} (he:e≤2) :
    nz e r=if r≤e then 1 else 0 := by
  by_cases fits:r≤e
  · rw [if_pos fits];interval_cases e <;> interval_cases r <;> decide
  · simp [nz,Nat.choose_eq_zero_of_lt (by omega :e<r),fits]

theorem power_zero {d : ℕ} (hd:0<d) (j : ℕ) :
    line (3^d) 0 j=1 ↔ j=0 := by
  by_cases z:j=0
  · simp [z,line,nz]
  · have q : 3^d%3=0 := by cases d with
                             | zero=>omega
                             | succ v=>simp [pow_succ']
    rw [singular_zero _ q _ (by omega)];simp [z]

theorem power_one {d : ℕ} (hd:0<d) (j : ℕ) :
    line (3^d) 1 j=1 ↔ ∃ h,j=rep (3^d) h := by
  let Q:=3^d
  have qb:2<Q := by
    have :=Nat.pow_le_pow_right (n:=3) (by decide) (show 1≤d by omega)
    dsimp [Q];omega
  constructor
  · induction j using Nat.strong_induction_on with
    | h j ih =>
      intro ok
      by_cases z:j=0
      · exact ⟨0,by simpa [rep] using z⟩
      let k:=j/Q;let r:=j%Q
      have kr:Q*k+r=j:=Nat.div_add_mod ..;have rr:r<Q:=Nat.mod_lt _ (by omega)
      have small:k<j:=Nat.div_lt_self (by omega) (by omega)
      have h0:=lag_block d 1 k r (by change 1<Q;omega) rr
      rw [kr,ok,small_flag (by decide)] at h0
      split at h0
      next hr =>
        have live:line Q r k=1 := by simpa using h0.symm
        rcases (show r=0 ∨ r=1 by omega) with rz|rz
        · rw [rz] at live
          have kz:=(power_zero hd k).1 live
          rw [rz,kz] at kr;simp at kr;omega
        · rw [rz] at live
          obtain ⟨v,hv⟩:=ih k small live
          exact ⟨v+1,by change j=Q*rep Q v+1;rw [←hv,←rz,kr]⟩
      next => simp at h0
  · rintro ⟨v,rfl⟩
    induction v with
    | zero=>simp [rep,line,nz]
    | succ v ih =>
       rw [rep,lag_block d 1 _ 1 (by change 1<Q;omega) (by change 1<Q;omega),ih]
       decide

theorem power_two {d : ℕ} (hd:0<d) (j : ℕ) :
    line (3^d) 2 j=1 ↔ ∃ h k,j=rep (3^d) h+rep (3^d) k := by
  let Q:=3^d
  have qb:2<Q := by
    have :=Nat.pow_le_pow_right (n:=3) (by decide) (show 1≤d by omega)
    dsimp [Q];omega
  constructor
  · induction j using Nat.strong_induction_on with
    | h j ih =>
      intro ok
      by_cases z:j=0
      · exact ⟨0,0,by simpa [rep] using z⟩
      let k:=j/Q;let r:=j%Q
      have kr:Q*k+r=j:=Nat.div_add_mod ..;have rr:r<Q:=Nat.mod_lt _ (by omega)
      have small:k<j:=Nat.div_lt_self (by omega) (by omega)
      have h0:=lag_block d 2 k r (by change 2<Q;omega) rr
      rw [kr,ok,small_flag (by decide)] at h0
      split at h0
      next hr =>
        have live:line Q r k=1 := by simpa using h0.symm
        rcases (show r=0 ∨ r=1 ∨ r=2 by omega) with rz|rz|rz
        · rw [rz] at live
          have kz:=(power_zero hd k).1 live
          rw [rz,kz] at kr;simp at kr;omega
        · rw [rz] at live
          obtain ⟨v,hv⟩:=(power_one hd k).1 live
          exact ⟨v+1,0,by change j=Q*rep Q v+1+0;rw [add_zero,←hv,←rz,kr]⟩
        · rw [rz] at live;obtain ⟨g,v,hv⟩:=ih k small live
          refine ⟨g+1,v+1,?_⟩
          change j=Q*rep Q g+1+(Q*rep Q v+1)
          calc j=Q*(rep Q g+rep Q v)+2:=by rw [←hv,←rz,kr]
               _=_:=by ring
      next => simp at h0
  · rintro ⟨g,v,rfl⟩
    induction g generalizing v with
    | zero =>
      simp only [rep,zero_add]
      cases v with
      | zero=>simp [rep,line,nz]
      | succ v=>
        rw [rep,lag_block d 2 _ 1 (by change 2<Q;omega) (by change 1<Q;omega),
          (power_one hd _).2 ⟨v,rfl⟩];decide
    | succ g ih =>
      cases v with
      | zero=>
        simp only [rep,add_zero]
        rw [lag_block d 2 _ 1 (by change 2<Q;omega) (by change 1<Q;omega),
          (power_one hd _).2 ⟨g,rfl⟩];decide
      | succ v=>
        simp only [rep]
        rw [show Q*rep Q g+1+(Q*rep Q v+1)=Q*(rep Q g+rep Q v)+2 by ring,
          lag_block d 2 _ 2 (by change 2<Q;omega) (by change 2<Q;omega),ih]
        decide

#print axioms power_zero
#print axioms power_one
#print axioms power_two
end Windmill.ThreeColors