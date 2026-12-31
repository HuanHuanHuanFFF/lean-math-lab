import BinomialProductTransfer

namespace WindmillOddExchange

def oddTerm (j s r : ℕ) : ℕ := j.choose (s-r)*j.choose (s+1+r)
def oddWeight (j s r : ℕ) : ℚ := (oddTerm j s r:ℚ)/((j.choose s:ℚ)*(j.choose (s+1):ℚ))
def oddC (j s : ℕ) : ℚ := (j+1:ℕ)/(((s+2:ℕ):ℚ)*((j-s+1:ℕ):ℚ))

/-- Exact recurrence about the half-integral center s+1/2. -/
theorem odd_recurrence {j s r : ℕ} (hrs : r<s) (hrj : s+1+r<j) :
    oddTerm j s (r+1)*(s+r+2)*(j-s+r+1)=
      oddTerm j s r*(s-r)*(j-s-r-1) := by
  have h1 := Nat.choose_succ_right_eq j (s-r-1)
  have h2 := Nat.choose_succ_right_eq j (s+1+r)
  have h1' : j.choose (s-r-1)*(j-s+r+1)=j.choose (s-r)*(s-r) := by
    simpa [show s-r-1+1=s-r by omega,show j-(s-r-1)=j-s+r+1 by omega] using h1.symm
  have h2' : j.choose (s+1+r+1)*(s+r+2)=j.choose (s+1+r)*(j-s-r-1) := by
    simpa [show s+1+r+1=s+r+2 by omega,show j-(s+1+r)=j-s-r-1 by omega] using h2
  dsimp [oddTerm]
  rw [show s-(r+1)=s-r-1 by omega,show s+1+(r+1)=s+1+r+1 by omega]
  calc
    j.choose (s-r-1)*j.choose (s+1+r+1)*(s+r+2)*(j-s+r+1)=
      (j.choose (s-r-1)*(j-s+r+1))*(j.choose (s+1+r+1)*(s+r+2)) := by ring
    _=(j.choose (s-r)*(s-r))*(j.choose (s+1+r)*(j-s-r-1)) := by rw [h1',h2']
    _=_ := by ring

theorem odd_step {j s r : ℕ} (hrs : r<s) (hrj : s+1+r<j) :
    oddWeight j s (r+1)=oddWeight j s r*
      (((s-r:ℕ):ℚ)*((j-s-r-1:ℕ):ℚ))/(((s+r+2:ℕ):ℚ)*((j-s+r+1:ℕ):ℚ)) := by
  have hp : (j.choose s:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show s≤j by omega)))
  have hq : (j.choose (s+1):ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show s+1≤j by omega)))
  have hd1 : ((s+r+2:ℕ):ℚ)≠0 := by positivity
  have hd2 : ((j-s+r+1:ℕ):ℚ)≠0 := by positivity
  have h := odd_recurrence hrs hrj
  have he : (oddTerm j s (r+1):ℚ)*((s+r+2:ℕ):ℚ)*((j-s+r+1:ℕ):ℚ)=
      (oddTerm j s r:ℚ)*((s-r:ℕ):ℚ)*((j-s-r-1:ℕ):ℚ) := by exact_mod_cast h
  dsimp [oddWeight]
  field_simp [hp,hq,hd1,hd2]
  nlinarith only [he]

/-- Exact scalar deficit and its sharp-base coefficient. -/
theorem odd_scalar {a b r : ℚ} (ha : 0<a) (hb : 0<b) (hr : 0≤r) :
    1-((a-r-1)*(b-r-1))/((a+r+1)*(b+r+1))=
      2*(a+b)*(r+1)/((a+r+1)*(b+r+1)) ∧
    1-(a+b)/((a+1)*(b+1))*(2*(r+1))≤
      ((a-r-1)*(b-r-1))/((a+r+1)*(b+r+1)) := by
  have hden : 0<(a+r+1)*(b+r+1) := by positivity
  have hbase : 0<(a+1)*(b+1) := by positivity
  have hid : 1-((a-r-1)*(b-r-1))/((a+r+1)*(b+r+1))=
      2*(a+b)*(r+1)/((a+r+1)*(b+r+1)) := by
    field_simp
    ring
  refine ⟨hid,?_⟩
  have hle : (a+1)*(b+1)≤(a+r+1)*(b+r+1) := by
    nlinarith only [hr,sq_nonneg r,mul_nonneg hr ha.le,mul_nonneg hr hb.le]
  have hn : 0≤2*(a+b)*(r+1) := by positivity
  have hdiv := div_le_div_of_nonneg_left hn hbase hle
  have he : (a+b)/((a+1)*(b+1))*(2*(r+1))=2*(a+b)*(r+1)/((a+1)*(b+1)) := by ring
  rw [he]
  linarith only [hid,hdiv]

/-- The sharp odd-total bound has no small-band or positive-right-side restriction. -/
theorem odd_quadratic (hs : 0<s) (hsj : s+1<j) :
    ∀ r, r≤s → s+1+r≤j →
      oddWeight j s r≤1 ∧ 1-oddC j s*(r:ℚ)*(r+1)≤oddWeight j s r := by
  intro r
  induction r with
  | zero =>
    intro _ _
    have hp : (j.choose s:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show s≤j by omega)))
    have hq : (j.choose (s+1):ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos hsj.le))
    simp [oddWeight,oddTerm,hp,hq]
  | succ r ih =>
    intro hrs hrj
    obtain ⟨hu,hl⟩ := ih (by omega) (by omega)
    let F : ℚ := (((s-r:ℕ):ℚ)*((j-s-r-1:ℕ):ℚ))/(((s+r+2:ℕ):ℚ)*((j-s+r+1:ℕ):ℚ))
    have hfn : 0≤F := by
      dsimp [F]
      exact div_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
        (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
    have hrec : oddWeight j s (r+1)=oddWeight j s r*F := by
      simpa only [F,div_eq_mul_inv,mul_assoc] using (odd_step (j:=j) (s:=s) (r:=r) (by omega) (by omega))
    have ha : (0:ℚ)<s+1 := by positivity
    have hb : (0:ℚ)<(j-s:ℕ) := by exact_mod_cast (show 0<j-s by omega)
    have hsc := odd_scalar ha hb (show (0:ℚ)≤r by positivity)
    have hF : F=(((s:ℚ)+1-r-1)*((j-s:ℕ)-r-1))/(((s:ℚ)+1+r+1)*((j-s:ℕ)+r+1)) := by
      dsimp [F]
      rw [Nat.cast_sub (show r≤s by omega),Nat.cast_sub (show 1≤j-s-r by omega),Nat.cast_sub (show r≤j-s by omega)]
      push_cast
      ring
    have hC : ((s:ℚ)+1+(j-s:ℕ))/(((s:ℚ)+1+1)*((j-s:ℕ)+1))=oddC j s := by
      unfold oddC
      rw [Nat.cast_add,Nat.cast_one,Nat.cast_add,Nat.cast_ofNat,Nat.cast_add,Nat.cast_one]
      have hj : (j:ℚ)=(s:ℚ)+(j-s:ℕ) := by exact_mod_cast (show j=s+(j-s) by omega)
      rw [hj]
      ring
    rw [← hF,hC] at hsc
    have hdef : 1-F≤oddC j s*(2*((r:ℚ)+1)) := by linarith only [hsc.2]
    have hfl : F≤1 := by
      have hn : 0≤2*((s:ℚ)+1+(j-s:ℕ))*((r:ℚ)+1)/(((s:ℚ)+1+r+1)*((j-s:ℕ)+r+1)) := by
        have hr0 : (0:ℚ)≤r := Nat.cast_nonneg _
        have h1 : (0:ℚ)≤(s:ℚ)+1+(j-s:ℕ) := by linarith
        have h2 : (0:ℚ)≤(r:ℚ)+1 := by linarith
        have h3 : (0:ℚ)≤(s:ℚ)+1+r+1 := by linarith
        have h4 : (0:ℚ)≤(j-s:ℕ)+r+1 := by linarith
        exact div_nonneg (mul_nonneg (mul_nonneg (by norm_num) h1) h2) (mul_nonneg h3 h4)
      linarith only [hsc.1,hn]
    have hw0 : 0≤oddWeight j s r := by
      unfold oddWeight
      exact div_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
    have hup : oddWeight j s r*F≤1 := by
      have hm := mul_le_mul_of_nonneg_left hfl hw0
      nlinarith only [hm,hu]
    have hcross : 0≤(1-F)*(1-oddWeight j s r) := mul_nonneg (sub_nonneg.mpr hfl) (sub_nonneg.mpr hu)
    rw [hrec]
    constructor
    · exact hup
    · push_cast
      nlinarith only [hl,hdef,hcross]

/-- The first odd-center outward move attains the claimed coefficient exactly. -/
theorem odd_first_exact (hs : 0<s) (hsj : s+1<j) :
    oddWeight j s 1=1-2*oddC j s := by
  have hp : (j.choose s:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (show s≤j by omega)))
  have hq : (j.choose (s+1):ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos hsj.le))
  have h0 : oddWeight j s 0=1 := by simp [oddWeight,oddTerm,hp,hq]
  have hrec := odd_step (j:=j) (s:=s) (r:=0) (by omega) hsj
  rw [h0] at hrec
  simp only [zero_add,Nat.sub_zero,Nat.add_zero,one_mul] at hrec
  rw [hrec]
  unfold oddC
  have hs1 : 1≤j-s := by omega
  rw [Nat.cast_sub hs1,Nat.cast_sub (show s≤j by omega)]
  push_cast
  rw [Nat.cast_sub (show s≤j by omega)]
  have hsQ : (s:ℚ)+1<j := by exact_mod_cast hsj
  have hdQ : (0:ℚ)<(j:ℚ)-(s:ℚ)+1 := by linarith
  field_simp [ne_of_gt hdQ]
  ring

/-- Exact half-integer-centered energy sum. -/
theorem odd_energy_sum (h : ℕ) :
    (∑ r ∈ Finset.range (h+1),(r:ℚ)*(r+1))=(h:ℚ)*(h+1)*(h+2)/3 := by
  induction h with
  | zero => norm_num
  | succ h ih =>
    rw [show h+1+1=(h+1)+1 by omega,Finset.sum_range_succ,ih]
    push_cast
    ring

/-- Quantitative finite band, ready to insert in an odd Vandermonde convolution. -/
theorem odd_band (hs : 0<s) (hsj : s+1<j) {h : ℕ}
    (hh : h≤s) (hhj : s+1+h≤j) :
    2*((h:ℚ)+1)-2*oddC j s*(h:ℚ)*(h+1)*(h+2)/3≤
      2*∑ r ∈ Finset.range (h+1),oddWeight j s r := by
  have hsum := Finset.sum_le_sum (s:=Finset.range (h+1))
    (f:=fun r : ℕ => 1-oddC j s*(r:ℚ)*(r+1)) (g:=oddWeight j s)
    (fun r hr => (odd_quadratic hs hsj r (by have := Finset.mem_range.mp hr; omega)
      (by have := Finset.mem_range.mp hr; omega)).2)
  have hscale : (∑ r ∈ Finset.range (h+1),oddC j s*(r:ℚ)*(r+1))=
      oddC j s*∑ r ∈ Finset.range (h+1),(r:ℚ)*(r+1) := by
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro r _
    ring
  rw [Finset.sum_sub_distrib,hscale,odd_energy_sum] at hsum
  simp only [Finset.sum_const,Finset.card_range,nsmul_eq_mul,mul_one] at hsum
  push_cast at hsum
  nlinarith only [hsum]

/-- Omitting the linear base correction gives a false mixed-mode bound. -/
theorem naive_displacement_energy_failure :
    (((8:ℕ).choose 2:ℚ)*((8:ℕ).choose 5:ℚ))/(((8:ℕ).choose 3:ℚ)*((8:ℕ).choose 4:ℚ))=(2/5:ℚ) ∧
    (2/5:ℚ)<1-(3/10:ℚ) := by norm_num [Nat.choose]

/-- A poorly aligned base labeling can violate a local coefficient bound even though
its permutation-invariant global statement remains valid. -/
theorem misaligned_path_failure :
    1-(((8:ℕ).choose 7:ℚ)*((8:ℕ).choose 5:ℚ))/((8:ℕ).choose 6:ℚ)^2=(3/7:ℚ) ∧
    (3/8:ℚ)<(3/7:ℚ) ∧
    (((8:ℕ).choose 7:ℚ)*((8:ℕ).choose 4:ℚ)*((8:ℕ).choose 5:ℚ))/
      (((8:ℕ).choose 5:ℚ)^2*((8:ℕ).choose 6:ℚ))=(5/14:ℚ) ∧
    1-2*(3/8:ℚ)≤(5/14:ℚ) := by norm_num [Nat.choose]

#print axioms odd_recurrence
#print axioms odd_step
#print axioms odd_scalar
#print axioms odd_quadratic
#print axioms odd_first_exact
#print axioms odd_energy_sum
#print axioms odd_band
#print axioms naive_displacement_energy_failure
#print axioms misaligned_path_failure
end WindmillOddExchange
