import CubicTransverse
import Mathlib.Data.Int.ModEq
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.LinearCombination
set_option autoImplicit false
namespace Windmill.CubicAuxiliaryJets
open Windmill699
def A (n:ℤ) := (n-1)^3*(n-2)^2
def L (n j i:ℤ) (a:Bool) : ℤ := if a then j-i*(n-1) else j-1+(1-i)*(n-1)
theorem pair {n j:ℤ} (h:(n-1)∣3*j*(j-1)) (i l:ℤ) :
    n-1 ∣ 3*L n j i true*L n j l false := by
  have e : L n j i true ≡ j [ZMOD n-1] := Int.modEq_iff_dvd.mpr ⟨i,by simp [L];ring⟩
  have f : L n j l false ≡ j-1 [ZMOD n-1] := Int.modEq_iff_dvd.mpr ⟨l-1,by simp [L];ring⟩
  exact Int.modEq_zero_iff_dvd.mp ((((Int.ModEq.refl 3).mul e).mul f).trans h.modEq_zero_int)
theorem trit {n j:ℤ} (i:ℤ) (b:Bool) : L n j i b ≡ j-i [ZMOD n-2] := by
  apply Int.modEq_iff_dvd.mpr
  cases b
  · exact ⟨i-1,by simp [L];ring⟩
  · exact ⟨i,by simp [L];ring⟩
theorem triple {n j:ℤ} (h:(n-2)∣12*j*(j-1)*(j-2)) (a b c:Bool) :
    n-2∣12*L n j 0 a*L n j 1 b*L n j 2 c := by
  have e : L n j 0 a ≡ j [ZMOD n-2] := by simpa using (trit (n:=n) (j:=j) 0 a)
  exact Int.modEq_zero_iff_dvd.mp (((((Int.ModEq.refl 12).mul e).mul (trit 1 b)).mul (trit 2 c)).trans h.modEq_zero_int)

inductive Gen | g012 | g021 | g102 | g111 | g120 | g201 | g210
  deriving DecidableEq
def val (n j:ℤ) : Gen → ℤ
  | .g012 => L n j 0 false*L n j 0 false*L n j 1 true*L n j 1 false*L n j 2 true*L n j 2 true
  | .g021 => L n j 0 false*L n j 0 false*L n j 1 true*L n j 1 true*L n j 2 true*L n j 2 false
  | .g102 => L n j 0 true*L n j 0 false*L n j 1 false*L n j 1 false*L n j 2 true*L n j 2 true
  | .g111 => L n j 0 true*L n j 0 false*L n j 1 true*L n j 1 false*L n j 2 true*L n j 2 false
  | .g120 => L n j 0 true*L n j 0 false*L n j 1 true*L n j 1 true*L n j 2 false*L n j 2 false
  | .g201 => L n j 0 true*L n j 0 true*L n j 1 false*L n j 1 false*L n j 2 true*L n j 2 false
  | .g210 => L n j 0 true*L n j 0 true*L n j 1 true*L n j 1 false*L n j 2 false*L n j 2 false

theorem row_divides {n j:ℤ} (h:(n-1)∣3*j*(j-1)) (v:(n-2)∣12*j*(j-1)*(j-2)) (g:Gen) :
    A n ∣ 432*val n j g := by
  have both (x:ℤ) (o:(n-1)^3∣27*x) (t:(n-2)^2∣144*x) : A n ∣ 432*x := by
    have cop : IsCoprime (n-1) (n-2) := ⟨1,-1,by ring⟩
    apply (cop.pow_left.pow_right : IsCoprime ((n-1)^3) ((n-2)^2)).mul_dvd
    · obtain ⟨w,hw⟩:=o;exact ⟨16*w,by linear_combination 16*hw⟩
    · obtain ⟨w,hw⟩:=t;exact ⟨3*w,by linear_combination 3*hw⟩
  cases g
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 1 0) (pair h 2 0)) (pair h 2 1)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v false true true) (triple v false false true)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 1 0) (pair h 1 0)) (pair h 2 2)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v false true true) (triple v false true false)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 0 0) (pair h 2 1)) (pair h 2 1)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v true false true) (triple v false false true)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 0 0) (pair h 1 1)) (pair h 2 2)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v true true true) (triple v false false false)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 0 0) (pair h 1 2)) (pair h 1 2)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v true true false) (triple v false true false)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 0 1) (pair h 0 1)) (pair h 2 2)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v true false true) (triple v true false false)
      exact ⟨w,by unfold val;linear_combination hw⟩
  · refine both _ ?_ ?_
    · obtain ⟨w,hw⟩:=mul_dvd_mul (mul_dvd_mul (pair h 0 1) (pair h 0 2)) (pair h 1 2)
      exact ⟨w,by unfold val;linear_combination hw⟩
    · obtain ⟨w,hw⟩:=mul_dvd_mul (triple v true true false) (triple v true false false)
      exact ⟨w,by unfold val;linear_combination hw⟩
theorem original_rows {n j:ℕ} (hj:3<j) (hh:2*j≤n) (bad:¬Good n 3 j) :
    (n:ℤ)-1 ∣ 3*(j:ℤ)*(j-1) ∧ (n:ℤ)-2 ∣ 12*(j:ℤ)*(j-1)*(j-2) := by
  have h4 := cubic_bad_four bad hj (by omega)
  have hn : 8≤n := by omega
  have oddr : (n-1).Coprime 2 := by
    rw [Nat.coprime_comm,Nat.prime_two.coprime_iff_not_dvd]
    omega
  have a := cubic_first_dvd bad hj (by omega) oddr
  have b := cubic_common (a:=j) (b:=n) (m:=1) (t:=2) bad hj (by omega)
    (by decide) (by decide) (by simp) (by simp) (by omega)
  have h₁ : (n:ℤ)-1∣3*(j:ℤ)*(j-1) := by
    have h : (((n-1:ℕ):ℤ))∣((3*j*(j-1):ℕ):ℤ) := by exact_mod_cast a
    push_cast [Nat.cast_sub (show 1≤n by omega),Nat.cast_sub (show 1≤j by omega)] at h
    exact h
  have h₂ : (n:ℤ)-2∣6*(j:ℤ)*((n:ℤ)-j)*((n:ℤ)-2*j) := by
    have h : (((n-2:ℕ):ℤ))∣((6*j*((n-j)*(n-2*j)):ℕ):ℤ) := by exact_mod_cast b
    push_cast [Nat.cast_sub (show 2≤n by omega),Nat.cast_sub (show j≤n by omega),Nat.cast_sub hh] at h
    simpa [mul_assoc] using h
  obtain ⟨v,hv⟩:=h₂
  exact ⟨h₁,⟨v+6*j*(3*j-(n:ℤ)-2),by linear_combination hv⟩⟩

theorem monomial {n j:ℕ} (hj:3<j) (hh:2*j≤n) (bad:¬Good n 3 j) (gs:List Gen) :
    (A n)^gs.length ∣ 432^gs.length*(gs.map (val n j)).prod := by
  obtain ⟨a,b⟩:=original_rows hj hh bad
  induction gs with
  | nil => simp
  | cons g gs ih =>
    have d:=mul_dvd_mul (row_divides a b g) ih
    simpa [List.length_cons,pow_succ',mul_assoc,mul_left_comm,mul_comm] using d
#print axioms row_divides
#print axioms original_rows
#print axioms monomial
end Windmill.CubicAuxiliaryJets
