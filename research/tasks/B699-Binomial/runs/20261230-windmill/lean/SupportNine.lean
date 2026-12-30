import SupportTwelve

namespace Windmill699

/-- Small residue identity in the class where the normalized denominator
is divisible by 27 and odd. -/
theorem supported_nine_product_mod {a b : ℕ} (h2 : 2*a≤b)
    (b27 : 27∣b) (bodd : ¬2∣b) (aodd : ¬2∣a) (a3 : ¬3∣a) :
    (b-a)*(2*b-3*a) ≡ 12 [MOD 18] := by
  have ab : a≤b := by omega
  have abb : 3*a≤2*b := by omega
  have e : (b-a)*(2*b-3*a)+5*a*b=2*b^2+3*a^2 := by
    zify [ab,abb]; ring
  let A:=a%18
  have ha : A ≡ a [MOD 18] := Nat.mod_modEq _ _
  have hb : b ≡ 9 [MOD 18] := by unfold Nat.ModEq; omega
  have ha6 : A%6=a%6 := ha.of_dvd (by decide : 6∣18)
  have ha' : A%6=1 ∨ A%6=5 := by omega
  have tab : checkRange 18 5 (fun x=>decide ((x%6=1 ∨ x%6=5) →
    (2*9^2+3*x^2)%18=(12+5*x*9)%18))=true := by decide +kernel
  have id := (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt a (by decide : 0<18)))) ha'
  have lhs : 2*b^2+3*a^2 ≡ 2*9^2+3*A^2 [MOD 18] :=
    ((hb.pow 2).mul_left 2).add ((ha.symm.pow 2).mul_left 3)
  have rhs : 12+5*A*9 ≡ 12+5*a*b [MOD 18] :=
    (((ha.mul_left 5).mul hb.symm).add_left 12)
  have tot : 2*b^2+3*a^2 ≡ 12+5*a*b [MOD 18] := lhs.trans (Nat.ModEq.trans id rhs)
  rw [←e] at tot
  change ((b-a)*(2*b-3*a)+5*a*b)%18=(12+5*a*b)%18 at tot
  change ((b-a)*(2*b-3*a))%18=12%18
  omega

/-- Positive quotient floor at row class 9, in units of twelve. -/
def supported9Floor (j : ℕ) := if j%3=0 then 2 else if j%3=1 then 3 else 1

theorem kfour_of_two_or_six {k : ℕ} (h : (k*2)%8=0 ∨ (k*6)%8=0) : 4∣k := by
  rcases h with h|h <;> omega

theorem supported9Floor_bound {j k : ℕ} (kp : 0<k) (hj : 0<j) (kfour : 4∣k)
    (k18 : k%18=(12*(j-1))%18) : 12*supported9Floor j≤k := by
  unfold supported9Floor
  split_ifs <;> omega

/-- The sharper scale inequality in the residue-nine class. -/
theorem quartic_supported_nine_shape {n j a b m : ℕ}
    (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (d : PrimeSupported j n)
    (r : n%36=9) :
    m*supported9Floor j<a := by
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
  have shared : ∀ p, p.Prime → p∣b → p=3 := by
    rcases shape with ⟨_,H,_⟩|⟨rr,_⟩
    · exact H
    · omega
  have d3 (x : ℕ) (hx : x∣b) (h : x≠1) : 3∣x := by
    obtain ⟨p,hp,hx'⟩:=Nat.exists_prime_and_dvd h
    rwa [shared p hp (hx'.trans hx)] at hx'
  have db3 := d3 b (dvd_refl _) bp
  have athree : ¬3∣a := by intro q; have w:=Nat.dvd_gcd q db3; rw [cop] at w; omega
  have aodd : ¬2∣a := fun q=> (by omega : ¬2∣n) (ha 2 (by decide) q)
  have bodd : ¬2∣b := fun q=> (by omega : ¬2∣n) (q.trans ⟨m,hn⟩)
  have jodd : ¬2∣j := fun q=> (by omega : ¬2∣n) (d 2 (by decide) q)
  have abig : 5≤a := by omega
  have bbig : 9<b := by omega
  obtain ⟨x,bx⟩:=db3
  have dx : x∣b := ⟨3,by rw [bx]; ring⟩
  obtain ⟨y,xy⟩:=d3 x dx (by omega)
  have dy : y∣b := ⟨9,by rw [bx,xy]; ring⟩
  obtain ⟨z,yz⟩:=d3 y dy (by omega)
  have db27 : 27∣b := ⟨z,by rw [bx,xy,yz]; ring⟩
  have n27 : 27∣n := db27.trans ⟨m,hn⟩
  have r108 : n%108=81 := by omega
  obtain ⟨rr,s2,s3,hG⟩:=supported_residual_rows bad hj hh hn hm cop d
  let W:=(b-a)*(2*b-3*a)*(j-1)
  let S:=(n-2)*(n-3)
  have Wp : 0<W := Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have div:=supported_joint bad hj hh hn hm ha s2 s3
  rw [hG,if_pos r] at div
  change S∣6*W at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*S=6*W := by rw [Nat.mul_comm k]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have z:=Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hk
    have p := Nat.mul_pos (by decide : 0<6) Wp
    omega
  have nn : n ≡ 81 [MOD 108] := by exact r108
  have ss := (nn.sub_right (by omega : 2≤n) (by decide : 2≤81)).mul
    (nn.sub_right (by omega : 3≤n) (by decide : 3≤81))
  have ss' : S ≡ 6 [MOD 108] := ss.trans (by decide)
  have cut:=ss'.mul_left k
  change k*S ≡ k*6 [MOD 108] at cut
  rw [hk] at cut
  change (6*W)%108=(k*6)%108 at cut
  have cut18 : W%18=k%18 := by omega
  have prod:=supported_nine_product_mod h2 db27 bodd aodd athree
  have wm:=prod.mul_right (j-1)
  change W%18=(12*(j-1))%18 at wm
  have k18 := cut18.symm.trans wm
  have fourW : 4∣W := by
    have ha' : 2∣b-a := by omega
    have hj' : 2∣j-1 := by omega
    obtain ⟨u,hu⟩:=ha'
    obtain ⟨v,hv⟩:=hj'
    dsimp [W]; rw [hu,hv]
    exact ⟨u*(2*b-3*a)*v,by ring⟩
  have s8 : S%8=2 ∨ S%8=6 := by
    obtain rn|rn : n%8=1 ∨ n%8=5 := by omega
    · have h : n ≡ 9 [MOD 8] := by exact rn
      have t := (h.sub_right (by omega : 2≤n) (by decide : 2≤9)).mul
        (h.sub_right (by omega : 3≤n) (by decide : 3≤9))
      exact Or.inl t
    · have h : n ≡ 13 [MOD 8] := by exact rn
      have t := (h.sub_right (by omega : 2≤n) (by decide : 2≤13)).mul
        (h.sub_right (by omega : 3≤n) (by decide : 3≤13))
      exact Or.inr t
  have cut8 : (k*S)%8=0 := by rw [hk]; omega
  have kfour : 4∣k := by
    rcases s8 with R|R
    · have z : S ≡ 2 [MOD 8] := R
      have q:=z.mul_left k
      change (k*S)%8=(k*2)%8 at q
      exact kfour_of_two_or_six (Or.inl (q.symm.trans cut8))
    · have z : S ≡ 6 [MOD 8] := R
      have q:=z.mul_left k
      change (k*S)%8=(k*6)%8 at q
      exact kfour_of_two_or_six (Or.inr (q.symm.trans cut8))
  have kl := supported9Floor_bound kp (by omega : 0<j) kfour k18
  have gap:=supported_integer_gap hj hh h2 ap hn hm (by decide : 0<6) hk
  have bound := Nat.mul_le_mul_left m kl
  have ee : m*(12*supported9Floor j)=12*(m*supported9Floor j) := by ring
  rw [ee] at bound
  omega

#print axioms quartic_supported_nine_shape

end Windmill699
