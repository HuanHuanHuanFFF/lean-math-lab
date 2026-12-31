import ExchangeDeficit
import Mathlib.Data.Nat.Choose.Basic

namespace WindmillExchangeCounting

def exchangeTerm (j k r : ℕ) : ℕ := j.choose (k-r)*j.choose (k+r)

def normalizedExchange (j k r : ℕ) : ℚ := (exchangeTerm j k r : ℚ)/(j.choose k : ℚ)^2

/-- Exact adjacent-term recurrence, before normalization or division. -/
theorem choose_exchange_recurrence {j k r : ℕ} (hrk : r<k) (hrj : k+r<j) :
    exchangeTerm j k (r+1)*(k+r+1)*(j-k+r+1) =
      exchangeTerm j k r*(k-r)*(j-k-r) := by
  have h1 := Nat.choose_succ_right_eq j (k-r-1)
  have h2 := Nat.choose_succ_right_eq j (k+r)
  have h1' : j.choose (k-r-1)*(j-k+r+1)=j.choose (k-r)*(k-r) := by
    simpa [show k-r-1+1=k-r by omega,show j-(k-r-1)=j-k+r+1 by omega] using h1.symm
  have h2' : j.choose (k+r+1)*(k+r+1)=j.choose (k+r)*(j-k-r) := by
    simpa [show j-(k+r)=j-k-r by omega] using h2
  dsimp [exchangeTerm]
  rw [show k-(r+1)=k-r-1 by omega, show k+(r+1)=k+r+1 by omega]
  calc
    j.choose (k-r-1)*j.choose (k+r+1)*(k+r+1)*(j-k+r+1) =
        (j.choose (k-r-1)*(j-k+r+1))*(j.choose (k+r+1)*(k+r+1)) := by ring
    _ = (j.choose (k-r)*(k-r))*(j.choose (k+r)*(j-k-r)) := by rw [h1',h2']
    _ = _ := by ring

/-- The same exact recurrence for rational normalized exchange weights. -/
theorem normalized_exchange_step {j k r : ℕ} (hrk : r<k) (hrj : k+r<j) :
    normalizedExchange j k (r+1)=normalizedExchange j k r*
      (((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ))/(((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ)) := by
  have hp : 0<j.choose k := Nat.choose_pos (by omega)
  have hpq : (j.choose k:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt hp)
  have hd1 : ((k+r+1:ℕ):ℚ)≠0 := by positivity
  have hd2 : ((j-k+r+1:ℕ):ℚ)≠0 := by positivity
  have he := choose_exchange_recurrence hrk hrj
  have heq : (exchangeTerm j k (r+1):ℚ)*((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ) =
      (exchangeTerm j k r:ℚ)*((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ) := by exact_mod_cast he
  dsimp [normalizedExchange]
  field_simp [hpq,hd1,hd2]
  nlinarith only [heq]

/-- Every exchange term in a band with h²≤v retains at least 1-r²/v. -/
theorem choose_exchange_deficit {j k h r : ℕ} (hk : 0<k) (hkj : k<j)
    (hhk : h<k) (hhj : k+h<j)
    (hh : h^2*j≤k*(j-k)) (hr : r≤h) :
    1-(r:ℚ)^2/(((k:ℚ)*(j-k:ℕ))/j)≤normalizedExchange j k r := by
  let v : ℚ := (k:ℚ)*(j-k:ℕ)/j
  have hj : (0:ℚ)<j := by exact_mod_cast (show 0<j by omega)
  have hkp : (0:ℚ)<k := by exact_mod_cast hk
  have hlp : (0:ℚ)<(j-k:ℕ) := by exact_mod_cast (show 0<j-k by omega)
  have hv : 0<v := div_pos (mul_pos hkp hlp) hj
  have hhv : (h:ℚ)^2≤v := by
    apply (le_div_iff₀ hj).2
    exact_mod_cast hh
  have hp : 0<j.choose k := Nat.choose_pos hkj.le
  have h0 : normalizedExchange j k 0=1 := by
    simp [normalizedExchange,exchangeTerm,pow_two,show (j.choose k:ℚ)≠0 by exact_mod_cast (Nat.ne_of_gt hp)]
  have hstep : ∀ s<h, (1-(2*(s:ℚ)+1)/v)*normalizedExchange j k s ≤ normalizedExchange j k (s+1) := by
    intro s hs
    have hsk : s<k := by omega
    have hsj : k+s<j := by omega
    have hpos : 0≤normalizedExchange j k s := by exact div_nonneg (Nat.cast_nonneg _) (sq_nonneg _)
    have hlocal := exchange_factor_lower hkp hlp (show (0:ℚ)≤s by positivity)
    have hv_inv : 1/(k:ℚ)+1/(j-k:ℕ)=1/v := by
      dsimp [v]
      have hcast : (j-k:ℕ)+(k:ℚ)=(j:ℚ) := by exact_mod_cast (Nat.sub_add_cancel hkj.le)
      field_simp
      nlinarith only [hcast]
    rw [hv_inv] at hlocal
    have hm := mul_le_mul_of_nonneg_left hlocal hpos
    have hrec := normalized_exchange_step hsk hsj
    rw [hrec]
    have hkcast : ((k-s:ℕ):ℚ)=(k:ℚ)-s := by exact Nat.cast_sub hsk.le
    have hlcast : ((j-k-s:ℕ):ℚ)=(j-k:ℕ)-s := by exact Nat.cast_sub (show s≤j-k by omega)
    simp only [Nat.cast_add,Nat.cast_one,hkcast,hlcast]
    simpa [div_eq_mul_inv,mul_assoc,mul_comm,mul_left_comm] using hm
  exact quadratic_deficit hv hhv h0 hstep r hr

#print axioms choose_exchange_recurrence
#print axioms normalized_exchange_step
#print axioms choose_exchange_deficit
end WindmillExchangeCounting
