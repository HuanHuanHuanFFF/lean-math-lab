import VandermondeBand

namespace WindmillExchangeCounting

/-- The full normalized Vandermonde-band estimate, with explicit legal band conditions. -/
theorem quantitative_band {j k h : ℕ} (hk : 0<k) (hkj : k<j)
    (hhk : h<k) (hhj : k+h<j) (hh : h^2*j≤k*(j-k)) :
    1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*((k:ℚ)*(j-k:ℕ)/j)) ≤
      ((2*j).choose (2*k):ℚ)/(j.choose k:ℚ)^2 := by
  exact (band_from_pointwise (fun r hr => choose_exchange_deficit hk hkj hhk hhj hh hr)).trans
    (vandermonde_band_normalized hk hkj hhk)

/-- Transport a binomial column by an explicit uniform adjacent-ratio bound. -/
theorem column_transport (n i d : ℕ) :
    n.choose (i+d)*(i+1)^d ≤ n.choose i*(n-i)^d := by
  induction d with
  | zero => simp
  | succ d ih =>
    have hrec := Nat.choose_succ_right_eq n (i+d)
    have hstep : n.choose (i+d+1)*(i+1) ≤ n.choose (i+d)*(n-i) := by
      calc
        n.choose (i+d+1)*(i+1) ≤ n.choose (i+d+1)*(i+d+1) := Nat.mul_le_mul_left _ (by omega)
        _ = n.choose (i+d)*(n-(i+d)) := hrec
        _ ≤ n.choose (i+d)*(n-i) := Nat.mul_le_mul_left _ (by omega)
    calc
      n.choose (i+(d+1))*(i+1)^(d+1) = (n.choose (i+d+1)*(i+1))*(i+1)^d := by rw [show i+(d+1)=i+d+1 by omega,pow_succ]; ring
      _ ≤ (n.choose (i+d)*(n-i))*(i+1)^d := Nat.mul_le_mul_right _ hstep
      _ = (n.choose (i+d)*(i+1)^d)*(n-i) := by ring
      _ ≤ (n.choose i*(n-i)^d)*(n-i) := Nat.mul_le_mul_right _ ih
      _ = n.choose i*(n-i)^(d+1) := by rw [pow_succ]; ring

/-- An explicit finite counting certificate beyond 2j≤3i.
The certificate is a rational inequality in integer parameters; it does not state any
number-theoretic conclusion or produce any prime divisor. -/
theorem beyond_short_certificate {i j h : ℕ} (hi : 1≤i) (hij : i<j)
    (hdelta : 3*i<2*j) (hhk : h<j-i) (hhi : h<i)
    (hh : h^2*j≤(j-i)*i)
    (hcert :
      (1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*((j-i:ℕ)*(i:ℚ)/j))) *
        ((i+1:ℕ):ℚ)^(2*j-3*i) > ((2*j-i:ℕ):ℚ)^(2*j-3*i)) :
    (j.choose i)^2<(2*j).choose i := by
  let k:=j-i
  let delta:=2*j-3*i
  let A:=j.choose i
  let V:=(2*j).choose (2*k)
  let E:=(2*j).choose i
  let M : ℚ := 1+2*(h:ℚ)-(h:ℚ)*(h+1)*(2*h+1)/(3*((j-i:ℕ)*(i:ℚ)/j))
  let P : ℚ := ((i+1:ℕ):ℚ)^delta
  let R : ℚ := ((2*j-i:ℕ):ℚ)^delta
  have hk : 0<k := by dsimp [k]; omega
  have hkj : k<j := by dsimp [k]; omega
  have hA : 0<A := Nat.choose_pos hij.le
  have hAq : (0:ℚ)<(A:ℚ)^2 := sq_pos_of_pos (by exact_mod_cast hA)
  have hs : j.choose k=A := by
    dsimp [k,A]
    exact Nat.choose_symm hij.le
  have hband : M≤(V:ℚ)/(A:ℚ)^2 := by
    have hb := quantitative_band (j:=j) (k:=k) hk hkj hhk (by dsimp [k]; omega)
      (by simpa [k,show j-(j-i)=i by omega] using hh)
    simpa only [M,V,k,show j-(j-i)=i by omega,hs] using hb
  have hband' := (le_div_iff₀ hAq).mp hband
  have hmove : (V:ℚ)*P≤(E:ℚ)*R := by
    have hc := column_transport (2*j) i delta
    have hcol : i+delta=2*k := by dsimp [delta,k]; omega
    rw [hcol] at hc
    dsimp [V,E,P,R]
    exact_mod_cast hc
  have hmain : (A:ℚ)^2*(M*P)≤(E:ℚ)*R := by
    calc
      (A:ℚ)^2*(M*P)=(M*(A:ℚ)^2)*P := by ring
      _ ≤ (V:ℚ)*P := mul_le_mul_of_nonneg_right hband' (by dsimp [P]; positivity)
      _ ≤ (E:ℚ)*R := hmove
  by_contra! hneg
  have hE : (E:ℚ)≤(A:ℚ)^2 := by exact_mod_cast hneg
  have hbound := hmain.trans (mul_le_mul_of_nonneg_right hE (show 0≤R by dsimp [R]; positivity))
  have hstrict : (A:ℚ)^2*R<(A:ℚ)^2*(M*P) :=
    mul_lt_mul_of_pos_left hcert hAq
  exact (not_lt_of_ge hbound) hstrict

/-- Algebraic equivalence with the exact integer numerator used by the verifier. -/
theorem margin_fraction {a b c z : ℚ} (ha : a≠0) (hb : b≠0) :
    1+2*z-z*(z+1)*(2*z+1)/(3*(a*b/c)) =
      (3*a*b*(1+2*z)-c*z*(z+1)*(2*z+1))/(3*a*b) := by
  field_simp

/-- Literal integer version of the exchange-band certificate. -/
theorem beyond_short_integer_certificate {i j h : ℕ} (hi : 1≤i) (hij : i<j)
    (hdelta : 3*i<2*j) (hhk : h<j-i) (hhi : h<i)
    (hh : h^2*j≤(j-i)*i)
    (hcert :
      (3*((j-i:ℕ):ℤ)*(i:ℤ)*(1+2*(h:ℤ))-(j:ℤ)*h*(h+1)*(2*(h:ℤ)+1)) *
        ((i+1:ℕ):ℤ)^(2*j-3*i) >
      3*((j-i:ℕ):ℤ)*(i:ℤ)*((2*j-i:ℕ):ℤ)^(2*j-3*i)) :
    (j.choose i)^2<(2*j).choose i := by
  apply beyond_short_certificate hi hij hdelta hhk hhi hh
  have hk : (0:ℚ)<(j-i:ℕ) := by exact_mod_cast (show 0<j-i by omega)
  have hip : (0:ℚ)<i := by exact_mod_cast (show 0<i by omega)
  rw [margin_fraction (ne_of_gt hk) (ne_of_gt hip),div_mul_eq_mul_div]
  apply (lt_div_iff₀ (show (0:ℚ)<3*(j-i:ℕ)*(i:ℚ) by positivity)).2
  have hq :
      (3*((j-i:ℕ):ℚ)*(i:ℚ)*(1+2*(h:ℚ))-(j:ℚ)*h*(h+1)*(2*(h:ℚ)+1)) *
        ((i+1:ℕ):ℚ)^(2*j-3*i) >
      3*((j-i:ℕ):ℚ)*(i:ℚ)*((2*j-i:ℕ):ℚ)^(2*j-3*i) := by exact_mod_cast hcert
  simpa [mul_comm,mul_left_comm,mul_assoc] using hq

/-- A proof by a small exchange-band certificate, without evaluating the huge binomial coefficients. -/
theorem ten_thousand_certificate :
    ((10000:ℕ).choose 6665)^2<(20000:ℕ).choose 6665 := by
  apply beyond_short_integer_certificate (h:=47)
  all_goals norm_num

/-- Another independent integer certificate beyond the original short-domain sufficient range. -/
theorem twenty_thousand_certificate :
    ((20000:ℕ).choose 13332)^2<(40000:ℕ).choose 13332 := by
  apply beyond_short_integer_certificate (h:=66)
  all_goals norm_num

#print axioms quantitative_band
#print axioms column_transport
#print axioms margin_fraction
#print axioms beyond_short_integer_certificate
#print axioms beyond_short_certificate
#print axioms ten_thousand_certificate
#print axioms twenty_thousand_certificate
end WindmillExchangeCounting
