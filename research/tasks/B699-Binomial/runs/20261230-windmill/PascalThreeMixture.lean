import PascalThreeTensor
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem complete_prefix (a e h k r : ℕ) (hr:r<3^h) :
 line a e (3^h*k+r)=line a ((a*r+e)/3^h) k*nz ((a*r+e)%3^h) r := by
  let P:=3^h
  have large:0<P:=pow_pos (by decide) h
  have eq:a*(P*k+r)+e=P*(a*k+(a*r+e)/P)+(a*r+e)%P:=by
    calc _=P*(a*k)+(a*r+e):=by ring
         _=_:=by rw [mul_add,add_assoc,Nat.div_add_mod]
  unfold line
  rw [eq]
  exact nz_block h _ _ _ _ (Nat.mod_lt _ large) hr

private theorem split (Q w : ℕ) (f : ℕ→ℕ) :
    (∑ j∈range (Q*w),f j)=∑ k∈range w,∑ z∈range Q, f (Q*k+z) := by
  induction w with
  | zero=>simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

theorem prefix_count_full (a e h N : ℕ) :
 supportCount a e (3^h*N)=∑ r∈range (3^h),
    nz ((a*r+e)%3^h) r*supportCount a ((a*r+e)/3^h) N := by
  unfold supportCount
  rw [split,sum_comm]
  apply sum_congr rfl;intro r hr
  have eq:=sum_congr (s₁:=range N) rfl (fun k _=>complete_prefix a e h k r (mem_range.mp hr))
  rw [eq,←sum_mul,mul_comm]

private theorem upper_state (Q e P r : ℕ) (ep:e<P) (rp:r<P) :
    (Q*r+e)/P≤Q := by
  have h:=Nat.mul_le_mul_left Q (show r+1≤P by omega)
  rw [Nat.mul_succ] at h
  apply Nat.le_of_lt_succ
  apply (Nat.div_lt_iff_lt_mul (by omega :0<P)).2
  rw [Nat.succ_mul];omega

private theorem small_step (Q z x : ℕ) (qp:0<Q) (three:Q%3=0) (x3:x<3) (zq:z≤Q)
  (ok:nz ((Q*x+z)%3) x≠0) : (Q*x+z)/3<Q := by
  have bound: Q*x≤Q*2 := Nat.mul_le_mul_left _ (by omega)
  by_cases eq:z=Q
  · subst z
    have zero:(Q*x+Q)%3=0:=by rw [Nat.add_mod,Nat.mul_mod,three];simp
    rw [zero] at ok
    have xx:x=0:=by interval_cases x <;> first | rfl | contradiction
    rw [xx,mul_zero,zero_add];exact Nat.div_lt_self qp (by decide)
  · apply (Nat.div_lt_iff_lt_mul (by decide:0<3)).2;omega

/-- A completely explicit *finite positive mixture* of the quasi-polynomial
coordinate formulas, valid from h+1 input digits onward for any e<3^h.
The coefficients and shifts are independent of t,s (no asymptotic approximation). -/
theorem all_offsets_finite_formula (d h e t s : ℕ) (hd:0<d) (eh:e<3^h) (sd:s≤d) :
    let Q:=3^d;let P:=3^h;
    supportCount Q e (P*(3*(Q^t*3^s)))=
     ∑ r∈range P, nz ((Q*r+e)%P) r *
       ∑ x∈range 3,
         nz ((Q*x+(Q*r+e)/P)%3) x *
           coordShape d ((Q*x+(Q*r+e)/P)/3) t s := by
  let Q:=3^d;let P:=3^h
  have qp:0<Q:=pow_pos (by decide) d
  have mod3:Q%3=0:=by
    obtain ⟨k,dk⟩:=Nat.exists_eq_succ_of_ne_zero (by omega :d≠0)
    simp [Q,dk,pow_succ']
  change supportCount Q e (3^h*(3*(Q^t*3^s)))=_
  rw [prefix_count_full]
  apply sum_congr rfl;intro r hr
  congr 1
  let z:=(Q*r+e)/P
  have zq:z≤Q:=upper_state _ _ _ _ eh (mem_range.mp hr)
  change supportCount Q z (3^1*(Q^t*3^s))=_
  rw [prefix_count_full]
  simp only [pow_one]
  apply sum_congr rfl;intro x hx
  by_cases inactive:nz ((Q*x+z)%3) x=0
  · simp [inactive,z,Q,P]
  · have small:=small_step Q z x qp mod3 (mem_range.mp hx) zq inactive
    rw [exact_small_shape d t s _ sd small]

#print axioms all_offsets_finite_formula
end Windmill.ThreeColors