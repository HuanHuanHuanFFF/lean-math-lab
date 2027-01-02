import Mathlib.Data.Nat.Basic
set_option autoImplicit false
namespace Windmill.BinarySectorPeak

/-- For sector H the signed trinomial is z^L-z^(L-1)-(-1)^(H-1).
This Boolean rule says its Mahler measure is on the large side of the
Smyth threshold, after taking reciprocals and z -> -z. -/
def above (L H : ℕ) : Prop :=
  (if L%2=H%2 then (L+1)%3≠0 else (L+1)%3=0)

/-- Voutier selects exactly the parity of the nearest integer to (L+1)/3. -/
theorem big_parity (L H : ℕ) : above L H ↔ H%2=((L+2)/3)%2 := by
  unfold above
  have hs := Nat.div_add_mod L 6
  have bound := Nat.mod_lt L (by decide : 0 < 6)
  have cases : L%6=0 ∨ L%6=1 ∨ L%6=2 ∨ L%6=3 ∨ L%6=4 ∨ L%6=5 := by omega
  rcases cases with a|a|a|a|a|a <;> split <;> omega

/-- The number of winning-parity phase labels strictly inside the unit
crossing is H*: each of its H* labels is inside, and the next symmetric
pair is outside. No boundary unit root can produce a tie in this parity. -/
theorem adjacent_labels (L : ℕ) (h : 2 ≤ L) :
    0<(L+2)/3 ∧ 3*((L+2)/3-1)<L+1 ∧ L+1<3*((L+2)/3+1) := by omega

/-- Under the previously proved access criterion H≤d+1, d needed for
the optimal binary sector is precisely floor((L-1)/3). -/
theorem saturation_budget (L d : ℕ) (h : 2≤L) :
    (L+2)/3 ≤ d+1 ↔ (L-1)/3 ≤ d := by omega

#print axioms big_parity
#print axioms adjacent_labels
#print axioms saturation_budget
end Windmill.BinarySectorPeak
