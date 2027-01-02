import PascalRankGap
set_option autoImplicit false

namespace Windmill.PascalMergedHoles

/-- Packet starts in increasing rank order. Lower digits are numbered first.
Weights are physical spacings in the original integer column index. -/
def physical : List (ℕ × ℕ) → ℕ → ℕ
  | [], _ => 0
  | (d,u)::B, k => physical B (k/(d+1)) + (k%(d+1))*u

theorem physical_at (B : List (ℕ × ℕ)) (d u k t : ℕ) (ht : t<d+1) :
    physical ((d,u)::B) ((d+1)*k+t) = physical B k+t*u := by
  simp [physical,Nat.mul_add_div (by omega : 0<d+1),Nat.mod_eq_of_lt ht,Nat.div_eq_of_lt ht]

/-- Unless the lowest nonconstant digit rolls over, the next packet start
advances by *exactly* the corresponding place value. -/
theorem ordinary_step (B : List (ℕ × ℕ)) (d u k : ℕ) (h : k%(d+1)<d) :
    physical ((d,u)::B) (k+1)=physical ((d,u)::B) k + u := by
  have hr := Nat.div_add_mod k (d+1)
  have h₁ := physical_at B d u (k/(d+1)) (k%(d+1)) (Nat.mod_lt _ (Nat.succ_pos d))
  have h₂ := physical_at B d u (k/(d+1)) (k%(d+1)+1) (by omega)
  rw [←Nat.add_assoc,hr] at h₂
  rw [hr] at h₁
  rw [h₂,h₁,Nat.add_mul]
  omega

/-- In three consecutive distinct packet ranks there is an ordinary step.
Accordingly, not all three starts can lie in a common residue class whose
modulus does not divide the first free place value. -/
theorem no_three_starts {d u D : ℕ} (hd : 0<d) (hn : ¬D∣u)
    (B : List (ℕ × ℕ)) (k s : ℕ) :
    ¬ (D∣s+physical ((d,u)::B) k ∧ D∣s+physical ((d,u)::B) (k+1) ∧
       D∣s+physical ((d,u)::B) (k+2)) := by
  rintro ⟨h₀,h₁,h₂⟩
  have bad (i : ℕ) (a : D∣s+physical ((d,u)::B) i)
      (b : D∣s+physical ((d,u)::B) (i+1)) : ¬ i%(d+1)<d := by
    intro hi
    rw [ordinary_step B d u i hi,←Nat.add_assoc] at b
    exact hn ((Nat.dvd_add_right a).mp b)
  have f := bad k h₀ h₁
  have g := bad (k+1) h₁ h₂
  have hr : k%(d+1)=d := by have lt : k%(d+1)<d+1 := Nat.mod_lt _ (by omega); omega
  have eq : k+1=(d+1)*(k/(d+1)+1) := by
    have de := Nat.div_add_mod k (d+1)
    rw [hr] at de
    rw [Nat.mul_succ]
    omega
  rw [eq] at g
  simp at g
  omega

def packet (F : ℕ → ℕ) (L k : ℕ) := F (k/L)+k%L

theorem packet_at (F : ℕ → ℕ) {L : ℕ} (hL : 0<L) (k t : ℕ) (ht : t<L) :
    packet F L (L*k+t)=F k+t := by
  simp [packet,Nat.mul_add_div hL,Nat.div_eq_of_lt ht,Nat.mod_eq_of_lt ht]

theorem packet_edge (F : ℕ → ℕ) {L : ℕ} (hL : 0<L) (k : ℕ)
    (sep : F (k/L)+L < F (k/L+1)) :
    (packet F L (k+1) ≠ packet F L k+1) ↔ L∣k+1 := by
  have hk := Nat.div_add_mod k L
  have ht : k%L<L := Nat.mod_lt _ hL
  have pa := packet_at F hL (k/L) (k%L) ht
  rw [hk] at pa
  by_cases endd : k%L+1=L
  · have eq : k+1=L*(k/L+1)+0 := by rw [Nat.mul_succ]; omega
    have pb := packet_at F hL (k/L+1) 0 hL
    rw [←eq] at pb
    constructor
    · intro _
      exact ⟨k/L+1,by omega⟩
    · intro _
      omega
  · have nh : k%L+1<L := by omega
    have pb := packet_at F hL (k/L) (k%L+1) nh
    have eq : L*(k/L)+(k%L+1)=k+1 := by omega
    rw [eq] at pb
    have md : (k+1)%L=k%L+1 := by
      rw [←eq,Nat.mul_add_mod,Nat.mod_eq_of_lt nh]
    constructor
    · omega
    · intro dv
      rw [Nat.mod_eq_zero_of_dvd dv] at md
      omega

/-- Two packet sequences with true gaps between packets. A common block in
both rank orders cannot span three packets of the shorter width, provided
no three consecutive shorter starts share the other starts' congruence.
The edge hypotheses are local: they only concern steps actually observed. -/
theorem common_packet_bound
    (F G : ℕ → ℕ) {L R : ℕ} (lp : 0<L) (lr : L≤R)
    (s t N D : ℕ)
    (eqv : ∀ i<N, packet F L (s+i)=packet G R (t+i))
    (ef : ∀ i, i+1<N → (packet F L (s+i+1) ≠ packet F L (s+i)+1 ↔ L∣s+i+1))
    (eg : ∀ i, i+1<N → (packet G R (t+i+1) ≠ packet G R (t+i)+1 ↔ R∣t+i+1))
    (other : ∀ k, D∣G k)
    (never : ∀ k, ¬(D∣F k ∧ D∣F (k+1) ∧ D∣F (k+2))) : N≤2*L := by
  by_contra! long
  let k := s/L
  let z := L-s%L
  have hs := Nat.div_add_mod s L
  have ht : s%L<L := Nat.mod_lt _ lp
  have zp : 0<z := Nat.sub_pos_of_lt ht
  have zl : z≤L := Nat.sub_le ..
  have eq₁ : s+z=L*(k+1) := by dsimp [k,z]; rw [Nat.mul_succ];omega
  have eq₂ : s+(z+L)=L*(k+2) := by rw [show k+2=(k+1)+1 by omega,Nat.mul_succ,←eq₁];omega
  have agree (j : ℕ) (jp : 0<j) (jN : j<N) :
      (L∣s+j ↔ R∣t+j) := by
    obtain ⟨i,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt jp)
    have e₁ := eqv i (by omega)
    have e₂ := eqv (i+1) jN
    have f := ef i jN
    have g := eg i jN
    simp only [←Nat.add_assoc] at e₂
    rw [e₂,e₁] at f
    simpa only [Nat.add_assoc,Nat.succ_eq_add_one] using f.symm.trans g
  have d₁ := (agree z zp (by omega)).1 (show L∣s+z from ⟨_,eq₁⟩)
  have d₂ := (agree (z+L) (by omega) (by omega)).1 (show L∣s+(z+L) from ⟨_,eq₂⟩)
  have dv : R∣L := (Nat.dvd_add_right d₁).mp (by simpa [Nat.add_assoc] using d₂)
  have re : R=L := Nat.le_antisymm (Nat.le_of_dvd lp dv) lr
  subst R
  obtain ⟨b,hb⟩ := d₁
  have bp : 0<b := by
    by_contra! h
    have bb : b=0 := by omega
    rw [bb,Nat.mul_zero] at hb
    omega
  obtain ⟨v,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt bp)
  have eq₃ : t+(z+L)=L*(v+2) := by rw [show v+2=(v+1)+1 by omega,Nat.mul_succ,←hb];omega
  have pzero (H : ℕ→ℕ) (i : ℕ) : packet H L (L*i)=H i := by
    simpa using packet_at H lp i 0 lp
  have h₁ := eqv z (by omega)
  rw [eq₁,hb,pzero,pzero] at h₁
  have h₂ := eqv (z+L) (by omega)
  rw [eq₂,eq₃,pzero,pzero] at h₂
  have mine := eqv (z-1) (by omega)
  have e₄ : s+(z-1)=L*k+(L-1) := by rw [Nat.mul_succ] at eq₁;omega
  have e₅ : t+(z-1)=L*v+(L-1) := by rw [Nat.mul_succ] at hb;omega
  rw [e₄,e₅,packet_at F lp k (L-1) (by omega),packet_at G lp v (L-1) (by omega)] at mine
  have h₀ : F k=G v := by omega
  exact never k ⟨h₀ ▸ other v,h₁ ▸ other (v+1),h₂ ▸ other (v+2)⟩

/-- A counting lemma for the union of two named exception lists. Exact error
terms are kept, so the radical/analytic input can be replaced independently. -/
theorem union_bound {a b c d x y z E F : ℕ}
    (hx : c*z ≤ a*x+E) (hy : d*z ≤ b*y+F) (hz : z≤x+y) :
    (b*c+a*d)*z ≤ a*b*((x+y-z)+z)+b*E+a*F := by
  have h₁ := Nat.mul_le_mul_left b hx
  have h₂ := Nat.mul_le_mul_left a hy
  rw [Nat.sub_add_cancel hz]
  nlinarith only [h₁,h₂]

#print axioms physical_at
#print axioms ordinary_step
#print axioms no_three_starts
#print axioms packet_edge
#print axioms common_packet_bound
#print axioms union_bound
end Windmill.PascalMergedHoles
