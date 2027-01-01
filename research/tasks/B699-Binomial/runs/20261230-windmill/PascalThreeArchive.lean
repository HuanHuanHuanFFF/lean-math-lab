import PascalThreeHalf
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
/-- The selector is on the actual third binomial coefficient, not on a surrogate. -/
def sample (f : ℕ → ℕ) (n : ℕ) := if n.choose 3 %3=0 then f n else 0
def total (f : ℕ → ℕ) (H : ℕ) := ∑ n ∈ range H, sample f n
def trip (f : ℕ → ℕ) (v : ℕ) := f (9*v)+f (9*v+1)+f (9*v+2)

theorem sample_digit (f : ℕ → ℕ) {v s : ℕ} (hs : s<9) :
    sample f (9*v+s)=if s<3 then f (9*v+s) else 0 := by
  have e:=fixed_col v s hs
  unfold nz at e
  unfold sample
  split_ifs at * <;> omega

private theorem blocks (f : ℕ → ℕ) (b L : ℕ) : (∑ n ∈ range (b*L), f n)=
    ∑ v ∈ range L, ∑ s ∈ range b,f (b*v+s) := by
  induction L with
  | zero => simp
  | succ L ih =>
    rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ]

theorem total_trip (f : ℕ → ℕ) (L : ℕ) :
    total f (9*L)=∑ v ∈ range L, trip f v := by
  unfold total
  rw [blocks (sample f) 9 L]
  apply sum_congr rfl
  intro v _
  simp only [show 9=8+1 by decide,Finset.sum_range_succ,Finset.sum_range_zero,zero_add]
  unfold trip
  simp only [show 8+1=9 by decide]
  have f₀:=sample_digit f (v:=v) (s:=0) (by decide)
  rw [f₀]
  simp only [sample_digit f (show 1<9 by decide),sample_digit f (show 2<9 by decide),
    sample_digit f (show 3<9 by decide),sample_digit f (show 4<9 by decide),
    sample_digit f (show 5<9 by decide),sample_digit f (show 6<9 by decide),
    sample_digit f (show 7<9 by decide),sample_digit f (show 8<9 by decide)]
  norm_num

private theorem miss_trip (v : ℕ) :
    2*trip miss v+12=6*row v+2*ctr v+(if v=0 then 4 else 0) := by
  by_cases h : v=0
  · subst v; decide
  · have hv : 0<v := by omega
    have a:=missed_in_row (s:=0) hv (by decide)
    have b:=missed_in_row (s:=1) hv (by decide)
    have c:=missed_in_row (s:=2) hv (by decide)
    simp [h,trip] at *; omega

/-- Exact number in the legal lower half whose third coefficient vanishes modulo 3
but whose sampled coefficient does not, for complete ternary height blocks. -/
theorem total_missed (m : ℕ) :
    2*total miss (9*3^m)+12*3^m=6*6^m+2*2^m+4 := by
  have e : (∑ v ∈ range (3^m), (2*trip miss v+12))=
      ∑ v ∈ range (3^m), (6*row v+2*ctr v+(if v=0 then 4 else 0)) :=
    sum_congr rfl fun v _ => miss_trip v
  simp only [sum_add_distrib, ←Finset.mul_sum, sum_rows, sum_ctrs,sum_const,card_range,nsmul_eq_mul] at e
  simp [pow_pos (by decide : 0<3) m] at e
  rw [total_trip]; omega

private def slots (v : ℕ) := trip hit v+trip miss v

private theorem pair_slots (t : ℕ) : slots (2*t+1)+slots (2*t+2)=54*t+24 := by
  have s (v k : ℕ) (hv : 0<v) (hk:k<3) :=
    hit_miss (9*v+k) (by omega)
  have a:=s (2*t+1) 0 (by omega) (by decide)
  have b:=s (2*t+1) 1 (by omega) (by decide)
  have c:=s (2*t+1) 2 (by omega) (by decide)
  have d:=s (2*t+2) 0 (by omega) (by decide)
  have e:=s (2*t+2) 1 (by omega) (by decide)
  have f:=s (2*t+2) 2 (by omega) (by decide)
  simp only [Nat.add_zero] at a d
  unfold slots trip; omega

private theorem all_slots (r : ℕ) :
    (∑ v ∈ range (2*r+1),slots v)+3*r=27*r^2 := by
  induction r with
  | zero => decide
  | succ r ih =>
    rw [show 2*(r+1)+1=(2*r+1)+1+1 by omega,sum_range_succ,sum_range_succ]
    have q:=pair_slots r
    change slots (2*r+1)+slots ((2*r+1)+1)=_ at q
    nlinarith only [ih,q]

/-- Raw sum over n<H and over exactly 4<=j<=floor(n/2): both actual binomial
coefficients are divisible by 3. Natural-number identity without integer rounding. -/
theorem total_hit (m : ℕ) (r : ℕ) (hr : 3^m=2*r+1) :
    2*total hit (9*3^m)+6*6^m+2*2^m+4+6*r = 54*r^2+12*3^m := by
  have h:=total_missed m
  have e:=all_slots r
  unfold slots at e
  rw [←hr,sum_add_distrib,←total_trip,←total_trip] at e
  omega

theorem explicit_hit (m : ℕ) :
    let r:=3^m/2
    2*total hit (9*3^m)+6*6^m+2*2^m+4+6*r = 54*r^2+12*3^m := by
  apply total_hit
  have z : 3^m%2=1 := by rw [Nat.pow_mod]; norm_num
  omega
#print axioms total_missed
#print axioms explicit_hit
end Windmill.ThreeColors