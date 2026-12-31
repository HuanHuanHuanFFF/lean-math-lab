import ZeroSumBinomial

namespace WindmillEqualityCases
open Finset WindmillZeroSumTransport WindmillZeroSumBinomial
variable {q j k : ℕ}

/-- Zero positive mass and zero total force the zero vector. -/
theorem rank_zero {z : Fin q→ℤ} (hs : (∑ c,z c)=0) (hr : rank z=0) : z=0 := by
  by_contra hz
  obtain ⟨a,b,ha,hb⟩ := positive_negative hs hz
  have hle : z a≤mass z := by
    have h : max (z a) 0≤mass z :=
      Finset.single_le_sum (fun c _ => le_max_right (z c) 0) (mem_univ a)
    exact (le_max_left _ _).trans h
  have hm := mass_nonneg z
  unfold rank at hr
  omega

/-- The squared norm is positive on every nonzero integer vector. -/
theorem energy_pos {z : Fin q→ℤ} (hz : z≠0) : 0<energy z := by
  have hn := energy_nonneg z
  by_contra! he
  have hsum : (∑ c,(z c:ℚ)^2)=0 := by unfold energy at he hn; linarith
  apply hz
  funext c
  have hle : (z c:ℚ)^2≤(∑ d,(z d:ℚ)^2) :=
    Finset.single_le_sum (fun d _ => sq_nonneg (z d:ℚ)) (mem_univ c)
  rw [hsum] at hle
  have hq : (z c:ℚ)=0 := by nlinarith only [hle,sq_nonneg (z c:ℚ)]
  have hi : z c=0 := by exact_mod_cast hq
  exact hi

/-- More than a single unit exchange makes the sharp quadratic inequality strict. -/
theorem strict_of_two_moves (hk : 0<k) (hkj : k<j) {z : Fin q→ℤ}
    (hs : (∑ c,z c)=0) (hz : legal j k z) (hr : 2≤rank z) :
    1-sharpC j k*energy z<weight j k z := by
  have hnz : z≠0 := by intro he; simp [he,rank,mass] at hr
  obtain ⟨a,b,ha,hb⟩ := positive_negative hs hnz
  have hp : legal j k (predecessor z a b) :=
    predecessor_legal (by omega) (by omega) hz ha hb
  have hps : (∑ c,predecessor z a b c)=0 := (predecessor_sum ha hb).trans hs
  have hm := predecessor_mass ha hb
  have hpm := mass_nonneg (predecessor z a b)
  have hzn : predecessor z a b≠0 := by
    intro he
    have he0 : mass (predecessor z a b)=0 := by simp [he,mass]
    unfold rank at hr
    omega
  have hEpos := energy_pos hzn
  have hbound := sharp_zero_sum_bound hk hkj (predecessor z a b) hps hp
  obtain ⟨F,hFn,hFlt,hFw,hdef⟩ := local_factor_strict hk hkj hz ha hb
  have hC : 0<sharpC j k := by
    unfold sharpC
    apply div_pos
    · exact_mod_cast (show 0<j+1 by omega)
    · exact mul_pos (by exact_mod_cast (show 0<k+1 by omega))
        (by exact_mod_cast (show 0<j-k+1 by omega))
  have hcross : 0<(sharpC j k*energy (predecessor z a b))*(1-F) :=
    mul_pos (mul_pos hC hEpos) (sub_pos.mpr hFlt)
  have hE := predecessor_energy ha hb
  have hstep : 1-sharpC j k*energy z<F*(1-sharpC j k*energy (predecessor z a b)) := by
    rw [hE]
    nlinarith only [hdef,hcross]
  calc
    1-sharpC j k*energy z<F*(1-sharpC j k*energy (predecessor z a b)) := hstep
    _≤F*weight j k (predecessor z a b) := mul_le_mul_of_nonneg_left hbound hFn
    _=weight j k z := hFw.symm

/-- Rank zero or one attains the global lower bound exactly. -/
theorem equality_of_at_most_one_move (hk : 0<k) (hkj : k<j) {z : Fin q→ℤ}
    (hs : (∑ c,z c)=0) (hz : legal j k z) (hr : rank z≤1) :
    weight j k z=1-sharpC j k*energy z := by
  by_cases he : z=0
  · simp [he,energy,weight_zero hkj.le]
  obtain ⟨a,b,ha,hb⟩ := positive_negative hs he
  have hp0 : predecessor z a b=0 := by
    have hl := predecessor_rank_lt ha hb
    exact rank_zero ((predecessor_sum ha hb).trans hs) (by omega)
  have hab : a≠b := by intro h; rw [h] at ha; omega
  have hpa := congrFun hp0 a
  have hpb := congrFun hp0 b
  simp only [predecessor,Function.update_of_ne hab,Function.update_self,Pi.zero_apply] at hpa
  simp only [predecessor,Function.update_self,Pi.zero_apply] at hpb
  have hza : z a=1 := by omega
  have hzb : z b= -1 := by omega
  have hE := predecessor_energy ha hb
  have hE1 : energy z=1 := by rw [hp0,hza,hzb] at hE; simpa [energy] using hE
  have hW := weight_predecessor hk hkj hz ha hb
  rw [hp0,hza,hzb,weight_zero hkj.le] at hW
  have hkm : ((k:ℤ)+(-1)).toNat=k-1 := by omega
  have hkp : ((k:ℤ)+1).toNat=k+1 := by omega
  have hmid : ((k:ℤ)+0).toNat=k := by omega
  have hx : 1≤k+1 := by omega
  have hxj : k+1≤j := by omega
  have hyj : k-1<j := by omega
  have hratio := WindmillProductTransfer.pair_transfer_ratio hx hxj hyj
  have h1 : k+1-1=k := by omega
  have h2 : k-1+1=k := by omega
  have h3 : j-(k+1)+1=j-k := by omega
  have h4 : j-(k-1)=j-k+1 := by omega
  rw [h1,h2,h3,h4] at hratio
  have hA : (0:ℚ)<k := by exact_mod_cast hk
  have hB : (0:ℚ)<(j-k:ℕ) := by exact_mod_cast (show 0<j-k by omega)
  have hid := WindmillSharpExchange.first_exchange_exact hA hB
  have hscalar : ((j-k:ℕ):ℚ)*(k:ℚ)/(((k+1:ℕ):ℚ)*((j-k+1:ℕ):ℚ))=1-sharpC j k := by
    dsimp [sharpC]
    simp only [Nat.cast_add,Nat.cast_one] at *
    have hj : (j:ℚ)=(k:ℚ)+((j-k:ℕ):ℚ) := by exact_mod_cast (show j=k+(j-k) by omega)
    rw [hj]
    exact hid
  rw [hE1]
  simp only [mul_one]
  rw [← hscalar,← hratio]
  simpa [cell,hkm,hkp,hmid] using hW

/-- Complete equality characterization, including degenerate zero-dimensional vectors. -/
theorem equality_iff_at_most_one_move (hk : 0<k) (hkj : k<j) {z : Fin q→ℤ}
    (hs : (∑ c,z c)=0) (hz : legal j k z) :
    weight j k z=1-sharpC j k*energy z ↔ rank z≤1 := by
  constructor
  · intro he
    by_contra! hr
    have hlt := strict_of_two_moves hk hkj hs hz (by omega)
    linarith
  · exact equality_of_at_most_one_move hk hkj hs hz

/-- The nonlinear upgrade already fails in the two-coordinate case with a positive linear bound. -/
theorem pair_exponential_upgrade_failure :
    (0:ℚ)<1-4*(5/21:ℚ) ∧
    (((14:ℕ).choose 4:ℚ)*((14:ℕ).choose 8:ℚ))/((14:ℕ).choose 6:ℚ)^2 = (1/3:ℚ) ∧
    (1/3:ℚ)<(1-(5/21:ℚ))^4 := by norm_num [Nat.choose]

#print axioms rank_zero
#print axioms energy_pos
#print axioms strict_of_two_moves
#print axioms equality_of_at_most_one_move
#print axioms equality_iff_at_most_one_move
#print axioms pair_exponential_upgrade_failure
end WindmillEqualityCases
