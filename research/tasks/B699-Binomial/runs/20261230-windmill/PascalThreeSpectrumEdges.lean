import PascalThreeColors
set_option autoImplicit false
namespace Windmill.TernaryVariance

/-- Arithmetic part of applying the Drmota–Krattenthaler covariance theorem.
Q is the fixed power of three in the reduced steps; C,u,v have no common
factor assumptions here. The external analytic CLT is not asserted in Lean. -/
theorem lower_edge (Q u v C:ℤ) (hq:0<Q) (hu:1≤u) (hv:1≤v) (hc:1≤C)
    (hs:u+v=Q*C):
    Q-1≤u*v ∧ (Q-1=u*v ↔ C=1∧(u=1∨v=1)) := by
  have e:=mul_nonneg (show 0≤u-1 by omega) (show 0≤v-1 by omega)
  have q:=mul_nonneg (show 0≤Q by omega) (show 0≤C-1 by omega)
  constructor
  · nlinarith
  · constructor
    · intro hh
      have cz: C=1:=by
        by_contra zz
        have :=mul_pos hq (show 0<C-1 by omega)
        nlinarith
      have zz:(u-1)*(v-1)=0:=by rw [cz,mul_one] at hs;nlinarith
      exact ⟨cz,(mul_eq_zero.mp zz).imp (by omega) (by omega)⟩
    · rintro ⟨rfl,hh⟩;rcases hh with rfl|rfl <;> nlinarith

/-- Once the minimum variance 1/6 is excluded, the sharp next value
corresponds to (u,v)=(2,7) up to exchange: 7(Q-1)≤4uv. -/
theorem isolated_edge (Q u v C:ℤ) (hq:Q=3∨9≤Q) (hu:1≤u) (hv:u≤v)
    (hc:1≤C) (hs:u+v=Q*C) (neq:¬(C=1∧u=1)):
    7*(Q-1)≤4*(u*v) ∧ (7*(Q-1)=4*(u*v) ↔ Q=9∧C=1∧u=2∧v=7) := by
  have hq3:3≤Q:=by omega
  by_cases c:C=1
  · subst C;simp only [mul_one] at hs
    have u2:2≤u:=by omega
    have q9:9≤Q:=by omega
    have p:=mul_nonneg (show 0≤u-2 by omega) (show 0≤v-2 by omega)
    constructor
    · nlinarith
    · constructor
      · intro eq
        have q:Q=9:=by nlinarith
        have zero:(u-2)*(v-2)=0:=by nlinarith
        rcases mul_eq_zero.mp zero with z | z <;> omega
      · rintro ⟨rfl,_,rfl,rfl⟩;decide
  · have q:=mul_nonneg (show 0≤Q by omega) (show 0≤C-2 by omega)
    have p:=mul_nonneg (show 0≤u-1 by omega) (show 0≤v-1 by omega)
    have lt:7*(Q-1)<4*(u*v):=by nlinarith
    exact ⟨lt.le,⟨by omega,by rintro ⟨_,h,_,_⟩;omega⟩⟩

/-- These are precisely the reduced negative-variance families below 1/3. -/
theorem negative_outer (Q u v C:ℤ) (hq:Q=3∨9≤Q) (hu:1≤u) (hv:u≤v)
    (hc:1≤C) (hs:u+v=Q*C):
    u*v<2*(Q-1) ↔ C=1∧u≤2 := by
  have q3:3≤Q:=by omega
  by_cases c:C=1
  · subst C;simp only [mul_one] at hs
    constructor
    · intro lt
      have u2:u≤2:=by
        by_contra h
        have v4:4≤v:=by omega
        have p:=mul_nonneg (show 0≤u-3 by omega) (show 0≤v-2 by omega)
        nlinarith
      exact ⟨rfl,u2⟩
    · rintro ⟨_,h⟩
      interval_cases u <;> nlinarith
  · have q:=mul_nonneg (show 0≤Q by omega) (show 0≤C-2 by omega)
    have p:=mul_nonneg (show 0≤u-1 by omega) (show 0≤v-1 by omega)
    have no:2*(Q-1)≤u*v:=by nlinarith
    exact ⟨by omega,by rintro ⟨e,_⟩;omega⟩

/-- Positive variance at least 2/3 iff the reduced steps are 1 and Q. -/
theorem positive_outer (Q A b:ℤ) (hQ:3≤Q) (hA:1≤A) (hb:1≤b):
    b*(Q*A+b)≤2*(Q-1) ↔ A=1∧b=1 := by
  constructor
  · intro h
    have qa:Q≤Q*A:=by nlinarith [mul_nonneg (show 0≤Q by omega) (show 0≤A-1 by omega)]
    have b1:b=1:=by
      by_contra hn
      have p:=mul_nonneg (show 0≤b-2 by omega) (show 0≤Q*A+b by omega)
      nlinarith
    subst b;simp only [one_mul] at h
    have a1:A=1:=by
      by_contra hn
      nlinarith [mul_nonneg (show 0≤Q by omega) (show 0≤A-2 by omega)]
    exact ⟨a1,rfl⟩
  · rintro ⟨rfl,rfl⟩;omega

#print axioms lower_edge
#print axioms isolated_edge
#print axioms negative_outer
#print axioms positive_outer
end Windmill.TernaryVariance