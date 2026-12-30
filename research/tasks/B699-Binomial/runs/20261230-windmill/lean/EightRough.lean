import GridRows
import SlopePacket

namespace Windmill699

def EightSafe (x:ℕ) : Prop := x.gcd 88200=x.gcd 420
instance (x : ℕ) : Decidable (EightSafe x) := by unfold EightSafe; infer_instance

theorem eight_safe_congr {x y : ℕ} (hm : x ≡ y [MOD 88200]) : EightSafe x ↔ EightSafe y := by
  unfold EightSafe
  rw [hm.gcd_eq,(hm.of_dvd (by decide : 420∣88200)).gcd_eq]

theorem eight_small {x : ℕ} (h : EightSafe x) : SmallSafe x := by
  have avoid (w : ℕ) (he : w∣88200) (hn : ¬w∣420) : ¬w∣x := by
    intro hx
    have hd := Nat.dvd_gcd hx he
    change x.gcd 88200=x.gcd 420 at h
    rw [h] at hd
    exact hn (hd.trans (Nat.gcd_dvd_right x 420))
  exact ⟨avoid 8 (by decide) (by decide),avoid 9 (by decide) (by decide),
    avoid 25 (by decide) (by decide),avoid 49 (by decide) (by decide)⟩

theorem eight_tame {x : ℕ} (h : EightSafe x) : Tame 7 x := by
  obtain ⟨h8,h9,h25,h49⟩ := eight_small h
  intro p hp hs
  rintro ⟨e,he,hd⟩
  have hh : p=2 ∨ p=3 ∨ p=5 ∨ p=7 := by
    interval_cases p <;> first | decide | exact absurd hp (by decide)
  rcases hh with rfl|rfl|rfl|rfl
  · have ee : 3≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact h8 ((pow_dvd_pow 2 ee).trans hd)
  · have ee : 2≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact h9 ((pow_dvd_pow 3 ee).trans hd)
  · have ee : 2≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact h25 ((pow_dvd_pow 5 ee).trans hd)
  · have ee : 2≤e := by by_contra! hl; interval_cases e <;> simp_all
    exact h49 ((pow_dvd_pow 7 ee).trans hd)

def part8 (x : ℕ) := x / x.gcd 420
theorem part8_spec {x : ℕ} (hs : EightSafe x) :
    x.gcd 420*part8 x=x ∧ (part8 x).Coprime 420 := by
  refine ⟨Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _),?_⟩
  have hh := Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right x (by decide : 0<88200))
  change x.gcd 88200=x.gcd 420 at hs
  rw [hs] at hh
  have hd : 210∣88200/x.gcd 420 :=
    ⟨420/x.gcd 420,Nat.mul_div_assoc 210 (Nat.gcd_dvd_right x 420)⟩
  have cc : (part8 x).Coprime 210 := hh.of_dvd_right hd
  exact (cc.pow_right 2).of_dvd_right (by decide : 420∣210^2)

theorem part8_dvd_original (x : ℕ) : part8 x∣x := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
theorem part8_divides {x W : ℕ} (hs : EightSafe x) (hd : x∣420*W) : part8 x∣W :=
  (part8_spec hs).2.dvd_of_dvd_mul_left ((part8_dvd_original x).trans hd)
theorem part8_separate {n t u : ℕ} (ht : t<u) (hu : u≤7) (hn : 7≤n)
    (hs : EightSafe (n-t)) : (part8 (n-t)).Coprime (part8 (n-u)) := by
  by_contra hh
  obtain ⟨p,hp,hx,hy⟩ := Nat.Prime.not_coprime_iff_dvd.mp hh
  have hd := Nat.dvd_sub (hx.trans (part8_dvd_original _)) (hy.trans (part8_dvd_original _))
  rw [show n-t-(n-u)=u-t by omega] at hd
  have hle := Nat.le_of_dvd (Nat.sub_pos_of_lt ht) hd
  have h420 : p ∣ 420 := by
    have : p≤7 := by omega
    interval_cases p <;> first | decide | exact absurd hp (by decide)
  exact Nat.not_coprime_of_dvd_of_dvd hp.one_lt hx h420 (part8_spec hs).2

def row4 (n t u v z : ℕ) := (n-t)*(n-u)*(n-v)*(n-z)
def smooth4 (n t u v z : ℕ) := (n-t).gcd 420*(n-u).gcd 420*(n-v).gcd 420*(n-z).gcd 420

theorem four8_dvd {n t u v z W : ℕ} (htu : t<u) (huv : u<v) (hvz : v<z) (hz : z≤7)
    (hn : 7≤n) (hts : EightSafe (n-t)) (hus : EightSafe (n-u))
    (hvs : EightSafe (n-v)) (hzs : EightSafe (n-z))
    (htw : n-t∣420*W) (huw : n-u∣420*W) (hvw : n-v∣420*W) (hzw : n-z∣420*W) :
    row4 n t u v z ∣ smooth4 n t u v z*W := by
  have ctu := part8_separate htu (by omega) hn hts
  have ctv := part8_separate (htu.trans huv) (by omega) hn hts
  have cuv := part8_separate huv (by omega) hn hus
  have ctz := part8_separate (htu.trans (huv.trans hvz)) hz hn hts
  have cuz := part8_separate (huv.trans hvz) hz hn hus
  have cvz := part8_separate hvz hz hn hvs
  have Dtu := ctu.mul_dvd_of_dvd_of_dvd (part8_divides hts htw) (part8_divides hus huw)
  have Dtuv := (Nat.coprime_mul_iff_left.mpr ⟨ctv,cuv⟩).mul_dvd_of_dvd_of_dvd Dtu
    (part8_divides hvs hvw)
  have Dtuvz := (Nat.coprime_mul_iff_left.mpr
    ⟨Nat.coprime_mul_iff_left.mpr ⟨ctz,cuz⟩,cvz⟩).mul_dvd_of_dvd_of_dvd Dtuv
    (part8_divides hzs hzw)
  obtain ⟨q,hq⟩ := Dtuvz
  refine ⟨q,?_⟩
  unfold row4 smooth4
  conv_rhs => rw [←(part8_spec hts).1,←(part8_spec hus).1,←(part8_spec hvs).1,←(part8_spec hzs).1]
  rw [hq]; ring

def quads7 : List (ℕ×ℕ×ℕ×ℕ) := [(1,2,3,4),(1,2,3,5),(1,2,3,6),(1,2,3,7),(1,2,4,5),(1,2,4,6),(1,2,4,7),(1,2,5,6),(1,2,5,7),(1,2,6,7),(1,3,4,5),(1,3,4,6),(1,3,4,7),(1,3,5,6),(1,3,5,7),(1,3,6,7),(1,4,5,6),(1,4,5,7),(1,4,6,7),(1,5,6,7),(2,3,4,5),(2,3,4,6),(2,3,4,7),(2,3,5,6),(2,3,5,7),(2,3,6,7),(2,4,5,6),(2,4,5,7),(2,4,6,7),(2,5,6,7),(3,4,5,6),(3,4,5,7),(3,4,6,7),(3,5,6,7),(4,5,6,7)]
def legalQuad (n : ℕ) (q : ℕ×ℕ×ℕ×ℕ) : Bool :=
  let (t,u,v,z) := q
  decide (0<t ∧ t<u ∧ u<v ∧ v<z ∧ z≤7 ∧ EightSafe (n-t) ∧ EightSafe (n-u) ∧
    EightSafe (n-v) ∧ EightSafe (n-z) ∧ smooth4 n t u v z≤5040)
def coverEight (r : ℕ) : Bool :=
  decide (EightSafe (r+88200)) || quads7.any (legalQuad (r+88200))

theorem eight_cover_sound {n : ℕ} (hn : 7≤n)
    (hc : checkRange 88200 17 coverEight=true) :
    EightSafe n ∨ ∃ t u v z, 0<t ∧ t<u ∧ u<v ∧ v<z ∧ z≤7 ∧
      EightSafe (n-t) ∧ EightSafe (n-u) ∧ EightSafe (n-v) ∧ EightSafe (n-z) ∧
      smooth4 n t u v z≤5040 := by
  let y:=n%88200+88200
  have hm : n ≡ y [MOD 88200] := by simp [y,Nat.ModEq]
  have table := checkRange_sound hc (Nat.mod_lt n (by decide : 0<88200))
  change (decide (EightSafe y) || quads7.any (legalQuad y))=true at table
  rcases Bool.or_eq_true_iff.mp table with h|h
  · exact Or.inl ((eight_safe_congr hm).mpr (of_decide_eq_true h))
  · obtain ⟨⟨t,u,v,z⟩,_,hq⟩ := List.any_eq_true.mp h
    change decide (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _)=true at hq
    obtain ⟨h1,h2,h3,h4,h5,h6,h7,h8,h9,h10⟩ := of_decide_eq_true hq
    have hy : 7≤y := by dsimp [y]; omega
    have tr (w : ℕ) (hw : w≤7) := hm.sub_right (hw.trans hn) (hw.trans hy)
    have T := tr t (by omega)
    have U := tr u (by omega)
    have V := tr v (by omega)
    have Z := tr z h5
    refine Or.inr ⟨t,u,v,z,h1,h2,h3,h4,h5,(eight_safe_congr T).mpr h6,(eight_safe_congr U).mpr h7,
      (eight_safe_congr V).mpr h8,(eight_safe_congr Z).mpr h9,?_⟩
    unfold smooth4 at *
    rwa [(T.of_dvd (by decide : 420∣88200)).gcd_eq,(U.of_dvd (by decide : 420∣88200)).gcd_eq,
      (V.of_dvd (by decide : 420∣88200)).gcd_eq,(Z.of_dvd (by decide : 420∣88200)).gcd_eq]

end Windmill699
