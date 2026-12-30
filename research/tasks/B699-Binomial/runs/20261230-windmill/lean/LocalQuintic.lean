import WindmillFiveHeight

namespace Windmill699

/-- Fixed affine coefficient corresponding to 5*g*(j-1)=k*(n-1). -/
def qlF (g k t : ℕ) := ∏ r ∈ Finset.range (t+1), absDiff (5*g+k*t) (k+5*g*r)
def qlG (r : ℕ) := (r+71).gcd 12
def qlT (r : ℕ) := if FiveSafe (r+70) then 2 else 3
def qlC (r k : ℕ) := 60*qlF (qlG r) k (qlT r)
def qlCap (r k : ℕ) := qlC r k/72+2

theorem ql_forms_exact {n j g k t : ℕ} (hj : 5<j) (hjn : j≤n) (ht : t≤4)
    (rel : 5*g*(j-1)=k*(n-1)) :
    formsProd k (5*g) n j t=qlF g k t := by
  unfold formsProd qlF
  apply Finset.prod_congr rfl
  intro r hr
  have hrt:=Nat.le_of_lt_succ (Finset.mem_range.mp hr)
  have e1 : 5*g*(j-r)+5*g*r=5*g*j := by rw [←Nat.mul_add,Nat.sub_add_cancel (by omega)]
  have e2 : k*(n-t)+k*t=k*n := by rw [←Nat.mul_add,Nat.sub_add_cancel (by omega)]
  have e3 : 5*g*(j-1)+5*g=5*g*j := by
    conv_lhs => arg 2; rw [←Nat.mul_one (5*g)]
    rw [←Nat.mul_add,Nat.sub_add_cancel (by omega)]
  have e4 : k*(n-1)+k=k*n := by
    conv_lhs => arg 2; rw [←Nat.mul_one k]
    rw [←Nat.mul_add,Nat.sub_add_cancel (by omega)]
  unfold form absDiff
  omega

/-- Check the bounded multiplier h for one fixed row class and quotient.
Two harmless small pairs are retained for direct kernel verification. -/
def qlLow (r k h : ℕ) :=
  let n:=72*h+r
  let j:=k*(n-1)/(5*qlG r)+1
  decide (qlT r<n ∧ (n-qlT r)∣qlC r k ∧ 5*qlG r∣k*(n-1) ∧ 5<j ∧ j≤n/2 →
    n=16 ∧ (j=7 ∨ j=8))
def qlCase (r k : ℕ) :=
  if ¬FiveSafe (r+72) ∧ FiveSafe (r+71) ∧ 0<k ∧ 2*k<5*qlG r then
    decide (qlT r≤4 ∧ FiveSafe (r+72-qlT r) ∧ 0<qlC r k) &&
    checkRange (qlCap r k) (Nat.log2 (qlCap r k)+1) (qlLow r k)
  else true
def qlRow (r : ℕ) := checkRange 30 5 (qlCase r)

set_option maxHeartbeats 0 in
theorem ql_table : checkRange 72 7 qlRow=true := by decide +kernel

theorem ql_small_pair {n j : ℕ} (h : n=16 ∧ (j=7 ∨ j=8)) : Good n 5 j := by
  obtain ⟨rfl,rfl|rfl⟩:=h <;>
    exact ⟨13,by decide,by decide,by decide,by decide⟩

/-- A quintic bad pair cannot have a safe first shift which shares no
prime above four with the specified column. -/
theorem quintic_local_first_obstruction {n j : ℕ}
    (bad : ¬Good n 5 j) (hj : 5<j) (hh : j≤n/2)
    (hs : FiveSafe (n-1)) (loc : ∀ p : ℕ, p.Prime → 4<p → p∣n-1 → ¬p∣j) : False := by
  have g0 : ¬FiveSafe n := by
    intro H
    have d := row_zero_general (C:=smallLCM 4) (by decide : 0<5) bad hj (by omega)
      (fun _ _ hp hpi hd ↦ tame_power (five_safe_tame H) hp (by omega) hd)
    rw [show edgeCost 5*smallLCM 4=60 by decide] at d
    exact bad (quintic_of_denominator hj hh d)
  have cop : (part5 (n-1)).Coprime j := by
    by_contra h
    obtain ⟨p,hp,hpu,hpj⟩:=Nat.Prime.not_coprime_iff_dvd.mp h
    have pl : 4<p := by
      by_contra! q
      have p23 : p=2 ∨ p=3 := by interval_cases p <;> first | decide | exact absurd hp (by decide)
      have d12 : p∣12 := by rcases p23 with rfl|rfl <;> decide
      have v:=Nat.dvd_gcd hpu d12
      rw [(part5_spec hs).2] at v
      exact hp.ne_one (Nat.dvd_one.mp v)
    exact loc p hp pl (hpu.trans (Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _))) hpj
  have h := affine_row_dvd (a:=0) (b:=1) bad hj (by omega) (by decide : 1<5) (five_safe_tame hs)
  have f : formsProd 0 1 n j 1=j*(j-1) := by simp [formsProd,Finset.prod_range_succ,form,absDiff]
  rw [f,show edgeCost 5*smallLCM (5-1)=60 by decide,
    show 60*(j*(j-1))=12*(j*(5*(j-1))) by ring] at h
  let g:=(n-1).gcd 12
  let u:=part5 (n-1)
  have ug : g*u=n-1 := (part5_spec hs).1
  have ud : u∣n-1 := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have uc : u.Coprime 12 := (part5_spec hs).2
  have last : u∣5*(j-1) := cop.dvd_of_dvd_mul_left (uc.dvd_of_dvd_mul_left (ud.trans h))
  have w : n-1∣(5*g)*(j-1) := by
    rw [Nat.mul_comm 5 g,Nat.mul_assoc,←ug]
    exact Nat.mul_dvd_mul_left g last
  have gp : 0<g:=Nat.gcd_pos_of_pos_right _ (by decide)
  have gg : g≤12:=Nat.le_of_dvd (by decide) (Nat.gcd_dvd_right _ _)
  obtain ⟨k,rel⟩:=w
  have kp : 0<k := by
    by_contra! h
    have z := Nat.eq_zero_of_le_zero h
    rw [z,mul_zero] at rel
    have e := Nat.mul_pos (Nat.mul_pos (by decide : 0<5) gp) (by omega : 0<j-1)
    omega
  have kl : 2*k<5*g := by
    apply Nat.lt_of_mul_lt_mul_left (a:=n-1)
    calc (n-1)*(2*k) = 5*g*(2*(j-1)) := by rw [show (n-1)*(2*k)=2*((n-1)*k) by ring,←rel]; ring
         _ < 5*g*(n-1) := Nat.mul_lt_mul_of_pos_left (by omega) (Nat.mul_pos (by decide) gp)
         _ = _ := by ring
  let r:=n%72
  let y:=r+72
  have nm : n ≡ y [MOD 72] := by simp [r,y,Nat.ModEq]
  have m1:=nm.sub_right (by omega : 1≤n) (by dsimp [y]; omega : 1≤y)
  have y0 : ¬FiveSafe y := fun H=>g0 ((five_congr nm).mpr H)
  have y1 : FiveSafe (r+71) := (five_congr m1).mp hs
  have ge : g=qlG r := (m1.of_dvd (by decide : 12∣72)).gcd_eq
  have tab := checkRange_sound (checkRange_sound ql_table (Nat.mod_lt n (by decide : 0<72))) (by omega : k<30)
  change qlCase r k=true at tab
  have kl' : 2*k<5*qlG r := by omega
  rw [qlCase,if_pos ⟨y0,y1,kp,kl'⟩] at tab
  obtain ⟨tt,TL⟩ := Bool.and_eq_true_iff.mp tab
  obtain ⟨ht,sy,pos⟩:=of_decide_eq_true tt
  let t:=qlT r
  let C:=qlC r k
  have tN:t≤n := by omega
  have hT:=nm.sub_right tN (by dsimp [y]; omega : t≤y)
  have sN : FiveSafe (n-t):=(five_congr hT).mpr sy
  have dT:=affine_row_dvd (a:=k) (b:=5*g) bad hj (by omega) (by omega : t<5) (five_safe_tame sN)
  rw [ql_forms_exact hj (by omega) ht (rel.trans (Nat.mul_comm _ _)),show edgeCost 5*smallLCM (5-1)=60 by decide,ge] at dT
  change n-t∣C at dT
  have cap:=Nat.le_of_dvd pos dT
  let H:=n/72
  have eN : n=72*H+r := by dsimp [H,r]; omega
  have eC : H<qlCap r k := by unfold qlCap; dsimp [H]; change n-t≤qlC r k at cap; omega
  have eJ : j=k*(n-1)/(5*g)+1 := by
    have e:=Nat.mul_div_cancel_left (j-1) (Nat.mul_pos (by decide : 0<5) gp)
    rw [rel,Nat.mul_comm (n-1) k] at e
    omega
  have pass := of_decide_eq_true (checkRange_sound TL eC)
  have final : n=16 ∧ (j=7 ∨ j=8) := by
    have e := eJ
    rw [ge] at e
    change (qlT r<72*H+r ∧ (72*H+r-qlT r)∣qlC r k ∧
      5*qlG r∣k*(72*H+r-1) ∧
      5<(k*(72*H+r-1)/(5*qlG r)+1) ∧
      k*(72*H+r-1)/(5*qlG r)+1≤(72*H+r)/2 →
      72*H+r=16 ∧ (k*(72*H+r-1)/(5*qlG r)+1=7 ∨ k*(72*H+r-1)/(5*qlG r)+1=8)) at pass
    rw [←eN,←e] at pass
    have dv : 5*qlG r∣k*(n-1) := by rw [←ge,Nat.mul_comm k,←rel]; exact dvd_mul_right _ _
    exact pass ⟨by omega,dT,dv,hj,hh⟩
  exact bad (ql_small_pair final)

/-- At index five, the same local support hypothesis forces BOTH rows
n and n-1 to be unsafe. The two maximal small-prime positions therefore
form the two CRT classes modulo 72. -/
theorem quintic_local_row {n j : ℕ}
    (bad : ¬Good n 5 j) (hj : 5<j) (hh : j≤n/2)
    (loc : ∀ p : ℕ, p.Prime → 4<p → p∣n-1 → ¬p∣j) :
    n%72=9 ∨ n%72=64 := by
  have h0 : ¬FiveSafe n := by
    intro H
    have d := row_zero_general (C:=smallLCM 4) (by decide : 0<5) bad hj (by omega)
      (fun _ _ hp hpi hd ↦ tame_power (five_safe_tame H) hp (by omega) hd)
    rw [show edgeCost 5*smallLCM 4=60 by decide] at d
    exact bad (quintic_of_denominator hj hh d)
  have h1 : ¬FiveSafe (n-1) := fun hs => quintic_local_first_obstruction bad hj hh hs loc
  let y:=n%72+72
  have nm : n ≡ y [MOD 72] := by simp [y,Nat.ModEq]
  have m1:=nm.sub_right (by omega : 1≤n) (by dsimp [y]; omega : 1≤y)
  have y0 : ¬FiveSafe y := fun h=>h0 ((five_congr nm).mpr h)
  have y1 : ¬FiveSafe (y-1) := fun h=>h1 ((five_congr m1).mpr h)
  have tab : checkRange 72 7 (fun r=>decide (¬FiveSafe (r+72) ∧ ¬FiveSafe (r+71) →
    r=9 ∨ r=64))=true := by decide +kernel
  exact (of_decide_eq_true (checkRange_sound tab (Nat.mod_lt n (by decide : 0<72)))) ⟨y0,y1⟩

#print axioms quintic_local_first_obstruction
#print axioms quintic_local_row

end Windmill699
