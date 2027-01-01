import PascalThreeMoments
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.TernaryMoments

noncomputable def T (w:ℝ):ℝ := (1/w+1+w)/3
def shiftMean (m r b:ℕ):ℕ:=ds (min m r) b + (m-r)
noncomputable def cg (w:ℝ) (m r u b k:ℕ):ℝ:=
    w^ds m (3^r*u*k+b)/w^shiftMean m r b

private theorem T_inv (w:ℝ) (hw:0<w):T (1/w)=T w:=by
  unfold T;field_simp;ring

private theorem T_ge (w:ℝ) (hw:0<w):1≤T w:=by
  unfold T
  field_simp
  nlinarith [sq_nonneg (w-1)]

theorem centeredMoment (w:ℝ) (hw:0<w) (m r u b:ℕ) (hu:u%3≠0):
 (∑ k∈range (3^m),cg w m r u b k)=3^m*(T w)^(m-r):=by
  unfold cg;simp_rw [div_eq_mul_inv];rw [←sum_mul]
  by_cases h:r≤m
  · obtain ⟨j,rfl⟩:=Nat.exists_eq_add_of_le h
    rw [affineMoment w j r u b hu]
    have mn:min (r+j) r=r:=by omega
    have sub:r+j-r=j:=by omega
    simp only [shiftMean,mn,sub,pow_add]
    have key:1+w+w^2=3*w*T w:=by unfold T;field_simp
    rw [key]
    simp only [mul_pow];field_simp
  · have h':m≤r:=by omega
    obtain ⟨a,eq⟩:=Nat.exists_eq_add_of_le h'
    have const (k:ℕ) : ds m (3^r*u*k+b)=ds m b:=by
      rw [eq,pow_add,show 3^m*3^a*u*k=3^m*(3^a*u*k) by ring,periodic]
    simp only [shiftMean,min_eq_left h',Nat.sub_eq_zero_of_le h',add_zero,pow_zero,mul_one]
    simp_rw [const];simp [hw.ne']

private theorem cube_cg (w:ℝ) (m r u b k:ℕ):
  cg w m r u b k^3=cg (w^3) m r u b k:=by
  simp only [cg,div_pow,←pow_mul];rw [Nat.mul_comm _ 3,Nat.mul_comm _ 3]

private theorem cubeAM (x y z:ℝ) (hx:0≤x) (hy:0≤y) (hz:0≤z):
  3*(x*y*z)≤x^3+y^3+z^3:=by
  nlinarith [mul_nonneg (show 0≤x+y+z by linarith)
     (show 0≤(x-y)^2+(y-z)^2+(z-x)^2 by positivity)]

/-- Finite exponential-moment certificate for three coupled affine digit sums,
uniform in every shift and without independence between the coordinates.
Use (x,y,z) signs (+,+,-) by taking the reciprocal argument in the last factor. -/
theorem signed_triple_moment (w:ℝ) (hw:0<w) (m r1 r2 r3 u v z a b c:ℕ)
 (hu:u%3≠0) (hv:v%3≠0) (hz:z%3≠0):
 (∑ k∈range (3^m),cg w m r1 u a k*cg w m r2 v b k*cg (1/w) m r3 z c k)
     ≤3^m*(T (w^3))^m:=by
  have hi:0<1/w:=by positivity
  have h3:0<w^3:=by positivity
  have hj:0<(1/w)^3:=by positivity
  have g (s:ℝ) (hs:0<s) (r n e k:ℕ): 0≤cg s m r n e k:=by unfold cg;positivity
  have step(k:ℕ):
    3*(cg w m r1 u a k*cg w m r2 v b k*cg (1/w) m r3 z c k)≤
    cg (w^3) m r1 u a k+cg (w^3) m r2 v b k+cg ((1/w)^3) m r3 z c k:=by
    simpa only [cube_cg] using cubeAM _ _ _ (g w hw _ _ _ _) (g w hw _ _ _ _) (g _ hi _ _ _ _)
  have sum:=sum_le_sum (s:=range (3^m)) (fun k _=>step k)
  rw [←mul_sum,sum_add_distrib,sum_add_distrib,
      centeredMoment _ h3 _ _ _ _ hu,centeredMoment _ h3 _ _ _ _ hv,
      centeredMoment _ hj _ _ _ _ hz,one_div_pow,T_inv _ h3] at sum
  have lower:=T_ge _ h3
  have up (r:ℕ): (3:ℝ)^m*T (w^3)^(m-r)≤3^m*T (w^3)^m:=
      mul_le_mul_of_nonneg_left (pow_le_pow_right₀ lower (Nat.sub_le _ _)) (by positivity)
  linarith [up r1,up r2,up r3]

#print axioms centeredMoment
#print axioms signed_triple_moment
end Windmill.TernaryMoments