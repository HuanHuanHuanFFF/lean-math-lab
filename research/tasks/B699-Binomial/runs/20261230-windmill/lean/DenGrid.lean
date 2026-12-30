import GridRows

namespace Windmill699

/-- Four-row, two-coordinate cover of the nonzero residue cells. -/
theorem five_row_common {n j a b m t : ℕ} (hbad : ¬Good n 5 j)
    (hij : 5 < j) (hjn : j ≤ n) (h0 : 0 < t) (h4 : t ≤ 4)
    (hn : n=b*m) (hj : j=a*m) (hs : Tame 4 (n-t)) :
    n-t ∣ 60*a*((b-a)*(3*b-4*a)*(j-1)*(j-2)) := by
  have hC : edgeCost 5*smallLCM 4=60 := by decide
  rw [←hC]
  apply tame_cell_dvd hbad hij hjn h0 (by omega) hn hj hs
  intro p e r hp hip hr hrt hy hx
  by_cases h1 : r=1
  · subst r
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _
  by_cases h2 : r=2
  · subst r
    exact dvd_mul_of_dvd_right hy.symm.dvd' _
  by_cases hte : r=t
  · subst r
    have cop : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr
      (fun hd ↦ (not_lt_of_ge (Nat.le_of_dvd h0 hd)) (by omega))).pow_left e
    have hb : b ≡ a [MOD p^e] := hx.cancel_right_of_coprime cop
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hb.symm.dvd' _) _) _
  · obtain ⟨rfl,rfl⟩ : r=3 ∧ t=4 := by omega
    have hc : 3*b ≡ 4*a [MOD p^e] := by simpa [Nat.mul_comm] using hx
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hc.symm.dvd' _) _) _

/-- Five-row cover allowing three simple column factors and two denominator
factors. Crucially the whole product is common to all chosen tame rows. -/
theorem six_row_common {n j a b m t : ℕ} (hbad : ¬Good n 6 j)
    (hij : 6 < j) (hjn : j ≤ n) (h0 : 0 < t) (h5 : t ≤ 5)
    (hn : n=b*m) (hj : j=a*m) (hs : Tame 5 (n-t)) :
    n-t ∣ 60*a*((b-a)*(4*b-5*a)*(j-1)*(j-2)*(j-3)) := by
  have hC : edgeCost 6*smallLCM 5=60 := by decide
  rw [←hC]
  apply tame_cell_dvd hbad hij hjn h0 (by omega) hn hj hs
  intro p e r hp hip hr hrt hy hx
  by_cases h1 : r=1
  · subst r
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _) _
  by_cases h2 : r=2
  · subst r
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _
  by_cases h3 : r=3
  · subst r
    exact dvd_mul_of_dvd_right hy.symm.dvd' _
  by_cases hte : r=t
  · subst r
    have cop : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr
      (fun hd ↦ (not_lt_of_ge (Nat.le_of_dvd h0 hd)) (by omega))).pow_left e
    have hb : b ≡ a [MOD p^e] := hx.cancel_right_of_coprime cop
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
      (dvd_mul_of_dvd_left hb.symm.dvd' _) _) _) _
  · obtain ⟨rfl,rfl⟩ : r=4 ∧ t=5 := by omega
    have hc : 4*b ≡ 5*a [MOD p^e] := by simpa [Nat.mul_comm] using hx
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
      (dvd_mul_of_dvd_right hc.symm.dvd' _) _) _) _

/-- If zero and one another specific shift are both spoiled, every remaining
positive shift at index five is tame. -/
theorem five_third_tame {n a t : ℕ} (hn : 4≤n) (ha : 1≤a)
    (ha4 : a≤4) (ht : 1≤t) (ht4 : t≤4) (htne : t≠a)
    (h0 : ¬Tame 4 n) (hno : ¬Tame 4 (n-a)) : Tame 4 (n-t) := by
  classical
  have ha0 : a≠0 := by omega
  have ht0 : t≠0 := by omega
  let S : Finset ℕ := {t,a,0}
  obtain ⟨u,hu,hgood⟩ := exists_tame_of_card (s:=4) (T:=S) (P:=smallPrimes 4) hn
    (by intro x hx; simp [S] at hx; rcases hx with rfl|rfl|rfl <;> omega)
    (fun _ _ p hp hs _ ↦ mem_smallPrimes.mpr ⟨hp,hs⟩)
    (by simp [S,htne,ht0,ha0,show (smallPrimes 4).card=2 by decide])
  simp [S] at hu
  rcases hu with rfl | rfl | rfl
  · exact hgood
  · exact False.elim (hno hgood)
  · exact False.elim (h0 (by simpa using hgood))

/-- This finite-window consequence is uniform in n. -/
theorem five_three_positions {n : ℕ} (hn : 4≤n) (h0 : ¬Tame 4 n) :
    ∃ t u v : ℕ, 1≤t ∧ t<u ∧ u<v ∧ v≤4 ∧
      Tame 4 (n-t) ∧ Tame 4 (n-u) ∧ Tame 4 (n-v) := by
  by_cases h1 : Tame 4 (n-1)
  · by_cases h2 : Tame 4 (n-2)
    · by_cases h3 : Tame 4 (n-3)
      · exact ⟨1,2,3,by decide,by decide,by decide,by decide,h1,h2,h3⟩
      · exact ⟨1,2,4,by decide,by decide,by decide,by decide,h1,h2,
          five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h3⟩
    · exact ⟨1,3,4,by decide,by decide,by decide,by decide,h1,
        five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h2,
        five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h2⟩
  · exact ⟨2,3,4,by decide,by decide,by decide,by decide,
      five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h1,
      five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h1,
      five_third_tame hn (by decide) (by decide) (by decide) (by decide) (by decide) h0 h1⟩

end Windmill699
