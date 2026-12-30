import SymmetricStrip
import SlopePacket

namespace Windmill699

def detProduct (a b t : ℕ) : ℕ := ∏ r ∈ Finset.range (t+1), absDiff (a*t) (b*r)

theorem forms_exact {n j a b t : ℕ} (hrel : b*j=a*n) (htj : t ≤ j) (htn : t ≤ n) :
    formsProd a b n j t = detProduct a b t := by
  apply Finset.prod_congr rfl
  intro r hr
  have hrt := Nat.le_of_lt_succ (Finset.mem_range.mp hr)
  have hbr := Nat.mul_le_mul_left b (hrt.trans htj)
  have hat := Nat.mul_le_mul_left a htn
  unfold form absDiff
  rw [Nat.mul_sub,Nat.mul_sub,hrel] at *
  omega

/-- The shift coprime to 6 has no small prime contribution at i=5. -/
theorem pure_five {n j a b t : ℕ} (hbad : ¬Good n 5 j) (hij : 5 < j) (hjn : j ≤ n)
    (ht : t < 5) (hrel : b*j=a*n) (hclean : (n-t).Coprime 6) :
    n-t ∣ 5*detProduct a b t := by
  have hT : Tame 4 (n-t) := by
    intro p hp hp4 ho
    obtain ⟨e,he,hd⟩ := ho
    have he0 : e≠0 := by rintro rfl; simp at he
    have hp6 : p ∣ 6 := by
      interval_cases p <;> first | decide | exact absurd hp (by decide)
    have hp1 := Nat.dvd_gcd ((dvd_pow_self p he0).trans hd) hp6
    rw [hclean] at hp1
    exact (not_lt_of_ge (Nat.le_of_dvd Nat.zero_lt_one hp1)) hp.one_lt
  have hrow := affine_row_dvd (a:=a) (b:=b) hbad hij hjn ht hT
  rw [forms_exact hrel (by omega) (by omega)] at hrow
  have hC : edgeCost 5 * smallLCM (5-1)=60 := by decide
  rw [hC,show 60*detProduct a b t=12*(5*detProduct a b t) by ring] at hrow
  have h12 : (n-t).Coprime 12 := (hclean.pow_right 2).of_dvd_right (by decide : 12∣6^2)
  exact h12.dvd_of_dvd_mul_left hrow

def testShifts (n j a b : ℕ) : Bool :=
  [1,2,3,4].any (fun t ↦ decide ((n-t).Coprime 6 ∧ ¬n-t ∣ 5*detProduct a b t))

theorem testShifts_sound {n j a b : ℕ} (hij : 5 < j) (hjn : j ≤ n) (hrel : b*j=a*n)
    (hcheck : testShifts n j a b=true) : Good n 5 j := by
  by_contra hbad
  simp only [testShifts,List.any_eq_true,decide_eq_true_eq] at hcheck
  obtain ⟨t,ht,hclean,hnod⟩ := hcheck
  have ht5 : t<5 := by
    simp only [List.mem_cons,List.not_mem_nil,or_false] at ht
    omega
  exact hnod (pure_five hbad hij hjn ht5 hrel hclean)

/-- This one small original triple is also listed in Plasma AI's index-five
row-zero table. Its prime is the allowed boundary p=i. -/
theorem small28 : Good 28 5 7 := ⟨5,by decide,by decide,by decide,by decide⟩

def reciprocalOK (b j : ℕ) : Bool :=
  decide (j ≤ 5 ∨ b < 2 ∨ (b*j=28 ∧ j=7)) || testShifts (b*j) j 1 b

theorem reciprocalOK_sound {b j : ℕ} (hb : 2 ≤ b) (hj : 5 < j)
    (hc : reciprocalOK b j=true) : Good (b*j) 5 j := by
  simp only [reciprocalOK,Bool.or_eq_true,decide_eq_true_eq] at hc
  rcases hc with (h|h|⟨h,h'⟩)|h
  · omega
  · omega
  · rw [h,h']; exact small28
  · exact testShifts_sound hj (Nat.le_mul_of_pos_left _ (by omega)) (by simp) h

/-- Positive integral hyperbola, split into a bounded coefficient and small
coordinate. This is just a completeness proof for a fixed finite certificate. -/
theorem curve_coordinates {x y t k : ℕ} (hx : 2 < x) (hxy : x ≤ y)
    (ht1 : 0 < t) (ht2 : t ≤ 2) (hk : 0 < k)
    (he : 60*(x+y-(t+1))=(x*y-t)*k) :
    k ≤ 60 ∧ x ≤ 120 ∧ 60 < k*x ∧
    60*(x-(t+1))+k*t=(k*x-60)*y := by
  have hs : t+1 ≤ x+y := by omega
  have hxm : t+1 ≤ x := by omega
  have hxpos : 0 < x := by omega
  have hypos : 0 < y := by omega
  have htp : t ≤ x*y := by
    have := Nat.le_mul_of_pos_right x hypos
    omega
  have he' := congrArg (fun v : ℕ ↦ (v:ℤ)) he
  simp only [Nat.cast_mul,Nat.cast_sub hs,Nat.cast_sub htp,Nat.cast_add,Nat.cast_one,
             Nat.cast_ofNat] at he'
  have hx' : (2:ℤ) < x := by exact_mod_cast hx
  have hxy' : (x:ℤ) ≤ y := by exact_mod_cast hxy
  have hk' : (0:ℤ) < k := by exact_mod_cast hk
  have ht1' : (0:ℤ) < t := by exact_mod_cast ht1
  have ht2' : (t:ℤ) ≤ 2 := by exact_mod_cast ht2
  have hos : (0:ℤ) < x+y-(t+1) := by omega
  have hp : (60-(k:ℤ)*t)*(x+y-(t+1))=k*(x-t)*(y-t) := by nlinarith only [he']
  have p1 : (0:ℤ) < x-t := by omega
  have p2 : (0:ℤ) < y-t := by omega
  have hkts : 0 < 60-(k:ℤ)*t := pos_of_mul_pos_left
    (hp ▸ mul_pos (mul_pos hk' p1) p2) hos.le
  have hkl : (k:ℤ) ≤ 60 := by nlinarith only [hkts,mul_nonneg hk'.le (show 0≤(t:ℤ)-1 by omega)]
  have hq : ((k:ℤ)*x-60)*(x+y-(t+1))=k*(x-1)*(x-t) := by nlinarith only [he']
  have hkv : 0 < (k:ℤ)*x-60 := pos_of_mul_pos_left
    (hq ▸ mul_pos (mul_pos hk' (show 0 < (x:ℤ)-1 by omega)) p1) hos.le
  have hf : (k:ℤ)*x*y ≤ 120*y := by nlinarith only [he',hxy',hkts,ht1']
  have hkv2 : (k:ℤ)*x ≤ 120 := le_of_mul_le_mul_right hf (by omega : (0:ℤ) < y)
  have hxl : (x:ℤ) ≤ 120 := by
    nlinarith only [hkv2,mul_nonneg (show 0≤(k:ℤ)-1 by omega) (show 0≤(x:ℤ) by omega)]
  have hkd : 60 ≤ k*x := by exact_mod_cast (show (60:ℤ) ≤ k*x by omega)
  refine ⟨by exact_mod_cast hkl,by exact_mod_cast hxl,
            by exact_mod_cast (show (60:ℤ) < k*x by omega),?_⟩
  zify [hxm,hkd]
  nlinarith only [he']

end Windmill699
