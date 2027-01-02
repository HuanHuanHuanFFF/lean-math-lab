import CubicOppositeSextic
import CubicDyadicShelves
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Tactic.IntervalCases

set_option autoImplicit false
namespace Windmill.CubicExactBinaryEnd
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicOppositeSextic

theorem odd_column {n j u:ℕ} (hn:0<n) (hj:3<j) (du:u∣n) (odd:Odd u) (bad:¬Good n 3 j) :
    ∃ e v:ℕ, (e=1 ∨ e=3) ∧ u=e*v ∧ Odd v ∧ v∣j := by
  have H:u∣n.choose 3*3:=du.trans (Windmill.CubicDyadicShelves.multiply_column hn (by decide))
  have finish (v:ℕ) (vu:v∣u) (vc:v∣n.choose 3) : Odd v ∧ v∣j := by
    have ov:Odd v:=by
      obtain ⟨a,ha⟩:=odd
      exact Nat.not_even_iff_odd.mp (by
        intro ev
        obtain ⟨w,hw⟩:=vu
        obtain ⟨b,hb⟩:=ev
        rw [hw,hb,add_mul] at ha
        omega)
    have c:v.Coprime (n.choose j):=by
      apply Nat.coprime_of_dvd
      intro p hp hv hc
      have lo:3≤p:=by
        by_contra! sm
        have pe:p=2:=by have := hp.two_le;omega
        obtain ⟨b,hb⟩:=ov
        rw [pe] at hv
        omega
      exact bad ⟨p,hp,lo,hv.trans vc,hc⟩
    exact ⟨ov,c.dvd_of_dvd_mul_left ((vu.trans du).trans
      (Windmill.CubicDyadicShelves.multiply_column (i:=j) hn (by omega)))⟩
  by_cases h3:3∣u
  · obtain ⟨v,hv⟩:=h3
    have dv:v∣n.choose 3:=by
      rw [hv,mul_comm (n.choose 3) 3] at H
      exact Nat.dvd_of_mul_dvd_mul_left (by decide : 0<3) H
    obtain ⟨ov,dj⟩:=finish v (⟨3,by rw [hv];ring⟩) dv
    exact ⟨3,v,Or.inr rfl,hv,ov,dj⟩
  · have cp:u.Coprime 3:=(Nat.prime_three.coprime_iff_not_dvd.mpr h3).symm
    obtain ⟨ov,dj⟩:=finish u (dvd_refl _) (cp.dvd_of_dvd_mul_right H)
    exact ⟨1,u,Or.inl rfl,by simp,ov,dj⟩

def B (m:ℤ) := (4*m-1)^3*(2*m-1)^2
theorem b_facts {n m:ℤ} (he:n=4*m) : A n=4*B m ∧ IsCoprime n (B m) := by
  have c:IsCoprime n (4*m-1):=⟨1,-1,by rw [he];ring⟩
  have d:IsCoprime n (2*m-1):=⟨m,-(2*m+1),by rw [he];ring⟩
  exact ⟨by unfold A B;rw [he];ring,c.pow_right.mul_right d.pow_right⟩
theorem small_size {n j:ℤ} (hn:40≤n) (hj:0<j) (hh:2*j≤n) :
    0<P n j ∧ 5*P n j<n*A n := by
  obtain ⟨po,bd⟩:=size (by omega) hj hh
  have h1:0<n-2:=by omega
  have h2:0<n-38:=by omega
  have h3:0<48*n-16:=by omega
  have r:0<n*(n-2)^2*(n^2*(n-38)+(48*n-16)):=by positivity
  refine ⟨po,?_⟩
  unfold A;nlinarith only [bd,r]

def rem (n j:ℤ) : ℤ :=
    4*j^3*n^2-12*j^4*n+12*j^5-2*(n-1)*j^2*(n-j)^2+(n-1)^2*(n-2)*j*(n-j)
theorem rem_eq (n j:ℤ) : P n j +4*j^6=n*rem n j := by unfold P Q rem;ring
theorem rem_small {n j:ℤ} (en:2∣n) (ej:2∣j) : 4∣rem n j := by
  obtain ⟨x,rfl⟩:=en
  obtain ⟨y,rfl⟩:=ej
  unfold rem;ring_nf;omega
theorem rem_large {n j:ℤ} (en:8∣n) (ej:8∣j) : 128∣rem n j := by
  obtain ⟨x,rfl⟩:=en
  obtain ⟨y,rfl⟩:=ej
  unfold rem;ring_nf;omega

theorem comb_div {H u n j W:ℤ} (hn:n=H*u) (hw:j^6=H*W) (h4:4∣rem n j) :
    4*H∣P n j := by
  obtain ⟨r,hr⟩:=h4
  refine ⟨u*r-W,?_⟩
  have f:=rem_eq n j
  rw [hr,hw] at f
  rw [hn] at f ⊢
  linear_combination f

theorem all_parts {H u v e m n j:ℤ} (a:ℕ) (hH:H=2^a) (hn:n=H*u) (hm:n=4*m)
    (ou:Odd u) (ev:e=1 ∨ e=3) (hu:u=e*v) (hj:v∣j)
    (hi:A n∣432*P n j) (h4:4*H∣P n j) :
    n*A n*v^2∣27*P n j := by
  obtain ⟨fa,cb⟩:=b_facts hm
  have du:u∣n:=⟨H,by rw [hn];ring⟩
  have dv:v∣u:=⟨e,by rw [hu];ring⟩
  have cBu:IsCoprime u (B m):=cb.of_isCoprime_of_dvd_left du
  have cB₂:IsCoprime (2:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨2*m,by rw [hm];ring⟩
  have cBH:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨u,hn⟩
  have cB4:IsCoprime (4:ℤ) (B m):=by simpa using (cB₂.pow_left : IsCoprime ((2:ℤ)^2) (B m))
  have b27:B m∣27*P n j:=by
    have hh:B m∣16*(27*P n j):=by
      have h:=dvd_trans (⟨4,by rw [fa];ring⟩ : B m∣A n) hi
      simpa only [show (16:ℤ)* (27*P n j)=432*P n j by ring] using h
    exact (show IsCoprime (B m) 16 by simpa using (cB₂.symm.pow_right:IsCoprime (B m) ((2:ℤ)^4))).dvd_of_dvd_mul_left hh
  have bh:4*H*B m∣27*P n j:=(cB4.mul_left cBH).mul_dvd (dvd_mul_of_dvd_right h4 27) b27
  have v3:v^3∣P n j:=by
    have z:=column_factor (dv.trans du) hj (dv.trans du) (dvd_pow_self v (by decide:4≠0))
    simpa [pow_succ] using z
  have uv:u*v^2∣27*P n j:=by
    obtain ⟨w,hw⟩:=v3
    rcases ev with rfl|rfl
    · exact ⟨27*w,by rw [hu,hw];ring⟩
    · exact ⟨9*w,by rw [hu,hw];ring⟩
  obtain ⟨l,hl⟩:=ou
  have cu₂:IsCoprime u (2:ℤ):=⟨1,-l,by rw [hl];ring⟩
  have cu₄:IsCoprime u (4:ℤ):=by simpa using (cu₂.pow_right:IsCoprime u ((2:ℤ)^2))
  have cuH:IsCoprime u H:=by rw [hH];exact cu₂.pow_right
  have cc:IsCoprime u (4*H*B m):=(cu₄.mul_right cuH).mul_right cBu
  obtain ⟨w,hw⟩:=(cc.mul_left ((cc.of_isCoprime_of_dvd_left dv).pow_left)).mul_dvd uv bh
  exact ⟨w,by rw [fa,hw];rw [hn];ring⟩

set_option maxRecDepth 200000 in
set_option maxHeartbeats 0 in
private theorem short_rows : ∀ a:Fin 13, ∀ j:Fin ((2:ℕ)^a.val/2+1),
    3<j.val → 2^a.val∣j.val^6 →
    (2^a.val-1)∣3*j.val*(j.val-1) →
    (2^a.val-2)∣12*j.val*(j.val-1)*(j.val-2) → False := by decide +kernel

private theorem low_table : ∀ d:Fin 5, ∀ z:Fin 32, ∀ k:Fin 6,
    0<k.val → ((k.val:ℤ) ≡ 27*2^d.val*(z.val:ℤ)^6 [ZMOD 32]) →
    d.val=0 ∧ k.val=3 := by decide +kernel

theorem residue_cases {K z:ℤ} {d:ℕ} (po:0<K) (sm:K≤5)
    (h: K ≡ 27*2^d*z^6 [ZMOD 32]) : d=0 ∧ K=3 := by
  by_cases ds:d<5
  · let dr:Fin 5:=⟨d,ds⟩
    let zr:Fin 32:=⟨(z%32).toNat,by omega⟩
    let kr:Fin 6:=⟨K.toNat,by omega⟩
    have cz:(zr.val:ℤ)=z%32:=by dsimp [zr];omega
    have ck:(kr.val:ℤ)=K:=by dsimp [kr];omega
    have hz : z ≡ (zr.val:ℤ) [ZMOD 32] := by rw [cz];exact (Int.mod_modEq z 32).symm
    have hnew : (kr.val:ℤ) ≡ 27*2^dr.val*(zr.val:ℤ)^6 [ZMOD 32] := by
      rw [ck];exact h.trans ((hz.pow 6).mul_left (27*2^d))
    obtain ⟨di,ki⟩:=low_table dr zr kr (by dsimp [kr];omega) hnew
    exact ⟨di,by omega⟩
  · have d5:5≤d:=by omega
    have big:(32:ℤ)∣2^d:=by exact_mod_cast (pow_dvd_pow 2 d5)
    have hz:((32:ℤ)∣27*2^d*z^6):= dvd_mul_of_dvd_left (dvd_mul_of_dvd_right big 27) _
    have kdiv:=Int.modEq_zero_iff_dvd.mp (h.trans hz.modEq_zero_int)
    omega

theorem impossible_third_level {n j:ℤ} (hn:1<n) (nm:n ≡ 1 [ZMOD 3])
    (dec:n-1∣3*j*(j-1)) (h:27*P n j = 3*n*A n) : False := by
  obtain ⟨z,hz⟩:=dec
  let y:=3*j-z
  let t:=j*(n-j)
  have yt : (n-1)*y=3*t:=by unfold y t;linear_combination hz
  have poly : (n-1)^3*(4*y^3-6*n*y^2+9*n*(n-2)*y)=27*P n j := by
    calc
      _=4*((n-1)*y)^3-6*n*(n-1)*((n-1)*y)^2+9*n*(n-2)*(n-1)^2*((n-1)*y):=by ring
      _=_:=by rw [yt];unfold t P Q;ring
  have eqy:4*y^3-6*n*y^2+9*n*(n-2)*y=3*n*(n-2)^2 := by
    apply mul_left_cancel₀ (show (n-1)^3 ≠ 0 by exact pow_ne_zero _ (by omega))
    rw [poly,h];unfold A;ring
  have y3:(3:ℤ)∣4*y^3:=⟨n*(n-2)^2+2*n*y^2-3*n*(n-2)*y,by linear_combination eqy⟩
  have y3': (3:ℤ)∣y^3 := (show IsCoprime (3:ℤ) 4 from ⟨-1,1,by decide⟩).dvd_of_dvd_mul_left y3
  have dy:=((Int.prime_three).dvd_of_dvd_pow y3')
  obtain ⟨b,hb⟩:=dy
  have f : (3:ℤ)∣n*(n-2)^2:=⟨12*b^3-6*n*b^2+3*n*(n-2)*b,by rw [hb] at eqy;nlinarith only [eqy]⟩
  obtain ⟨q,hq⟩:=Int.modEq_iff_dvd.mp nm
  have r : (n*(n-2)^2) %3 = 1 := by
    have r:=nm.mul ((nm.sub (Int.ModEq.refl 2)).pow 2)
    change _ %3= _ %3 at r
    norm_num at r ⊢
    exact r
  omega

theorem pure_mod {n j W B K:ℤ} (np:0<n) (b:B ≡ -1 [ZMOD 32])
    (hw:j^6=n*W) (r128:128∣rem n j) (hk:27*P n j=4*n*B*K) :
    K ≡ 27*W [ZMOD 32] := by
  obtain ⟨q,hq⟩:=r128
  obtain ⟨f,hf⟩:=Int.modEq_iff_dvd.mp b
  have id:=rem_eq n j
  rw [hw,hq] at id
  apply Int.modEq_iff_dvd.mpr
  refine ⟨27*q+f*K,?_⟩
  apply mul_left_cancel₀ (show 4*n≠0 by positivity)
  linear_combination 27*id-hk+4*n*K*hf
theorem level_size {T X v w:ℤ} (Tpos:0<T) (Xpos:0<X) (sm:5*X<T)
    (vpos:0<v) (odd:Odd v) (h:27*X=T*v^2*w) :
    0<v^2*w ∧ v^2*w≤5 ∧ v=1 := by
  have h':T*(v^2*w)=27*X:=by rw[h];ring
  have p:0<v^2*w := pos_of_mul_pos_right (by rw[h'];positivity) Tpos.le
  have f:T*(5*(v^2*w)) < T*27 := by
    calc
      _=5*(27*X):=by rw [←h'];ring
      _<T*27:=by linarith only [sm]
  have s:5*(v^2*w)<27 := lt_of_mul_lt_mul_left f (by omega)
  have wp:0<w:=pos_of_mul_pos_right p (sq_nonneg _)
  have v2:v^2≤5:=by nlinarith [mul_nonneg (sq_nonneg v) (show 0≤w-1 by omega)]
  obtain ⟨l,hl⟩:=odd
  have vsmall:v<3:=by by_contra! big;nlinarith [mul_nonneg (show 0≤v-3 by omega) (show 0≤v+3 by omega)]
  exact ⟨p,by omega,by omega⟩

theorem reject_three {n j H m:ℤ} (hn:n=H*3) (hm:n=4*m) (h6:6∣n)
    (po:0<P n j) (sm:5*P n j<n*A n) (hi:A n∣432*P n j) (dd:4*H∣P n j) : False := by
  obtain ⟨fa,cb⟩:=b_facts hm
  have c6:IsCoprime (6:ℤ) (B m):=cb.of_isCoprime_of_dvd_left h6
  have c432:IsCoprime (B m) (432:ℤ):= (c6.symm.pow_right : IsCoprime (B m) ((6:ℤ)^4)).of_isCoprime_of_dvd_right (by decide)
  have hb:B m∣P n j:= c432.dvd_of_dvd_mul_left (dvd_trans (⟨4,by rw [fa];ring⟩:B m∣A n) hi)
  have c4:IsCoprime (4:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨m,hm⟩
  have cH:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨3,hn⟩
  have lb:=Int.le_of_dvd po ((c4.mul_left cH).mul_dvd dd hb)
  have temp : n*A n = 3*(4*H*B m) := by rw [fa,hn];ring
  rw [temp] at sm
  nlinarith only [sm,lb,po]

theorem oddpow_column {n j u z a k:ℕ} (hn:n=2^a*u) (ou:Odd u)
    (hjrepr:j=2^k*z) (hka:a≤6*k) (hj:3<j) (hh:2*j≤n) : Good n 3 j := by
  by_contra bad
  have hn100:=cubic_bad_large bad hj (by omega)
  have hf:=cubic_bad_four bad hj (by omega)
  have na:2≤a:=by
    by_contra! low
    obtain ⟨l,hl⟩:=ou
    interval_cases a <;> simp at hn <;> omega
  have jk:1≤k:=by omega
  have j2:(2:ℕ)∣j:=by
    rw [hjrepr];exact dvd_mul_of_dvd_left (by exact (show (2:ℕ)∣2^k by simpa only [pow_one] using (pow_dvd_pow (2:ℕ) jk))) _
  obtain ⟨e,v,hev,hu,ov,hjv⟩ :=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  obtain ⟨m,hm⟩:=hf
  have hm':(n:ℤ)=4*m:=by exact_mod_cast hm
  have hn':(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  let d:=6*k-a
  have kd:k*6=a+d:=by dsimp [d];omega
  have hw : (j:ℤ)^6=(2:ℤ)^a*(2^d*(z:ℤ)^6) := by
    rw [hjrepr];push_cast;rw [mul_pow,←pow_mul,kd,pow_add];ring
  have dd:=comb_div hn' hw (rem_small (by exact ⟨2*m,by rw [hm'];ring⟩) (by exact_mod_cast j2))
  have hi:=integral hj hh bad
  have g:=all_parts a rfl hn' hm' (by exact_mod_cast ou) (e:=(e:ℤ)) (v:=(v:ℤ))
    (by rcases hev with ev|ev <;> simp [ev]) (by exact_mod_cast hu) (by exact_mod_cast hjv) hi dd
  obtain ⟨w,hw'⟩:=g
  have zn:(40:ℤ)≤n := by exact_mod_cast (show 40≤n by omega)
  obtain ⟨po,sm⟩:=small_size (j:=(j:ℤ)) zn (by exact_mod_cast (show 0<j by omega)) (by exact_mod_cast hh)
  have npo:0<(n:ℤ):=by omega
  have tpo:0<(n:ℤ)*A n:=by
    have h1:0<(n:ℤ)-1:=by omega
    have h2:0<(n:ℤ)-2:=by omega
    unfold A;positivity
  have vp:0<(v:ℤ):=by obtain ⟨l,hl⟩:=ov;exact_mod_cast (show 0<v by omega)
  obtain ⟨kpo,ksm,vone⟩:=level_size tpo po sm vp (by exact_mod_cast ov) hw'
  have vone':v=1:=by exact_mod_cast vone
  have hu':u=1 ∨ u=3:=by rw [hu,vone',mul_one];exact hev
  rcases hu' with u1|u3
  · have pure:n=2^a:=by simpa [u1] using hn
    have pure':(n:ℤ)=(2:ℤ)^a:=by exact_mod_cast pure
    obtain ⟨d1,d2⟩:=original_rows hj hh bad
    have na1:1≤n:=by omega
    have na2:2≤n:=by omega
    have ja1:1≤j:=by omega
    have ja2:2≤j:=by omega
    by_cases short:a<13
    · have d1':n-1∣3*j*(j-1):=by
        exact_mod_cast (show ((n-1:ℕ):ℤ)∣((3*j*(j-1):ℕ):ℤ) by push_cast [Nat.cast_sub na1,Nat.cast_sub ja1];exact d1)
      have d2':n-2∣12*j*(j-1)*(j-2):=by
        exact_mod_cast (show ((n-2:ℕ):ℤ)∣((12*j*(j-1)*(j-2):ℕ):ℤ) by push_cast [Nat.cast_sub na2,Nat.cast_sub ja1,Nat.cast_sub ja2];exact d2)
      have HD:(2:ℕ)^a∣j^6:=by
        exact ⟨2^d*z^6,by rw[hjrepr,mul_pow,←pow_mul,kd,pow_add];ring⟩
      exact short_rows ⟨a,short⟩ ⟨j,by dsimp;rw[←pure];omega⟩ hj HD (by simpa [←pure] using d1') (by simpa [←pure] using d2')
    · have ka:3≤k:=by omega
      have d8n:(8:ℤ)∣n:=by rw [pure'];exact_mod_cast (pow_dvd_pow 2 (show 3≤a by omega))
      have d8j:(8:ℕ)∣j:=by rw [hjrepr];exact dvd_mul_of_dvd_left (by exact_mod_cast (pow_dvd_pow 2 ka)) _
      have d128:(128:ℤ)∣n:=by rw [pure'];exact_mod_cast (pow_dvd_pow 2 (show 7≤a by omega))
      obtain ⟨r,hr⟩:=d128
      have mr:(m:ℤ)=32*r:=by omega
      have bm:B (m:ℤ) ≡ -1 [ZMOD 32]:=by
        apply Int.modEq_iff_dvd.mpr
        unfold B;rw [mr];ring_nf;omega
      let K:=(v:ℤ)^2*w
      have hK:27*P n j=4*(n:ℤ)*B m*K:=by rw [hw',(b_facts hm').1];unfold K;ring
      rw [←pure'] at hw
      have res:=pure_mod npo bm hw (rem_large d8n (by exact_mod_cast d8j)) hK
      rw [show 27*(2^d*(z:ℤ)^6)=27*2^d*z^6 by ring] at res
      obtain ⟨d0,k3⟩:=residue_cases kpo ksm res
      have ak:a=6*k:=by dsimp [d] at d0;omega
      have nm:(n:ℤ) ≡ 1 [ZMOD 3]:=by
        rw [pure',ak,pow_mul]
        simpa using ((by decide:(2:ℤ)^6 ≡ 1 [ZMOD 3]).pow k)
      apply impossible_third_level (by omega) nm d1
      calc
        _=(n:ℤ)*A n*K:=by rw [hw'];unfold K;ring
        _=_:=by change K=3 at k3;rw [k3];ring
  · have hn3:(n:ℤ)=(2:ℤ)^a*3:=by simpa [u3] using hn'
    have dH:(2:ℤ)∣2^a:=by simpa using (pow_dvd_pow (2:ℤ) (show 1≤a by omega))
    obtain ⟨q,hq⟩:=dH
    exact reject_three hn3 hm' ⟨q,by rw [hn3,hq];ring⟩ po sm hi dd

theorem original {n j u a:ℕ} (hn:n=2^a*u) (ou:Odd u)
    (hj:3<j) (hh:2*j≤n) (hd: (2:ℕ)^a∣j^6) : Good n 3 j := by
  obtain ⟨k,z,oz,hz⟩:=Nat.exists_eq_two_pow_mul_odd (by omega:j≠0)
  have cz:Nat.Coprime 2 z:=Nat.prime_two.coprime_iff_not_dvd.mpr (by
    obtain ⟨l,h⟩:=oz;omega)
  have cz':Nat.Coprime (2^a) (z^6):= (cz.pow_left _).pow_right _
  rw [hz,mul_pow,←pow_mul,Nat.mul_comm k 6] at hd
  have hk: (2:ℕ)^a∣2^(6*k):=cz'.dvd_of_dvd_mul_right hd
  exact oddpow_column hn ou hz ((Nat.pow_dvd_pow_iff_le_right (by decide:1<2)).mp hk) hj hh

#print axioms odd_column
#print axioms all_parts
#print axioms short_rows
#print axioms residue_cases
#print axioms impossible_third_level
#print axioms original
end Windmill.CubicExactBinaryEnd
