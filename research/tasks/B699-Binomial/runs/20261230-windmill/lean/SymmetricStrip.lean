import SmoothHeight

namespace Windmill699

/-- A positive integral point on a rectangular hyperbola with prescribed roots.
The hypotheses are elementary and do not require a factorization algorithm. -/
theorem hyperbola_sum {x y l u K k : ℤ} (hl : 0 < l) (hlu : l ≤ u)
    (hx : u < x) (hy : u < y) (hK : 0 < K) (hk : 0 < k)
    (he : k*(x*y-l*u)=K*(x+y-l-u)) : k*(x+y) ≤ (K+1)^2 := by
  have hs : 0 < x+y-l-u := by omega
  have hx' : 0 < x-l := by omega
  have hy' : 0 < y-l := by omega
  have hx'' : 0 < x-u := by omega
  have hy'' : 0 < y-u := by omega
  have px : (k*x-K)*(x+y-l-u)=k*(x-l)*(x-u) := by
    nlinarith only [he]
  have py : (k*y-K)*(x+y-l-u)=k*(y-l)*(y-u) := by
    nlinarith only [he]
  have pu : (K-k*u)*(x+y-l-u)=k*(x-u)*(y-u) := by
    nlinarith only [he]
  have hxK : 0 < k*x-K := pos_of_mul_pos_left (px ▸ mul_pos (mul_pos hk hx') hx'') hs.le
  have hyK : 0 < k*y-K := pos_of_mul_pos_left (py ▸ mul_pos (mul_pos hk hy') hy'') hs.le
  have huK : 0 < K-k*u := pos_of_mul_pos_left (pu ▸ mul_pos (mul_pos hk hx'') hy'') hs.le
  have hp : (k*x-K)*(k*y-K)=(K-k*l)*(K-k*u) := by
    nlinarith only [congrArg (fun v : ℤ ↦ k*v) he]
  have hu : 0 ≤ u := by omega
  have hul : k*l ≤ k*u := mul_le_mul_of_nonneg_left hlu hk.le
  have hupp : (K-k*l)*(K-k*u) ≤ K*K :=
    mul_le_mul (by nlinarith [mul_pos hk hl]) (by nlinarith [mul_nonneg hk.le hu])
      huK.le hK.le
  have hp' : (k*x-K)*(k*y-K) ≤ K*K := hp ▸ hupp
  have hpair := mul_nonneg (show 0 ≤ k*x-K-1 by omega) (show 0 ≤ k*y-K-1 by omega)
  nlinarith only [hpair,hp']

/-- Avoidance forces a genuine small residue in the original column. -/
theorem bad_block {n i j p e t : ℕ} (hbad : ¬Good n i j) (hij : i < j)
    (hjn : j ≤ n) (ht : t < i) (hp : p.Prime) (hip : i ≤ p) (ha : i < p^e)
    (hd : p^e ∣ n-t) : j % p^e ≤ t := by
  have hm : n % p^e=t := by
    calc
      n % p^e = (n-t+t) % p^e := by rw [Nat.sub_add_cancel (by omega)]
      _ = t := by rw [Nat.add_mod,Nat.mod_eq_zero_of_dvd hd,zero_add,Nat.mod_mod,
                    Nat.mod_eq_of_lt (ht.trans ha)]
  have hleft : p ∣ n.choose i := by
    by_contra hh
    have hh' := block_le (e:=e) hp (show i ≤ n by omega) hh
    rw [hm,Nat.mod_eq_of_lt ha] at hh'
    omega
  simpa [hm] using block_le (e:=e) hp hjn (fun h ↦ hbad ⟨p,hp,hip,hleft,h⟩)

/-- For either of the first two nonzero shifts, the two possible nonzero
residues give *the same* symmetric trace. This eliminates the unknown
column residue without solving for its prime-power factors. -/
theorem symmetric_trace_dvd {n i j a b m t : ℕ} (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n) (ht1 : 0 < t) (ht2 : t ≤ 2) (hti : t < i)
    (hn : n = b*m) (hj : j = a*m) (hsafe : Tame (i-1) (n-t)) :
    n-t ∣ edgeCost i * smallLCM (i-1) * a * (b+a*j-(t+1)*a) := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases he : e=0
  · simp [he]
  by_cases hs : p < i
  · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left
      (dvd_mul_of_dvd_right (tame_power hsafe hp (by omega) hd) _) _) _
  have hip : i ≤ p := by omega
  by_cases hactive : i < p^e
  · have htn : t ≤ n := by omega
    have htr : t < p^e := by omega
    have rq := bad_block hbad hij hjn hti hp hip hactive hd
    have nm : n ≡ t [MOD p^e] := Nat.modEq_of_dvd (by
      rw [show (t : ℤ) - n = -(↑(n-t) : ℤ) by omega]
      exact dvd_neg.mpr (Int.natCast_dvd_natCast.mpr hd))
    have hpt : ¬p ∣ t := fun q ↦ (not_lt_of_ge (Nat.le_of_dvd ht1 q)) (hti.trans_le hip)
    have hcopm : (p^e).Coprime m := by
      apply Nat.Coprime.pow_left
      apply hp.coprime_iff_not_dvd.mpr
      intro hd'
      have hpnd : p∣n := hn ▸ dvd_mul_of_dvd_right hd' _
      have hpx : p∣n-t := (dvd_pow_self _ he).trans hd
      have hpt' := Nat.dvd_sub hpnd hpx
      rw [show n-(n-t)=t by omega] at hpt'
      exact hpt hpt'
    have hct : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr hpt).pow_left e
    have hab : b*j=a*n := by rw [hn,hj]; ring
    have hbj : b*j ≡ a*t [MOD p^e] := hab ▸ nm.mul_left a
    by_cases h0 : j % p^e=0
    · have hda := hcopm.dvd_of_dvd_mul_right (hj ▸ Nat.dvd_of_mod_eq_zero h0)
      exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hda _) _
    have hposr : 0 < j % p^e := Nat.pos_of_ne_zero h0
    have hr : j % p^e=1 ∨ j % p^e=t := by omega
    have hsum : b+a*j ≡ (t+1)*a [MOD p^e] := by
      rcases hr with h1|ht
      · have hj1 : j ≡ 1 [MOD p^e] := by
          show j % p^e=1 % p^e
          rw [h1,Nat.mod_eq_of_lt (by omega)]
        have hb1 := (hj1.mul_left b).symm.trans hbj
        simp only [mul_one] at hb1
        simpa [Nat.add_mul,Nat.mul_comm a t] using hb1.add (hj1.mul_left a)
      · have hjt : j ≡ t [MOD p^e] := by
          show j % p^e=t % p^e
          rw [ht,Nat.mod_eq_of_lt htr]
        have hbt : b*t ≡ a*t [MOD p^e] := (hjt.mul_left b).symm.trans hbj
        have hb : b ≡ a [MOD p^e] := hbt.cancel_right_of_coprime hct
        simpa [Nat.add_mul,Nat.mul_comm a t,Nat.add_comm] using hb.add (hjt.mul_left a)
    exact dvd_mul_of_dvd_right hsum.symm.dvd' _
  · have hpp := Nat.le_of_dvd (pow_pos hp.pos e) (dvd_pow_self p he)
    have hI : i=p := by omega
    have hE : p^e=i := by omega
    have hec : p^e ∣ edgeCost i := by rw [hE,hI]; simp [edgeCost,hp]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hec _) _) _

/-- Nondegenerate strip, both rational coordinates free; t is 1 or 2.
The bound depends on the reduced numerator rather than its denominator. -/
theorem trace_height {n a b j t C : ℕ} (ha : 0 < a) (ht : 0 < t)
    (htb : t*a < b) (htj : t < j) (htn : t < n) (hC : 0 < C)
    (hab : b*j=a*n) (hd : n-t ∣ C*a*(b+a*j-(t+1)*a)) :
    n ≤ t+C*a*(C*a^3+1)^2 := by
  have hya : a < a*j := by
    simpa using Nat.mul_lt_mul_of_pos_left (show 1 < j by omega) ha
  have hy : t*a < a*j := by simpa [Nat.mul_comm t a] using Nat.mul_lt_mul_of_pos_left htj ha
  have hu : a ≤ t*a := Nat.le_mul_of_pos_left _ ht
  have hsum : (t+1)*a < b+a*j := by rw [Nat.add_mul,one_mul]; omega
  obtain ⟨k,hk⟩ := hd
  have hkp : 0 < k := by
    have hx := Nat.mul_pos (Nat.mul_pos hC ha) (Nat.sub_pos_of_lt hsum)
    by_contra! hz
    obtain rfl := Nat.eq_zero_of_le_zero hz
    simp at hk
    omega
  have he0 := congrArg (fun v : ℕ ↦ (v:ℤ)) hk
  simp only [Nat.cast_mul,Nat.cast_sub hsum.le,Nat.cast_sub htn.le,Nat.cast_add,
             Nat.cast_one] at he0
  have hab' : (b:ℤ)*j=a*n := by exact_mod_cast hab
  have hh : (b:ℤ)*(a*j)=(a:ℤ)^2*n := by
    calc
     _ = (a:ℤ)*(b*j) := by ring
     _ = _ := by rw [hab']; ring
  have he : (k:ℤ)*((b:ℤ)*(a*j)-(a:ℤ)*(t*a))=
      ((C:ℤ)*a^3)*((b:ℤ)+a*j-a-t*a) := by
    rw [hh]
    calc
      _ = (a:ℤ)^2*(((n:ℤ)-t)*k) := by ring
      _ = _ := by rw [← he0]; ring
  have hpos : (0:ℤ) < (C:ℤ)*a^3 := by positivity
  have hsumZ := hyperbola_sum (x:=(b:ℤ)) (y:=(a:ℤ)*j) (l:=(a:ℤ))
      (u:=(t:ℤ)*a) (K:=(C:ℤ)*a^3) (k:=(k:ℤ))
      (by exact_mod_cast ha) (by exact_mod_cast hu) (by exact_mod_cast htb)
      (by exact_mod_cast hy) hpos (by exact_mod_cast hkp) he
  have hbound : k*(b+a*j) ≤ (C*a^3+1)^2 := by exact_mod_cast hsumZ
  have hbound' : b+a*j ≤ (C*a^3+1)^2 :=
    (Nat.le_mul_of_pos_left _ hkp).trans hbound
  have hlow := Nat.le_mul_of_pos_right (n-t) hkp
  calc
    n ≤ t+(n-t)*k := by omega
    _ = t+C*a*(b+a*j-(t+1)*a) := by rw [hk]
    _ ≤ t+C*a*(C*a^3+1)^2 := Nat.add_le_add_left (Nat.mul_le_mul_left _
      ((Nat.sub_le _ _).trans hbound')) _

/-- An explicit bounded-*numerator* height at the three initial unsolved
indices. The denominator and row multiplier have no upper-bound hypothesis. -/
theorem fixed_numerator_height {n i j a b m : ℕ} (hi : 3 ≤ i) (hi5 : i ≤ 5)
    (hij : i < j) (hhalf : j ≤ n/2) (ha : 0 < a) (hb : 2 ≤ b)
    (hab : a ≤ b) (hc : a.Coprime b) (hn : n=b*m) (hj : j=a*m)
    (hbad : ¬Good n i j) :
    let s:=i-1
    let C:=edgeCost i*smallLCM s
    n ≤ max (s+C*(max C (2*a)*s)^i) (2+C*a*(C*a^3+1)^2) := by
  dsimp only
  let s := i-1
  let C := edgeCost i * smallLCM s
  have hC : 0 < C := Nat.mul_pos (edgeCost_pos i) (smallLCM_pos s)
  have hsn : s ≤ n := by dsimp [s]; omega
  have hrel : b*j=a*n := by rw [hn,hj]; ring
  by_cases hb' : b ≤ max C (2*a)
  · apply le_trans _ (le_max_left _ _)
    have hh := affine_height (show 2 ≤ i by omega) hij hhalf hbad hab hc hb
    have hz : lineOffset a b n j=0 := by simp [lineOffset,absDiff,hrel]
    rw [hz,add_zero] at hh
    exact hh.trans (Nat.add_le_add_left (Nat.mul_le_mul_left _
      (Nat.pow_le_pow_left (Nat.mul_le_mul_right _ hb') _)) _)
  have hgt : C < b ∧ 2*a < b := by omega
  have hnt : ¬Tame s n := by
    intro h
    have hden := denominator_dvd (show 0 < n by omega) hc hrel
      (row_zero_general (C:=smallLCM s) (show 0 < i by omega) hbad hij (by omega)
        (fun _ _ hp hpi hd => tame_power h hp (show _ ≤ s by dsimp [s]; omega) hd))
    exact (not_le_of_gt hgt.1) (Nat.le_of_dvd hC hden)
  have hm' := smallPrimes_half s
  have hsrange : 2 ≤ s ∧ s ≤ 4 := by dsimp [s]; omega
  have hms : (smallPrimes s).card ≤ 2 := by omega
  obtain ⟨t,ht,htame⟩ := first_tame (s:=s) hsn (by omega)
  have ht0 : 0 < t := by
    by_contra! h
    obtain rfl := Nat.eq_zero_of_le_zero h
    exact hnt (by simpa using htame)
  have ht2 : t ≤ 2 := by omega
  have ht' := Nat.mul_le_mul_right a ht2
  have hs := symmetric_trace_dvd hbad hij (by omega) ht0 ht2 (by omega) hn hj htame
  have result := trace_height ha ht0 (ht'.trans_lt hgt.2) (by omega) (by omega) hC hrel hs
  apply le_trans _ (le_max_right _ _)
  exact result.trans (Nat.add_le_add_right ht2 _)

/-- Original indices: the only parameter is a statistic of the very same
triple, not a second row or an independently chosen rational approximation. -/
theorem original_numerator_height {n i j : ℕ} (hi : 3 ≤ i) (hi5 : i ≤ 5)
    (hij : i < j) (hhalf : j ≤ n/2) (hbad : ¬Good n i j) :
    let a := j / j.gcd n
    let s := i-1
    let C := edgeCost i*smallLCM s
    n ≤ max (s+C*(max C (2*a)*s)^i) (2+C*a*(C*a^3+1)^2) := by
  let g := j.gcd n
  let a := j/g
  let b := n/g
  have hg : 0 < g := Nat.gcd_pos_of_pos_left _ (by omega)
  have ha : a*g=j := Nat.div_mul_cancel (Nat.gcd_dvd_left j n)
  have hb : b*g=n := Nat.div_mul_cancel (Nat.gcd_dvd_right j n)
  have hp : 0 < a := Nat.div_pos (Nat.le_of_dvd (by omega) (Nat.gcd_dvd_left j n)) hg
  have h2 : 2*a ≤ b := by
    apply Nat.le_of_mul_le_mul_right (c:=g) _ hg
    rw [Nat.mul_assoc,ha,hb]
    omega
  exact fixed_numerator_height (a:=a) (b:=b) (m:=g) hi hi5 hij hhalf hp (show 2 ≤ b by omega) (show a ≤ b by omega)
    (Nat.coprime_div_gcd_div_gcd hg) hb.symm ha.symm hbad

#print axioms original_numerator_height
#print axioms fixed_numerator_height
#print axioms hyperbola_sum
#print axioms symmetric_trace_dvd
#print axioms trace_height
end Windmill699
