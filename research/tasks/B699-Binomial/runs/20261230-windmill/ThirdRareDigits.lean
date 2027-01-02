import Mathlib.NumberTheory.Padics.PadicVal.Basic
set_option autoImplicit false
namespace Windmill.ThirdRareCells
private theorem val_choose_sum (p n k : ℕ) [Fact p.Prime] (h:k≤n) :
 padicValNat p (n.choose k)+padicValNat p k.factorial+
   padicValNat p (n-k).factorial=padicValNat p n.factorial := by
 have e:=congrArg (padicValNat p) (Nat.choose_mul_factorial_mul_factorial h)
 rw [padicValNat.mul (Nat.mul_ne_zero (Nat.choose_ne_zero h) (Nat.factorial_ne_zero _))
     (Nat.factorial_ne_zero _),
     padicValNat.mul (Nat.choose_ne_zero h) (Nat.factorial_ne_zero _)] at e
 exact e

/-- Deleting a low digit from the *same pair* with no outgoing borrow preserves
the named prime's whole valuation, not simply its divisibility indicator. -/
theorem drop_clear (p N J r s : ℕ) (fixed:p=3 ∨ p=5) (hs:s≤r) (hr:r<p) (h:J≤N) :
 padicValNat p ((p*N+r).choose (p*J+s))=padicValNat p (N.choose J) := by
 have hp:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨hp⟩
 have bj:p*J+s≤p*N+r:=Nat.add_le_add (Nat.mul_le_mul_left _ h) hs
 have split:p*N+r-(p*J+s)=p*(N-J)+(r-s):=by
   have := Nat.mul_le_mul_left p h
   rw [Nat.mul_sub]; omega
 have fe (u w : ℕ) (k:w<p) : padicValNat p (p*u+w).factorial =
     padicValNat p u.factorial+u := by
   rw [padicValNat_factorial_mul_add u k,padicValNat_factorial_mul]
 have a:= val_choose_sum p (p*N+r) (p*J+s) bj
 have b:= val_choose_sum p N J h
 rw [split,fe J s (lt_of_le_of_lt hs hr),fe (N-J) (r-s) (by omega),fe N r hr] at a
 omega

theorem insert_clear (p N J r s : ℕ) (fixed:p=3 ∨ p=5) (hs:s≤r) (hr:r<p) (h:J≤N) :
 padicValNat p ((p*(p*N)+r).choose (p*(p*J)+s)) =
 padicValNat p ((p*N+r).choose (p*J+s)) := by
 have h0:0<p:=by rcases fixed with rfl|rfl <;> decide
 rw [drop_clear p (p*N) (p*J) r s fixed hs hr (Nat.mul_le_mul_left _ h),
     drop_clear p N J r s fixed hs hr h]
 simpa using drop_clear p N J 0 0 fixed (by decide) h0 h

/-- The boundary reference column equals the fixed prime, including the
possibility p=i rather than a strict inequality in the motivating problem. -/
theorem boundary_reference (p N r : ℕ) (fixed:p=3 ∨ p=5) (hr:r<p) (h:1≤N) :
 padicValNat p ((p*N+r).choose p)=padicValNat p N := by
 simpa using drop_clear p N 1 r 0 fixed (Nat.zero_le _) hr h

/-- One outgoing low borrow adds the depth of the adjacent upper-block
difference, plus the low borrow itself. The lower nonsaturated case uses
drop_clear; this second branch only applies when the upper column is strict. -/
theorem borrowed (p J K r s : ℕ) (fixed:p=3 ∨ p=5) (hrs:r<s) (hs:s<p) :
 padicValNat p ((p*(J+K+1)+r).choose (p*J+s)) =
   padicValNat p ((J+K+1).choose J)+padicValNat p (K+1)+1 := by
 have hp:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨hp⟩
 have fe (u w : ℕ) (k:w<p) : padicValNat p (p*u+w).factorial =
     padicValNat p u.factorial+u := by
   rw [padicValNat_factorial_mul_add u k,padicValNat_factorial_mul]
 have bj:p*J+s≤p*(J+K+1)+r:=by simp only [Nat.mul_add,Nat.mul_one]; omega
 have split:p*(J+K+1)+r-(p*J+s)=p*K+(p+r-s):=by
   simp only [Nat.mul_add,Nat.mul_one];omega
 have a:=val_choose_sum p (p*(J+K+1)+r) (p*J+s) bj
 have b:=val_choose_sum p (J+K+1) J (by omega)
 have sub:J+K+1-J=K+1:=by omega
 rw [split,fe J s hs,fe K (p+r-s) (by omega),fe (J+K+1) r (by omega)] at a
 rw [sub,Nat.factorial_succ,padicValNat.mul (Nat.succ_ne_zero K) (Nat.factorial_ne_zero K)] at b
 simp only [Nat.succ_eq_add_one] at b
 omega

theorem short_reference (p N r i : ℕ) (fixed:p=3 ∨ p=5) (hi:i<p) (hr:r<p) :
 padicValNat p ((p*(N+1)+r).choose i) =
   if r<i then padicValNat p (N+1)+1 else 0 := by
 split_ifs with H
 · simpa using borrowed p 0 N r i fixed H hi
 · simpa using drop_clear p (N+1) 0 r i fixed (by omega) hr (by omega)

#print axioms borrowed
#print axioms short_reference

#print axioms drop_clear
#print axioms insert_clear
#print axioms boundary_reference
end Windmill.ThirdRareCells
