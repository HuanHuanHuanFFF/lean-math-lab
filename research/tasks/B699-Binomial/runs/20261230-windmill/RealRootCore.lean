import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Div
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! A two-coefficient rigidity theorem for real-split integral face polynomials.
All root parameters, including padded zeros, count vertices rather than polynomial degree. -/
set_option autoImplicit false
open Finset Polynomial
open scoped BigOperators Polynomial

namespace Windmill.RealRootCore

variable {ι : Type*}

noncomputable def face (s : Finset ι) (a : ι → ℝ) : ℝ[X] :=
  ∏ i ∈ s, (1+C (a i)*X)

/-- The first two coefficients recover the sum and sum of squares of the root parameters. -/
theorem moments (s : Finset ι) (a : ι → ℝ) :
    (face s a).coeff 0 = 1 ∧
    (face s a).coeff 1 = ∑ i ∈ s, a i ∧
    2*(face s a).coeff 2 = (∑ i ∈ s, a i)^2-∑ i ∈ s, (a i)^2 := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [face,coeff_one]
  | @insert i s hi ih =>
    have eq : face (insert i s) a = face s a + C (a i) * (face s a * X) := by
      simp [face,prod_insert hi]; ring
    rw [eq]
    simp only [coeff_add,coeff_C_mul,coeff_mul_X_zero,coeff_mul_X (face s a) 0, coeff_mul_X (face s a) 1,
      sum_insert hi,ih.1,ih.2.1,mul_zero,add_zero]
    constructor
    · trivial
    constructor
    · ring
    · nlinarith only [ih.2.2]

/-- The first surviving coefficient of f(x-1) is integral. -/
theorem deviation_product_integral (s : Finset ι) (a : ι → ℝ)
    (f : ℤ[X]) (hf : f.map (Int.castRingHom ℝ) = face s a) :
    ∃ z : ℤ, (z:ℝ) = ∏ i ∈ s with a i≠1, (1-a i) := by
  classical
  let A := s.filter (fun i => a i≠1)
  let Z := s.filter (fun i => a i=1)
  let g : ℝ[X] := ∏ i ∈ A, (1+C (a i)*(X-1))
  have hh : (f.comp (X-1)).map (Int.castRingHom ℝ) = g * X^Z.card := by
    rw [Polynomial.map_comp,hf]
    simp only [Polynomial.map_sub,Polynomial.map_X,Polynomial.map_one,face,Polynomial.prod_comp,add_comp,
      one_comp,mul_comp,C_comp,X_comp]
    rw [← prod_filter_mul_prod_filter_not s (fun i => a i≠1)]
    congr 1
    calc
      _ = ∏ i ∈ Z, (X:ℝ[X]) := by
        simp only [not_not]
        apply prod_congr rfl
        intro i hi
        have hi1 : a i=1 := (mem_filter.mp hi).2
        simp [hi1]
      _ = X ^ Z.card := by simp
  refine ⟨(f.comp (X-1)).coeff Z.card, ?_⟩
  have co := congrArg (fun Q : ℝ[X] => Q.coeff Z.card) hh
  have hc : (g.coeff 0) = ∏ i ∈ A, (1-a i) := by
    rw [coeff_zero_eq_eval_zero]
    simp [g,Polynomial.eval_prod, sub_eq_add_neg]
  simpa [coeff_mul_X_pow', hc, A] using co


private theorem nonneg_log_sum (s : Finset ι) (u : ι → ℝ)
    (h0 : ∀ i ∈ s, u i ≠ 0)
    (hz : ∃ z : ℤ, (z:ℝ)=∏ i ∈ s, u i) :
    0 ≤ ∑ i ∈ s, Real.log ((u i)^2) := by
  classical
  obtain ⟨z,hz⟩ := hz
  have hn : z≠0 := by
    intro h; rw [h,Int.cast_zero] at hz
    exact (prod_ne_zero_iff.mpr h0) hz.symm
  have hin : (1:ℤ)≤z^2 := by
    rcases lt_or_gt_of_ne hn with h|h
    · have := sq_nonneg (z+1); nlinarith
    · have := sq_nonneg (z-1); nlinarith
  have hprod : (1:ℝ)≤∏ i ∈ s, (u i)^2 := by
    rw [prod_pow, ← hz]
    exact_mod_cast hin
  rw [← Real.log_prod (fun i hi=>pow_ne_zero 2 (h0 i hi))]
  exact Real.log_nonneg hprod

/-- Integer-product AM-GM in sum-of-squares form, allowing repeated parameters by indexing. -/
theorem support_le_squares (s : Finset ι) (u : ι → ℝ)
    (h0 : ∀ i ∈ s, u i ≠ 0)
    (hz : ∃ z : ℤ, (z:ℝ)=∏ i ∈ s, u i) :
    (s.card:ℝ) ≤ ∑ i ∈ s, (u i)^2 := by
  classical
  have hnon := nonneg_log_sum s u h0 hz
  have hlog := sum_le_sum (s:=s) (fun i hi =>
    Real.log_le_sub_one_of_pos (sq_pos_of_ne_zero (h0 i hi)))
  rw [sum_sub_distrib] at hlog
  simpa using le_trans hnon hlog


private theorem support_lt_squares (s : Finset ι) (u : ι → ℝ)
    (h0 : ∀ i ∈ s, u i ≠ 0) (hz : ∃ z : ℤ, (z:ℝ)=∏ i ∈ s, u i)
    (he : ∃ i ∈ s, (u i)^2 ≠ 1) :
    (s.card:ℝ) < ∑ i ∈ s, (u i)^2 := by
  classical
  have hnon := nonneg_log_sum s u h0 hz
  have hlog := sum_lt_sum (s:=s) (fun i hi =>
    Real.log_le_sub_one_of_pos (sq_pos_of_ne_zero (h0 i hi)))
    (by obtain ⟨i,hi,hni⟩ := he
        exact ⟨i,hi,Real.log_lt_sub_one_of_pos (sq_pos_of_ne_zero (h0 i hi)) hni⟩)
  rw [sum_sub_distrib] at hlog
  simpa using lt_of_le_of_lt hnon hlog

private theorem sum_dev (s : Finset ι) (a : ι → ℝ)
    (f : ℤ[X]) (hf : f.map (Int.castRingHom ℝ) = face s a)
    (h1 : (f.coeff 1:ℝ)=(s.card:ℝ)) :
    (∑ i ∈ s with a i≠1, (1-a i)^2) =
    (s.card:ℝ)*((s.card:ℝ)-1)-2*(f.coeff 2:ℝ) := by
  classical
  have hsum := (moments s a).2.1
  have hsq := (moments s a).2.2
  rw [← hf,coeff_map] at hsum hsq
  change (f.coeff 1:ℝ) = ∑ i ∈ s, a i at hsum
  change 2*(f.coeff 2:ℝ) = (∑ i ∈ s, a i)^2-∑ i ∈ s, (a i)^2 at hsq
  have hall : (∑ i ∈ s with a i≠1,(1-a i)^2) = ∑ i ∈ s,(1-a i)^2 := by
    apply sum_subset (filter_subset _ _)
    intro i hi hn
    have hh : a i=1 := by
      by_contra h; exact hn (mem_filter.mpr ⟨hi,h⟩)
    simp [hh]
  rw [hall]
  calc
    _ = ∑ i ∈ s, (1 - 2*(a i) + (a i)^2) := by
      apply sum_congr rfl; intro i hi; ring
    _ = _ := by
      simp only [sum_add_distrib,sum_sub_distrib,sum_const,nsmul_eq_mul,mul_one,← mul_sum]
      rw [← hsum,h1] at hsq ⊢
      linarith

/-- If f_1=N, the number of non-Boolean (nonunit) root parameters is at most
twice the deficit of f_2 below N choose 2. Zeros may be included to pad the degree to N. -/
theorem core_bound (s : Finset ι) (a : ι → ℝ)
    (f : ℤ[X]) (hf : f.map (Int.castRingHom ℝ) = face s a)
    (h1 : (f.coeff 1:ℝ)=(s.card:ℝ)) :
    ((s.filter (fun i=>a i≠1)).card:ℝ) ≤
       (s.card:ℝ)*((s.card:ℝ)-1)-2*(f.coeff 2:ℝ) := by
  classical
  have h := support_le_squares (s.filter fun i=>a i≠1) (fun i=>1-a i)
    (fun i hi=> sub_ne_zero.mpr (mem_filter.mp hi).2.symm)
    (deviation_product_integral s a f hf)
  exact h.trans_eq (sum_dev s a f hf h1)

/-- At equality all padded root parameters are exactly 0, 1, or 2. -/
theorem equality_spectrum (s : Finset ι) (a : ι → ℝ)
    (f : ℤ[X]) (hf : f.map (Int.castRingHom ℝ) = face s a)
    (h1 : (f.coeff 1:ℝ)=(s.card:ℝ))
    (he : ((s.filter (fun i=>a i≠1)).card:ℝ) =
       (s.card:ℝ)*((s.card:ℝ)-1)-2*(f.coeff 2:ℝ)) :
    ∀ i ∈ s, a i=0 ∨ a i=1 ∨ a i=2 := by
  classical
  intro i hi
  by_contra! hyp
  have hiA : i ∈ s.filter (fun x=>a x≠1) := mem_filter.mpr ⟨hi,hyp.2.1⟩
  have hne : (1-a i)^2≠1 := by
    intro eq
    have hp : a i*(a i-2)=0 := by nlinarith only [eq]
    rcases mul_eq_zero.mp hp with h|h <;> grind
  have h := support_lt_squares (s.filter fun i=>a i≠1) (fun i=>1-a i)
    (fun v hv=> sub_ne_zero.mpr (mem_filter.mp hv).2.symm)
    (deviation_product_integral s a f hf) ⟨i,hiA,hne⟩
  rw [sum_dev s a f hf h1, he] at h
  exact h.false


/-- Removing all unit root parameters splits off the Boolean factor. -/
theorem split_units (s : Finset ι) (a : ι → ℝ) :
    face s a = (1+X)^(s.filter (fun i => a i=1)).card * face (s.filter (fun i=>a i≠1)) a := by
  classical
  unfold face
  rw [← prod_filter_mul_prod_filter_not s (fun i=>a i=1)]
  congr 1
  calc
    _ = ∏ _ ∈ (s.filter fun i=>a i=1), (1+X : ℝ[X]) := by
      apply prod_congr rfl
      intro i hi
      have h : a i=1 := (mem_filter.mp hi).2
      simp [h]
    _ = _ := by simp

theorem integral_boolean_factor (s : Finset ι) (a : ι → ℝ)
    (f : ℤ[X]) (hf : f.map (Int.castRingHom ℝ) = face s a) :
    (1+X : ℤ[X])^(s.filter (fun i=>a i=1)).card ∣ f := by
  classical
  have hm : Monic (1+X : ℤ[X]) := by simpa [add_comm] using monic_X_add_C (1:ℤ)
  rw [← map_dvd_map (Int.castRingHom ℝ) Int.cast_injective (hm.pow _)]
  exact ⟨face (s.filter (fun i=>a i≠1)) a, by simpa [hf] using split_units s a⟩



/-- For a real polynomial of constant term one and degree at most n,
splitting over the reals is enough to exhibit n (possibly padded by zero)
real parameters; it is not an extra combinatorial hypothesis. -/
theorem padded_of_splits (n : ℕ) (f : ℝ[X]) (h0 : f.coeff 0=1) (hs : f.Splits)
    (hd : f.natDegree≤n) :
    ∃ a : Fin n → ℝ, f = face univ a := by
  classical
  induction n generalizing f with
  | zero =>
    refine ⟨fun _ => 0, ?_⟩
    have hcon := eq_C_of_natDegree_eq_zero (show f.natDegree=0 by omega)
    simpa [face,h0] using hcon
  | succ n ih =>
    by_cases hlo : f.natDegree≤n
    · obtain ⟨a,ha⟩ := ih f h0 hs hlo
      refine ⟨Fin.cons 0 a, ?_⟩
      simpa [face,Fin.prod_univ_succ] using ha
    · have hf : f≠0 := by intro he; simp [he] at h0
      obtain ⟨z,hz⟩ := hs.exists_eval_eq_zero (degree_ne_of_natDegree_ne (show f.natDegree≠0 by omega))
      have hz0 : z≠0 := by
        rintro rfl; rw [← coeff_zero_eq_eval_zero,h0] at hz; exact one_ne_zero hz
      obtain ⟨g,hg⟩ := dvd_iff_isRoot.mpr hz
      have hg0 : g≠0 := by rintro rfl; simp_all
      have hsplit : g.Splits := hs.of_dvd hf (hg ▸ dvd_mul_left _ _)
      have hdeg := congrArg natDegree hg
      rw [natDegree_mul (X_sub_C_ne_zero _) hg0,natDegree_X_sub_C] at hdeg
      let q : ℝ[X] := C (-z)*g
      have hnorm : (1+C (-z⁻¹)*X)*C (-z) = (X-C z : ℝ[X]) := by
        calc
          _ = C (-z)+(C (-z⁻¹)*C (-z))*X := by ring
          _ = _ := by rw [← C_mul]; simp [hz0]; ring
      have hfac : f = (1+C (-z⁻¹)*X)*q := by rw [hg,← hnorm]; dsimp [q]; ring
      have q0 : q.coeff 0=1 := by
        have e := congrArg (fun p : ℝ[X]=>p.eval 0) hfac
        rw [coeff_zero_eq_eval_zero] at h0 ⊢
        simpa [h0] using e.symm
      have qs : q.Splits := (Splits.C _).mul hsplit
      have qd : q.natDegree≤n := (natDegree_C_mul_le _ _).trans (by omega)
      obtain ⟨a,ha⟩ := ih q q0 qs qd
      refine ⟨Fin.cons (-z⁻¹) a, ?_⟩
      simpa [face,Fin.prod_univ_succ] using (hfac.trans (congrArg ((1+C (-z⁻¹)*X)*·) ha))

/-- For usual integral input data (rather than a supplied tuple of roots),
the Boolean factor has multiplicity at least n-2*delta. This uses natural subtraction. -/
theorem boolean_factor_of_splits (n delta : ℕ) (f : ℤ[X]) (h0 : f.coeff 0=1)
    (h1 : f.coeff 1=(n:ℤ))
    (h2 : 2*f.coeff 2=(n:ℤ)*((n:ℤ)-1)-2*(delta:ℤ))
    (hs : (f.map (Int.castRingHom ℝ)).Splits) (hd : f.natDegree≤n) :
    (1+X : ℤ[X])^(n-2*delta) ∣ f := by
  classical
  obtain ⟨a,hf⟩ := padded_of_splits n (f.map (Int.castRingHom ℝ)) (by simp [h0]) hs
    ((natDegree_map_le ..).trans hd)
  have hc := core_bound (univ : Finset (Fin n)) a f hf (by simp [h1])
  have h2r : 2*(f.coeff 2:ℝ)=(n:ℝ)*((n:ℝ)-1)-2*(delta:ℝ) := by exact_mod_cast h2
  simp only [card_univ,Fintype.card_fin] at hc
  rw [h2r] at hc
  have hnR : ((univ.filter (fun i : Fin n=>a i≠1)).card:ℝ)≤2*(delta:ℝ) := by linarith
  have hn : (univ.filter (fun i : Fin n=>a i≠1)).card≤2*delta := by exact_mod_cast hnR
  have hsplit := card_filter_add_card_filter_not (s:=univ) (fun i : Fin n=>a i=1)
  simp only [card_univ,Fintype.card_fin] at hsplit
  have hcard : (univ.filter (fun i : Fin n=>a i=1)).card + (univ.filter (fun i : Fin n=>a i≠1)).card = n := hsplit
  have ht : n-2*delta ≤ (univ.filter (fun i : Fin n=>a i=1)).card := by omega
  exact (pow_dvd_pow (1+X : ℤ[X]) ht).trans (integral_boolean_factor univ a f hf)


#print axioms padded_of_splits
#print axioms boolean_factor_of_splits
#print axioms split_units
#print axioms integral_boolean_factor
#print axioms core_bound
#print axioms equality_spectrum
#print axioms moments
#print axioms deviation_product_integral
#print axioms support_le_squares
end Windmill.RealRootCore
