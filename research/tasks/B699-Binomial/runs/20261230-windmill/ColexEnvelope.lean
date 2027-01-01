import ColexBlocks
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-! Concave binomial block envelopes, expressed using rational linear support
tests to avoid division at the full-level endpoint. -/
set_option autoImplicit false
namespace Windmill.ColexEnvelope

def good (a b c : ℚ) (s w : ℕ) := 0 ≤ a*w-b*s+c

/-- A linear test nondecreasing in w can be checked on the two ends of a chord. -/
theorem chord_test (a b c x y dx dy m z : ℚ) (ha : 0≤a) (hx : 0<dx)
    (hm : 0≤m) (hh : m≤dx) (hchord : m*dy ≤ z*dx)
    (h0 : 0≤a*y-b*x+c) (h1 : 0≤a*(y+dy)-b*(x+dx)+c) :
    0≤a*(y+z)-b*(x+m)+c := by
  have g0 := mul_nonneg (sub_nonneg.mpr hh) h0
  have g1 := mul_nonneg hm h1
  have g2 := mul_nonneg ha (sub_nonneg.mpr hchord)
  apply nonneg_of_mul_nonneg_right _ hx
  nlinarith only [g0,g1,g2]

theorem chord_nat {a b c : ℚ} {x y dx dy m z : ℕ}
    (ha : 0≤a) (hx : 0<dx) (hh : m≤dx) (hchord : m*dy≤z*dx)
    (h0 : good a b c x y) (h1 : good a b c (x+dx) (y+dy)) :
    good a b c (x+m) (y+z) := by
  unfold good at *
  push_cast at *
  apply chord_test a b c x y dx dy m z ha (by exact_mod_cast hx) (by positivity)
    (by exact_mod_cast hh) (by exact_mod_cast hchord) h0 h1

/-- When the lower index is smaller, the relative growth of the binomial is
smaller; denominator-free cross product. -/
theorem choose_ratio {v h l : ℕ} (hl : l≤h) (hv : h≤v) :
    (v+1).choose l * v.choose h ≤ v.choose l * (v+1).choose h := by
  have L := Nat.choose_mul_succ_eq v l
  have H := Nat.choose_mul_succ_eq v h
  have sub : v+1-h≤v+1-l := by omega
  have pos : 0 < v+1-h := by omega
  apply Nat.le_of_mul_le_mul_right _ pos
  calc
    (v+1).choose l*v.choose h*(v+1-h)
        ≤ (v+1).choose l*(v+1-l)*v.choose h := by
          simpa [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm] using
            Nat.mul_le_mul_left ((v+1).choose l*v.choose h) sub
    _ = v.choose l*(v+1)*v.choose h := by rw [← L]
    _ = v.choose l*(v.choose h*(v+1)) := by ring
    _ = v.choose l*(v+1).choose h*(v+1-h) := by rw [H];ring

/-- Once a consecutive complete-block difference is nonpositive, all later
differences are also nonpositive. -/
theorem slope_step {a b : ℚ} {v h l : ℕ} (ha : 0≤a) (hl : l≤h) (hv : h≤v)
    (hs : a*(v.choose l) ≤ b*(v.choose h)) :
    a*((v+1).choose l) ≤ b*((v+1).choose h) := by
  have p : (0:ℚ)<v.choose h := by exact_mod_cast Nat.choose_pos hv
  have cross : (((v+1).choose l : ℕ):ℚ)*v.choose h ≤
      (v.choose l : ℚ)*(v+1).choose h := by exact_mod_cast choose_ratio hl hv
  have c0 := mul_le_mul_of_nonneg_left cross ha
  have c1 := mul_le_mul_of_nonneg_right hs (by positivity : (0:ℚ)≤(v+1).choose h)
  apply le_of_mul_le_mul_right _ p
  nlinarith only [c0,c1]

/-- A run of complete levels needs only two endpoint tests. -/
theorem complete_run {a b c : ℚ} {lo m hi h l : ℕ}
    (ha : 0≤a) (hl : l≤h) (hv : h≤lo) (hm : lo≤m) (hh : m≤hi)
    (first : good a b c (lo.choose (h+1)) (lo.choose (l+1)))
    (last : good a b c (hi.choose (h+1)) (hi.choose (l+1))) :
    good a b c (m.choose (h+1)) (m.choose (l+1)) := by
  let f : ℕ → ℚ := fun v => a*v.choose (l+1)-b*v.choose (h+1)+c
  have dif (v : ℕ) : f (v+1)=f v+(a*v.choose l-b*v.choose h) := by
    dsimp [f]
    simp only [Nat.choose_succ_succ,Nat.cast_add]
    ring
  change 0≤f lo at first
  change 0≤f hi at last
  change 0≤f m
  by_contra! neg
  have ex : ∃ v, lo≤v ∧ v<m ∧ a*v.choose l ≤ b*v.choose h := by
    by_contra! h
    have grow (i : ℕ) (h1 : lo≤i) (h2 : i≤m) : f lo≤f i := by
      induction i, h1 using Nat.le_induction with
      | base => exact le_rfl
      | succ i hli ih =>
        have dd := h i hli (by omega)
        rw [dif]
        linarith [ih (by omega)]
    exact (not_le_of_gt neg) (first.trans (grow m hm le_rfl))
  obtain ⟨v,loV,vM,vd⟩ := ex
  have negd (i : ℕ) (vi : v≤i) : a*i.choose l≤b*i.choose h := by
    induction i, vi using Nat.le_induction with
    | base => exact vd
    | succ i vii ih => exact slope_step ha hl ((hv.trans loV).trans vii) ih
  have decr (i : ℕ) (mi : m≤i) : f i≤f m := by
    induction i, mi using Nat.le_induction with
    | base => exact le_rfl
    | succ i mI ih =>
      rw [dif]
      linarith [negd i (vM.le.trans mI)]
  exact (not_le_of_gt neg) (last.trans (decr hi hh))

#print axioms chord_nat
#print axioms complete_run
end Windmill.ColexEnvelope
