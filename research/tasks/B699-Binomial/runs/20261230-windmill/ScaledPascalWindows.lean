import ThirdRareDigits
import ThirdDepthRetention
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PrefixWindow
open Finset

private theorem scale_mod (Q P x s : ℕ) (hP:0<P) (hs:s<Q) :
  (Q*x+s)%(Q*P)=Q*(x%P)+s := by
 have lt:Q*(x%P)+s<Q*P:=by
   have t:=Nat.mul_le_mul_left Q (Nat.succ_le_of_lt (Nat.mod_lt x hP))
   rw [Nat.mul_succ] at t;omega
 have e:Q*x+s=Q*P*(x/P)+(Q*(x%P)+s):=by
   rw [Nat.mul_assoc Q P (x/P),←Nat.add_assoc,←Nat.mul_add,Nat.div_add_mod]
 rw [e,Nat.mul_add_mod,Nat.mod_eq_of_lt lt]

private theorem interior (M W n j Q : ℕ) 
 (bot:M*(n%W)+Q≤n%(M*W)) (top:n%(M*W)+Q≤M*W)
 (left:n<M*j+Q) (right:M*j<n+Q) : n%W<j%W := by
 let b:=n/(M*W)
 have z:M*W*b+n%(M*W)=n:=Nat.div_add_mod _ _
 have bb:M*(W*b+n%W)+Q≤n:=by
   calc M*(W*b+n%W)+Q=M*W*b+(M*(n%W)+Q):=by ring
        _≤M*W*b+n%(M*W):=Nat.add_le_add_left bot _
        _=n:=z
 have tt:n+Q≤M*(W*(b+1)):=by
   calc n+Q=M*W*b+(n%(M*W)+Q):=by omega
        _≤M*W*b+M*W:=Nat.add_le_add_left top _
        _=M*(W*(b+1)):=by ring
 have jl:W*b+n%W<j:=Nat.lt_of_mul_lt_mul_left (by omega :M*(W*b+n%W)<M*j)
 have ju:j<W*(b+1):=Nat.lt_of_mul_lt_mul_left (lt_of_lt_of_le right tt)
 rw [Nat.mul_succ] at ju
 have shape:j=W*b+(j-W*b):=by omega
 have kecil:j-W*b<W:=by omega
 have rem:j%W=j-W*b:=by
   conv_lhs => rw [shape,Nat.mul_add_mod,Nat.mod_eq_of_lt kecil]
 omega

/-- Any borrow of the prefix floor(x/M) persists at the scaled level for
every column in the strict interval |M*j-n|<Q. Here P,Q may be any
positive moduli; only the final application specializes to powers of 3 or 5. -/
theorem borrow_transport (M P Q x s j:ℕ) (hm:0<M) (hp:0<P) (hs:s<Q)
 (pre:x%P<(x/M)%P) (left:Q*x+s<M*j+Q) (right:M*j<Q*x+s+Q) :
 (Q*x+s)%(Q*P)<j%(Q*P) := by
 let A:=x%(M*P)
 let B:=x%P
 have ea:A/M=(x/M)%P:=Nat.mod_mul_right_div_self _ _ _
 have hh:B<A/M:=by simpa only [ea] using pre
 have a_lt:A<M*P:=Nat.mod_lt _ (Nat.mul_pos hm hp)
 have bp:B<P:=Nat.mod_lt x hp
 have divlt:A/M<P:=(Nat.div_lt_iff_lt_mul hm).mpr (by simpa [Nat.mul_comm] using a_lt)
 have AB:A%P=B:=Nat.mod_mod_of_dvd x (Nat.dvd_mul_left _ _)
 have t:M*(B+1)≤A:=(Nat.mul_le_mul_left M (Nat.succ_le_of_lt hh)).trans (Nat.mul_div_le _ _)
 have t2:A+2≤M*P:=by
   by_contra! no
   have a1:A+1=M*P:=by omega
   have z:(A+1)%P=0:=by rw [a1];simp
   have lt:B+1<P:=by omega
   have e:(A+1)%P=(A%P+1)%P:=(Nat.mod_add_mod _ _ _).symm
   rw [e,AB,Nat.mod_eq_of_lt lt] at z
   omega
 have bal:M*s+Q≤M*Q+s:=by
   cases M with
   | zero => omega
   | succ m =>
      have z:=Nat.mul_le_mul_left m (Nat.le_of_lt hs)
      simp only [Nat.succ_mul];omega
 have bnd:M*(Q*B+s)+Q≤Q*A+s:=by
   calc M*(Q*B+s)+Q=Q*(M*B)+(M*s+Q):=by ring
        _≤Q*(M*B)+(M*Q+s):=Nat.add_le_add_left bal _
        _=Q*(M*(B+1))+s:=by ring
        _≤Q*A+s:=Nat.add_le_add_right (Nat.mul_le_mul_left Q t) _
 have top:Q*A+s+Q≤Q*(M*P):=by
   have h:=Nat.mul_le_mul_left Q t2
   rw [Nat.mul_add,Nat.mul_two] at h;omega
 have e1:(Q*x+s)%(Q*P)=Q*B+s:=scale_mod _ _ _ _ hp hs
 have e2:(Q*x+s)%(M*(Q*P))=Q*A+s:=by
   rw [show M*(Q*P)=Q*(M*P) by ring];exact scale_mod _ _ _ _ (Nat.mul_pos hm hp) hs
 apply interior M (Q*P) _ _ Q _ _ left right
 · rw [e1,e2];exact bnd
 · rw [e2,show M*(Q*P)=Q*(M*P) by ring];exact top

/-- The actual coefficient inequality: prefix borrows inject into
distinct higher positions for every column in a whole window. -/
theorem depth_transport (p M e x s j : ℕ) (fixed:p=3 ∨ p=5) (hm:0<M)
 (hs:s<p^e) (hj:j≤p^e*x+s)
 (left:p^e*x+s<M*j+p^e) (right:M*j<p^e*x+s+p^e) :
 padicValNat p (x.choose (x/M))≤padicValNat p ((p^e*x+s).choose j) := by
 have hp:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨hp⟩
 have ba:=Nat.div_le_self x M
 let B:=Nat.log p x+1
 let C:=B+e+Nat.log p (p^e*x+s)+1
 have hb:Nat.log p x<B:=by dsimp [B];omega
 have hc:Nat.log p (p^e*x+s)<C:=by dsimp [C];omega
 rw [padicValNat_choose ba hb,padicValNat_choose hj hc]
 apply Finset.card_le_card_of_injOn (fun i:ℕ => e+i)
 · intro i hi
   obtain ⟨hi,carry⟩:=Finset.mem_filter.mp hi
   have b: x%(p^i)<(x/M)%(p^i) := (ThirdDepth.residue_borrow p x (x/M) i fixed ba).mp carry
   have h2:=borrow_transport M (p^i) (p^e) x s j hm (pow_pos hp.pos _) hs b left right
   apply Finset.mem_filter.mpr
   constructor
   · obtain ⟨l,u⟩:=Finset.mem_Ico.mp hi
     have lo : 1≤e+i := by omega
     have up : e+i<C := by dsimp [C]; omega
     exact Finset.mem_Ico.mpr ⟨lo,up⟩
   · apply (ThirdDepth.residue_borrow p _ _ _ fixed hj).mpr
     simpa only [ThirdDepth.borrow,pow_add] using h2
 · intro a ha b hb he;change e+a=e+b at he;omega

/-- Matching witness near n/M has a zero low column suffix and exactly
the prefix's depth. -/
theorem zero_suffix (p e x y s:ℕ) (fixed:p=3 ∨ p=5) (hy:y≤x) (hs:s<p^e) :
 padicValNat p ((p^e*x+s).choose (p^e*y))=padicValNat p (x.choose y) := by
 have pos:0<p:=by rcases fixed with rfl|rfl <;> decide
 induction e generalizing s with
 | zero =>
   have z:s=0:=by simpa using hs
   simp [z]
 | succ e ih =>
   have sl:s/p<p^e:=(Nat.div_lt_iff_lt_mul pos).mpr (by simpa [pow_succ] using hs)
   have rem:s%p<p:=Nat.mod_lt _ pos
   have hx:p^(e+1)*x+s=p*(p^e*x+s/p)+s%p:=by
     rw [Nat.mul_add,show p*(p^e*x)=p^(e+1)*x by ring]
     have := Nat.div_add_mod s p;omega
   have hyf:p^(e+1)*y=p*(p^e*y)+0:=by ring
   rw [hx,hyf,ThirdRareCells.drop_clear p _ _ _ _ fixed (Nat.zero_le _) rem
     ((Nat.mul_le_mul_left (p^e) hy).trans (Nat.le_add_right _ _))]
   exact ih (s/p) sl

/-- Balanced digit-sum identity (there is no truncated subtraction in the
conclusion). This permits a direct counting argument at all reciprocal
place-value slopes, not only lag one. -/
theorem lag_digits (p a q s : ℕ) (fixed:p=3 ∨ p=5) (hs:s<p^a) :
 (p-1)*padicValNat p ((p^a*q+s).choose q)+(p.digits s).sum =
 (p.digits ((p^a-1)*q+s)).sum := by
 have hp:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨hp⟩
 have powpos:0<p^a:=pow_pos hp.pos _
 have hq:q≤p^a*q+s:=by
   have zz:=Nat.mul_le_mul_right q (Nat.succ_le_of_lt powpos)
   simp only [Nat.one_mul] at zz;omega
 have spl:p^a*q+s-q=(p^a-1)*q+s:=by
   have z:=Nat.mul_le_mul_right q (Nat.succ_le_of_lt powpos)
   simp only [Nat.one_mul] at z
   rw [Nat.sub_mul,Nat.one_mul];omega
 have cat:(p.digits (p^a*q+s)).sum=(p.digits q).sum+(p.digits s).sum:=by
   by_cases z:q=0
   · simp [z]
   have len: (p.digits s).length≤a:=(Nat.digits_length_le_iff hp.one_lt s).mpr hs
   have e:=Nat.digits_append_zeroes_append_digits (k:=a-(p.digits s).length)
     (n:=s) hp.one_lt (Nat.pos_of_ne_zero z)
   rw [show (p.digits s).length+(a-(p.digits s).length)=a by omega] at e
   have k:=congrArg List.sum e
   simpa [Nat.add_comm,List.sum_append] using k.symm
 have leg (w : ℕ) : (p-1)*padicValNat p w.factorial+(p.digits w).sum=w := by
   rw [sub_one_mul_padicValNat_factorial,Nat.sub_add_cancel (Nat.digit_sum_le _ _)]
 have E:=congrArg (padicValNat p) (Nat.choose_mul_factorial_mul_factorial hq)
 rw [padicValNat.mul (Nat.mul_ne_zero (Nat.choose_ne_zero hq) (Nat.factorial_ne_zero _))
     (Nat.factorial_ne_zero _),padicValNat.mul (Nat.choose_ne_zero hq) (Nat.factorial_ne_zero _)] at E
 have scaled:=congrArg (fun w:ℕ => (p-1)*w) E
 simp only [Nat.mul_add] at scaled
 have l1:=leg (p^a*q+s)
 have l2:=leg q
 have l3:=leg (p^a*q+s-q)
 rw [cat] at l1
 rw [←spl]
 omega
#print axioms lag_digits

#print axioms depth_transport
#print axioms zero_suffix

#print axioms borrow_transport
end Windmill.PrefixWindow
