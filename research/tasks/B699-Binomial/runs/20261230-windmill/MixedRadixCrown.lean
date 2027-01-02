import PascalThreeRowCrown
import ThirdDepthRetention
set_option autoImplicit false
namespace Windmill.MixedRadixCrowns
open Windmill.ThreeColors

/-- Exact ternary Pascal support on the product of two consecutive blocks. -/
theorem ternary_blocks (k U V r s : ℕ) (hr:r<3^k) (hs:s<3^k) :
    nz (3^k*U+r) (3^k*V+s) = nz U V * nz r s := by
  induction k generalizing U V r s with
  | zero =>
    have rr : r=0 := by simpa using hr
    have ss : s=0 := by simpa using hs
    simp [rr,ss,nz]
  | succ k ih =>
    rw [pow_succ'] at hr hs ⊢
    have split (W t : ℕ) : 3*3^k*W+t=3*(3^k*W+t/3)+t%3 := by
      rw [Nat.mul_assoc,Nat.mul_add];omega
    have strip := nz_digit (3^k*U+r/3) (3^k*V+s/3) (r%3) (s%3) (by omega) (by omega)
    have low := nz_digit (r/3) (s/3) (r%3) (s%3) (by omega) (by omega)
    rw [←split,←split] at strip
    rw [show 3*(r/3)+r%3=r by omega,show 3*(s/3)+s%3=s by omega] at low
    rw [strip,low,ih U V (r/3) (s/3) (by omega) (by omega)]
    split_ifs <;> simp

/-- To eliminate a whole interior half-row it suffices to eliminate the quinary
mask on the few full closed intervals selected by the upper ternary mask. -/
theorem cover_interior (h U r : ℕ) (hr:r<3^h)
    (quinary: ∀ V s, 0<V → 2*V≤U → s≤r → 2*(3^h*V+s)≤3^h*U+r →
                 nz U V=1 → 5∣(3^h*U+r).choose (3^h*V+s)) :
    ∀ j, r<j → 2*j≤3^h*U+r →
       3∣(3^h*U+r).choose j ∨ 5∣(3^h*U+r).choose j := by
  intro j lo hi
  by_cases three : 3∣(3^h*U+r).choose j
  · exact Or.inl three
  right
  let V:=j/(3^h); let s:=j%(3^h)
  have p : 0<3^h := by positivity
  have js : 3^h*V+s=j := Nat.div_add_mod _ _
  have sm : s<3^h := Nat.mod_lt _ p
  have one : nz (3^h*U+r) j = 1 := by
    unfold nz
    exact if_neg (fun z =>three (Nat.dvd_of_mod_eq_zero z))
  have blocks := ternary_blocks h U V r s hr sm
  rw [js,one] at blocks
  have both : nz U V=1 ∧ nz r s=1 := by
    have bit (a b : ℕ) : nz a b=0 ∨ nz a b=1 := by unfold nz;split_ifs <;> simp
    rcases bit U V with v|v
    · rw [v,zero_mul] at blocks;omega
    · rw [v,one_mul] at blocks;exact ⟨v,blocks.symm⟩
  have sr : s≤r := by
    by_contra! bad
    simp [nz, Nat.choose_eq_zero_of_lt bad] at both
  have vl : 0<V :=by
    by_cases v0 : V=0
    · rw [v0,Nat.mul_zero,Nat.zero_add] at js; omega
    · exact Nat.pos_of_ne_zero v0
  have vh : 2*V≤U :=by
    by_contra! bad
    have m:=Nat.mul_le_mul_left (3^h) (show U+1≤2*V by omega)
    rw [Nat.mul_add,Nat.mul_one,show 3^h*(2*V)=2*(3^h*V) by ring] at m
    omega
  simpa [js] using quinary V s vl vh sr (by omega) both.1


/-- A whole low-digit interval can be certified by one prescribed borrow. -/
theorem five_interval (n a s r e : ℕ) (he:0<e) (hj:a+s≤n) (hs:s≤r)
    (lt:n%5^e<a%5^e) (nw:a%5^e+r<5^e) : 5∣n.choose (a+s) := by
  let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
  have low : (a+s)%5^e=a%5^e+s := by
    rw [Nat.add_mod,Nat.mod_eq_of_lt (show s<5^e by omega),
        Nat.mod_eq_of_lt (show a%5^e+s<5^e by omega)]
  have br : ThirdDepth.borrow 5 n (a+s) e :=by
    unfold ThirdDepth.borrow;rw [low];omega
  apply dvd_of_one_le_padicValNat
  rw [padicValNat_choose (p:=5) hj (by omega : Nat.log 5 n<Nat.log 5 n+e+1)]
  apply Finset.card_pos.mpr
  exact ⟨e,Finset.mem_filter.mpr ⟨Finset.mem_Ico.mpr ⟨he,by omega⟩,
    (ThirdDepth.residue_borrow 5 n (a+s) e (Or.inr rfl) hj).mpr br⟩⟩

/-- A concrete 101-bit example whose interior certificate uses only fixed 3 and 5. -/
abbrev E : ℕ := 1780428651433834238154398236672
abbrev R : ℕ := 3874753690554032042230

theorem interior_E (j:ℕ) (lo:R<j) (hi:2*j≤E) :
    3∣E.choose j ∨ 5∣E.choose j := by
  have e : (3:ℕ)^61*14+R=E := by decide
  rw [←e] at hi ⊢
  apply cover_interior 61 14 R (by decide) _ j lo hi
  intro V s hV h2 hs upper nzV
  have vsmall:V≤5:=by
    have hv:V≤7:=by omega
    by_contra! h
    have labels:V=6 ∨ V=7 :=by omega
    rcases labels with rfl|rfl <;> revert nzV <;> decide
  rw [e] at upper ⊢
  apply five_interval E (3^61*V) s R 36 (by decide) (by omega) hs
  · interval_cases V <;> decide
  · interval_cases V <;> decide

/-- Public endpoint input is an explicit hypothesis, not a new axiom
or a claim that a different project's toolchain was replayed. -/
theorem row_E_from_lee
   (lee:∀ j, 3<j → 2*j≤E →
      (∀ p:ℕ,p.Prime → p∣Nat.gcd (E.choose 3) (E.choose j) → p=2) →
          (E-2)*(E-1)^2<18*j^2*(j-1)^2)
   (j:ℕ) (lo:3<j) (hi:2*j≤E) :
       ∃ p:ℕ, p.Prime ∧ 3≤p ∧ p∣E.choose 3 ∧ p∣E.choose j := by
  by_cases large:R<j
  · have three : 3∣E.choose 3 :=by
      have := fixed_col (E/9) (E%9) (by decide)
      rw [show 9*(E/9)+E%9=E by decide,if_pos (by decide : E%9<3)] at this
      apply Nat.dvd_of_mod_eq_zero
      unfold nz at this;split_ifs at this with d; omega
    have five : 5∣E.choose 3 :=by
      exact five_interval E 3 0 0 1 (by decide) (by decide) (by decide) (by decide) (by decide)
    rcases interior_E j large hi with h|h
    · exact ⟨3,by decide,by decide,three,h⟩
    · exact ⟨5,by decide,by decide,five,h⟩
  · by_contra! no
    have small (p:ℕ) (hp:p.Prime) (d:p ∣ Nat.gcd (E.choose 3) (E.choose j)) : p=2 :=by
      obtain ⟨d₁,d₂⟩:=Nat.dvd_gcd_iff.mp d
      by_cases ge:3≤p
      · exact False.elim (no p hp ge d₁ d₂)
      · have := hp.two_le;omega
    have b:=lee j lo hi small
    have comp:18*j^2*(j-1)^2≤18*R^2*(R-1)^2:=by gcongr <;> omega
    have v:18*R^2*(R-1)^2≤(E-2)*(E-1)^2:=by decide
    omega

#print axioms five_interval
#print axioms interior_E
#print axioms row_E_from_lee

#print axioms ternary_blocks
#print axioms cover_interior
end Windmill.MixedRadixCrowns