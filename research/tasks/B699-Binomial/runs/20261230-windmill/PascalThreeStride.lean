import PascalThreeRepunit
import Mathlib.Data.Nat.ModEq
set_option autoImplicit false
open Finset
namespace Windmill.ThreeColors

private theorem rep_add (Q k t : ℕ) : rep Q (k+t)=Q^t*rep Q k+rep Q t := by
  induction t with
  | zero=>simp [rep]
  | succ t ih=>rw [Nat.add_succ,rep,rep,pow_succ',ih];ring

theorem rep_pair (Q k : ℕ) : rep Q (2*k)=(Q+1)*rep (Q^2) k := by
  induction k with
  | zero=>simp [rep]
  | succ k ih=>
    rw [show 2*(k+1)=2*k+2 by omega,rep_add,ih]
    simp [rep];ring

private theorem rep_parity (Q k : ℕ) (oddQ:Q%2=1) : (rep Q k)%2=k%2 := by
  induction k with
  | zero=>rfl
  | succ k ih=>
    rw [rep,Nat.add_mod,Nat.mul_mod,oddQ,ih,one_mul];omega

private theorem cancel_odd (w h x : ℕ) (odd:w%2=1) : 2^h∣w*x ↔ 2^h∣x := by
  have c : (2^h).Coprime w := Nat.Coprime.pow_left _ (Nat.prime_two.coprime_iff_not_dvd.mpr
                                    (by rw [Nat.dvd_iff_mod_eq_zero];omega))
  exact c.dvd_mul_left

/-- Literal powers of two selecting an independent geometric row progression;
nothing in this lemma is about discovering a new divisor. -/
theorem rep_stride_one (h Q k : ℕ) (good:Q%4=1) :
   2^h ∣ rep Q k ↔ 2^h ∣ k := by
  induction h generalizing Q k with
  | zero=>simp
  | succ h ih =>
    have parity:=rep_parity Q k (by omega)
    by_cases even:k%2=0
    · let u:=k/2
      have eq:2*u=k:=by dsimp [u];omega
      let w:=(Q+1)/2
      have de:2*w=Q+1:=by dsimp [w];omega
      have odd:w%2=1:=by dsimp [w];omega
      have sq:Q^2%4=1 := by rw [pow_two,Nat.mul_mod,good]
      rw [←eq,rep_pair,←de,Nat.mul_assoc,pow_succ' 2 h,Nat.mul_dvd_mul_iff_left (by decide),
          Nat.mul_dvd_mul_iff_left (by decide),cancel_odd _ _ _ odd,ih _ _ sq]
    · constructor <;> intro H
      · have two : 2 ∣ rep Q k := (dvd_pow_self _ (by omega : h+1≠0)).trans H
        rw [Nat.dvd_iff_mod_eq_zero] at two;omega
      · have two : 2 ∣ k := (dvd_pow_self _ (by omega : h+1≠0)).trans H
        rw [Nat.dvd_iff_mod_eq_zero] at two;omega

theorem rep_stride_three (h Q k : ℕ) (good:Q%8=3) :
   2^(h+2) ∣ rep Q k ↔ 2^(h+1) ∣ k := by
  have parity:=rep_parity Q k (by omega)
  by_cases even:k%2=0
  · let u:=k/2
    have eq:2*u=k:=by dsimp [u];omega
    let w:=(Q+1)/4
    have de:4*w=Q+1:=by dsimp [w];omega
    have odd:w%2=1:=by dsimp [w];omega
    have sq:Q^2%4=1 := by rw [pow_two,Nat.mul_mod,show Q%4=3 by omega]
    rw [←eq,rep_pair,←de,Nat.mul_assoc,show 2^(h+2)=4*2^h by rw [pow_add];ring,
        pow_succ' 2 h,Nat.mul_dvd_mul_iff_left (by decide),Nat.mul_dvd_mul_iff_left (by decide),
        cancel_odd _ _ _ odd,rep_stride_one h (Q^2) u sq]
  · constructor <;> intro H
    · have two : 2 ∣ rep Q k := (dvd_pow_self _ (by omega : h+2≠0)).trans H
      rw [Nat.dvd_iff_mod_eq_zero] at two;omega
    · have two : 2 ∣ k := (dvd_pow_self _ (by omega : h+1≠0)).trans H
      rw [Nat.dvd_iff_mod_eq_zero] at two;omega

private theorem three_mod_eight (d : ℕ) :
    (3^d)%8=if d%2=0 then 1 else 3 := by
  induction d with
  | zero=>decide
  | succ d ih=>rw [pow_succ,Nat.mul_mod,ih];split_ifs <;> norm_num at * <;> omega

theorem third_stride (d k : ℕ) :
   (2^56∣rep (3^d) k) ↔ (if d%2=0 then 2^56∣k else 2^55∣k) := by
  have b:=three_mod_eight d
  by_cases p:d%2=0
  · rw [if_pos p] at b;rw [if_pos p];exact rep_stride_one 56 _ _ (by omega)
  · rw [if_neg p] at b;rw [if_neg p];exact rep_stride_three 54 _ _ b

theorem stride_filtered_misses (d j : ℕ) (hd:0<d) :
  (line (3^d) 1 j=1 ∧ 2^56∣3^d*j+1) ↔
  ∃ h,j=rep (3^d) h ∧ (if d%2=0 then 2^56∣h+1 else 2^55∣h+1) := by
  constructor
  · rintro ⟨col,stride⟩
    obtain ⟨h,rfl⟩:=(power_one hd j).1 col
    exact ⟨h,rfl,(third_stride d (h+1)).1 stride⟩
  · rintro ⟨h,rfl,stride⟩
    exact ⟨(power_one hd _).2 ⟨h,rfl⟩,(third_stride d (h+1)).2 stride⟩

#print axioms third_stride
#print axioms stride_filtered_misses
end Windmill.ThreeColors