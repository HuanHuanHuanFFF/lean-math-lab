import BinomialProductTransfer

namespace WindmillLowColumnCounting

/-- The i=2 counting comparison has an exact strict integer-polynomial criterion. -/
theorem column_two_iff (j n : ℕ) :
    (j.choose 2)^2<n.choose 2 ↔ (j*(j-1))^2<2*n*(n-1) := by
  have hJ : j*(j-1)=2*j.choose 2 := by
    simpa [Nat.choose_one_right,mul_comm] using (Nat.choose_succ_right_eq j 1).symm
  have hN : n*(n-1)=2*n.choose 2 := by
    simpa [Nat.choose_one_right,mul_comm] using (Nat.choose_succ_right_eq n 1).symm
  rw [show 2*n*(n-1)=2*(n*(n-1)) by ring,hJ,hN]
  constructor <;> intro h <;> nlinarith only [h]

/-- A genuine equality shows why the strict criterion cannot be silently weakened. -/
theorem column_two_tie : ((4:ℕ).choose 2)^2=(9:ℕ).choose 2 := by norm_num [Nat.choose]

/-- Exact centered falling-factorial expression for column three. -/
theorem column_three_identity (n : ℕ) (hn : 2≤n) :
    6*(n.choose 3:ℚ)=((n:ℚ)-1)*(((n:ℚ)-1)^2-1) := by
  have h1 := Nat.choose_succ_right_eq n 1
  have h2 := Nat.choose_succ_right_eq n 2
  have h1Q : (n.choose 2:ℚ)*2=(n:ℚ)*((n-1:ℕ):ℚ) := by
    exact_mod_cast (show n.choose 2*2=n*(n-1) by simpa using h1)
  have h2Q : (n.choose 3:ℚ)*3=(n.choose 2:ℚ)*((n-2:ℕ):ℚ) := by exact_mod_cast h2
  rw [Nat.cast_sub (show 1≤n by omega)] at h1Q
  rw [Nat.cast_sub hn] at h2Q
  norm_num only [Nat.cast_one,Nat.cast_ofNat] at h1Q h2Q
  have hmul := congrArg (fun x : ℚ => x*((n:ℚ)-2)) h1Q
  nlinarith only [hmul,h2Q]

/-- The n-aware chord criterion has a full polynomial certification at i=3. -/
theorem column_three_chord {j n : ℕ} (hj : 4≤j) (hjn : j≤n)
    (hc : (3*((j:ℚ)-1)^2-2)^3≤162*((n:ℚ)-1)*(((n:ℚ)-1)^2-1)) :
    (j.choose 3)^2<n.choose 3 := by
  let J : ℚ := (j:ℚ)-1
  let N : ℚ := (n:ℚ)-1
  have hJ := column_three_identity j (by omega)
  have hN := column_three_identity n (by omega)
  change 6*(j.choose 3:ℚ)=J*(J^2-1) at hJ
  change 6*(n.choose 3:ℚ)=N*(N^2-1) at hN
  change (3*J^2-2)^3≤162*N*(N^2-1) at hc
  have hJs : (3:ℚ)≤J := by dsimp [J]; exact_mod_cast (show 3≤(j:ℤ)-1 by omega)
  have hpos : 0<9*J^2-8 := by nlinarith only [sq_nonneg (J-3),hJs]
  have hpoly : (3*J^2-2)^3-27*(J*(J^2-1))^2=9*J^2-8 := by ring
  have hsq := congrArg (fun x : ℚ => x^2) hJ
  have hlt : (j.choose 3:ℚ)^2<(n.choose 3:ℚ) := by
    nlinarith only [hc,hpoly,hsq,hN,hpos]
  exact_mod_cast hlt

#print axioms column_two_iff
#print axioms column_two_tie
#print axioms column_three_identity
#print axioms column_three_chord
end WindmillLowColumnCounting
