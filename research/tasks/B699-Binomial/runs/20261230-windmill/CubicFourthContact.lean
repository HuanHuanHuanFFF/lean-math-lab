import CubicUnitSuffix
set_option autoImplicit false
namespace Windmill.CubicFourthContact
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd

def R (n j : ℤ) : ℤ := 2*j^4-6*j^3*n+2*j^3-3*j^2*n^2+23*j^2*n-18*j^2-4*j*n^3+19*j*n^2-37*j*n+22*j+9*n^4-32*n^3+29*n^2+2*n-8
def J (n j : ℤ) : ℤ := 2*j*(j-1)*R n j
def E (n j : ℤ) : ℤ := 6*j^3+3*j^2*n-23*j^2+4*j*n^2-19*j*n+37*j-9*n^3+32*n^2-29*n-2
theorem expansion (n j:ℤ) : J n j=4*j*(j-1)^4*(j+4)-2*n*j*(j-1)*E n j := by
  unfold J R E;ring
theorem membership (n j:ℤ) : 2*J n j= -27*val n j .g021-31*val n j .g102+144*val n j .g111-81*val n j .g120+3*val n j .g201+54*n*A n :=by
  unfold J R A val L;simp only [Bool.false_eq_true,if_false,if_true];ring
theorem arith {n j:ℤ} (h:(n-1)∣3*j*(j-1)) (v:(n-2)∣12*j*(j-1)*(j-2)) : A n∣864*J n j :=by
  obtain ⟨b,eb⟩:=row_divides h v .g021;obtain ⟨c,ec⟩:=row_divides h v .g102
  obtain ⟨d,ed⟩:=row_divides h v .g111;obtain ⟨e,ee⟩:=row_divides h v .g120
  obtain ⟨f,ef⟩:=row_divides h v .g201
  refine ⟨-27*b-31*c+144*d-81*e+3*f+432*54*n,?_⟩
  linear_combination 432*(membership n j) -27*eb-31*ec+144*ed-81*ee+3*ef

private theorem positive_xy (x y:ℤ) (hx:0≤x) (hy:0≤y) : 0<R (2*(x+4)+y) (x+4) :=by
  unfold R;ring_nf;positivity
private theorem margin_xy (x y:ℤ) (hx:0≤x) (hy:0≤y) :
    0<4*(2*(x+4)+y)*A (2*(x+4)+y)-J (2*(x+4)+y) (x+4) :=by
  unfold A J R;ring_nf;positivity
theorem bounds {n j:ℤ} (hj:3<j) (hh:2*j≤n) : 0<J n j ∧ J n j<4*n*A n :=by
  have hp:=positive_xy (j-4) (n-2*j) (by omega) (by omega)
  have hm:=margin_xy (j-4) (n-2*j) (by omega) (by omega)
  rw[show j-4+4=j by ring,show 2*j+(n-2*j)=n by ring] at hp hm
  exact ⟨by unfold J;exact mul_pos (mul_pos (by omega) (by omega)) hp,by linarith only [hm]⟩
theorem high_at_one {H u n j:ℤ} (hn:n=H*u) (en:2∣n)
    (small:128∣j-1) (high:128*H∣(j-1)^4) : 512*H∣J n j:=by
  obtain ⟨d,dd⟩:=small;obtain ⟨w,ww⟩:=high
  obtain ⟨m,mm⟩:=en
  have jl:j=128*d+1:=by omega
  have ev:2∣E n j:=by unfold E;rw[mm,jl];ring_nf;omega
  obtain ⟨l,ll⟩:=ev
  refine ⟨j*w*(j+4)-u*j*d*l,?_⟩
  rw[expansion,ww,dd,ll,hn];ring

theorem combine {H u v e m n j:ℤ} (a:ℕ) (hH:H=2^a) (hn:n=H*u) (hm:n=4*m)
    (ou:Odd u) (ev:e=1 ∨ e=3) (hu:u=e*v) (hj:v∣j)
    (hi:A n∣864*J n j) (hd:512*H∣J n j) : 512*n*A n∣108*J n j :=by
  obtain ⟨fa,cb⟩:=b_facts hm
  have du:u∣n:=⟨H,by rw[hn];ring⟩
  have cB₂:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw[hm];ring⟩
  have b27:B m∣27*J n j:=by
    apply (show IsCoprime (B m) 32 by simpa using (cB₂.symm.pow_right:IsCoprime (B m) ((2:ℤ)^5))).dvd_of_dvd_mul_left
    have t:=(dvd_trans (⟨4,by rw[fa];ring⟩:B m∣A n)) hi
    simpa only [show (32:ℤ)*(27*J n j)=864*J n j by ring] using t
  have hB:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨u,hn⟩
  have c512:IsCoprime (512:ℤ) (B m):=by simpa using (cB₂.pow_left:IsCoprime ((2:ℤ)^9) (B m))
  have bh:512*H*B m∣27*J n j:=(c512.mul_left hB).mul_dvd (dvd_mul_of_dvd_right hd 27) b27
  obtain ⟨s,ss⟩:=hj
  have vJ:v∣J n j:=⟨2*s*(j-1)*R n j,by unfold J;rw[ss];ring⟩
  obtain ⟨z,zz⟩:=vJ
  have uj:u∣27*J n j:=by
    rcases ev with rfl|rfl
    · exact ⟨27*z,by rw[hu,zz];ring⟩
    · exact ⟨9*z,by rw[hu,zz];ring⟩
  obtain ⟨l,ol⟩:=ou
  have cu₂:IsCoprime u (2:ℤ):=⟨1,-l,by rw[ol];ring⟩
  have cu512:IsCoprime u (512:ℤ):=by simpa using (cu₂.pow_right:IsCoprime u ((2:ℤ)^9))
  have cuH:IsCoprime u H:=by rw[hH];exact cu₂.pow_right
  have cc:IsCoprime u (512*H*B m):=(cu512.mul_right cuH).mul_right (cb.of_isCoprime_of_dvd_left du)
  obtain ⟨w,hw⟩:=cc.mul_dvd uj bh
  refine ⟨w,?_⟩
  calc
    108*J n j=4*(27*J n j):=by ring
    _=_:=by rw[hw,fa,hn];ring
theorem original {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:128∣j-1) (h:(2:ℕ)^(a+7)∣(j-1)^4) : Good n 3 j:=by
  by_contra bad
  obtain ⟨m,hm⟩:=cubic_bad_four bad hj (by omega)
  have hm':(n:ℤ)=4*m:=by exact_mod_cast hm
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  obtain ⟨e,v,e13,ov,od,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw [hn];ring⟩:u∣n) ou bad
  obtain ⟨r1,r2⟩:=original_rows hj hh bad
  have Hs:(128:ℤ)∣(j:ℤ)-1:=by
    have t:(128:ℤ)∣((j-1:ℕ):ℤ):=by exact_mod_cast s
    simpa [Nat.cast_sub (show 1≤j by omega)] using t
  have hh':(2:ℤ)^a*128∣((j:ℤ)-1)^4:=by
    have hh0:((2:ℤ)^(a+7))∣((j-1:ℕ):ℤ)^4:=by exact_mod_cast h
    simpa [pow_add,Nat.cast_sub (show 1≤j by omega)] using hh0
  have hD:=high_at_one hn' (show 2∣(n:ℤ) from ⟨2*m,by rw[hm'];ring⟩) Hs
    (by simpa [mul_comm] using hh')
  have hlim:=combine a rfl hn' hm' (by exact_mod_cast ou) (e:=(e:ℤ)) (v:=(v:ℤ))
    (by rcases e13 with h|h <;>simp[h]) (by exact_mod_cast ov) (by exact_mod_cast dj) (arith r1 r2) hD
  obtain ⟨jp,jb⟩:=bounds (n:=(n:ℤ)) (j:=(j:ℤ)) (by omega) (by exact_mod_cast hh)
  have np:0<(n:ℤ):=by omega
  have nap:0<(n:ℤ)*A n:=by
    have e1:0<(n:ℤ)-1:=by omega
    have e2:0<(n:ℤ)-2:=by omega
    unfold A;positivity
  have low:=Int.le_of_dvd (show 0<108*J n j by positivity) hlim
  nlinarith only [jb,low,nap]

#print axioms membership
#print axioms bounds
#print axioms high_at_one
#print axioms original
end Windmill.CubicFourthContact
