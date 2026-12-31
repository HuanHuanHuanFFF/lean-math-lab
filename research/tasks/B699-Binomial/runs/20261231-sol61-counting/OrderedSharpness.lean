import OrderedBaseTransport

namespace WindmillOrderedSharpness
open Finset WindmillZeroSumTransport WindmillProductTransfer WindmillOrderedBase
variable {q j : ℕ}

def unitVector (a b : Fin q) : Fin q→ℤ := Function.update (Function.update 0 a 1) b (-1)

theorem unit_predecessor {a b : Fin q} (hab : a≠b) :
    predecessor (unitVector a b) a b=0 := by
  funext c
  by_cases hcb : c=b
  · subst c; simp [predecessor,unitVector]
  · by_cases hca : c=a
    · subst c; simp [predecessor,unitVector,hab]
    · simp [predecessor,unitVector,hca,hcb]

theorem unit_energy (m : Fin q→ℕ) {a b : Fin q} (hab : a≠b) :
    energy m (unitVector a b)=(m a:ℚ)-(m b:ℚ)+1 := by
  have ha : 0<unitVector a b a := by simp [unitVector,hab]
  have hb : unitVector a b b<0 := by simp [unitVector]
  have he := WindmillOrderedBase.predecessor_energy (m:=m) ha hb
  rw [unit_predecessor hab] at he
  simpa [WindmillOrderedBase.energy,unitVector,hab] using he

theorem unit_legal (m : Fin q→ℕ) (hm : ∀ c,0<m c ∧ m c<j)
    {a b : Fin q} (hab : a≠b) : legal j m (unitVector a b) := by
  intro c
  have hc := hm c
  by_cases hcb : c=b
  · subst c; simp only [unitVector,Function.update_self]; omega
  · by_cases hca : c=a
    · subst c; simp only [unitVector,Function.update_of_ne hab,Function.update_self]; omega
    · simp only [unitVector,Function.update_of_ne hcb,Function.update_of_ne hca,Pi.zero_apply]
      omega

theorem unit_weight (m : Fin q→ℕ) (hm : ∀ c,0<m c ∧ m c<j)
    {a b : Fin q} (hab : a≠b) :
    weight j m (unitVector a b)=
      1-(((j:ℚ)+1)/(((m a:ℚ)+1)*((j:ℚ)-m b+1)))*((m a:ℚ)-(m b:ℚ)+1) := by
  have ha : 0<unitVector a b a := by simp [unitVector,hab]
  have hb : unitVector a b b<0 := by simp [unitVector]
  have hw := weight_predecessor (fun c => (hm c).2.le) (unit_legal m hm hab) ha hb
  rw [unit_predecessor hab,weight_zero m (fun c => (hm c).2.le)] at hw
  have hx : ((m a:ℤ)+1).toNat=m a+1 := by omega
  have hy : ((m b:ℤ)+(-1)).toNat=m b-1 := by omega
  have hratio := pair_transfer_ratio (j:=j) (x:=m a+1) (y:=m b-1)
    (by omega) (by have := hm a; omega) (by have := hm b; omega)
  simp only [Nat.add_sub_cancel,Nat.sub_add_cancel (show 1≤m b by have := hm b; omega)] at hratio
  rw [show j-(m a+1)+1=j-m a by have := hm a; omega,
    show j-(m b-1)=j-m b+1 by have := hm b; omega] at hratio
  simp only [unitVector,Function.update_of_ne hab,Function.update_self,sub_self,neg_add_cancel,
    cell,Int.add_zero,Int.toNat_natCast,mul_one] at hw
  rw [hx,hy] at hw
  rw [hratio] at hw
  change weight j m (unitVector a b)=_ at hw
  rw [hw]
  have hma : m a≤j := (hm a).2.le
  have hmb : m b≤j := (hm b).2.le
  have ha0 : (0:ℚ)<(m a:ℚ)+1 := by positivity
  have hb0 : (0:ℚ)<(j:ℚ)-m b+1 := by
    have hh : (m b:ℚ)≤j := by exact_mod_cast hmb
    linarith
  simp only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hma,Nat.cast_sub hmb]
  field_simp [ne_of_gt ha0,ne_of_gt hb0]
  ring

theorem unit_sum {a b : Fin q} (hab : a≠b) : (∑ c,unitVector a b c)=0 := by
  have ha : 0<unitVector a b a := by simp [unitVector,hab]
  have hb : unitVector a b b<0 := by simp [unitVector]
  have hh := predecessor_sum ha hb
  rw [unit_predecessor hab] at hh
  simpa using hh.symm

theorem unit_aligned (m : Fin q→ℕ) {a b : Fin q} (hab : a≠b) (hba : m b≤m a) :
    aligned m (unitVector a b) := by
  intro c d hc hd
  have hca : c=a := by
    by_contra h
    by_cases hcb : c=b
    · subst c; simp [unitVector] at hc
    · simp [unitVector,h,hcb] at hc
  have hdb : d=b := by
    by_contra h
    by_cases hda : d=a
    · subst d; simp [unitVector,hab] at hd
    · simp [unitVector,h,hda] at hd
  subst c; subst d
  exact hba

theorem unit_forces_coefficient (m : Fin q→ℕ) (hm : ∀ c,0<m c ∧ m c<j)
    {a b : Fin q} (hab : a≠b) (hba : m b≤m a) (D : ℚ)
    (h : 1-D*energy m (unitVector a b)≤weight j m (unitVector a b)) :
    (((j:ℚ)+1)/(((m a:ℚ)+1)*((j:ℚ)-m b+1)))≤D := by
  rw [unit_energy m hab,unit_weight m hm hab] at h
  have hb : (m b:ℚ)≤m a := by exact_mod_cast hba
  have hp : (0:ℚ)<(m a:ℚ)-(m b:ℚ)+1 := by linarith
  have hmul : (((j:ℚ)+1)/(((m a:ℚ)+1)*((j:ℚ)-m b+1)))*((m a:ℚ)-(m b:ℚ)+1)≤
      D*((m a:ℚ)-(m b:ℚ)+1) := by linarith only [h]
  exact (mul_le_mul_iff_left₀ hp).mp hmul

/-- Exact finite characterization: the pair coefficients are necessary as well as sufficient. -/
theorem coefficient_bound_iff (m : Fin q→ℕ) (hm : ∀ c,0<m c ∧ m c<j) (C : ℚ) (hC0 : 0≤C) :
    coefficient_bound j m C ↔
      ∀ z : Fin q→ℤ,(∑ c,z c)=0 → legal j m z → aligned m z →
        1-C*energy m z≤weight j m z := by
  constructor
  · intro hC z hsum hz hal
    exact (ordered_base_bound m C hm hC0 hC z hsum hz hal).2
  · intro h a b hab hba
    exact unit_forces_coefficient m hm hab hba C
      (h (unitVector a b) (unit_sum hab) (unit_legal m hm hab) (unit_aligned m hab hba))

#print axioms unit_predecessor
#print axioms unit_energy
#print axioms unit_legal
#print axioms unit_weight
#print axioms unit_sum
#print axioms unit_aligned
#print axioms unit_forces_coefficient
#print axioms coefficient_bound_iff
end WindmillOrderedSharpness
