import Mathlib.NumberTheory.Padics.PadicVal.Basic
set_option autoImplicit false
namespace Windmill.ThirdDepth
open Finset

/-- Fixed reference columns only. For '3' the first possible borrow is at width 2. -/
def first (p:ℕ) := if p=3 then 2 else 1
def borrow (p n j e:ℕ) : Prop := n % p^e < j % p^e

theorem residue_borrow (p n j e:ℕ) (fixed:p=3 ∨ p=5) (hj:j≤n) :
 (p^e≤j%p^e+(n-j)%p^e) ↔ borrow p n j e := by
 have pp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have pos:0<p^e:=pow_pos pp _
 have h : (j%p^e+(n-j)%p^e) % p^e = n%p^e :=by
   rw [←Nat.add_mod, Nat.add_sub_of_le hj]
 have a:=Nat.mod_lt j pos
 have b:=Nat.mod_lt (n-j) pos
 unfold borrow
 by_cases small:j%p^e+(n-j)%p^e<p^e
 · rw [Nat.mod_eq_of_lt small] at h
   exact iff_of_false (Nat.not_le_of_lt small) (Nat.not_lt_of_ge (h ▸ (Nat.le_add_right _ _)))
 · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)] at h
   omega

/-- Positionwise inclusion of all reference-column borrows, not just comparison of counts. -/
theorem support_equiv (p n j:ℕ) (fixed:p=3 ∨ p=5) (active:n%p^(first p)<3) :
 (∀ e,borrow p n 3 e → borrow p n j e) ↔ n%p^(first p)<j%p^(first p) := by
 have pp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have pos:3<p^(first p):=by rcases fixed with rfl|rfl <;> decide
 constructor
 · intro incl
   apply incl (first p)
   simpa [borrow,Nat.mod_eq_of_lt pos] using active
 · intro lo e ref
   have el:first p≤e:=by
    by_contra! h
    have zz:3%p^e=0:=by
     rcases fixed with rfl|rfl
     · have he:e<2:=h
       interval_cases e <;> decide
     · have he:e=0:=by have :e<1:=h;omega
       subst e;decide
    simp [borrow,zz] at ref
   have dvd:p^(first p)∣p^e:=pow_dvd_pow p el
   have nsub:=Nat.mod_mod_of_dvd n dvd
   have jsub:=Nat.mod_mod_of_dvd j dvd
   unfold borrow at *
   have nr:n%p^e<3:=lt_of_lt_of_le ref (Nat.mod_le _ _)
   rw [Nat.mod_eq_of_lt (lt_trans nr pos)] at nsub
   have jl:j%(p^(first p))≤j%p^e:=jsub ▸ Nat.mod_le _ _
   omega

theorem full_depth_mem (p n j:ℕ) (fixed:p=3 ∨ p=5) (hn:3≤n) (hj:j≤n)
 (active:n%p^(first p)<3) (lo:n%p^(first p)<j%p^(first p)) :
 padicValNat p (n.choose 3) ≤ padicValNat p (n.choose j) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨pr⟩
 have f:=(support_equiv p n j fixed active).mpr lo
 rw [padicValNat_choose hn (Nat.lt_succ_self _),padicValNat_choose hj (Nat.lt_succ_self _)]
 apply Finset.card_le_card
 intro e he
 obtain ⟨m,b⟩:=Finset.mem_filter.mp he
 exact Finset.mem_filter.mpr ⟨m,(residue_borrow p n j e fixed hj).mpr
   (f e ((residue_borrow p n 3 e fixed hn).mp b))⟩


private theorem split_mod {Q U a s:ℕ} (hu:0<U) (hs:s<Q) :
 (Q*a+s)%(Q*U)=Q*(a%U)+s := by
 have bound:Q*(a%U)+s<Q*U:=by
   have up:=Nat.mul_le_mul_left Q (Nat.succ_le_of_lt (Nat.mod_lt a hu))
   rw [Nat.mul_succ] at up
   omega
 have shape:Q*a+s=Q*U*(a/U)+(Q*(a%U)+s):=by
   rw [Nat.mul_assoc Q U (a/U),←Nat.add_assoc,←Nat.mul_add,Nat.div_add_mod]
 rw [shape,Nat.mul_add_mod,Nat.mod_eq_of_lt bound]

private theorem pred_rem {q U:ℕ} (hu:0<U) (nz:q%U≠0) :
 (q-1)%U+1=q%U := by
 have sh:q-1=U*(q/U)+(q%U-1):=by have :=Nat.div_add_mod q U;omega
 have lt:q%U-1<U:=by have :=Nat.mod_lt q hu;omega
 rw [sh,Nat.mul_add_mod,Nat.mod_eq_of_lt lt];omega

/-- Above the long low block there are exactly two possible high histories. -/
theorem upper_switch (p t e q k r s:ℕ) (fixed:p=3 ∨ p=5) (unit:¬p∣q)
 (he:0<e) (hr:r<p^t) (hs:s<p^t) :
 borrow p (p^t*q+r) (p^t*k+s) (t+e) ↔
 if s≤r then borrow p q k e else borrow p (q-1) k e := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have pp:=pr.pos
 have qp:0<p^t:=pow_pos pp _
 have up:0<p^e:=pow_pos pp _
 have nz:q%p^e≠0:=by
   intro z
   exact unit ((dvd_pow_self p (by omega : e≠0)).trans (Nat.dvd_of_mod_eq_zero z))
 simp only [borrow,pow_add,split_mod up hr,split_mod up hs]
 have mono (a b:ℕ) (h:a<b) : p^t*a+r<p^t*b+s :=by
    have z:=Nat.mul_le_mul_left (p^t) (Nat.succ_le_of_lt h)
    rw [Nat.mul_succ] at z;omega
 have opp (a b:ℕ) (h:b<a) : p^t*b+s<p^t*a+r :=by
    have z:=Nat.mul_le_mul_left (p^t) (Nat.succ_le_of_lt h)
    rw [Nat.mul_succ] at z;omega
 have pred:=pred_rem up nz
 by_cases lo:s≤r
 · rw [if_pos lo]
   constructor
   · intro h;by_contra! no
     have u:=Nat.mul_le_mul_left (p^t) no
     omega
   · exact mono _ _
 · rw [if_neg lo]
   constructor
   · intro h;by_contra! no
     have u:=opp _ _ (show k%p^e<q%p^e by omega)
     omega
   · intro h
     rcases (show q%p^e≤k%p^e by omega).eq_or_lt with eq|lt
     · rw [eq];omega
     · exact mono _ _ lt

/-- At a width wholly in the zero block, the high word cannot change whether a borrow occurs. -/
theorem lower_switch (p t e q k r s:ℕ) (fixed:p=3 ∨ p=5) (he:1≤e)
 (le:e≤t) (hr:r<p) :
 borrow p (p^t*q+r) (p^t*k+s) e ↔ r<s%p^e := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have div:p^e∣p^t:=pow_dvd_pow p le
 obtain ⟨v,hv⟩:=div
 have pe:p≤p^e:=by simpa using (Nat.pow_le_pow_right pr.pos he)
 simp only [borrow,hv,Nat.mul_assoc,Nat.mul_add_mod,Nat.mod_eq_of_lt (lt_of_lt_of_le hr pe)]


/-- The normalized upper word is a unit. This identity supplies a sharp envelope on its inverse moment. -/
theorem unit_upper_identity (p q j:ℕ) (fixed:p=3 ∨ p=5) (unit:¬p∣q) (hj:j<q) :
 padicValNat p ((q-1).choose j)=padicValNat p (j+1)+padicValNat p (q.choose (j+1)) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime:=⟨pr⟩
 have id:=Nat.add_one_mul_choose_eq (q-1) j
 rw [show q-1+1=q by omega] at id
 have z:=congrArg (padicValNat p) id
 have qnz:q≠0:=by omega
 have a:(q-1).choose j≠0:=Nat.choose_ne_zero (by omega)
 have b:q.choose (j+1)≠0:=Nat.choose_ne_zero (by omega)
 simp only [padicValNat.mul qnz a,padicValNat.mul b (by omega : j+1 ≠ 0),
    padicValNat.eq_zero_of_not_dvd unit,Nat.zero_add] at z
 omega

#print axioms unit_upper_identity
#print axioms upper_switch
#print axioms lower_switch

#print axioms support_equiv
#print axioms full_depth_mem
end Windmill.ThirdDepth