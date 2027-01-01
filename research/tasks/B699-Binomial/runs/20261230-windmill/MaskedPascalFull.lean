import MaskedPascal
set_option autoImplicit false
open Windmill.PascalProfiles
namespace Windmill.MaskedPascal

private def fld (n i : ℕ) := min i (n-(i+1))

private theorem fld_half {n i : ℕ} (hi : i<n) : 2*fld n i≤n := by
  unfold fld; omega

theorem Pair.reflect {n i m k : ℕ} {c : ℚ} (p : Pair n i m k c)
    (hi : i<n) (hk : k<m) : Pair n (n-(i+1)) m (m-(k+1)) c := by
  constructor
  · simpa [entry,Nat.choose_symm (by omega : i+1≤n),Nat.choose_symm (by omega : k+1≤m)] using
      (show entry n (i+1)=c*entry m (k+1) from p.next)
  · rw [show n-(i+1)+1=n-i by omega,show m-(k+1)+1=m-k by omega]
    unfold entry; rw [Nat.choose_symm hi.le,Nat.choose_symm hk.le]; exact p.first

private theorem Pair.folded {n i m k : ℕ} {c : ℚ} (p : Pair n i m k c)
    (hi : i<n) (hk : k<m) : Pair n (fld n i) m (fld m k) c := by
  have a := p.anchor hi hk
  have d : 2*(i+1)≤n+1 ↔ 2*(k+1)≤m+1 := by
    have e : (2*(i+1))*(m+1)=(2*(k+1))*(n+1) := by rw [Nat.mul_assoc,a,Nat.mul_assoc]
    constructor
    · intro z
      apply Nat.le_of_mul_le_mul_right (c:=n+1) _ (by omega)
      rw [←e]
      simpa [Nat.mul_comm] using Nat.mul_le_mul_right (m+1) z
    · intro z
      apply Nat.le_of_mul_le_mul_right (c:=m+1) _ (by omega)
      rw [e]
      simpa [Nat.mul_comm] using Nat.mul_le_mul_right (n+1) z
  by_cases h : 2*(i+1)≤n+1
  · have hh:=d.mp h
    simpa [fld,min_eq_left (by omega : i≤n-(i+1)),min_eq_left (by omega : k≤m-(k+1))] using p
  · have hh:=mt d.mpr h
    simpa [fld,min_eq_right (by omega : n-(i+1)≤i),min_eq_right (by omega : m-(k+1)≤k)] using p.reflect hi hk

private theorem order_sync {n m i j k l : ℕ} (aa : (i+1)*(m+1)=(k+1)*(n+1))
    (bb : (j+1)*(m+1)=(l+1)*(n+1)) : i<j ↔ k<l := by
  constructor
  · intro ij
    have s:=Nat.mul_lt_mul_of_pos_right (by omega : i+1<j+1) (by omega : 0<m+1)
    rw [aa,bb] at s
    have:=Nat.lt_of_mul_lt_mul_right s
    omega
  · intro kl
    have s:=Nat.mul_lt_mul_of_pos_right (by omega : k+1<l+1) (by omega : 0<n+1)
    rw [←aa,←bb] at s
    have:=Nat.lt_of_mul_lt_mul_right s
    omega

/-- The only possible ambiguity for a projectively matched four-entry packet consists
of the two pairs being reflections of each other in each row. -/
theorem full_dichotomy {n m i j k l : ℕ} {c : ℚ} (ij : i<j) (kl : k<l)
    (jn : j<n) (lm : l<m) (aa : Pair n i m k c) (bb : Pair n j m l c) :
    (n=m ∧ i=k ∧ j=l ∧ c=1) ∨ (i+j+1=n ∧ k+l+1=m) := by
  have a:=aa.folded (by omega) (by omega)
  have b:=bb.folded jn lm
  have fin (x v : ℕ) (h : v<x) : fld x v<x := by unfold fld; omega
  have as:=a.anchor (fin n i (by omega)) (fin m k (by omega))
  have bs:=b.anchor (fin n j jn) (fin m l lm)
  have same : n=m → n=m ∧ i=k ∧ j=l ∧ c=1 := by
    rintro rfl
    have ea:=Nat.eq_of_mul_eq_mul_right (by omega : 0<n+1) (aa.anchor (by omega) (by omega))
    have eb:=Nat.eq_of_mul_eq_mul_right (by omega : 0<n+1) (bb.anchor (by omega) (by omega))
    obtain rfl : i=k := by omega
    obtain rfl : j=l := by omega
    refine ⟨rfl,rfl,rfl,?_⟩
    exact (mul_left_inj' (ne_of_gt (entry_pos (n:=n) (k:=i) (by omega)))).mp (by simpa using aa.first.symm)
  rcases lt_trichotomy (fld n i) (fld n j) with lt|eq|gt
  · have o:=(order_sync as bs).mp lt
    exact Or.inl (same (lower_half lt o (fld_half jn) (fld_half lm) a b).1)
  · have eq' : fld m k = fld m l := by
      have s:=order_sync as bs
      have t:=order_sync bs as
      omega
    unfold fld at eq eq'
    exact Or.inr ⟨by omega,by omega⟩
  · have o:=(order_sync bs as).mp gt
    exact Or.inl (same (lower_half gt o (fld_half (by omega)) (fld_half (by omega)) b a).1)

private theorem pair_of_anchor {n m i k : ℕ} (hn : i<n) (hm : k<m)
    (ha : (i+1)*(m+1)=(k+1)*(n+1)) :
    Pair n i m k (entry n i / entry m k) := by
  have ep:=entry_pos hn.le
  have fp:=entry_pos hm.le
  have p : PascalSeparation.prob n i = PascalSeparation.prob m k := by
    rw [PascalSeparation.prob_eq_grid hn.le,PascalSeparation.prob_eq_grid hm.le]
    simp [PascalSeparation.grid]
    apply (div_eq_div_iff (by positivity) (by positivity)).mpr
    exact_mod_cast ha
  change entry n i / (entry n i + entry n (i+1)) = entry m k / (entry m k + entry m (k+1)) at p
  have xp:=entry_pos (n:=n) (k:=i+1) (by omega)
  have yp:=entry_pos (n:=m) (k:=k+1) (by omega)
  have q:=(div_eq_div_iff (ne_of_gt (add_pos ep xp)) (ne_of_gt (add_pos fp yp))).mp p
  constructor
  · field_simp [ne_of_gt fp]
  · field_simp [ne_of_gt fp]; nlinarith only [q]

/-- Complete single-row or mirror-pair classification, including sufficiency of the
one proportionality condition on the exceptional locus. -/
theorem full_iff {n m i j k l : ℕ} (ij : i<j) (kl : k<l) (jn : j<n) (lm : l<m) :
    (∃ c : ℚ, Pair n i m k c ∧ Pair n j m l c) ↔
      (n=m ∧ i=k ∧ j=l) ∨ (i+j+1=n ∧ k+l+1=m ∧ (i+1)*(m+1)=(k+1)*(n+1)) := by
  constructor
  · rintro ⟨c,a,b⟩
    rcases full_dichotomy ij kl jn lm a b with ⟨h,s,t,_⟩|⟨s,t⟩
    · exact Or.inl ⟨h,s,t⟩
    · exact Or.inr ⟨s,t,a.anchor (by omega) (by omega)⟩
  · rintro (⟨rfl,rfl,rfl⟩|⟨nr,mr,h⟩)
    · exact ⟨1,⟨by simp,by simp⟩,⟨by simp,by simp⟩⟩
    · have a:=pair_of_anchor (by omega : i<n) (by omega : k<m) h
      refine ⟨_,a,?_⟩
      simpa [show n-(i+1)=j by omega,show m-(k+1)=l by omega] using a.reflect (by omega) (by omega)

#print axioms Pair.reflect
#print axioms full_dichotomy
#print axioms full_iff
end Windmill.MaskedPascal