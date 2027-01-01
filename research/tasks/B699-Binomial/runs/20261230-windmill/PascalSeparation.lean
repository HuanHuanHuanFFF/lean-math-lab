import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
/-! Robust separation of normalized adjacent counts in finite Boolean layers.
No primality or divisibility predicates occur in the statements. -/
set_option autoImplicit false
namespace Windmill.PascalSeparation

def prob (n k : ℕ) : ℚ := (n.choose k:ℚ) / ((n.choose k:ℚ)+n.choose (k+1))
def grid (m a t : ℤ) : ℚ := ((a:ℚ)+t)/m
def radius (x d h : ℤ) : ℤ := max |x| |x+d*h|

theorem prob_eq_grid {n k : ℕ} (hk : k≤n) :
    prob n k=grid (n+1) (k+1) 0 := by
  have p : (0:ℚ)<n.choose k := by exact_mod_cast Nat.choose_pos hk
  have eqn:= Nat.add_one_mul_choose_eq n k
  rw [Nat.choose_succ_succ] at eqn
  have e : ((n:ℚ)+1)*n.choose k = ((n.choose k:ℚ)+n.choose (k+1))*((k:ℚ)+1) := by
    exact_mod_cast eqn
  unfold grid prob
  push_cast
  field_simp
  linarith

theorem cross {m s : ℤ} (hm : 0<m) (hs : 0<s) (a b t : ℤ) :
    |grid m a t-grid s b t|=
    (|(a*s-b*m)+(s-m)*t|:ℤ)/(m*s:ℚ) := by
  unfold grid
  have mp : (0:ℚ)<m := by exact_mod_cast hm
  have sp : (0:ℚ)<s := by exact_mod_cast hs
  have id : ((a:ℚ)+t)/m-((b:ℚ)+t)/s =
        ((a:ℚ)*s-b*m+(s-m)*t)/(m*s) := by field_simp; ring
  rw [id,abs_div,abs_of_pos (mul_pos mp sp)]
  push_cast
  rfl

theorem endpoints_control {h t d x : ℤ} (ht : 0≤t) (th : t≤h) (dd : 0≤d) :
    |x+d*t| ≤ radius x d h := by
  have one := le_max_left |x| |x+d*h|
  have two := le_max_right |x| |x+d*h|
  have a := (abs_le.mp one).1
  have b := (abs_le.mp two).2
  exact abs_le.mpr ⟨by dsimp [radius]; nlinarith only [a,mul_nonneg dd ht],
                     by dsimp [radius]; nlinarith only [b,mul_nonneg dd (sub_nonneg.mpr th)]⟩

private theorem restrictions {x d h z : ℤ} (r : radius x d h ≤ z) :
    -z≤x ∧ x≤z ∧ -z≤x+d*h ∧ x+d*h≤z := by
  have ⟨a,b⟩ := max_le_iff.mp r
  exact ⟨(abs_le.mp a).1,(abs_le.mp a).2,(abs_le.mp b).1,(abs_le.mp b).2⟩

/-- With integer readings at a positive starting index, the only way to have
endpoint numerator smaller than h+1 is the row-gap-two centred window. -/
theorem whole_dichotomy {m a b d h : ℤ} (hh : 1≤h) (dd : 1≤d)
    (aa : 1≤a) (top : a+h<m) :
    h+1≤radius (a*d-(b-a)*m) d h ∨
      d=2 ∧ b=a+1 ∧ 2*a=m-h ∧ radius (a*d-(b-a)*m) d h=h := by
  by_cases large : h+1≤radius (a*d-(b-a)*m) d h
  · exact Or.inl large
  right
  have r : radius (a*d-(b-a)*m) d h≤h := by omega
  obtain ⟨lo,hi,zlo,zhi⟩ := restrictions r
  have d2 : d≤2 := by
    by_contra! bigger
    nlinarith only [lo,zhi,mul_nonneg (show 0≤d-3 by omega) (show 0≤h by omega),hh]
  rcases (show d=1 ∨ d=2 by omega) with rfl|rfl
  · by_cases sign : b≤a
    · nlinarith only [zhi,aa,mul_nonneg (sub_nonneg.mpr sign) (show 0≤m by omega)]
    · nlinarith only [lo,top,mul_nonneg (show 0≤b-a-1 by omega) (show 0≤m by omega)]
  · have X : a*2-(b-a)*m= -h := by linarith only [lo,zhi]
    have mid : b=a+1 := by
      by_contra bad
      rcases (show b≤a ∨ a+2≤b by omega) with l|r
      · nlinarith only [X,aa,hh,mul_nonneg (sub_nonneg.mpr l) (show 0≤m by omega)]
      · nlinarith only [X,top,hh,mul_nonneg (show 0≤b-a-2 by omega) (show 0≤m by omega)]
    refine ⟨rfl,mid,?_,?_⟩
    · rw [mid] at X
      linarith
    · rw [X]
      simp [radius,abs_of_nonneg (show 0≤h by omega),show -h+2*h=h by ring]

/-- For a strictly positive starting column and all entries on the lower half,
the only numerators that can beat the boundary pair are three explicitly listed types. -/
theorem half_dichotomy {m a b d h : ℤ} (hh : 1≤h) (dd : 1≤d)
    (aa : 2≤a) (top : 2*(a+h)<m) :
    h+2≤radius (a*d-(b-a)*m) d h ∨
      (b=a+1 ∧ ((h=1 ∧ d=3 ∧ (m=3*a+1 ∨ m=3*a+2)) ∨
                (h=1 ∧ d=4 ∧ m=4*a+2) ∨ (h=2 ∧ d=3 ∧ m=3*a+3))) := by
  by_cases large : h+2≤radius (a*d-(b-a)*m) d h
  · exact Or.inl large
  right
  have r : radius (a*d-(b-a)*m) d h≤h+1 := by omega
  obtain ⟨lo,hi,zlo,zhi⟩ := restrictions r
  have mp : 0≤m := by omega
  have d3 : 3≤d := by
    by_contra! no
    rcases (show d=1 ∨ d=2 by omega) with rfl|rfl
    all_goals by_cases sign : b≤a
    all_goals first
      | nlinarith only [zhi,hh,aa,mul_nonneg (sub_nonneg.mpr sign) mp]
      | nlinarith only [lo,top,hh,aa,mul_nonneg (show 0≤b-a-1 by omega) mp]
  have budget : d*h≤2*h+2 := by linarith only [lo,zhi]
  have h2 : h≤2 := by nlinarith only [budget,mul_nonneg (show 0≤d-3 by omega) (show 0≤h by omega)]
  have cases : (h=1 ∧ d=3) ∨ (h=1 ∧ d=4) ∨ (h=2 ∧ d=3) := by
    rcases (show h=1 ∨ h=2 by omega) with rfl|rfl <;> omega
  rcases cases with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
  all_goals
    have mid : b=a+1 := by
      by_contra no
      rcases (show b≤a ∨ a+2≤b by omega) with l|u
      · nlinarith only [zhi,aa,mul_nonneg (sub_nonneg.mpr l) mp]
      · nlinarith only [lo,top,aa,mul_nonneg (show 0≤b-a-2 by omega) mp]
    refine ⟨mid,?_⟩
    rw [mid] at lo zhi
    simp at lo zhi ⊢; omega
end Windmill.PascalSeparation
#print axioms Windmill.PascalSeparation.prob_eq_grid
#print axioms Windmill.PascalSeparation.whole_dichotomy
#print axioms Windmill.PascalSeparation.half_dichotomy