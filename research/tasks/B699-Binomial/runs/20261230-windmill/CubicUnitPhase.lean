import CubicFifthContact
set_option autoImplicit false
namespace Windmill.CubicUnitPhase
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd Windmill.CubicFifthContact

theorem level {n x m H D u:ℤ} (a r:ℕ) (hH:H=2^a) (hD:D=2^r) (hn:n=H*u) (hm:n=4*m)
    (hx:4≤x) (hy:4≤n-x) (p:n-1∣3*x*(x-1)) (q:n-2∣12*x*(x-1)*(x-2))
    (s:D∣x-1) (s5:D*H∣(x-1)^5) :
    ∃ z:ℤ,27*W n x=D*H*B m*z ∧ -(2592*u)<D*z ∧ D*z<2592*u:=by
  have b : 0<24*n*A n-W n x ∧ 0<24*n*A n+W n x:=by
    let X:=x-4
    let Y:=n-x-4
    have hX:0≤X:=by dsimp[X];omega
    have hY:0≤Y:=by dsimp[Y];omega
    have ch: x=X+4:=by dsimp[X];ring
    have cn:n=X+Y+8:=by dsimp[X,Y];ring
    rw[cn,ch];unfold W S A;constructor <;> ring_nf <;> positivity
  have hi:=Windmill.CubicFifthContact.arith p q
  obtain ⟨fa,cb⟩:=b_facts hm
  have cB₂:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw[hm];ring⟩
  have co:IsCoprime (D*H) (B m):=by rw[hD,hH];exact cB₂.pow_left.mul_left cB₂.pow_left
  have b27:B m∣27*W n x:=by
    apply (show IsCoprime (B m) 128 by simpa using (cB₂.symm.pow_right:IsCoprime (B m) ((2:ℤ)^7))).dvd_of_dvd_mul_left
    have t:=(dvd_trans (⟨4,by rw[fa];ring⟩:B m∣A n)) hi
    simpa only [show (128:ℤ)*(27*W n x)=3456*W n x by ring] using t
  have hiD:D*H∣W n x:=by
    obtain ⟨d,dd⟩:=s;obtain ⟨w,ww⟩:=s5
    refine ⟨4*w*(x+5)+u*d*T n x,?_⟩
    calc
      _=4*(x-1)^5*(x+5)+n*(x-1)*T n x:=by unfold W;rw[expansion];ring
      _=_:=by rw[ww,dd,hn];ring
  have both:=co.mul_dvd (dvd_mul_of_dvd_right hiD 27) b27
  have hp:0<H:=by rw[hH];positivity
  have bp:0<B m:=by
    have h1:0<4*m-1:=by omega
    have h2:0<2*m-1:=by omega
    unfold B;positivity

  obtain ⟨z,hz⟩:=both
  refine ⟨z,hz,?_,?_⟩
  · apply lt_of_mul_lt_mul_left (a:=H*B m) _ (by positivity)
    rw[fa] at b
    rw[hn] at b hz
    nlinarith only [b.2,hz]
  · apply lt_of_mul_lt_mul_left (a:=H*B m) _ (by positivity)
    rw[fa] at b
    rw[hn] at b hz
    nlinarith only [b.1,hz]

theorem phase {n x m H D v z:ℤ} (hm:n=4*m) (ov:Odd v) (vn:v∣n) (vx:v∣x)
    (lev:27*W n x=D*H*B m*z) : v∣D*H*z-540 :=by
  obtain ⟨b,hb⟩:=ov
  have cp:IsCoprime v (2:ℤ):=⟨1,-b,by rw[hb];ring⟩
  have cp4:IsCoprime v (4:ℤ):=by simpa using (cp.pow_right:IsCoprime v ((2:ℤ)^2))
  have vm:v∣m:=cp4.dvd_of_dvd_mul_left (hm ▸ vn)
  have wb:v∣B m+1:=by
    have id:B m+1=m*(256*m^4-448*m^3+304*m^2-100*m+16):=by unfold B;ring
    rw[id];exact dvd_mul_of_dvd_left vm _
  have ident:S n x-20=x*(4*x^4-12*x^3*n+4*x^3-16*x^2*n^2+76*x^2*n-56*x^2-28*x*n^3+128*x*n^2-204*x*n+104*x+33*n^4-94*n^3+13*n^2+124*n-76)+n*(-5*n^4+35*n^3-95*n^2+125*n-80):=by unfold S;ring
  have dvs:v∣S n x-20:=by rw[ident];exact dvd_add (dvd_mul_of_dvd_left vx _) (dvd_mul_of_dvd_left vn _)
  have dw:v∣W n x+20:=by
    have id: W n x+20=x*S n x-(S n x-20):=by unfold W;ring
    rw[id];exact dvd_sub (dvd_mul_of_dvd_left vx _) dvs
  have id:D*H*z-540=(D*H*z)*(B m+1)-27*(W n x+20):=by linear_combination lev
  rw[id];exact dvd_sub (dvd_mul_of_dvd_right wb _) (dvd_mul_of_dvd_right dw _)

set_option maxHeartbeats 1000000 in
theorem aligned_fixed {n x a u v:ℕ} (hn:n=2^a*u) (ou:Odd u) (ov:Odd v) (vn:v∣n) (vx:v∣x)
    (ue:u=v ∨ u=3*v) (xa:4≤x) (xb:x+4≤n) (row:4∣n)
    (p:(n:ℤ)-1∣3*(x:ℤ)*(x-1)) (q:(n:ℤ)-2∣12*(x:ℤ)*(x-1)*(x-2))
    (big:23≤a) (s:(2:ℕ)^23∣x-1) (sh:(2:ℕ)^(a+23)∣(x-1)^5)
    (align:u∣2^(a+20)-1) :False:=by
  by_cases small:2592*u≤2^23
  · exact fixed_column hn ou ov vn vx ue xa xb row p q (by omega) s sh small
  obtain ⟨m,hm⟩:=row
  have N:(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have M:(n:ℤ)=4*m:=by exact_mod_cast hm
  have X:((x-1:ℕ):ℤ)=(x:ℤ)-1:=Nat.cast_sub (by omega)
  have ex:(2:ℤ)^23∣(x:ℤ)-1:=by rw[←X];exact_mod_cast s
  have ex5:(2:ℤ)^23*2^a∣((x:ℤ)-1)^5:=by
    have h:(2:ℤ)^(a+23)∣((x-1:ℕ):ℤ)^5:=by exact_mod_cast sh
    simpa [X,pow_add,mul_comm] using h
  obtain ⟨z,lev,lo,hi⟩:=level a 23 rfl rfl N M (x:=(x:ℤ)) (by omega) (by omega) p q ex ex5
  have ph:=phase M (v:=(v:ℤ)) (by exact_mod_cast ov) (by exact_mod_cast vn) (by exact_mod_cast vx) lev
  have vv:v∣u:=by
    rcases ue with h|h
    · rw[h]
    · exact ⟨3,by rw[h];ring⟩
  have powpos:1≤(2:ℕ)^(a+20):=Nat.one_le_pow _ _ (by decide)
  have ah:(v:ℤ)∣(2:ℤ)^(a+20)-1:=by
    have t: (v:ℤ)∣((2^(a+20)-1:ℕ):ℤ):=by exact_mod_cast vv.trans align
    push_cast [Nat.cast_sub powpos] at t;exact t
  obtain ⟨c,hc⟩:=ah
  have ce:(2:ℤ)^23*2^a-8=(v:ℤ)*(8*c):=by
    rw[pow_add] at hc
    linear_combination 8*hc
  have phase8:(v:ℤ)∣8*z-540:=by
    obtain ⟨b,hb⟩:=ph;exact ⟨b-8*c*z,by linear_combination hb-z*ce⟩
  norm_num at hi lo small
  have uv:(u:ℤ)≤3*(v:ℤ):=by rcases ue with h|h <;> omega
  have va:0<(v:ℤ):=by obtain ⟨l,hl⟩:=ov;omega
  have lo':-(v:ℤ)<8*z-540:=by omega
  have hi':8*z-540<(v:ℤ):=by omega
  by_cases sign:0≤8*z-540
  · have:=Int.eq_zero_of_dvd_of_nonneg_of_lt sign hi' phase8;omega
  · have:=Int.eq_zero_of_dvd_of_nonneg_of_lt (show 0≤-(8*z-540) by omega) (show -(8*z-540)<(v:ℤ) by omega) (dvd_neg.mpr phase8);omega
theorem original_positive {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^23∣j-1) (h:(2:ℕ)^(a+23)∣(j-1)^5) (align:u∣2^(a+20)-1) : Good n 3 j:=by
  by_cases sm:a≤23
  · exact Windmill.CubicUnitSuffix.original hn ou hj hh ((pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide))))
  by_contra bad
  obtain ⟨e,v,e13,ev,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have vu:v∣u:=⟨e,by rw[ev];ring⟩
  have ur:u=v ∨ u=3*v:=by rcases e13 with z|z <;>simp_all
  obtain ⟨p,q⟩:=original_rows hj hh bad
  exact aligned_fixed hn ou ov (vu.trans du) dj ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) p q (by omega) s h align

theorem original_negative {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^23∣j+1) (h:(2:ℕ)^(a+23)∣(j+1)^5) (align:u∣2^(a+20)-1) : Good n 3 j:=by
  by_cases sm:a≤23
  · exact Windmill.CubicMinusUnit.original hn ou hj hh ((pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide))))
  by_contra bad
  obtain ⟨e,v,e13,ev,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have vu:v∣u:=⟨e,by rw[ev];ring⟩
  have ur:u=v ∨ u=3*v:=by rcases e13 with z|z <;>simp_all
  obtain ⟨p,q⟩:=original_rows hj hh bad
  obtain ⟨pp,qq⟩:=Windmill.CubicTwoUnitJets.reflect_rows p q
  have X:((n-j:ℕ):ℤ)=(n:ℤ)-j:=Nat.cast_sub (by omega)
  have X1:((n-j-1:ℕ):ℤ)=(n:ℤ)-((j:ℤ)+1):=by rw[Nat.cast_sub (show 1≤n-j by omega),X];push_cast;ring
  have dn:(2:ℕ)^23∣n:=(pow_dvd_pow 2 (show 23≤a by omega)).trans ⟨u,hn⟩
  have ii:((2:ℤ)^a*(2:ℤ)^23)∣((j:ℤ)+1)^5:=by rw[←pow_add];exact_mod_cast h
  obtain ⟨D,P⟩:=Windmill.CubicFifthContact.mirror_power (show (2:ℤ)^23∣n by exact_mod_cast dn)
    (show (2:ℤ)^23∣(j:ℤ)+1 by exact_mod_cast s) (show (n:ℤ)=(2:ℤ)^a*u by exact_mod_cast hn) ii
  rw[←X1] at D P
  rw[←pow_add] at P
  rw[←X] at pp qq
  exact aligned_fixed hn ou ov (vu.trans du) (Nat.dvd_sub (vu.trans du) dj) ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) pp qq (by omega) (by exact_mod_cast D)
    (by exact_mod_cast P) align

theorem mersenne_alignment {t a:ℕ} (h:t∣a+20) : (2:ℕ)^t-1∣2^(a+20)-1:=by
  exact Nat.pow_sub_one_dvd_pow_sub_one _ h

/-- An explicit 580-bit row. Both arithmetic progressions include all their legal columns. -/
theorem row580 {j:ℕ} (hj:3<j) (hh:2*j≤(2:ℕ)^480*(2^100-1))
    (s:2^101∣j-1 ∨ 2^101∣j+1) : Good (2^480*(2^100-1)) 3 j:=by
  have od:Odd ((2:ℕ)^100-1):=by decide
  have al:((2:ℕ)^100-1)∣2^(480+20)-1:=mersenne_alignment (by decide:100∣480+20)
  have transform (b:ℕ) (db:(2:ℕ)^101∣b) : (2:ℕ)^23∣b ∧ (2:ℕ)^(480+23)∣b^5:=by
    refine ⟨(pow_dvd_pow 2 (by decide:23≤101)).trans db,?_⟩
    apply (pow_dvd_pow 2 (by decide:480+23≤101*5)).trans
    rw [pow_mul];exact pow_dvd_pow_of_dvd db _
  rcases s with a|b
  · obtain ⟨d,p⟩:=transform _ a
    exact original_positive rfl od hj hh d p al
  · obtain ⟨d,p⟩:=transform _ b
    exact original_negative rfl od hj hh d p al

#print axioms row580
#print axioms original_positive
#print axioms original_negative
#print axioms level
#print axioms phase
#print axioms aligned_fixed
end Windmill.CubicUnitPhase
