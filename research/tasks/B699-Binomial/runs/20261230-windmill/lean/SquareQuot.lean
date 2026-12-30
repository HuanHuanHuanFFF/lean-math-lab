import SquareRows

namespace Windmill699

/-- Two positive rows with their zero-label cost removed. -/
theorem square_joint {n j a b m : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (ha : a∣n) (s2 : FourSafe (n-2)) (s3 : FourSafe (n-3)) :
    (n-2)*(n-3)∣(n-2).gcd 6*(n-3).gcd 6*((b-a)*(2*b-3*a)*(j-1)) := by
  have row (t : ℕ) (ht : 0<t) (ht3 : t≤3) (h : FourSafe (n-t)) :
      n-t∣6*((b-a)*(j-1)*(2*b-3*a)) := by
    have hd:=sq_remove_a ha ht ht3 (by omega) h (quart_common bad hj (by omega) ht ht3 hn hm h)
    have sel : quartCost a b j t∣2*b-3*a := by
      unfold quartCost; split
      · exact one_dvd _
      · exact Nat.gcd_dvd_left _ _
    exact hd.trans (Nat.mul_dvd_mul_left 6 (Nat.mul_dvd_mul_left _ sel))
  have d:=two4_dvd (by decide : 0<2) (by decide : 2<3) (by decide) (by omega) s2 s3
    (row 2 (by decide) (by decide) s2) (row 3 (by decide) (by decide) s3)
  simpa only [Nat.mul_right_comm (b-a) (j-1) (2*b-3*a)] using d

theorem square_three_at_nine {n j a b m : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (rr : n%36=9) :
    3∣b ∧ ¬3∣a := by
  have mp : 0<m := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ba : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp; rw [Nat.mul_assoc,←hm,←hn]; omega
  have hd:=row_zero_general (C:=smooth 3 n) (by decide : 0<4) bad hj (by omega)
    (fun p e hp hi h ↦ smooth_power (by omega) hp (by omega) h)
  have rel : b*j=a*n := by rw [hn,hm]; ring
  have db:=denominator_dvd (by omega : 0<n) cop rel hd
  have ed : edgeCost 4=1 := by decide
  simp only [ed,one_mul] at db
  obtain ⟨p,hp,hpb⟩:=Nat.exists_prime_and_dvd (by omega : b≠1)
  have hs:=hpb.trans db
  have pset : smallPrimes 3={2,3} := by decide
  simp [smooth,pset] at hs
  have p23 : p=2 ∨ p=3 := by
    rcases hp.dvd_mul.mp hs with h|h
    · obtain h|h:= (Nat.dvd_prime (by decide : Nat.Prime 2)).mp (hp.dvd_of_dvd_pow h)
      · exact False.elim (hp.ne_one h)
      · exact Or.inl h
    · obtain h|h:= (Nat.dvd_prime (by decide : Nat.Prime 3)).mp (hp.dvd_of_dvd_pow h)
      · exact False.elim (hp.ne_one h)
      · exact Or.inr h
  rcases p23 with rfl|rfl
  · have d : 2∣n := hpb.trans ⟨m,hn⟩
    omega
  · refine ⟨hpb,?_⟩
    intro h; have d:=Nat.dvd_gcd h hpb; rw [cop] at d; omega

/-- Expanded unsigned equations, suitable for checking on residue classes. -/
def sqL (a b c G k : ℕ) := k*((c*a*b)^2+6) + G*(5*a*b*(c*a^2)+2*b^2+3*a^2)
def sqR (a b c G k : ℕ) := 5*k*(c*a*b) + G*((2*b^2+3*a^2)*(c*a^2)+5*a*b)
def sqL2 (a b c : ℕ) := c*b^2+3*c*a^2+3
def sqR2 (a b c : ℕ) := 5*c*a*b

theorem square_quotient {n j a b c G k : ℕ} (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b)
    (hn : n=c*a*b) (hm : j=c*a^2) (gc : 0<G)
    (hk : k*((n-2)*(n-3))=G*((b-a)*(2*b-3*a)*(j-1))) :
    c*k<2*G ∧ sqL a b c G k=sqR a b c G k ∧ (c*k=G → sqL2 a b c=sqR2 a b c) := by
  have ab : a≤b := by omega
  have abb : 3*a≤2*b := by omega
  have nj : 1≤j := by omega
  have n2 : 2≤n := by omega
  have n3 : 3≤n := by omega
  have f : (b-a)*(2*b-3*a)+3*a*b≤2*b^2 := by
    zify [ab,abb]
    nlinarith only [mul_nonneg (Int.natCast_nonneg a) (show (0:ℤ)≤2*b-3*a by omega)]
  let W:=(b-a)*(2*b-3*a)*(j-1)
  let S:=(n-2)*(n-3)
  have wp : c*W+3*n*j≤2*n^2 := by
    calc _ ≤ c*((b-a)*(2*b-3*a)+3*a*b)*j := by
           dsimp [W]; rw [hn]
           have h:=Nat.mul_le_mul_right (c*((b-a)*(2*b-3*a))) (Nat.sub_le j 1)
           nlinarith only [h]
         _ ≤ c*(2*b^2)*j := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ f)
         _ = _ := by rw [hn,hm]; ring
  have strict : c*W<2*S := by
    have sq : 2*n^2 < 2*S+3*n*j := by
      dsimp [S]; zify [n2,n3]
      nlinarith only [mul_nonneg (Int.natCast_nonneg n) (show (0:ℤ)≤3*j-10 by omega)]
    omega
  have ck : c*k<2*G := by
    apply Nat.lt_of_mul_lt_mul_right (a:=S)
    calc _ = G*(c*W) := by rw [Nat.mul_assoc]; change c*(k*((n-2)*(n-3)))=_; rw [hk]; dsimp [W]; ring
         _ < G*(2*S) := Nat.mul_lt_mul_of_pos_left strict gc
         _ = _ := by ring
  have Hz := hk
  zify [ab,abb,nj,n2,n3] at Hz
  have EqL : sqL a b c G k=sqR a b c G k := by
    dsimp [sqL,sqR]; zify
    rw [hn,hm] at Hz
    push_cast at Hz
    nlinarith only [Hz]
  refine ⟨ck,EqL,?_⟩
  intro eq
  have kp : 0<k := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  rw [←eq] at Hz
  push_cast at Hz
  have eqS : ((n:ℤ)-2)*(n-3)=c*((b:ℤ)-a)*(2*b-3*a)*(j-1) := by
    apply mul_left_cancel₀ (show (k:ℤ)≠0 by exact_mod_cast kp.ne')
    nlinarith only [Hz]
  have id : ((j:ℤ)-2)*( (c:ℤ)*b^2 +3*c*a^2+3-5*c*a*b)=0 := by
    rw [hn,hm] at eqS; rw [hm]
    push_cast at eqS ⊢
    nlinarith only [eqS]
  have br:= (mul_eq_zero.mp id).resolve_left (by omega)
  unfold sqL2 sqR2; zify; omega

end Windmill699
