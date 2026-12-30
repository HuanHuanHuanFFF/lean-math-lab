import LocalQuintic

namespace Windmill699

def NoRoughNeighbor5 (n j : ℕ) : Prop :=
  ∀ t : ℕ, 0<t → t≤4 → ∀ p : ℕ, p.Prime → 4<p → p∣n-t → ¬p∣j

theorem local_five_part_drop {n j a b m t : ℕ}
    (bad : ¬Good n 5 j) (hj : 5<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (loc : NoRoughNeighbor5 n j)
    (ht : 0<t) (ht4 : t≤4) (hs : FiveSafe (n-t)) :
    n-t∣12*(5*((b-a)*(3*b-4*a)*(j-1)*(j-2))) := by
  have cp : (part5 (n-t)).Coprime a := by
    by_contra h
    obtain ⟨p,hp,hp1,hp2⟩:=Nat.Prime.not_coprime_iff_dvd.mp h
    have pg : 4<p := by
      by_contra! q
      have p23 : p=2 ∨ p=3 := by interval_cases p <;> first | decide | exact absurd hp (by decide)
      have d12 : p∣12 := by rcases p23 with rfl|rfl <;> decide
      have dd:=Nat.dvd_gcd hp1 d12
      rw [(part5_spec hs).2] at dd
      exact hp.ne_one (Nat.dvd_one.mp dd)
    have hpt := hp1.trans (Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _))
    exact loc t ht ht4 p hp pg hpt (hp2.trans ⟨m,hm⟩)
  let W:=(b-a)*(3*b-4*a)*(j-1)*(j-2)
  have d:=five_row_common bad hj (by omega) ht ht4 hn hm (five_safe_tame hs)
  change n-t∣60*a*W at d
  rw [show 60*a*W=12*(a*(5*W)) by ring] at d
  have u : part5 (n-t)∣n-t := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have z := cp.dvd_of_dvd_mul_left ((part5_spec hs).2.dvd_of_dvd_mul_left (u.trans d))
  change n-t∣12*(5*W)
  conv_lhs => rw [←(part5_spec hs).1]
  exact Nat.mul_dvd_mul (Nat.gcd_dvd_right _ _) z

theorem quintic_local_safe234 {n : ℕ} (hn : 4≤n) (rr : n%72=9 ∨ n%72=64) :
    FiveSafe (n-2) ∧ FiveSafe (n-3) ∧ FiveSafe (n-4) ∧
    (n-2).gcd 12*(n-3).gcd 12*(n-4).gcd 12=(if n%72=9 then 6 else 24) := by
  let y:=n%72+72
  have hmod : n ≡ y [MOD 72] := by simp [y,Nat.ModEq]
  have T:=hmod.sub_right (by omega : 2≤n) (by dsimp [y]; omega : 2≤y)
  have U:=hmod.sub_right (by omega : 3≤n) (by dsimp [y]; omega : 3≤y)
  have V:=hmod.sub_right hn (by dsimp [y]; omega : 4≤y)
  have K:=T.of_dvd (by decide : 12∣72)
  have L:=U.of_dvd (by decide : 12∣72)
  have M:=V.of_dvd (by decide : 12∣72)
  have tab : checkRange 72 7 (fun r=>decide ((r=9 ∨ r=64) →
    FiveSafe (r+70) ∧ FiveSafe (r+69) ∧ FiveSafe (r+68) ∧
      (r+70).gcd 12*(r+69).gcd 12*(r+68).gcd 12=(if r=9 then 6 else 24)))=true := by decide +kernel
  obtain ⟨s2,s3,s4,g⟩:= (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<72)))) rr
  exact ⟨(five_congr T).mpr s2,(five_congr U).mpr s3,(five_congr V).mpr s4,
    by rwa [K.gcd_eq,L.gcd_eq,M.gcd_eq]⟩

/-- Exact multiplicative inequality, with no additive 12-term and one
degree fewer than the general reduced-numerator bound on this local family. -/
theorem quintic_exact_product_gap {n j a b m : ℕ}
    (hj : 5<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m)
    (h2 : 2*a≤b) (ap : 0<a) :
    n*((b-a)*(3*b-4*a)*(j-1)*(j-2)) <
    3*a^2*((n-2)*(n-3)*(n-4)) := by
  let X:=(b-a)*(3*b-4*a)
  have ab:a≤b:=by omega
  have abb:4*a≤3*b:=by omega
  have bp:0<b:=by omega
  have xp : X+5*a*b≤3*b^2 := by
    dsimp [X]; zify [ab,abb]
    nlinarith only [mul_nonneg (show (0:ℤ)≤a by omega) (show (0:ℤ)≤2*b-4*a by omega)]
  have ux : n*X+5*j*b^2≤3*b^2*n := by
    calc _ = n*(X+5*a*b) := by rw [hm,hn]; ring
         _ ≤ n*(3*b^2) := Nat.mul_le_mul_left _ xp
         _ = _ := by ring
  have v9 : 9*b^2<5*j*b^2 := Nat.mul_lt_mul_of_pos_right (by omega) (pow_pos bp _)
  have e1 : 3*b^2*(n-3)+9*b^2=3*b^2*n := by
    calc _ = (3*b^2)*((n-3)+3) := by ring
         _ = _ := by rw [Nat.sub_add_cancel (by omega)]
  have first : n*X<3*b^2*(n-3) := by omega
  have twoj : 2*j≤n := by omega
  have zi : (2:ℤ)*j≤n := by exact_mod_cast twoj
  have second : n*(j-1)≤j*(n-2) := by
    zify [show 1≤j by omega,show 2≤n by omega]
    nlinarith only [zi]
  have third : n*(j-2)≤j*(n-4) := by
    zify [show 2≤j by omega,show 4≤n by omega]
    nlinarith only [zi]
  have p1 : n*X*(n*(j-1)) < (3*b^2*(n-3))*(j*(n-2)) :=
    lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right first (Nat.mul_pos (by omega) (by omega)))
      (Nat.mul_le_mul_left _ second)
  have p2 : n*X*(n*(j-1))*(n*(j-2)) <
      (3*b^2*(n-3))*(j*(n-2))*(j*(n-4)) :=
    lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right p1 (Nat.mul_pos (by omega) (by omega)))
      (Nat.mul_le_mul_left _ third)
  have rel : b*j=a*n := by rw [hn,hm]; ring
  apply Nat.lt_of_mul_lt_mul_right (a:=n^2)
  calc _ = n*X*(n*(j-1))*(n*(j-2)) := by dsimp [X]; ring
       _ < _ := p2
       _ = 3*(b*j)^2*((n-2)*(n-3)*(n-4)) := by ring
       _ = 3*(a*n)^2*((n-2)*(n-3)*(n-4)) := by rw [rel]
       _ = _ := by ring

/-- On row class 64 the reduced denominator must contain a power of two
beyond the already excluded fixed slopes. -/
theorem quintic_den_two_class {n j a b m : ℕ}
    (bad : ¬Good n 5 j) (hj : 5<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (r : n%72=64) : 4∣b := by
  by_contra no
  have hd:=row_zero_general (C:=smooth 4 n) (by decide : 0<5) bad hj (by omega)
    (fun p e hp hi h ↦ smooth_power (by omega) hp (by omega) h)
  have rel : b*j=a*n := by rw [hn,hm]; ring
  have db:=denominator_dvd (by omega : 0<n) cop rel hd
  have ed : edgeCost 5=5 := by decide
  have ps : smallPrimes 4={2,3} := by decide
  have e3 := Nat.factorization_eq_zero_of_not_dvd (by omega : ¬3∣n)
  simp [ed,smooth,ps,e3] at db
  have db10 : b∣10 := by
    apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
    intro p e hp d
    by_cases ez:e=0
    · simp [ez]
    have pp : p∣5*2^(n.factorization 2) := (dvd_pow_self p ez).trans (d.trans db)
    have p25 : p=2 ∨ p=5 := by
      rcases hp.dvd_mul.mp pp with h|h
      · exact Or.inr (((Nat.dvd_prime (by decide : Nat.Prime 5)).mp h).resolve_left hp.ne_one)
      · exact Or.inl (((Nat.dvd_prime (by decide : Nat.Prime 2)).mp (hp.dvd_of_dvd_pow h)).resolve_left hp.ne_one)
    rcases p25 with rfl|rfl
    · have ee:e=1 := by
        by_contra h
        apply no
        exact (pow_dvd_pow 2 (by omega : 2≤e)).trans d
      rw [ee]; decide
    · have ee:e=1 := by
        by_contra h
        have q := (pow_dvd_pow 5 (by omega : 2≤e)).trans (d.trans db)
        change 5*5∣5*2^(n.factorization 2) at q
        have dv := Nat.dvd_of_mul_dvd_mul_left (by decide : 0<5) q
        exact (by decide : ¬5∣2) ((show Nat.Prime 5 by decide).dvd_of_dvd_pow dv)
      rw [ee]; decide
  obtain ⟨u,bu⟩:=db10.trans (by decide : 10∣60)
  have D : n∣60*j := ⟨u*a,by rw [bu,hm,hn]; ring⟩
  exact bad (quintic_of_denominator hj hh D)

theorem quintic_local_scale {n j a b m : ℕ}
    (bad : ¬Good n 5 j) (hj : 5<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (loc : NoRoughNeighbor5 n j) :
    (n%72=9 ∧ n<45*a^2 ∧ (¬2∣j → 2*n<45*a^2) ∧
      (¬3∣j → n<15*a^2 ∧ (¬2∣j → 2*n<15*a^2))) ∨
    (n%72=64 ∧ n<15*a^2) := by
  have mp : 0<m:=by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a:=by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have rr:=quintic_local_row bad hj hh (loc 1 (by decide) (by decide))
  obtain ⟨s2,s3,s4,hG⟩:=quintic_local_safe234 (by omega) rr
  let G:=if n%72=9 then 6 else 24
  let W:=(b-a)*(3*b-4*a)*(j-1)*(j-2)
  let S:=(n-2)*(n-3)*(n-4)
  have Gp:0<G:=by dsimp [G]; split <;> decide
  have Wp:0<W:=Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)) (by omega)
  have div:=three5_dvd (by decide : 2<3) (by decide : 3<4) (by decide) (by omega) s2 s3 s4
    (local_five_part_drop bad hj hh hn hm loc (by decide) (by decide) s2)
    (local_five_part_drop bad hj hh hn hm loc (by decide) (by decide) s3)
    (local_five_part_drop bad hj hh hn hm loc (by decide) (by decide) s4)
  rw [hG] at div
  change S∣G*(5*W) at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*S=(5*G)*W := by rw [Nat.mul_comm k,show 5*G*W=G*(5*W) by ring]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have e:=Nat.eq_zero_of_le_zero h
    rw [e,zero_mul] at hk
    have z := Nat.mul_pos (Nat.mul_pos (by decide :0<5) Gp) Wp
    omega
  have strict := quintic_exact_product_gap hj hh hn hm h2 ap
  have gapp : n*k<15*G*a^2 := by
    apply Nat.lt_of_mul_lt_mul_right (a:=S)
    calc _ = (5*G)*(n*W) := by rw [Nat.mul_assoc,hk]; ring
         _ < (5*G)*(3*a^2*S) := Nat.mul_lt_mul_of_pos_left strict (Nat.mul_pos (by decide) Gp)
         _ = _ := by ring
  have nn : n≤n*k := by simpa using Nat.mul_le_mul_left n kp
  rcases rr with r|r
  · have G6:G=6:=by simp [G,r]
    rw [G6] at gapp hk
    have n9 : n ≡ 9 [MOD 72] := r
    have ss := (((n9.sub_right (by omega : 2≤n) (by decide : 2≤9)).mul
      (n9.sub_right (by omega : 3≤n) (by decide : 3≤9))).mul
      (n9.sub_right (by omega : 4≤n) (by decide : 4≤9)))
    have S6 : S ≡ 66 [MOD 72] := ss.trans (by decide)
    have q:=S6.mul_left k
    change k*S ≡ k*66 [MOD 72] at q
    rw [hk] at q
    change (30*W)%72=(k*66)%72 at q
    have d2W : 2∣W := by
      by_cases even : 2∣j
      · dsimp [W]; exact dvd_mul_of_dvd_right (by omega : 2∣j-2) _
      · dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (by omega : 2∣j-1) _) _
    have k2:2∣k := by omega
    have z2:=Nat.mul_le_mul_left n (Nat.le_of_dvd kp k2)
    have kfour (jodd : ¬2∣j) : 4∣k := by
      have aodd : ¬2∣a := fun h=>jodd (h.trans ⟨m,hm⟩)
      have bodd : ¬2∣b := fun h=>(by omega : ¬2∣n) (h.trans ⟨m,hn⟩)
      have d2 : 2∣b-a:=by omega
      have dJ : 2∣j-1:=by omega
      obtain ⟨x,hx⟩:=d2
      obtain ⟨y,hy⟩:=dJ
      have d4W : 4∣W := by
        dsimp [W]; rw [hx,hy]; exact ⟨x*(3*b-4*a)*y*(j-2),by ring⟩
      omega
    left; refine ⟨r,by omega,?_,?_⟩
    · intro jodd
      have z:=Nat.mul_le_mul_left n (Nat.le_of_dvd kp (kfour jodd))
      omega
    · intro j3
      have W3 : 3∣W := by
        by_cases h:3∣j-1
        · dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right h _) _
        · have t:3∣j-2 := by omega
          dsimp [W]; exact dvd_mul_of_dvd_right t _
      have k3 : 3∣k := by omega
      have k6 : 6∣k := by omega
      have z6:=Nat.mul_le_mul_left n (Nat.le_of_dvd kp k6)
      refine ⟨by omega,?_⟩
      intro jodd
      have z4:=kfour jodd
      have k12 : 12∣k := by omega
      have z12:=Nat.mul_le_mul_left n (Nat.le_of_dvd kp k12)
      omega
  · have G24:G=24:=by simp [G,r]
    rw [G24] at gapp hk
    have sharper (db4 : 4∣b) : n<15*a^2 := by
      have P4 : 4∣3*b-4*a := by omega
      have J2 : 2∣(j-1)*(j-2) := by
        by_cases even : 2∣j
        · exact dvd_mul_of_dvd_right (by omega : 2∣j-2) _
        · exact dvd_mul_of_dvd_left (by omega : 2∣j-1) _
      obtain ⟨x,hx⟩:=P4
      obtain ⟨y,hy⟩:=J2
      have W8 : 8∣W := by
        dsimp [W]
        rw [show (b-a)*(3*b-4*a)*(j-1)*(j-2)=(b-a)*(3*b-4*a)*((j-1)*(j-2)) by ring,hx,hy]
        exact ⟨(b-a)*x*y,by ring⟩
      have big : 64∣k*S := by rw [hk]; norm_num; omega
      have n8 : 8∣n := by omega
      obtain ⟨h,nh⟩:=n8
      have hp : 0<h := by omega
      let U:=(4*h-1)*(8*h-3)*(2*h-1)
      have e1 : n-2=2*(4*h-1) := by omega
      have e2 : n-3=8*h-3 := by omega
      have e3 : n-4=4*(2*h-1) := by omega
      have eS : S=8*U := by dsimp [S,U]; rw [e1,e2,e3]; ring
      have oddU : ¬2∣U := by
        dsimp [U]; intro d
        rcases Nat.prime_two.dvd_mul.mp d with d|d
        · rcases Nat.prime_two.dvd_mul.mp d with d|d <;> omega
        · omega
      have U8 : (8:ℕ).Coprime U := by
        simpa using (Nat.prime_two.coprime_iff_not_dvd.mpr oddU).pow_left 3
      rw [eS,show k*(8*U)=(k*U)*8 by ring] at big
      have du : 8∣k*U := Nat.dvd_of_mul_dvd_mul_right (by decide : 0<8) big
      have k8 : 8∣k := by apply U8.dvd_of_dvd_mul_left; rwa [Nat.mul_comm U k]
      have W3 : 3∣W := by
        by_cases j0 : 3∣j
        · have m3 : ¬3∣m := fun h=>(by omega : ¬3∣n) (h.trans ⟨b,by rw [hn]; ring⟩)
          have a3 : 3∣a := by
            rw [hm] at j0
            exact ((show Nat.Prime 3 by decide).dvd_mul.mp j0).resolve_right m3
          have e : 3∣3*b-4*a := by omega
          dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right e _) _) _
        · by_cases j1 : 3∣j-1
          · dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right j1 _) _
          · have j2 : 3∣j-2 := by omega
            dsimp [W]; exact dvd_mul_of_dvd_right j2 _
      have n64 : n ≡ 64 [MOD 72] := r
      have ss:=(((n64.sub_right (by omega : 2≤n) (by decide : 2≤64)).mul
        (n64.sub_right (by omega : 3≤n) (by decide : 3≤64))).mul
        (n64.sub_right (by omega : 4≤n) (by decide : 4≤64)))
      have S48 : S ≡ 48 [MOD 72] := ss.trans (by decide)
      have q:=S48.mul_left k
      change k*S ≡ k*48 [MOD 72] at q
      rw [hk] at q
      change (120*W)%72=(k*48)%72 at q
      have k3:3∣k:=by omega
      have k24:24∣k:=by omega
      have z:=Nat.mul_le_mul_left n (Nat.le_of_dvd kp k24)
      omega
    exact Or.inr ⟨r,sharper (quintic_den_two_class bad hj hh hn hm cop r)⟩

/-- Express the exact quadratic height directly in the original coordinates. -/
theorem quintic_local_quadratic_height {n j : ℕ} (bad : ¬Good n 5 j) (hj : 5<j)
    (hh : j≤n/2) (loc : NoRoughNeighbor5 n j) :
    n<45*(j/n.gcd j)^2 := by
  let m:=n.gcd j
  let a:=j/m
  let b:=n/m
  have mp : 0<m:=Nat.gcd_pos_of_pos_left _ (by omega)
  have hn : n=b*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_left n j)).symm
  have hm : j=a*m:=(Nat.div_mul_cancel (Nat.gcd_dvd_right n j)).symm
  have cop : a.Coprime b:=(Nat.coprime_div_gcd_div_gcd mp).symm
  rcases quintic_local_scale bad hj hh hn hm cop loc with ⟨_,h,_⟩|⟨_,h⟩
  · exact h
  · change n<45*a^2; omega

theorem quintic_local_quadratic_sufficient {n j : ℕ} (hj : 5<j) (hh : j≤n/2)
    (loc : NoRoughNeighbor5 n j) (large : 45*(j/n.gcd j)^2≤n) : Good n 5 j := by
  by_contra bad
  exact (not_lt_of_ge large) (quintic_local_quadratic_height bad hj hh loc)

#print axioms quintic_local_scale
#print axioms quintic_local_quadratic_height
#print axioms quintic_local_quadratic_sufficient

end Windmill699
