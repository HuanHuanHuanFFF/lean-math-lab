import Mathlib.Data.Nat.Choose.Basic

namespace Contribution.EnvironmentProbe

theorem choose_zero (n : Nat) : n.choose 0 = 1 := by
  exact Nat.choose_zero_right n

end Contribution.EnvironmentProbe

#print axioms Contribution.EnvironmentProbe.choose_zero
