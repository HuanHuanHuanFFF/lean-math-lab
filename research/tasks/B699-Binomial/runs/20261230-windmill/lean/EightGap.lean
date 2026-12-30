import EightRough

namespace Windmill699

def A8 (b : ℕ) := (b-1)*(5*b-6)*(5*b-7)*(6*b-7)
def B8 (j : ℕ) := (j-1)*(j-2)*(j-3)*(j-4)
def C8 (j : ℕ) := (j-5)*(j-6)*(j-7)

theorem eight_row_common {n j b t : ℕ} (hbad : ¬Good n 8 j) (hij : 8<j)
    (hjn : j≤n) (h0 : 0<t) (h7 : t≤7) (hn : n=b*j) (hs : EightSafe (n-t)) :
    n-t∣420*(A8 b*B8 j) ∧ n-t∣420*(B8 j*C8 j) := by
  have base (W : ℕ) (hw : ∀ p e r : ℕ, p.Prime → 8≤p → 0<r → r≤t →
      j ≡ r [MOD p^e] → b*r ≡ t [MOD p^e] → p^e∣W) : n-t∣420*W := by
    have rr := tame_cell_dvd (a:=1) (b:=b) (m:=j) hbad hij hjn h0 (by omega) hn
      (by simp) (eight_tame hs) (W:=W) (by
        intro p e r hp hip hr hrt hy hx
        exact hw p e r hp hip hr hrt hy (by simpa using hx))
    simpa [show edgeCost 8*smallLCM 7=420 by decide] using rr
  have small {p e r : ℕ} (h1 : 0<r) (h4 : r≤4) (hy : j ≡ r [MOD p^e]) :
      p^e∣B8 j := by
    unfold B8
    interval_cases r
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hy.symm.dvd' _) _) _
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _) _
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _
    · exact dvd_mul_of_dvd_right hy.symm.dvd' _
  constructor
  · apply base
    intro p e r hp hip hr hrt hy hx
    by_cases h4 : r≤4
    · exact dvd_mul_of_dvd_right (small hr h4 hy) _
    apply dvd_mul_of_dvd_left _ (B8 j)
    unfold A8
    by_cases ht : r=t
    · subst r
      have cop : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr
        (fun hd ↦ (not_lt_of_ge (Nat.le_of_dvd h0 hd)) (by omega))).pow_left e
      have hbx : b*t ≡ 1*t [MOD p^e] := by simpa using hx
      have hb := hbx.cancel_right_of_coprime cop
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hb.symm.dvd' _) _) _
    have gr : (r=5 ∧ t=6) ∨ (r=5 ∧ t=7) ∨ (r=6 ∧ t=7) := by omega
    rcases gr with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · have q : 5*b ≡ 6 [MOD p^e] := by simpa [Nat.mul_comm b 5] using hx
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q.symm.dvd' _) _) _
    · have q : 5*b ≡ 7 [MOD p^e] := by simpa [Nat.mul_comm b 5] using hx
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q.symm.dvd' _) _
    · have q : 6*b ≡ 7 [MOD p^e] := by simpa [Nat.mul_comm b 6] using hx
      exact dvd_mul_of_dvd_right q.symm.dvd' _
  · apply base
    intro p e r hp hip hr hrt hy hx
    by_cases h4 : r≤4
    · exact dvd_mul_of_dvd_left (small hr h4 hy) _
    apply dvd_mul_of_dvd_right _ (B8 j)
    unfold C8
    have opts : r=5 ∨ r=6 ∨ r=7 := by omega
    rcases opts with rfl|rfl|rfl
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hy.symm.dvd' _) _
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _
    · exact dvd_mul_of_dvd_right hy.symm.dvd' _

theorem A8_pos {b : ℕ} (hb : 2≤b) : 0<A8 b :=
  Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)) (by omega)
theorem B8_pos {j : ℕ} (hj : 8<j) : 0<B8 j :=
  Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)) (by omega)
theorem C8_pos {j : ℕ} (hj : 8<j) : 0<C8 j :=
  Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)

theorem A8_le (b : ℕ) : A8 b≤150*b^4 := by
  calc
    _ ≤ b*(5*b)*(5*b)*(6*b) := Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul
      (Nat.sub_le _ _) (Nat.sub_le _ _)) (Nat.sub_le _ _)) (Nat.sub_le _ _)
    _ = _ := by ring
theorem A8_loss {b : ℕ} (hb : 2≤b) : 150*b^4≤A8 b+715*b^3 := by
  obtain ⟨x,rfl⟩ := Nat.exists_eq_add_of_le hb
  have A : 2+x-1=x+1 := by omega
  have B : 5*(2+x)-6=5*x+4 := by omega
  have C : 5*(2+x)-7=5*x+3 := by omega
  have D : 6*(2+x)-7=6*x+5 := by omega
  simp only [A8,A,B,C,D]
  ring_nf
  omega
theorem B8_loss {j : ℕ} (hj : 8≤j) : j^4≤B8 j+10*j^3 := by
  obtain ⟨x,rfl⟩ := Nat.exists_eq_add_of_le hj
  have A : 8+x-1=x+7 := by omega
  have B : 8+x-2=x+6 := by omega
  have C : 8+x-3=x+5 := by omega
  have D : 8+x-4=x+4 := by omega
  simp only [B8,A,B,C,D]
  ring_nf
  omega

theorem product8_loss {b j : ℕ} (hb : 2≤b) (hj : 8≤j) :
    150*(b^4*j^4) ≤ A8 b*B8 j + (715*b^3*j^4 + 1500*b^4*j^3) := by
  calc
    _ = 150*b^4*j^4 := by ring
    _ ≤ (A8 b+715*b^3)*j^4 := Nat.mul_le_mul_right _ (A8_loss hb)
    _ = A8 b*j^4+715*b^3*j^4 := by ring
    _ ≤ A8 b*(B8 j+10*j^3)+715*b^3*j^4 :=
      Nat.add_le_add_right (Nat.mul_le_mul_left _ (B8_loss hj)) _
    _ = A8 b*B8 j+715*b^3*j^4+A8 b*(10*j^3) := by ring
    _ ≤ A8 b*B8 j+715*b^3*j^4+150*b^4*(10*j^3) :=
      Nat.add_le_add_left (Nat.mul_le_mul_right _ (A8_le b)) _
    _ = _ := by ring

theorem pair8_strict {b j t d c r : ℕ} (hd : 0<d) (hcd : d≤c)
    (hcb : c≤d*b) (hj : t<j) (hn : t≤b*j) :
    (d*b-c)*(j-r) < d*(b*j-t) := by
  have hcj : d*t<c*j := (Nat.mul_lt_mul_of_pos_left hj hd).trans_le
    (Nat.mul_le_mul_right _ hcd)
  have hraw : (d*b-c)*j < d*(b*j-t) := by
    zify [hcb,hn]
    have hq : (d:ℤ)*t<c*j := by exact_mod_cast hcj
    nlinarith only [hq]
  exact (Nat.mul_le_mul_left _ (Nat.sub_le _ _)).trans_lt hraw

theorem product8_strict {b j t u v z : ℕ} (hb : 2≤b) (hj : 8<j)
    (ht : t≤7) (hu : u≤7) (hv : v≤7) (hz : z≤7) :
    A8 b*B8 j < 150*row4 (b*j) t u v z := by
  have hjn := Nat.le_mul_of_pos_left j (by omega : 0<b)
  have h1 := pair8_strict (b:=b) (j:=j) (t:=t) (d:=1) (c:=1) (r:=1)
    (by decide) (by decide) (by omega) (by omega) (by omega)
  have h2 := pair8_strict (b:=b) (j:=j) (t:=u) (d:=5) (c:=6) (r:=2)
    (by decide) (by decide) (by omega) (by omega) (by omega)
  have h3 := pair8_strict (b:=b) (j:=j) (t:=v) (d:=5) (c:=7) (r:=3)
    (by decide) (by decide) (by omega) (by omega) (by omega)
  have h4 := pair8_strict (b:=b) (j:=j) (t:=z) (d:=6) (c:=7) (r:=4)
    (by decide) (by decide) (by omega) (by omega) (by omega)
  simp only [one_mul] at h1
  calc
    _ = ((b-1)*(j-1))*((5*b-6)*(j-2))*((5*b-7)*(j-3))*((6*b-7)*(j-4)) := by unfold A8 B8; ring
    _ < _ := Nat.mul_lt_mul_of_lt_of_lt (Nat.mul_lt_mul_of_lt_of_lt (Nat.mul_lt_mul_of_lt_of_lt h1 h2) h3) h4
    _ = _ := by unfold row4; ring

end Windmill699
