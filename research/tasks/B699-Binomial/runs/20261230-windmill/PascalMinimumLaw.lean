import PascalTraceCubes
set_option autoImplicit false
namespace Windmill.PascalMinimumLaw
open Windmill.PascalTraceCubes
def valid (s:List ℕ) := ∀d∈s,d≤4
def shape (l n v:ℕ) : Prop := ∃s:List ℕ,s.length=l ∧ valid s ∧ val s=n ∧ vol s=v

theorem val_append (s t:List ℕ) : val (s++t)=val s+3^s.length*val t := by
 induction s with
 | nil => simp [val]
 | cons a s ih =>
   simp only [List.cons_append,val,List.length_cons,pow_succ',ih]
   ring

theorem val_lt (s:List ℕ) (ok: valid s) : val s+1<2*3^s.length := by
 induction s with
 | nil => decide
 | cons d s ih =>
   have dd:=ok d (by simp)
   have hh:=ih (fun a mem => ok a (by simp [mem]))
   simp only [val,List.length_cons,pow_succ']
   omega

theorem actual {l n v:ℕ} (hn:n<3^l) :
 shape l n v ↔ ∃j≤n,(fiber n j).card=v := by
 constructor
 · rintro ⟨s,sl,ok,value,volume⟩
   obtain ⟨factor,_,_⟩:=multiplicities s ok
   have pos : 0<(pairs s).card:=by rw [pairs_card,factor]; positivity
   obtain ⟨⟨j,k⟩,mem⟩:=Finset.card_pos.mp pos
   have sum:=pairs_sum mem
   have spec:=(pairs_spec s j k).mp mem
   have hj:j≤n:=by omega
   have rest:n-j=k:=by omega
   refine ⟨j,hj,?_⟩
   rw [fiber_card hn hj,rest,←sl,spec.2.2]
   exact volume
 · rintro ⟨j,hj,size⟩
   let s:=sig l j (n-j)
   have sl : s.length=l:=sig_length .. 
   have mem : (j,n-j)∈pairs s := (pairs_spec s ..).mpr (by rw [sl];exact ⟨by omega,by omega,rfl⟩)
   have sum:=pairs_sum mem
   exact ⟨s,sl,sig_small l j (n-j),by omega,(fiber_card hn hj).symm.trans size⟩

/-- Append the MOST significant processed trit while reading the observation
from low to high. A small prefix can send just zero or one outgoing carry. -/
theorem step_iff {l r t z:ℕ} (hr:r<3^l) :
 shape (l+1) (r+t*3^l) z ↔
 (t≤4 ∧ ∃v,shape l r v ∧ z=width t*v) ∨
 (1≤t ∧ t≤5 ∧ ∃v,shape l (r+3^l) v ∧ z=width (t-1)*v) := by
 have add (s:List ℕ) (b:ℕ) : vol (s++[b])=width b*vol s := by
   simp [vol,List.prod_append,Nat.mul_comm]
 have make {s:List ℕ} {d:ℕ} (lo:valid s) (small:d≤4) : valid (s++[d]) := by
   intro a mem
   rcases List.mem_append.mp mem with p|p
   · exact lo _ p
   · simpa using (show a=d from by simpa using p) ▸ small
 constructor
 · rintro ⟨s,len,ok,value,volume⟩
   obtain ⟨u,b,rfl⟩ : ∃u b,s=u++[b] := by
     cases s using List.reverseRecOn with
     | nil => simp at len
     | append_singleton u b => exact ⟨u,b,rfl⟩
   have hl:u.length=l:=by simpa using len
   obtain ⟨vu,vb⟩:=List.forall_mem_append.mp ok
   have db:b≤4:=vb b (by simp)
   have upper:=val_lt u vu
   rw [hl] at upper
   rw [val_append,hl] at value
   simp only [val,Nat.mul_zero,Nat.add_zero] at value
   rw [add] at volume
   have blet:b≤t:=by
     by_contra! no
     have q:=Nat.mul_le_mul_right (3^l) (show t+1≤b by omega)
     rw [Nat.add_mul,Nat.one_mul] at q
     rw [Nat.mul_comm (3^l) b] at value
     omega
   have tl:t≤b+1:=by
     by_contra! no
     have q:=Nat.mul_le_mul_right (3^l) (show b+2≤t by omega)
     rw [Nat.add_mul] at q
     rw [Nat.mul_comm (3^l) b] at value
     omega
   by_cases eq:t=b
   · subst t
     have hu:val u=r:=by nlinarith
     exact Or.inl ⟨db,vol u,⟨u,hl,vu,hu,rfl⟩,volume.symm⟩
   · have tb:t=b+1:=by omega
     rw [tb,Nat.add_mul] at value
     have hu:val u=r+3^l:=by nlinarith
     exact Or.inr ⟨by omega,by omega,vol u,⟨u,hl,vu,hu,rfl⟩,by simpa [tb] using volume.symm⟩
 · rintro (⟨small,v,⟨s,len,ok,value,volume⟩,eq⟩|⟨lo,hi,v,⟨s,len,ok,value,volume⟩,eq⟩)
   · refine ⟨s++[t],by simp [len],make ok small,?_,?_⟩
     · simp [val_append,len,val,value,Nat.mul_comm]
     · rw [add,volume,eq]
   · refine ⟨s++[t-1],by simp [len],make ok (by omega),?_,?_⟩
     · obtain ⟨b,rfl⟩:=Nat.exists_eq_succ_of_ne_zero (by omega : t≠0)
       simp [val_append,len,val,value];ring
     · rw [add,volume,eq]

/-- Low-first numerical step after the first observed non-2 trit, when both
carry states are realized. Pair entries are minimum cardinalities. -/
def next (a b d:ℕ) : ℕ×ℕ :=
 if d=0 then (a,min (2*a) (3*b))
 else if d=1 then (min (2*a) b,min a (2*b))
 else (min (3*a) (2*b),b)

def opt (l n a:ℕ) := shape l n a ∧ ∀v,shape l n v → a≤v

theorem opt_step {l r a b d:ℕ} (hr:r<3^l) (hd:d<3)
 (ha:opt l r a) (hb:opt l (r+3^l) b) :
 opt (l+1) (r+d*3^l) (next a b d).1 ∧
 opt (l+1) (r+(d+3)*3^l) (next a b d).2 := by
 rcases ha with ⟨ha,ma⟩
 rcases hb with ⟨hb,mb⟩
 have both {U V:ℕ} {x y:ℕ→Prop} (ax:x a) (byy:y b)
   (mx:∀t,x t→a≤t) (my:∀t,y t→b≤t) :
   let f:=fun z => (∃v,x v ∧ z=U*v) ∨ (∃v,y v ∧ z=V*v)
   f (min (U*a) (V*b)) ∧ ∀z,f z → min (U*a) (V*b)≤z := by
   dsimp only
   constructor
   · by_cases le:U*a≤V*b
     · exact Or.inl ⟨a,ax,min_eq_left le⟩
     · exact Or.inr ⟨b,byy,min_eq_right (by omega)⟩
   · rintro z (⟨v,vp,rfl⟩|⟨v,vp,rfl⟩)
     · exact (min_le_left ..).trans (Nat.mul_le_mul_left U (mx _ vp))
     · exact (min_le_right ..).trans (Nat.mul_le_mul_left V (my _ vp))
 interval_cases d <;> unfold opt <;> simp only [step_iff hr]
 all_goals norm_num [next,width] at *
 all_goals first | exact ⟨⟨ha,ma⟩,by simpa using both (U:=2) (V:=3) ha hb ma mb⟩
                 | exact ⟨by simpa using both (U:=2) (V:=1) ha hb ma mb,by simpa using both (U:=1) (V:=2) ha hb ma mb⟩
                 | exact ⟨by simpa using both (U:=3) (V:=2) ha hb ma mb,⟨hb,mb⟩⟩

inductive Mode where | outerUp | outerDn | innerUp | innerDn deriving DecidableEq, Repr
open Mode

def reprPair : Mode → ℕ → ℕ×ℕ
| outerUp,z => (z,2*z)
| outerDn,z => (2*z,z)
| innerUp,z => (2*z,3*z)
| innerDn,z => (3*z,2*z)

/-- Upon exiting an inner state exactly one of the labels 2,3 is earned. -/
def transit : Mode → ℕ → Mode×ℕ
| outerUp,0 => (outerUp,1)
| outerUp,1 => (outerDn,1)
| outerUp,_ => (innerDn,1)
| outerDn,0 => (innerUp,1)
| outerDn,1 => (outerUp,1)
| outerDn,_ => (outerDn,1)
| innerUp,0 => (outerUp,2)
| innerUp,1 => (innerDn,1)
| innerUp,_ => (outerDn,3)
| innerDn,0 => (outerUp,3)
| innerDn,1 => (innerUp,1)
| innerDn,_ => (outerDn,2)

theorem four_state (m:Mode) (z d:ℕ) (hd:d<3) :
 next (reprPair m z).1 (reprPair m z).2 d =
 reprPair (transit m d).1 ((transit m d).2*z) := by
 cases m <;> interval_cases d <;> simp [reprPair,transit,next] <;> omega

theorem actual_four_state {l r z d:ℕ} (m:Mode) (hr:r<3^l) (hd:d<3)
 (ha:opt l r (reprPair m z).1) (hb:opt l (r+3^l) (reprPair m z).2) :
 let v:=reprPair (transit m d).1 ((transit m d).2*z)
 opt (l+1) (r+d*3^l) v.1 ∧ opt (l+1) (r+(d+3)*3^l) v.2 := by
 dsimp only
 rw [←four_state m z d hd]
 exact opt_step hr hd ha hb

#print axioms actual_four_state
#print axioms four_state
#print axioms actual
#print axioms step_iff
#print axioms opt_step
end Windmill.PascalMinimumLaw