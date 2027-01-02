import ThirdDepthRetention
set_option autoImplicit false
namespace Windmill.PascalTraceBoundary
open Windmill.ThirdDepth

private theorem pred_rem {N M : ℕ} (hN : 0<N) (hM : 0<M) (dvd : M∣N) :
    (N-1)%M=M-1 := by
  have z : ((N-1)%M+1)%M=0 := by
    rw [Nat.mod_add_mod,Nat.sub_add_cancel (by omega : 1≤N),Nat.mod_eq_zero_of_dvd dvd]
  have sm := Nat.mod_lt (N-1) hM
  by_contra h
  have lt : (N-1)%M+1<M := by omega
  rw [Nat.mod_eq_of_lt lt] at z
  omega

/-- The last column before the base-power cut dominates the borrow support of
every earlier column, including ties. It is not merely an empirical maximum. -/
theorem prefix_support (p a i e : ℕ) (hp : 0<p) (hi : i<p^a) :
    i%p^e ≤ (p^a-1)%p^e := by
  rcases le_total e a with h|h
  · rw [pred_rem (pow_pos hp a) (pow_pos hp e) (pow_dvd_pow p h)]
    have := Nat.mod_lt i (pow_pos hp e)
    omega
  · have hpow : p^a≤p^e := Nat.pow_le_pow_right hp h
    have pos := pow_pos hp a
    rw [Nat.mod_eq_of_lt (by omega : p^a-1<p^e)]
    exact le_trans (Nat.mod_le _ _) (by omega)

/-- Genuine binomial valuation maximality, on the same untruncated row. -/
theorem prefix_binomial_max (p n a i : ℕ) (fixed : p=3 ∨ p=5)
    (hi : i<p^a) (hn : p^a-1≤n) :
    padicValNat p (n.choose i) ≤ padicValNat p (n.choose (p^a-1)) := by
  have prime : p.Prime := by rcases fixed with rfl|rfl <;> decide
  let _ : Fact p.Prime := ⟨prime⟩
  have ic : i≤n := by omega
  rw [padicValNat_choose ic (Nat.lt_succ_self _),padicValNat_choose hn (Nat.lt_succ_self _)]
  apply Finset.card_le_card
  intro e he
  rcases Finset.mem_filter.mp he with ⟨mem,h⟩
  apply Finset.mem_filter.mpr ⟨mem,?_⟩
  apply (residue_borrow p n (p^a-1) e fixed hn).mpr
  exact lt_of_lt_of_le ((residue_borrow p n i e fixed ic).mp h)
    (prefix_support p a i e prime.pos hi)

def lowCount (p n j k : ℕ) : ℕ :=
  ((Finset.Icc 1 k).filter (fun e => n%p^e<j%p^e)).card

theorem lowCount_le (p n j k : ℕ) (fixed : p=3 ∨ p=5) (hj : j≤n) :
    lowCount p n j k ≤ padicValNat p (n.choose j) := by
  have prime : p.Prime := by rcases fixed with rfl|rfl <;> decide
  let _ : Fact p.Prime := ⟨prime⟩
  let B := Nat.log p n+k+2
  have larg : Nat.log p n<B := by dsimp [B];omega
  rw [padicValNat_choose hj larg]
  apply Finset.card_le_card
  intro e he
  rcases Finset.mem_filter.mp he with ⟨h,yes⟩
  rcases Finset.mem_Icc.mp h with ⟨lo,hi⟩
  exact Finset.mem_filter.mpr ⟨Finset.mem_Ico.mpr ⟨lo,by dsimp [B];omega⟩,
    (residue_borrow p n j e fixed hj).mpr yes⟩

/-- A directly measured prefix above the entire reference packet prevents
new reference borrows from that level onwards. -/
theorem head_ceiling (p n i a b : ℕ) (fixed : p=3 ∨ p=5) (hi : i<p^a)
    (big : p^a-1≤n%p^b) : padicValNat p (n.choose i) ≤ b-1 := by
  have prime : p.Prime := by rcases fixed with rfl|rfl <;> decide
  let _ : Fact p.Prime := ⟨prime⟩
  have within : i≤n := le_trans (by omega : i≤p^a-1) (big.trans (Nat.mod_le _ _))
  rw [padicValNat_choose within (Nat.lt_succ_self _)]
  rw [←Nat.card_Ico 1 b]
  apply Finset.card_le_card
  intro e he
  rcases Finset.mem_filter.mp he with ⟨h,y⟩
  have l := (Finset.mem_Ico.mp h).1
  refine Finset.mem_Ico.mpr ⟨l,?_⟩
  by_contra! bad
  have div := pow_dvd_pow p bad
  have ord : n%p^b≤n%p^e := by
    have q := Nat.mod_mod_of_dvd n div
    exact q ▸ Nat.mod_le _ _
  have bor := (residue_borrow p n i e fixed within).mp y
  unfold borrow at bor
  have := Nat.mod_le i (p^e)
  omega

/-- Certificate for a full packet of reference columns; positive margin and
the valuations always belong to one and the same genuine Pascal row. -/
theorem packet_margin (p n i j a b k m : ℕ) (fixed : p=3 ∨ p=5)
    (hj : j≤n) (hi : i<p^a) (ceil : p^a-1≤n%p^b)
    (many : b-1+m≤lowCount p n j k) :
    padicValNat p (n.choose i)+m≤padicValNat p (n.choose j) := by
  have c := head_ceiling p n i a b fixed hi ceil
  have l := lowCount_le p n j k fixed hj
  omega

#print axioms lowCount_le
#print axioms head_ceiling
#print axioms packet_margin
#print axioms prefix_support
#print axioms prefix_binomial_max
end Windmill.PascalTraceBoundary