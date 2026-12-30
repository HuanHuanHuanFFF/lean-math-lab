import LocalQuartic
import SupportNine

namespace Windmill699

/-- No prime above three is shared by the given column and any of the
three fixed positive shifts. This is strictly weaker than containment
of the column's prime support in the row. -/
def NoRoughNeighbor (n j : ℕ) : Prop :=
  ∀ t : ℕ, 0<t → t≤3 → ∀ p : ℕ, p.Prime → 3<p → p∣n-t → ¬p∣j

theorem local_drop_a {x a W : ℕ} (hs : FourSafe x) (cop : (part4 x).Coprime a)
    (h : x∣6*(a*W)) : x∣6*W := by
  have d4 : part4 x∣x := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have dw:=cop.dvd_of_dvd_mul_left ((part4_spec hs).2.dvd_of_dvd_mul_left (d4.trans h))
  conv_lhs => rw [←(part4_spec hs).1]
  exact Nat.mul_dvd_mul (Nat.gcd_dvd_right _ _) dw

theorem local_part_coprime {n j a m t : ℕ}
    (hm : j=a*m) (loc : NoRoughNeighbor n j)
    (ht : 0<t) (ht3 : t≤3) (hs : FourSafe (n-t)) :
    (part4 (n-t)).Coprime a := by
  by_contra h
  obtain ⟨p,hp,hp1,hp2⟩:=Nat.Prime.not_coprime_iff_dvd.mp h
  have pg : 3<p := by
    by_contra! q
    have p23 : p=2 ∨ p=3 := by have := hp.two_le; omega
    have d6 : p∣6 := by rcases p23 with rfl|rfl <;> decide
    have dd := Nat.dvd_gcd hp1 d6
    rw [(part4_spec hs).2] at dd
    exact hp.ne_one (Nat.dvd_one.mp dd)
  have hpt := hp1.trans (Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _))
  exact loc t ht ht3 p hp pg hpt (hp2.trans ⟨m,hm⟩)

theorem local_safe23 {n : ℕ} (hn : 3≤n) (rr : n%36=9 ∨ n%36=28) :
    FourSafe (n-2) ∧ FourSafe (n-3) ∧
      (n-2).gcd 6*(n-3).gcd 6=(if n%36=9 then 6 else 2) := by
  let y:=n%36+36
  have hmod : n ≡ y [MOD 36] := by simp [y,Nat.ModEq]
  have U:=hmod.sub_right (by omega : 2≤n) (by dsimp [y]; omega : 2≤y)
  have V:=hmod.sub_right hn (by dsimp [y]; omega : 3≤y)
  have L:=U.of_dvd (by decide : 6∣36)
  have M:=V.of_dvd (by decide : 6∣36)
  have tab : checkRange 36 6 (fun r=>decide ((r=9 ∨ r=28) →
    FourSafe (r+34) ∧ FourSafe (r+33) ∧
      (r+34).gcd 6*(r+33).gcd 6=(if r=9 then 6 else 2)))=true := by decide +kernel
  obtain ⟨s2,s3,g⟩:= (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<36)))) rr
  exact ⟨(four_congr U).mpr s2,(four_congr V).mpr s3,by rwa [L.gcd_eq,M.gcd_eq]⟩

theorem local_joint {n j a b m : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (loc : NoRoughNeighbor n j) (s2 : FourSafe (n-2)) (s3 : FourSafe (n-3)) :
    (n-2)*(n-3)∣(n-2).gcd 6*(n-3).gcd 6*((b-a)*(2*b-3*a)*(j-1)) := by
  have row (t : ℕ) (ht : 0<t) (ht3 : t≤3) (h : FourSafe (n-t)) :
      n-t∣6*((b-a)*(j-1)*(2*b-3*a)) := by
    have cp := local_part_coprime hm loc ht ht3 h
    have hd:=local_drop_a h cp (quart_common bad hj (by omega) ht ht3 hn hm h)
    have sel : quartCost a b j t∣2*b-3*a := by
      unfold quartCost; split
      · exact one_dvd _
      · exact Nat.gcd_dvd_left _ _
    exact hd.trans (Nat.mul_dvd_mul_left 6 (Nat.mul_dvd_mul_left _ sel))
  have d:=two4_dvd (by decide : 0<2) (by decide : 2<3) (by decide) (by omega) s2 s3
    (row 2 (by decide) (by decide) s2) (row 3 (by decide) (by decide) s3)
  simpa only [Nat.mul_right_comm (b-a) (j-1) (2*b-3*a)] using d

/-- Fixed modulo-36 calculation for S=W, with b known divisible by nine
and a coprime to three. -/
def loc9At (a b m : ℕ) :=
  decide (b%9=0 ∧ b%2=1 ∧ (b*m)%36=9 ∧ a%3≠0 ∧ sgL a b m%36=sgR a b m%36 → (a*m)%12=0)

theorem local_nine_equal {n j a b m : ℕ} (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b)
    (hn : n=b*m) (hm : j=a*m) (b9 : 9∣b) (bodd : ¬2∣b) (a3 : ¬3∣a)
    (r : n%36=9) (H : (n-2)*(n-3)=(b-a)*(2*b-3*a)*(j-1)) : j%12=0 := by
  have hL : sgL a b m=sgR a b m := by
    have ab : a≤b := by omega
    have abb : 3*a≤2*b := by omega
    have n2:2≤n:=by omega
    have n3:3≤n:=by omega
    have j1:1≤j:=by omega
    zify [ab,abb,n2,n3,j1] at H
    rw [hn,hm] at H
    push_cast at H
    unfold sgL sgR; zify
    nlinarith only [H]
  let A:=a%36
  let B:=b%36
  let M:=m%36
  have ma : A ≡ a [MOD 36] := Nat.mod_modEq _ _
  have mb : B ≡ b [MOD 36] := Nat.mod_modEq _ _
  have mm : M ≡ m [MOD 36] := Nat.mod_modEq _ _
  have B9 : B%9=0 := by have h : B%9=b%9 := mb.of_dvd (by decide : 9∣36); omega
  have B2 : B%2=1 := by have h : B%2=b%2 := mb.of_dvd (by decide : 2∣36); omega
  have A3 : A%3≠0 := by have h : A%3=a%3 := ma.of_dvd (by decide : 3∣36); omega
  have mn : B*M ≡ n [MOD 36] := hn ▸ mb.mul mm
  have mj : A*M ≡ j [MOD 36] := hm ▸ ma.mul mm
  have N9 : (B*M)%36=9 := Eq.trans mn r
  have E1 : sgL A B M ≡ sgL a b m [MOD 36] := by
    unfold sgL
    repeat first | exact ma | exact mb | exact mm | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have E2 : sgR A B M ≡ sgR a b m [MOD 36] := by
    unfold sgR
    repeat first | exact ma | exact mb | exact mm | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have EQ := Eq.trans E1 ((congrArg (·%36) hL).trans E2.symm)
  have tab : checkRange 36 6 (fun a=>checkRange 36 6 (fun b=>checkRange 36 6 (loc9At a b)))=true := by decide +kernel
  have e := of_decide_eq_true (checkRange_sound (checkRange_sound (checkRange_sound tab
    (Nat.mod_lt a (by decide : 0<36))) (Nat.mod_lt b (by decide : 0<36))) (Nat.mod_lt m (by decide : 0<36)))
  have res := e ⟨B9,B2,N9,A3,EQ⟩
  have C : (A*M)%12=j%12 := mj.of_dvd (by decide : 12∣36)
  exact C.symm.trans res

def loc24One (a b m k : ℕ) :=
  decide (0<k ∧ q24L a b m k%24=q24R a b m k%24 →
    (a*m)%12=2 ∨ (a*m)%12=4 ∨ (a*m)%12=6)
def loc24At (a b m : ℕ) :=
  if a%2=1 ∧ b%8=0 ∧ (b*m)%24=16 then checkRange 4 2 (loc24One a b m)
  else true

theorem local_twenty_eight_small_quotient {n j a b m k : ℕ}
    (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b) (hn : n=b*m) (hm : j=a*m)
    (anodd : ¬2∣a) (db8 : 8∣b) (rn : n%3=1) (kp : 0<k) (kl : k<4)
    (hk : k*((n-2)*(n-3))=2*((b-a)*(2*b-3*a)*(j-1))) :
    j%12=2 ∨ j%12=4 ∨ j%12=6 := by
  have eqL : q24L a b m k=q24R a b m k := by
    have ab : a≤b := by omega
    have abb : 3*a≤2*b := by omega
    have n2:2≤n:=by omega
    have n3:3≤n:=by omega
    have j1:1≤j:=by omega
    zify [ab,abb,n2,n3,j1] at hk
    rw [hn,hm] at hk
    push_cast at hk
    unfold q24L q24R; zify
    nlinarith only [hk]
  let A:=a%24
  let B:=b%24
  let M:=m%24
  have ma : A ≡ a [MOD 24] := Nat.mod_modEq _ _
  have mb : B ≡ b [MOD 24] := Nat.mod_modEq _ _
  have mm : M ≡ m [MOD 24] := Nat.mod_modEq _ _
  have hL : q24L A B M k ≡ q24L a b m k [MOD 24] := by
    unfold q24L
    repeat first | exact ma | exact mb | exact mm | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have hR : q24R A B M k ≡ q24R a b m k [MOD 24] := by
    unfold q24R
    repeat first | exact ma | exact mb | exact mm | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have mn : B*M ≡ n [MOD 24] := hn ▸ mb.mul mm
  have mj : A*M ≡ j [MOD 24] := hm ▸ ma.mul mm
  have d8n : 8∣n := db8.trans ⟨m,hn⟩
  have r24 : n%24=16 := by omega
  have eA : A%2=1 := by
    have h : A%2=a%2 := ma.of_dvd (by decide : 2∣24)
    omega
  have eB : B%8=0 := by
    have h : B%8=b%8 := mb.of_dvd (by decide : 8∣24)
    omega
  have eN : (B*M)%24=16 := Eq.trans mn r24
  have tab : checkRange 24 5 (fun a=>checkRange 24 5 (fun b=>checkRange 24 5 (loc24At a b)))=true := by decide +kernel
  have at' := checkRange_sound (checkRange_sound (checkRange_sound tab
    (Nat.mod_lt a (by decide : 0<24))) (Nat.mod_lt b (by decide : 0<24))) (Nat.mod_lt m (by decide : 0<24))
  change loc24At A B M=true at at'
  rw [loc24At,if_pos ⟨eA,eB,eN⟩] at at'
  have k' := of_decide_eq_true (checkRange_sound at' kl)
  have e := k' ⟨kp,Eq.trans hL ((congrArg (·%24) eqL).trans hR.symm)⟩
  have rr : (A*M)%12=j%12 := mj.of_dvd (by decide : 12∣24)
  rwa [rr] at e

/-- Large-common-gcd branch, with only local exclusion of rough primes
from the positive shifts, not a global support requirement. -/
theorem quartic_local_large_gcd_shape {n j : ℕ}
    (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (loc : NoRoughNeighbor n j) (large : j≤(n.gcd j)^2) :
    (n%36=9 ∧ j%12=0) ∨ (n%36=28 ∧ (j%12=2 ∨ j%12=4 ∨ j%12=6)) := by
  let m:=n.gcd j
  let a:=j/m
  let b:=n/m
  have mp : 0<m:=Nat.gcd_pos_of_pos_left _ (by omega)
  have hn : n=b*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_left n j)).symm
  have hm : j=a*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_right n j)).symm
  have cop : a.Coprime b:=(Nat.coprime_div_gcd_div_gcd mp).symm
  have ap : 0<a := by by_contra! h; have e:=Nat.eq_zero_of_le_zero h; rw [e,zero_mul] at hm; omega
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have a1 : 1<a := by
    by_contra! h
    have z : a=1:=by omega
    rw [z,one_mul] at hm
    exact bad (quartic_of_column_dvd hj hh ⟨b,by rw [hm,hn]; ring⟩)
  have bp : b≠1 := by omega
  have ma : a≤m := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [←hm,←pow_two]
    exact large
  have rr:=quartic_local_first_support bad hj hh (loc 1 (by decide) (by decide))
  obtain ⟨s2,s3,hG⟩:=local_safe23 (by omega) rr
  let G:=if n%36=9 then 6 else 2
  let W:=(b-a)*(2*b-3*a)*(j-1)
  have gp:0<G:=by dsimp [G]; split <;> decide
  have wp:0<W:=Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have div:=local_joint bad hj hh hn hm loc s2 s3
  rw [hG] at div
  change (n-2)*(n-3)∣G*W at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*((n-2)*(n-3))=G*W := by rw [Nat.mul_comm k]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have z:=Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hk
    have pp := Nat.mul_pos gp wp
    omega
  have gap:=supported_integer_gap hj hh h2 ap hn hm gp hk
  have kl : k<2*G := by
    apply Nat.lt_of_mul_lt_mul_left (a:=a)
    calc a*k ≤ m*k := Nat.mul_le_mul_right _ ma
         _ < 2*a*G := gap
         _ = a*(2*G) := by ring
  have smallP (p : ℕ) (hp : p.Prime) (hpb : p∣b) :=
    quartic_b_prime_small bad hj hh hn hm cop hp hpb
  rcases rr with r|r
  · have G6:G=6:=by simp [G,r]
    have shared (p : ℕ) (hp:p.Prime) (hpb:p∣b) : p=3 := by
      rcases smallP p hp hpb with rfl|rfl
      · exact False.elim ((by omega : ¬2∣n) (hpb.trans ⟨m,hn⟩))
      · rfl
    have d3 (x:ℕ) (hx:x∣b) (h:x≠1) : 3∣x := by
      obtain ⟨p,hp,q⟩:=Nat.exists_prime_and_dvd h
      rwa [shared p hp (q.trans hx)] at q
    have db3:=d3 b (dvd_refl _) bp
    have bbig : 3<b := by omega
    obtain ⟨x,bx⟩:=db3
    obtain ⟨y,xy⟩:=d3 x ⟨3,by rw [bx]; ring⟩ (by omega)
    have db9 : 9∣b := ⟨y,by rw [bx,xy]; ring⟩
    have a3 : ¬3∣a := by intro H; have v:=Nat.dvd_gcd H ⟨x,bx⟩; rw [cop] at v; omega
    have bodd : ¬2∣b := fun q=>(by omega : ¬2∣n) (q.trans ⟨m,hn⟩)
    have threeW : 3∣W := by
      have q : 3∣2*b-3*a := by omega
      dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q _) _
    have twoW : 2∣W := by
      by_cases e:2∣a
      · have q : 2∣2*b-3*a := by omega
        dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q _) _
      · have q : 2∣b-a := by omega
        dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left q _) _
    have cut:=supported_mod_quotient (by omega) r (Or.inl ⟨rfl,G6⟩) hk
    rw [G6] at cut kl hk
    change (6*k)%36=(6*W)%36 at cut
    have k6 : k=6 := by omega
    rw [k6] at hk
    have H := Nat.eq_of_mul_eq_mul_left (by decide : 0<6) hk
    exact Or.inl ⟨r,local_nine_equal hj hh h2 hn hm db9 bodd a3 r H⟩
  · have G2:G=2:=by simp [G,r]
    have shared (p : ℕ) (hp:p.Prime) (hpb:p∣b) : p=2 := by
      rcases smallP p hp hpb with rfl|rfl
      · rfl
      · exact False.elim ((by omega : ¬3∣n) (hpb.trans ⟨m,hn⟩))
    have d2 (x:ℕ) (hx:x∣b) (h:x≠1) : 2∣x := by
      obtain ⟨p,hp,q⟩:=Nat.exists_prime_and_dvd h
      rwa [shared p hp (q.trans hx)] at q
    have db2:=d2 b (dvd_refl _) bp
    have aodd : ¬2∣a := by intro H; have v:=Nat.dvd_gcd H db2; rw [cop] at v; omega
    have abig : 3≤a := by omega
    have bbig : 4<b := by omega
    obtain ⟨x,bx⟩:=db2
    obtain ⟨y,xy⟩:=d2 x ⟨2,by rw [bx]; ring⟩ (by omega)
    obtain ⟨z,yz⟩:=d2 y ⟨4,by rw [bx,xy]; ring⟩ (by omega)
    have db8 : 8∣b := ⟨z,by rw [bx,xy,yz]; ring⟩
    rw [G2] at hk kl
    exact Or.inr ⟨r,local_twenty_eight_small_quotient hj hh h2 hn hm aodd db8 (by omega) kp (by omega) hk⟩

theorem quartic_local_large_gcd_good {n j : ℕ} (hj : 4<j) (hh : j≤n/2)
    (loc : NoRoughNeighbor n j) (large : j≤(n.gcd j)^2)
    (off : j%12≠0 ∧ j%12≠2 ∧ j%12≠4 ∧ j%12≠6) : Good n 4 j := by
  by_contra bad
  rcases quartic_local_large_gcd_shape bad hj hh loc large with ⟨_,r⟩|⟨_,r|r|r⟩ <;> omega

theorem quartic_local_odd_large_gcd {n j : ℕ} (hj : 4<j) (hh : j≤n/2)
    (loc : NoRoughNeighbor n j) (large : j≤(n.gcd j)^2) (odd : ¬2∣j) :
    Good n 4 j := quartic_local_large_gcd_good hj hh loc large (by omega)

theorem quartic_rough_support_odd_large_gcd {n j : ℕ} (hj : 4<j) (hh : j≤n/2)
    (d : ∀ p : ℕ, p.Prime → 3<p → p∣j → p∣n)
    (large : j≤(n.gcd j)^2) (odd : ¬2∣j) : Good n 4 j := by
  apply quartic_local_odd_large_gcd hj hh _ large odd
  intro t ht ht3 p hp hpg hpt hpj
  have H : p∣n-(n-t) := Nat.dvd_sub (d p hp hpg hpj) hpt
  rw [show n-(n-t)=t by omega] at H
  have e := Nat.le_of_dvd ht H
  omega

#print axioms quartic_local_large_gcd_shape
#print axioms quartic_local_large_gcd_good
#print axioms quartic_local_odd_large_gcd
#print axioms quartic_rough_support_odd_large_gcd

end Windmill699
