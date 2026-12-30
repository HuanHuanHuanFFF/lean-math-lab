import SymmetricStrip

namespace Windmill699

/-- A vanishing condition on positive residues of each active component of a
tame shift. Residue zero is absorbed by the reduced numerator, not dropped. -/
theorem tame_cell_dvd {n i j a b m t W : ℕ} (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n) (ht0 : 0 < t) (hti : t < i)
    (hn : n=b*m) (hj : j=a*m) (hsafe : Tame (i-1) (n-t))
    (hw : ∀ p e r : ℕ, p.Prime → i≤p → 0<r → r≤t →
      j ≡ r [MOD p^e] → b*r ≡ a*t [MOD p^e] → p^e ∣ W) :
    n-t ∣ edgeCost i * smallLCM (i-1) * a * W := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases he : e=0
  · simp [he]
  by_cases hs : p < i
  · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
        (dvd_mul_of_dvd_right (tame_power hsafe hp (by omega) hd) _) _) _
  have hip : i≤p := by omega
  by_cases hactive : i<p^e
  · have hr := bad_block hbad hij hjn hti hp hip hactive hd
    have nmod : n ≡ t [MOD p^e] := Nat.modEq_of_dvd (by
      rw [show (t:ℤ) - n = -(↑(n-t):ℤ) by omega]
      exact dvd_neg.mpr (Int.natCast_dvd_natCast.mpr hd))
    have copm : (p^e).Coprime m := by
      apply Nat.Coprime.pow_left
      apply hp.coprime_iff_not_dvd.mpr
      intro hpm
      have hpn : p∣n := hn ▸ dvd_mul_of_dvd_right hpm _
      have hpd := Nat.dvd_sub hpn ((dvd_pow_self _ he).trans hd)
      rw [show n-(n-t)=t by omega] at hpd
      have := Nat.le_of_dvd ht0 hpd
      omega
    by_cases hz : j%p^e=0
    · have ha := copm.dvd_of_dvd_mul_right (hj ▸ Nat.dvd_of_mod_eq_zero hz)
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right ha _) _
    have hjr : j ≡ j % p^e [MOD p^e] := by simp [Nat.ModEq]
    have hab : b*j=a*n := by rw [hn,hj]; ring
    exact dvd_mul_of_dvd_right (hw p e (j%p^e) hp hip (Nat.pos_of_ne_zero hz) hr hjr
      ((hjr.mul_left b).symm.trans (hab ▸ nmod.mul_left a))) _
  · have hh := Nat.le_of_dvd (pow_pos hp.pos e) (dvd_pow_self p he)
    have hI : i=p := by omega
    have hE : p^e=i := by omega
    have hec : p^e∣edgeCost i := by rw [hE,hI]; simp [edgeCost,hp]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hec _) _) _

/-- Combine two overlapping products at the cost of the endpoint difference.
The common interior product need not be coprime to the endpoints. -/
theorem fuse_rows {x y h W : ℕ} (hy : y≤x) (hx : x*h∣W) (hz : y*h∣W) :
    x*h*y ∣ (x-y)*W := by
  obtain ⟨v,hv⟩ := hx
  obtain ⟨u,hu⟩ := hz
  have hu' : (W:ℤ)=y*h*u := by exact_mod_cast hu
  have hv' : (W:ℤ)=x*h*v := by exact_mod_cast hv
  apply Int.natCast_dvd_natCast.mp
  simp only [Nat.cast_mul,Nat.cast_sub hy]
  refine ⟨(u:ℤ)-v,?_⟩
  calc
    _ = (x:ℤ)*W-y*W := by ring
    _ = x*(y*h*u)-y*(x*h*v) := by rw [←hu',←hv']
    _ = _ := by ring

theorem pair_rows {n u v w : ℕ} (hv : v≤n) (hu : u≤v)
    (h₁ : n-u∣w) (h₂ : n-v∣w) :
    (n-u)*(n-v) ∣ (v-u)*w := by
  have h := fuse_rows (x:=n-u) (y:=n-v) (h:=1) (W:=w) (by omega)
    (by simpa using h₁) (by simpa using h₂)
  simpa [show n-u-(n-v)=v-u by omega] using h

/-- Three among the first four nonzero shifts: the adjacent spacings are
one or two and the outer spacing is two or three. Six suffices in all four cases. -/
theorem triple_rows_four {n t u v w : ℕ} (hn : 4≤n) (ht : 1≤t)
    (htu : t<u) (huv : u<v) (hv : v≤4)
    (htw : n-t∣w) (huw : n-u∣w) (hvw : n-v∣w) :
    (n-t)*(n-u)*(n-v) ∣ 6*w := by
  have H (d : ℕ) (hd₁ : u-t∣d) (hd₂ : v-u∣d) (hd₃ : (v-t)*d∣6) :
      (n-t)*(n-u)*(n-v) ∣ 6*w := by
    have h₁ := (pair_rows (by omega : u≤n) htu.le htw huw).trans
      (Nat.mul_dvd_mul_right hd₁ w)
    have h₂ := (pair_rows (by omega : v≤n) huv.le huw hvw).trans
      (Nat.mul_dvd_mul_right hd₂ w)
    have h := fuse_rows (x:=n-t) (h:=n-u) (y:=n-v) (W:=d*w) (by omega) h₁
      (by simpa [Nat.mul_comm (n-v)] using h₂)
    rw [show n-t-(n-v)=v-t by omega,←Nat.mul_assoc] at h
    exact h.trans (Nat.mul_dvd_mul_right hd₃ w)
  have cases₄ : (t=1 ∧ u=2 ∧ v=3) ∨ (t=1 ∧ u=2 ∧ v=4)
     ∨ (t=1 ∧ u=3 ∧ v=4) ∨ (t=2 ∧ u=3 ∧ v=4) := by omega
  rcases cases₄ with ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩
  · exact H 1 (by decide) (by decide) (by decide)
  · exact H 2 (by decide) (by decide) (by decide)
  · exact H 2 (by decide) (by decide) (by decide)
  · exact H 1 (by decide) (by decide) (by decide)

end Windmill699
