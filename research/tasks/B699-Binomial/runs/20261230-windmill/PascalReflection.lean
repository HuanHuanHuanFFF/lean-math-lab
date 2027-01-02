import PascalDensityIslandTransfer
import Mathlib.Data.Nat.Choose.Lucas

set_option autoImplicit false
namespace Windmill.PascalReflection

def B (p n j:ℕ) := padicValNat p (n.choose j)
def V (p C n j:ℕ) := B p n j + B p (2*C-n) (C-j)
def FlatThrough (p C H:ℕ) : Prop := ∀ n≤H,∀ j≤n,V p C n j=V p C n 0
private theorem valChoose (p n j:ℕ) [Fact (Nat.Prime p)] (hj:j≤n) :
 padicValNat p (n.choose j) + padicValNat p j.factorial + padicValNat p (n-j).factorial =
 padicValNat p n.factorial := by
 have z:=congrArg (padicValNat p) (Nat.choose_mul_factorial_mul_factorial hj)
 simpa only [padicValNat.mul (Nat.mul_ne_zero (Nat.choose_ne_zero hj) (Nat.factorial_ne_zero j)) (Nat.factorial_ne_zero _),
    padicValNat.mul (Nat.choose_ne_zero hj) (Nat.factorial_ne_zero j)] using z

theorem reflection_identity (p:ℕ) (fixed:p=3 ∨ p=5) {C n j:ℕ} (hn:n≤C) (hj:j≤n) :
 V p C n j + B p C n = V p C n 0 + B p C j + B p C (n-j) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨pr⟩
 have h1:=valChoose p n j hj
 have h2:=valChoose p (2*C-n) (C-j) (by omega)
 have h3:=valChoose p C n hn
 have h4:=valChoose p C j (by omega)
 have h5:=valChoose p C (n-j) (by omega)
 have h6:=valChoose p (2*C-n) C (by omega)
 have w1:(2*C-n)-(C-j)=C-(n-j):=by omega
 have w2:(2*C-n)-C=C-n:=by omega
 rw [w1] at h2
 rw [w2] at h6
 simp only [V,B,Nat.choose_zero_right,padicValNat_one_right,Nat.sub_zero,Nat.zero_add]
 omega

theorem flat_iff_additive (p:ℕ) (fixed:p=3 ∨ p=5) {C H:ℕ} (h:H≤C) :
 FlatThrough p C H ↔ ∀ n≤H,∀ j≤n,B p C n=B p C j+B p C (n-j) := by
 constructor <;> intro f n hn j hj
 · have u:=reflection_identity p fixed (h.trans' hn) hj
   rw [f n hn j hj] at u
   omega
 · have u:=reflection_identity p fixed (h.trans' hn) hj
   rw [f n hn j hj] at u
   omega

private theorem linear_prefix (g:ℕ→ℕ) (H:ℕ) (hg:g 0=0)
 (hadd:∀ n≤H,∀ j≤n,g n=g j+g (n-j)) : ∀ n≤H,g n=n*g 1 := by
 intro n
 induction n with
 | zero => simp [hg]
 | succ n ih =>
    intro h
    have z:=hadd (n+1) h 1 (by omega)
    rw [show n+1-1=n by omega,ih (by omega),Nat.succ_mul] at *
    omega

theorem flat_iff_zero_prefix (p:ℕ) (fixed:p=3 ∨ p=5) {C H:ℕ} (h₂:2≤H) (h:H≤C) :
 FlatThrough p C H ↔ ∀ n≤H,B p C n=0 := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime := ⟨pr⟩
 constructor
 · intro f
   have hlin:=linear_prefix (B p C) H (by simp [B]) ((flat_iff_additive p fixed h).mp f)
   suffices one:B p C 1=0 by simpa [one] using hlin
   by_contra hn
   have non:B p C 1≠0:=by exact hn
   have nz:0<C:=by omega
   have dvdC:p∣C:=by
    by_contra no
    exact non (by simp [B,padicValNat.eq_zero_of_not_dvd no])
   have nonpred:¬p∣C-1:=by
    intro dv
    have de := Nat.dvd_sub dvdC dv
    have one:C-(C-1)=1:=by omega
    rw [one] at de
    exact pr.not_dvd_one de
   have id:=Nat.add_one_mul_choose_eq (C-1) 1
   rw [show C-1+1=C by omega,Nat.choose_one_right] at id
   have vv:=congrArg (padicValNat p) id
   have cp:C-1≠0:=by omega
   have two:p≠2:=by rcases fixed with rfl|rfl <;> decide
   have nod2:¬p∣2:=by rcases fixed with rfl|rfl <;> decide
   have ch:C.choose 2≠0:=Nat.choose_ne_zero (by omega)
   simp only [Nat.reduceAdd,padicValNat.mul (by omega : C ≠ 0) cp,
     padicValNat.mul ch (by decide : (2:ℕ) ≠ 0),padicValNat.eq_zero_of_not_dvd nonpred,
     padicValNat.eq_zero_of_not_dvd nod2,Nat.add_zero] at vv
   have li:=hlin 2 h₂
   simp only [B,Nat.choose_one_right] at li non
   omega
 · intro z
   apply (flat_iff_additive p fixed h).mpr
   intro n hn j hj
   simp [z n hn,z j (by omega),z (n-j) (by omega)]


private theorem low_digit (p m j:ℕ) (pr:p.Prime) (hj:j<p) (jm:j≤m) :
 B p m j=0 ↔ j≤m%p := by
 let _ : Fact p.Prime := ⟨pr⟩
 have modc:=Choose.choose_modEq_choose_mod_mul_choose_div_nat (p:=p) (n:=m) (k:=j)
 simp only [Nat.mod_eq_of_lt hj,Nat.div_eq_of_lt hj,Nat.choose_zero_right,Nat.mul_one] at modc
 have div:=modc.dvd_iff (dvd_refl p)
 have hn:m.choose j≠0:=Nat.choose_ne_zero jm
 simp only [B,padicValNat.eq_zero_iff,pr.ne_one,hn,false_or]
 constructor
 · intro nod
   by_contra h
   exact nod (div.mpr (by rw [Nat.choose_eq_zero_of_lt (by omega : m%p<j)];exact dvd_zero _))
 · intro le dv
   have fac:=Nat.choose_mul_factorial_mul_factorial le
   have pdv:p∣(m%p).factorial:=fac ▸ (dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (div.mp dv) _) _)
   have factNo (d:ℕ) (lt:d<p) : ¬p∣d.factorial := by
    induction d with
    | zero => simpa using pr.not_dvd_one
    | succ t ih =>
      rw [Nat.factorial_succ,pr.dvd_mul]
      exact not_or.mpr ⟨Nat.not_dvd_of_pos_of_lt (Nat.zero_lt_succ _) lt,ih (by omega)⟩
   exact factNo _ (Nat.mod_lt m pr.pos) pdv

/-- The representation is canonical when the upper word ends in a nonmaximal digit.
The first exceptional column is outside the triangle if the entire center row is full. -/
theorem exact_horizon (p h m H:ℕ) (fixed:p=3 ∨ p=5) (digit:m%p+1<p)
 (h₂:2≤H) (hC:H≤p^h*m+(p^h-1)) :
 FlatThrough p (p^h*m+(p^h-1)) H ↔ H < p^h*(m%p+1) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have qpos:0<p^h:=pow_pos pr.pos _
 rw [flat_iff_zero_prefix p fixed h₂ hC]
 constructor
 · intro all
   by_contra nh
   have mm:m%p+1≤m:=by
    by_contra he
    have ml:=Nat.mul_le_mul_left (p^h) (show m+1≤m%p+1 by omega)
    rw [Nat.mul_add,Nat.mul_one] at ml
    omega
   have atW:=all (p^h*(m%p+1)) (by omega)
   have low:=Windmill.PascalIslandMath.low_maximal p fixed h m (m%p+1) 0 mm (by omega)
   rw [Nat.add_zero] at low
   change padicValNat p _=0 at atW
   have z:B p m (m%p+1)=0:=low.symm.trans atW
   have imposs:=(low_digit p m (m%p+1) pr digit mm).mp z
   omega
 · intro win j hj
   let y:=j/p^h
   let r:=j%p^h
   have ylt:y<m%p+1:=(Nat.div_lt_iff_lt_mul qpos).mpr (by simpa only [Nat.mul_comm (m%p+1)] using (lt_of_le_of_lt hj win))
   have yle:y≤m:=le_trans (by omega : y≤m%p) (Nat.mod_le _ _)
   have rr:r<p^h:=Nat.mod_lt _ qpos
   have ly:=Windmill.PascalIslandMath.low_maximal p fixed h m y r yle rr
   rw [show p^h*y+r=j by exact Nat.div_add_mod j (p^h)] at ly
   exact ly.trans ((low_digit p m y pr (by omega) yle).mpr (by omega))

#print axioms exact_horizon

#print axioms reflection_identity
#print axioms flat_iff_zero_prefix
end Windmill.PascalReflection