import BinomialProductTransfer

namespace WindmillZeroSumBinomial
open Finset WindmillZeroSumTransport WindmillProductTransfer
variable {q j k : ℕ}

def cell (j k : ℕ) (t : ℤ) : ℚ := (j.choose ((k:ℤ)+t).toNat:ℚ)

def legal (j k : ℕ) (z : Fin q→ℤ) : Prop := ∀ c,-(k:ℤ)≤z c ∧ z c≤(j:ℤ)-k

def weight (j k : ℕ) (z : Fin q→ℤ) : ℚ :=
  (∏ c,cell j k (z c))/(j.choose k:ℚ)^q

def sharpC (j k : ℕ) : ℚ := (j+1:ℕ)/(((k+1:ℕ):ℚ)*((j-k+1:ℕ):ℚ))

theorem cell_pos {t : ℤ} (_ht : -(k:ℤ)≤t) (htj : t≤(j:ℤ)-k) : 0<cell j k t := by
  have hc : ((k:ℤ)+t).toNat≤j := by omega
  unfold cell
  exact_mod_cast Nat.choose_pos hc

theorem weight_zero (hkj : k≤j) : weight j k (0:Fin q→ℤ)=1 := by
  have hp : (j.choose k:ℚ)≠0 := by exact_mod_cast (Nat.ne_of_gt (Nat.choose_pos hkj))
  simp [weight,cell,pow_ne_zero q hp]

/-- Product update factor before interpreting it as the local sharp unit transfer. -/
theorem weight_predecessor {z : Fin q→ℤ} {a b : Fin q} (hk : 0<k) (hkj : k<j)
    (hz : legal j k z) (ha : 0<z a) (hb : z b<0) :
    weight j k z =
      ((cell j k (z a)*cell j k (z b))/(cell j k (z a-1)*cell j k (z b+1)))*
        weight j k (predecessor z a b) := by
  have hab : a≠b := by intro h; rw [h] at ha; omega
  have hpa : 0<cell j k (z a-1) := cell_pos (by omega) (by have := hz a; omega)
  have hpb : 0<cell j k (z b+1) := cell_pos (by have := hz b; omega) (by omega)
  have hfun : (fun c => cell j k (predecessor z a b c))=
      Function.update (Function.update (fun c => cell j k (z c)) a (cell j k (z a-1))) b (cell j k (z b+1)) := by
    unfold predecessor
    rw [map_update,map_update]
  have hprod := product_update_twice (fun c => cell j k (z c)) a b hab (cell j k (z a-1)) (cell j k (z b+1))
  rw [← hfun] at hprod
  have hr : (∏ c,cell j k (z c)) =
      ((cell j k (z a)*cell j k (z b))/(cell j k (z a-1)*cell j k (z b+1)))*
        (∏ c,cell j k (predecessor z a b c)) := by
    field_simp [ne_of_gt hpa,ne_of_gt hpb]
    nlinarith only [hprod]
  unfold weight
  rw [hr]
  ring

/-- All local ingredients of the sharp potential argument on a legal predecessor edge. -/
theorem local_factor_strict {z : Fin q→ℤ} {a b : Fin q} (hk : 0<k) (hkj : k<j)
    (hz : legal j k z) (ha : 0<z a) (hb : z b<0) :
    ∃ F : ℚ, 0≤F ∧ F<1 ∧
      weight j k z=F*weight j k (predecessor z a b) ∧
      1-F≤sharpC j k*((z a:ℚ)-(z b:ℚ)-1) := by
  let x := ((k:ℤ)+z a).toNat
  let y := ((k:ℤ)+z b).toNat
  let F := (cell j k (z a)*cell j k (z b))/(cell j k (z a-1)*cell j k (z b+1))
  let u : ℚ := (z a:ℚ)-1
  let v : ℚ := -(z b:ℚ)-1
  let A : ℚ := k
  let B : ℚ := (j-k:ℕ)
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
    have h : (1:ℤ)≤z a := by omega
    have hq : (1:ℚ)≤(z a:ℚ) := by exact_mod_cast h
    dsimp [u]
    linarith
  have hv : 0≤v := by
    have h : z b≤(-1:ℤ) := by omega
    have hq : (z b:ℚ)≤(-1:ℚ) := by exact_mod_cast h
    dsimp [v]
    linarith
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
  have hident := WindmillSharpExchange.transfer_deficit_identity hA hB hu hv
  have hpositive : (0:ℚ)<(A+B+1)*(u+v+1)/((A+u+1)*(B+v+1)) := by
    have h1 : 0<A+B+1 := by linarith
    have h2 : 0<u+v+1 := by linarith
    have h3 : 0<A+u+1 := by linarith
    have h4 : 0<B+v+1 := by linarith
    exact div_pos (mul_pos h1 h2) (mul_pos h3 h4)
  have hFlt : F<1 := by rw [hF]; linarith only [hident,hpositive]
  have hlocal := WindmillSharpExchange.sharp_transfer_bound hA hB hu hv
  have hC : (A+B+1)/((A+1)*(B+1))=sharpC j k := by
    dsimp [A,B,sharpC]
    simp only [Nat.cast_add,Nat.cast_one,Nat.cast_sub hkj.le]
    ring
  rw [← hF,hC] at hlocal
  refine ⟨F,hFn,hFlt,weight_predecessor hk hkj hz ha hb,?_⟩
  dsimp [u,v] at hlocal
  linarith only [hlocal]

theorem local_factor {z : Fin q→ℤ} {a b : Fin q} (hk : 0<k) (hkj : k<j)
    (hz : legal j k z) (ha : 0<z a) (hb : z b<0) :
    ∃ F : ℚ, 0≤F ∧ F≤1 ∧
      weight j k z=F*weight j k (predecessor z a b) ∧
      1-F≤sharpC j k*((z a:ℚ)-(z b:ℚ)-1) := by
  obtain ⟨F,h0,h1,hw,hd⟩ := local_factor_strict hk hkj hz ha hb
  exact ⟨F,h0,h1.le,hw,hd⟩

/-- Sharp global squared-displacement lower bound on every legal zero-sum vector. -/
theorem sharp_zero_sum_bound (hk : 0<k) (hkj : k<j)
    (z : Fin q→ℤ) (hsum : (∑ c,z c)=0) (hz : legal j k z) :
    1-sharpC j k*energy z≤weight j k z := by
  have hC : 0≤sharpC j k := by
    unfold sharpC
    exact div_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  have H : ∀ z : Fin q→ℤ, (∑ c,z c)=0 →
      (legal j k z → 1-sharpC j k*energy z≤weight j k z) := by
    apply zero_sum_induction (fun z => legal j k z → 1-sharpC j k*energy z≤weight j k z)
    · intro _
      simp [energy,weight_zero hkj.le]
    · intro w a b _ ha hb ih hw
      have hp : legal j k (predecessor w a b) :=
        predecessor_legal (by omega) (by omega) hw ha hb
      have hind := ih hp
      obtain ⟨F,hFn,hFle,hFw,hdef⟩ := local_factor hk hkj hw ha hb
      have hE := predecessor_energy ha hb
      have hcross : 0≤(sharpC j k*energy (predecessor w a b))*(1-F) :=
        mul_nonneg (mul_nonneg hC (energy_nonneg _)) (sub_nonneg.mpr hFle)
      have hstep : 1-sharpC j k*energy w≤F*(1-sharpC j k*energy (predecessor w a b)) := by
        rw [hE]
        nlinarith only [hdef,hcross]
      calc
        1-sharpC j k*energy w≤F*(1-sharpC j k*energy (predecessor w a b)) := hstep
        _≤F*weight j k (predecessor w a b) := mul_le_mul_of_nonneg_left hind hFn
        _=weight j k w := hFw.symm
  exact H z hsum hz

#print axioms cell_pos
#print axioms weight_zero
#print axioms weight_predecessor
#print axioms local_factor_strict
#print axioms local_factor
#print axioms sharp_zero_sum_bound
end WindmillZeroSumBinomial
