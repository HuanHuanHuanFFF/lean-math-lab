import PascalThreeSeeds
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors
/-- A fixed low ternary word that preserves every continuation from a known
affine intercept state; `r` encodes the little-endian word in length `t`. -/
def word (a e z t r : ℕ) := r<3^t ∧ ∀ k,line a e (3^t*k+r)=line a z k

theorem word_of_block {a e z t r : ℕ} (bound:r<3^t) (shift:(a*r+e)/3^t=z)
    (ok:nz ((a*r+e)%3^t) r=1) : word a e z t r := by
  refine ⟨bound,fun k=>?_⟩
  have pos:0<3^t:=pow_pos (by decide) _
  have form : a*(3^t*k+r)+e=3^t*(a*k+z)+(a*r+e)%3^t := by
    calc _=3^t*(a*k)+(a*r+e):=by ring
         _=_:=by rw [←shift,mul_add,add_assoc,Nat.div_add_mod]
  unfold line
  rw [form,nz_block t _ _ _ _ (Nat.mod_lt _ pos) bound,ok,mul_one]

theorem word_comp {a e z w t h r s : ℕ} (one:word a e z t r) (two:word a z w h s) :
    word a e w (t+h) (3^t*s+r) := by
  obtain ⟨rb,p⟩:=one;obtain ⟨sb,q⟩:=two
  refine ⟨?_,fun k=>?_⟩
  · rw [pow_add]
    have x:=Nat.mul_le_mul_left (3^t) (show s+1≤3^h by omega)
    rw [Nat.mul_succ] at x;omega
  · rw [show 3^(t+h)*k+(3^t*s+r)=3^t*(3^h*k+s)+r by rw [pow_add];ring,p,q]

private theorem split_block (g : ℕ→ℕ) (Q w : ℕ) :
  (∑ k∈range (Q*w),g k)=∑ v∈range w,∑ r∈range Q,g (Q*v+r) := by
  induction w with
  | zero=>simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

theorem two_loops {a e t r s : ℕ} (one:word a e e t r) (two:word a e e t s) (ne:r≠s) (m : ℕ) :
    2^m ≤ ∑ k∈range ((3^t)^m),line a e k := by
  induction m with
  | zero=>simp [line,nz]
  | succ m ih=>
    rw [pow_succ' (3^t),split_block,sum_comm]
    let S : Finset ℕ:={r,s}
    have keep:S⊆range (3^t):=by
      intro z hz
      rcases (show z=r ∨ z=s by simpa [S] using hz) with rfl|rfl
      · exact mem_range.mpr one.1
      · exact mem_range.mpr two.1
    have sub:=sum_le_sum_of_subset_of_nonneg (f:=fun z=>∑ k∈range ((3^t)^m),line a e (3^t*k+z))
        keep (fun _ _ _=>Nat.zero_le _)
    have eq : (∑ z∈S,∑ k∈range ((3^t)^m),line a e (3^t*k+z)) =
            2*(∑ k∈range ((3^t)^m),line a e k) := by
       simp only [S,sum_insert (show r∉({s}:Finset ℕ) by simpa using ne),sum_singleton,one.2,two.2]
       omega
    rw [eq] at sub
    simpa only [pow_succ' 2 m] using (Nat.mul_le_mul_left 2 ih).trans sub

private theorem seg_start {a : ℕ} (ha:a%3≠0) (T : ℕ) (atop:a<3^T) (apos:0<a) :
  word a 0 0 T 1 := by
  apply word_of_block (by omega)
  · simp [Nat.div_eq_of_lt atop]
  · simp [nz,Nat.mod_eq_of_lt atop,ha]

theorem without_three_exp {a : ℕ} (ha:a%3≠0) (e T m : ℕ) (atop:a<3^T) (lb:1<a) :
   2^m ≤ ∑ k∈range ((3^T)^m*3^(Nat.log 3 e+1)),line a e k := by
  let c:=Nat.log 3 e+1;let P:=3^c
  have ep:e<P:=Nat.lt_pow_succ_log_self (by decide) e
  have z:word a e 0 c 0 := by
    apply word_of_block (Nat.zero_lt_of_lt ep)
    · simpa using ep
    · simp [nz]
  have zero:word a 0 0 T 0 := by
    apply word_of_block (pow_pos (by decide) _)
    · simp
    · simp [nz]
  have L:=two_loops zero (seg_start ha T atop (by omega)) (by decide) m
  apply L.trans
  rw [Nat.mul_comm,split_block,sum_comm]
  have h:(∑ k∈range ((3^T)^m),line a 0 k)=∑ k∈range ((3^T)^m),line a e (P*k+0) := by
    apply sum_congr rfl;intro k _;exact (z.2 k).symm
  rw [h]
  exact single_le_sum (s:=range P) (f:=fun r=>∑ k∈range ((3^T)^m),line a e (P*k+r))
    (fun _ _ => Nat.zero_le _) (mem_range.mpr (show 0<P by omega))

#print axioms two_loops
#print axioms without_three_exp
end Windmill.ThreeColors