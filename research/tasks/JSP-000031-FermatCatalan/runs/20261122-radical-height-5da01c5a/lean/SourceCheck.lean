/-
Copyright 2025 The Formal Conjectures Authors.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-/
import Consumers
import Mathlib.Tactic.FinCases

/- The three definitions below are from formal-conjectures at
6fbb54f24ccc2e64dcfaffc28c58950e377110d2, lines 37–49. -/
open scoped Function
namespace FermatCatalanConjecture

def FermatCatalanSet' : Set (Fin 6 → ℕ) :=
    { f : Fin 6 → ℕ |
        (∀ i, 0 < f i) ∧
        (({0, 1, 2} : Set <| Fin 6).Pairwise (Nat.Coprime on f)) ∧
        (f 0) ^ (f 3) + (f 1) ^ (f 4) = (f 2) ^ (f 5) ∧
        ∑ i ∈ Finset.Icc 3 5, (1 / f i : ℝ) < 1 }

def FermatCatalanSet : Set (ℕ × ℕ × ℕ) :=
    (fun f => ((f 0) ^ (f 3), (f 1) ^ (f 4), (f 2) ^ (f 5))) '' FermatCatalanSet'

/-- The proposition that the Fermat-Catalan Conjecture is true. -/
def fermatCatalanConjecture : Prop :=
  FermatCatalanSet.Finite

end FermatCatalanConjecture

namespace JSP031

example : fermatCatalanSet = FermatCatalanConjecture.FermatCatalanSet := rfl

/-- The consumer has the proposition from the pinned source as its conclusion. -/
theorem source_consumer {K κ : ℝ} (hK : 0 < K) (hκ : 0 < κ) (bound : RadicalBound K κ)
    (hk : κ < 42 / 41) : FermatCatalanConjecture.fermatCatalanConjecture :=
  fermat_catalan_of_radical_bound hK hκ bound hk

/-- Instantiate the quantifiers stated in Soulé's Theorem B at ε = 1/6. -/
theorem soule_family_consumer
    (weakBound : ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, 0 < K ∧ RadicalBound K (24 + ε)) :
    (powerValues (fun p q r => 73 ≤ p ∧ 73 ≤ q ∧ 73 ≤ r)).Finite := by
  obtain ⟨K, hK, hbound⟩ := weakBound (1/6) (by norm_num)
  exact finite_large_exponents hK hbound

example : reciprocalSum 2 3 7 = 41 / 42 := by norm_num [reciprocalSum]

-- The same triple has witnesses with arbitrarily large first exponent.
example (p : ℕ) (hp : 7 ≤ p) : (1, 8, 9) ∈ fermatCatalanSet := by
  let f : Fin 6 → ℕ := ![1, 2, 3, p, 3, 2]
  refine ⟨f, ⟨?_, ?_, ?_, ?_⟩, ?_⟩
  · intro i
    fin_cases i <;> simp [f]
    omega
  · intro i hi j hj hij
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hi hj
    rcases hi with rfl | rfl | rfl <;> rcases hj with rfl | rfl | rfl <;>
      first | exact (hij rfl).elim | exact Nat.coprime_one_left _
            | exact Nat.coprime_one_right _ | exact (by decide : Nat.Coprime 2 3)
            | exact (by decide : Nat.Coprime 3 2)
  · simp [f]
  · rw [show Finset.Icc (3 : Fin 6) 5 = {3, 4, 5} by decide]
    have hdiv : 1 / (p : ℝ) ≤ 1 / 7 :=
      one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hp)
    rw [Finset.sum_insert (by decide), Finset.sum_insert (by decide), Finset.sum_singleton]
    change 1 / (p : ℝ) + (1 / 3 + 1 / 2) < 1
    linarith
  · change (1 ^ p, 2 ^ 3, 3 ^ 2) = (1, 8, 9)
    simp

end JSP031
