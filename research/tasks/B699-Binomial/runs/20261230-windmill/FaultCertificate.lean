import CarrySpectrum

/-! Exact weak and strict robust normalized-matching tests for every family
above a size cutoff. The full family, which always gives equality, is included
only in the weak test even in strict mode. -/
set_option autoImplicit false
namespace Windmill.FaultCertificate
open Finset Windmill.ColexBlocks Windmill.ColexDigits Windmill.ColexUnrank
open Windmill.FaultThreshold Windmill.ColexEnvelope Windmill.Carry
open scoped FinsetFamily

def gap (strict : Bool) (A s : ℕ) := if strict=true ∧ s<A then 1 else 0
def matched (strict : Bool) (A L s z : ℕ) := L*s+gap strict A s≤A*z

private theorem scale_gap (strict : Bool) {A s x y : ℕ} (hA : 0<A) (hs : s≤A) :
    x+gap strict A s≤y ↔ A*x+(if strict then A-s else 0)≤A*y := by
  cases strict with
  | false => simpa [gap] using (show x≤y ↔ A*x≤A*y from ⟨Nat.mul_le_mul_left A, fun h => Nat.le_of_mul_le_mul_left h hA⟩)
  | true =>
    dsimp [gap]
    by_cases lt : s<A
    · simp only [lt,and_self,↓reduceIte]
      constructor
      · intro h
        have z := Nat.mul_le_mul_left A h
        rw [Nat.mul_add,Nat.mul_one] at z
        omega
      · intro h
        by_contra! bad
        have z := Nat.mul_le_mul_left A (by omega : y≤x)
        omega
    · have e : s=A := by omega
      subst s
      simpa using (show x≤y ↔ A*x≤A*y from ⟨Nat.mul_le_mul_left A, fun h => Nat.le_of_mul_le_mul_left h hA⟩)

def mass (A : ℕ) : ℚ := (A : ℚ)*A
def slope (strict : Bool) (A L : ℕ) : ℚ := (A : ℚ)*L-(if strict then 1 else 0)
def constTerm (strict : Bool) (A t : ℕ) : ℚ := -mass A*t-(if strict then A else 0)

private theorem as_linear (strict : Bool) {A L s w t : ℕ} (hA : 0<A) (hL : 0<L)
    (ss : 0<s) (hs : s≤A) :
    matched strict A L s (w-t) ↔ good (mass A) (slope strict A L) (constTerm strict A t) s w := by
  unfold matched
  rw [scale_gap strict hA hs]
  have pos : 0 < A*(L*s)+(if strict then A-s else 0) := by positivity
  have K : A*(L*s)+(if strict then A-s else 0)≤A*(A*(w-t)) ↔
      A*(L*s)+(if strict then A-s else 0)+(A*A)*t≤(A*A)*w := by
    rw [←Nat.mul_assoc A A,Nat.mul_sub];omega
  rw [K]
  cases strict with
  | false =>
    simp only [Bool.false_eq_true,↓reduceIte,Nat.add_zero,slope,mass,constTerm,good,sub_zero,Nat.cast_zero]
    constructor
    · intro h
      have hq : (A:ℚ)*(L*s)+(A*A)*t≤(A*A)*w := by exact_mod_cast h
      nlinarith only [hq]
    · intro h
      have hq : (A:ℚ)*(L*s)+(A*A)*t≤(A*A)*w := by nlinarith only [h]
      exact_mod_cast hq
  | true =>
    simp only [↓reduceIte,slope,mass,constTerm,good]
    constructor
    · intro h
      have hq : (A:ℚ)*(L*s)+(A-s)+(A*A)*t≤(A*A)*w := by
        rw [←Nat.cast_sub hs];exact_mod_cast h
      nlinarith only [hq]
    · intro h
      have hq : (A:ℚ)*(L*s)+(A-s)+(A*A)*t≤(A*A)*w := by linarith
      rw [←Nat.cast_sub hs] at hq;exact_mod_cast hq

/-- Universal normalized matching on all damaged rank-families of size ≥u. -/
def Robust (strict : Bool) (N r g u t : ℕ) : Prop :=
  ∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized r → u≤T.card →
   ∀ D ⊆ (univ : Finset (Fin N)).powersetCard (r-g), D.card=t →
    matched strict (N.choose r) (N.choose (r-g)-t) T.card ((∂^[g] T) \ D).card

theorem robustness_iff (strict : Bool) {N r g u t : ℕ} (hu : 0<u) (hs : u<N.choose r)
    (hg : g≤r) (ht : t<N.choose (r-g)) :
    Robust strict N r g u t ↔
      ∀ p ∈ cuts N g (unrank N r u),
        ok (mass (N.choose r)) (slope strict (N.choose r) (N.choose (r-g)-t))
          (constTerm strict (N.choose r) t) p := by
  let X := unrank N r u
  let A := N.choose r
  let B := N.choose (r-g)
  let L := B-t
  have hA : 0<A := hu.trans hs
  have hL : 0<L := by dsimp [L,B];omega
  have a : 0≤mass A := by unfold mass;positivity
  have b : 0≤slope strict A L := by
    have large : (1:ℚ)≤(A:ℚ)*L := by exact_mod_cast Nat.mul_pos hA hL
    cases strict <;> simp [slope] <;> linarith
  obtain ⟨xr,xc⟩ := unrank_exact hs
  change X.card=r at xr
  change code X 0=u at xc
  rw [← sparse_criterion X (xr ▸ hg) a b]
  simp only [xr,xc]
  constructor
  · intro H T tr sz
    have tt : T ⊆ (univ : Finset (Fin N)).powersetCard r :=
      fun z hz => mem_powersetCard.mpr ⟨subset_univ _,tr hz⟩
    have small : T.card≤A := by simpa [A] using card_le_card tt
    have wr : ∂^[g] T ⊆ (univ : Finset (Fin N)).powersetCard (r-g) :=
      fun z hz => mem_powersetCard.mpr ⟨subset_univ _,tr.shadow_iterate hz⟩
    obtain ⟨D,ds,dc,dw⟩ := (min_survival wr (by simpa [B] using ht.le)).1
    have H' := H T tr sz D ds dc
    rw [dw] at H'
    exact (as_linear strict hA hL (hu.trans_le sz) small).mp H'
  · intro H T tr sz D _ dc
    have tt : T ⊆ (univ : Finset (Fin N)).powersetCard r :=
      fun z hz => mem_powersetCard.mpr ⟨subset_univ _,tr hz⟩
    have small : T.card≤A := by simpa [A] using card_le_card tt
    have q := (as_linear strict hA hL (hu.trans_le sz) small).mpr (H T tr sz)
    have h := le_card_sdiff D (∂^[g] T)
    rw [dc] at h
    exact q.trans (Nat.mul_le_mul_left _ h)

theorem endpoints_used {N r g u : ℕ} (hs : u<N.choose r) :
    (cuts N g (unrank N r u)).length≤r-g+2 := by
  simpa only [(unrank_exact hs).1] using cuts_bound N g (unrank N r u)

#print axioms robustness_iff
#print axioms endpoints_used

/-- This checker does not enumerate sets or deletion patterns. -/
def check (strict : Bool) (N r g u t : ℕ) : Bool :=
  let A := N.choose r
  let L := N.choose (r-g)-t
  (cutFuel r N g (unrank N r u)).all fun p =>
    decide (L*p.1+gap strict A p.1 ≤ A*(p.2-t))

theorem check_iff (strict : Bool) {N r g u t : ℕ} (hu : 0<u) (hs : u<N.choose r)
    (hg : g≤r) (ht : t<N.choose (r-g)) :
    check strict N r g u t=true ↔ Robust strict N r g u t := by
  rw [robustness_iff strict hu hs hg ht]
  have d : (unrank N r u).card≤r := (unrank_exact hs).1.le
  have eq := (unrank_exact hs).1
  have size := (unrank_exact hs).2
  simp only [check,cutFuel_eq N g (unrank N r u) d,List.all_eq_true,decide_eq_true_eq]
  apply forall_congr' (fun p => forall_congr' (fun hp => ?_))
  obtain ⟨le,T,ts,tc,_⟩ := cuts_realized (unrank N r u) le_rfl (fun z _ => z.isLt) (by simpa only [eq] using hg) p hp
  rw [size] at le
  have rb : p.1≤N.choose r := by
    rw [←tc]
    simpa only [card_powersetCard,prefix_card le_rfl,eq] using card_le_card ts
  exact as_linear strict (hu.trans hs) (by omega) (hu.trans_le le) rb

-- A nontrivial universally quantified statement, specialized to small exact
-- instances, is certified by evaluating a short endpoint list in the kernel.
example : Robust true 7 5 1 2 6 :=
  (check_iff true (by decide) (by decide) (by decide) (by decide)).mp (by decide)
example : ¬Robust false 7 5 1 2 7 := by
  rw [←check_iff false (by decide) (by decide) (by decide) (by decide)];decide
example : Robust false 7 5 1 3 7 :=
  (check_iff false (by decide) (by decide) (by decide) (by decide)).mp (by decide)
example : ¬Robust true 7 5 1 3 7 := by
  rw [←check_iff true (by decide) (by decide) (by decide) (by decide)];decide
example : ¬Robust false 7 5 1 3 8 := by
  rw [←check_iff false (by decide) (by decide) (by decide) (by decide)];decide

#print axioms check_iff

end Windmill.FaultCertificate
