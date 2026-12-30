import TameShift
import Mathlib.Algebra.GCDMonoid.Finset

namespace Windmill699

def absDiff (x y : ℕ) := (x-y)+(y-x)
def lineOffset (a b n j : ℕ) := absDiff (b*j) (a*n)
def form (a b n j t r : ℕ) := absDiff (b*(j-r)) (a*(n-t))
def smallLCM (s : ℕ) := (Finset.Icc 1 s).lcm id
def edgeCost (i : ℕ) := if i.Prime then i else 1
def formsProd (a b n j t : ℕ) := ∏ r ∈ Finset.range (t+1), form a b n j t r

theorem smallLCM_pos (s : ℕ) : 0 < smallLCM s := by
  apply Nat.pos_of_ne_zero
  apply Finset.lcm_ne_zero_iff.mpr
  intro x hx
  have := (Finset.mem_Icc.mp hx).1
  exact Nat.ne_of_gt this

theorem edgeCost_pos (i : ℕ) : 0 < edgeCost i := by
  unfold edgeCost
  split
  next h => exact h.pos
  next => decide

theorem form_ne_zero {a b n j t r : ℕ} (hab : a.Coprime b) (hnon : ¬b ∣ n-t) :
    form a b n j t r ≠ 0 := by
  intro h
  unfold form absDiff at h
  have he : b*(j-r)=a*(n-t) := by omega
  apply hnon
  exact hab.symm.dvd_of_dvd_mul_left (he ▸ dvd_mul_right b (j-r))

/-- Both bounds retain the true absolute offset rather than doubling it. -/
theorem form_dist {a b n j t r : ℕ} (hab : a ≤ b) (hr : r ≤ t) (htn : t ≤ n) (hrj : r ≤ j) :
    form a b n j t r ≤ lineOffset a b n j + b*t ∧
    lineOffset a b n j ≤ form a b n j t r + b*t := by
  have hat := Nat.mul_le_mul_right t hab
  have hbr := Nat.mul_le_mul_left b hr
  have hbj := Nat.mul_le_mul_left b hrj
  have han := Nat.mul_le_mul_left a htn
  unfold form lineOffset absDiff
  rw [Nat.mul_sub, Nat.mul_sub]
  omega

/-- A whole prime power from n-t divides some affine form, not just its radical.
The excluded inactive boundary p=i, e=1 is handled separately by edgeCost. -/
theorem power_to_form {n i j a b t p e : ℕ} (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n) (ht : t < i) (hp : p.Prime) (hip : i ≤ p)
    (hactive : i < p^e) (hd : p^e ∣ n-t) :
    ∃ r ≤ t, p^e ∣ form a b n j t r := by
  have htn : t ≤ n := by omega
  have hm : n % p^e=t := by
    calc
      n % p^e = (n-t+t) % p^e := by rw [Nat.sub_add_cancel htn]
      _ = t := by rw [Nat.add_mod,Nat.mod_eq_zero_of_dvd hd,zero_add,Nat.mod_mod,
                    Nat.mod_eq_of_lt (ht.trans hactive)]
  have hleft : p ∣ n.choose i := by
    by_contra hh
    have hle := block_le (e:=e) hp (show i ≤ n by omega) hh
    rw [hm,Nat.mod_eq_of_lt hactive] at hle
    omega
  have hright : ¬p ∣ n.choose j := fun h ↦ hbad ⟨p,hp,hip,hleft,h⟩
  refine ⟨j%p^e, ?_, ?_⟩
  · simpa [hm] using block_le (e:=e) hp hjn hright
  · have hx : p^e ∣ b*(j-j%p^e) := dvd_mul_of_dvd_right (Nat.dvd_sub_mod j) _
    have hy : p^e ∣ a*(n-t) := dvd_mul_of_dvd_right hd _
    exact dvd_add (Nat.dvd_sub hx hy) (Nat.dvd_sub hy hx)

/-- Divisibility with the actual lcm of 1,…,i−1, not a qualitative S-unit bound. -/
theorem affine_row_dvd {n i j t a b : ℕ} (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n) (ht : t < i) (hsafe : Tame (i-1) (n-t)) :
    n-t ∣ edgeCost i * smallLCM (i-1) * formsProd a b n j t := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases h0 : e=0
  · simp [h0]
  by_cases hsmall : p < i
  · have hps : p ≤ i-1 := by omega
    have hle : p^e ≤ i-1 := by
      by_contra! he
      exact hsafe p hp hps ⟨e,he,hd⟩
    have hpos : 0 < p^e := pow_pos hp.pos _
    have hL : p^e ∣ smallLCM (i-1) := Finset.dvd_lcm (f:=id) (Finset.mem_Icc.mpr ⟨hpos,hle⟩)
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hL _) _
  have hip : i ≤ p := by omega
  by_cases ha : i < p^e
  · obtain ⟨r,hr,hrd⟩ := power_to_form (a:=a) (b:=b) hbad hij hjn ht hp hip ha hd
    have hf : form a b n j t r ∣ formsProd a b n j t :=
      Finset.dvd_prod_of_mem _ (Finset.mem_range.mpr (Nat.lt_succ_of_le hr))
    exact dvd_mul_of_dvd_right (hrd.trans hf) _
  · have hpp := Nat.le_of_dvd (pow_pos hp.pos e) (dvd_pow_self p h0)
    have hI : i=p := by omega
    have hE : p^e = i := by omega
    have hec : p^e ∣ edgeCost i := by
      rw [hE,hI]; simp [edgeCost,hp]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left hec _) _

theorem height_at {n i j a b t k : ℕ} (hbad : ¬Good n i j)
    (hij : i < j) (hjn : j ≤ n) (ht : t < i) (hsafe : Tame (i-1) (n-t))
    (hab : a ≤ b) (htk : t ≤ k) (hbase : 1 ≤ b*k+lineOffset a b n j)
    (hpositive : ∀ r ≤ t, form a b n j t r ≠ 0) :
    n ≤ k + edgeCost i * smallLCM (i-1) * (b*k+lineOffset a b n j)^(k+1) := by
  have hprod : 0 < formsProd a b n j t := by
    unfold formsProd
    exact Finset.prod_pos fun r hr ↦ Nat.pos_of_ne_zero
      (hpositive _ (Nat.le_of_lt_succ (Finset.mem_range.mp hr)))
  have hl := Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (edgeCost_pos i) (smallLCM_pos _)) hprod)
               (affine_row_dvd (a:=a) (b:=b) hbad hij hjn ht hsafe)
  have hm : formsProd a b n j t ≤ (b*k+lineOffset a b n j)^(k+1) := by
    calc
      formsProd a b n j t ≤ ∏ _r ∈ Finset.range (t+1), (b*k+lineOffset a b n j) := by
        apply Finset.prod_le_prod'
        intro r hr
        have hrt : r ≤ t := Nat.le_of_lt_succ (Finset.mem_range.mp hr)
        have hd := (form_dist (n:=n) (j:=j) hab hrt (by omega) (by omega)).1
        have hk := Nat.mul_le_mul_left b htk
        omega
      _ = (b*k+lineOffset a b n j)^(t+1) := by simp
      _ ≤ (b*k+lineOffset a b n j)^(k+1) := Nat.pow_le_pow_right hbase (by omega)
  have hg := Nat.mul_le_mul_left (edgeCost i * smallLCM (i-1)) hm
  omega


/-- Uniform all-index height for every reduced affine direction.
No bound on n, j, slope or offset is a hypothesis. -/
theorem affine_height {n i j a b : ℕ} (hi : 2 ≤ i) (hij : i < j) (hhalf : j ≤ n/2)
    (hbad : ¬Good n i j) (hab : a ≤ b) (hc : a.Coprime b) (hb : 2 ≤ b) :
    n ≤ (i-1) + edgeCost i * smallLCM (i-1) * (b*(i-1)+lineOffset a b n j)^i := by
  have hsn : i-1 ≤ n := by omega
  obtain ⟨t,ht,hnot,htame⟩ := exists_tame_nonmultiple hsn (by omega) hb
  have hmul := Nat.mul_pos (show 0 < b by omega) (show 0 < i-1 by omega)
  have hh := height_at (a:=a) (b:=b) hbad hij (by omega) (by omega) htame hab ht
      (by omega) (fun _ _ => form_ne_zero hc hnot)
  rwa [Nat.sub_add_cancel (show 1 ≤ i by omega)] at hh

/-- The exponent is π(i−1)+2 for a large denominator. -/
theorem affine_height_short {n i j a b : ℕ} (hi : 2 ≤ i) (hij : i < j) (hhalf : j ≤ n/2)
    (hbad : ¬Good n i j) (hab : a ≤ b) (hc : a.Coprime b)
    (hb : (smallPrimes (i-1)).card+2 ≤ b) :
    let k := (smallPrimes (i-1)).card+1
    n ≤ k + edgeCost i * smallLCM (i-1) * (b*k+lineOffset a b n j)^(k+1) := by
  dsimp only
  obtain ⟨t,ht,hnot,htame⟩ := exists_tame_nonmultiple_short
      (s:=i-1) (n:=n) (by omega) (by omega) hb
  have hm := smallPrimes_half (i-1)
  have hms : (smallPrimes (i-1)).card+1 ≤ i-1 := by
    by_cases h : i=2
    · subst i; decide
    · omega
  have hmul : 0 < b*((smallPrimes (i-1)).card+1) := Nat.mul_pos (by omega) (by omega)
  exact height_at hbad hij (by omega) (by omega) htame hab ht
      (by omega) (fun _ _ => form_ne_zero hc hnot)

/-- Every offset exceeding bπ(i−1) has the still lower exponent π(i−1)+1.
This form does not even require the slope to be reduced. -/
theorem affine_height_offset {n i j a b : ℕ} (hi : 2 ≤ i) (hij : i < j) (hhalf : j ≤ n/2)
    (hbad : ¬Good n i j) (hab : a ≤ b)
    (hoff : b*(smallPrimes (i-1)).card < lineOffset a b n j) :
    let k := (smallPrimes (i-1)).card
    n ≤ k + edgeCost i * smallLCM (i-1) * (b*k+lineOffset a b n j)^(k+1) := by
  dsimp only
  have hsn : i-1 ≤ n := by omega
  have hm := smallPrimes_half (i-1)
  have hms : (smallPrimes (i-1)).card ≤ i-1 := by omega
  obtain ⟨t,ht,htame⟩ := first_tame hsn hms
  apply height_at hbad hij (by omega) (by omega) htame hab ht (by omega)
  intro r hr he
  have hcum := (form_dist (n:=n) (j:=j) hab hr (by omega) (by omega)).2
  have hbt := Nat.mul_le_mul_left b ht
  omega

#print axioms affine_height
#print axioms affine_height_short
#print axioms affine_height_offset

end Windmill699
