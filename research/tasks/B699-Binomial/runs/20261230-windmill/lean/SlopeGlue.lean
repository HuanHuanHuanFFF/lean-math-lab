import SlopePacket

namespace Windmill699

lemma slope_index_range {n j k : ℕ} (hj : 8 < j) (hhalf : j ≤ n / 2)
    (hs : 420*j=k*n) : 1≤k ∧ k≤210 := by
  have hn : 0<n := by omega
  constructor
  · by_contra! h
    obtain rfl := Nat.eq_zero_of_le_zero (show k≤0 by omega)
    simp at hs
    omega
  · apply Nat.le_of_mul_le_mul_right (a:=k) (b:=210) (c:=n) _ hn
    have hh := Nat.mul_le_mul_left 210 (show 2*j≤n by omega)
    rw [← hs]
    omega

theorem recover_fraction {n j k a b g : ℕ} (hg : 0<g) (hb : 0<b)
    (hc : a.Coprime b) (h420 : g*b=420) (hk : g*a=k)
    (he : 420*j=k*n) (hj : 8<j) (hjn : j≤n)
    (rat : ∀ m, 8<a*m → a*m ≤ b*m → Good (b*m) 8 (a*m)) : Good n 8 j := by
  have hfrac : b*j = a*n := by
    apply Nat.eq_of_mul_eq_mul_left hg
    rw [← Nat.mul_assoc,← Nat.mul_assoc,h420,hk,he]
  have hbn : b∣n := by
    apply hc.symm.dvd_of_dvd_mul_left
    rw [← hfrac]
    exact dvd_mul_right _ _
  obtain ⟨m,rfl⟩ := hbn
  have hJ : j=a*m := by
    apply Nat.eq_of_mul_eq_mul_left hb
    calc
      b*j = a*(b*m) := hfrac
      _ = b*(a*m) := by ring
  subst j
  exact rat m hj hjn

end Windmill699
