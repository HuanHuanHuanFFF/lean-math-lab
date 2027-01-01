import PascalThreePacking
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.ModEq
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
/-- Translate a parametrized arithmetic line, keeping the modulus fixed in applications. -/
private theorem onto {L a : ℕ} (p:0<L) (unit : L.Coprime a) (e t : ℕ) (ht:t<L) :
    ∃ k<L,(a*k+e)%L=t := by
  let fn (i : Fin L) : Fin L := ⟨(a*i.val+e)%L,Nat.mod_lt _ p⟩
  have h : Function.Injective fn := by
    intro i j h
    have x : a*i.val+e ≡ a*j.val+e [MOD L] := congrArg Fin.val h
    have y:=Nat.ModEq.cancel_left_of_coprime unit (Nat.ModEq.add_right_cancel' e x)
    apply Fin.ext
    change i.val%L=j.val%L at y
    simpa [Nat.mod_eq_of_lt i.isLt,Nat.mod_eq_of_lt j.isLt] using y
  obtain ⟨k,eq⟩ := Finite.surjective_of_injective h (⟨t,ht⟩ : Fin L)
  exact ⟨k.val,k.isLt,congrArg Fin.val eq⟩

private theorem determinant {L a b e f k0 k1 c d : ℕ}
    (cold : (b*k1+f)%L=(b*k0+f)%L+c) (rowd : (a*k1+e)%L=(a*k0+e)%L+d) :
    a*c ≡ b*d [MOD L] := by
  have step (x y t : ℕ) (h:y%L=x%L+t) : y ≡ x+t [MOD L] := by
    calc y ≡ y%L [MOD L] := (Nat.mod_modEq ..).symm
         _ = x%L+t := h
         _ ≡ x+t [MOD L] := (Nat.mod_modEq ..).add_right t
  have A := (step _ _ _ cold).mul_left a
  have B := (step _ _ _ rowd).mul_left b
  have id : a*(b*k1+f)+b*(a*k0+e)=b*(a*k1+e)+a*(b*k0+f) := by ring
  have rel := (A.add_right (b*(a*k0+e))).symm
  rw [id] at rel
  have res := rel.trans (B.add_right (a*(b*k0+f)))
  have : a*c+(a*(b*k0+f)+b*(a*k0+e)) ≡ b*d+(a*(b*k0+f)+b*(a*k0+e)) [MOD L] := by
    convert res using 1 <;> ring
  exact Nat.ModEq.add_right_cancel' _ this

private theorem lowHole {L a b : ℕ} (Lbig:1<L) (bpos:0<b) (ba:b<a) (aL:a<L)
     (unit:L.Coprime a ∨ L.Coprime b) (e f : ℕ) :
     ∃ t<L,(a*t+e)%L<(b*t+f)%L := by
  by_contra! invalid
  have ruling (c d : ℕ) (h:a*c ≡ b*d [MOD L]) (c0:c≤1) (d0:d≤1) :
      c=0 ∧ d=0 := by
    change a*c%L=b*d%L at h
    have aa:a*c<L:=(by nlinarith : a*c≤a).trans_lt aL
    have bb:b*d<L:=(by nlinarith : b*d≤b).trans_lt (ba.trans aL)
    rw [Nat.mod_eq_of_lt aa,Nat.mod_eq_of_lt bb] at h
    interval_cases c <;> interval_cases d <;> simp_all
  rcases unit with left|right
  · obtain ⟨k0,h0,v0⟩:=onto (by omega) left e 0 (by omega)
    obtain ⟨k1,h1,v1⟩:=onto (by omega) left e 1 Lbig
    have z : (b*k0+f)%L=0 := by have :=invalid k0 h0;omega
    have one : (b*k1+f)%L≤1 := by have :=invalid k1 h1;omega
    have det:=determinant (L:=L) (a:=a) (b:=b) (e:=e) (f:=f) (k0:=k0) (k1:=k1) (c:=(b*k1+f)%L) (d:=1) (by rw [z,zero_add]) (by rw [v0,v1])
    have :=ruling _ _ det one (by decide);omega
  · obtain ⟨k1,h1,v1⟩:=onto (by omega) right f (L-1) (by omega)
    obtain ⟨k0,h0,v0⟩:=onto (by omega) right f (L-2) (by omega)
    have mx1:=Nat.mod_lt (a*k1+e) (by omega : 0<L)
    have mx0:=Nat.mod_lt (a*k0+e) (by omega : 0<L)
    have x:=invalid k1 h1
    have y:=invalid k0 h0
    let d:=(a*k1+e)%L-(a*k0+e)%L
    have hd:d≤1 := by dsimp [d];omega
    have det:=determinant (L:=L) (a:=a) (b:=b) (e:=e) (f:=f) (k0:=k0) (k1:=k1) (c:=1) (d:=d) (by rw [v0,v1];omega) (by dsimp [d];omega)
    have :=ruling _ _ det (by decide) hd;omega

def ray (a b e f k : ℕ) := nz (a*k+e) (b*k+f)

private theorem blocks (g : ℕ→ℕ) (D w : ℕ) :
  (∑ k∈range (D*w),g k)=∑ v∈range w, ∑ r∈range D,g (D*v+r) := by
  induction w with
  | zero => simp
  | succ w ih => rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

private theorem ray_block (t a b e f v r : ℕ) :
  ray a b e f (3^t*v+r)=
    nz ((a*r+e)%(3^t)) ((b*r+f)%(3^t)) *
    ray a b ((a*r+e)/(3^t)) ((b*r+f)/(3^t)) v := by
  let L:=3^t
  have h :0<L:=pow_pos (by decide) _
  have decomp (x y : ℕ) : x*(L*v+r)+y=L*(x*v+((x*r+y)/L))+(x*r+y)%L := by
    calc
      _ = L*(x*v)+(x*r+y) := by ring
      _ = L*(x*v)+(L*((x*r+y)/L)+(x*r+y)%L) := by rw [Nat.div_add_mod]
      _ = _ := by ring
  unfold ray
  change nz (a*(L*v+r)+e) (b*(L*v+r)+f)=_
  rw [decomp,decomp]
  exact (nz_block t _ _ _ _ (Nat.mod_lt _ h) (Nat.mod_lt _ h)).trans (Nat.mul_comm ..)

private theorem lost_slot {L a b : ℕ} (Lbig:1<L) (bpos:0<b) (ba:b<a) (aL:a<L)
    (unit:L.Coprime a ∨ L.Coprime b) (e f : ℕ) :
   (∑ r∈range L,nz ((a*r+e)%L) ((b*r+f)%L)) ≤ L-1 := by
  obtain ⟨u,hu,bad⟩:=lowHole Lbig bpos ba aL unit e f
  rw [←Finset.sum_erase_add _ _ (mem_range.mpr hu),show nz ((a*u+e)%L) ((b*u+f)%L)=0 by
    simp [nz,Nat.choose_eq_zero_of_lt bad],add_zero]
  calc
    _ ≤ ∑ _∈(range L).erase u,1 := by
      apply sum_le_sum;intro r _;simp [nz];split_ifs <;> omega
    _ = L-1 := by simp [mem_range.mpr hu]

/-- Every primitive nondegenerate slope loses at least one full low-digit word
in every intercept state, not just on the initial line. Thus its support along
columns is uniformly sublinear in the length of the parameter interval. -/
theorem ray_power_saving (a b e f t m : ℕ) (hb:0<b) (hba:b<a) (ha:a<3^t)
    (unit:(3^t).Coprime a ∨ (3^t).Coprime b) :
  (∑ k∈range ((3^t)^m), ray a b e f k) ≤ (3^t-1)^m := by
  let L:=3^t
  induction m generalizing e f with
  | zero => simp [ray,nz];split_ifs <;> omega
  | succ m ih =>
    rw [pow_succ',blocks,sum_comm]
    calc
      _ = ∑ r∈range L, nz ((a*r+e)%L) ((b*r+f)%L)*
         (∑ v∈range (L^m),ray a b ((a*r+e)/L) ((b*r+f)/L) v) := by
        apply sum_congr rfl;intro r _
        rw [mul_sum]
        apply sum_congr rfl;intro v _;exact ray_block t a b e f v r
      _ ≤ ∑ r∈range L, nz ((a*r+e)%L) ((b*r+f)%L)*(L-1)^m := by
        apply sum_le_sum;intro r _;exact Nat.mul_le_mul_left _ (ih _ _)
      _ ≤ _ := by
        rw [←sum_mul,pow_succ']
        exact Nat.mul_le_mul_right _ (lost_slot (by omega) hb hba ha unit e f)

#print axioms ray_power_saving
end Windmill.ThreeColors