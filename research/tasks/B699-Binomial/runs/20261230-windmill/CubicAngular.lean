import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
set_option autoImplicit false
open Real Set MeasureTheory intervalIntegral
namespace Windmill.CubicAngular
noncomputable def kernel (v : ℝ) : ℝ := v^(-(2/3):ℝ)*(1-v)^(-(1/3):ℝ)
noncomputable def profile (t : ℝ) : ℝ := 3*t*(1-t)*(1-2*t)

theorem beta_kernel : (∫ v in (0:ℝ)..1, kernel v)=2*Real.pi/Real.sqrt 3 := by
  have cv : Complex.ofReal (∫ v in (0:ℝ)..1, kernel v)=Complex.betaIntegral (1/3) (2/3) := by
    rw [←intervalIntegral.integral_ofReal,Complex.betaIntegral]
    apply intervalIntegral.integral_congr_Ioo_of_le (by norm_num)
    intro v hv
    change ((v^(-(2/3):ℝ)*(1-v)^(-(1/3):ℝ):ℝ):ℂ) = _
    rw [Complex.ofReal_mul,Complex.ofReal_cpow hv.1.le,Complex.ofReal_cpow (by linarith [hv.2] : 0≤1-v)]
    push_cast
    norm_num
  have gamma:=Complex.betaIntegral_eq_Gamma_mul_div (1/3) (2/3) (by norm_num) (by norm_num)
  have gs : (1/3:ℂ)+2/3=1 := by norm_num
  have mirror:=Complex.Gamma_mul_Gamma_one_sub (1/3:ℂ)
  rw [show (1:ℂ)-1/3=2/3 by norm_num] at mirror
  rw [gs,Complex.Gamma_one,div_one,mirror] at gamma
  have angle : ((Real.pi/3:ℝ):ℂ)=↑Real.pi*(1/3:ℂ) := by push_cast; ring
  rw [←angle,←Complex.ofReal_sin,Real.sin_pi_div_three] at gamma
  apply Complex.ofReal_injective
  rw [cv,gamma]; push_cast; ring

private theorem jacobian {t : ℝ} (ht : 0<t) (hq : t<1/2) :
    kernel ((1-2*t)^2)*(-4*(1-2*t)) =
      -4*(3/4:ℝ)^(1/3:ℝ)*(profile t)^(-(1/3):ℝ) := by
  let z:=1-2*t
  have zp : 0<z := by dsimp [z]; linarith
  have zo : z<1 := by dsimp [z]; linarith
  have v : 0<1-z^2 := by nlinarith [mul_pos (sub_pos.mpr zo) (show 0<1+z by linarith)]
  have eq : profile t=(3/4)*z*(1-z^2) := by unfold profile z; ring
  change kernel (z^2)*(-4*z)=_
  rw [eq]
  rw [Real.mul_rpow (by positivity : 0≤(3/4:ℝ)*z) v.le,
      Real.mul_rpow (by norm_num : 0≤(3/4:ℝ)) zp.le]
  unfold kernel
  have tpow : (z^2)^(-(2/3):ℝ) * z=z^(-(1/3):ℝ) := by
    rw [←Real.rpow_natCast z 2, ←Real.rpow_mul zp.le, ←Real.rpow_add_one zp.ne']
    norm_num
  have cpow : (3/4:ℝ)^(1/3:ℝ)*(3/4:ℝ)^(-(1/3):ℝ)=1 := by
    rw [←Real.rpow_add (by norm_num)]; norm_num
  linear_combination -4*(1-z^2)^(-(1/3):ℝ)*tpow + 
    4*z^(-(1/3):ℝ)*(1-z^2)^(-(1/3):ℝ)*cpow

theorem angular_integral :
    (∫ t in (0:ℝ)..(1/2:ℝ), (profile t)^(-(1/3):ℝ)) =
      Real.pi/(2*Real.sqrt 3*(3/4:ℝ)^(1/3:ℝ)) := by
  have ch := intervalIntegral.integral_comp_mul_deriv_of_deriv_nonpos
    (a:=(0:ℝ)) (b:=(1/2:ℝ)) (f:=fun t : ℝ => (1-2*t)^2)
    (f':=fun t => -4*(1-2*t)) (g:=kernel) (by fun_prop)
    (by intro t ht; convert! (((hasDerivAt_const t (1:ℝ)).sub ((hasDerivAt_id t).const_mul 2)).pow 2) using 1; simp; ring)
    (by intro t ht; simp only [min_eq_left (by norm_num : (0:ℝ)≤1/2),max_eq_right (by norm_num : (0:ℝ)≤1/2),mem_Ioo] at ht; linarith [ht.2])
  have rr : (∫ t in (0:ℝ)..(1/2:ℝ), kernel ((1-2*t)^2)*(-4*(1-2*t))) =
    ∫ t in (0:ℝ)..(1/2:ℝ), -4*(3/4:ℝ)^(1/3:ℝ)*(profile t)^(-(1/3):ℝ) := by
    apply intervalIntegral.integral_congr_Ioo_of_le (by norm_num)
    intro t ht; exact jacobian ht.1 ht.2
  rw [intervalIntegral.integral_const_mul] at rr
  have e : (-4*(3/4:ℝ)^(1/3:ℝ))*(∫ t in (0:ℝ)..(1/2:ℝ), (profile t)^(-(1/3):ℝ))
       = -(2*Real.pi/Real.sqrt 3) := by
    rw [←rr,←beta_kernel,←intervalIntegral.integral_symm]
    convert ch using 1 <;> norm_num
  have sp : 0<Real.sqrt 3 := by positivity
  have cp : 0<(3/4:ℝ)^(1/3:ℝ) := by positivity
  field_simp at e ⊢
  nlinarith only [e]
#print axioms beta_kernel
#print axioms angular_integral
end Windmill.CubicAngular