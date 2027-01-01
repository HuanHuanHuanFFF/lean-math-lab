import PascalThreeHighBoundary
set_option autoImplicit false
namespace Windmill.TernaryMoments
def upperC (P x y:ℕ):ℤ := (total (x/P):ℤ)+total (y/P)-total ((x+y)/P)

theorem concatenate (m a b:ℕ) (hb:b<3^m):total (3^m*a+b)=total a+total b:=by
  have z:=total_split m (3^m*a+b);have q:=total_split m b
  rw [periodic,Nat.mul_add_div (pow_pos (by decide) m),Nat.div_eq_of_lt hb,add_zero] at z
  rw [Nat.div_eq_of_lt hb] at q
  have zz:total 0=0:=by decide
  omega

private theorem top (L:ℕ):total (3^L)=1:=by
  induction L with
  | zero=>decide
  | succ L ih=>rw [total_step (3^(L+1)),pow_succ'];simp [ih]

private theorem packed (L:ℕ):total (3^L-1)=2*L:=by
  induction L with
  | zero=>decide
  | succ L ih=>
    have p:0<3^L:=pow_pos (by decide) _
    rw [total_step (3^(L+1)-1),pow_succ',
      show (3*3^L-1)%3=2 by omega,show (3*3^L-1)/3=3^L-1 by omega,ih];omega

private theorem packedMinus (L:ℕ):total (3^(L+1)-2)+1=2*(L+1):=by
  have p:0<3^L:=pow_pos (by decide) _
  rw [total_step (3^(L+1)-2),pow_succ',
    show (3*3^L-2)%3=1 by omega,show (3*3^L-2)/3=3^L-1 by omega,packed];omega

/-- The observable on the three high-quotient plateaus has at most three
large breakpoints in the construction, at a, ceil(P/2), and P-a. -/
private theorem geometry (P A B a k:ℕ) (pp:0<P) (ap:2*a≤P) (kp:k<P):
 upperC P (P*A+(P-a)+k) (P*B+a+k)=
 (total (A+(if a≤k then 1 else 0)):ℤ)+total (B+(if P≤a+k then 1 else 0))-
 total ((A+B+1)+(if P≤2*k then 1 else 0)):=by
  have div (x:ℕ) (h:x<2*P): x/P=(if P≤x then 1 else 0):=by
    split_ifs with hq
    · exact Nat.div_eq_of_lt_le (by omega) (by omega)
    · exact Nat.div_eq_of_lt (by omega)
  have x:(P*A+(P-a)+k)/P=A+(if a≤k then 1 else 0):=by
    rw [Nat.add_assoc,Nat.mul_add_div pp,div _ (by omega)]
    split_ifs <;> omega
  have y:(P*B+a+k)/P=B+(if P≤a+k then 1 else 0):=by
    rw [Nat.add_assoc,Nat.mul_add_div pp,div _ (by omega)]
  have xy:(P*A+(P-a)+k)+(P*B+a+k)=P*(A+B+1)+2*k:=by
    have h:P-a+a=P:=by omega
    simp only [mul_add,mul_one];omega
  unfold upperC;rw [x,y,xy,Nat.mul_add_div pp,div _ (by omega)]

/-- For Qx=3^h, Qz=3^(h+L+1), Qy=Qz-Qx, the upper corrections at
the four successive plateaus are exactly 2h-1,0,2(h+L+1)-1,2(L+1).
The display is subtraction-free on the input coordinates. -/
theorem four_heights (P a k h L:ℕ) (pp:0<P) (ap:2*a≤P) (kp:k<P):
 let A:=3^h-1
 let B:=3^h*(3^(L+1)-1)-1
 upperC P (P*A+(P-a)+k) (P*B+a+k)=
 if k<a then 2*(h:ℤ)-1 else if 2*k<P then 0 else
   if a+k<P then 2*((h:ℤ)+L+1)-1 else 2*((L:ℤ)+1) := by
  let Q:=3^h;let R:=3^(L+1);let A:=Q-1;let B:=Q*(R-1)-1
  have q:0<Q:=pow_pos (by decide) _
  have r:3≤R:=by dsimp [R];rw [pow_succ'];have:=pow_pos (by decide : 0<3) L;omega
  have rr:R-1=R-2+1:=by omega
  have bplus:B+1=Q*(R-1):=by
    dsimp [B];have:=Nat.mul_pos q (show 0<R-1 by omega);omega
  have aplus:A+1=Q:=by dsimp [A];omega
  have bform:B=Q*(R-2)+(Q-1):=by
    have bb:=bplus;rw [rr,Nat.mul_add,Nat.mul_one] at bb;omega
  have Spos:0<Q*R:=Nat.mul_pos q (by omega)
  have sum:A+B+1=Q*R-1:=by
    have h1:Q*R=Q*(R-1)+Q:=by
      calc Q*R=Q*((R-1)+1):=by congr 1;omega
           _=_:=by ring
    omega
  have sprod:Q*R=3^(h+(L+1)):=by exact (pow_add (3:ℕ) h (L+1)).symm
  have xa:total A=2*h:=packed h
  have xb:total B+1=2*(h+(L+1)):=by
    rw [bform,concatenate h (R-2) (Q-1) (by omega),packed h]
    have pl:=packedMinus L;change total (R-2)+1=2*(L+1) at pl;omega
  have xA:total (A+1)=1:=by rw [aplus];exact top h
  have xB:total (B+1)=2*(L+1):=by
    rw [bplus,show Q*(R-1)=3^h*(R-1)+0 by simp [Q],concatenate h _ 0 q]
    have zero:total 0=0:=by decide
    rw [zero,add_zero];exact packed _
  have zA:total (A+B+1)=2*(h+(L+1)):=by rw [sum,sprod,packed]
  have zB:total ((A+B+1)+1)=1:=by
    rw [sum,Nat.sub_add_cancel (by omega),sprod,top]
  change upperC P (P*A+(P-a)+k) (P*B+a+k)=_
  rw [geometry P A B a k pp ap kp]
  split_ifs <;> (try simp only [add_zero]) <;> omega

#print axioms four_heights
end Windmill.TernaryMoments