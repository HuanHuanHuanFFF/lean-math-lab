import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.IntervalCases
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.FixedRowMixture

/-- Pure digit count; base b is specified in advance. -/
def mass (b : ℕ) : ℕ → ℕ → ℕ
| 0,_ => 1
| m+1,n => (n%b+1)*mass b m (n/b)

/-- A truncated digit mask, 0 or 1. -/
def mask (b : ℕ) : ℕ → ℕ → ℕ → ℕ
| 0,_,_ => 1
| m+1,n,j => if j%b≤n%b then mask b m (n/b) (j/b) else 0

private theorem blocks (b L:ℕ) (f:ℕ→ℕ) :
 ∑ j ∈ range (b*L), f j = ∑ k ∈ range L,∑ r ∈ range b,f (b*k+r) := by
 induction L with
 | zero => simp
 | succ L ih =>
   rw [Nat.mul_succ,Finset.sum_range_add,ih,Finset.sum_range_succ]

private theorem clip (b d w : ℕ) (hd:d<b) :
 (∑ r ∈ range b, if r≤d then w else 0) = (d+1)*w := by
 rw [show b=(d+1)+(b-(d+1)) by omega,Finset.sum_range_add]
 have l : (∑ r ∈ range (d+1),if r≤d then w else 0) = ∑ _r ∈ range (d+1),w := by
   apply sum_congr rfl
   intro r hr
   rw [if_pos (by simpa using hr : r≤d)]
 have h : (∑ r ∈ range (b-(d+1)),if d+1+r≤d then w else 0)=0 := by
   apply sum_eq_zero
   intro r _
   rw [if_neg (by omega)]
 rw [l,h];simp

/-- In every aligned column block, the exact number depends only on the low row digits. -/
theorem column_block (b m n V : ℕ) (hb:0<b) :
 ∑ j ∈ range (b^m),mask b m n (b^m*V+j) = mass b m n := by
 induction m generalizing n with
 | zero => simp [mask,mass]
 | succ m ih =>
   rw [pow_succ',blocks]
   calc
   _ = ∑ w ∈ range (b^m),(n%b+1)*mask b m (n/b) (b^m*V+w) := by
     apply sum_congr rfl
     intro w _
     rw [←clip b (n%b) (mask b m (n/b) (b^m*V+w)) (Nat.mod_lt _ hb)]
     apply sum_congr rfl
     intro r hr
     have rb:r<b:=mem_range.mp hr
     rw [show b*b^m*V+(b*w+r)=b*(b^m*V+w)+r by ring,mask,
         Nat.mul_add_mod,Nat.mod_eq_of_lt rb,Nat.mul_add_div hb,Nat.div_eq_of_lt rb,Nat.add_zero]
   _ = _ := by rw [←Finset.mul_sum,ih];rfl

/-- Explicit finite upper bound before any averaging or limiting argument. -/
theorem prefix_bound (b m n L : ℕ) (hb:0<b) :
 (∑ j ∈ range L,mask b m n j) ≤ (L/(b^m)+1)*mass b m n := by
 let B:=b^m
 have bp:0<B:=pow_pos hb _
 have bl:L<B*(L/B+1):=by
   have e:=Nat.div_add_mod L B
   have z:=Nat.mod_lt L bp
   rw [mul_add,mul_one];omega
 calc
 _ ≤ ∑ j ∈ range (B*(L/B+1)),mask b m n j := by
   apply Finset.sum_le_sum_of_subset_of_nonneg (range_mono bl.le)
   intro _ _ _;omega
 _ = ∑ v ∈ range (L/B+1),mass b m n := by
   rw [blocks]
   apply sum_congr rfl
   intro v _
   exact column_block b m n v hb
 _ = _ := by simp [B]

/-- All integral moments of the complete digit box have a product formula. -/
theorem moment (b m h : ℕ) (hb:0<b) :
 (∑ n ∈ range (b^m),(mass b m n)^h) = (∑ r ∈ range b,(r+1)^h)^m := by
 induction m with
 | zero => simp [mass]
 | succ m ih =>
   rw [pow_succ',blocks]
   calc
   _ = ∑ v ∈ range (b^m),(∑ r ∈ range b,(r+1)^h)*(mass b m v)^h := by
     apply sum_congr rfl
     intro v _
     rw [Finset.sum_mul]
     apply sum_congr rfl
     intro r hr
     have rb:r<b:=mem_range.mp hr
     rw [mass,Nat.mul_add_mod,Nat.mod_eq_of_lt rb,Nat.mul_add_div hb,Nat.div_eq_of_lt rb,
       Nat.add_zero,mul_pow]
     simp
   _ = _ := by rw [←Finset.mul_sum,ih,pow_succ']

/-- Link to the actual binomial coefficient, only at the two named colors. -/
theorem passive_mask (b : ℕ) (fixed:b=3 ∨ b=5) (m n j : ℕ)
    (alive:¬b∣n.choose j) : mask b m n j=1 := by
 have prime:b.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact b.Prime:=⟨prime⟩
 induction m generalizing n j with
 | zero => rfl
 | succ m ih =>
   have z:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=j) (p:=b)
   change n.choose j%b=((n%b).choose (j%b)*(n/b).choose (j/b))%b at z
   have nz:n.choose j%b≠0:=fun h=>alive (Nat.dvd_of_mod_eq_zero h)
   have hlow:j%b≤n%b := by
     by_contra! q
     rw [Nat.choose_eq_zero_of_lt q,zero_mul,Nat.zero_mod] at z
     exact nz z
   have hi:¬b∣(n/b).choose (j/b):=by
     intro w
     have dd:=dvd_mul_of_dvd_right w ((n%b).choose (j%b))
     exact nz (z.trans (Nat.mod_eq_zero_of_dvd dd))
   rw [mask,if_pos hlow,ih _ _ hi]

/-- Which of the two fixed colors are actually present in the third column. -/
theorem third_three (n : ℕ) : (3∣n.choose 3) ↔ n%9<3 := by
 let _ : Fact (Nat.Prime 3) := ⟨by decide⟩
 have z:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=3) (p:=3)
 change n.choose 3%3= ((n%3).choose 0*(n/3).choose 1)%3 at z
 rw [Nat.choose_zero_right,Nat.choose_one_right,one_mul] at z
 rw [Nat.dvd_iff_mod_eq_zero,z];omega

theorem third_five (n : ℕ) : (5∣n.choose 3) ↔ n%5<3 := by
 let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
 have z:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=3) (p:=5)
 change n.choose 3%5= ((n%5).choose 3*(n/5).choose 0)%5 at z
 rw [Nat.choose_zero_right,mul_one] at z
 rw [Nat.dvd_iff_mod_eq_zero,z]
 have h:n%5<5:=Nat.mod_lt _ (by decide)
 generalize n%5=t at *
 interval_cases t <;> decide

/-- One period of the two row indicators for the third column. -/
theorem residue_masses :
 ((List.range 45).filter (fun n=> n%9<3 ∧ n%5<3)).length=9 ∧
 ((List.range 45).filter (fun n=> n%9<3 ∧ 3≤n%5)).length=6 ∧
 ((List.range 45).filter (fun n=> 3≤n%9 ∧ n%5<3)).length=18 ∧
 ((List.range 45).filter (fun n=> 3≤n%9 ∧ 3≤n%5)).length=12 := by decide +kernel

def act3 (u : ℕ) := if u%9=0 then 12 else if u%3=0 then 0 else 4
def act5 (u : ℕ) := if u%5=0 then 12 else 6
def orbitCounts (u : ℕ) : Prop :=
 ((List.range 12).filter (fun h=> (u*2^h)%9<3)).length=act3 u ∧
 ((List.range 12).filter (fun h=> (u*2^h)%5<3)).length=act5 u ∧
 12*((List.range 12).filter (fun h=>(u*2^h)%9<3 ∧ (u*2^h)%5<3)).length=act3 u*act5 u

instance (u:ℕ) : Decidable (orbitCounts u) := by unfold orbitCounts;infer_instance

private theorem orbit_cert : (List.range 45).all (fun u=>decide (orbitCounts u))=true := by
  decide +kernel

theorem orbit_period (u : ℕ) (hu:u<45) : orbitCounts u := by
 have e:=orbit_cert
 rw [List.all_eq_true] at e
 simpa using e u (List.mem_range.mpr hu)

#print axioms orbit_period
#print axioms prefix_bound
#print axioms third_three
#print axioms third_five
#print axioms column_block
#print axioms moment
#print axioms passive_mask
#print axioms residue_masses
end Windmill.FixedRowMixture