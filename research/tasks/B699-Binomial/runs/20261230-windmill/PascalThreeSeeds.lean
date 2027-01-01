import PascalThreeLines
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem first_col (n d : ℕ) :
    nz n (3^d)=if (n/3^d)%3=0 then 0 else 1 := by
  let L:=3^d
  have pos:0<L:=pow_pos (by decide) _
  have low:=nz_block d (n/L) 1 (n%L) 0 (Nat.mod_lt _ pos) pos
  change nz (L*(n/L)+n%L) (L*1+0)=_ at low
  rw [Nat.div_add_mod,mul_one,add_zero,show nz (n%L) 0=1 by simp [nz],mul_one] at low
  rw [low];change (if ((n/L).choose 1)%3=0 then 0 else 1)=_
  simp [L]

private theorem top (e : ℕ) (ep:0<e) :
    0<(e/3^(Nat.log 3 e))%3 := by
  let T:=3^(Nat.log 3 e)
  have pos:0<T:=pow_pos (by decide) _
  have lb:T≤e:=Nat.pow_log_le_self _ (by omega)
  have ub:e<3*T := by simpa [T,pow_succ'] using Nat.lt_pow_succ_log_self (by decide : 1<3) e
  have hi:e/T<3:= (Nat.div_lt_iff_lt_mul pos).2 ub
  have lo:0<e/T:=Nat.div_pos lb pos
  change 0<e/T%3
  rw [Nat.mod_eq_of_lt hi];exact lo

theorem singular_zero (a : ℕ) (a0 : a%3=0) (k : ℕ) (kp:0<k) : line a 0 k=0 := by
  induction k using Nat.strong_induction_on with
  | h k ih =>
    have sm:=Nat.div_lt_self kp (by decide : 1<3)
    have src:=line_digit a 0 (k/3) (k%3) (by omega)
    rw [Nat.div_add_mod] at src
    by_cases z:k%3=0
    · rw [z] at src;simp only [mul_zero,zero_add,Nat.zero_mod,Nat.zero_div,le_refl,if_true] at src
      have q:0<k/3:=by omega
      exact src.trans (ih _ sm q)
    · have zero: (a*(k%3)+0)%3=0 := by rw [add_zero,Nat.mul_mod,a0];simp
      rw [zero,if_neg (by omega)] at src;exact src

theorem positive_slice (a e : ℕ) :
   (∃ k,0<k ∧ line a e k=1) ↔ a%3≠0 ∨ e≠0 := by
  refine ⟨?_,?_⟩
  · rintro ⟨k,kp,hu⟩;by_contra! bad
    obtain ⟨a0,rfl⟩:=bad;rw [singular_zero a a0 k kp] at hu;omega
  · intro allow
    by_cases a0:a%3=0
    · have ep:0<e:=by omega
      let d:=Nat.log 3 e; let T:=3^d
      have tp:0<T:=pow_pos (by decide) _
      have live:0<e/T%3:=top e ep
      refine ⟨T,tp,?_⟩
      unfold line
      rw [first_col];change (if ((a*T+e)/T)%3=0 then 0 else 1)=1
      rw [Nat.mul_comm a T,Nat.mul_add_div tp,Nat.add_mod,a0]
      simpa using live.ne'
    · let d:=Nat.log 3 e+1;let T:=3^d
      have tp:0<T:=pow_pos (by decide) _
      have small:e<T:=Nat.lt_pow_succ_log_self (by decide) e
      refine ⟨T,tp,?_⟩
      unfold line
      rw [first_col];change (if ((a*T+e)/T)%3=0 then 0 else 1)=1
      rw [Nat.mul_comm a T,Nat.mul_add_div tp,Nat.div_eq_of_lt small,add_zero,if_neg a0]

/-- The only low seed digits that can belong to an eligible colored cell. -/
def seed (a e r : ℕ) := r<3 ∧ (a*r+e)%9<3 ∧ r≤(a*r+e)%9

instance (a e r : ℕ) : Decidable (seed a e r) := by unfold seed;infer_instance

private theorem low_digit (n r : ℕ) (nn:n<3) (rr:r<9) : nz n r=1 ↔ r≤n := by
  interval_cases n <;> interval_cases r <;> decide

private theorem high_seed (a e k r : ℕ) (rr:r<9) :
   lineMiss a e (9*k+r)=
   if seed a e r then line a ((a*r+e)/9) k else 0 := by
  have e9:=line_miss_nine a e k r rr
  rw [e9]
  by_cases eligible:(a*r+e)%9<3
  · have nn:=low_digit _ _ eligible rr
    by_cases fits:r≤(a*r+e)%9
    · rw [if_pos eligible,nn.2 fits,mul_one,if_pos (show seed a e r from ⟨by omega,eligible,fits⟩)]
    · have z:nz ((a*r+e)%9) r=0 := by
        have no:=mt nn.1 fits;unfold nz at *;split_ifs at * <;> omega
      rw [if_pos eligible,z,mul_zero,if_neg (show ¬seed a e r from fun h=>fits h.2.2)]
  · simp [eligible,show ¬seed a e r from fun h=>eligible h.2.1]

theorem any_integer_slope (a e : ℕ) (ha:2≤a) :
  (∃ j,4≤j ∧ 2*j≤a*j+e ∧ (a*j+e).choose 3%3=0 ∧ (a*j+e).choose j%3≠0) ↔
    ∃ r,seed a e r ∧ (a%3≠0 ∨ 9≤a*r+e) := by
  constructor
  · rintro ⟨j,jlegal,_,eligible,col⟩
    let k:=j/9;let r:=j%9
    have r9:r<9:=by dsimp [r];omega
    have decomp:9*k+r=j:=by dsimp [r,k];omega
    have c:lineMiss a e (9*k+r)=1:=by rw [decomp];simp [lineMiss,line,nz,eligible,col]
    rw [high_seed a e k r r9] at c
    split at c
    next sr =>
      have r3:=sr.1
      have kp:0<k:=by omega
      have ok:=(positive_slice a ((a*r+e)/9)).1 ⟨k,kp,c⟩
      exact ⟨r,sr,by omega⟩
    next => contradiction
  · rintro ⟨r,sr,ok⟩
    obtain ⟨k,kp,keep⟩:=(positive_slice a ((a*r+e)/9)).2 (by omega)
    let j:=9*k+r
    have r3:=sr.1
    have one:=high_seed a e k r (by omega)
    rw [if_pos sr,keep] at one
    have legal:2*j≤a*j+e := (Nat.mul_le_mul_right j ha).trans (Nat.le_add_right _ _)
    refine ⟨j,by dsimp [j];omega,legal,?_⟩
    change lineMiss a e j=1 at one
    unfold lineMiss line nz at one
    split_ifs at one; simp_all

#print axioms positive_slice
#print axioms any_integer_slope
end Windmill.ThreeColors