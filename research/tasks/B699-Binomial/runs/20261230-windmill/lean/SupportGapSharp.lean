import SupportShape

namespace Windmill699

/-- If the three coordinates give n modulo three equal to one,
the unsigned expansion of S=W cannot hold. -/
def sgL (a b m : ℕ) :=
  (b*m)^2+6+5*a*b*(a*m)+2*b^2+3*a^2
def sgR (a b m : ℕ) :=
  5*(b*m)+(2*b^2+3*a^2)*(a*m)+5*a*b
def sgCheck (a b m : ℕ) :=
  decide ((b*m)%3=1 → sgL a b m%3≠sgR a b m%3)

theorem gap_no_equal_mod_three {n j a b m : ℕ}
    (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b)
    (hn : n=b*m) (hm : j=a*m) (rr : n%3=1) :
    (n-2)*(n-3)≠(b-a)*(2*b-3*a)*(j-1) := by
  intro H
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
  let A:=a%3
  let B:=b%3
  let M:=m%3
  have ha : A ≡ a [MOD 3] := Nat.mod_modEq _ _
  have hb : B ≡ b [MOD 3] := Nat.mod_modEq _ _
  have hm' : M ≡ m [MOD 3] := Nat.mod_modEq _ _
  have hn' : B*M ≡ b*m [MOD 3] := hb.mul hm'
  have nr : (B*M)%3=1 := by change _%3=_%3 at hn'; rw [hn',←hn,rr]
  have h1 : sgL A B M ≡ sgL a b m [MOD 3] := by
    unfold sgL
    repeat first | exact ha | exact hb | exact hm' | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have h2' : sgR A B M ≡ sgR a b m [MOD 3] := by
    unfold sgR
    repeat first | exact ha | exact hb | exact hm' | exact Nat.ModEq.refl _ |
      apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have tab : checkRange 3 2 (fun a=>checkRange 3 2 (fun b=>checkRange 3 2 (sgCheck a b)))=true := by decide +kernel
  have c := of_decide_eq_true (checkRange_sound
    (checkRange_sound (checkRange_sound tab (Nat.mod_lt a (by decide : 0<3)))
      (Nat.mod_lt b (by decide : 0<3))) (Nat.mod_lt m (by decide : 0<3)))
  exact c nr (Eq.trans h1 ((congrArg (·%3) hL).trans h2'.symm))

theorem gap_no_equal_mod_four {n j a b : ℕ} (hj : 4<j) (hh : j≤n/2)
    (r : n%4=1) (ha : ¬2∣a) (hb : ¬2∣b) (hjodd : ¬2∣j) :
    (n-2)*(n-3)≠(b-a)*(2*b-3*a)*(j-1) := by
  intro H
  have ab : 2∣b-a := by by_cases h:a≤b <;> omega
  have J : 2∣j-1 := by omega
  obtain ⟨x,hx⟩:=ab
  obtain ⟨y,hy⟩:=J
  have dv : 4∣(n-2)*(n-3) := by
    rw [H,hx,hy]
    exact ⟨x*(2*b-3*a)*y,by ring⟩
  have nn : n ≡ 9 [MOD 4] := by change n%4=9%4; omega
  have ss := (nn.sub_right (by omega : 2≤n) (by decide : 2≤9)).mul
    (nn.sub_right (by omega : 3≤n) (by decide : 3≤9))
  change ((n-2)*(n-3))%4=2 at ss
  omega

/-- The odd-column class has a sharper necessary condition m<a.
At residue 28 the j≡1 (mod 3) branch also has a stronger bound,
whether or not the column is odd. -/
theorem quartic_supported_shape_sharp {n j a b m : ℕ}
    (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (d : PrimeSupported j n) :
    (n%36=9 ∧ (∀ p, p.Prime → p∣b → p=3) ∧ m<a) ∨
    (n%36=28 ∧ (∀ p, p.Prime → p∣b → p=2) ∧ m<4*a ∧ (¬2∣j → m<a) ∧
      (j%3=1 → 3*m<4*a) ∧ (¬2∣j → j%3=1 → 3*m<2*a)) := by
  have mp : 0<m := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have bp : b≠1 := by omega
  have ha : PrimeSupported a n := fun p hp h => d p hp (h.trans ⟨m,hm⟩)
  obtain ⟨rr,s2,s3,hG⟩:=supported_residual_rows bad hj hh hn hm cop d
  let G:=if n%36=9 then 6 else 2
  let W:=(b-a)*(2*b-3*a)*(j-1)
  have Gp : 0<G := by dsimp [G]; split <;> decide
  have Wp : 0<W := Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have div:=supported_joint bad hj hh hn hm ha s2 s3
  rw [hG] at div
  change (n-2)*(n-3)∣G*W at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*((n-2)*(n-3))=G*W := by rw [Nat.mul_comm k]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have z := Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hk
    have p := Nat.mul_pos Gp Wp
    omega
  have gap := supported_integer_gap hj hh h2 ap hn hm Gp hk
  have kcut (ma : a≤m) : k<2*G := by
    apply Nat.lt_of_mul_lt_mul_left (a:=a)
    calc a*k ≤ m*k := Nat.mul_le_mul_right _ ma
         _ < 2*a*G := gap
         _ = a*(2*G) := by ring
  have eq_of_k (h : k=G) : (n-2)*(n-3)=W := by
    rw [h] at hk
    exact Nat.eq_of_mul_eq_mul_left Gp hk
  have shape:=quartic_supported_shape bad hj hh hn hm cop d
  rcases shape with ⟨r,forb,old⟩|⟨r,forb,old,_⟩
  · have G6 : G=6 := by simp [G,r]
    left; refine ⟨r,forb,?_⟩
    by_contra! ma
    have kl := kcut ma
    rw [G6] at kl
    obtain ⟨p,hp,hpb⟩:=Nat.exists_prime_and_dvd bp
    have db3 : 3∣b := by rwa [forb p hp hpb] at hpb
    have bnodd : ¬2∣b := fun q=> (by omega : ¬2∣n) (q.trans ⟨m,hn⟩)
    have anodd : ¬2∣a := fun q=> (by omega : ¬2∣n) (ha 2 (by decide) q)
    have jodd : ¬2∣j := fun q=> (by omega : ¬2∣n) (d 2 (by decide) q)
    have twoW : 2∣W := by
      have q : 2∣b-a := by omega
      dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left q _) _
    have threeW : 3∣W := by
      have q : 3∣2*b-3*a := by omega
      dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q _) _
    have cut:=supported_mod_quotient (by omega) r (Or.inl ⟨rfl,G6⟩) hk
    rw [G6] at cut
    change (6*k)%36=(6*W)%36 at cut
    have k6 : 6∣k := by omega
    have kg : k=G := by omega
    exact gap_no_equal_mod_four hj hh (by omega : n%4=1) anodd bnodd jodd (eq_of_k kg)
  · have G2 : G=2 := by simp [G,r]
    right; refine ⟨r,forb,old,?_,?_,?_⟩
    · intro jodd
      by_contra! ma
      have kl := kcut ma
      rw [G2] at kl
      have twoW : 2∣W := by
        have q : 2∣j-1 := by omega
        dsimp [W]; exact dvd_mul_of_dvd_right q _
      have cut:=supported_mod_quotient (by omega) r (Or.inr ⟨rfl,G2⟩) hk
      rw [G2] at cut
      change (2*k)%36=(2*W)%36 at cut
      have k2 : 2∣k := by omega
      have kg : k=G := by omega
      exact gap_no_equal_mod_three hj hh h2 hn hm (by omega : n%3=1) (eq_of_k kg)
    · intro rj
      have threeW : 3∣W := by
        have q : 3∣j-1 := by omega
        dsimp [W]; exact dvd_mul_of_dvd_right q _
      have cut:=supported_mod_quotient (by omega) r (Or.inr ⟨rfl,G2⟩) hk
      rw [G2] at cut gap
      change (2*k)%36=(2*W)%36 at cut
      have k3 : 3∣k := by omega
      have z := Nat.mul_le_mul_left m (Nat.le_of_dvd kp k3)
      omega
    · intro jodd rj
      have sixW : 6∣W := by
        have q : 6∣j-1 := by omega
        dsimp [W]; exact dvd_mul_of_dvd_right q _
      have cut:=supported_mod_quotient (by omega) r (Or.inr ⟨rfl,G2⟩) hk
      rw [G2] at cut gap
      change (2*k)%36=(2*W)%36 at cut
      have k6 : 6∣k := by omega
      have z := Nat.mul_le_mul_left m (Nat.le_of_dvd kp k6)
      omega

/-- A new unbounded sufficient hypothesis: odd column, shared prime
support, and square of the gcd at least the column. -/
theorem quartic_supported_odd_large_gcd {n j : ℕ} (hj : 4<j) (hh : j≤n/2)
    (d : PrimeSupported j n) (jodd : ¬2∣j) (large : j≤(n.gcd j)^2) :
    Good n 4 j := by
  by_contra bad
  let m:=n.gcd j
  let a:=j/m
  let b:=n/m
  have mp : 0<m:=Nat.gcd_pos_of_pos_left _ (by omega)
  have hn : n=b*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_left n j)).symm
  have hm : j=a*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_right n j)).symm
  have cop : a.Coprime b:=(Nat.coprime_div_gcd_div_gcd mp).symm
  have hAM : a≤m := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [←hm,←pow_two]
    exact large
  rcases quartic_supported_shape_sharp bad hj hh hn hm cop d with ⟨_,_,h⟩|⟨_,_,_,h,_,_⟩
  · omega
  · have h' := h jodd; omega

#print axioms quartic_supported_shape_sharp
#print axioms quartic_supported_odd_large_gcd

end Windmill699
