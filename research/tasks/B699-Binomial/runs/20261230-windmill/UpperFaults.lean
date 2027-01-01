import FaultCertificate
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Fintype.Card

/-! Complementation identifies the certified lower-shadow checker with the
actual upper inclusion graph outside an arbitrary set of deleted upper faces. -/
set_option autoImplicit false
namespace Windmill.UpFaults
open Finset Windmill.ColexBlocks Windmill.ColexDigits Windmill.FaultCertificate
open scoped FinsetFamily
variable {N : ℕ}

def reflect (T : Finset (Finset (Fin N))) := T.image (fun z => zᶜ)

@[simp] theorem mem_reflect {T : Finset (Finset (Fin N))} {q : Finset (Fin N)} :
    q ∈ reflect T ↔ qᶜ ∈ T := by
  constructor
  · intro h;obtain ⟨z,hz,rfl⟩ := mem_image.mp h;simpa using hz
  · intro h;exact mem_image.mpr ⟨qᶜ,h,compl_compl _⟩

@[simp] theorem reflect_twice (T : Finset (Finset (Fin N))) : reflect (reflect T)=T := by ext; simp
@[simp] theorem reflect_card (T : Finset (Finset (Fin N))) : (reflect T).card=T.card :=
  card_image_of_injective _ compl_injective

theorem reflect_sized {r : ℕ} {T : Finset (Finset (Fin N))}
    (tr : (T : Set (Finset (Fin N))).Sized r) :
    (reflect T : Set (Finset (Fin N))).Sized (N-r) := by
  intro q hq
  obtain ⟨z,hz,rfl⟩ := mem_image.mp hq
  rw [card_compl,Fintype.card_fin,tr hz]

theorem reflect_subset_level {r : ℕ} {T : Finset (Finset (Fin N))}
    (ts : T ⊆ (univ : Finset (Fin N)).powersetCard r) :
    reflect T ⊆ (univ : Finset (Fin N)).powersetCard (N-r) := fun _ hq =>
  mem_powersetCard.mpr ⟨subset_univ _,reflect_sized (fun _ hz => (mem_powersetCard.mp (ts hz)).2) hq⟩

@[simp] theorem reflect_diff (T D : Finset (Finset (Fin N))) :
    reflect (T \ D)=reflect T \ reflect D := by ext;simp

def upper (ell : ℕ) (T : Finset (Finset (Fin N))) :=
  ((univ : Finset (Fin N)).powersetCard ell).filter fun y => ∃ x∈T, x⊆y

theorem reflect_upper {ell : ℕ} {T : Finset (Finset (Fin N))} (he : ell≤N) :
    reflect (upper ell T)=down (N-ell) (reflect T) := by
  ext y
  rw [mem_reflect,mem_down]
  change yᶜ ∈ ((univ : Finset (Fin N)).powersetCard ell).filter _ ↔ _
  rw [mem_filter,mem_powersetCard,card_compl,Fintype.card_fin]
  have yc : y.card≤N := by simpa using card_le_univ y
  constructor
  · rintro ⟨⟨_,cc⟩,x,hx,xs⟩
    refine ⟨xᶜ,mem_reflect.mpr (by simpa using hx),?_,by omega⟩
    simpa using (compl_le_compl xs)
  · rintro ⟨x,hx,yx,cc⟩
    refine ⟨⟨subset_univ _,by omega⟩,xᶜ,mem_reflect.mp hx,compl_le_compl yx⟩

/-- The user's original graph convention: lower k-face families with arbitrary
deletions from the ell-level. -/
def RobustUp (strict : Bool) (N k ell u t : ℕ) : Prop :=
  ∀ S : Finset (Finset (Fin N)), (S : Set (Finset (Fin N))).Sized k → u≤S.card →
    ∀ D ⊆ (univ : Finset (Fin N)).powersetCard ell, D.card=t →
    matched strict (N.choose k) (N.choose ell-t) S.card ((upper ell S) \ D).card

theorem upper_lower_iff (strict : Bool) {N k ell u t : ℕ} (hk : k≤ell) (he : ell≤N) :
    RobustUp strict N k ell u t ↔ Robust strict N (N-k) (ell-k) u t := by
  have ht : N-k-(ell-k)=N-ell := by omega
  have rk : N-(N-k)=k := by omega
  have re : N-(N-ell)=ell := by omega
  have gg : ell-k≤N-k := by omega
  have ck := Nat.choose_symm (hk.trans he)
  have ce := Nat.choose_symm he
  constructor
  · intro H T tr su D ds dc
    have useS := reflect_sized tr
    rw [rk] at useS
    rw [ht] at ds
    have useD := reflect_subset_level ds
    rw [re] at useD
    have z := H (reflect T) useS (by simpa using su) (reflect D) useD (by simpa using dc)
    have w := reflect_upper (T:=reflect T) he
    rw [reflect_twice] at w
    rw [←ht,down_eq_iterated tr gg] at w
    have zc := reflect_card ((upper ell (reflect T)) \ (reflect D))
    rw [reflect_diff,w,reflect_twice] at zc
    simpa only [ht,ck,ce,reflect_card,←zc] using z
  · intro H S sr su D ds dc
    have sr' := reflect_sized sr
    have ds' := reflect_subset_level ds
    rw [←ht] at ds'
    have z := H (reflect S) sr' (by simpa using su) (reflect D) ds' (by simpa using dc)
    have w := reflect_upper (T:=S) he
    rw [←ht,down_eq_iterated sr' gg] at w
    have eq := reflect_card ((upper ell S) \ D)
    rw [reflect_diff,w] at eq
    simpa only [ht,ck,ce,reflect_card,eq] using z

theorem certified_upper_check (strict : Bool) {N k ell u t : ℕ}
    (hk : k≤ell) (he : ell≤N) (hu : 0<u) (hs : u<N.choose k) (ht : t<N.choose ell) :
    check strict N (N-k) (ell-k) u t=true ↔ RobustUp strict N k ell u t := by
  rw [upper_lower_iff strict hk he]
  apply check_iff strict hu
  · rwa [Nat.choose_symm (hk.trans he)]
  · omega
  · have e : N-k-(ell-k)=N-ell := by omega
    rwa [e,Nat.choose_symm he]

#print axioms reflect_upper
#print axioms upper_lower_iff
#print axioms certified_upper_check
end Windmill.UpFaults
