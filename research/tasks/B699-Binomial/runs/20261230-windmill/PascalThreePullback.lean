import PascalThreeAdaptive
set_option autoImplicit false
open Finset
open scoped BigOperators
open Windmill.ThreeColors
namespace Windmill.DigitChain

def cap (rev : Bool) (x : ℕ) := if rev then 2-x else x
def flag (rev : Bool) (s x : ℕ) : ℕ := if rev then nz (x+s) x else nz s x

theorem flag_zero (rev : Bool) (s : ℕ): flag rev s 0=1:=by cases rev <;> simp [flag,nz]

theorem flag_small (rev : Bool) (s x : ℕ) (hs:s<3) (hx:x<3):
    flag rev s x=if x≤cap rev s then 1 else 0:=by
  cases rev <;> interval_cases s <;> interval_cases x <;> decide

theorem flag_block (rev : Bool) (h w z s x : ℕ) (hs:s<3^h) (hx:x<3^h) :
   flag rev (3^h*w+s) (3^h*z+x)=flag rev w z*flag rev s x := by
  let P:=3^h;have pos:0<P:=pow_pos (by decide) _
  cases rev with
  | false=>exact nz_block h w z s x hs hx
  | true=>
    change nz ((P*z+x)+(P*w+s)) (P*z+x)=nz (z+w) z*nz (x+s) x
    by_cases ok:x+s<P
    · rw [show P*z+x+(P*w+s)=P*(z+w)+(x+s) by ring]
      exact nz_block h (z+w) z (x+s) x ok hx
    · have sub:x+s-P<P:=by omega
      have small:x+s-P<x:=by omega
      have nil:nz (x+s-P) x=0:=by simp [nz,Nat.choose_eq_zero_of_lt small]
      have eq:P*z+x+(P*w+s)=P*(z+w+1)+(x+s-P):=by
        have hh:P+(x+s-P)=x+s:=by omega
        calc _=P*(z+w)+(x+s):=by ring
             _=P*(z+w)+(P+(x+s-P)):=by rw [hh]
             _=_:=by ring
      rw [eq,nz_block h _ _ _ _ sub hx,nil,mul_zero]
      have eq2:x+s=P*1+(x+s-P):=by omega
      have b:=nz_block h 1 0 (x+s-P) x sub hx
      change nz (P*1+(x+s-P)) (P*0+x)=_ at b
      rw [←eq2,mul_zero,zero_add,nil,mul_zero] at b
      rw [b,mul_zero]

theorem affine_digit_bound (rev : Bool) (u q l b : ℕ) (hu:u%3≠0) (hb:b<3) :
    (∑ y∈range 3, if y≤b then K l (cap rev ((q+u*y)%3)) else 0) ≤K (l+1) b := by
  let R:=q%3;let U:=u%3
  have rr:R<3:=Nat.mod_lt _ (by decide);have uu:U<3:=Nat.mod_lt _ (by decide)
  have up:U≠0:=hu
  have mod (y : ℕ): (q+u*y)%3=(R+U*y)%3:=by
    dsimp [R,U]
    rw [Nat.add_mod q (u*y) 3,Nat.mul_mod u y 3,Nat.add_mod (q%3) (u%3*y) 3,Nat.mul_mod (u%3) y 3]
    simp
  simp_rw [mod]
  have m:=K_mono l
  have m01:=m (show 0≤1 by decide);have m12:=m (show 1≤2 by decide)
  cases rev <;> interval_cases b <;> interval_cases R <;> interval_cases U <;>
    simp [K,cap,sum_range_succ] at * <;> omega

def depthWeight (rev : Bool) : ℕ→ℕ→ℕ→ℕ→ℕ
 | 0,_,_,_=>1
 | d+1,e,t,s => K (t+(if 0<s then 1 else 0)) (cap rev (e%3)) *
     depthWeight rev d (e/3) t (s-1)

private theorem weight_digit (rev:Bool) (e x d t s : ℕ) (xp:x<3):
 depthWeight rev (d+1) (3*e+x) t s=K (t+(if 0<s then 1 else 0)) (cap rev x)*
     depthWeight rev d e t (s-1) := by
 simp only [depthWeight,show (3*e+x)%3=x by omega,show (3*e+x)/3=e by omega]

/-- Tensor rearrangement on a digit box under any affine ternary unit, with
any translation, any depth and any partial upper block. -/
theorem pullback (rev : Bool) (u : ℕ) (hu:u%3≠0) (d e q t s : ℕ):
  (∑ x∈range (3^d),flag rev e x*depthWeight rev d (q+u*x) t s)≤
       depthWeight rev d e (t+1) s := by
  induction d generalizing e q s with
  | zero=>simp [depthWeight,flag_zero]
  | succ d ih=>
    let w:=e/3;let z:=e%3
    have es:3*w+z=e:=Nat.div_add_mod ..;have z3:z<3:=Nat.mod_lt _ (by decide)
    let l:=t+(if 0<s then 1 else 0)
    have split (L : ℕ) (f:ℕ→ℕ) :
      (∑ x∈range (3*L),f x)=∑ y∈range 3,∑ k∈range L, f (3*k+y) := by
        rw [sum_comm,sum_three]
        apply sum_congr rfl;intro k _;simp [sum_range_succ]
    rw [pow_succ',split]
    have part (y : ℕ) (hy:y<3): (∑ k∈range (3^d),flag rev e (3*k+y)*
        depthWeight rev (d+1) (q+u*(3*k+y)) t s) ≤
        (if y≤cap rev z then K l (cap rev ((q+u*y)%3)) else 0)*
          depthWeight rev d w (t+1) (s-1) := by
      have fl (k : ℕ) : flag rev e (3*k+y)=
          flag rev w k*(if y≤cap rev z then 1 else 0) := by
        have a:=flag_block rev 1 w k z y z3 hy
        simpa only [pow_one,es,flag_small rev z y z3 hy] using a
      have nr (k : ℕ): q+u*(3*k+y)=3*((q+u*y)/3+u*k)+(q+u*y)%3 := by
        have b:=Nat.div_add_mod (q+u*y) 3
        calc _=3*(u*k)+(q+u*y):=by ring
             _=3*(u*k)+(3*((q+u*y)/3)+(q+u*y)%3):=by rw [b]
             _=_:=by ring
      have term(k : ℕ): flag rev e (3*k+y)*depthWeight rev (d+1) (q+u*(3*k+y)) t s=
           (if y≤cap rev z then K l (cap rev ((q+u*y)%3)) else 0)*
          (flag rev w k*depthWeight rev d ((q+u*y)/3+u*k) t (s-1)) := by
        rw [fl,nr,weight_digit _ _ _ _ _ _ (by omega)]
        dsimp only [l]
        by_cases hyz:y≤cap rev z
        · rw [if_pos hyz,if_pos hyz,mul_one];ac_rfl
        · simp [hyz]
      rw [sum_congr rfl (fun k _=>term k),←mul_sum]
      exact Nat.mul_le_mul_left _ (ih w _ (s-1))
    have v:=sum_le_sum (s:=range 3) (fun y hy=>part y (mem_range.mp hy))
    apply v.trans
    rw [←sum_mul,←es,weight_digit _ _ _ _ _ _ z3]
    have b:cap rev z<3:=by cases rev <;> simp [cap] <;> omega
    have bound:=Nat.mul_le_mul_right (depthWeight rev d w (t+1) (s-1)) (affine_digit_bound rev u q l _ hu b)
    have lt:l+1=t+1+(if 0<s then 1 else 0):=by dsimp [l];omega
    simpa [lt] using bound

#print axioms flag_block
#print axioms pullback
end Windmill.DigitChain