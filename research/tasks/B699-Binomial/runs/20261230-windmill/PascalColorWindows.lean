import FixedRowMixture
set_option autoImplicit false
namespace Windmill.PascalWindows
open Finset
private theorem smallPrime (p:ℕ) (f:p=3 ∨ p=5): p.Prime := by rcases f with rfl|rfl <;> decide
theorem digit_split (p n j:ℕ) (f:p=3 ∨ p=5) :
 (¬p∣n.choose j) ↔ j%p≤n%p ∧ ¬p∣(n/p).choose (j/p) := by
 have pr:=smallPrime p f
 let _ : Fact p.Prime:=⟨pr⟩
 have eqv := Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=j) (p:=p)
 have d:(p∣n.choose j) ↔ (p∣(n%p).choose (j%p) ∨ p∣(n/p).choose (j/p)) := by
   rw [←pr.dvd_mul,Nat.dvd_iff_mod_eq_zero,Nat.dvd_iff_mod_eq_zero]
   exact iff_of_eq (congrArg (·=0) eqv)
 have low (r s:ℕ) (hr:r<p) (hs:s<p) : (¬p∣r.choose s) ↔ s≤r := by
   rcases f with h|h <;> subst p <;> interval_cases r <;> interval_cases s <;> decide
 rw [d,not_or,low _ _ (Nat.mod_lt _ pr.pos) (Nat.mod_lt _ pr.pos)]

/-- A maximal block of k low row digits cannot cause a failed first-power digit test. -/
theorem free_block (p k n j:ℕ) (fixed:p=3 ∨ p=5) (hn:p^k∣n+1) (hj:j<p^k) :
 ¬p∣n.choose j := by
 have pr:=smallPrime p fixed
 have hp:=pr.pos
 induction k generalizing n j with
 | zero =>
   simp only [pow_zero] at hj;rw [show j=0 by omega,Nat.choose_zero_right];exact pr.not_dvd_one
 | succ k ih =>
   obtain ⟨u,hu⟩:=hn
   have e : n+1=p*(p^k*u):=by rw [hu,pow_succ'];ring
   have gu:0<p^k*u := by by_contra! h;rw [show p^k*u=0 by omega,Nat.mul_zero] at e;omega
   have shape:n=p*(p^k*u-1)+(p-1):=by
     rw [Nat.mul_sub_left_distrib,Nat.mul_one]
     have y:=Nat.mul_le_mul_left p gu
     omega
   have dz:n%p=p-1 := by rw [shape,Nat.mul_add_mod,Nat.mod_eq_of_lt (by omega)]
   have sz:n/p+1=p^k*u := by rw [shape,Nat.mul_add_div hp,Nat.div_eq_of_lt (by omega)];omega
   rw [digit_split _ _ _ fixed]
   refine ⟨?_,ih _ _ ⟨_,sz⟩ ?_⟩
   · have := Nat.mod_lt j hp;omega
   · apply (Nat.div_lt_iff_lt_mul hp).mpr;simpa only [pow_succ] using hj

theorem two_low_upper (n j:ℕ) (active:n%9<3)
 (a3:¬3∣n.choose j) (a5:¬5∣n.choose j) : j%9≤n%9 ∧ j%5≤n%5 := by
 obtain ⟨lo,z⟩:=(digit_split 3 n j (Or.inl rfl)).mp a3
 have mid:=((digit_split 3 (n/3) (j/3) (Or.inl rfl)).mp z).1
 have fend:=((digit_split 5 n j (Or.inr rfl)).mp a5).1
 omega

theorem joint_window (n j k ℓ:ℕ) (active:n%9<3)
 (w3:3^k∣n/9+1) (w5:5^ℓ∣n/5+1) (h3:j<9*3^k) (h5:j<5*5^ℓ) :
 (¬3∣n.choose j) ∧ (¬5∣n.choose j) ↔ (j%9≤n%9 ∧ j%5≤n%5) := by
 constructor
 · rintro ⟨h,g⟩;exact two_low_upper n j active h g
 · rintro ⟨h,g⟩
   have tz:=free_block 3 k (n/9) (j/9) (Or.inl rfl) w3 ((Nat.div_lt_iff_lt_mul (by decide : 0<9)).mpr (by simpa [Nat.mul_comm] using h3))
   have fz:=free_block 5 ℓ (n/5) (j/5) (Or.inr rfl) w5 ((Nat.div_lt_iff_lt_mul (by decide : 0<5)).mpr (by simpa [Nat.mul_comm] using h5))
   rw [digit_split 3 n j (Or.inl rfl),digit_split 3 (n/3) (j/3) (Or.inl rfl),
       digit_split 5 n j (Or.inr rfl)]
   simp only [Nat.div_div_eq_div_mul,Nat.reduceMul] at *
   exact ⟨⟨by omega,by omega,tz⟩,g,fz⟩

private theorem periods : (List.range 3).all (fun r=>(List.range 3).all (fun s=>
 decide (((Finset.range 45).filter (fun j=>j%9≤r ∧ j%5≤s)).card=(r+1)*(s+1))))=true := by decide
theorem low_period {r s:ℕ} (hr:r<3) (hs:s<3) :
 ((Finset.range 45).filter (fun j=>j%9≤r ∧ j%5≤s)).card=(r+1)*(s+1) := by
 exact of_decide_eq_true (List.all_eq_true.mp (List.all_eq_true.mp periods r (List.mem_range.mpr hr)) s (List.mem_range.mpr hs))

#print axioms free_block
#print axioms two_low_upper
#print axioms joint_window
#print axioms low_period
end Windmill.PascalWindows