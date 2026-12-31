import BlockThreshold

namespace WindmillBlockCounting
open Finset Finset.Nat

/-- The diagonal and the two nearest exchange terms of Vandermonde. -/
theorem three_diagonal_terms (n k : ℕ) (hk : 0<k) :
    (n.choose k)^2+2*(n.choose (k-1)*n.choose (k+1)) ≤ (2*n).choose (2*k) := by
  rw [show 2*n=n+n by omega, Nat.add_choose_eq]
  let s : Finset (ℕ×ℕ) := {(k,k),(k-1,k+1),(k+1,k-1)}
  let f : ℕ×ℕ → ℕ := fun x => n.choose x.1*n.choose x.2
  have hs : s ⊆ antidiagonal (2*k) := by
    intro x hx
    simp only [s, mem_insert, mem_singleton] at hx
    rcases hx with rfl|rfl|rfl <;> rw [mem_antidiagonal] <;> omega
  have hsum := Finset.sum_le_sum_of_subset (f:=f) hs
  have h1 : (k,k)≠(k-1,k+1) := by intro h; have := congrArg Prod.snd h; simp at this
  have h2 : (k,k)≠(k+1,k-1) := by intro h; have := congrArg Prod.fst h; simp at this
  have h3 : (k-1,k+1)≠(k+1,k-1) := by intro h; have := congrArg Prod.fst h; simp only at this; omega
  simpa [s,f,h1,h2,h3, pow_two, two_mul, Nat.mul_comm, Nat.add_assoc] using hsum

/-- Strict comparison on the single-column extension of the short-domain endpoint. -/
theorem square_boundary {k : ℕ} (hk : 2≤k) :
    ((3*k-1).choose (2*k-1))^2 < (6*k-2).choose (2*k-1) := by
  let A := (3*k-1).choose k
  let B := (3*k-1).choose (k-1)
  let C := (3*k-1).choose (k+1)
  let D := (6*k-2).choose (2*k)
  let E := (6*k-2).choose (2*k-1)
  have hA : 0<A := Nat.choose_pos (by omega)
  have hb := Nat.choose_succ_right_eq (3*k-1) (k-1)
  have hc := Nat.choose_succ_right_eq (3*k-1) k
  have hd := Nat.choose_succ_right_eq (6*k-2) (2*k-1)
  have ht := three_diagonal_terms (3*k-1) k (by omega)
  have hb' : A*k=B*(2*k) := by simpa [A,B,show k-1+1=k by omega,show 3*k-1-(k-1)=2*k by omega] using hb
  have hc' : C*(k+1)=A*(2*k-1) := by simpa [A,C,show 3*k-1-k=2*k-1 by omega] using hc
  have hd' : D*(2*k)=E*(4*k-1) := by simpa [D,E,show 2*k-1+1=2*k by omega,show 6*k-2-(2*k-1)=4*k-1 by omega] using hd
  have ht' : A^2+2*(B*C)≤D := by simpa [A,B,C,D,show 2*(3*k-1)=6*k-2 by omega] using ht
  have ha2 : A=2*B := by nlinarith
  have hct : (k+1)*C+A=2*k*A := by
    have hs : 2*k-1+1=2*k := by omega
    nlinarith [congrArg (fun x : ℕ => x*A) hs]
  have hsum : (k+1)*(A^2+2*(B*C))=3*k*A^2 := by
    calc
      (k+1)*(A^2+2*(B*C)) = k*A^2 + A*((k+1)*C+A) := by rw [ha2]; ring
      _ = k*A^2 + A*(2*k*A) := by rw [hct]
      _ = 3*k*A^2 := by ring
  have hprod : (k+1)*(4*k-1)*E≥6*k^2*A^2 := by
    calc
      6*k^2*A^2 = (2*k)*((k+1)*(A^2+2*(B*C))) := by rw [hsum]; ring
      _ ≤ (2*k)*((k+1)*D) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ ht')
      _ = (k+1)*(D*(2*k)) := by ring
      _ = (k+1)*(E*(4*k-1)) := by rw [hd']
      _ = (k+1)*(4*k-1)*E := by ring
  have hpoly : (k+1)*(4*k-1)<6*k^2 := by
    have hsub : 4*k-1+1=4*k := by omega
    have hk2 : 2*k≤k*k := Nat.mul_le_mul_right k hk
    nlinarith only [hk, hk2, congrArg (fun x : ℕ => x*(k+1)) hsub]
  have he : A^2<E := by
    by_contra! h
    have hle := Nat.mul_le_mul_left ((k+1)*(4*k-1)) h
    have hlt := Nat.mul_lt_mul_of_pos_right hpoly (pow_pos hA 2)
    omega
  have hs : (3*k-1).choose (2*k-1)=A := by
    simpa [A, show 3*k-1-(2*k-1)=k by omega] using
      (Nat.choose_symm (show 2*k-1≤3*k-1 by omega)).symm
  simpa [hs,E] using he

/-- A one-column extension beyond the original 2j≤3i boundary, excluding i=1. -/
theorem square_short_plus_one {n i j : ℕ} (hi : 2≤i) (hij : i<j)
    (hhalf : 2*j≤n) (hshort : 2*j≤3*i+1) :
    (j.choose i)^2<n.choose i := by
  by_cases h : 2*j≤3*i
  · exact short_block_bound (q:=2) (by omega) (by omega) hij hhalf (by omega)
  · let k := j-i
    have hk : 2≤k := by dsimp [k]; omega
    have hie : i=2*k-1 := by dsimp [k]; omega
    have hje : j=3*k-1 := by dsimp [k]; omega
    rw [hie,hje]
    exact (square_boundary hk).trans_le (Nat.choose_le_choose _ (by omega))

/-- The only omitted smallest-index boundary is an actual equality. -/
theorem one_column_exception : ((2:ℕ).choose 1)^2=(4:ℕ).choose 1 := by decide

/-- Two columns of uniform enlargement are already false. -/
theorem two_column_failure :
    ((4:ℕ).choose 2)^2>(8:ℕ).choose 2 ∧ 2*4≤3*2+2 := by decide

#print axioms three_diagonal_terms
#print axioms square_boundary
#print axioms square_short_plus_one
#print axioms one_column_exception
#print axioms two_column_failure
end WindmillBlockCounting
