import CubicTwoUnitJets
import Mathlib.Data.ZMod.Basic
set_option autoImplicit false
namespace Windmill.CubicFifthContact
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd

def S {K:Type*} [CommRing K] (n x:K):K:=4*x^5-12*x^4*n+4*x^4-16*x^3*n^2+76*x^3*n-56*x^3-28*x^2*n^3+128*x^2*n^2-204*x^2*n+104*x^2+33*x*n^4-94*x*n^3+13*x*n^2+124*x*n-76*x-5*n^5+35*n^4-95*n^3+125*n^2-80*n+20
def T {K:Type*} [CommRing K] (n x:K):K:=-12*x^4-16*x^3*n+76*x^3-28*x^2*n^2+128*x^2*n-204*x^2+33*x*n^3-94*x*n^2+13*x*n+124*x-5*n^4+35*n^3-95*n^2+125*n-80
def W (n x:ℤ):ℤ:=(x-1)*S n x
theorem expansion (n x:ℤ) : S n x=4*(x-1)^4*(x+5)+n*T n x :=by unfold S T;ring
theorem membership (n x:ℤ) : 8*W n x=10*val n x .g012-243*val n x .g021-339*val n x .g102+1326*val n x .g111-729*val n x .g120+7*val n x .g201+486*n*A n :=by
  unfold W S val L A;simp only [Bool.false_eq_true,if_false,if_true];ring
theorem arith {n x:ℤ} (p:n-1∣3*x*(x-1)) (r:n-2∣12*x*(x-1)*(x-2)) : A n∣3456*W n x:=by
  obtain ⟨a,ha⟩:=row_divides p r .g012;obtain ⟨b,hb⟩:=row_divides p r .g021
  obtain ⟨c,hc⟩:=row_divides p r .g102;obtain ⟨d,hd⟩:=row_divides p r .g111
  obtain ⟨e,he⟩:=row_divides p r .g120;obtain ⟨f,hf⟩:=row_divides p r .g201
  refine ⟨10*a-243*b-339*c+1326*d-729*e+7*f+432*486*n,?_⟩
  linear_combination 432*(membership n x)+10*ha-243*hb-339*hc+1326*hd-729*he+7*hf
set_option maxHeartbeats 800000 in
private theorem box (x y:ℤ) (hx:0≤x) (hy:0≤y) :
    0<24*(x+y+8)*A (x+y+8)-W (x+y+8) (x+4) ∧
    0<24*(x+y+8)*A (x+y+8)+W (x+y+8) (x+4) :=by
  unfold W S A;constructor <;> ring_nf <;> positivity

def Clear (q inv u k:ℕ) [NeZero q] : Prop := ∀ x:ZMod q, S ((inv:ZMod q)*u*16^k) x≠0
instance (q inv u k:ℕ) [NeZero q] : Decidable (Clear q inv u k) := by unfold Clear;infer_instance

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem tab1 : ∀ k:Fin 5, Clear 25 19 1 k.val :=by decide +kernel
set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem tab3 : ∀ k:Fin 9, Clear 7 2 3 k.val ∨ Clear 19 5 3 k.val ∨ Clear 37 28 3 k.val :=by decide +kernel
set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem tab5 : ∀ k:Fin 15, Clear 7 2 5 k.val ∨ Clear 31 8 5 k.val ∨ Clear 61 46 5 k.val :=by decide +kernel
set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem tab15 : ∀ k:Fin 9, Clear 19 5 15 k.val ∨ Clear 37 28 15 k.val ∨ Clear 109 82 15 k.val :=by decide +kernel

theorem sieve {q inv u k t:ℕ} [NeZero q] {n x:ℤ} (period:(16:ZMod q)^t=1)
    (inverse:(inv:ZMod q)*4=1) (c:Clear q inv u (k%t)) (hn:4*n=(u:ℤ)*16^k) (s:S n x=0):False:=by
  have modS:S (n:ZMod q) (x:ZMod q)=0:=by
    have h:=congrArg (fun z:ℤ=>(z:ZMod q)) s
    simpa only [S,Int.cast_add,Int.cast_mul,Int.cast_sub,Int.cast_ofNat,Int.cast_pow,
      Int.cast_neg,Int.cast_zero] using h
  have row:(4:ZMod q)*(n:ZMod q)=(u:ZMod q)*16^k:=by exact_mod_cast (congrArg (fun z:ℤ=>(z:ZMod q)) hn)
  have exp_eq:(16:ZMod q)^k=16^(k%t):=by
    calc
      _=(16:ZMod q)^(k%t+t*(k/t)):=by rw [Nat.mod_add_div]
      _=_:=by rw [pow_add,pow_mul,period,one_pow,mul_one]
  have hrow:(n:ZMod q)=(inv:ZMod q)*u*16^(k%t):=by
    calc
      _=((inv:ZMod q)*4)*n:=by rw[inverse,one_mul]
      _=_:=by rw[mul_assoc,row,exp_eq];ring
  exact c (x:ZMod q) (hrow ▸ modS)

theorem base_obstruction {n x:ℤ} (k:ℕ) (u:ℕ) (us:u=1 ∨ u=3 ∨ u=5 ∨ u=15)
    (nrow:4*n=(u:ℤ)*16^k) (zero:S n x=0):False:=by
  rcases us with rfl|rfl|rfl|rfl
  · exact sieve (by decide) (by decide) (tab1 ⟨k%5,Nat.mod_lt _ (by decide)⟩) nrow zero
  · rcases tab3 ⟨k%9,Nat.mod_lt _ (by decide)⟩ with h|h|h <;>
      exact sieve (by decide) (by decide) h nrow zero
  · rcases tab5 ⟨k%15,Nat.mod_lt _ (by decide)⟩ with h|h|h <;>
      exact sieve (by decide) (by decide) h nrow zero
  · rcases tab15 ⟨k%9,Nat.mod_lt _ (by decide)⟩ with h|h|h <;>
      exact sieve (by decide) (by decide) h nrow zero

theorem vanishes {n x m H D u:ℤ} (a r:ℕ) (hH:H=2^a) (hD:D=2^r) (hn:n=H*u) (hm:n=4*m)
    (hx:4≤x) (hy:4≤n-x) (p:n-1∣3*x*(x-1)) (q:n-2∣12*x*(x-1)*(x-2))
    (s:D∣x-1) (s5:D*H∣(x-1)^5) (margin:2592*u≤D):S n x=0:=by
  have b:=box (x-4) (n-x-4) (by omega) (by omega)
  rw[show x-4+(n-x-4)+8=n by ring,show x-4+4=x by ring] at b
  have hi:=arith p q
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
  have lim:648*n*A n≤(D*H)*B m:=by
    rw[fa,hn];nlinarith only [mul_le_mul_of_nonneg_right margin (show 0≤H*B m by positivity)]
  have zero:W n x=0:=by
    by_cases le:0≤W n x
    · have z:=Int.eq_zero_of_dvd_of_nonneg_of_lt (mul_nonneg (by decide:0≤(27:ℤ)) le)
          (show 27*W n x<D*H*B m by nlinarith only [b.1,lim]) both
      omega
    · have z:=Int.eq_zero_of_dvd_of_nonneg_of_lt (show 0≤-(27*W n x) by omega)
          (show -(27*W n x)<D*H*B m by nlinarith only[b.2,lim]) (dvd_neg.mpr both)
      omega
  exact (mul_eq_zero.mp zero).resolve_left (by omega)

private theorem no_less {i k:ℕ} {z w:ℤ} (odd:Odd z) (eq:(2:ℤ)^i*z=2^k*w) : ¬i<k:=by
  intro h
  obtain ⟨b,hb⟩:=Nat.exists_eq_add_of_le (show i+1≤k by omega)
  have p:(2:ℤ)^k=2^i*(2*2^b):=by rw[hb,pow_add,pow_succ];ring
  have zz:z=2*(2^b*w):=by apply mul_left_cancel₀ (show (2:ℤ)^i≠0 by positivity);rw[p] at eq;linear_combination eq
  obtain ⟨l,ol⟩:=odd;omega

theorem lift_resonance {n x:ℤ} {a k:ℕ} {u z:ℤ} (hn:n=(2:ℤ)^a*u) (ou:Odd u)
    (X:x-1=2^k*z) (oz:Odd z) (nn:64∣n) (xx:64∣x-1) (zero:S n x=0) : a+2=4*k:=by
  obtain ⟨b,nb⟩:=nn
  obtain ⟨d,xd⟩:=xx
  have xc:x=1+64*d:=by omega
  have congr:T n x %64=32:=by unfold T;rw[nb,xc];ring_nf;omega
  let l:=T n x / 32
  have et:T n x=32*l:=by dsimp[l];omega
  have ol:Odd l:=by refine ⟨T n x/64,?_⟩;dsimp[l];omega
  let t:ℤ:=3+32*d
  have x5:x+5=2*t:=by dsimp[t];omega
  have ot:Odd t:=⟨1+16*d,by dsimp[t];ring⟩
  have hh:=expansion n x
  rw[zero,X,x5,et,hn] at hh
  have key:(2:ℤ)^(4*k+3)*(z^4*t)=2^(a+5)*(-u*l):=by
    rw[pow_add,show 4*k=k*4 by omega,pow_mul,pow_add]
    linear_combination -hh
  have e1:=no_less ((oz.pow : Odd (z^4)).mul ot) key
  have e2:=no_less (ou.neg.mul ol) key.symm
  omega

theorem odd_support {n x v u:ℕ} (vn:v∣n) (vx:v∣x) (ov:Odd v) (ue:u=v ∨ u=3*v)
    (hz:S (n:ℤ) (x:ℤ)=0) : u=1 ∨ u=3 ∨ u=5 ∨ u=15:=by
  have ident (n j:ℤ):S n j-20=j*(4*j^4-12*j^3*n+4*j^3-16*j^2*n^2+76*j^2*n-56*j^2-28*j*n^3+128*j*n^2-204*j*n+104*j+33*n^4-94*n^3+13*n^2+124*n-76)+n*(-5*n^4+35*n^3-95*n^2+125*n-80):=by unfold S;ring
  have n':(v:ℤ)∣n:=by exact_mod_cast vn
  have x':(v:ℤ)∣x:=by exact_mod_cast vx
  have dv:(v:ℤ)∣S (n:ℤ) (x:ℤ)-20:=by rw[ident];exact dvd_add (dvd_mul_of_dvd_left x' _) (dvd_mul_of_dvd_left n' _)
  rw[hz,zero_sub] at dv
  have dn:v∣20:=by exact_mod_cast (dvd_neg.mp dv)
  have bound:v≤20:=Nat.le_of_dvd (by decide) dn
  obtain ⟨b,hb⟩:=ov
  have vs:v=1 ∨ v=5:=by
    by_contra! nh
    have h:v=3 ∨ v=7 ∨ v=9 ∨ v=11 ∨ v=13 ∨ v=15 ∨ v=17 ∨ v=19:=by omega
    rcases h with h|h|h|h|h|h|h|h <;> rw[h] at dn <;> omega
  rcases vs with h|h <;> rw[h] at ue <;> omega

theorem fixed_column {n x a r u v:ℕ} (hn:n=2^a*u) (ou:Odd u) (ov:Odd v) (vn:v∣n) (vx:v∣x)
    (ue:u=v ∨ u=3*v) (xa:4≤x) (xb:x+4≤n) (row:4∣n)
    (p:(n:ℤ)-1∣3*(x:ℤ)*(x-1)) (q:(n:ℤ)-2∣12*(x:ℤ)*(x-1)*(x-2))
    (big:6≤a) (s:(2:ℕ)^r∣x-1) (sh:(2:ℕ)^(a+r)∣(x-1)^5) (d:2592*u≤2^r) :False:=by
  obtain ⟨m,hm⟩:=row
  have N:(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have M:(n:ℤ)=4*m:=by exact_mod_cast hm
  have X:((x-1:ℕ):ℤ)=(x:ℤ)-1:=Nat.cast_sub (by omega)
  have ex:(2:ℤ)^r∣(x:ℤ)-1:=by rw[←X];exact_mod_cast s
  have ex5:(2:ℤ)^r*2^a∣((x:ℤ)-1)^5:=by
    have h:(2:ℤ)^(a+r)∣((x-1:ℕ):ℤ)^5:=by exact_mod_cast sh
    simpa [X,pow_add,mul_comm] using h
  have zero:=vanishes a r rfl rfl N M (x:=(x:ℤ)) (by omega) (by omega) p q ex ex5 (by exact_mod_cast d)
  have cases:=odd_support vn vx ov ue zero
  have vp:0<u:=by obtain ⟨b,hb⟩:=ou;omega
  have rr:6≤r:=by by_contra! small;interval_cases r <;> norm_num at d <;> omega
  obtain ⟨k,z,oz,xz⟩:=Nat.exists_eq_two_pow_mul_odd (by omega:x-1≠0)
  have xx:(x:ℤ)-1=(2:ℤ)^k*z:=by rw[←X];exact_mod_cast xz
  have NN:(64:ℕ)∣n:= (show (64:ℕ)∣2^a by exact_mod_cast (pow_dvd_pow 2 big)).trans ⟨u,hn⟩
  have XX:(64:ℤ)∣(x:ℤ)-1:=(show (64:ℤ)∣(2:ℤ)^r by exact_mod_cast (pow_dvd_pow 2 rr)).trans ex
  have aa:=lift_resonance N (by exact_mod_cast ou) xx (by exact_mod_cast oz) (by exact_mod_cast NN) XX zero
  apply base_obstruction k u cases _ zero
  calc
    4*(n:ℤ)=((2:ℤ)^(a+2))*u:=by rw[N,pow_add];ring
    _=(u:ℤ)*16^k:=by rw[aa,pow_mul];ring

theorem lower_r {u r:ℕ} (ou:Odd u) (d:2592*u≤2^r) : 6≤r:=by
  have p:0<u:=by obtain ⟨b,hb⟩:=ou;omega
  by_contra! h;interval_cases r <;> norm_num at d <;> omega

theorem original_positive {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j-1) (h:(2:ℕ)^(a+r)∣(j-1)^5) (d:2592*u≤2^r) : Good n 3 j:=by
  by_cases sm:a≤r
  · exact Windmill.CubicUnitSuffix.original hn ou hj hh ((pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide))))
  by_contra bad
  obtain ⟨e,v,e13,ev,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have vu:v∣u:=⟨e,by rw[ev];ring⟩
  have ur:u=v ∨ u=3*v:=by rcases e13 with z|z <;>simp_all
  obtain ⟨p,q⟩:=original_rows hj hh bad
  exact fixed_column hn ou ov (vu.trans du) dj ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) p q (by have :=lower_r ou d;omega) s h d

theorem mirror_power {n b D H u:ℤ} (dn:D∣n) (db:D∣b) (hn:n=H*u) (hb:H*D∣b^5) :
    D∣n-b ∧ H*D∣(n-b)^5:=by
  refine ⟨dvd_sub dn db,?_⟩
  obtain ⟨c,hc⟩:=dn;obtain ⟨e,he⟩:=db;obtain ⟨w,hw⟩:=hb
  let l:=D^3*((c-e)^4-(c-e)^3*e+(c-e)^2*e^2-(c-e)*e^3+e^4)
  have rel:(n-b)^5= -b^5+n*D*l:=by unfold l;rw[hc,he];ring
  exact ⟨-w+u*l,by rw[rel,hw,hn];ring⟩

theorem original_negative {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j+1) (h:(2:ℕ)^(a+r)∣(j+1)^5) (d:2592*u≤2^r) : Good n 3 j:=by
  by_cases sm:a≤r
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
  have dn:(2:ℕ)^r∣n:=(pow_dvd_pow 2 (show r≤a by omega)).trans ⟨u,hn⟩
  have ii:((2:ℤ)^a*(2:ℤ)^r)∣((j:ℤ)+1)^5:=by rw[←pow_add];exact_mod_cast h
  obtain ⟨D,P⟩:=mirror_power (show (2:ℤ)^r∣n by exact_mod_cast dn)
    (show (2:ℤ)^r∣(j:ℤ)+1 by exact_mod_cast s) (show (n:ℤ)=(2:ℤ)^a*u by exact_mod_cast hn) ii
  rw[←X1] at D P
  rw[←pow_add] at P
  rw[←X] at pp qq
  exact fixed_column hn ou ov (vu.trans du) (Nat.dvd_sub (vu.trans du) dj) ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) pp qq (by have :=lower_r ou d;omega) (by exact_mod_cast D)
    (by exact_mod_cast P) d

#print axioms original_positive
#print axioms original_negative
#print axioms lift_resonance
#print axioms fixed_column
#print axioms membership
#print axioms base_obstruction
end Windmill.CubicFifthContact
