import CubicAuxiliaryJets
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

set_option autoImplicit false
namespace Windmill.CubicOppositeSextic
open Windmill699
open Windmill.CubicAuxiliaryJets
def Q (n t : ℤ) : ℤ := 4*t^3-2*n*(n-1)*t^2+n*(n-1)^2*(n-2)*t
def P (n j : ℤ) : ℤ := Q n (j*(n-j))
def Φ (n z : ℤ) : ℤ := z^3-2*n*(n-1)*z^2+4*n*(n-1)^2*(n-2)*z

theorem three_sections (n j : ℤ) : P n j =
  val n j .g120 + val n j .g201 - 6*val n j .g210 := by
  unfold P Q val L; simp only [Bool.false_eq_true, if_false, if_true];ring
theorem opposite_mod_row (n j : ℤ) : P n j ≡ -4*j^6 [ZMOD n] := by
  apply Int.modEq_iff_dvd.mpr
  refine ⟨-(4*(j:ℤ)^3*n^2-12*j^4*n+12*j^5-2*(n-1)*j^2*(n-j)^2+(n-1)^2*(n-2)*j*(n-j)),?_⟩
  unfold P Q;ring

theorem integral {n j : ℕ} (hj:3<j) (hh:2*j≤n) (bad:¬Good n 3 j) :
  A n ∣ 432*P n j := by
  obtain ⟨hn₁,hn₂⟩ := original_rows hj hh bad
  obtain ⟨a,ha⟩:=row_divides hn₁ hn₂ .g120
  obtain ⟨b,hb⟩:=row_divides hn₁ hn₂ .g201
  obtain ⟨c,hc⟩:=row_divides hn₁ hn₂ .g210
  exact ⟨a+b-6*c,by rw [three_sections];linear_combination ha+hb-6*hc⟩

theorem phi_strict {n x y : ℤ} (hn:3<n) (hxy:x<y) : Φ n x<Φ n y := by
  let B:=y^2+x*y+x^2-2*n*(n-1)*(x+y)+4*n*(n-1)^2*(n-2)
  have id : 12*B=(3*(x+y)-4*n*(n-1))^2+3*(x-y)^2+32*n*(n-1)^2*(n-3) := by
    unfold B;ring
  have hn₁ : 0<n-1 := by omega
  have hn₃ : 0<n-3 := by omega
  have po:0<32*n*(n-1)^2*(n-3) := by positivity
  have hb : 0<B := by nlinarith only [id,sq_nonneg (3*(x+y)-4*n*(n-1)),sq_nonneg (x-y),po]
  have d:0<(y-x)*B:=mul_pos (by omega) hb
  unfold B at d;unfold Φ;nlinarith only [d]

theorem size {n j:ℤ} (hn:8≤n) (hj:0<j) (hh:2*j≤n) :
    0<P n j ∧ 16*P n j ≤ n^3*(n-2)^2*(3*n-2) := by
  have hc:0<n-j:=by omega
  have ht:0<4*(j*(n-j)):=by positivity
  have hu:4*(j*(n-j))≤n^2:=by nlinarith only [sq_nonneg (n-2*j)]
  have z:=phi_strict (n:=n) (x:=0) (by omega) ht
  have top:Φ n (4*(j*(n-j)))≤Φ n (n^2):=by
    rcases lt_or_eq_of_le hu with v|v
    · exact (phi_strict (by omega) v).le
    · rw [v]
  unfold Φ at z top;unfold P Q
  constructor <;> nlinarith only [z,top]

theorem column_factor {n j g h:ℤ} (hg:g∣n) (hj:g∣j) (hh:h∣n) (hv:h∣g^4) :
    g^2*h∣P n j := by
  obtain ⟨b,hb⟩:=hg
  obtain ⟨c,hc⟩:=hj
  let z:=c*(b-c)
  have ht : j*(n-j)=g^2*z := by rw [hb,hc];unfold z;ring
  obtain ⟨d,hd⟩:=hh
  obtain ⟨v,hv⟩:=hv
  refine ⟨4*v*z^3-2*d*(n-1)*g^2*z^2+d*(n-1)^2*(n-2)*z,?_⟩
  unfold P;rw [ht];unfold Q
  linear_combination 4*g^2*z^3*hv + (-2*(n-1)*g^4*z^2+(n-1)^2*(n-2)*g^2*z)*hd

theorem joined {n j g h:ℤ} (hf:4∣n) (hg:g∣n) (hj:g∣j) (hh:h∣n) (hv:h∣g^4)
    (hi:A n∣432*P n j) : A n*(g^2*h)∣1728*P n j := by
  obtain ⟨m,hm⟩:=hf
  let B:=(n-1)^3*(2*m-1)^2
  have fa:A n=4*B := by unfold A B; rw [hm];ring
  have c₁:IsCoprime n (n-1):=⟨1,-1,by ring⟩
  have c₂:IsCoprime n (2*m-1):=⟨m,-(2*m+1),by rw [hm];ring⟩
  have cb:IsCoprime n B:=c₁.pow_right.mul_right c₂.pow_right
  have D:g^2*h∣n^3 := by
    simpa [pow_succ] using (mul_dvd_mul (pow_dvd_pow_of_dvd hg 2) hh)
  have cop:IsCoprime (g^2*h) B:=cb.pow_left.of_isCoprime_of_dvd_left D
  have hc:g^2*h∣432*P n j :=dvd_mul_of_dvd_right (column_factor hg hj hh hv) 432
  have hb:B∣432*P n j:=dvd_trans (⟨4,by rw [fa];ring⟩:B∣A n) hi
  obtain ⟨w,hw⟩:=cop.mul_dvd hc hb
  exact ⟨w,by rw [fa];linear_combination 4*hw⟩

theorem easy_bound {n:ℤ} (hn:8≤n) : 108*n^2*(3*n-2) ≤ 512*(n-1)^3 := by
  have u:0≤n-8:=by omega
  have p:0≤188*(n-8)^3+3192*(n-8)^2+16512*(n-8)+23552:=by positivity
  nlinarith only [p]

/-- This is stated on the actual original pair, without assuming that an
external curve theorem is formalized or a prime witness is available. -/
theorem original_height {n j:ℕ} (hj:3<j) (hh:2*j≤n) (bad:¬Good n 3 j) :
    (n.gcd j)^2*(n.gcd ((n.gcd j)^4)) ≤ 512*n := by
  set g:=n.gcd j
  set h:=n.gcd (g^4)
  have hn:8≤n:=by omega
  have hn':(8:ℤ)≤n:=by exact_mod_cast hn
  have hf:=cubic_bad_four bad hj (by omega)
  have c:=joined (n:=(n:ℤ)) (j:=(j:ℤ)) (g:=(g:ℤ)) (h:=(h:ℤ))
    (by exact_mod_cast hf) (by exact_mod_cast Nat.gcd_dvd_left n j)
    (by exact_mod_cast Nat.gcd_dvd_right n j)
    (by exact_mod_cast Nat.gcd_dvd_left n (g^4))
    (by exact_mod_cast Nat.gcd_dvd_right n (g^4)) (integral hj hh bad)
  have ⟨pos,bd⟩:=size (j:=(j:ℤ)) hn' (by exact_mod_cast (show 0<j by omega)) (by exact_mod_cast hh)
  have h₁:0<(n:ℤ)-1:=by omega
  have h₂:0<(n:ℤ)-2:=by omega
  have hA:0<A n:=by unfold A;positivity
  have L:=Int.le_of_dvd (show 0<1728*P n j by positivity) c
  have top:1728*P n j≤A n*(512*n):=by
    calc
      _=108*(16*P n j):=by ring
      _≤108*((n:ℤ)^3*(n-2)^2*(3*n-2)):=by nlinarith only [bd]
      _≤A n*(512*n):=by
        have v:=mul_nonneg (show 0≤(n:ℤ)*(n-2)^2 by positivity)
          (sub_nonneg.mpr (easy_bound hn'))
        unfold A;nlinarith only [v]
  have R: (g:ℤ)^2*h≤512*n:=le_of_mul_le_mul_left (L.trans top) hA
  exact_mod_cast R

#print axioms three_sections
#print axioms opposite_mod_row
#print axioms integral
#print axioms size
#print axioms column_factor
#print axioms joined
#print axioms original_height
end Windmill.CubicOppositeSextic
