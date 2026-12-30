import SupportedQuartic

namespace Windmill699

/-- In a hypothetical bad pair, the normalized row denominator has no
prime divisor above three. This is a symbolic divisibility implication. -/
theorem quartic_b_prime_small {n j a b m p : ℕ} (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (hp : p.Prime) (hpb : p∣b) :
    p=2 ∨ p=3 := by
  have hd:=row_zero_general (C:=smooth 3 n) (by decide : 0<4) bad hj (by omega)
    (fun p e hp hi h ↦ smooth_power (by omega) hp (by omega) h)
  have rel : b*j=a*n := by rw [hn,hm]; ring
  have db:=denominator_dvd (by omega : 0<n) cop rel hd
  have ed : edgeCost 4=1 := by decide
  simp only [ed,one_mul] at db
  have hs:=hpb.trans db
  have pset : smallPrimes 3={2,3} := by decide
  simp [smooth,pset] at hs
  rcases hp.dvd_mul.mp hs with h|h
  · obtain h|h:= (Nat.dvd_prime (by decide : Nat.Prime 2)).mp (hp.dvd_of_dvd_pow h)
    · exact False.elim (hp.ne_one h)
    · exact Or.inl h
  · obtain h|h:= (Nat.dvd_prime (by decide : Nat.Prime 3)).mp (hp.dvd_of_dvd_pow h)
    · exact False.elim (hp.ne_one h)
    · exact Or.inr h

/-- Both branches are homogeneous in the original common gcd m. -/
theorem supported_integer_gap {n j a b m G k : ℕ}
    (hj : 4<j) (hh : j≤n/2) (h2 : 2*a≤b) (ap : 0<a)
    (hn : n=b*m) (hm : j=a*m) (gc : 0<G)
    (hk : k*((n-2)*(n-3))=G*((b-a)*(2*b-3*a)*(j-1))) :
    m*k<2*a*G := by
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
  have wp : m*W+3*a*n*j≤2*a*n^2 := by
    calc _ ≤ m*((b-a)*(2*b-3*a)+3*a*b)*j := by
           dsimp [W]; rw [hn]
           have h:=Nat.mul_le_mul_right (m*((b-a)*(2*b-3*a))) (Nat.sub_le j 1)
           nlinarith only [h]
         _ ≤ m*(2*b^2)*j := Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ f)
         _ = _ := by rw [hn,hm]; ring
  have strict : m*W<2*a*S := by
    have sq : 2*n^2 < 2*S+3*n*j := by
      dsimp [S]; zify [n2,n3]
      nlinarith only [mul_nonneg (Int.natCast_nonneg n) (show (0:ℤ)≤3*j-10 by omega)]
    have z:=Nat.mul_lt_mul_of_pos_left sq ap
    nlinarith only [wp,z]
  apply Nat.lt_of_mul_lt_mul_right (a:=S)
  calc _ = G*(m*W) := by rw [Nat.mul_assoc]; change m*(k*((n-2)*(n-3)))=_; rw [hk]; dsimp [W]; ring
       _ < G*(2*a*S) := Nat.mul_lt_mul_of_pos_left strict gc
       _ = _ := by ring

theorem supported_mod_quotient {n r G k W : ℕ}
    (hn : 3≤n) (rr : n%36=r) (hr : r=9 ∧ G=6 ∨ r=28 ∧ G=2)
    (hk : k*((n-2)*(n-3))=G*W) :
    G*k ≡ G*W [MOD 36] := by
  have s (u : ℕ) (hu : u≤3) : n-u ≡ r-u [MOD 36] := by
    have r3:3≤r := by rcases hr with ⟨h,_⟩|⟨h,_⟩ <;> omega
    apply Nat.ModEq.sub_right (by omega : u≤n) (by omega : u≤r)
    have h : n ≡ n%36 [MOD 36] := (Nat.mod_modEq n 36).symm
    rwa [rr] at h
  have t := (s 2 (by decide)).mul (s 3 (by decide))
  have v : (r-2)*(r-3) ≡ G [MOD 36] := by rcases hr with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;> decide
  have eq := ((t.trans v).mul_left k).symm
  change k*G ≡ k*((n-2)*(n-3)) [MOD 36] at eq
  rw [hk,Nat.mul_comm k] at eq
  exact eq

/-- Necessary shape of a counterexample in the shared-support subfamily.
All bounds concern its already specified coordinates, not the production of
a prime divisor of an input. -/
theorem quartic_supported_shape {n j a b m : ℕ}
    (bad : ¬Good n 4 j) (hj : 4<j) (hh : j≤n/2)
    (hn : n=b*m) (hm : j=a*m) (cop : a.Coprime b) (d : PrimeSupported j n) :
    (n%36=9 ∧ (∀ p, p.Prime → p∣b → p=3) ∧ m<2*a) ∨
    (n%36=28 ∧ (∀ p, p.Prime → p∣b → p=2) ∧ m<4*a ∧ (¬2∣m → m<2*a)) := by
  have mp : 0<m := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have ap : 0<a := by by_contra! h; obtain rfl:=Nat.eq_zero_of_le_zero h; simp_all
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp
    rw [Nat.mul_assoc,←hm,←hn]; omega
  have bp : b≠1 := by omega
  have ha : PrimeSupported a n := fun p hp h => d p hp (h.trans ⟨m,hm⟩)
  obtain ⟨rr,s2,s3,hG⟩:=supported_residual_rows bad hj hh hn hm cop d
  let G:=if n%36=9 then 6 else 2
  let W:=(b-a)*(2*b-3*a)*(j-1)
  have Gp : 0<G := by dsimp [G]; split <;> decide
  have Wp : 0<W := Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega)
  have div:=supported_joint bad hj hh hn hm ha s2 s3
  rw [hG] at div
  change (n-2)*(n-3)∣G*W at div
  obtain ⟨k,hk'⟩:=div
  have hk : k*((n-2)*(n-3))=G*W := by rw [Nat.mul_comm k]; exact hk'.symm
  have kp : 0<k := by
    by_contra! h
    have z := Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hk
    have p := Nat.mul_pos Gp Wp
    omega
  have gap := supported_integer_gap hj hh h2 ap hn hm Gp hk
  have pb (p : ℕ) (hp : p.Prime) (hpb : p∣b) := quartic_b_prime_small bad hj hh hn hm cop hp hpb
  rcases rr with r|r
  · have G6 : G=6 := by simp [G,r]
    have bnodd : ¬2∣b := fun q=> (by omega : ¬2∣n) (q.trans ⟨m,hn⟩)
    have forb (p : ℕ) (hp : p.Prime) (hpb : p∣b) : p=3 := by
      rcases pb p hp hpb with rfl|rfl
      · exact False.elim (bnodd hpb)
      · rfl
    obtain ⟨p,hp,hpb⟩:=Nat.exists_prime_and_dvd bp
    have db3 : 3∣b := by rwa [forb p hp hpb] at hpb
    have anodd : ¬2∣a := fun q=> (by omega : ¬2∣n) (ha 2 (by decide) q)
    have twoW : 2∣W := by
      have q : 2∣b-a := by omega
      dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left q _) _
    have threeW : 3∣W := by
      have q : 3∣2*b-3*a := by omega
      dsimp [W]; exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right q _) _
    have cut:=supported_mod_quotient (by omega) r (Or.inl ⟨rfl,G6⟩) hk
    rw [G6] at cut gap
    change (6*k)%36=(6*W)%36 at cut
    have sixW : 6∣W := by omega
    have sixK : 6∣k := by omega
    have kl : 6≤k := Nat.le_of_dvd kp sixK
    have z := Nat.mul_le_mul_left m kl
    exact Or.inl ⟨r,forb,by omega⟩
  · have G2 : G=2 := by simp [G,r]
    have forb (p : ℕ) (hp : p.Prime) (hpb : p∣b) : p=2 := by
      rcases pb p hp hpb with rfl|rfl
      · rfl
      · exact False.elim ((by omega : ¬3∣n) (hpb.trans ⟨m,hn⟩))
    obtain ⟨p,hp,hpb⟩:=Nat.exists_prime_and_dvd bp
    have db2 : 2∣b := by rwa [forb p hp hpb] at hpb
    have anodd : ¬2∣a := by
      intro h; have w:=Nat.dvd_gcd h db2; rw [cop] at w; omega
    rw [G2] at gap
    have m1 : m≤m*k := by simpa using Nat.mul_le_mul_left m kp
    refine Or.inr ⟨r,forb,by omega,?_⟩
    intro mnodd
    have jnodd : ¬2∣j := by
      rw [hm]; intro q
      exact ((Nat.prime_two.dvd_mul.mp q).elim anodd mnodd)
    have twoW : 2∣W := by
      have q : 2∣j-1 := by omega
      dsimp [W]; exact dvd_mul_of_dvd_right q _
    have cut:=supported_mod_quotient (by omega) r (Or.inr ⟨rfl,G2⟩) hk
    rw [G2] at cut
    change (2*k)%36=(2*W)%36 at cut
    have twoK : 2∣k := by omega
    have kl : 2≤k := Nat.le_of_dvd kp twoK
    have z := Nat.mul_le_mul_left m kl
    omega

#print axioms quartic_supported_shape

end Windmill699
