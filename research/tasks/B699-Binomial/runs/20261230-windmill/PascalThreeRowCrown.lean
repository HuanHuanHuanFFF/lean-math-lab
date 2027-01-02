import PascalThreeFiveAtoms
set_option autoImplicit false
namespace Windmill.TernaryRowCrown
open Windmill.ThreeColors

/-- The bottom k trits of a row determine its Pascal nonzero mask below column 3^k. -/
theorem low_mask (k v r j : ℕ) (hr : r < 3^k) (hj : j < 3^k) :
 nz (3^k*v+r) j = nz r j := by
 induction k generalizing v r j with
 | zero =>
   have rr:r=0:=by simpa using hr
   have jj:j=0:=by simpa using hj
   simp [rr,jj,nz]
 | succ k ih =>
   rw [pow_succ'] at *
   have e : 3*3^k*v+r = 3*(3^k*v+r/3)+r%3 := by
     rw [Nat.mul_assoc,Nat.mul_add];omega
   have dj : 3*(j/3)+j%3=j := by omega
   have dr : 3*(r/3)+r%3=r := by omega
   have u := nz_digit (3^k*v+r/3) (j/3) (r%3) (j%3) (by omega) (by omega)
   have w := nz_digit (r/3) (j/3) (r%3) (j%3) (by omega) (by omega)
   rw [dj] at u
   rw [dr,dj] at w
   rw [e,u,w,ih v (r/3) (j/3) (by omega) (by omega)]

/-- The exact largest nonzero column in the legal half-row with leading digit one
(before imposing the strict lower cutoff j>3) is r. -/
theorem crown (k r : ℕ) (hr : r < 3^k) :
 nz (3^k+r) r = 1 ∧ 2*r ≤ 3^k+r ∧
 ∀ j, r<j → 2*j≤3^k+r → nz (3^k+r) j = 0 := by
 have lc (j : ℕ) (hj:j<3^k) : nz (3^k+r) j = nz r j := by
   simpa using low_mask k 1 r j hr hj
 refine ⟨by rw [lc r hr]; simp [nz],by omega,?_⟩
 intro j h h'
 rw [lc j (by omega)]
 simp [nz,Nat.choose_eq_zero_of_lt h]

theorem fixed_three_band (k r j : ℕ) (hr:r<3^k)
   (res : (3^k+r)%9 < 3) (lo:r<j) (hi:2*j≤3^k+r) :
  3 ∣ (3^k+r).choose 3 ∧ 3 ∣ (3^k+r).choose j := by
 let n := 3^k+r
 have nrepr : 9*(n/9)+n%9=n := by omega
 have ef := fixed_col (n/9) (n%9) (by omega)
 rw [nrepr,if_pos (show n%9<3 from res)] at ef
 have ej := (crown k r hr).2.2 j lo hi
 have convert' (x : ℕ) (z : nz n x = 0) : 3 ∣ n.choose x := by
   apply Nat.dvd_of_mod_eq_zero
   simpa [nz] using z
 exact ⟨convert' 3 ef, convert' j ej⟩

/-- This is a conditional adapter, not a local replay of P. Lee's independent theorem.
The two limbs keep the same n, 3, j in the conclusion. -/
theorem row_from_lee (n k r : ℕ) (hn : n=3^k+r) (hr:r<3^k)
   (res:n%9<3) (rad:18*r^2*(r-1)^2 ≤ (n-2)*(n-1)^2)
   (lee : ∀ j, 3<j → 2*j≤n →
      (∀ p : ℕ, p.Prime → p ∣ Nat.gcd (n.choose 3) (n.choose j) → p=2) →
      (n-2)*(n-1)^2 < 18*j^2*(j-1)^2) :
   ∀ j, 3<j → 2*j≤n → ∃ p : ℕ, p.Prime ∧ 3≤p ∧
       p ∣ n.choose 3 ∧ p ∣ n.choose j := by
 intro j hj hi
 by_cases h:r<j
 · subst n
   exact ⟨3,by decide,by decide,fixed_three_band k r j hr res h hi⟩
 · by_contra! no
   have small (p : ℕ) (pp : p.Prime) (d : p∣Nat.gcd (n.choose 3) (n.choose j)) : p=2 := by
     obtain ⟨d₁,d₂⟩ := Nat.dvd_gcd_iff.mp d
     have b := no p pp
     by_cases ge : 3≤p
     · exact False.elim (b ge d₁ d₂)
     · have := pp.two_le;omega
   have imp := lee j hj hi small
   have bound : 18*j^2*(j-1)^2 ≤ 18*r^2*(r-1)^2 := by
     gcongr <;> omega
   omega
/-- An explicit infinite set of entire rows of the original i=3 problem,
without the conditional Lee adapter.  Both certified moduli are fixed. -/
theorem sparse_full_row (h t j : ℕ) (hh:2≤h)
    (lo:3<j) (hi:2*j≤3^(h+(4*t+2))+3^h) :
 ∃ p : ℕ, p.Prime ∧ 3≤p ∧ p∣(3^(h+(4*t+2))+3^h).choose 3 ∧
                              p∣(3^(h+(4*t+2))+3^h).choose j := by
 let k:=h+(4*t+2)
 let n:=3^k+3^h
 change ∃ p : ℕ, p.Prime ∧ 3≤p ∧ p∣n.choose 3 ∧ p∣n.choose j
 have hk:h<k := by dsimp [k];omega
 have lepow : (3:ℕ)^h<3^k := Nat.pow_lt_pow_right (by decide) hk
 have d9 (a:ℕ) (ha:2≤a) : 9∣(3:ℕ)^a := by
   exact ⟨3^(a-2),by rw [←show (3:ℕ)^2=9 by decide,←pow_add];congr 1;omega⟩
 have n9:9∣n := Nat.dvd_add (d9 k (by omega)) (d9 h hh)
 have res:n%9<3 := by rw [Nat.mod_eq_zero_of_dvd n9];decide
 have cyc : (3:ℕ)^(4*t+2)%5=4 := by
   rw [pow_add,pow_mul,Nat.mul_mod,Nat.pow_mod];norm_num
 have n5:5∣n := by
   change 5∣3^(h+(4*t+2))+3^h
   rw [pow_add,←Nat.mul_add_one]
   apply dvd_mul_of_dvd_right
   exact Nat.dvd_of_mod_eq_zero (by omega)
 by_cases up:3^h<j
 · exact ⟨3,by decide,by decide,fixed_three_band k (3^h) j lepow res up hi⟩
 by_cases atp:j=3^h
 · have nd:¬5∣j := by
     rw [atp]
     exact fun z => (by decide : ¬5∣3) ((by decide : Nat.Prime 5).dvd_of_dvd_pow z)
   exact ⟨5,by decide,by decide,Windmill.ThreeFiveAtoms.five_color n5 (by decide),
      Windmill.ThreeFiveAtoms.five_color n5 nd⟩
 · have lt:j<3^h := by omega
   have e:=low_mask k 1 (3^h) j lepow (lt_trans lt lepow)
   have f:=low_mask h 1 0 j (by positivity) lt
   simp only [mul_one,add_zero] at e f
   have zero : nz n j=0 := by
     change nz (3^k+3^h) j=0
     rw [e,f]; simp [nz,Nat.choose_eq_zero_of_lt (by omega : 0<j)]
   have ef:=fixed_col (n/9) (n%9) (by omega)
   rw [show 9*(n/9)+n%9=n by omega,if_pos res] at ef
   have cv (x : ℕ) (g:nz n x=0) : 3∣n.choose x := by
     apply Nat.dvd_of_mod_eq_zero;simpa [nz] using g
   exact ⟨3,by decide,by decide,cv 3 ef,cv j zero⟩

/-- Along a row divisible by 5^a its entries below 5^a except column 0
are all zero modulo 5. -/
theorem five_block (a n j : ℕ) (d : 5^a ∣ n) (pos : 0<j) (lt : j<5^a) :
 5 ∣ n.choose j := by
 induction a generalizing n j with
 | zero => simp at lt; omega
 | succ a ih =>
   rw [pow_succ'] at d lt
   obtain ⟨t,hn⟩ := d
   have n5 : 5∣n := by use 5^a*t; rw [hn];ring
   by_cases j5 : 5∣j
   · let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
     have rem := Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=j) (p:=5)
     change n.choose j % 5 = ( (n%5).choose (j%5)*(n/5).choose (j/5))%5 at rem
     rw [Nat.mod_eq_zero_of_dvd n5,Nat.mod_eq_zero_of_dvd j5] at rem
     have hu:n/5=5^a*t := by rw [hn,Nat.mul_assoc];omega
     have dv : 5^a ∣ n/5 := ⟨t,hu⟩
     have jp : 0<j/5 := by have := Nat.le_of_dvd pos j5;omega
     have e:=ih (n/5) (j/5) dv jp (by omega)
     apply Nat.dvd_of_mod_eq_zero
     simpa [Nat.mod_eq_zero_of_dvd e] using rem
   · exact Windmill.ThreeFiveAtoms.five_color n5 j5

/-- Complete unconditional rows, using the same original column and only two
fixed colors. No hypothesis about other factors or about an external theorem. -/
theorem overlap_full_row (n k r a : ℕ) (shape : n=3^k+r) (small:r<3^k)
    (row3:n%9<3) (p5:5^a∣n) (wide:r<5^a) (base:3<5^a) :
    ∀ j, 3<j → 2*j≤n →
       ∃ p : ℕ, p.Prime ∧ 3≤p ∧ p∣n.choose 3 ∧ p∣n.choose j := by
 intro j lo hi
 by_cases top : r<j
 · subst n
   exact ⟨3,by decide,by decide,fixed_three_band k r j small row3 top hi⟩
 · exact ⟨5,by decide,by decide,five_block a n 3 p5 (by omega) base,
     five_block a n j p5 (by omega) (by omega)⟩

/-- On the public odd-part confinement, a five-power interval in the odd
part cannot extend even as far as the already known j²<n low-column range. -/
theorem residual_inside_square (h u n L j : ℕ) (hn : n=2^h*u)
    (hu : 3*u^3<2^h) (jL : j<L) (Lu:L≤u) : j^2<n := by
 have up : 0<u := by omega
 have z:=Nat.mul_lt_mul_of_pos_right hu up
 rw [←hn] at z
 calc j^2 ≤ u^2 := by gcongr;omega
      _ ≤ 3*u^3*u := by nlinarith [Nat.mul_self_le_mul_self (show 1≤u by omega)]
      _ < n := z

#print axioms residual_inside_square
#print axioms five_block
#print axioms overlap_full_row
#print axioms sparse_full_row
#print axioms low_mask
#print axioms crown
#print axioms fixed_three_band
#print axioms row_from_lee
end Windmill.TernaryRowCrown