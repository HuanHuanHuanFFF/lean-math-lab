import RowCriterion

namespace Windmill699

/-- A single prime has an excessively large power at this position. -/
def Oversized (s x p : ℕ) : Prop := ∃ e : ℕ, s < p^e ∧ p^e ∣ x

/-- None of the small primes contributes a power bigger than the width. -/
def Tame (s x : ℕ) : Prop := ∀ p, p.Prime → p ≤ s → ¬Oversized s x p

def smallPrimes (s : ℕ) : Finset ℕ := (Finset.range (s+1)).filter Nat.Prime

@[simp] theorem mem_smallPrimes {p s : ℕ} : p ∈ smallPrimes s ↔ p.Prime ∧ p ≤ s := by
  simp [smallPrimes, and_comm]

/-- The same prime can spoil at most one of s+1 consecutive positions,
even if its two claimed powers have different exponents. -/
theorem oversized_unique {s n t u p : ℕ} (hsn : s ≤ n) (ht : t ≤ s) (hu : u ≤ s)
    (htp : Oversized s (n-t) p) (hup : Oversized s (n-u) p) : t=u := by
  obtain ⟨e,hew,het⟩ := htp
  obtain ⟨f,hfw,hfu⟩ := hup
  let d := p^(min e f)
  have hd : s < d := by
    rcases le_total e f with h|h
    · simpa [d,min_eq_left h] using hew
    · simpa [d,min_eq_right h] using hfw
  have hdt : d ∣ n-t := (pow_dvd_pow p (min_le_left e f)).trans het
  have hdu : d ∣ n-u := (pow_dvd_pow p (min_le_right e f)).trans hfu
  rcases lt_trichotomy t u with h|h|h
  · have hc : d ∣ u-t := by
      have hh := Nat.dvd_sub hdt hdu
      rwa [show n-t-(n-u)=u-t by omega] at hh
    have := Nat.le_of_dvd (show 0 < u-t by omega) hc
    omega
  · exact h
  · have hc : d ∣ t-u := by
      have hh := Nat.dvd_sub hdu hdt
      rwa [show n-u-(n-t)=t-u by omega] at hh
    have := Nat.le_of_dvd (show 0 < t-u by omega) hc
    omega

/-- Pigeonhole version with an arbitrary candidate family and arbitrary
blocking primes. Keeping the filters independent enables reuse at even rows. -/
theorem exists_tame_of_card {s n : ℕ} {T P : Finset ℕ} (hsn : s≤n)
    (ht : ∀ t ∈ T, t≤s)
    (hall : ∀ t ∈ T, ∀ p, p.Prime → p≤s → Oversized s (n-t) p → p∈P)
    (hn : P.card < T.card) : ∃ t ∈ T, Tame s (n-t) := by
  classical
  by_contra! h
  have hb (t : ℕ) (hmem : t ∈ T) : ∃ p∈P, Oversized s (n-t) p := by
    have hh := h t hmem
    unfold Tame at hh
    push Not at hh
    obtain ⟨p,hp,hps,hpt⟩ := hh
    exact ⟨p,hall t hmem p hp hps hpt,hpt⟩
  let who (t : ℕ) : ℕ := if hx : t∈T then (hb t hx).choose else 0
  have spec (t : ℕ) (hx : t∈T) : who t∈P ∧ Oversized s (n-t) (who t) := by
    simpa only [who,dif_pos hx] using (hb t hx).choose_spec
  obtain ⟨x,hx,y,hy,hxy,heq⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to hn
      (f:=who) (fun t h ↦ (spec t h).1)
  exact hxy (oversized_unique hsn (ht _ hx) (ht _ hy) (spec _ hx).2 (heq ▸ (spec _ hy).2))

/-- The first m+1 positions contain a tame one. -/
theorem first_tame {s n : ℕ} (hsn : s≤n) (ht : (smallPrimes s).card≤s) :
    ∃ t ≤ (smallPrimes s).card, Tame s (n-t) := by
  let T := Finset.range ((smallPrimes s).card+1)
  obtain ⟨t,hmem,htame⟩ := exists_tame_of_card (T:=T) (P:=smallPrimes s) hsn
      (by intro u hu; have := Finset.mem_range.mp hu; omega)
      (by intro t ht p hp hps _; exact mem_smallPrimes.mpr ⟨hp,hps⟩)
      (by simp [T])
  exact ⟨t,Nat.le_of_lt_succ (Finset.mem_range.mp hmem),htame⟩


/-- Counting 2, then the odd numbers starting at 3. -/
theorem smallPrimes_half (s : ℕ) : (smallPrimes s).card ≤ (s+1)/2 := by
  let code (p : ℕ) := if p=2 then 0 else p/2
  have ht := Finset.card_le_card_of_injOn (s:=smallPrimes s) (t:=Finset.range ((s+1)/2)) code
    (by
      intro p hp
      obtain ⟨hh,hps⟩ := mem_smallPrimes.mp hp
      apply Finset.mem_range.mpr
      rcases hh.eq_two_or_odd with rfl|ho
      · simp [code]; omega
      · have : p≠2 := by omega
        simp [code,this]; omega)
    (by
      intro x hx y hy h
      obtain ⟨px,_⟩ := mem_smallPrimes.mp hx
      obtain ⟨py,_⟩ := mem_smallPrimes.mp hy
      have hxl := px.two_le
      have hyl := py.two_le
      dsimp [code] at h
      rcases px.eq_two_or_odd with rfl|hxodd <;> rcases py.eq_two_or_odd with rfl|hyodd
      all_goals split_ifs at h <;> omega)
  simpa using ht

def permitted (n b k : ℕ) : Finset ℕ := (Finset.range (k+1)).filter fun t => ¬b∣n-t

theorem permitted_large {n b k : ℕ} (hkn : k≤n) :
    k - k/b ≤ (permitted n b k).card := by
  let I := Finset.range (k+1)
  let Z := I.filter fun t => b∣n-t
  have hcount : Z.card ≤ k/b+1 := by
    have h := Finset.card_le_card_of_injOn (s:=Z) (t:=Finset.range (k/b+1)) (fun t=>t/b)
      (by intro x hx; apply Finset.mem_range.mpr; have := Finset.mem_range.mp (Finset.mem_filter.mp hx).1
          exact Nat.lt_succ_of_le (Nat.div_le_div_right (by omega)))
      (by intro x hx y hy hdiv
          obtain ⟨hx,hxd⟩ := Finset.mem_filter.mp hx
          obtain ⟨hy,hyd⟩ := Finset.mem_filter.mp hy
          have hxl := Finset.mem_range.mp hx
          have hyl := Finset.mem_range.mp hy
          have hxm := (Nat.modEq_iff_dvd' (show x≤n by omega)).mpr hxd
          have hym := (Nat.modEq_iff_dvd' (show y≤n by omega)).mpr hyd
          have hrem : x%b=y%b := hxm.trans hym.symm
          have hX := Nat.mod_add_div x b
          have hY := Nat.mod_add_div y b
          change x/b=y/b at hdiv
          rw [hdiv,hrem] at hX
          omega)
    simpa using h
  have hsum : Z.card + (permitted n b k).card = k+1 := by
    simpa [Z,I,permitted] using (Finset.card_filter_add_card_filter_not (s:=I) (fun t=>b∣n-t))
  omega

theorem tame_avoids_of_count {s n b k : ℕ} (hsn : s≤n) (hks : k≤s)
    (hh : (smallPrimes s).card < (permitted n b k).card) :
    ∃ t≤k, ¬b∣n-t ∧ Tame s (n-t) := by
  obtain ⟨t,hmem,ht⟩ := exists_tame_of_card hsn (T:=permitted n b k)
    (by intro u hu; have : u<k+1 := Finset.mem_range.mp (Finset.mem_filter.mp hu).1; omega)
    (by intro t ht p hp hps _; exact mem_smallPrimes.mpr ⟨hp,hps⟩) hh
  obtain ⟨hbt,hnd⟩ := Finset.mem_filter.mp hmem
  exact ⟨t,Nat.le_of_lt_succ (Finset.mem_range.mp hbt),hnd,ht⟩

theorem tame_avoids_of_prime_count {s n b k : ℕ} (hsn : s≤n) (hks : k≤s)
    (hb : b.Prime) (hbs : b≤s) (hs : 0<s)
    (hh : (smallPrimes s).card ≤ (permitted n b k).card) :
    ∃ t≤k, ¬b∣n-t ∧ Tame s (n-t) := by
  have he := Finset.card_erase_add_one (mem_smallPrimes.mpr ⟨hb,hbs⟩)
  obtain ⟨t,hmem,ht⟩ := exists_tame_of_card hsn (T:=permitted n b k) (P:=(smallPrimes s).erase b)
    (by intro u hu; have : u<k+1 := Finset.mem_range.mp (Finset.mem_filter.mp hu).1; omega)
    (by
      intro t hm p hp hps hbig
      refine Finset.mem_erase.mpr ⟨?_,mem_smallPrimes.mpr ⟨hp,hps⟩⟩
      rintro rfl
      obtain ⟨e,he,hd⟩ := hbig
      have hne : e≠0 := by rintro rfl; simp at he; omega
      exact (Finset.mem_filter.mp hm).2 ((dvd_pow_self _ hne).trans hd))
    (by omega)
  obtain ⟨hbt,hnd⟩ := Finset.mem_filter.mp hmem
  exact ⟨t,Nat.le_of_lt_succ (Finset.mem_range.mp hbt),hnd,ht⟩

/-- Simultaneous tame and nonresonant position for an arbitrary modulus b≥2. -/
theorem exists_tame_nonmultiple {s n b : ℕ} (hsn : s≤n) (hs : 0<s) (hb : 2≤b) :
    ∃ t≤s, ¬b∣n-t ∧ Tame s (n-t) := by
  have hc := permitted_large (b:=b) hsn
  have hm := smallPrimes_half s
  by_cases hb2 : b=2
  · subst b
    by_cases h2 : 2≤s
    · apply tame_avoids_of_prime_count hsn le_rfl Nat.prime_two h2 hs
      omega
    · have h1 : s=1 := by omega
      subst s
      apply tame_avoids_of_count hsn le_rfl
      have : (smallPrimes 1).card=0 := by decide
      omega
  · have hb3 : 3≤b := by omega
    have h3 := Nat.div_le_div_left (a:=s) hb3 (by decide : 0<3)
    by_cases hsmall : s≤3
    · interval_cases s
      · apply tame_avoids_of_count hsn le_rfl
        have : (smallPrimes 1).card=0 := by decide
        omega
      · apply tame_avoids_of_count hsn le_rfl; omega
      · by_cases hb3' : b=3
        · subst b
          apply tame_avoids_of_prime_count hsn le_rfl Nat.prime_three le_rfl (by decide)
          omega
        · have hzero : 3/b=0 := Nat.div_eq_of_lt (by omega)
          apply tame_avoids_of_count hsn le_rfl
          omega
    · apply tame_avoids_of_count hsn le_rfl
      omega

/-- For large b the first π(s)+2 positions suffice. -/
theorem exists_tame_nonmultiple_short {s n b : ℕ} (hsn : s≤n) (hs : 0<s)
    (hb : (smallPrimes s).card+2≤b) :
    ∃ t≤(smallPrimes s).card+1, ¬b∣n-t ∧ Tame s (n-t) := by
  have hm := smallPrimes_half s
  have hms : (smallPrimes s).card+1≤s := by
    by_cases h : s=1
    · subst s; decide
    · omega
  have hc := permitted_large (b:=b) (hms.trans hsn)
  have hzero : ((smallPrimes s).card+1)/b=0 := Nat.div_eq_of_lt (by omega)
  apply tame_avoids_of_count hsn hms
  omega

end Windmill699
