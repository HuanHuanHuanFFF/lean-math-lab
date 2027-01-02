import Mathlib.Algebra.Order.Group.Abs
import Mathlib.Data.Int.Basic
import Mathlib.Algebra.Order.Ring.Int
set_option autoImplicit false
namespace Windmill.TakagiThree
/-- Five exact ternary tents on a grid of mesh 1/486, in mesh units. -/
def tent (p k : Nat) : Nat := min (k%p) ((p-k%p)%p)
def d (k : Nat) : Nat :=
  tent 486 k + tent 162 k + tent 54 k + tent 18 k + tent 6 k
def lo (k : Nat) : Int := 2 * (min (d k) (d (k+1)) : Nat)
def hi (k : Nat) : Int := 2 * (max (d k) (d (k+1)) : Nat) + 3
/-- Pure integer inequality sufficient on the entire pair of mesh cells. -/
def cert (i j : Nat) : Prop :=
  let a : Int := i
  let b : Int := j
  let e := max (abs ((a+1)*hi j-b*lo i)) (abs (a*lo j-(b+1)*hi i))
  e^2*(486+2*(b+1)) < 486*a*(a-b-1)*(lo j+3*b)^2
instance (i j : Nat) : Decidable (cert i j) := by unfold cert; infer_instance
def rowOK (i : Nat) : Bool :=
  (List.range (i+1)).all fun j =>
    decide (j < 4 ∨ 216*(i+1-j)<486 ∨ cert i j)
def allOK : Bool := (List.range 162).all fun t => rowOK (81+t)

set_option maxRecDepth 10000 in
set_option maxHeartbeats 0 in
private theorem verified : allOK = true := by decide +kernel

theorem compact_certificate {i j : Nat} (il : 81 ≤ i) (iu : i < 243)
    (ji : j ≤ i) (jl : 4 ≤ j) (gap : 486 ≤ 216*(i+1-j)) : cert i j := by
  have h := verified
  rw [allOK,List.all_eq_true] at h
  have mem : i-81 ∈ List.range 162 := by simp; omega
  have z := h (i-81) mem
  have v : 81 + (i-81) = i := by omega
  rw [v,rowOK,List.all_eq_true] at z
  have memj : j ∈ List.range (i+1) := by simp; omega
  have z' := z j memj
  simpa [show ¬j<4 by omega,show ¬216*(i+1-j)<486 by omega] using z'

#print axioms compact_certificate
end Windmill.TakagiThree