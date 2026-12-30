import FiveSlopes

namespace Windmill699

/-- For the quartic index the first excluded powers of the small primes
are 4 and 9; checking one period therefore controls the entire input. -/
def FourSafe (w : ℕ) : Prop := w.gcd 36=w.gcd 6
instance (w : ℕ) : Decidable (FourSafe w) := by unfold FourSafe; infer_instance

theorem four_congr {x y : ℕ} (h : x ≡ y [MOD 36]) : FourSafe x ↔ FourSafe y := by
  unfold FourSafe; rw [h.gcd_eq,(h.of_dvd (by decide : 6∣36)).gcd_eq]

theorem four_tame {w : ℕ} (h : FourSafe w) : Tame 3 w := by
  have no (v : ℕ) (a : v∣36) (b : ¬v∣6) : ¬v∣w := by
    intro d; apply b
    have k:=Nat.dvd_gcd d a
    change w.gcd 36=w.gcd 6 at h; rw [h] at k
    exact k.trans (Nat.gcd_dvd_right _ _)
  intro p hp hi; rintro ⟨e,he,hd⟩
  have two : p=2 ∨ p=3 := by have := hp.two_le; omega
  rcases two with rfl|rfl
  · have k : 2≤e := by by_contra! hh; interval_cases e <;> simp_all
    exact no 4 (by decide) (by decide) ((pow_dvd_pow 2 k).trans hd)
  · have k : 2≤e := by by_contra! hh; interval_cases e <;> simp_all
    exact no 9 (by decide) (by decide) ((pow_dvd_pow 3 k).trans hd)

def part4 (w : ℕ) := w/w.gcd 6

theorem part4_spec {w : ℕ} (h : FourSafe w) : w.gcd 6*part4 w=w ∧ (part4 w).Coprime 6 := by
  refine ⟨Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _),?_⟩
  have c:=Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right w (by decide : 0<36))
  change w.gcd 36=w.gcd 6 at h; rw [h] at c
  exact c.of_dvd_right ⟨6/w.gcd 6,Nat.mul_div_assoc 6 (Nat.gcd_dvd_right _ _)⟩

theorem two4_dvd {n t u W : ℕ} (ht : 0<t) (htu : t<u) (hu : u≤3) (hn : 3≤n)
    (hts : FourSafe (n-t)) (hus : FourSafe (n-u))
    (hT : n-t∣6*W) (hU : n-u∣6*W) :
    (n-t)*(n-u)∣(n-t).gcd 6*(n-u).gcd 6*W := by
  have div (w : ℕ) : part4 w∣w := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have take (w : ℕ) (hs : FourSafe w) (d : w∣6*W) : part4 w∣W :=
    (part4_spec hs).2.dvd_of_dvd_mul_left ((div _).trans d)
  have sep : (part4 (n-t)).Coprime (part4 (n-u)) := by
    by_contra h; obtain ⟨p,hp,hx,hy⟩ := Nat.Prime.not_coprime_iff_dvd.mp h
    have d:=Nat.dvd_sub (hx.trans (div _)) (hy.trans (div _))
    rw [show n-t-(n-u)=u-t by omega] at d
    have dl:=Nat.le_of_dvd (by omega : 0<u-t) d
    have e : p=2 := by have := hp.two_le; omega
    have not := Nat.dvd_gcd hx (show p∣6 by rw [e]; decide)
    rw [(part4_spec hts).2] at not
    exact hp.ne_one (Nat.dvd_one.mp not)
  obtain ⟨k,hk⟩ := sep.mul_dvd_of_dvd_of_dvd (take _ hts hT) (take _ hus hU)
  refine ⟨k,?_⟩
  conv_rhs => rw [←(part4_spec hts).1,←(part4_spec hus).1]
  rw [hk]; ring

/-- The quartic row has just one exceptional nonendpoint cell, (3,2).
Its full component must spend *both* the denominator and column factor. -/
def quartCell (a b j : ℕ) := (2*b-3*a).gcd (j-2)
def quartCost (a b j t : ℕ) := if t≤2 then 1 else quartCell a b j

theorem quart_common {n j a b m t : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hjn : j≤n)
    (ht0 : 0<t) (ht : t≤3) (hn : n=b*m) (hm : j=a*m) (hs : FourSafe (n-t)) :
    n-t∣6*(a*((b-a)*(j-1)*quartCost a b j t)) := by
  have hC : edgeCost 4*smallLCM (4-1)=6 := by decide
  rw [←hC,←Nat.mul_assoc]
  apply tame_cell_dvd bad hj hjn ht0 (by omega) hn hm (four_tame hs)
  intro p e r hp hi hr hrt hy hx
  by_cases h1 : r=1
  · subst r; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right hy.symm.dvd' _) _
  by_cases he : r=t
  · subst r
    have c : (p^e).Coprime t := (hp.coprime_iff_not_dvd.mpr
      (fun d ↦ (not_lt_of_ge (Nat.le_of_dvd ht0 d)) (by omega))).pow_left e
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (hx.cancel_right_of_coprime c).symm.dvd' _) _
  · obtain ⟨rfl,rfl⟩ : r=2 ∧ t=3 := by omega
    have hx' : 2*b ≡ 3*a [MOD p^e] := by simpa only [Nat.mul_comm b 2,Nat.mul_comm a 3] using hx
    exact dvd_mul_of_dvd_right (Nat.dvd_gcd hx'.symm.dvd' hy.symm.dvd') _

def quartExceptional (x : ℕ) : Prop := x%36=9 ∨ x%36=18 ∨ x%36=20 ∨ x%36=28
instance (x : ℕ) : Decidable (quartExceptional x) := by unfold quartExceptional; infer_instance

def quartCheck (r : ℕ) : Bool := FourSafe (r+36) ||
  [(1,2),(1,3),(2,3)].any fun (x : ℕ×ℕ) =>
    let (t,u):=x; let y:=r+36
    decide (0<t ∧ t<u ∧ u≤3 ∧ FourSafe (y-t) ∧ FourSafe (y-u) ∧
      (y-t).gcd 6*(y-u).gcd 6≤6 ∧ (u≤2 ∨ quartExceptional r))

theorem quart_cover {n : ℕ} (hn : 3≤n) : FourSafe n ∨ ∃ t u, 0<t ∧ t<u ∧ u≤3 ∧
    FourSafe (n-t) ∧ FourSafe (n-u) ∧ (n-t).gcd 6*(n-u).gcd 6≤6 ∧ (u≤2 ∨ quartExceptional n) := by
  let y:=n%36+36
  have hm : n ≡ y [MOD 36] := by simp [y,Nat.ModEq]
  have ht : checkRange 36 6 quartCheck=true := by decide +kernel
  rcases Bool.or_eq_true_iff.mp (checkRange_sound ht (Nat.mod_lt n (by decide : 0<36))) with h|h
  · exact Or.inl ((four_congr hm).mpr (of_decide_eq_true h))
  · obtain ⟨⟨t,u⟩,_,h⟩ := List.any_eq_true.mp h
    change decide (_∧_∧_∧_∧_∧_∧_)=true at h
    obtain ⟨ht0,htu,hu,hT,hU,hG,he⟩:=of_decide_eq_true h
    have hy : 3≤y := by dsimp [y]; omega
    have T:=hm.sub_right (by omega : t≤n) (by omega : t≤y)
    have U:=hm.sub_right (by omega : u≤n) (by omega : u≤y)
    refine Or.inr ⟨t,u,ht0,htu,hu,(four_congr T).mpr hT,(four_congr U).mpr hU,?_,?_⟩
    · rwa [(T.of_dvd (by decide : 6∣36)).gcd_eq,(U.of_dvd (by decide : 6∣36)).gcd_eq]
    · simpa only [quartExceptional,Nat.mod_mod] using he

end Windmill699
