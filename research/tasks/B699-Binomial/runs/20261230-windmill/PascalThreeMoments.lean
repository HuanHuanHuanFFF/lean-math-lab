import PascalThreeColors
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.TernaryMoments

def ds : ℕ→ℕ→ℕ
| 0,_=>0
| m+1,z=>z%3+ds m (z/3)

def path : ℕ→ℕ→ℕ→ℕ→ℕ×ℕ
| 0,_,_,c=>(0,c)
| m+1,x,y,c=>
  let q:=(x%3+y%3+c)/3
  let h:=path m (x/3) (y/3) q
  (q+h.1,h.2)

/-- Exact truncated digit-sum identity: omitting the *outgoing* carry is wrong. -/
theorem conservation (m x y c : ℕ):
  2*(path m x y c).1+(path m x y c).2+ds m (x+y+c)=ds m x+ds m y+c := by
  induction m generalizing x y c with
  | zero=>simp [path,ds]
  | succ m ih=>
    let q:=(x%3+y%3+c)/3
    have z: (x+y+c)/3=x/3+y/3+q := by dsimp [q];omega
    have eq:3*q+(x+y+c)%3=x%3+y%3+c := by dsimp [q];omega
    have h:=ih (x/3) (y/3) q
    change 2*(q+(path m (x/3) (y/3) q).1)+(path m (x/3) (y/3) q).2+((x+y+c)%3+ds m ((x+y+c)/3))=_
    simp only [ds,z];omega

theorem divideDigits (m r x : ℕ) : ds (r+m) x=ds r x+ds m (x/3^r):=by
  induction r generalizing x with
  | zero=>simp [ds]
  | succ r ih=>
    rw [Nat.succ_add,ds,ds,ih,pow_succ',Nat.div_div_eq_div_mul]
    omega

theorem periodic (m x y : ℕ):ds m (3^m*y+x)=ds m x:=by
  induction m generalizing x with
  | zero=>rfl
  | succ m ih=>
    rw [pow_succ',show 3*3^m*y+x=3*(3^m*y)+x by ring,ds,ds,
      Nat.mul_add_mod_self_left,Nat.mul_add_div (by decide : 0<3),ih]

private theorem blocks {R:Type*} [AddCommMonoid R] (N Q : ℕ) (g:ℕ→R):
  (∑ j∈range (Q*N),g j)=∑ k∈range N,∑ r∈range Q,g (Q*k+r):=by
  induction N with
  | zero=>simp
  | succ N ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=N)]

variable {R:Type*} [CommSemiring R]

/-- Exact scalar PGF on a full residue block under any affine ternary unit. -/
theorem unitMoment (w:R) (m a e : ℕ) (h:a%3≠0):
   (∑ k∈range (3^m), w^ds m (a*k+e))=(1+w+w^2)^m := by
  induction m generalizing e with
  | zero=>simp [ds]
  | succ m ih=>
    rw [pow_succ' 3 m,blocks,sum_comm]
    have part (t:ℕ):
      (∑ k∈range (3^m),w^ds (m+1) (a*(3*k+t)+e))=
      w^((a*t+e)%3)*(1+w+w^2)^m := by
       have eq (k : ℕ):a*(3*k+t)+e=3*(a*k)+(a*t+e):=by ring
       simp_rw [eq,ds,Nat.mul_add_mod_self_left,Nat.mul_add_div (by decide : 0<3),pow_add]
       rw [←mul_sum,ih]
    rw [sum_congr rfl (fun t _=>part t),←sum_mul]
    have digit:(∑ t∈range 3,w^((a*t+e)%3))=1+w+w^2:=by
      let A:=a%3;let E:=e%3
      have mod (t : ℕ):(a*t+e)%3=(A*t+E)%3:=by
        dsimp [A,E];rw [Nat.add_mod (a*t) e,Nat.mul_mod a t,Nat.add_mod (a%3*t) (e%3),Nat.mul_mod (a%3) t];simp
      simp_rw [mod]
      have ha:A<3:=Nat.mod_lt _ (by decide)
      have he:E<3:=Nat.mod_lt _ (by decide)
      have hn:A≠0:=h
      interval_cases A <;> interval_cases E <;> norm_num [sum_range_succ] at * <;> ring
    rw [digit,pow_succ' (1+w+w^2) m]

/-- For nonunit slopes with r frozen digits, their joint distribution is one
fixed block followed by independent uniform digits; an arbitrary translation
is allowed and its upper digits do not affect the distribution. -/
theorem affineMoment (w:R) (m r u e : ℕ) (hu:u%3≠0):
  (∑ k∈range (3^(r+m)),w^ds (r+m) (3^r*u*k+e))=
   (3^r:R)*w^(ds r e)*(1+w+w^2)^m := by
  have p:0<3^r:=pow_pos (by decide) _
  have one(k:ℕ): ds (r+m) (3^r*u*k+e)=ds r e+ds m (u*k+e/3^r):=by
    rw [divideDigits,mul_assoc,periodic,Nat.mul_add_div p]
  simp_rw [one,pow_add]
  rw [←mul_sum,mul_comm (3^r) (3^m),blocks]
  have each(t : ℕ): (∑ j∈range (3^m),w^ds m (u*(3^m*t+j)+e/3^r))=(1+w+w^2)^m:=by
    have form (j : ℕ):u*(3^m*t+j)+e/3^r=3^m*(u*t)+(u*j+e/3^r):=by ring
    simp_rw [form,periodic];exact unitMoment w m u (e/3^r) hu
  rw [sum_congr rfl (fun t _=>each t)]
  simp;ring

#print axioms conservation
#print axioms unitMoment
#print axioms affineMoment
end Windmill.TernaryMoments