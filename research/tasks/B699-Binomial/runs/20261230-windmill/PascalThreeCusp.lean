import PascalThreePacking
import Mathlib.Data.Nat.Log
import Mathlib.Data.Finset.Lattice.Union
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

private theorem grid_power (N T s d : ℕ) (hT : T≤N) (hs : s≤T) (hd : 3^s≤d) :
    (grid (3^N) (3^T) d).card ≤ 3^(N-T)*6^(T-s) := by
  have h:=grid_rect_bound (3^(N-T)) (T-s) s d hd
  have u : T-s+s=T := by omega
  have v : T-s+(N-T)+s=N := by omega
  simpa only [←pow_add,u,v] using h

def scaleBand (N T s : ℕ) := (Ico (3^s) (3^(s+1))).biUnion (grid (3^N) (3^T))

private theorem band_bound (N T s : ℕ) (hT:T≤N) (hs:s≤T) :
    (scaleBand N T s).card ≤ 2*3^N*2^(T-s) := by
  calc
    _ ≤ ∑ d ∈ Ico (3^s) (3^(s+1)), (grid (3^N) (3^T) d).card := card_biUnion_le
    _ ≤ ∑ d ∈ Ico (3^s) (3^(s+1)), 3^(N-T)*6^(T-s) :=
      sum_le_sum fun d hd => grid_power N T s d hT hs (mem_Ico.mp hd).1
    _ = _ := by
      rw [sum_const,Nat.card_Ico,nsmul_eq_mul,pow_succ',
          show 3*3^s-3^s=2*3^s by omega,show 6=3*2 by decide,mul_pow]
      have h : 3^s*3^(N-T)*3^(T-s)=3^N := by
        rw [←pow_add,←pow_add,show s+(N-T)+(T-s)=N by omega]
      calc
        _ = 2*(3^s*3^(N-T)*3^(T-s))*2^(T-s) := by norm_cast; ring
        _ = _ := by rw [h]

private theorem geo_two (a : ℕ) : (∑ i ∈ range a,2^i)+1=2^a := by
  induction a with
  | zero => simp
  | succ a ih => rw [sum_range_succ,pow_succ']; omega
private theorem geo_four (a : ℕ) : (∑ i ∈ range a,4^i)≤4^a := by
  induction a with
  | zero => simp
  | succ a ih => rw [sum_range_succ,pow_succ']; omega

private theorem reverse_two (T l : ℕ) (_hl:l≤T) :
    (∑ s ∈ Ico l (T+1),2^(T-s))+1=2^(T+1-l) := by
  rw [sum_Ico_eq_sum_range]
  have eq : (∑ m ∈ range (T+1-l), 2^(T-(l+m))) =
              ∑ m ∈ range (T+1-l),2^m := by
    rw [←sum_range_reflect (fun m : ℕ => 2^m) (T+1-l)]
    apply sum_congr rfl
    intro m hm
    have hm' := mem_range.mp hm
    congr 1; omega
  rw [eq,geo_two]

def bandTail (N T l : ℕ) :=
    (Ico l (T+1)).biUnion (fun s => scaleBand N T s)

private theorem tail_bound (N T l : ℕ) (hT:T≤N) (hl:l≤T) :
    (bandTail N T l).card ≤ 2*3^N*2^(T+1-l) := by
  calc
    _ ≤ ∑ s ∈ Ico l (T+1), (scaleBand N T s).card := card_biUnion_le
    _ ≤ ∑ s ∈ Ico l (T+1), 2*3^N*2^(T-s) :=
      sum_le_sum fun s h => band_bound N T s hT (by have := (mem_Ico.mp h).2;omega)
    _ ≤ _ := by
      rw [←mul_sum]
      exact Nat.mul_le_mul_left _ (by have := reverse_two T l hl; omega)

-- Deliberately keep the predicate on the original coordinates, rather than
-- defining it by the covering family used in the proof.
def thin (H : ℕ) : Finset (ℕ × ℕ) :=
    ((range H) ×ˢ (range H)).filter fun p =>
      0<p.2 ∧ nz p.1 p.2 ≠ 0 ∧ p.2 ≤ 2*(Nat.gcd p.1 p.2)^3

private theorem band_exponent {j d : ℕ} (hj:0<j) (_hd:0<d) (c:j≤2*d^3) :
    Nat.log 3 j/3-1 ≤ Nat.log 3 d := by
  let r := Nat.log 3 j/3
  let s := Nat.log 3 d
  change r-1≤s
  by_contra! h
  have a : 3^(3*r) ≤ j := Nat.pow_le_of_le_log (by omega) (by dsimp [r];omega)
  have b : d<3^(s+1) := Nat.lt_pow_succ_log_self (by decide) _
  have z : d^3 < 3^(3*(s+1)) := by
    have e := Nat.pow_lt_pow_left b (by decide : 3≠0)
    rwa [←pow_mul,Nat.mul_comm (s+1)] at e
  have v : 3^(3*(s+1)+3) ≤ 3^(3*r) := Nat.pow_le_pow_right (by decide) (by omega)
  rw [pow_add] at v
  have pos := pow_pos (by decide : 0<3) (3*(s+1))
  norm_num1 at v
  omega

private theorem cover (m : ℕ) :
    thin (3^(3*m)) ⊆ (range m).biUnion (fun r => bandTail (3*m) (3*(r+1)) (r-1)) := by
  intro p hp
  simp only [thin,mem_filter,mem_product,mem_range] at hp
  obtain ⟨⟨hx,hy⟩,hj,hcol,hcut⟩:=hp
  let d := Nat.gcd p.1 p.2
  let r := Nat.log 3 p.2/3
  let s := Nat.log 3 d
  have hdp : 0<d := Nat.gcd_pos_of_pos_right _ hj
  have xdv : d∣p.1 := Nat.gcd_dvd_left _ _
  have ydv : d∣p.2 := Nat.gcd_dvd_right _ _
  have jlog : Nat.log 3 p.2<3*m := Nat.log_lt_of_lt_pow (by omega) hy
  have rlt : r<m := by dsimp [r];omega
  have bnd : p.2<3^(3*(r+1)) := by
    apply (Nat.lt_pow_succ_log_self (by decide : 1<3) p.2).trans_le
    exact Nat.pow_le_pow_right (by decide) (by dsimp [r];omega)
  have sHi : s<3*(r+1) := Nat.log_lt_of_lt_pow (by omega) ((Nat.le_of_dvd hj ydv).trans_lt bnd)
  have sLo : r-1≤s := band_exponent hj hdp hcut
  refine mem_biUnion.mpr ⟨r,mem_range.mpr rlt,?_⟩
  refine mem_biUnion.mpr ⟨s,mem_Ico.mpr ⟨sLo,by omega⟩,?_⟩
  refine mem_biUnion.mpr ⟨d,mem_Ico.mpr ⟨Nat.pow_log_le_self _ (by omega),
                       Nat.lt_pow_succ_log_self (by decide) _⟩,?_⟩
  exact mem_filter.mpr ⟨mem_product.mpr ⟨mem_range.mpr hx,mem_range.mpr bnd⟩,hcol,xdv,ydv⟩

/-- A uniform effective bound on the number of fixed-3 nonzero Pascal cells in
the ORIGINAL coordinate cusp j <= 2*gcd(n,j)^3. Heights H=27^m suffice for
the asymptotic O(H^(log_27 108)) at all heights by monotonicity.
No assumption about which cells in the cover are disjoint. -/
theorem effective_cusp_packing (m : ℕ) : (thin (3^(3*m))).card ≤ 64*108^m := by
  calc
    _ ≤ _ := Finset.card_le_card (cover m)
    _ ≤ ∑ r ∈ range m,(bandTail (3*m) (3*(r+1)) (r-1)).card := card_biUnion_le
    _ ≤ ∑ r ∈ range m,64*3^(3*m)*4^r := by
      apply sum_le_sum;intro r hr
      have rm:=mem_range.mp hr
      apply (tail_bound (3*m) (3*(r+1)) (r-1) (by omega) (by omega)).trans
      have e : 3*(r+1)+1-(r-1)≤2*r+5 := by omega
      have bnd := Nat.pow_le_pow_right (n:=2) (by decide) e
      have eq : 2^(2*r+5)=32*4^r := by rw [pow_add,pow_mul];norm_num;ring
      rw [eq] at bnd
      calc
        _ ≤ 2*3^(3*m)*(32*4^r) := Nat.mul_le_mul_left _ bnd
        _ = _ := by ring
    _ ≤ _ := by
      rw [←mul_sum]
      calc
        _ ≤ 64*3^(3*m)*4^m := Nat.mul_le_mul_left _ (geo_four m)
        _ = 64*108^m := by rw [pow_mul, Nat.mul_assoc, ←mul_pow];norm_num

/-- Actual eligible-row, nonzero-column intersection with the two previously
published coordinate exclusions, including both original legal cutoffs. -/
def missedBox (H : ℕ) : Finset (ℕ × ℕ) :=
  ((range H) ×ˢ (range H)).filter fun p =>
      4≤p.2 ∧ 2*p.2≤p.1 ∧ p.1.choose 3%3=0 ∧ nz p.1 p.2 ≠ 0 ∧
      (3*p.2≤(Nat.gcd p.1 p.2)^3 ∨ 3*p.1≤10*(Nat.gcd p.1 p.2)^3)

theorem actual_box_packing (m : ℕ) : (missedBox (3^(3*m))).card ≤ 64*108^m := by
  apply le_trans (Finset.card_le_card ?_) (effective_cusp_packing m)
  intro p hp
  obtain ⟨mem,jb,hj,_,hc,cut⟩ := mem_filter.mp hp
  exact mem_filter.mpr ⟨mem,by omega,hc,by rcases cut with t|t <;> omega⟩

#print axioms actual_box_packing
#print axioms effective_cusp_packing
end Windmill.ThreeColors