import PascalSeparation
set_option autoImplicit false
namespace Windmill.PascalSharp
open Windmill.PascalSeparation

/-- Factors are explicit; comparisons below use positive denominators only. -/
def frac (p q : ℤ) : ℚ := (p:ℚ)/q
def cost (h m a s b : ℤ) : ℚ := frac (radius (a*(s-m)-(b-a)*m) (s-m) h) (m*s)
def boundary (h M w : ℤ) : ℚ := frac (h+w) (M*(M-1))
def wholeMin (h M : ℤ) : ℚ :=
  let S := M-(M-h)%2
  if h+4≤S then min (boundary h M 1) (frac h (S*(S-2))) else boundary h M 1

theorem actual_distance {m s : ℤ} (hm : 0<m) (hs : 0<s) (a b h : ℤ) :
    max |grid m a 0-grid s b 0| |grid m a h-grid s b h|=cost h m a s b := by
  rw [cross hm hs,cross hm hs,max_div_div_right (by positivity)]
  have g : a*s-b*m=a*(s-m)-(b-a)*m := by ring
  simp only [g,mul_zero,add_zero,cost,radius,frac,Int.cast_max,Int.cast_abs,
    Int.cast_add,Int.cast_sub,Int.cast_mul]

private theorem compare_frac {a b c d : ℤ} (an : 0≤a) (ac : a≤c) (bp : 0<b)
    (dp : 0<d) (db : d≤b) : frac a b ≤ frac c d := by
  unfold frac
  apply (div_le_div_iff₀ (by exact_mod_cast bp) (by exact_mod_cast dp)).2
  exact_mod_cast (mul_le_mul ac db (by omega) (by omega))

private theorem denom {m s M : ℤ} (mp : 0<m) (ms : m<s) (sl : s≤M) :
    m*s≤M*(M-1) := by
  rw [mul_comm M]
  exact mul_le_mul (by omega) sl (by omega) (by omega)

private theorem base_bound {m s M h w r : ℤ} (hh : 0≤h+w) (mp : 0<m) (ms : m<s) (sl : s≤M)
    (hr : h+w≤r) : boundary h M w≤frac r (m*s) := by
  apply compare_frac hh hr (mul_pos (by omega) (by omega)) (mul_pos mp (by omega)) (denom mp ms sl)

private theorem whole_le_base (h M : ℤ) : wholeMin h M≤boundary h M 1 := by
  dsimp only [wholeMin]
  split <;> simp

private theorem one_row {m a b h : ℤ} (mp : 0<m) (ne : a≠b) :
    frac 1 m ≤ cost h m a m b := by
  have hg : 1≤|b-a| := by
    have pos := abs_pos.mpr (sub_ne_zero.mpr (Ne.symm ne))
    omega
  have rm : radius (a*(m-m)-(b-a)*m) (m-m) h=|b-a| * m := by
    simp [radius,abs_mul,abs_of_pos mp]
  unfold cost
  rw [rm]
  unfold frac
  push_cast
  have p : (0:ℚ)<m := by exact_mod_cast mp
  field_simp
  exact_mod_cast hg

private theorem base_le_same {h w m M : ℤ} (mp : 0<m) (ml : m≤M) (nn : 0≤h+w)
    (sz : h+w≤M-1) : boundary h M w ≤ frac 1 m := by
  unfold boundary frac
  by_cases edge : M=1
  · subst M; have : h+w=0 := by omega
    simp [this]; positivity
  apply (div_le_div_iff₀ (by exact_mod_cast mul_pos (by omega : (0:ℤ)<M) (by omega : (0:ℤ)<M-1))
                     (by exact_mod_cast mp)).2
  have bound := mul_le_mul sz ml (le_of_lt mp) (by omega : 0≤M-1)
  simpa only [Int.cast_mul,Int.cast_one,one_mul,mul_comm M (M-1)] using (show ((h+w:ℤ):ℚ)*m≤((M-1:ℤ):ℚ)*M by exact_mod_cast bound)

/-- The exact whole-row candidate is a universal lower bound including ties in row number.
The columns a,b are shifted by one from the raw Pascal indices. -/
theorem whole_lower {h M m s a b : ℤ} (hh : 1≤h) (big : h+3≤M)
    (aa : 1≤a) (atop : a+h<m) (ms : m≤s) (sm : s≤M) (distinct : m≠s ∨ a≠b) :
    wholeMin h M ≤ cost h m a s b := by
  have mp : 0<m := by omega
  by_cases eq : m=s
  · subst s
    exact (whole_le_base h M).trans ((base_le_same mp sm (by omega) (by omega)).trans
         (one_row mp (distinct.resolve_left (by simp))))
  have lt : m<s := by omega
  rcases whole_dichotomy hh (by omega : 1≤s-m) aa atop with hi|⟨d2,col,cent,rad⟩
  · exact (whole_le_base h M).trans (base_bound (by omega) mp lt sm hi)
  let S := M-(M-h)%2
  have sh : s≤S := by dsimp [S]; omega
  have test : h+4≤S := by omega
  unfold wholeMin
  rw [if_pos test]
  refine (min_le_right _ _).trans ?_
  change frac h (S*(S-2))≤frac _ (m*s)
  rw [rad]
  have den : m*s≤S*(S-2) := by
    rw [mul_comm S]; exact mul_le_mul (by omega) sh (by omega) (by omega)
  apply compare_frac (by omega) le_rfl (mul_pos (by omega) (by omega)) (mul_pos mp (by omega)) den

theorem base_pair (h M w : ℤ) (hp : 0≤h) (wp : 0≤w) :
    cost h (M-1) w M w=boundary h M w := by
  have e : M-(M-1)=1 := by ring
  simp [cost,radius,e,abs_of_nonneg wp,abs_of_nonneg (add_nonneg hp wp),
    max_eq_right (show w≤h+w by omega),boundary,mul_comm M (M-1),add_comm]

theorem middle_pair {h s a : ℤ} (hh : 0≤h) (center : 2*a=s-2-h) :
    cost h (s-2) a s (a+1)=frac h (s*(s-2)) := by
  have d : s-(s-2)=2 := by ring
  have x : a*2-(a+1-a)*(s-2) = -h := by linarith
  simp only [cost,d,x,radius,abs_neg,abs_of_nonneg hh,show -h+2*h=h by ring,max_self]
  rw [mul_comm s]

/-- A genuine attaining pair always exists. -/
theorem whole_attained {h M : ℤ} (hh : 1≤h) (big : h+3≤M) :
    ∃ m s a b : ℤ, 1≤a ∧ a+h<m ∧ 1≤b ∧ b+h<s ∧ m<s ∧ s≤M ∧
       cost h m a s b=wholeMin h M := by
  let S := M-(M-h)%2
  have low := base_pair h M 1 (by omega) (by omega)
  have bound : ∃ m s a b : ℤ, 1≤a ∧ a+h<m ∧ 1≤b ∧ b+h<s ∧ m<s ∧ s≤M ∧
       cost h m a s b=boundary h M 1 := ⟨M-1,M,1,1,by omega,by omega,by omega,by omega,by omega,by omega,low⟩
  unfold wholeMin
  change ∃ _ _ _ _ : ℤ, _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _=if h+4≤S then _ else _
  split
  · rename_i fits
    by_cases side : boundary h M 1≤frac h (S*(S-2))
    · rw [min_eq_left side]; exact bound
    rw [min_eq_right (le_of_not_ge side)]
    let a := (S-2-h)/2
    have ac : 2*a=S-2-h := by dsimp [a,S]; omega
    refine ⟨S-2,S,a,a+1,by omega,by omega,by omega,by omega,by omega,?_,middle_pair (by omega) ac⟩
    dsimp [S]; omega
  · exact bound

/-- Four exceptional row families in the strictly positive lower half.
(d,j) means the smaller shifted row number m=d*a+j and s=m+d. -/
def family (h d j : ℤ) : Prop :=
  (h=1 ∧ d=3 ∧ j=1) ∨ (h=1 ∧ d=3 ∧ j=2) ∨ (h=1 ∧ d=4 ∧ j=2) ∨ (h=2 ∧ d=3 ∧ j=3)
instance (h d j : ℤ) : Decidable (family h d j) := by unfold family; infer_instance

def capIndex (M d j : ℤ) : ℤ := (M-d-j)/d
def exceptional (h M d j : ℤ) : ℚ :=
  let a := capIndex M d j
  let m := d*a+j
  if family h d j ∧ 2≤a then frac (max j (d*h-j)) ((m+d)*m) else boundary h M 2

def halfMin (h M : ℤ) : ℚ := min (boundary h M 2)
  (min (exceptional h M 3 1) (min (exceptional h M 3 2)
    (min (exceptional h M 4 2) (exceptional h M 3 3))))

private theorem half_le_base (h M : ℤ) : halfMin h M≤boundary h M 2 := min_le_left _ _

private theorem ex_le {h d j : ℤ} (M : ℤ) (hf : family h d j) :
    halfMin h M ≤ exceptional h M d j := by
  rcases hf with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
  all_goals simp [halfMin]

private theorem ex_cost {h d j : ℤ} (hf : family h d j) (a : ℤ) :
    cost h (d*a+j) a (d*a+j+d) (a+1) = frac (max j (d*h-j)) ((d*a+j+d)*(d*a+j)) := by
  have gap : d*a+j+d-(d*a+j)=d := by ring
  have x : a*d-(a+1-a)*(d*a+j)= -j := by ring
  rw [cost,gap,x,radius,mul_comm (d*a+j)]
  have jp : 0≤j ∧ 0≤d*h-j := by
    rcases hf with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩ <;> decide
  rw [abs_neg,abs_of_nonneg jp.1,show -j+d*h=d*h-j by ring,abs_of_nonneg jp.2]

private theorem family_bound {h M d j a : ℤ} (hf : family h d j) (start : 2≤a)
    (fit : d*a+j+d≤M) : halfMin h M≤cost h (d*a+j) a (d*a+j+d) (a+1) := by
  have ix : a≤capIndex M d j := by
    rcases hf with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    all_goals dsimp [capIndex]; omega
  have bounds : 0<d ∧ 0<j := by
    rcases hf with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩ <;> decide
  have mp : 0<d*a+j := add_pos (mul_pos bounds.1 (by omega)) bounds.2
  have mc : d*a+j ≤ d*capIndex M d j + j :=
    add_le_add_left (mul_le_mul_of_nonneg_left ix (le_of_lt bounds.1)) _
  apply (ex_le M hf).trans
  rw [ex_cost hf]
  dsimp only [exceptional]
  rw [if_pos ⟨hf,by omega⟩]
  have cp : 0<d*capIndex M d j+j := lt_of_lt_of_le mp mc
  apply compare_frac (le_trans (le_of_lt bounds.2) (le_max_left ..)) le_rfl
    (mul_pos (add_pos cp bounds.1) cp) (mul_pos (add_pos mp bounds.1) mp)
  exact mul_le_mul (add_le_add_left mc _) mc (le_of_lt mp) (by linarith)

theorem half_lower {h M m s a b : ℤ} (hh : 1≤h) (big : 2*h+6≤M)
    (aa : 2≤a) (atop : 2*(a+h)<m) (ms : m≤s) (sm : s≤M) (distinct : m≠s ∨ a≠b) :
    halfMin h M ≤ cost h m a s b := by
  have mp : 0<m := by omega
  by_cases eq : m=s
  · subst s
    exact (half_le_base h M).trans ((base_le_same mp sm (by omega) (by omega)).trans
         (one_row mp (distinct.resolve_left (by simp))))
  have lt : m<s := by omega
  rcases half_dichotomy hh (by omega : 1≤s-m) aa atop with high|⟨col,res⟩
  · exact (half_le_base h M).trans (base_bound (by omega) mp lt sm high)
  subst b
  rcases res with ⟨rfl,dg,ma|ma⟩|⟨rfl,dg,ma⟩|⟨rfl,dg,ma⟩
  all_goals subst m
  · have es : s=3*a+1+3 := by omega
    subst s; exact family_bound (by decide : family 1 3 1) aa sm
  · have es : s=3*a+2+3 := by omega
    subst s; exact family_bound (by decide : family 1 3 2) aa sm
  · have es : s=4*a+2+4 := by omega
    subst s; exact family_bound (by decide : family 1 4 2) aa sm
  · have es : s=3*a+3+3 := by omega
    subst s; exact family_bound (by decide : family 2 3 3) aa sm

def realizes (h M : ℤ) (q : ℚ) : Prop := ∃ m s a b : ℤ,
    2≤a ∧ 2*(a+h)<m ∧ 2≤b ∧ 2*(b+h)<s ∧ m<s ∧ s≤M ∧ cost h m a s b=q

private theorem realize_min {h M : ℤ} {x y : ℚ} (a : realizes h M x) (b : realizes h M y) :
    realizes h M (min x y) := by
  obtain h|h := le_total x y
  · simpa [min_eq_left h] using a
  · simpa [min_eq_right h] using b

private theorem realizes_baseline {h M : ℤ} (hh : 1≤h) (big : 2*h+6≤M) :
    realizes h M (boundary h M 2) :=
  ⟨M-1,M,2,2,by omega,by omega,by omega,by omega,by omega,by omega,base_pair h M 2 (by omega) (by omega)⟩

private theorem realizes_ex {h M : ℤ} (hh : 1≤h) (big : 2*h+6≤M) (d j : ℤ) :
    realizes h M (exceptional h M d j) := by
  dsimp only [exceptional]
  split
  · rename_i hit
    obtain ⟨hf,ix⟩ := hit
    let a := capIndex M d j
    refine ⟨d*a+j,d*a+j+d,a,a+1,ix,?_,by dsimp [a]; omega,?_,?_,?_,ex_cost hf a⟩
    all_goals rcases hf with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    all_goals dsimp [a,capIndex] at *; omega
  · exact realizes_baseline hh big

theorem half_attained {h M : ℤ} (hh : 1≤h) (big : 2*h+6≤M) :
    realizes h M (halfMin h M) :=
  realize_min (realizes_baseline hh big) (realize_min (realizes_ex hh big 3 1)
    (realize_min (realizes_ex hh big 3 2) (realize_min (realizes_ex hh big 4 2) (realizes_ex hh big 3 3))))

theorem half_wide {h M : ℤ} (hh : 3≤h) : halfMin h M=boundary h M 2 := by
  simp [halfMin,exceptional,family,show h≠1 by omega,show h≠2 by omega]
end Windmill.PascalSharp
#print axioms Windmill.PascalSharp.actual_distance
#print axioms Windmill.PascalSharp.whole_lower
#print axioms Windmill.PascalSharp.whole_attained
#print axioms Windmill.PascalSharp.half_lower
#print axioms Windmill.PascalSharp.half_attained
#print axioms Windmill.PascalSharp.half_wide