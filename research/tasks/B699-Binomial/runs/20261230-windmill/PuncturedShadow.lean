import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Union
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A graph-theoretic equivalence behind the Boolean affine shadow bound.
No assumption about the published punctured Boolean product theorem is implicit. -/
set_option autoImplicit false

namespace Windmill.ShadowFaults
open Finset
variable {α β : Type*} [DecidableEq α] [DecidableEq β]

/-- Includes only the given left vertices. The neighbor sets in applications lie in a common R. -/
def shadow (nb : α → Finset β) (S : Finset α) : Finset β := S.biUnion nb

def icard {γ : Type*} (S : Finset γ) : ℤ := S.card

private theorem icard_insert {S : Finset α} {x : α} (hx : x ∉ S) :
    icard (insert x S) = icard S + 1 := by
  simp [icard,card_insert_of_notMem hx]

private theorem icard_sdiff {U V : Finset β} (h : V ⊆ U) :
    icard (U \ V) = icard U - icard V := by
  simp [icard,card_sdiff_of_subset h, Nat.cast_sub (card_le_card h)]

private theorem shadow_insert (nb : α → Finset β) (S : Finset α) (x : α) :
    shadow nb (insert x S) = nb x ∪ shadow nb S := by
  simp [shadow]

omit [DecidableEq α] in
private theorem shadow_covers (nb : α → Finset β) {S : Finset α} {x : α} (hx : x ∈ S) :
    nb x ⊆ shadow nb S := by
  intro y hy
  exact mem_biUnion.mpr ⟨x, hx, hy⟩

private theorem shadow_puncture (nb : α → Finset β) {S : Finset α} {x : α} (hx : x ∈ S) :
    shadow nb (S.erase x) \ nb x = shadow nb S \ nb x := by
  have he := insert_erase hx
  have hh : shadow nb S = nb x ∪ shadow nb (S.erase x) := by
    calc shadow nb S = shadow nb (insert x (S.erase x)) := congrArg _ he.symm
         _ = _ := shadow_insert nb _ _
  rw [hh]
  ext y
  simp [or_and_right]

/-- Normalized matching on all single-left-vertex punctures. Right size b and
constant original left degree d are explicit parameters. All comparisons are cross-multiplied. -/
def Punctured (L : Finset α) (nb : α → Finset β) (b d : ℤ) : Prop :=
  ∀ x ∈ L, ∀ S ⊆ L.erase x,
    (b-d)*icard S ≤ (icard L-1)*icard (shadow nb S \ nb x)

/-- Sharp affine shadow chord on nonempty families. -/
def Chord (L : Finset α) (nb : α → Finset β) (b d : ℤ) : Prop :=
  ∀ S ⊆ L, S.Nonempty →
    (b-d)*icard S + icard L*d-b ≤ (icard L-1)*icard (shadow nb S)

theorem punctured_iff_chord (L : Finset α) (nb : α → Finset β) (b d : ℤ)
    (hdeg : ∀ x ∈ L, icard (nb x)=d) :
    Punctured L nb b d ↔ Chord L nb b d := by
  constructor
  · intro hp S hs hn
    obtain ⟨x,hx⟩ := hn
    have hxL := hs hx
    have he : S.erase x ⊆ L.erase x := erase_subset_erase x hs
    have hc := hp x hxL (S.erase x) he
    rw [shadow_puncture nb hx, icard_sdiff (shadow_covers nb hx), hdeg x hxL] at hc
    have hcard : icard S = icard (S.erase x)+1 := by
      rw [← icard_insert (notMem_erase x S),insert_erase hx]
    rw [hcard] at *
    nlinarith only [hc]
  · intro hc x hx S hs
    have hxS : x ∉ S := fun hm => notMem_erase x L (hs hm)
    have hsub : insert x S ⊆ L := insert_subset hx (hs.trans (erase_subset _ _))
    have hh := hc (insert x S) hsub (insert_nonempty _ _)
    have hcover : nb x ⊆ shadow nb (insert x S) := shadow_covers nb (mem_insert_self x S)
    have heq : shadow nb S \ nb x = shadow nb (insert x S) \ nb x := by
      simpa [erase_insert hxS] using shadow_puncture nb (mem_insert_self x S)
    rw [heq, icard_sdiff hcover, hdeg x hx]
    rw [icard_insert hxS] at hh
    nlinarith only [hh]

/-- Deleting any t right elements removes at most t elements from a shadow, regardless of overlap. -/
theorem sdiff_lower (G T : Finset β) : icard G-icard T ≤ icard (G \ T) := by
  have h := card_le_card (show G ∩ T ⊆ T from inter_subset_right)
  have hsplit := card_sdiff_add_card_inter G T
  unfold icard
  omega

/-- Integer form of the lower bound on the surplus after deletion.
The normalization denominator (a-1) remains explicit; the result applies to every individual family. -/
theorem surplus (a b d s w w' t : ℤ) (ha : 1<a)
    (hc : (b-d)*s+a*d-b≤(a-1)*w) (hdel : w-t≤w') :
    (a-s)*(a*d-b-(a-1)*t) ≤ (a-1)*(a*w'-s*(b-t)) := by
  have h1 := mul_le_mul_of_nonneg_left hc (show 0≤a by omega)
  have h2 := mul_le_mul_of_nonneg_left hdel (show 0≤a*(a-1) by positivity)
  nlinarith only [h1,h2]


omit [DecidableEq α] in
/-- Strict normalized matching after all fault sets below the sharp rational threshold. -/
theorem strict_after_faults (L : Finset α) (nb : α → Finset β) (b d : ℤ)
    (ha : 1<icard L) (hc : Chord L nb b d) (S : Finset α) (hs : S ⊆ L)
    (hS : S.Nonempty) (hproper : icard S<icard L) (T : Finset β)
    (ht : (icard L-1)*icard T < icard L*d-b) :
    icard S*(b-icard T) < icard L*icard (shadow nb S \ T) := by
  have h := surplus (icard L) b d (icard S) (icard (shadow nb S))
      (icard (shadow nb S \ T)) (icard T) ha (hc S hs hS) (sdiff_lower _ _)
  have hp : 0 < (icard L-icard S)*(icard L*d-b-(icard L-1)*icard T) :=
    mul_pos (by omega) (by omega)
  have hg := lt_of_lt_of_le hp h
  by_contra! hn
  have hnonpos := mul_nonpos_of_nonneg_of_nonpos
    (show 0≤icard L-1 by omega)
    (show icard L*icard (shadow nb S \ T)-icard S*(b-icard T)≤0 by omega)
  omega

/-- Integer endpoint comparisons specialize the general fault threshold to the
central (j-1,j)-pair without evaluating any binomial coefficients inside real division. -/
theorem central_threshold {j a b : ℤ} (hj : 3≤j) (ha : 0<a)
    (hc : j*b=(j+2)*a) (hwide : j*(j+1)<2*a) :
    (a-1)*j < a*(j+2)-b ∧ a*(j+2)-b < (a-1)*(j+1) := by
  constructor
  · have hprod := mul_pos ha (show 0<j-2 by omega)
    have h2 : 0≤j*j := by positivity
    by_contra! hn
    have h3 := mul_le_mul_of_nonneg_left hn (show 0≤j by omega)
    nlinarith only [hprod,h2,h3,hc]
  · by_contra! hn
    have h3 := mul_le_mul_of_nonneg_left hn (show 0≤j by omega)
    nlinarith only [h3,hc,hwide]

#print axioms strict_after_faults
#print axioms central_threshold
#print axioms punctured_iff_chord
#print axioms sdiff_lower
#print axioms surplus
end Windmill.ShadowFaults
