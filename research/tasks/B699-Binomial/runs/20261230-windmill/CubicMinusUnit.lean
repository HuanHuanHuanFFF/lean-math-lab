import CubicUnitSuffix
set_option autoImplicit false
namespace Windmill.CubicMinusUnit
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd Windmill.CubicUnitSuffix

theorem reflect_word (n j:ℤ) : F n (n-j)= val n j .g120:=by
  unfold F val L;simp only [Bool.false_eq_true,if_false,if_true];ring

theorem size {n j:ℤ} (hn:100<n) (jj:3<j) (hh:2*j≤n) :
    0<F n (n-j) ∧ 108*F n (n-j)<12*(n*A n):=by
  have h1:0<n-1:=by omega
  have h2:0<n-2:=by omega
  have hj:0<j:=by omega
  have np:0<n:=by omega
  have t:0<n-j:=by omega
  have t':0<n-j-1:=by omega
  have g:0<n+j-2:=by omega
  have form:F n (n-j)=(n-j)^2*(n-j-1)^2*j*(n+j-2):=by unfold F;ring
  have l:n*(n-j-1)≤(n-1)*(n-j):=by nlinarith only [hj]
  have v:n*(n+j-2)≤(n-1)*(n+j):=by nlinarith only [t.le]
  have b:(n*(n-j-1))^2*(n*(n+j-2))≤((n-1)*(n-j))^2*((n-1)*(n+j)):=
    mul_le_mul (by rw[pow_two,pow_two];exact mul_le_mul l l (by positivity) (by positivity)) v (by positivity) (by positivity)
  have c:=mul_le_mul_of_nonneg_left b (show 0≤j*(n-j)^2 by positivity)
  have uv:n^3*F n (n-j)≤(n-1)^3*j*(n+j)*(n-j)^4:=by rw [form];nlinarith only [c]
  have vn:(n+j)*(n-j)≤n^2:=by nlinarith only [sq_nonneg j]
  have f:j*(n+j)*(n-j)^4≤n^2*(j*(n-j)^3):=by
    nlinarith only [mul_le_mul_of_nonneg_left vn (show 0≤j*(n-j)^3 by positivity)]
  have bd:256*j*(n-j)^3≤27*n^4:=by
    nlinarith only [mul_nonneg (sq_nonneg (4*j-n)) (add_nonneg (sq_nonneg (4*j-5*n)) (mul_nonneg (by decide:0≤(2:ℤ)) (sq_nonneg n)))]
  have all : 256*F n (n-j) ≤ 27*(n-1)^3*n^3:=by
    apply le_of_mul_le_mul_left (a:=n^3) _ (by positivity)
    nlinarith only [uv,mul_le_mul_of_nonneg_left f (show 0≤(n-1)^3 by positivity),
      mul_le_mul_of_nonneg_left bd (show 0≤(n-1)^3*n^2 by positivity)]
  have w:108*27*n^2<12*256*(n-2)^2:=by
    nlinarith only [mul_pos (show 0<n-100 by omega) (show 0<13*n+276 by omega),hn]
  refine ⟨by rw[form];positivity,?_⟩
  unfold A
  nlinarith only [all,mul_lt_mul_of_pos_right w (show 0<n*(n-1)^3 by positivity)]

def U (n j y:ℤ):ℤ:=4*(y+3*j)*(y-6*j+3*n)^2-7*n*(n-2)^2
theorem mod_shift (n j y N J Y:ℤ) : U (n+27*N) (j+9*J) (y+9*Y)≡U n j y [ZMOD 27]:=by
  apply Int.modEq_iff_dvd.mpr;unfold U;ring_nf;omega
private theorem tab27 : ∀ b j y:Fin 9,
    ((b.val:ℤ)*y.val ≡ j.val*((j.val:ℤ)-1) [ZMOD 9]) →
    U (1+3*(b.val:ℤ)) j.val y.val ≡ 0 [ZMOD 27] → False :=by decide +kernel

theorem obstruction {n j y:ℤ} (nm:n≡1 [ZMOD 3]) (rel:(n-1)*y=3*j*(j-1))
    (poly:U n j y=0) : False:=by
  obtain ⟨q,hq⟩:=Int.modEq_iff_dvd.mp nm
  let b:=-q
  have nb:n=1+3*b:=by dsimp [b];omega
  have byj:b*y=j*(j-1):=by rw[nb] at rel;nlinarith only [rel]
  let red (x:ℤ):Fin 9:=⟨(x%9).toNat,by omega⟩
  have R (x:ℤ):(↑(red x).val:ℤ)=x%9:=by dsimp [red];omega
  have r (x:ℤ):x≡((red x).val:ℤ) [ZMOD 9]:=by rw[R];exact (Int.mod_modEq _ _).symm
  apply tab27 (red b) (red j) (red y)
  · have l:=(r b).mul (r y)
    have m:=(r j).mul ((r j).sub (Int.ModEq.refl 1))
    rw[byj] at l
    exact l.symm.trans m
  · obtain ⟨B,hB⟩:=Int.modEq_iff_dvd.mp (r b)
    obtain ⟨J,hJ⟩:=Int.modEq_iff_dvd.mp (r j)
    obtain ⟨Y,hY⟩:=Int.modEq_iff_dvd.mp (r y)
    have N:n=(1+3*((red b).val:ℤ))+27*(-B):=by omega
    have Nj:j=((red j).val:ℤ)+9*(-J):=by omega
    have Ny:y=((red y).val:ℤ)+9*(-Y):=by omega
    have z:=mod_shift (1+3*((red b).val:ℤ)) (red j).val (red y).val (-B) (-J) (-Y)
    rw[←N,←Nj,←Ny,poly] at z
    exact z.symm

theorem convert_level {n j:ℤ} (hn:1<n) (one:n-1∣3*j*(j-1))
    (nm:n≡1 [ZMOD 3]) (level:108*F n (n-j)=7*n*A n): False:=by
  obtain ⟨y,hy⟩:=one
  apply obstruction nm (by linear_combination -hy : (n-1)*y=3*j*(j-1))
  let a:=y+3*j
  let b:=y-6*j+3*n
  have ha:(n-1)*a=3*j*(j+n-2):=by unfold a;linear_combination -hy
  have hb:(n-1)*b=3*(j-n)*(j-n+1):=by unfold b;linear_combination -hy
  apply mul_left_cancel₀ (show (n-1)^3≠0 by exact pow_ne_zero _ (by omega))
  change (n-1)^3*(4*a*b^2-7*n*(n-2)^2)=(n-1)^3*0
  calc
    _=4*((n-1)*a)*((n-1)*b)^2-7*n*A n:=by unfold A;ring
    _=_:=by rw[ha,hb,←level];unfold F;ring

set_option maxRecDepth 12000 in
private theorem short_suffix : ∀ m:Fin 2,∀ a:Fin 9,∀ j:Fin ((2*m.val+1)*2^a.val/2+1),
  3<j.val → ((2*m.val+1)*2^a.val-1)∣3*j.val*(j.val-1) →
  ((2*m.val+1)*2^a.val-2)∣12*j.val*(j.val-1)*(j.val-2) → False:=by decide +kernel
private theorem small_levels : ∀ d:Fin 5,∀ z:Fin 32,∀ K:Fin 12,∀ u:Fin 4,
    0<K.val → (u.val=1 ∨ u.val=3 ∧ K.val=9) →
    ((u.val:ℤ)*K.val ≡ -81*2^d.val*(z.val:ℤ)^2 [ZMOD 32]) →
    u.val=1 ∧ K.val=7 ∧ d.val=0 := by decide +kernel

theorem odd3_level {n j u v H m K:ℤ} (a:ℕ) (HH:H=2^a) (hn:n=H*u) (hm:n=4*m)
    (vodd:Odd v) (vu:v∣u) (vj:v∣j) (u3:3∣u) (Hf:H∣F n j)
    (r:A n∣432*F n j) (level:108*F n j=n*A n*K) (nP:0<n):
    ∃ w:ℤ, u*K=27*v^3*w :=by
  obtain ⟨fa,cb⟩:=b_facts hm
  have un:u∣n:=⟨H,by rw[hn];ring⟩
  have c3:IsCoprime (3:ℤ) (B m):=cb.of_isCoprime_of_dvd_left (u3.trans un)
  have c2:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw [hm];ring⟩
  have c432:IsCoprime (B m) 432:=(c2.mul_left c3).symm.pow_right.of_isCoprime_of_dvd_right (by decide : (432:ℤ) ∣ (2*3)^4)
  have bF:B m∣F n j:=c432.dvd_of_dvd_mul_left ((dvd_trans (⟨4,by rw[fa];ring⟩:B m∣A n)) r)
  have cH:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨u,hn⟩
  have HB:H*B m∣F n j:=cH.mul_dvd Hf bF
  have vc:v^3∣F n j:=by
    obtain ⟨x,hx⟩:=vj;obtain ⟨y,hy⟩:=vu.trans un
    refine ⟨x^2*(j-1)^2*(y-x)*(2*n-2-j),?_⟩
    unfold F;rw[hx,hy];ring
  obtain ⟨b,hb⟩:=vodd
  have v2:IsCoprime v (2:ℤ):=⟨1,-b,by rw[hb];ring⟩
  have vH:IsCoprime v H:=by rw[HH];exact v2.pow_right
  have vB:IsCoprime v (B m):=cb.of_isCoprime_of_dvd_left (vu.trans un)
  obtain ⟨w,hw⟩:=((vH.mul_right vB).pow_left).mul_dvd vc HB
  have bp:0<B m:=by
    have nl:0<4*m-1:=by omega
    have ml:0<2*m-1:=by omega
    unfold B;positivity
  have hp:0<H:=by rw[HH];positivity
  refine ⟨w,?_⟩
  apply mul_left_cancel₀ (show 4*H*B m≠0 by positivity)
  rw[fa,hw,hn] at level
  linear_combination -level

theorem original {n j a u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (endpt:(2:ℕ)^a∣(j+1)^2) : Good n 3 j := by
  by_contra bad
  have n100:=cubic_bad_large bad hj (by omega)
  obtain ⟨m,hm⟩:=cubic_bad_four bad hj (by omega)
  have hm':(n:ℤ)=4*m:=by exact_mod_cast hm
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have np:0<(n:ℤ):=by omega
  let x:=n-j
  have xp:3<x:=by dsimp[x];omega
  have X:(x:ℤ)=(n:ℤ)-j:=by dsimp [x];exact Nat.cast_sub (by omega)
  obtain ⟨ep,small⟩:=size (n:=(n:ℤ)) (j:=(j:ℤ)) (by omega) (by omega) (by exact_mod_cast hh)
  rw[←X] at ep small
  obtain ⟨e,v,e13,ue,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw [hn];ring⟩:u∣n) ou bad
  have vu:v∣u:=⟨e,by rw[ue];ring⟩
  have dx:v∣x:=Nat.dvd_sub ((vu.trans (⟨2^a,by rw[hn];ring⟩:u∣n))) dj
  obtain ⟨r1,r2⟩:=original_rows hj hh bad
  have r:A n∣432*F n x:=by rw[X,reflect_word];exact row_divides r1 r2 .g120
  have x1:1≤x:=by omega
  have ez:(2:ℤ)^a∣((j:ℤ)+1)^2:=by exact_mod_cast endpt
  have trans:((x:ℤ)-1)≡-((j:ℤ)+1) [ZMOD (2:ℤ)^a]:=by
    apply Int.modEq_iff_dvd.mpr;refine ⟨-(u:ℤ),?_⟩;rw[X];linear_combination -hn'
  have endz:(2:ℤ)^a∣((x:ℤ)-1)^2:=by
    apply Int.modEq_zero_iff_dvd.mp
    have h := trans.pow 2
    rw [neg_sq] at h
    exact h.trans ez.modEq_zero_int
  let T:=(x:ℤ)^2*((n:ℤ)-x)*(2*n-2-x)
  have F_eq:F n x=((x:ℤ)-1)^2*T:=by unfold F T;ring
  have hd:(2:ℤ)^a∣F n x:=by rw[F_eq];exact dvd_mul_of_dvd_left endz _
  obtain ⟨w,hw⟩:=lattice a rfl hn' hm' (by exact_mod_cast ou) (e:=(e:ℤ)) (v:=(v:ℤ))
    (by rcases e13 with h|h <;>simp[h]) (by exact_mod_cast ue) (by exact_mod_cast dx)
    (Int.modEq_zero_iff_dvd.mpr r) hd
  let K:=(v:ℤ)^2*w
  have hK:108*F n x=(n:ℤ)*A n*K:=by rw[hw];unfold K;ring
  have tpo:0<(n:ℤ)*A n:=by
    have h1:0<(n:ℤ)-1:=by omega
    have h2:0<(n:ℤ)-2:=by omega
    unfold A;positivity
  have pos:0<K:=pos_of_mul_pos_right (by rw[←hK];positivity) tpo.le
  have sml:K<12:=by
    apply lt_of_mul_lt_mul_left (a:=(n:ℤ)*A n) _ tpo.le
    rw[←hK];linarith only [small]
  have vp:0<(v:ℤ):=by obtain ⟨l,ol⟩:=ov;exact_mod_cast (show 0<v by omega)
  have v13:v=1 ∨ v=3:=by
    have wp:0<w:=pos_of_mul_pos_right pos (sq_nonneg _)
    have vb:(v:ℤ)^2≤11:=by dsimp [K] at sml;nlinarith [mul_nonneg (sq_nonneg (v:ℤ)) (show 0≤w-1 by omega)]
    have vs:(v:ℤ)<4:=by by_contra! s;nlinarith [mul_nonneg (show 0≤(v:ℤ)-4 by omega) (show 0≤(v:ℤ)+4 by omega)]
    obtain ⟨l,ol⟩:=ov;omega
  have possibilities:u=1 ∨ u=3 ∧ K=9:=by
    have lu:u=1 ∨ u=3 ∨ u=9:=by rcases e13 with h|h <;> rcases v13 with z|z <;> simp_all
    rcases lu with u1|u3|u9
    · exact Or.inl u1
    · obtain ⟨b,h⟩:=odd3_level a rfl hn' hm' (v:=(v:ℤ)) (by exact_mod_cast ov) (by exact_mod_cast vu) (by exact_mod_cast dx) (by rw[u3];decide) hd r hK np
      rw[u3] at h;push_cast at h
      refine Or.inr ⟨u3,?_⟩
      have kd:(9:ℤ)∣K:=⟨(v:ℤ)^3*b,by linarith only[h]⟩
      omega
    · have v3:v=3:=by rcases e13 with h|h <;> rcases v13 with z|z <;> simp_all
      obtain ⟨b,h⟩:=odd3_level a rfl hn' hm' (v:=(v:ℤ)) (by exact_mod_cast ov) (by exact_mod_cast vu) (by exact_mod_cast dx) (by rw[u9];decide) hd r hK np
      rw[u9,v3] at h;norm_num at h;omega
  have big:9≤a:=by
    by_contra! low
    have d1:n-1∣3*j*(j-1):=by
      exact_mod_cast (show ((n-1:ℕ):ℤ)∣((3*j*(j-1):ℕ):ℤ) by push_cast [Nat.cast_sub (show 1≤n by omega),Nat.cast_sub (show 1≤j by omega)];exact r1)
    have d2:n-2∣12*j*(j-1)*(j-2):=by
      exact_mod_cast (show ((n-2:ℕ):ℤ)∣((12*j*(j-1)*(j-2):ℕ):ℤ) by push_cast [Nat.cast_sub (show 2≤n by omega),Nat.cast_sub (show 1≤j by omega),Nat.cast_sub (show 2≤j by omega)];exact r2)
    rcases possibilities with o|⟨o,_⟩
    · apply short_suffix ⟨0,by decide⟩ ⟨a,low⟩ ⟨j,?_⟩ hj
      · simpa [hn,o] using d1
      · simpa [hn,o] using d2
      · dsimp;simp[hn,o] at hh;omega
    · apply short_suffix ⟨1,by decide⟩ ⟨a,low⟩ ⟨j,?_⟩ hj
      · simpa [hn,o,Nat.mul_comm] using d1
      · simpa [hn,o,Nat.mul_comm] using d2
      · dsimp;simp[hn,o,Nat.mul_comm] at hh;omega
  obtain ⟨k,z,oz,hz⟩:=Nat.exists_eq_two_pow_mul_odd (by omega:x-1≠0)
  have cz:Nat.Coprime 2 z:=Nat.prime_two.coprime_iff_not_dvd.mpr (by obtain ⟨l,h⟩:=oz;omega)
  have cp:Nat.Coprime (2^a) (z^2):=(cz.pow_left _).pow_right _
  have exNat:(2:ℕ)^a∣(x-1)^2:=by exact_mod_cast (show (2:ℤ)^a∣((x-1:ℕ):ℤ)^2 by simpa[Nat.cast_sub x1] using endz)
  rw [hz,mul_pow,←pow_mul,Nat.mul_comm k 2] at exNat
  have ak:a≤2*k:=(Nat.pow_dvd_pow_iff_le_right (by decide:1<2)).mp (cp.dvd_of_dvd_mul_right exNat)
  have k5:5≤k:=by omega
  have J:((x:ℤ)-1)=2^k*(z:ℤ):=by
    have h:((x-1:ℕ):ℤ)=2^k*(z:ℤ):=by exact_mod_cast hz
    simpa [Nat.cast_sub x1] using h
  let d:=2*k-a
  let W:=(2:ℤ)^d*(z:ℤ)^2
  have Wj:((x:ℤ)-1)^2=(2:ℤ)^a*W:=by
    rw[J,mul_pow,←pow_mul];unfold W;rw[←mul_assoc,←pow_add];congr 2;dsimp[d];omega
  obtain ⟨fa,cb⟩:=b_facts hm'
  have eq':27*T*W=(u:ℤ)*B m*K:=by
    apply mul_left_cancel₀ (show 4*(2:ℤ)^a≠0 by positivity)
    rw[F_eq,Wj,fa] at hK;rw[hn'] at hK
    linear_combination hK
  have n64:(64:ℤ)∣n:=by rw[hn'];exact dvd_mul_of_dvd_left (by exact_mod_cast(pow_dvd_pow 2 (show 6≤a by omega))) _
  have j32:(32:ℤ)∣(x:ℤ)-1:=by rw[J];exact dvd_mul_of_dvd_left (by exact_mod_cast(pow_dvd_pow 2 k5)) _
  have N:(n:ℤ)≡0 [ZMOD 32]:=((by decide:(32:ℤ)∣64).trans n64).modEq_zero_int
  have JJ:(x:ℤ)≡1 [ZMOD 32]:=Int.modEq_iff_dvd.mpr (by obtain ⟨l,hl⟩:=j32;exact ⟨-l,by linarith⟩)
  have tm:T≡3 [ZMOD 32]:=by
    unfold T
    exact (((JJ.pow 2).mul (N.sub JJ)).mul (((N.mul_left 2).sub (Int.ModEq.refl 2)).sub JJ)).trans (by decide)
  have bm:B (m:ℤ)≡-1 [ZMOD 32]:=by
    obtain ⟨l,hl⟩:=n64
    have mm:(m:ℤ)=16*l:=by omega
    apply Int.modEq_iff_dvd.mpr;unfold B;rw[mm];ring_nf;omega
  have res:(u:ℤ)*K≡-81*2^d*(z:ℤ)^2 [ZMOD 32]:=by
    have right:((u:ℤ)*B m*K)≡-(u*K) [ZMOD 32]:=by simpa [mul_assoc] using ((bm.mul_left (u:ℤ)).mul_right K)
    have left:=(tm.mul_left 27).mul_right W
    rw[eq'] at left
    simpa [W,mul_assoc] using (right.symm.trans left).neg
  have d5:d<5:=by
    by_contra! h
    have dv:(32:ℤ)∣2^d:=by exact_mod_cast(pow_dvd_pow 2 h)
    have z:=dvd_mul_of_dvd_left (dvd_mul_of_dvd_right dv (-81:ℤ)) ((z:ℤ)^2)
    have dvK : (32:ℤ)∣(u:ℤ)*K:=Int.modEq_zero_iff_dvd.mp (res.trans z.modEq_zero_int)
    rcases possibilities with aa|⟨aa,bb⟩
    · rw[aa] at dvK;norm_num at dvK;omega
    · rw[aa,bb] at dvK;norm_num at dvK
  let zz:Fin 32:=⟨((z:ℤ)%32).toNat,by omega⟩
  let kk:Fin 12:=⟨K.toNat,by omega⟩
  let uu:Fin 4:=⟨u,by omega⟩
  have ez':(z:ℤ)≡(zz.val:ℤ) [ZMOD 32]:=by
    rw[show (zz.val:ℤ)=(z:ℤ)%32 by dsimp [zz];omega];exact (Int.mod_modEq _ _).symm
  have ek:(kk.val:ℤ)=K:=by dsimp [kk];omega
  have pp:(uu.val=1 ∨ uu.val=3 ∧ kk.val=9):=by dsimp [uu,kk];omega
  obtain ⟨gu,gk,gd⟩:=small_levels ⟨d,d5⟩ zz kk uu (by dsimp[kk];omega) pp (by rw[ek];exact res.trans ((ez'.pow 2).mul_left _))
  have uone:u=1:=gu
  have K7:K=7:=by omega
  have aeven:a=2*k:=by dsimp[d] at gd;omega
  have nm:(n:ℤ)≡1 [ZMOD 3]:=by rw[hn',uone,aeven,pow_mul];simpa using ((by decide:(2:ℤ)^2≡1 [ZMOD 3]).pow k)
  apply convert_level (by omega) r1 nm
  rw[←X,hK,K7];ring

#print axioms size
#print axioms obstruction
#print axioms convert_level
#print axioms original
end Windmill.CubicMinusUnit
