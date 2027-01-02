import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Intervals
set_option autoImplicit false
namespace Windmill.SlidingBoxes

/-- Four-box holes: an edge exists precisely when the newly completed
four-letter word is below its upper sum and its new triple is in range. -/
theorem hole_edge (K H a b c d x:ℤ)
    (mass:a+b+c+d=H) (pos:0≤x) :
    (∃ w:ℤ, 0≤w ∧ w≤a ∧ b+w≤K ∧ x=a-w)
    ↔ b+c+d+x≤H ∧ H-K≤c+d+x := by
  constructor
  · rintro ⟨w,h1,h2,h3,rfl⟩;omega
  · rintro ⟨h1,h2⟩;exact ⟨a-x,by omega,by omega,by omega,by omega⟩

/-- Coordinatewise midpoint rounding of cumulative heights preserves every
integer upper difference bound. Apply to bounded increments and both signs
of the two sliding constraints. -/
theorem midpoint_bound (a b c d J:ℤ) (h:b-a+d-c≤2*J) :
    (b+d)/2-(a+c)/2≤J ∧ (b+d+1)/2-(a+c+1)/2≤J := by omega

/-- Lifting middle-sector words at coarse capacity q to fine capacity K.
Each letter independently acquires a fresh digit 0..t-1. -/
theorem lift_middle (t q K c b₀ b₁ b₂ b₃ v₀ v₁ v₂ v₃:ℕ)
 (ht:0<t) (cost1:K≤t*q+3*c) (cost2:2*c+2*(t-1)≤K-t*q) (tq:t*q≤K)
 (v0:v₀<t) (v1:v₁<t) (v2:v₂<t) (v3:v₃<t)
 (trip:q≤b₁+b₂+b₃) (four:b₀+b₁+b₂+b₃≤2*q) :
 let y:=fun b v=>t*b+c+v
 K≤y b₁ v₁+y b₂ v₂+y b₃ v₃ ∧
 y b₀ v₀+y b₁ v₁+y b₂ v₂+y b₃ v₃≤2*K := by
  dsimp
  have l:=Nat.mul_le_mul_left t trip
  have u:=Nat.mul_le_mul_left t four
  simp only [Nat.mul_add] at l u
  rw [show t*(2*q)=2*(t*q) by ring] at u
  omega

/-- The universal offset simultaneously pays the three-letter lower bound
and the four-letter refinement error. -/
theorem shift_budget (t δ:ℕ) (t0:0<t) (h:6*t≤δ) :
    δ≤3*((δ+2)/3) ∧ 2*((δ+2)/3)+2*(t-1)≤δ := by omega

/-- For an upper-sector word first use its complement z=K-y.
After coarsening the four-letter sum loses at most 3 units. -/
theorem coarsen_complement (K t z₀ z₁ z₂ z₃:ℕ) (ht:0<t)
 (trip:z₁+z₂+z₃≤K) (four:K≤z₀+z₁+z₂+z₃) :
  z₁/t+3+(z₂/t+3)+(z₃/t+3)≤K/t+9 ∧
  K/t+9≤z₀/t+3+(z₁/t+3)+(z₂/t+3)+(z₃/t+3) := by
  have d0:=Nat.div_add_mod z₀ t
  have d1:=Nat.div_add_mod z₁ t
  have d2:=Nat.div_add_mod z₂ t
  have d3:=Nat.div_add_mod z₃ t
  have dk:=Nat.div_add_mod K t
  have m0:=Nat.mod_lt z₀ ht
  have m1:=Nat.mod_lt z₁ ht
  have m2:=Nat.mod_lt z₂ ht
  have m3:=Nat.mod_lt z₃ ht
  have mk:=Nat.mod_lt K ht
  constructor
  · by_contra! bad
    have b:=Nat.mul_le_mul_left t (show K/t+1≤z₁/t+z₂/t+z₃/t by omega)
    simp only [Nat.mul_add,Nat.mul_one] at b;omega
  · by_contra! bad
    have b:=Nat.mul_le_mul_left t (show z₀/t+z₁/t+z₂/t+z₃/t+4≤K/t by omega)
    simp only [Nat.mul_add] at b;omega

open Finset in
/-- Canonical height layers sum to the original integer prefix height. -/
theorem sum_height_layers (K:ℕ) (hK:0<K) (z:ℕ) :
    (∑ a ∈ range K, (z+a)/K) = z := by
  induction z with
  | zero =>
    apply sum_eq_zero
    intro a ha
    simp [Nat.div_eq_of_lt (mem_range.mp ha)]
  | succ z ih =>
    let f:=fun a:ℕ=>(z+a)/K
    have l:=sum_range_succ' f K
    have r:=sum_range_succ f K
    rw [r] at l
    have shift : f K = f 0+1 :=by dsimp [f];rw [Nat.add_div_right z hK]
    rw [shift] at l
    change (∑ a ∈ range K, (z+1+a)/K)=z+1
    have cur : (∑ a ∈ range K,f a)=z :=ih
    have e:(∑ a ∈ range K, (z+1+a)/K)=∑ a ∈ range K, f (a+1) := by
      apply sum_congr rfl;intro a _;congr 1;omega
    rw [e];omega

/-- Every edge bound divisible by K passes to every one of the K canonical
binary height layers, including bounds on a whole window. -/
theorem each_layer_bound {x y b a K:ℕ} (hK:0<K) (h:x≤y+b*K) :
    (x+a)/K≤(y+a)/K+b := by
  calc (x+a)/K≤(y+a+b*K)/K := Nat.div_le_div_right (by omega)
       _=(y+a)/K+b :=Nat.add_mul_div_right _ _ hK

#print axioms sum_height_layers
#print axioms each_layer_bound
#print axioms hole_edge
#print axioms midpoint_bound
#print axioms lift_middle
#print axioms shift_budget
#print axioms coarsen_complement
end Windmill.SlidingBoxes