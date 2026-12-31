import GapConditionCayley
import Mathlib.Algebra.BigOperators.Fin

namespace WindmillSkewObstruction
open WindmillCayleyExchange WindmillCentralCayley

/-- Exact three-coordinate exchange; all factors come from adjacent binomial recurrences. -/
theorem three_exchange_ratio {j k : ℕ} (hk : 2≤k) (hkj : k<j) :
    ((j.choose (k-2):ℚ)*(j.choose (k+1):ℚ)^2)/(j.choose k:ℚ)^3=
      (k:ℚ)*((k:ℚ)-1)*((j:ℚ)-k)^2/
        (((k:ℚ)+1)^2*((j:ℚ)-k+1)*((j:ℚ)-k+2)) := by
  have h1:=Nat.choose_succ_right_eq j (k-1)
  have h2:=Nat.choose_succ_right_eq j (k-2)
  have h3:=Nat.choose_succ_right_eq j k
  have n1 : k-1+1=k := by omega
  have n2 : k-2+1=k-1 := by omega
  have d1 : j-(k-1)=j-k+1 := by omega
  have d2 : j-(k-2)=j-k+2 := by omega
  rw [n1,d1] at h1
  rw [n2,d2] at h2
  have h1q : (j.choose k:ℚ)*(k:ℚ)=(j.choose (k-1):ℚ)*((j:ℚ)-k+1) := by
    have hh : (j.choose k:ℚ)*((k:ℕ):ℚ)=(j.choose (k-1):ℚ)*((j-k+1:ℕ):ℚ) := by exact_mod_cast h1
    simpa only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hkj.le] using hh
  have h2q : (j.choose (k-1):ℚ)*((k:ℚ)-1)=(j.choose (k-2):ℚ)*((j:ℚ)-k+2) := by
    have hh : (j.choose (k-1):ℚ)*((k-1:ℕ):ℚ)=(j.choose (k-2):ℚ)*((j-k+2:ℕ):ℚ) := by exact_mod_cast h2
    simpa only [Nat.cast_add,Nat.cast_ofNat,Nat.cast_one,Nat.cast_sub hkj.le,Nat.cast_sub (show 1≤k by omega)] using hh
  have h3q : (j.choose (k+1):ℚ)*((k:ℚ)+1)=(j.choose k:ℚ)*((j:ℚ)-k) := by
    have hh : (j.choose (k+1):ℚ)*((k+1:ℕ):ℚ)=(j.choose k:ℚ)*((j-k:ℕ):ℚ) := by exact_mod_cast h3
    simpa only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hkj.le] using hh
  have hdown : (j.choose (k-2):ℚ)*((j:ℚ)-k+1)*((j:ℚ)-k+2)=
      (j.choose k:ℚ)*(k:ℚ)*((k:ℚ)-1) := by
    calc
      _=((j.choose (k-2):ℚ)*((j:ℚ)-k+2))*((j:ℚ)-k+1) := by ring
      _=((j.choose (k-1):ℚ)*((k:ℚ)-1))*((j:ℚ)-k+1) := by rw [h2q]
      _=((j.choose (k-1):ℚ)*((j:ℚ)-k+1))*((k:ℚ)-1) := by ring
      _=_ := by rw [←h1q]
  have heq : (j.choose (k-2):ℚ)*(j.choose (k+1):ℚ)^2*
      (((k:ℚ)+1)^2*((j:ℚ)-k+1)*((j:ℚ)-k+2))=
      (j.choose k:ℚ)^3*((k:ℚ)*((k:ℚ)-1)*((j:ℚ)-k)^2) := by
    calc
      _=((j.choose (k-2):ℚ)*((j:ℚ)-k+1)*((j:ℚ)-k+2))*
        ((j.choose (k+1):ℚ)*((k:ℚ)+1))^2 := by ring
      _=_ := by rw [hdown,h3q];ring
  have hp : (j.choose k:ℚ)≠0 := by exact_mod_cast Nat.ne_of_gt (Nat.choose_pos hkj.le)
  have hkp : (k:ℚ)+1≠0 := by positivity
  have hkjq : (k:ℚ)<j := by exact_mod_cast hkj
  have h1p : (j:ℚ)-k+1≠0 := by linarith
  have h2p : (j:ℚ)-k+2≠0 := by linarith
  apply (div_eq_div_iff (pow_ne_zero 3 hp) (mul_ne_zero (mul_ne_zero (pow_ne_zero 2 hkp) h1p) h2p)).2
  simpa only [mul_comm] using heq

theorem rational_family (k : ℚ) (hk : 8≤k) :
    k*(k-1)*(2*k)^2/((k+1)^2*(2*k+1)*(2*k+2))<
      (2*k^2-3*k-1)/(2*k^2+6*k+2) := by
  have ht : 0≤k-8 := by linarith
  have hp : 0<2*k^3-14*k^2-10*k-2 := by
    have he : 2*k^3-14*k^2-10*k-2=2*(k-8)^3+34*(k-8)^2+150*(k-8)+46 := by ring
    rw [he]
    positivity
  have hden1 : 0<(k+1)^2*(2*k+1)*(2*k+2) := by positivity
  have hden2 : 0<2*k^2+6*k+2 := by positivity
  have hid : (2*k^2-3*k-1)/(2*k^2+6*k+2)-k*(k-1)*(2*k)^2/((k+1)^2*(2*k+1)*(2*k+2))=
      (3*k+1)*(2*k^3-14*k^2-10*k-2)/
        (((k+1)^2*(2*k+1)*(2*k+2))*(2*k^2+6*k+2)) := by
    field_simp
    ring
  have hpos : 0<(3*k+1)*(2*k^3-14*k^2-10*k-2)/
      (((k+1)^2*(2*k+1)*(2*k+2))*(2*k^2+6*k+2)) :=
    div_pos (mul_pos (by positivity) hp) (mul_pos hden1 hden2)
  linarith only [hid,hpos]

/-- An infinite family of actual binomial counterexamples, not just a polynomial surrogate. -/
theorem infinite_skew_family (k : ℕ) (hk : 8≤k) :
    (((3*k).choose (k-2):ℚ)*((3*k).choose (k+1):ℚ)^2)/((3*k).choose k:ℚ)^3<
      cayley (centralD (3*k) k) ((((3*k:ℕ):ℚ)+1)*3) := by
  have hkj : k<3*k := by omega
  rw [three_exchange_ratio (by omega) hkj]
  have hkq : (8:ℚ)≤k := by exact_mod_cast hk
  have hr:=rational_family (k:ℚ) hkq
  have hD : centralD (3*k) k=4*(k:ℚ)^2+3*k+1 := by
    unfold centralD
    rw [Nat.cast_sub (show k≤3*k by omega)]
    push_cast
    ring
  rw [hD]
  push_cast
  have he : cayley (4*(k:ℚ)^2+3*k+1) ((3*k+1)*3)=
      (2*(k:ℚ)^2-3*k-1)/(2*k^2+6*k+2) := by
    unfold cayley
    field_simp
    ring
  rw [he]
  convert hr using 1
  ring

theorem rational_offset_eight (k : ℚ) (hk : 7≤k) :
    k*(k-1)*(k+8)^2/((k+1)^2*(k+9)*(k+10))<
      (k^2+6*k-9)/(k^2+12*k+18) := by
  have hden1 : 0<(k+1)^2*(k+9)*(k+10) := by positivity
  have hden2 : 0<k^2+12*k+18 := by positivity
  have hid : (k^2+6*k-9)/(k^2+12*k+18)-k*(k-1)*(k+8)^2/((k+1)^2*(k+9)*(k+10))=
      (k-6)*(k+15)*(2*k+9)/(((k+1)^2*(k+9)*(k+10))*(k^2+12*k+18)) := by
    field_simp
    ring
  have hp : 0<(k-6)*(k+15)*(2*k+9)/(((k+1)^2*(k+9)*(k+10))*(k^2+12*k+18)) :=
    div_pos (mul_pos (mul_pos (by linarith) (by positivity)) (by positivity)) (mul_pos hden1 hden2)
  linarith only [hid,hp]

/-- The constant seven in a universal integer band cannot be replaced by eight. -/
theorem sharp_band_failure (k : ℕ) (hk : 7≤k) :
    (((2*k+8).choose (k-2):ℚ)*((2*k+8).choose (k+1):ℚ)^2)/((2*k+8).choose k:ℚ)^3<
      cayley (centralD (2*k+8) k) ((((2*k+8:ℕ):ℚ)+1)*3) := by
  have hkj : k<2*k+8 := by omega
  rw [three_exchange_ratio (by omega) hkj]
  have hkq : (7:ℚ)≤k := by exact_mod_cast hk
  have hr:=rational_offset_eight (k:ℚ) hkq
  have hD : centralD (2*k+8) k=2*(k:ℚ)^2+18*k+9 := by
    unfold centralD
    rw [Nat.cast_sub (show k≤2*k+8 by omega)]
    push_cast
    ring
  rw [hD]
  push_cast
  have he : cayley (2*(k:ℚ)^2+18*k+9) ((2*k+8+1)*3)=
      ((k:ℚ)^2+6*k-9)/(k^2+12*k+18) := by
    unfold cayley
    field_simp
    ring
  rw [he]
  convert hr using 1
  ring

theorem three_cayley_defect (a b : ℚ) (ha : 0<a) (hb : 0<b) :
    a*(a-1)*b^2/((a+1)^2*(b+1)*(b+2))-
      cayley (2*a*b+a+b+1) (3*(a+b+1))=
      (a+b+1)*(3*(a+b+1)^2-(2*a*b+a+b+1)*(b-a-1))/
        (((a+1)^2*(b+1)*(b+2))*((2*a*b+a+b+1)+3*(a+b+1))) := by
  have hp : 0<(a+1)^2*(b+1)*(b+2) := by positivity
  have hd : 0<(2*a*b+a+b+1)+3*(a+b+1) := by positivity
  unfold cayley
  field_simp
  ring

/-- In the lower half, failure of the parameter criterion is already witnessed in dimension three. -/
theorem general_skew_failure {j k : ℕ} (hk : 2≤k) (hkj : k<j) (hlower : 2*k≤j)
    (hbad : ¬WindmillGapCondition.gapCondition j k) :
    ((j.choose (k-2):ℚ)*(j.choose (k+1):ℚ)^2)/(j.choose k:ℚ)^3<
      cayley (centralD j k) (((j:ℚ)+1)*3) := by
  rw [three_exchange_ratio hk hkj]
  have hA : (0:ℚ)<k := by exact_mod_cast (show 0<k by omega)
  have hB : (0:ℚ)<(j:ℚ)-k := by
    have hh : (k:ℚ)<j := by exact_mod_cast hkj
    linarith
  have hid:=three_cayley_defect (k:ℚ) ((j:ℚ)-k) hA hB
  have hN : (k:ℚ)+((j:ℚ)-k)+1=(j:ℚ)+1 := by ring
  have hD : 2*(k:ℚ)*((j:ℚ)-k)+(k:ℚ)+((j:ℚ)-k)+1=centralD j k := by
    unfold centralD
    rw [Nat.cast_sub hkj.le]
    ring
  have hd : ((j:ℚ)-k)-(k:ℚ)-1=(j:ℚ)-2*k-1 := by ring
  rw [hN,hD,hd] at hid
  have hh : (0:ℚ)≤(j:ℚ)-2*k := by
    have h : (2:ℚ)*k≤j := by exact_mod_cast hlower
    linarith
  unfold WindmillGapCondition.gapCondition at hbad
  rw [abs_of_nonneg hh] at hbad
  have hnegative : 3*((j:ℚ)+1)^2-centralD j k*((j:ℚ)-2*k-1)<0 := by linarith
  have hP : 0<((k:ℚ)+1)^2*((j:ℚ)-k+1)*((j:ℚ)-k+2) := by positivity
  have hDpos : 0<centralD j k := by unfold centralD;positivity
  have hden : 0<centralD j k+3*((j:ℚ)+1) := by positivity
  have hneg : ((j:ℚ)+1)*(3*((j:ℚ)+1)^2-centralD j k*((j:ℚ)-2*k-1))/
      ((((k:ℚ)+1)^2*((j:ℚ)-k+1)*((j:ℚ)-k+2))*(centralD j k+3*((j:ℚ)+1)))<0 :=
    by
      rw [div_eq_mul_inv]
      exact mul_neg_of_pos_of_neg (by positivity) hnegative |> fun hnum =>
        mul_neg_of_neg_of_pos hnum (inv_pos.mpr (mul_pos hP hden))
  rw [mul_comm ((j:ℚ)+1) 3]
  linarith only [hid,hneg]

/-- The parameter criterion must be non-strict: a non-unit boundary state attains equality. -/
theorem boundary_nonunit_equality :
    (((20:ℕ).choose 4:ℚ)*((20:ℕ).choose 7:ℚ)^2)/((20:ℕ).choose 6:ℚ)^3=
      cayley (centralD 20 6) (21*3) := by
  rw [three_exchange_ratio (j:=20) (k:=6) (by norm_num) (by norm_num)]
  norm_num [cayley,centralD]

def testVector : Fin 3→ℤ := fun c => if c=0 then -2 else 1

theorem test_sum : (∑ c,testVector c)=0 := by
  norm_num [testVector,Fin.sum_univ_succ]

theorem test_energy : WindmillZeroSumTransport.energy testVector=3 := by
  norm_num [WindmillZeroSumTransport.energy,testVector,Fin.sum_univ_succ]

theorem test_legal {j k : ℕ} (hk : 2≤k) (hkj : k<j) :
    WindmillZeroSumBinomial.legal j k testVector := by
  intro c
  by_cases hc : c=0
  · simp only [testVector,if_pos hc]
    omega
  · simp only [testVector,if_neg hc]
    omega

theorem test_weight {j k : ℕ} (hk : 2≤k) :
    WindmillZeroSumBinomial.weight j k testVector=
      ((j.choose (k-2):ℚ)*(j.choose (k+1):ℚ)^2)/(j.choose k:ℚ)^3 := by
  have hm : ((k:ℤ)+(-2)).toNat=k-2 := by omega
  have hp : ((k:ℤ)+1).toNat=k+1 := by omega
  simp [WindmillZeroSumBinomial.weight,WindmillZeroSumBinomial.cell,testVector,Fin.prod_univ_succ,hm,hp,pow_two]

/-- The explicit dimension-three test is exactly equivalent to the numeric parameter condition. -/
theorem gap_condition_iff_test {j k : ℕ} (hk : 2≤k) (hkj : k<j) (hlower : 2*k≤j) :
    WindmillGapCondition.gapCondition j k ↔
      cayley (centralD j k) (((j:ℚ)+1)*3)≤
        ((j.choose (k-2):ℚ)*(j.choose (k+1):ℚ)^2)/(j.choose k:ℚ)^3 := by
  constructor
  · intro hcondition
    have hh:=WindmillGapCondition.gap_condition_bound (show 0<k by omega) hkj hcondition
      testVector test_sum (test_legal hk hkj)
    rwa [test_energy,test_weight hk] at hh
  · intro hh
    by_contra hb
    have hbad:=general_skew_failure hk hkj hlower hb
    linarith

/-- Exact all-dimension characterization in the lower half, with the original legal integer vectors. -/
theorem gap_condition_iff_all_dimensions {j k : ℕ} (hk : 2≤k) (hkj : k<j) (hlower : 2*k≤j) :
    WindmillGapCondition.gapCondition j k ↔
      ∀ q (z : Fin q→ℤ),(∑ c,z c)=0 → WindmillZeroSumBinomial.legal j k z →
        cayley (centralD j k) (((j:ℚ)+1)*WindmillZeroSumTransport.energy z)≤
          WindmillZeroSumBinomial.weight j k z := by
  constructor
  · intro hc q z hsum hlegal
    exact WindmillGapCondition.gap_condition_bound (show 0<k by omega) hkj hc z hsum hlegal
  · intro H
    apply (gap_condition_iff_test hk hkj hlower).2
    have hh:=H 3 testVector test_sum (test_legal hk hkj)
    rwa [test_energy,test_weight hk] at hh

theorem edge_column_condition (j : ℕ) (hj : 2≤j) :
    WindmillGapCondition.gapCondition j 1 := by
  have hjq : (2:ℚ)≤j := by exact_mod_cast hj
  unfold WindmillGapCondition.gapCondition centralD
  simp only [Nat.cast_one]
  rw [Nat.cast_sub (show 1≤j by omega)]
  norm_num only [Nat.cast_one]
  rw [abs_of_nonneg (show (0:ℚ)≤(j:ℚ)-2 by linarith)]
  nlinarith

/-- All positive lower-half columns, including the unexceptional edge column. -/
theorem all_lower_columns_iff {j k : ℕ} (hk : 0<k) (hkj : k<j) (hlower : 2*k≤j) :
    WindmillGapCondition.gapCondition j k ↔
      ∀ q (z : Fin q→ℤ),(∑ c,z c)=0 → WindmillZeroSumBinomial.legal j k z →
        cayley (centralD j k) (((j:ℚ)+1)*WindmillZeroSumTransport.energy z)≤
          WindmillZeroSumBinomial.weight j k z := by
  by_cases h1 : k=1
  · subst k
    constructor
    · intro hc q z hsum hlegal
      exact WindmillGapCondition.gap_condition_bound (by omega) hkj hc z hsum hlegal
    · intro _
      exact edge_column_condition j (by omega)
  · exact gap_condition_iff_all_dimensions (by omega) hkj hlower

#print axioms three_exchange_ratio
#print axioms rational_family
#print axioms infinite_skew_family
#print axioms rational_offset_eight
#print axioms sharp_band_failure
#print axioms three_cayley_defect
#print axioms general_skew_failure
#print axioms boundary_nonunit_equality
#print axioms test_sum
#print axioms test_energy
#print axioms test_legal
#print axioms test_weight
#print axioms gap_condition_iff_test
#print axioms gap_condition_iff_all_dimensions
#print axioms edge_column_condition
#print axioms all_lower_columns_iff
end WindmillSkewObstruction
