import Mathlib.Analysis.MeanInequalities
import FactorialCriterion

namespace WindmillVarianceRefinement
open Finset
noncomputable section

theorem product_le_mean_pow {i : ℕ} (hi : 0 < i) (f : ℕ→ℝ)
    (hf : ∀ r∈range i,0≤f r) :
    (∏ r ∈ range i,f r)≤((∑ r ∈ range i,f r)/(i:ℝ))^i := by
  have hiR : (0:ℝ)< i := by exact_mod_cast hi
  have hm := Real.geom_mean_le_arith_mean (range i) (fun _ => 1) f
    (by intros; norm_num) (by simpa using hiR) hf
  simp only [Real.rpow_one,sum_const,card_range,nsmul_eq_mul,mul_one,one_mul] at hm
  have hp : 0≤(∏ r ∈ range i,f r) := prod_nonneg hf
  have h := pow_le_pow_left₀ (Real.rpow_nonneg hp _) hm i
  rw [← Real.rpow_mul_natCast hp,inv_mul_cancel₀ (ne_of_gt hiR),Real.rpow_one] at h
  exact h

theorem reflect_product (f : ℕ→ℝ) (i : ℕ) :
    (∏ r ∈ range i,f (i-1-r))=∏ r ∈ range i,f r := by
  apply prod_bij (fun r _ => i-1-r)
  · intro r hr; simp only [mem_range] at *; omega
  · intro r hr s hs h; simp only [mem_range] at hr hs; omega
  · intro s hs
    refine ⟨i-1-s,?_,?_⟩ <;> simp only [mem_range] at * <;> omega
  · intro _ _; rfl

theorem sum_linear (i : ℕ) : (∑ r ∈ range i,(r:ℝ))=(i:ℝ)*(i-1)/2 := by
  induction i with
  | zero => norm_num
  | succ i ih => rw [sum_range_succ,ih]; push_cast; ring

theorem sum_square (i : ℕ) : (∑ r ∈ range i,(r:ℝ)^2)=(i:ℝ)*(i-1)*(2*i-1)/6 := by
  induction i with
  | zero => norm_num
  | succ i ih => rw [sum_range_succ,ih]; push_cast; ring

def factor (j r : ℕ) : ℝ := (j-r:ℕ)
def pairMean (j i : ℕ) : ℝ := (j:ℝ)*(j-i+1)+((i:ℝ)-1)*(i-2)/6

theorem factor_product (j i : ℕ) : (∏ r ∈ range i,factor j r)=(j.descFactorial i:ℝ) := by
  rw [Nat.descFactorial_eq_prod_range]
  push_cast
  rfl

theorem pair_sum {j i : ℕ} (_hi : 0 < i) (hij : i≤j) :
    (∑ r ∈ range i,factor j r*factor j (i-1-r))=(i:ℝ)*pairMean j i := by
  have hpoint (r : ℕ) (hr : r∈range i) :
      factor j r*factor j (i-1-r)=
        (j:ℝ)*(j-i+1)+((i:ℝ)-1)*(r:ℝ)-(r:ℝ)^2 := by
    have hr' := mem_range.mp hr
    have hcast : ((i-1-r:ℕ):ℝ)=(i:ℝ)-1-r := by
      exact_mod_cast (show (((i-1-r:ℕ):ℤ))=(i:ℤ)-1-(r:ℤ) by omega)
    unfold factor
    rw [Nat.cast_sub (show r≤j by omega),Nat.cast_sub (show i-1-r≤j by omega),hcast]
    ring
  rw [sum_congr rfl hpoint]
  simp only [sum_sub_distrib,sum_add_distrib,sum_const,card_range,nsmul_eq_mul,← mul_sum]
  rw [sum_linear,sum_square]
  unfold pairMean
  ring

/-- AM-GM applied after reflection retains the exact second moment. -/
theorem variance_product {j i : ℕ} (hi : 0 < i) (hij : i≤j) :
    (j.descFactorial i:ℝ)^2≤(pairMean j i)^i := by
  have hp := product_le_mean_pow hi (fun r => factor j r*factor j (i-1-r)) (by
    intro r _
    exact mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  rw [prod_mul_distrib,reflect_product,factor_product,pair_sum hi hij] at hp
  have hiR : (i:ℝ)≠0 := by exact_mod_cast (show i≠0 by omega)
  simpa [pow_two,mul_div_cancel_left₀ _ hiR] using hp

/-- A simpler reflection identity than the previous fourth-power midpoint bound. -/
theorem variance_pair (a b d : ℝ) (ha : 0≤a) (hb : 0≤b) (hd : 0≤d) :
    (a+b+2*d)^2*a*b≤(a+b)^2*((a+d)*(b+d)) := by
  have h := mul_nonneg (mul_nonneg hd (show 0≤a+b+d by linarith)) (sq_nonneg (a-b))
  nlinarith only [h]

/-- Pairwise normalization compares the two falling-factorial rows. -/
theorem normalized_pair_product {n j i : ℕ} (hi : 0 < i) (hij : i≤j) (hrow : j≤n) :
    ((((2*n-i+1:ℕ):ℝ)^2)^i)*(j.descFactorial i:ℝ)^2≤
      ((((2*j-i+1:ℕ):ℝ)^2)^i)*(n.descFactorial i:ℝ)^2 := by
  let S : ℝ := (2*j-i+1:ℕ)
  let T : ℝ := (2*n-i+1:ℕ)
  have hpoint (r : ℕ) (hr : r∈range i) :
      T^2*factor j r*factor j (i-1-r)≤S^2*(factor n r*factor n (i-1-r)) := by
    have hr' := mem_range.mp hr
    have hS : factor j r+factor j (i-1-r)=S := by
      dsimp [factor,S]
      exact_mod_cast (show (j-r)+(j-(i-1-r))=2*j-i+1 by omega)
    have hT : factor j r+factor j (i-1-r)+2*((n-j:ℕ):ℝ)=T := by
      dsimp [factor,T]
      exact_mod_cast (show (j-r)+(j-(i-1-r))+2*(n-j)=2*n-i+1 by omega)
    have hb1 : factor j r+((n-j:ℕ):ℝ)=factor n r := by
      dsimp [factor]
      exact_mod_cast (show (j-r)+(n-j)=n-r by omega)
    have hb2 : factor j (i-1-r)+((n-j:ℕ):ℝ)=factor n (i-1-r) := by
      dsimp [factor]
      exact_mod_cast (show (j-(i-1-r))+(n-j)=n-(i-1-r) by omega)
    have h := variance_pair (factor j r) (factor j (i-1-r)) ((n-j:ℕ):ℝ)
      (Nat.cast_nonneg _) (Nat.cast_nonneg _) (Nat.cast_nonneg _)
    rw [hT,hS,hb1,hb2] at h
    exact h
  have hprod := Finset.prod_le_prod (s:=range i)
    (f:=fun r => T^2*factor j r*factor j (i-1-r))
    (g:=fun r => S^2*(factor n r*factor n (i-1-r)))
    (by intro r _; exact mul_nonneg (mul_nonneg (sq_nonneg _) (Nat.cast_nonneg _)) (Nat.cast_nonneg _))
    hpoint
  simp only [prod_mul_distrib,prod_const,card_range,reflect_product,factor_product] at hprod
  simpa only [S,T,pow_two,mul_assoc] using hprod

theorem variance_pair_strict (a b d : ℝ) (ha : 0<a) (hb : 0<b) (hd : 0<d) (hne : a≠b) :
    (a+b+2*d)^2*a*b<(a+b)^2*((a+d)*(b+d)) := by
  have h := mul_pos (mul_pos hd (show 0<a+b+d by linarith)) (sq_pos_of_ne_zero (sub_ne_zero.mpr hne))
  nlinarith only [h]

/-- The normalized product is strict when the two rows differ. -/
theorem normalized_pair_product_strict {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j<n) :
    ((((2*n-i+1:ℕ):ℝ)^2)^i)*(j.descFactorial i:ℝ)^2<
      ((((2*j-i+1:ℕ):ℝ)^2)^i)*(n.descFactorial i:ℝ)^2 := by
  let S : ℝ := (2*j-i+1:ℕ)
  let T : ℝ := (2*n-i+1:ℕ)
  have hpoint (r : ℕ) (hr : r∈range i) :
      T^2*factor j r*factor j (i-1-r)≤S^2*(factor n r*factor n (i-1-r)) := by
    have hr' := mem_range.mp hr
    have hS : factor j r+factor j (i-1-r)=S := by
      dsimp [factor,S]
      exact_mod_cast (show (j-r)+(j-(i-1-r))=2*j-i+1 by omega)
    have hT : factor j r+factor j (i-1-r)+2*((n-j:ℕ):ℝ)=T := by
      dsimp [factor,T]
      exact_mod_cast (show (j-r)+(j-(i-1-r))+2*(n-j)=2*n-i+1 by omega)
    have hb1 : factor j r+((n-j:ℕ):ℝ)=factor n r := by
      dsimp [factor]
      exact_mod_cast (show (j-r)+(n-j)=n-r by omega)
    have hb2 : factor j (i-1-r)+((n-j:ℕ):ℝ)=factor n (i-1-r) := by
      dsimp [factor]
      exact_mod_cast (show (j-(i-1-r))+(n-j)=n-(i-1-r) by omega)
    have h := variance_pair (factor j r) (factor j (i-1-r)) ((n-j:ℕ):ℝ)
      (Nat.cast_nonneg _) (Nat.cast_nonneg _) (Nat.cast_nonneg _)
    rw [hT,hS,hb1,hb2] at h
    exact h
  have hpoint0 : T^2*factor j 0*factor j (i-1-0)<S^2*(factor n 0*factor n (i-1-0)) := by
    have hS : factor j 0+factor j (i-1-0)=S := by
      dsimp [factor,S]
      exact_mod_cast (show (j-0)+(j-(i-1-0))=2*j-i+1 by omega)
    have hT : factor j 0+factor j (i-1-0)+2*((n-j:ℕ):ℝ)=T := by
      dsimp [factor,T]
      exact_mod_cast (show (j-0)+(j-(i-1-0))+2*(n-j)=2*n-i+1 by omega)
    have hb1 : factor j 0+((n-j:ℕ):ℝ)=factor n 0 := by
      dsimp [factor]
      exact_mod_cast (show (j-0)+(n-j)=n-0 by omega)
    have hb2 : factor j (i-1-0)+((n-j:ℕ):ℝ)=factor n (i-1-0) := by
      dsimp [factor]
      exact_mod_cast (show (j-(i-1-0))+(n-j)=n-(i-1-0) by omega)
    have ha0 : 0<factor j 0 := by dsimp [factor]; exact_mod_cast (show 0<j-0 by omega)
    have hb0 : 0<factor j (i-1-0) := by dsimp [factor]; exact_mod_cast (show 0<j-(i-1-0) by omega)
    have hd0 : (0:ℝ)<(n-j:ℕ) := by exact_mod_cast (show 0<n-j by omega)
    have hne : factor j 0≠factor j (i-1-0) := by
      dsimp [factor]
      exact_mod_cast (show j-0≠j-(i-1-0) by omega)
    have h := variance_pair_strict (factor j 0) (factor j (i-1-0)) ((n-j:ℕ):ℝ) ha0 hb0 hd0 hne
    rw [hT,hS,hb1,hb2] at h
    exact h
  have hprod := Finset.prod_lt_prod (s:=range i)
    (f:=fun r => T^2*factor j r*factor j (i-1-r))
    (g:=fun r => S^2*(factor n r*factor n (i-1-r)))
    (by
      intro r hr
      have hr' := mem_range.mp hr
      have ha : 0<factor j r := by dsimp [factor]; exact_mod_cast (show 0<j-r by omega)
      have hb : 0<factor j (i-1-r) := by dsimp [factor]; exact_mod_cast (show 0<j-(i-1-r) by omega)
      have ht : 0<T := by dsimp [T]; exact_mod_cast (show 0<2*n-i+1 by omega)
      exact mul_pos (mul_pos (sq_pos_of_pos ht) ha) hb)
    hpoint ⟨0,by simp; omega,hpoint0⟩
  simp only [prod_mul_distrib,prod_const,card_range,reflect_product,factor_product] at hprod
  simpa only [S,T,pow_two,mul_assoc] using hprod

/-- The strict finite variance criterion is fully formalized, independently of roots
and floating-point arithmetic. The paper also discusses a non-strict boundary variant. -/
theorem variance_criterion {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j≤n)
    (hc : ((((2*j-i+1:ℕ):ℝ)^2)^i)*(pairMean j i)^i <
      ((((2*n-i+1:ℕ):ℝ)^2)^i)*(i.factorial:ℝ)^2) :
    (j.choose i)^2<n.choose i := by
  let P : ℝ := (((2*j-i+1:ℕ):ℝ)^2)^i
  let Q : ℝ := (((2*n-i+1:ℕ):ℝ)^2)^i
  let F : ℝ := i.factorial
  let A : ℝ := j.choose i
  let E : ℝ := n.choose i
  have hF : 0<F := by dsimp [F]; exact_mod_cast Nat.factorial_pos i
  have hE : 0<E := by dsimp [E]; exact_mod_cast Nat.choose_pos (hij.trans hrow)
  have hQ : 0<Q := by dsimp [Q]; positivity
  have hP : 0≤P := by dsimp [P]; positivity
  have hnorm := normalized_pair_product (show 0 < i by omega) hij hrow
  have hvar := variance_product (show 0 < i by omega) hij
  rw [Nat.descFactorial_eq_factorial_mul_choose,Nat.descFactorial_eq_factorial_mul_choose] at hnorm
  rw [Nat.descFactorial_eq_factorial_mul_choose] at hvar
  simp only [Nat.cast_mul] at hnorm hvar
  change Q*(F*A)^2≤P*(F*E)^2 at hnorm
  change (F*A)^2≤(pairMean j i)^i at hvar
  change P*(pairMean j i)^i<Q*F^2 at hc
  have hupper : Q*(F*A)^4≤(P*(pairMean j i)^i)*(F*E)^2 := by
    calc
      Q*(F*A)^4=(Q*(F*A)^2)*(F*A)^2 := by ring
      _≤(P*(F*E)^2)*(F*A)^2 := mul_le_mul_of_nonneg_right hnorm (sq_nonneg _)
      _≤(P*(F*E)^2)*(pairMean j i)^i := mul_le_mul_of_nonneg_left hvar (mul_nonneg hP (sq_nonneg _))
      _=(P*(pairMean j i)^i)*(F*E)^2 := by ring
  have hstrict := hupper.trans_lt (mul_lt_mul_of_pos_right hc (sq_pos_of_pos (mul_pos hF hE)))
  by_contra! hn
  have hEA : E≤A^2 := by dsimp [E,A]; exact_mod_cast hn
  have hsq := pow_le_pow_left₀ hE.le hEA 2
  have hpow : E^2≤A^4 := by simpa only [← pow_mul] using hsq
  have hbound := mul_le_mul_of_nonneg_left hpow (mul_nonneg hQ.le (pow_nonneg hF.le 4))
  have heq1 : Q*F^4*A^4=Q*(F*A)^4 := by ring
  have heq2 : Q*F^4*E^2=(Q*F^2)*(F*E)^2 := by ring
  rw [heq1,heq2] at hbound
  exact (not_lt_of_ge hbound) hstrict

theorem pair_mean_identity {j i : ℕ} (hij : i≤j) :
    pairMean j i=(3*((2*j-i+1:ℕ):ℝ)^2-(i:ℝ)^2+1)/12 := by
  have hc : ((2*j-i+1:ℕ):ℝ)=2*(j:ℝ)-i+1 := by
    exact_mod_cast (show (((2*j-i+1:ℕ):ℤ))=2*(j:ℤ)-(i:ℤ)+1 by omega)
  rw [hc]
  unfold pairMean
  ring

/-- Literal integer version of the strict variance-refined sufficient criterion. -/
theorem variance_integer_criterion {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j≤n)
    (hc : (((2*(j:ℤ)-(i:ℤ)+1)^2*(3*(2*(j:ℤ)-(i:ℤ)+1)^2-(i:ℤ)^2+1))^i) <
      (i.factorial:ℤ)^2*(12*(2*(n:ℤ)-(i:ℤ)+1)^2)^i) :
    (j.choose i)^2<n.choose i := by
  apply variance_criterion hi hij hrow
  have hA : ((2*j-i+1:ℕ):ℝ)=2*(j:ℝ)-i+1 := by
    exact_mod_cast (show (((2*j-i+1:ℕ):ℤ))=2*(j:ℤ)-(i:ℤ)+1 by omega)
  have hB : ((2*n-i+1:ℕ):ℝ)=2*(n:ℝ)-i+1 := by
    exact_mod_cast (show (((2*n-i+1:ℕ):ℤ))=2*(n:ℤ)-(i:ℤ)+1 by omega)
  have hR : (((2*(j:ℝ)-(i:ℝ)+1)^2*(3*(2*(j:ℝ)-(i:ℝ)+1)^2-(i:ℝ)^2+1))^i) <
      (i.factorial:ℝ)^2*(12*(2*(n:ℝ)-(i:ℝ)+1)^2)^i := by exact_mod_cast hc
  rw [pair_mean_identity hij,hA,hB,div_pow,← mul_div_assoc]
  apply (div_lt_iff₀ (show (0:ℝ)<12^i by positivity)).2
  simpa only [mul_pow,mul_assoc,mul_comm,mul_left_comm] using hR

/-- The paper's non-strict sufficient condition is also valid on i<j. -/
theorem variance_criterion_nonstrict {n j i : ℕ} (hi : 2≤ i) (hij : i<j) (hrow : j≤n)
    (hc : ((((2*j-i+1:ℕ):ℝ)^2)^i)*(pairMean j i)^i ≤
      ((((2*n-i+1:ℕ):ℝ)^2)^i)*(i.factorial:ℝ)^2) :
    (j.choose i)^2<n.choose i := by
  let P : ℝ := (((2*j-i+1:ℕ):ℝ)^2)^i
  let Q : ℝ := (((2*n-i+1:ℕ):ℝ)^2)^i
  let F : ℝ := i.factorial
  let A : ℝ := j.choose i
  let E : ℝ := n.choose i
  have hF : 0<F := by dsimp [F]; exact_mod_cast Nat.factorial_pos i
  have hE : 0<E := by dsimp [E]; exact_mod_cast Nat.choose_pos (hij.le.trans hrow)
  have hA : 0<A := by dsimp [A]; exact_mod_cast Nat.choose_pos hij.le
  have hQ : 0<Q := by dsimp [Q]; positivity
  have hP : 0<P := by dsimp [P]; positivity
  have hvar := variance_product (show 0 < i by omega) hij.le
  rw [Nat.descFactorial_eq_factorial_mul_choose] at hvar
  simp only [Nat.cast_mul] at hvar
  change (F*A)^2≤(pairMean j i)^i at hvar
  change P*(pairMean j i)^i≤Q*F^2 at hc
  have hstrictrow : j<n := by
    by_contra! hn
    have he : n=j := by omega
    have hQP : Q=P := by dsimp [P,Q]; rw [he]
    rw [hQP] at hc
    have hm : (pairMean j i)^i≤F^2 := (mul_le_mul_iff_right₀ hP).mp hc
    have hbound := hvar.trans hm
    have hchoose : 1<j.choose i := by
      have hp := Nat.choose_pos hij.le
      have hne : j.choose i≠1 := by
        intro h
        rcases Nat.choose_eq_one_iff.mp h with hh|hh <;> omega
      omega
    have hAc : (1:ℝ)<A := by dsimp [A]; exact_mod_cast hchoose
    have hAsq : (1:ℝ)<A^2 := by nlinarith only [hAc]
    have hmstrict := mul_lt_mul_of_pos_left hAsq (sq_pos_of_pos hF)
    nlinarith only [hbound,hmstrict]
  have hnorm := normalized_pair_product_strict hi hij.le hstrictrow
  rw [Nat.descFactorial_eq_factorial_mul_choose,Nat.descFactorial_eq_factorial_mul_choose] at hnorm
  simp only [Nat.cast_mul] at hnorm
  change Q*(F*A)^2<P*(F*E)^2 at hnorm
  have hupper : Q*(F*A)^4<(P*(pairMean j i)^i)*(F*E)^2 := by
    calc
      Q*(F*A)^4=(Q*(F*A)^2)*(F*A)^2 := by ring
      _<(P*(F*E)^2)*(F*A)^2 := mul_lt_mul_of_pos_right hnorm (sq_pos_of_pos (mul_pos hF hA))
      _≤(P*(F*E)^2)*(pairMean j i)^i := mul_le_mul_of_nonneg_left hvar (mul_nonneg hP.le (sq_nonneg _))
      _=(P*(pairMean j i)^i)*(F*E)^2 := by ring
  have hstrict := hupper.trans_le (mul_le_mul_of_nonneg_right hc (sq_nonneg (F*E)))
  by_contra! hn
  have hEA : E≤A^2 := by dsimp [E,A]; exact_mod_cast hn
  have hsq := pow_le_pow_left₀ hE.le hEA 2
  have hpow : E^2≤A^4 := by simpa only [← pow_mul] using hsq
  have hbound := mul_le_mul_of_nonneg_left hpow (mul_nonneg hQ.le (pow_nonneg hF.le 4))
  have heq1 : Q*F^4*A^4=Q*(F*A)^4 := by ring
  have heq2 : Q*F^4*E^2=(Q*F^2)*(F*E)^2 := by ring
  rw [heq1,heq2] at hbound
  exact (not_lt_of_ge hbound) hstrict

/-- Complete non-strict integer sufficient condition on the original counting domain. -/
theorem variance_integer_criterion_nonstrict {n j i : ℕ} (hi : 2≤ i) (hij : i<j) (hrow : j≤n)
    (hc : (((2*(j:ℤ)-(i:ℤ)+1)^2*(3*(2*(j:ℤ)-(i:ℤ)+1)^2-(i:ℤ)^2+1))^i) ≤
      (i.factorial:ℤ)^2*(12*(2*(n:ℤ)-(i:ℤ)+1)^2)^i) :
    (j.choose i)^2<n.choose i := by
  apply variance_criterion_nonstrict hi hij hrow
  have hA : ((2*j-i+1:ℕ):ℝ)=2*(j:ℝ)-i+1 := by
    exact_mod_cast (show (((2*j-i+1:ℕ):ℤ))=2*(j:ℤ)-(i:ℤ)+1 by omega)
  have hB : ((2*n-i+1:ℕ):ℝ)=2*(n:ℝ)-i+1 := by
    exact_mod_cast (show (((2*n-i+1:ℕ):ℤ))=2*(n:ℤ)-(i:ℤ)+1 by omega)
  have hR : (((2*(j:ℝ)-(i:ℝ)+1)^2*(3*(2*(j:ℝ)-(i:ℝ)+1)^2-(i:ℝ)^2+1))^i) ≤
      (i.factorial:ℝ)^2*(12*(2*(n:ℝ)-(i:ℝ)+1)^2)^i := by exact_mod_cast hc
  rw [pair_mean_identity hij.le,hA,hB,div_pow,← mul_div_assoc]
  apply (div_le_iff₀ (show (0:ℝ)<12^i by positivity)).2
  simpa only [mul_pow,mul_assoc,mul_comm,mul_left_comm] using hR

/-- The refined certificate can succeed while the earlier centered condition fails. -/
theorem variance_strict_advantage :
    ((7:ℕ).choose 4)^2<(15:ℕ).choose 4 ∧
      ¬(((2*7-4+1:ℕ)^2)^4≤(2*(2*15-4+1:ℕ))^4*(4:ℕ).factorial) := by
  constructor
  · apply variance_integer_criterion_nonstrict (by norm_num) (by norm_num) (by norm_num)
    norm_num
  · norm_num

#print axioms product_le_mean_pow
#print axioms reflect_product
#print axioms sum_linear
#print axioms sum_square
#print axioms factor_product
#print axioms pair_sum
#print axioms variance_product
#print axioms variance_pair
#print axioms normalized_pair_product
#print axioms variance_pair_strict
#print axioms normalized_pair_product_strict
#print axioms variance_criterion
#print axioms pair_mean_identity
#print axioms variance_integer_criterion
#print axioms variance_criterion_nonstrict
#print axioms variance_integer_criterion_nonstrict
#print axioms variance_strict_advantage
end
end WindmillVarianceRefinement
