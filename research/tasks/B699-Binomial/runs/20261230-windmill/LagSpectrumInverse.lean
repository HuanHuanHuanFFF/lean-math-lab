import LagSemigroup
import ThirdRareDigits
import Mathlib.Tactic.Ring

set_option autoImplicit false
namespace Windmill.LagSemigroup

/-- Most-significant-first encoding; each input position becomes one digit. -/
def encode (p:ℕ) : ℕ → (ℕ→ℕ) → ℕ
 | 0,_ => 0
 | k+1,f => p*encode p k f+f k

theorem enc_lt (p:ℕ) (_hp:1<p) (f:ℕ→ℕ) (hf:∀i,f i<p) (k:ℕ):
 encode p k f<p^k := by
 induction k with
 | zero => simp [encode]
 | succ k ih =>
    change p*encode p k f+f k<p^(k+1)
    rw [pow_succ']
    have b:=Nat.mul_le_mul_left p (Nat.succ_le_of_lt ih)
    rw [Nat.mul_succ] at b
    have := hf k
    omega

theorem enc_lower (p:ℕ) (f:ℕ→ℕ) (fst:1≤f 0) (k:ℕ):
 p^k≤encode p (k+1) f := by
 induction k with
 | zero => simpa [encode] using fst
 | succ k ih =>
    rw [pow_succ']
    exact (Nat.mul_le_mul_left p ih).trans (Nat.le_add_right _ _)

theorem enc_digit (p:ℕ) (hp:1<p) (f:ℕ→ℕ) (hf:∀i,f i<p) (k r:ℕ):
 digit p (encode p k f) r=if r<k then f (k-1-r) else 0 := by
 induction k generalizing r with
 | zero => simp [encode,digit]
 | succ k ih =>
   cases r with
   | zero => simp [digit,encode,Nat.mod_eq_of_lt (hf k)]
   | succ r =>
     have step : digit p (encode p (k+1) f) (r+1)=digit p (encode p k f) r := by
       simp only [digit,encode,pow_succ',←Nat.div_div_eq_div_mul,
         Nat.mul_add_div (by omega :0<p),Nat.div_eq_of_lt (hf k),Nat.add_zero]
     rw [step, ih]
     simp only [Nat.succ_lt_succ_iff]
     rw [show k+1-1-(r+1)=k-1-r by omega]

/-- Exact realization at every possible length: S is specified without
primality or factorization hypotheses, and all digit data are just zeros
and ones. The same row realizes every displacement simultaneously. -/
theorem realizes (p k:ℕ) (S:Set ℕ) (fixed:p=3 ∨ p=5) (hk:0<k)
 (h0:0∈S) (add:∀a∈S,∀b∈S,a+b∈S) (tail:∀a,k≤a→a∈S):
 ∃x, p^(k-1)≤x ∧ x<p^k ∧ ∀a, ((¬p ∣ x.choose (x/p^a)) ↔ a∈S) := by
 classical
 have hp:1<p:=by rcases fixed with rfl|rfl <;> decide
 let f:ℕ→ℕ:=fun i=>if i∈S then 1 else 0
 have hf(i:ℕ):f i<p:=by dsimp [f];split <;> omega
 have first:1≤f 0:=by simp [f,h0]
 have lo:=enc_lower p f first (k-1)
 rw [show k-1+1=k by omega] at lo
 have hi:=enc_lt p hp f hf k
 refine ⟨encode p k f,lo,hi,?_⟩
 intro a
 rw [nondiv_lag p _ k a fixed hi]
 constructor
 · intro cond
   by_contra bad
   have ak:a<k:=by by_contra! h;exact bad (tail a h)
   have r:=cond (k-1-a) (by omega)
   rw [enc_digit p hp f hf,enc_digit p hp f hf] at r
   have e:a+(k-1-a)=k-1:=by omega
   simp [e,show k-1<k by omega,show k-1-a<k by omega,
       show k-1-(k-1-a)=a by omega,f,h0,bad] at r
 · intro good r hr
   rw [enc_digit p hp f hf,enc_digit p hp f hf,if_pos hr]
   by_cases ar:a+r<k
   · rw [if_pos ar]
     have e:k-1-r=(k-1-(a+r))+a:=by omega
     by_cases j:k-1-(a+r)∈S
     · have j':k-1-r∈S:=e ▸ add _ j _ good
       simp [f,j,j']
     · simp [f,j]
   · simp [ar]

/-- Any missing displacement forces the word to be longer than it. -/
theorem beyond (p x k a:ℕ) (hp:1<p) (len:x<p^k) (ak:k≤a) :
 ¬p ∣ x.choose (x/p^a) := by
 have below:x<p^a:=len.trans_le (Nat.pow_le_pow_right (by omega) ak)
 rw [Nat.div_eq_of_lt below,Nat.choose_zero_right]
 intro h
 have t:=Nat.le_of_dvd (by decide :0<1) h
 omega


private theorem drop_one (p n j:ℕ) (fixed:p=3 ∨ p=5) (le:j≤n) :
 padicValNat p ((n/p).choose (j/p))≤padicValNat p (n.choose j) := by
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 let N:=n/p
 let J:=j/p
 let r:=n%p
 let s:=j%p
 have nx:p*N+r=n:=Nat.div_add_mod _ _
 have jx:p*J+s=j:=Nat.div_add_mod _ _
 have ns:J≤N:=Nat.div_le_div_right le
 have rlt:r<p:=Nat.mod_lt _ hp
 have slt:s<p:=Nat.mod_lt _ hp
 change padicValNat p (N.choose J)≤padicValNat p (n.choose j)
 rw [←nx,←jx]
 by_cases z:s≤r
 · rw [ThirdRareCells.drop_clear p N J r s fixed z rlt ns]
 · have nlt:J<N:=by
     by_contra! bad
     have e:J=N:=by omega
     rw [e] at jx
     omega
   let K:=N-J-1
   have e:N=J+K+1:=by dsimp [K];omega
   rw [e,ThirdRareCells.borrowed p J K r s fixed (by omega) slt]
   omega

theorem forget_low (p n j e:ℕ) (fixed:p=3 ∨ p=5) (le:j≤n) :
 padicValNat p ((n/p^e).choose (j/p^e))≤padicValNat p (n.choose j) := by
 induction e generalizing n j with
 | zero => simp
 | succ e ih =>
   rw [pow_succ',←Nat.div_div_eq_div_mul,←Nat.div_div_eq_div_mul]
   exact (ih _ _ (Nat.div_le_div_right le)).trans (drop_one p n j fixed le)

/-- The full-depth lag profile of a single actual row is subadditive. -/
theorem subadditive (p x a b:ℕ) (fixed:p=3 ∨ p=5) :
 padicValNat p (x.choose (x/p^(a+b)))≤
 padicValNat p (x.choose (x/p^a))+padicValNat p (x.choose (x/p^b)) := by
 have prime:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨prime⟩
 let A:=x/p^a
 let B:=A/p^b
 have ha:A≤x:=Nat.div_le_self _ _
 have hb:B≤A:=Nat.div_le_self _ _
 have both:B=x/p^(a+b):=by simp [B,A,Nat.div_div_eq_div_mul,pow_add]
 have flip:B=(x/p^b)/p^a:=by simp [B,A,Nat.div_div_eq_div_mul,Nat.mul_comm]
 have h:=congrArg (padicValNat p) (Nat.choose_mul (n:=x) hb)
 rw [padicValNat.mul (Nat.choose_ne_zero ha) (Nat.choose_ne_zero hb),
   padicValNat.mul (Nat.choose_ne_zero (hb.trans ha)) (Nat.choose_ne_zero (Nat.sub_le_sub_right ha B))] at h
 have bound:padicValNat p (A.choose B)≤padicValNat p (x.choose (x/p^b)):=by
   rw [flip]
   exact forget_low p x (x/p^b) a fixed (Nat.div_le_self _ _)
 rw [←both]
 change _≤padicValNat p (x.choose A)+_
 omega

#print axioms forget_low
#print axioms subadditive

#print axioms realizes
#print axioms beyond
end Windmill.LagSemigroup
