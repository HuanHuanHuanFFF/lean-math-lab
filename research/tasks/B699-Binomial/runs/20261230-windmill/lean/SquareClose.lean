import SquareQuot

namespace Windmill699

/-- The remaining finite calculation concerns residues and bounded integer
quotients, not a search for the prime in the original existence statement. -/
def sqImpossible (a b c G k : ℕ) :=
  decide (¬(0<k ∧ c*k<2*G ∧ sqL a b c G k%36=sqR a b c G k%36 ∧
    (c*k=G → sqL2 a b c%36=sqR2 a b c%36)))
def sqK (a b c : ℕ) :=
  let r:=(c*a*b)%36
  if 0<c ∧ r=9 ∧ b%3=0 ∧ a%3≠0 then checkRange 12 4 (sqImpossible a b c 6)
  else if 0<c ∧ r=28 then checkRange 12 4 (sqImpossible a b c 2)
  else true
def sqCheck (a : ℕ) := checkRange 36 6 (fun b => checkRange 12 4 (sqK a b))

theorem square_mod_contradiction {a b c G k : ℕ}
    (cp : 0<c) (kp : 0<k) (hck : c*k<2*G)
    (hg : ((c*a*b)%36=9 ∧ G=6 ∧ 3∣b ∧ ¬3∣a) ∨ ((c*a*b)%36=28 ∧ G=2))
    (hL : sqL a b c G k=sqR a b c G k) (h2 : c*k=G → sqL2 a b c=sqR2 a b c) : False := by
  have gl : G≤6 := by rcases hg with h|h <;> omega
  have ck1 : c≤c*k := by simpa using Nat.mul_le_mul_left c kp
  have cb : c<12 := by omega
  have ck2 : k≤c*k := by simpa using Nat.mul_le_mul_right k cp
  have kb : k<12 := by omega
  have tab : checkRange 36 6 sqCheck=true := by decide +kernel
  have cell:=checkRange_sound (checkRange_sound (checkRange_sound tab (Nat.mod_lt a (by decide : 0<36))) (Nat.mod_lt b (by decide : 0<36))) cb
  let A:=a%36
  let B:=b%36
  have ha : A ≡ a [MOD 36] := Nat.mod_modEq _ _
  have hb : B ≡ b [MOD 36] := Nat.mod_modEq _ _
  have abm : c*A*B ≡ c*a*b [MOD 36] := (ha.mul_left c).mul hb
  have ha3 : A%3=a%3 := ha.of_dvd (by decide : 3∣36)
  have hb3 : B%3=b%3 := hb.of_dvd (by decide : 3∣36)
  have M1 : sqL A B c G k ≡ sqL a b c G k [MOD 36] := by
    unfold sqL
    repeat first | exact ha | exact hb | exact Nat.ModEq.refl _ | apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have M2 : sqR A B c G k ≡ sqR a b c G k [MOD 36] := by
    unfold sqR
    repeat first | exact ha | exact hb | exact Nat.ModEq.refl _ | apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have M3 : sqL2 A B c ≡ sqL2 a b c [MOD 36] := by
    unfold sqL2
    repeat first | exact ha | exact hb | exact Nat.ModEq.refl _ | apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have M4 : sqR2 A B c ≡ sqR2 a b c [MOD 36] := by
    unfold sqR2
    repeat first | exact ha | exact hb | exact Nat.ModEq.refl _ | apply Nat.ModEq.add | apply Nat.ModEq.mul | apply Nat.ModEq.pow
  have eqL := (M1.trans (congrArg (·%36) hL)).trans M2.symm
  have eq2 : c*k=G → sqL2 A B c%36=sqR2 A B c%36 :=
    fun e => (M3.trans (congrArg (·%36) (h2 e))).trans M4.symm
  change sqK A B c=true at cell
  have check : sqImpossible A B c G k=true := by
    rcases hg with ⟨r,hg,db,da⟩|⟨r,hg⟩
    · have rr : c*A*B%36=_ := Eq.trans abm r
      have db' : B%3=0 := by rw [hb3]; exact Nat.mod_eq_zero_of_dvd db
      have da' : A%3≠0 := by rw [ha3]; exact fun h=>da (Nat.dvd_of_mod_eq_zero h)
      rw [sqK,if_pos ⟨cp,rr,db',da'⟩] at cell
      rw [hg]; exact checkRange_sound cell kb
    · have rr : c*A*B%36=_ := Eq.trans abm r
      rw [sqK,if_neg (by omega),if_pos ⟨cp,rr⟩] at cell
      rw [hg]; exact checkRange_sound cell kb
  exact of_decide_eq_true check ⟨kp,hck,eqL,eq2⟩

/-- Existence statement on the special infinite family j | n², i=4.
The proof assumes the negation and derives a residue contradiction. -/
theorem quartic_of_column_dvd_square {n j : ℕ} (hj : 4<j) (hh : j≤n/2)
    (d : j∣n^2) : Good n 4 j := by
  by_contra bad
  let m := n.gcd j
  let a := j/m
  let b := n/m
  have mp : 0<m := Nat.gcd_pos_of_pos_left _ (by omega)
  have hn : n=b*m := (Nat.div_mul_cancel (Nat.gcd_dvd_left n j)).symm
  have hm : j=a*m := (Nat.div_mul_cancel (Nat.gcd_dvd_right n j)).symm
  have cop : a.Coprime b := (Nat.coprime_div_gcd_div_gcd mp).symm
  have ap : 0<a := by
    by_contra! h
    have z : a=0 := Nat.eq_zero_of_le_zero h
    rw [z,zero_mul] at hm
    omega
  have h2 : 2*a≤b := by
    apply Nat.le_of_mul_le_mul_right (c:=m) _ mp; rw [Nat.mul_assoc,←hm,←hn]; omega
  have dd : a*m∣(b^2*m)*m := by rw [←hm,←show n^2=(b^2*m)*m by rw [hn]; ring]; exact d
  have am : a∣m := (cop.pow_right 2).dvd_of_dvd_mul_left (Nat.dvd_of_mul_dvd_mul_right mp dd)
  obtain ⟨c,mc⟩:=am
  have cp : 0<c := by
    by_contra! h
    have z : c=0 := Nat.eq_zero_of_le_zero h
    rw [z,mul_zero] at mc
    omega
  have ha : a∣n := ⟨b*c,by rw [hn,mc]; ring⟩
  have amle : a≤m := Nat.le_of_dvd mp ⟨c,mc⟩
  obtain ⟨rr,s2,s3,hG⟩:=sq_residual_rows bad hj hh hn hm d ha amle
  let G := if n%36=9 then 6 else 2
  have Gp : 0<G := by dsimp [G]; split <;> decide
  have dd' := square_joint bad hj hh hn hm ha s2 s3
  rw [hG] at dd'
  change (n-2)*(n-3)∣G*((b-a)*(2*b-3*a)*(j-1)) at dd'
  obtain ⟨k,hk⟩:=dd'
  have Wp : 0<G*((b-a)*(2*b-3*a)*(j-1)) :=
    Nat.mul_pos Gp (Nat.mul_pos (Nat.mul_pos (by omega) (by omega)) (by omega))
  have kp : 0<k := by
    by_contra! h
    have z : k=0 := Nat.eq_zero_of_le_zero h
    rw [z,mul_zero] at hk
    omega
  have Hn : n=c*a*b := by rw [hn,mc]; ring
  have Hj : j=c*a^2 := by rw [hm,mc]; ring
  obtain ⟨ck,eqL,eq2⟩:=square_quotient hj hh h2 Hn Hj Gp (by rw [Nat.mul_comm k]; exact hk.symm)
  apply square_mod_contradiction cp kp ck _ eqL eq2
  rw [←Hn]
  rcases rr with r|r
  · left; refine ⟨r,by simp [G,r], ?_⟩
    exact square_three_at_nine bad hj hh hn hm cop r
  · exact Or.inr ⟨r,by simp [G,r]⟩

#print axioms quartic_of_column_dvd_square

end Windmill699
