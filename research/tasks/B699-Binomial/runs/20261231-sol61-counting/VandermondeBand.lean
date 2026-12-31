import ChooseExchange
import Mathlib.Data.Nat.Choose.Vandermonde

namespace WindmillExchangeCounting
open Finset Finset.Nat

/-- Keep a symmetric, explicitly embedded band of Vandermonde summands. -/
theorem vandermonde_band {j k h : ℕ} (hhk : h<k) :
    exchangeTerm j k 0 + 2*(∑ r ∈ range h, exchangeTerm j k (r+1)) ≤
      (2*j).choose (2*k) := by
  let f : ℕ×ℕ→ℕ := fun x => j.choose x.1*j.choose x.2
  let P := (range h).image (fun r => (k+(r+1),k-(r+1)))
  let M := (range h).image (fun r => (k-(r+1),k+(r+1)))
  have hP : ∑ x ∈ P,f x = ∑ r ∈ range h,exchangeTerm j k (r+1) := by
    dsimp [P]
    rw [Finset.sum_image]
    · apply sum_congr rfl
      intro r _
      simp [f,exchangeTerm,Nat.mul_comm]
    · intro r hr s hs he
      have := congrArg Prod.fst he
      simp only at this
      omega
  have hM : ∑ x ∈ M,f x = ∑ r ∈ range h,exchangeTerm j k (r+1) := by
    dsimp [M]
    rw [Finset.sum_image]
    · apply sum_congr rfl
      intro r _
      simp [f,exchangeTerm]
    · intro r hr s hs he
      have := congrArg Prod.snd he
      simp only at this
      omega
  have hdisj : Disjoint P M := by
    apply Finset.disjoint_left.mpr
    intro x hx hy
    obtain ⟨r,hr,he1⟩ := mem_image.mp hx
    obtain ⟨s,hs,he2⟩ := mem_image.mp hy
    have he := congrArg Prod.fst (he1.trans he2.symm)
    simp only at he
    omega
  have hd : (k,k)∉P∪M := by
    intro hd
    rcases mem_union.mp hd with hp|hm
    · obtain ⟨r,hr,he⟩ := mem_image.mp hp
      have := congrArg Prod.fst he
      simp only at this
      omega
    · obtain ⟨r,hr,he⟩ := mem_image.mp hm
      have := congrArg Prod.snd he
      simp only at this
      omega
  have hsub : insert (k,k) (P∪M) ⊆ antidiagonal (2*k) := by
    intro x hx
    rcases mem_insert.mp hx with rfl|hu
    · rw [mem_antidiagonal]; omega
    · rcases mem_union.mp hu with hp|hm
      · obtain ⟨r,hr,rfl⟩ := mem_image.mp hp
        have hrh := mem_range.mp hr
        rw [mem_antidiagonal]
        omega
      · obtain ⟨r,hr,rfl⟩ := mem_image.mp hm
        have hrh := mem_range.mp hr
        rw [mem_antidiagonal]
        omega
  have hle := Finset.sum_le_sum_of_subset (f:=f) hsub
  rw [sum_insert hd,sum_union hdisj,hP,hM] at hle
  have hV : (∑ x ∈ antidiagonal (2*k),f x)=(2*j).choose (2*k) := by
    rw [show 2*j=j+j by omega,Nat.add_choose_eq]
  rw [hV] at hle
  simpa [f,exchangeTerm,two_mul,Nat.add_assoc] using hle

/-- Reordering of the band into the normalized zero-through-h convention. -/
theorem vandermonde_band_normalized {j k h : ℕ} (_hk : 0<k) (hkj : k<j) (hhk : h<k) :
    2*(∑ r ∈ range (h+1),normalizedExchange j k r)-1 ≤
      ((2*j).choose (2*k):ℚ)/(j.choose k:ℚ)^2 := by
  have hraw := vandermonde_band (j:=j) hhk
  have hp : 0<j.choose k := Nat.choose_pos hkj.le
  have hpq : (0:ℚ)<(j.choose k:ℚ)^2 := sq_pos_of_pos (by exact_mod_cast hp)
  have hs : (∑ r ∈ range (h+1),normalizedExchange j k r)=
      (∑ r ∈ range (h+1),(exchangeTerm j k r:ℚ))/(j.choose k:ℚ)^2 := by
    simp [normalizedExchange,div_eq_mul_inv,Finset.sum_mul]
  rw [hs]
  have hsum : (∑ r ∈ range (h+1),(exchangeTerm j k r:ℚ)) =
      (exchangeTerm j k 0:ℚ)+(∑ r ∈ range h,(exchangeTerm j k (r+1):ℚ)) := by
    simpa [add_comm] using Finset.sum_range_succ' (fun r => (exchangeTerm j k r:ℚ)) h
  rw [hsum]
  have h0 : (exchangeTerm j k 0:ℚ)=(j.choose k:ℚ)^2 := by simp [exchangeTerm,pow_two]
  rw [h0]
  have hcast : (j.choose k:ℚ)^2+2*(∑ r ∈ range h,(exchangeTerm j k (r+1):ℚ)) ≤
      ((2*j).choose (2*k):ℚ) := by
    have := (Nat.cast_le (α:=ℚ)).2 hraw
    simpa [exchangeTerm,pow_two] using this
  apply (le_div_iff₀ hpq).2
  field_simp
  nlinarith only [hcast]

#print axioms vandermonde_band
#print axioms vandermonde_band_normalized
end WindmillExchangeCounting
