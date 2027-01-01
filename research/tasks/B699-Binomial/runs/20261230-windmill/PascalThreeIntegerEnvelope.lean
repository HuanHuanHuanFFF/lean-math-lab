import PascalThreePullback
set_option autoImplicit false
open Finset
open scoped BigOperators
open Windmill.ThreeColors
namespace Windmill.DigitChain

def cells (rev : Bool) (d u e j : ℕ) : ℕ := flag rev (3^d*u*j+e) j
def volume (rev : Bool) (d u e N : ℕ) := ∑ j∈range N,cells rev d u e j

theorem cells_are_binomial (rev:Bool) (d u e j : ℕ) :
  cells rev d u e j=line (3^d*u+(if rev then 1 else 0)) e j := by
  cases rev <;> simp [cells,flag,line]; congr 1; ring

private theorem prefix_cell (rev:Bool) (d u e k x : ℕ) (hx:x<3^d) :
  cells rev d u e (3^d*k+x)=cells rev d u (e/(3^d)+u*x) k*flag rev e x := by
  let Q:=3^d;let e0:=e%Q
  have pos:0<Q:=pow_pos (by decide) _
  have sm:e0<Q:=Nat.mod_lt _ pos
  have ed:Q*(e/Q)+e0=e:=Nat.div_add_mod ..
  have low:=flag_block rev d (e/Q) 0 e0 x sm hx
  change flag rev (Q*(e/Q)+e0) (Q*0+x)=_ at low
  rw [ed,mul_zero,zero_add,flag_zero,one_mul] at low
  have eq:Q*u*(Q*k+x)+e=Q*(Q*u*k+(e/Q+u*x))+e0:=by
    calc _=Q*u*(Q*k+x)+(Q*(e/Q)+e0):=by rw [ed]
         _=_:=by ring
  unfold cells
  change flag rev (Q*u*(Q*k+x)+e) (Q*k+x)=_
  rw [eq,flag_block rev d _ _ _ _ sm hx,low]

private theorem splitQ (Q N : ℕ) (f : ℕ→ℕ) :
    (∑ k∈range (Q*N), f k)=∑ v∈range N,∑ r∈range Q,f (Q*v+r) := by
  induction N with
  | zero=>simp
  | succ N ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=N)]

theorem volume_step (rev:Bool) (d u e N : ℕ) :
   volume rev d u e (3^d*N)=∑ x∈range (3^d),flag rev e x*volume rev d u (e/(3^d)+u*x) N := by
  unfold volume
  rw [splitQ,sum_comm]
  apply sum_congr rfl;intro x hx
  rw [sum_congr rfl (fun k _=>prefix_cell rev d u e k x (mem_range.mp hx)),←sum_mul,mul_comm]

private theorem empty_shape (rev:Bool) (d e : ℕ) : depthWeight rev d e 0 0=1 := by
  induction d generalizing e with
  | zero=>rfl
  | succ d ih=>simp [depthWeight,K,ih]

private theorem oneK (b : ℕ) : K 1 b=b+1 := by simp [K]

private theorem digit_count (rev:Bool) (d e s : ℕ) (hs:s≤d) :
   (∑ j∈range (3^s),flag rev e j)=depthWeight rev d e 0 s := by
  induction d generalizing e s with
  | zero=>
    have z:s=0:=by omega
    simp [z,depthWeight,flag_zero]
  | succ d ih=>
    cases s with
    | zero=>simp [flag_zero,empty_shape]
    | succ s=>
      let w:=e/3;let b:=e%3
      have split:3*w+b=e:=Nat.div_add_mod ..
      have bb:b<3:=Nat.mod_lt _ (by decide)
      have bc:cap rev b<3:=by
        cases rev with
        | false=>exact bb
        | true=>change 2-b<3;omega
      have f (k y : ℕ) (hy:y<3) : flag rev e (3*k+y)=
          flag rev w k*(if y≤cap rev b then 1 else 0) := by
        have q:=flag_block rev 1 w k b y bb hy
        simpa only [pow_one,split,flag_small rev b y bb hy] using q
      have row (k : ℕ) : flag rev e (3*k)+flag rev e (3*k+1)+flag rev e (3*k+2)=
          (cap rev b+1)*flag rev w k := by
        have z:=f k 0 (by decide);simp only [add_zero,zero_le,if_true,mul_one] at z
        rw [z,f _ _ (by decide),f _ _ (by decide)]
        generalize cap rev b=p at *
        interval_cases p <;> simp <;> omega
      rw [pow_succ',sum_three,sum_congr rfl (fun k _=>row k),←mul_sum,ih w s (by omega)]
      change _=K (0+(if 0<s+1 then 1 else 0)) (cap rev b)*depthWeight rev d w 0 (s+1-1)
      simp [oneK]

theorem initial_block (rev : Bool) (d u e s : ℕ) (hs:s≤d) :
    volume rev d u e (3^s)=depthWeight rev d e 0 s := by
  unfold volume
  have lt:3^s≤3^d:=Nat.pow_le_pow_right (by decide) hs
  have co (x : ℕ) (hx:x<3^s): cells rev d u e x=flag rev e x := by
    have v:=prefix_cell rev d u e 0 x (lt_of_lt_of_le hx lt)
    simp only [mul_zero,zero_add] at v
    simpa [cells,flag_zero] using v
  rw [sum_congr rfl (fun x hx=>co x (mem_range.mp hx)),digit_count rev d e s hs]

/-- All integer slopes 3^d*u and 3^d*u+1 with u a ternary unit:
exact finite sharp envelope, retaining the actual low intercept digits. -/
theorem actual_integer_upper (rev : Bool) (d u : ℕ) (hu:u%3≠0) (t s e : ℕ) (hs:s≤d) :
  volume rev d u e ((3^d)^t*3^s)≤depthWeight rev d e t s := by
  induction t generalizing e with
  | zero=>simp [initial_block rev d u e s hs]
  | succ t ih=>
    rw [pow_succ' (3^d),mul_assoc,volume_step]
    have h:=sum_le_sum (s:=range (3^d)) (fun x _=>Nat.mul_le_mul_left (flag rev e x) (ih (e/3^d+u*x)))
    exact h.trans (pullback rev u hu d e (e/3^d) t s)

/-- Discarding the low-intercept restrictions gives the translation-uniform
product: in the right-hand shape each root digit is allowed all three values. -/
theorem full_envelope (rev:Bool) (d e t s : ℕ) :
   depthWeight rev d e t s≤depthWeight true d 0 t s := by
  induction d generalizing e s with
  | zero=>rfl
  | succ d ih=>
    simp only [depthWeight,Nat.zero_mod,Nat.zero_div]
    have cp:cap rev (e%3)≤cap true 0:=by
      cases rev with
      | false=>change e%3≤2;omega
      | true=>change 2-e%3≤2;omega
    exact Nat.mul_le_mul (K_mono _ cp) (ih (e/3) (s-1))

#print axioms actual_integer_upper
#print axioms full_envelope
end Windmill.DigitChain