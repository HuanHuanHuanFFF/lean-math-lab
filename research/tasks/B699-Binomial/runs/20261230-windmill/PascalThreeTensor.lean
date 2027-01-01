import PascalThreeSmallProfile
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

/-- Per-residue weakly descending digit chains. The first s coordinates get
one additional observation beyond the common block count t. -/
def coordShape : ℕ → ℕ → ℕ → ℕ → ℕ
  | 0,_,_,_ => 1
  | d+1,e,t,s => (t+(if 0<s then 1 else 0)+e%3).choose (e%3) *
      coordShape d (e/3) t (s-1)

private theorem coord_simp (d k t s y : ℕ) (hy:y<3) :
    coordShape (d+1) (3*k+y) t s = (t+(if 0<s then 1 else 0)+y).choose y *
      coordShape d k t (s-1) := by
  simp only [coordShape,show (3*k+y)%3=y by omega,show (3*k+y)/3=k by omega]

private theorem tri (l x : ℕ) (hx:x<3) :
    (l+0).choose 0 + (if 1≤x then (l+1).choose 1 else 0) +
      (if 2≤x then (l+2).choose 2 else 0) = (l+1+x).choose x := by
  interval_cases x
  · simp
  · simp;omega
  · rw [show l+1+2=(l+2)+1 by omega,Nat.choose_succ_succ (l+2) 1]
    simp;omega

private theorem tensor_local (w k x d t s : ℕ) (hx:x<3) :
   nz (3*w+x) (3*k)*coordShape (d+1) (3*k) t s+
   nz (3*w+x) (3*k+1)*coordShape (d+1) (3*k+1) t s+
   nz (3*w+x) (3*k+2)*coordShape (d+1) (3*k+2) t s=
     ((t+(if 0<s then 1 else 0)+1+x).choose x) *
            (nz w k*coordShape d k t (s-1)) := by
  have h0:=nz_digit w k x 0 hx (by decide)
  have c0:=coord_simp d k t s 0 (by decide)
  simp only [add_zero,zero_le,if_true] at h0 c0
  rw [h0,c0,nz_digit _ _ _ _ hx (by decide),nz_digit _ _ _ _ hx (by decide),
    coord_simp _ _ _ _ _ (by decide),coord_simp _ _ _ _ _ (by decide)]
  have simplex:=tri (t+(if 0<s then 1 else 0)) x hx
  split_ifs at * <;> rw [←simplex] <;> ring

/-- The zeta transform of a digit-chain volume advances each coordinate by one. -/
theorem shape_transform (d : ℕ) (e t s : ℕ) (he:e<3^d) :
 (∑ k∈range (3^d),nz e k*coordShape d k t s)=coordShape d e (t+1) s := by
  induction d generalizing e s with
  | zero=>
    have :e=0:=by simpa using he
    simp [this,coordShape,nz]
  | succ d ih=>
    let w:=e/3;let x:=e%3
    have hx:x<3:=by dsimp [x];omega
    have split:3*w+x=e:=Nat.div_add_mod ..
    have hw:w<3^d:= (Nat.div_lt_iff_lt_mul (by decide:0<3)).2 (by simpa [pow_succ] using he)
    rw [pow_succ',sum_three]
    have h:=sum_congr (s₁:=range (3^d)) rfl (fun k _=>tensor_local w k x d t s hx)
    rw [split] at h;rw [h,←mul_sum,ih w (s-1) hw]
    rw [←split,coord_simp _ _ _ _ _ hx]
    congr 2;omega

private theorem count_split (Q w : ℕ) (f : ℕ→ℕ) :
    (∑ j∈range (Q*w), f j)=∑ k∈range w,∑ z∈range Q, f (Q*k+z) := by
  induction w with
  | zero=>simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

private theorem shape_empty (d e : ℕ) : coordShape d e 0 0=1 := by
  induction d generalizing e with
  | zero=>rfl
  | succ d ih=>simp [coordShape,ih]

private theorem head_flag (w k x : ℕ) (hx:x<3) :
  nz (3*w+x) (3*k)+nz (3*w+x) (3*k+1)+nz (3*w+x) (3*k+2)=(x+1)*nz w k := by
  have h0:=nz_digit w k x 0 hx (by decide)
  simp only [add_zero,zero_le,if_true] at h0
  rw [h0,nz_digit _ _ _ _ hx (by decide),nz_digit _ _ _ _ hx (by decide)]
  interval_cases x <;> simp <;> omega

private theorem head_count (d e s : ℕ) (hs:s≤d) :
  (∑ j∈range (3^s),nz e j)=coordShape d e 0 s := by
  induction d generalizing e s with
  | zero=>
    have h:s=0:=by omega
    simp [h,nz,coordShape]
  | succ d ih=>
    cases s with
    | zero=>simp [nz,shape_empty]
    | succ v=>
      let w:=e/3;let x:=e%3
      have split:3*w+x=e:=Nat.div_add_mod ..
      have hx:x<3:=by dsimp [x];omega
      rw [pow_succ',sum_three]
      have f:=sum_congr (s₁:=range (3^v)) rfl (fun k _=>head_flag w k x hx)
      rw [split] at f;rw [f,←mul_sum,ih w v (by omega)]
      rw [←split,coord_simp _ _ _ _ _ hx]
      simp [Nat.add_comm 1 x]

/-- Exact closed product for *all* small offsets and all lengths, not just a
complete multiple of the intrinsic digit period. -/
theorem exact_small_shape (d : ℕ) (t s e : ℕ) (hs:s≤d) (he:e<3^d) :
  supportCount (3^d) e ((3^d)^t*3^s)=coordShape d e t s := by
  let Q:=3^d
  induction t generalizing e with
  | zero=>
    rw [pow_zero,one_mul]
    unfold supportCount
    have lt:3^s≤Q:=Nat.pow_le_pow_right (by decide) hs
    have eq (j : ℕ) (hj:j<3^s) : line Q e j=nz e j := by
      have v:=lag_block d e 0 j he (lt_of_lt_of_le hj lt)
      simpa [line,nz] using v
    rw [sum_congr rfl (fun j hj=>eq j (mem_range.mp hj)),head_count d e s hs]
  | succ t ih=>
    rw [pow_succ' Q,mul_assoc]
    unfold supportCount
    rw [count_split,sum_comm]
    have loc (r : ℕ) (hr:r<Q) :
      (∑ k∈range (Q^t*3^s),line Q e (Q*k+r))=
             nz e r*coordShape d r t s := by
      have a:=sum_congr (s₁:=range (Q^t*3^s)) rfl
        (fun k _=>lag_block d e k r he hr)
      rw [a,←sum_mul,mul_comm]
      exact congrArg (fun x=>nz e r*x) (ih r hr)
    rw [sum_congr rfl (fun r hr=>loc r (mem_range.mp hr)),shape_transform d e t s he]

#print axioms shape_transform
#print axioms exact_small_shape
end Windmill.ThreeColors