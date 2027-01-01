import PascalThreeColors
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
/-- Incoming/outgoing borrow flags for subtracting j from n in the fixed base 3.
The value of a flag is 0/1, not the value of an unknown prime. -/
def bit (b : Bool) : ℕ := if b then 1 else 0
def borrow (n j : ℕ) (b : Bool) : Bool := decide (n%3 < j%3+bit b)

def matchPath (n j : ℕ) (b : Bool) : List Bool → ℕ
  | [] => 1
  | t::rest => if borrow n j b=t then matchPath (n/3) (j/3) t rest else 0

def weight (b : Bool) : List Bool → ℕ
  | [] => 1
  | t::rest => (if b=t then 2 else 1) * weight t rest

private def sel (a e r : ℕ) (b t : Bool) : ℕ :=
  if decide ((a*r+e)%3<r+bit b)=t then 1 else 0

private theorem localMultiplicity (a e : ℕ) (ha:a%3=2) (b t : Bool) :
    sel a e 0 b t + sel a e 1 b t + sel a e 2 b t = if b=t then 2 else 1 := by
  cases b <;> cases t <;> simp only [sel,bit,mul_zero,zero_add,mul_one,
      Bool.false_eq_true,if_true,if_false,decide_eq_true_eq,decide_eq_false_iff_not,
      Bool.true_eq_false] <;> split_ifs <;> omega

private theorem one_digit (a e v r : ℕ) (hr:r<3) (b t : Bool) (rest : List Bool) :
    matchPath (a*(3*v+r)+e) (3*v+r) b (t::rest)=
    sel a e r b t * matchPath (a*v+(a*r+e)/3) v t rest := by
  have x : a*(3*v+r)+e=3*(a*v)+(a*r+e) := by ring
  have nmod : (a*(3*v+r)+e)%3=(a*r+e)%3 := by rw [x,Nat.mul_add_mod_self_left]
  have ndiv : (a*(3*v+r)+e)/3=a*v+(a*r+e)/3 := by rw [x];omega
  simp only [sel,matchPath,borrow,nmod,ndiv,
    show (3*v+r)%3=r by omega,show (3*v+r)/3=v by omega]
  split_ifs <;> simp

/-- On any affine line of slope 2 modulo 3 and any nonnegative intercept, the
number of columns in an exact digit block prescribing a specified string of
low subtraction borrows is the same: two choices per stay, one per flip. -/
theorem affine_path_law (a e : ℕ) (ha:a%3=2) (b : Bool) (path : List Bool) :
    (∑ j ∈ range (3^path.length), matchPath (a*j+e) j b path) = weight b path := by
  induction path generalizing e b with
  | nil => simp [matchPath,weight]
  | cons t rest ih =>
    simp only [List.length_cons,pow_succ',sum_three]
    have one (v r : ℕ) (hr:r<3) := one_digit a e v r hr b t rest
    have zero (v : ℕ) := one v 0 (by decide)
    simp only [Nat.add_zero] at zero
    simp_rw [zero,one _ 1 (by decide),one _ 2 (by decide)]
    rw [sum_add_distrib,sum_add_distrib,←mul_sum,←mul_sum,←mul_sum,ih,ih,ih]
    unfold weight
    rw [←Nat.add_mul,←Nat.add_mul,localMultiplicity a e ha b t]
    cases rest <;> rfl

#print axioms affine_path_law
end Windmill.ThreeColors