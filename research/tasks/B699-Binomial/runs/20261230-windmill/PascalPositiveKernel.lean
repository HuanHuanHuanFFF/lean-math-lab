import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PascalPositiveKernel
open Real
noncomputable def den (u v t : ℝ) := u+v*(sin t)^2
private theorem dpos {u v : ℝ} (hu:0<u) (hv:0≤v) (t:ℝ) : 0<den u v t :=
  add_pos_of_pos_of_nonneg hu (mul_nonneg hv (sq_nonneg _))
private theorem sdprod (A B : ℝ) :
    (sin A)^2-(sin B)^2=sin (A-B)*sin (A+B) := by
  rw [Real.sin_sub,Real.sin_add]
  have h₁:=Real.sin_sq_add_cos_sq A; have h₂:=Real.sin_sq_add_cos_sq B
  linear_combination (sin B)^2*h₁-(sin A)^2*h₂
theorem phase_kernel_identity (u v A B : ℝ) (hu:0<u) (hv:0≤v)
    (sa:sin A≠0) (sb:sin B≠0) (sd:sin (A-B)≠0) (ss:sin (A+B)≠0) :
    (cos (A-B)/den u v (A-B)-cos (A+B)/den u v (A+B) +
      2*sin A*sin B/(sin (A-B)*sin (A+B))*
      ((cos B)^2/den u v B-(cos A)^2/den u v A))/
      (2*sin A*sin B) =
    1/den u v (A+B)+2*v*cos (A-B)*cos A*cos B/(den u v (A-B)*den u v (A+B))+
      (u+v)/(den u v A*den u v B) := by
  have dp:=fun t => (dpos hu hv t).ne'
  have c : cos (A-B)-cos (A+B)=2*sin A*sin B := by rw [Real.cos_sub,Real.cos_add];ring
  have d : den u v (A+B)-den u v (A-B)=4*v*sin A*cos A*sin B*cos B := by
    unfold den;rw [Real.sin_sub,Real.sin_add];ring
  have q : cos (A-B)/den u v (A-B)-cos (A+B)/den u v (A+B)=
      2*sin A*sin B/den u v (A+B)+4*v*cos (A-B)*sin A*cos A*sin B*cos B/
      (den u v (A-B)*den u v (A+B)) := by
    field_simp [dp];linear_combination (den u v (A-B))*c+cos (A-B)*d
  have r : (cos B)^2/den u v B-(cos A)^2/den u v A=
      ((sin A)^2-(sin B)^2)*(u+v)/(den u v A*den u v B) := by
    field_simp [dp];unfold den
    have h₁:=Real.sin_sq_add_cos_sq A; have h₂:=Real.sin_sq_add_cos_sq B
    linear_combination -(u+v*(sin B)^2)*h₁+(u+v*(sin A)^2)*h₂
  rw [q,r,sdprod]
  field_simp [dp,sa,sb,sd,ss];ring

theorem phase_kernel_positive (u v A B : ℝ) (hu:0<u) (hv:0≤v)
    (a:0<A) (a':A<π/2) (b:0<B) (b':B<π/2) :
    0 < 1/den u v (A+B)+2*v*cos (A-B)*cos A*cos B/(den u v (A-B)*den u v (A+B))+
      (u+v)/(den u v A*den u v B) := by
  have h₁ := Real.cos_pos_of_mem_Ioo (x:=A) ⟨by linarith,a'⟩
  have h₂ := Real.cos_pos_of_mem_Ioo (x:=B) ⟨by linarith,b'⟩
  have h₃ := Real.cos_pos_of_mem_Ioo (x:=A-B) ⟨by linarith,by linarith⟩
  have den₁:=dpos hu hv (A+B);have den₂:=dpos hu hv (A-B)
  have den₃:=dpos hu hv A;have den₄:=dpos hu hv B
  positivity
#print axioms phase_kernel_identity
#print axioms phase_kernel_positive
end Windmill.PascalPositiveKernel