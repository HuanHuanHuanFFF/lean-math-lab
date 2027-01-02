import PascalCarryMass
import Mathlib.Tactic.Ring

set_option autoImplicit false
namespace Windmill.BoundedCarryExcursion
open Windmill.CarryMass

private theorem step (p q b : ℕ) (h : 1 < p) (hb : b<p) :
    s p (b+p*q)=b+s p q := by
  by_cases zero : b=0 ∧ q=0
  · rcases zero with ⟨rfl,rfl⟩; simp [s]
  · have ne : b≠0 ∨ q≠0 := by omega
    simp [s,Nat.digits_add p h b q hb ne]

private theorem block (p q b c : ℕ) (h : 1 < p) (hb : b<p) (hc : c<p) :
    s p (b+p*(c+p*q))=b+c+s p q := by
  rw [step p _ b h hb, step p q c h hc];omega

/-- Appending row digits 10 and column digits 01 creates exactly one
carry, irrespective of the earlier two nonnegative summands. -/
theorem one_extra (p x y : ℕ) [hp : Fact p.Prime] :
    padicValNat p ((p^2*(x+y)+p).choose (p^2*y+1)) =
      padicValNat p ((x+y).choose y)+1 := by
  have h:=hp.out.one_lt
  have hp1 : p-1+1=p := by omega
  have hsum : (p-1+p*(0+p*x))+(1+p*(0+p*y))=0+p*(1+p*(x+y)) := by
    rw [show (p-1+p*(0+p*x))+(1+p*(0+p*y))=(p-1+1)+p*(0+p*x)+p*(0+p*y) by omega,hp1]
    ring
  have a:=sum_add_carries p (p-1+p*(0+p*x)) (1+p*(0+p*y))
  rw [hsum,block p x (p-1) 0 h (by omega) (by omega),
      block p y 1 0 h (by omega) (by omega),
      block p (x+y) 0 1 h (by omega) (by omega)] at a
  rw [show 0+p*(1+p*(x+y))=p^2*(x+y)+p by ring,
      show 1+p*(0+p*y)=p^2*y+1 by ring] at a
  apply Nat.eq_of_mul_eq_mul_left (show 0<p-1 by omega)
  rw [Nat.mul_add (p-1) (padicValNat p ((x+y).choose y)) 1,Nat.mul_one]
  have b:=sum_add_carries p x y
  omega

/-- The same two-digit block sends signed residual t to p²t-1. -/
theorem residual (p A B t : ℤ) (h : p*A=B-1) :
    p^2*t+A*p-B = p^2*t-1 := by linarith

#print axioms one_extra
#print axioms residual
end Windmill.BoundedCarryExcursion
