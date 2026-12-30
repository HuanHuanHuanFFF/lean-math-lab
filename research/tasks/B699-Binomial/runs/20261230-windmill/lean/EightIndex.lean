import EightPacket

namespace Windmill699

abbrev Reciprocal8 (b : ℕ) := ∀ j, 8<j → Good (b*j) 8 j

/-- Binary search over *fixed* admissible ratio labels. No arbitrary input
factorization or prime extraction is involved. -/
inductive RatioTree where
  | leaf : ℕ → RatioTree
  | node : ℕ → RatioTree → RatioTree → RatioTree

def RatioTree.lookup : RatioTree → ℕ → Bool
  | .leaf x, b => decide (x=b)
  | .node m l r, b => if b≤m then l.lookup b else r.lookup b

def RatioTree.valid : RatioTree → Prop
  | .leaf x => Reciprocal8 x
  | .node _ l r => l.valid ∧ r.valid

theorem RatioTree.sound {tr : RatioTree} (h : tr.valid) {b : ℕ}
    (hb : tr.lookup b=true) : Reciprocal8 b := by
  induction tr with
  | leaf x =>
    have hh : x=b := of_decide_eq_true hb
    subst b; exact h
  | node m l r hl hr =>
    change (if b≤m then _ else _)=true at hb
    split at hb
    · exact hl h.1 hb
    · exact hr h.2 hb

def ratioMarker (tr : RatioTree) (d : ℕ) : Bool :=
  if d<2 ∨ 11163600<d then true else tr.lookup d

def ratioExponents : List (ℕ×ℕ) := [(2,23),(3,23),(5,23),(7,23)]

theorem eight_smooth_marker {b n : ℕ} (hb : 0<b) (hB : b≤11163600)
    (hd : b∣smooth 7 n) : b∣suppliedProduct ratioExponents := by
  have hv : suppliedProduct ratioExponents = 210^23 := by decide +kernel
  rw [hv]
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp he
  by_cases hz : e=0
  · simp [hz]
  have hsmall := ((dvd_pow_self p hz).trans he).trans hd
  have hpr : smallPrimes 7={2,3,5,7} := by decide
  simp [smooth,hpr] at hsmall
  have h210 : p∣210 := by
    repeat' rcases hp.dvd_mul.mp hsmall with hsmall|hsmall
    all_goals exact (hp.dvd_of_dvd_pow hsmall).trans (by decide)
  have ee : e≤23 := by
    by_contra! hh
    have hlow : 16777216≤p^e := (Nat.pow_le_pow_left hp.two_le 24).trans
      (Nat.pow_le_pow_right hp.pos hh)
    have hle' := Nat.le_of_dvd hb he
    omega
  exact (pow_dvd_pow p ee).trans (pow_dvd_pow_of_dvd h210 23)

theorem ratioExponents_prime : suppliedPrime ratioExponents := by
  intro q hq
  simp only [ratioExponents,List.mem_cons,List.not_mem_nil,or_false] at hq
  rcases hq with rfl|rfl|rfl|rfl <;> decide

theorem eight_reciprocal_core {tr : RatioTree} (htr : tr.valid)
    (htable : suppliedCheck (ratioMarker tr) ratioExponents 1=true)
    (hres : checkRange 88200 17 coverEight=true) {n j : ℕ}
    (hj : 8<j) (hhalf : j≤n/2) (hd : j∣n) : Good n 8 j := by
  obtain ⟨b,hb'⟩ := hd
  have hn : n=b*j := by simpa [Nat.mul_comm j b] using hb'
  have hb : 2≤b := by
    by_contra! hh
    interval_cases b <;> simp_all <;> omega
  by_contra hbad
  have hB := reciprocal_eight_den hj (by omega) hb hn hbad hres
  have z := row_zero_general (C:=smooth 7 n) (by decide : 0<8) hbad hj (by omega)
    (fun _ _ hp hpi hh ↦ smooth_power (by omega) hp (by omega) hh)
  have d := denominator_dvd (show 0<n by omega) (Nat.coprime_one_left b)
    (show b*j=1*n by simp [hn]) z
  have ed : edgeCost 8=1 := by decide
  have hsm : b∣smooth 7 n := by simpa [ed] using d
  have map := supplied_sound ratioExponents_prime htable (eight_smooth_marker (by omega) hB hsm)
  have hit : tr.lookup b=true := by
    simpa only [one_mul,ratioMarker,if_neg (show ¬(b<2 ∨ 11163600<b) by omega)] using map
  exact hbad (hn ▸ RatioTree.sound htr hit j hj)

end Windmill699
