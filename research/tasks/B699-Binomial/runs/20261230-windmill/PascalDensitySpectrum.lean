import Mathlib.Data.Rat.Defs
import SparsePascalSurvival
set_option autoImplicit false
namespace Windmill.PascalSpectrum
/-- Backwards evaluation of a suffix that starts with k maximal digits.
t is the remaining number of allowed outgoing borrows; F is an arbitrary tail. -/
def maxRun (p : ℕ) (F : Bool → ℕ → ℚ) : ℕ → Bool → ℕ → ℚ
| 0, b,t => F b t
| k+1,false,t => maxRun p F k false t
| k+1,true,0 => ((p:ℚ)-1)/p * maxRun p F k false 0
| k+1,true,t+1 => ((p:ℚ)-1)/p * maxRun p F k false (t+1) +
                    (1/(p:ℚ))*maxRun p F k true t

@[simp] theorem noIncoming (p : ℕ) (F : Bool → ℕ → ℚ) (k t : ℕ) :
 maxRun p F k false t = F false t := by
 induction k with | zero => rfl | succ k ih => simpa only [maxRun] using ih

theorem saturated (p : ℕ) (F : Bool → ℕ → ℚ) (t k : ℕ) (b:Bool) :
 maxRun p F (t+1+k) b t = maxRun p F (t+1) b t := by
 cases b with
 | false => simp
 | true =>
   induction t generalizing k with
   | zero => rw [show 0+1+k=k+1 by omega];simp [maxRun]
   | succ t ih =>
     rw [show t+1+1+k=(t+1+k)+1 by omega]
     simp only [maxRun,noIncoming,ih]

theorem twoDigitCeiling (p k d : ℕ) (hp:2≤p) (hk:0<k) (hd:d+2≤p) :
 (2*p-1)*((d+1)*(k+1)) ≤ 2*(p-1)*(p*k+d+1) := by
 have e : 0 ≤ ((p:ℤ)-1)*((k:ℤ)-1) := mul_nonneg (by omega) (by omega)
 have f : 0 ≤ ((p:ℤ)-2-d)*((2*(p:ℤ)-1)*k+1) :=
   mul_nonneg (by omega) (by have g : 0 ≤ (2*(p:ℤ)-1)*(k:ℤ) := mul_nonneg (by omega) (by omega); omega)
 zify [show 1≤2*p by omega,show 1≤p by omega]
 nlinarith

open Windmill.SparsePascal Windmill.FixedRowMixture

private theorem mass_zero (p m : ℕ) : mass p m 0=1 := by
 induction m with | zero => rfl | succ m ih => simp [mass,ih]

private theorem digit_mass_le (p m n : ℕ) (hp:0<p) : mass p m n≤n+1 := by
 induction m generalizing n with
 | zero => simp [mass]
 | succ m ih =>
   rw [mass]
   have a:=Nat.mod_lt n hp
   have z:=Nat.mod_add_div n p
   calc
    _ ≤ (n%p+1)*(n/p+1) := Nat.mul_le_mul_left _ (ih _)
    _ = (n%p+1)*(n/p)+(n%p+1) := by ring
    _ ≤ p*(n/p)+(n%p+1) := Nat.add_le_add_right (Nat.mul_le_mul_right _ (by omega)) _
    _ = n+1 := by omega

theorem finite_gap (p m n : ℕ) (hp:2≤p) (hn:n<p^m) :
 mass p m n=n+1 ∨ (2*p-1)*mass p m n≤2*(p-1)*(n+1) := by
 induction m generalizing n with
 | zero => left; simp [mass] at *;omega
 | succ m ih =>
   have hb:0<p:=by omega
   have k:=Nat.div_add_mod n p
   have hi:n/p<p^m := by apply (Nat.div_lt_iff_lt_mul hb).mpr;simpa only [pow_succ] using hn
   have d:=Nat.mod_lt n hb
   by_cases thin:n<p
   · left;simp [mass,Nat.mod_eq_of_lt thin,Nat.div_eq_of_lt thin,mass_zero]
   · have high:0<n/p:=Nat.div_pos (by omega) hb
     by_cases maximal:n%p+1=p
     · have shape:n+1=p*(n/p+1):=by rw [Nat.mul_add,Nat.mul_one];omega
       rw [mass,maximal,shape]
       rcases ih _ hi with h|h
       · left;rw [h]
       · right
         calc
          _ = p*((2*p-1)*mass p m (n/p)) := by ring
          _ ≤ p*(2*(p-1)*(n/p+1)) := Nat.mul_le_mul_left _ h
          _ = _ := by ring
     · right
       have key:=twoDigitCeiling p (n/p) (n%p) hp high (by omega)
       rw [mass]
       calc
        _ ≤ (2*p-1)*((n%p+1)*(n/p+1)) :=
            Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (digit_mass_le _ _ _ hb))
        _ ≤ _ := by simpa only [Nat.div_add_mod] using key

theorem whole_row_gap {p n : ℕ} (fixed:p=3 ∨ p=5) :
 let C:=∑ j ∈ Finset.range (n+1),survives p n j
 C=n+1 ∨ (2*p-1)*C≤2*(p-1)*(n+1) := by
 have hp:2≤p:=by rcases fixed with rfl|rfl <;> decide
 have hn:=Nat.lt_pow_succ_log_self (by omega:1<p) n
 dsimp only
 rw [actual_mass p _ _ fixed hn]
 exact finite_gap p _ n hp hn

#print axioms whole_row_gap
#print axioms saturated
#print axioms twoDigitCeiling
end Windmill.PascalSpectrum