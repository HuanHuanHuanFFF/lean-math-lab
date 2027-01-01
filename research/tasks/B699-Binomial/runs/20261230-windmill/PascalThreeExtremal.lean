import PascalThreeHalf
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem color_le_one (n j : ℕ) : nz n j≤1 := by unfold nz; split <;> omega

theorem row_bound (v : ℕ) : row v≤v+1 := by
  calc
    _≤∑ j ∈ range (v+1), 1 := sum_le_sum (fun j _ => color_le_one v j)
    _=_ := by simp

theorem ctr_bound (v : ℕ) : ctr v ≤ (if v%2=0 then 1 else 0) := by
  unfold ctr
  split_ifs <;> simp [color_le_one]

private theorem ctr_full {v : ℕ} (hf : row v=v+1) :
    ctr v=if v%2=0 then 1 else 0 := by
  have ef : (∑ j ∈ range (v+1),nz v j)=∑ j ∈ range (v+1),1 := by simpa [row] using hf
  have ev:=(sum_eq_sum_iff_of_le (fun j (_hj : j ∈ range (v+1)) => color_le_one v j)).1 ef
  unfold ctr
  rw [ev (v/2) (by apply mem_range.mpr; omega)]

def extremal (v : ℕ) : Prop := ∃ r : ℕ, v+1=3^r ∨ v+1=2*3^r

private theorem extremal_of_full (n : ℕ) : row n=n+1 → extremal n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro full
    by_cases h : n<3
    · interval_cases n
      · exact ⟨0,Or.inl rfl⟩
      · exact ⟨0,Or.inr rfl⟩
      · exact ⟨1,Or.inl rfl⟩
    · let v := n/3
      let s := n%3
      have e : n=3*v+s := by dsimp [v,s]; omega
      have sv : s<3 := by dsimp [s]; omega
      have vv : 0<v := by dsimp [v]; omega
      have step:=base_row v s sv
      rw [←e,full] at step
      have bd:=row_bound v
      have ss : s=2 := by
        interval_cases s <;> simp at step <;> omega
      rw [ss] at e step
      have vfull : row v=v+1 := by omega
      obtain ⟨r,hr⟩:=ih v (by dsimp [v]; omega) vfull
      refine ⟨r+1,?_⟩
      rcases hr with g|g
      · left; rw [pow_succ']; omega
      · right; rw [pow_succ']; omega

private theorem full_family {a : ℕ} (ha : a=1 ∨ a=2) (r : ℕ) :
    row (a*3^r-1)=a*3^r := by
  induction r with
  | zero => rcases ha with rfl|rfl <;> decide
  | succ r ih =>
    have p : 0<a*3^r := by exact Nat.mul_pos (by omega) (by positivity)
    have e : a*3^(r+1)-1=3*(a*3^r-1)+2 := by
      have prod : a*3^(r+1)=3*(a*3^r) := by rw [pow_succ]; ring
      omega
    rw [e,base_row _ _ (by decide),ih,pow_succ]; ring

theorem full_iff_extremal (v : ℕ) : row v=v+1 ↔ extremal v := by
  refine ⟨extremal_of_full v,?_⟩
  rintro ⟨r,h|h⟩
  · have c:=full_family (a:=1) (Or.inl rfl) r
    simp only [one_mul] at c
    rw [←h] at c
    simpa using c
  · have c:=full_family (a:=2) (Or.inr rfl) r
    rw [←h] at c
    simpa using c

def residueCenter (s v : ℕ) : ℕ := if s=1 then 0 else if v%2=0 then 1 else 0

/-- The best row-wise upper bound for misses from the number of ternary holes in
the high digits; equality holds on exactly two explicit geometric row families. -/
theorem sharp_row {v s : ℕ} (hv : 0<v) (hs : s<3) :
    let M:=2*miss (9*v+s)+2*(s+1)
    let bound:=(s+1)*(v+1)+residueCenter s v
    M≤bound ∧ (M=bound ↔ extremal v) := by
  dsimp only
  have e:=missed_in_row hv hs
  rw [e]
  have cr : (if s=1 then 0 else ctr v) ≤ residueCenter s v := by
    unfold residueCenter
    split_ifs with h h <;> simp_all [ctr]
    exact color_le_one _ _
  have rb:=row_bound v
  have comp := Nat.mul_le_mul_left (s+1) rb
  refine ⟨by omega,?_⟩
  constructor
  · intro eql
    apply (full_iff_extremal v).mp
    by_contra! fail
    have str:=Nat.mul_lt_mul_of_pos_left (show row v<v+1 by omega) (by omega : 0<s+1)
    omega
  · intro ex
    have f:=(full_iff_extremal v).mpr ex
    rw [f,ctr_full f]; rfl
#print axioms full_iff_extremal
#print axioms sharp_row
end Windmill.ThreeColors