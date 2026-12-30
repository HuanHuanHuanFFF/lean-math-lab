import EightGap

namespace Windmill699

/-- If an integer ratio lies strictly below its integral leading coefficient,
its distance from that endpoint is at least one. -/
theorem quotient_gap {S N V G c : ℕ} (_hS : 0<S) (hG : 0<G) (hSN : S≤N)
    (hdiv : S∣G*V) (hzero : V<c*S) : G*V+N≤G*(c*N) := by
  obtain ⟨q,hq⟩ := hdiv
  have hqv : S*q<S*(G*c) := by
    calc S*q = G*V := hq.symm
    _ < G*(c*S) := Nat.mul_lt_mul_of_pos_left hzero hG
    _ = _ := by ring
  have hq' := Nat.lt_of_mul_lt_mul_left hqv
  calc
    _ = S*q+N := by rw [hq]
    _ ≤ N*q+N := Nat.add_le_add_right (Nat.mul_le_mul_right _ hSN) _
    _ = N*(q+1) := by ring
    _ ≤ N*(G*c) := Nat.mul_le_mul_left _ hq'
    _ = _ := by ring

/-- Arithmetic consequences of the two four-row divisibilities, without
enumerating either coordinate. -/
theorem eight_minimum_bound {b j t u v z G : ℕ} (hb : 2≤b) (hj : 8<j)
    (ht : t≤7) (hu : u≤7) (hv : v≤7) (hz : z≤7) (hg : 0<G)
    (h₁ : row4 (b*j) t u v z ∣ G*(A8 b*B8 j))
    (h₂ : row4 (b*j) t u v z ∣ G*(B8 j*C8 j)) : b≤2215*G := by
  have hjn := Nat.le_mul_of_pos_left j (by omega : 0<b)
  have hS : 0<row4 (b*j) t u v z :=
    Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)) (by omega)
  have hSN : row4 (b*j) t u v z≤b^4*j^4 := by
    calc
      _ ≤ (b*j)*(b*j)*(b*j)*(b*j) := Nat.mul_le_mul (Nat.mul_le_mul
        (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _)) (Nat.sub_le _ _)) (Nat.sub_le _ _)
      _ = _ := by ring
  have q := quotient_gap hS hg hSN h₁ (product8_strict hb hj ht hu hv hz)
  have rl := q.trans (Nat.mul_le_mul_left G (product8_loss hb hj.le))
  rw [Nat.mul_add] at rl
  have a := Nat.le_of_add_le_add_left rl
  have HH : (b*j)*(b^3*j^3)≤(G*(715*j+1500*b))*(b^3*j^3) := by
    calc
      _ = b^4*j^4 := by ring
      _ ≤ _ := a
      _ = _ := by ring
  have hprod := Nat.le_of_mul_le_mul_right HH
    (Nat.mul_pos (pow_pos (by omega : 0<b) _) (pow_pos (by omega : 0<j) _))
  by_cases hbj : b≤j
  · have hq : b*j≤(2215*G)*j := by
      calc _ ≤ _ := hprod
           _ ≤ G*(715*j+1500*j) := Nat.mul_le_mul_left _ (by omega)
           _ = _ := by ring
    exact Nat.le_of_mul_le_mul_right hq (by omega)
  have hjb : j≤b := by omega
  have hjG : j≤2215*G := by
    have hq : j*b≤(2215*G)*b := by
      calc _ = b*j := Nat.mul_comm _ _
           _ ≤ _ := hprod
           _ ≤ G*(715*b+1500*b) := Nat.mul_le_mul_left _ (by omega)
           _ = _ := by ring
    exact Nat.le_of_mul_le_mul_right hq (by omega)
  have hb7 : 7≤b := by omega
  have raw (w r : ℕ) (hw : w≤7) (hr : 1≤r) : b*(j-r)≤b*j-w := by
    rw [Nat.mul_sub]
    exact Nat.sub_le_sub_left (hw.trans (hb7.trans (Nat.le_mul_of_pos_right _ hr))) _
  have hbS : b^4*(B8 j)≤row4 (b*j) t u v z := by
    calc
      _ = (b*(j-1))*(b*(j-2))*(b*(j-3))*(b*(j-4)) := by unfold B8; ring
      _ ≤ _ := Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul (raw t 1 ht (by decide))
        (raw u 2 hu (by decide))) (raw v 3 hv (by decide))) (raw z 4 hz (by decide))
  have hl := hbS.trans (Nat.le_of_dvd (Nat.mul_pos hg (Nat.mul_pos (B8_pos hj) (C8_pos hj))) h₂)
  have hX : b^4≤G*C8 j := Nat.le_of_mul_le_mul_right
    (show b^4*B8 j≤(G*C8 j)*B8 j by simpa [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm] using hl)
    (B8_pos hj)
  have hC : C8 j≤j^3 := by
    calc _ ≤ j*j*j := Nat.mul_le_mul (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _)) (Nat.sub_le _ _)
         _ = _ := by ring
  have hend : b^4 ≤ (2215*G)^4 := by
    calc _ ≤ _ := hX
         _ ≤ G*j^3 := Nat.mul_le_mul_left _ hC
         _ ≤ (2215*G)*(2215*G)^3 :=
            Nat.mul_le_mul (by omega) (Nat.pow_le_pow_left hjG 3)
         _ = _ := by ring
  by_contra! h
  exact (Nat.not_lt_of_ge hend) (Nat.pow_lt_pow_left h (by decide : 4≠0))

/-- Full row-to-denominator reduction with a finite residue predicate as its
only unbounded interface. The separate certificate discharges this argument. -/
theorem reciprocal_eight_den {n j b : ℕ} (hj : 8<j) (hjn : j≤n) (hb : 2≤b)
    (hn : n=b*j) (hbad : ¬Good n 8 j) (htab : checkRange 88200 17 coverEight=true) :
    b≤11163600 := by
  rcases eight_cover_sound (by omega : 7≤n) htab with hs|⟨t,u,v,z,h0,h1,h2,h3,h7,hT,hU,hV,hZ,hG⟩
  · have h := zero_row hbad hjn (eight_small hs)
    have d := denominator_dvd (show 0<n by omega) (Nat.coprime_one_left b)
      (show b*j=1*n by simp [hn]) h
    have hh := Nat.le_of_dvd (by decide : 0<420) d
    omega
  · have T := eight_row_common hbad hj hjn h0 (by omega) hn hT
    have U := eight_row_common hbad hj hjn (by omega) (by omega) hn hU
    have V := eight_row_common hbad hj hjn (by omega) (by omega) hn hV
    have Z := eight_row_common hbad hj hjn (by omega) h7 hn hZ
    have h₁ := four8_dvd h1 h2 h3 h7 (by omega) hT hU hV hZ T.1 U.1 V.1 Z.1
    have h₂ := four8_dvd h1 h2 h3 h7 (by omega) hT hU hV hZ T.2 U.2 V.2 Z.2
    have gp (w : ℕ) : 0<(n-w).gcd 420 := Nat.gcd_pos_of_pos_right _ (by decide)
    have hGpos : 0<smooth4 n t u v z := Nat.mul_pos (Nat.mul_pos
          (Nat.mul_pos (gp _) (gp _)) (gp _)) (gp _)
    have hh := eight_minimum_bound (t:=t) (u:=u) (v:=v) (z:=z) hb hj (by omega) (by omega) (by omega) h7 hGpos
      (by simpa only [←hn] using h₁) (by simpa only [←hn] using h₂)
    omega

end Windmill699
