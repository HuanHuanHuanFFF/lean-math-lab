import PascalThreeBorrow
import Mathlib.Data.Nat.Choose.Factorization
import Mathlib.NumberTheory.Padics.PadicVal.Defs
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

/-- Outgoing borrow at position k, computed from whole low blocks rather than
by trusting a recursive digit tracker. -/
def wrap (n j : ℕ) (b : Bool) (k : ℕ) : ℕ :=
  if n%(3^(k+1))<j%(3^(k+1))+bit b then 1 else 0

private theorem wrap_start (n j : ℕ) (b : Bool) :
    wrap n j b 0 = bit (borrow n j b) := by
  cases b <;> simp [wrap,borrow,bit,decide_eq_true_eq]

private theorem wrap_step (n j : ℕ) (b : Bool) (k : ℕ) :
    wrap n j b (k+1) = wrap (n/3) (j/3) (borrow n j b) k := by
  unfold wrap
  rw [pow_succ' 3 (k+1), Nat.mod_mul,Nat.mod_mul]
  cases b <;> simp only [borrow,bit,Bool.false_eq_true,if_false,if_true,decide_eq_true_eq] <;>
    split_ifs <;> omega

theorem path_counts_wraps (n j : ℕ) (b : Bool) (l : List Bool)
    (h : matchPath n j b l=1) :
    l.count true = ∑ i ∈ range l.length,wrap n j b i := by
  induction l generalizing n j b with
  | nil => simp
  | cons t tail ih =>
    have sel : borrow n j b=t := by
      by_contra ne; simp [matchPath,ne] at h
    have q : matchPath (n/3) (j/3) t tail=1 := by simpa [matchPath,sel] using h
    rw [List.length_cons,sum_range_succ',wrap_start,sel]
    simp_rw [wrap_step,sel]
    rw [←ih _ _ _ q]
    cases t <;> simp [bit]

private theorem adding_wrap {n j d : ℕ} (hj:j≤n) (hd:0<d) :
    d≤j%d+(n-j)%d ↔ n%d<j%d := by
  have e : n%d=(j%d+(n-j)%d)%d := by rw [←Nat.add_mod,show j+(n-j)=n by omega]
  have a:=Nat.mod_lt j hd
  have b:=Nat.mod_lt (n-j) hd
  by_cases w : d≤j%d+(n-j)%d
  · rw [e,Nat.mod_eq_sub_mod w,Nat.mod_eq_of_lt (by omega : j%d+(n-j)%d-d<d)]
    omega
  · rw [e,Nat.mod_eq_of_lt (by omega : j%d+(n-j)%d<d)];omega

/-- In a horizon n<3^(m+1), m low borrow bits account for the complete
valuation at the FIXED prime 3, even when a final bit is one. -/
theorem fixed_three_valuation (n j : ℕ) (l : List Bool) (hj:j≤n) (hn:n<3^(l.length+1))
    (h : matchPath n j false l=1) : padicValNat 3 (n.choose j)=l.count true := by
  have hb : Nat.log 3 n<l.length+1 := by
    by_cases z:n=0
    · simp [z]
    · exact Nat.log_lt_of_lt_pow z hn
  rw [←Nat.factorization_def _ (by decide : Nat.Prime 3),Nat.factorization_choose (by decide) hj hb,
       card_filter,sum_Ico_eq_sum_range,path_counts_wraps n j false l h]
  simp only [Nat.add_sub_cancel]
  apply sum_congr rfl;intro i _
  have p:=adding_wrap (d:=3^(i+1)) hj (pow_pos (by decide) _)
  simp [wrap,bit,Nat.add_comm 1 i,p]

def actual (n j : ℕ) (b : Bool) : ℕ → List Bool
  | 0 => []
  | m+1 =>
    let t:=borrow n j b
    t :: actual (n/3) (j/3) t m

private theorem actual_len (n j : ℕ) (b : Bool) (m : ℕ) : (actual n j b m).length=m := by
  induction m generalizing n j b with
  | zero => rfl
  | succ m ih => simp [actual,ih]

theorem match_actual (n j : ℕ) (b : Bool) (l : List Bool) :
    matchPath n j b l = if actual n j b l.length=l then 1 else 0 := by
  induction l generalizing n j b with
  | nil => simp [matchPath,actual]
  | cons t l ih =>
    simp only [matchPath,List.length_cons,actual,List.cons.injEq]
    by_cases h : borrow n j b=t <;> simp [h,ih]

def paths : ℕ → Finset (List Bool)
  | 0 => {[]}
  | m+1 => (paths m).image (List.cons false) ∪ (paths m).image (List.cons true)

private theorem mem_paths (l : List Bool) (m : ℕ) : l ∈ paths m ↔ l.length=m := by
  induction m generalizing l with
  | zero => simp [paths]
  | succ m ih =>
    cases l with
    | nil => simp [paths]
    | cons t l => cases t <;> simp [paths,ih]

/-- Complete histogram (not just the zero class) of the fixed 3-valuation on
a shifted central diagonal. The intercept range includes e=3^m+1. -/
theorem central_histogram (e m k : ℕ) (he : e≤3^m+1) :
    ((range (3^m)).filter (fun j => padicValNat 3 ((2*j+e).choose j)=k)).card =
    ∑ l ∈ paths m, if l.count true=k then weight false l else 0 := by
  rw [card_filter]
  calc
    _ = ∑ j ∈ range (3^m), ∑ l ∈ paths m,
        if l.count true=k then matchPath (2*j+e) j false l else 0 := by
      apply sum_congr rfl; intro j hj
      have jlt := mem_range.mp hj
      let n:=2*j+e
      let P:=actual n j false m
      have lengthP : P.length=m := actual_len _ _ _ _
      have yes : matchPath n j false P=1 := by rw [match_actual,lengthP];simp [P]
      have trueval := fixed_three_valuation n j P (by dsimp [n];omega)
         (by rw [lengthP,pow_succ'];dsimp [n];omega) yes
      change (if padicValNat 3 (n.choose j)=k then 1 else 0) = _
      rw [sum_eq_single P]
      · change _=if P.count true=k then matchPath n j false P else 0
        rw [trueval,yes]
      · intro l hl ne
        have len := (mem_paths l m).mp hl
        change (if l.count true=k then matchPath n j false l else 0)=0
        rw [match_actual,len]
        simp [show actual n j false m≠l from Ne.symm ne]
      · intro bad;exact (bad ((mem_paths P m).mpr lengthP)).elim
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl;intro l hl
      have len := (mem_paths l m).mp hl
      by_cases h:l.count true=k
      · simp only [h,if_true]; rw [←len]
        exact affine_path_law 2 e (by decide) false l
      · simp [h]

theorem central_shift_invariance (e m k : ℕ) (he : e≤3^m+1) :
    ((range (3^m)).filter (fun j => padicValNat 3 ((2*j+e).choose j)=k)).card =
    ((range (3^m)).filter (fun j => padicValNat 3 ((2*j).choose j)=k)).card := by
  rw [central_histogram e m k he]
  simpa using (central_histogram 0 m k (by omega)).symm

#print axioms central_histogram
#print axioms central_shift_invariance
#print axioms path_counts_wraps
#print axioms fixed_three_valuation
end Windmill.ThreeColors