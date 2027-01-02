import PascalRareFiber
import Mathlib.Tactic.Ring
set_option autoImplicit false

namespace Windmill.PascalRankGap
open Windmill.PascalRareFiber
variable {m : ℕ} [NeZero m]
abbrev Cyc (m : ℕ) := ZMod m

/-- Starting points whose first two consecutive translates stay in the mask. -/
def erode (u : (ZMod m)ˣ) (A : Finset (ZMod m)) :=
  A.filter (fun x => x + (u : ZMod m) ∈ A)

theorem erode_lt (u : (ZMod m)ˣ) (A : Finset (ZMod m))
    (h : A ≠ Finset.univ) (hn : A.Nonempty) : (erode u A).card < A.card := by
  apply Finset.card_lt_card
  apply Finset.ssubset_iff_subset_ne.mpr
  refine ⟨Finset.filter_subset _ _, ?_⟩
  intro he
  apply h
  apply all_of_closed u A hn
  intro x hx
  have hh : x ∈ erode u A := he.symm ▸ hx
  exact (Finset.mem_filter.mp hh).2

def erosion (u : (ZMod m)ˣ) : ℕ → Finset (ZMod m) → Finset (ZMod m)
  | 0, A => A
  | d+1, A => erode u (erosion u d A)

omit [NeZero m] in
theorem erosion_mem (u : (ZMod m)ˣ) (A : Finset (ZMod m)) (d : ℕ) (x : ZMod m) :
    x ∈ erosion u d A ↔ ∀ j ≤ d, x+(j : ZMod m)*(u : ZMod m) ∈ A := by
  induction d generalizing x with
  | zero => simp [erosion]
  | succ d ih =>
    simp only [erosion,erode,Finset.mem_filter,ih]
    constructor
    · rintro ⟨h₀,h₁⟩ (_|j) hj
      · simpa using h₀ 0 (by omega)
      · convert h₁ j (by omega) using 1; push_cast; ring
    · intro h
      refine ⟨fun j hj => h j (by omega),?_⟩
      intro j hj
      convert h (j+1) (by omega) using 1; push_cast; ring

omit [NeZero m] in
theorem erosion_sub (u : (ZMod m)ˣ) (A : Finset (ZMod m)) (d : ℕ) :
    erosion u d A ⊆ A := by
  intro x hx
  simpa using (erosion_mem u A d x).1 hx 0 (Nat.zero_le _)

theorem erosion_card (u : (ZMod m)ˣ) (A : Finset (ZMod m)) (h : A ≠ Finset.univ)
    (d : ℕ) : (erosion u d A).card ≤ A.card-d := by
  induction d with
  | zero => simp [erosion]
  | succ d ih =>
    have pr : erosion u d A ≠ Finset.univ := by
      intro he
      apply h
      apply Finset.eq_univ_of_forall
      intro x
      exact erosion_sub u A d (he ▸ Finset.mem_univ x)
    by_cases hn : (erosion u d A).Nonempty
    · have lt := erode_lt u _ pr hn
      simp only [erosion]
      omega
    · have he := Finset.not_nonempty_iff_eq_empty.mp hn
      simp [erosion,he,erode]

theorem progression_bound (u : (ZMod m)ˣ) (A : Finset (ZMod m)) (h : A ≠ Finset.univ)
    (x : ZMod m) (N : ℕ)
    (inside : ∀ j < N, x+(j:ZMod m)*(u:ZMod m) ∈ A) : N ≤ A.card := by
  cases N with
  | zero => omega
  | succ d =>
    have hx : x ∈ erosion u d A := (erosion_mem ..).2 (fun j hj => inside j (by omega))
    have pos := Finset.card_pos.mpr ⟨x,hx⟩
    have small := erosion_card u A h d
    omega

/-- Coordinate pairs are (width minus one, cyclic step); low coordinate first. -/
abbrev Box (m : ℕ) := List (ℕ × (ZMod m)ˣ)
def volume : Box m → ℕ
  | [] => 1
  | (d,_)::B => (d+1)*volume B
def value : Box m → ℕ → ZMod m
  | [], _ => 0
  | (d,u)::B, k => value B (k/(d+1)) + ((k%(d+1) : ℕ):ZMod m)*(u:ZMod m)

theorem width_exp (d : ℕ) : d+1 ≤ 2^d := by
  induction d with
  | zero => decide
  | succ d ih => rw [pow_succ]; omega

/-- Sharp bound after multiplying a surviving run of upper digits by one radix. -/
theorem step_bound {a d e q N : ℕ} (hd : d ≤ a) (he : e ≤ a-d)
    (hq : q+2 ≤ 2^(e+1)) (hN : N ≤ (d+1)*q+2*d) : N+2 ≤ 2^(a+1) := by
  calc
    N+2 ≤ (d+1)*(q+2) := by nlinarith
    _ ≤ 2^d*2^(e+1) := Nat.mul_le_mul (width_exp d) hq
    _ = 2^(d+(e+1)) := (pow_add ..).symm
    _ ≤ _ := Nat.pow_le_pow_right (by decide) (by omega)

omit [NeZero m] in
theorem value_at (B : Box m) (d : ℕ) (u : (ZMod m)ˣ) (j t : ℕ) (ht : t < d+1) :
    value ((d,u)::B) ((d+1)*j+t) = value B j + (t:ZMod m)*(u:ZMod m) := by
  simp [value,Nat.mul_add_div (by omega : d+1>0),Nat.mod_eq_of_lt ht,Nat.div_eq_of_lt ht]

theorem small_count {N a : ℕ} (h : N ≤ 2*a) : N+2 ≤ 2^(a+1) := by
  have ha := width_exp a
  rw [pow_succ]
  omega

/-- Any interval of sorted digit-box ranks inside a proper cyclic mask A has
at most 2^(|A|+1)-2 points, regardless of positions, radices or row. -/
theorem rank_gap (B : Box m) (A : Finset (ZMod m)) (hA : A ≠ Finset.univ)
    (s N : ℕ) (fits : s+N ≤ volume B)
    (hit : ∀ k, s ≤ k → k < s+N → value B k ∈ A) : N+2 ≤ 2^(A.card+1) := by
  induction B generalizing s N A with
  | nil =>
    change s+N ≤ 1 at fits
    by_cases h : N = 0
    · apply small_count; omega
    · have hn := Finset.card_pos.mpr ⟨_,hit s (by omega) (by omega)⟩
      apply small_count; omega
  | cons card B ih =>
    obtain ⟨d,u⟩ := card
    let w := d+1
    let v := s/w
    let t := s%w
    have wp : 0 < w := Nat.succ_pos _
    have ht : t<w := Nat.mod_lt _ wp
    have hs : w*v+t=s := Nat.div_add_mod s w
    let l := if t=0 then 0 else w-t
    let b := if t=0 then v else v+1
    have hl : l < w := by dsimp [l]; split <;> omega
    have htl : t+l ≤ w := by dsimp [l]; split <;> omega
    have hal : s+l=w*b := by
      dsimp [l,b]
      split
      · omega
      · rw [Nat.mul_succ]; omega
    have left (o : ℕ) (ho : o≤l) (hoN : o≤N) : o ≤ A.card := by
      apply progression_bound u A hA (value B v+(t:ZMod m)*(u:ZMod m))
      intro j hj
      have mem := hit (w*v+(t+j)) (by omega) (by omega)
      have hjw : t+j<d+1 := by change t+j<w; omega
      rw [value_at B d u v (t+j) hjw] at mem
      convert mem using 1; push_cast; ring
    by_cases tiny : N ≤ l
    · have nn := left N tiny (by omega)
      apply small_count; omega
    · have smallL := left l (by omega) (by omega)
      let q := (N-l)/w
      let r := (N-l)%w
      have hr : r<w := Nat.mod_lt _ wp
      have hn : w*q+r=N-l := Nat.div_add_mod (N-l) w
      have hh : w*(b+q)=s+l+w*q := by rw [Nat.mul_add,←hal]
      have smallR : r≤A.card := by
        apply progression_bound u A hA (value B (b+q))
        intro j hj
        have mem := hit (w*(b+q)+j) (by omega) (by omega)
        rw [value_at B d u (b+q) j (by change j<w; omega)] at mem
        exact mem
      by_cases qz : q=0
      · rw [qz,Nat.mul_zero] at hn
        apply small_count; omega
      · have mf : ∀ k, b≤k → k<b+q → value B k ∈ erosion u d A := by
          intro k hk hk'
          apply (erosion_mem ..).2
          intro j hj
          have hdw : j<w := by change j<d+1;omega
          have low := Nat.mul_le_mul_left w hk
          have high := Nat.mul_le_mul_left w (show k+1≤b+q by omega)
          rw [Nat.mul_succ] at high
          have mem := hit (w*k+j) (by omega) (by omega)
          rw [value_at B d u k j (by omega)] at mem
          exact mem
        have hp := Finset.card_pos.mpr ⟨_,mf b le_rfl (Nat.lt_add_of_pos_right (Nat.pos_of_ne_zero qz))⟩
        have he := erosion_card u A hA d
        have hhA : erosion u d A ≠ Finset.univ := by
          intro eq
          apply hA
          apply Finset.eq_univ_of_forall
          intro z
          exact erosion_sub u A d (eq ▸ Finset.mem_univ z)
        have fit' : b+q ≤ volume B := by
          apply Nat.le_of_mul_le_mul_left (c:=w) _ wp
          change s+N ≤ w*volume B at fits
          omega
        have hi := ih (erosion u d A) hhA b q fit' mf
        apply step_bound (d:=d) (e:=(erosion u d A).card) (q:=q) (by omega) he hi
        change N ≤ w*q+2*d
        dsimp [w] at hl hr
        omega

#print axioms erosion_card
#print axioms progression_bound
#print axioms rank_gap

end Windmill.PascalRankGap