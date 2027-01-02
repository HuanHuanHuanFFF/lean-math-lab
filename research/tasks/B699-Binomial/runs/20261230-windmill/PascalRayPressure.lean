import ScaledPascalWindows
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.RayPressure

/-- Arbitrary low digits cannot erase the depth already present in the
higher prefix of the same coefficient. -/
theorem one_step (p N J r s : ℕ) (fixed:p=3 ∨ p=5) (hr:r<p) (hs:s<p)
 (h:p*J+s≤p*N+r) :
 padicValNat p (N.choose J)≤padicValNat p ((p*N+r).choose (p*J+s)) := by
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have hJ:J≤N:=by
   by_contra! bad
   have b:=Nat.mul_le_mul_left p (Nat.succ_le_of_lt bad)
   rw [Nat.mul_succ] at b;omega
 by_cases clear:s≤r
 · rw [ThirdRareCells.drop_clear p N J r s fixed clear hr hJ]
 · have strict:J<N:=by
     rcases lt_or_eq_of_le hJ with a|a
     · exact a
     · subst J;omega
   obtain ⟨k,eq⟩:=Nat.exists_eq_add_of_le (Nat.succ_le_of_lt strict)
   have E:N=J+k+1:=by omega
   rw [E,ThirdRareCells.borrowed p J k r s fixed (by omega) hs]
   omega

theorem actual_prefix (p e n j:ℕ) (fixed:p=3 ∨ p=5) (hj:j≤n) :
  padicValNat p ((n/p^e).choose (j/p^e))≤padicValNat p (n.choose j) := by
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 induction e generalizing n j with
 | zero => simp
 | succ e ih =>
   rw [pow_succ',←Nat.div_div_eq_div_mul,←Nat.div_div_eq_div_mul]
   have nE:=Nat.div_add_mod n p
   have jE:=Nat.div_add_mod j p
   have Q:=one_step p (n/p) (j/p) (n%p) (j%p) fixed
     (Nat.mod_lt _ hp) (Nat.mod_lt _ hp) (by omega)
   rw [nE,jE] at Q
   exact (ih (n/p) (j/p) (Nat.div_le_div_right hj)).trans Q

/-- One place of the affine three-floor transducer, allowing bounded
intercepts. The same input digit drives every coefficient. -/
theorem affine_step (D q Q d c p:ℕ) (hQ:0<Q):
 (D*(q+Q*d)+c)/(Q*p)=(D*d+(D*q+c)/Q)/p := by
 rw [←Nat.div_div_eq_div_mul,show D*(q+Q*d)+c=Q*(D*d)+(D*q+c) by ring,
   Nat.mul_add_div hQ]

theorem landau_carry (a c Q:ℕ) (hQ:0<Q):
 (a+c)/Q=a/Q+c/Q+if Q≤a%Q+c%Q then 1 else 0 := Nat.add_div hQ

/-- Away from an endpoint the heights at z and 1−z add to D−1. -/
theorem reflect_floor (D x Q:ℕ) (hx:x≤Q) (hQ:0<Q) (nz:(D*x)%Q≠0) :
 (D*(Q-x))/Q+(D*x)/Q+1=D := by
 have total:D*(Q-x)+D*x=Q*D:=by rw [←Nat.mul_add,Nat.sub_add_cancel hx,Nat.mul_comm]
 have r:=Nat.div_add_mod (D*x) Q
 have s:=Nat.div_add_mod (D*(Q-x)) Q
 have bound:=Nat.mod_lt (D*x) hQ
 have b2:=Nat.mod_lt (D*(Q-x)) hQ
 have E:=Nat.add_div (a:=D*(Q-x)) (b:=D*x) hQ
 rw [total,Nat.mul_div_cancel_left _ hQ] at E
 split_ifs at E with carry
 · omega
 · have u:=congrArg (fun y : ℕ => Q*y) E
   simp only [Nat.add_zero, Nat.mul_add] at u
   omega

#print axioms one_step
#print axioms actual_prefix
#print axioms affine_step
#print axioms landau_carry
#print axioms reflect_floor
end Windmill.RayPressure