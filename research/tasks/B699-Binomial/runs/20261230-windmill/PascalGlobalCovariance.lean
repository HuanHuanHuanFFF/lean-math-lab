import PascalRowLaw
set_option autoImplicit false
namespace Windmill.PascalGlobalCovariance
open Windmill.CarryMass Windmill.PascalRowLaw
private theorem one_digit {p d : ℕ} (_hp:1<p) (hd:d<p) : s p d=d := by
  by_cases h:d=0
  · simp [h,s]
  · simp [s,Nat.digits_of_lt p d h hd]
private theorem split {p h v : ℕ} (hp:1<p) (hv:v<p) :
    s p (h*p+v)=s p h+v := by
  have e:=digit_block p 1 h v hp (by simpa)
  simpa [one_digit hp hv] using e
private theorem bridge {p n j : ℕ} [Fact p.Prime] (hj:j≤n) :
    s p (n-j)+s p j=s p n+(p-1)*padicValNat p (n.choose j) := by
  simpa [Nat.sub_add_cancel hj] using sum_add_carries p (n-j) j
/-- Removing a least-significant maximal row digit repeats each actual valuation p times. -/
theorem replicate_extreme {p H A v : ℕ} [hp:Fact p.Prime] (ha:A≤H) (hv:v<p) :
    padicValNat p ((H*p+(p-1)).choose (A*p+v))=padicValNat p (H.choose A) := by
  have hp':=hp.out.one_lt
  have h1:=Nat.mul_le_mul_right p ha
  have h2 : A*p+v≤H*p+(p-1) := by omega
  have s0 := bridge (p:=p) h2
  have dif : H*p+(p-1)-(A*p+v)=(H-A)*p+(p-1-v) := by
    have e := Nat.sub_add_cancel ha
    have w := congrArg (·*p) e
    simp only [Nat.add_mul] at w
    omega
  rw [dif,split hp' (by omega),split hp' hv,split hp' (by omega)] at s0
  have lo:=bridge (p:=p) ha
  apply Nat.eq_of_mul_eq_mul_left (show 0<p-1 by omega)
  omega

theorem downward_pair {p n a : ℕ} [hp:Fact p.Prime] (ha:a<n) (hdiv:p ∣ a+1) (hnot:¬p ∣ n+1) :
    padicValNat p (n.choose (a+1)) < padicValNat p (n.choose a) := by
  have hz : ¬p ∣ n-a := by
    intro h
    apply hnot
    have eq : n-a+(a+1)=n+1 := by omega
    rw [←eq]
    exact Nat.dvd_add h hdiv
  have h1 : 1≤padicValNat p (a+1) := (padicValNat_dvd_iff_le (by omega)).1 (by simpa)
  have e:=neighbor (p:=p) ha
  rw [padicValNat.eq_zero_of_not_dvd hz] at e
  omega

theorem two_cost (x y m : ℝ) : (x-y)^2 ≤ 2*((x-m)^2+(y-m)^2) := by
  nlinarith only [sq_nonneg (x+y-2*m)]

theorem borrow_mirror {n j m : ℕ} (hj:j≤n) (hm:0<m) :
    (n-j)%m>n%m ↔ j%m>n%m := by
  have hx := Nat.mod_lt j hm
  have hy := Nat.mod_lt (n-j) hm
  have eqn : (j%m+(n-j)%m)%m=n%m := by
    rw [←Nat.add_mod,Nat.add_sub_of_le hj]
  by_cases h : j%m+(n-j)%m<m
  · rw [Nat.mod_eq_of_lt h] at eqn; omega
  · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)] at eqn
    omega
#print axioms replicate_extreme
#print axioms downward_pair
#print axioms two_cost
#print axioms borrow_mirror
end Windmill.PascalGlobalCovariance
