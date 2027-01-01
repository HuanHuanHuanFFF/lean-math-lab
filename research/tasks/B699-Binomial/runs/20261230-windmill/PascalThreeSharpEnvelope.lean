import PascalThreeIntegerEnvelope
set_option autoImplicit false
open Finset
open scoped BigOperators
open Windmill.ThreeColors
namespace Windmill.DigitChain

private theorem place (d e t s : ℕ):
  (∑ x∈range (3^d),flag true e x*depthWeight true d x t s)=depthWeight true d e (t+1) s := by
  induction d generalizing e s with
  | zero=>simp [flag_zero,depthWeight]
  | succ d ih=>
    let w:=e/3;let z:=e%3;let b:=2-z;let l:=t+(if 0<s then 1 else 0)
    have es:3*w+z=e:=Nat.div_add_mod ..;have z3:z<3:=Nat.mod_lt _ (by decide);have b3:b<3:=by dsimp [b];omega
    have split (L : ℕ) (f:ℕ→ℕ):
      (∑ x∈range (3*L),f x)=∑ y∈range 3,∑ k∈range L, f (3*k+y) := by
      rw [sum_comm,sum_three];apply sum_congr rfl;intro k _;simp [sum_range_succ]
    rw [pow_succ',split]
    have part (y : ℕ) (hy:y<3): (∑ k∈range (3^d),flag true e (3*k+y)*
        depthWeight true (d+1) (3*k+y) t s)=
        (if y≤b then K l (2-y) else 0)*depthWeight true d w (t+1) (s-1) := by
      have fl (k : ℕ): flag true e (3*k+y)=flag true w k*(if y≤b then 1 else 0) := by
        have p:=flag_block true 1 w k z y z3 hy
        simpa only [pow_one,es,flag_small true z y z3 hy,cap,if_true] using p
      have term (k : ℕ): flag true e (3*k+y)*depthWeight true (d+1) (3*k+y) t s=
          (if y≤b then K l (2-y) else 0)*(flag true w k*depthWeight true d k t (s-1)):=by
        rw [fl]
        simp only [depthWeight,show (3*k+y)%3=y by omega,show (3*k+y)/3=k by omega,cap,if_true]
        dsimp only [l]
        by_cases h:y≤b
        · rw [if_pos h,if_pos h,mul_one];ac_rfl
        · simp [h]
      rw [sum_congr rfl (fun k _=>term k),←mul_sum,ih]
    rw [sum_congr rfl (fun y hy=>part y (mem_range.mp hy)),←sum_mul]
    have eq:(∑ y∈range 3, if y≤b then K l (2-y) else 0)=K (l+1) b:=by
      interval_cases b <;> simp [K,sum_range_succ]
    rw [eq];change _=K (t+1+(if 0<s then 1 else 0)) b*depthWeight true d w (t+1) (s-1)
    have same:l+1=t+1+(if 0<s then 1 else 0):=by dsimp [l];omega
    rw [same]

/-- Opposite digit order is actually attained by the ordinary Pascal
coefficients on n=(1+3^d)j, uniformly for every block length. -/
theorem shifted_power_exact (d e t s : ℕ) (he:e<3^d) (hs:s≤d) :
   volume true d 1 e ((3^d)^t*3^s)=depthWeight true d e t s := by
  induction t generalizing e with
  | zero=>simp [initial_block true d 1 e s hs]
  | succ t ih=>
    rw [pow_succ' (3^d),mul_assoc,volume_step]
    simp only [Nat.div_eq_of_lt he,one_mul,zero_add]
    rw [sum_congr rfl (fun x hx=>by rw [ih x (mem_range.mp hx)]),place]

/-- A direct comparison between genuine, fully evaluated integer binomial rows:
inside either d-lag class, every translated count is bounded by the *unshifted*
slope 1+3^d at identical height. The constant one is attained. -/
theorem sharp_pascal_bound (rev:Bool) (d u t s e : ℕ) (hu:u%3≠0) (hs:s≤d):
  (∑ j∈range ((3^d)^t*3^s),line (3^d*u+(if rev then 1 else 0)) e j) ≤
    ∑ j∈range ((3^d)^t*3^s),line (3^d+1) 0 j := by
  have tovol (rr:Bool) (v b : ℕ) :
      (∑ j∈range ((3^d)^t*3^s),line (3^d*v+(if rr then 1 else 0)) b j)=
        volume rr d v b ((3^d)^t*3^s) := by
    unfold volume;apply sum_congr rfl;intro j _;exact (cells_are_binomial rr d v b j).symm
  rw [tovol rev u e]
  have target:=tovol true 1 0
  simp only [mul_one,if_true] at target
  rw [target,shifted_power_exact d 0 t s (pow_pos (by decide) _) hs]
  exact (actual_integer_upper rev d u hu t s e hs).trans (full_envelope rev d e t s)

#print axioms shifted_power_exact
#print axioms sharp_pascal_bound
end Windmill.DigitChain