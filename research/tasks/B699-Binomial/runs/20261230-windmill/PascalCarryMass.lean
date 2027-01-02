import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
set_option autoImplicit false
namespace Windmill.CarryMass

abbrev s (p n : ℕ) : ℕ := (p.digits n).sum

private theorem leg (p n : ℕ) [Fact p.Prime] :
    (p-1)*padicValNat p n.factorial + s p n = n := by
  have z := sub_one_mul_padicValNat_factorial (p:=p) n
  exact z ▸ Nat.sub_add_cancel (Nat.digit_sum_le p n)

theorem sum_add_carries (p a b : ℕ) [Fact p.Prime] :
    s p a+s p b = s p (a+b)+(p-1)*padicValNat p ((a+b).choose b) := by
  have h := congrArg (padicValNat p) (Nat.add_choose_mul_factorial_mul_factorial a b)
  have hab : (a+b).choose b ≠ 0 := Nat.choose_ne_zero (by omega)
  rw [padicValNat.mul (mul_ne_zero hab (Nat.factorial_ne_zero _)) (Nat.factorial_ne_zero _),
      padicValNat.mul hab (Nat.factorial_ne_zero _)] at h
  have h' := congrArg ((p-1)*·) h
  simp only [Nat.mul_add] at h'
  have la := leg p a; have lb := leg p b; have lc := leg p (a+b)
  omega

private theorem subadd (p a b : ℕ) [Fact p.Prime] :
    s p (a+b) ≤ s p a+s p b := by
  have := sum_add_carries p a b
  omega

private theorem digitstep (p q d : ℕ) (hp : 1<p) (hd : d<p) :
    s p (d+p*q)=d+s p q := by
  by_cases hn : d=0 ∧ q=0
  · rcases hn with ⟨rfl,rfl⟩; simp [s]
  · have ho : d≠0 ∨ q≠0 := by omega
    simp [s,Nat.digits_add p hp d q hd ho]

theorem maximal_suffix (p m q : ℕ) (hp : 1<p) :
    s p (p^m*q+(p^m-1)) = s p q + m*(p-1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    have hn : 0 < p^m := pow_pos (by omega) _
    have hpp : 0 < p := by omega
    have h1 : (p-1)+p*(p^m*q+(p^m-1))=p^(m+1)*q+(p^(m+1)-1) := by
      rw [pow_succ]
      have ha := Nat.sub_add_cancel (show 1≤p by omega)
      have hb := Nat.sub_add_cancel (show 1≤p^m by omega)
      have hc := Nat.sub_add_cancel (show 1≤p^m*p from Nat.mul_pos hn hpp)
      have hb' := congrArg (p*·) hb
      simp only [Nat.mul_add,Nat.mul_one] at hb'
      rw [Nat.mul_add]
      nlinarith
    rw [←h1, digitstep p _ _ hp (by omega), ih, Nat.succ_mul]
    omega

/-- Prefix-mass lower bound with arbitrary length m. The input identities
are precisely x=p*y+q and z+T=p^m*q+(p^m-1) in the ray embedding. -/
theorem prefix_barrier (p m x y z q T : ℕ) [hp : Fact p.Prime]
    (hxy : x=z+y) (hq : x=p*y+q) (hT : z+T=p^m*q+(p^m-1)) :
    m*(p-1) ≤ s p T+(p-1)*padicValNat p (x.choose y) := by
  have hp' : 1<p := hp.out.one_lt
  have h1:= subadd p z T
  rw [hT,maximal_suffix p m q hp'] at h1
  have h2:=subadd p (p*y) q
  rw [←hq] at h2
  have sh : s p (p*y) = s p y := by simpa using (digitstep p y 0 hp' (by omega))
  rw [sh] at h2
  have h3:=sum_add_carries p z y
  rw [←hxy] at h3
  omega


/-- Exact nonnegative defect: two further fixed-base carry counts account
for all the slack in the mass lower bound. -/
theorem barrier_defect (p m x y z q T : ℕ) [hp : Fact p.Prime]
    (hxy : x=z+y) (hq : x=p*y+q) (hT : z+T=p^m*q+(p^m-1)) :
    s p T+(p-1)*padicValNat p (x.choose y) =
      m*(p-1)+(p-1)*(padicValNat p (x.choose q) + padicValNat p ((z+T).choose T)) := by
  have h1:=sum_add_carries p z T
  have sh1 : s p (z+T)=s p q+m*(p-1) := by rw [hT,maximal_suffix p m q hp.out.one_lt]
  rw [sh1] at h1
  have h2:=sum_add_carries p (p*y) q
  rw [←hq] at h2
  have sh : s p (p*y) = s p y := by simpa using (digitstep p y 0 hp.out.one_lt (by have := hp.out.one_lt; omega))
  rw [sh] at h2
  have h3:=sum_add_carries p z y
  rw [←hxy] at h3
  rw [Nat.mul_add]
  omega

/-- The repunit prefix attains the threshold exactly, with no density
or asymptotic qualification. -/
theorem sharp_prefix (p h y : ℕ) [hp : Fact p.Prime]
    (hy : (p-1)*y=p^h-1) : padicValNat p ((p*y).choose y)=h := by
  have h0 : 0<p-1 := by have := hp.out.one_lt; omega
  have sh : s p (p*y) = s p y := by simpa using (digitstep p y 0 hp.out.one_lt (by omega))
  have sm : s p (p^h-1)=h*(p-1) := by simpa [s] using (maximal_suffix p h 0 hp.out.one_lt)
  have he : (p^h-1)+y=p*y := by
    have e := Nat.sub_add_cancel (show 1≤p by omega)
    have w:=congrArg (·*y) e
    simpa [Nat.add_mul,hy] using w
  have h3:=sum_add_carries p (p^h-1) y
  rw [he,sh,sm] at h3
  apply Nat.eq_of_mul_eq_mul_left h0
  rw [Nat.mul_comm _ h]
  omega

#print axioms barrier_defect
#print axioms sharp_prefix

#print axioms sum_add_carries
#print axioms maximal_suffix
#print axioms prefix_barrier
end Windmill.CarryMass
