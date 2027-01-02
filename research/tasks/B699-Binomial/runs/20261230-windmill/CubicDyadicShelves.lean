import CubicTransverse
import PascalThreeRowCrown
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
set_option autoImplicit false

namespace Windmill.CubicDyadicShelves
open Windmill699

theorem multiply_column {n i : ℕ} (hn : 0<n) (hi : 0 < i) : n ∣ n.choose i*i := by
  obtain ⟨a,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hn)
  obtain ⟨b,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hi)
  exact ⟨a.choose b,(Nat.add_one_mul_choose_eq a b).symm⟩

/-- On the complementary proposition, a prescribed row divisor coprime to six
also divides the column label. No algorithm for finding an unknown prime. -/
theorem row_divisor {n j u : ℕ} (hn : 0<n) (hj : 3<j) (du : u∣n)
    (hu : u.Coprime 6) (bad : ¬Good n 3 j) : u∣j := by
  have cp : u.Coprime 3 := Nat.Coprime.of_dvd_right (by decide : 3∣6) hu
  have d₃ : u∣n.choose 3 := cp.dvd_of_dvd_mul_right (du.trans (multiply_column (i:=3) hn (by decide)))
  have not2 : ¬2∣u := fun h => (by decide : ¬2∣1) (hu ▸ Nat.dvd_gcd h (by decide))
  have aux : u.Coprime (n.choose j) := by
    apply Nat.coprime_of_dvd
    intro q hp hq hcol
    have ge : 3 ≤ q := by
      by_contra! sm
      have : q=2 := by have := hp.two_le;omega
      exact not2 (this ▸ hq)
    exact bad ⟨q,hp,ge,hq.trans d₃,hcol⟩
  exact aux.dvd_of_dvd_mul_left (du.trans (multiply_column (i:=j) hn (by omega)))

def mass (j c : ℤ) : ℤ := j^2*c^2*(j-1)*(c-1)

theorem local_mass {n j : ℤ}
    (h₁ : n-1∣3*j*(j-1)) (h₂ : n-2∣6*j*(n-j)*(n-2*j)) :
    (n-1)^3*(n-2)^2 ∣ 432*mass j (n-j) := by
  let c:=n-j
  obtain ⟨A,hA⟩ := h₁
  have hz : 3*j*c=(n-1)*(3*j-A) := by dsimp [c];linear_combination -hA
  have hc : 3*c*(c-1)=(n-1)*(3*n-6*j+A) := by dsimp [c];linear_combination hA
  have one : (n-1)^3∣27*mass j c := by
    refine ⟨A*(3*j-A)*(3*n-6*j+A),?_⟩
    calc
      27*mass j c=(3*j*(j-1))*(3*j*c)*(3*c*(c-1)) := by unfold mass;ring
      _=_ := by rw [hA,hz,hc];ring
  obtain ⟨B,hB⟩ := h₂
  have hz₂ : 12*j*c*(j-1)=(n-2)*(6*j*c-B) := by dsimp [c];linear_combination -hB
  have two : (n-2)^2∣144*mass j c := by
    refine ⟨(6*j*c-B)*(12*j*c)-(6*j*c-B)^2,?_⟩
    calc
      144*mass j c=(n-2)*(12*j*c)*(12*j*c*(j-1))-(12*j*c*(j-1))^2 := by unfold mass;dsimp [c];ring
      _=_ := by rw [hz₂];ring
  have cop : IsCoprime (n-1) (n-2) := ⟨1,-1,by ring⟩
  apply (cop.pow_left.pow_right : IsCoprime ((n-1)^3) ((n-2)^2)).mul_dvd
  · obtain ⟨q,hq⟩:=one
    exact ⟨16*q,by change 432*mass j c=_;linear_combination 16*hq⟩
  · obtain ⟨q,hq⟩:=two
    exact ⟨3*q,by change 432*mass j c=_;linear_combination 3*hq⟩

theorem denominator {n j u : ℤ} (dn : u∣n) (dj : u∣j) (odd : ∃ k:ℤ,u=2*k+1)
    (h₁ : n-1∣3*j*(j-1)) (h₂ : n-2∣6*j*(n-j)*(n-2*j)) :
    (n-1)^3*(n-2)^2*u^4 ∣ 432*mass j (n-j) := by
  obtain ⟨a,ha⟩ := dn
  obtain ⟨b,hb⟩ := dj
  obtain ⟨c,hc⟩ := odd
  have cr : IsCoprime (n-1) u := ⟨-1,a,by rw [ha];ring⟩
  have cz : IsCoprime (n-2) u := ⟨c,1-c*a,by rw [ha];linear_combination hc⟩
  apply ((cr.pow_left.mul_left cz.pow_left).pow_right : IsCoprime ((n-1)^3*(n-2)^2) (u^4)).mul_dvd (local_mass h₁ h₂)
  refine ⟨432*b^2*(a-b)^2*(j-1)*(n-j-1),?_⟩
  unfold mass;rw [ha,hb];ring

/-- Elementary endpoint estimate at the actual original predicate. The constant
is deliberately round; the stronger classical discriminant bound is separate. -/
theorem endpoint {n j u : ℕ} (hj : 3<j) (hh : 2*j≤n) (du : u∣n)
    (cu : u.Coprime 6) (bad : ¬Good n 3 j) :
    u^4*n^2 ≤ 13824*j^3 := by
  have h4 := cubic_bad_four bad hj (by omega)
  have hn : 8≤n := by omega
  have oddr : (n-1).Coprime 2 := by
    rw [Nat.coprime_comm,Nat.prime_two.coprime_iff_not_dvd]
    omega
  have a := cubic_first_dvd bad hj (by omega) oddr
  have b := cubic_common (a:=j) (b:=n) (m:=1) (t:=2) bad hj (by omega)
    (by decide) (by decide) (by simp) (by simp) (by omega)
  have h₁ : (n:ℤ)-1∣3*(j:ℤ)*(j-1) := by
    have h : (((n-1:ℕ):ℤ))∣((3*j*(j-1):ℕ):ℤ) := by exact_mod_cast a
    push_cast [Nat.cast_sub (show 1≤n by omega),Nat.cast_sub (show 1≤j by omega)] at h
    exact h
  have h₂ : (n:ℤ)-2∣6*(j:ℤ)*((n:ℤ)-j)*((n:ℤ)-2*j) := by
    have h : (((n-2:ℕ):ℤ))∣((6*j*((n-j)*(n-2*j)):ℕ):ℤ) := by exact_mod_cast b
    push_cast [Nat.cast_sub (show 2≤n by omega),Nat.cast_sub (show j≤n by omega),Nat.cast_sub hh] at h
    simpa [mul_assoc] using h
  have jdiv := row_divisor (by omega) hj du cu bad
  have no2 : ¬2∣u := fun h => (by decide : ¬2∣1) (cu ▸ Nat.dvd_gcd h (by decide))
  have ou : ∃ k:ℤ,(u:ℤ)=2*k+1 := by
    refine ⟨((u/2:ℕ):ℤ),?_⟩
    exact_mod_cast (show u=2*(u/2)+1 by omega)
  have dn : (u:ℤ)∣(n:ℤ) := by exact_mod_cast du
  have dj : (u:ℤ)∣(j:ℤ) := by exact_mod_cast jdiv
  have hd := denominator dn dj ou h₁ h₂
  have np : 8 ≤ (n:ℤ) := by exact_mod_cast hn
  have jp : 3 < (j:ℤ) := by exact_mod_cast hj
  have jsmall : 2*(j:ℤ)≤n := by exact_mod_cast hh
  have nh : 0<(n:ℤ) := by omega
  have rn : 0<(n:ℤ)-1 := by omega
  have zn : 0<(n:ℤ)-2 := by omega
  have cpos : 0<(n:ℤ)-j := by omega
  have cpos' : 0<(n:ℤ)-j-1 := by omega
  have jpos' : 0<(j:ℤ)-1 := by omega
  have up : 0≤(u:ℤ) := by positivity
  have mpos : 0<432*mass (j:ℤ) (n-j) := by unfold mass;positivity
  have ineq := Int.le_of_dvd mpos hd
  have scale : (n:ℤ)^5≤32*(n-1)^3*(n-2)^2 := by
    calc
      (n:ℤ)^5 = n^3*n^2 := by ring
      _ ≤ (2*((n:ℤ)-1))^3*(2*((n:ℤ)-2))^2 := by gcongr <;> omega
      _ = _ := by ring
  have mu : mass (j:ℤ) (n-j) ≤ (j:ℤ)^3*(n:ℤ)^3 := by
    unfold mass
    calc
      _ ≤ (j:ℤ)^2*(n:ℤ)^2*j*n := by gcongr <;> omega
      _ = _ := by ring
  have aux : (n:ℤ)^3*((u:ℤ)^4*n^2) ≤ (n:ℤ)^3*(13824*(j:ℤ)^3) := calc
    _ = (n:ℤ)^5*(u:ℤ)^4 := by ring
    _ ≤ (32*(n-1)^3*(n-2)^2)*(u:ℤ)^4 := mul_le_mul_of_nonneg_right scale (by positivity)
    _ = 32*(((n:ℤ)-1)^3*(n-2)^2*(u:ℤ)^4) := by ring
    _ ≤ 32*(432*mass (j:ℤ) (n-j)) := by gcongr
    _ ≤ 32*(432*((j:ℤ)^3*(n:ℤ)^3)) := by gcongr
    _ = _ := by ring
  have out : (u:ℤ)^4*(n:ℤ)^2 ≤ 13824*(j:ℤ)^3 := le_of_mul_le_mul_left aux (by positivity)
  exact_mod_cast out

/-- Every legal column in this actual row is good, with no analytic, external,
or conditional input. This does not assert a whole-index theorem. -/
theorem complete_shelf {k r n u : ℕ} (row : n=3^k+r) (hr : r<3^k)
    (res : n%9<3) (du : u∣n) (cu : u.Coprime 6)
    (width : 13824*r^3<u^4*n^2) :
    ∀ j, 3<j → 2*j≤n → Good n 3 j := by
  intro j hj hh
  by_cases high : r<j
  · have a := Windmill.TernaryRowCrown.fixed_three_band k r j hr (row ▸ res) high (row ▸ hh)
    exact row ▸ ⟨3,by decide,by decide,a.1,a.2⟩
  · by_contra! nogood
    have lo := endpoint hj hh du cu nogood
    have small := Nat.pow_le_pow_left (show j≤r by omega) 3
    omega

/-- A 203-bit row. The old n^(3/4) endpoint certificate alone does not span
its ternary remainder. Every legal original column is verified. -/
abbrev U : ℕ := 2016792912961
abbrev R : ℕ := 60867538352347327778867035395346060978092330550783
abbrev E : ℕ := 11790184577799450709873220189191385701073557653253933439647744

theorem original_E (j : ℕ) (hj : 3<j) (hh : 2*j≤E) : Good E 3 j :=
  complete_shelf (k:=128) (r:=R) (u:=U) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) j hj hh

/-- A whole family at one fifth: B=2^m, D=B^12 and B^15<P≤3B^15
with P an exact ternary power. Offsets t are distinct, not repeated labels. -/
def ternaryIndex (B : ℕ) := Nat.log 3 (B^15)+1
def shelfOdd (B t : ℕ) := 18*((3^ternaryIndex B)/(18*B^12)+1+t)+1
def shelfN (B t : ℕ) := B^12*shelfOdd B t

theorem shelf_inj {B : ℕ} (hb : 0<B) : Function.Injective (shelfN B) := by
  intro t t' he
  have bp : 0<B^12 := pow_pos hb _
  unfold shelfN at he
  have hu := Nat.eq_of_mul_eq_mul_left bp he
  unfold shelfOdd at hu
  omega

theorem shelf_family (m t : ℕ) (ht : 512*(t+1)≤(2^m)^2) :
    let B:=2^m; let u:=shelfOdd B t; let n:=shelfN B t
    B^15<n ∧ n≤4*B^15 ∧ B^3≤u ∧ u≤4*B^3 ∧ u%2=1 ∧ n=B^12*u ∧
    ∀ j, 3<j → 2*j≤n → Good n 3 j := by
  let B:=2^m
  let D:=B^12
  let P:=3^ternaryIndex B
  let v:=P/(18*D)
  let u:=shelfOdd B t
  let n:=shelfN B t
  let r:=n-P
  change B^15<n ∧ n≤4*B^15 ∧ B^3≤u ∧ u≤4*B^3 ∧ u%2=1 ∧ n=D*u ∧ _
  have bp : 0<B := pow_pos (by decide) m
  have dp : 0<D := pow_pos bp _
  have pl : B^15<P := Nat.lt_pow_succ_log_self (b:=3) (by decide) _
  have pu : P≤3*B^15 := by
    change 3^(Nat.log 3 (B^15)+1)≤3*B^15
    rw [pow_succ']
    exact Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ (by positivity))
  have uv : u=18*(v+1+t)+1 := rfl
  have nv : n=D*u := rfl
  have divlo : (18*D)*v ≤ P := Nat.mul_div_le _ _
  have divhi : P < (18*D)*(v+1) := Nat.lt_mul_div_succ _ (by positivity)
  have nbig : (18*D)*(v+1) ≤ n := by rw [nv,uv];nlinarith
  have pr : P<n := lt_of_lt_of_le divhi nbig
  have nr : P+r=n := Nat.add_sub_of_le (Nat.le_of_lt pr)
  have lo : B^15<n := lt_trans pl pr
  have ub : B^3≤u := by
    apply Nat.le_of_mul_le_mul_left (c:=D) _ dp
    calc D*B^3=B^15 := by dsimp [D];ring
         _≤D*u := by omega
  have rem : r≤19*(t+1)*D := by
    have id : n=(18*D)*v+(18*t+19)*D := by rw [nv,uv];ring
    have ed : (18*t+19)*D ≤ 19*(t+1)*D := Nat.mul_le_mul_right _ (by omega)
    omega
  have hsmall : 24*r<B^14 := by
    calc
      24*r ≤ 24*(19*(t+1)*D) := Nat.mul_le_mul_left _ rem
      _ = (456*(t+1))*D := by ring
      _ < (512*(t+1))*D := Nat.mul_lt_mul_of_pos_right (by omega) dp
      _ ≤ B^2*D := Nat.mul_le_mul_right D ht
      _ = B^14 := by dsimp [D];ring
  have mono : B^14≤B^15 := Nat.pow_le_pow_right bp (by decide)
  have nh : n ≤ 4*B^15 := by omega
  have uh : u≤4*B^3 := by
    apply Nat.le_of_mul_le_mul_left (c:=D) _ dp
    calc D*u=n := rfl
         _≤4*B^15 := nh
         _=D*(4*B^3) := by dsimp [D];ring
  have dmod : D%9=1 := by
    change ((2:ℕ)^m)^12%9=1
    rw [←pow_mul,Nat.mul_comm,pow_mul,Nat.pow_mod]
    simp
  have umod : u%9=1 := by omega
  have res : n%9<3 := by rw [nv,Nat.mul_mod,dmod,umod];decide
  have cu : u.Coprime 6 := by
    have id : u=1+6*(3*(v+1+t)) := by rw [uv];ring
    rw [id,Nat.coprime_add_mul_left_left]
    decide
  have w : 13824*r^3 < u^4*n^2 := by
    calc
      13824*r^3=(24*r)^3 := by ring
      _<(B^14)^3 := Nat.pow_lt_pow_left hsmall (by decide)
      _=(B^3)^4*(B^15)^2 := by ring
      _≤u^4*n^2 := Nat.mul_le_mul (Nat.pow_le_pow_left ub 4) (Nat.pow_le_pow_left (by omega) 2)
  exact ⟨lo,nh,ub,uh,by omega,nv,complete_shelf nr.symm (by omega) res
    ⟨D,by change D*u=u*D; exact Nat.mul_comm ..⟩ cu w⟩

#print axioms shelf_inj
#print axioms shelf_family

#print axioms row_divisor
#print axioms local_mass
#print axioms denominator
#print axioms endpoint
#print axioms complete_shelf
#print axioms original_E

end Windmill.CubicDyadicShelves
