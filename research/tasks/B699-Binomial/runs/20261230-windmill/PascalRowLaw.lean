import PascalCarryMass
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
set_option autoImplicit false
namespace Windmill.PascalRowLaw
open Windmill.CarryMass
private theorem step (p a d : ℕ) (hp : 1<p) (hd : d<p) :
    s p (d+p*a)=d+s p a := by
  by_cases hz : d=0 ∧ a=0
  · obtain ⟨rfl,rfl⟩ := hz; simp [s]
  · have h : d≠0 ∨ a≠0 := by omega
    simp [s,Nat.digits_add p hp d a hd h]
theorem digit_block (p t h r : ℕ) (hp : 1<p) (hr : r<p^t) :
    s p (h*p^t+r)=s p h+s p r := by
  induction t generalizing r with
  | zero =>
    have z : r=0 := by simpa using hr
    simp [z,s]
  | succ t ih =>
    have hh : 0<p := by omega
    have h1 : r/p < p^t := by
      apply (Nat.div_lt_iff_lt_mul hh).2
      simpa [pow_succ] using hr
    have h2 := Nat.mod_add_div r p
    have h3 : r%p < p := Nat.mod_lt _ hh
    have e : h*p^(t+1)+r = r%p+p*(h*p^t+r/p) := by
      rw [pow_succ]; nlinarith only [h2]
    rw [e,step p _ _ hp h3,ih _ h1]
    have hh' := step p (r/p) (r%p) hp h3
    rw [Nat.mod_add_div] at hh'
    omega
private theorem oneDigit (p : ℕ) (hp : 1<p) : s p 1=1 := by simpa [s] using step p 0 1 hp hp
private theorem leg (p n k : ℕ) [Fact p.Prime] (hk:k≤n) :
    s p (n-k)+s p k=s p n+(p-1)*padicValNat p (n.choose k) := by
  simpa [Nat.sub_add_cancel hk] using sum_add_carries p (n-k) k
theorem rectangle {p t H A r v : ℕ} [hp : Fact p.Prime]
    (hA:A<H) (hr:r<p^t) (hv:v<p^t) :
    padicValNat p ((H*p^t+r).choose (A*p^t+v)) =
      padicValNat p (H.choose A)+padicValNat p ((p^t+r).choose v)+
      (if r<v then padicValNat p (H-A) else 0) := by
  have hp' := hp.out.one_lt
  have ht : 0 < p^t := pow_pos hp.out.pos _
  have hfac : 0 < p-1 := by omega
  have hsH:=digit_block p t H r hp' hr
  have hsA:=digit_block p t A v hp' hv
  have hs1:=digit_block p t 1 r hp' hr
  simp only [one_mul,oneDigit p hp'] at hs1
  have hb : A*p^t+v ≤ H*p^t+r := by
    have h := Nat.mul_le_mul_right (p^t) (show A+1≤H by omega)
    rw [Nat.add_mul,one_mul] at h; omega
  have hbase := leg p (H*p^t+r) (A*p^t+v) hb
  have hhi:=leg p H A hA.le
  have hlo:=leg p (p^t+r) v (by omega)
  rw [hsH,hsA] at hbase
  rw [hs1] at hlo
  apply Nat.eq_of_mul_eq_mul_left hfac
  rw [Nat.mul_add,Nat.mul_add]
  by_cases h : r<v
  · rw [if_pos h]
    let a:=H-A-1
    let w:=p^t+r-v
    have hw : w<p^t := by dsimp [w];omega
    have vwa : v+w=p^t+r := by dsimp [w];omega
    have aA : a+A+1=H := by dsimp [a];omega
    have ssub : H*p^t+r-(A*p^t+v)=a*p^t+w := by
      apply Nat.sub_eq_of_eq_add
      rw [←aA]; nlinarith only [vwa]
    rw [ssub,digit_block p t a w hp' hw] at hbase
    have hunit:=leg p (H-A) 1 (by omega)
    rw [Nat.choose_one_right,oneDigit p hp'] at hunit
    change s p a + 1 = _ at hunit
    change s p w + s p v = _ at hlo
    omega
  · rw [if_neg h,Nat.mul_zero,Nat.add_zero]
    have hw : r-v<p^t := by omega
    have aa : H-A+A=H := Nat.sub_add_cancel hA.le
    have e : H*p^t+r-(A*p^t+v)=(H-A)*p^t+(r-v) := by
      apply Nat.sub_eq_of_eq_add
      have vv : r-v+v=r := Nat.sub_add_cancel (by omega)
      have aw:=congrArg (·*p^t) aa
      simp only [Nat.add_mul] at aw
      omega
    have e' : p^t+r-v=1*p^t+(r-v) := by omega
    rw [e,digit_block p t (H-A) (r-v) hp' hw] at hbase
    rw [e',digit_block p t 1 (r-v) hp' hw,oneDigit p hp'] at hlo
    omega
/-- One-step update on the upper word (denominator-free; usable across a block boundary). -/
theorem neighbor {p H A : ℕ} [Fact p.Prime] (hA : A<H) :
    padicValNat p (H.choose (A+1)) + padicValNat p (A+1) =
      padicValNat p (H.choose A) + padicValNat p (H-A) := by
  have e := Nat.choose_succ_right_eq H A
  have e' : H.choose (A+1)*(A+1)=H.choose A*(H-A) := by
    simpa [Nat.mul_comm] using e
  have eo := congrArg (padicValNat p) e'
  simpa [padicValNat.mul (Nat.choose_ne_zero (show A+1≤H by omega)) (show A+1≠0 by omega),
    padicValNat.mul (Nat.choose_ne_zero hA.le) (show H-A≠0 by omega)] using eo

noncomputable def go (p : ℝ) (d : ℕ) (m : ℝ) := (p-1-(d:ℝ)+m)/p
noncomputable def lastP (p : ℝ) (l : List ℕ) (m : ℝ) : ℝ :=
  l.foldl (fun u d => go p d u) m
noncomputable def totalP (p : ℝ) : List ℕ → ℝ → ℝ
  | [], _ => 0
  | d::ds, m => go p d m+totalP p ds (go p d m)
theorem forgetting (p x y : ℝ) (ds : List ℕ) (hp : p≠0) :
    lastP p ds x-lastP p ds y=(x-y)/p^ds.length := by
  induction ds generalizing x y with
  | nil => simp [lastP]
  | cons d ds ih =>
    change lastP p ds (go p d x)-lastP p ds (go p d y)=_
    rw [ih];simp only [List.length_cons,pow_succ,go]
    field_simp;ring
theorem mean_identity (p m : ℝ) (ds : List ℕ) (hp:p≠0) :
    (p-1)*totalP p ds m =
      (ds.map (fun d : ℕ => p-1-(d:ℝ))).sum + m-lastP p ds m := by
  induction ds generalizing m with
  | nil => simp [totalP,lastP]
  | cons d ds ih =>
    have h := ih (go p d m)
    change (p-1)*(go p d m +totalP p ds (go p d m)) =
      (p-1-(d:ℝ)+(ds.map (fun a : ℕ => p-1-(a:ℝ))).sum)+m-lastP p ds (go p d m)
    have h' : p*go p d m = p-1-(d:ℝ)+m := by unfold go; field_simp
    linarith only [h,h',show (p-1)*(go p d m+totalP p ds (go p d m))=
       p*go p d m-go p d m+(p-1)*totalP p ds (go p d m) by ring]
theorem binary_square (m b : ℝ) (h:b=0 ∨ b=1) :
   (b-m)^2=(1-2*m)*(b-m)+m*(1-m) := by rcases h with rfl|rfl <;> ring
#print axioms neighbor
#print axioms forgetting
#print axioms mean_identity
#print axioms binary_square
#print axioms digit_block
#print axioms rectangle
end Windmill.PascalRowLaw