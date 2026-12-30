import FourHeight

namespace Windmill699

theorem sq_coprime_part {n a t : ℕ} (ha : a∣n) (ht : 0<t) (ht3 : t≤3)
    (hn : t≤n) (hs : FourSafe (n-t)) : (part4 (n-t)).Coprime a := by
  by_contra h
  obtain ⟨p,hp,h1,h2⟩:=Nat.Prime.not_coprime_iff_dvd.mp h
  have d4 : part4 (n-t)∣n-t := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have dt:=Nat.dvd_sub (h2.trans ha) (h1.trans d4)
  rw [show n-(n-t)=t by omega] at dt
  have low:=Nat.le_of_dvd ht dt
  have p6 : p∣6 := by
    have two:=hp.two_le
    have he : p=2 ∨ p=3:=by omega
    rcases he with rfl|rfl <;> decide
  exact hp.ne_one (Nat.dvd_one.mp ((part4_spec hs).2 ▸ Nat.dvd_gcd h1 p6))

theorem sq_remove_a {n a t W : ℕ} (ha : a∣n) (ht : 0<t) (ht3 : t≤3)
    (hn : t≤n) (hs : FourSafe (n-t)) (h : n-t∣6*(a*W)) : n-t∣6*W := by
  have d4 : part4 (n-t)∣n-t := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have dw:=(sq_coprime_part ha ht ht3 hn hs).dvd_of_dvd_mul_left ((part4_spec hs).2.dvd_of_dvd_mul_left (d4.trans h))
  conv_lhs => rw [←(part4_spec hs).1]
  exact Nat.mul_dvd_mul (Nat.gcd_dvd_right _ _) dw

theorem square_first_clean {n j : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (d : j∣n^2) : ¬(n-1).Coprime 6 := by
  intro clean
  have hs : FourSafe (n-1) := by
    rw [FourSafe,clean]
    exact (clean.pow_right 2 : (n-1).Coprime (6^2))
  have h := affine_row_dvd (a:=0) (b:=1) bad hj (by omega) (by decide : 1<4) (four_tame hs)
  have f : formsProd 0 1 n j 1=j*(j-1) := by simp [formsProd,Finset.prod_range_succ,form,absDiff]
  have C : edgeCost 4*smallLCM (4-1)=6 := by decide
  rw [C,f] at h
  have nn : (n-1).Coprime n := by
    have e : (n-1).Coprime ((n-1)+1) := by simp
    rwa [Nat.sub_add_cancel (by omega : 1≤n)] at e
  have cj : (n-1).Coprime j := (nn.pow_right 2).of_dvd_right d
  have z:=Nat.le_of_dvd (by omega : 0<j-1) (cj.dvd_of_dvd_mul_left (clean.dvd_of_dvd_mul_left h))
  omega

theorem square_first_pair {n j a b m : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (ha : a∣n) (haM : a≤m)
    (s1 : FourSafe (n-1)) (s2 : FourSafe (n-2)) (g6 : (n-1).gcd 6*(n-2).gcd 6≤6) : False := by
  have hbig : 100<n := by by_contra! q; exact bad (quart_small_range q hj hh)
  have mp : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp; rw [Nat.mul_assoc,←hm,←hn]; omega
  have d1 := sq_remove_a ha (by decide : 0<1) (by decide) (by omega) s1
    (quart_common bad hj (by omega) (by decide : 0<1) (by decide) hn hm s1)
  have d2 := sq_remove_a ha (by decide : 0<2) (by decide) (by omega) s2
    (quart_common bad hj (by omega) (by decide : 0<2) (by decide) hn hm s2)
  simp only [quartCost,show 1≤2 by decide,show 2≤2 by decide,if_true,Nat.mul_one] at d1 d2
  have div:=two4_dvd (by decide : 0<1) (by decide : 1<2) (by decide) (by omega) s1 s2 d1 d2
  have p6 (k : ℕ) : 0<k.gcd 6 := Nat.gcd_pos_of_pos_right _ (by decide)
  have z:=Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (p6 _) (p6 _)) (Nat.mul_pos (by omega : 0<b-a)
    (by omega : 0<j-1))) div
  have small : (n-1)*(n-2)≤6*b*j := by
    calc _ ≤ _ := z
         _ ≤ 6*(b*j) := Nat.mul_le_mul g6 (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _))
         _ = _ := by ring
  have h7 : 6*n^2≤7*((n-1)*(n-2)) := by
    have e : n=n-21+21 := by omega
    rw [show n-1=n-21+20 by omega,show n-2=n-21+19 by omega]; conv_lhs => rw [e]
    nlinarith only [Nat.zero_le (n-21),Nat.zero_le ((n-21)^2)]
  have pe : 0<6*n := Nat.mul_pos (by decide) (by omega)
  have hcut : n≤7*a := by
    apply Nat.le_of_mul_le_mul_right (c:=6*n) _ pe
    calc _ = 6*n^2 := by ring
         _ ≤ _ := h7
         _ ≤ _ := Nat.mul_le_mul_left 7 small
         _ = _ := by rw [hn,hm]; ring
  have hsmall : 2*a≤7 := by
    apply Nat.le_of_mul_le_mul_right (c:=a) _ ap
    calc _ ≤ b*m := Nat.mul_le_mul h2 haM
         _ = n := hn.symm
         _ ≤ _ := hcut
  omega

/-- Selection among the 36 exact classes after the zero row.
The last two classes always have the two indicated safe positive rows. -/
def sqResidue (r : ℕ) := let y:=r+36
  decide (FourSafe y ∨ (FourSafe (y-1) ∧ FourSafe (y-2) ∧ (y-1).gcd 6*(y-2).gcd 6≤6) ∨
    (y-1).Coprime 6 ∨ ((r=9 ∨ r=28) ∧ FourSafe (y-2) ∧ FourSafe (y-3) ∧
      (y-2).gcd 6*(y-3).gcd 6=(if r=9 then 6 else 2)))

theorem sq_residual_rows {n j a b m : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (d : j∣n^2) (ha : a∣n) (haM : a≤m) :
    (n%36=9 ∨ n%36=28) ∧ FourSafe (n-2) ∧ FourSafe (n-3) ∧
    (n-2).gcd 6*(n-3).gcd 6=(if n%36=9 then 6 else 2) := by
  let y:=n%36+36
  have hmod : n ≡ y [MOD 36] := by simp [y,Nat.ModEq]
  have trans (t : ℕ) (ht : t≤3) := hmod.sub_right (by omega : t≤n) (by dsimp [y]; omega : t≤y)
  have T:=trans 1 (by decide); have U:=trans 2 (by decide); have V:=trans 3 (by decide)
  have K:=T.of_dvd (by decide : 6∣36)
  have L:=U.of_dvd (by decide : 6∣36)
  have M:=V.of_dvd (by decide : 6∣36)
  have tab : checkRange 36 6 sqResidue=true := by decide +kernel
  have all:=of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<36)))
  change FourSafe y ∨ _ at all
  rcases all with h|⟨s1,s2,g⟩|h|⟨rr,s2,s3,g⟩
  · exact False.elim (quart_zero_bad bad hj hh ((four_congr hmod).mpr h))
  · rw [←K.gcd_eq,←L.gcd_eq] at g
    exact False.elim (square_first_pair bad hj hh hn hm ha haM ((four_congr T).mpr s1) ((four_congr U).mpr s2) g)
  · exact False.elim (square_first_clean bad hj hh d (K.gcd_eq.trans h))
  · exact ⟨rr,(four_congr U).mpr s2,(four_congr V).mpr s3,by rwa [L.gcd_eq,M.gcd_eq]⟩

end Windmill699
