import OrderedBaseTransport
import ModeSelection

namespace WindmillMixedMode
open Finset
variable {q j s r : ℕ}

def lowC (j s : ℕ) : ℚ := ((j:ℚ)+1)/(((s:ℚ)+1)*((j:ℚ)-s+1))
def highC (j s : ℕ) : ℚ := ((j:ℚ)+1)/(((s:ℚ)+2)*((j:ℚ)-s))
def crossC (j s : ℕ) : ℚ := ((j:ℚ)+1)/(((s:ℚ)+2)*((j:ℚ)-s+1))
def mixedC (j s q r : ℕ) : ℚ :=
  max (crossC j s) (max (if 2≤q-r then lowC j s else 0) (if 2≤r then highC j s else 0))

theorem mixedC_nonneg (h : s<j) : 0≤mixedC j s q r := by
  have hc : 0≤crossC j s := by
    unfold crossC
    have hj : (s:ℚ)<j := by exact_mod_cast h
    apply div_nonneg (by positivity) (mul_nonneg (by positivity) (by linarith))
  exact hc.trans (le_max_left _ _)

theorem pair_bound (H : Finset (Fin q)) (hcard : H.card=r) :
    WindmillOrderedBase.coefficient_bound j (WindmillModeSelection.base H s) (mixedC j s q r) := by
  classical
  intro a b hab hba
  by_cases ha : a∈H
  · by_cases hb : b∈H
    · have hc : 2≤r := by
        have hh := Finset.one_lt_card.mpr ⟨a,ha,b,hb,hab⟩
        omega
      have hm : highC j s≤mixedC j s q r := by
        unfold mixedC
        have h1 : highC j s≤max (if 2≤q-r then lowC j s else 0) (if 2≤r then highC j s else 0) := by
          simpa only [if_pos hc] using (le_max_right (if 2≤q-r then lowC j s else 0) (highC j s))
        exact h1.trans (le_max_right _ _)
      simp only [WindmillModeSelection.base,if_pos ha,if_pos hb,Nat.cast_add,Nat.cast_one]
      unfold highC at hm
      convert hm using 1
      congr 1
      ring
    · have hm : crossC j s≤mixedC j s q r := le_max_left _ _
      simp only [WindmillModeSelection.base,if_pos ha,if_neg hb,Nat.cast_add,Nat.cast_one]
      unfold crossC at hm
      convert hm using 1
      congr 1
      ring
  · by_cases hb : b∈H
    · simp [WindmillModeSelection.base,ha,hb] at hba
    · have hc : 2≤q-r := by
        have haa : a∈Hᶜ := by simpa using ha
        have hbb : b∈Hᶜ := by simpa using hb
        have hh := Finset.one_lt_card.mpr ⟨a,haa,b,hbb,hab⟩
        rw [Finset.card_compl,Fintype.card_fin,hcard] at hh
        omega
      have hm : lowC j s≤mixedC j s q r := by
        unfold mixedC
        have h1 : lowC j s≤max (if 2≤q-r then lowC j s else 0) (if 2≤r then highC j s else 0) := by
          simpa only [if_pos hc] using (le_max_left (lowC j s) (if 2≤r then highC j s else 0))
        exact h1.trans (le_max_right _ _)
      simpa [WindmillModeSelection.base,ha,hb,lowC] using hm

/-- The whole mixed-mode estimate at the selected base, with the optimal available-pair coefficient. -/
theorem mixed_mode_at_aligned_base (x : Fin q→ℤ) (hr : r≤q)
    (hs : 0<s) (hsj : s+1<j)
    (hx : ∀ c,0≤x c ∧ x c≤j)
    (hsum : (∑ c,x c)=(q:ℤ)*s+(r:ℤ)) :
    ∃ H : Finset (Fin q),H.card=r ∧
      0≤WindmillOrderedBase.energy (WindmillModeSelection.base H s)
        (fun c => x c-(WindmillModeSelection.base H s c:ℤ)) ∧
      1-mixedC j s q r*WindmillOrderedBase.energy (WindmillModeSelection.base H s)
          (fun c => x c-(WindmillModeSelection.base H s c:ℤ))≤
        WindmillOrderedBase.weight j (WindmillModeSelection.base H s)
          (fun c => x c-(WindmillModeSelection.base H s c:ℤ)) := by
  classical
  obtain ⟨H,hcard,hzero,hal⟩ := WindmillModeSelection.exists_aligned_mode x s hr hsum
  have hm (c : Fin q) : 0<WindmillModeSelection.base H s c ∧ WindmillModeSelection.base H s c<j := by
    by_cases hc : c∈H <;> simp [WindmillModeSelection.base,hc] <;> omega
  have hlegal : WindmillOrderedBase.legal j (WindmillModeSelection.base H s)
      (fun c => x c-(WindmillModeSelection.base H s c:ℤ)) := by
    intro c
    dsimp only
    have hh := hx c
    omega
  exact ⟨H,hcard,WindmillOrderedBase.ordered_base_bound _ _ hm
    (mixedC_nonneg (by omega)) (pair_bound H hcard) _ hzero hlegal hal⟩

theorem shifted_energy (H : Finset (Fin q)) (x : Fin q→ℤ) :
    WindmillOrderedBase.energy (WindmillModeSelection.base H s)
      (fun c => x c-(WindmillModeSelection.base H s c:ℤ))=
      ((∑ c,(x c:ℚ)^2)-(q:ℚ)*s^2-(H.card:ℚ)*(2*s+1))/2 := by
  have hs : (∑ c,(WindmillModeSelection.base H s c:ℚ)^2)=
      (q:ℚ)*s^2+(H.card:ℚ)*(2*s+1) := by
    exact_mod_cast WindmillModeSelection.base_square_sum H s
  unfold WindmillOrderedBase.energy
  simp only [Int.cast_sub,Int.cast_natCast,add_sub_cancel]
  rw [sum_sub_distrib,hs]
  ring

theorem shifted_weight (H : Finset (Fin q)) (x : Fin q→ℤ) :
    WindmillOrderedBase.weight j (WindmillModeSelection.base H s)
      (fun c => x c-(WindmillModeSelection.base H s c:ℤ))=
      (∏ c,(j.choose (x c).toNat:ℚ))/
        ((j.choose s:ℚ)^(q-H.card)*(j.choose (s+1):ℚ)^H.card) := by
  have hc (c : Fin q) : WindmillOrderedBase.cell j (WindmillModeSelection.base H s) c
      (x c-(WindmillModeSelection.base H s c:ℤ))=(j.choose (x c).toNat:ℚ) := by
    simp [WindmillOrderedBase.cell]
  unfold WindmillOrderedBase.weight
  simp_rw [hc]
  rw [WindmillModeSelection.base_binomial_product]

/-- Literal arbitrary-dimensional mixed-mode inequality, with no selected base in its statement. -/
theorem mixed_mode_bound (x : Fin q→ℤ) (hr : r≤q)
    (hs : 0<s) (hsj : s+1<j)
    (hx : ∀ c,0≤x c ∧ x c≤j)
    (hsum : (∑ c,x c)=(q:ℤ)*s+(r:ℤ)) :
    0≤((∑ c,(x c:ℚ)^2)-(q:ℚ)*s^2-(r:ℚ)*(2*s+1))/2 ∧
    1-mixedC j s q r*((∑ c,(x c:ℚ)^2)-(q:ℚ)*s^2-(r:ℚ)*(2*s+1))/2≤
      (∏ c,(j.choose (x c).toNat:ℚ))/
        ((j.choose s:ℚ)^(q-r)*(j.choose (s+1):ℚ)^r) := by
  obtain ⟨H,hcard,hE,hW⟩ := mixed_mode_at_aligned_base x hr hs hsj hx hsum
  rw [shifted_energy,hcard] at hE
  rw [shifted_energy,shifted_weight,hcard] at hW
  refine ⟨hE,?_⟩
  convert hW using 1
  ring

#print axioms mixedC_nonneg
#print axioms pair_bound
#print axioms mixed_mode_at_aligned_base
#print axioms shifted_energy
#print axioms shifted_weight
#print axioms mixed_mode_bound
end WindmillMixedMode
