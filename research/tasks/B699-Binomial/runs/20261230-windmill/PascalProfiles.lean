import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! Identifying a Boolean row and starting rank from three proportional layer sizes at
prescribed offsets. No arithmetical conditions are imposed on the layer sizes. -/
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.PascalProfiles

def entry (n k : ℕ) : ℚ := n.choose k

def step (n k t : ℕ) : ℚ := ((n:ℚ)+1)/((k:ℚ)+(t:ℚ)+1)-1

def block (n k a h : ℕ) : ℚ := ∏ t ∈ range h, step n k (a+t)

theorem entry_pos {n k : ℕ} (hk : k ≤ n) : 0 < entry n k := by
  unfold entry
  exact_mod_cast Nat.choose_pos hk

theorem step_pos {n k t : ℕ} (ht : k+t < n) : 0 < step n k t := by
  unfold step
  have den : 0 < (k:ℚ)+(t:ℚ)+1 := by positivity
  have num : (k:ℚ)+(t:ℚ) < (n:ℚ) := by exact_mod_cast ht
  have : (1:ℚ) < ((n:ℚ)+1)/((k:ℚ)+t+1) := (lt_div_iff₀ den).2 (by linarith)
  linarith

private theorem advance {n k t : ℕ} (ht : k+t ≤ n) :
    entry n (k+t+1) = entry n (k+t) * step n k t := by
  have hc := Nat.choose_succ_right_eq n (k+t)
  have hc' : (n.choose (k+t+1):ℚ)*((k:ℚ)+(t:ℚ)+1) =
      (n.choose (k+t):ℚ)*((n:ℚ)-((k:ℚ)+(t:ℚ))) := by
    exact_mod_cast (show (n.choose (k+t+1):ℚ)*((k+t+1:ℕ):ℚ) =
      (n.choose (k+t):ℚ)*((n:ℚ)-((k+t:ℕ):ℚ)) from by
        rw [← Nat.cast_sub ht]; exact_mod_cast hc)
  unfold entry step
  have d : (k:ℚ)+(t:ℚ)+1 ≠ 0 := by positivity
  field_simp [d]
  linarith

theorem block_entry (n k a h : ℕ) (hn : k+a+h ≤ n) :
    block n k a h * entry n (k+a) = entry n (k+a+h) := by
  induction h with
  | zero => simp [block]
  | succ h ih =>
    have last := advance (k:=k) (t:=a+h) (n:=n) (by omega)
    rw [show k+a+(h+1) = k+(a+h)+1 by omega, last]
    unfold block
    rw [prod_range_succ]
    rw [show k+(a+h) = k+a+h by omega, ←ih (by omega)]
    unfold block
    ring

private theorem positive_step_comparison {n₁ n₂ k₁ k₂ t u : ℕ}
    (hn : n₁ < n₂) (htu : t < u)
    (s : step n₁ k₁ t ≤ step n₂ k₂ t) :
    step n₁ k₁ u < step n₂ k₂ u := by
  unfold step at *
  have den (k a : ℕ) : (0:ℚ)<k+a+1 := by positivity
  have atT := (div_le_div_iff₀ (den k₁ t) (den k₂ t)).1 ((sub_le_sub_iff_right (1:ℚ)).1 s)
  apply sub_lt_sub_right
  apply (div_lt_div_iff₀ (den k₁ u) (den k₂ u)).2
  have dn : (n₁:ℚ) < n₂ := by exact_mod_cast hn
  have dt : (t:ℚ) < u := by exact_mod_cast htu
  nlinarith only [atT, mul_pos (sub_pos.2 dn) (sub_pos.2 dt)]

private theorem nonempty_range {h : ℕ} (hh : 0 < h) : (range h).Nonempty :=
  ⟨0, mem_range.mpr hh⟩

/-- For a larger row, a tie in relative growth in the first block forces a strict gain in
every later nonempty block. All steps are inside positive entries. -/
theorem separated_blocks {n₁ n₂ k₁ k₂ h g : ℕ}
    (hn : n₁ < n₂) (hh : 0 < h) (hg : 0 < g)
    (ha : k₁+h+g ≤ n₁) (hb : k₂+h+g ≤ n₂)
    (first : block n₁ k₁ 0 h = block n₂ k₂ 0 h) :
    block n₁ k₁ h g < block n₂ k₂ h g := by
  have e : ∃ t ∈ range h, step n₁ k₁ t ≤ step n₂ k₂ t := by
    by_contra! no
    have strict := prod_lt_prod_of_nonempty (s:=range h)
      (f:=fun t => step n₂ k₂ t) (g:=fun t => step n₁ k₁ t)
      (fun t ht => step_pos (by have := mem_range.mp ht; omega)) no (nonempty_range hh)
    simpa [block] using (show False from (ne_of_lt strict) (by simpa [block] using first.symm))
  obtain ⟨t,ht,he⟩ := e
  apply prod_lt_prod_of_nonempty
  · intro v hv
    apply step_pos
    have := mem_range.mp hv
    omega
  · intro v hv
    exact positive_step_comparison hn (by have := mem_range.mp ht; omega) he
  · exact nonempty_range hg

private theorem same_row_block_strict {n i j h : ℕ} (ij : i < j)
    (hh : 0 < h) (hj : j+h ≤ n) : block n j 0 h < block n i 0 h := by
  apply prod_lt_prod_of_nonempty
  · intro t ht
    apply step_pos
    have := mem_range.mp ht
    omega
  · intro t ht
    unfold step
    apply sub_lt_sub_right
    apply (div_lt_div_iff₀ (by positivity) (by positivity)).2
    have d : (i:ℚ) < j := by exact_mod_cast ij
    have v : (0:ℚ) < (n:ℚ)+1 := by positivity
    nlinarith only [mul_pos (sub_pos.2 d) v]
  · exact nonempty_range hh

theorem coordinate_rigidity {n m k l h g : ℕ} (hh : 0 < h) (hg : 0 < g)
    (hn : k+h+g ≤ n) (hm : l+h+g ≤ m)
    (first : block n k 0 h = block m l 0 h)
    (second : block n k h g = block m l h g) : n=m ∧ k=l := by
  have rows : n=m := by
    rcases lt_trichotomy n m with lt|eq|gt
    · exact False.elim ((ne_of_lt (separated_blocks lt hh hg hn hm first)) second)
    · exact eq
    · exact False.elim ((ne_of_lt (separated_blocks gt hh hg hm hn first.symm)) second.symm)
  subst m
  refine ⟨rfl, ?_⟩
  rcases lt_trichotomy k l with lt|eq|gt
  · exact False.elim ((ne_of_lt (same_row_block_strict lt hh (by omega))) first.symm)
  · exact eq
  · exact False.elim ((ne_of_lt (same_row_block_strict gt hh (by omega))) first)

/-- Three positive Boolean layer sizes up to common scaling, and the two forward gaps,
uniquely determine row and starting rank. No left-half or integrality-of-scale hypothesis. -/
theorem three_sample_identifiability {n m k l h g : ℕ} {c : ℚ}
    (hh : 0 < h) (hg : 0 < g) (hn : k+h+g ≤ n) (hm : l+h+g ≤ m)
    (s₀ : entry n k = c * entry m l)
    (s₁ : entry n (k+h) = c * entry m (l+h))
    (s₂ : entry n (k+h+g) = c * entry m (l+h+g)) :
    n=m ∧ k=l ∧ c=1 := by
  have h1 := block_entry n k 0 h (by omega)
  have h2 := block_entry m l 0 h (by omega)
  simp only [Nat.add_zero] at h1 h2
  have h3 := block_entry n k h g hn
  have h4 := block_entry m l h g hm
  have en := entry_pos (n:=n) (k:=k) (by omega)
  have en' := entry_pos (n:=n) (k:=k+h) (by omega)
  have fst : block n k 0 h = block m l 0 h := by
    apply (mul_left_inj' (ne_of_gt en)).mp
    calc
      block n k 0 h * entry n k = entry n (k+h) := h1
      _ = c * entry m (l+h) := s₁
      _ = c * (block m l 0 h * entry m l) := by rw [h2]
      _ = block m l 0 h * entry n k := by rw [s₀]; ring
  have snd : block n k h g = block m l h g := by
    apply (mul_left_inj' (ne_of_gt en')).mp
    calc
      block n k h g * entry n (k+h) = entry n (k+h+g) := h3
      _ = c * entry m (l+h+g) := s₂
      _ = c * (block m l h g * entry m (l+h)) := by rw [h4]
      _ = block m l h g * entry n (k+h) := by rw [s₁]; ring
  obtain ⟨rfl,rfl⟩ := coordinate_rigidity hh hg hn hm fst snd
  refine ⟨rfl,rfl, ?_⟩
  exact (mul_left_inj' (ne_of_gt en)).mp (by simpa using s₀.symm)

private theorem choose_strict_row {n m k : ℕ} (hk : 0 < k) (kn : k ≤ n) (nm : n < m) :
    n.choose k < m.choose k := by
  obtain ⟨a,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hk)
  have pos := Nat.choose_pos (n:=n) (k:=a) (by omega)
  have s : n.choose (a+1) < (n+1).choose (a+1) := by rw [Nat.choose_succ_succ]; simp only [Nat.succ_eq_add_one]; omega
  exact s.trans_le (Nat.choose_le_choose _ nm)

private theorem choose_strict_left {n k l : ℕ} (kl : k < l) (hl : l ≤ n/2) :
    n.choose k < n.choose l := by
  suffices ∀ u, k < u → u ≤ n/2 → n.choose k < n.choose u by exact this l kl hl
  intro u
  induction u with
  | zero => omega
  | succ u ih =>
    intro ku hu
    have q : n.choose u * (u+1) < n.choose u * (n-u) :=
      Nat.mul_lt_mul_of_pos_left (by omega) (Nat.choose_pos (by omega))
    rw [← Nat.choose_succ_right_eq] at q
    have adv : n.choose u < n.choose (u+1) := Nat.lt_of_mul_lt_mul_right q
    rcases lt_or_eq_of_le (Nat.lt_succ_iff.mp ku) with lt|eq
    · exact (ih lt (by omega)).trans adv
    · simpa [eq] using adv

private theorem common_entry_crossed {n m k l : ℕ} (nm : n<m)
    (hk : 0 < k) (kn : k ≤ n/2) (lm : l ≤ m/2) (eq : entry n k = entry m l) : l<k := by
  by_contra! bad
  have incr := choose_strict_row hk (by omega : k≤n) nm
  have cols : m.choose k ≤ m.choose l := by
    rcases lt_or_eq_of_le bad with a|b
    · exact (choose_strict_left a lm).le
    · simp [b]
  have abs : n.choose k < m.choose l := incr.trans_le cols
  unfold entry at eq
  exact (Nat.ne_of_lt abs) (by exact_mod_cast eq)

private theorem forward_strict {n m k l h : ℕ} (nm : n<m) (lk : l≤k)
    (hh : 0<h) (hn : k+h≤n) : block n k 0 h < block m l 0 h := by
  apply prod_lt_prod_of_nonempty
  · intro t ht
    apply step_pos
    have := mem_range.mp ht
    omega
  · intro t ht
    unfold step
    apply sub_lt_sub_right
    apply (div_lt_div_iff₀ (by positivity) (by positivity)).2
    have dn : (n:ℚ) < m := by exact_mod_cast nm
    have dk : (l:ℚ) ≤ k := by exact_mod_cast lk
    have a : (0:ℚ)<(l:ℚ)+(↑(0+t):ℚ)+1 := by positivity
    have b : (0:ℚ)≤(m:ℚ)+1 := by positivity
    nlinarith only [mul_pos (sub_pos.2 dn) a, mul_nonneg (sub_nonneg.2 dk) b]
  · exact nonempty_range hh

/-- Unlike proportional triples, two raw entries suffice at a known gap if both starting
ranks are positive and lie in their respective lower halves. The endpoints can pass the middle. -/
theorem two_raw_identifiability {n m k l h : ℕ} (hh : 0<h)
    (hk : 0<k) (hl : 0<l) (kn : k≤n/2) (lm : l≤m/2)
    (kn' : k+h≤n) (lm' : l+h≤m)
    (a : entry n k = entry m l) (b : entry n (k+h) = entry m (l+h)) :
    n=m ∧ k=l := by
  have hn := block_entry n k 0 h (by omega)
  have hm := block_entry m l 0 h (by omega)
  simp only [Nat.add_zero] at hn hm
  have e := entry_pos (k:=l) (n:=m) (by omega)
  have growth : block n k 0 h = block m l 0 h := by
    apply (mul_left_inj' (ne_of_gt e)).mp
    rw [←a,hn,b, a,hm]
  have rows : n=m := by
    rcases lt_trichotomy n m with nm|eq|mn
    · exact False.elim ((ne_of_lt (forward_strict nm (common_entry_crossed nm hk kn lm a).le hh kn')) growth)
    · exact eq
    · exact False.elim ((ne_of_lt (forward_strict mn (common_entry_crossed mn hl lm kn a.symm).le hh lm')) growth.symm)
  subst m
  refine ⟨rfl, ?_⟩
  rcases lt_trichotomy k l with kl|eq|lk
  · exact False.elim (Nat.ne_of_lt (choose_strict_left kl lm) (by unfold entry at a; exact_mod_cast a))
  · exact eq
  · exact False.elim (Nat.ne_of_lt (choose_strict_left lk kn) (by unfold entry at a; exact_mod_cast a.symm))


private theorem two_raw_left {n m k l h : ℕ} (hh : 0<h)
    (kn : k≤n/2) (lm : l≤m/2) (kn' : k+h≤n) (lm' : l+h≤m)
    (a : entry n k = entry m l) (b : entry n (k+h) = entry m (l+h)) :
    n=m ∧ k=l := by
  by_cases hk : k=0
  · subst k
    have one : m.choose l=1 := by
      unfold entry at a
      simpa using (show m.choose l = n.choose 0 from by exact_mod_cast a.symm)
    have zl : l=0 := by rcases Nat.choose_eq_one_iff.mp one with z|z <;> omega
    subst l
    simp only [Nat.zero_add] at b
    unfold entry at b
    have eq : n.choose h=m.choose h := by exact_mod_cast b
    refine ⟨?_,rfl⟩
    rcases lt_trichotomy n m with lt|same|gt
    · exact False.elim ((Nat.ne_of_lt (choose_strict_row hh (by omega) lt)) eq)
    · exact same
    · exact False.elim ((Nat.ne_of_lt (choose_strict_row hh (by omega) gt)) eq.symm)
  · have pk : 0<k := by omega
    have pl : 0<l := by
      by_contra! ll
      have zl : l=0 := by omega
      subst l
      unfold entry at a
      have one : n.choose k=1 := by
        simpa using (show n.choose k=m.choose 0 from by exact_mod_cast a)
      rcases Nat.choose_eq_one_iff.mp one with z|z <;> omega
    exact two_raw_identifiability hh pk pl kn lm kn' lm' a b

private theorem left_of_ascending {n k h : ℕ} (hh : 0<h) (bound : k+h≤n)
    (asc : entry n k ≤ entry n (k+h)) : k≤n/2 := by
  by_contra! right
  have down := choose_strict_left (n:=n) (k:=n-(k+h)) (l:=n-k) (by omega) (by omega)
  rw [Nat.choose_symm bound, Nat.choose_symm (by omega : k≤n)] at down
  unfold entry at asc
  exact (Nat.not_le_of_lt down) (by exact_mod_cast asc)

/-- Two exact (unscaled) Boolean layer sizes at one prescribed positive forward distance
determine row and column, including endpoints and either half. -/
theorem two_raw_all {n m k l h : ℕ} (hh : 0<h) (kn : k+h≤n) (lm : l+h≤m)
    (a : entry n k=entry m l) (b : entry n (k+h)=entry m (l+h)) : n=m ∧ k=l := by
  rcases le_total (entry n k) (entry n (k+h)) with asc|desc
  · exact two_raw_left hh (left_of_ascending hh kn asc)
      (left_of_ascending hh lm (by rwa [←a,←b])) kn lm a b
  · let kk := n-(k+h)
    let ll := m-(l+h)
    have ek : entry n kk=entry n (k+h) := by
      unfold entry kk
      rw [Nat.choose_symm kn]
    have el : entry m ll=entry m (l+h) := by
      unfold entry ll
      rw [Nat.choose_symm lm]
    have fk : entry n (kk+h)=entry n k := by
      have ix : kk+h=n-k := by dsimp [kk]; omega
      rw [ix]; unfold entry; rw [Nat.choose_symm (by omega : k≤n)]
    have fl : entry m (ll+h)=entry m l := by
      have ix : ll+h=m-l := by dsimp [ll]; omega
      rw [ix]; unfold entry; rw [Nat.choose_symm (by omega : l≤m)]
    have bk : kk+h≤n := by dsimp [kk]; omega
    have bl : ll+h≤m := by dsimp [ll]; omega
    obtain ⟨r₁,r₂⟩ := two_raw_left hh
      (left_of_ascending hh bk (by rwa [ek,fk]))
      (left_of_ascending hh bl (by rwa [el,fl,←a,←b]))
      bk bl (by rwa [ek,el]) (by rwa [fk,fl])
    dsimp [kk,ll] at r₂
    exact ⟨r₁,by omega⟩

#print axioms Windmill.PascalProfiles.two_raw_all
#print axioms Windmill.PascalProfiles.two_raw_identifiability

#print axioms Windmill.PascalProfiles.block_entry
#print axioms Windmill.PascalProfiles.separated_blocks
#print axioms Windmill.PascalProfiles.coordinate_rigidity
#print axioms Windmill.PascalProfiles.three_sample_identifiability
end Windmill.PascalProfiles