import DenGrid
import ReciprocalKernel

namespace Windmill699

/-- Safe means no power of two or three beyond what is already in 12. -/
def FiveSafe (x : ℕ) : Prop := x.gcd 72=x.gcd 12
instance (x : ℕ) : Decidable (FiveSafe x) := by unfold FiveSafe; infer_instance

theorem five_congr {u v : ℕ} (h : u ≡ v [MOD 72]) : FiveSafe u ↔ FiveSafe v := by
  unfold FiveSafe
  rw [h.gcd_eq,(h.of_dvd (by decide : 12∣72)).gcd_eq]

theorem five_safe_tame {x : ℕ} (h : FiveSafe x) : Tame 4 x := by
  have no (w : ℕ) (ha : w∣72) (hb : ¬w∣12) : ¬w∣x := by
    intro hd
    have h' := Nat.dvd_gcd hd ha
    change x.gcd 72=x.gcd 12 at h
    rw [h] at h'
    exact hb (h'.trans (Nat.gcd_dvd_right _ _))
  intro p hp h4
  rintro ⟨e,he,hd⟩
  have hh : p=2 ∨ p=3 := by interval_cases p <;> first | decide | exact absurd hp (by decide)
  rcases hh with rfl|rfl
  · have ee : 3≤e := by by_contra! hh; interval_cases e <;> simp_all
    exact no 8 (by decide) (by decide) ((pow_dvd_pow 2 ee).trans hd)
  · have ee : 2≤e := by by_contra! hh; interval_cases e <;> simp_all
    exact no 9 (by decide) (by decide) ((pow_dvd_pow 3 ee).trans hd)

def part5 (x : ℕ) := x/x.gcd 12

theorem part5_spec {x : ℕ} (h : FiveSafe x) : x.gcd 12*part5 x=x ∧ (part5 x).Coprime 12 := by
  refine ⟨Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _),?_⟩
  have hh := Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right x (by decide : 0<72))
  change x.gcd 72=x.gcd 12 at h
  rw [h] at hh
  have hd : 6∣72/x.gcd 12 := ⟨12/x.gcd 12, Nat.mul_div_assoc 6 (Nat.gcd_dvd_right x 12)⟩
  exact ((hh.of_dvd_right hd).pow_right 2).of_dvd_right (by decide : 12∣6^2)

theorem three5_dvd {n t u v W : ℕ} (h1 : t<u) (h2 : u<v) (h4 : v≤4) (hn : 4≤n)
    (hT : FiveSafe (n-t)) (hU : FiveSafe (n-u)) (hV : FiveSafe (n-v))
    (dT : n-t∣12*W) (dU : n-u∣12*W) (dV : n-v∣12*W) :
    (n-t)*(n-u)*(n-v)∣(n-t).gcd 12*(n-u).gcd 12*(n-v).gcd 12*W := by
  have div (w : ℕ) : part5 w∣w := Nat.div_dvd_of_dvd (Nat.gcd_dvd_left _ _)
  have sep (x y : ℕ) (hxy : x<y) (hy : y≤4) (hs : FiveSafe (n-x)) :
      (part5 (n-x)).Coprime (part5 (n-y)) := by
    by_contra h
    obtain ⟨p,hp,hx,hy'⟩ := Nat.Prime.not_coprime_iff_dvd.mp h
    have d := Nat.dvd_sub (hx.trans (div _)) (hy'.trans (div _))
    rw [show n-x-(n-y)=y-x by omega] at d
    have hle := Nat.le_of_dvd (by omega : 0<y-x) d
    have hh : p∣12 := by
      have hple : p≤4 := by omega
      interval_cases p <;> first | decide | exact absurd hp (by decide)
    have h1' : p∣1 := (part5_spec hs).2 ▸ Nat.dvd_gcd hx hh
    exact hp.ne_one (Nat.dvd_one.mp h1')
  have take (w : ℕ) (hs : FiveSafe w) (d : w∣12*W) : part5 w∣W :=
    (part5_spec hs).2.dvd_of_dvd_mul_left ((div _).trans d)
  have hxy := (sep t u h1 (by omega) hT).mul_dvd_of_dvd_of_dvd (take _ hT dT) (take _ hU dU)
  have hco := Nat.coprime_mul_iff_left.mpr ⟨sep t v (by omega) h4 hT,sep u v h2 h4 hU⟩
  obtain ⟨k,hk⟩ := hco.mul_dvd_of_dvd_of_dvd hxy (take _ hV dV)
  refine ⟨k,?_⟩
  conv_rhs => rw [←(part5_spec hT).1,←(part5_spec hU).1,←(part5_spec hV).1]
  rw [hk]; ring

def legalThree5 (y : ℕ) (v : ℕ×ℕ×ℕ) : Bool :=
  let (t,u,w):=v
  decide (0<t ∧ t<u ∧ u<w ∧ w≤4 ∧ FiveSafe (y-t) ∧ FiveSafe (y-u) ∧ FiveSafe (y-w)
    ∧ (y-t).gcd 12*(y-u).gcd 12*(y-w).gcd 12≤24)
def quickFive (r : ℕ) : Bool := decide (FiveSafe (r+72)) ||
  [(1,2,3),(1,2,4),(1,3,4),(2,3,4)].any (legalThree5 (r+72))

theorem five_cover {n : ℕ} (hn : 4≤n) :
    FiveSafe n ∨ ∃ t u v, 0<t ∧ t<u ∧ u<v ∧ v≤4 ∧
    FiveSafe (n-t) ∧ FiveSafe (n-u) ∧ FiveSafe (n-v) ∧
    (n-t).gcd 12*(n-u).gcd 12*(n-v).gcd 12≤24 := by
  let y:=n%72+72
  have hm : n ≡ y [MOD 72] := by simp [y,Nat.ModEq]
  have htable : checkRange 72 7 quickFive=true := by decide +kernel
  have hh := checkRange_sound htable (Nat.mod_lt n (by decide : 0<72))
  rcases Bool.or_eq_true_iff.mp hh with h|h
  · exact Or.inl ((five_congr hm).mpr (of_decide_eq_true h))
  · obtain ⟨⟨t,u,v⟩,_,h⟩ := List.any_eq_true.mp h
    change decide (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _)=true at h
    obtain ⟨h₀,h₁,h₂,h₃,hT,hU,hV,hG⟩ := of_decide_eq_true h
    have hy : 4≤y := by dsimp [y]; omega
    have trans (w : ℕ) (h : w≤4) := hm.sub_right (h.trans hn) (h.trans hy)
    have T := trans t (by omega)
    have U := trans u (by omega)
    have V := trans v h₃
    refine Or.inr ⟨t,u,v,h₀,h₁,h₂,h₃,(five_congr T).mpr hT,(five_congr U).mpr hU,
      (five_congr V).mpr hV,?_⟩
    rwa [(T.of_dvd (by decide : 12∣72)).gcd_eq,(U.of_dvd (by decide : 12∣72)).gcd_eq,
      (V.of_dvd (by decide : 12∣72)).gcd_eq]

/-- Density alternative at the quintic index. The first branch is discharged
by the finite slope certificate, not assumed false. -/
theorem five_cubic_alternative {n j a b m : ℕ} (hbad : ¬Good n 5 j)
    (hj : 5<j) (hhalf : j≤n/2) (ha : 0<a) (hc : a.Coprime b)
    (hn : n=b*m) (hm : j=a*m) : n∣60*j ∨ n≤12+360*a^3 := by
  have hjn : j≤n := by omega
  have hmpos : 0<m := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp_all
  have hr : b*j=a*n := by rw [hn,hm]; ring
  have h2a : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right _ hmpos
    rw [Nat.mul_assoc,←hm,←hn]; omega
  rcases five_cover (n:=n) (by omega) with hs|⟨t,u,v,h0,h1,h2,h4,hT,hU,hV,hG⟩
  · left
    have d := row_zero_general (C:=smallLCM 4) (by decide : 0<5) hbad hj hjn
      (fun _ _ hp hpi h ↦ tame_power (five_safe_tame hs) hp (by omega) h)
    have hC : edgeCost 5*smallLCM 4=60 := by decide
    rwa [hC] at d
  · right
    let W:=5*a*((b-a)*(3*b-4*a)*(j-1)*(j-2))
    have dw (w : ℕ) (hw : 0<w) (hw4 : w≤4) (hs : FiveSafe (n-w)) : n-w∣12*W := by
      have d := five_row_common hbad hj hjn hw hw4 hn hm (five_safe_tame hs)
      simpa only [W,show 60*a=12*(5*a) by ring,Nat.mul_assoc] using d
    have hD := three5_dvd h1 h2 h4 (by omega) hT hU hV
      (dw t h0 (by omega) hT) (dw u (by omega) (by omega) hU) (dw v (by omega) h4 hV)
    have hW : 0<W := by
      exact Nat.mul_pos (Nat.mul_pos (by decide) ha) (Nat.mul_pos (Nat.mul_pos
        (Nat.mul_pos (by omega) (by omega)) (by omega)) (by omega))
    have ng (w : ℕ) := Nat.gcd_pos_of_pos_right (n-w) (by decide : 0<12)
    have hS := (Nat.le_of_dvd (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (ng t) (ng u)) (ng v)) hW) hD).trans
      (Nat.mul_le_mul_right W hG)
    have hprod : (n-4)^3≤(n-t)*(n-u)*(n-v) := by
      calc _ = (n-4)*(n-4)*(n-4) := by ring
           _ ≤ _ := Nat.mul_le_mul (Nat.mul_le_mul (Nat.sub_le_sub_left (by omega) _) (Nat.sub_le_sub_left (by omega) _))
              (Nat.sub_le_sub_left (by omega) _)
    have hWle : W≤5*a*(b*(3*b)*j*j) := Nat.mul_le_mul_left _ (Nat.mul_le_mul
      (Nat.mul_le_mul (Nat.mul_le_mul (Nat.sub_le _ _) (Nat.sub_le _ _)) (Nat.sub_le _ _)) (Nat.sub_le _ _))
    have hd := (hprod.trans hS).trans (Nat.mul_le_mul_left 24 hWle)
    have upper : 24*(5*a*(b*(3*b)*j*j))=360*a^3*n^2 := by
      calc _ = 360*a*(b*j)^2 := by ring
           _ = _ := by rw [hr]; ring
    rw [upper] at hd
    have hrem : n^3≤(n-4)^3+12*n^2 := by
      have he : n=n-4+4 := by omega
      conv_lhs => rw [he]
      conv_rhs => rhs; rw [he]
      nlinarith only [Nat.zero_le (n-4)]
    apply Nat.le_of_mul_le_mul_right (c:=n^2) _ (pow_pos (by omega : 0<n) _)
    calc
      _ = n^3 := by ring
      _ ≤ _ := hrem
      _ ≤ 360*a^3*n^2+12*n^2 := Nat.add_le_add_right hd _
      _ = _ := by ring

end Windmill699
