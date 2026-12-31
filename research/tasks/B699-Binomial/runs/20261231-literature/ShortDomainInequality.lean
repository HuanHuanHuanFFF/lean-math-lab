/- Independent combinatorial ingredient of the published Price short-domain
argument as recorded by the Erdős Problems research catalog (2026-07-18).
Pure binomial inequalities; no number-theoretic conclusion or witness
search. Attribution and scope in README.md. -/
import Mathlib.Data.Nat.Choose.Vandermonde
import Mathlib.Algebra.Order.BigOperators.Group.Finset

namespace WindmillCounting

open Finset Finset.Nat

/-- The diagonal term of Vandermonde's sum is strictly less than the
whole sum whenever both blocks can exchange one selected object. -/
theorem strict_diagonal {n k : ℕ} (hk : 0 < k) (hkn : k < n) :
    (n.choose k)^2 < (2*n).choose (2*k) := by
  rw [two_mul, Nat.add_choose_eq, pow_two]
  let f : ℕ × ℕ → ℕ := fun x => n.choose x.1 * n.choose x.2
  have h₁ : (k,k) ∈ antidiagonal (2*k) := by rw [mem_antidiagonal]; omega
  have h₂ : (k-1,k+1) ∈ antidiagonal (2*k) := by rw [mem_antidiagonal]; omega
  have hne : (k-1,k+1) ≠ (k,k) := by intro h; have := congrArg Prod.snd h; simp at this
  have hp : 0 < f (k-1,k+1) :=
    Nat.mul_pos (Nat.choose_pos (by omega)) (Nat.choose_pos (by omega))
  exact Finset.single_lt_sum (f:=f) hne h₁ h₂ hp (fun _ _ _ => Nat.zero_le _)

/-- Monotonicity between arbitrary columns on the increasing half-row. -/
theorem choose_mono_half {n a b : ℕ} (hab : a≤b) (hb : b≤n/2) :
    n.choose a ≤ n.choose b := by
  apply Nat.le_induction (P:=fun r _ => r≤n/2 → n.choose a ≤ n.choose r) _ _ b hab hb
  · intro _; rfl
  · intro r _ ih hr
    exact (ih (by omega)).trans (Nat.choose_le_succ_of_lt_half_left (by omega))

/-- The combinatorial comparison in the short-domain paper argument.
No prime-divisor statement is made or assumed. -/
theorem counting_short {n i j : ℕ} (hi : 1≤i) (hij : i<j)
    (hhalf : j≤n/2) (hshort : 2*j≤3*i) :
    (j.choose i)^2 < n.choose i := by
  have hd := strict_diagonal (n:=j) (k:=j-i) (by omega) (by omega)
  rw [Nat.choose_symm hij.le] at hd
  exact hd.trans_le ((choose_mono_half (n:=2*j) (by omega : 2*(j-i)≤i)
      (by omega : i≤(2*j)/2)).trans (Nat.choose_le_choose i (by omega)))

/-- The endpoint i=j cannot be made strict. -/
theorem endpoint_equal (j : ℕ) : (j.choose j)^2 = (2*j).choose (2*j) := by simp

/-- All degenerate cases of the unrestricted counting comparison. -/
theorem diagonal_equality_iff (n k : ℕ) :
    (n.choose k)^2 = (2*n).choose (2*k) ↔ k=0 ∨ n≤k := by
  constructor
  · intro h
    by_contra! h'
    have H:=strict_diagonal (show 0<k by omega) (show k<n by omega)
    exact (ne_of_lt H) h
  · rintro (rfl|h)
    · simp
    · rcases lt_or_eq_of_le h with h'|rfl
      · rw [Nat.choose_eq_zero_of_lt h',Nat.choose_eq_zero_of_lt (show 2*n<2*k by omega)]
        simp
      · exact endpoint_equal n

/-- The limiting ratio is included and non-vacuous. -/
theorem closed_ratio_test :
    1≤(2:ℕ) ∧ 2<3 ∧ 3≤(6:ℕ)/2 ∧ 2*3≤3*2 ∧
      ((3:ℕ).choose 2)^2 < (6:ℕ).choose 2 := by decide

/-- Omitting the shortness hypothesis invalidates this counting inequality. -/
theorem missing_ratio_test :
    1≤(2:ℕ) ∧ 2<5 ∧ 5≤(10:ℕ)/2 ∧
      ¬ (((5:ℕ).choose 2)^2 < (10:ℕ).choose 2) := by decide

/-- Omitting the half-row hypothesis also invalidates it. -/
theorem missing_half_test :
    1≤(2:ℕ) ∧ 2<3 ∧ 2*3≤3*2 ∧
      ¬ (((3:ℕ).choose 2)^2 < (4:ℕ).choose 2) := by decide

#print axioms diagonal_equality_iff
#print axioms closed_ratio_test
#print axioms missing_ratio_test
#print axioms missing_half_test
#print axioms strict_diagonal
#print axioms choose_mono_half
#print axioms counting_short
#print axioms endpoint_equal

end WindmillCounting
