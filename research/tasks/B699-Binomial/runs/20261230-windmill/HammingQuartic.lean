import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
set_option autoImplicit false
namespace Windmill.HammingQuartic

/-- The fourth monic binary radial characteristic polynomial, at integer d. -/
def poly (n d : ℤ) : ℤ := d^4-(6*n-8)*d^2+3*n*(n-2)

theorem quartic_identity (n d : ℤ) :
 poly n d = 3*((n-d^2-1)^2-1)-2*d^2*(d^2-1) := by unfold poly;ring

/-- This is the explicitly identified external theorem, not an axiom and not a
local formalization of the diophantine proof of Stroeker--de Weger. -/
def QuarticClassification : Prop := ∀ d y : ℤ, 0≤d →
  3*(y^2-1)=2*d^2*(d^2-1) →
    d=0 ∨ d=1 ∨ d=2 ∨ d=3 ∨ d=6 ∨ d=91

private theorem signs (y k : ℤ) (e:y^2=k^2) : y=k ∨ y= -k := by
 have h:(y-k)*(y+k)=0:=by nlinarith
 rcases mul_eq_zero.mp h with z|z
 · left;linarith
 · right;linarith

/-- The four complete quartic equality rows in the original lower half j>4. -/
theorem endpoint_iff (external : QuarticClassification) (n j : ℤ) (lo:4<j) (hi:2*j≤n) :
 poly n (n-2*j)=0 ↔ (n=17 ∧ j=7) ∨ (n=66 ∧ j=30) ∨
      (n=1521 ∧ j=715) ∨ (n=15043 ∧ j=7476) := by
 constructor
 · intro root
   let d := n-2*j
   let y := n-d^2-1
   have dp : 0≤d := by dsimp [d];omega
   have eq:3*(y^2-1)=2*d^2*(d^2-1):=by
     have e:=quartic_identity n d
     change poly n d=0 at root
     dsimp [y];linarith
   have ds:=external d y dp eq
   have ny:n=y+d^2+1:=by dsimp [y];ring
   have jd:2*j=n-d:=by dsimp [d];ring
   rcases ds with z|z|z|z|z|z
   all_goals rw [z] at eq ny jd
   all_goals norm_num at eq ny jd
   · rcases (signs y 1 (by nlinarith)) with h|h <;> omega
   · rcases (signs y 1 (by nlinarith)) with h|h <;> omega
   · rcases (signs y 3 (by nlinarith)) with h|h <;> omega
   · rcases (signs y 7 (by nlinarith)) with h|h <;> omega
   · rcases (signs y 29 (by nlinarith)) with h|h <;> omega
   · rcases (signs y 6761 (by nlinarith)) with h|h <;> omega
 · rintro (⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩) <;> norm_num [poly]

/-- The upper eigenvalue branch has precisely one admissible endpoint row. -/
theorem extreme_endpoint_iff (external : QuarticClassification) (n j : ℤ) (lo:4<j) (hi:2*j≤n) :
 poly n (n-2*j)=0 ∧ 3*n-4≤(n-2*j)^2 ↔ n=1521 ∧ j=715 := by
 rw [endpoint_iff external n j lo hi]
 constructor
 · rintro ⟨r,h⟩
   rcases r with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;> norm_num at *
 · rintro ⟨rfl,rfl⟩;norm_num

#print axioms quartic_identity
#print axioms endpoint_iff
#print axioms extreme_endpoint_iff
end Windmill.HammingQuartic