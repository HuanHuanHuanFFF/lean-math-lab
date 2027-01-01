import PascalProfiles
import PascalSeparation
set_option autoImplicit false
open Windmill.PascalProfiles
open Finset
open scoped BigOperators
namespace Windmill.MaskedPascal
/-- Two adjacent entries, seen at the same scale as the rest of the packet. -/
structure Pair (n i m k : ℕ) (c : ℚ) : Prop where
  first : entry n i = c*entry m k
  next : entry n (i+1) = c*entry m (k+1)

theorem Pair.positive {n i m k : ℕ} {c : ℚ} (p : Pair n i m k c) (hi : i≤n)
    (hk : k≤m) : 0<c := by
  have h:=entry_pos hi
  rw [p.first] at h
  exact (mul_pos_iff_of_pos_right (entry_pos hk)).mp h

theorem Pair.flip {n i m k : ℕ} {c : ℚ} (p : Pair n i m k c) (hc : c≠0) :
    Pair m k n i c⁻¹ := by
  constructor
  · rw [p.first]; field_simp
  · rw [p.next]; field_simp

/-- An equality of adjacent samples fixes (i+1)/(n+1), not the unknown separation. -/
theorem Pair.anchor {n i m k : ℕ} {c : ℚ} (p : Pair n i m k c)
    (hi : i<n) (hk : k<m) : (i+1)*(m+1)=(k+1)*(n+1) := by
  have hp : PascalSeparation.prob n i = PascalSeparation.prob m k := by
    change entry n i / (entry n i + entry n (i+1)) =
      entry m k / (entry m k + entry m (k+1))
    rw [p.first,p.next,←mul_add]
    field_simp [ne_of_gt (p.positive hi.le hk.le)]
  rw [PascalSeparation.prob_eq_grid hi.le,PascalSeparation.prob_eq_grid hk.le] at hp
  simp [PascalSeparation.grid] at hp
  have cross := (div_eq_div_iff (by positivity : (n:ℚ)+1≠0) (by positivity : (m:ℚ)+1≠0)).mp hp
  exact_mod_cast cross

private theorem gap_increases {n m i j k l : ℕ} (nm : n<m) (ij : i<j) (kl : k<l)
    (a : (i+1)*(m+1)=(k+1)*(n+1)) (b : (j+1)*(m+1)=(l+1)*(n+1)) :
    j-i<l-k := by
  have e : (j-i)*(m+1)=(l-k)*(n+1) := by
    have z : (j-i)+(i+1)=j+1 := by omega
    have w : (l-k)+(k+1)=l+1 := by omega
    rw [←z,←w,Nat.add_mul (j-i) (i+1),Nat.add_mul (l-k) (k+1),a] at b; omega
  have s : (j-i)*(n+1)<(j-i)*(m+1) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  rw [e] at s
  exact Nat.lt_of_mul_lt_mul_right s

private theorem step_comparison {n m i k : ℕ} (nm : n<m)
    (a : (i+1)*(m+1)=(k+1)*(n+1)) (t : ℕ) : step n i t ≤ step m k t := by
  have a' : ((i:ℚ)+1)*(m+1) = ((k:ℚ)+1)*(n+1) := by exact_mod_cast a
  have nm' : (n:ℚ)<m := by exact_mod_cast nm
  unfold step
  apply sub_le_sub_right
  apply (div_le_div_iff₀ (by positivity) (by positivity)).2
  nlinarith only [mul_nonneg (sub_nonneg.mpr nm'.le) (Nat.cast_nonneg t : 0 ≤ (t:ℚ)), a']

private theorem growing {m k t : ℕ} (h : 2*(k+t)+1<m) : 1<step m k t := by
  unfold step
  have hh : 2*((k:ℚ)+t)+1<m := by exact_mod_cast h
  have e : (2:ℚ)<((m:ℚ)+1)/(k+t+1) := (lt_div_iff₀ (by positivity)).2 (by linarith)
  linarith

private theorem prefix_le {n m i k h : ℕ} (nm : n<m) (lim : i+h≤n)
    (a : (i+1)*(m+1)=(k+1)*(n+1)) : block n i 0 h ≤ block m k 0 h := by
  unfold block
  apply prod_le_prod
  · intro t ht; simp only [Nat.zero_add]; apply le_of_lt; apply step_pos
    have := mem_range.mp ht; omega
  · intro t ht; simp [step_comparison nm a]

private theorem grow_tail {m k h g : ℕ} (hgap : h<g) (hal : 2*(k+g)≤m) :
    block m k 0 h < block m k 0 g := by
  induction g with
  | zero => omega
  | succ g ih =>
    have lim : 2*(k+g)+1<m := by omega
    have le : block m k 0 h ≤ block m k 0 g := by
      rcases lt_or_eq_of_le (Nat.le_of_lt_succ hgap) with z|z
      · exact (ih z (by omega)).le
      · rw [z]
    have pos : 0 < block m k 0 g := by
      unfold block; apply prod_pos; intro t ht; apply step_pos
      have := mem_range.mp ht; omega
    refine le.trans_lt ?_
    unfold block
    rw [prod_range_succ,Nat.zero_add]
    exact lt_mul_of_one_lt_right pos (growing lim)

private theorem blocks_equal {n m i j k l : ℕ} {c : ℚ} (ij : i<j) (kl : k<l)
    (jn : j≤n) (lm : l≤m) (a : Pair n i m k c) (b : Pair n j m l c) :
    block n i 0 (j-i)=block m k 0 (l-k) := by
  have s:=block_entry n i 0 (j-i) (by omega)
  have t:=block_entry m k 0 (l-k) (by omega)
  simp only [Nat.add_zero, Nat.add_sub_of_le ij.le, Nat.add_sub_of_le kl.le] at s t
  have e : entry n i ≠ 0 := ne_of_gt (entry_pos (by omega))
  apply (mul_left_inj' e).mp
  calc
    _=entry n j := s
    _=c*entry m l := b.first
    _=c*(block m k 0 (l-k)*entry m k) := by rw [t]
    _=_ := by rw [a.first]; ring

private theorem larger_impossible {n m i j k l : ℕ} {c : ℚ} (nm : n<m)
    (ij : i<j) (kl : k<l) (jn : j<n) (lm : l<m) (hl : 2*l≤m)
    (a : Pair n i m k c) (b : Pair n j m l c) : False := by
  have x:=a.anchor (by omega) (by omega)
  have y:=b.anchor jn lm
  have gap:=gap_increases nm ij kl x y
  have pref:=prefix_le (h:=j-i) nm (by omega) x
  have tail:=grow_tail (m:=m) (k:=k) gap (by omega)
  exact (ne_of_lt (pref.trans_lt tail)) (blocks_equal ij kl jn.le lm.le a b)

/-- Two adjacent pairs from arbitrary unknown locations inside a lower half, at one
unknown common scale, uniquely identify both locations and the original row. -/
theorem lower_half {n m i j k l : ℕ} {c : ℚ} (ij : i<j) (kl : k<l)
    (hj : 2*j≤n) (hl : 2*l≤m) (a : Pair n i m k c) (b : Pair n j m l c) :
    n=m ∧ i=k ∧ j=l ∧ c=1 := by
  have jn : j<n := by omega
  have lm : l<m := by omega
  have hc := ne_of_gt (a.positive (by omega) (by omega))
  have en : n=m := by
    rcases lt_trichotomy n m with nm|eq|mn
    · exact False.elim (larger_impossible nm ij kl jn lm hl a b)
    · exact eq
    · exact False.elim (larger_impossible mn kl ij lm jn hj (a.flip hc) (b.flip hc))
  subst m
  have ea:=Nat.eq_of_mul_eq_mul_right (by omega : 0<n+1) (a.anchor (by omega) (by omega))
  have eb:=Nat.eq_of_mul_eq_mul_right (by omega : 0<n+1) (b.anchor (by omega) (by omega))
  obtain rfl : i=k := by omega
  obtain rfl : j=l := by omega
  refine ⟨rfl,rfl,rfl,?_⟩
  exact (mul_left_inj' (ne_of_gt (entry_pos (n:=n) (k:=i) (by omega)))).mp (by simpa using a.first.symm)

#print axioms lower_half
end Windmill.MaskedPascal