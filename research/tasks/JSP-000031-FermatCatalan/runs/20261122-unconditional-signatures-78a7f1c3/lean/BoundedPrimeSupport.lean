import SignatureReduction
import Mathlib.Tactic.FinCases

namespace JSP031.Unconditional

/-- The literature theorem remains an explicit interface until formalized locally. -/
def FixedSignatureFiniteness : Prop :=
  ∀ p q r : ℕ, Hyperbolic p q r →
    (powerValues (fun u v w => u = p ∧ v = q ∧ w = r)).Finite

theorem reexpress_power_values {E : ℕ → ℕ → ℕ → Prop} {t : ℕ × ℕ × ℕ}
    (f : Fin 6 → ℕ) (hf : f ∈ solutions E) {u v w : ℕ}
    (hu : 0 < u) (hv : 0 < v) (hw : 0 < w)
    (hup : u ∣ f 3) (hvq : v ∣ f 4) (hwr : w ∣ f 5)
    (ht : t = (f 0 ^ f 3, f 1 ^ f 4, f 2 ^ f 5)) :
    t ∈ powerValues (fun p q r => p = u ∧ q = v ∧ r = w) := by
  rcases hf with ⟨hpos, hcop, heq, _⟩
  let a := f 0 ^ (f 3 / u)
  let b := f 1 ^ (f 4 / v)
  let c := f 2 ^ (f 5 / w)
  have ha : a ^ u = f 0 ^ f 3 := by dsimp [a]; rw [← pow_mul, Nat.div_mul_cancel hup]
  have hb : b ^ v = f 1 ^ f 4 := by dsimp [b]; rw [← pow_mul, Nat.div_mul_cancel hvq]
  have hc : c ^ w = f 2 ^ f 5 := by dsimp [c]; rw [← pow_mul, Nat.div_mul_cancel hwr]
  have hab : a.Coprime b := ((hcop (by simp) (by simp) (by decide : (0 : Fin 6) ≠ 1)).pow_left _).pow_right _
  have hac : a.Coprime c := ((hcop (by simp) (by simp) (by decide : (0 : Fin 6) ≠ 2)).pow_left _).pow_right _
  have hbc : b.Coprime c := ((hcop (by simp) (by simp) (by decide : (1 : Fin 6) ≠ 2)).pow_left _).pow_right _
  let g : Fin 6 → ℕ := ![a,b,c,u,v,w]
  refine ⟨g, ⟨?_, ?_, ?_, ?_⟩, ?_⟩
  · intro i
    fin_cases i
    · exact pow_pos (hpos 0) _
    · exact pow_pos (hpos 1) _
    · exact pow_pos (hpos 2) _
    · exact hu
    · exact hv
    · exact hw
  · intro i hi j hj hij
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hi hj
    rcases hi with rfl | rfl | rfl <;> rcases hj with rfl | rfl | rfl <;>
      first | exact (hij rfl).elim | exact hab | exact hab.symm | exact hac |
        exact hac.symm | exact hbc | exact hbc.symm
  · change a ^ u + b ^ v = c ^ w
    rwa [ha,hb,hc]
  · exact ⟨rfl,rfl,rfl⟩
  · change (a ^ u, b ^ v, c ^ w) = t
    rw [ha,hb,hc,ht]

/-- An arbitrary smooth-exponent solution retains its power values in a bounded signature. -/
theorem smooth_mem_bounded_signature {P : ℕ} (hP : 1 ≤ P) {t : ℕ × ℕ × ℕ}
    (ht : t ∈ powerValues (fun p q r =>
      reciprocalSum p q r < 1 ∧ PrimeBound P p ∧ PrimeBound P q ∧ PrimeBound P r)) :
    ∃ sig : ℕ × ℕ × ℕ,
      sig ∈ Set.Icc (0,0,0) (6*P,6*P,6*P) ∧
      Hyperbolic sig.1 sig.2.1 sig.2.2 ∧
      t ∈ powerValues (fun p q r => p = sig.1 ∧ q = sig.2.1 ∧ r = sig.2.2) := by
  obtain ⟨f,hf,hval⟩ := ht
  obtain ⟨u,v,w,hup,hvq,hwr,hub,hvb,hwb,hh⟩ :=
    bounded_signature hP ⟨hf.1 3,hf.1 4,hf.1 5,hf.2.2.2.1⟩
      hf.2.2.2.2.1 hf.2.2.2.2.2.1 hf.2.2.2.2.2.2
  refine ⟨(u,v,w), ⟨⟨Nat.zero_le _,Nat.zero_le _,Nat.zero_le _⟩,hub,hvb,hwb⟩,hh,?_⟩
  exact reexpress_power_values f hf hh.1 hh.2.1 hh.2.2.1 hup hvq hwr hval.symm

/-- The published fixed-signature theorem suffices for every bounded prime-support family. -/
theorem finite_bounded_prime_support (fixed : FixedSignatureFiniteness) {P : ℕ} (hP : 1 ≤ P) :
    (powerValues (fun p q r =>
      reciprocalSum p q r < 1 ∧ PrimeBound P p ∧ PrimeBound P q ∧ PrimeBound P r)).Finite := by
  let S : Set (ℕ × ℕ × ℕ) :=
    {sig ∈ Set.Icc (0,0,0) (6*P,6*P,6*P) | Hyperbolic sig.1 sig.2.1 sig.2.2}
  have hS : S.Finite := (Set.finite_Icc _ _).subset (fun _ h => h.1)
  have hUnion := hS.biUnion (fun sig hs =>
    fixed sig.1 sig.2.1 sig.2.2 hs.2)
  apply hUnion.subset
  intro t ht
  obtain ⟨sig,hs,hh,hmem⟩ := smooth_mem_bounded_signature hP ht
  exact Set.mem_iUnion.mpr ⟨sig, Set.mem_iUnion.mpr ⟨⟨hs,hh⟩,hmem⟩⟩

/-- Infinitely many distinct values would have to escape every bounded prime-support class. -/
theorem infinite_values_escape (fixed : FixedSignatureFiniteness)
    (hinf : (powerValues (fun p q r => reciprocalSum p q r < 1)).Infinite)
    {P : ℕ} (hP : 1 ≤ P) :
    ((powerValues (fun p q r => reciprocalSum p q r < 1)) \
      (powerValues (fun p q r =>
        reciprocalSum p q r < 1 ∧ PrimeBound P p ∧ PrimeBound P q ∧ PrimeBound P r))).Infinite :=
  hinf.sdiff (finite_bounded_prime_support fixed hP)

end JSP031.Unconditional
