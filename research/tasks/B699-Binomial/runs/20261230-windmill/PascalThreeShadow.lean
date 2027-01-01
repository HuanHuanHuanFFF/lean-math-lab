import PascalThreeRepunit
set_option autoImplicit false
open Finset
namespace Windmill.ThreeColors

/-- If an entry modulo three vanishes in the old row, the new entry is
nonzero precisely when its left neighbor in the old row was nonzero. -/
private theorem pascal_union (x j : ℕ) :
  (nz x j=1 ∨ nz (x+1) j=1) ↔
  nz x j=1 ∨ ∃ k,j=k+1 ∧ nz x k=1 := by
  cases j with
  | zero=>simp [nz]
  | succ k=>
    simp only [Nat.add_right_cancel_iff,exists_eq_left']
    by_cases z:x.choose (k+1)%3=0
    · unfold nz
      rw [Nat.choose_succ_succ,Nat.add_mod,z,Nat.add_zero,Nat.mod_mod]
    · simp [nz,z]

private theorem binary_and {u v : ℕ} :
  u*v=1 ↔ u=1 ∧ v=1 := by simp

/-- Transferring a single Frobenius-monomial step lifts the ordinary
Pascal-neighbor identity to any whole ternary digit position. -/
theorem shadow_step (h x j : ℕ) :
  (nz x j=1 ∨ nz (x+3^h) j=1) ↔
  nz x j=1 ∨ ∃ k,j=k+3^h ∧ nz x k=1 := by
  let P:=3^h
  have pos:0<P:=pow_pos (by decide) h
  let w:=x/P;let r:=x%P;let v:=j/P;let s:=j%P
  have rb:r<P:=Nat.mod_lt _ pos
  have sb:s<P:=Nat.mod_lt _ pos
  have xeq:P*w+r=x:=Nat.div_add_mod ..;have jeq:P*v+s=j:=Nat.div_add_mod ..
  have trans (y z : ℕ) : nz (P*y+r) (P*z+s)=1 ↔ nz y z=1 ∧ nz r s=1 := by
    rw [nz_block h _ _ _ _ rb sb,binary_and]
  have old : nz x j=1 ↔ nz w v=1 ∧ nz r s=1 := by simpa [xeq,jeq] using trans w v
  have new : nz (x+P) j=1 ↔ nz (w+1) v=1 ∧ nz r s=1 := by
    have f:P*(w+1)+r=x+P:=by calc _=P*w+r+P:=by ring
                                _=_:=by rw [xeq]
    simpa [f,jeq] using trans (w+1) v
  change (_ ∨ nz (x+P) j=1) ↔ _ ∨ ∃ k,j=k+P ∧ nz x k=1
  rw [old,new]
  constructor
  · intro left
    have low:=left.elim And.right And.right
    have upper: nz w v=1 ∨ nz (w+1) v=1:=left.imp And.left And.left
    rcases (pascal_union w v).1 upper with e|⟨k,ek,live⟩
    · exact Or.inl ⟨e,low⟩
    · right;refine ⟨P*k+s,?_,?_⟩
      · rw [←jeq,ek];ring
      · rw [←xeq];exact (trans w k).2 ⟨live,low⟩
  · rintro (oldhit | ⟨k,jk,alive⟩)
    · exact Or.inl oldhit
    · let q:=k/P;let t:=k%P
      have kform:P*q+t=k:=Nat.div_add_mod ..
      have jq:v=q+1:=by dsimp [v,q];rw [jk,Nat.add_div_right _ pos]
      have jt:s=t:=by dsimp [s,t];rw [jk,Nat.add_mod_right]
      have kform':P*q+s=k:=by rwa [jt]
      have both : nz w q=1 ∧ nz r s=1 := (trans w q).1 (by simpa [xeq,kform'] using alive)
      have src: nz w v=1 ∨ nz (w+1) v=1 :=(pascal_union w v).2 (Or.inr ⟨q,jq,both.1⟩)
      exact src.imp (fun l=>⟨l,both.2⟩) (fun l=>⟨l,both.2⟩)

/-- Entire digit-shadow Minkowski identity, with arbitrary many optional copies.
It is setwise and hence stronger than a maximum-degree identity. -/
theorem shadow_minkowski (h x d j : ℕ) :
    (∃ t≤d, nz (x+t*3^h) j=1) ↔ ∃ k v, v≤d ∧ j=k+v*3^h ∧ nz x k=1 := by
  let P:=3^h
  change (∃ t≤d, nz (x+t*P) j=1) ↔ ∃ k v,v≤d ∧ j=k+v*P ∧ nz x k=1
  induction d generalizing j with
  | zero=>simp
  | succ d ih =>
    constructor
    · rintro ⟨t,td,alive⟩
      by_cases lt:t≤d
      · obtain ⟨k,v,vd,eq,live⟩:=(ih j).1 ⟨t,lt,alive⟩
        exact ⟨k,v,by omega,eq,live⟩
      · have td':t=d+1:=by omega
        rw [td',Nat.succ_mul,←add_assoc] at alive
        rcases (shadow_step h (x+d*P) j).1 (Or.inr alive) with prev|⟨w,js,prev⟩
        · obtain ⟨k,v,vd,eq,live⟩:=(ih j).1 ⟨d,by omega,prev⟩
          exact ⟨k,v,by omega,eq,live⟩
        · obtain ⟨k,v,vd,eq,live⟩:=(ih w).1 ⟨d,by omega,prev⟩
          exact ⟨k,v+1,by omega,by rw [js,eq,Nat.succ_mul,add_assoc],live⟩
    · rintro ⟨k,v,vd,jz,live⟩
      by_cases lt:v≤d
      · obtain ⟨t,td,good⟩:=(ih j).2 ⟨k,v,lt,jz,live⟩
        exact ⟨t,by omega,good⟩
      · have cv:v=d+1:=by omega
        obtain ⟨t,td,good⟩:=(ih (k+d*P)).2 ⟨k,d,by omega,rfl,live⟩
        have step:j=(k+d*P)+P:=by rw [jz,cv,Nat.succ_mul,add_assoc]
        rcases (shadow_step h (x+t*P) j).2 (Or.inr ⟨k+d*P,step,good⟩) with keep|next
        · exact ⟨t,by omega,keep⟩
        · exact ⟨t+1,by omega,by simpa only [Nat.succ_mul,←add_assoc] using next⟩

#print axioms shadow_step
#print axioms shadow_minkowski
end Windmill.ThreeColors