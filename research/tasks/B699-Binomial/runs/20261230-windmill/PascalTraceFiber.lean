import ThirdDepthRetention
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.PascalTraceFiber
open Finset
open Windmill.ThirdDepth

/-- Conditional digit interval width. b and c are incoming/outgoing borrow bits. -/
def wid (p d : ℕ) (b c : Bool) : ℕ :=
    if c then p-1-d+b.toNat else d+1-b.toNat

/-- A 0 followed by p-1 forces genuine branching on any realized trace. -/
theorem forced_pair (p : ℕ) (hp : 3≤p) (b c e : Bool)
    (h₁ : 0<wid p 0 b c) (h₂ : 0<wid p (p-1) c e) :
    2≤wid p 0 b c ∨ 2≤wid p (p-1) c e := by
  cases b <;> cases c <;> cases e <;> simp_all [wid] <;> omega

/-- At every depth reflection of a legal column preserves its actual outgoing borrow. -/
theorem borrow_reflection (p n j e : ℕ) (fixed : p=3 ∨ p=5) (hj : j≤n) :
    borrow p n (n-j) e ↔ borrow p n j e := by
  rw [←residue_borrow p n (n-j) e fixed (Nat.sub_le _ _),
      ←residue_borrow p n j e fixed hj, Nat.sub_sub_self hj, Nat.add_comm]

/-- The full trace, rather than just its Hamming weight, is reflection-invariant. -/
theorem trace_reflection (p n j L : ℕ) (fixed : p=3 ∨ p=5) (hj : j≤n) :
    (Finset.range L).filter (fun e => n%p^(e+1)<(n-j)%p^(e+1)) =
    (Finset.range L).filter (fun e => n%p^(e+1)<j%p^(e+1)) := by
  ext e
  simp only [Finset.mem_filter]
  exact and_congr_right_iff.mpr (fun _ => borrow_reflection p n j (e+1) fixed hj)

/-- The probability of a forced high borrow for two independent uniform digits
is exactly the fraction of cells above the diagonal. This gives the target
averaging contraction used in the paper, not a formalization of the whole limit. -/
theorem forced_pairs_count (w : ℕ) :
    2 * ∑ d ∈ Finset.range w, (w-1-d) = w*(w-1) := by
  induction w with
  | zero => simp
  | succ w ih =>
    rw [Finset.sum_range_succ]
    have hs : (∑ d ∈ Finset.range w, (w+1-1-d)) =
        (∑ d ∈ Finset.range w, (w-1-d)) + w := by
      have h : (∑ d ∈ Finset.range w, (w+1-1-d)) =
               ∑ d ∈ Finset.range w, ((w-1-d)+1) := by
        apply Finset.sum_congr rfl
        intro d hd
        have := Finset.mem_range.mp hd
        omega
      rw [h,Finset.sum_add_distrib]
      simp
    rw [hs]
    rcases w with _|v
    · simp
    · simp only [Nat.add_sub_cancel, Nat.sub_self,Nat.add_zero] at *
      nlinarith

#print axioms forced_pair
#print axioms borrow_reflection
#print axioms trace_reflection
#print axioms forced_pairs_count
end Windmill.PascalTraceFiber