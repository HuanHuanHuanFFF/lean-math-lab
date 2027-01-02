import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
open Polynomial
namespace Windmill.CircuitBlowup
noncomputable def lag (p : ℝ[X]) (t : ℝ) : ℝ :=
  (p.derivative.eval t)^2 - p.eval t * (p.derivative.derivative.eval t)
theorem lag_product (p q : ℝ[X]) (t : ℝ) :
    lag (p*q) t = (q.eval t)^2 * lag p t + (p.eval t)^2 * lag q t := by
  simp [lag, derivative_mul, mul_add]
  ring
theorem lag_linear (a t : ℝ) : lag (X-C a) t = 1 := by simp [lag]
theorem lag_constant (a t : ℝ) : lag (C a) t = 0 := by simp [lag]
private theorem prod_nonneg (s : Multiset ℝ) (t : ℝ) :
    0 ≤ lag (s.map (fun a : ℝ => X-C a)).prod t := by
  induction s using Multiset.induction_on with
  | empty => simp [lag]
  | cons a s ih =>
    simp only [Multiset.map_cons, Multiset.prod_cons, lag_product, lag_linear, mul_one]
    positivity
theorem away_strict {p : ℝ[X]} (h : p.Splits) {t : ℝ} (hv : p.eval t ≠ 0)
    (hd : 0 < p.natDegree) : 0 < lag p t := by
  have hdeg := h.natDegree_eq_card_roots
  have ne : p.roots ≠ 0 := by intro z; simp [z] at hdeg; omega
  classical
  obtain ⟨a, ha⟩ := Multiset.exists_mem_of_ne_zero ne
  let s := p.roots.erase a
  have hs : p.roots = a ::ₘ s := (Multiset.cons_erase ha).symm
  have rep := h.eq_prod_roots
  rw [hs] at rep
  simp only [Multiset.map_cons, Multiset.prod_cons] at rep
  rw [rep] at hv ⊢
  simp only [eval_mul,eval_C] at hv
  rw [lag_product,lag_constant,mul_zero,zero_add,eval_C,lag_product,lag_linear,mul_one]
  have hlead := left_ne_zero_of_mul hv
  have hrest := right_ne_zero_of_mul (right_ne_zero_of_mul hv)
  have hng := prod_nonneg s t
  positivity
theorem cubic_contact_obstruction {p q : ℝ[X]} {a c : ℝ}
    (rep : p=(X-C a)^3*q+C c) (hc : c ≠ 0) (hd : 0 < p.natDegree) : ¬ p.Splits := by
  intro hs
  have v : p.eval a ≠ 0 := by simp [rep,hc]
  have h := away_strict hs v hd
  have z : lag p a = 0 := by simp [rep,lag,derivative_mul,derivative_pow]
  linarith
/-- Moving one slack critical level inward strictly decreases the trace. -/
theorem trace_decreases {S q ξ τ : ℝ} (hs : 0 < S) (hq : 0 < q)
    (hξ : 1 ≤ ξ) (ht : 0 < τ) :
    (S+τ*((q-1)*S-q*(ξ-1)))/(1+q*τ) < S := by
  apply (div_lt_iff₀ (by positivity : 0 < 1+q*τ)).2
  have h' : 0 < τ*(S+q*(ξ-1)) := mul_pos ht (by positivity)
  nlinarith only [h']
/-- Nondecreasing dilation factors increase both sides of every gap. -/
theorem stretch_left {a x s u : ℝ} (ha : 0 < a) (hu : 0 < u) (hx : 0 ≤ x)
   (hl : u ≤ s) : x/a - 1 ≤ (s*x)/(u*a)-1 := by
  apply sub_le_sub_right _ 1
  rw [div_le_div_iff₀ ha (mul_pos hu ha)]
  nlinarith [mul_nonneg (mul_nonneg hx ha.le) (sub_nonneg.mpr hl)]
theorem stretch_right {a x s u : ℝ} (ha : 0 < a) (hu : 0 < u) (hx : 0 ≤ x)
   (hl : s ≤ u) : 1-x/a ≤ 1-(s*x)/(u*a) := by
  apply sub_le_sub_left
  rw [div_le_div_iff₀ (mul_pos hu ha) ha]
  nlinarith [mul_nonneg (mul_nonneg hx ha.le) (sub_nonneg.mpr hl)]
/-- Layer counts as the coefficients of the elementary symmetric polynomial. -/
def es : List ℝ → ℕ → ℝ
  | [], 0 => 1
  | [], _+1 => 0
  | _::_, 0 => 1
  | a::v, k+1 => es v (k+1) + a*es v k
noncomputable def layers (v : List ℝ) : ℝ[X] :=
  (v.map fun a => (1 : ℝ[X])+C a * X).prod
@[simp] theorem es_zero (v : List ℝ) : es v 0 = 1 := by cases v <;> rfl
theorem es_coeff (v : List ℝ) (k : ℕ) : (layers v).coeff k = es v k := by
  induction v generalizing k with
  | nil => cases k <;> simp [layers,es,Polynomial.coeff_one]
  | cons a v ih =>
    have hv : layers (a::v) = layers v + C a*(layers v)*X := by
      simp [layers]; ring
    rw [hv]
    cases k with
    | zero => simp [es,ih]
    | succ k => simp [es,ih,coeff_C_mul]
theorem es_nonneg {v : List ℝ} (hv : ∀ a∈v, 0≤a) (k : ℕ) : 0≤es v k := by
  induction v generalizing k with
  | nil => cases k <;> simp [es]
  | cons a v ih =>
    have ha := hv a (by simp)
    have hh : ∀ w∈v, 0≤w := fun w hw => hv w (by simp [hw])
    cases k with
    | zero => simp [es]
    | succ k => exact add_nonneg (ih hh _) (mul_nonneg ha (ih hh _))
theorem es_pos {v : List ℝ} (hv : ∀ a∈v, 0<a) {k : ℕ} (hk : k≤v.length) : 0<es v k := by
  induction v generalizing k with
  | nil =>
    have h : k=0 := by simpa using hk
    simp [h]
  | cons a v ih =>
    cases k with
    | zero => simp [es]
    | succ k =>
      have h := hv a (by simp)
      have hv' : ∀ w∈v, 0<w := fun w hw => hv w (by simp [hw])
      have hk' : k≤v.length := by simpa using hk
      exact add_pos_of_nonneg_of_pos (es_nonneg (fun w hw => (hv' w hw).le) _) (mul_pos h (ih hv' hk'))
private theorem leftpos {u v : List ℝ} (hs : List.Forall₂ (fun a b : ℝ => 0≤a ∧ a≤b) u v) : ∀ c∈u, 0≤c := by
  induction hs with
  | nil => simp
  | cons h _ ih => simpa using And.intro h.1 ih
theorem es_mono {u v : List ℝ} (hs : List.Forall₂ (fun a b : ℝ => 0≤a ∧ a≤b) u v)
    (k : ℕ) : es u k ≤ es v k := by
  induction hs generalizing k with
  | nil => rfl
  | @cons a b u v hab h rest =>
    have hnon := leftpos h
    cases k with
    | zero => rfl
    | succ k => exact add_le_add (rest _) (mul_le_mul hab.2 (rest _) (es_nonneg hnon _) (hab.1.trans hab.2))
/-- The unmatched first root changes from zero to a positive root: all nonconstant layers rise. -/
theorem unmatched_strict {u v : List ℝ} {a : ℝ} (ha : 0<a)
    (hv : ∀ c∈v, 0<c) (hs : List.Forall₂ (fun a b : ℝ => 0≤a ∧ a≤b) u v)
    {k : ℕ} (hk : k≤v.length) : es (0::u) (k+1) < es (a::v) (k+1) := by
  simp only [es,zero_mul,add_zero]
  exact lt_of_le_of_lt (es_mono hs _) (lt_add_of_pos_right _ (mul_pos ha (es_pos hv hk)))
#print axioms es_coeff
#print axioms unmatched_strict
#print axioms trace_decreases
#print axioms stretch_left
#print axioms stretch_right
#print axioms lag_product
#print axioms away_strict
#print axioms cubic_contact_obstruction
end Windmill.CircuitBlowup