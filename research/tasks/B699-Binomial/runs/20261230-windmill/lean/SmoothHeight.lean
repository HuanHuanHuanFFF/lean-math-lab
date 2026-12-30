import AffineHeight

namespace Windmill699

/-- The <i-supported part of n, retaining the full exponents. -/
def smooth (s n : ℕ) := ∏ p ∈ smallPrimes s, p^(n.factorization p)

theorem tame_power {s x p e : ℕ} (hs : Tame s x) (hp : p.Prime) (hps : p ≤ s)
    (hd : p^e ∣ x) : p^e ∣ smallLCM s := by
  have hle : p^e ≤ s := by
    by_contra! he
    exact hs p hp hps ⟨e,he,hd⟩
  exact Finset.dvd_lcm (f:=id) (Finset.mem_Icc.mpr ⟨pow_pos hp.pos _,hle⟩)

theorem smooth_power {s n p e : ℕ} (hn : 0 < n) (hp : p.Prime) (hps : p ≤ s)
    (hd : p^e ∣ n) : p^e ∣ smooth s n := by
  exact (pow_dvd_pow _ ((hp.pow_dvd_iff_le_factorization hn.ne').mp hd)).trans
    (Finset.dvd_prod_of_mem _ (mem_smallPrimes.mpr ⟨hp,hps⟩))

theorem row_zero_general {n i j C : ℕ} (hi : 0 < i) (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n)
    (hC : ∀ p e : ℕ, p.Prime → p < i → p^e ∣ n → p^e ∣ C) :
    n ∣ edgeCost i * C * j := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases h0 : e=0
  · simp [h0]
  by_cases hsmall : p < i
  · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (hC p e hp hsmall hd) _) _
  have hip : i ≤ p := by omega
  by_cases hactive : i < p^e
  · obtain ⟨r,hr,hf⟩ := power_to_form (t:=0) (a:=0) (b:=1)
      hbad hij hjn hi hp hip hactive (by simpa using hd)
    obtain rfl := Nat.eq_zero_of_le_zero hr
    have hj : p^e ∣ j := by simpa [form,absDiff] using hf
    exact dvd_mul_of_dvd_right hj _
  · have hpp := Nat.le_of_dvd (pow_pos hp.pos e) (dvd_pow_self p h0)
    have hI : i=p := by omega
    have hE : p^e=i := by omega
    have hec : p^e ∣ edgeCost i := by rw [hE,hI]; simp [edgeCost,hp]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hec _) _

theorem denominator_dvd {n j a b C : ℕ} (hn : 0 < n) (hc : a.Coprime b)
    (hrel : b*j=a*n) (hd : n ∣ C*j) : b ∣ C := by
  obtain ⟨k,hk⟩ := hd
  have hz : a*C = b*k := by
    apply Nat.eq_of_mul_eq_mul_left hn
    calc
      n*(a*C) = C*(a*n) := by ring
      _ = C*(b*j) := by rw [hrel]
      _ = b*(C*j) := by ring
      _ = b*(n*k) := by rw [hk]
      _ = n*(b*k) := by ring
  exact hc.symm.dvd_of_dvd_mul_left (hz ▸ dvd_mul_right b k)

theorem exact_non_tame_height {n i j a b : ℕ} (hi : 2 ≤ i) (hij : i < j)
    (hhalf : j ≤ n/2) (hbad : ¬Good n i j) (hab : a ≤ b) (hc : a.Coprime b)
    (hrel : b*j=a*n) (hnontame : ¬Tame (i-1) n) (hb : (smallPrimes (i-1)).card < b) :
    let m := (smallPrimes (i-1)).card
    n ≤ m+edgeCost i*smallLCM (i-1)*(b*m)^(m+1) := by
  dsimp only
  have hsn : i-1 ≤ n := by omega
  have hm := smallPrimes_half (i-1)
  have hms : (smallPrimes (i-1)).card ≤ i-1 := by omega
  obtain ⟨t,ht,htame⟩ := first_tame hsn hms
  have htpos : 0 < t := by
    by_contra! h
    obtain rfl := Nat.eq_zero_of_le_zero h
    exact hnontame (by simpa using htame)
  have hbn : b ∣ n := hc.symm.dvd_of_dvd_mul_left (hrel ▸ dvd_mul_right b j)
  have hnond : ¬b ∣ n-t := by
    intro hd
    have hh := Nat.dvd_sub hbn hd
    rw [show n-(n-t)=t by omega] at hh
    have := Nat.le_of_dvd htpos hh
    omega
  have hz : lineOffset a b n j=0 := by simp [lineOffset,absDiff,hrel]
  have hmpos : 0 < (smallPrimes (i-1)).card := by omega
  have hprod : 0 < b*(smallPrimes (i-1)).card := Nat.mul_pos (by omega) hmpos
  have hg := height_at hbad hij (by omega) (by omega) htame hab ht
      (show 1 ≤ b*(smallPrimes (i-1)).card+lineOffset a b n j by omega)
      (fun _ _ => form_ne_zero hc hnond)
  simpa [hz] using hg

theorem original_small_part_height {n i j a b : ℕ} (hi : 2 ≤ i) (hij : i < j)
    (hhalf : j ≤ n/2) (hbad : ¬Good n i j) (hab : a ≤ b) (hc : a.Coprime b)
    (hb : 2 ≤ b) (hrel : b*j=a*n) :
    let s := i-1
    let m := (smallPrimes s).card
    let HL := edgeCost i*smallLCM s
    (b ∣ edgeCost i*smooth s n) ∧
    n ≤ max (s+HL*((max m HL)*s)^i)
            (m+HL*((edgeCost i*smooth s n)*m)^(m+1)) := by
  dsimp only
  have hn : 0 < n := by omega
  have hden := denominator_dvd hn hc hrel (row_zero_general (C:=smooth (i-1) n) (by omega : 0 < i)
      hbad hij (by omega) (fun p e hp hpi hd => smooth_power (s:=i-1) hn hp (by omega) hd))
  refine ⟨hden,?_⟩
  by_cases hsmall : b ≤ max (smallPrimes (i-1)).card (edgeCost i*smallLCM (i-1))
  · apply le_trans _ (le_max_left _ _)
    have hh := affine_height hi hij hhalf hbad hab hc hb
    have hz : lineOffset a b n j=0 := by simp [lineOffset,absDiff,hrel]
    simp only [hz,add_zero] at hh
    exact hh.trans (Nat.add_le_add_left (Nat.mul_le_mul_left _
      (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ hsmall) _)) _)
  · have hC : ¬Tame (i-1) n := by
      intro ht
      have hh := denominator_dvd hn hc hrel (row_zero_general (C:=smallLCM (i-1)) (by omega : 0 < i)
        hbad hij (by omega) (fun p e hp hpi hd => tame_power ht hp (by omega) hd))
      have hpos := Nat.mul_pos (edgeCost_pos i) (smallLCM_pos (i-1))
      exact hsmall ((Nat.le_of_dvd hpos hh).trans (le_max_right _ _))
    have hlarge : (smallPrimes (i-1)).card < b := by
      have hh := le_max_left (smallPrimes (i-1)).card (edgeCost i*smallLCM (i-1))
      omega
    have hh := exact_non_tame_height hi hij hhalf hbad hab hc hrel hC hlarge
    dsimp only at hh
    have hspos : 0 < smooth (i-1) n := Finset.prod_pos fun p hp ↦ pow_pos (mem_smallPrimes.mp hp).1.pos _
    have hbound := Nat.le_of_dvd (Nat.mul_pos (edgeCost_pos i) hspos) hden
    apply le_trans _ (le_max_right _ _)
    exact hh.trans (Nat.add_le_add_left (Nat.mul_le_mul_left _
      (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ hbound) _)) _)

/-- No externally supplied rational representation: the denominator and numerator
in the proof are the canonical reductions of the original row and column. -/
theorem bad_row_height {n i j : ℕ} (hi : 2 ≤ i) (hij : i < j) (hhalf : j ≤ n/2)
    (hbad : ¬Good n i j) :
    let s := i-1
    let m := (smallPrimes s).card
    let HL := edgeCost i*smallLCM s
    n ≤ max (s+HL*((max m HL)*s)^i) (m+HL*((edgeCost i*smooth s n)*m)^(m+1)) := by
  let g := j.gcd n
  let a := j/g
  let b := n/g
  have hg : 0 < g := Nat.gcd_pos_of_pos_left _ (by omega)
  have ha : a*g=j := Nat.div_mul_cancel (Nat.gcd_dvd_left j n)
  have hb0 : b*g=n := Nat.div_mul_cancel (Nat.gcd_dvd_right j n)
  have hh : b*j=a*n := by calc
    b*j = b*(a*g) := by rw [ha]
    _ = a*(b*g) := by ring
    _ = a*n := by rw [hb0]
  have hap : 0 < a := Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.gcd_dvd_left j n)) hg
  have h2 : 2*a ≤ b := by
    apply Nat.le_of_mul_le_mul_right (c:=g) _ hg
    rw [Nat.mul_assoc,ha,hb0]
    omega
  have hres := original_small_part_height hi hij hhalf hbad (a:=a) (b:=b) (by omega)
        (Nat.coprime_div_gcd_div_gcd hg) (by omega) hh
  exact hres.2

#print axioms bad_row_height
#print axioms row_zero_general
#print axioms exact_non_tame_height
#print axioms original_small_part_height

end Windmill699
