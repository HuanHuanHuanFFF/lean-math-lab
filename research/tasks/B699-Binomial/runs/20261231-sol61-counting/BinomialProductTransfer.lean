import ZeroSumTransport
import Mathlib.Data.Nat.Choose.Basic

namespace WindmillProductTransfer
open Finset
variable {q : ℕ}

/-- Two-coordinate product replacement, without division hypotheses. -/
theorem product_update_twice (f : Fin q→ℚ) (a b : Fin q) (hab : a≠b) (x y : ℚ) :
    (∏ c,Function.update (Function.update f a x) b y c)*(f a*f b) =
      (x*y)*(∏ c,f c) := by
  have hm : a∈(univ:Finset (Fin q))\{b} := by simp [hab]
  have hn : (∏ c,Function.update (Function.update f a x) b y c) =
      y*(x*(∏ c ∈ ((univ:Finset (Fin q))\{b})\{a},f c)) := by
    rw [Finset.prod_update_of_mem (mem_univ b),Finset.prod_update_of_mem hm]
  have hb : (∏ c,f c)= f b*(f a*(∏ c ∈ ((univ:Finset (Fin q))\{b})\{a},f c)) := by
    rw [Finset.prod_eq_mul_prod_sdiff_singleton_of_mem (mem_univ b),
      Finset.prod_eq_mul_prod_sdiff_singleton_of_mem hm]
  rw [hn,hb]
  ring

/-- The exact binomial factor identity underlying a unit transfer. -/
theorem pair_transfer_identity {j x y : ℕ} (hx : 1≤x) (hxj : x≤j) :
    j.choose x*j.choose y*x*(j-y) =
      j.choose (x-1)*j.choose (y+1)*(j-x+1)*(y+1) := by
  have h1 := Nat.choose_succ_right_eq j (x-1)
  have h2 := Nat.choose_succ_right_eq j y
  have h1' : j.choose x*x=j.choose (x-1)*(j-x+1) := by
    simpa [show x-1+1=x by omega,show j-(x-1)=j-x+1 by omega] using h1
  calc
    j.choose x*j.choose y*x*(j-y) = (j.choose x*x)*(j.choose y*(j-y)) := by ring
    _ = (j.choose (x-1)*(j-x+1))*(j.choose (y+1)*(y+1)) := by rw [h1',h2]
    _ = _ := by ring

/-- Rational factor form, with every denominator verified positive. -/
theorem pair_transfer_ratio {j x y : ℕ} (hx : 1≤x) (hxj : x≤j) (hyj : y<j) :
    (j.choose x:ℚ)*(j.choose y:ℚ)/((j.choose (x-1):ℚ)*(j.choose (y+1):ℚ)) =
      ((j-x+1:ℕ):ℚ)*((y+1:ℕ):ℚ)/((x:ℚ)*((j-y:ℕ):ℚ)) := by
  have hpa : (j.choose (x-1):ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show x-1≤j by omega)))
  have hpb : (j.choose (y+1):ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show y+1≤j by omega)))
  have hpx : (x:ℚ)≠0 := by exact_mod_cast (show x≠0 by omega)
  have hpy : ((j-y:ℕ):ℚ)≠0 := by exact_mod_cast (show j-y≠0 by omega)
  have h := pair_transfer_identity (y:=y) hx hxj
  have hq : (j.choose x:ℚ)*(j.choose y:ℚ)*(x:ℚ)*((j-y:ℕ):ℚ) =
      (j.choose (x-1):ℚ)*(j.choose (y+1):ℚ)*((j-x+1:ℕ):ℚ)*((y+1:ℕ):ℚ) := by exact_mod_cast h
  field_simp [hpa,hpb,hpx,hpy]
  nlinarith only [hq]

#print axioms product_update_twice
#print axioms pair_transfer_identity
#print axioms pair_transfer_ratio
end WindmillProductTransfer
