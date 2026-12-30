import SixSafe

namespace Windmill699

/-- Convert a product of three shifted rows into a bound on the reduced
denominator b, by cancelling the same three positive column factors. -/
theorem six_height_algebra {n j a b t u v : ℕ} (ha : 0<a) (hb : 5*a≤b)
    (hr : b*j=a*n) (hj : 6<j) (ht : t≤5) (hu : u≤5) (hv : v≤5)
    (hd : (n-t)*(n-u)*(n-v)≤120*(a*((b-a)*(4*b-5*a)*(j-1)*(j-2)*(j-3)))) :
    b≤480*a^4 := by
  have hraw (w r : ℕ) (hw : w≤5) (hr1 : 1≤r) : b*(j-r)≤a*(n-w) := by
    have hw' : a*w≤b*r := (Nat.mul_le_mul_left a hw).trans
      ((by simpa [Nat.mul_comm a 5] using hb : a*5≤b).trans (Nat.le_mul_of_pos_right b hr1))
    rw [Nat.mul_sub,Nat.mul_sub,hr]
    exact Nat.sub_le_sub_left hw' _
  let J:=(j-1)*(j-2)*(j-3)
  have hJ : 0<J := Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have hbpos : 0<b := by omega
  have hbase := Nat.mul_le_mul (Nat.mul_le_mul (hraw t 1 ht (by decide))
       (hraw u 2 hu (by decide))) (hraw v 3 hv (by decide))
  have hd2 := Nat.mul_le_mul (Nat.sub_le b a) (Nat.sub_le (4*b) (5*a))
  have hfinal : b*(b^2*J) ≤ (480*a^4)*(b^2*J) := by
    calc
      _ = (b*(j-1))*(b*(j-2))*(b*(j-3)) := by simp only [J]; ring
      _ ≤ (a*(n-t))*(a*(n-u))*(a*(n-v)) := hbase
      _ = a^3*((n-t)*(n-u)*(n-v)) := by ring
      _ ≤ a^3*(120*(a*((b-a)*(4*b-5*a)*(j-1)*(j-2)*(j-3)))) := Nat.mul_le_mul_left _ hd
      _ = (b-a)*(4*b-5*a)*(120*a^4*J) := by simp only [J]; ring
      _ ≤ (b*(4*b))*(120*a^4*J) := Nat.mul_le_mul_right _ hd2
      _ = _ := by ring
  exact Nat.le_of_mul_le_mul_right hfinal (Nat.mul_pos (pow_pos hbpos _) hJ)

theorem six_bad_den {n j a b m : ℕ} (hbad : ¬Good n 6 j) (hj : 6<j) (hjn : j≤n)
    (ha : 0<a) (hc : a.Coprime b) (hn : n=b*m) (hm : j=a*m)
    (htab : checkRange 1800 11 coverSix=true) : b≤480*a^4 := by
  have hrel : b*j=a*n := by rw [hn,hm]; ring
  have hC : edgeCost 6 * smallLCM 5=60 := by decide
  have ha4 : a≤a^4 := by
    simpa using Nat.pow_le_pow_right ha (by decide : 1≤4)
  by_cases hb : 5*a≤b
  swap
  · omega
  rcases six_cover_sound (by omega : 5≤n) htab with hsafe|⟨t,u,v,h0,h1,h2,h5,hT,hU,hV,hcost⟩
  · have hh := row_zero_general (C:=smallLCM 5) (by decide : 0<6) hbad hj hjn
      (fun _ _ hp hpi hd ↦ tame_power (six_safe_tame hsafe) hp (by omega) hd)
    have hden : b∣60 := by simpa [hC] using denominator_dvd (by omega) hc hrel hh
    have hh' := Nat.le_of_dvd (by decide : 0<60) hden
    omega
  · let W:=a*((b-a)*(4*b-5*a)*(j-1)*(j-2)*(j-3))
    have set (w : ℕ) (hw : 0<w) (h5' : w≤5) (hs : SixSafe (n-w)) : n-w∣60*W := by
      simpa [W,Nat.mul_assoc] using six_row_common hbad hj hjn hw h5' hn hm (six_safe_tame hs)
    have hd := three6_dvd (W:=W) h1 h2 h5 (by omega) hT hU hV (set t h0 (by omega) hT)
      (set u (by omega) (by omega) hU) (set v (by omega) h5 hV)
    have hW : 0<W := by
      have hb' : a<b := by omega
      have h4 : 5*a<4*b := by omega
      exact Nat.mul_pos ha (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos
        (Nat.sub_pos_of_lt hb') (Nat.sub_pos_of_lt h4)) (by omega)) (by omega)) (by omega))
    have hg (w : ℕ) : 0<(n-w).gcd 60 := Nat.gcd_pos_of_pos_right _ (by decide)
    have hle := (Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (hg t) (hg u)) (hg v)) hW) hd).trans
      (Nat.mul_le_mul_right W hcost)
    exact six_height_algebra ha hb hrel hj (by omega) (by omega) h5 hle

theorem six_smooth_marker {b n : ℕ} (hb : 0<b) (hb480 : b≤480) (hs : b∣smooth 5 n) :
    b∣30^9 := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases he : e=0
  · simp [he]
  have hpb := (dvd_pow_self p he).trans hd
  have hsm := hpb.trans hs
  have hv : smallPrimes 5={2,3,5} := by decide
  simp [smooth,hv] at hsm
  have hp30 : p∣30 := by
    rcases hp.dvd_mul.mp hsm with h|h
    · have d := hp.dvd_of_dvd_pow h; exact d.trans (by decide)
    · rcases hp.dvd_mul.mp h with h|h
      · have d := hp.dvd_of_dvd_pow h; exact d.trans (by decide)
      · have d := hp.dvd_of_dvd_pow h; exact d.trans (by decide)
  have he9 : e≤9 := by
    by_contra! hh
    have hlow : 512≤p^e := (Nat.pow_le_pow_left hp.two_le 9).trans
      (Nat.pow_le_pow_right hp.pos hh.le)
    have hle := Nat.le_of_dvd hb hd
    omega
  exact (pow_dvd_pow p he9).trans (pow_dvd_pow_of_dvd hp30 9)

theorem reciprocal_six_core
    (hfixed : ∀ b j, 2≤b → b≤480 → b∣30^9 → 6<j → Good (b*j) 6 j)
    (htab : checkRange 1800 11 coverSix=true)
    {n j : ℕ} (hj : 6<j) (hhalf : j≤n/2) (hd : j∣n) : Good n 6 j := by
  obtain ⟨b,hb'⟩ := hd
  have hn : n=b*j := by simpa [Nat.mul_comm j b] using hb'
  have hb : 2≤b := by
    by_contra! hh; interval_cases b <;> simp_all <;> omega
  by_contra hbad
  have bound := six_bad_den (a:=1) hbad hj (by omega) (by decide) (Nat.coprime_one_left b)
    hn (show j=1*j by simp) htab
  norm_num at bound
  have zer := row_zero_general (C:=smooth 5 n) (by decide : 0<6) hbad hj (by omega)
    (fun _ _ hp hpi hd' ↦ smooth_power (by omega) hp (by omega) hd')
  have den := denominator_dvd (show 0<n by omega) (Nat.coprime_one_left b)
    (show b*j=1*n by simp [hn]) zer
  have he : edgeCost 6=1 := by decide
  have H : b∣smooth 5 n := by simpa [he] using den
  exact hbad (hn ▸ hfixed b j hb bound (six_smooth_marker (by omega) bound H) hj)

end Windmill699
