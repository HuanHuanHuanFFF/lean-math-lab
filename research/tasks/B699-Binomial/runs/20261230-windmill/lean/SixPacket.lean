import SixSafe
import ReciprocalKernel

namespace Windmill699

theorem six_large_coprime {p : ℕ} (hp : p.Prime) (h : 6≤p) : p.Coprime 60 := by
  apply hp.coprime_iff_not_dvd.mpr
  intro hd
  change p∣4*3*5 at hd
  rcases hp.dvd_mul.mp hd with hd|hd
  · rcases hp.dvd_mul.mp hd with hd|hd
    · have := Nat.le_of_dvd (by decide : 0<4) hd
      omega
    · have := Nat.le_of_dvd (by decide : 0<3) hd
      omega
  · have := Nat.le_of_dvd (by decide : 0<5) hd
    omega

theorem six_row_dvd {n j a b t K : ℕ} (hbad : ¬Good n 6 j)
    (h6 : 6<j) (hjn : j≤n) (ht : t<6) (hrel : b*j=a*n)
    (hs : SixSafe (n-t)) (hk : ∀ r ≤ t, det a b t r ∣ 60^12*K) :
    n-t∣(n-t).gcd 60*K := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp hd
  by_cases hl : p≤5
  · have hh := tame_power (six_safe_tame hs) hp hl hd
    have hL : smallLCM 5=60 := by decide
    exact dvd_mul_of_dvd_left (Nat.dvd_gcd hd (hL ▸ hh)) _
  have hlarge : 6<p := by
    by_contra! hh
    obtain rfl : p=6 := by omega
    exact absurd hp (by decide)
  by_cases he : e=0
  · simp [he]
  obtain ⟨r,hr,hdet⟩ := component_dvd_det hbad ht hlarge hp hjn (by omega)
    (Nat.pos_of_ne_zero he) hd hrel
  have hc := ((six_large_coprime hp hlarge.le).pow_left e).pow_right 12
  exact dvd_mul_of_dvd_right (hc.dvd_of_dvd_mul_left (hdet.trans (hk r hr))) _

def detSix (b : ℕ) (ks : List ℕ) : Bool :=
  (List.range 6).all fun t =>
    if 0<ks.getD t 0 then (List.range (t+1)).all fun r =>
      decide (det 1 b t r ∣ 60^12 * ks.getD t 0) else true
theorem detSix_sound {b t : ℕ} {ks : List ℕ} (hd : detSix b ks=true) (ht : t<6)
    (hk : 0<ks.getD t 0) : ∀ r≤t, det 1 b t r ∣ 60^12 * ks.getD t 0 := by
  have hh := List.all_eq_true.mp hd t (List.mem_range.mpr ht)
  simp only [if_pos hk] at hh
  intro r hr
  exact of_decide_eq_true (List.all_eq_true.mp hh r (List.mem_range.mpr (by omega)))

def highSix (b cap : ℕ) (ks : List ℕ) (r : ℕ) : Bool :=
  let y:=b*r+1800
  (List.range 6).any fun t => decide (0<ks.getD t 0 ∧ SixSafe (y-t) ∧
    t+(y-t).gcd 60*ks.getD t 0≤cap)
def lowSix (b : ℕ) (ks : List ℕ) (j : ℕ) : Bool :=
  if j≤6 then true else (List.range 6).any fun t =>
    decide (0<ks.getD t 0 ∧ SixSafe (b*j-t) ∧ ¬b*j-t ∣ (b*j-t).gcd 60*ks.getD t 0)

theorem six_packet {b cap per h l : ℕ} {ks : List ℕ} (hb : 0<b) (hp : 0<per)
    (hper : 1800∣b*per) (hs : detSix b ks=true)
    (hh : checkRange per h (highSix b cap ks)=true)
    (hl : checkRange (cap/b+1) l (lowSix b ks)=true) :
    ∀ j, 6<j → Good (b*j) 6 j := by
  intro j hj
  by_contra hbad
  have hjn : j≤b*j := Nat.le_mul_of_pos_left j hb
  let r:=j%per
  have hi := checkRange_sound hh (Nat.mod_lt j hp)
  obtain ⟨t,ht,hv⟩ := List.any_eq_true.mp hi
  have ht6 := List.mem_range.mp ht
  change decide (_ ∧ _ ∧ _)=true at hv
  obtain ⟨hk,hsafe,hbound⟩ := of_decide_eq_true hv
  have hxx : b*j ≡ b*r+1800 [MOD 1800] := by
    have q := ((Nat.mod_modEq j per).symm.mul_left' b).of_dvd hper
    exact q.trans (Nat.add_modulus_modEq_iff.mpr (Nat.ModEq.refl _)).symm
  have hm := hxx.sub_right (by omega : t≤b*j) (by omega : t≤b*r+1800)
  have hsafeN := (six_congr hm).mpr hsafe
  have hd := six_row_dvd (a:=1) (b:=b) hbad hj hjn ht6 (by simp) hsafeN
    (detSix_sound hs ht6 hk)
  have hle := Nat.le_of_dvd (Nat.mul_pos (Nat.gcd_pos_of_pos_right _ (by decide)) hk) hd
  rw [(hm.of_dvd (by decide : 60∣1800)).gcd_eq] at hle
  dsimp [r] at hle
  have hx : b*j≤cap := by omega
  have hjcap : j≤cap/b := (Nat.le_div_iff_mul_le hb).mpr (by simpa [Nat.mul_comm] using hx)
  have lo := checkRange_sound hl (Nat.lt_succ_of_le hjcap)
  change (if j≤6 then true else _)=true at lo
  rw [if_neg (by omega : ¬j≤6)] at lo
  obtain ⟨u,hu,hw⟩ := List.any_eq_true.mp lo
  change decide (_ ∧ _ ∧ _)=true at hw
  obtain ⟨hk',hs',hn⟩ := of_decide_eq_true hw
  exact hn (six_row_dvd (a:=1) (b:=b) hbad hj hjn (List.mem_range.mp hu) (by simp) hs'
    (detSix_sound hs (List.mem_range.mp hu) hk'))

end Windmill699
