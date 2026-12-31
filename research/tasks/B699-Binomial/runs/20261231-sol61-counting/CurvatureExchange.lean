import ExchangeCertificate
import DiscreteCurvature

namespace WindmillCurvatureExchange
open WindmillExchangeCounting

def curvature (j m : ℕ) : ℚ :=
  (m:ℚ)*((j-m:ℕ):ℚ)/(((m+1:ℕ):ℚ)*((j-m+1:ℕ):ℚ))
def ratio (j m : ℕ) : ℚ := ((j-m:ℕ):ℚ)/((m+1:ℕ):ℚ)

theorem ratio_pos {j m : ℕ} (hm : m<j) : 0<ratio j m := by
  unfold ratio
  apply div_pos
  · exact_mod_cast (show 0<j-m by omega)
  · positivity

/-- Adjacent ratio differences encode the exact finite binomial curvature. -/
theorem curvature_ratio {j m : ℕ} (hm : 0<m) (hmj : m<j) :
    curvature j m*ratio j (m-1)=ratio j m := by
  unfold curvature ratio
  rw [show m-1+1=m by omega,show j-(m-1)=j-m+1 by omega]
  have hmQ : (m:ℚ)≠0 := by exact_mod_cast (show m≠0 by omega)
  have hlQ : ((j-m+1:ℕ):ℚ)≠0 := by positivity
  have hnQ : ((m+1:ℕ):ℚ)≠0 := by positivity
  field_simp [hmQ,hlQ,hnQ]

/-- A finite multiplicative slope chain. -/
theorem multiplicative_chain {f : ℕ→ℚ} {ρ : ℚ} (hρ : 0≤ρ) (a : ℕ) :
    ∀ n : ℕ, (∀ t, a≤t → t<a+n → ρ*f t≤f (t+1)) → ρ^n*f a≤f (a+n) := by
  intro n
  induction n with
  | zero => intro _; simp
  | succ n ih =>
    intro hs
    have hp := ih (fun t ht hn => hs t ht (by omega))
    have hm := mul_le_mul_of_nonneg_left hp hρ
    have hn := hs (a+n) (by omega) (by omega)
    calc
      ρ^(n+1)*f a=ρ*(ρ^n*f a) := by rw [pow_succ]; ring
      _≤ρ*f (a+n) := hm
      _≤f (a+n+1) := hn
      _=f (a+(n+1)) := congrArg f (by omega)

/-- Lower interval curvature gives the correct exponential one-step factor. -/
theorem transfer_factor {j k h r : ℕ} {ρ : ℚ}
    (hρ : 0≤ρ) (hhk : h≤k) (hhj : k+h≤j) (hr : r<h)
    (hc : ∀ m, k-h+1≤m → m≤k+h-1 → ρ≤curvature j m) :
    ρ^(2*r+1)≤(((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ))/
      (((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ)) := by
  let a := k-r-1
  have ha : a+(2*r+1)=k+r := by dsimp [a]; omega
  have hstep : ∀ t, a≤t → t<a+(2*r+1) → ρ*ratio j t≤ratio j (t+1) := by
    intro t hta htb
    have hm : 0<t+1 := by omega
    have hmj : t+1<j := by omega
    have hbound := hc (t+1) (by dsimp [a] at hta; omega) (by omega)
    have h := mul_le_mul_of_nonneg_right hbound (ratio_pos (show t<j by omega)).le
    have hid := curvature_ratio hm hmj
    simp only [Nat.add_sub_cancel] at hid
    rw [hid] at h
    exact h
  have H := multiplicative_chain (f:=ratio j) hρ a (2*r+1) hstep
  rw [ha] at H
  have hlow := ratio_pos (show a<j by dsimp [a]; omega)
  have hdiv : ρ^(2*r+1)≤ratio j (k+r)/ratio j a := (le_div_iff₀ hlow).mpr H
  have he : ratio j (k+r)/ratio j a=
      (((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ))/(((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ)) := by
    dsimp [ratio,a]
    rw [show k-r-1+1=k-r by omega,show j-(k-r-1)=j-k+r+1 by omega,
      show j-(k+r)=j-k-r by omega]
    have hkn : ((k-r:ℕ):ℚ)≠0 := by exact_mod_cast (show k-r≠0 by omega)
    have hln : ((j-k+r+1:ℕ):ℚ)≠0 := by positivity
    have hpn : ((k+r+1:ℕ):ℚ)≠0 := by positivity
    field_simp [hkn,hln,hpn]
  exact hdiv.trans_eq he

/-- Fully finite rational exponential bound; curvature is controlled on the whole band. -/
theorem exchange_exponential {j k h : ℕ} {ρ : ℚ} (_hk : 0<k) (hkj : k<j)
    (hρ : 0≤ρ) (hhk : h≤k) (hhj : k+h≤j)
    (hc : ∀ m, k-h+1≤m → m≤k+h-1 → ρ≤curvature j m) :
    ∀ r≤h, ρ^(r^2)≤normalizedExchange j k r := by
  have hp : (j.choose k:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos hkj.le))
  intro r
  induction r with
  | zero => intro _; simp [normalizedExchange,exchangeTerm,pow_two,hp]
  | succ r ih =>
    intro hr
    have hri := ih (by omega)
    have hF := transfer_factor hρ hhk hhj (show r<h by omega) hc
    have hw : 0≤normalizedExchange j k r := by
      unfold normalizedExchange
      exact div_nonneg (Nat.cast_nonneg _) (sq_nonneg _)
    have hm1 := mul_le_mul_of_nonneg_right hri (pow_nonneg hρ (2*r+1))
    have hm2 := mul_le_mul_of_nonneg_left hF hw
    have hm := hm1.trans hm2
    have hrec := normalized_exchange_step (j:=j) (k:=k) (r:=r) (by omega) (by omega)
    have he : (r+1)^2=r^2+(2*r+1) := by ring
    rw [he,pow_add]
    have hrec' : normalizedExchange j k r*
        ((((k-r:ℕ):ℚ)*((j-k-r:ℕ):ℚ))/(((k+r+1:ℕ):ℚ)*((j-k+r+1:ℕ):ℚ)))=
        normalizedExchange j k (r+1) := by
      simpa only [div_eq_mul_inv,mul_assoc] using hrec.symm
    exact hm.trans_eq hrec'

theorem curvature_deficit {j m : ℕ} (hm : 0<m) (hmj : m<j) :
    curvature j m=1-((j:ℚ)+1)/(((m:ℚ)+1)*((j:ℚ)-m+1)) := by
  have hM : (0:ℚ)<m := by exact_mod_cast hm
  have hL : (0:ℚ)<(j-m:ℕ) := by exact_mod_cast (show 0<j-m by omega)
  have h := WindmillSharpExchange.first_exchange_exact hM hL
  have hc : ((j-m:ℕ):ℚ)=(j:ℚ)-m := Nat.cast_sub hmj.le
  unfold curvature
  simp only [Nat.cast_add,Nat.cast_one,hc] at *
  have hj : (m:ℚ)+((j:ℚ)-m)+1=(j:ℚ)+1 := by ring
  rw [hj] at h
  simpa only [mul_comm] using h

/-- It is enough to check the two extreme curvature points in a legal interval. -/
theorem curvature_endpoint_min {j a b m : ℕ} (ha : 0<a) (hab : a≤m) (hmb : m≤b)
    (hb : b<j) : min (curvature j a) (curvature j b)≤curvature j m := by
  let D (x : ℕ) : ℚ := ((x:ℚ)+1)*((j:ℚ)-x+1)
  have hp (x : ℕ) (hx : x≤b) : 0<D x := by
    have hxQ : (x:ℚ)<j := by exact_mod_cast (show x<j by omega)
    dsimp [D]
    exact mul_pos (by positivity) (by linarith)
  have hmin := WindmillDiscreteCurvature.denominator_endpoint_min (j:ℚ) (a:ℚ) (b:ℚ) (m:ℚ)
    (by exact_mod_cast hab) (by exact_mod_cast hmb)
  change min (D a) (D b)≤D m at hmin
  have hc : (0:ℚ)≤(j:ℚ)+1 := by positivity
  rw [curvature_deficit ha (by omega),curvature_deficit (show 0<b by omega) hb,
    curvature_deficit (show 0<m by omega) (by omega)]
  by_cases hd : D a≤D b
  · rw [min_eq_left hd] at hmin
    have hdiv := div_le_div_of_nonneg_left hc (hp a (by omega)) hmin
    exact (min_le_left _ _).trans (by dsimp [D] at hdiv; linarith only [hdiv])
  · rw [min_eq_right (le_of_not_ge hd)] at hmin
    have hdiv := div_le_div_of_nonneg_left hc (hp b (by omega)) hmin
    exact (min_le_right _ _).trans (by dsimp [D] at hdiv; linarith only [hdiv])

def bandCurvature (j k h : ℕ) : ℚ := min (curvature j (k-h+1)) (curvature j (k+h-1))
def exponentialMargin (ρ : ℚ) (h : ℕ) : ℚ := 2*(∑ r ∈ Finset.range (h+1),ρ^(r^2))-1

/-- Endpoint-only finite certificate: no logarithm, real approximation or oracle. -/
theorem exchange_exponential_endpoints {j k h : ℕ} (hh : 0<h) (hhk : h≤k) (hhj : k+h≤j) :
    ∀ r≤h, (bandCurvature j k h)^(r^2)≤normalizedExchange j k r := by
  have hrho : 0≤bandCurvature j k h := by
    unfold bandCurvature curvature
    apply le_min <;> exact div_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  exact exchange_exponential (by omega) (by omega) hrho hhk hhj (fun m hm hn =>
    curvature_endpoint_min (by omega) hm hn (by omega))

theorem exponential_band {j k h : ℕ} (hh : 0<h) (hhk : h<k) (hhj : k+h≤j) :
    exponentialMargin (bandCurvature j k h) h≤((2*j).choose (2*k):ℚ)/(j.choose k:ℚ)^2 := by
  have hs := Finset.sum_le_sum (s:=Finset.range (h+1))
    (f:=fun r => (bandCurvature j k h)^(r^2)) (g:=normalizedExchange j k)
    (fun r hr => exchange_exponential_endpoints hh hhk.le hhj r (by have := Finset.mem_range.mp hr; omega))
  have hv := vandermonde_band_normalized (j:=j) (k:=k) (h:=h) (by omega) (by omega) hhk
  unfold exponentialMargin
  linarith only [hs,hv]

/-- A normalized margin can be transported to the original comparison column. -/
theorem margin_certificate {i j : ℕ} {M : ℚ} (hi : 1≤i) (hij : i<j) (hd : 3*i<2*j)
    (hm : M≤((2*j).choose (2*(j-i)):ℚ)/(j.choose i:ℚ)^2)
    (hc : M*((i+1:ℕ):ℚ)^(2*j-3*i)>((2*j-i:ℕ):ℚ)^(2*j-3*i)) :
    (j.choose i)^2<(2*j).choose i := by
  have hA : (0:ℚ)<(j.choose i:ℚ)^2 := sq_pos_of_pos (by exact_mod_cast Nat.choose_pos hij.le)
  have hm' := (le_div_iff₀ hA).mp hm
  have hmove := column_transport (2*j) i (2*j-3*i)
  rw [show i+(2*j-3*i)=2*(j-i) by omega] at hmove
  have hmoveQ : ((2*j).choose (2*(j-i)):ℚ)*((i+1:ℕ):ℚ)^(2*j-3*i)≤
      ((2*j).choose i:ℚ)*((2*j-i:ℕ):ℚ)^(2*j-3*i) := by exact_mod_cast hmove
  have hmain : (j.choose i:ℚ)^2*(M*((i+1:ℕ):ℚ)^(2*j-3*i))≤
      ((2*j).choose i:ℚ)*((2*j-i:ℕ):ℚ)^(2*j-3*i) := by
    have hmul := mul_le_mul_of_nonneg_right hm' (show (0:ℚ)≤((i+1:ℕ):ℚ)^(2*j-3*i) by positivity)
    nlinarith only [hmul,hmoveQ]
  by_contra! hn
  have hQ : ((2*j).choose i:ℚ)≤(j.choose i:ℚ)^2 := by exact_mod_cast hn
  have hupper := mul_le_mul_of_nonneg_right hQ (show (0:ℚ)≤((2*j-i:ℕ):ℚ)^(2*j-3*i) by positivity)
  have hstrict := mul_lt_mul_of_pos_left hc hA
  nlinarith only [hmain,hupper,hstrict]

/-- The corrected exponential method proves a comparison missed by every sharp
quadratic band at these parameters; no huge binomial expansion is needed. -/
theorem strict_improvement_example : ((28:ℕ).choose 18)^2<((56:ℕ).choose 18) := by
  apply margin_certificate (M:=exponentialMargin (bandCurvature 28 10 3) 3) (by norm_num) (by norm_num) (by norm_num)
  · have h := exponential_band (j:=28) (k:=10) (h:=3) (by norm_num) (by norm_num) (by norm_num)
    rw [show (28:ℕ).choose 10=((28:ℕ).choose 18) by exact Nat.choose_symm (n:=28) (k:=18) (by norm_num)] at h
    exact h
  · norm_num [exponentialMargin,bandCurvature,curvature,Finset.sum_range_succ]

/-- Exact global maximum of every sharp quadratic-band margin for j=28,k=10. -/
theorem every_quadratic_band_misses (h : ℕ) :
    1+2*(h:ℚ)-(29/209:ℚ)*(h:ℚ)*(h+1)*(2*h+1)/3≤755/209 ∧
      (755/209:ℚ)<4 := by
  constructor
  · by_cases hsmall : h≤2
    · have hc : h=0 ∨ h=1 ∨ h=2 := by omega
      rcases hc with rfl|rfl|rfl <;> norm_num
    · have h3 : (3:ℚ)≤h := by exact_mod_cast (show 3≤h by omega)
      have hsq : 9≤(h:ℚ)^2 := by nlinarith only [mul_nonneg (show (0:ℚ)≤(h:ℚ)-3 by linarith) (show (0:ℚ)≤(h:ℚ)+3 by linarith)]
      have hquad : 0≤58*(h:ℚ)^2+203*h-819 := by nlinarith only [hsq,h3]
      have hprod := mul_nonneg (show (0:ℚ)≤(h:ℚ)-2 by linarith) hquad
      nlinarith only [hprod]
  · norm_num

#print axioms ratio_pos
#print axioms curvature_ratio
#print axioms multiplicative_chain
#print axioms transfer_factor
#print axioms exchange_exponential
#print axioms curvature_deficit
#print axioms curvature_endpoint_min
#print axioms exchange_exponential_endpoints
#print axioms exponential_band
#print axioms margin_certificate
#print axioms strict_improvement_example
#print axioms every_quadratic_band_misses
end WindmillCurvatureExchange
