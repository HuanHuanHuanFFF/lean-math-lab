import FourCell

namespace Windmill699

def quartSmall (n j : ℕ) : Bool :=
  if j≤4 ∨ n/2<j then true else
  [5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97].any fun p =>
    decide (p.Prime ∧ 4≤p) &&
    ([1,2,3,4].any fun e => decide (n%p^e<4%p^e)) &&
    ([1,2,3,4].any fun e => decide (n%p^e<j%p^e))

def quartTable (n : ℕ) : Bool := checkRange (n/2+1) 6 (quartSmall n)

theorem quart_small_range {n j : ℕ} (hn : n≤100) (hj : 4<j) (hh : j≤n/2) : Good n 4 j := by
  have tab : checkRange 101 7 quartTable=true := by decide +kernel
  have h:=checkRange_sound (checkRange_sound tab (by omega : n<101)) (by omega : j<n/2+1)
  change (if j≤4 ∨ n/2<j then true else _)=true at h
  rw [if_neg (by omega : ¬(j≤4 ∨ n/2<j))] at h
  obtain ⟨p,_,q⟩ := List.any_eq_true.mp h
  obtain ⟨hP,hF⟩ := Bool.and_eq_true_iff.mp q
  obtain ⟨hP,hE⟩ := Bool.and_eq_true_iff.mp hP
  obtain ⟨hp,hi⟩ := of_decide_eq_true hP
  obtain ⟨_,_,hE⟩ := List.any_eq_true.mp hE
  obtain ⟨_,_,hF⟩ := List.any_eq_true.mp hF
  refine ⟨p,hp,hi,?_,?_⟩
  · by_contra h; exact (Nat.not_le_of_lt (of_decide_eq_true hE)) (block_le hp (by omega : 4≤n) h)
  · by_contra h; exact (Nat.not_le_of_lt (of_decide_eq_true hF)) (block_le hp (by omega : j≤n) h)

def quartSlice (b r : ℕ) : Bool :=
  [1,2,3].any fun t => decide (t<4 ∧ FourSafe (b*r+36-t) ∧ 0<detProduct 1 b t ∧ t+6*detProduct 1 b t≤100)

theorem quart_zero_bad {n j : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2) : ¬FourSafe n := by
  intro hsafe
  have d:=row_zero_general (C:=smallLCM 3) (by decide : 0<4) bad hj (by omega)
    (fun _ _ hp hi hd ↦ tame_power (four_tame hsafe) hp (by omega) hd)
  have hC : edgeCost 4*smallLCM (4-1)=6 := by decide
  rw [hC] at d
  obtain ⟨k,hk⟩:=d
  have hr : 6*j=k*n := by simpa only [Nat.mul_comm n k] using hk
  have pk : 0<k := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp at hr; omega
  have le : k≤3 := by apply Nat.le_of_mul_le_mul_right (c:=n) _ (by omega); rw [←hr]; omega
  have hb : ∃ b : ℕ, (b=2 ∨ b=3 ∨ b=6) ∧ n=b*j := by
    interval_cases k
    · exact ⟨6,by decide,by omega⟩
    · exact ⟨3,by decide,by omega⟩
    · exact ⟨2,by decide,by omega⟩
  obtain ⟨b,hb,hn⟩:=hb
  have tab : checkRange 36 6 (quartSlice b)=true := by rcases hb with rfl|rfl|rfl <;> decide +kernel
  obtain ⟨t,_,q⟩:=List.any_eq_true.mp (checkRange_sound tab (Nat.mod_lt j (by decide : 0<36)))
  change decide (_∧_∧_∧_)=true at q
  obtain ⟨ht,hs,hdp,hlim⟩:=of_decide_eq_true q
  have m : n ≡ b*(j%36)+36 [MOD 36] := (hn ▸ (Nat.mod_modEq j 36).symm.mul_left b).trans
    (Nat.add_modulus_modEq_iff.mpr (Nat.ModEq.refl _)).symm
  have hs' := (four_congr (m.sub_right (by omega : t≤n) (by omega : t≤b*(j%36)+36))).mpr hs
  have rr := affine_row_dvd (a:=1) (b:=b) bad hj (by omega) ht (four_tame hs')
  rw [forms_exact (show b*j=1*n by omega) (by omega) (by omega),hC] at rr
  have small:=Nat.le_of_dvd (Nat.mul_pos (by decide : 0<6) hdp) rr
  exact bad (quart_small_range (by omega) hj hh)

end Windmill699
