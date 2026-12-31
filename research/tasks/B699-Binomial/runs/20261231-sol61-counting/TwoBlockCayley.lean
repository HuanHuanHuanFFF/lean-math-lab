import CentralCayley

namespace WindmillTwoBlockCayley
open Finset WindmillCayleyExchange WindmillExchangeCounting WindmillCentralCayley

/-- Equal and opposite displacements remove the skew-base obstruction. -/
theorem paired_local {a b t : ℚ} (ha : 0<a) (hb : 0<b) (ht : 0≤t) :
    cayley (2*a*b+a+b+1) ((a+b+1)*(2*t+1))≤
      ((b-t)*(a-t))/((a+t+1)*(b+t+1)) := by
  let D:=2*a*b+a+b+1
  let E:=(a+b+1)*(2*t+1)
  have hD : 0<D := by dsimp [D]; positivity
  have hE : 0≤E := by dsimp [E]; positivity
  have hp : 0<(a+t+1)*(b+t+1) := by positivity
  have hd : 0<D+E := by linarith
  have he : ((b-t)*(a-t))/((a+t+1)*(b+t+1))-cayley D E=
      E*(2*t*(t+1))/(((a+t+1)*(b+t+1))*(D+E)) := by
    dsimp [D,E,cayley]
    field_simp
    ring
  have hh : 0≤E*(2*t*(t+1))/(((a+t+1)*(b+t+1))*(D+E)) := by
    apply div_nonneg
    · positivity
    · exact (mul_pos hp hd).le
  dsimp [D,E] at he
  linarith only [he,hh]

theorem normalized_nonneg (j k r : ℕ) : 0≤normalizedExchange j k r := by
  unfold normalizedExchange
  exact div_nonneg (Nat.cast_nonneg _) (sq_nonneg _)

/-- The same energy-rational formula is valid on every two-block column, not just the center. -/
theorem two_block_cayley {j k r : ℕ} (hk : 0<k) (hkj : k<j)
    (hrk : r≤k) (hrj : k+r≤j) :
    cayley (centralD j k) (((j:ℚ)+1)*(r:ℚ)^2)≤normalizedExchange j k r := by
  have hD : 0<centralD j k := by unfold centralD; positivity
  have hN : (0:ℚ)<(j:ℚ)+1 := by positivity
  have hA : (0:ℚ)<k := by exact_mod_cast hk
  have hB : (0:ℚ)<(j-k:ℕ) := by exact_mod_cast (show 0<j-k by omega)
  induction r with
  | zero =>
    have hp : (j.choose k:ℚ)≠0 := by exact_mod_cast Nat.ne_of_gt (Nat.choose_pos hkj.le)
    simp [cayley,normalizedExchange,exchangeTerm,pow_two,hp,ne_of_gt hD]
  | succ r ih =>
    have h1 : r<k := by omega
    have h2 : k+r<j := by omega
    have hind:=ih (by omega) (by omega)
    have hrn : (0:ℚ)≤r := by positivity
    have hnon : 0≤((j:ℚ)+1)*(r:ℚ)^2 := by positivity
    have htotal : 0≤((j:ℚ)+1)*((r+1:ℕ):ℚ)^2 := by positivity
    by_cases hbig : centralD j k≤((j:ℚ)+1)*((r+1:ℕ):ℚ)^2
    · have hh : centralD j k-((j:ℚ)+1)*((r+1:ℕ):ℚ)^2≤0 := by linarith
      exact (div_nonpos_of_nonpos_of_nonneg hh (by positivity)).trans (normalized_nonneg j k (r+1))
    · let F : ℚ := (((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ))/(((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ))
      have hFn : 0≤F := by
        dsimp [F]
        exact div_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
          (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      have hf:=paired_local hA hB hrn
      have hDc : 2*(k:ℚ)*(j-k:ℕ)+(k:ℚ)+(j-k:ℕ)+1=centralD j k := by
        dsimp [centralD];rw [Nat.cast_sub hkj.le];ring
      have hNc : ((k:ℚ)+(j-k:ℕ)+1)*(2*r+1)=((j:ℚ)+1)*(2*r+1) := by
        rw [Nat.cast_sub hkj.le];ring
      rw [hDc,hNc] at hf
      have hF : F=(((j-k:ℕ):ℚ)-r)*((k:ℚ)-r)/(((k:ℚ)+r+1)*((j-k:ℕ)+r+1)) := by
        dsimp [F]
        rw [Nat.cast_sub h1.le,Nat.cast_sub (show r≤j-k by omega)]
        push_cast
        ring
      rw [←hF] at hf
      have hsmall : ((j:ℚ)+1)*(r:ℚ)^2≤centralD j k := by
        have hs : (r:ℚ)^2≤((r+1:ℕ):ℚ)^2 := by push_cast; nlinarith
        have hm:=mul_le_mul_of_nonneg_left hs hN.le
        linarith
      have hcpos : 0≤cayley (centralD j k) (((j:ℚ)+1)*(r:ℚ)^2) :=
        div_nonneg (sub_nonneg.mpr hsmall) (by positivity)
      have hc:=cayley_mul (centralD j k) (((j:ℚ)+1)*(r:ℚ)^2)
        (((j:ℚ)+1)*(2*r+1)) hD hnon (by positivity)
      have hs : ((j:ℚ)+1)*(r:ℚ)^2+((j:ℚ)+1)*(2*r+1)=((j:ℚ)+1)*((r+1:ℕ):ℚ)^2 := by push_cast;ring
      rw [hs] at hc
      calc
        cayley (centralD j k) (((j:ℚ)+1)*((r+1:ℕ):ℚ)^2)≤
            cayley (centralD j k) (((j:ℚ)+1)*(r:ℚ)^2)*cayley (centralD j k) (((j:ℚ)+1)*(2*r+1)) := hc
        _≤cayley (centralD j k) (((j:ℚ)+1)*(r:ℚ)^2)*F := mul_le_mul_of_nonneg_left hf hcpos
        _≤normalizedExchange j k r*F := mul_le_mul_of_nonneg_right hind hFn
        _=normalizedExchange j k (r+1) := by
          rw [normalized_exchange_step h1 h2]
          dsimp [F]
          ring

#print axioms paired_local
#print axioms normalized_nonneg
#print axioms two_block_cayley
end WindmillTwoBlockCayley
