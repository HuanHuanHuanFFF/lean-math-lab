import PascalThreePacking
import PascalThreeHalf
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
/-- A cell on an actual integer line of slope a and intercept e. -/
def line (a e j : ℕ) := nz (a*j+e) j

theorem line_digit (a e v t : ℕ) (ht:t<3) :
    line a e (3*v+t) = if t≤(a*t+e)%3 then line a ((a*t+e)/3) v else 0 := by
  unfold line
  have x : a*(3*v+t)+e=3*(a*v+(a*t+e)/3)+(a*t+e)%3 := by
    calc
      _=3*(a*v)+(a*t+e) := by ring
      _=_ := by rw [mul_add]; have q:=Nat.div_add_mod (a*t+e) 3; omega
  rw [x,nz_digit _ _ _ _ (by omega) ht]

/-- For every slope a=2 mod 3 and every nonnegative intercept, a complete
ternary interval beginning at column 0 contains exactly 2^m supported cells. -/
theorem affine_lines (a e m : ℕ) (ha:a%3=2) :
    (∑ j ∈ range (3^m), line a e j) = 2^m := by
  induction m generalizing e with
  | zero => simp [line,nz]
  | succ m ih =>
    rw [pow_succ',sum_three]
    let t : ℕ := if e%3=1 then 2 else 1
    have per (v : ℕ) :
        line a e (3*v)+line a e (3*v+1)+line a e (3*v+2) =
        line a (e/3) v+line a ((a*t+e)/3) v := by
      have z:=line_digit a e v 0 (by decide)
      have o:=line_digit a e v 1 (by decide)
      have b:=line_digit a e v 2 (by decide)
      simp only [Nat.add_zero,Nat.mul_zero,Nat.zero_add,zero_le,if_true] at z
      rw [z,o,b];dsimp [t]
      simp only [mul_one]
      split_ifs <;> simp only [mul_one] at * <;> omega
    rw [sum_congr rfl (fun v _ => per v),sum_add_distrib,ih,ih,pow_succ'];omega

/-- Number of legal low-digit residue columns on an eligible row at the
first two ternary digits. Small integer depending on (a mod 9,e mod 9). -/
def B (a e : ℕ) := ∑ r ∈ range 9,
  if (a*r+e)%9<3 then nz ((a*r+e)%9) r else 0

private theorem line_nine (a e v r : ℕ) (hr:r<9) :
    line a e (9*v+r) = line a ((a*r+e)/9) v * nz ((a*r+e)%9) r := by
  have h : a*(9*v+r)+e=9*(a*v+(a*r+e)/9)+(a*r+e)%9 := by
    calc
      _=9*(a*v)+(a*r+e) := by ring
      _=_ := by rw [mul_add];have q:=Nat.div_add_mod (a*r+e) 9;omega
  unfold line;rw [h]
  exact nz_block 2 _ _ _ _ (by norm_num; omega) (by norm_num;omega)

/-- Use the actual third coefficient as the row-selection predicate. -/
def lineMiss (a e j : ℕ) :=
  if (a*j+e).choose 3%3=0 then line a e j else 0

private theorem sample9 (n : ℕ) : n.choose 3%3=0 ↔ n%9<3 := by
  have f:=fixed_col (n/9) (n%9) (by omega)
  rw [show 9*(n/9)+n%9=n by omega] at f
  unfold nz at f
  split_ifs at * <;> omega

theorem line_miss_nine (a e v r : ℕ) (hr:r<9) :
    lineMiss a e (9*v+r) = line a ((a*r+e)/9) v *
    (if (a*r+e)%9<3 then nz ((a*r+e)%9) r else 0) := by
  unfold lineMiss
  rw [if_congr (sample9 _) rfl rfl,line_nine _ _ _ _ hr]
  rw [show a*(9*v+r)+e=9*(a*v)+(a*r+e) by ring]
  simp only [Nat.mul_add_mod_self_left]
  split <;> simp_all

private theorem sum9 (f : ℕ → ℕ) (w : ℕ) :
    (∑ j ∈ range (9*w), f j)=∑ v ∈ range w, ∑ r ∈ range 9, f (9*v+r) := by
  induction w with
  | zero => simp
  | succ w ih => rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

/-- In eligible rows only, the analogous total is B(a,e)*2^m; no large-height
assumption or restriction on the size of the intercept or slope. The first
four columns, if in the range, can be deleted separately for the original domain. -/
theorem affine_selected_lines (a e m : ℕ) (ha:a%3=2) :
    (∑ j ∈ range (9*3^m), lineMiss a e j)=B a e*2^m := by
  rw [sum9,sum_comm]
  unfold B
  rw [sum_mul]
  apply sum_congr rfl
  intro r hr
  rw [sum_congr rfl (fun v _ => line_miss_nine a e v r (mem_range.mp hr)),←sum_mul,
      affine_lines _ _ _ ha,mul_comm]
theorem slope_classification (a : ℕ) :
    (∀ e m : ℕ, (∑ j ∈ range (3^m), line a e j)=2^m) ↔ a%3=2 := by
  refine ⟨?_,fun h e m => affine_lines a e m h⟩
  intro all
  have h:=all 0 1
  rw [show (3:ℕ)^1=3 by decide] at h
  simp only [show 3=2+1 by decide,sum_range_succ,sum_range_zero,zero_add] at h
  have one:=line_digit a 0 0 1 (by decide)
  have two:=line_digit a 0 0 2 (by decide)
  simp only [mul_zero,zero_add,mul_one,add_zero] at one two
  rw [one,two] at h
  simp only [line,mul_zero,zero_add,Nat.choose_zero_right,nz,
    show (1:ℕ)%3=1 by decide,one_ne_zero,if_false] at h
  split_ifs at h <;> omega

theorem B_period (a e : ℕ) : B a e=B (a%9) (e%9) := by
  unfold B;apply sum_congr rfl;intro r hr
  have f : (a*r+e)%9=(a%9*r+e%9)%9 := by
    have con : a ≡ a%9 [MOD 9] := (Nat.mod_modEq _ _).symm
    have ce : e ≡ e%9 [MOD 9] := (Nat.mod_modEq _ _).symm
    exact (con.mul_right r).add ce
  rw [f]

theorem absent_iff (a e : ℕ) :
    (∀ j : ℕ, (a*j+e).choose 3%3=0 → (a*j+e).choose j%3=0) ↔ B a e=0 := by
  constructor
  · intro h
    unfold B
    apply sum_eq_zero
    intro r hr
    split_ifs with ok
    · have hcol:=h r ((sample9 _).mpr ok)
      have z : line a e r=0 := by simp [line,nz,hcol]
      have t:=line_nine a e 0 r (mem_range.mp hr)
      simp only [mul_zero,zero_add,line,nz,Nat.choose_zero_right,
        show (1:ℕ)%3=1 by decide,one_ne_zero,if_false,one_mul] at t
      simpa [line,nz] using (t.symm.trans z)
    · rfl
  · intro h j hel
    let v:=j/9; let r:=j%9
    have hr:r<9 := by dsimp [r];omega
    have hj:9*v+r=j := by dsimp [r,v];omega
    have eval:=line_miss_nine a e v r hr
    have z : (if (a*r+e)%9<3 then nz ((a*r+e)%9) r else 0)=0 :=
      (Finset.sum_eq_zero_iff.mp h) r (mem_range.mpr hr)
    rw [z,mul_zero,hj] at eval
    simpa [lineMiss,hel,line,nz] using eval

theorem classified_zero_offsets (a e : ℕ) (h : a%3=2) :
    B a e=0 ↔
    (a%9=2 ∧ e%9 ∈ ([3,4,5,6] : List ℕ)) ∨
    (a%9=5 ∧ e%9 ∈ ([3,4,7,8] : List ℕ)) ∨
    (a%9=8 ∧ e%9 ∈ ([5,6,7,8] : List ℕ)) := by
  rw [B_period]
  generalize hu : a%9=u
  generalize hv : e%9=v
  have uu : u=2 ∨ u=5 ∨ u=8 := by omega
  have vv : v<9 := by omega
  rcases uu with rfl|rfl|rfl <;> interval_cases v <;> decide

/-- Dropping the four initially illegal columns does not change the criterion:
when B>0 the certified count grows unbounded, so the failures are really present
on the original domain, not just at columns 0,1,2,3. -/
theorem legal_absent_iff (a e : ℕ) (ha:a%3=2) :
    (∀ j : ℕ, 4≤j → 2*j≤a*j+e → (a*j+e).choose 3%3=0 → (a*j+e).choose j%3=0) ↔
    B a e=0 := by
  refine ⟨?_,fun h j _ _ he => (absent_iff a e).2 h j he⟩
  intro h
  have lower : 2≤a := by omega
  have away (j : ℕ) (hj:4≤j) : lineMiss a e j=0 := by
    have hn : 2*j≤a*j+e := (Nat.mul_le_mul_right j lower).trans (Nat.le_add_right _ _)
    unfold lineMiss
    split_ifs with sel
    · simp [line,nz,h j hj hn sel]
    · rfl
  have bd (j : ℕ) : lineMiss a e j ≤ if j<4 then 1 else 0 := by
    by_cases q : j<4
    · simp [q,lineMiss,line,nz];split_ifs <;> omega
    · simp [q,away j (by omega)]
  have lim:=Finset.sum_le_sum (s:=range (9*3^3)) (fun j _ => bd j)
  rw [affine_selected_lines _ _ _ ha] at lim
  have four : (∑ j ∈ range (9*3^3), (if j<4 then 1 else 0))=4 := by
    rw [show 9*3^3=4+239 by decide,sum_range_add];simp;decide
  rw [four] at lim;norm_num at lim;omega

#print axioms legal_absent_iff
#print axioms classified_zero_offsets
#print axioms absent_iff
#print axioms slope_classification
#print axioms affine_lines
#print axioms affine_selected_lines
end Windmill.ThreeColors