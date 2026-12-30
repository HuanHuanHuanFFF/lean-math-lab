import CubicFarey

namespace Windmill699

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem cubic_finite_table : checkRange 101 7 cubicTable=true := by decide +kernel

theorem cubic_bad_four {n j : ℕ} (bad : ¬Good n 3 j) (hj : 3<j) (hh : j≤n/2) : 4∣n := by
  by_contra h4
  exact bad (cubic_tame_exclude hj hh h4 cubic_finite_table)

theorem cubic_bad_large {n j : ℕ} (bad : ¬Good n 3 j) (hj : 3<j) (hh : j≤n/2) : 100<n := by
  by_contra! h; exact bad (cubic_small_range h hj hh cubic_finite_table)

theorem cubic_endpoint_heights {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    n≤1+21*a^3 ∧ n≤1+6*(b-2*a)^3 := by
  have h4 := cubic_bad_four bad hj hh
  obtain ⟨_,hc,he⟩ := cubic_noncentral bad hj hh h4
  obtain ⟨hA,hD,_⟩ := cubic_gcd_save bad hj hh h4 hn hm (by have := cubic_bad_large bad hj hh; omega)
  have hd : n-2*j=(b-2*a)*m := by rw [hn,hm,Nat.sub_mul,Nat.mul_assoc]
  constructor
  · calc n ≤ _ := he
         _ = 1+(3*a^2)*m^2 := by rw [hm]; ring
         _ ≤ 1+(3*a^2)*(7*a) := Nat.add_le_add_left (Nat.mul_le_mul_left _ hA) _
         _ = _ := by ring
  · calc n ≤ _ := hc
         _ = 1+(3*(b-2*a)^2)*m^2 := by rw [hd]; ring
         _ ≤ 1+(3*(b-2*a)^2)*(2*(b-2*a)) := Nat.add_le_add_left (Nat.mul_le_mul_left _ hD) _
         _ = _ := by ring

theorem cubic_scale_offset {r s n j a b m : ℕ} (hn : n=b*m) (hm : j=a*m) :
    lineOffset r s n j=m*absDiff (s*a) (r*b) := by
  unfold lineOffset absDiff
  rw [hn,hm,←Nat.mul_assoc,←Nat.mul_assoc,←Nat.sub_mul,←Nat.sub_mul,←Nat.add_mul]
  ring

/-- A height bound in the *primitive* distance from any reduced rational
comparison direction; m need not be bounded or supplied in advance. -/
theorem cubic_farey_separation {n j a b m r s : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m)
    (hrs : r≤s) (hcop : r.Coprime s) (hs : 2≤s) :
    n≤max (2+162*s^3) (15625*(absDiff (s*a) (r*b))^6) := by
  let q:=absDiff (s*a) (r*b)
  have hO : lineOffset r s n j=m*q := cubic_scale_offset hn hm
  have hC : edgeCost 3*smallLCM (3-1)=6 := by decide
  have hL : (smallPrimes (3-1)).card=1 := by decide
  by_cases small : m*q≤s
  · apply le_trans _ (le_max_left _ _)
    have h := affine_height (by decide : 2≤3) hj hh bad hrs hcop hs
    rw [hC,hO] at h
    calc n ≤ _ := h
         _ ≤ 2+6*(3*s)^3 := Nat.add_le_add_left (Nat.mul_le_mul_left 6 (Nat.pow_le_pow_left (by omega) _)) _
         _ = _ := by ring
  · apply le_trans _ (le_max_right _ _)
    have hz : s<lineOffset r s n j := by omega
    have h := affine_height_offset (by decide : 2≤3) hj hh bad hrs (by simpa only [hL,Nat.mul_one] using hz)
    dsimp only at h
    rw [hL,hC,hO,Nat.mul_one] at h
    have low : 1≤(m*q)^2 := pow_pos (by omega : 0<m*q) 2
    have nbound : n≤25*(m*q)^2 := by
      calc n ≤ _ := h
           _ ≤ (m*q)^2+6*(2*(m*q))^2 := Nat.add_le_add low (Nat.mul_le_mul_left 6 (Nat.pow_le_pow_left (by omega) _))
           _ = _ := by ring
    have pm : 0<m := by by_contra! hm0; obtain rfl := Nat.eq_zero_of_le_zero hm0; simp_all
    have B : b≤25*m*q^2 := by
      apply Nat.le_of_mul_le_mul_right (c:=m) _ pm
      calc b*m = n := hn.symm
           _ ≤ _ := nbound
           _ = _ := by ring
    have M := (cubic_gcd_save bad hj hh (cubic_bad_four bad hj hh) hn hm (by have := cubic_bad_large bad hj hh; omega)).2.2
    have M' : m≤25*q^2 := by
      apply Nat.le_of_mul_le_mul_right (c:=m) _ pm
      calc m*m = m^2 := by ring
           _ ≤ _ := M
           _ ≤ 25*m*q^2 := B
           _ = _ := by ring
    calc n ≤ _ := nbound
         _ ≤ 25*((25*q^2)*q)^2 := Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ M') _)
         _ = _ := by ring

/-- Entire centered reciprocal family; this is not a preselected finite
list of (n,j) or of ratios. -/
theorem cubic_of_central_gap_dvd {n j : ℕ} (hj : 3<j) (hh : j≤n/2)
    (hd : (n-2*j)∣n) : Good n 3 j := by
  by_contra bad
  have pos := (cubic_noncentral bad hj hh (cubic_bad_four bad hj hh)).1
  let m:=n.gcd j
  have hm : 0<m := Nat.gcd_pos_of_pos_left _ (by omega : 0<n)
  let a:=j/m; let b:=n/m
  have Hn : n=b*m := (Nat.div_mul_cancel (Nat.gcd_dvd_left _ _)).symm
  have Hj : j=a*m := (Nat.div_mul_cancel (Nat.gcd_dvd_right _ _)).symm
  have cp : b.Coprime a := Nat.coprime_div_gcd_div_gcd hm
  have hsub : n-2*j=(b-2*a)*m := by rw [Hn,Hj,Nat.sub_mul,Nat.mul_assoc]
  have hdb : b-2*a∣b := by rw [hsub,Hn] at hd; exact Nat.dvd_of_mul_dvd_mul_right hm hd
  have hD : b-2*a∣2*a := by
    have h2 : 2*a≤b := by
      apply Nat.le_of_mul_le_mul_right (c:=m) _ hm; rw [Nat.mul_assoc,←Hj,←Hn]; omega
    have hex : b-(b-2*a)=2*a := by omega
    have hx : b-2*a∣b-(b-2*a) := Nat.dvd_sub hdb (dvd_refl _)
    exact (show b-2*a∣2*a from (by simpa only [hex] using hx))
  have d2 : b-2*a∣2 := (cp.of_dvd_left hdb).dvd_of_dvd_mul_right hD
  have bound := (cubic_endpoint_heights bad hj hh Hn Hj).2
  have s : b-2*a≤2 := Nat.le_of_dvd (by decide) d2
  have z := (Nat.pow_le_pow_left s 3)
  exact bad (cubic_small_range (by omega) hj hh cubic_finite_table)

#print axioms cubic_endpoint_heights
#print axioms cubic_farey_separation
#print axioms cubic_of_central_gap_dvd
end Windmill699
