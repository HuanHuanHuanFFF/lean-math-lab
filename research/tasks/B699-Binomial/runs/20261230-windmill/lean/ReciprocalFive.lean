import ReciprocalKernel

namespace Windmill699

def cleanShift (r : ℕ) : ℕ :=
  match r with | 0 => 1 | 1 => 2 | 2 => 1 | 3 => 2 | 4 => 3 | _ => 4

theorem cleanShift_spec {n : ℕ} (hn : 5 < n) :
    let t:=cleanShift (n%6)
    t<5 ∧ (n-t).Coprime 6 := by
  have hm := Nat.mod_lt n (by decide : 0<6)
  generalize he : n % 6=r at *
  interval_cases r <;> norm_num [cleanShift]
  all_goals
    unfold Nat.Coprime
    rw [Nat.gcd_comm _ 6,Nat.gcd_rec 6]
    first
    | rw [show (n-1)%6=5 by omega]; decide
    | rw [show (n-1)%6=1 by omega]; decide
    | rw [show (n-2)%6=5 by omega]; decide
    | rw [show (n-2)%6=1 by omega]; decide
    | rw [show (n-3)%6=1 by omega]; decide
    | rw [show (n-4)%6=1 by omega]; decide

def denCap (b : ℕ) : ℕ :=
  match b with
  | 2 => 24 | 3 => 14 | 4 => 169 | 5 => 4224 | 6 => 4 | 10 => 4819
  | 12 => 4 | 15 => 242 | 20 => 26889 | 30 => 4 | 60 => 4 | _ => 0

def denHigh (b r : ℕ) : Bool :=
  let t:=cleanShift ((b*r)%6)
  decide (0<5*detProduct 1 b t ∧ t+5*detProduct 1 b t < b*(denCap b+1))

theorem denHigh_table : checkRange 61 6 (fun b ↦ if 2≤b ∧ b∣60 then
    checkRange 6 3 (denHigh b) else true)=true := by decide +kernel

theorem fixed5_from_low {b j : ℕ} (hb : 2 ≤ b) (hd : b∣60) (hj : 5 < j)
    (hlow : ∀ x ≤ denCap b, reciprocalOK b x=true) : Good (b*j) 5 j := by
  by_contra hbad
  have hbn := Nat.le_of_dvd (by decide : 0<60) hd
  have hi := checkRange_sound denHigh_table (show b < 61 by omega)
  simp only [if_pos (And.intro hb hd)] at hi
  have hv := checkRange_sound hi (Nat.mod_lt j (by decide : 0<6))
  have hmod : b*(j%6)%6=b*j%6 := by rw [Nat.mul_mod b j,Nat.mul_mod b (j%6),Nat.mod_mod]
  simp only [denHigh,hmod,decide_eq_true_eq] at hv
  have hn := Nat.le_mul_of_pos_left j (show 0<b by omega)
  have hsel := cleanShift_spec (n:=b*j) (by omega)
  dsimp only at hsel
  have hz := pure_five (a:=1) (b:=b) hbad hj hn hsel.1 (by simp) hsel.2
  have hbnd := Nat.le_of_dvd hv.1 hz
  have hl : b*j < b*(denCap b+1) := by omega
  have hcap := Nat.lt_of_mul_lt_mul_left hl
  exact hbad (reciprocalOK_sound hb hj (hlow j (by omega)))

def tracePair (t k x : ℕ) : Bool :=
  let q:=k*x-60
  let v:=60*(x-(t+1))+k*t
  if x≤2 ∨ q=0 ∨ v%q≠0 then true else
    let y:=v/q
    if y<x then true else reciprocalOK x y && reciprocalOK y x

theorem trace_from_table {b j t : ℕ} (hb : 2 < b) (hj : 5 < j)
    (ht1 : 0<t) (ht2 : t≤2) (hd : b*j-t ∣ 60*(b+j-(t+1)))
    (hcheck : checkRange 61 6 (fun k ↦ checkRange 121 7 (tracePair t k))=true) :
    Good (b*j) 5 j := by
  obtain ⟨k,hk⟩ := hd
  have hkpos : 0<k := by
    have hp : 0<60*(b+j-(t+1)) := Nat.mul_pos (by decide) (by omega)
    by_contra! hh
    obtain rfl := Nat.eq_zero_of_le_zero hh
    simp at hk; omega
  have internal (x y : ℕ) (hx : 2 < x) (hxy : x≤y)
      (he : 60*(x+y-(t+1))=(x*y-t)*k) :
      reciprocalOK x y=true ∧ reciprocalOK y x=true := by
    obtain ⟨hk60,hx120,hq,hy⟩ := curve_coordinates hx hxy ht1 ht2 hkpos he
    let v:=60*(x-(t+1))+k*t
    let q:=k*x-60
    have hq0 : 0<q := Nat.sub_pos_of_lt hq
    have hm : v%q=0 := Nat.mod_eq_zero_of_dvd ⟨y,hy⟩
    have hdv : v/q=y := by
      change (60*(x-(t+1))+k*t)/(k*x-60)=y
      rw [hy,Nat.mul_div_cancel_left y hq0]
    have ch := checkRange_sound (checkRange_sound hcheck (show k<61 by omega)) (show x<121 by omega)
    change (if x≤2 ∨ q=0 ∨ v%q≠0 then true else if v/q<x then true else
       reciprocalOK x (v/q) && reciprocalOK (v/q) x)=true at ch
    rw [if_neg (by omega),hdv,if_neg (by omega)] at ch
    exact Bool.and_eq_true_iff.mp ch
  rcases le_total b j with h|h
  · exact reciprocalOK_sound (by omega) hj (internal b j hb h hk).1
  · have eq : 60*(j+b-(t+1))=(j*b-t)*k := by simpa [Nat.add_comm j b,Nat.mul_comm j b] using hk
    exact reciprocalOK_sound (by omega) hj (internal j b (by omega) h eq).2

theorem reciprocal_five_core
    (hfixed : ∀ b j, 2≤b → b∣60 → 5<j → Good (b*j) 5 j)
    (htrace : ∀ t, 0<t → t≤2 → checkRange 61 6 (fun k ↦ checkRange 121 7 (tracePair t k))=true)
    {n j : ℕ} (hij : 5<j) (hhalf : j ≤ n/2) (hd : j∣n) : Good n 5 j := by
  obtain ⟨b,he⟩ := hd
  have hn : n=b*j := by simpa [Nat.mul_comm j b] using he
  have hb : 2≤b := by
    by_contra! hh
    interval_cases b <;> simp_all <;> omega
  by_contra hbad
  have hC : edgeCost 5 * smallLCM 4=60 := by decide
  by_cases hdiv : b∣60
  · exact hbad (hn ▸ hfixed b j hb hdiv hij)
  have hb' : 2<b := by
    by_contra! hh
    obtain rfl : b=2 := by omega
    exact hdiv (by decide)
  have hnt : ¬Tame 4 n := by
    intro h
    have hzero := row_zero_general (C:=smallLCM 4) (by decide : 0<5) hbad hij (by omega)
      (fun _ _ hp hp5 hd' ↦ tame_power h hp (by omega) hd')
    have hden := denominator_dvd (show 0<n by omega) (Nat.coprime_one_left b)
        (show b*j=1*n by simp [hn]) hzero
    exact hdiv (by simpa [hC] using hden)
  have hcard : (smallPrimes 4).card=2 := by decide
  obtain ⟨t,ht,htame⟩ := first_tame (s:=4) (n:=n) (by omega) (by rw [hcard]; decide)
  have ht0 : 0<t := by
    by_contra! hh
    obtain rfl := Nat.eq_zero_of_le_zero hh
    exact hnt (by simpa using htame)
  have ht2 : t≤2 := by omega
  have htrace' := symmetric_trace_dvd (a:=1) hbad hij (by omega) ht0 ht2 (by omega) hn
      (show j=1*j by simp) htame
  have hh : b*j-t ∣ 60*(b+j-(t+1)) := by simpa [hC,hn] using htrace'
  exact hbad (hn ▸ trace_from_table hb' hij ht0 ht2 hh (htrace t ht0 ht2))

end Windmill699
