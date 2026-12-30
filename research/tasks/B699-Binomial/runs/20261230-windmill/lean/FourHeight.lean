import FourBase

namespace Windmill699

/-- Beyond the quadratic branch there is just one possible active residue
cell, at (t,r)=(3,2), controlled by a directly specified gcd. -/
theorem quartic_bottleneck {n j a b m : ℕ} (bad : ¬Good n 4 j)
    (hj : 4<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    n≤7*a^2*quartCell a b j ∧ (n≤7*a^2 ∨ quartExceptional n) := by
  have big : 100<n := by by_contra! h; exact bad (quart_small_range h hj hh)
  have hmpos : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have ha : 0<a := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hmpos
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have gpos : 0<quartCell a b j := Nat.gcd_pos_of_pos_right _ (by omega)
  obtain h0|⟨t,u,ht,htu,hu,hT,hU,hG,he⟩:=quart_cover (n:=n) (by omega)
  · exact False.elim (quart_zero_bad bad hj hh h0)
  let U:=quartCost a b j u
  have Upos : 0<U := by dsimp [U,quartCost]; split <;> omega
  have dvt : quartCost a b j t∣U := by
    dsimp [U,quartCost]; split_ifs <;> first | exact dvd_refl _ | exact one_dvd _ | omega
  have rowT := (quart_common bad hj (by omega) ht (by omega) hn hm hT).trans
    (Nat.mul_dvd_mul_left 6 (Nat.mul_dvd_mul_left a (Nat.mul_dvd_mul_left ((b-a)*(j-1)) dvt)))
  have rowU:=quart_common bad hj (by omega) (by omega : 0<u) hu hn hm hU
  have div:=two4_dvd ht htu hu (by omega) hT hU rowT rowU
  have Wpos : 0<a*((b-a)*(j-1)*U) := Nat.mul_pos ha (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) Upos)
  have p6 (w : ℕ) : 0<w.gcd 6 := Nat.gcd_pos_of_pos_right _ (by decide)
  have sz:=Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (p6 _) (p6 _)) Wpos) div
  have low : 6*n^2≤7*((n-t)*(n-u)) := by
    have bound : 6*n^2≤7*(n-3)^2 := by
      have hn' : n=n-101+101 := by omega
      have h3 : n-3=n-101+98 := by omega
      rw [h3]; conv_lhs => rw [hn']
      nlinarith only [Nat.zero_le (n-101),Nat.zero_le ((n-101)^2)]
    apply bound.trans
    apply Nat.mul_le_mul_left
    rw [pow_two]; exact Nat.mul_le_mul (Nat.sub_le_sub_left (by omega) _) (Nat.sub_le_sub_left hu _)
  have cost : n≤7*a^2*U := by
    apply Nat.le_of_mul_le_mul_right (c:=6*n) _ (Nat.mul_pos (by decide) (by omega))
    calc _ = 6*n^2 := by ring
         _ ≤ _ := low
         _ ≤ _ := Nat.mul_le_mul_left 7 sz
         _ ≤ 7*(6*(a*((b-a)*(j-1)*U))) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ hG)
         _ ≤ 7*(6*(a*(b*j*U))) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _
             (Nat.mul_le_mul_right _ (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _)))))
         _ = _ := by rw [hn,hm]; ring
  constructor
  · apply cost.trans; apply Nat.mul_le_mul_left
    dsimp [U,quartCost]; split <;> omega
  · rcases he with he|he
    · left; simpa [U,quartCost,he] using cost
    · exact Or.inr he

theorem quartic_cell_location {n j a b m : ℕ} (hj : 4<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    quartCell a b j∣2*(n-3) := by
  have hmpos : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hmpos
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have e1 : quartCell a b j∣(2*b-3*a)*m := dvd_mul_of_dvd_left (Nat.gcd_dvd_left _ _) _
  have e2 : quartCell a b j∣3*(j-2) := dvd_mul_of_dvd_right (Nat.gcd_dvd_right _ _) _
  have e : (2*b-3*a)*m+3*(j-2)=2*(n-3) := by
    rw [Nat.sub_mul,Nat.mul_assoc,Nat.mul_assoc,←hn,←hm]; omega
  simpa only [e] using Nat.dvd_add e1 e2

theorem quartic_fifth_height {n j a b m : ℕ} (bad : ¬Good n 4 j)
    (hj : 4<j) (hh : j≤n/2) (hn : n=b*m) (hm : j=a*m) :
    b≤7*a^3 ∧ m≤14*a^2 ∧ n≤98*a^5 := by
  have hmpos : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have ha : 0<a := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have hb : 0<b := by
    by_contra! h; have he : b=0 := by omega
    have zn : n=0 := by simp [hn,he]
    omega
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hmpos
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have cell: n≤7*a^2*quartCell a b j := (quartic_bottleneck bad hj hh hn hm).1
  have cy : quartCell a b j≤j := (Nat.gcd_le_right _ (by omega : 0<j-2)).trans (Nat.sub_le _ _)
  have cx : quartCell a b j≤2*b := (Nat.gcd_le_left _ (by omega : 0<2*b-3*a)).trans (Nat.sub_le _ _)
  have B : b≤7*a^3 := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ hmpos
    calc _ = n := hn.symm
         _ ≤ _ := cell
         _ ≤ 7*a^2*j := Nat.mul_le_mul_left _ cy
         _ = _ := by rw [hm]; ring
  have M : m≤14*a^2 := by
    apply Nat.le_of_mul_le_mul_left (c:=b) _ hb
    calc _ = n := hn.symm
         _ ≤ _ := cell
         _ ≤ 7*a^2*(2*b) := Nat.mul_le_mul_left _ cx
         _ = _ := by ring
  refine ⟨B,M,?_⟩
  calc n = b*m := hn
       _ ≤ _ := Nat.mul_le_mul B M
       _ = _ := by ring

theorem quartic_of_column_dvd {n j : ℕ} (hj : 4<j) (hh : j≤n/2) (d : j∣n) : Good n 4 j := by
  by_contra bad
  obtain ⟨b,hb⟩:=d
  have H:= (quartic_fifth_height (a:=1) bad hj hh (show n=b*j by simpa only [Nat.mul_comm b j] using hb)
    (show j=1*j by simp)).2.2
  exact bad (quart_small_range (by norm_num at H; omega) hj hh)

#print axioms quartic_bottleneck
#print axioms quartic_fifth_height
#print axioms quartic_of_column_dvd

end Windmill699
