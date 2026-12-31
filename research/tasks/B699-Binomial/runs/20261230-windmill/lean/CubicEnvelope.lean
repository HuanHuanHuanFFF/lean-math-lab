import CubicTransverse

namespace Windmill699

/-- At any bad cubic row the integral quotient of the cubic product by the two
consecutive shifted rows is even. No primality decisions are required. -/
theorem cubic_half_product {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    (n-1)*(n-2) ∣ 3*a*((b-a)*(b-2*a)) := by
  have h4 := cubic_bad_four bad hj hh
  have hn0 := cubic_bad_large bad hj hh
  have hm0 : 0<m := by by_contra! H; obtain rfl := Nat.eq_zero_of_le_zero H; simp_all
  have hh' : 2*a ≤ b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hm0
    rw [Nat.mul_assoc,←hm,←hn]; omega
  obtain ⟨k,hk⟩ := cubic_farey_product bad hj hh h4 hn hm
  have hs : (n-1)*(n-2)%4=2 := by
    rw [Nat.mul_mod]; have h₁ : (n-1)%4=3 := by omega
    have h₂ : (n-2)%4=2 := by omega
    simp [h₁,h₂]
  have hp : (6*a*((b-a)*(b-2*a)))%4=0 := by
    have H : a%2=0 ∨ (b-a)%2=0 ∨ (b-2*a)%2=0 := by omega
    rcases H with H|H|H
    · obtain ⟨z,hz⟩ := Nat.dvd_of_mod_eq_zero H
      exact Nat.mod_eq_zero_of_dvd ⟨3*z*((b-a)*(b-2*a)),by rw [hz]; ring⟩
    · obtain ⟨z,hz⟩ := Nat.dvd_of_mod_eq_zero H
      exact Nat.mod_eq_zero_of_dvd ⟨3*a*(z*(b-2*a)),by rw [hz]; ring⟩
    · obtain ⟨z,hz⟩ := Nat.dvd_of_mod_eq_zero H
      exact Nat.mod_eq_zero_of_dvd ⟨3*a*((b-a)*z),by rw [hz]; ring⟩
  rw [hk,Nat.mul_mod,hs] at hp
  have eh : k%2=0 := by omega
  obtain ⟨l,hl⟩ := Nat.dvd_of_mod_eq_zero eh
  refine ⟨l,?_⟩
  rw [hl] at hk
  nlinarith only [hk]

/-- An algebraic upper envelope with an exact squared-distance deficit.
Unlike a calculus bound this statement is valid in pure integer arithmetic. -/
theorem cubic_discriminant (a b : ℤ) :
  4*b^6-48*(3*a*(b-a)*(b-2*a))^2 =
   (b^2-3*(b-2*a)^2)^2*(4*b^2-3*(b-2*a)^2) := by ring

theorem cubic_envelope {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    12*((n-1)*(n-2))^2 ≤ b^6 := by
  have cen := (cubic_noncentral bad hj hh (cubic_bad_four bad hj hh)).1
  have hm0 : 0<m := by by_contra! H; obtain rfl := Nat.eq_zero_of_le_zero H; simp_all
  have ha : 0<a := by by_contra! H; obtain rfl := Nat.eq_zero_of_le_zero H; simp_all
  have hh' : 2*a < b := by
    have H : (2*a)*m < b*m := by rw [Nat.mul_assoc,←hm,←hn]; omega
    exact Nat.lt_of_mul_lt_mul_right H
  have pos : 0<3*a*((b-a)*(b-2*a)) := Nat.mul_pos (Nat.mul_pos (by decide) ha) (Nat.mul_pos (by omega) (by omega))
  have hS := Nat.le_of_dvd pos (cubic_half_product bad hj hh hn hm)
  have e : 12*(3*a*((b-a)*(b-2*a)))^2 ≤ b^6 := by
    zify [show a≤b by omega,show 2*a≤b by omega]
    have id := cubic_discriminant (a:ℤ) (b:ℤ)
    have hab : (2:ℤ)*a ≤ b := by exact_mod_cast hh'.le
    have hb : (0:ℤ) ≤ b := by positivity
    have ha' : (0:ℤ) ≤ a := by positivity
    have H : 0 ≤ (4:ℤ)*b^2-3*(b-2*a)^2 := by
      nlinarith only [sq_nonneg (b:ℤ),mul_nonneg ha' (show 0≤(b:ℤ)-a by linarith)]
    nlinarith only [id,mul_nonneg (sq_nonneg ((b:ℤ)^2-3*(b-2*a)^2)) H]
  exact (Nat.mul_le_mul_left 12 (Nat.pow_le_pow_left hS 2)).trans e

/-- A simple strict rational corollary for use without real square roots. -/
theorem cubic_scale_three_tenths {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    10*m^3 < 3*n := by
  have env := cubic_envelope bad hj hh hn hm
  have big := cubic_bad_large bad hj hh
  have S : 29*n^2 < 30*((n-1)*(n-2)) := by
    zify [show 1≤n by omega,show 2≤n by omega] at *
    nlinarith only [mul_pos (show (0:ℤ)<n by omega) (show 0<(n:ℤ)-90 by omega)]
  have SS := Nat.pow_le_pow_left S.le 2
  have sq : (10*n^2)^2 < (3*b^3)^2 := by
    nlinarith only [env,SS,show 0<n^4 by positivity]
  have H : 10*n^2 < 3*b^3 := by
    by_contra! h; exact (not_lt_of_ge (Nat.pow_le_pow_left h 2)) sq
  have M : 10*m^2 < 3*b := by
    by_contra! h
    have h' := Nat.mul_le_mul_left (b^2) h
    rw [hn] at H
    nlinarith only [H,h']
  have mp : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have := Nat.mul_lt_mul_of_pos_right M mp
  rw [hn]; nlinarith only [this]

/-- An original-coordinate sufficient condition; this is not the whole cubic index. -/
theorem cubic_of_large_common_scale {n j : ℕ} (hj : 3<j) (hh : j≤n/2)
    (large : 3*n ≤ 10*(Nat.gcd n j)^3) : Good n 3 j := by
  obtain ⟨b,hb⟩ := Nat.gcd_dvd_left n j
  obtain ⟨a,ha⟩ := Nat.gcd_dvd_right n j
  by_contra bad
  have H := cubic_scale_three_tenths bad hj hh (hb.trans (Nat.mul_comm _ _))
    (ha.trans (Nat.mul_comm _ _))
  omega

#print axioms cubic_of_large_common_scale
#print axioms cubic_scale_three_tenths
#print axioms cubic_half_product
#print axioms cubic_envelope
/-- Gain at the open left endpoint of the homogeneous profile, using
the original half-row range instead of rounding off both shifted rows. -/
theorem cubic_scale_column {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) : m^2 < 3*a := by
  have h4 := cubic_bad_four bad hj hh
  have big := cubic_bad_large bad hj hh
  have cen := (cubic_noncentral bad hj hh h4).1
  have hm0 : 0<m := by by_contra! H; obtain rfl := Nat.eq_zero_of_le_zero H; simp_all
  have ha : 0<a := by by_contra! H; obtain rfl := Nat.eq_zero_of_le_zero H; simp_all
  have h2 : 2*a<b := by
    have H : (2*a)*m < b*m := by rw [Nat.mul_assoc,←hm,←hn]; omega
    exact Nat.lt_of_mul_lt_mul_right H
  have pos : 0<3*a*((b-a)*(b-2*a)) :=
    Nat.mul_pos (Nat.mul_pos (by decide) ha) (Nat.mul_pos (by omega) (by omega))
  have bound := Nat.le_of_dvd pos (cubic_half_product bad hj hh hn hm)
  have e₁ : (b-a)*m=n-j := by rw [Nat.sub_mul,←hn,←hm]
  have e₂ : (b-2*a)*m=n-2*j := by rw [Nat.sub_mul,Nat.mul_assoc,←hn,←hm]
  have ss : (n-j)*(n-2*j)<(n-1)*(n-2) := by
    calc (n-j)*(n-2*j) ≤ (n-1)*(n-2*j) := Nat.mul_le_mul_right _ (by omega)
         _ < (n-1)*(n-2) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  have W : m^2*((n-1)*(n-2)) < (3*a)*((n-1)*(n-2)) := by
    calc _ ≤ m^2*(3*a*((b-a)*(b-2*a))) := Nat.mul_le_mul_left _ bound
         _ = (3*a)*(((b-a)*m)*((b-2*a)*m)) := by ring
         _ = (3*a)*((n-j)*(n-2*j)) := by rw [e₁,e₂]
         _ < _ := Nat.mul_lt_mul_of_pos_left ss (by positivity)
  exact Nat.lt_of_mul_lt_mul_right W

/-- No exceptional pairs anywhere in the half-row with column at most
the square of a common scale, in particular of the gcd. -/
theorem cubic_of_column_le_gcd_sq {n j : ℕ} (hj : 3<j) (hh : j≤n/2)
    (h : j ≤ (Nat.gcd n j)^2) : Good n 3 j := by
  let m := Nat.gcd n j
  obtain ⟨b,hb'⟩ := Nat.gcd_dvd_left n j
  obtain ⟨a,ha'⟩ := Nat.gcd_dvd_right n j
  have hb : n=b*m := hb'.trans (Nat.mul_comm _ _)
  have ha : j=a*m := ha'.trans (Nat.mul_comm _ _)
  have hm : 0<m := by by_contra! h0; obtain H := Nat.eq_zero_of_le_zero h0; simp [H] at ha; omega
  have L : a≤m := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hm
    calc a*m = j := ha.symm
         _ ≤ m^2 := h
         _ = _ := by ring
  by_contra bad
  have B:=cubic_scale_column bad hj hh hb ha
  have m3 : m<3 := by
    by_contra! H
    have t := Nat.mul_le_mul_left m H
    nlinarith only [B,L,t]
  have j4 : j=4 := by
    have h2 := Nat.pow_le_pow_left (show m≤2 by omega) 2
    change j≤m^2 at h; omega
  have bound := (cubic_noncentral bad hj hh (cubic_bad_four bad hj hh)).2.2
  have := cubic_bad_large bad hj hh
  rw [j4] at bound; omega

#print axioms cubic_scale_column
#print axioms cubic_of_column_le_gcd_sq

end Windmill699
