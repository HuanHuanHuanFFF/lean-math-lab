import Mathlib.Data.Nat.Choose.Vandermonde
import Mathlib.Algebra.Order.BigOperators.Group.Finset

namespace WindmillBlockCounting
open Finset Finset.Nat

/-- One summand is at most the full Vandermonde convolution. -/
theorem block_injection (m n k l : ℕ) :
    m.choose k * n.choose l ≤ (m+n).choose (k+l) := by
  rw [Nat.add_choose_eq]
  exact Finset.single_le_sum (f:=fun x : ℕ×ℕ => m.choose x.1 * n.choose x.2)
    (fun _ _ => Nat.zero_le _) (a:=(k,l)) (by simp)

/-- A one-object exchange yields a second positive summand. -/
theorem block_exchange {m n k l : ℕ} (hk : 0<k) (hkm : k≤m) (hln : l<n) :
    m.choose k * n.choose l < (m+n).choose (k+l) := by
  rw [Nat.add_choose_eq]
  let f : ℕ×ℕ → ℕ := fun x => m.choose x.1 * n.choose x.2
  have h₁ : (k,l)∈antidiagonal (k+l) := by simp
  have h₂ : (k-1,l+1)∈antidiagonal (k+l) := by rw [mem_antidiagonal]; omega
  have hn : (k-1,l+1)≠(k,l) := by intro h; have := congrArg Prod.snd h; simp at this
  have hp : 0<f (k-1,l+1) := Nat.mul_pos (Nat.choose_pos (by omega)) (Nat.choose_pos (by omega))
  exact Finset.single_lt_sum (f:=f) hn h₁ h₂ hp (fun _ _ _ => Nat.zero_le _)

/-- Selecting k objects independently in q blocks is an injection. -/
theorem power_diagonal (q n k : ℕ) :
    (n.choose k)^q ≤ (q*n).choose (q*k) := by
  induction q with
  | zero => simp
  | succ q ih =>
    simpa [pow_succ, Nat.succ_mul] using
      (Nat.mul_le_mul_right (n.choose k) ih).trans (block_injection (q*n) n (q*k) k)

/-- For at least two nontrivial blocks, the injection is not surjective. -/
theorem strict_power_diagonal {q n k : ℕ} (hq : 2≤q) (hk : 0<k) (hkn : k<n) :
    (n.choose k)^q < (q*n).choose (q*k) := by
  obtain ⟨s,rfl⟩ := Nat.exists_eq_add_of_le hq
  induction s with
  | zero =>
    simpa [pow_two, two_mul] using block_exchange (m:=n) (n:=n) hk hkn.le hkn
  | succ s ih =>
    have hp := Nat.choose_pos hkn.le
    have h := (Nat.mul_lt_mul_of_pos_right (ih (by omega)) hp).trans_le
      (block_injection ((2+s)*n) n ((2+s)*k) k)
    rw [show 2+(s+1)=(2+s)+1 by omega, pow_succ]
    convert h using 1 <;> congr 1 <;> ring

/-- Monotonicity on the increasing half of a Pascal row. -/
theorem choose_mono_half {n a b : ℕ} (hab : a≤b) (hb : b≤n/2) :
    n.choose a ≤ n.choose b := by
  apply Nat.le_induction (P:=fun r _ => r≤n/2 → n.choose a ≤ n.choose r) _ _ b hab hb
  · intro _; rfl
  · intro r _ ih hr
    exact (ih (by omega)).trans (Nat.choose_le_succ_of_lt_half_left (by omega))

/-- A q-block extension of the published square/short-domain counting argument.
This is only a counting inequality, with no arithmetic conclusion. -/
theorem short_block_bound {q n i j : ℕ} (hq : 2≤q) (hi : 1≤i) (hij : i<j)
    (hrow : q*j≤n) (hshort : q*j≤(q+1)*i) :
    (j.choose i)^q < n.choose i := by
  have hk : 0<j-i := by omega
  have hkj : j-i<j := by omega
  have hd := strict_power_diagonal hq hk hkj
  rw [Nat.choose_symm hij.le] at hd
  have hbalance : q*(j-i)≤i := by
    have he : q*(j-i)+q*i=q*j := by rw [← Nat.mul_add, Nat.sub_add_cancel hij.le]
    nlinarith
  have hhalf : i≤(q*j)/2 := by
    have hj : 2*j≤q*j := Nat.mul_le_mul_right j hq
    omega
  exact hd.trans_le ((choose_mono_half hbalance hhalf).trans (Nat.choose_le_choose i hrow))

/-- Endpoints show that the nontrivial block conditions cannot be erased. -/
theorem degenerate_diagonal (q n : ℕ) :
    (n.choose 0)^q = (q*n).choose (q*0) ∧
    (n.choose n)^q = (q*n).choose (q*n) := by simp

/-- The q=3 threshold endpoint is nonempty and strict. -/
theorem cubic_endpoint : ((4:ℕ).choose 3)^3 < (12:ℕ).choose 3 := by decide

#print axioms block_injection
#print axioms block_exchange
#print axioms power_diagonal
#print axioms strict_power_diagonal
#print axioms short_block_bound
#print axioms degenerate_diagonal
#print axioms cubic_endpoint
end WindmillBlockCounting
