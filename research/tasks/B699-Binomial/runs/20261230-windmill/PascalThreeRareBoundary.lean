import PascalThreeFourPeaks
set_option autoImplicit false
namespace Windmill.TernaryRare

open Windmill.TernaryMoments

/-- An L-digit word of ones, allowing the empty word. -/
def ones:ℕ→ℕ
| 0=>0
| n+1=>3*ones n+1

private theorem twice (n:ℕ):2*ones n+1=3^n:=by
  induction n with
  | zero=>rfl
  | succ n ih=>rw [ones,pow_succ',←ih];ring

private theorem trits (n:ℕ):total (ones n)=n ∧ total (2*ones n)=2*n ∧ total (2*ones n+1)=1:=by
  induction n with
  | zero=>decide
  | succ n ih=>
    rw [ones]
    rw [total_step (3*ones n+1),total_step (2*(3*ones n+1)),total_step (2*(3*ones n+1)+1)]
    rw [show (3*ones n+1)%3=1 by omega,show (3*ones n+1)/3=ones n by omega,
        show (2*(3*ones n+1))%3=2 by omega,show (2*(3*ones n+1))/3=2*ones n by omega,
        show (2*(3*ones n+1)+1)%3=0 by omega,show (2*(3*ones n+1)+1)/3=2*ones n+1 by omega]
    omega

/-- On a full block a very high translation can add exactly L+1 carries to
one out of 3^(m+1) cells and zero carries everywhere else. -/
theorem one_cell_outlier (m L k:ℕ) (hk:k<3^(m+1)):
 let P:=3^(m+1);let R:=ones (m+1);let A:=ones (L+1)
 let x:=P*(A-1)+(R+2)+k
 padicValNat 3 ((x+x).choose x)=(path (m+1) x x 0).1+(if k+1=P then L+1 else 0):=by
  let P:=3^(m+1);let R:=ones (m+1);let A:=ones (L+1)
  let x:=P*(A-1)+(R+2)+k
  have p:0<P:=pow_pos (by decide) _
  have rt:2*R+1=P:=twice _
  have rp:0<R:=by dsimp [R,ones];omega
  have ap:0<A:=by dsimp [A,ones];omega
  have kp:k<P:=hk
  have dr (b:ℕ) (br:b<P): (P*(A-1)+b)/P=A-1 :=by rw [Nat.mul_add_div p,Nat.div_eq_of_lt br,add_zero]
  have ds (b:ℕ) (lo:P≤b) (up:b<2*P): (P*(A-1)+b)/P=A :=by
    have hb:b/P=1:=Nat.div_eq_of_lt_le (by omega) (by omega)
    rw [Nat.mul_add_div p,hb];omega
  have da (b:ℕ): ((P*(A-1)+b)+(P*(A-1)+b))/P=2*(A-1)+(2*b)/P:=by
    rw [show (P*(A-1)+b)+(P*(A-1)+b)=P*(2*(A-1))+2*b by ring,Nat.mul_add_div p]
  have corr:=whole_layer_boundary (m+1) x x
  have endbit:=terminal (m+1) x x 0
  change 2*padicValNat 3 ((x+x).choose x)+total ((x+x)/P)=
      2*(path (m+1) x x 0).1+(path (m+1) x x 0).2+total (x/P)+total (x/P) at corr
  simp only [add_zero] at endbit
  change (x+x)/P=x/P+x/P+(path (m+1) x x 0).2 at endbit
  let b:=R+2+k
  have xx:x=P*(A-1)+b:=by dsimp [x,b];omega
  have bb:b=R+2+k:=rfl
  have dq:(x+x)/P=2*(A-1)+(2*b)/P:=by rw [xx,da]
  have ta:=trits (L+1)
  change total A=L+1 ∧ total (2*A)=2*(L+1) ∧ total (2*A+1)=1 at ta
  have apred: A-1=3*ones L:=by simp [A,ones]
  have dp: total (A-1)=L:=by
    rw [apred,total_step];simp [trits L]
  have dz: total (2*A-1)=2*L+1:=by
    have eq:2*A-1=3*(2*ones L)+1:=by dsimp [A,ones];omega
    rw [eq,total_step,show (3*(2*ones L)+1)%3=1 by omega,show (3*(2*ones L)+1)/3=2*ones L by omega]
    have:=trits L;omega
  change padicValNat 3 ((x+x).choose x)=(path (m+1) x x 0).1+(if k+1=P then L+1 else 0)
  by_cases last:k+1=P
  · have xh:x/P=A:=by rw [xx];exact ds b (by omega) (by omega)
    have q3:(2*b)/P=3:=Nat.div_eq_of_lt_le (by omega) (by omega)
    rw [q3,show 2*(A-1)+3=2*A+1 by omega] at dq
    rw [dq,xh] at corr endbit
    simp [last];omega
  · by_cases early:b<P
    · have xh:x/P=A-1:=by rw [xx];exact dr _ early
      have q1:(2*b)/P=1:=Nat.div_eq_of_lt_le (by omega) (by omega)
      rw [q1,show 2*(A-1)+1=2*A-1 by omega] at dq
      rw [dq,xh] at corr endbit
      simp [last];omega
    · have xh:x/P=A:=by rw [xx];exact ds _ (by omega) (by omega)
      have q2:(2*b)/P=2:=Nat.div_eq_of_lt_le (by omega) (by omega)
      rw [q2,show 2*(A-1)+2=2*A by omega] at dq
      rw [dq,xh] at corr endbit
      simp [last];omega

#print axioms one_cell_outlier
end Windmill.TernaryRare
