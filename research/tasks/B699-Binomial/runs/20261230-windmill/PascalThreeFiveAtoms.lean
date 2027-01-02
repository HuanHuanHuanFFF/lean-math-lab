import PascalThreeHalf
set_option autoImplicit false
namespace Windmill.ThreeFiveAtoms
open Windmill.ThreeColors

/-- A selection takes no more copies of 3^h than row digit h supplies. -/
def Fits : Nat → Nat → Nat → Prop
| 0,_,_ => True
| k+1,n,j => j%3 ≤ n%3 ∧ Fits k (n/3) (j/3)

theorem support_eq {k n j : Nat} (hn:n<3^k) (hj:j<3^k) :
 nz n j = 1 ↔ Fits k n j := by
 induction k generalizing n j with
 | zero =>
   have a:n=0:=by simpa using hn
   have b:j=0:=by simpa using hj
   simp [a,b,nz,Fits]
 | succ k ih =>
   have z:=nz_digit (n/3) (j/3) (n%3) (j%3) (by omega) (by omega)
   rw [show 3*(n/3)+n%3=n by omega,show 3*(j/3)+j%3=j by omega] at z
   rw [pow_succ'] at hn hj
   rw [z];simp only [Fits]
   split_ifs with e
   · simp [e,ih (n:=n/3) (j:=j/3) (by omega) (by omega)]
   · simp [e]

/-- No proper, nonempty selection has weight zero mod 5. -/
def Atomic (k n : Nat) : Prop :=
 ∀ j, 0 < j → j<n → Fits k n j → ¬ 5∣j

def covered (n j : Nat) : Prop := nz n j = 0 ∨ ¬ 5∣j
theorem exact_rule {k n : Nat} (hn:n<3^k) (five:5∣n) :
 Atomic k n ↔ ∀ j, 3<j → 2*j≤n → covered n j := by
 constructor
 · intro at' j hj hi
   by_cases z : nz n j=0
   · exact Or.inl z
   · have one : nz n j=1 := by
       unfold nz at z ⊢; split_ifs <;> simp_all
     exact Or.inr (at' j (by omega) (by omega)
       ((support_eq hn (by omega : j<3^k)).mp one))
 · intro rule j jp jn fits dvd
   let t:=min j (n-j)
   have pt : 0<t := by dsimp [t];omega
   have td : 5∣t := by
     dsimp [t]
     rcases le_total j (n-j) with h|h
     · rw [min_eq_left h]; exact dvd
     · rw [min_eq_right h]; exact Nat.dvd_sub five dvd
   have tj : 3<t:= by have := Nat.le_of_dvd pt td;omega
   have th : 2*t≤n := by dsimp [t];omega
   have refl': nz n t=nz n j := by
     dsimp [t];rcases le_total j (n-j) with h|h
     · rw [min_eq_left h]
     · rw [min_eq_right h];unfold nz;rw [Nat.choose_symm (by omega : j≤n)]
   have one := (support_eq hn (by omega : j<3^k)).mpr fits
   rcases rule t tj th with ht|ht
   · omega
   · exact ht td

/-- A fixed-modulus Lucas implication, not a prime search. -/
theorem five_color {n j : Nat} (h:5∣n) (hj:¬5∣j) : 5∣n.choose j := by
 let _ : Fact (Nat.Prime 5) := ⟨by decide⟩
 have a:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (n:=n) (k:=j) (p:=5)
 have m : n%5=0 := Nat.mod_eq_zero_of_dvd h
 have d : 0<j%5 := by by_contra! b; exact hj (Nat.dvd_of_mod_eq_zero (by omega))
 change n.choose j%5=( (n%5).choose (j%5)*(n/5).choose (j/5))%5 at a
 rw [m,Nat.choose_eq_zero_of_lt d] at a
 apply Nat.dvd_of_mod_eq_zero;simpa using a

theorem atomic_original {k n : Nat} (hn:n<3^k) (five:5∣n) (res:n%9<3)
    (at' : Atomic k n) (j : Nat) (lo:3<j) (hi:2*j≤n) :
 ∃ p : Nat, p.Prime ∧ 3≤p ∧ p∣n.choose 3 ∧ p∣n.choose j := by
 rcases (exact_rule hn five).mp at' j lo hi with z|nz'
 · have ef:=fixed_col (n/9) (n%9) (by omega)
   rw [show 9*(n/9)+n%9=n by omega,if_pos res] at ef
   have cv (x : Nat) (h:nz n x=0) : 3∣n.choose x := by
     apply Nat.dvd_of_mod_eq_zero;simpa [nz] using h
   exact ⟨3,by decide,by decide,cv 3 ef,cv j z⟩
 · exact ⟨5,by decide,by decide,five_color five (by decide),five_color five nz'⟩

#print axioms support_eq
#print axioms exact_rule
#print axioms five_color
#print axioms atomic_original
end Windmill.ThreeFiveAtoms
