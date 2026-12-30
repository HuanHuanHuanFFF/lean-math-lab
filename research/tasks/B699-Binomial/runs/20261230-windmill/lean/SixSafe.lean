import DenGrid
import SlopePacket

namespace Windmill699

def SixSafe (x : ℕ) : Prop := x.gcd 1800=x.gcd 60
instance (x : ℕ) : Decidable (SixSafe x) := by unfold SixSafe; infer_instance

theorem six_congr {x y : ℕ} (hm : x ≡ y [MOD 1800]) :
    SixSafe x ↔ SixSafe y := by
  unfold SixSafe
  rw [hm.gcd_eq,(hm.of_dvd (by decide : 60 ∣ 1800)).gcd_eq]

theorem six_safe_tame {x : ℕ} (h : SixSafe x) : Tame 5 x := by
  have notd (w : ℕ) (he : w∣1800) (hn : ¬w∣60) : ¬w∣x := by
    intro hx
    have hd := Nat.dvd_gcd hx he
    change x.gcd 1800=x.gcd 60 at h
    rw [h] at hd
    exact hn (hd.trans (Nat.gcd_dvd_right x 60))
  intro p hp hs
  rintro ⟨e,he,hd⟩
  have hh : p=2 ∨ p=3 ∨ p=5 := by
    interval_cases p <;> first | decide | exact absurd hp (by decide)
  rcases hh with rfl|rfl|rfl
  · have ee : 3≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact notd 8 (by decide) (by decide) ((pow_dvd_pow 2 ee).trans hd)
  · have ee : 2≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact notd 9 (by decide) (by decide) ((pow_dvd_pow 3 ee).trans hd)
  · have ee : 2≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact notd 25 (by decide) (by decide) ((pow_dvd_pow 5 ee).trans hd)

def part6 (x : ℕ) := x / x.gcd 60
theorem part6_spec {x : ℕ} (hs : SixSafe x) :
    x.gcd 60*part6 x=x ∧ (part6 x).Coprime 60 := by
  refine ⟨Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _),?_⟩
  have hh := Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right x (by decide : 0<1800))
  change x.gcd 1800=x.gcd 60 at hs
  rw [hs] at hh
  have hd : 30∣1800/x.gcd 60 := by
    refine ⟨60/x.gcd 60,?_⟩
    exact Nat.mul_div_assoc 30 (Nat.gcd_dvd_right x 60)
  have cc : (part6 x).Coprime 30 := hh.of_dvd_right hd
  exact (cc.pow_right 2).of_dvd_right (by decide : 60∣30^2)

theorem part6_dvd_original (x : ℕ) : part6 x∣x :=
  Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)

theorem part6_divides {x W : ℕ} (hs : SixSafe x) (hd : x∣60*W) : part6 x∣W :=
  (part6_spec hs).2.dvd_of_dvd_mul_left ((part6_dvd_original x).trans hd)

theorem part6_separate {n t u : ℕ} (ht : t<u) (hu : u≤5) (hn : 5≤n)
    (hs : SixSafe (n-t)) : (part6 (n-t)).Coprime (part6 (n-u)) := by
  by_contra hh
  obtain ⟨p,hp,hx,hy⟩ := Nat.Prime.not_coprime_iff_dvd.mp hh
  have hd := Nat.dvd_sub (hx.trans (part6_dvd_original _)) (hy.trans (part6_dvd_original _))
  rw [show n-t-(n-u)=u-t by omega] at hd
  have hle := Nat.le_of_dvd (Nat.sub_pos_of_lt ht) hd
  have h60 : p ∣ 60 := by
    have : p≤5 := by omega
    interval_cases p <;> first | decide | exact absurd hp (by decide)
  have : p∣1 := (part6_spec hs).2 ▸ Nat.dvd_gcd hx h60
  exact (not_lt_of_ge (Nat.le_of_dvd (by decide : 0<1) this)) hp.one_lt

/-- Recombine three pairwise coprime entire rough parts. The bound on their
complement is computed for the chosen residue pattern, not assumed. -/
theorem three6_dvd {n t u v W : ℕ} (htu : t<u) (huv : u<v) (hv : v≤5)
    (hn : 5≤n) (hts : SixSafe (n-t)) (hus : SixSafe (n-u)) (hvs : SixSafe (n-v))
    (htw : n-t∣60*W) (huw : n-u∣60*W) (hvw : n-v∣60*W) :
    (n-t)*(n-u)*(n-v) ∣ (n-t).gcd 60 * (n-u).gcd 60 * (n-v).gcd 60 * W := by
  have h₁ := (part6_separate htu (huv.le.trans hv) hn hts).mul_dvd_of_dvd_of_dvd
    (part6_divides hts htw) (part6_divides hus huw)
  have hco := Nat.coprime_mul_iff_left.mpr
    ⟨part6_separate (htu.trans huv) hv hn hts,part6_separate huv hv hn hus⟩
  have hrd := hco.mul_dvd_of_dvd_of_dvd h₁ (part6_divides hvs hvw)
  obtain ⟨z,hz⟩ := hrd
  refine ⟨z,?_⟩
  conv_rhs => rw [←(part6_spec hts).1,←(part6_spec hus).1,←(part6_spec hvs).1]
  rw [hz]
  ring

def triples5 : List (ℕ×ℕ×ℕ) :=
  [(1,2,3),(1,2,4),(1,2,5),(1,3,4),(1,3,5),(1,4,5),(2,3,4),(2,3,5),(2,4,5),(3,4,5)]
def legalTriple (n : ℕ) (q : ℕ×ℕ×ℕ) : Bool :=
  let (t,u,v) := q
  decide (0<t ∧ t<u ∧ u<v ∧ v≤5 ∧ SixSafe (n-t) ∧ SixSafe (n-u) ∧ SixSafe (n-v) ∧
    (n-t).gcd 60*(n-u).gcd 60*(n-v).gcd 60≤120)
def coverSix (r : ℕ) : Bool :=
  decide (SixSafe (r+1800)) || triples5.any (legalTriple (r+1800))

theorem six_cover_sound {n : ℕ} (hn : 5≤n)
    (hc : checkRange 1800 11 coverSix=true) :
    SixSafe n ∨ ∃ t u v, 0<t ∧ t<u ∧ u<v ∧ v≤5 ∧
      SixSafe (n-t) ∧ SixSafe (n-u) ∧ SixSafe (n-v) ∧
      (n-t).gcd 60*(n-u).gcd 60*(n-v).gcd 60≤120 := by
  let y:=n%1800+1800
  have hm : n ≡ y [MOD 1800] := by simp [y,Nat.ModEq]
  have table := checkRange_sound hc (Nat.mod_lt n (by decide : 0<1800))
  change (decide (SixSafe y) || triples5.any (legalTriple y))=true at table
  rcases Bool.or_eq_true_iff.mp table with h|h
  · exact Or.inl ((six_congr hm).mpr (of_decide_eq_true h))
  · obtain ⟨⟨t,u,v⟩,_,hq⟩ := List.any_eq_true.mp h
    change decide (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _)=true at hq
    obtain ⟨h1,h2,h3,h4,h5,h6,h7,h8⟩ := of_decide_eq_true hq
    have hy : 5≤y := by dsimp [y]; omega
    have tr (w : ℕ) (hw : w≤5) := hm.sub_right (hw.trans hn) (hw.trans hy)
    have T := tr t (by omega)
    have U := tr u (by omega)
    have V := tr v (by omega)
    refine Or.inr ⟨t,u,v,h1,h2,h3,h4,(six_congr T).mpr h5,(six_congr U).mpr h6,
      (six_congr V).mpr h7,?_⟩
    rwa [(T.of_dvd (by decide : 60∣1800)).gcd_eq,(U.of_dvd (by decide : 60∣1800)).gcd_eq,
      (V.of_dvd (by decide : 60∣1800)).gcd_eq]

end Windmill699
