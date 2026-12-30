import FiveHeight

namespace Windmill699

def quintCoeffs (a b : ℕ) (ks : List ℕ) : Bool :=
  (List.range 5).all fun t =>
    if 0<ks.getD t 0 then decide (5*detProduct a b t ∣ 6^32*ks.getD t 0) else true

theorem quint_div {n j a b t : ℕ} {ks : List ℕ}
    (hbad : ¬Good n 5 j) (hj : 5<j) (hjn : j≤n) (ht : t<5) (hr : b*j=a*n)
    (hclean : (n-t).Coprime 6) (hp : 0<ks.getD t 0) (hc : quintCoeffs a b ks=true) :
    n-t∣ks.getD t 0 := by
  have h := List.all_eq_true.mp hc t (List.mem_range.mpr ht)
  rw [if_pos hp] at h
  have hd := (pure_five hbad hj hjn ht hr hclean).trans (of_decide_eq_true h)
  exact (hclean.pow_right 32).dvd_of_dvd_mul_left hd

def quintHigh (b cap : ℕ) (ks : List ℕ) (r : ℕ) : Bool :=
  let y:=b*r+6
  (List.range 5).any fun t => decide (0<ks.getD t 0 ∧ (y-t).Coprime 6 ∧ t+ks.getD t 0<b*(cap+1))

def fiveKnown (n j : ℕ) : Bool :=
  [(5,2,2),(7,1,2),(7,1,3),(11,1,1),(11,1,2)].any fun (x : ℕ×ℕ×ℕ) =>
    let (p,e,f):=x
    decide (p.Prime ∧ 5≤p ∧ n%(p^e)<5%(p^e) ∧ n%(p^f)<j%(p^f))

theorem fiveKnown_sound {n j : ℕ} (hj : 5<j) (hjn : j≤n) (h : fiveKnown n j=true) : Good n 5 j := by
  obtain ⟨⟨p,e,f⟩,_,q⟩ := List.any_eq_true.mp h
  change decide (_ ∧ _ ∧ _ ∧ _)=true at q
  obtain ⟨hp,hi,hE,hF⟩ := of_decide_eq_true q
  refine ⟨p,hp,hi,?_,?_⟩
  · by_contra hn
    exact (Nat.not_le_of_lt hE) (block_le hp (by omega : 5≤n) hn)
  · by_contra hn
    exact (Nat.not_le_of_lt hF) (block_le hp hjn hn)

def quintLow (a b : ℕ) (ks : List ℕ) (m : ℕ) : Bool :=
  if a*m≤5 then true else
  ((List.range 5).any fun t => decide (0<ks.getD t 0 ∧ (b*m-t).Coprime 6 ∧ ¬b*m-t∣ks.getD t 0))
   || fiveKnown (b*m) (a*m)

theorem quint_packet {a b cap dep : ℕ} {ks : List ℕ} (ha : a≤b)
    (hc : quintCoeffs a b ks=true) (hh : checkRange 6 3 (quintHigh b cap ks)=true)
    (hl : checkRange (cap+1) dep (quintLow a b ks)=true) :
    ∀ m, 5<a*m → Good (b*m) 5 (a*m) := by
  intro m hj
  have hjn := Nat.mul_le_mul_right m ha
  by_contra hbad
  let n:=b*m
  let y:=b*(m%6)+6
  have hmod : n ≡ y [MOD 6] := by
    have hm := (Nat.mod_modEq m 6).symm.mul_left b
    exact hm.trans (Nat.add_modulus_modEq_iff.mpr (Nat.ModEq.refl _)).symm
  have hi := checkRange_sound hh (Nat.mod_lt m (by decide : 0<6))
  obtain ⟨t,ht,hh'⟩ := List.any_eq_true.mp hi
  have ht5 := List.mem_range.mp ht
  change decide (_ ∧ _ ∧ _)=true at hh'
  obtain ⟨hk,hcle,hlim⟩ := of_decide_eq_true hh'
  have hyt : t≤y := by dsimp [y]; omega
  have hnt : t≤n := by dsimp [n]; omega
  have hcleN : (n-t).Coprime 6 := (hmod.sub_right hnt hyt).gcd_eq.trans hcle
  have hr : b*(a*m)=a*n := by dsimp [n]; ring
  have d := quint_div hbad hj hjn ht5 hr hcleN hk hc
  have hcap := Nat.le_of_dvd hk d
  have hlt : b*m<b*(cap+1) := by dsimp [n] at hcap hnt; omega
  have hle := Nat.lt_of_mul_lt_mul_left hlt
  have low := checkRange_sound hl hle
  change (if a*m≤5 then true else _)=true at low
  rw [if_neg (by omega : ¬a*m≤5)] at low
  rcases Bool.or_eq_true_iff.mp low with l|l
  · obtain ⟨u,hu,qu⟩ := List.any_eq_true.mp l
    change decide (_ ∧ _ ∧ _)=true at qu
    obtain ⟨hu',hs,hn⟩ := of_decide_eq_true qu
    exact hn (quint_div hbad hj hjn (List.mem_range.mp hu) hr hs hu' hc)
  · exact hbad (fiveKnown_sound hj hjn l)

theorem recover_ratio_general {n i j K k a b g : ℕ} (hg : 0<g) (hb : 0<b)
    (hc : a.Coprime b) (hK : g*b=K) (hk : g*a=k) (he : K*j=k*n) (hj : i<j)
    (rat : ∀ m, i<a*m → Good (b*m) i (a*m)) : Good n i j := by
  have hr : b*j=a*n := by
    apply Nat.eq_of_mul_eq_mul_left hg
    rw [←Nat.mul_assoc,←Nat.mul_assoc,hK,hk,he]
  have db : b∣n := hc.symm.dvd_of_dvd_mul_left (hr ▸ dvd_mul_right b j)
  obtain ⟨m,rfl⟩ := db
  have hh : j=a*m := by
    apply Nat.eq_of_mul_eq_mul_left hb
    calc _ = a*(b*m) := hr
         _ = _ := by ring
  subst j; exact rat m hj

end Windmill699
