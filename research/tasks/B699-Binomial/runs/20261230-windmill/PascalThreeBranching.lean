import PascalThreeCycles
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem pick (b e h x : ℕ) (xl:x<3) (digit:x≤e/(3^h)%3) :
   word (3*b) e (b*x+e/3^(h+1)) (h+1) (3^h*x) := by
  let P:=3^h;let T:=3^(h+1)
  have small:0<P:=pow_pos (by decide) _
  have big:0<T:=pow_pos (by decide) _
  have tp:T=P*3:=by exact pow_succ 3 h
  have form:3*b*(P*x)+e=T*(b*x)+e := by rw [tp];ring
  have d:e/P%3<3:=by omega
  apply word_of_block
  · change P*x<T;rw [tp];exact Nat.mul_lt_mul_of_pos_left xl small
  · change (3*b*(P*x)+e)/T=_;rw [form,Nat.mul_add_div big]
  · change nz ((3*b*(P*x)+e)%T) (P*x)=1
    rw [form,Nat.mul_add_mod_self_left,tp,Nat.mod_mul]
    have z:=nz_block h (e/P%3) x (e%P) 0 (Nat.mod_lt _ small) small
    change nz (P*(e/P%3)+e%P) (P*x+0)=_ at z
    have live:nz (e/P%3) x=1 := by
      generalize he:e/P%3=y at *;change x≤y at digit
      interval_cases y <;> interval_cases x <;> decide +revert
    simp only [add_zero] at z
    rw [Nat.add_comm (e%P) _,z,live];simp [nz]

private theorem recovery (b q : ℕ) (qp:0<q) :
    word (3*b) q b (Nat.log 3 q+1) (3^Nat.log 3 q) := by
  let h:=Nat.log 3 q
  let P:=3^h
  have p:0<P:=pow_pos (by decide) _
  have lb:P≤q:=Nat.pow_log_le_self _ (by omega)
  have ub:q<3*P := by simpa [h,P,pow_succ'] using Nat.lt_pow_succ_log_self (by decide : 1<3) q
  have digit:q/P<3 :=(Nat.div_lt_iff_lt_mul p).2 ub
  have d:1≤q/P%3 := by rw [Nat.mod_eq_of_lt digit];exact Nat.div_pos lb p
  have x:=pick b q h 1 (by decide) d
  have hi:q/3^(h+1)=0:=Nat.div_eq_of_lt (by simpa [P,pow_succ'] using ub)
  simpa [hi] using x

private theorem prefix_mod (r k g p : ℕ) (h:g≤p) :
   (3^p*k+r)%(3^g)=r%(3^g) := by
  obtain ⟨v,rfl⟩:=Nat.exists_eq_add_of_le h
  rw [pow_add,Nat.mul_assoc,Nat.mul_add_mod_self_left]

private theorem swap_cycles {a b z p g h r s w : ℕ}
    (C:word a b b p r) (V:word a b z g s) (U:word a z b h w)
    (small:g≤p) (different:r%(3^g)≠s) :
    ∃ T R S, word a b b T R ∧ word a b b T S ∧ R≠S := by
  let C2:=word_comp V U
  refine ⟨p+(g+h),3^p*(3^g*w+s)+r,3^(g+h)*r+(3^g*w+s),word_comp C C2,?_,?_⟩
  · rw [Nat.add_comm p (g+h)];exact word_comp C2 C
  · intro eq
    have q:=congrArg (fun n=>n%(3^g)) eq
    rw [prefix_mod _ _ _ _ small,prefix_mod _ _ _ _ (by omega :g≤g+h),
      Nat.mul_add_mod_self_left,Nat.mod_eq_of_lt V.1] at q
    exact different q

/-- A positive non-power-of-3 feedback multiplier has two incompatible return
words, not just an arbitrarily long count-preserving single cycle. -/
theorem branching (b : ℕ) (bp:0<b) (nonpower:∀ h : ℕ,b≠3^h) :
    ∃ T R S, word (3*b) b b T R ∧ word (3*b) b b T S ∧ R≠S := by
  let d:=Nat.log 3 b;let P:=3^d
  have pp:0<P:=pow_pos (by decide) _
  have lb:P≤b:=Nat.pow_log_le_self _ (by omega)
  have ub:b<3*P:=by simpa [d,P,pow_succ'] using Nat.lt_pow_succ_log_self (by decide : 1<3) b
  have C:=recovery b b bp
  change word (3*b) b b (d+1) P at C
  by_cases rich:2*P≤b
  · have d0:b/P<3:=(Nat.div_lt_iff_lt_mul pp).2 ub
    have yes:2≤b/P%3:=by rw [Nat.mod_eq_of_lt d0];exact (Nat.le_div_iff_mul_le pp).2 rich
    have V:=pick b b d 2 (by decide) yes
    let z:=b*2+b/3^(d+1)
    have zp:0<z:=Nat.add_pos_left (Nat.mul_pos bp (by decide)) _
    apply swap_cycles C V (recovery b z zp) (by omega)
    rw [Nat.mod_eq_of_lt (by rw [pow_succ'];omega)]
    change P≠P*2;omega
  · let rem:=b-P
    have bpge:=nonpower d
    have rp:0<rem:=by dsimp [rem,P] at *;omega
    have bound:rem<P:=by dsimp [rem];omega
    let h:=Nat.log 3 rem
    have hd:h<d:=Nat.log_lt_of_lt_pow (by omega) bound
    let T:=3^h
    have tp:0<T:=pow_pos (by decide) _
    have rlo:T≤rem:=Nat.pow_log_le_self _ (by omega)
    have rhi:rem<3*T:=by simpa [T,h,pow_succ'] using Nat.lt_pow_succ_log_self (by decide : 1<3) rem
    have rd:0<rem/T%3:=by
      rw [Nat.mod_eq_of_lt ((Nat.div_lt_iff_lt_mul tp).2 rhi)]
      exact Nat.div_pos rlo tp
    obtain ⟨v,dv⟩:=Nat.exists_eq_add_of_le (show h+1≤d by omega)
    have pe:P=T*(3*3^v):=by change 3^d=_;rw [dv,pow_add,pow_succ];ring
    have eq:b=T*(3*3^v)+rem:=by rw [←pe];dsimp [rem];omega
    have same:b/T%3=rem/T%3:=by rw [eq,Nat.mul_add_div tp,Nat.mul_add_mod_self_left]
    have V:=pick b b h 1 (by decide) (by change 1≤b/T%3;omega)
    simp only [mul_one] at V
    let z:=b+b/3^(h+1)
    have zp:0<z:=Nat.add_pos_left bp _
    apply swap_cycles C V (recovery b z zp) (by omega)
    have zero:P%(3^(h+1))=0:=by change 3^d%_=0;rw [dv,pow_add,Nat.mul_mod_right]
    rw [zero];change 0≠T;omega

private theorem prefix_lift {a e b t r : ℕ} (pref:word a e b t r) (N : ℕ) :
    (∑ k∈range N,line a b k) ≤ ∑ k∈range (3^t*N),line a e k := by
  have split : ∀ w, (∑ k∈range (3^t*w),line a e k)=
      ∑ q∈range w,∑ x∈range (3^t),line a e (3^t*q+x) := by
    intro w;induction w with
    | zero=>simp
    | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]
  rw [split,sum_comm]
  have h : (∑ k∈range N,line a b k)=∑ k∈range N,line a e (3^t*k+r) := by
    apply sum_congr rfl;intro k _;exact (pref.2 k).symm
  rw [h];exact single_le_sum (s:=range (3^t)) (f:=fun x=>∑ k∈range N,line a e (3^t*k+x))
    (fun _ _=>Nat.zero_le _) (mem_range.mpr pref.1)

/-- Every positive translated slice of a multiple-of-three, non-power slope has
an honest exponential (in digit length) lower bound, not just infinitely many points. -/
theorem multiple_nongraphic_exp (b e : ℕ) (bp:0<b) (ep:0<e) (nonpower:∀ h : ℕ,b≠3^h) :
    ∃ T,∀ m,2^m ≤ ∑ k∈range (3^(Nat.log 3 e+1)*(3^T)^m),line (3*b) e k := by
  obtain ⟨T,R,S,p,q,d⟩:=branching b bp nonpower
  exact ⟨T,fun m=>(two_loops p q d m).trans (prefix_lift (recovery b e ep) _)⟩

#print axioms multiple_nongraphic_exp
#print axioms branching
end Windmill.ThreeColors