import CubicCentralSextic
import CubicTransverse
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
set_option autoImplicit false
namespace Windmill.CubicCentralOriginal
open Windmill.CubicCentralSextic
open Windmill699
theorem row_one {n d : ℤ} (h:n-1∣3*(d^2-1)) : (n-1)^3 ∣ 27*F n (d^2) := by
  obtain ⟨a,ha⟩ := h
  refine ⟨(a-9)*((a+3)*(a-9)+36*(n-2)),?_⟩
  calc
    27*F n (d^2) = (3*(d^2-1)-9*(n-1))*((3*(d^2-1)+3*(n-1))*(3*(d^2-1)-9*(n-1))+36*(n-2)*(n-1)^2) := by unfold F;ring
    _ = _ := by rw [ha];ring

theorem row_two {n d : ℤ} (h:n-2∣6*d*(d^2-4)) : (n-2)^2 ∣ 36*F n (d^2) := by
  obtain ⟨a,ha⟩ := h
  let z:=n-2
  let b:=(11*d^2-20)+(4*d^2-31)*z-12*z^2
  refine ⟨a^2-30*d*a+36*b,?_⟩
  calc
    36*F n (d^2) = (6*d*(d^2-4))^2-30*z*d*(6*d*(d^2-4))+36*z^2*b := by unfold F z b;ring
    _ = _ := by rw [ha];unfold z;ring

theorem clean_denominator {n d : ℤ} (h1:n-1∣3*(d^2-1)) (h2:n-2∣6*d*(d^2-4)) :
 (n-1)^3*(n-2)^2∣108*F n (d^2) := by
  have c : IsCoprime (n-1) (n-2) := ⟨1,-1,by ring⟩
  have cp : IsCoprime ((n-1)^3) ((n-2)^2) := c.pow_left.pow_right
  apply cp.mul_dvd
  · obtain ⟨a,ha⟩:=row_one h1
    exact ⟨4*a,by linear_combination 4*ha⟩
  · obtain ⟨a,ha⟩:=row_two h2
    exact ⟨3*a,by linear_combination 3*ha⟩

theorem nonzero {n d : ℤ} (hn:8≤n) (h4:4∣n) (he:2∣d) : F n (d^2)≠0 := by
  obtain ⟨q,hq⟩:=h4
  obtain ⟨v,hv⟩:=he
  have A : d^2-3*n+2≠0 := by
    intro h
    have : 4*(v^2-3*q)=-2 := by rw [hq,hv] at h;nlinarith only [h]
    omega
  have B : 0<(d^2+n-2)*(d^2-3*n+2)+4*(n-2)*(n-1)^2 := by
    have id : (d^2+n-2)*(d^2-3*n+2)+4*(n-2)*(n-1)^2 =
      (d^2-n)^2+4*(n-3)*(n-1)^2 := by ring
    rw [id]
    have h : 0<n-3 := by omega
    have g : 0<n-1 := by omega
    positivity
  exact mul_ne_zero A (ne_of_gt B)

theorem necessary {n j : ℕ} (hj : 3<j) (hh : j≤n/2) (bad : ¬ Good n 3 j) :
 let N:ℤ:=n;let d:ℤ:=(n:ℤ)-2*j
 (N-1)^3*(N-2)^2 ∣ 108*F N (d^2) ∧ F N (d^2)≠0 := by
  dsimp only
  have h4:=cubic_bad_four bad hj hh
  have hs:n≥8:=by omega
  have odd : (n-1).Coprime 2 := by
    rw [Nat.coprime_comm,Nat.prime_two.coprime_iff_not_dvd]
    omega
  have a:=cubic_first_dvd bad hj (by omega) odd
  have b:=cubic_common (a:=j) (b:=n) (m:=1) (t:=2) bad hj (by omega)
    (by decide) (by decide) (by simp) (by simp) (by omega)
  have h1:(n:ℤ)-1∣3*(j:ℤ)*(j-1) := by
    have h : (((n-1:ℕ):ℤ))∣((3*j*(j-1):ℕ):ℤ) := by exact_mod_cast a
    push_cast [Nat.cast_sub (show 1≤n by omega),Nat.cast_sub (show 1≤j by omega)] at h
    exact h
  have h2:(n:ℤ)-2∣6*(j:ℤ)*((n-j)*(n-2*j)) := by
    have h : (((n-2:ℕ):ℤ))∣((6*j*((n-j)*(n-2*j)):ℕ):ℤ) := by exact_mod_cast b
    push_cast [Nat.cast_sub (show 2≤n by omega),Nat.cast_sub (show j≤n by omega),Nat.cast_sub (show 2*j≤n by omega)] at h
    exact h
  constructor
  · apply clean_denominator
    · obtain ⟨q,hq⟩:=h1
      refine ⟨3*((n:ℤ)+1-4*j)+4*q,?_⟩
      linear_combination 4*hq
    · obtain ⟨q,hq⟩:=h2
      refine ⟨6*((n:ℤ)-2*j)*(n+2)-4*q,?_⟩
      linear_combination -4*hq
  · apply nonzero (by exact_mod_cast hs) (by exact_mod_cast h4)
    obtain ⟨q,hq⟩:=h4
    exact ⟨2*(q:ℤ)-j,by rw [hq];push_cast;ring⟩

#print axioms row_one
#print axioms row_two
#print axioms clean_denominator
#print axioms nonzero
#print axioms necessary
end Windmill.CubicCentralOriginal
