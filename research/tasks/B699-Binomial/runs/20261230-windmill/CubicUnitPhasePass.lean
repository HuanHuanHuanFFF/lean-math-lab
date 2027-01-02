import CubicUnitPhase
set_option autoImplicit false
namespace Windmill.CubicUnitPhasePass
open Windmill699 Windmill.CubicAuxiliaryJets Windmill.CubicExactBinaryEnd Windmill.CubicFifthContact

def Miss (a r u:ℕ):Prop:= ∀ z:ℤ, -(2592*(u:ℤ))<(2:ℤ)^r*z → (2:ℤ)^r*z<2592*(u:ℤ) →
                              ¬(u:ℤ)∣(2:ℤ)^(a+r)*z-540

theorem miss_fixed {n x a r u v:ℕ} (hn:n=2^a*u) (ou:Odd u) (_ov:Odd v) (vn:v∣n) (vx:v∣x)
    (ue:u=v ∨ u=3*v) (xa:4≤x) (xb:x+4≤n) (row:4∣n)
    (p:(n:ℤ)-1∣3*(x:ℤ)*(x-1)) (q:(n:ℤ)-2∣12*(x:ℤ)*(x-1)*(x-2))
    (s:(2:ℕ)^r∣x-1) (sh:(2:ℕ)^(a+r)∣(x-1)^5) (not3:¬3∣u) (clear:Miss a r u):False:=by
  have V:u=v:=ue.resolve_right (fun h=>not3 ⟨v,h⟩)
  subst v
  obtain ⟨m,hm⟩:=row
  have N:(n:ℤ)=(2:ℤ)^a*u:=by exact_mod_cast hn
  have M:(n:ℤ)=4*m:=by exact_mod_cast hm
  have X:((x-1:ℕ):ℤ)=(x:ℤ)-1:=Nat.cast_sub (by omega)
  have ex:(2:ℤ)^r∣(x:ℤ)-1:=by rw[←X];exact_mod_cast s
  have ex5:(2:ℤ)^r*2^a∣((x:ℤ)-1)^5:=by
    have h:(2:ℤ)^(a+r)∣((x-1:ℕ):ℤ)^5:=by exact_mod_cast sh
    simpa [X,pow_add,mul_comm] using h
  obtain ⟨z,l,lo,hi⟩:=Windmill.CubicUnitPhase.level a r rfl rfl N M (x:=(x:ℤ)) (by omega) (by omega) p q ex ex5
  have ph:=Windmill.CubicUnitPhase.phase M (v:=(u:ℤ)) (by exact_mod_cast ou) (by exact_mod_cast vn) (by exact_mod_cast vx) l
  exact clear z lo hi (by simpa [pow_add,mul_comm] using ph)

theorem original_positive {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j-1) (h:(2:ℕ)^(a+r)∣(j-1)^5) (not3:¬3∣u) (clear:Miss a r u) : Good n 3 j:=by
  by_cases sm:a≤r
  · exact Windmill.CubicUnitSuffix.original hn ou hj hh ((pow_dvd_pow 2 sm).trans (s.trans (dvd_pow_self _ (by decide))))
  by_contra bad
  obtain ⟨e,v,e13,ev,ov,dj⟩:=odd_column (by omega) hj (⟨2^a,by rw[hn];ring⟩:u∣n) ou bad
  have du:u∣n:=⟨2^a,by rw[hn];ring⟩
  have vu:v∣u:=⟨e,by rw[ev];ring⟩
  have ur:u=v ∨ u=3*v:=by rcases e13 with z|z <;>simp_all
  obtain ⟨p,q⟩:=original_rows hj hh bad
  exact miss_fixed hn ou ov (vu.trans du) dj ur (by omega) (by omega)
    (cubic_bad_four bad hj (by omega)) p q s h not3 clear


theorem original_negative {n j a r u:ℕ} (hn:n=2^a*u) (ou:Odd u) (hj:3<j) (hh:2*j≤n)
    (s:(2:ℕ)^r∣j+1) (h:(2:ℕ)^(a+r)∣(j+1)^5) (not3:¬3∣u) (clear:Miss a r u) : Good n 3 j:=by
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
    (by exact_mod_cast P) not3 clear


/-- One orbit of the odd part 5^5: this Boolean tests only 49 explicit possible levels. -/
def wins (k:ℕ):Bool:=(List.range 49).all (fun w=>decide (((2:ZMod 625)^(k+16))*((w:ZMod 625)-24)≠108))

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem count500 : ((List.range 500).filter wins).length=460:=by decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem clear500 {a:ℕ} (ok:wins (a%500)=true):Miss a 16 3125:=by
  intro z lo hi sub
  obtain ⟨b,hb⟩:=sub
  have p:(5:ℤ)∣(2:ℤ)^(a+16)*z:=⟨108+625*b,by push_cast at hb;linear_combination hb⟩
  have cp:IsCoprime (5:ℤ) 2:=⟨1,-2,by decide⟩
  obtain ⟨w,hw⟩:=cp.pow_right.dvd_of_dvd_mul_left p
  have rel:(2:ℤ)^(a+16)*w-108=625*b:=by
    rw[hw] at hb;push_cast at hb;nlinarith only [hb]
  have mod:((2:ZMod 625)^(a+16))*(w:ZMod 625)=108:=by
    have h:=congrArg (fun z:ℤ=>(z:ZMod 625)) rel
    push_cast at h
    have zero: (625:ZMod 625)=0:=by decide
    rw[zero,zero_mul] at h
    exact sub_eq_zero.mp h
  have period:(2:ZMod 625)^500=1:=by decide
  have red:(2:ZMod 625)^a=2^(a%500):=by
    calc
      _=(2:ZMod 625)^(a%500+500*(a/500)):=by rw[Nat.mod_add_div]
      _=_:=by rw[pow_add,pow_mul,period,one_pow,mul_one]
  have full:(2:ZMod 625)^(a+16)=2^(a%500+16):=by rw[pow_add,pow_add,red]
  have zlo: -24≤w:=by norm_num at lo;omega
  have zhi: w≤24:=by norm_num at hi;omega
  let t:ℕ:=(w+24).toNat
  have tt:t<49:=by dsimp[t];omega
  have ti:(t:ℤ)-24=w:=by dsimp[t];omega
  have tz:(t:ZMod 625)-24=(w:ZMod 625):=by exact_mod_cast (congrArg (fun z:ℤ=>(z:ZMod 625)) ti)
  unfold wins at ok
  have all:=List.all_eq_true.mp ok t (List.mem_range.mpr tt)
  have ne:((2:ZMod 625)^(a%500+16))*((t:ZMod 625)-24)≠108:=of_decide_eq_true all
  apply ne
  calc
    _=((2:ZMod 625)^(a%500+16))*(w:ZMod 625):=congrArg (fun y:ZMod 625=>((2:ZMod 625)^(a%500+16))*y) tz
    _=((2:ZMod 625)^(a+16))*(w:ZMod 625):=congrArg (fun y:ZMod 625=>y*(w:ZMod 625)) full.symm
    _=108:=mod

theorem original500 {n j a:ℕ} (hn:n=2^a*3125) (hj:3<j) (hh:2*j≤n) (win:wins (a%500)=true)
    (suffix:(2^16∣j-1 ∧ 2^(a+16)∣(j-1)^5) ∨ (2^16∣j+1 ∧ 2^(a+16)∣(j+1)^5)) :
    Good n 3 j:=by
  rcases suffix with ⟨s,h⟩|⟨s,h⟩
  · exact original_positive hn (by decide) hj hh s h (by decide) (clear500 win)
  · exact original_negative hn (by decide) hj hh s h (by decide) (clear500 win)

#print axioms count500
#print axioms original500
#print axioms original_positive
#print axioms original_negative
end Windmill.CubicUnitPhasePass
