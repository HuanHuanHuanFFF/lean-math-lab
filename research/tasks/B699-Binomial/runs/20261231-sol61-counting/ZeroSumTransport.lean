import SharpExchangePotential
import Mathlib.Data.Fintype.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise

namespace WindmillZeroSumTransport
open Finset

variable {q : ℕ}

def predecessor (z : Fin q→ℤ) (a b : Fin q) : Fin q→ℤ :=
  Function.update (Function.update z a (z a-1)) b (z b+1)

def mass (z : Fin q→ℤ) : ℤ := ∑ a, max (z a) 0

def rank (z : Fin q→ℤ) : ℕ := (mass z).toNat

theorem sum_replace {R : Type*} [AddCommGroup R] (f : Fin q→R) (a : Fin q) (v : R) :
    (∑ c,Function.update f a v c) = (∑ c,f c)+v-f a := by
  classical
  have he : Function.update f a v = fun c => f c+if c=a then v-f a else 0 := by
    funext c
    by_cases hc : c=a
    · subst c; simp
    · simp [hc]
  rw [he,Finset.sum_add_distrib]
  simp [add_sub_assoc]

theorem map_update {R : Type*} (F : ℤ→R) (z : Fin q→ℤ) (a : Fin q) (v : ℤ) :
    (fun c => F (Function.update z a v c))=Function.update (fun c => F (z c)) a (F v) := by
  funext c
  by_cases hc : c=a <;> simp [hc]

theorem sum_map_replace {R : Type*} [AddCommGroup R] (F : ℤ→R)
    (z : Fin q→ℤ) (a : Fin q) (v : ℤ) :
    (∑ c,F (Function.update z a v c))=(∑ c,F (z c))+F v-F (z a) := by
  exact (congrArg (fun f : Fin q→R => ∑ c,f c) (map_update F z a v)).trans
    (sum_replace (fun c => F (z c)) a (F v))

theorem predecessor_sum {z : Fin q→ℤ} {a b : Fin q} (ha : 0<z a) (hb : z b<0) :
    (∑ c,predecessor z a b c) = ∑ c,z c := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  unfold predecessor
  rw [sum_replace,sum_replace]
  simp only [Function.update_of_ne hab]
  ring

theorem mass_nonneg (z : Fin q→ℤ) : 0≤mass z := by
  exact Finset.sum_nonneg (fun a _ => le_max_right (z a) 0)

theorem predecessor_mass {z : Fin q→ℤ} {a b : Fin q} (ha : 0<z a) (hb : z b<0) :
    mass (predecessor z a b)=mass z-1 := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  unfold mass predecessor
  have h1 := sum_map_replace (fun x : ℤ => max x 0) (Function.update z a (z a-1)) b (z b+1)
  have h2 := sum_map_replace (fun x : ℤ => max x 0) z a (z a-1)
  rw [h1,h2]
  simp only [Function.update_of_ne hab]
  rw [max_eq_left (show 0≤z a by omega),max_eq_left (show 0≤z a-1 by omega),
    max_eq_right (show z b≤0 by omega),max_eq_right (show z b+1≤0 by omega)]
  ring

theorem predecessor_rank_lt {z : Fin q→ℤ} {a b : Fin q} (ha : 0<z a) (hb : z b<0) :
    rank (predecessor z a b)<rank z := by
  have hm := predecessor_mass ha hb
  have hp := mass_nonneg (predecessor z a b)
  unfold rank
  omega

theorem positive_negative {z : Fin q→ℤ} (hsum : (∑ c,z c)=0) (hz : z≠0) :
    ∃ a b, 0<z a ∧ z b<0 := by
  have hpos : ∃ a,0<z a := by
    by_contra! h
    have hn (a : Fin q) : -z a≤(∑ c,-z c) :=
      Finset.single_le_sum (s:=univ) (f:=fun c => -z c) (fun c _ => neg_nonneg.mpr (h c)) (mem_univ a)
    have he : (∑ c,-z c)=0 := by rw [Finset.sum_neg_distrib,hsum]; simp
    apply hz
    funext a
    have := hn a
    rw [he] at this
    have := h a
    simp only [Pi.zero_apply]
    omega
  obtain ⟨a,ha⟩ := hpos
  have hneg : ∃ b,z b<0 := by
    by_contra! h
    have hle : z a≤(∑ c,z c) := Finset.single_le_sum (fun c _ => h c) (mem_univ a)
    rw [hsum] at hle
    omega
  obtain ⟨b,hb⟩ := hneg
  exact ⟨a,b,ha,hb⟩

/-- Constructive induction along finite positive-to-negative transport paths. -/
theorem zero_sum_induction (P : (Fin q→ℤ)→Prop) (hzero : P 0)
    (hstep : ∀ (z : Fin q→ℤ) (a b : Fin q), (∑ c,z c)=0 →
      0<z a → z b<0 → P (predecessor z a b) → P z) :
    ∀ z, (∑ c,z c)=0 → P z := by
  have H : ∀ m z, rank z=m → (∑ c,z c)=0 → P z := by
    intro m
    induction m using Nat.strong_induction_on with
    | h m ih =>
      intro z hm hs
      by_cases hz : z=0
      · subst z; exact hzero
      · obtain ⟨a,b,ha,hb⟩ := positive_negative hs hz
        have hr := predecessor_rank_lt ha hb
        have hp := ih (rank (predecessor z a b)) (by omega)
          (predecessor z a b) rfl ((predecessor_sum ha hb).trans hs)
        exact hstep z a b hs ha hb hp
  intro z hs
  exact H (rank z) z rfl hs

def energy (z : Fin q→ℤ) : ℚ := (∑ a,(z a:ℚ)^2)/2

theorem energy_nonneg (z : Fin q→ℤ) : 0≤energy z := by
  unfold energy
  exact div_nonneg (Finset.sum_nonneg (fun _ _ => sq_nonneg _)) (by norm_num)

/-- The global squared norm changes by the local transport cost. -/
theorem predecessor_energy {z : Fin q→ℤ} {a b : Fin q} (ha : 0<z a) (hb : z b<0) :
    energy z=energy (predecessor z a b)+(z a:ℚ)-(z b:ℚ)-1 := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  have h1 := sum_map_replace (fun x : ℤ => (x:ℚ)^2) (Function.update z a (z a-1)) b (z b+1)
  have h2 := sum_map_replace (fun x : ℤ => (x:ℚ)^2) z a (z a-1)
  unfold energy predecessor
  rw [h1,h2]
  simp only [Function.update_of_ne hab]
  push_cast
  ring

/-- Moving each changed coordinate toward zero preserves any interval containing zero. -/
theorem predecessor_legal {z : Fin q→ℤ} {a b : Fin q} {lo hi : ℤ}
    (hlo : lo≤0) (hhi : 0≤hi) (hz : ∀ c,lo≤z c ∧ z c≤hi)
    (ha : 0<z a) (hb : z b<0) :
    ∀ c,lo≤predecessor z a b c ∧ predecessor z a b c≤hi := by
  have hab : a≠b := by intro h; rw [h] at ha; omega
  intro c
  have hc := hz c
  by_cases hcb : c=b
  · subst c
    simp only [predecessor,Function.update_self]
    have := hz b
    omega
  · by_cases hca : c=a
    · subst c
      simp only [predecessor,Function.update_of_ne hab,Function.update_self]
      have := hz a
      omega
    · simpa [predecessor,hcb,hca] using hc

#print axioms predecessor_sum
#print axioms predecessor_mass
#print axioms predecessor_rank_lt
#print axioms positive_negative
#print axioms zero_sum_induction
#print axioms predecessor_energy
#print axioms predecessor_legal
end WindmillZeroSumTransport
