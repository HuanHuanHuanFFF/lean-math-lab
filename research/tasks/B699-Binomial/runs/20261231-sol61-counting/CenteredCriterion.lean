import FactorialCriterion
import MidpointPair

namespace WindmillCenteredCounting
open Finset

theorem reflect_product (f : ℕ→ℕ) (i : ℕ) :
    (∏ r ∈ range i, f (i-1-r)) = ∏ r ∈ range i, f r := by
  apply Finset.prod_bij (fun r _ => i-1-r)
  · intro r hr; simp only [mem_range] at *; omega
  · intro r hr s hs h; simp only [mem_range] at hr hs; omega
  · intro s hs
    refine ⟨i-1-s, ?_, ?_⟩ <;> simp only [mem_range] at * <;> omega
  · intro _ _; rfl

theorem pair_nat {a b d : ℕ} (ha : 0<a) (hb : 0<b) :
    4*(a+b+2*d)^2*a^2*b^2 ≤ (a+b)^4*((a+d)*(b+d)) := by
  exact_mod_cast WindmillMidpointCounting.midpoint_pair (a:=(a:ℤ)) (b:=(b:ℤ)) (d:=(d:ℤ))
    (by exact_mod_cast ha) (by exact_mod_cast hb) (by positivity)

theorem pair_nat_strict {a b d : ℕ} (ha : 0<a) (hb : 0<b) (hne : a≠b) :
    4*(a+b+2*d)^2*a^2*b^2 < (a+b)^4*((a+d)*(b+d)) := by
  exact_mod_cast WindmillMidpointCounting.midpoint_pair_strict (a:=(a:ℤ)) (b:=(b:ℤ)) (d:=(d:ℤ))
    (by exact_mod_cast ha) (by exact_mod_cast hb) (by positivity) (by exact_mod_cast hne)

/-- Pair all sampling positions with their reflections about the mean. -/
theorem centered_falling {n j i : ℕ} (hi : 2≤i) (hij : i≤j) (hrow : j≤n) :
    (2*(2*n-i+1))^i*(j.descFactorial i)^2 <
      ((2*j-i+1)^2)^i*n.descFactorial i := by
  let S:=2*j-i+1
  let T:=2*n-i+1
  have hst : S+2*(n-j)=T := by dsimp [S,T]; omega
  let a : ℕ→ℕ := fun r => j-r
  let b : ℕ→ℕ := fun r => n-r
  have hpoint (r : ℕ) (hr : r∈range i) :
      4*T^2*(a r)^2*(a (i-1-r))^2≤S^4*((b r)*(b (i-1-r))) := by
    have hr' := mem_range.mp hr
    have hs : a r+a (i-1-r)=S := by dsimp [a,S]; omega
    have ht : a r+a (i-1-r)+2*(n-j)=T := by dsimp [a,T]; omega
    have hb1 : a r+(n-j)=b r := by dsimp [a,b]; omega
    have hb2 : a (i-1-r)+(n-j)=b (i-1-r) := by dsimp [a,b]; omega
    simpa only [ht,hs,hst,hb1,hb2] using pair_nat (d:=n-j)
      (show 0<a r by dsimp [a]; omega) (show 0<a (i-1-r) by dsimp [a]; omega)
  have hpoint0 :
      4*T^2*(a 0)^2*(a (i-1-0))^2<S^4*((b 0)*(b (i-1-0))) := by
    have hs : a 0+a (i-1-0)=S := by dsimp [a,S]; omega
    have ht : a 0+a (i-1-0)+2*(n-j)=T := by dsimp [a,T]; omega
    have hb1 : a 0+(n-j)=b 0 := by dsimp [a,b]; omega
    have hb2 : a (i-1-0)+(n-j)=b (i-1-0) := by dsimp [a,b]; omega
    simpa only [ht,hs,hst,hb1,hb2] using pair_nat_strict (d:=n-j)
      (show 0<a 0 by dsimp [a]; omega) (show 0<a (i-1-0) by dsimp [a]; omega)
      (show a 0≠a (i-1-0) by dsimp [a]; omega)
  have hprod := Finset.prod_lt_prod (s:=range i)
    (f:=fun r => 4*T^2*(a r)^2*(a (i-1-r))^2)
    (g:=fun r => S^4*((b r)*(b (i-1-r))))
    (fun r hr => by
      have hr':=mem_range.mp hr
      have hp : 0<j-r := by omega
      have hps : 0<j-(i-1-r) := by omega
      dsimp [a,T]; positivity)
    hpoint ⟨0,by simp; omega,hpoint0⟩
  have ha : (∏ r ∈ range i, a r)=j.descFactorial i := by
    simp only [a, ← Nat.descFactorial_eq_prod_range]
  have hb : (∏ r ∈ range i, b r)=n.descFactorial i := by
    simp only [b, ← Nat.descFactorial_eq_prod_range]
  simp only [prod_mul_distrib,prod_const,card_range,Finset.prod_pow,reflect_product,ha,hb] at hprod
  have hsquare : ((2*T)^i*(j.descFactorial i)^2)^2 <
      (((S^2)^i)*n.descFactorial i)^2 := by
    have el : ((2*T)^i*(j.descFactorial i)^2)^2 =
        4^i*(T^2)^i*(j.descFactorial i)^2*(j.descFactorial i)^2 := by
      rw [mul_pow, pow_right_comm (2*T) i 2]
      norm_num [mul_pow]
      ring
    have er : (((S^2)^i)*n.descFactorial i)^2 =
        (S^4)^i*(n.descFactorial i*n.descFactorial i) := by
      rw [mul_pow, pow_right_comm (S^2) i 2, show (S^2)^2=S^4 by ring, pow_two (n.descFactorial i)]
    rw [el,er]
    exact hprod
  have hresult : (2*T)^i*(j.descFactorial i)^2 < ((S^2)^i)*n.descFactorial i := by
    by_contra! h
    exact (not_le_of_gt hsquare) (by simpa [pow_two] using Nat.mul_le_mul h h)
  exact hresult

/-- Centered factorial criterion, using integer powers only. -/
theorem centered_factorial_criterion {n j i : ℕ} (hi : 2≤i) (hij : i≤j) (hrow : j≤n)
    (hcriterion : ((2*j-i+1)^2)^i≤(2*(2*n-i+1))^i*i.factorial) :
    (j.choose i)^2<n.choose i := by
  have h := centered_falling hi hij hrow
  rw [Nat.descFactorial_eq_factorial_mul_choose, Nat.descFactorial_eq_factorial_mul_choose] at h
  have hle := Nat.mul_le_mul_right (i.factorial*n.choose i) hcriterion
  have hfinal : ((2*(2*n-i+1))^i*i.factorial^2)*(j.choose i)^2 <
      ((2*(2*n-i+1))^i*i.factorial^2)*n.choose i := by
    calc
      ((2*(2*n-i+1))^i*i.factorial^2)*(j.choose i)^2 =
          (2*(2*n-i+1))^i*(i.factorial*j.choose i)^2 := by ring
      _ < ((2*j-i+1)^2)^i*(i.factorial*n.choose i) := h
      _ ≤ ((2*(2*n-i+1))^i*i.factorial)*(i.factorial*n.choose i) := hle
      _ = ((2*(2*n-i+1))^i*i.factorial^2)*n.choose i := by ring
  exact Nat.lt_of_mul_lt_mul_left hfinal

#print axioms reflect_product
#print axioms pair_nat
#print axioms pair_nat_strict
#print axioms centered_falling
#print axioms centered_factorial_criterion
end WindmillCenteredCounting
