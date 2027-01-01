import PascalThreeMoments
import Mathlib.NumberTheory.Padics.PadicVal.Basic
set_option autoImplicit false
namespace Windmill.TernaryMoments

def total (x:ℕ) := (Nat.digits 3 x).sum

theorem total_step (x:ℕ):total x=x%3+total (x/3):=by
  by_cases h:x=0
  · simp [h,total]
  · unfold total;rw [Nat.digits_eq_cons_digits_div (by decide : 1<3) h,List.sum_cons]

theorem total_split (m x:ℕ):total x=ds m x+total (x/3^m):=by
  induction m generalizing x with
  | zero=>simp [ds]
  | succ m ih=>
    calc total x=x%3+total (x/3):=total_step x
         _=x%3+(ds m (x/3)+total ((x/3)/3^m)):=by rw [ih (x/3)]
         _=_:=by rw [Nat.div_div_eq_div_mul,pow_succ'];simp [ds,add_assoc]

theorem terminal (m x y c:ℕ):
  (x+y+c)/3^m=x/3^m+y/3^m+(path m x y c).2:=by
  induction m generalizing x y c with
  | zero=>simp [path]
  | succ m ih=>
    let q:=(x%3+y%3+c)/3
    have z:(x+y+c)/3=x/3+y/3+q:=by dsimp [q];omega
    simp only [pow_succ',←Nat.div_div_eq_div_mul,z,ih (x/3) (y/3) q,path]
    rfl

theorem path_periodic (m x y s c:ℕ):
    path m x (3^m*s+y) c=path m x y c:=by
  induction m generalizing x y c with
  | zero=>rfl
  | succ m ih=>
    rw [pow_succ',show 3*3^m*s+y=3*(3^m*s)+y by ring]
    simp only [path,Nat.mul_add_mod_self_left,Nat.mul_add_div (by decide : 0<3),ih]

private theorem small (x:ℕ):x<3^(x+1):=by
  induction x with
  | zero=>decide
  | succ x ih=>rw [pow_succ'];omega

private theorem triangle (x y:ℕ): total (x+y)≤total x+total y:=by
  let m:=x+y+1
  have z:x+y<3^m:=small _
  have per (k:ℕ) (h:k<3^m): total k=ds m k:=by
    have q:=total_split m k
    simpa [Nat.div_eq_of_lt h,total] using q
  have h:=conservation m x y 0
  rw [per _ z,per x (by omega),per y (by omega)]
  simp only [add_zero] at h
  omega

/-- Valuation at the one fixed prime three equals the low digit path plus
an exact high-quotient correction, with the terminal carry retained. -/
theorem whole_layer_boundary (m x y:ℕ) :
  2*padicValNat 3 ((x+y).choose x)+total ((x+y)/3^m)=
  2*(path m x y 0).1+(path m x y 0).2+total (x/3^m)+total (y/3^m) := by
  let _ : Fact (Nat.Prime 3):=⟨by decide⟩
  have p:=sub_one_mul_padicValNat_choose_eq_sub_sum_digits' (p:=3) (k:=x) (n:=y)
  change 2*padicValNat 3 ((y+x).choose x)=total x+total y-total (y+x) at p
  rw [Nat.add_comm y x] at p
  have t:=triangle x y
  have a:=total_split m x;have b:=total_split m y;have z:=total_split m (x+y)
  have k:=conservation m x y 0
  simp only [add_zero] at k
  omega

private theorem total_power (s:ℕ): total (3^s)=1:=by
  induction s with
  | zero=>decide
  | succ s ih=>
    rw [total_step (3^(s+1)),pow_succ']
    simp [ih]

private theorem total_nines (s:ℕ): total (3^s-1)=2*s:=by
  induction s with
  | zero=>decide
  | succ s ih=>
    rw [total_step (3^(s+1)-1),pow_succ']
    have p:0<3^s:=pow_pos (by decide) _
    rw [show (3*3^s-1)%3=2 by omega,show (3*3^s-1)/3=3^s-1 by omega,ih]
    omega

/-- A single moving high intercept can add L exact high carries to half
the true binomial valuations while leaving every low carry unchanged. -/
theorem moving_boundary_counterexample (m L j:ℕ) (hj:j<3^m):
 padicValNat 3 ((2*j+3^m*(3^L-1)).choose j)=
 padicValNat 3 ((2*j).choose j)+(if 3^m≤2*j then L else 0):=by
  let P:=3^m;let Q:=3^L-1;let y:=P*Q+j
  have pos:0<P:=pow_pos (by decide) _
  have z:(j/P)=0:=Nat.div_eq_of_lt hj
  have old:=whole_layer_boundary m j j
  have newv:=whole_layer_boundary m j y
  have ph:path m j y 0=path m j j 0:=path_periodic m j j Q 0
  have term:=terminal m j j 0
  change (j+j+0)/P=j/P+j/P+(path m j j 0).2 at term
  rw [z,zero_add,zero_add,add_zero] at term
  have yy:y/P=Q:=by dsimp [y];rw [Nat.mul_add_div pos,z,add_zero]
  have jy:j+y=P*Q+(j+j):=by dsimp [y];ring
  have N:(j+y)/P=Q+(j+j)/P:=by rw [jy,Nat.mul_add_div pos]
  have newForm:j+y=2*j+P*Q:=by dsimp [y];ring
  change 2*padicValNat 3 ((j+j).choose j)+total ((j+j)/P)=_ at old
  change 2*padicValNat 3 ((j+y).choose j)+total ((j+y)/P)=
     2*(path m j y 0).1+(path m j y 0).2+total (j/P)+total (y/P) at newv
  rw [ph,yy,z,N,newForm] at newv
  change 2*padicValNat 3 ((j+j).choose j)+total ((j+j)/P)=
     2*(path m j j 0).1+(path m j j 0).2+total (j/P)+total (j/P) at old
  rw [z] at old
  have small:j+j<2*P:=by change j<P at hj;omega
  by_cases c:P≤j+j
  · have qq:(j+j)/P=1:=by apply Nat.div_eq_of_lt_le (k:=1) <;> omega
    have bound:P≤2*j:=by omega
    have tp:total (Q+1)=1:=by
      dsimp [Q];rw [Nat.sub_add_cancel (show 1≤3^L from Nat.one_le_pow _ _ (by decide)),total_power]
    rw [qq,tp,total_nines] at newv
    rw [qq] at old term
    change padicValNat 3 ((2*j+P*Q).choose j)=padicValNat 3 ((2*j).choose j)+_
    rw [if_pos bound];rw [show j+j=2*j by omega] at old
    have a:total 0=0:=by decide
    have b:total 1=1:=by decide
    omega
  · have qq:(j+j)/P=0:=Nat.div_eq_of_lt (by omega)
    have bound:¬P≤2*j:=by omega
    rw [qq,add_zero] at newv
    rw [qq] at old term
    change padicValNat 3 ((2*j+P*Q).choose j)=padicValNat 3 ((2*j).choose j)+_
    rw [if_neg bound];rw [show j+j=2*j by omega] at old
    have a:total 0=0:=by decide
    omega

#print axioms whole_layer_boundary
#print axioms moving_boundary_counterexample
end Windmill.TernaryMoments