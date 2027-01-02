import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PascalRay

/-- A base-F zero block surrounded by a strict state bound forces its
initial residual to vanish. No primality or dynamical assumptions. -/
theorem zero_block {F x : ℤ} (hF : 0 < F) (h1 : -F < F*x) (h2 : F*x < F) : x=0 := by
  by_contra h
  by_cases hx : 0 < x
  · have : 1 ≤ x := by omega
    have := mul_le_mul_of_nonneg_left this hF.le
    linarith
  · have : x ≤ -1 := by omega
    have := mul_le_mul_of_nonneg_left this hF.le
    linarith

/-- The row word 0^K 1 0^K cannot be read in a bounded carry-free
segment. F=p^K; the middle digit goes to the column or its complement. -/
theorem forbidden_word {p F A C x y : ℤ} (hF : 0<F) (hA : 0<A) (hC : 0<C)
    (h1 : -F<F*x) (h2 : F*x<F)
    (hy : y=A ∨ y= -C)
    (h3 : -F<F*(p*(F*x)+y)) (h4 : F*(p*(F*x)+y)<F) : False := by
  have hx := zero_block hF h1 h2
  have hz := zero_block hF h3 h4
  rw [hx] at hz
  rcases hy with hy | hy <;> simp [hy] at hz <;> omega

/-- For a given block of row digits and given endpoints the column
word is unique. This is why unequal loops produce distinct real rows. -/
theorem block_injective {F A B start row x y terminal : ℤ} (hB : 0<B)
    (hx : terminal=F*start+A*row-B*x) (hy : terminal=F*start+A*row-B*y) :
    x=y := by
  have he : B*x=B*y := by linarith
  exact mul_left_cancel₀ (by omega : B≠0) he

#print axioms zero_block
#print axioms forbidden_word
#print axioms block_injective
end Windmill.PascalRay
