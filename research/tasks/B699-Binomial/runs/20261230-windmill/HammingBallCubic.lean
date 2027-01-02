import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.FunProp

set_option autoImplicit false
namespace Windmill.HammingBallCubic

/-- Six times the ordinary without-replacement cubic. -/
def f (a b x : ℝ) : ℝ :=
 a*(a-1)*(a-2) + 3*a*(a-1)*b*x + 3*a*b*(b-1)*x^2 + b*(b-1)*(b-2)*x^3

private theorem two (n : ℕ) : 2*(n.choose 2 : ℝ) = n*((n:ℝ)-1) := by
 induction n with
 | zero => norm_num [Nat.choose]
 | succ n ih =>
   rw [Nat.choose_succ_succ n 1,Nat.choose_one_right,Nat.cast_add,Nat.cast_succ]
   linarith

private theorem three (n : ℕ) : 6*(n.choose 3 : ℝ) = n*((n:ℝ)-1)*(n-2) := by
 induction n with
 | zero => norm_num [Nat.choose]
 | succ n ih =>
   rw [Nat.choose_succ_succ n 2,Nat.cast_add,Nat.cast_succ]
   nlinarith [two n]

theorem actual (a b : ℕ) (x : ℝ) :
 f a b x = 6*((a.choose 3 : ℝ)+(a.choose 2 : ℝ)*b*x+
    a*(b.choose 2 : ℝ)*x^2+(b.choose 3 : ℝ)*x^3) := by
 unfold f
 rw [←three a,←three b]
 have ha:=two a
 have hb:=two b
 linear_combination (3*(b:ℝ)*x)*(-ha)+(3*(a:ℝ)*x^2)*(-hb)

theorem shift (a b t : ℝ) :
 -f a b (-1-t) = (b-a)*((b-a)^2-3*(a+b)+2)
   + 3*b*((b-a-1)^2-(a+b-1))*t
   + 3*b*(b-1)*(b-a-2)*t^2+b*(b-1)*(b-2)*t^3 := by unfold f;ring

private theorem far_neg {a b : ℝ} (ha:3≤a) (hb:a≤b) : f a b (-10)<0 := by
 have bp:0≤b:=by linarith
 have op:0≤b-1:=by linarith
 have ap:0≤a:=by linarith
 have aop:0≤a-1:=by linarith
 have bip:=mul_nonneg bp op
 have aip:=mul_nonneg ap aop
 have h1 : a*(a-1)*(a-2) ≤ b*(b-1)*(b-2) := by gcongr;linarith
 have h2 : 3*a*(b*(b-1)) ≤ 9*(b-2)*(b*(b-1)) := by
   apply mul_le_mul_of_nonneg_right (by linarith) bip
 have h3 : 0≤a*(a-1)*b := mul_nonneg aip bp
 have h4 : 0<b*(b-1)*(b-2) := by apply mul_pos <;> first | linarith | apply mul_pos <;> linarith
 unfold f
 nlinarith

/-- Exact, not merely necessary: there are no real roots at or to the left of -1
iff the imbalance exceeds the cubic Krawtchouk threshold. -/
theorem negative_tail_iff {a b : ℝ} (ha:3≤a) (hb:a≤b) :
 (∀ x:ℝ,x≤ -1 → f a b x≠0) ↔ 3*(a+b)-2<(b-a)^2 := by
 constructor
 · intro no
   by_contra! h
   have s := shift a b 0
   simp at s
   have hle : (b-a)^2-3*(a+b)+2≤0 := by linarith
   have sgn := mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hb) hle
   have ep : 0≤f a b (-1) := by linarith
   have co : Continuous (f a b) := by unfold f;fun_prop
   obtain ⟨x,hx,z⟩ := intermediate_value_Icc (f:=f a b)
     (by norm_num : (-10:ℝ)≤ -1) co.continuousOn
     (show (0:ℝ)∈Set.Icc (f a b (-10)) (f a b (-1)) from ⟨(far_neg ha hb).le,ep⟩)
   exact no x hx.2 z
 · intro thr x xle
   let t:ℝ := -1-x
   have ht : 0≤t := by dsimp [t];linarith
   have hdiff : 2<b-a := by
     by_contra! z
     nlinarith [mul_nonneg (sub_nonneg.mpr hb) (show 0≤2-(b-a) by linarith)]
   have hlin : 0 < (b-a-1)^2-(a+b-1) := by nlinarith
   have hcon : 0 < (b-a)*((b-a)^2-3*(a+b)+2) :=
     mul_pos (by linarith) (by linarith)
   have bpos : 0<b := by linarith
   have b1 : 0<b-1 := by linarith
   have b2 : 0<b-2 := by linarith
   have d2 : 0<b-a-2 := by linarith
   have l : 0≤3*b*((b-a-1)^2-(a+b-1))*t := by positivity
   have q : 0≤3*b*(b-1)*(b-a-2)*t^2 := by positivity
   have c : 0≤b*(b-1)*(b-2)*t^3 := by positivity
   have eq := shift a b t
   rw [show -1-t=x by dsimp [t];ring] at eq
   linarith

theorem minus_one_iff {a b : ℝ} :
 f a b (-1)=0 ↔ a=b ∨ (b-a)^2=3*(a+b)-2 := by
 have e := shift a b 0
 simp at e
 constructor
 · intro h
   rw [h,neg_zero,eq_comm] at e
   rcases mul_eq_zero.mp e with u|u
   · left;linarith
   · right;linarith
 · rintro (h|h)
   · subst b;simp at e;linarith
   · rw [show (b-a)^2-3*(a+b)+2=0 by linarith,mul_zero] at e;linarith

private theorem cross {g:ℝ→ℝ} (cg:Continuous g) {l r:ℝ} (lr:l<r)
    (sl:g l<0) (sr:0<g r) : ∃x:ℝ,l<x ∧ x<r ∧ g x=0 := by
 obtain ⟨x,hx,eq⟩:=intermediate_value_Icc lr.le cg.continuousOn
   (show (0:ℝ)∈Set.Icc (g l) (g r) from ⟨sl.le,sr.le⟩)
 refine ⟨x,lt_of_le_of_ne hx.1 ?_,lt_of_le_of_ne hx.2 ?_,eq⟩
 · intro same;subst x;linarith
 · intro same;subst x;linarith

private theorem cross' {g:ℝ→ℝ} (cg:Continuous g) {l r:ℝ} (lr:l<r)
    (sl:0<g l) (sr:g r<0) : ∃x:ℝ,l<x ∧ x<r ∧ g x=0 := by
 obtain ⟨x,hl,hr,e⟩:=cross (g:=fun x => -g x) cg.neg lr (by linarith) (by linarith)
 exact ⟨x,hl,hr,by linarith⟩

/-- Over the real field, three strictly separated roots in the good band. -/
theorem three_inside {a b : ℝ} (ha:3≤a) (hb:a≤b) (good:3*(a+b)-2<(b-a)^2) :
 ∃u v w : ℝ, -1<u ∧ u<v ∧ v<w ∧ w<0 ∧ f a b u=0 ∧ f a b v=0 ∧ f a b w=0 := by
 have ap:0<a:=by linarith
 have bp:0<b:=by linarith
 have db:0<b-a := by
   by_contra! h
   have z:b=a:=by linarith
   rw [z] at good
   nlinarith
 let s:= -a/b
 have ls : -1<s := by dsimp [s];apply (lt_div_iff₀ bp).mpr;linarith
 have rs : s<0 := by dsimp [s];exact div_neg_of_neg_of_pos (by linarith) bp
 have bs:b*s = -a := by dsimp [s];field_simp
 let g:= fun x : ℝ => (a+b*x-(1+x))*(a+b*x)+(a+b)*x
 have co:Continuous g := by dsimp [g];fun_prop
 have cf:Continuous (f a b) := by unfold f;fun_prop
 have gl:0<g (-1) := by dsimp [g];nlinarith
 have gr:0<g 0 := by dsimp [g];nlinarith
 have gs:g s<0 := by dsimp [g];rw [bs];nlinarith [mul_neg_of_pos_of_neg (by linarith : 0<a+b) rs]
 obtain ⟨l,ll,ls',el⟩:=cross' co ls gl gs
 obtain ⟨r,sr,rr,er⟩:=cross co rs gs gr
 have recur (x:ℝ) : f a b x=(a+b*x-2*(1+x))*g x+2*(a+b-1)*x*(a+b*x) := by unfold f;dsimp [g];ring
 have lf:0<f a b l := by
   rw [recur,el,mul_zero,zero_add]
   have z:a+b*l<0:=by nlinarith [mul_lt_mul_of_pos_left ls' bp]
   have p:2*(a+b-1)*l<0:=mul_neg_of_pos_of_neg (by linarith) (by linarith)
   exact mul_pos_of_neg_of_neg p z
 have rf:f a b r<0 := by
   rw [recur,er,mul_zero,zero_add]
   have z:0<a+b*r:=by nlinarith [mul_lt_mul_of_pos_left sr bp]
   have p:2*(a+b-1)*r<0:=mul_neg_of_pos_of_neg (by linarith) rr
   exact mul_neg_of_neg_of_pos p z
 have left:f a b (-1)<0:=by
   have z:=shift a b 0
   simp at z
   have p:=mul_pos db (show 0<(b-a)^2-3*(a+b)+2 by linarith)
   linarith
 have right:0<f a b 0:=by
   unfold f;simp;exact mul_pos (mul_pos ap (by linarith)) (by linarith)
 obtain ⟨u,uu,ul,eu⟩:=cross cf ll left lf
 obtain ⟨v,lv,vr,ev⟩:=cross' cf (lt_trans ls' sr) lf rf
 obtain ⟨w,rw',ww,ew⟩:=cross cf rr rf right
 exact ⟨u,v,w,uu,lt_trans ul lv,lt_trans vr rw',ww,eu,ev,ew⟩

#print axioms three_inside
#print axioms actual
#print axioms shift
#print axioms negative_tail_iff
#print axioms minus_one_iff
end Windmill.HammingBallCubic