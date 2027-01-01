import PascalThreeColors
import Mathlib.Tactic.GCongr
/-! The ternary Pascal support in aligned squares. These are statements about the
fixed color pattern, not a procedure for selecting divisors of an integer. -/
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem nz_block (q u v r s : ℕ) (hr : r < 3^q) (hs : s < 3^q) :
    nz (3^q*u+r) (3^q*v+s) = nz u v * nz r s := by
  induction q generalizing r s with
  | zero =>
    have er : r=0 := by simpa using hr
    have es : s=0 := by simpa using hs
    simp [er,es,nz]
  | succ q ih =>
    have splitn (a x : ℕ) : 3^(q+1)*a+x = 3*(3^q*a+x/3)+x%3 := by
      rw [pow_succ',mul_assoc,Nat.mul_add]
      omega
    have rbound : r/3<3^q := by rw [pow_succ'] at hr; omega
    have sbound : s/3<3^q := by rw [pow_succ'] at hs; omega
    rw [splitn u r,splitn v s,nz_digit _ _ _ _ (by omega) (by omega)]
    have low := nz_digit (r/3) (s/3) (r%3) (s%3) (by omega) (by omega)
    rw [show 3*(r/3)+r%3=r by omega,show 3*(s/3)+s%3=s by omega] at low
    rw [low,ih _ _ rbound sbound]
    split <;> simp

/-- Each occupied aligned square has exactly 6^q points, including all endpoints
under the half-open square convention; every unoccupied square has zero. -/
theorem occupied_square (q u v : ℕ) :
    (∑ r ∈ range (3^q), ∑ s ∈ range (3^q), nz (3^q*u+r) (3^q*v+s)) =
    nz u v*6^q := by
  calc
    _ = ∑ r ∈ range (3^q), nz u v * row r := by
      apply sum_congr rfl; intro r hr
      rw [←padded_row r (3^q) (mem_range.mp hr),mul_sum]
      apply sum_congr rfl; intro s hs
      exact nz_block q u v r s (mem_range.mp hr) (mem_range.mp hs)
    _ = nz u v*6^q := by rw [←mul_sum,sum_rows]

def cells (a : ℕ) : Finset (ℕ × ℕ) :=
  ((range (3^a)) ×ˢ (range (3^a))).filter (fun p => nz p.1 p.2 ≠ 0)

theorem card_cells (a : ℕ) : (cells a).card=6^a := by
  rw [cells,card_filter,sum_product]
  calc
    _ = ∑ x ∈ range (3^a), row x := by
      apply sum_congr rfl; intro x hx
      rw [←padded_row x _ (mem_range.mp hx)]
      apply sum_congr rfl; intro y _
      simp only [nz]; split <;> simp
    _ = 6^a := sum_rows a

private theorem coordinate_separated (d Q z x y : ℕ) (hQ : 0<Q) (h : Q≤d)
    (hx : d ∣ z+x) (hy : d ∣ z+y) (e : x/Q=y/Q) : x=y := by
  have one (x y : ℕ) (hx : d ∣ z+x) (hy : d ∣ z+y) (e : x/Q=y/Q) : ¬ x<y := by
    intro hxy
    have a := Nat.dvd_sub hy hx
    rw [show z+y-(z+x)=y-x by omega] at a
    have b := Nat.le_of_dvd (by omega : 0<y-x) a
    have f := Nat.div_add_mod x Q
    have g := Nat.div_add_mod y Q
    rw [e] at f
    have j := Nat.mod_lt x hQ
    have k := Nat.mod_lt y hQ
    omega
  have f := one x y hx hy e
  have g := one y x hy hx e.symm
  omega

/-- Translation-uniform grid count for an arbitrary aligned ternary square.
At scale 3^b <= d every occupied coarse cell contains at most one d-grid point. -/
theorem grid_packing (a b u v d : ℕ) (hbd : 3^b ≤ d) (S : Finset (ℕ × ℕ))
    (Sok : ∀ p ∈ S, p.1 < 3^(a+b) ∧ p.2 < 3^(a+b) ∧
      nz (3^(a+b)*u+p.1) (3^(a+b)*v+p.2) ≠ 0 ∧
      d ∣ 3^(a+b)*u+p.1 ∧ d ∣ 3^(a+b)*v+p.2) : S.card ≤ 6^a := by
  let Q := 3^b
  have hQ : 0<Q := pow_pos (by decide) _
  rw [←card_cells]
  apply card_le_card_of_injOn (fun p : ℕ × ℕ => (p.1/Q,p.2/Q))
  · intro p hp
    obtain ⟨hx,hy,cn,dx,dy⟩ := Sok p hp
    have hi : nz p.1 p.2 ≠ 0 := by
      intro z; rw [nz_block (a+b) u v p.1 p.2 hx hy,z,mul_zero] at cn; exact cn rfl
    have c' := nz_block b (p.1/Q) (p.2/Q) (p.1%Q) (p.2%Q)
      (Nat.mod_lt _ hQ) (Nat.mod_lt _ hQ)
    change nz (Q*(p.1/Q)+p.1%Q) (Q*(p.2/Q)+p.2%Q)=_ at c'
    rw [Nat.div_add_mod,Nat.div_add_mod] at c'
    apply mem_filter.mpr
    constructor
    · exact mem_product.mpr ⟨mem_range.mpr ((Nat.div_lt_iff_lt_mul hQ).mpr
          (by simpa [Q,pow_add] using hx)),mem_range.mpr ((Nat.div_lt_iff_lt_mul hQ).mpr
          (by simpa [Q,pow_add] using hy))⟩
    · intro z
      rw [z,zero_mul] at c'
      exact hi c'
  · intro p hp r hr hpr
    obtain ⟨_,_,_,dx,dy⟩ := Sok p hp
    obtain ⟨_,_,_,ex,ey⟩ := Sok r hr
    exact Prod.ext (coordinate_separated d Q _ _ _ hQ hbd dx ex (congrArg Prod.fst hpr))
      (coordinate_separated d Q _ _ _ hQ hbd dy ey (congrArg Prod.snd hpr))

/-- Number of nonzero coarse cells in a rectangle with k extra row digits.
All those high digits are free, since the corresponding column digits are zero. -/
def rect (k t : ℕ) : Finset (ℕ × ℕ) :=
  ((range (3^t*k)) ×ˢ (range (3^t))).filter (fun p => nz p.1 p.2 ≠ 0)

theorem card_rect (k t : ℕ) : (rect k t).card=k*6^t := by
  have box (u r j : ℕ) (hr : r<3^t) (hj : j<3^t) :
      nz (3^t*u+r) j=nz r j := by
    have e:=nz_block t u 0 r j hr hj
    simpa [show nz u 0=1 by simp [nz]] using e
  have block (u : ℕ) :
      (∑ r ∈ range (3^t), ∑ j ∈ range (3^t), nz (3^t*u+r) j)=6^t := by
    calc
      _ = ∑ r ∈ range (3^t), row r := by
        apply sum_congr rfl; intro r hr
        rw [←padded_row r (3^t) (mem_range.mp hr)]
        exact sum_congr rfl (fun j hj => box u r j (mem_range.mp hr) (mem_range.mp hj))
      _ = 6^t := sum_rows t
  have accum : ∀ K : ℕ, (∑ x ∈ range (3^t*K),∑ j ∈ range (3^t),nz x j)=K*6^t := by
    intro K; induction K with
    | zero => simp
    | succ K ih => rw [Nat.mul_succ,sum_range_add,ih,block,Nat.succ_mul]
  rw [rect,card_filter,sum_product]
  calc
    _ = ∑ x ∈ range (3^t*k),∑ j ∈ range (3^t),nz x j := by
      apply sum_congr rfl; intro x _
      apply sum_congr rfl; intro j _
      simp only [nz]; split <;> simp
    _ = k*6^t := accum k

def grid (H W d : ℕ) : Finset (ℕ × ℕ) :=
  ((range H) ×ˢ (range W)).filter fun p => nz p.1 p.2 ≠ 0 ∧ d ∣ p.1 ∧ d ∣ p.2

theorem grid_rect_bound (k t s d : ℕ) (hd : 3^s≤d) :
    (grid ((3^t*k)*3^s) (3^t*3^s) d).card ≤ k*6^t := by
  let Q := 3^s
  have hQ : 0<Q := pow_pos (by decide) _
  rw [←card_rect]
  apply card_le_card_of_injOn (fun p : ℕ × ℕ => (p.1/Q,p.2/Q))
  · intro p hp
    simp only [grid,mem_coe,mem_filter,mem_product,mem_range] at hp
    obtain ⟨⟨hx,hy⟩,cn,_,_⟩:=hp
    have cf:=nz_block s (p.1/Q) (p.2/Q) (p.1%Q) (p.2%Q)
       (Nat.mod_lt _ hQ) (Nat.mod_lt _ hQ)
    change nz (Q*(p.1/Q)+p.1%Q) (Q*(p.2/Q)+p.2%Q)=_ at cf
    rw [Nat.div_add_mod,Nat.div_add_mod] at cf
    apply mem_filter.mpr
    constructor
    · exact mem_product.mpr ⟨mem_range.mpr ((Nat.div_lt_iff_lt_mul hQ).mpr hx),
                           mem_range.mpr ((Nat.div_lt_iff_lt_mul hQ).mpr hy)⟩
    · intro e
      rw [e,zero_mul] at cf;exact cn cf
  · intro p hp r hr hpr
    have dx := (mem_filter.mp hp).2
    have ex := (mem_filter.mp hr).2
    exact Prod.ext
      (coordinate_separated d Q 0 _ _ hQ hd (by simpa using dx.2.1) (by simpa using ex.2.1)
        (congrArg Prod.fst hpr))
      (coordinate_separated d Q 0 _ _ hQ hd (by simpa using dx.2.2) (by simpa using ex.2.2)
        (congrArg Prod.snd hpr))
#print axioms grid_rect_bound
#print axioms grid_packing
#print axioms nz_block
#print axioms occupied_square
end Windmill.ThreeColors