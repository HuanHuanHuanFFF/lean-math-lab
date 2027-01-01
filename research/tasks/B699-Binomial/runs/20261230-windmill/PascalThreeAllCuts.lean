import PascalThreeCapacity
set_option autoImplicit false
open Finset
namespace Windmill.CyclicShadow
def hop {ι : Type*} (next:ι→ι) : ℕ→ι→ι
 | 0,i=>i
 | m+1,i=>hop next m (next i)
def cutWeight {ι : Type*} (next:ι→ι) (v:ι→ℕ) : ℕ→ι→ℕ
 | 0,_=>0
 | m+1,i=>v i+3*cutWeight next v m (next i)

private theorem last_weight {ι : Type*} (next:ι→ι) (v:ι→ℕ) (m : ℕ) (i : ι) :
 cutWeight next v (m+1) i=cutWeight next v m i+3^m*v (hop next m i) := by
 induction m generalizing i with
 | zero=>simp [cutWeight,hop]
 | succ m ih=>
   change v i+3*cutWeight next v (m+1) (next i)=
      (v i+3*cutWeight next v m (next i))+3^(m+1)*v (hop next m (next i))
   rw [ih (next i),pow_succ'];ring

private theorem rotated {ι : Type*} (next:ι→ι) (v:ι→ℕ) (r : ℕ)
    (period:∀ i,hop next r i=i) (i : ι) :
  3*cutWeight next v r (next i)=cutWeight next v r i+(3^r-1)*v i := by
  have eq:=last_weight next v r i
  change v i+3*cutWeight next v r (next i)=_ at eq
  rw [period i] at eq
  have pos:0<3^r:=pow_pos (by decide) _
  have div: (3^r-1+1)*v i=3^r*v i:=by rw [Nat.sub_add_cancel (by omega)]
  rw [Nat.add_mul,one_mul] at div
  omega

private theorem mono_weight {ι : Type*} (next:ι→ι) (z B:ι→ℕ) (le:∀ i,z i≤B i)
 (m : ℕ) (i : ι) : cutWeight next z m i≤cutWeight next B m i := by
 induction m generalizing i with
 | zero=>rfl
 | succ m ih=>dsimp [cutWeight];have b:=ih (next i);have c:=le i;omega

private theorem telescoping {ι : Type*} (next:ι→ι) (z y c : ι→ℕ)
  (eq:∀ i,z i+c i=y i+3*c (next i)) (m : ℕ) (i : ι) :
  cutWeight next z m i+c i=cutWeight next y m i+3^m*c (hop next m i) := by
  induction m generalizing i with
  | zero=>simp [cutWeight,hop]
  | succ m ih=>
    change z i+3*cutWeight next z m (next i)+c i=
      y i+3*cutWeight next y m (next i)+3^(m+1)*c (hop next m (next i))
    rw [pow_succ',Nat.mul_assoc]
    have loc:=eq i;have nxt:=ih (next i);omega

/-- Exact simultaneous cut criterion. A single direction of the cycle is not
sufficient; *all* cuts together are both necessary and sufficient, even with
arbitrary nonnegative target masses, not only ternary digits. -/
theorem all_cuts {ι : Type*} [Fintype ι] (next:ι→ι) (r : ℕ) (hr:0<r)
    (period:∀ i,hop next r i=i) (B y : ι→ℕ) :
 realized next B y ↔ ∀ i,cutWeight next y r i≤cutWeight next B r i := by
  have powgt:1<3^r := one_lt_pow₀ (by decide) (by omega)
  constructor
  · rintro ⟨z,c,ok⟩ i
    have eq:=telescoping next z y c (fun j=>(ok j).2) r i
    rw [period i] at eq
    have upper:=mono_weight next z B (fun j=>(ok j).1) r i
    have mulc:=Nat.mul_le_mul_right (c i) (show 1≤3^r by omega)
    rw [one_mul] at mulc;omega
  · intro le
    let gap:=fun i=>cutWeight next B r i-cutWeight next y r i
    apply rotated_sufficient next B y gap (3^r-1) (by omega)
    intro i
    have q:=rotated next B r period i
    have t:=rotated next y r period i
    have g (j : ι):gap j+cutWeight next y r j=cutWeight next B r j:=
      Nat.sub_add_cancel (le j)
    have g1:=g i;have g2:=g (next i);omega

#print axioms all_cuts
end Windmill.CyclicShadow