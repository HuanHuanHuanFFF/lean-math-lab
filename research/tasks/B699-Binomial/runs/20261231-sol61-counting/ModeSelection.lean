import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Max
import ZeroSumTransport

namespace WindmillModeSelection
open Finset
variable {q r s : ℕ}

/-- A fixed-cardinality set of largest coordinates, with ties handled without an order choice. -/
theorem top_cardinality (x : Fin q→ℤ) (hr : r≤q) :
    ∃ H : Finset (Fin q), H.card=r ∧ ∀ a∉H,∀ b∈H,x a≤x b := by
  classical
  let C := (univ:Finset (Fin q)).powersetCard r
  have hC : C.Nonempty := powersetCard_nonempty.mpr (by simpa using hr)
  obtain ⟨H,hH,hmax⟩ := exists_max_image C (fun H => ∑ c ∈ H,x c) hC
  have hcard : H.card=r := (mem_powersetCard.mp hH).2
  refine ⟨H,hcard,?_⟩
  intro a ha b hb
  have hna : a∉H.erase b := by intro hh; exact ha (mem_of_mem_erase hh)
  have hpos : 0<H.card := card_pos.mpr ⟨b,hb⟩
  have hnewcard : (insert a (H.erase b)).card=r := by
    simp only [card_insert_of_notMem hna,card_erase_of_mem hb]
    omega
  have hnew : insert a (H.erase b)∈C := mem_powersetCard.mpr ⟨subset_univ _,hnewcard⟩
  have hm := hmax (insert a (H.erase b)) hnew
  rw [sum_insert hna] at hm
  have hs := sum_erase_add H x hb
  linarith

def base (H : Finset (Fin q)) (s : ℕ) (c : Fin q) : ℕ := if c∈H then s+1 else s

theorem base_sum (H : Finset (Fin q)) (s : ℕ) :
    (∑ c,(base H s c:ℤ))=(q:ℤ)*s+(H.card:ℤ) := by
  classical
  have hp (c : Fin q) : (base H s c:ℤ)=(s:ℤ)+(if c∈H then 1 else 0) := by
    by_cases h : c∈H <;> simp [base,h]
  simp_rw [hp]
  rw [sum_add_distrib]
  simp [Finset.sum_ite_mem]

theorem base_square_sum (H : Finset (Fin q)) (s : ℕ) :
    (∑ c,(base H s c:ℤ)^2)=(q:ℤ)*s^2+(H.card:ℤ)*(2*s+1) := by
  classical
  have hp (c : Fin q) : (base H s c:ℤ)^2=(s:ℤ)^2+(if c∈H then 2*(s:ℤ)+1 else 0) := by
    by_cases h : c∈H
    · simp [base,h]; ring
    · simp [base,h]
  simp_rw [hp]
  rw [sum_add_distrib]
  simp [Finset.sum_ite_mem]

theorem aligned_base (x : Fin q→ℤ) (H : Finset (Fin q)) (s : ℕ)
    (hH : ∀ a∉H,∀ b∈H,x a≤x b) :
    ∀ a b, 0<x a-(base H s a:ℤ) → x b-(base H s b:ℤ)<0 → base H s b≤base H s a := by
  classical
  intro a b ha hb
  by_cases hA : a∈H
  · by_cases hB : b∈H <;> simp [base,hA,hB]
  · by_cases hB : b∈H
    · have hle := hH a hA b hB
      simp only [base,if_neg hA,if_pos hB,Nat.cast_add,Nat.cast_one] at ha hb
      omega
    · simp [base,hA,hB]

/-- The exact zero-sum condition is retained under the aligned mixed-mode shift. -/
theorem shifted_zero_sum (x : Fin q→ℤ) (H : Finset (Fin q)) (s : ℕ)
    (hx : (∑ c,x c)=(q:ℤ)*s+(H.card:ℤ)) :
    (∑ c,(x c-(base H s c:ℤ)))=0 := by
  rw [sum_sub_distrib,base_sum,hx]
  ring

/-- Existence of an aligned balanced mode does not require a heuristic sorting assumption. -/
theorem exists_aligned_mode (x : Fin q→ℤ) (s : ℕ) (hr : r≤q)
    (hx : (∑ c,x c)=(q:ℤ)*s+(r:ℤ)) :
    ∃ H : Finset (Fin q), H.card=r ∧
      (∑ c,(x c-(base H s c:ℤ)))=0 ∧
      (∀ a b,0<x a-(base H s a:ℤ) → x b-(base H s b:ℤ)<0 → base H s b≤base H s a) := by
  obtain ⟨H,hcard,hH⟩ := top_cardinality x hr
  exact ⟨H,hcard,shifted_zero_sum x H s (by simpa [hcard] using hx),aligned_base x H s hH⟩

/-- The binomial normalizer depends only on the number of high positions, not their labels. -/
theorem base_binomial_product (H : Finset (Fin q)) (j s : ℕ) :
    (∏ c,(j.choose (base H s c):ℚ))=
      (j.choose s:ℚ)^(q-H.card)*(j.choose (s+1):ℚ)^H.card := by
  classical
  have hp (c : Fin q) : (j.choose (base H s c):ℚ)=
      H.piecewise (fun _ => (j.choose (s+1):ℚ)) (fun _ => (j.choose s:ℚ)) c := by
    by_cases h : c∈H <;> simp [base,Finset.piecewise,h]
  simp_rw [hp]
  rw [Finset.prod_piecewise,univ_inter,prod_const,prod_const,card_sdiff_of_subset (subset_univ H),card_univ,Fintype.card_fin]
  ring

#print axioms top_cardinality
#print axioms base_sum
#print axioms base_square_sum
#print axioms aligned_base
#print axioms shifted_zero_sum
#print axioms exists_aligned_mode
#print axioms base_binomial_product
end WindmillModeSelection
