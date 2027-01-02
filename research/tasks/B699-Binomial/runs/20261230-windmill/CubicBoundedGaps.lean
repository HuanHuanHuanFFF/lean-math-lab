import CubicUnitPhase
set_option autoImplicit false
namespace Windmill.CubicBoundedGaps
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd Windmill.CubicFifthContact
def Miss (a r u:ℕ):Prop:= ∀ z:ℤ, -(2592*(u:ℤ))<(2:ℤ)^r*z → (2:ℤ)^r*z<2592*(u:ℤ) →
                              ¬(u:ℤ)∣3*((2:ℤ)^(a+r)*z-540)

theorem miss_fixed {n x a r u v:ℕ} (hn:n=2^a*u) (_ou:Odd u) (_ov:Odd v) (vn:v∣n) (vx:v∣x)
    (ue:u=v ∨ u=3*v) (xa:4≤x) (xb:x+4≤n) (row:4∣n)
    (p:(n:ℤ)-1∣3*(x:ℤ)*(x-1)) (q:(n:ℤ)-2∣12*(x:ℤ)*(x-1)*(x-2))
    (s:(2:ℕ)^r∣x-1) (sh:(2:ℕ)^(a+r)∣(x-1)^5) (clear:Miss a r u):False:=by
  obtain ⟨m,hm⟩:=row
  have N:(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have M:(n:ℤ)=4*m:=by exact_mod_cast hm
  have X:((x-1:ℕ):ℤ)=(x:ℤ)-1:=Nat.cast_sub (by omega)
  have ex:(2:ℤ)^r∣(x:ℤ)-1:=by rw[←X];exact_mod_cast s
  have ex5:(2:ℤ)^r*2^a∣((x:ℤ)-1)^5:=by
    have h:(2:ℤ)^(a+r)∣((x-1:ℕ):ℤ)^5:=by exact_mod_cast sh
    simpa [X,pow_add,mul_comm] using h
  obtain ⟨z,l,lo,hi⟩:=Windmill.CubicUnitPhase.level a r rfl rfl N M (x:=(x:ℤ)) (by omega) (by omega) p q ex ex5
  have ph:=Windmill.CubicUnitPhase.phase M (v:=(v:ℤ)) (by exact_mod_cast _ov) (by exact_mod_cast vn) (by exact_mod_cast vx) l
  obtain ⟨l,hl⟩:=ph
  apply clear z lo hi
  rw[pow_add,mul_comm ((2:ℤ)^a),hl]
  rcases ue with h|h
  · exact ⟨3*l,by rw[h];ring⟩
  · exact ⟨l,by rw[h];push_cast;ring⟩

theorem original_positive {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j-1) (h:(2:ℕ)^(a+r)∣(j-1)^5) (clear:Miss a r u) : Good n 3 j:=by
  by_cases sm:a≤r
  · exact Windmill.CubicUnitSuffix.original hn ou hj hh ((pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide))))
  by_contra bad
  obtain ⟨e,v,e13,ev,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have vu:v∣u:=⟨e,by rw[ev];ring⟩
  have ur:u=v ∨ u=3*v:=by rcases e13 with z|z <;>simp_all
  obtain ⟨p,q⟩:=original_rows hj hh bad
  exact miss_fixed hn ou ov (vu.trans du) dj ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) p q s h clear


theorem original_negative {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j+1) (h:(2:ℕ)^(a+r)∣(j+1)^5) (clear:Miss a r u) : Good n 3 j:=by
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
  obtain ⟨D,P⟩:=Windmill.CubicFifthContact.mirror_power (show (2:ℤ)^r∣n by exact_mod_cast dn)
    (show (2:ℤ)^r∣(j:ℤ)+1 by exact_mod_cast s) (show (n:ℤ)=(2:ℤ)^a*u by exact_mod_cast hn) ii
  rw[←X1] at D P
  rw[←pow_add] at P
  rw[←X] at pp qq
  exact miss_fixed hn ou ov (vu.trans du) (Nat.dvd_sub (vu.trans du) dj) ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) pp qq (by exact_mod_cast D)
    (by exact_mod_cast P) clear



def Cover (a u:ℕ):Prop:=∀j:ℕ,3<j → 2*j≤2^a*u →
    ((2^23∣j-1 ∧ 2^(a+23)∣(j-1)^5) ∨ (2^23∣j+1 ∧ 2^(a+23)∣(j+1)^5)) → Good (2^a*u) 3 j

private theorem cover_miss {a u:ℕ} (ou:Odd u) (h:Miss a 23 u):Cover a u:=by
  intro j hj hh s
  rcases s with ⟨z,w⟩|⟨z,w⟩
  · exact original_positive rfl ou hj hh z w h
  · exact original_negative rfl ou hj hh z w h

theorem bounded_gap {b L u:ℕ} (ou:Odd u) (width:2592*u≤2^23*2^L) :
    ∃ t≤L, Cover (b+t) u:=by
  by_cases small:2592*u≤2^23
  · refine ⟨0,Nat.zero_le _,?_⟩;intro j hj hh s
    rcases s with ⟨z,w⟩|⟨z,w⟩
    · exact Windmill.CubicFifthContact.original_positive rfl ou hj hh z w small
    · exact Windmill.CubicFifthContact.original_negative rfl ou hj hh z w small
  by_contra! all
  have av:∀t:ℕ,∃z:ℤ,t≤L → (-(2592*(u:ℤ))<8388608*z ∧ 8388608*z<2592*(u:ℤ) ∧
                       (u:ℤ)∣3*((2:ℤ)^(b+t+23)*z-540)):=by
    intro t
    by_cases h:t≤L
    · have neg:¬Miss (b+t) 23 u:=fun miss=>all t h (cover_miss ou miss)
      unfold Miss at neg
      push Not at neg
      obtain ⟨z,d,e,f⟩:=neg
      exact ⟨z,fun _=>⟨by simpa using d,by simpa using e,f⟩⟩
    · exact ⟨0,fun c=>False.elim (h c)⟩
  choose z hz using av
  have uz:(0:ℤ)<u:=by obtain ⟨l,hl⟩:=ou;omega
  have cp:IsCoprime (u:ℤ) 2:=by
    obtain ⟨l,hl⟩:=ou;exact ⟨1,-(l:ℤ),by rw[hl];push_cast;ring⟩
  have chain (t:ℕ) (tl:t<L) : z t=2*z (t+1):=by
    obtain ⟨lo,hi,p⟩:=hz t (by omega)
    obtain ⟨ll,hh,q⟩:=hz (t+1) (by omega)
    obtain ⟨d,dd⟩:=p;obtain ⟨e,ee⟩:=q
    rw[show b+(t+1)+23=b+t+23+1 by omega,pow_succ] at ee
    have dv:(u:ℤ)∣(2:ℤ)^(b+t+23)*(3*(z t-2*z (t+1))):=
      ⟨d-e,by linear_combination dd-ee⟩
    have r:=cp.pow_right.dvd_of_dvd_mul_left dv
    by_cases sg:0≤3*(z t-2*z (t+1))
    · have :=Int.eq_zero_of_dvd_of_nonneg_of_lt sg (show 3*(z t-2*z (t+1))<(u:ℤ) by omega) r
      omega
    · have :=Int.eq_zero_of_dvd_of_nonneg_of_lt (show 0≤-(3*(z t-2*z (t+1))) by omega)
            (show -(3*(z t-2*z (t+1)))<(u:ℤ) by omega) (dvd_neg.mpr r)
      omega
  have serial:∀ t≤L, z 0=(2:ℤ)^t*z t :=by
    intro t;induction t with
    | zero=>simp
    | succ k ih=>
      intro kl
      calc
        _=(2:ℤ)^k*z k:=ih (by omega)
        _=_:=by rw[chain k (by omega),pow_succ];ring
  obtain ⟨lo,hi,_⟩:=hz 0 (Nat.zero_le _)
  have nzero:z L≠0:=by
    intro zero
    have d:=(hz L (le_refl _)).2.2
    rw[zero] at d;norm_num at d small
    have z':(u:ℤ)∣1620:=d
    have :=Int.le_of_dvd (by decide) z';omega
  have ww:2592*(u:ℤ)≤8388608*(2:ℤ)^L:=by exact_mod_cast width
  rw[serial L (le_refl _)] at lo hi
  have pp:0<(2:ℤ)^L:=by positivity
  rcases lt_or_gt_of_ne nzero with neg|pos
  · have h:=mul_le_mul_of_nonneg_left (show z L≤-1 by omega) pp.le
    nlinarith only [lo,h,ww]
  · have h:=mul_le_mul_of_nonneg_left (show 1≤z L by omega) pp.le
    nlinarith only [hi,h,ww]

/-- Sharpness of the level-screen inference, not a row of counterexamples. -/
theorem compatible_run (B u L:ℕ) (lB:L≤B+1)
    (tiny:(2:ℤ)^23*2^(L-1)<2592*(u:ℤ)) (aligned:(u:ℤ)∣(2:ℤ)^(B+23)-540) :
    ∀ h<L, ∃ z:ℤ, 0<z ∧ (2:ℤ)^23*z<2592*u ∧ (u:ℤ)∣(2:ℤ)^(B-h+23)*z-540:=by
  intro h hh
  refine ⟨2^h,by positivity,?_,?_⟩
  · exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left
       (pow_le_pow_right₀ (by decide:1≤(2:ℤ)) (show h≤L-1 by omega)) (by positivity)) tiny
  · rw[←pow_add,show B-h+23+h=B+23 by omega];exact aligned

#print axioms bounded_gap
#print axioms compatible_run
end Windmill.CubicBoundedGaps
