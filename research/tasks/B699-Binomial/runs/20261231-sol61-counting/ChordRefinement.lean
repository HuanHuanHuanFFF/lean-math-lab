import VarianceRefinement

namespace WindmillChordRefinement
open Finset WindmillVarianceRefinement
noncomputable section

def center (i : ℕ) : ℝ := ((i:ℝ)-1)/2
def variance (i : ℕ) : ℝ := ((i:ℝ)^2-1)/12

/-- The lower chord, not the tangent, is the needed bound on the denominator log. -/
theorem log_chord {X S x : ℝ} (hS : 0<S) (hSX : S<X) (hx : 0≤x) (hxs : x≤S) :
    (1-x/S)*Real.log X+(x/S)*Real.log (X-S)≤Real.log (X-x) := by
  have hlam : 0≤x/S := div_nonneg hx hS.le
  have hlam1 : x/S≤1 := (div_le_one₀ hS).2 hxs
  have h := strictConcaveOn_log_Ioi.concaveOn.2 (show X∈Set.Ioi 0 by change (0:ℝ)<X; linarith)
    (show X-S∈Set.Ioi 0 by change (0:ℝ)<X-S; linarith) (sub_nonneg.mpr hlam1) hlam
    (show 1-x/S+x/S=1 by ring)
  have he : (1-x/S)*X+(x/S)*(X-S)=X-x := by field_simp; ring
  simpa only [smul_eq_mul,he] using h

theorem chord_sum {i : ℕ} (X S : ℝ) (x : ℕ→ℝ) (hS : 0<S) (hSX : S<X)
    (hx : ∀ r∈range i,0≤x r ∧ x r≤S) :
    (i:ℝ)*Real.log X+((∑ r ∈ range i,x r)/S)*(Real.log (X-S)-Real.log X)≤
      ∑ r ∈ range i,Real.log (X-x r) := by
  have h := Finset.sum_le_sum (s:=range i)
    (f:=fun r => (1-x r/S)*Real.log X+(x r/S)*Real.log (X-S))
    (g:=fun r => Real.log (X-x r)) (fun r hr => log_chord hS hSX (hx r hr).1 (hx r hr).2)
  have he : (∑ r ∈ range i,((1-x r/S)*Real.log X+(x r/S)*Real.log (X-S)))=
      (i:ℝ)*Real.log X+((∑ r ∈ range i,x r)/S)*(Real.log (X-S)-Real.log X) := by
    have hp (r : ℕ) : (1-x r/S)*Real.log X+(x r/S)*Real.log (X-S)=
        Real.log X+x r*((Real.log (X-S)-Real.log X)/S) := by ring
    simp_rw [hp]
    rw [sum_add_distrib,sum_const,card_range,nsmul_eq_mul,← sum_mul]
    ring
  rw [he] at h
  exact h

theorem pair_log {n i : ℕ} (hni : i≤n) :
    (∑ r ∈ range i,Real.log (factor n r*factor n (i-1-r)))=2*Real.log (n.descFactorial i:ℝ) := by
  have hp (r : ℕ) (hr : r∈range i) : factor n r*factor n (i-1-r)≠0 := by
    have hr' := mem_range.mp hr
    have h1 : 0<factor n r := by dsimp [factor]; exact_mod_cast (show 0<n-r by omega)
    have h2 : 0<factor n (i-1-r) := by dsimp [factor]; exact_mod_cast (show 0<n-(i-1-r) by omega)
    exact ne_of_gt (mul_pos h1 h2)
  rw [← Real.log_prod hp,prod_mul_distrib,reflect_product,factor_product,← pow_two,Real.log_pow]
  norm_num

theorem center_pair {n i r : ℕ} (hni : i≤n) (hr : r< i) :
    factor n r*factor n (i-1-r)=((n:ℝ)-center i)^2-((r:ℝ)-center i)^2 := by
  have hcast : ((i-1-r:ℕ):ℝ)=(i:ℝ)-1-r := by
    exact_mod_cast (show (((i-1-r:ℕ):ℤ))=(i:ℤ)-1-(r:ℤ) by omega)
  unfold factor center
  rw [Nat.cast_sub (show r≤n by omega),Nat.cast_sub (show i-1-r≤n by omega),hcast]
  ring

theorem center_square_sum (i : ℕ) :
    (∑ r ∈ range i,((r:ℝ)-center i)^2)=(i:ℝ)*variance i := by
  have he : (∑ r ∈ range i,((r:ℝ)-center i)^2)=
      (∑ r ∈ range i,(r:ℝ)^2)-2*center i*(∑ r ∈ range i,(r:ℝ))+(i:ℝ)*(center i)^2 := by
    have hp (r : ℕ) : ((r:ℝ)-center i)^2=(r:ℝ)^2-(2*center i)*(r:ℝ)+(center i)^2 := by ring
    simp_rw [hp]
    rw [sum_add_distrib,sum_sub_distrib,← mul_sum,sum_const,card_range,nsmul_eq_mul]
  rw [he,sum_square,sum_linear]
  unfold center variance
  ring

/-- A finite lower bound on the actual n-side falling-factorial logarithm. -/
theorem denominator_log_lower {n i : ℕ} (hi : 2≤ i) (hni : i≤n) :
    2*(i:ℝ)*(1-variance i/(center i)^2)*Real.log ((n:ℝ)-center i)+
      ((i:ℝ)*variance i/(center i)^2)*Real.log (((n:ℝ)-center i)^2-(center i)^2)≤
      2*Real.log (n.descFactorial i:ℝ) := by
  let S := (center i)^2
  let N := (n:ℝ)-center i
  have hiR : (2:ℝ)≤ i := by exact_mod_cast hi
  have hnR : (i:ℝ)≤n := by exact_mod_cast hni
  have hs : 0<center i := by unfold center; linarith
  have hN : center i<N := by dsimp [N]; unfold center; linarith
  have hS : 0<S := sq_pos_of_pos hs
  have hSN : S<N^2 := by dsimp [S]; nlinarith only [hN,hs]
  have hx (r : ℕ) (hr : r∈range i) :
      0≤((r:ℝ)-center i)^2 ∧ ((r:ℝ)-center i)^2≤S := by
    have hrR : (0:ℝ)≤r := Nat.cast_nonneg _
    have hrmax : (r:ℝ)≤(i:ℝ)-1 := by exact_mod_cast (show (r:ℤ)≤(i:ℤ)-1 by have := mem_range.mp hr; omega)
    refine ⟨sq_nonneg _,?_⟩
    dsimp [S]
    unfold center
    nlinarith only [mul_nonneg hrR (show (0:ℝ)≤(i:ℝ)-1-r by linarith)]
  have h := chord_sum (N^2) S (fun r => ((r:ℝ)-center i)^2) hS hSN hx
  rw [center_square_sum] at h
  have hpairs : (∑ r ∈ range i,Real.log (N^2-((r:ℝ)-center i)^2))=
      2*Real.log (n.descFactorial i:ℝ) := by
    rw [← pair_log hni]
    apply sum_congr rfl
    intro r hr
    rw [center_pair hni (mem_range.mp hr)]
  rw [hpairs,Real.log_pow] at h
  dsimp [S,N] at h
  convert h using 1; ring

/-- Exact n-aware sufficient condition in logarithmic form, with every analytic
component verified. No claim about common prime factors is made. -/
theorem chord_log_criterion {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j≤n)
    (hc : (i:ℝ)*Real.log (pairMean j i)<
      Real.log (i.factorial:ℝ)+(i:ℝ)*(1-variance i/(center i)^2)*Real.log ((n:ℝ)-center i)+
      ((i:ℝ)*variance i/(2*(center i)^2))*Real.log (((n:ℝ)-center i)^2-(center i)^2)) :
    (j.choose i)^2<n.choose i := by
  have hni := hij.trans hrow
  have hfj : (0:ℝ)<(j.descFactorial i:ℝ) := by
    rw [Nat.descFactorial_eq_factorial_mul_choose,Nat.cast_mul]
    exact mul_pos (by exact_mod_cast Nat.factorial_pos i) (by exact_mod_cast Nat.choose_pos hij)
  have hfn : (0:ℝ)<(n.descFactorial i:ℝ) := by
    rw [Nat.descFactorial_eq_factorial_mul_choose,Nat.cast_mul]
    exact mul_pos (by exact_mod_cast Nat.factorial_pos i) (by exact_mod_cast Nat.choose_pos hni)
  have hu := Real.log_le_log (sq_pos_of_pos hfj) (variance_product (show 0 < i by omega) hij)
  rw [Real.log_pow,Real.log_pow] at hu
  have hl := denominator_log_lower hi hni
  have hbound : 2*Real.log (j.descFactorial i:ℝ)<
      Real.log (i.factorial:ℝ)+Real.log (n.descFactorial i:ℝ) := by
    norm_num only [Nat.cast_ofNat] at hu
    ring_nf at hu hl hc
    linarith only [hu,hl,hc]
  rw [Nat.descFactorial_eq_factorial_mul_choose,Nat.descFactorial_eq_factorial_mul_choose,
    Nat.cast_mul,Nat.cast_mul] at hbound
  have hfac : (i.factorial:ℝ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.factorial_pos i))
  have hjc : (0:ℝ)<(j.choose i:ℝ) := by exact_mod_cast Nat.choose_pos hij
  have hnc : (0:ℝ)<(n.choose i:ℝ) := by exact_mod_cast Nat.choose_pos hni
  rw [Real.log_mul hfac (ne_of_gt hjc),Real.log_mul hfac (ne_of_gt hnc)] at hbound
  have hstrict : Real.log ((j.choose i:ℝ)^2)<Real.log (n.choose i:ℝ) := by
    rw [Real.log_pow]
    norm_num
    linarith only [hbound]
  have hmain := (Real.log_lt_log_iff (sq_pos_of_pos hjc) hnc).mp hstrict
  exact_mod_cast hmain

theorem log_three_powers {a b c : ℝ} (ha : 0<a) (hb : 0<b) (hc : 0<c) (A B C : ℕ) :
    Real.log (a^A*b^B*c^C)=(A:ℝ)*Real.log a+(B:ℝ)*Real.log b+(C:ℝ)*Real.log c := by
  rw [Real.log_mul (mul_ne_zero (pow_ne_zero A (ne_of_gt ha)) (pow_ne_zero B (ne_of_gt hb)))
    (pow_ne_zero C (ne_of_gt hc)),Real.log_mul (pow_ne_zero A (ne_of_gt ha)) (pow_ne_zero B (ne_of_gt hb))]
  rw [Real.log_pow,Real.log_pow,Real.log_pow]

theorem chord_power_criterion {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j≤n)
    (hc : (pairMean j i)^(6*i*(i-1)) <
      (i.factorial:ℝ)^(6*(i-1))*((n:ℝ)-center i)^(4*i*(i-2))*
        (((n:ℝ)-center i)^2-(center i)^2)^(i*(i+1))) :
    (j.choose i)^2<n.choose i := by
  have hiR : (2:ℝ)≤ i := by exact_mod_cast hi
  have hjR : (i:ℝ)≤j := by exact_mod_cast hij
  have hnR : (j:ℝ)≤n := by exact_mod_cast hrow
  have hs : 0<center i := by unfold center; linarith
  have hN : 0<(n:ℝ)-center i := by unfold center; linarith
  have hd : 0<((n:ℝ)-center i)^2-(center i)^2 := by
    have hgap : center i<(n:ℝ)-center i := by unfold center; linarith
    nlinarith only [hgap,hs]
  have hM : 0<pairMean j i := by
    have h1 : 0<(j:ℝ)*(j-i+1) := mul_pos (by linarith) (by linarith)
    have h2 : 0≤((i:ℝ)-1)*(i-2)/6 := div_nonneg (mul_nonneg (by linarith) (by linarith)) (by norm_num)
    unfold pairMean
    linarith
  have hf : (0:ℝ)< i.factorial := by exact_mod_cast Nat.factorial_pos i
  have hlog := Real.log_lt_log (pow_pos hM _) hc
  rw [log_three_powers hf hN hd,Real.log_pow] at hlog
  simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat,
    Nat.cast_sub (show 1≤ i by omega),Nat.cast_sub hi] at hlog
  have hI : (i:ℝ)-1≠0 := by linarith
  have hcoef1 : (6*((i:ℝ)-1))*((i:ℝ)*(1-variance i/(center i)^2))=4*(i:ℝ)*(i-2) := by
    unfold center variance
    field_simp [hI]
    ring
  have hcoef2 : (6*((i:ℝ)-1))*((i:ℝ)*variance i/(2*(center i)^2))=(i:ℝ)*(i+1) := by
    unfold center variance
    field_simp [hI]
    ring
  apply chord_log_criterion hi hij hrow
  have hK : 0<6*((i:ℝ)-1) := by linarith
  have hmul : (6*((i:ℝ)-1))*((i:ℝ)*Real.log (pairMean j i)) <
      (6*((i:ℝ)-1))*(Real.log (i.factorial:ℝ)+
        (i:ℝ)*(1-variance i/(center i)^2)*Real.log ((n:ℝ)-center i)+
        ((i:ℝ)*variance i/(2*(center i)^2))*Real.log (((n:ℝ)-center i)^2-(center i)^2)) := by
    have he1 : (6*((i:ℝ)-1))*((i:ℝ)*(1-variance i/(center i)^2)*Real.log ((n:ℝ)-center i))=
        (4*(i:ℝ)*(i-2))*Real.log ((n:ℝ)-center i) := by rw [← mul_assoc,hcoef1]
    have he2 : (6*((i:ℝ)-1))*(((i:ℝ)*variance i/(2*(center i)^2))*Real.log (((n:ℝ)-center i)^2-(center i)^2))=
        ((i:ℝ)*(i+1))*Real.log (((n:ℝ)-center i)^2-(center i)^2) := by rw [← mul_assoc,hcoef2]
    rw [mul_add,mul_add,he1,he2]
    nlinarith only [hlog]
  by_contra! hbad
  have hbadmul := mul_le_mul_of_nonneg_left hbad hK.le
  exact (not_lt_of_ge hbadmul) hmul

/-- Clear the half-center and twelfth-mean denominators by exact powers. -/
theorem chord_scaling (i : ℕ) (hi : 2≤ i) (F N D : ℝ) :
    ((6:ℝ)^i*F)^(6*(i-1))*(2*N)^(4*i*(i-2))*(4*D)^(i*(i+1))=
      (12:ℝ)^(6*i*(i-1))*(F^(6*(i-1))*N^(4*i*(i-2))*D^(i*(i+1))) := by
  have he1 : i*(6*(i-1))=6*i*(i-1) := by ring
  have he2 : 4*i*(i-2)+2*(i*(i+1))=6*i*(i-1) := by
    obtain ⟨u,rfl⟩ : ∃ u,i=u+2 := ⟨i-2,by omega⟩
    rw [show u+2-1=u+1 by omega,show u+2-2=u by omega]
    ring
  calc
    ((6:ℝ)^i*F)^(6*(i-1))*(2*N)^(4*i*(i-2))*(4*D)^(i*(i+1))=
      (((6:ℝ)^i)^(6*(i-1))*(2:ℝ)^(4*i*(i-2))*(4:ℝ)^(i*(i+1)))*
        (F^(6*(i-1))*N^(4*i*(i-2))*D^(i*(i+1))) := by simp only [mul_pow]; ring
    _=((6:ℝ)^(6*i*(i-1))*(2:ℝ)^(4*i*(i-2))*(2:ℝ)^(2*(i*(i+1))))*
        (F^(6*(i-1))*N^(4*i*(i-2))*D^(i*(i+1))) := by
      rw [← pow_mul,he1,show (4:ℝ)=2^2 by norm_num,← pow_mul]
    _=((6:ℝ)^(6*i*(i-1))*(2:ℝ)^(4*i*(i-2)+2*(i*(i+1))))*
        (F^(6*(i-1))*N^(4*i*(i-2))*D^(i*(i+1))) := by rw [pow_add]; ring
    _=_ := by rw [he2,← mul_pow]; norm_num

/-- Literal integer version of the complete n-aware chord criterion, with strict
comparison preserved even in column two. -/
theorem chord_integer_criterion {n j i : ℕ} (hi : 2≤ i) (hij : i≤j) (hrow : j≤n)
    (hc : (3*(2*(j:ℤ)-(i:ℤ)+1)^2-(i:ℤ)^2+1)^(6*i*(i-1)) <
      (((6:ℤ)^i)*(i.factorial:ℤ))^(6*(i-1))*(2*(n:ℤ)-(i:ℤ)+1)^(4*i*(i-2))*
        ((2*(n:ℤ)-(i:ℤ)+1)^2-((i:ℤ)-1)^2)^(i*(i+1))) :
    (j.choose i)^2<n.choose i := by
  have hR : (3*(2*(j:ℝ)-(i:ℝ)+1)^2-(i:ℝ)^2+1)^(6*i*(i-1)) <
      (((6:ℝ)^i)*(i.factorial:ℝ))^(6*(i-1))*(2*(n:ℝ)-(i:ℝ)+1)^(4*i*(i-2))*
        ((2*(n:ℝ)-(i:ℝ)+1)^2-((i:ℝ)-1)^2)^(i*(i+1)) := by exact_mod_cast hc
  have hM : 3*(2*(j:ℝ)-(i:ℝ)+1)^2-(i:ℝ)^2+1=12*pairMean j i := by unfold pairMean; ring
  have hN : 2*(n:ℝ)-(i:ℝ)+1=2*((n:ℝ)-center i) := by unfold center; ring
  have hD : (2*(n:ℝ)-(i:ℝ)+1)^2-((i:ℝ)-1)^2=
      4*(((n:ℝ)-center i)^2-(center i)^2) := by unfold center; ring
  rw [hD,hM,hN,chord_scaling i hi,mul_pow] at hR
  apply chord_power_criterion hi hij hrow
  have hpos : (0:ℝ)<12^(6*i*(i-1)) := by positivity
  by_contra! hbad
  have hmul := mul_le_mul_of_nonneg_left hbad hpos.le
  exact (not_lt_of_ge hmul) hR

/-- The n-aware criterion certifies a legal short-domain comparison before the
variance-only sufficient condition succeeds. -/
theorem chord_strict_advantage :
    ((9:ℕ).choose 3)^2<(36:ℕ).choose 3 ∧
      ¬(((2*9-3+1:ℤ)^2*(3*(2*9-3+1:ℤ)^2-(3:ℤ)^2+1))^3 ≤
        ((3:ℕ).factorial:ℤ)^2*(12*(2*36-3+1:ℤ)^2)^3) := by
  constructor
  · apply chord_integer_criterion (by norm_num) (by norm_num) (by norm_num)
    norm_num
  · norm_num

#print axioms log_chord
#print axioms chord_sum
#print axioms pair_log
#print axioms center_pair
#print axioms center_square_sum
#print axioms denominator_log_lower
#print axioms chord_log_criterion
#print axioms log_three_powers
#print axioms chord_power_criterion
#print axioms chord_scaling
#print axioms chord_integer_criterion
#print axioms chord_strict_advantage
end
end WindmillChordRefinement
