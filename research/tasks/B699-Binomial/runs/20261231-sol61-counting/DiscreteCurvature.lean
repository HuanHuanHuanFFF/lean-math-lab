import BinomialProductTransfer

namespace WindmillDiscreteCurvature
open Finset WindmillZeroSumTransport
variable {R : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R]
variable {q : ℕ}

def slope (f : ℤ→R) (t : ℤ) : R := f (t+1)-f t

def potential (z : Fin q→ℤ) : R := (∑ c,(z c:R)^2)/2

def centeredSum (f : ℤ→R) (z : Fin q→ℤ) : R := (∑ c,f (z c))-(q:R)*f 0

/-- A finite lower curvature bound controls any finite difference of discrete slopes. -/
theorem slope_chain (f : ℤ→R) (L : R) (a : ℤ) : ∀ n : ℕ,
    (∀ t : ℤ, a<t → t≤a+n → -L≤slope f t-slope f (t-1)) →
    -L*(n:R)≤slope f (a+n)-slope f a := by
  intro n
  induction n with
  | zero => intro _; simp
  | succ n ih =>
    intro hc
    have hp := ih (fun t ht hn => hc t ht (by omega))
    have hs := hc (a+n+1) (by omega) (by omega)
    have hback : a+(n:ℤ)+1-1=a+n := by omega
    rw [hback] at hs
    have hend : a+((n+1:ℕ):ℤ)=a+n+1 := by omega
    rw [hend]
    push_cast
    linarith only [hp,hs]

theorem slope_interval (f : ℤ→R) (L : R) {a b : ℤ} (hab : a≤b)
    (hc : ∀ t : ℤ, a<t → t≤b → -L≤slope f t-slope f (t-1)) :
    -L*((b-a:ℤ):R)≤slope f b-slope f a := by
  have hn : a+((b-a).toNat:ℤ)=b := by omega
  have h := slope_chain f L a (b-a).toNat (by
    intro t ht hb
    exact hc t ht (by omega))
  have hcst : ((b-a).toNat:R)=((b-a:ℤ):R) := by
    exact_mod_cast (show (((b-a).toNat:ℕ):ℤ)=b-a by omega)
  rw [hn,hcst] at h
  exact h

theorem predecessor_potential {z : Fin q→ℤ} {a b : Fin q} (ha : 0<z a) (hb : z b<0) :
    potential (R:=R) z=potential (predecessor z a b)+(z a:R)-(z b:R)-1 := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  have h1 := sum_map_replace (fun x : ℤ => (x:R)^2) (Function.update z a (z a-1)) b (z b+1)
  have h2 := sum_map_replace (fun x : ℤ => (x:R)^2) z a (z a-1)
  unfold potential predecessor
  rw [h1,h2]
  simp only [Function.update_of_ne hab]
  push_cast
  ring

omit [LinearOrder R] [IsStrictOrderedRing R] in
theorem predecessor_centered {f : ℤ→R} {z : Fin q→ℤ} {a b : Fin q}
    (ha : 0<z a) (hb : z b<0) :
    centeredSum f z=centeredSum f (predecessor z a b)+
      (f (z a)+f (z b)-f (z a-1)-f (z b+1)) := by
  have hab : b≠a := by intro h; rw [h] at hb; omega
  have h1 := sum_map_replace f (Function.update z a (z a-1)) b (z b+1)
  have h2 := sum_map_replace f z a (z a-1)
  unfold centeredSum predecessor
  rw [h1,h2]
  simp only [Function.update_of_ne hab]
  ring

/-- Finite discrete semiconvex Jensen inequality, over any linearly ordered field.
No global extension of f beyond the stated interval is assumed. -/
theorem zero_sum_semiconvex (f : ℤ→R) (L : R) {lo hi : ℤ}
    (hlo : lo≤0) (hhi : 0≤hi)
    (hc : ∀ t : ℤ, lo<t → t<hi → -L≤f (t+1)-2*f t+f (t-1))
    (z : Fin q→ℤ) (hs : (∑ c,z c)=0) (hz : ∀ c,lo≤z c ∧ z c≤hi) :
    -L*potential z≤centeredSum f z := by
  have H : ∀ z : Fin q→ℤ, (∑ c,z c)=0 →
      ((∀ c,lo≤z c ∧ z c≤hi) → -L*potential z≤centeredSum f z) := by
    apply zero_sum_induction (fun z => (∀ c,lo≤z c ∧ z c≤hi) → -L*potential z≤centeredSum f z)
    · intro _; simp [potential,centeredSum]
    · intro w a b _ ha hb ih hw
      have hp := predecessor_legal hlo hhi hw ha hb
      have hind := ih hp
      have hsl := slope_interval f L (a:=w b) (b:=w a-1) (by omega) (by
        intro t htb hta
        have hlw := hw b
        have hhw := hw a
        have h := hc t (by omega) (by omega)
        unfold slope
        rw [show t-1+1=t by omega]
        linarith only [h])
      have hnext : w a-1+1=w a := by omega
      unfold slope at hsl
      rw [hnext] at hsl
      push_cast at hsl
      have hE := predecessor_potential (R:=R) ha hb
      have hS := predecessor_centered (f:=f) ha hb
      rw [hE,hS]
      nlinarith only [hind,hsl]
  exact H z hs hz

/-- Concavity of the binomial curvature denominator reduces its minimum to endpoints. -/
theorem denominator_endpoint_min (j a b t : R) (ha : a≤t) (hb : t≤b) :
    min ((a+1)*(j-a+1)) ((b+1)*(j-b+1))≤(t+1)*(j-t+1) := by
  by_cases hc : 0≤j-a-t
  · have h := mul_nonneg (sub_nonneg.mpr ha) hc
    have he : (t+1)*(j-t+1)-(a+1)*(j-a+1)=(t-a)*(j-a-t) := by ring
    have hle : (a+1)*(j-a+1)≤(t+1)*(j-t+1) := by linarith only [h,he]
    exact (min_le_left _ _).trans hle
  · have hc' : 0≤b+t-j := by linarith
    have h := mul_nonneg (sub_nonneg.mpr hb) hc'
    have he : (t+1)*(j-t+1)-(b+1)*(j-b+1)=(b-t)*(b+t-j) := by ring
    have hle : (b+1)*(j-b+1)≤(t+1)*(j-t+1) := by linarith only [h,he]
    exact (min_le_right _ _).trans hle

/-- The exact local curvature ratio for binomial weights, without logarithms. -/
theorem binomial_curvature {j m : ℕ} (hm : 0<m) (hmj : m<j) :
    (j.choose (m-1):ℚ)*(j.choose (m+1):ℚ)/(j.choose m:ℚ)^2=
      (m:ℚ)*((j-m:ℕ):ℚ)/(((m+1:ℕ):ℚ)*((j-m+1:ℕ):ℚ)) := by
  have h := WindmillProductTransfer.pair_transfer_ratio (j:=j) (x:=m+1) (y:=m-1)
    (by omega) (by omega) (by omega)
  rw [show m+1-1=m by omega,show m-1+1=m by omega,
    show j-(m+1)+1=j-m by omega,show j-(m-1)=j-m+1 by omega] at h
  simpa only [pow_two,mul_comm] using h

#print axioms slope_chain
#print axioms slope_interval
#print axioms predecessor_potential
#print axioms predecessor_centered
#print axioms zero_sum_semiconvex
#print axioms denominator_endpoint_min
#print axioms binomial_curvature
end WindmillDiscreteCurvature
