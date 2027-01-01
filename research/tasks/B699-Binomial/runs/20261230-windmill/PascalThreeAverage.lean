import PascalThreeMixture
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem splitColumns (Q N : ℕ) (f : ℕ→ℕ) :
    (∑ j∈range (Q*N), f j)=∑ k∈range N,∑ r∈range Q, f (Q*k+r) := by
  induction N with
  | zero=>simp
  | succ N ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=N)]

theorem finite_periodic (a E u m j : ℕ) (hj:j<3^m) :
       line a (E+3^m*u) j=line a E j := by
  have p:0<3^m:=pow_pos (by decide) _
  have left:=complete_prefix a (E+3^m*u) m 0 j hj
  have right:=complete_prefix a E m 0 j hj
  simp only [mul_zero,zero_add] at left right
  have one (q : ℕ):line a q 0=1:=by simp [line,nz]
  rw [one,one_mul] at left right
  rw [left,right,←add_assoc,Nat.add_mul_mod_self_left]

private theorem top_digit (a E v : ℕ) (h:v<3) :
 (∑ t∈range 3,line a (E+t) v)=3-v := by
  have digit (t : ℕ): line a (E+t) v=if v≤(a*v+E+t)%3 then 1 else 0 := by
    have l:=line_digit a (E+t) 0 v h
    simp only [mul_zero,zero_add] at l
    rw [l,←add_assoc]
    simp [line,nz]
  rw [sum_congr rfl (fun t _=>digit t)]
  simp only [sum_range_succ,sum_range_zero,zero_add]
  have div:(a*v+E)%3<3:=Nat.mod_lt _ (by decide)
  have mod (t : ℕ): (a*v+E+t)%3=((a*v+E)%3+t)%3:=by omega
  simp only [mod 1,mod 2,add_zero]
  generalize (a*v+E)%3=q at *
  interval_cases q <;> interval_cases v <;> decide

/-- Each interleaved refinement has total weight six times the parent count.
Equivalently the normalized counts are an exact martingale under uniformly
sampled ternary translation digits. -/
theorem one_step_average (a E m : ℕ):
  (∑ t∈range 3,supportCount a (E+3^m*t) (3^(m+1)))=
                       6*supportCount a E (3^m) := by
  let P:=3^m
  have pos:0<P:=pow_pos (by decide) _
  have one (q : ℕ):line a q 0=1:=by simp [line,nz]
  have low (r : ℕ) (hr:r<P) : line a E r=nz ((a*r+E)%P) r := by
    have z:=complete_prefix a E m 0 r hr
    simpa only [mul_zero,zero_add,one,one_mul] using z
  have splitest (v r t : ℕ) (hr:r<P) :
    line a (E+P*t) (P*v+r) = line a ((a*r+E)/P+t) v * line a E r := by
    have w:=complete_prefix a (E+P*t) m v r hr
    change line a (E+P*t) (P*v+r)=line a ((a*r+(E+P*t))/P) v*nz ((a*r+(E+P*t))%P) r at w
    rw [←add_assoc,Nat.add_mul_div_left _ _ pos,Nat.add_mul_mod_self_left,←low r hr] at w
    exact w
  have inside (r : ℕ) (hr:r<P) :
      (∑ v∈range 3,∑ t∈range 3,line a (E+P*t) (P*v+r))=6*line a E r := by
    have per (v : ℕ) (hv:v<3): (∑ t∈range 3,line a (E+P*t) (P*v+r))=(3-v)*line a E r := by
      rw [sum_congr rfl (fun t _=>splitest v r t hr),←sum_mul,top_digit a _ v hv]
    rw [sum_congr rfl (fun v hv=>per v (mem_range.mp hv)),←sum_mul];rfl
  unfold supportCount
  rw [pow_succ]
  change (∑ t∈range 3,∑ k∈range (P*3),line a (E+P*t) k)=_
  rw [sum_congr rfl (fun t _=>splitColumns P 3 (line a (E+P*t))),sum_comm]
  have swap (v : ℕ): (∑ t∈range 3,∑ r∈range P,line a (E+P*t) (P*v+r))=
                     ∑ r∈range P,∑ t∈range 3,line a (E+P*t) (P*v+r):=sum_comm
  rw [sum_congr rfl (fun v _=>swap v),sum_comm,sum_congr rfl (fun r hr=>inside r (mem_range.mp hr)),mul_sum]

theorem all_step_average (a E m k : ℕ):
  (∑ u∈range (3^k),supportCount a (E+3^m*u) (3^(m+k)))=
                       6^k*supportCount a E (3^m) := by
  induction k with
  | zero=>simp
  | succ k ih=>
    rw [pow_succ 3 k,splitColumns,sum_comm]
    have per (v : ℕ): (∑ t∈range 3,supportCount a (E+3^m*(3^k*t+v)) (3^(m+(k+1))))=
                  6*supportCount a (E+3^m*v) (3^(m+k)) := by
      have eq (t : ℕ):E+3^m*(3^k*t+v)=(E+3^m*v)+3^(m+k)*t:=by rw [pow_add];ring
      simp_rw [eq];exact one_step_average _ _ _
    rw [sum_congr rfl (fun v _=>per v),←mul_sum,ih,pow_succ' 6 k,mul_assoc]

theorem every_scale_mean (a E m : ℕ) :
 (∑ e∈range (3^m),supportCount a (E+e) (3^m))=6^m := by
 simpa [supportCount,line,nz] using all_step_average a E 0 m

#print axioms finite_periodic
#print axioms all_step_average
#print axioms every_scale_mean
end Windmill.ThreeColors