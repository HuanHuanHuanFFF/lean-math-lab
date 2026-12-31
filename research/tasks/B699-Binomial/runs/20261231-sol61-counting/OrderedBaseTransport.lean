import BinomialProductTransfer
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset

namespace WindmillOrderedBase
open Finset WindmillZeroSumTransport WindmillProductTransfer
variable {q j : ℕ}

def cell (j : ℕ) (m : Fin q→ℕ) (c : Fin q) (t : ℤ) : ℚ :=
  (j.choose ((m c:ℤ)+t).toNat:ℚ)
def legal (j : ℕ) (m : Fin q→ℕ) (z : Fin q→ℤ) : Prop :=
  ∀ c,-(m c:ℤ)≤z c ∧ z c≤(j:ℤ)-m c
def aligned (m : Fin q→ℕ) (z : Fin q→ℤ) : Prop :=
  ∀ a b,0<z a → z b<0 → m b≤m a
def weight (j : ℕ) (m : Fin q→ℕ) (z : Fin q→ℤ) : ℚ :=
  (∏ c,cell j m c (z c))/(∏ c,(j.choose (m c):ℚ))
def energy (m : Fin q→ℕ) (z : Fin q→ℤ) : ℚ :=
  (∑ c, (((m c:ℚ)+(z c:ℚ))^2-(m c:ℚ)^2))/2

theorem dependent_map_update {R : Type*} (F : Fin q→ℤ→R)
    (z : Fin q→ℤ) (a : Fin q) (v : ℤ) :
    (fun c => F c (Function.update z a v c))=
      Function.update (fun c => F c (z c)) a (F a v) := by
  funext c
  by_cases hc : c=a <;> simp [hc]

theorem dependent_sum_update {R : Type*} [AddCommGroup R] (F : Fin q→ℤ→R)
    (z : Fin q→ℤ) (a : Fin q) (v : ℤ) :
    (∑ c,F c (Function.update z a v c))=(∑ c,F c (z c))+F a v-F a (z a) := by
  rw [dependent_map_update]
  exact sum_replace (fun c => F c (z c)) a (F a v)

theorem predecessor_energy {m : Fin q→ℕ} {z : Fin q→ℤ} {a b : Fin q}
    (ha : 0<z a) (hb : z b<0) :
    energy m z=energy m (predecessor z a b)+
      (m a:ℚ)-(m b:ℚ)+(z a:ℚ)-(z b:ℚ)-1 := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  have h1 := dependent_sum_update (fun c (t:ℤ) => ((m c:ℚ)+(t:ℚ))^2-(m c:ℚ)^2)
    (Function.update z a (z a-1)) b (z b+1)
  have h2 := dependent_sum_update (fun c (t:ℤ) => ((m c:ℚ)+(t:ℚ))^2-(m c:ℚ)^2) z a (z a-1)
  unfold energy predecessor
  rw [h1,h2]
  simp only [Function.update_of_ne hab]
  push_cast
  ring

theorem predecessor_legal {m : Fin q→ℕ} {z : Fin q→ℤ} {a b : Fin q}
    (hm : ∀ c,m c≤j) (hz : legal j m z) (ha : 0<z a) (hb : z b<0) :
    legal j m (predecessor z a b) := by
  have hab : a≠b := by intro h; rw [h] at ha; omega
  intro c
  have hc := hz c
  have hmc := hm c
  by_cases hcb : c=b
  · subst c; simp only [predecessor,Function.update_self]; omega
  · by_cases hca : c=a
    · subst c; simp only [predecessor,Function.update_of_ne hab,Function.update_self]; omega
    · simpa [predecessor,hcb,hca] using hc

theorem predecessor_sign {z : Fin q→ℤ} {a b : Fin q}
    (ha : 0<z a) (hb : z b<0) (c : Fin q) :
    (0<predecessor z a b c → 0<z c) ∧ (predecessor z a b c<0 → z c<0) := by
  have hab : a≠b := by intro h; rw [h] at ha; omega
  by_cases hcb : c=b
  · subst c; simp only [predecessor,Function.update_self]; omega
  · by_cases hca : c=a
    · subst c; simp only [predecessor,Function.update_of_ne hab,Function.update_self]; omega
    · simp only [predecessor,Function.update_of_ne hcb,Function.update_of_ne hca]
      exact ⟨id,id⟩

theorem predecessor_aligned {m : Fin q→ℕ} {z : Fin q→ℤ} {a b : Fin q}
    (hz : aligned m z) (ha : 0<z a) (hb : z b<0) :
    aligned m (predecessor z a b) := by
  intro c d hc hd
  exact hz c d ((predecessor_sign ha hb c).1 hc) ((predecessor_sign ha hb d).2 hd)

theorem cell_pos {m : Fin q→ℕ} {z : Fin q→ℤ} (hz : legal j m z) (c : Fin q) :
    0<cell j m c (z c) := by
  have hh := hz c
  have hc : ((m c:ℤ)+z c).toNat≤j := by omega
  unfold cell
  exact_mod_cast Nat.choose_pos hc

theorem weight_zero (m : Fin q→ℕ) (hm : ∀ c,m c≤j) :
    weight j m (0:Fin q→ℤ)=1 := by
  have hp : (∏ c,(j.choose (m c):ℚ))≠0 := by
    apply prod_ne_zero_iff.mpr
    intro c _
    exact_mod_cast Nat.ne_of_gt (Nat.choose_pos (hm c))
  simp [weight,cell,hp]

theorem weight_predecessor {m : Fin q→ℕ} {z : Fin q→ℤ} {a b : Fin q}
    (hm : ∀ c,m c≤j) (hz : legal j m z) (ha : 0<z a) (hb : z b<0) :
    weight j m z=
      ((cell j m a (z a)*cell j m b (z b))/(cell j m a (z a-1)*cell j m b (z b+1)))*
        weight j m (predecessor z a b) := by
  have hab : a≠b := by intro h; rw [h] at ha; omega
  have hp := predecessor_legal hm hz ha hb
  have hpa : 0<cell j m a (z a-1) := by
    have h := cell_pos hp a
    simpa [predecessor,Function.update_of_ne hab] using h
  have hpb : 0<cell j m b (z b+1) := by
    have h := cell_pos hp b
    simpa [predecessor] using h
  have hfun : (fun c => cell j m c (predecessor z a b c))=
      Function.update (Function.update (fun c => cell j m c (z c)) a (cell j m a (z a-1))) b (cell j m b (z b+1)) := by
    unfold predecessor
    rw [dependent_map_update,dependent_map_update]
  have hprod := product_update_twice (fun c => cell j m c (z c)) a b hab
    (cell j m a (z a-1)) (cell j m b (z b+1))
  rw [←hfun] at hprod
  have hr : (∏ c,cell j m c (z c))=
      ((cell j m a (z a)*cell j m b (z b))/(cell j m a (z a-1)*cell j m b (z b+1)))*
        (∏ c,cell j m c (predecessor z a b c)) := by
    field_simp [ne_of_gt hpa,ne_of_gt hpb]
    nlinarith only [hprod]
  unfold weight
  rw [hr]
  ring

/-- The exact local deficit depends on the ordered base gap, not just displacements. -/
theorem ordered_deficit_identity (J A B u v : ℚ)
    (hA : 0<A) (hB : B<J) (hu : 0≤u) (hv : 0≤v) :
    1-((J-A-u)*(B-v))/((A+u+1)*(J-B+v+1))=
      (J+1)*(A-B+u+v+1)/((A+u+1)*(J-B+v+1)) := by
  have hp : 0<A+u+1 := by linarith
  have hq : 0<J-B+v+1 := by linarith
  field_simp [ne_of_gt hp,ne_of_gt hq]
  ring

theorem ordered_local_bound (J A B u v : ℚ)
    (hJ : 0≤J) (hA : 0<A) (hB : B<J) (hBA : B≤A) (hu : 0≤u) (hv : 0≤v) :
    1-((J-A-u)*(B-v))/((A+u+1)*(J-B+v+1))≤
      ((J+1)/((A+1)*(J-B+1)))*(A-B+u+v+1) := by
  have hp : 0<(A+1)*(J-B+1) := mul_pos (by linarith) (by linarith)
  have hden : (A+1)*(J-B+1)≤(A+u+1)*(J-B+v+1) := by
    nlinarith only [mul_nonneg hu hv,mul_nonneg hu (show 0≤J-B+1 by linarith),
      mul_nonneg hv (show 0≤A+1 by linarith)]
  have hn : 0≤(J+1)*(A-B+u+v+1) := mul_nonneg (by linarith) (by linarith)
  have hd := div_le_div_of_nonneg_left hn hp hden
  rw [ordered_deficit_identity J A B u v hA hB hu hv]
  have heq : ((J+1)/((A+1)*(J-B+1)))*(A-B+u+v+1)=
      (J+1)*(A-B+u+v+1)/((A+1)*(J-B+1)) := by ring
  rw [heq]
  exact hd

/-- All coefficients in this hypothesis are explicit rational data of the fixed base. -/
def coefficient_bound (j : ℕ) (m : Fin q→ℕ) (C : ℚ) : Prop :=
  ∀ a b,a≠b → m b≤m a →
    ((j:ℚ)+1)/(((m a:ℚ)+1)*((j:ℚ)-m b+1))≤C

theorem local_factor {m : Fin q→ℕ} {z : Fin q→ℤ} {a b : Fin q} {C : ℚ}
    (hm : ∀ c,0<m c ∧ m c<j) (hC : coefficient_bound j m C)
    (hz : legal j m z) (hal : aligned m z) (ha : 0<z a) (hb : z b<0) :
    ∃ F : ℚ, 0≤F ∧ F≤1 ∧ weight j m z=F*weight j m (predecessor z a b) ∧
      1-F≤C*((m a:ℚ)-(m b:ℚ)+(z a:ℚ)-(z b:ℚ)-1) := by
  let x := ((m a:ℤ)+z a).toNat
  let y := ((m b:ℤ)+z b).toNat
  let F := (cell j m a (z a)*cell j m b (z b))/(cell j m a (z a-1)*cell j m b (z b+1))
  let u : ℚ := (z a:ℚ)-1
  let v : ℚ := -(z b:ℚ)-1
  let A : ℚ := m a
  let B : ℚ := m b
  let J : ℚ := j
  have hab : a≠b := by intro h; rw [h] at ha; omega
  have hx : 1≤x := by dsimp [x]; omega
  have hxj : x≤j := by have := hz a; dsimp [x]; omega
  have hyj : y<j := by have := hz b; have := hm b; dsimp [y]; omega
  have hxp : ((m a:ℤ)+(z a-1)).toNat=x-1 := by dsimp [x]; omega
  have hyp : ((m b:ℤ)+(z b+1)).toNat=y+1 := by have := hz b; dsimp [y]; omega
  have hxy : F=((j-x+1:ℕ):ℚ)*((y+1:ℕ):ℚ)/((x:ℚ)*((j-y:ℕ):ℚ)) := by
    dsimp [F,cell]
    rw [hxp,hyp]
    exact pair_transfer_ratio hx hxj hyj
  have hxi : (x:ℤ)=(m a:ℤ)+z a := by dsimp [x]; omega
  have hyi : (y:ℤ)=(m b:ℤ)+z b := by have := hz b; dsimp [y]; omega
  have hxq : (x:ℚ)=(m a:ℚ)+(z a:ℚ) := by exact_mod_cast hxi
  have hyq : (y:ℚ)=(m b:ℚ)+(z b:ℚ) := by exact_mod_cast hyi
  have hA : 0<A := by dsimp [A]; exact_mod_cast (hm a).1
  have hB : B<J := by dsimp [B,J]; exact_mod_cast (hm b).2
  have hBA : B≤A := by dsimp [A,B]; exact_mod_cast hal a b ha hb
  have hu : 0≤u := by
    have h : (1:ℚ)≤(z a:ℚ) := by exact_mod_cast (show (1:ℤ)≤z a by omega)
    dsimp [u]; linarith
  have hv : 0≤v := by
    have h : (z b:ℚ)≤(-1:ℚ) := by exact_mod_cast (show z b≤(-1:ℤ) by omega)
    dsimp [v]; linarith
  have hF : F=((J-A-u)*(B-v))/((A+u+1)*(J-B+v+1)) := by
    rw [hxy]
    simp only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hxj,Nat.cast_sub hyj.le,hxq,hyq]
    dsimp [A,B,J,u,v]
    ring
  have hFn : 0≤F := by
    dsimp [F,cell]
    exact div_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  have hJ : 0≤J := by dsimp [J]; positivity
  have hc : 0≤A-B+u+v+1 := by linarith
  have hident := ordered_deficit_identity J A B u v hA hB hu hv
  have hnon : 0≤(J+1)*(A-B+u+v+1)/((A+u+1)*(J-B+v+1)) :=
    div_nonneg (mul_nonneg (by linarith) hc) (mul_nonneg (by linarith) (by linarith))
  have hFle : F≤1 := by rw [hF]; linarith only [hident,hnon]
  have hlocal := ordered_local_bound J A B u v hJ hA hB hBA hu hv
  rw [←hF] at hlocal
  have hcoef : (J+1)/((A+1)*(J-B+1))≤C := hC a b hab (hal a b ha hb)
  have hmul := mul_le_mul_of_nonneg_right hcoef hc
  refine ⟨F,hFn,hFle,weight_predecessor (fun c => (hm c).2.le) hz ha hb,?_⟩
  dsimp [A,B,u,v] at hlocal hmul
  linarith only [hlocal,hmul]

/-- An arbitrary interior base is allowed, provided the monotone path respects its order.
The coefficient hypothesis consists solely of finitely many explicit rational comparisons. -/
theorem ordered_base_bound (m : Fin q→ℕ) (C : ℚ)
    (hm : ∀ c,0<m c ∧ m c<j) (hC0 : 0≤C) (hC : coefficient_bound j m C)
    (z : Fin q→ℤ) (hsum : (∑ c,z c)=0) (hz : legal j m z) (hal : aligned m z) :
    0≤energy m z ∧ 1-C*energy m z≤weight j m z := by
  have H : ∀ z : Fin q→ℤ,(∑ c,z c)=0 →
      (legal j m z → aligned m z → 0≤energy m z ∧ 1-C*energy m z≤weight j m z) := by
    apply zero_sum_induction (fun z => legal j m z → aligned m z →
      0≤energy m z ∧ 1-C*energy m z≤weight j m z)
    · intro _ _
      simp [energy,weight_zero m (fun c => (hm c).2.le)]
    · intro w a b _ ha hb ih hw halw
      have hp := predecessor_legal (fun c => (hm c).2.le) hw ha hb
      have hpa := predecessor_aligned halw ha hb
      obtain ⟨hEn,hind⟩ := ih hp hpa
      obtain ⟨F,hFn,hFle,hFw,hdef⟩ := local_factor hm hC hw halw ha hb
      have hE := predecessor_energy (m:=m) ha hb
      have hbase : (m b:ℚ)≤m a := by exact_mod_cast halw a b ha hb
      have hzpos : (1:ℚ)≤(w a:ℚ) := by exact_mod_cast (show (1:ℤ)≤w a by omega)
      have hzneg : (w b:ℚ)≤(-1:ℚ) := by exact_mod_cast (show w b≤(-1:ℤ) by omega)
      have hnew : 0≤energy m w := by linarith
      have hcross : 0≤(C*energy m (predecessor w a b))*(1-F) :=
        mul_nonneg (mul_nonneg hC0 hEn) (sub_nonneg.mpr hFle)
      have hstep : 1-C*energy m w≤F*(1-C*energy m (predecessor w a b)) := by
        rw [hE]
        nlinarith only [hdef,hcross]
      refine ⟨hnew,?_⟩
      calc
        1-C*energy m w≤F*(1-C*energy m (predecessor w a b)) := hstep
        _≤F*weight j m (predecessor w a b) := mul_le_mul_of_nonneg_left hind hFn
        _=weight j m w := hFw.symm
  exact H z hsum hz hal

#print axioms dependent_map_update
#print axioms dependent_sum_update
#print axioms predecessor_energy
#print axioms predecessor_legal
#print axioms predecessor_sign
#print axioms predecessor_aligned
#print axioms cell_pos
#print axioms weight_zero
#print axioms weight_predecessor
#print axioms ordered_deficit_identity
#print axioms ordered_local_bound
#print axioms local_factor
#print axioms ordered_base_bound
end WindmillOrderedBase
