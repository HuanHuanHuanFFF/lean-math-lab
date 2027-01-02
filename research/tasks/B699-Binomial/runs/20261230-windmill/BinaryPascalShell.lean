import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PascalShell

/-- A named color reads the row digit at the single nonzero column place. -/
theorem place_choose (p : ℕ) (hp : p.Prime) (n k : ℕ) :
    n.choose (p^k) % p = (n / p^k) % p := by
  let _ : Fact p.Prime := ⟨hp⟩
  induction k generalizing n with
  | zero => simp
  | succ k ih =>
    have l := Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=p^(k+1)) (p:=p)
    change n.choose (p^(k+1)) % p =
      ((n%p).choose (p^(k+1)%p)*(n/p).choose (p^(k+1)/p))%p at l
    have u : p^(k+1)%p=0 := by rw [pow_succ]; simp
    have v : p^(k+1)/p=p^k := by rw [pow_succ]; exact Nat.mul_div_cancel _ hp.pos
    rw [u,v,Nat.choose_zero_right,one_mul,ih] at l
    simpa only [Nat.div_div_eq_div_mul,pow_succ,Nat.mul_comm p] using l

/-- Below a large power, as long as the leading complement is no wider than
one place, the prescribed column has nonzero residue p-1 in every such row. -/
theorem near_top (p a k n : ℕ) (hp : p.Prime) (ha : 0<a)
    (lo : (p^a-1)*p^k ≤ n) (hi : n < p^a*p^k) :
    n.choose (p^k)%p = p-1 := by
  rw [place_choose p hp]
  have pos : 0 < p^k := pow_pos hp.pos _
  have e : n/p^k=p^a-1 := by
    have l := (Nat.le_div_iff_mul_le pos).mpr lo
    have h := (Nat.div_lt_iff_lt_mul pos).mpr hi
    omega
  rw [e]
  obtain ⟨b,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt ha)
  have ppos : 0 < p := hp.pos
  have pp : 0 < p^b := pow_pos hp.pos _
  have e2 : p^(b+1)-1=(p^b-1)*p+(p-1) := by
    rw [pow_succ];generalize p^b = z at *
    obtain ⟨z,rfl⟩:=Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt pp)
    simp only [Nat.succ_sub_one,Nat.succ_mul];omega
  rw [e2,Nat.mul_add_mod_self_right,Nat.mod_eq_of_lt (by omega : p-1<p)]

#print axioms place_choose
#print axioms near_top
end Windmill.PascalShell