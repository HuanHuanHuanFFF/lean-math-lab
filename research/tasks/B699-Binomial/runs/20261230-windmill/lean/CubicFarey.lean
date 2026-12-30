import FiveSlopes

namespace Windmill699

theorem cubic_tame {x : ℕ} (hn : ¬4∣x) : Tame 2 x := by
  intro p hp h2
  rintro ⟨e,he,hd⟩
  have hh : p=2 := by have := hp.two_le; omega
  subst p
  have he2 : 2≤e := by by_contra! h; interval_cases e <;> simp_all
  exact hn ((pow_dvd_pow 2 he2).trans hd)

theorem cubic_tame_den {n j : ℕ} (hbad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (hn : ¬4∣n) : n∣6*j := by
  have h := row_zero_general (C:=smallLCM 2) (by decide : 0<3) hbad hj (by omega)
    (fun _ _ hp hpi hd ↦ tame_power (cubic_tame hn) hp (by omega) hd)
  have hC : edgeCost 3*smallLCM 2=6 := by decide
  rwa [hC] at h

theorem cubic_common {n j a b m t : ℕ} (bad : ¬Good n 3 j) (hj : 3<j)
    (hjn : j≤n) (h0 : 0<t) (hs : t≤2) (hn : n=b*m) (hm : j=a*m)
    (ht : ¬4∣n-t) : n-t ∣ 6*a*((b-a)*(b-2*a)) := by
  have hC : edgeCost 3*smallLCM 2=6 := by decide
  rw [←hC]
  apply tame_cell_dvd bad hj hjn h0 (by omega) hn hm (cubic_tame ht)
  intro p e r hp hi hr hrt _ h
  by_cases he : r=t
  · subst r
    have c : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr
      (fun hd ↦ (not_lt_of_ge (Nat.le_of_dvd h0 hd)) (by omega))).pow_left e
    exact dvd_mul_of_dvd_left (h.cancel_right_of_coprime c).symm.dvd' _
  obtain ⟨rfl,rfl⟩ : r=1 ∧ t=2 := by omega
  have heq : b ≡ 2*a [MOD p^e] := by simpa [Nat.mul_comm] using h
  exact dvd_mul_of_dvd_right heq.symm.dvd' _

/-- The first-row endpoint condition, retaining its prime-index exception. -/
theorem cubic_first_dvd {n j : ℕ} (bad : ¬Good n 3 j) (hj : 3<j) (hjN : j≤n)
    (hodd : (n-1).Coprime 2) : n-1∣3*j*(j-1) := by
  have tame := cubic_tame (x:=n-1) (by
    intro q
    have hd := (show 2∣4 by decide).trans q
    exact absurd (hodd ▸ Nat.dvd_gcd hd (dvd_refl 2)) (by decide))
  have H := affine_row_dvd (a:=0) (b:=1) bad hj hjN (by decide : 1<3) tame
  have hform : formsProd 0 1 n j 1=j*(j-1) := by
    simp [formsProd,Finset.prod_range_succ,form,absDiff]
  have hC : edgeCost 3*smallLCM 2=6 := by decide
  rw [hC,hform,show 6*(j*(j-1))=2*(3*j*(j-1)) by ring] at H
  exact hodd.dvd_of_dvd_mul_left H

/-- Passing from the two first-row residues to the central column difference
uses only a polynomial identity; no converse about divisibility is asserted. -/
theorem cubic_middle_congr {n j : ℕ} (hj : 3<j) (hhalf : j≤n/2)
    (h : n-1∣3*j*(j-1)) : 3*(n-2*j)^2 ≡ 3 [MOD n-1] := by
  let d:=n-2*j
  let M:=n-1
  have hn : n ≡ 1 [MOD M] := by
    simpa only [M,Nat.sub_add_cancel (show 1≤n by omega),zero_add] using
       (Nat.modEq_zero_iff_dvd.mpr (dvd_refl (n-1))).add_right 1
  have hz : 3*j*(j-1) ≡ 0 [MOD M] := Nat.modEq_zero_iff_dvd.mpr h
  have hn' := hn.mul_left (12*j)
  have hp := (hn.pow 2).mul_left 3
  have hd : n=d+2*j := (Nat.sub_add_cancel (by omega : 2*j≤n)).symm
  have h1 : j=j-1+1 := (Nat.sub_add_cancel (by omega : 1≤j)).symm
  have id : 3*d^2+12*j*n=3*n^2+4*(3*j*(j-1))+12*j := by
    have ht : j-1+1=j := (Nat.sub_add_cancel (by omega : 1≤j))
    nlinarith only [congrArg (fun x : ℕ ↦ 3*x^2) hd,
      congrArg (fun x : ℕ ↦ 12*j*x) hd,congrArg (fun x : ℕ ↦ 12*j*x) ht]
  have full : 3*d^2+12*j ≡ 3+12*j [MOD M] := by
    calc _ ≡ 3*d^2+12*j*n [MOD M] := by simpa only [Nat.mul_one] using hn'.symm.add_left (3*d^2)
         _ = _ := id
         _ ≡ _ [MOD M] := by simpa only [one_pow,Nat.mul_one,Nat.mul_zero, Nat.add_zero] using
           ((hp.add (hz.mul_left 4)).add_right (12*j))
  exact full.add_right_cancel' _

theorem cubic_noncentral {n j : ℕ} (bad : ¬Good n 3 j) (hj : 3<j) (hhalf : j≤n/2)
    (h4 : 4∣n) : 2≤n-2*j ∧ n≤1+3*(n-2*j)^2 ∧ n≤1+3*j^2 := by
  have odd : (n-1).Coprime 2 := by
    rw [Nat.coprime_comm,Nat.prime_two.coprime_iff_not_dvd]
    omega
  have d := cubic_first_dvd bad hj (by omega) odd
  have e := cubic_middle_congr hj hhalf d
  by_cases h0 : n-2*j=0
  · rw [h0] at e
    have H : n-1∣3 := Nat.modEq_zero_iff_dvd.mp (by simpa using e.symm)
    have := Nat.le_of_dvd (by decide : 0<3) H
    omega
  have hd : 2≤n-2*j := by omega
  have hpos : 0<3*(n-2*j)^2-3 := by
    have hl : 4≤(n-2*j)^2 := Nat.pow_le_pow_left hd 2
    omega
  have hqd := Nat.le_of_dvd hpos e.symm.dvd'
  have small := Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (by decide : 0<3) (by omega)) (by omega)) d
  have hbound := Nat.mul_le_mul_left (3*j) (Nat.sub_le j 1)
  have hg := small.trans hbound
  refine ⟨hd,by omega,?_⟩
  rw [show 3*j*j=3*j^2 by ring] at hg; omega


theorem cubic_first_slope {n j a b m : ℕ} (bad : ¬Good n 3 j) (hj : 3<j) (hjn : j≤n)
    (hn : n=b*m) (hm : j=a*m) (ht : ¬4∣n-1) : n-1∣6*a*(b-a) := by
  have hC : edgeCost 3*smallLCM 2=6 := by decide
  rw [←hC]
  apply tame_cell_dvd bad hj hjn (by decide : 0<1) (by decide) hn hm (cubic_tame ht)
  intro p e r hp hi hr hr' _ h
  obtain rfl : r=1 := by omega
  have hh : b ≡ a [MOD p^e] := by simpa using h
  exact hh.symm.dvd'

/-- Fixed small rows only; check base-p carries at small original primes.
The proof never obtains a prime from an unspecified integer. -/
def cubicSmall (n j : ℕ) : Bool :=
  if j≤3 ∨ n/2<j then true else
  [3,5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97].any fun p =>
    decide (p.Prime ∧ 3≤p) &&
    ([1,2,3,4].any fun e => decide (n%p^e<3%p^e)) &&
    ([1,2,3,4].any fun e => decide (n%p^e<j%p^e))

theorem cubicSmall_sound {n j : ℕ} (hj : 3<j) (hh : j≤n/2) (h : cubicSmall n j=true) : Good n 3 j := by
  have hjn : j≤n := by omega
  change (if j≤3 ∨ n/2<j then true else _)=true at h
  rw [if_neg (by omega : ¬(j≤3 ∨ n/2<j))] at h
  obtain ⟨p,_,q⟩ := List.any_eq_true.mp h
  obtain ⟨q,hF⟩ := Bool.and_eq_true_iff.mp q
  obtain ⟨hP,hE⟩ := Bool.and_eq_true_iff.mp q
  obtain ⟨hp,hi⟩ := of_decide_eq_true hP
  obtain ⟨e,_,qE⟩ := List.any_eq_true.mp hE
  obtain ⟨f,_,qF⟩ := List.any_eq_true.mp hF
  refine ⟨p,hp,hi,?_,?_⟩
  · by_contra hn; exact (Nat.not_le_of_lt (of_decide_eq_true qE)) (block_le hp (by omega : 3≤n) hn)
  · by_contra hn; exact (Nat.not_le_of_lt (of_decide_eq_true qF)) (block_le hp hjn hn)

def cubicTable (n : ℕ) : Bool := checkRange (n/2+1) 6 (cubicSmall n)
theorem cubic_small_range {n j : ℕ} (hn : n≤100) (hj : 3<j) (hh : j≤n/2)
    (hT : checkRange 101 7 cubicTable=true) : Good n 3 j :=
  cubicSmall_sound hj hh (checkRange_sound (checkRange_sound hT (by omega : n<101)) (by omega))

theorem cubic_tame_exclude {n j : ℕ} (hj : 3<j) (hh : j≤n/2)
    (hn : ¬4∣n) (hT : checkRange 101 7 cubicTable=true) : Good n 3 j := by
  by_contra bad
  obtain ⟨k,hk⟩ := cubic_tame_den bad hj hh hn
  have hr : 6*j=k*n := by simpa [Nat.mul_comm n k] using hk
  have hN : 0<n := by omega
  have hk0 : 0<k := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp at hr; omega
  have hcap : k≤3 := by apply Nat.le_of_mul_le_mul_right (c:=n) _ hN; rw [←hr]; omega
  have hs : (n=6*j ∨ n=3*j ∨ n=2*j) := by interval_cases k <;> omega
  have handle (b : ℕ) (hb : b=2 ∨ b=3 ∨ b=6) (H : n=b*j) : n≤100 := by
    by_cases he : 2∣n
    · have row := cubic_first_slope (a:=1) bad hj (by omega) H (show j=1*j by simp)
        (by omega : ¬4∣n-1)
      have hbp : 1<b ∧ b≤6 := by rcases hb with rfl|rfl|rfl <;> decide
      have sz := Nat.le_of_dvd (by omega : 0<6*1*(b-1)) row
      omega
    · obtain rfl : b=3 := by rcases hb with rfl|rfl|rfl <;> omega
      have row := cubic_common (a:=1) bad hj (by omega) (by decide : 0<2) (by decide : 2≤2) H
        (show j=1*j by simp) (by omega : ¬4∣n-2)
      have sz := Nat.le_of_dvd (by decide : 0<6*1*((3-1)*(3-2*1))) row
      omega
  have bound : n≤100 := by
    rcases hs with H|H|H
    · exact handle 6 (by decide) H
    · exact handle 3 (by decide) H
    · exact handle 2 (by decide) H
  exact bad (cubic_small_range bound hj hh hT)

theorem cubic_farey_product {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (h4 : 4∣n) (hn : n=b*m) (hm : j=a*m) :
    (n-1)*(n-2)∣6*a*((b-a)*(b-2*a)) := by
  have h1 := cubic_common bad hj (by omega) (by decide : 0<1) (by decide) hn hm (by omega : ¬4∣n-1)
  have h2 := cubic_common bad hj (by omega) (by decide : 0<2) (by decide) hn hm (by omega : ¬4∣n-2)
  simpa using pair_rows (show 2≤n by omega) (by decide : 1≤2) h1 h2


private theorem four_xy (x y : ℕ) : 4*(x*y)≤(x+y)^2 := by
  have hz : (4:ℤ)*((x:ℤ)*(y:ℤ))≤((x:ℤ)+(y:ℤ))^2 := by nlinarith only [sq_nonneg ((x:ℤ)-(y:ℤ))]
  exact_mod_cast hz

/-- Simultaneous restrictions on any common-scale representation of an
original bad row (in particular on its gcd). The proof is an inequality
on the two original consecutive shifted row factors, not an asymptotic. -/
theorem cubic_gcd_save {n j a b m : ℕ} (bad : ¬Good n 3 j)
    (hj : 3<j) (hh : j≤n/2) (h4 : 4∣n) (hn : n=b*m) (hm : j=a*m) (hbig : 21≤n) :
    m^2≤7*a ∧ m^2≤2*(b-2*a) ∧ m^2≤b := by
  have cen := (cubic_noncentral bad hj hh h4).1
  have hM : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have ha : 0<a := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have h2a : 2*a<b := by
    have hc : (2*a)*m<b*m := by rw [Nat.mul_assoc,←hm,←hn]; omega
    exact Nat.lt_of_mul_lt_mul_right hc
  have D:=cubic_farey_product bad hj hh h4 hn hm
  have hpos : 0<6*a*((b-a)*(b-2*a)) :=
    Nat.mul_pos (Nat.mul_pos (by decide) ha) (Nat.mul_pos (by omega) (by omega))
  have hprod := Nat.le_of_dvd hpos D
  have half : 6*n^2≤7*((n-1)*(n-2)) := by
    have hrep : n=n-21+21 := by omega
    have h1 : n-1=n-21+20 := by omega
    have h2 : n-2=n-21+19 := by omega
    rw [h1,h2]; conv_lhs => rw [hrep]
    nlinarith only [Nat.zero_le (n-21),Nat.zero_le ((n-21)^2)]
  have Q : b^2*m^2≤7*a*((b-a)*(b-2*a)) := by
    apply Nat.le_of_mul_le_mul_left (c:=6) _ (by decide : 0<6)
    calc _ = 6*n^2 := by rw [hn]; ring
         _ ≤ _ := half
         _ ≤ _ := Nat.mul_le_mul_left 7 hprod
         _ = _ := by ring
  have bp : 0<b^2 := pow_pos (by omega) _
  have A : m^2≤7*a := by
    apply Nat.le_of_mul_le_mul_left _ bp
    calc _ ≤ _ := Q
         _ ≤ 7*a*(b*b) := Nat.mul_le_mul_left _ (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _))
         _ = _ := by ring
  have inner : 4*(a*(b-a))≤b^2 := by
    simpa only [show a+(b-a)=b by omega] using four_xy a (b-a)
  have mixed : 8*(a*(b-2*a))≤b^2 := by
    simpa only [show 4*(2*a*(b-2*a))=8*(a*(b-2*a)) by ring, show 2*a+(b-2*a)=b by omega]
      using four_xy (2*a) (b-2*a)
  have B : m^2≤2*(b-2*a) := by
    apply Nat.le_of_mul_le_mul_left _ bp
    calc _ ≤ _ := Q
         _ ≤ 8*a*((b-a)*(b-2*a)) := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right a (by decide : 7≤8))
         _ = 4*(a*(b-a))*(2*(b-2*a)) := by ring
         _ ≤ _ := Nat.mul_le_mul_right _ inner
  have C : m^2≤b := by
    apply Nat.le_of_mul_le_mul_left _ bp
    calc _ ≤ _ := Q
         _ ≤ 8*a*((b-a)*(b-2*a)) := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right a (by decide : 7≤8))
         _ = 8*(a*(b-2*a))*(b-a) := by ring
         _ ≤ _ := Nat.mul_le_mul mixed (Nat.sub_le _ _)
  exact ⟨A,B,C⟩

end Windmill699
