import PascalThreeResidues
import PascalThreeValuation
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem many_carries {L u v : ℕ} (hu:0<u) (hv:0<v) (hL:6*(u+v)≤L) (s t : ℕ) :
      L≤3*oneCarry L u v s t := by
  have pos:0<L := by omega
  have eq:=one_carry_exact L u v s t pos
  have u1:=Nat.le_of_dvd hu (Nat.gcd_dvd_right L u)
  have v1:=Nat.le_of_dvd hv (Nat.gcd_dvd_right L v)
  have w1:=Nat.le_of_dvd (by omega :0<u+v) (Nat.gcd_dvd_right L (u+v))
  have yr:=Nat.mod_lt (s+t) (Nat.gcd_pos_of_pos_left (u+v) pos)
  omega

def forcedBit (L x y : ℕ) := if L≤x%L+y%L then 1 else 0

def forced (L x y : ℕ) : ℕ→ℕ
  | 0 => 0
  | m+1 => forcedBit L x y + forced L (x/L) (y/L) m

theorem forced_le (L x y m : ℕ) : forced L x y m≤m := by
  induction m generalizing x y with
  | zero => rfl
  | succ m ih =>
    have h:=ih (x/L) (y/L)
    simp only [forced,forcedBit];split_ifs <;> omega

private theorem FB (L x y : ℕ) : forcedBit L x y ≤ 1 := by
  unfold forcedBit;split_ifs <;> omega

private theorem force_digit {L u v s t k r : ℕ} (_pos:0<L) :
   forcedBit L (u*(L*k+r)+s) (v*(L*k+r)+t) = forcedBit L (u*r+s) (v*r+t) := by
  have form (a b : ℕ) : a*(L*k+r)+b=L*(a*k)+(a*r+b) := by ring
  simp [forcedBit,form]

private theorem stepF {L : ℕ} (u v s t k r m : ℕ) (pos:0<L) :
   forced L (u*(L*k+r)+s) (v*(L*k+r)+t) (m+1) =
   forcedBit L (u*r+s) (v*r+t) + forced L (u*k+(u*r+s)/L) (v*k+(v*r+t)/L) m := by
  simp only [forced,force_digit pos]
  have form (a b : ℕ) : a*(L*k+r)+b=L*(a*k)+(a*r+b) := by ring
  simp only [form,Nat.mul_add_div pos]

private theorem blocksum (g : ℕ→ℕ) (D w : ℕ) :
  (∑ k∈range (D*w),g k)=∑ v∈range w, ∑ r∈range D,g (D*v+r) := by
  induction w with
  | zero=>simp
  | succ w ih=>rw [Nat.mul_succ,sum_range_add,ih,sum_range_succ (n:=w)]

private theorem digit_weight {L u v : ℕ} (hu:0<u) (hv:0<v) (hL:6*(u+v)≤L) (s t : ℕ) :
   3*(∑ k∈range L,2^(1-forcedBit L (u*k+s) (v*k+t)))≤5*L := by
  have count : (∑ k∈range L,(2^(1-forcedBit L (u*k+s) (v*k+t))+
                    forcedBit L (u*k+s) (v*k+t)))=2*L := by
    calc _=∑ _ ∈ range L,2 := by
           apply sum_congr rfl;intro k _;simp only [forcedBit];split_ifs <;> decide
         _=_ := by simp [Nat.mul_comm]
  rw [sum_add_distrib] at count
  have eq : oneCarry L u v s t=∑ k∈range L,forcedBit L (u*k+s) (v*k+t) := rfl
  have x:=many_carries hu hv hL s t
  rw [eq] at x;omega

theorem exp_moment {L u v : ℕ} (hu:0<u) (hv:0<v) (hL:6*(u+v)≤L) (s t m : ℕ) :
   3^m*(∑ k∈range (L^m), 2^(m-forced L (u*k+s) (v*k+t) m)) ≤ (5*L)^m := by
  have pos:0<L:=by omega
  induction m generalizing s t with
  | zero=>simp [forced]
  | succ m ih =>
    rw [pow_succ' L,blocksum,sum_comm,pow_succ' 3,pow_succ' (5*L)]
    have term (r k : ℕ) :
       2^(m+1-forced L (u*(L*k+r)+s) (v*(L*k+r)+t) (m+1))=
       2^(1-forcedBit L (u*r+s) (v*r+t))*2^(m-forced L (u*k+(u*r+s)/L) (v*k+(v*r+t)/L) m) := by
      rw [stepF u v s t k r m pos,←pow_add]
      have h0:=FB L (u*r+s) (v*r+t)
      have h1:=forced_le L (u*k+(u*r+s)/L) (v*k+(v*r+t)/L) m
      congr 1; omega
    simp_rw [term,←mul_sum]
    calc
      _=3*(∑ r∈range L,2^(1-forcedBit L (u*r+s) (v*r+t))*
         (3^m*∑ k∈range (L^m),2^(m-forced L (u*k+(u*r+s)/L) (v*k+(v*r+t)/L) m))) := by
            rw [mul_assoc];congr 1
            rw [mul_sum];apply sum_congr rfl;intro r _;ring
      _≤3*(∑ r∈range L,2^(1-forcedBit L (u*r+s) (v*r+t))*(5*L)^m) := by
            apply Nat.mul_le_mul_left;apply sum_le_sum;intro r _;exact Nat.mul_le_mul_left _ (ih _ _)
      _≤_ := by rw [←sum_mul,←mul_assoc];exact Nat.mul_le_mul_right _ (digit_weight hu hv hL s t)

private def atom (q x y : ℕ) := if 3^q≤x%(3^q)+y%(3^q) then 1 else 0
private theorem force_decom (L x y m : ℕ) :
  forced L x y m=∑ i∈range m,forcedBit L (x/L^i) (y/L^i) := by
  induction m generalizing x y with
  | zero => simp [forced]
  | succ m ih =>
    rw [forced,sum_range_succ',ih]
    simp only [pow_zero,Nat.div_one,pow_succ',Nat.div_div_eq_div_mul]
    omega

private theorem terminal_le_atom (z i x y : ℕ) :
  forcedBit (3^z) (x/(3^z)^i) (y/(3^z)^i)≤atom (z*(i+1)) x y := by
  let L:=3^z; let T:=L^i
  have power:3^(z*(i+1))=T*L := by rw [pow_mul,pow_succ]
  unfold forcedBit atom;rw [power,Nat.mod_mul,Nat.mod_mul]
  change (if L≤x/T%L+y/T%L then 1 else 0) ≤
    if T*L≤x%T+T*(x/T%L)+(y%T+T*(y/T%L)) then 1 else 0
  split_ifs with yes no <;> try omega
  have b:=Nat.mul_le_mul_left T yes
  rw [mul_add] at b;omega

private theorem additive_val (x y B : ℕ) (hn:x+y<3^B) (hB:0<B) :
 padicValNat 3 ((x+y).choose x) = ∑ q∈Ico 1 B,atom q x y := by
  have hb:Nat.log 3 (x+y)<B := by
    by_cases z:x+y=0
    · simpa [z] using hB
    · exact Nat.log_lt_of_lt_pow z hn
  rw [←Nat.factorization_def _ (by decide : Nat.Prime 3),Nat.factorization_choose (by decide) (by omega) hb,
      card_filter]
  simp [atom]

theorem forced_le_fixed_valuation {z : ℕ} (hz:0<z) (x y m : ℕ) :
    forced (3^z) x y m ≤ padicValNat 3 ((x+y).choose x) := by
  let B:=z*m+Nat.log 3 (x+y)+1
  have hn:x+y<3^B := (Nat.lt_pow_succ_log_self (by decide) _).trans_le
    (Nat.pow_le_pow_right (by decide) (by dsimp [B];omega))
  have sub : ((range m).image (fun i=>z*(i+1))) ⊆ Ico 1 B := by
    intro q h
    obtain ⟨i,hi,rfl⟩:=mem_image.mp h
    have ip:=mem_range.mp hi
    have right:=Nat.mul_le_mul_left z (show i+1≤m by omega)
    have positive : 0 < z * (i+1) := Nat.mul_pos hz (Nat.succ_pos i)
    dsimp [B];exact mem_Ico.mpr ⟨by omega,by omega⟩
  rw [force_decom,additive_val x y B hn (by dsimp [B];omega)]
  calc
    _ ≤ ∑ i∈range m,atom (z*(i+1)) x y := sum_le_sum (fun i _=>terminal_le_atom _ _ _ _)
    _ = ∑ q∈((range m).image (fun i=>z*(i+1))),atom q x y := by
      rw [sum_image (by intro i hi j hj h;have :=Nat.eq_of_mul_eq_mul_left hz h;omega)]
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg sub (fun _ _ _=>Nat.zero_le _)

theorem actual_lower_tail {z u v : ℕ} (hz:0<z) (hu:0<u) (hv:0<v) (hL:6*(u+v)≤3^z)
    (s t m d : ℕ) (hd:d≤m) :
  3^m * 2^(m-d) * ((range ((3^z)^m)).filter (fun k=>
    padicValNat 3 (((u*k+s)+(v*k+t)).choose (u*k+s))≤d)).card ≤ (5*3^z)^m := by
  let L:=3^z
  let S:=(range (L^m)).filter (fun k=>padicValNat 3 (((u*k+s)+(v*k+t)).choose (u*k+s))≤d)
  have incl:S⊆range (L^m):=filter_subset _ _
  have lhs : 2^(m-d)*S.card≤∑ k∈range (L^m),2^(m-forced L (u*k+s) (v*k+t) m) := by
    calc
      _ = ∑ _∈S,2^(m-d) := by simp [Nat.mul_comm]
      _ ≤ ∑ k∈S,2^(m-forced L (u*k+s) (v*k+t) m) := by
        apply sum_le_sum;intro k hk
        have elig:=(mem_filter.mp hk).2
        have z0:=forced_le_fixed_valuation hz (u*k+s) (v*k+t) m
        exact Nat.pow_le_pow_right (by decide) (by dsimp [L] at *;omega)
      _ ≤ _ := sum_le_sum_of_subset_of_nonneg incl (fun _ _ _=>Nat.zero_le _)
  rw [Nat.mul_assoc]
  exact (Nat.mul_le_mul_left (3^m) lhs).trans (exp_moment hu hv hL s t m)

#print axioms forced_le_fixed_valuation
#print axioms actual_lower_tail

#print axioms many_carries
#print axioms exp_moment
end Windmill.ThreeColors