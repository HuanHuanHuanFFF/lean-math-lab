import PascalThreeRays
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem reindex (L a e : ℕ) (p : 0<L) (unit:L.Coprime a) :
    (∑ k∈range L,(a*k+e)%L)=∑ k∈range L,k := by
  let fn (i : Fin L) : Fin L := ⟨(a*i.val+e)%L,Nat.mod_lt _ p⟩
  have h : Function.Injective fn := by
    intro i j h
    have x : a*i.val+e ≡ a*j.val+e [MOD L] := congrArg Fin.val h
    have y:=Nat.ModEq.cancel_left_of_coprime unit (Nat.ModEq.add_right_cancel' e x)
    apply Fin.ext
    change i.val%L=j.val%L at y
    simpa [Nat.mod_eq_of_lt i.isLt,Nat.mod_eq_of_lt j.isLt] using y
  let E : Fin L ≃ Fin L := Equiv.ofBijective fn ⟨h,Finite.surjective_of_injective h⟩
  have r:=E.sum_comp (fun v : Fin L => v.val)
  change (∑ i : Fin L,(a*i.val+e)%L)=∑ i : Fin L,i.val at r
  rw [←Fin.sum_univ_eq_sum_range (fun k => (a*k+e)%L),←Fin.sum_univ_eq_sum_range (fun k=>k) L]
  exact r

private theorem repblocks (f : ℕ→ℕ) (D w : ℕ) :
  (∑ k∈range (D*w),f k)=∑ v∈range w, ∑ r∈range D,f (D*v+r) := by
  induction w with
  | zero => simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

/-- Finite residue sum on a line. Auxiliary elementary counting identity. -/
theorem ray_residue_sum (L a e : ℕ) (p:0<L) :
   2*(∑ k∈range L,(a*k+e)%L)=L*(2*(e%(L.gcd a))+(L-L.gcd a)) := by
  let g:=L.gcd a
  let d:=L/g
  let u:=a/g
  have gp:0<g:=Nat.gcd_pos_of_pos_left a p
  have D : d*g=L := Nat.div_mul_cancel (Nat.gcd_dvd_left ..)
  have A : g*u=a := by rw [Nat.mul_comm];exact Nat.div_mul_cancel (Nat.gcd_dvd_right ..)
  have dp:0<d := Nat.div_pos (Nat.le_of_dvd p (Nat.gcd_dvd_left ..)) gp
  have unit:d.Coprime u:=Nat.coprime_div_gcd_div_gcd gp
  have factor (k : ℕ) : (a*k+e)%L=e%g+g*((u*k+e/g)%d) := by
    have eq : a*k+e=g*(u*k)+e := by rw [←A];ring
    rw [←D,Nat.mul_comm d g,Nat.mod_mul,eq,Nat.mul_add_mod_self_left,Nat.mul_add_div gp]
  have sumrep : (∑ k∈range L,(u*k+e/g)%d)=g*(∑ k∈range d,k) := by
    rw [←D,repblocks]
    have inside (v r : ℕ) : (u*(d*v+r)+e/g)%d=(u*r+e/g)%d := by
      rw [show u*(d*v+r)+e/g=d*(u*v)+(u*r+e/g) by ring,Nat.mul_add_mod_self_left]
    simp_rw [inside,reindex d u (e/g) dp unit]
    simp
  change 2*(∑ k∈range L,(a*k+e)%L)=L*(2*(e%g)+(L-g))
  simp_rw [factor,sum_add_distrib,←mul_sum,sumrep,sum_const,card_range,nsmul_eq_mul]
  have id:=sum_range_id_mul_two d
  have lm : L-g=(d-1)*g := by rw [←D,Nat.sub_mul];simp
  rw [lm,←D]
  change 2*(d*g*(e%g)+g*(g*(∑ k∈range d,k)))=_
  calc
    _=d*g*(2*(e%g))+g*g*((∑ k∈range d,k)*2) := by ring
    _=_ := by rw [id];ring

/-- Number of terminal carries for TWO pieces of coordinates j and n-j,
in a fixed block of length L. -/
def oneCarry (L a b s t : ℕ) :=
  ∑ k∈range L, if L≤(a*k+s)%L+(b*k+t)%L then 1 else 0

theorem one_carry_exact (L a b s t : ℕ) (p:0<L) :
  2*oneCarry L a b s t+L.gcd a+L.gcd b+2*((s+t)%(L.gcd (a+b))) =
  L+L.gcd (a+b)+2*(s%(L.gcd a))+2*(t%(L.gcd b)) := by
  have identity (k : ℕ) :
      L*(if L≤(a*k+s)%L+(b*k+t)%L then 1 else 0)+((a+b)*k+(s+t))%L=
      (a*k+s)%L+(b*k+t)%L := by
    have A:=Nat.mod_lt (a*k+s) p; have B:=Nat.mod_lt (b*k+t) p
    rw [show (a+b)*k+(s+t)=(a*k+s)+(b*k+t) by ring,Nat.add_mod (a*k+s) (b*k+t) L]
    split_ifs with j
    · rw [Nat.mod_eq_sub_mod j,Nat.mod_eq_of_lt (by omega)];omega
    · rw [Nat.mod_eq_of_lt (by omega)];simp
  have eq := sum_congr (s₁:=range L) rfl (fun k _ => identity k)
  simp only [sum_add_distrib,←mul_sum] at eq
  change L*oneCarry L a b s t+_=_ at eq
  have A:=ray_residue_sum L a s p
  have B:=ray_residue_sum L b t p
  have C:=ray_residue_sum L (a+b) (s+t) p
  have ga:=Nat.le_of_dvd p (Nat.gcd_dvd_left L a)
  have gb:=Nat.le_of_dvd p (Nat.gcd_dvd_left L b)
  have gc:=Nat.le_of_dvd p (Nat.gcd_dvd_left L (a+b))
  apply Nat.eq_of_mul_eq_mul_left p
  have g1: L*((L-L.gcd a)+L.gcd a)=L*L := by congr 1;omega
  have g2: L*((L-L.gcd b)+L.gcd b)=L*L := by congr 1;omega
  have g3: L*((L-L.gcd (a+b))+L.gcd (a+b))=L*L := by congr 1;omega
  nlinarith

#print axioms ray_residue_sum
#print axioms one_carry_exact
end Windmill.ThreeColors