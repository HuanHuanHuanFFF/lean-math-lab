import PascalThreeTail
set_option autoImplicit false
open Finset
open scoped BigOperators
namespace Windmill.ThreeColors

theorem tail_classes {L : ℕ} (q r j : ℕ) (hL:0<L) (hr:r<L) (hj:j<L) :
 (if (2*j+(L*q+r))%L<j then padicValNat 3 ((2*j+(L*q+r))/L) else 0) =
 (if (L-r+1)/2≤j ∧ j<L-r then padicValNat 3 (q+1) else 0) +
 (if (2*L-r+1)/2≤j then padicValNat 3 (q+2) else 0) := by
  have form : 2*j+(L*q+r)=L*q+(2*j+r) := by omega
  rw [form,Nat.mul_add_mod_self_left,Nat.mul_add_div hL]
  by_cases z : 2*j+r<L
  · rw [Nat.mod_eq_of_lt z,Nat.div_eq_of_lt z]
    split_ifs <;> omega
  by_cases one : 2*j+r<2*L
  · have eq : (2*j+r)/L=1 := Nat.div_eq_of_lt_le (by omega) (by omega)
    rw [eq,Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)]
    split_ifs <;> omega
  · have eq : (2*j+r)/L=2 := Nat.div_eq_of_lt_le (by omega) (by omega)
    rw [eq,Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)]
    split_ifs <;> omega

theorem sum_tail_classes {L : ℕ} (q r : ℕ) (hL:0<L) (hr:r<L) :
   (∑ j ∈ range L, if (2*j+(L*q+r))%L<j then padicValNat 3 ((2*j+(L*q+r))/L) else 0) =
   ((L-r)/2)*padicValNat 3 (q+1) + (r/2)*padicValNat 3 (q+2) := by
  rw [sum_congr rfl fun j hj => tail_classes q r j hL hr (mem_range.mp hj),sum_add_distrib]
  have I : ((range L).filter fun j => (L-r+1)/2≤j ∧ j<L-r)=Ico ((L-r+1)/2) (L-r) := by
    ext t;simp;omega
  have J : ((range L).filter fun j => (2*L-r+1)/2≤j)=Ico ((2*L-r+1)/2) L := by
    ext t;simp;omega
  rw [←sum_filter,←sum_filter,I,J,sum_const,sum_const,Nat.card_Ico,Nat.card_Ico]
  simp only [nsmul_eq_mul]
  have a : L-r-(L-r+1)/2=(L-r)/2 := by omega
  have b : L-(2*L-r+1)/2=r/2 := by omega
  rw [a,b];rfl

private theorem in_paths (l : List Bool) (m : ℕ) : l ∈ paths m ↔ l.length=m := by
  induction m generalizing l with
  | zero => simp [paths]
  | succ m ih =>
    cases l with
    | nil => simp [paths]
    | cons t l => cases t <;> simp [paths,ih]

theorem low_test (f : ℕ → ℕ) (a e m : ℕ) (ha:a%3=2) (b : Bool) :
    (∑ j ∈ range (3^m), f (lowCount (a*j+e) j b m)) =
    ∑ l ∈ paths m, f (l.count true)*weight b l := by
  calc
    _ = ∑ j ∈ range (3^m), ∑ l ∈ paths m,
       f (l.count true) * matchPath (a*j+e) j b l := by
      apply sum_congr rfl;intro j _
      let n:=a*j+e
      let P:=actual n j b m
      have lengthP : P.length=m := actual_length ..
      rw [sum_eq_single P]
      · change f (lowCount n j b m)=f (P.count true)*matchPath n j b P
        rw [show matchPath n j b P=1 from actual_match ..,mul_one,←actual_count n j b m]
      · intro l hl ne
        have len := (in_paths l m).1 hl
        rw [match_actual,len,if_neg (show actual (a*j+e) j b m≠l from Ne.symm ne),mul_zero]
      · intro h;exact (h ((in_paths P m).2 lengthP)).elim
    _ = _ := by
      rw [sum_comm]
      apply sum_congr rfl;intro l hl
      rw [←mul_sum,←(in_paths _ _).1 hl, affine_path_law _ _ ha]

def hist (m e k : ℕ) :=
   ((range (3^m)).filter fun j => padicValNat 3 ((2*j+e).choose j)=k).card
def total (m e : ℕ) := ∑ j ∈ range (3^m),padicValNat 3 ((2*j+e).choose j)
def excess (L q r : ℕ) :=
   ((L-r)/2)*padicValNat 3 (q+1) + (r/2)*padicValNat 3 (q+2)

theorem shift_total (m q r : ℕ) (hr:r<3^m) :
   total m (3^m*q+r) = total m 0 + excess (3^m) q r := by
  let L:=3^m
  have V (e : ℕ) (j : ℕ) (hj:j∈range L) := val_tail (show j≤2*j+e by omega) (mem_range.mp hj)
  have nsum (e : ℕ) : (∑ j ∈ range L,lowCount (2*j+e) j false m)=
      ∑ l ∈ paths m,l.count true * weight false l := low_test id _ _ _ (by decide) _
  have baseline : total m 0=∑ j ∈ range L,lowCount (2*j+0) j false m := by
    unfold total;apply sum_congr rfl;intro j hj
    apply val_low (by omega)
    rw [pow_succ'];have := mem_range.mp hj;omega
  change (∑ j ∈ range L,padicValNat 3 ((2*j+(L*q+r)).choose j))=_ 
  rw [sum_congr rfl (V _),sum_add_distrib,sum_tail_classes _ _ (pow_pos (by decide) _) hr,
    baseline,nsum,nsum];rfl

private theorem expand (f : ℕ→ℕ) (L T : ℕ) (h : ∀ j∈range L,f j<T) :
  (∑ j∈range L,f j)=∑ k∈range T,k*((range L).filter fun j => f j=k).card := by
  calc
    _ = ∑ j ∈ range L, ∑ k∈range T,if f j=k then k else 0 := by
      apply sum_congr rfl;intro j hj
      rw [sum_eq_single (f j)]
      · simp
      · intro k _ ne;simp [Ne.symm ne]
      · intro notin;exact (notin (mem_range.mpr (h j hj))).elim
    _ = _ := by
      rw [sum_comm];apply sum_congr rfl;intro k _
      rw [←sum_filter,sum_const,nsmul_eq_mul,Nat.mul_comm];rfl

theorem eq_hist_eq_total {m e : ℕ} (he : ∀ k, hist m e k=hist m 0 k) :
   total m e=total m 0 := by
  let L:=3^m
  let f (e j : ℕ):=padicValNat 3 ((2*j+e).choose j)
  let T:=total m e+total m 0+1
  have bound (s j : ℕ) (hj:j∈range L) : f s j≤ total m s :=
    single_le_sum (s:=range L) (f:=fun j=>f s j) (fun _ _ => Nat.zero_le _) hj
  have A:=expand (f e) L T (fun j hj=>by have :=bound e j hj; dsimp [T];omega)
  have B:=expand (f 0) L T (fun j hj=>by have :=bound 0 j hj;dsimp [T];omega)
  change total m e=∑ k∈range T,k*hist m e k at A
  change total m 0=∑ k∈range T,k*hist m 0 k at B
  rw [A,B];simp_rw [he]

private theorem fixed3_zero (x : ℕ) (hx:0<x) : padicValNat 3 x=0 ↔ x%3≠0 := by
  have h:=Nat.Prime.pow_dvd_iff_le_factorization (p:=3) (by decide) (n:=x) (k:=1) (by omega)
  rw [pow_one,Nat.factorization_def _ (by decide : Nat.Prime 3),Nat.dvd_iff_mod_eq_zero] at h
  omega

theorem excess_zero {L q r : ℕ} (hL:1<L) (hr:r<L) : excess L q r=0 ↔
  (q%3=0 ∨ q%3=1 ∧ r≤1 ∨ q%3=2 ∧ r=L-1) := by
  simp only [excess,Nat.add_eq_zero_iff,Nat.mul_eq_zero,fixed3_zero _ (by omega : 0<q+1),
    fixed3_zero _ (by omega : 0<q+2)]
  omega

theorem eq_hist_iff_excess {m q r : ℕ} (hr:r<3^m) :
  (∀ k,hist m (3^m*q+r) k=hist m 0 k) ↔ excess (3^m) q r=0 := by
  constructor
  · intro he
    have h:=eq_hist_eq_total he
    rw [shift_total m q r hr] at h;omega
  · intro hz
    let L:=3^m
    let e:=L*q+r
    have corrections : ∀ j∈range L,(if (2*j+e)%L<j then padicValNat 3 ((2*j+e)/L) else 0)=0 := by
      apply (Finset.sum_eq_zero_iff).mp
      exact (sum_tail_classes q r (pow_pos (by decide) _) hr).trans hz
    have clean (j : ℕ) (hj:j∈range L) : padicValNat 3 ((2*j+e).choose j)=lowCount (2*j+e) j false m := by
      rw [val_tail (show j≤2*j+e by omega) (mem_range.mp hj)]
      change _+ (if (2*j+e)%L<j then padicValNat 3 ((2*j+e)/L) else 0)=_
      rw [corrections j hj,add_zero]
    have zero (j : ℕ) (hj:j∈range L) : padicValNat 3 ((2*j+0).choose j)=lowCount (2*j+0) j false m := by
      apply val_low (by omega)
      rw [pow_succ'];have lt:=mem_range.mp hj;dsimp [L] at lt;omega
    intro k;unfold hist
    rw [card_filter,card_filter]
    let f(v : ℕ):ℕ:=if v=k then 1 else 0
    change (∑ j ∈ range L,f (padicValNat 3 ((2*j+e).choose j)))=
           ∑ j ∈ range L,f (padicValNat 3 ((2*j+0).choose j))
    rw [sum_congr rfl (fun j hj=>congrArg f (clean j hj)),sum_congr (s₁:=range L)
       (f:=fun j=>f (padicValNat 3 ((2*j+0).choose j))) rfl (fun j hj=>congrArg f (zero j hj))]
    exact (low_test f 2 e m (by decide) false).trans (low_test f 2 0 m (by decide) false).symm

theorem shifted_histogram_classification (m e : ℕ) (hm:0<m) :
  (∀ k,hist m e k=hist m 0 k) ↔
    e%(3*3^m)≤3^m+1 ∨ e%(3*3^m)=3*3^m-1 := by
  let L:=3^m
  let q:=e/L
  let r:=e%L
  have big:1<L:= Nat.one_lt_pow (by omega) (by decide)
  have hr:r<L:=Nat.mod_lt _ (by omega)
  have decom : L*q+r=e := by dsimp [q,r];exact Nat.div_add_mod e L
  have rem : e%(3*L)=L*(q%3)+r := by
    rw [Nat.mul_comm 3 L,Nat.mod_mul]
    dsimp [q,r];omega
  have cls: (q%3=0 ∨ q%3=1 ∧ r≤1 ∨ q%3=2 ∧ r=L-1) ↔
      L*(q%3)+r≤L+1 ∨ L*(q%3)+r=3*L-1 := by
    have c:q%3=0 ∨ q%3=1 ∨ q%3=2 := by omega
    rcases c with h|h|h <;> rw [h] <;> simp <;> omega
  change _ ↔ e%(3*L)≤L+1 ∨ e%(3*L)=3*L-1
  rw [rem,←cls,←excess_zero big hr,←eq_hist_iff_excess hr, decom]

#print axioms shifted_histogram_classification
#print axioms shift_total
#print axioms tail_classes
#print axioms sum_tail_classes
end Windmill.ThreeColors