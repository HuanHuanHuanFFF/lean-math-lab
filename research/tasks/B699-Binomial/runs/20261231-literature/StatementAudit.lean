/- A statement-fidelity test, not a proof of Erdős #699.
Original paper: P. Erdős and G. Szekeres, Austral. Math. Soc. Gaz. 5
(1978), 97–99, Conjecture 1 and the strict-threshold example (28,5,14).
Independent comparison: Google DeepMind Formal Conjectures, 699.lean,
commit 384a0d0e79b08027ae992a3feda8fa75c794806a.
This module uses no previous Windmill results and contains no routines
for producing factors or finding prime witnesses. -/
import Mathlib.Data.Nat.Choose.Vandermonde
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.NormNum

namespace WindmillStatementAudit

def Original : Prop :=
  ∀ n i j : ℕ, 1 ≤ i → i < j → j ≤ n / 2 →
    ∃ p : ℕ, p.Prime ∧ i ≤ p ∧ p ∣ n.choose i ∧ p ∣ n.choose j

def PublicEncoding : Prop :=
  ∀ n i j : ℕ, 1 ≤ i → i < j → j ≤ n / 2 →
    ∃ p : ℕ, p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j)

/-- Merely equates two encodings of the question, not a solution. -/
theorem statements_equivalent : Original ↔ PublicEncoding := by
  unfold Original PublicEncoding
  constructor
  · intro h n i j hi hij hj
    obtain ⟨p,hp,hpi,h1,h2⟩ := h n i j hi hij hj
    exact ⟨p,hp,hpi,Nat.dvd_gcd h1 h2⟩
  · intro h n i j hi hij hj
    obtain ⟨p,hp,hpi,hd⟩ := h n i j hi hij hj
    exact ⟨p,hp,hpi,hd.trans (Nat.gcd_dvd_left _ _),
      hd.trans (Nat.gcd_dvd_right _ _)⟩

/-- An independently transcribed elementary counting identity from
Erdős–Szekeres (1978), already in Mathlib. No prime theorem is asserted. -/
theorem nested_selection (n i j : ℕ) (hi : i ≤ j) :
    n.choose i * (n-i).choose (j-i) = n.choose j * j.choose i :=
  (Nat.choose_mul hi).symm


open Finset Finset.Nat in
/-- Independent audit of the index conventions in Vandermonde. -/
theorem convolution (n j i : ℕ) (hj : j ≤ n) :
    (∑ rs ∈ antidiagonal i, j.choose rs.1 * (n-j).choose rs.2) = n.choose i := by
  rw [← Nat.add_choose_eq, Nat.add_sub_of_le hj]

/-- A test of the >= versus > boundary: the *published* fixed example.
No new example is searched for. -/
theorem printed_example :
    1 ≤ (5:ℕ) ∧ 5 < 14 ∧ 14 ≤ (28:ℕ)/2 ∧
      Nat.gcd ((28:ℕ).choose 5) ((28:ℕ).choose 14) = 1080 := by
  decide

/-- The original threshold is achievable for this printed example. -/
theorem printed_example_threshold :
    5 ≤ (5:ℕ) ∧ Nat.Prime 5 ∧
    (5:ℕ) ∣ (28:ℕ).choose 5 ∧ (5:ℕ) ∣ (28:ℕ).choose 14 := by decide

/-- A mutation test rejects the strict (incorrect) replacement at the
printed example. Uses only the known explicit decomposition of 1080. -/
theorem strict_threshold_mutation :
    ¬ ∃ p : ℕ, p.Prime ∧ 5 < p ∧ p ∣ Nat.gcd ((28:ℕ).choose 5) ((28:ℕ).choose 14) := by
  rintro ⟨p,hp,hh,hd⟩
  rw [printed_example.2.2.2, show 1080 = 8 * 27 * 5 by decide] at hd
  rcases hp.dvd_mul.mp hd with h | h
  · rcases hp.dvd_mul.mp h with h8 | h27
    · rw [show 8 = 2^3 by decide] at h8
      have h2 := hp.dvd_of_dvd_pow h8
      have := Nat.le_of_dvd (by decide : 0 < 2) h2
      omega
    · rw [show 27 = 3^3 by decide] at h27
      have h3 := hp.dvd_of_dvd_pow h27
      have := Nat.le_of_dvd (by decide : 0 < 3) h3
      omega
  · have := Nat.le_of_dvd (by decide : 0 < 5) h
    omega

#print axioms statements_equivalent
#print axioms nested_selection
#print axioms convolution
#print axioms printed_example
#print axioms printed_example_threshold
#print axioms strict_threshold_mutation

end WindmillStatementAudit
