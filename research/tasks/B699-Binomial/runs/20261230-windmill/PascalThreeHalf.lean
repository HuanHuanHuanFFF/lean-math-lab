import PascalThreeColors
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem half_reflection (n : ℕ) : 2*low n = row n + ctr n := by
  let h:=n/2
  let g:=n-h
  have s : row n = low n + ∑ t ∈ range g, nz n t := by
    unfold row low
    change (∑ j ∈ range (n+1), nz n j)=
      (∑ j ∈ range (h+1),nz n j)+∑ j ∈ range g,nz n j
    rw [show n+1=h+1+g by dsimp [h,g]; omega, Finset.sum_range_add]
    congr 1
    rw [←Finset.sum_range_reflect (nz n) g]
    apply sum_congr rfl; intro t ht
    have l:=mem_range.mp ht
    have e : g-1-t=n-(h+1+t) := by dsimp [g,h] at *; omega
    rw [e]; unfold nz
    rw [Nat.choose_symm (by dsimp [g,h] at *; omega : h+1+t≤n)]
  by_cases par : n%2=0
  · have e : g=h := by dsimp [g,h]; omega
    have cut : low n=(∑ t ∈ range h,nz n t)+nz n h := by unfold low; rw [sum_range_succ]
    have c : ctr n=nz n h := by simp [ctr,par,h]
    rw [e] at s; rw [s,c]; omega
  · have e : g=h+1 := by dsimp [g,h]; omega
    rw [e] at s
    change row n=low n+low n at s
    simp [ctr,par,s]; omega

theorem fixed_col (v s : ℕ) (hs : s<9) :
    nz (9*v+s) 3 = if s<3 then 0 else 1 := by
  have h : 9*v+s=3*(3*v+s/3)+s%3 := by omega
  rw [h,show 3=3*1+0 by decide,nz_digit _ _ _ _ (by omega) (by decide)]
  simp only [zero_le,if_true]
  rw [show 1=3*0+1 by decide,nz_digit _ _ _ _ (by omega) (by decide)]
  simp [nz,Nat.choose_zero_right]
  split_ifs <;> omega

theorem selected_row (v s : ℕ) (hs : s<3) :
    row (9*v+s)=(s+1)*row v ∧
    ctr (9*v+s)=(if s=1 then 0 else ctr v) := by
  have e : 9*v+s=3*(3*v+0)+s := by omega
  rw [e,base_row _ _ hs,base_row _ _ (by decide),base_ctr _ _ hs,base_ctr _ _ (by decide)]
  simp

theorem lower_prefix (n : ℕ) (hn : 8≤n) :
    low n=miss n+(nz n 0+nz n 1+nz n 2+nz n 3) := by
  unfold low miss
  have e : n/2+1=4+(n/2+1-4) := by omega
  rw [e,Finset.sum_range_add,Finset.sum_range_add]
  simp [Finset.sum_range_succ]
  omega

theorem selected_prefix (v s : ℕ) (hs : s<3) :
    nz (9*v+s) 0+nz (9*v+s) 1+nz (9*v+s) 2+nz (9*v+s) 3=s+1 := by
  have e : 9*v+s=3*(3*v)+s := by omega
  have q (t : ℕ) (ht:t<3) : nz (9*v+s) t = if t≤s then 1 else 0 := by
    have u:=nz_digit (3*v) 0 s t hs ht
    simpa [←e,nz] using u
  rw [q 0 (by decide),q 1 (by decide),q 2 (by decide), fixed_col _ _ (by omega)]
  interval_cases s <;> decide

/-- Number of nonzero entries left amongst 4<=j<=n/2 in a row whose third
coefficient is zero modulo 3. No approximation and no unknown witness. -/
theorem missed_in_row {v s : ℕ} (hv : 0<v) (hs : s<3) :
    2*miss (9*v+s)+2*(s+1)=(s+1)*row v+(if s=1 then 0 else ctr v) := by
  have q:=lower_prefix (9*v+s) (by omega)
  rw [selected_prefix _ _ hs] at q
  have h:=half_reflection (9*v+s)
  rw [q,(selected_row _ _ hs).1,(selected_row _ _ hs).2] at h
  omega

theorem hit_miss (n : ℕ) (hn : 8≤n) : hit n+miss n=n/2-3 := by
  unfold hit miss
  rw [←Finset.sum_add_distrib]
  have h : ∑ j ∈ range (n/2+1), ((if 4≤j ∧ n.choose j%3=0 then 1 else 0)+
             (if j<4 then 0 else nz n j)) =
           ∑ j ∈ range (n/2+1), (if j<4 then 0 else 1) := by
    apply sum_congr rfl; intro j _
    unfold nz
    split_ifs <;> omega
  rw [h,show n/2+1=4+(n/2+1-4) by omega,Finset.sum_range_add]
  simp [Finset.sum_range_succ]
#print axioms fixed_col
#print axioms half_reflection
#print axioms missed_in_row
#print axioms hit_miss
end Windmill.ThreeColors