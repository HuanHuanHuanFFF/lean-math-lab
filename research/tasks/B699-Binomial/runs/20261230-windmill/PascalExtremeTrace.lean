import PascalTraceCubes
import PascalTraceBoundary
set_option autoImplicit false
namespace Windmill.PascalExtremeTrace
open Windmill.PascalMidTrace Windmill.PascalTraceCubes Windmill.ThirdDepth
def carry (n j e:ℕ) := if n%3^e<j%3^e then 1 else 0
def active (d:ℕ) := if d=0 then 0 else 1
def free (d:ℕ) := if 2≤width d then 1 else 0
def symbol (n j e:ℕ) := trit j e+trit (n-j) e

private theorem cut {n j:ℕ} (hj:j≤n) (e:ℕ) :
 j%3^e+(n-j)%3^e = n%3^e+3^e*carry n j e := by
 let q:=3^e
 have hq:0<q:=by dsimp [q];positivity
 have eq : (j%q+(n-j)%q)%q=n%q := by rw [←Nat.add_mod,Nat.add_sub_of_le hj]
 have a:=Nat.mod_lt j hq
 have b:=Nat.mod_lt (n-j) hq
 change j%q+(n-j)%q=n%q+q*(if n%q<j%q then 1 else 0)
 by_cases h:j%q+(n-j)%q<q
 · rw [Nat.mod_eq_of_lt h] at eq
   rw [if_neg (by omega)]
   omega
 · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)] at eq
   rw [if_pos (by omega)]
   omega

theorem edge_identity {n j:ℕ} (hj:j≤n) (e:ℕ) :
 symbol n j e+carry n j e=trit n e+3*carry n j (e+1) := by
 have lo:=cut hj e
 have hi:=cut hj (e+1)
 simp only [pow_succ,Nat.mod_mul] at hi
 apply Nat.eq_of_mul_eq_mul_left (show 0<3^e by positivity)
 unfold symbol trit
 nlinarith

theorem local_bounds {n j:ℕ} (hj:j≤n) (e:ℕ) :
 active (trit n e)≤ free (symbol n j e)+carry n j e+carry n j (e+1) ∧
 carry n j (e+1)≤active (trit n e)+free (symbol n j e) := by
 have eq:=edge_identity hj e
 have tr: trit n e<3:=Nat.mod_lt _ (by decide)
 have z1:trit j e<3:=Nat.mod_lt _ (by decide)
 have z2:trit (n-j) e<3:=Nat.mod_lt _ (by decide)
 have sy:symbol n j e≤4:=by unfold symbol;omega
 have c1:carry n j e≤1:= by unfold carry;split<;>omega
 have c2:carry n j (e+1)≤1:= by unfold carry;split<;>omega
 unfold active free width
 simp only [if_pos sy]
 split <;> split <;> omega

def digitCount (n l:ℕ) := ∑e ∈ Finset.range l,active (trit n e)
def freedom (n j l:ℕ) := ∑e ∈ Finset.range l,free (symbol n j e)
def steps (n j l:ℕ) := ∑e ∈ Finset.range l,carry n j (e+1)

theorem quantitative {n j:ℕ} (hj:j≤n) (l:ℕ) :
 digitCount n l≤freedom n j l+2*steps n j l ∧ steps n j l≤digitCount n l+freedom n j l := by
 have before : (∑e ∈ Finset.range l,carry n j e) ≤ steps n j l := by
   have tel : (∑e ∈ Finset.range l,carry n j e)+carry n j l=steps n j l:=by
     induction l with
     | zero => simp [steps,carry,Nat.mod_one]
     | succ l ih =>
       simpa [steps,Finset.sum_range_succ,Nat.add_assoc] using congrArg (·+carry n j (l+1)) ih
   omega
 have one:=Finset.sum_le_sum (s:=Finset.range l) (fun e _=>(local_bounds hj e).1)
 have two:=Finset.sum_le_sum (s:=Finset.range l) (fun e _=>(local_bounds hj e).2)
 simp only [Finset.sum_add_distrib] at one two
 unfold digitCount freedom steps at *
 omega

theorem actual_steps {n j l:ℕ} (hj:j≤n) (hl:Nat.log 3 n≤l) :
 steps n j l=padicValNat 3 (n.choose j) := by
 let _ : Fact (Nat.Prime 3) := ⟨by decide⟩
 rw [padicValNat_choose hj (show Nat.log 3 n<l+1 by omega)]
 have eq : ((Finset.Ico 1 (l+1)).filter (fun e=>3^e≤j%3^e+(n-j)%3^e))=
   ((Finset.Ico 1 (l+1)).filter (fun e=>n%3^e<j%3^e)) := by
   apply Finset.filter_congr
   intro e _
   exact residue_borrow 3 n j e (Or.inl rfl) hj
 rw [eq,Finset.card_filter,Finset.sum_Ico_eq_sum_range]
 simp [steps,carry,Nat.add_comm]

theorem actual_extremes {n j l:ℕ} (hj:j≤n) (hl:Nat.log 3 n≤l) :
 digitCount n l≤freedom n j l+2*padicValNat 3 (n.choose j) ∧
 padicValNat 3 (n.choose j)≤digitCount n l+freedom n j l := by
 rw [←actual_steps hj hl]
 exact quantitative hj l

/-- A quinary low cylinder simultaneously forces a block of actual borrows,
not just a probability in a digit model. -/
theorem quinary_block {n j D k r:ℕ} (hj:j≤n) (hp:1≤k) (_hk:k≤D)
 (hn:n%5^D=r) (hjlow:r<j%5^k) :
 D+1-k≤padicValNat 5 (n.choose j) := by
 apply le_trans _ (Windmill.PascalTraceBoundary.lowCount_le 5 n j D (Or.inr rfl) hj)
 rw [←Nat.card_Icc k D]
 apply Finset.card_le_card
 intro e h
 obtain ⟨lo,hi⟩:=Finset.mem_Icc.mp h
 have dv:=pow_dvd_pow 5 hi
 have dvj:=pow_dvd_pow 5 lo
 have nr:=Nat.mod_mod_of_dvd n dv
 have jr:=Nat.mod_mod_of_dvd j dvj
 have jrBound:j%5^k≤j%5^e:=jr ▸ Nat.mod_le _ _
 have rsmall:r<5^e:=lt_trans hjlow (lt_of_le_of_lt jrBound (Nat.mod_lt _ (by positivity)))
 have nrEq : n%5^e=r:=by rw [←nr,hn,Nat.mod_eq_of_lt rsmall]
 exact Finset.mem_filter.mpr ⟨Finset.mem_Icc.mpr ⟨by omega,hi⟩,by omega⟩

#print axioms actual_extremes
#print axioms actual_steps
#print axioms quinary_block
#print axioms edge_identity
#print axioms local_bounds
#print axioms quantitative
end Windmill.PascalExtremeTrace