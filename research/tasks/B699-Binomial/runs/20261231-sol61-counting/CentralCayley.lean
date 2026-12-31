import CayleyExchange
import ZeroSumBinomial

namespace WindmillCentralCayley
open Finset WindmillCayleyExchange WindmillZeroSumTransport WindmillZeroSumBinomial WindmillProductTransfer
variable {q j k : ℕ}

def centralD (j k : ℕ) : ℚ := 2*(k:ℚ)*(j-k:ℕ)+(j:ℚ)+1

theorem central_local_rational {a b u v : ℚ} (ha : 0<a) (hb : 0<b)
    (hu : 0≤u) (hv : 0≤v) (hab : a-b≤1) (hba : b-a≤1) :
    cayley (2*a*b+a+b+1) ((a+b+1)*(u+v+1))≤
      ((b-u)*(a-v))/((a+u+1)*(b+v+1)) := by
  let D:=2*a*b+a+b+1
  let E:=(a+b+1)*(u+v+1)
  have hD : 0<D := by dsimp [D]; positivity
  have hE : 0≤E := by dsimp [E]; positivity
  have hp : 0<(a+u+1)*(b+v+1) := by positivity
  have hd : 0<D+E := by linarith
  have he : ((b-u)*(a-v))/((a+u+1)*(b+v+1))-cayley D E=
      E*(u*(b-a+1)+v*(a-b+1)+2*u*v)/(((a+u+1)*(b+v+1))*(D+E)) := by
    dsimp [D,E,cayley]
    field_simp
    ring
  have hn : 0≤u*(b-a+1)+v*(a-b+1)+2*u*v := by
    exact add_nonneg (add_nonneg (mul_nonneg hu (by linarith))
      (mul_nonneg hv (by linarith))) (by positivity)
  have hh : 0≤E*(u*(b-a+1)+v*(a-b+1)+2*u*v)/(((a+u+1)*(b+v+1))*(D+E)) :=
    div_nonneg (mul_nonneg hE hn) (mul_pos hp hd).le
  dsimp [D,E] at he
  linarith only [he,hh]

theorem local_factor_cayley {z : Fin q→ℤ} {a b : Fin q}
    (hk : 0<k) (hkj : k<j) (hcenter : j≤2*k+1 ∧ 2*k≤j+1)
    (hz : legal j k z) (ha : 0<z a) (hb : z b<0) :
    ∃ F : ℚ,0≤F ∧ weight j k z=F*weight j k (predecessor z a b) ∧
      cayley (centralD j k) (((j:ℚ)+1)*((z a:ℚ)-(z b:ℚ)-1))≤F := by
  let x:=((k:ℤ)+z a).toNat
  let y:=((k:ℤ)+z b).toNat
  let F:=(cell j k (z a)*cell j k (z b))/(cell j k (z a-1)*cell j k (z b+1))
  let A:ℚ:=k
  let B:ℚ:=(j-k:ℕ)
  let u:ℚ:=(z a:ℚ)-1
  let v:ℚ:=-(z b:ℚ)-1
  have hx : 1≤x := by dsimp [x]; omega
  have hxj : x≤j := by have := hz a; dsimp [x]; omega
  have hyj : y<j := by have := hz b; dsimp [y]; omega
  have hxp : ((k:ℤ)+(z a-1)).toNat=x-1 := by dsimp [x]; omega
  have hyp : ((k:ℤ)+(z b+1)).toNat=y+1 := by have := hz b; dsimp [y]; omega
  have hxy : F=((j-x+1:ℕ):ℚ)*((y+1:ℕ):ℚ)/((x:ℚ)*((j-y:ℕ):ℚ)) := by
    dsimp [F,cell]
    rw [hxp,hyp]
    exact pair_transfer_ratio hx hxj hyj
  have hxi : (x:ℤ)=(k:ℤ)+z a := by dsimp [x]; omega
  have hyi : (y:ℤ)=(k:ℤ)+z b := by have := hz b; dsimp [y]; omega
  have hxq : (x:ℚ)=(k:ℚ)+(z a:ℚ) := by exact_mod_cast hxi
  have hyq : (y:ℚ)=(k:ℚ)+(z b:ℚ) := by exact_mod_cast hyi
  have hA : 0<A := by dsimp [A]; exact_mod_cast hk
  have hB : 0<B := by dsimp [B]; exact_mod_cast (show 0<j-k by omega)
  have hu : 0≤u := by
    have hh : (1:ℚ)≤(z a:ℚ) := by exact_mod_cast (show (1:ℤ)≤z a by omega)
    dsimp [u]; linarith
  have hv : 0≤v := by
    have hh : (z b:ℚ)≤(-1:ℚ) := by exact_mod_cast (show z b≤(-1:ℤ) by omega)
    dsimp [v]; linarith
  have hF : F=((B-u)*(A-v))/((A+u+1)*(B+v+1)) := by
    rw [hxy]
    simp only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hxj,Nat.cast_sub hyj.le,hxq,hyq]
    dsimp [A,B,u,v]
    rw [Nat.cast_sub hkj.le]
    ring
  have hFn : 0≤F := by
    dsimp [F,cell]
    exact div_nonneg (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
      (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  have hab : A-B≤1 := by
    dsimp [A,B]
    rw [Nat.cast_sub hkj.le]
    have hh : (2:ℚ)*k≤j+1 := by exact_mod_cast hcenter.2
    linarith
  have hba : B-A≤1 := by
    dsimp [A,B]
    rw [Nat.cast_sub hkj.le]
    have hh : (j:ℚ)≤2*k+1 := by exact_mod_cast hcenter.1
    linarith
  have hh:=central_local_rational hA hB hu hv hab hba
  rw [←hF] at hh
  have hD : 2*A*B+A+B+1=centralD j k := by
    dsimp [A,B,centralD]
    rw [Nat.cast_sub hkj.le]
    ring
  rw [hD] at hh
  refine ⟨F,hFn,weight_predecessor hk hkj hz ha hb,?_⟩
  have hN : (A+B+1)*(u+v+1)=((j:ℚ)+1)*((z a:ℚ)-(z b:ℚ)-1) := by
    dsimp [A,B,u,v]
    rw [Nat.cast_sub hkj.le]
    ring
  rw [hN] at hh
  exact hh

theorem weight_nonneg (z : Fin q→ℤ) : 0≤weight j k z := by
  unfold weight
  apply div_nonneg
  · apply prod_nonneg
    intro c _
    unfold cell
    positivity
  · positivity

/-- A sharp nonlinear, energy-only bound for all dimensions at central or adjacent centers. -/
theorem central_cayley_bound (hk : 0<k) (hkj : k<j)
    (hcenter : j≤2*k+1 ∧ 2*k≤j+1)
    (z : Fin q→ℤ) (hsum : (∑ c,z c)=0) (hz : legal j k z) :
    cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z := by
  have hD : 0<centralD j k := by unfold centralD; positivity
  have hN : (0:ℚ)<(j:ℚ)+1 := by positivity
  have H : ∀ z : Fin q→ℤ,(∑ c,z c)=0 →
      (legal j k z → cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z) := by
    apply zero_sum_induction (fun z => legal j k z →
      cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z)
    · intro _
      simp [energy,cayley,weight_zero hkj.le,ne_of_gt hD]
    · intro w a b _ ha hb ih hw
      have hp : legal j k (predecessor w a b) :=
        predecessor_legal (by omega) (by omega) hw ha hb
      have hind:=ih hp
      have hEn:=energy_nonneg w
      have hEp:=energy_nonneg (predecessor w a b)
      have hE:=predecessor_energy ha hb
      have hcost : (0:ℚ)≤(w a:ℚ)-(w b:ℚ)-1 := by
        have h1 : (1:ℚ)≤(w a:ℚ) := by exact_mod_cast (show (1:ℤ)≤w a by omega)
        have h2 : (w b:ℚ)≤(-1:ℚ) := by exact_mod_cast (show w b≤(-1:ℤ) by omega)
        linarith
      by_cases hbig : centralD j k≤((j:ℚ)+1)*energy w
      · have hneg : centralD j k-((j:ℚ)+1)*energy w≤0 := by linarith
        have hden : 0≤centralD j k+((j:ℚ)+1)*energy w := by positivity
        exact (div_nonpos_of_nonpos_of_nonneg hneg hden).trans (weight_nonneg w)
      · obtain ⟨F,hFn,hFw,hFc⟩:=local_factor_cayley hk hkj hcenter hw ha hb
        have hsmall : ((j:ℚ)+1)*energy (predecessor w a b)≤centralD j k := by
          have hmult:=mul_nonneg hN.le hcost
          nlinarith only [hE,hmult,hbig]
        have hcpos : 0≤cayley (centralD j k) (((j:ℚ)+1)*energy (predecessor w a b)) := by
          unfold cayley
          exact div_nonneg (sub_nonneg.mpr hsmall) (by positivity)
        have hc:=cayley_mul (centralD j k) (((j:ℚ)+1)*energy (predecessor w a b))
          (((j:ℚ)+1)*((w a:ℚ)-(w b:ℚ)-1)) hD (mul_nonneg hN.le hEp) (mul_nonneg hN.le hcost)
        have hsumE : ((j:ℚ)+1)*energy (predecessor w a b)+
            ((j:ℚ)+1)*((w a:ℚ)-(w b:ℚ)-1)=((j:ℚ)+1)*energy w := by rw [hE]; ring
        rw [hsumE] at hc
        calc
          cayley (centralD j k) (((j:ℚ)+1)*energy w)≤
              cayley (centralD j k) (((j:ℚ)+1)*energy (predecessor w a b))*
                cayley (centralD j k) (((j:ℚ)+1)*((w a:ℚ)-(w b:ℚ)-1)) := hc
          _≤cayley (centralD j k) (((j:ℚ)+1)*energy (predecessor w a b))*F :=
            mul_le_mul_of_nonneg_left hFc hcpos
          _≤weight j k (predecessor w a b)*F := mul_le_mul_of_nonneg_right hind hFn
          _=weight j k w := by rw [hFw]; ring
  exact H z hsum hz

/-- One cannot drop the central-column condition without further analysis. -/
theorem skew_counterexample :
    (((17:ℕ).choose 1:ℚ)*((17:ℕ).choose 4:ℚ)^2)/((17:ℕ).choose 3:ℚ)^3=
      (49:ℚ)/160 ∧ (49:ℚ)/160<cayley (centralD 17 3) (18*3) := by
  norm_num [Nat.choose,cayley,centralD]

theorem central_cayley_minus_linear (hk : k<j) (e : ℚ) (he : 0≤e) :
    cayley (centralD j k) (((j:ℚ)+1)*e)-(1-sharpC j k*e)=
      (((j:ℚ)+1)^2*e*(e-1))/
        ((((k:ℚ)+1)*((j:ℚ)-k+1))*(centralD j k+((j:ℚ)+1)*e)) := by
  have h1 : (0:ℚ)<(k:ℚ)+1 := by positivity
  have h2 : (0:ℚ)<(j:ℚ)-k+1 := by
    have hh : (k:ℚ)<j := by exact_mod_cast hk
    linarith
  have hD : 0<centralD j k := by unfold centralD; positivity
  have hden : 0<centralD j k+((j:ℚ)+1)*e := by positivity
  dsimp [centralD] at hden
  rw [Nat.cast_sub hk.le] at hden
  dsimp [cayley,centralD,sharpC]
  simp only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hk.le]
  field_simp [ne_of_gt h1,ne_of_gt h2,ne_of_gt hden]
  ring

theorem cayley_dominates_linear (hk : k<j) (e : ℚ) (he : 1≤e) :
    1-sharpC j k*e≤cayley (centralD j k) (((j:ℚ)+1)*e) := by
  have hh:=central_cayley_minus_linear hk e (by linarith)
  have hJ : (k:ℚ)<j := by exact_mod_cast hk
  have hp : 0≤(((j:ℚ)+1)^2*e*(e-1))/
      ((((k:ℚ)+1)*((j:ℚ)-k+1))*(centralD j k+((j:ℚ)+1)*e)) := by
    apply div_nonneg
    · exact mul_nonneg (mul_nonneg (sq_nonneg _) (by linarith)) (by linarith)
    · unfold centralD
      apply mul_nonneg
      · exact mul_nonneg (by positivity) (by linarith)
      · positivity
  linarith only [hh,hp]

theorem energy_at_least_one {z : Fin q→ℤ} (hsum : (∑ c,z c)=0) (hz : z≠0) : 1≤energy z := by
  obtain ⟨a,b,ha,hb⟩:=positive_negative hsum hz
  have he:=predecessor_energy ha hb
  have hn:=energy_nonneg (predecessor z a b)
  have h1 : (1:ℚ)≤(z a:ℚ) := by exact_mod_cast (show (1:ℤ)≤z a by omega)
  have h2 : (z b:ℚ)≤(-1:ℚ) := by exact_mod_cast (show z b≤(-1:ℤ) by omega)
  linarith

/-- The nonlinear improvement never loses the sharp linear estimate on nonzero integer states. -/
theorem nonzero_bound_comparison (hk : k<j) {z : Fin q→ℤ}
    (hsum : (∑ c,z c)=0) (hz : z≠0) :
    1-sharpC j k*energy z≤cayley (centralD j k) (((j:ℚ)+1)*energy z) :=
  cayley_dominates_linear hk _ (energy_at_least_one hsum hz)

theorem cayley_at_one (hk : k<j) :
    cayley (centralD j k) ((j:ℚ)+1)=1-sharpC j k := by
  have hh:=central_cayley_minus_linear hk 1 (by norm_num)
  norm_num at hh
  linarith only [hh]

theorem cayley_strictly_dominates_linear (hk : k<j) (e : ℚ) (he : 1<e) :
    1-sharpC j k*e<cayley (centralD j k) (((j:ℚ)+1)*e) := by
  have hh:=central_cayley_minus_linear hk e (by linarith)
  have hJ : (k:ℚ)<j := by exact_mod_cast hk
  have hp : 0<(((j:ℚ)+1)^2*e*(e-1))/
      ((((k:ℚ)+1)*((j:ℚ)-k+1))*(centralD j k+((j:ℚ)+1)*e)) := by
    apply div_pos
    · exact mul_pos (mul_pos (sq_pos_of_pos (by positivity)) (by linarith)) (by linarith)
    · unfold centralD
      apply mul_pos
      · exact mul_pos (by positivity) (by linarith)
      · positivity
  linarith only [hh,hp]

#print axioms central_local_rational
#print axioms local_factor_cayley
#print axioms weight_nonneg
#print axioms central_cayley_bound
#print axioms skew_counterexample
#print axioms central_cayley_minus_linear
#print axioms cayley_dominates_linear
#print axioms energy_at_least_one
#print axioms nonzero_bound_comparison
#print axioms cayley_at_one
#print axioms cayley_strictly_dominates_linear
end WindmillCentralCayley
