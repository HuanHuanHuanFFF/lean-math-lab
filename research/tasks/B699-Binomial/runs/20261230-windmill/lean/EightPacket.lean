import EightBound

namespace Windmill699

/-- Evaluate a predicate on divisors of a *given* product of supplied prime
powers. No factorization is computed and primality is a separate premise. -/
def suppliedProduct : List (ℕ×ℕ) → ℕ
  | [] => 1
  | (p,e)::xs => p^e*suppliedProduct xs

def suppliedCheck (f : ℕ→Bool) : List (ℕ×ℕ) → ℕ → Bool
  | [], z => f z
  | (p,e)::xs, z => (List.range (e+1)).all (fun k => suppliedCheck f xs (z*p^k))

def suppliedPrime (xs : List (ℕ×ℕ)) : Prop := ∀ q∈xs, q.1.Prime

theorem supplied_sound {xs : List (ℕ×ℕ)} {f : ℕ→Bool} {z d : ℕ}
    (hp : suppliedPrime xs) (hh : suppliedCheck f xs z=true)
    (hd : d∣suppliedProduct xs) : f (z*d)=true := by
  induction xs generalizing z d with
  | nil =>
    have : d=1 := Nat.dvd_one.mp hd
    simpa [this,suppliedCheck] using hh
  | cons x xs ih =>
    obtain ⟨p,e⟩ := x
    change d ∣ p^e*suppliedProduct xs at hd
    obtain ⟨a,c,ha,hc,rfl⟩ := exists_dvd_and_dvd_of_dvd_mul hd
    obtain ⟨k,hk,rfl⟩ := (Nat.dvd_prime_pow (hp (p,e) (by simp))).mp ha
    have hs := List.all_eq_true.mp hh k (List.mem_range.mpr (by omega))
    simpa [Nat.mul_assoc] using ih (fun q hq ↦ hp q (by simp [hq])) hs hc

def eightCovered (g : ℕ) (skip : Bool) (moves : List ℕ) (r : ℕ) : Bool :=
  let y:=g*r+88200
  (skip && decide (SmallSafe y)) || moves.any fun t => decide (SmallSafe (y-t))

def eightLeaf (b : ℕ) (skip : Bool) (ks : List ℕ) (t d : ℕ) : Bool :=
  let n := d+t
  if n%b≠0 then true else if n/b≤8 then true else
    (skip && decide (SmallSafe n)) || low 1 b ks (n/b)

theorem eight_leaf_impossible {b j t d : ℕ} {skip : Bool} {ks : List ℕ}
    (hb : 0<b) (hj : 8<j) (hdt : d+t=b*j) (hbad : ¬Good (b*j) 8 j)
    (hs : skip=true → ¬b∣420) (hks : checkDet 1 b ks=true) :
    eightLeaf b skip ks t d ≠ true := by
  have hjn := Nat.le_mul_of_pos_left j hb
  have div : b*j/b=j := Nat.mul_div_cancel_left j hb
  intro q
  simp only [eightLeaf,hdt,Nat.mul_mod_right,ne_self_iff_false,if_false,
    div,show ¬j≤8 by omega] at q
  rcases Bool.or_eq_true_iff.mp q with q|q
  · obtain ⟨hh,hh'⟩ := Bool.and_eq_true_iff.mp q
    have z := zero_row hbad hjn (of_decide_eq_true hh')
    exact hs hh (denominator_dvd (show 0<b*j by omega) (Nat.coprime_one_left b) (by simp) z)
  · change (if 1*j≤8 then true else _)=true at q
    rw [if_neg (by simpa using show ¬j≤8 by omega)] at q
    obtain ⟨u,hu,hh⟩ := List.any_eq_true.mp q
    change decide (_ ∧ _ ∧ _)=true at hh
    obtain ⟨hk,hsa,hn⟩ := of_decide_eq_true hh
    have hu8 := List.mem_range.mp hu
    exact hn (row_dvd_of_bad (a:=1) (b:=b) hbad hu8 hjn (by omega)
      (by simp) hsa (checkDet_sound hks hu8 hk))

theorem eight_anchor {b t : ℕ} {skip : Bool} {ks : List ℕ} {fs : List (ℕ×ℕ)}
    (hb : 0<b) (ht : t<8) (hpos : 0<ks.getD t 0)
    (hs : skip=true → ¬b∣420) (hks : checkDet 1 b ks=true)
    (hsup : suppliedProduct fs=420*ks.getD t 0) (hp : suppliedPrime fs)
    (hcalc : suppliedCheck (eightLeaf b skip ks t) fs 1=true) :
    ∀ j, 8<j → SmallSafe (b*j-t) → Good (b*j) 8 j := by
  intro j hj hsa
  have hjn := Nat.le_mul_of_pos_left j hb
  by_contra hbad
  have hd := row_dvd_of_bad (a:=1) (b:=b) hbad ht hjn (by omega)
    (by simp) hsa (checkDet_sound hks ht hpos)
  have h₁ : b*j-t∣suppliedProduct fs := by
    rw [hsup]
    exact hd.trans (Nat.mul_dvd_mul (Nat.gcd_dvd_right _ _) (dvd_refl _))
  have hh := supplied_sound hp hcalc h₁
  rw [Nat.one_mul] at hh
  exact eight_leaf_impossible hb hj (Nat.sub_add_cancel (by omega)) hbad hs hks hh

theorem eight_packet {b g per depth : ℕ} {skip : Bool} {moves : List ℕ}
    (hb : 0<b) (hp : 0<per) (hper : g*per=88200) (hg : g∣b)
    (hs : skip=true → ¬b∣420) (hm : ∀ t∈moves, t<8)
    (hcover : checkRange per depth (eightCovered g skip moves)=true)
    (ha : ∀ t∈moves, ∀ j, 8<j → SmallSafe (b*j-t) → Good (b*j) 8 j) :
    ∀ j, 8<j → Good (b*j) 8 j := by
  intro j hj
  have hjn := Nat.le_mul_of_pos_left j hb
  obtain ⟨k,hn⟩ := hg.trans (dvd_mul_right b j)
  let r := k%per
  let y := g*r+88200
  have hmod : b*j ≡ y [MOD 88200] := by
    have q := (Nat.mod_modEq k per).symm.mul_left' g
    rw [hper,←hn] at q
    exact q.trans (Nat.add_modulus_modEq_iff.mpr (Nat.ModEq.refl _)).symm
  have tab := checkRange_sound hcover (Nat.mod_lt k hp)
  change ((skip && decide (SmallSafe y)) || moves.any _)=true at tab
  rcases Bool.or_eq_true_iff.mp tab with h|h
  · obtain ⟨hsk,hsa⟩ := Bool.and_eq_true_iff.mp h
    by_contra hbad
    have z := zero_row hbad hjn ((safes_congr hmod).mpr (of_decide_eq_true hsa))
    exact hs hsk (denominator_dvd (show 0<b*j by omega) (Nat.coprime_one_left b) (by simp) z)
  · obtain ⟨t,ht,hsa⟩ := List.any_eq_true.mp h
    have ht8 := hm t ht
    have hy : 8≤y := by dsimp [y]; omega
    exact ha t ht j hj ((safes_congr (hmod.sub_right (by omega) (by omega))).mpr (of_decide_eq_true hsa))

/-- Prechecked small multipliers can certify primality of a supplied fixed
constant by a single gcd. This is just the elementary trial-divisor criterion. -/
theorem known_prime {p k Z dep : ℕ} (hp : 2≤p) (hb : p<(k+1)^2)
    (hz : checkRange (k+1) dep (fun q => decide (q=0 ∨ q∣Z))=true)
    (hc : p.Coprime Z) : p.Prime := by
  by_contra hn
  let q:=p.minFac
  have hh := Nat.minFac_sq_le_self (show 0<p by omega) hn
  have hq : q≤k := by
    by_contra! h
    have hlt : (k+1)^2≤q^2 := Nat.pow_le_pow_left h 2
    exact (not_lt_of_ge (hlt.trans hh)) hb
  have hlow : 2≤q := Nat.minFac_prime (by omega : p≠1) |>.two_le
  have hZ := of_decide_eq_true (checkRange_sound hz (Nat.lt_succ_of_le hq))
  have hz' : q∣Z := hZ.resolve_left (by omega)
  have h1 : q∣1 := hc ▸ Nat.dvd_gcd (Nat.minFac_dvd _) hz'
  have := Nat.dvd_one.mp h1
  omega

end Windmill699
