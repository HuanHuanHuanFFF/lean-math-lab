import ThirdDepthRetention
import Mathlib.Data.Nat.Digits.Defs
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
set_option autoImplicit false
namespace Windmill.PascalMidTrace
open Windmill.ThirdDepth

def same (n x y : ℕ) : Prop := ∀ e, borrow 3 n x e ↔ borrow 3 n y e
def singletonMid (a : ℕ) : Prop := ∀ j≤2*a, same (2*a) j a → j=a
def trit (n e : ℕ) := (n/3^e)%3

private theorem sum_rems {m n x : ℕ} (hm : 0<m) (hx : x≤n) :
    x%m+(n-x)%m=(if n%m<x%m then m+n%m else n%m) := by
  have eq : (x%m+(n-x)%m)%m = n%m := by rw [←Nat.add_mod,Nat.add_sub_of_le hx]
  have a := Nat.mod_lt x hm
  have b := Nat.mod_lt (n-x) hm
  by_cases h : x%m+(n-x)%m<m
  · rw [Nat.mod_eq_of_lt h] at eq
    rw [if_neg (by omega : ¬n%m<x%m)]
    exact eq
  · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)] at eq
    rw [if_pos (by omega : n%m<x%m)]
    omega

theorem same_iff_sums (a j : ℕ) (hj : j≤2*a) :
    same (2*a) j a ↔ ∀ e, j%3^e+(2*a-j)%3^e=2*(a%3^e) := by
  have ha : a≤2*a := by omega
  have hsub : 2*a-a=a := by omega
  constructor
  · intro h e
    have eqj := sum_rems (m:=3^e) (by positivity) hj
    have eqa := sum_rems (m:=3^e) (by positivity) ha
    rw [hsub] at eqa
    have ex : 2*a%3^e<j%3^e ↔ 2*a%3^e<a%3^e := h e
    rw [eqj,if_congr ex rfl rfl,←eqa]
    omega
  · intro h e
    have eqj := sum_rems (m:=3^e) (by positivity) hj
    have eqa := sum_rems (m:=3^e) (by positivity) ha
    rw [hsub] at eqa
    have hh := h e
    have pp : 0<3^e := by positivity
    unfold borrow
    split at eqj <;> split at eqa <;> omega

private theorem digit_sum {a j e : ℕ} (hj : j≤2*a) (h : same (2*a) j a) :
    trit j e+trit (2*a-j) e=2*trit a e := by
  have lo := (same_iff_sums a j hj).mp h e
  have hi := (same_iff_sums a j hj).mp h (e+1)
  simp only [pow_succ,Nat.mod_mul] at hi
  apply Nat.eq_of_mul_eq_mul_left (show 0<3^e by positivity)
  unfold trit
  nlinarith

private theorem trit_lt (n e : ℕ) : trit n e<3 := Nat.mod_lt _ (by decide)

private theorem ext_trit {x y : ℕ} (h : ∀ e, trit x e=trit y e) : x=y := by
  have eq (e : ℕ) : x%3^e=y%3^e := by
    induction e with
    | zero => simp only [pow_zero,Nat.mod_one]
    | succ e ih =>
      simp only [pow_succ,Nat.mod_mul,ih]
      exact congrArg (fun t => y%3^e+3^e*t) (h e)
  have hx : x<3^(max x y) := lt_of_le_of_lt (le_max_left _ _) (Nat.lt_pow_self (by decide : 1<3))
  have hy : y<3^(max x y) := lt_of_le_of_lt (le_max_right _ _) (Nat.lt_pow_self (by decide : 1<3))
  simpa only [Nat.mod_eq_of_lt hx,Nat.mod_eq_of_lt hy] using eq (max x y)

theorem unique_of_no_one (a : ℕ) (h : ∀e,trit a e≠1) : singletonMid a := by
  intro j hj ht
  apply ext_trit
  intro e
  have d := digit_sum hj ht (e:=e)
  have t₁ := trit_lt a e
  have t₂ := trit_lt j e
  have t₃ := trit_lt (2*a-j) e
  have ne := h e
  omega

private theorem low_survives {a q R k : ℕ} (_hq : 0<q) (_hR : 0<R) (hk : 0<k)
    (lb : q≤a%R) (ub : a%R+q<R) :
    q≤a%(R*k) ∧ a%(R*k)+q<R*k := by
  rw [Nat.mod_mul]
  have aa := Nat.mod_lt (a/R) hk
  have bound := Nat.mul_le_mul_left R (Nat.succ_le_of_lt aa)
  rw [Nat.mul_succ] at bound
  omega

private theorem step_stable {a q m : ℕ} (hm : 0<m) (l : q≤a%m) (u : a%m+q<m) :
    (a+q)%m+(a-q)%m=2*(a%m) := by
  have lo : a-q=m*(a/m)+(a%m-q) := by have := Nat.div_add_mod a m;omega
  have hi : (a+q)%m=a%m+q := by
    rw [←Nat.mod_add_mod,Nat.mod_eq_of_lt u]
  have small : a%m-q<m := by have := Nat.mod_lt a hm;omega
  rw [hi,lo,Nat.mul_add_mod,Nat.mod_eq_of_lt small]
  omega

theorem partner_of_one (a e : ℕ) (h : trit a e=1) :
    a+3^e≤2*a ∧ same (2*a) (a+3^e) a := by
  let q := 3^e
  have hq : 0<q := by dsimp [q];positivity
  have dig : (a/q)%3=1 := h
  have cert : a%(q*3)=a%q+q := by rw [Nat.mod_mul,dig,Nat.mul_one]
  have low : q≤a%(q*3) := by omega
  have upper : a%(q*3)+q<q*3 := by have := Nat.mod_lt a hq;omega
  have qa : q≤a := low.trans (Nat.mod_le _ _)
  constructor
  · change a+q≤2*a;omega
  apply (same_iff_sums a (a+q) (by omega)).mpr
  intro m
  have dif : 2*a-(a+q)=a-q := by omega
  rw [dif]
  by_cases le : m≤e
  · have dvd : 3^m∣q := pow_dvd_pow _ le
    obtain ⟨k,hk⟩ := dvd
    rw [hk,Nat.add_mul_mod_self_left]
    have lo : a-3^m*k+3^m*k=a := by omega
    have eq := congrArg (fun t=>t%3^m) lo
    rw [Nat.add_mul_mod_self_left] at eq
    rw [eq]
    omega
  · have dvd : q*3 ∣ 3^m := by
      change 3^e*3 ∣ 3^m
      rw [←pow_succ]
      exact pow_dvd_pow _ (by omega)
    obtain ⟨k,hk⟩ := dvd
    have pk : 0<k := by
      by_contra! nk
      have z : k=0 := by omega
      have := pow_pos (by decide : 0<3) m
      simp_all
    have qr : 0<q*3 := by positivity
    have pair := low_survives hq qr pk low upper
    rw [hk]
    exact step_stable (by positivity) pair.1 pair.2

theorem singleton_iff_no_one (a : ℕ) : singletonMid a ↔ ∀e,trit a e≠1 := by
  refine ⟨?_,unique_of_no_one a⟩
  intro s e h
  have pp := partner_of_one a e h
  have eq := s _ pp.1 pp.2
  have pos : 0<3^e := by positivity
  omega

def avoids (d n : ℕ) : Prop := ∀ e, trit n e ≠ d

theorem avoids_split (d n : ℕ) : avoids d n ↔ n%3≠d ∧ avoids d (n/3) := by
  have hi (e : ℕ) : trit (n/3) e = trit n (e+1) := by
    unfold trit
    rw [Nat.div_div_eq_div_mul,pow_succ',Nat.mul_comm 3 (3^e)]
  constructor
  · intro h
    exact ⟨by simpa [trit] using h 0,fun e => by rw [hi];exact h _⟩
  · rintro ⟨lo,rest⟩ (_|e)
    · simpa [trit] using lo
    · rw [←hi]
      exact rest e

theorem clean_double (a : ℕ) : avoids 1 (2*a) ↔ avoids 2 a := by
  induction a using Nat.strong_induction_on with
  | h a ih =>
    by_cases zero : a=0
    · subst a
      simp [avoids,trit]
    rw [avoids_split 1,avoids_split 2]
    have rem := Nat.mod_lt a (by decide : 0<3)
    have d := Nat.div_add_mod a 3
    by_cases two : a%3=2
    · have one : 2*a%3=1 := by omega
      simp [one,two]
    have small : a/3<a := by omega
    have val : 2*a/3=2*(a/3) := by omega
    have nz : 2*a%3≠1 := by omega
    rw [val,ih _ small]
    simp [nz,two]

def hasSingleton (n : ℕ) : Prop := ∃ j≤n, ∀ k≤n, same n k j → k=j

theorem hasSingleton_even (a : ℕ) : hasSingleton (2*a) ↔ singletonMid a := by
  constructor
  · rintro ⟨j,hj,uniq⟩
    have ref : same (2*a) (2*a-j) j := by
      intro e
      rw [←residue_borrow 3 (2*a) (2*a-j) e (Or.inl rfl) (Nat.sub_le _ _),
          ←residue_borrow 3 (2*a) j e (Or.inl rfl) hj,Nat.sub_sub_self hj,Nat.add_comm]
    have eq := uniq _ (Nat.sub_le _ _) ref
    have mid : j=a := by omega
    simpa only [mid,singletonMid] using uniq
  · intro s
    exact ⟨a,by omega,s⟩

/-- A singleton anywhere on the entire ternary-trace partition of row
4*2^h exists exactly for a power 2^h omitting ternary 2 (Erdős 406). -/
theorem power_trace_iff (h : ℕ) : hasSingleton (4*2^h) ↔ avoids 2 (2^h) := by
  rw [show 4*2^h=2*(2*2^h) by ring,hasSingleton_even,singleton_iff_no_one]
  exact clean_double _

/-- Match the actual list predicate used by Formal Conjectures, Erdős #406. -/
theorem avoids_two_iff_digits (n : ℕ) : avoids 2 n ↔ Nat.digits 3 n ⊆ [0,1] := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases z : n=0
    · subst n
      simp [avoids,trit]
    have pos : 0<n := by omega
    have sm : n/3<n := by omega
    rw [avoids_split,Nat.digits_def' (by decide : 1<3) pos,List.cons_subset,←ih _ sm]
    have rem := Nat.mod_lt n (by decide : 0<3)
    simp only [List.mem_cons,List.not_mem_nil,or_false]
    exact and_congr (by omega) Iff.rfl

theorem power_trace_iff_digits (h : ℕ) :
    hasSingleton (4*2^h) ↔ Nat.digits 3 (2^h) ⊆ [0,1] :=
  (power_trace_iff h).trans (avoids_two_iff_digits _)

#print axioms power_trace_iff_digits
#print axioms clean_double
#print axioms power_trace_iff
#print axioms same_iff_sums
#print axioms unique_of_no_one
#print axioms partner_of_one
#print axioms singleton_iff_no_one
end Windmill.PascalMidTrace