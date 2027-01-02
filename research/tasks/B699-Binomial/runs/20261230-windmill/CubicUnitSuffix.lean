import CubicExactBinaryEnd
set_option autoImplicit false
namespace Windmill.CubicUnitSuffix
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd

/-- The connector through the nonzero binary suffix point. -/
def F (n j:ℤ):ℤ:=j^2*(j-1)^2*(n-j)*(2*n-2-j)
theorem connector (n j:ℤ): F n j=val n j .g201:=by
  unfold F val L;simp only [Bool.false_eq_true,if_false,if_true];ring

theorem size {n j:ℤ} (hn:100<n) (hj:3<j) (hh:2*j≤n):
    0<F n j ∧ 108*F n j<6*(n*A n):=by
  let f:=j*(n-j)
  let g:=j*(2*n-2-j)
  let h:=(j-1)^2
  have fp:0<f:=mul_pos (by omega) (by omega)
  have gp:0<g:=mul_pos (by omega) (by omega)
  have hp:0<h:=by
    dsimp [h];exact sq_pos_of_pos (by omega)
  have le1:4*f≤n^2:=by dsimp [f];nlinarith only [sq_nonneg (n-2*j)]
  have le2:4*g≤3*n^2:=by
    dsimp [g]
    nlinarith only [mul_nonneg (show 0≤n-2*j by omega) (show 0≤3*n-2*j by omega),hj]
  have le3:4*h≤(n-2)^2:=by
    dsimp [h]
    nlinarith only [mul_nonneg (show 0≤n-2*j by omega) (show 0≤n+2*j-4 by omega)]
  have h0:F n j=f*g*h:=by dsimp[f,g,h,F];ring
  have b:(4*f)*(4*g)*(4*h)≤(n^2)*(3*n^2)*(n-2)^2:=
    mul_le_mul (mul_le_mul le1 le2 (by positivity) (by positivity)) le3 (by positivity) (by positivity)
  have ub:64*F n j≤3*n^4*(n-2)^2:=by rw [h0];nlinarith only [b]
  have C:324*n^3<384*(n-1)^3:=by
    let r:=n-100
    have rp:0<r:=by dsimp [r];omega
    have dd:n=r+100:=by dsimp [r];ring
    rw [dd];nlinarith only [sq_nonneg r,mul_nonneg (sq_nonneg r) rp.le,rp]
  have q:0<(n-2)^2:=sq_pos_of_pos (by omega)
  have mulC:=mul_lt_mul_of_pos_right C (mul_pos (by omega : 0<n) q)
  refine ⟨by rw [h0];positivity,?_⟩
  unfold A;nlinarith only [ub,mulC]

theorem lattice {n j u H e v m:ℤ} (a:ℕ) (HH:H=2^a) (hn:n=H*u) (hm:n=4*m)
    (ou:Odd u) (ev:e=1 ∨ e=3) (ue:u=e*v) (dj:v∣j)
    (r:432*F n j≡0 [ZMOD A n]) (hd:H∣F n j) :
    n*A n*v^2∣108*F n j := by
  obtain ⟨fa,cb⟩:=b_facts hm
  have du:u∣n:=⟨H,by rw[hn];ring⟩
  have dv:v∣u:=⟨e,by rw[ue];ring⟩
  have cb2:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw[hm];ring⟩
  have cb16:IsCoprime (B m) 16:=by simpa using (cb2.symm.pow_right:IsCoprime (B m) ((2:ℤ)^4))
  have b27:B m∣27*F n j:=by
    apply cb16.dvd_of_dvd_mul_left
    have z:=(dvd_trans (⟨4,by rw[fa];ring⟩ : B m∣A n) (Int.modEq_zero_iff_dvd.mp r))
    simpa only [show (16:ℤ)*(27*F n j)=432*F n j by ring] using z
  have cH:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨u,hn⟩
  have hb:H*B m∣27*F n j:=cH.mul_dvd (dvd_mul_of_dvd_right hd 27) b27
  have vg:v^3∣F n j:=by
    have dn:=dv.trans du
    obtain ⟨x,hx⟩:=dj
    obtain ⟨y,hy⟩:=dn
    refine ⟨x^2*(j-1)^2*(y-x)*(2*n-2-j),?_⟩
    unfold F;rw [hx,hy];ring
  have uv:u*v^2∣27*F n j:=by
    obtain ⟨w,hw⟩:=vg
    rcases ev with rfl|rfl
    · exact ⟨27*w,by rw[ue,hw];ring⟩
    · exact ⟨9*w,by rw[ue,hw];ring⟩
  obtain ⟨l,ol⟩:=ou
  have c2:IsCoprime u (2:ℤ):=⟨1,-l,by rw[ol];ring⟩
  have cuH:IsCoprime u H:=by rw[HH];exact c2.pow_right
  have cu:IsCoprime u (H*B m):=cuH.mul_right (cb.of_isCoprime_of_dvd_left du)
  obtain ⟨w,hw⟩:=(cu.mul_left (cu.of_isCoprime_of_dvd_left dv).pow_left).mul_dvd uv hb
  refine ⟨w,?_⟩
  calc
    _=4*(27*F n j):=by ring
    _=_:=by rw[hw,fa];rw[hn];ring

private theorem table : ∀ d:Fin 4,∀ z:Fin 16,∀ k:Fin 6,
    0<k.val → ((k.val:ℤ)≡-81*2^d.val*(z.val:ℤ)^2 [ZMOD 16]) → False:=by decide +kernel

theorem nonlevel {K z:ℤ} {d:ℕ} (lo:0<K) (hi:K≤5)
    (res:K≡-81*2^d*z^2 [ZMOD 16]):False:=by
  by_cases ds:d<4
  · let zz:Fin 16:=⟨(z%16).toNat,by omega⟩
    let kk:Fin 6:=⟨K.toNat,by omega⟩
    have ez:z≡(zz.val:ℤ) [ZMOD 16]:=by
      rw[show (zz.val:ℤ)=z%16 by dsimp [zz];omega];exact (Int.mod_modEq _ _).symm
    have ek:(kk.val:ℤ)=K:=by dsimp [kk];omega
    exact table ⟨d,ds⟩ zz kk (by dsimp[kk];omega) (by rw[ek];exact res.trans ((ez.pow _).mul_left _))
  · have div:(16:ℤ)∣2^d:=by exact_mod_cast(pow_dvd_pow 2 (show 4≤d by omega))
    have z:=dvd_mul_of_dvd_left (dvd_mul_of_dvd_right div (-81:ℤ)) (z^2)
    have :=Int.modEq_zero_iff_dvd.mp (res.trans z.modEq_zero_int)
    omega

theorem original {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j)
    (hh:2*j≤n) (endpt:(2:ℕ)^a ∣ (j-1)^2) : Good n 3 j := by
  by_contra bad
  have n100:=cubic_bad_large bad hj (by omega)
  obtain ⟨m,hm⟩:=cubic_bad_four bad hj (by omega)
  have hm':(n:ℤ)=4*m:=by exact_mod_cast hm
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have np:0<(n:ℤ):=by omega
  obtain ⟨ep,small⟩:=size (n:=(n:ℤ)) (j:=(j:ℤ)) (by omega) (by omega) (by exact_mod_cast hh)
  obtain ⟨e,v,e13,ue,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw [hn];ring⟩:u∣n) ou bad
  obtain ⟨r1,r2⟩:=original_rows hj hh bad
  have r:A n∣432*F n j:=by rw[connector];exact row_divides r1 r2 .g201
  have hjs:1≤j:=by omega
  have endz:(2:ℤ)^a ∣ ((j:ℤ)-1)^2:=by
    have h:(2:ℤ)^a∣((j-1:ℕ):ℤ)^2:=by exact_mod_cast endpt
    simpa [Nat.cast_sub hjs] using h
  let T:=(j:ℤ)^2*((n:ℤ)-j)*(2*n-2-j)
  have F_eq:F n j=((j:ℤ)-1)^2*T:=by unfold F T;ring
  have hd:(2:ℤ)^a∣F n j:=by rw[F_eq];exact dvd_mul_of_dvd_left endz _
  obtain ⟨w,hw⟩:=lattice a rfl hn' hm' (by exact_mod_cast ou) (e:=(e:ℤ)) (v:=(v:ℤ))
    (by rcases e13 with h|h <;>simp[h]) (by exact_mod_cast ue) (by exact_mod_cast dj)
    (Int.modEq_zero_iff_dvd.mpr r) hd
  let K:=(v:ℤ)^2*w
  have hK:108*F n j=(n:ℤ)*A n*K:=by rw[hw];unfold K;ring
  have tpo:0<(n:ℤ)*A n:=by
    have h1:0<(n:ℤ)-1:=by omega
    have h2:0<(n:ℤ)-2:=by omega
    unfold A;positivity
  have pos:0<K:=pos_of_mul_pos_right (by rw[←hK];positivity) tpo.le
  have sml:K<6:=by
    apply lt_of_mul_lt_mul_left (a:=(n:ℤ)*A n) _ tpo.le
    rw[←hK];linarith only [small]
  have vp:0<(v:ℤ):=by obtain ⟨l,ol⟩:=ov;exact_mod_cast (show 0<v by omega)
  have vn1:v=1:=by
    have wp:0<w:=pos_of_mul_pos_right pos (sq_nonneg _)
    have vb:(v:ℤ)^2≤5:=by dsimp [K] at sml;nlinarith [mul_nonneg (sq_nonneg (v:ℤ)) (show 0≤w-1 by omega)]
    have vs:(v:ℤ)<3:=by by_contra! s;nlinarith [mul_nonneg (show 0≤(v:ℤ)-3 by omega) (show 0≤(v:ℤ)+3 by omega)]
    obtain ⟨l,ol⟩:=ov;omega
  have u13:u=1 ∨ u=3:=by rw[ue,vn1,mul_one];exact e13
  obtain ⟨fa,cb⟩:=b_facts hm'
  rcases u13 with u1|u3
  · have pn:n=2^a:=by simpa [u1] using hn
    have pn':(n:ℤ)=(2:ℤ)^a:=by exact_mod_cast pn
    have a7:7≤a:=by by_contra! sm;interval_cases a <;> norm_num at pn <;> omega
    obtain ⟨k,z,oz,hz⟩:=Nat.exists_eq_two_pow_mul_odd (by omega:j-1≠0)
    have cz:Nat.Coprime 2 z:=Nat.prime_two.coprime_iff_not_dvd.mpr (by obtain ⟨l,h⟩:=oz;omega)
    have cp:Nat.Coprime (2^a) (z^2):=(cz.pow_left _).pow_right _
    rw [hz,mul_pow,←pow_mul,Nat.mul_comm k 2] at endpt
    have ak:a≤2*k:=(Nat.pow_dvd_pow_iff_le_right (by decide:1<2)).mp (cp.dvd_of_dvd_mul_right endpt)
    have k4:4≤k:=by omega
    have J:((j:ℤ)-1)=2^k*(z:ℤ):=by
      have h:((j-1:ℕ):ℤ)=2^k*(z:ℤ):=by exact_mod_cast hz
      simpa [Nat.cast_sub hjs] using h
    let d:=2*k-a
    let W:=(2:ℤ)^d*(z:ℤ)^2
    have Wj:((j:ℤ)-1)^2=(n:ℤ)*W:=by
      rw[J,pn',mul_pow,←pow_mul];unfold W;rw[←mul_assoc,←pow_add];congr 2;dsimp[d];omega
    have eq':27*T*W=B m*K:=by
      apply mul_left_cancel₀ (show 4*(n:ℤ)≠0 by positivity)
      rw[F_eq,Wj,fa] at hK
      linear_combination hK
    have n32:(32:ℤ)∣n:=by rw[pn'];exact_mod_cast(pow_dvd_pow 2 (show 5≤a by omega))
    have j16:(16:ℤ)∣(j:ℤ)-1:=by rw[J];exact dvd_mul_of_dvd_left (by exact_mod_cast(pow_dvd_pow 2 k4)) _
    have N:(n:ℤ)≡0 [ZMOD 16]:=((by decide:(16:ℤ)∣32).trans n32).modEq_zero_int
    have JJ:(j:ℤ)≡1 [ZMOD 16]:=Int.modEq_iff_dvd.mpr (by obtain ⟨l,hl⟩:=j16;exact ⟨-l,by linarith⟩)
    have tm:T≡3 [ZMOD 16]:=by
      unfold T
      exact (((JJ.pow 2).mul (N.sub JJ)).mul (((N.mul_left 2).sub (Int.ModEq.refl 2)).sub JJ)).trans (by decide)
    have bm:B (m:ℤ)≡-1 [ZMOD 16]:=by
      obtain ⟨l,hl⟩:=n32
      have mm:(m:ℤ)=8*l:=by omega
      apply Int.modEq_iff_dvd.mpr;unfold B;rw[mm];ring_nf;omega
    have left:=((tm.mul_left 27).mul_right W)
    have right:=bm.mul_right K
    rw [eq'] at left
    have zz:K≡-81*2^d*(z:ℤ)^2 [ZMOD 16]:=by
      have zz:=(right.symm.trans left).neg
      simpa [W,mul_assoc] using zz
    exact nonlevel pos (by omega) zz
  · have n3:(n:ℤ)=(2:ℤ)^a*3:=by simpa [u3] using hn'
    have c3:IsCoprime (3:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2^a,by rw[n3];ring⟩
    have c2:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw[hm'];ring⟩
    have c432:IsCoprime (B m) 432:=(c2.mul_left c3).symm.pow_right.of_isCoprime_of_dvd_right (by decide : (432:ℤ) ∣ (2*3)^4)
    have bF:B m∣F n j:=c432.dvd_of_dvd_mul_left ((dvd_trans (⟨4,by rw[fa];ring⟩:B m∣A n)) r)
    have hb:IsCoprime ((2:ℤ)^a) (B m):=c2.pow_left
    have low:=Int.le_of_dvd ep (hb.mul_dvd hd bF)
    have eq:(n:ℤ)*A n=12*((2:ℤ)^a*B m):=by rw [fa,n3];ring
    rw [eq] at small
    linarith only [small,low,ep]

#print axioms connector
#print axioms size
#print axioms lattice
#print axioms nonlevel
#print axioms original
end Windmill.CubicUnitSuffix
