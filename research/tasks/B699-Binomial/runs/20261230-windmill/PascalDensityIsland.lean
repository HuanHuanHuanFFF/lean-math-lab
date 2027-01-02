import SparsePascalSurvival
set_option autoImplicit false
open Finset
namespace Windmill.PascalIsland
def bad (Q n : ℕ) : Finset ℕ := (range (n+1)).filter (fun j=>Q∣n.choose j)
def col (Q t:ℕ) := Q*t+(Q-1)
private theorem shift {Q:ℕ} (hQ:0<Q) (t:ℕ):col Q t+1=Q*(t+1):=by
 unfold col;rw [Nat.mul_add,Nat.mul_one];omega
private theorem inj {Q:ℕ} (hp:0<Q) : Function.Injective (col Q) := by
 intro t s h;unfold col at h
 have z:Q*t=Q*s:=by omega
 exact Nat.eq_of_mul_eq_mul_left hp z

theorem mandatory {p a n j:ℕ} (fixed:p=3 ∨ p=5) (unit:¬p∣n+1)
 (hit:p^a∣j+1):p^a∣n.choose j := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have cop:=Nat.Coprime.pow_left a (pr.coprime_iff_not_dvd.mpr unit)
 apply cop.dvd_of_dvd_mul_left
 rw [Nat.add_one_mul_choose_eq]
 exact dvd_mul_of_dvd_right hit _

def forced (Q n:ℕ) := (range ((n+1)/Q)).image (col Q)

theorem forced_subset {p a n:ℕ} (fixed:p=3 ∨ p=5) (unit:¬p∣n+1):
 forced (p^a) n ⊆ bad (p^a) n := by
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have hQ:0<p^a:=pow_pos hp _
 intro j hj
 obtain ⟨t,ht,rfl⟩:=mem_image.mp hj
 have ht' := mem_range.mp ht
 have z := (Nat.mul_le_mul_left (p^a) (show t+1≤(n+1)/p^a by omega)).trans (Nat.mul_div_le ..)
 have u:=shift hQ t
 exact mem_filter.mpr ⟨mem_range.mpr (by omega),mandatory fixed unit (by rw [u];exact dvd_mul_right _ _)⟩

theorem forced_count {p a n:ℕ} (fixed:p=3 ∨ p=5) (unit:¬p∣n+1):
 (n+1)/p^a≤(bad (p^a) n).card := by
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have h:=card_le_card (forced_subset (a:=a) fixed unit)
 simpa only [forced,card_image_of_injective _ (inj (pow_pos hp a)),card_range] using h

theorem reduced_gap {p a n:ℕ} (fixed:p=3 ∨ p=5) (unit:¬p∣n+1) (hn:p^a≤n+1):
 n+1≤(2*p^a-1)*(bad (p^a) n).card := by
 let Q:=p^a
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have hQ:0<Q:=pow_pos hp a
 have k:=Nat.div_pos hn hQ
 have lt:=Nat.mod_lt (n+1) hQ
 have bound:(n+1)%Q≤(Q-1)*((n+1)/Q):=by
   calc
    _ ≤ Q-1 := by omega
    _ ≤ _ := by simpa using Nat.mul_le_mul_left (Q-1) k
 have z:=Nat.div_add_mod (n+1) Q
 calc
  _ ≤ Q*((n+1)/Q)+(Q-1)*((n+1)/Q) := by omega
  _ = (2*Q-1)*((n+1)/Q) := by rw [←Nat.add_mul];congr 1;omega
  _ ≤ _ := Nat.mul_le_mul_left _ (forced_count fixed unit)

theorem reflection_forces_residue {p a n:ℕ} (fixed:p=3 ∨ p=5) (unit:¬p∣n+1)
 (hn:p^a≤n+1) (strict:(p^a)*(bad (p^a) n).card<n+1) :
 (n+1)%(p^a)=p^a-1 := by
 let Q:=p^a
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have hQ:0<Q:=pow_pos hp _
 have lo:=forced_subset (a:=a) fixed unit
 have hi:(bad Q n).card ≤ (n+1)/Q := by
   apply (Nat.le_div_iff_mul_le hQ).mpr
   exact le_of_lt (by simpa [Nat.mul_comm] using strict)
 have eq: forced Q n=bad Q n := by
   apply eq_of_subset_of_card_le (show forced Q n ⊆ bad Q n from lo)
   rw [forced,card_image_of_injective _ (inj hQ),card_range];exact hi
 have hcol:Q∣n.choose (Q-1):=mandatory fixed unit (by rw [show Q-1+1=Q by omega] )
 have hr: n-(Q-1)∈bad Q n := by
   apply mem_filter.mpr;refine ⟨mem_range.mpr (by omega),?_⟩
   rw [Nat.choose_symm (by omega : Q-1≤n)]
   exact hcol
 rw [←eq] at hr
 obtain ⟨t,ht,ht'⟩:=mem_image.mp hr
 have zi:=shift hQ t
 have ident : n+1=Q*(t+1)+(Q-1) := by omega
 rw [ident,Nat.mul_add_mod,Nat.mod_eq_of_lt (by omega:Q-1<Q)]

#print axioms mandatory
#print axioms forced_count
#print axioms reduced_gap
#print axioms reflection_forces_residue
end Windmill.PascalIsland