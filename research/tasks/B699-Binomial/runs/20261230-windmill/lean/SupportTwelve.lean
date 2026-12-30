import SupportGapSharp

namespace Windmill699

/-- Exact unsigned expansion of k S = 2 W. -/
def q24L (a b m k : ℕ) :=
  k*((b*m)^2+6)+2*(5*a*b*(a*m)+2*b^2+3*a^2)
def q24R (a b m k : ℕ) :=
  5*k*(b*m)+2*((2*b^2+3*a^2)*(a*m)+5*a*b)
def q24One (a b m k : ℕ) :=
  decide (q24L a b m k%24=q24R a b m k%24 → (k+1)%12=(a*m)%12)
def q24At (a b m : ℕ) :=
  if a%2=1 ∧ b%8=0 ∧ (b*m)%24=16 ∧ (a*m)%3≠0 then
    checkRange 24 5 (q24One a b m)
  else true
def q24Row (a : ℕ) := checkRange 24 5 (fun b=>checkRange 24 5 (q24At a b))

theorem supported_quotient_twelve {n j a b m k : ℕ}
    (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b) (hn : n=b*m) (hm : j=a*m)
    (anodd : ¬2∣a) (db8 : 8∣b) (rn : n%3=1) (rj : j%3≠0)
    (hk : k*((n-2)*(n-3))=2*((b-a)*(2*b-3*a)*(j-1))) :
    (k+1)%12=j%12 := by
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
  let K:=k%24
  have ma : A ≡ a [MOD 24] := Nat.mod_modEq _ _
  have mb : B ≡ b [MOD 24] := Nat.mod_modEq _ _
  have mm : M ≡ m [MOD 24] := Nat.mod_modEq _ _
  have mk : K ≡ k [MOD 24] := Nat.mod_modEq _ _
  have hL : q24L A B M K ≡ q24L a b m k [MOD 24] := by
    unfold q24L
    repeat first | exact ma | exact mb | exact mm | exact mk | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have hR : q24R A B M K ≡ q24R a b m k [MOD 24] := by
    unfold q24R
    repeat first | exact ma | exact mb | exact mm | exact mk | exact Nat.ModEq.refl _ |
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
  have eJ : (A*M)%3≠0 := by
    have h : (A*M)%3=j%3 := mj.of_dvd (by decide : 3∣24)
    omega
  have tab : checkRange 24 5 q24Row=true := by decide +kernel
  have at' := checkRange_sound (checkRange_sound (checkRange_sound tab
    (Nat.mod_lt a (by decide : 0<24))) (Nat.mod_lt b (by decide : 0<24))) (Nat.mod_lt m (by decide : 0<24))
  change q24At A B M=true at at'
  rw [q24At,if_pos ⟨eA,eB,eN,eJ⟩] at at'
  have k' := of_decide_eq_true (checkRange_sound at' (Nat.mod_lt k (by decide : 0<24)))
  have e := k' (Eq.trans hL ((congrArg (·%24) eqL).trans hR.symm))
  have ll : (K+1)%12=(k+1)%12 := (mk.add_right 1).of_dvd (by decide : 12∣24)
  have rr : (A*M)%12=j%12 := mj.of_dvd (by decide : 12∣24)
  exact ll.symm.trans (e.trans rr)

/-- Positive quotient floor forced by the column's residue modulo 12. -/
def supportedQFloor (j : ℕ) := if j%12=1 then 12 else (j+11)%12

theorem supportedQFloor_le {j k : ℕ} (kp : 0<k) (e : (k+1)%12=j%12) :
    supportedQFloor j≤k := by
  unfold supportedQFloor
  split_ifs <;> omega

/-- In the remaining even-row class, the exact quotient congruence
tightens the scale restriction. -/
theorem quartic_supported_twelve_shape {n j a b m : ℕ}
    (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (d : PrimeSupported j n)
    (r : n%36=28) :
    m*supportedQFloor j<4*a := by
  have mp : 0<m:=by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a:=by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have a1 : 1<a := by
    by_contra! h
    have z : a=1:=by omega
    rw [z,one_mul] at hm
    exact bad (quartic_of_column_dvd hj hh ⟨b,by rw [hm,hn]; ring⟩)
  have bp : b≠1 := by omega
  have ha : PrimeSupported a n := fun p hp h => d p hp (h.trans ⟨m,hm⟩)
  have shape:=quartic_supported_shape_sharp bad hj hh hn hm cop d
  have shared : ∀ p, p.Prime → p∣b → p=2 := by
    rcases shape with ⟨rr,_⟩|⟨_,H,_⟩
    · omega
    · exact H
  have d2 (x : ℕ) (hx : x∣b) (h : x≠1) : 2∣x := by
    obtain ⟨p,hp,hx'⟩:=Nat.exists_prime_and_dvd h
    rwa [shared p hp (hx'.trans hx)] at hx'
  have db2 := d2 b (dvd_refl _) bp
  have anodd : ¬2∣a := by intro q; have e:=Nat.dvd_gcd q db2; rw [cop] at e; omega
  have dbig : 4<b := by
    by_contra! h
    have z:a=2:=by omega
    apply anodd; rw [z]
  obtain ⟨x,bx⟩:=db2
  have dx : x∣b := ⟨2,by rw [bx]; ring⟩
  obtain ⟨y,xy⟩:=d2 x dx (by omega)
  have dy : y∣b := ⟨4,by rw [bx,xy]; ring⟩
  obtain ⟨z,yz⟩:=d2 y dy (by omega)
  have db8 : 8∣b := ⟨z,by rw [bx,xy,yz]; ring⟩
  have rj : j%3≠0 := by
    intro q
    have pp := d 3 (by decide) (Nat.dvd_of_mod_eq_zero q)
    omega
  obtain ⟨rr,s2,s3,hG⟩:=supported_residual_rows bad hj hh hn hm cop d
  let W:=(b-a)*(2*b-3*a)*(j-1)
  have Wp : 0<W := Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have div:=supported_joint bad hj hh hn hm ha s2 s3
  rw [hG,if_neg (by omega : n%36≠9)] at div
  change (n-2)*(n-3)∣2*W at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*((n-2)*(n-3))=2*W := by rw [Nat.mul_comm k]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have z:=Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hk
    omega
  have gap:=supported_integer_gap hj hh h2 ap hn hm (by decide : 0<2) hk
  have modQ:=supported_quotient_twelve hj hh h2 hn hm anodd db8 (by omega : n%3=1) rj hk
  exact lt_of_le_of_lt (Nat.mul_le_mul_left m (supportedQFloor_le kp modQ)) (by omega)

#print axioms quartic_supported_twelve_shape

end Windmill699
