import ScaledPascalWindows
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.ShellGrid

/-- Equal coarse prefixes put two numbers at distance less than Q. -/
private theorem within {x y Q : ℕ} (hQ : 0<Q) (h : x/Q=y/Q) : y<x+Q := by
  have hx:=Nat.div_add_mod x Q
  have hy:=Nat.div_add_mod y Q
  rw [←h] at hy
  have hr:=Nat.mod_lt y hQ
  omega

private theorem stride_sep {a b L : ℕ} (_hL : 0<L) (hab : a<b)
    (hr : a%L=b%L) : a+L≤b := by
  have ha := Nat.div_add_mod a L; have hb := Nat.div_add_mod b L
  rw [←hr] at hb
  have hq:a/L < b/L :=by
    by_contra! bad
    have :=Nat.mul_le_mul_left L bad
    omega
  have e:=Nat.mul_le_mul_left L (show a/L+1≤b/L by omega)
  rw [Nat.mul_add,Nat.mul_one] at e
  omega

/-- The at-most-Q/M+1 grid points in a given prefix are distinguished by
the coarse prefix and a fixed congruence slot. No density assumption. -/
theorem grid_prefix_injective {a b M Q L : ℕ} (_hM:0<M) (hQ:0<Q)
    (hL:0<L) (hQM:Q≤M*L)
    (hf:(M*a)/Q=(M*b)/Q) (hr:a%L=b%L) : a=b := by
  by_contra he
  rcases lt_or_gt_of_ne he with hab|hba
  · have sep:=Nat.mul_le_mul_left M (stride_sep hL hab hr)
    rw [Nat.mul_add] at sep
    have w:=within hQ hf
    omega
  · have sep:=Nat.mul_le_mul_left M (stride_sep hL hba hr.symm)
    rw [Nat.mul_add] at sep
    have w:=within hQ hf.symm
    omega

/-- Every grid row with a bad column inside this strict window maps to
a bad prefix at the same named prime and the same threshold. -/
theorem bad_row_prefix (p P e n j S:ℕ) (fixed:p=3 ∨ p=5) (hP:0<P)
    (hj:j≤n) (hl:n<P*j+p^e) (hr:P*j<n+p^e)
    (bad:padicValNat p (n.choose j)<S) :
    padicValNat p ((n/p^e).choose ((n/p^e)/P))<S := by
  have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
  have hm:=Nat.mod_lt n (pow_pos hp e)
  have eq:=Nat.div_add_mod n (p^e)
  have hh:=PrefixWindow.depth_transport p P e (n/p^e) (n%p^e) j fixed hP hm
       (by rwa [eq]) (by rwa [eq]) (by rwa [eq])
  rw [eq] at hh
  omega

#print axioms grid_prefix_injective
#print axioms bad_row_prefix
end Windmill.ShellGrid
