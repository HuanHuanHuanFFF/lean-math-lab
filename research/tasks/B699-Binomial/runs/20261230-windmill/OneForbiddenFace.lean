import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! One forbidden face: a finite-set boundary of a proposed extension.
No global arithmetic statement about the actual Boolean ranks is assumed. -/
set_option autoImplicit false

namespace Windmill.OneFace
open Finset

variable {α : Type*} [DecidableEq α]

/-- Independent sets of size r inside U, excluding all supersets of F. -/
def layer (U F : Finset α) (r : ℕ) : Finset (Finset α) :=
  (U.powersetCard r).filter fun X => ¬ F ⊆ X

theorem below_eq (U F : Finset α) {r : ℕ} (hr : r < F.card) :
    layer U F r = U.powersetCard r := by
  ext X
  simp only [layer, mem_filter, mem_powersetCard, and_iff_left_iff_imp]
  intro hx hf
  have hle := card_le_card hf
  omega

theorem at_eq (U F : Finset α) :
    layer U F F.card = (U.powersetCard F.card).erase F := by
  ext X
  simp only [layer, mem_filter, mem_powersetCard, mem_erase]
  constructor
  · rintro ⟨hx, hf⟩
    exact ⟨fun he => hf (by simp [he]), hx⟩
  · rintro ⟨hne, hx⟩
    exact ⟨hx, fun hf => hne ((eq_of_subset_of_card_le hf hx.2.le).symm)⟩

theorem lower_card (U F : Finset α) {r : ℕ} (hr : r < F.card) :
    (layer U F r).card = U.card.choose r := by
  rw [below_eq U F hr, card_powersetCard]

theorem upper_card (U F : Finset α) (hF : F ⊆ U) :
    (layer U F F.card).card = U.card.choose F.card - 1 := by
  rw [at_eq, card_erase_of_mem (mem_powersetCard.mpr ⟨hF,rfl⟩), card_powersetCard]

theorem exchange {U F X Y : Finset α} (hY : Y ⊆ U)
    (hx : ¬ F ⊆ X) (hy : ¬ F ⊆ Y) (hlt : X.card < Y.card) :
    ∃ e ∈ U, e ∈ Y ∧ e ∉ X ∧ ¬ F ⊆ insert e X := by
  obtain ⟨a, haF, haX⟩ := Finset.not_subset.mp hx
  by_contra! hn
  have ins : Y ⊆ insert a X := by
    intro e he
    by_cases h : e ∈ X
    · exact mem_insert_of_mem h
    · have heq := (hn e (hY he) he h) haF
      exact mem_insert.mpr (.inl ((mem_insert.mp heq).resolve_right haX).symm)
  have heq : Y = insert a X := eq_of_subset_of_card_le ins (by
    rw [card_insert_of_notMem haX]; omega)
  apply hy
  have haY : a ∈ Y := by simp [heq]
  exact heq ▸ hn a (hY haY) haY haX

private theorem consecutive_balance {j : ℕ} (hj : 0 < j) :
    (2*j+1).choose j * j = (2*j+1).choose (j-1) * (j+2) := by
  have h := Nat.choose_succ_right_eq (2*j+1) (j-1)
  rwa [show j-1+1 = j by omega, show 2*j+1-(j-1)=j+2 by omega] at h

private theorem middle_mod {p : ℕ} (hp : p.Prime) (hp3 : 3≤p) :
    (2*p+1).choose p % p = 2 := by
  let _ : Fact p.Prime := ⟨hp⟩
  have h := Choose.choose_modEq_choose_mod_mul_choose_div_nat
    (n := 2*p+1) (k := p) (p := p)
  have ha : 2*p+1 = 1+p*2 := by omega
  have h1m : 1%p = 1 := Nat.mod_eq_of_lt (by omega)
  have h1d : 1/p = 0 := Nat.div_eq_of_lt (by omega)
  rw [Nat.ModEq, ha, Nat.add_mul_mod_self_left, Nat.add_mul_div_left 1 2 hp.pos,
    h1m, h1d, Nat.mod_self, Nat.div_self hp.pos] at h
  rw [ha]
  simpa [Nat.mod_eq_of_lt (show 2<p by omega)] using h

/-- A prime at least j-1 dividing both punctured counts would have to equal j. -/
private theorem must_equal_rank {j p : ℕ} (hj : 3≤j) (hthr : j-1≤p) (h : p ∣ j) : p=j := by
  obtain ⟨q, hq⟩ := h
  by_cases h1 : q=1
  · simpa [h1] using hq.symm
  have hq2 : 2≤q := by
    by_cases h0 : q=0
    · simp [h0] at hq; omega
    · omega
  have hle := Nat.mul_le_mul_left p hq2
  omega

/-- No qualifying prime for the two cardinalities of the one-face deletion. -/
theorem no_prime_one_face {j : ℕ} (hj : 3≤j) :
    ¬ ∃ p : ℕ, p.Prime ∧ j-1≤p ∧
      p ∣ (2*j+1).choose (j-1) ∧ p ∣ (2*j+1).choose j - 1 := by
  rintro ⟨p,hp,hthr,hl,hu⟩
  have hbal := consecutive_balance (j:=j) (by omega)
  let b := (2*j+1).choose j
  have hb : 0<b := Nat.choose_pos (by omega)
  have hb1 : b-1+1=b := by omega
  change p ∣ b-1 at hu
  have hd : p ∣ b*j := hbal.symm ▸ dvd_mul_of_dvd_left hl (j+2)
  have hdu : p ∣ (b-1)*j := dvd_mul_of_dvd_left hu j
  have he : b*j=(b-1)*j+j := by rw [← Nat.succ_mul, Nat.succ_eq_add_one, hb1]
  rw [he] at hd
  have hjp : p ∣ j := (Nat.dvd_add_iff_right hdu).mpr hd
  have heq := must_equal_rank hj hthr hjp
  subst p
  have hm := middle_mod hp hj
  have h0 := Nat.mod_eq_zero_of_dvd hu
  change b % j = 2 at hm
  have hmod : b % j = 1 := by
    calc b % j = ((b-1)+1)%j := by rw [hb1]
         _ = 1 := by rw [Nat.add_mod, h0, Nat.mod_eq_of_lt (show 1<j by omega)]
                     simp [Nat.mod_eq_of_lt (show 1<j by omega)]
  omega

theorem ranks_fail {U F : Finset α} {j : ℕ} (hj : 3≤j) (hU : U.card=2*j+1)
    (hF : F ⊆ U) (hs : F.card=j) :
    ¬ ∃ p : ℕ, p.Prime ∧ j-1≤p ∧
      p ∣ (layer U F (j-1)).card ∧ p ∣ (layer U F j).card := by
  have hl := lower_card U F (r:=j-1) (by omega)
  have hu := upper_card U F hF
  rw [hs] at hu
  rw [hl, hu, hU]
  exact no_prime_one_face hj

#print axioms below_eq
#print axioms at_eq
#print axioms lower_card
#print axioms upper_card
#print axioms exchange
#print axioms no_prime_one_face
#print axioms ranks_fail

end Windmill.OneFace
