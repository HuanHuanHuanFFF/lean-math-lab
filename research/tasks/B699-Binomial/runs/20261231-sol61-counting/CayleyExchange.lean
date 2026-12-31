import ChooseExchange
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset

set_option maxHeartbeats 1000000
namespace WindmillCayleyExchange
open Finset

def cayley (d a : ℚ) : ℚ := (d-a)/(d+a)

theorem cayley_mul (d a b : ℚ) (hd : 0<d) (ha : 0≤a) (hb : 0≤b) :
    cayley d (a+b)≤cayley d a*cayley d b := by
  have h1 : 0<d+a := by linarith
  have h2 : 0<d+b := by linarith
  have h3 : 0<d+(a+b) := by linarith
  have he : cayley d a*cayley d b-cayley d (a+b)=
      2*a*b*(a+b)/((d+a)*(d+b)*(d+(a+b))) := by
    dsimp [cayley]
    field_simp
    ring
  have hp : 0≤2*a*b*(a+b)/((d+a)*(d+b)*(d+(a+b))) :=
    div_nonneg (mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) ha) hb) (add_nonneg ha hb))
      (mul_pos (mul_pos h1 h2) h3).le
  linarith

def centralRatio (x r : ℕ) : ℚ := ∏ t∈range r, ((x:ℚ)-t)/(x+t+1)

theorem centralRatio_nonneg (x r : ℕ) (hr : r≤x) : 0≤centralRatio x r := by
  apply prod_nonneg
  intro t ht
  have ht' : t<r := mem_range.mp ht
  have hn : (0:ℚ)≤(x:ℚ)-t := by
    have h : (t:ℚ)≤x := by exact_mod_cast (show t≤x by omega)
    linarith
  exact div_nonneg hn (by positivity)

theorem centralRatio_cayley (x r : ℕ) (hr : r≤x) :
    cayley (2*x+1) ((r:ℚ)^2)≤centralRatio x r := by
  induction r with
  | zero =>
    have hd : (2*(x:ℚ)+1)≠0 := by positivity
    simp [cayley,centralRatio,hd]
  | succ r ih =>
    have hr' : r≤x := by omega
    have hfac : 0≤((x:ℚ)-r)/(x+r+1) := by
      apply div_nonneg
      · have h : (r:ℚ)≤x := by exact_mod_cast hr'
        linarith
      · positivity
    have hc := cayley_mul (2*(x:ℚ)+1) ((r:ℚ)^2) (2*r+1) (by positivity) (sq_nonneg _) (by positivity)
    have he : cayley (2*(x:ℚ)+1) (2*r+1)=((x:ℚ)-r)/(x+r+1) := by
      dsimp [cayley]
      field_simp
      ring
    have hs : (r:ℚ)^2+(2*r+1)=((r+1:ℕ):ℚ)^2 := by push_cast; ring
    rw [hs,he] at hc
    have hm := mul_le_mul_of_nonneg_right (ih hr') hfac
    calc
      cayley (2*x+1) (((r+1:ℕ):ℚ)^2) ≤ cayley (2*x+1) ((r:ℚ)^2)*(((x:ℚ)-r)/(x+r+1)) := hc
      _ ≤ centralRatio x r*(((x:ℚ)-r)/(x+r+1)) := hm
      _ = centralRatio x (r+1) := by simp only [centralRatio,prod_range_succ]

/-- The ordinary two-block exchange ratio splits into two central ratios. -/
theorem normalized_exchange_split {j k r : ℕ} (hrk : r≤k) (hrj : k+r≤j) :
    WindmillExchangeCounting.normalizedExchange j k r=centralRatio k r*centralRatio (j-k) r := by
  induction r with
  | zero =>
    have hp : (j.choose k:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos (by omega)))
    simp [WindmillExchangeCounting.normalizedExchange,WindmillExchangeCounting.exchangeTerm,centralRatio,pow_two,hp]
  | succ r ih =>
    have h1 : r<k := by omega
    have h2 : k+r<j := by omega
    rw [WindmillExchangeCounting.normalized_exchange_step h1 h2,ih (by omega) (by omega)]
    have hkcast : ((k-r:ℕ):ℚ)=(k:ℚ)-r := Nat.cast_sub h1.le
    have hlcast : ((j-k-r:ℕ):ℚ)=(j-k:ℕ)-r := Nat.cast_sub (by omega)
    simp only [centralRatio,prod_range_succ,Nat.cast_add,Nat.cast_one,hkcast,hlcast]
    field_simp

def positiveCayley (x r : ℕ) : ℚ := max 0 (cayley (2*x+1) ((r:ℚ)^2))

theorem centralRatio_positiveCayley (x r : ℕ) (hr : r≤x) :
    positiveCayley x r≤centralRatio x r :=
  max_le (centralRatio_nonneg x r hr) (centralRatio_cayley x r hr)

/-- A fully finite version of the published rational bound, valid at all legal endpoints. -/
theorem normalized_exchange_cayley {j k r : ℕ} (hrk : r≤k) (hrj : k+r≤j) :
    positiveCayley k r*positiveCayley (j-k) r≤
      WindmillExchangeCounting.normalizedExchange j k r := by
  rw [normalized_exchange_split hrk hrj]
  exact mul_le_mul (centralRatio_positiveCayley k r hrk)
    (centralRatio_positiveCayley (j-k) r (by omega)) (le_max_left _ _)
    (centralRatio_nonneg k r hrk)

/-- The correct non-strict boundary includes equality at one exchange. -/
theorem first_step_exact (x : ℕ) :
    centralRatio x 1=cayley (2*x+1) 1 := by
  dsimp [centralRatio,cayley]
  simp
  field_simp
  ring

/-- A legal example where the rational bound greatly improves the sharp linear one. -/
theorem cayley_strict_advantage :
    1-(15:ℚ)/63*4<positiveCayley 6 2*positiveCayley 8 2 ∧
      positiveCayley 6 2*positiveCayley 8 2≤WindmillExchangeCounting.normalizedExchange 14 6 2 := by
  constructor
  · norm_num [positiveCayley,cayley]
  · exact normalized_exchange_cayley (j:=14) (k:=6) (r:=2) (by norm_num) (by norm_num)

#print axioms cayley_mul
#print axioms centralRatio_nonneg
#print axioms centralRatio_cayley
#print axioms normalized_exchange_split
#print axioms centralRatio_positiveCayley
#print axioms normalized_exchange_cayley
#print axioms first_step_exact
#print axioms cayley_strict_advantage
end WindmillCayleyExchange
