import CubicFourthContact
import CubicMinusUnit
set_option autoImplicit false
namespace Windmill.CubicTwoUnitJets
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd Windmill.CubicFourthContact

def Q (n j:ℤ):ℤ:=(j-1)*(j-2*n+2)*(2*j^4-2*j^3*n-2*j^3-3*j^2*n^2+11*j^2*n-6*j^2-2*j*n^3+11*j*n^2-19*j*n+10*j-n^4+6*n^3-13*n^2+12*n-4)
def Qrem (n j:ℤ):ℤ:=-6*j^4+j^3*n+11*j^3+4*j^2*n^2-17*j^2*n+15*j^2+3*j*n^3-20*j*n^2+47*j*n-46*j+2*n^4-14*n^3+38*n^2-50*n+32
theorem q_expand (n j:ℤ) : Q n j=2*(j-1)^4*(j+2)^2+n*(j-1)*Qrem n j:=by unfold Q Qrem;ring
theorem q_word (n j:ℤ) : 2*Q n j= -val n j .g012+6*val n j .g102-3*val n j .g111+2*val n j .g201:=by
  unfold Q val L;simp only [Bool.false_eq_true,if_true,if_false];ring
theorem q_arith {n j:ℤ} (h:(n-1)∣3*j*(j-1)) (v:(n-2)∣12*j*(j-1)*(j-2)) : A n∣864*Q n j:=by
  obtain ⟨b,eb⟩:=row_divides h v .g012;obtain ⟨c,ec⟩:=row_divides h v .g102
  obtain ⟨d,ed⟩:=row_divides h v .g111;obtain ⟨e,ee⟩:=row_divides h v .g201
  exact ⟨-b+6*c-3*d+2*e,by linear_combination 432*(q_word n j)-eb+6*ec-3*ed+2*ee⟩
private theorem box (x y:ℤ) (hx:0≤x) (hy:0≤y) :
    0<6*(x+y+8)*A (x+y+8)-J (x+y+8) (x+4) ∧
    0<6*(x+y+8)*A (x+y+8)+J (x+y+8) (x+4) ∧
    0<Q (x+y+8) (x+4) ∧ 0<6*(x+y+8)*A (x+y+8)-Q (x+y+8) (x+4) :=by
  unfold A J R Q;refine ⟨?_,?_,?_,?_⟩ <;> ring_nf <;> positivity
theorem signed_box {n x:ℤ} (h1:4≤x) (h2:4≤n-x) : -(6*n*A n)<J n x ∧ J n x<6*n*A n ∧ 0<Q n x ∧ Q n x<6*n*A n :=by
  have h:=box (x-4) (n-x-4) (by omega) (by omega)
  rw [show x-4+(n-x-4)+8=n by ring,show x-4+4=x by ring] at h
  exact ⟨by linarith only[h.2.1],by linarith only[h.1],h.2.2.1,by linarith only[h.2.2.2]⟩

theorem jet_multiple {H u n x:ℤ} (hn:n=H*u) (sx:2048∣x-1) (s4:2048*H∣(x-1)^4) :
    2048*H∣J n x ∧ 2048*H∣Q n x:=by
  obtain ⟨d,dd⟩:=sx;obtain ⟨w,ww⟩:=s4
  exact ⟨⟨4*x*w*(x+4)-2*u*x*d*E n x,by rw[expansion,ww,dd,hn];ring⟩,
     ⟨2*w*(x+2)^2+u*d*Qrem n x,by rw[q_expand,ww,dd,hn];ring⟩⟩

theorem lattice {H u m n W:ℤ} (a:ℕ) (hH:H=2^a) (hn:n=H*u) (hm:n=4*m) (ou:Odd u)
    (aw:A n∣864*W) (hd:2048*H∣W) :
    (2048*H*B m∣27*W) ∧ ((u∣27*W) → 2048*n*A n∣108*W) :=by
  obtain ⟨fa,cb⟩:=b_facts hm
  have du:u∣n:=⟨H,by rw[hn];ring⟩
  have cB₂:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw[hm];ring⟩
  have b27:B m∣27*W:=by
    apply (show IsCoprime (B m) 32 by simpa using (cB₂.symm.pow_right:IsCoprime (B m) ((2:ℤ)^5))).dvd_of_dvd_mul_left
    have t:=(dvd_trans (⟨4,by rw[fa];ring⟩:B m∣A n)) aw
    simpa only [show (32:ℤ)*(27*W)=864*W by ring] using t
  have hB:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨u,hn⟩
  have cp:IsCoprime (2048:ℤ) (B m):=by simpa using (cB₂.pow_left:IsCoprime ((2:ℤ)^11) (B m))
  have bh:2048*H*B m∣27*W:=(cp.mul_left hB).mul_dvd (dvd_mul_of_dvd_right hd 27) b27
  refine ⟨bh,?_⟩;intro uj
  obtain ⟨l,ol⟩:=ou
  have cu₂:IsCoprime u (2:ℤ):=⟨1,-l,by rw[ol];ring⟩
  have cup:IsCoprime u (2048:ℤ):=by simpa using (cu₂.pow_right:IsCoprime u ((2:ℤ)^11))
  have cuH:IsCoprime u H:=by rw[hH];exact cu₂.pow_right
  have cc:IsCoprime u (2048*H*B m):=(cup.mul_right cuH).mul_right (cb.of_isCoprime_of_dvd_left du)
  obtain ⟨w,hw⟩:=cc.mul_dvd uj bh
  refine ⟨w,?_⟩
  calc
    108*W=4*(27*W):=by ring
    _=_:=by rw[hw,fa,hn];ring

theorem restrict_odd {n x u v e:ℤ} (vx:v∣x) (vn:v∣n) (vo:Odd v) (vp:0<v)
    (ue:u=e*v) (e13:e=1 ∨ e=3) (rx:R n x=0) : u=1 ∨ u=3:=by
  have h : R n x+8 = x*(2*x^3-6*x^2*n+2*x^2-3*x*n^2+23*x*n-18*x-4*n^3+19*n^2-37*n+22)+n*(9*n^3-32*n^2+29*n+2):=by unfold R;ring
  have d:v∣R n x+8:=by rw[h];exact dvd_add (dvd_mul_of_dvd_left vx _) (dvd_mul_of_dvd_left vn _)
  rw [rx,zero_add] at d
  have l:v≤8:=Int.le_of_dvd (by decide) d
  have v1:v=1:=by
    obtain ⟨b,hb⟩:=vo
    have cases:v=1 ∨ v=3 ∨ v=5 ∨ v=7:=by omega
    rcases cases with h|h|h|h
    · exact h
    · rw[h] at d;omega
    · rw[h] at d;omega
    · rw[h] at d;omega
  simpa[ue,v1] using e13

theorem contradiction {n x u v e m H:ℤ} (a:ℕ) (hH:H=2^a) (hn:n=H*u) (hm:n=4*m)
    (ou:Odd u) (ov:Odd v) (vp:0<v) (ue:u=e*v) (e13:e=1 ∨ e=3)
    (vx:v∣x) (h1:4≤x) (h2:4≤n-x)
    (r1:n-1∣3*x*(x-1)) (r2:n-2∣12*x*(x-1)*(x-2))
    (sx:2048∣x-1) (s4:2048*H∣(x-1)^4) : False:=by
  obtain ⟨lo,hi,po,bo⟩:=signed_box h1 h2
  obtain ⟨dj,dq⟩:=jet_multiple hn sx s4
  have vj:v∣J n x:=by unfold J;exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_of_dvd_right vx 2) _) _
  obtain ⟨b,hb⟩:=vj
  have uj:u∣27*J n x:=by
    rcases e13 with h|h <;>rw[h] at ue
    · exact ⟨27*b,by rw[ue,hb];ring⟩
    · exact ⟨9*b,by rw[ue,hb];ring⟩
  have jd:=(lattice a hH hn hm ou (arith r1 r2) dj).2 uj
  have np:0<n:=by omega
  have e1:0<n-1:=by omega
  have e2:0<n-2:=by omega
  have ap:0<A n:=by unfold A;positivity
  have na:0<n*A n:=by positivity
  have z:J n x=0:=by
    by_cases le:0≤J n x
    · have z:=Int.eq_zero_of_dvd_of_nonneg_of_lt (mul_nonneg (by decide:0≤(108:ℤ)) le)
             (show 108*J n x<2048*n*A n by nlinarith only [hi,na]) jd
      omega
    · have dneg:2048*n*A n∣-(108*J n x):=dvd_neg.mpr jd
      have z:=Int.eq_zero_of_dvd_of_nonneg_of_lt (show 0≤-(108*J n x) by omega)
             (show -(108*J n x)<2048*n*A n by nlinarith only [lo,na]) dneg
      omega
  have rx:R n x=0:=by
    unfold J at z
    rcases mul_eq_zero.mp z with bad|r
    · have h:0<2*x*(x-1):=mul_pos (by omega) (by omega)
      omega
    · exact r
  have vu:v∣u:=⟨e,by rw[ue];ring⟩
  have un:u∣n:=⟨H,by rw[hn];ring⟩
  have us:=restrict_odd vx (vu.trans un) ov vp ue e13 rx
  have qd:=(lattice a hH hn hm ou (q_arith r1 r2) dq).1
  have lb:=Int.le_of_dvd (show 0<27*Q n x by positivity) qd
  have fa:=(b_facts hm).1
  rcases us with u1|u3
  · have clean:n*A n=4*(H*B m):=by rw[fa,hn,u1];ring
    nlinarith only [lb,bo,na,clean]
  · have clean:n*A n=12*(H*B m):=by rw[fa,hn,u3];ring
    nlinarith only [lb,bo,na,clean]

theorem reflect_rows {n j:ℤ} (r1:n-1∣3*j*(j-1)) (r2:n-2∣12*j*(j-1)*(j-2)) :
    n-1∣3*(n-j)*(n-j-1) ∧ n-2∣12*(n-j)*(n-j-1)*(n-j-2):=by
  obtain ⟨b,hb⟩:=r1;obtain ⟨d,hd⟩:=r2
  refine ⟨⟨b+3*(n-2*j),by linear_combination hb⟩,⟨-d+12*((n-j)*(n-j-1)-j*(n-j-1)+j*(j-1)-j),?_⟩⟩
  linear_combination -hd

theorem mirror_original {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:2048∣n-j-1) (h:(2:ℕ)^(a+11)∣(n-j-1)^4) : Good n 3 j :=by
  by_contra bad
  obtain ⟨m,hm⟩:=cubic_bad_four bad hj (by omega)
  have hm':(n:ℤ)=4*m:=by exact_mod_cast hm
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  obtain ⟨e,v,e13,ov,od,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw [hn];ring⟩:u∣n) ou bad
  obtain ⟨r1,r2⟩:=original_rows hj hh bad
  obtain ⟨s1,s2⟩:=reflect_rows r1 r2
  have cast:((n-j-1:ℕ):ℤ)=(n:ℤ)-j-1:=by push_cast[Nat.cast_sub (show j≤n by omega),Nat.cast_sub (show 1≤n-j by omega)];ring
  have s':(2048:ℤ)∣(n:ℤ)-j-1:=by rw[←cast];exact_mod_cast s
  have h':(2048:ℤ)*2^a∣((n:ℤ)-j-1)^4:=by
    have h0:(2:ℤ)^(a+11)∣((n-j-1:ℕ):ℤ)^4:=by exact_mod_cast h
    simpa [cast,pow_add,mul_comm] using h0
  have vu:v∣u:=⟨e,by rw[ov];ring⟩
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have x:v∣n-j:=Nat.dvd_sub (vu.trans du) dj
  have x':(v:ℤ)∣(n:ℤ)-j:=by rw[←Nat.cast_sub (show j≤n by omega)];exact_mod_cast x
  have vp:0<v:=by obtain ⟨b,hb⟩:=od;omega
  exact contradiction a rfl hn' hm' (by exact_mod_cast ou) (v:=(v:ℤ)) (e:=(e:ℤ))
    (by exact_mod_cast od) (by exact_mod_cast vp) (by exact_mod_cast ov)
    (by rcases e13 with h|h <;> simp[h]) x' (by omega) (by omega) s1 s2 s' h'

theorem negative_original {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:2048∣j+1) (h:(2:ℕ)^(a+11)∣(j+1)^4) : Good n 3 j:=by
  by_cases sm:a≤11
  · apply Windmill.CubicMinusUnit.original hn ou hj hh
    exact (show (2:ℕ)^a∣2048 by exact_mod_cast pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide)))
  have ha:(2048:ℕ)∣2^a:=by exact_mod_cast(pow_dvd_pow 2 (show 11≤a by omega))
  have nn:(2048:ℕ)∣n:=ha.trans ⟨u,hn⟩
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  let b:ℤ:=(j:ℤ)+1
  have cast:((n-j-1:ℕ):ℤ)=(n:ℤ)-b:=by
    push_cast[Nat.cast_sub (show j≤n by omega),Nat.cast_sub (show 1≤n-j by omega)];dsimp[b];ring
  obtain ⟨t,ht⟩:=(show (2048:ℤ)∣n by exact_mod_cast nn)
  obtain ⟨d,ds⟩:=(show (2048:ℤ)∣b by dsimp[b];exact_mod_cast s)
  have dlt:(n:ℤ)-2*b=2048*(t-2*d):=by omega
  have dz:(2048:ℤ)∣((n:ℤ)-b):=⟨t-d,by omega⟩
  have v:(2048:ℤ)*2^a∣b^4:=by
    have H:(2:ℤ)^(a+11)∣b^4:=by dsimp [b];exact_mod_cast h
    simpa [pow_add,mul_comm] using H
  obtain ⟨w,ww⟩:=v
  have vv:(2048:ℤ)*2^a∣((n:ℤ)-b)^4:=by
    refine ⟨w+(u:ℤ)*(t-2*d)*(((n:ℤ)-b)^2+b^2),?_⟩
    calc
      _=b^4+(n:ℤ)*(n-2*b)*(((n:ℤ)-b)^2+b^2):=by ring
      _=_:=by rw[ww,dlt,hn'];ring
  apply mirror_original hn ou hj hh
  · exact_mod_cast (show (2048:ℤ)∣((n-j-1:ℕ):ℤ) by rwa[cast])
  · exact_mod_cast (show (2:ℤ)^(a+11)∣((n-j-1:ℕ):ℤ)^4 by simpa [cast,pow_add,mul_comm] using vv)

#print axioms negative_original
#print axioms q_word
#print axioms signed_box
#print axioms contradiction
#print axioms mirror_original
end Windmill.CubicTwoUnitJets
