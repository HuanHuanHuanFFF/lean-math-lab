import CubicExactBinaryEnd
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.FinCases

set_option autoImplicit false
namespace Windmill.CubicBinaryAnnulus
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicOppositeSextic Windmill.CubicExactBinaryEnd

private theorem quad_table : ∀ x y : Fin 3, (x.val*x.val+y.val*y.val)%3=0 →
    x.val=0 ∧ y.val=0 := by decide

/-- An elementary 3-adic anisotropy lemma. The middle coefficient is a multiple
of 3. No general local-to-global principle is asserted or used. -/
theorem anisotropic (A B C:ℤ) (a:A≡1 [ZMOD 3]) (c:C≡2 [ZMOD 3]) :
    ∀ (h:ℕ), 0<h → ∀ x:ℤ, A*x^2+3*B*x*h=C*(h:ℤ)^2 → False := by
  intro h
  induction h using Nat.strong_induction_on with
  | h n rec =>
    intro np x eq
    have sum : x^2+(n:ℤ)^2 ≡ 0 [ZMOD 3] := by
      obtain ⟨r,hr⟩:=Int.modEq_iff_dvd.mp a
      obtain ⟨s,hs⟩:=Int.modEq_iff_dvd.mp c
      apply Int.modEq_iff_dvd.mpr
      refine ⟨-r*x^2+B*x*n+(s-1)*(n:ℤ)^2,?_⟩
      linear_combination -eq- x^2*hr+(n:ℤ)^2*hs
    let xx:Fin 3:=⟨(x%3).toNat,by omega⟩
    let yy:Fin 3:=⟨n%3,by omega⟩
    have sx:(xx.val:ℤ)=x%3:=by dsimp [xx];omega
    have sy:(yy.val:ℤ)=(n:ℤ)%3:=by simp [yy]
    have ex:x ≡ (xx.val:ℤ) [ZMOD 3]:=by rw [sx];exact (Int.mod_modEq x _).symm
    have ey:(n:ℤ) ≡ (yy.val:ℤ) [ZMOD 3]:=by rw [sy];exact (Int.mod_modEq _ _).symm
    have em:=((ex.pow 2).add (ey.pow 2)).symm.trans sum
    have em': ((xx.val*xx.val+yy.val*yy.val)%3)=0:=by
      change _%3=_%3 at em
      exact_mod_cast (by simpa [pow_two] using em : ((xx.val:ℤ)*xx.val+(yy.val:ℤ)*yy.val)%3=0)
    obtain ⟨xr,yr⟩:=quad_table xx yy em'
    have xd:(3:ℤ)∣x:=by dsimp [xx] at xr;omega
    have yd:3∣n:=by dsimp [yy] at yr;omega
    obtain ⟨z,hz⟩:=xd
    obtain ⟨m,hm⟩:=yd
    apply rec m (by omega) (by omega) z
    rw [hz,hm] at eq
    push_cast at eq
    nlinarith only [eq]

def E (n j:ℤ) := let t:=j*(n-j); 4*(t^2+t*(n-1)+(n-1)^2)-2*n*(n-1)*(t+n-1)+n*(n-1)^2*(n-2)

theorem factor_trivial_column (n j:ℤ) :
    P n j - A n = (j-1)*(n-1-j)*E n j := by unfold P Q A E;ring

theorem obstruct_first {n j:ℕ} (hn:2<n) (nm:(n:ℤ)≡2 [ZMOD 3])
    (eq:18*P n j=(n:ℤ)*A n) : False := by
  let h:=n-2
  have hpos:0<h:=by dsimp [h];omega
  have hcast:(h:ℤ)=(n:ℤ)-2:=by dsimp [h];exact Nat.cast_sub (by omega)
  let t:=(j:ℤ)*((n:ℤ)-j)
  by_cases ji:(j:ℤ) ≡ 1 [ZMOD 3]
  · let x:=(j:ℤ)-1
    let B:=2*E n j
    have e1 : E n j ≡ 1 [ZMOD 3] := by
      obtain ⟨l,hl⟩:=Int.modEq_iff_dvd.mp ji
      obtain ⟨r,hr⟩:=Int.modEq_iff_dvd.mp nm
      have N:(n:ℤ)=2-3*r:=by omega
      have J:(j:ℤ)=1-3*l:=by omega
      apply Int.modEq_iff_dvd.mpr
      unfold E;rw [N,J];ring_nf;omega
    have a:-B ≡ 1 [ZMOD 3]:=by
      obtain ⟨l,hl⟩:=Int.modEq_iff_dvd.mp e1
      dsimp [B];apply Int.modEq_iff_dvd.mpr;omega
    have c:((n:ℤ)-18)*((n:ℤ)-1)^3 ≡ 2 [ZMOD 3]:=by
      have z:=(nm.sub (Int.ModEq.refl 18)).mul ((nm.sub (Int.ModEq.refl 1)).pow 3)
      exact z.trans (by decide)
    apply anisotropic (-B) B _ a c h hpos (3*x)
    have f:=factor_trivial_column (n:ℤ) j
    rw [hcast];unfold x B
    unfold A at eq f
    linear_combination eq-18*f
  · have ts : t ≡ 0 [ZMOD 3]:=by
      obtain ⟨r,hr⟩:=Int.modEq_iff_dvd.mp nm
      dsimp [t]
      have jr:(j:ℤ)%3=0 ∨ (j:ℤ)%3=2:=by
        change ¬((j:ℤ)%3=1%3) at ji;omega
      rcases jr with r|r
      · exact ((Int.modEq_zero_iff_dvd.mpr (by omega : (3:ℤ)∣j)).mul_right _).trans (by simp [Int.ModEq])
      · have z : ((n:ℤ)-j) ≡ 0 [ZMOD 3]:=by apply Int.modEq_zero_iff_dvd.mpr;omega
        simpa using z.mul_left (j:ℤ)
    let a:=2*(4*t-2*(n:ℤ)*(n-1))
    let b:=2*(n:ℤ)*(n-1)^2
    let c:=(n:ℤ)*(n-1)^3
    have am:a ≡ 1 [ZMOD 3]:=by
      dsimp [a]
      exact (((((ts.mul_left 4).sub ((nm.mul_left 2).mul (nm.sub (Int.ModEq.refl 1))))).mul_left 2)).trans (by decide)
    have cm:c ≡ 2 [ZMOD 3]:=by dsimp [c];exact (nm.mul ((nm.sub (Int.ModEq.refl 1)).pow 3)).trans (by decide)
    apply anisotropic a b c am cm h hpos (3*t)
    rw [hcast];dsimp [a,b,c,t]
    unfold P Q A at eq
    linear_combination eq

set_option maxRecDepth 30000 in
private theorem short_annuli {a j:ℕ} (small:a<15) (stride:∃ k, a=6*k+1 ∨ a=6*k+2)
    (lo:3<j) (hi:2*j≤2^a)
    (d1:2^a-1∣3*j*(j-1)) (d2:2^a-2∣12*j*(j-1)*(j-2)) : False :=by
  obtain ⟨k,hk⟩:=stride
  have kl:k≤2:=by omega
  have fin : ∀ e:Fin 9,∀ t:Fin (2^e.val/2+1), 3<t.val →
        (2^e.val-1)∣3*t.val*(t.val-1) → (2^e.val-2)∣12*t.val*(t.val-1)*(t.val-2) → False := by decide +kernel
  by_cases low:a<9
  · exact fin ⟨a,low⟩ ⟨j,by dsimp;omega⟩ lo d1 d2
  have a2:a=13 ∨ a=14:=by omega
  have pp:Nat.Prime 8191:=by
    apply Nat.prime_def_le_sqrt.mpr
    refine ⟨by decide,?_⟩
    have small : ∀ z:Fin 91, 2≤z.val → ¬z.val∣8191 := by decide +kernel
    intro t ht hb
    have sr:Nat.sqrt 8191<91:=Nat.sqrt_lt.mpr (by decide)
    exact small ⟨t,by omega⟩ ht
  have single (x:ℕ) (xp:0<x) (xs:x≤8192) (dv:8191∣x) : x=8191:=by omega
  rcases a2 with rfl|rfl
  · norm_num at hi d1
    rcases pp.dvd_mul.mp d1 with v|v
    · rcases pp.dvd_mul.mp v with c|c
      · norm_num at c
      · have :=single j (by omega) (by omega) c;omega
    · have :=single (j-1) (by omega) (by omega) v;omega
  · norm_num at hi d1 d2
    have dv:8191∣12*j*(j-1)*(j-2):=(by decide:8191∣16382).trans d2
    have poss:j=8191 ∨ j=8192:=by
      rcases pp.dvd_mul.mp dv with s|s
      · rcases pp.dvd_mul.mp s with z|z
        · rcases pp.dvd_mul.mp z with c|c
          · norm_num at c
          · have :=single j (by omega) (by omega) c;omega
        · have :=single (j-1) (by omega) (by omega) z;omega
      · have :=single (j-2) (by omega) (by omega) s;omega
    rcases poss with rfl|rfl <;> norm_num at d1

private theorem level_table : ∀ z:Fin 32, ∀ K:Fin 22,
    0<K.val → (K.val:ℤ) ≡ 27*(z.val:ℤ)^6 [ZMOD 32] → K.val=3 ∨ K.val=11 ∨ K.val=19 := by decide +kernel
private theorem nine_table : ∀ j y:Fin 9, ∀ K:Fin 22,
    (K.val=3 ∨ K.val=11 ∨ K.val=19) →
    ((3:ℤ)*y.val ≡ 3*j.val*(4-j.val) [ZMOD 9]) →
    ((4:ℤ)*(4*(y.val:ℤ)^3-24*(y.val:ℤ)^2+72*(y.val:ℤ)) ≡ (K.val:ℤ)*4*4 [ZMOD 9]) → False := by decide +kernel

theorem scaled_level {n j H D m:ℤ} (hm:n=4*m) (hdn:n=H*D)
    (dd:4*H∣P n j) (hi:A n∣432*P n j) : 4*H*B m∣27*P n j:=by
  obtain ⟨fa,cb⟩:=b_facts hm
  have c4:IsCoprime (4:ℤ) (B m):=cb.of_isCoprime_of_dvd_left ⟨m,hm⟩
  have cH:IsCoprime H (B m):=cb.of_isCoprime_of_dvd_left ⟨D,hdn⟩
  have cc:IsCoprime (B m) (16:ℤ):=by simpa using (c4.symm.pow_right: IsCoprime (B m) ((4:ℤ)^2))
  have z:B m∣16*(27*P n j):=by
    have z:=dvd_trans (⟨4,by rw [fa];ring⟩:B m∣A n) hi
    simpa only [show (16:ℤ)*(27*P n j)=432*P n j by ring] using z
  exact (c4.mul_left cH).mul_dvd (dvd_mul_of_dvd_right dd 27) (cc.dvd_of_dvd_mul_left z)

theorem scaled_mod {n j H D W K b:ℤ} (Hp:0<H) (nd:n=H*D) (bm:b ≡ -1 [ZMOD 32])
    (hw:j^6=H*W) (r128:128∣rem n j) (hk:27*P n j=4*H*b*K) :
    K ≡ 27*W [ZMOD 32] := by
  obtain ⟨q,hq⟩:=r128
  obtain ⟨f,hf⟩:=Int.modEq_iff_dvd.mp bm
  have id:=rem_eq n j
  rw [hw,hq] at id
  apply Int.modEq_iff_dvd.mpr
  refine ⟨27*D*q+f*K,?_⟩
  apply mul_left_cancel₀ (show 4*H≠0 by positivity)
  rw [nd] at id hk
  linear_combination 27*id-hk+4*H*K*hf

theorem nine_impossible {n j K:ℤ} (hn:1<n) (nm:n≡4 [ZMOD 9])
    (KL:K=3 ∨ K=11 ∨ K=19) (dec:n-1∣3*j*(j-1)) (h:4*(27*P n j)=n*A n*K) : False := by
  obtain ⟨w,hw⟩:=dec
  let y:=3*j-w
  let t:=j*(n-j)
  have yt : (n-1)*y=3*t:=by unfold y t;linear_combination hw
  have poly : (n-1)^3*(4*y^3-6*n*y^2+9*n*(n-2)*y)=27*P n j := by
    calc
      _=4*((n-1)*y)^3-6*n*(n-1)*((n-1)*y)^2+9*n*(n-2)*(n-1)^2*((n-1)*y):=by ring
      _=_:=by rw [yt];unfold t P Q;ring
  have eqy:4*(4*y^3-6*n*y^2+9*n*(n-2)*y)=K*n*(n-2)^2 := by
    apply mul_left_cancel₀ (show (n-1)^3 ≠ 0 by exact pow_ne_zero _ (by omega))
    calc
      _=4*((n-1)^3*(4*y^3-6*n*y^2+9*n*(n-2)*y)):=by ring
      _=_:=by rw [poly,h];unfold A;ring
  let jj:Fin 9:=⟨(j%9).toNat,by omega⟩
  let yy:Fin 9:=⟨(y%9).toNat,by omega⟩
  let kk:Fin 22:=⟨K.toNat,by rcases KL with h|h|h <;> omega⟩
  have ej:j ≡ (jj.val:ℤ) [ZMOD 9]:=by
    rw [show (jj.val:ℤ)=j%9 by dsimp [jj];omega];exact (Int.mod_modEq j _).symm
  have ey:y ≡ (yy.val:ℤ) [ZMOD 9]:=by
    rw [show (yy.val:ℤ)=y%9 by dsimp [yy];omega];exact (Int.mod_modEq y _).symm
  have kK:(kk.val:ℤ)=K:=by rcases KL with h|h|h <;> dsimp [kk] <;> omega
  have kr:kk.val=3 ∨ kk.val=11 ∨ kk.val=19:=by rcases KL with v|v|v <;> omega
  apply nine_table jj yy kk kr
  · have l:= (nm.sub (Int.ModEq.refl (1:ℤ))).mul ey
    have r:=((ej.mul_left 3).mul (nm.sub ej))
    have yt':(n-1)*y=3*j*(n-j):=by rw[yt];unfold t;ring
    rw [←yt'] at r
    exact l.symm.trans r
  · have l:=((((ey.pow 3).mul_left 4).sub (((nm.mul_left 6).mul (ey.pow 2)))).add ((((nm.mul_left 9).mul (nm.sub (Int.ModEq.refl 2))).mul ey))).mul_left 4
    have r:=((nm.mul_left K).mul ((nm.sub (Int.ModEq.refl 2)).pow 2))
    rw [eqy] at l
    rw [kK]
    exact l.symm.trans r

theorem first_two_annuli {n j a k z:ℕ} (hn:n=2^a) (hj:3<j) (hh:2*j≤n)
    (repr:j=2^k*z) (offset:a=6*k+1 ∨ a=6*k+2) : Good n 3 j := by
  by_contra bad
  have n100:=cubic_bad_large bad hj (by omega)
  obtain ⟨m,hm⟩:=cubic_bad_four bad hj (by omega)
  have nm:(n:ℤ)=4*m:=by exact_mod_cast hm
  obtain ⟨d1,d2⟩:=original_rows hj hh bad
  have k6:k*6=6*k:=Nat.mul_comm _ _
  by_cases sm:a<15
  · have d1':n-1∣3*j*(j-1):=by
      exact_mod_cast (show ((n-1:ℕ):ℤ)∣((3*j*(j-1):ℕ):ℤ) by push_cast [Nat.cast_sub (show 1≤n by omega),Nat.cast_sub (show 1≤j by omega)];exact d1)
    have d2':n-2∣12*j*(j-1)*(j-2):=by
      exact_mod_cast (show ((n-2:ℕ):ℤ)∣((12*j*(j-1)*(j-2):ℕ):ℤ) by push_cast [Nat.cast_sub (show 2≤n by omega),Nat.cast_sub (show 1≤j by omega),Nat.cast_sub (show 2≤j by omega)];exact d2)
    exact short_annuli sm ⟨k,offset⟩ hj (by simpa [←hn] using hh) (by simpa [←hn] using d1') (by simpa [←hn] using d2')
  have ka:3≤k:=by omega
  let H:ℤ:=2^(6*k)
  let D:ℤ:=2^(a-6*k)
  have Hp:0<H:=by dsimp [H];positivity
  have dvals:D=2 ∨ D=4:=by rcases offset with o|o <;> dsimp [D] <;> simp [o]
  have hd:(n:ℤ)=H*D:=by
    rw [hn];push_cast;dsimp [H,D];rw [←pow_add];congr 1;omega
  have hw:(j:ℤ)^6=H*(z:ℤ)^6:=by rw[repr];push_cast;rw[mul_pow,←pow_mul,k6]
  have dn:(8:ℕ)∣n:=by rw [hn];exact_mod_cast (pow_dvd_pow 2 (show 3≤a by omega))
  have dj:(8:ℕ)∣j:=by rw [repr];exact dvd_mul_of_dvd_left (by exact_mod_cast (pow_dvd_pow 2 ka)) _
  have r128:=rem_large (by exact_mod_cast dn:(8:ℤ)∣n) (by exact_mod_cast dj:(8:ℤ)∣j)
  have dd:=comb_div hd hw ((by decide:(4:ℤ)∣128).trans r128)
  obtain ⟨K,hK⟩:=scaled_level nm hd dd (integral hj hh bad)
  have hp:0<(n:ℤ):=by omega
  have tpo:0<(n:ℤ)*A n:=by
    have h1:0<(n:ℤ)-1:=by omega
    have h2:0<(n:ℤ)-2:=by omega
    unfold A;positivity
  have whole:D*(27*P n j)=(n:ℤ)*A n*K:=by
    rw [hK,(b_facts nm).1];rw[hd];ring
  obtain ⟨po,upper⟩:=small_size (n:=(n:ℤ)) (j:=(j:ℤ)) (by omega) (by omega) (by exact_mod_cast hh)
  have Dp:0<D:=by omega
  have pos:0<K:=pos_of_mul_pos_right (by rw[←whole];positivity) tpo.le
  have ub : 5*K<27*D:=by
    apply lt_of_mul_lt_mul_left (a:=(n:ℤ)*A n) _ tpo.le
    calc
      _=5*(D*(27*P n j)):=by rw [whole];ring
      _<((n:ℤ)*A n)*(27*D):=by nlinarith only [mul_pos Dp (sub_pos.mpr upper)]
  have d128:(128:ℤ)∣n:=by rw [hn];push_cast;exact_mod_cast (pow_dvd_pow 2 (show 7≤a by omega))
  obtain ⟨r,hr⟩:=d128
  have mr:(m:ℤ)=32*r:=by omega
  have bm:B (m:ℤ) ≡ -1 [ZMOD 32]:=by
    apply Int.modEq_iff_dvd.mpr
    unfold B;rw [mr];ring_nf;omega
  have res:=scaled_mod Hp hd bm hw r128 hK
  let zz:Fin 32:=⟨((z:ℤ)%32).toNat,by omega⟩
  let kk:Fin 22:=⟨K.toNat,by omega⟩
  have ez:(z:ℤ)≡(zz.val:ℤ) [ZMOD 32]:=by
    rw[show (zz.val:ℤ)=(z:ℤ)%32 by dsimp [zz];omega];exact (Int.mod_modEq _ _).symm
  have ek:(kk.val:ℤ)=K:=by dsimp [kk];omega
  have tb:=level_table zz kk (by dsimp [kk];omega) (by rw [ek];exact res.trans ((ez.pow 6).mul_left _))
  have KL:K=3 ∨ K=11 ∨ K=19:=by rcases tb with v|v|v <;> omega
  have Hmod:H ≡ 1 [ZMOD 9]:=by dsimp [H];rw [pow_mul];simpa using ((by decide:(2:ℤ)^6≡1 [ZMOD 9]).pow k)
  rcases dvals with d2|d4
  · have K3:K=3:=by omega
    have N3:(n:ℤ) ≡ 2 [ZMOD 3]:=by
      rw [hd,d2]
      have t:=Hmod.of_dvd (by decide:(3:ℤ)∣9)
      simpa using t.mul_right 2
    rw [d2,K3] at whole
    exact obstruct_first (by omega) N3 (by linarith only [whole])
  · have N9:(n:ℤ) ≡ 4 [ZMOD 9]:=by rw[hd,d4];simpa using Hmod.mul_right 4
    exact nine_impossible (by omega) N9 KL d1 (by simpa [d4] using whole)

theorem pure_original {n j a:ℕ} (hn:n=2^a) (hj:3<j) (hh:2*j≤n)
    (hd:(2:ℕ)^a∣4*j^6) : Good n 3 j := by
  obtain ⟨k,z,oz,hz⟩:=Nat.exists_eq_two_pow_mul_odd (by omega:j≠0)
  have cz:Nat.Coprime 2 z:=Nat.prime_two.coprime_iff_not_dvd.mpr (by obtain ⟨l,h⟩:=oz;omega)
  have cp:Nat.Coprime (2^a) (z^6):=(cz.pow_left _).pow_right _
  rw [hz,mul_pow,←pow_mul,Nat.mul_comm k 6,←mul_assoc,show (4:ℕ)=2^2 by decide,←pow_add] at hd
  have ak:a≤2+6*k:=(Nat.pow_dvd_pow_iff_le_right (by decide:1<2)).mp (cp.dvd_of_dvd_mul_right hd)
  by_cases h:a≤6*k
  · exact oddpow_column (u:=1) (by simpa using hn) (by decide) hz h hj hh
  · exact first_two_annuli hn hj hh hz (by omega)

#print axioms anisotropic
#print axioms obstruct_first
#print axioms nine_impossible
#print axioms first_two_annuli
#print axioms pure_original
end Windmill.CubicBinaryAnnulus
