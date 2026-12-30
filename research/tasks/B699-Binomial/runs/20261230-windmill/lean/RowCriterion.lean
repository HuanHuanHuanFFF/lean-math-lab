/-
Windmill Project: conditional row certificate stated for arbitrary natural
inputs, with no assumption about unknown prime divisors. 2026-12-30.
The first block of the carry argument is a form of Kummer/Lucas, also used
by P. Lee and Plasma AI; the row-coefficient certificate is this batch's packaging.
-/
import Mathlib.Data.Nat.Choose.Factorization
import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace Windmill699

/-- Same prime, same row, including the p=i boundary. -/
def Good (n i j : ℕ) : Prop :=
  ∃ p : ℕ, p.Prime ∧ i ≤ p ∧ p ∣ n.choose i ∧ p ∣ n.choose j

/-- A prime dividing a numerator position below the index divides the
coefficient when it exceeds that index. -/
theorem prime_dvd_left {p n i t : ℕ} (hp : p.Prime) (hit : t < i) (hip : i < p)
    (htn : t ≤ n) (hpt : p ∣ n - t) : p ∣ n.choose i := by
  have : Fact p.Prime := ⟨hp⟩
  have hnt : n % p = t := by
    calc
      n % p = (n-t+t) % p := by rw [Nat.sub_add_cancel htn]
      _ = t := by rw [Nat.add_mod, Nat.mod_eq_zero_of_dvd hpt, zero_add,
                       Nat.mod_mod, Nat.mod_eq_of_lt (hit.trans hip)]
  have h := Choose.choose_modEq_choose_mod_mul_choose_div_nat (n := n) (k := i) (p := p)
  rw [hnt, Nat.mod_eq_of_lt hip, Nat.choose_eq_zero_of_lt hit, zero_mul] at h
  exact Nat.modEq_zero_iff_dvd.mp h

/-- The lower base-p block of a column avoiding p cannot exceed the
corresponding row block (Kummer). This uses the original p, not a radical replacement. -/
theorem block_le {p e n j : ℕ} (hp : p.Prime) (hjn : j ≤ n)
    (hnd : ¬p ∣ n.choose j) : j % p^e ≤ n % p^e := by
  by_contra! hlt
  have he : 0 < e := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp [Nat.mod_one] at hlt
  let M := p ^ e
  have hcarry : M ≤ j % M + (n-j) % M := by
    by_contra! h
    have hsum : (j % M + (n-j) % M) % M = n % M := by
      rw [← Nat.add_mod, Nat.add_sub_of_le hjn]
    rw [Nat.mod_eq_of_lt h] at hsum
    change n % M < j % M at hlt
    omega
  let b := max (Nat.log p n + 1) (e + 1)
  have hnb : Nat.log p n < b :=
    lt_of_lt_of_le (Nat.lt_succ_self _) (le_max_left _ _)
  have heb : e < b := lt_of_lt_of_le (Nat.lt_succ_self _) (le_max_right _ _)
  have hmem : e ∈ ((Finset.Ico 1 b).filter fun k =>
      p ^ k ≤ j % p ^ k + (n - j) % p ^ k) := by
    exact Finset.mem_filter.mpr ⟨Finset.mem_Ico.mpr ⟨he,heb⟩,hcarry⟩
  have hpos : 0 < (n.choose j).factorization p := by
    rw [Nat.factorization_choose hp hjn hnb]
    exact Finset.card_pos.mpr ⟨e,hmem⟩
  exact hnd (Nat.dvd_of_factorization_pos hpos.ne')

/-- Nonnegative magnitude of the cross product a*t-b*r. -/
def det (a b t r : ℕ) : ℕ := if a*t ≤ b*r then b*r-a*t else a*t-b*r

/-- Every *full* prime-power component of a large prime in a row
must fit one of the actual slope determinants in a bad triple. -/
theorem component_dvd_det {n i j a b t p e : ℕ} (hbad : ¬Good n i j)
    (ht : t < i) (hip : i < p) (hp : p.Prime) (hjn : j ≤ n) (htn : t ≤ n)
    (he : 0 < e) (hpow : p^e ∣ n-t) (hslope : b*j=a*n) :
    ∃ r, r ≤ t ∧ p^e ∣ det a b t r := by
  have hpp : p ≤ p^e := by
    obtain ⟨k,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt he)
    rw [pow_succ]; exact Nat.le_mul_of_pos_left _ (pow_pos hp.pos _)
  have hpt : p ∣ n-t := dvd_trans (dvd_pow_self _ (Nat.ne_of_gt he)) hpow
  have hnd : ¬p ∣ n.choose j := fun hj ↦
    hbad ⟨p,hp,hip.le,prime_dvd_left hp ht hip htn hpt,hj⟩
  have hnmod : n % p^e = t := by
    calc
      n % p^e = (n-t+t) % p^e := by rw [Nat.sub_add_cancel htn]
      _ = t := by rw [Nat.add_mod, Nat.mod_eq_zero_of_dvd hpow, zero_add,
                       Nat.mod_mod, Nat.mod_eq_of_lt ((ht.trans hip).trans_le hpp)]
  refine ⟨j % p^e, ?_, ?_⟩
  · simpa [hnmod] using block_le (e:=e) hp hjn hnd
  · have hn : n ≡ t [MOD p^e] := by
      show n % p^e = t % p^e
      rw [hnmod, Nat.mod_eq_of_lt ((ht.trans hip).trans_le hpp)]
    have hj : j ≡ j%p^e [MOD p^e] := by
      show j%p^e = (j%p^e)%p^e
      rw [Nat.mod_mod]
    have hmod : a*t ≡ b*(j%p^e) [MOD p^e] := by
      have hleft := (hn.mul_left a).symm
      rw [← hslope] at hleft
      exact hleft.trans (hj.mul_left b)
    unfold det
    split <;> first | exact hmod.dvd' | exact hmod.symm.dvd'

/-- The first powers of 2,3,5,7 strictly greater than seven are 8,9,25,49. -/
def SmallSafe (x : ℕ) : Prop := ¬8∣x ∧ ¬9∣x ∧ ¬25∣x ∧ ¬49∣x

/-- If the four indicated powers do not divide x, its entire 2,3,5,7 part divides 420. -/
theorem smallpow_dvd {x p e : ℕ} (h : SmallSafe x) (hp : p.Prime) (hple : p ≤ 8)
    (hpe : p^e ∣ x) : p^e ∣ 420 := by
  rcases h with ⟨h8,h9,h25,h49⟩
  have pp : p = 2 ∨ p = 3 ∨ p = 5 ∨ p = 7 := by
    interval_cases p <;> first | decide | exact absurd hp (by decide)
  rcases pp with rfl | rfl | rfl | rfl
  · by_cases l : e ≤ 2
    · interval_cases e <;> decide
    · exact False.elim (h8 ((pow_dvd_pow 2 (show 3 ≤ e by omega)).trans hpe))
  · by_cases l : e ≤ 1
    · interval_cases e <;> decide
    · exact False.elim (h9 ((pow_dvd_pow 3 (show 2 ≤ e by omega)).trans hpe))
  · by_cases l : e ≤ 1
    · interval_cases e <;> decide
    · exact False.elim (h25 ((pow_dvd_pow 5 (show 2 ≤ e by omega)).trans hpe))
  · by_cases l : e ≤ 1
    · interval_cases e <;> decide
    · exact False.elim (h49 ((pow_dvd_pow 7 (show 2 ≤ e by omega)).trans hpe))

theorem largeprime_coprime_420 {p : ℕ} (hp : p.Prime) (hlt : 8 < p) : p.Coprime 420 := by
  apply hp.coprime_iff_not_dvd.mpr
  intro hd
  change p ∣ 4*3*5*7 at hd
  rcases hp.dvd_mul.mp hd with hd | h7
  · rcases hp.dvd_mul.mp hd with hd | h5
    · rcases hp.dvd_mul.mp hd with h4 | h3
      · have := Nat.le_of_dvd (by decide : 0 < 4) h4; omega
      · have := Nat.le_of_dvd (by decide : 0 < 3) h3; omega
    · have := Nat.le_of_dvd (by decide : 0 < 5) h5; omega
  · have := Nat.le_of_dvd (by decide : 0 < 7) h7; omega

/-- A packet is allowed to remove bounded primes only from the slope
determinants. The primary components transferred from the original row are unchanged. -/
theorem row_dvd_of_bad {n j a b t T : ℕ} (hbad : ¬Good n 8 j)
    (ht : t < 8) (hjn : j ≤ n) (htn : t ≤ n) (hslope : b*j=a*n)
    (hsafe : SmallSafe (n-t)) (hdet : ∀ r ≤ t, det a b t r ∣ 420^12 * T) :
    n-t ∣ (n-t).gcd 420 * T := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hpe
  by_cases h : p ≤ 8
  · exact dvd_mul_of_dvd_left (Nat.dvd_gcd hpe (smallpow_dvd hsafe hp h hpe)) _
  · by_cases he : e = 0
    · simp [he]
    · have hip : 8 < p := by omega
      obtain ⟨r,hr,hdr⟩ := component_dvd_det hbad ht hip hp hjn htn (Nat.pos_of_ne_zero he) hpe hslope
      have hcop := ((largeprime_coprime_420 hp hip).pow_left e).pow_right 12
      exact dvd_mul_of_dvd_right (hcop.dvd_of_dvd_mul_left (hdr.trans (hdet r hr))) _

/-- If the original row has bounded small part and there is no joint
prime witness at index eight, its column has a denominator dividing 420. -/
theorem zero_row {n j : ℕ} (hbad : ¬Good n 8 j) (hjn : j ≤ n)
    (hsafe : SmallSafe n) : n ∣ 420 * j := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hpe
  by_cases h : p ≤ 8
  · exact dvd_mul_of_dvd_left (smallpow_dvd hsafe hp h hpe) _
  · have hip : 8 < p := by omega
    by_cases he : e = 0
    · simp [he]
    · have hpt : p ∣ n := (dvd_pow_self p he).trans hpe
      have hnd : ¬p∣n.choose j := fun hd ↦ hbad ⟨p,hp,hip.le,
        prime_dvd_left (t:=0) hp (by decide) hip (Nat.zero_le _) (by simpa using hpt),hd⟩
      have hh := block_le (e:=e) hp hjn hnd
      rw [Nat.mod_eq_zero_of_dvd hpe] at hh
      exact dvd_mul_of_dvd_right (Nat.dvd_of_mod_eq_zero (Nat.eq_zero_of_le_zero hh)) _

/-- Cheap, independent direct witness: compare the *least* base-p digit only. -/
theorem good_of_residues {n i j p : ℕ} (hp : p.Prime) (hi : i < p)
    (hr : n % p < i) (hj : n % p < j % p) : Good n i j := by
  have : Fact p.Prime := ⟨hp⟩
  have hd (k : ℕ) (hk : n % p < k % p) : p ∣ n.choose k := by
    have hh := Choose.choose_modEq_choose_mod_mul_choose_div_nat (n := n) (k := k) (p := p)
    rw [Nat.choose_eq_zero_of_lt hk, zero_mul] at hh
    exact Nat.modEq_zero_iff_dvd.mp hh
  exact ⟨p,hp,hi.le,hd i (by simpa [Nat.mod_eq_of_lt hi] using hr),hd j hj⟩

end Windmill699
