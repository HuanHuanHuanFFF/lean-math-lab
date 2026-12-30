import FourHeight

namespace Windmill699

/-- A fixed affine direction is incompatible with a bad quartic pair.
Only a fixed small polynomial is evaluated, not arbitrary prime factors. -/
theorem quartic_fixed_three_direction {n j : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (dir : n+2=3*j) (n4 : 4∣n) : False := by
  have tab : checkRange 36 6 (fun r=>decide (4∣r ∧ r%3=1 → FourSafe (r+34)))=true := by decide +kernel
  have rr4 : 4∣n%36 := by omega
  have rr3 : (n%36)%3=1 := by omega
  have s := (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<36)))) ⟨rr4,rr3⟩
  have z : n ≡ n%36+36 [MOD 36] := by simp [Nat.ModEq]
  have y := z.sub_right (by omega : 2≤n) (by omega : 2≤n%36+36)
  have hs : FourSafe (n-2) := (four_congr y).mpr s
  have d:=affine_row_dvd (a:=1) (b:=3) bad hj (by omega) (by decide : 2<4) (four_tame hs)
  have f (r e : ℕ) (hr : r≤2) (H : e=if r=0 then 4 else if r=1 then 1 else 2) :
      form 1 3 n j 2 r=e := by
    interval_cases r <;> simp [form,absDiff] at H ⊢ <;> omega
  have V : formsProd 1 3 n j 2=8 := by
    simp only [formsProd,Finset.prod_range_succ,Finset.prod_range_zero]
    rw [f 0 4 (by decide) (by decide),f 1 1 (by decide) (by decide),f 2 2 (by decide) (by decide)]
    decide
  rw [V,show edgeCost 4*smallLCM (4-1)=6 by decide] at d
  have q := Nat.le_of_dvd (by decide : 0<6*8) d
  exact bad (quart_small_range (by omega) hj hh)

/-- A safe first positive row cannot lack all common rough primes with
the column in a hypothetical bad quartic pair. The assumption is local. -/
theorem quartic_first_row_obstruction {n j : ℕ} (bad : ¬Good n 4 j)
    (hj : 4<j) (hh : j≤n/2) (hs : FourSafe (n-1))
    (cop : (part4 (n-1)).Coprime j) : False := by
  have h := affine_row_dvd (a:=0) (b:=1) bad hj (by omega) (by decide : 1<4) (four_tame hs)
  have f : formsProd 0 1 n j 1=j*(j-1) := by simp [formsProd,Finset.prod_range_succ,form,absDiff]
  rw [f,show edgeCost 4*smallLCM (4-1)=6 by decide] at h
  let g:=(n-1).gcd 6
  let u:=part4 (n-1)
  have ug : g*u=n-1 := (part4_spec hs).1
  have ud : u∣n-1 := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have uc : u.Coprime 6 := (part4_spec hs).2
  have last : u∣j-1 := cop.dvd_of_dvd_mul_left (uc.dvd_of_dvd_mul_left (ud.trans h))
  have w : n-1∣g*(j-1) := ug ▸ Nat.mul_dvd_mul_left g last
  have gd : g∣6:=Nat.gcd_dvd_right _ _
  have gp : 0<g:=Nat.gcd_pos_of_pos_right _ (by decide)
  have gg : g≤6 := Nat.le_of_dvd (by decide) gd
  have sz := Nat.le_of_dvd (Nat.mul_pos gp (by omega : 0<j-1)) w
  have gt : 2<g := by
    by_contra! h
    have q:=Nat.mul_le_mul_right (j-1) h
    omega
  have g3or6 : g=3 ∨ g=6 := by
    interval_cases g <;> first | decide | norm_num at gd
  have n3 : n%3=1 := by
    have d3 : 3∣g := by rcases g3or6 with e|e <;> rw [e] <;> decide
    have e : 3∣n-1:=d3.trans (Nat.gcd_dvd_left _ _)
    omega
  have n4 : 4∣n := by
    by_contra h4
    have t : n%36<36:=Nat.mod_lt _ (by decide)
    have tab : checkRange 36 6 (fun r=>decide (¬4∣r ∧ r%3=1 → FourSafe r))=true := by decide +kernel
    have hh4 : ¬4∣n%36 := by omega
    have hh3 : (n%36)%3=1 := by omega
    have H := (of_decide_eq_true (checkRange_sound tab t)) ⟨hh4,hh3⟩
    exact quart_zero_bad bad hj hh ((four_congr (Nat.mod_modEq n 36)).mp H)
  have ng : g=3 := by
    rcases g3or6 with e|e
    · exact e
    · have k : g∣n-1 := Nat.gcd_dvd_left _ _
      rw [e] at k
      omega
  rw [ng] at w
  obtain ⟨k,hk⟩:=w
  have kpos : 0<k := by
    by_contra! h
    have z : k=0 := Nat.eq_zero_of_le_zero h
    rw [z,mul_zero] at hk
    omega
  have k1 : k=1 := by
    by_contra h
    have e : 2≤k := by omega
    have q:=Nat.mul_le_mul_left (n-1) e
    omega
  rw [k1,mul_one] at hk
  exact quartic_fixed_three_direction bad hj hh (by omega) n4

/-- If no prime above three divides both the first positive shift and the
column, only two row residue classes can contain a bad quartic pair.
This hypothesis is strictly local to n-1. -/
theorem quartic_local_first_support {n j : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (loc : ∀ p : ℕ, p.Prime → 3<p → p∣n-1 → ¬p∣j) :
    n%36=9 ∨ n%36=28 := by
  have h0:=quart_zero_bad bad hj hh
  have h1 : ¬FourSafe (n-1) := by
    intro hs
    have cop : (part4 (n-1)).Coprime j := by
      by_contra h
      obtain ⟨p,hp,hpu,hpj⟩:=Nat.Prime.not_coprime_iff_dvd.mp h
      have pl : 3<p := by
        by_contra! q
        have p23 : p=2 ∨ p=3 := by have := hp.two_le; omega
        have h6 : p∣6 := by rcases p23 with rfl|rfl <;> decide
        have c:=Nat.dvd_gcd hpu h6
        rw [(part4_spec hs).2] at c
        exact hp.ne_one (Nat.dvd_one.mp c)
      exact loc p hp pl (hpu.trans (Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _))) hpj
    exact quartic_first_row_obstruction bad hj hh hs cop
  let y:=n%36+36
  have hm : n ≡ y [MOD 36] := by simp [y,Nat.ModEq]
  have hn:=hm.sub_right (by omega : 1≤n) (by dsimp [y]; omega : 1≤y)
  have hy : ¬FourSafe y := fun h=>h0 ((four_congr hm).mpr h)
  have hz : ¬FourSafe (y-1) := fun h=>h1 ((four_congr hn).mpr h)
  have tab : checkRange 36 6 (fun r=>decide (¬FourSafe (r+36) ∧ ¬FourSafe (r+35) → r=9 ∨ r=28))=true := by decide +kernel
  exact (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<36)))) ⟨hy,hz⟩

/-- For example, any support inclusion above three suffices for the
two-class restriction; the behavior of primes two and three is unrestricted. -/
theorem quartic_support_above_three {n j : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (d : ∀ p : ℕ, p.Prime → 3<p → p∣j → p∣n) : n%36=9 ∨ n%36=28 := by
  apply quartic_local_first_support bad hj hh
  intro p hp hpg hpn hpj
  have H : p∣n-(n-1) := Nat.dvd_sub (d p hp hpg hpj) hpn
  rw [show n-(n-1)=1 by omega] at H
  exact hp.ne_one (Nat.dvd_one.mp H)

#print axioms quartic_local_first_support
#print axioms quartic_support_above_three

end Windmill699
