import CentralCayley
import Mathlib.Algebra.Order.Ring.Abs

namespace WindmillSevenBand
open Finset WindmillCayleyExchange WindmillCentralCayley WindmillZeroSumTransport
  WindmillZeroSumBinomial WindmillProductTransfer
variable {q j k : ℕ}

theorem integer_square (t : ℤ) : 2*max (t:ℚ) 0-(t:ℚ)≤(t:ℚ)^2 := by
  by_cases h : 0≤t
  · have hh : (0:ℚ)≤t := by exact_mod_cast h
    rw [max_eq_left hh]
    by_cases h0 : t=0
    · simp [h0]
    · have h1 : (1:ℚ)≤t := by exact_mod_cast (show (1:ℤ)≤t by omega)
      nlinarith [mul_nonneg hh (sub_nonneg.mpr h1)]
  · have hh : (t:ℚ)≤(-1:ℚ) := by exact_mod_cast (show t≤(-1:ℤ) by omega)
    rw [max_eq_right (by linarith)]
    nlinarith [mul_nonneg (show (0:ℚ)≤-(t:ℚ) by linarith)
      (show (0:ℚ)≤-(t:ℚ)-1 by linarith)]

/-- Integer zero-sum energy controls each coordinate, not merely its square root. -/
theorem energy_coordinate {z : Fin q→ℤ} (hs : (∑ c,z c)=0) (c : Fin q) :
    (z c:ℚ)≤energy z := by
  have hsq : (∑ d,(2*max (z d:ℚ) 0-(z d:ℚ)))≤(∑ d,(z d:ℚ)^2) :=
    sum_le_sum (fun d _ => integer_square (z d))
  have hsum : (∑ d,(z d:ℚ))=0 := by exact_mod_cast hs
  rw [sum_sub_distrib,←mul_sum,hsum] at hsq
  have hsingle : max (z c:ℚ) 0≤∑ d,max (z d:ℚ) 0 :=
    single_le_sum (s:=univ) (f:=fun d => max (z d:ℚ) 0)
      (fun d _ => le_max_right (z d:ℚ) 0) (mem_univ c)
  have hcoord:=le_max_left (z c:ℚ) 0
  unfold energy
  linarith

theorem energy_negative_coordinate {z : Fin q→ℤ} (hs : (∑ c,z c)=0) (c : Fin q) :
    -(z c:ℚ)≤energy z := by
  have hsn : (∑ d,(-z d))=0 := by rw [sum_neg_distrib,hs];simp
  have hh:=energy_coordinate hsn c
  simpa [energy] using hh

theorem residual_nonneg (D N R E e t : ℚ) (hD : 0<D) (_hN : 0≤N)
    (hN2 : 2*D≤N^2) (ht : t=0 ∨ 1≤t) (hEt : t≤E) (het : t+1≤e)
    (hE : 0≤E) (hR : -6*t≤R) :
    0≤D*R+N^2*E*(E+e) := by
  cases ht with
  | inl ht =>
    subst t
    have hr : 0≤R := by linarith
    have he : 0≤e := by linarith
    exact add_nonneg (mul_nonneg hD.le hr) (by positivity)
  | inr ht =>
    have hEP : 3*t≤E*(E+e) := by
      have hp : 0≤(E-t)*(E+e) := mul_nonneg (by linarith) (by linarith)
      have hp2 : 0≤t*(E+e-(2*t+1)) := mul_nonneg (by linarith) (by linarith)
      have hp3 : 0≤t*(t-1) := mul_nonneg (by linarith) (by linarith)
      nlinarith
    have hp1 : 0≤D*(R+6*t) := mul_nonneg hD.le (by linarith)
    have hp2 : 0≤(N^2-2*D)*(E*(E+e)) := mul_nonneg (by linarith) (by nlinarith)
    have hp3 : 0≤2*D*(E*(E+e)-3*t) := mul_nonneg (by linarith) (by linarith)
    nlinarith only [hp1,hp2,hp3]

/-- Full accumulated energy compensates local skew up to seven columns. -/
theorem combined_transfer (a b u v E : ℚ) (ha : 0<a) (hb : 0<b)
    (hu : 0≤u) (hv : 0≤v) (hgap : |a-b|≤7)
    (hN2 : 2*(2*a*b+a+b+1)≤(a+b+1)^2)
    (hE : 0≤E) (hEu : u≤E) (hEv : v≤E)
    (hint : u=v ∨ 1≤|u-v|) :
    cayley (2*a*b+a+b+1) ((a+b+1)*(E+u+v+1))≤
      ((b-u)*(a-v))/((a+u+1)*(b+v+1))*
        cayley (2*a*b+a+b+1) ((a+b+1)*E) := by
  let D:=2*a*b+a+b+1
  let N:=a+b+1
  let e:=u+v+1
  let R:=u*(b-a+1)+v*(a-b+1)+2*u*v
  let t:=|u-v|
  have hD : 0<D := by dsimp [D];positivity
  have hN : 0≤N := by dsimp [N];positivity
  have ht0 : 0≤t := abs_nonneg _
  have hEt : t≤E := abs_le.mpr ⟨by linarith,by linarith⟩
  have hte : t≤u+v := abs_le.mpr ⟨by linarith,by linarith⟩
  have het : t+1≤e := by dsimp [e];linarith
  have hcross : |(b-a)*(u-v)|≤7*t := by
    rw [abs_mul,abs_sub_comm b a]
    exact mul_le_mul_of_nonneg_right hgap (abs_nonneg _)
  have hR : -6*t≤R := by
    have hh:=neg_abs_le ((b-a)*(u-v))
    have hp:=mul_nonneg hu hv
    dsimp [R]
    nlinarith only [hcross,hh,hp,hte]
  have ht : t=0 ∨ 1≤t := by
    cases hint with
    | inl h => left;dsimp [t];rw [h];simp
    | inr h => exact Or.inr h
  have hr:=residual_nonneg D N R E e t hD hN hN2 ht hEt het hE hR
  have hp : 0<(a+u+1)*(b+v+1) := by positivity
  have hd1 : 0<D+N*E := by positivity
  have hd2 : 0<D+N*(E+e) := by dsimp [e];positivity
  have hid : ((b-u)*(a-v))/((a+u+1)*(b+v+1))*cayley D (N*E)-cayley D (N*(E+e))=
      N*e*(D*R+N^2*E*(E+e))/(((a+u+1)*(b+v+1))*(D+N*E)*(D+N*(E+e))) := by
    dsimp [D,N,R,e,cayley]
    field_simp
    ring
  have hpos : 0≤N*e*(D*R+N^2*E*(E+e))/(((a+u+1)*(b+v+1))*(D+N*E)*(D+N*(E+e))) :=
    div_nonneg (mul_nonneg (mul_nonneg hN (by dsimp [e];positivity)) hr)
      (mul_pos (mul_pos hp hd1) hd2).le
  dsimp [D,N,e] at hid hpos
  rw [show E+u+v+1=E+(u+v+1) by ring]
  linarith only [hid,hpos]

theorem local_combined {z : Fin q→ℤ} {a b : Fin q}
    (hk : 0<k) (hkj : k<j) (hcenter : j≤2*k+7 ∧ 2*k≤j+7) (hne : j≠2*k)
    (hsum : (∑ c,z c)=0)
    (hz : legal j k z) (ha : 0<z a) (hb : z b<0) :
    ∃ F : ℚ,0≤F ∧ weight j k z=F*weight j k (predecessor z a b) ∧
      cayley (centralD j k) (((j:ℚ)+1)*energy z)≤
        F*cayley (centralD j k) (((j:ℚ)+1)*energy (predecessor z a b)) := by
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
  have hab : a≠b := by intro h;rw [h] at ha;omega
  have hps : (∑ c,predecessor z a b c)=0 := (predecessor_sum ha hb).trans hsum
  let E:=energy (predecessor z a b)
  have hEn : 0≤E := energy_nonneg _
  have hEu : u≤E := by
    have hh:=energy_coordinate hps a
    simpa [predecessor,Function.update_of_ne hab,u,E] using hh
  have hEv : v≤E := by
    have hh:=energy_negative_coordinate hps b
    simp only [predecessor,Function.update_self,Int.cast_add,Int.cast_one] at hh
    dsimp [v,E,predecessor]
    linarith only [hh]
  have hgap : |A-B|≤7 := by
    apply abs_le.mpr
    dsimp [A,B]
    rw [Nat.cast_sub hkj.le]
    have hh1 : (j:ℚ)≤2*k+7 := by exact_mod_cast hcenter.1
    have hh2 : (2:ℚ)*k≤j+7 := by exact_mod_cast hcenter.2
    constructor <;> linarith
  have hsq : (1:ℚ)≤((j:ℚ)-2*k)^2 := by
    by_cases hj : 2*k<j
    · have hh : (2:ℚ)*k+1≤j := by exact_mod_cast (show 2*k+1≤j by omega)
      nlinarith [mul_nonneg (show (0:ℚ)≤(j:ℚ)-2*k-1 by linarith)
        (show (0:ℚ)≤(j:ℚ)-2*k+1 by linarith)]
    · have hh : (j:ℚ)+1≤2*k := by exact_mod_cast (show j+1≤2*k by omega)
      nlinarith [mul_nonneg (show (0:ℚ)≤2*k-(j:ℚ)-1 by linarith)
        (show (0:ℚ)≤2*k-(j:ℚ)+1 by linarith)]
  have hN2 : 2*(2*A*B+A+B+1)≤(A+B+1)^2 := by
    dsimp [A,B]
    rw [Nat.cast_sub hkj.le]
    nlinarith only [hsq]
  have hint : u=v ∨ 1≤|u-v| := by
    have he : u-v=((z a+z b:ℤ):ℚ) := by dsimp [u,v];push_cast;ring
    by_cases hh : z a+z b=0
    · left;rw [hh] at he;norm_num at he;linarith
    · right
      rw [he]
      have hi : (1:ℤ)≤|z a+z b| := by
        by_cases hz : 0≤z a+z b
        · rw [abs_of_nonneg hz];omega
        · rw [abs_of_neg (by omega)];omega
      exact_mod_cast hi
  have hc:=combined_transfer A B u v E hA hB hu hv hgap hN2 hEn hEu hEv hint
  rw [←hF] at hc
  have hD : 2*A*B+A+B+1=centralD j k := by
    dsimp [A,B,centralD]
    rw [Nat.cast_sub hkj.le]
    ring
  rw [hD] at hc
  have hEp:=predecessor_energy ha hb
  have hArg : (A+B+1)*(E+u+v+1)=((j:ℚ)+1)*energy z := by
    dsimp [A,B,E,u,v]
    rw [Nat.cast_sub hkj.le,hEp]
    ring
  have hArg2 : (A+B+1)*E=((j:ℚ)+1)*energy (predecessor z a b) := by
    dsimp [A,B,E]
    rw [Nat.cast_sub hkj.le]
    ring
  rw [hArg,hArg2] at hc
  exact ⟨F,hFn,weight_predecessor hk hkj hz ha hb,hc⟩

/-- Seven is a uniform band; the local unit-step restriction of one was not globally sharp. -/
theorem seven_band_bound (hk : 0<k) (hkj : k<j)
    (hcenter : j≤2*k+7 ∧ 2*k≤j+7)
    (z : Fin q→ℤ) (hsum : (∑ c,z c)=0) (hz : legal j k z) :
    cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z := by
  by_cases heq : j=2*k
  · exact central_cayley_bound hk hkj (by constructor <;> omega) z hsum hz
  have hD : 0<centralD j k := by unfold centralD;positivity
  have H : ∀ z : Fin q→ℤ,(∑ c,z c)=0 →
      (legal j k z → cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z) := by
    apply zero_sum_induction (fun z => legal j k z →
      cayley (centralD j k) (((j:ℚ)+1)*energy z)≤weight j k z)
    · intro _
      simp [energy,cayley,weight_zero hkj.le,ne_of_gt hD]
    · intro w a b hwSum ha hb ih hw
      have hp : legal j k (predecessor w a b) := predecessor_legal (by omega) (by omega) hw ha hb
      have hind:=ih hp
      obtain ⟨F,hFn,hFw,hc⟩:=local_combined hk hkj hcenter heq hwSum hw ha hb
      calc
        cayley (centralD j k) (((j:ℚ)+1)*energy w)≤
            F*cayley (centralD j k) (((j:ℚ)+1)*energy (predecessor w a b)) := hc
        _≤F*weight j k (predecessor w a b) := mul_le_mul_of_nonneg_left hind hFn
        _=weight j k w := hFw.symm
  exact H z hsum hz

#print axioms integer_square
#print axioms energy_coordinate
#print axioms energy_negative_coordinate
#print axioms residual_nonneg
#print axioms combined_transfer
#print axioms local_combined
#print axioms seven_band_bound
end WindmillSevenBand
