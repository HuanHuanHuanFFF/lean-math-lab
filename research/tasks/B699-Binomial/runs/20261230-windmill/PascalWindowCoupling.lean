import PascalRowLaw
set_option autoImplicit false
set_option maxHeartbeats 4000000
set_option maxRecDepth 8192
set_option exponentiation.threshold 2000
namespace Windmill.PascalWindowCoupling
open Windmill.PascalRowLaw
private instance : Fact (Nat.Prime 5) := ⟨by decide⟩
def good (p n k : ℕ) : Bool := (n % (p^k) == 0) && !(n % (p^(k+1)) == 0)
private theorem good_sound {p n k : ℕ} [Fact p.Prime] (h:good p n k=true) :
    padicValNat p n=k := by
  simp only [good,Bool.and_eq_true,beq_iff_eq,Bool.not_eq_true',beq_eq_false_iff_ne] at h
  obtain ⟨h₁,h₂⟩:=h
  have nz : n≠0 := fun z => h₂ (by simp [z])
  have lo : k≤padicValNat p n := (padicValNat_dvd_iff_le nz).1 (Nat.dvd_of_mod_eq_zero h₁)
  have hi : ¬k+1≤padicValNat p n := fun h => h₂ (Nat.mod_eq_zero_of_dvd ((padicValNat_dvd_iff_le nz).2 h))
  omega
def ok (p n s : ℕ) : List (ℕ×ℕ) → Bool
  | [] => true
  | (a,b)::l => decide (s<n) && good p (n-s) a && good p (s+1) b && ok p n (s+1) l
def traj (w : ℤ) : List (ℕ×ℕ) → List ℤ
  | [] => [w]
  | (a,b)::l => w::traj (w+(a:ℤ)-(b:ℤ)) l
def actual (p n s : ℕ) (ref : ℤ) : ℕ → List ℤ
  | 0 => [((padicValNat p (n.choose s):ℕ):ℤ)-ref]
  | k+1 => (((padicValNat p (n.choose s):ℕ):ℤ)-ref)::actual p n (s+1) ref k
theorem certify {p n s : ℕ} [Fact p.Prime] (ref : ℤ) (l : List (ℕ×ℕ)) (h:ok p n s l=true) :
    actual p n s ref l.length = traj ((padicValNat p (n.choose s):ℤ)-ref) l := by
  induction l generalizing s with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨a,b⟩:=z
    simp only [ok,Bool.and_eq_true,decide_eq_true_eq] at h
    obtain ⟨⟨⟨h₀,h₁⟩,h₂⟩,h₃⟩:=h
    have step:=neighbor (p:=p) h₀
    rw [good_sound h₁,good_sound h₂] at step
    simp only [List.length_cons,actual,traj]
    rw [ih h₃]
    congr 2
    omega
def centered (p n s steps : ℕ) : List ℤ := actual p n s (padicValNat p (n.choose s)) steps
def covN (xs ys : List ℤ) : ℤ := xs.length*(xs.zipWith (·*·) ys).sum-xs.sum*ys.sum
def row : ℕ := 2^961
def posS : ℕ := 6496876007599999386902254925250125540584151238396671684578604304808632460510950734977076710588006839483536610820939112122306113243468729364385324864208435613020851799970982019913859770326702432235199728986145585915790398616929916630497575743645977041990040392907145569298208705099795018807
private def posC3 : List (ℕ×ℕ) := [(0,0),(0,0),(2,1),(0,0),(0,0),(1,1),(0,0),(0,0),(1,2),(0,0),(0,0),(2,1),(0,0),(0,0),(1,1),(0,0),(0,0),(1,2),(0,0),(0,0),(38,1),(0,0),(0,0),(1,1)]
theorem pos3 : centered 3 row posS 24 = [0,0,0,1,1,1,1,1,1,0,0,0,1,1,1,1,1,1,0,0,0,37,37,37,37] := by
  have h := certify (p:=3) (n:=row) (s:=posS) (padicValNat 3 (row.choose posS)) posC3 (by decide)
  rw [sub_self] at h
  exact h
private def posC5 : List (ℕ×ℕ) := [(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,2),(0,0),(0,0),(32,0),(0,0),(0,1),(0,0)]
theorem pos5 : centered 5 row posS 24 = [0,1,1,0,0,0,1,1,0,0,0,1,1,0,0,0,1,1,-1,-1,-1,31,31,30,30] := by
  have h := certify (p:=5) (n:=row) (s:=posS) (padicValNat 5 (row.choose posS)) posC5 (by decide)
  rw [sub_self] at h
  exact h
theorem pos_moments :
    let x:=centered 3 row posS 24; let y:=centered 5 row posS 24
    (covN x x,covN y y,covN x y)=(111600,77196,92655) := by
  dsimp only;rw [pos3,pos5];decide
#print axioms pos_moments
def negS : ℕ := 6496876007599999386902254925250125540584151238396671684578604304808632460510950734977076710588006839483536610820939112122306113243468729364385324864208435613020851799970982019913859770326702432235199728986145585915790398616929916630497575743645976713556210861922721983864903450012207031229
private def negC3 : List (ℕ×ℕ) := [(0,0),(0,0),(2,1),(0,0),(0,0),(1,1),(0,0),(0,0),(1,2),(0,0),(0,0),(2,1),(0,0),(0,0),(1,1),(0,0),(0,0),(1,2),(0,0),(0,0),(38,1),(0,0),(0,0),(1,1)]
theorem neg3 : centered 3 row negS 24 = [0,0,0,1,1,1,1,1,1,0,0,0,1,1,1,1,1,1,0,0,0,37,37,37,37] := by
  have h := certify (p:=3) (n:=row) (s:=negS) (padicValNat 3 (row.choose negS)) negC3 (by decide)
  rw [sub_self] at h
  exact h
private def negC5 : List (ℕ×ℕ) := [(0,1),(0,0),(0,0),(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,1),(0,0),(0,0),(1,0),(0,0),(0,32),(0,0),(0,0),(2,0)]
theorem neg5 : centered 5 row negS 24 = [0,-1,-1,-1,0,0,-1,-1,-1,0,0,-1,-1,-1,0,0,-1,-1,-1,0,0,-32,-32,-32,-30] := by
  have h := certify (p:=5) (n:=row) (s:=negS) (padicValNat 5 (row.choose negS)) negC5 (by decide)
  rw [sub_self] at h
  exact h
theorem neg_moments :
    let x:=centered 3 row negS 24; let y:=centered 5 row negS 24
    (covN x x,covN y y,covN x y)=(111600,80556,-94670) := by
  dsimp only;rw [neg3,neg5];decide
#print axioms neg_moments
#print axioms certify
end Windmill.PascalWindowCoupling
