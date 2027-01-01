import PascalThreeArchive
import PascalThreeExtremal
/-! Finite-height identities for misses after the original column and lower-half cutoffs,
with no unspecified O-terms. All colors concern the constant modulus 3. -/
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

def phi (h : ℕ) := ∑ n ∈ range h, row n
def centers (h : ℕ) := ∑ n ∈ range h, ctr n
def tailWeight (r : ℕ) := ∑ s ∈ range r, if s<3 then s+1 else 0
def tailCenter (r : ℕ) := ∑ s ∈ range r, if s<3 ∧ s≠1 then 1 else 0
def tailLoss (r : ℕ) := 6*tailWeight r-phi r

theorem row_block (a v r : ℕ) (hr : r<3^a) : row (3^a*v+r)=row v*row r := by
  induction a generalizing r with
  | zero =>
    have e : r=0 := by simpa using hr
    rw [e]; simp only [pow_zero,one_mul,add_zero]
    rw [show row 0=1 by decide,mul_one]
  | succ a ih =>
    have h : r/3<3^a := by rw [pow_succ'] at hr; omega
    have x : 3^(a+1)*v+r=3*(3^a*v+r/3)+r%3 := by
      rw [pow_succ',mul_assoc,Nat.mul_add]; omega
    have e := base_row (r/3) (r%3) (by omega)
    rw [show 3*(r/3)+r%3=r by omega] at e
    rw [x,base_row _ _ (by omega),ih _ h,e]
    ring

theorem phi_block (a w r : ℕ) (hr:r≤3^a) :
    phi (3^a*w+r)=6^a*phi w+row w*phi r := by
  have complete : ∀ w : ℕ, phi (3^a*w)=6^a*phi w := by
    intro v; induction v with
    | zero => simp [phi]
    | succ v ih =>
      unfold phi at ih ⊢
      rw [Nat.mul_succ,sum_range_add,sum_range_succ,ih,Nat.mul_add]
      congr 1
      calc
        _ = ∑ s ∈ range (3^a), row v*row s :=
          sum_congr rfl (fun s hs => row_block a v s (mem_range.mp hs))
        _ = _ := by rw [←mul_sum,sum_rows,mul_comm]
  unfold phi at complete ⊢
  rw [sum_range_add,complete]
  congr 1
  rw [mul_sum]
  exact sum_congr rfl (fun s hs => row_block a w s (lt_of_lt_of_le (mem_range.mp hs) hr))

private theorem trip3 (v : ℕ) :
    trip miss v+6 = 3*row v+ctr v+(if v=0 then 2 else 0) := by
  by_cases h : v=0
  · subst v; decide
  · have hv : 0<v := by omega
    have a:=missed_in_row (s:=0) hv (by decide)
    have b:=missed_in_row (s:=1) hv (by decide)
    have c:=missed_in_row (s:=2) hv (by decide)
    simp [h,trip] at *; omega

theorem complete_misses {w : ℕ} (hw : 0<w) :
    total miss (9*w)+6*w=3*phi w+centers w+2 := by
  have e : (∑ v ∈ range w, (trip miss v+6))=
      ∑ v ∈ range w, (3*row v+ctr v+(if v=0 then 2 else 0)) :=
    sum_congr rfl fun v _ => trip3 v
  simp only [sum_add_distrib,←mul_sum,sum_const,card_range,nsmul_eq_mul] at e
  simpa [total_trip,phi,centers,hw,Nat.mul_comm w 6] using e

theorem partial_misses {w r : ℕ} (hw : 0<w) (hr : r≤9) :
    2*(∑ s ∈ range r,sample miss (9*w+s))+2*tailWeight r =
    tailWeight r*row w+tailCenter r*ctr w := by
  unfold tailWeight tailCenter
  rw [mul_sum,mul_sum,←sum_add_distrib,sum_mul,sum_mul,←sum_add_distrib]
  apply sum_congr rfl
  intro s hs
  have sc : s<9 := lt_of_lt_of_le (mem_range.mp hs) hr
  rw [sample_digit miss sc]
  by_cases t : s<3
  · have rowclaim := missed_in_row (v:=w) (s:=s) hw t
    by_cases e : s=1 <;> simpa [t,e] using rowclaim
  · simp [t]

private theorem loss_valid (r : ℕ) (hr:r<9) :
    phi r≤6*tailWeight r ∧ tailLoss r≤30 ∧ tailWeight r≤6 ∧ tailCenter r≤2 := by
  interval_cases r <;> decide

/-- Exact transfer to the classical unrestricted summatory Pascal function phi.
The row endpoints and the two deleted small columns are not swallowed by an
estimate. For w>0 this holds at every residue r=0,...,8. -/
theorem exact_transfer {w r : ℕ} (hw : 0<w) (hr : r<9) :
    phi (9*w+r) + 12*centers w + 24 + tailLoss r*row w + 6*tailCenter r*ctr w =
    12*total miss (9*w+r) + 72*w + 12*tailWeight r := by
  have p := phi_block 2 w r (by omega)
  norm_num1 at p
  have c:=complete_misses hw
  have t:=partial_misses hw (Nat.le_of_lt hr)
  have h : total miss (9*w+r) = total miss (9*w)+(∑ s ∈ range r,sample miss (9*w+s)) := by
    unfold total; rw [sum_range_add]
  have co:= (loss_valid r hr).1
  have sub : tailLoss r+phi r=6*tailWeight r := by unfold tailLoss; omega
  have pr := congrArg (fun x : ℕ => x * row w) sub
  simp only [Nat.add_mul] at pr
  rw [p,h]
  nlinarith only [c,t,pr]

/-- Uniform all-height bounds with an explicit sublinear center correction.
As the proof below and its two explicit subsequences show, the limiting linear
slopes 42 and 72 (in units of w) cannot be improved. -/
theorem linear_bracket {w r : ℕ} (hw : 0<w) (hr : r<9) :
    12*total miss (9*w+r)+42*w ≤ phi (9*w+r)+12*centers w+66 ∧
    phi (9*w+r) ≤ 12*total miss (9*w+r)+72*w+48 := by
  have e:=exact_transfer hw hr
  have ⟨_,hl,ha,hb⟩:=loss_valid r hr
  have er := Nat.mul_le_mul hl (row_bound w)
  have ec : ctr w≤1 := by have f:=ctr_bound w; split at f <;> omega
  have ey := Nat.mul_le_mul hb ec
  have ez : 6*tailCenter r*ctr w≤12 := by nlinarith only [ey]
  constructor <;> nlinarith only [e,er,ha,ez,Nat.zero_le (12*tailWeight r),
    Nat.zero_le (12*centers w),Nat.zero_le (tailLoss r*row w),Nat.zero_le (6*tailCenter r*ctr w)]

private theorem full_last (k : ℕ) : row (3^k-1)=3^k ∧ ctr (3^k-1)=1 := by
  induction k with
  | zero => decide
  | succ k ih =>
    have p : 0<3^k := pow_pos (by decide) _
    have g : 3^(k+1)-1=3*(3^k-1)+2 := by rw [pow_succ']; omega
    rw [g,base_row _ _ (by decide),base_ctr _ _ (by decide),ih.1,ih.2,pow_succ']
    simp
private theorem centers_last (k : ℕ) : centers (3^k-1)+1=2^k := by
  have h:= sum_ctrs k
  rw [show 3^k=(3^k-1)+1 by have := pow_pos (by decide : 0<3) k; omega,sum_range_succ,
    (full_last k).2] at h
  exact h

theorem upper_slope_sequence (k : ℕ) :
    phi (9*3^k)+12*2^k+24=12*total miss (9*3^k)+72*3^k := by
  have h:=exact_transfer (w:=3^k) (r:=0) (pow_pos (by decide) _) (by decide)
  have c:centers (3^k)=2^k:=sum_ctrs k
  rw [show tailWeight 0=0 by decide,show tailCenter 0=0 by decide,
    show tailLoss 0=0 by decide,c] at h
  simpa using h

theorem lower_slope_sequence (k : ℕ) (hk : 0<k) :
    let w:=3^k-1
    phi (9*w+3)+12*2^k=12*total miss (9*w+3)+42*w+18 := by
  dsimp only
  have hp : 1<3^k := one_lt_pow₀ (by decide) (by omega)
  have h:=exact_transfer (w:=3^k-1) (r:=3) (by omega) (by decide)
  rw [show tailWeight 3=6 by decide,show tailCenter 3=2 by decide,
      show tailLoss 3=30 by decide,(full_last k).1,(full_last k).2] at h
  have c:=centers_last k
  omega

#print axioms linear_bracket
#print axioms upper_slope_sequence
#print axioms lower_slope_sequence
#print axioms phi_block
#print axioms exact_transfer
end Windmill.ThreeColors