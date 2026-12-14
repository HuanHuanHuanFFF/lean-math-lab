import BoundedPrimeSupport
import MinimalSignatures

namespace JSP031.Unconditional

/-- Restricting to the canonical exponent list preserves the entire set of power values. -/
theorem prime_or_small_reduction :
    powerValues (fun p q r => reciprocalSum p q r < 1) =
      powerValues (fun p q r => reciprocalSum p q r < 1 ∧
        AllowedExponent p ∧ AllowedExponent q ∧ AllowedExponent r) := by
  apply Set.Subset.antisymm
  · intro t ht
    obtain ⟨f,hf,hval⟩ := ht
    obtain ⟨u,v,w,hup,hvq,hwr,hh,hu,hv,hw⟩ :=
      prime_or_small_signature ⟨hf.1 3,hf.1 4,hf.1 5,hf.2.2.2⟩
    have ht' := reexpress_power_values f hf hh.1 hh.2.1 hh.2.2.1 hup hvq hwr hval.symm
    obtain ⟨g,hg,hgval⟩ := ht'
    refine ⟨g, ⟨hg.1,hg.2.1,hg.2.2.1,?_⟩,hgval⟩
    obtain ⟨h3,h4,h5⟩ := hg.2.2.2
    rw [h3,h4,h5]
    exact ⟨hh.2.2.2,hu,hv,hw⟩
  · rintro t ⟨f,hf,hval⟩
    exact ⟨f, ⟨hf.1,hf.2.1,hf.2.2.1,hf.2.2.2.1⟩,hval⟩

/-- The reduced target is equivalent, and is still unproved for unbounded prime signatures. -/
theorem finite_iff_reduced_target :
    (powerValues (fun p q r => reciprocalSum p q r < 1)).Finite ↔
      (powerValues (fun p q r => reciprocalSum p q r < 1 ∧
        AllowedExponent p ∧ AllowedExponent q ∧ AllowedExponent r)).Finite := by
  rw [prime_or_small_reduction]

theorem original_target_reduction :
    fermatCatalanSet =
      powerValues (fun p q r => reciprocalSum p q r < 1 ∧
        AllowedExponent p ∧ AllowedExponent q ∧ AllowedExponent r) := by
  have indices : Finset.Icc (3 : Fin 6) 5 = {3,4,5} := by decide
  have hsource : fermatCatalanSet =
      powerValues (fun p q r => reciprocalSum p q r < 1) := by
    simp [fermatCatalanSet,powerValues,solutions,indices,reciprocalSum,add_assoc]
  exact hsource.trans prime_or_small_reduction

/-- After minimal descent, bounded prime support in fact gives the bound max(P,25). -/
theorem allowed_prime_bound {P n : ℕ} (h : AllowedExponent n) (hs : PrimeBound P n) :
    n ≤ max P 25 := by
  rcases h with hprime | hsmall
  · exact (hs n hprime (dvd_refl n)).trans (le_max_left _ _)
  have hn : n ≤ 25 := by
    simp only [Finset.mem_insert, Finset.mem_singleton] at hsmall
    rcases hsmall with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> omega
  exact hn.trans (le_max_right _ _)

end JSP031.Unconditional
