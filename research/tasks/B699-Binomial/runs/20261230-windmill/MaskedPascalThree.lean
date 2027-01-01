import MaskedPascal
set_option autoImplicit false
open Windmill.PascalProfiles
namespace Windmill.MaskedPascal

/-- Both source triples have separated adjacent pairs and positive original lower-half
indices. Once the very last sample is discarded they can agree at one common scale
even though the gaps are respectively 3 and 2 and the rows differ cubically. -/
def row₁ (t : ℕ) : ℕ := 12*t+7
def col₁ (t : ℕ) : ℕ := 6*t
def row₂ (t : ℕ) : ℕ := 72*t^3+144*t^2+100*t+23
def col₂ (t : ℕ) : ℕ := 36*t^3+54*t^2+26*t+2

theorem three_geometry (t : ℕ) (ht : 0<t) : 0<col₁ t ∧ 0<col₂ t ∧
    2*(col₁ t+3)≤row₁ t ∧ 2*(col₂ t+2)≤row₂ t ∧ row₁ t<row₂ t := by
  unfold col₁ col₂ row₁ row₂; constructor
  · omega
  constructor
  · positivity
  constructor
  · omega
  constructor <;> omega

private theorem algebra (t : ℕ) :
    step (row₁ t) (col₁ t) 0=step (row₂ t) (col₂ t) 0 ∧
    block (row₁ t) (col₁ t) 0 3=block (row₂ t) (col₂ t) 0 2 := by
  constructor
  · unfold step row₁ row₂ col₁ col₂
    push_cast
    field_simp; ring
  · simp only [block,Finset.prod_range_succ,Finset.prod_range_zero,Nat.zero_add,one_mul]
    unfold step row₁ row₂ col₁ col₂
    push_cast
    field_simp; ring

theorem infinite_three_collisions (t : ℕ) (ht : 0<t) :
    ∃ c : ℚ, Pair (row₁ t) (col₁ t) (row₂ t) (col₂ t) c ∧
      entry (row₁ t) (col₁ t+3) = c*entry (row₂ t) (col₂ t+2) := by
  obtain ⟨_,_,h₁,h₂,_⟩:=three_geometry t ht
  let c := entry (row₁ t) (col₁ t) / entry (row₂ t) (col₂ t)
  have z : entry (row₂ t) (col₂ t) ≠ 0 := ne_of_gt (entry_pos (by omega))
  have e : entry (row₁ t) (col₁ t)=c*entry (row₂ t) (col₂ t) := by
    dsimp [c]; field_simp [z]
  obtain ⟨a,b⟩:=algebra t
  have calc_transfer {x y u v w s : ℚ} (xy : x=y) (uv : u=c*v)
      (p : x*u=w) (q : y*v=s) : w=c*s := by rw [←p,←q,xy,uv]; ring
  refine ⟨c,⟨e,?_⟩,?_⟩
  · have p:=block_entry (row₁ t) (col₁ t) 0 1 (by omega)
    have q:=block_entry (row₂ t) (col₂ t) 0 1 (by omega)
    simp [block] at p q
    exact calc_transfer a e p q
  · have p:=block_entry (row₁ t) (col₁ t) 0 3 (by omega)
    have q:=block_entry (row₂ t) (col₂ t) 0 2 (by omega)
    simp only [Nat.add_zero] at p q
    exact calc_transfer b e p q

#print axioms three_geometry
#print axioms infinite_three_collisions
end Windmill.MaskedPascal