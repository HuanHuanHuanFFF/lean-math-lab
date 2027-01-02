import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.CubicOrderCap

/-- The exact integer discriminant numerator is maximized at the middle,
with no estimate of n-1 or n-2 by n. -/
theorem centralized (j c : ℝ) (hj : 1≤j) (hc : 1≤c) :
  64*(j^2*c^2*(j-1)*(c-1)) ≤ (j+c)^4*(j+c-2)^2 := by
  have h1 : 4*(j*c) ≤ (j+c)^2 := by nlinarith [sq_nonneg (j-c)]
  have h2 : 4*((j-1)*(c-1)) ≤ (j+c-2)^2 := by nlinarith [sq_nonneg (j-c)]
  have dj : 0 ≤ j-1 := by linarith
  have dc : 0 ≤ c-1 := by linarith
  have m : 0≤j*c := mul_nonneg (by linarith) (by linarith)
  have k : (4*(j*c))^2≤((j+c)^2)^2 := by nlinarith [mul_nonneg (sub_nonneg.mpr h1) (show 0≤(j+c)^2+4*(j*c) by positivity)]
  calc
    _ = (4*(j*c))^2 * (4*((j-1)*(c-1))) := by ring
    _ ≤ ((j+c)^2)^2*((j+c-2)^2) := mul_le_mul k h2 (by positivity) (by positivity)
    _ = _ := by ring
/-- Independent, fixed finite exhaustion. z=-b, C=52+c. The
geometry-of-numbers passage to these bounds is explained in the note. -/
def discriminant (t b c : ℤ) : ℤ :=
  t^2*b^2-4*b^3+4*t^3*c-27*c^2-18*t*b*c

def poly (t b c x : ℤ) : ℤ := x^3-t*x^2+b*x+c

def floorBound (D : ℕ) : ℕ :=
  let third := D%27=0
  if D%8=0 then (if third then 1944 else 568)
  else if D%8=1 then (if third then 3969 else 961)
  else (if third then 621 else 229)

def checkPoly (T Z C : ℕ) : Bool := Id.run do
  let t : ℤ := T
  let b : ℤ := -(Z:ℤ)
  let c : ℤ := (C:ℤ)-52
  let s2 := t*t-2*b
  let J := (3*s2-t*t)^2
  let d := discriminant t b c
  if d≤0 || J>4*3969 || 27*c*c>s2^3 then return true
  if (List.range 13).any (fun x => (poly t b c ((x:ℤ)-6))==0) then return true
  if !(List.range 16).any (fun x => (poly t b c x)%16==0) then return true
  let dn := d.toNat
  return (List.range 256).all fun q0 =>
    let q := q0+1; let k:=q*q; let D:=dn/k
    dn%k != 0 || D==0 || D>3969 || J>4*(D:ℤ) || D>=floorBound D

def exhausted : Bool := (List.range 2).all fun t =>
  (List.range 22).all fun z => (List.range 105).all (checkPoly t z)

/- The kernel replays the finite small positive cubic-order exclusion,
without native_decide or an external number-field database. -/
set_option maxRecDepth 120000 in
set_option maxHeartbeats 0 in
theorem small_orders : exhausted = true := by decide +kernel

#print axioms small_orders
#print axioms centralized
end Windmill.CubicOrderCap
