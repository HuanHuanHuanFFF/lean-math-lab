import SignatureReduction
import Mathlib.Tactic.NormNum.Prime

namespace JSP031.Unconditional

theorem minimal_coordinate_bound {n q r ℓ : ℕ} (h : Hyperbolic n q r)
    (hd : ℓ ∣ n) (hmin : ¬Hyperbolic (n / ℓ) q r) : n ≤ 6 * ℓ := by
  by_contra! hlarge
  apply hmin
  apply replace_large_left h
  have heq := Nat.div_mul_cancel hd
  by_contra! hsmall
  have hprod : n / ℓ * ℓ ≤ 6 * ℓ := Nat.mul_le_mul_right ℓ (by omega)
  omega

/-- All composite exponents in a divisibility-minimal signature belong to this fixed set. -/
theorem composite_minimal_coordinate {n : ℕ} (hn : 2 ≤ n) (hprime : ¬n.Prime)
    (hbound : n ≤ 6 * n.minFac) : n ∈ ({4,6,8,9,10,12,15,25} : Finset ℕ) := by
  have hsmallprime : n.minFac ≤ n / n.minFac := Nat.minFac_le_div (by omega) hprime
  have hfacpos : 0 < n.minFac := (Nat.minFac_prime (by omega : n ≠ 1)).pos
  have hid := Nat.div_mul_cancel (Nat.minFac_dvd n)
  have hquot : n / n.minFac ≤ 6 := by nlinarith
  have hn36 : n < 37 := by nlinarith
  interval_cases n <;> norm_num at *

/-- Minimality by the sum provides a finite divisor search without choosing a height bound. -/
theorem exists_minimal_signature {p q r : ℕ} (h : Hyperbolic p q r) :
    ∃ u v w : ℕ, u ∣ p ∧ v ∣ q ∧ w ∣ r ∧ Hyperbolic u v w ∧
      (∀ x y z : ℕ, x ∣ p → y ∣ q → z ∣ r → Hyperbolic x y z → u+v+w ≤ x+y+z) := by
  classical
  let Q (N : ℕ) := ∃ u v w : ℕ, u ∣ p ∧ v ∣ q ∧ w ∣ r ∧ Hyperbolic u v w ∧ u+v+w=N
  have hQ : ∃ N, Q N := ⟨p+q+r,p,q,r,dvd_refl _,dvd_refl _,dvd_refl _,h,rfl⟩
  obtain ⟨u,v,w,hu,hv,hw,hh,heq⟩ := Nat.find_spec hQ
  refine ⟨u,v,w,hu,hv,hw,hh,?_⟩
  intro x y z hx hy hz hxyz
  rw [heq]
  exact Nat.find_min' hQ ⟨x,y,z,hx,hy,hz,hxyz,rfl⟩

/-- The only composite coordinates needed after descent. -/
def AllowedExponent (n : ℕ) : Prop :=
  n.Prime ∨ n ∈ ({4,6,8,9,10,12,15,25} : Finset ℕ)

theorem minimal_first_allowed {p q r : ℕ} (h : Hyperbolic p q r)
    (hmin : ∀ x : ℕ, x ∣ p → Hyperbolic x q r → p ≤ x) : AllowedExponent p := by
  by_cases hp : p.Prime
  · exact Or.inl hp
  apply Or.inr
  have hp2 := first_exponent_two_le h
  apply composite_minimal_coordinate hp2 hp
  apply minimal_coordinate_bound h (Nat.minFac_dvd p)
  intro hnew
  have hle := hmin (p / p.minFac) (Nat.div_dvd_of_dvd (Nat.minFac_dvd p)) hnew
  have hlt := Nat.div_lt_self h.1 (Nat.minFac_prime (by omega : p ≠ 1)).one_lt
  omega

/-- Every original signature descends to prime or explicitly bounded composite exponents. -/
theorem prime_or_small_signature {p q r : ℕ} (h : Hyperbolic p q r) :
    ∃ u v w : ℕ, u ∣ p ∧ v ∣ q ∧ w ∣ r ∧ Hyperbolic u v w ∧
      AllowedExponent u ∧ AllowedExponent v ∧ AllowedExponent w := by
  obtain ⟨u,v,w,hup,hvq,hwr,hh,hmin⟩ := exists_minimal_signature h
  have hu := minimal_first_allowed hh (fun x hx hnew => by
    have := hmin x v w (hx.trans hup) hvq hwr hnew
    omega)
  have hrot : Hyperbolic v w u := by
    exact ⟨hh.2.1,hh.2.2.1,hh.1, by
      simpa [reciprocalSum,add_comm,add_left_comm,add_assoc] using hh.2.2.2⟩
  have hv := minimal_first_allowed hrot (fun y hy hnew => by
    have hnew' : Hyperbolic u y w := ⟨hh.1,hnew.1,hh.2.2.1, by
      simpa [reciprocalSum,add_comm,add_left_comm,add_assoc] using hnew.2.2.2⟩
    have := hmin u y w hup (hy.trans hvq) hwr hnew'
    omega)
  have hrot' : Hyperbolic w u v := by
    exact ⟨hh.2.2.1,hh.1,hh.2.1, by
      simpa [reciprocalSum,add_comm,add_left_comm,add_assoc] using hh.2.2.2⟩
  have hw := minimal_first_allowed hrot' (fun z hz hnew => by
    have hnew' : Hyperbolic u v z := ⟨hh.1,hh.2.1,hnew.1, by
      simpa [reciprocalSum,add_comm,add_left_comm,add_assoc] using hnew.2.2.2⟩
    have := hmin u v z hup hvq (hz.trans hwr) hnew'
    omega)
  exact ⟨u,v,w,hup,hvq,hwr,hh,hu,hv,hw⟩

end JSP031.Unconditional
