import RowCriterion

namespace Windmill699

instance (x : ℕ) : Decidable (SmallSafe x) := by unfold SmallSafe; infer_instance

/-- Balanced Boolean range check. Its proof is by induction, not an axiom
for an evaluator. False branch values are never accepted as evidence. -/
def treeAll (f : ℕ → Bool) (h start : ℕ) : Bool :=
  match h with
  | 0 => f start
  | k+1 => treeAll f k start && treeAll f k (start + 2^k)

theorem treeAll_sound {f : ℕ → Bool} {h start : ℕ} (hc : treeAll f h start = true)
    {x : ℕ} (hs : start ≤ x) (he : x < start + 2^h) : f x = true := by
  induction h generalizing start with
  | zero =>
    have hx : x=start := by simp at he; omega
    simpa [treeAll,hx] using hc
  | succ k ih =>
    have hh := Bool.and_eq_true_iff.mp hc
    rw [pow_succ] at he
    by_cases hmid : x < start+2^k
    · exact ih hh.1 hs hmid
    · exact ih hh.2 (by omega) (by omega)

def checkRange (bound depth : ℕ) (f : ℕ → Bool) : Bool :=
  decide (bound ≤ 2^depth) &&
  treeAll (fun k => if k < bound then f k else true) depth 0

/-- Combine separately kernel-checked blocks; bounding the normalization
memory per assertion does not alter the boolean being proved. -/
theorem treeAll_join {f : ℕ → Bool} {h start : ℕ}
    (hl : treeAll f h start = true) (hr : treeAll f h (start + 2^h) = true) :
    treeAll f (h+1) start = true := by simp [treeAll, hl, hr]

theorem checkRange_intro {bound depth : ℕ} {f : ℕ → Bool} (hb : bound ≤ 2^depth)
    (ht : treeAll (fun x => if x < bound then f x else true) depth 0 = true) :
    checkRange bound depth f = true := by
  exact Bool.and_eq_true_iff.mpr ⟨decide_eq_true hb, ht⟩

theorem checkRange_sound {bound depth : ℕ} {f : ℕ → Bool}
    (hc : checkRange bound depth f = true) {x : ℕ} (hx : x < bound) : f x = true := by
  have h := Bool.and_eq_true_iff.mp hc
  have hpow : bound ≤ 2^depth := of_decide_eq_true h.1
  have val := treeAll_sound h.2 (Nat.zero_le x) (by omega)
  simpa [hx] using val

/-- Universal certificate for the linear forms, tested only at 0 ≤ t < 8, r ≤ t. -/
def checkDet (a b : ℕ) (ks : List ℕ) : Bool :=
  (List.range 8).all fun t =>
    if 0 < ks.getD t 0 then
      (List.range (t+1)).all fun r => decide (det a b t r ∣ 420^12*(ks.getD t 0))
    else true

theorem checkDet_sound {a b t : ℕ} {ks : List ℕ} (hc : checkDet a b ks = true)
    (ht : t < 8) (hpos : 0 < ks.getD t 0) :
    ∀ r ≤ t, det a b t r ∣ 420^12*(ks.getD t 0) := by
  have hh := (List.all_eq_true.mp hc) t (List.mem_range.mpr ht)
  simp only [hpos, if_true] at hh
  intro r hr
  exact of_decide_eq_true ((List.all_eq_true.mp hh) r (List.mem_range.mpr (by omega)))

/-- An upper bound for every n on a residue class of its slope multiplier. -/
def high (b cap : ℕ) (ks : List ℕ) (r : ℕ) : Bool :=
  let y := b*r + 88200
  (List.range 8).any fun t =>
    decide (0 < ks.getD t 0 ∧ SmallSafe (y-t) ∧ t+(y-t).gcd 420 * ks.getD t 0 ≤ cap)

/-- If n is in the remaining finite interval, a bounded row fails the required
divisibility. No binomial coefficient or trial factorization is performed. -/
def low (a b : ℕ) (ks : List ℕ) (m : ℕ) : Bool :=
  if a*m ≤ 8 then true else
  (List.range 8).any fun t =>
    decide (0 < ks.getD t 0 ∧ SmallSafe (b*m-t) ∧ ¬(b*m-t ∣ (b*m-t).gcd 420 * ks.getD t 0))

/-- The moduli 8,9,25,49 and 420 all divide 88200. -/
lemma safes_congr {x y : ℕ} (h : x ≡ y [MOD 88200]) : SmallSafe x ↔ SmallSafe y := by
  unfold SmallSafe
  rw [h.dvd_iff (by decide : 8 ∣ 88200),h.dvd_iff (by decide : 9 ∣ 88200),
      h.dvd_iff (by decide : 25 ∣ 88200),h.dvd_iff (by decide : 49 ∣ 88200)]

theorem packet_sound {a b cap per h l : ℕ} {ks : List ℕ}
    (hb : 0 < b) (hper : b * per = 88200) (hdet : checkDet a b ks = true)
    (hhi : checkRange per h (high b cap ks) = true)
    (hlo : checkRange (cap/b+1) l (low a b ks) = true) :
    ∀ m, 8 < a*m → a*m ≤ b*m → Good (b*m) 8 (a*m) := by
  intro m hj8 hjn
  by_contra hbad
  have hp : 0 < per := by
    by_contra! hz
    obtain rfl := Nat.eq_zero_of_le_zero hz
    simp at hper
  let r := m % per
  have hh := checkRange_sound hhi (Nat.mod_lt m hp)
  obtain ⟨t,ht,hv⟩ := List.any_eq_true.mp hh
  have ht8 := List.mem_range.mp ht
  change decide (_ ∧ _ ∧ _) = true at hv
  obtain ⟨hpos,hsafe,hbound⟩ := of_decide_eq_true hv
  have hxx : b*m ≡ b*r+88200 [MOD 88200] := by
    have hh' := (Nat.mod_modEq m per).symm.mul_left' b
    rw [hper] at hh'
    exact hh'.trans (Nat.add_modulus_modEq_iff.mpr (Nat.ModEq.refl _)).symm
  have hmod := Nat.ModEq.sub_right (show t ≤ b*m by omega)
      (show t ≤ b*r+88200 by omega) hxx
  have hsafeN := (safes_congr hmod).mpr hsafe
  have hsl : b*(a*m)=a*(b*m) := by ring
  have hd := row_dvd_of_bad hbad ht8 hjn (by omega) hsl hsafeN (checkDet_sound hdet ht8 hpos)
  have hle := Nat.le_of_dvd (show 0 < (b*m-t).gcd 420 * ks.getD t 0 by
    exact Nat.mul_pos (Nat.gcd_pos_of_pos_right _ (by decide)) hpos) hd
  have hgg := (hmod.of_dvd (by decide : 420 ∣ 88200)).gcd_eq
  rw [hgg] at hle
  dsimp [r] at hle
  have htn : t ≤ b*m := by omega
  have hcancel := Nat.sub_add_cancel htn
  have hcap : b*m ≤ cap := by omega
  have hm : m ≤ cap / b := (Nat.le_div_iff_mul_le hb).mpr (by simpa [Nat.mul_comm] using hcap)
  have hlow := checkRange_sound hlo (Nat.lt_succ_of_le hm)
  change (if a*m ≤ 8 then true else _) = true at hlow
  rw [if_neg (by omega : ¬a*m ≤ 8)] at hlow
  obtain ⟨u,hu,hw⟩ := List.any_eq_true.mp hlow
  have hu8 := List.mem_range.mp hu
  change decide (_ ∧ _ ∧ _) = true at hw
  obtain ⟨hk,hs,hnod⟩ := of_decide_eq_true hw
  exact hnod (row_dvd_of_bad hbad hu8 hjn (by omega) hsl hs (checkDet_sound hdet hu8 hk))

end Windmill699
