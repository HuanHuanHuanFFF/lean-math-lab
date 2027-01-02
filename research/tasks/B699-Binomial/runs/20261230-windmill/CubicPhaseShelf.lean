import CubicCentralOriginal
import CubicDyadicShelves
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
set_option autoImplicit false

namespace Windmill.CubicPhaseShelf
open Windmill699 Windmill.CubicCentralSextic
def denom (N : ℤ) := (N-1)^3*(N-2)^2
def phase (N : ℤ) := 108*(6+N)
def height (N R : ℤ) := (R^2+3*N+2)*((R^2+N+2)*(R^2+3*N+2)+4*N^3)

/-- A local Taylor congruence at n=d=0. The linear term is n, independent of d. -/
theorem mod_square {N d u : ℤ} (hn : u ∣ N) (hd : u ∣ d) :
    u^2 ∣ F N (d^2) - (6+N)*denom N := by
  obtain ⟨v,hv⟩:=hn
  obtain ⟨s,hs⟩:=hd
  refine ⟨-v^2*(N^4-N^3-11*N^2+24*N-12)+
    s^2*(d^4+(2-5*N)*d^2+4*N^3-13*N^2+24*N-12),?_⟩
  unfold F denom
  rw [hv,hs];ring

/-- The next term depends on the displacement only through its square. -/
theorem mod_cube {N d u : ℤ} (hn : u ∣ N) (hd : u ∣ d) :
    u^3 ∣ F N (d^2) - (6+N-3*(N^2-d^2))*denom N := by
  obtain ⟨v,hv⟩:=hn
  obtain ⟨s,hs⟩:=hd
  -- Retain third- and higher-degree monomials only.
  refine ⟨v^3*(3*N^4-22*N^3+58*N^2-64*N+24)
    + v*s^2*(-3*N^4+21*N^3-53*N^2+62*N-24)
    + u*s^4*(2-5*N+d^2),?_⟩
  unfold F denom
  rw [hv,hs];ring

theorem coprime_denom {N u : ℤ} (hn : u ∣ N) (ho : ∃w,u=2*w+1) :
    IsCoprime u (denom N) := by
  obtain ⟨v,hv⟩:=hn
  obtain ⟨w,hw⟩:=ho
  have p : IsCoprime (N-1) u := ⟨-1,v,by rw [hv];ring⟩
  have q : IsCoprime (N-2) u := ⟨w,1-w*v,by rw [hv];linear_combination hw⟩
  exact (p.pow_left.mul_left q.pow_left).symm

/-- Every actual bad column constrains the same integer level modulo u^2
and modulo u^3. This only uses a prescribed divisor of this specific row. -/
theorem level {n j u : ℕ} (hj : 3<j) (hh : 2*j≤n) (hn : u∣n)
    (hu : u.Coprime 6) (bad : ¬Good n 3 j) :
    let N:ℤ:=n;let d:ℤ:=N-2*j;let U:ℤ:=u
    ∃ K:ℤ, 108*F N (d^2)=denom N*K ∧ U^2 ∣ K-phase N ∧
        U^3 ∣ K-108*(6+N-3*(N^2-d^2)) := by
  dsimp only
  have hjd := Windmill.CubicDyadicShelves.row_divisor (by omega) hj hn hu bad
  have ndiv : (u:ℤ)∣n := by exact_mod_cast hn
  have jdiv : (u:ℤ)∣j := by exact_mod_cast hjd
  have ddiv : (u:ℤ)∣(n:ℤ)-2*j := dvd_sub ndiv (dvd_mul_of_dvd_right jdiv _)
  have no2 : ¬2∣u := fun h => (by decide : ¬2∣1) (hu ▸ Nat.dvd_gcd h (by decide))
  have odd : ∃w:ℤ,(u:ℤ)=2*w+1 := by
    refine ⟨((u/2:ℕ):ℤ),?_⟩
    exact_mod_cast (show u=2*(u/2)+1 by omega)
  obtain ⟨⟨K,hK⟩,_⟩ := Windmill.CubicCentralOriginal.necessary hj (by omega) bad
  change 108*F (n:ℤ) (((n:ℤ)-2*j)^2) = denom n*K at hK
  refine ⟨K,hK,?_,?_⟩
  · apply (coprime_denom ndiv odd).pow_left.dvd_of_dvd_mul_left
    obtain ⟨T,hT⟩:=mod_square ndiv ddiv
    refine ⟨108*T,?_⟩
    unfold phase
    linear_combination -hK+108*hT
  · apply (coprime_denom ndiv odd).pow_left.dvd_of_dvd_mul_left
    obtain ⟨T,hT⟩:=mod_cube ndiv ddiv
    refine ⟨108*T,?_⟩
    linear_combination -hK+108*hT
#print axioms mod_square
#print axioms mod_cube
#print axioms level

/-- Exact distance from a given residue to the zero class. -/
def arc (m a:ℤ) := min (a%m) (m-a%m)
theorem arc_le_abs {m a x : ℤ} (hm : 0<m) (hd : m ∣ x-a) : arc m a ≤ |x| := by
  obtain ⟨z,hz⟩:=hd
  have eq : x%m=a%m := by
    have hx : x=a+m*z := by linarith
    rw [hx,Int.add_mul_emod_self_left]
  have div := Int.emod_add_mul_ediv x m
  rw [eq] at div
  by_cases h : 0≤x/m
  · have pos := mul_nonneg (le_of_lt hm) h
    exact le_trans (min_le_left _ _) (le_trans (by linarith : a%m≤x) (le_abs_self x))
  · have neg : x/m≤ -1 := by omega
    have z := mul_le_mul_of_nonneg_left neg (le_of_lt hm)
    exact le_trans (min_le_right _ _) (le_trans (by linarith : m-a%m≤ -x) (neg_le_abs x))

theorem height_bound {N d R:ℤ} (hn:8≤N) (hd:0≤d) (h:d≤R) :
     |F N (d^2)| ≤ height N R := by
  have n0:0≤N:=by omega
  have rr:0≤R:=by omega
  have d2:d^2≤R^2:=by gcongr
  have a:|d^2-3*N+2|≤R^2+3*N+2 := by
    apply abs_le.mpr
    constructor <;> nlinarith [sq_nonneg d,sq_nonneg R]
  have b:|d^2+N-2|≤R^2+N+2 := by
    rw [abs_of_nonneg (by nlinarith [sq_nonneg d])];omega
  have zpos:0≤N-2:=by omega
  have c:|4*(N-2)*(N-1)^2|≤4*N^3 := by
    rw [abs_of_nonneg (by positivity)]
    calc
      4*(N-2)*(N-1)^2≤4*N*N^2 := by gcongr <;> omega
      _ = 4*N^3 := by ring
  unfold F height
  rw [abs_mul]
  apply mul_le_mul a _ (abs_nonneg _) (by positivity)
  calc
    _ ≤ |(d^2+N-2)*(d^2-3*N+2)| + |4*(N-2)*(N-1)^2| := abs_add_le .. 
    _ ≤ (R^2+N+2)*(R^2+3*N+2)+4*N^3 := by
      rw [abs_mul]
      exact add_le_add (mul_le_mul b a (abs_nonneg _) (by positivity)) c

theorem center {n j u r:ℕ} (hj:3<j) (hh:2*j≤n) (hd:n-2*j≤r)
    (hn:u∣n) (hu:u.Coprime 6)
    (small: 108*height n r < denom n * arc ((u:ℤ)^2) (phase n)) : Good n 3 j := by
  by_contra bad
  obtain ⟨K,hK,hphase,_⟩:=level hj hh hn hu bad
  have up:0<u:=by
    by_contra! no
    have : u=0:=by omega
    simp [this] at hu
  have pos:(0:ℤ)<(u:ℤ)^2:=by positivity
  have np:(8:ℤ)≤(n:ℤ):=by exact_mod_cast (show 8≤n by omega)
  have zp:0≤(n:ℤ)-2:=by omega
  have rp:0≤(n:ℤ)-1:=by omega
  have nd:0≤denom (n:ℤ):=by unfold denom;positivity
  have dc : ((n:ℤ)-2*j)≤r := by
    have cast : ((n-2*j:ℕ):ℤ) ≤ r := by exact_mod_cast hd
    push_cast [Nat.cast_sub hh] at cast
    exact cast
  have lower:=mul_le_mul_of_nonneg_left (arc_le_abs pos hphase) nd
  have ub:=height_bound np (d:=(n:ℤ)-2*j) (R:=(r:ℤ)) (by omega) dc
  have eq := congrArg abs hK
  rw [abs_mul,abs_mul,abs_of_nonneg nd,abs_of_nonneg (by decide : (0:ℤ)≤108)] at eq
  linarith

/-- Two leading trits: there is an endpoint and a midpoint cluster; every column
strictly between them has the named prime three. -/
theorem double_shelf {k n r u : ℕ} (hn:n=2*3^k+r) (hr:r<3^k)
    (res:n%9<3) (du:u∣n) (cu:u.Coprime 6)
    (low : 13824*r^3<u^4*n^2)
    (high: 108*height n r < denom n * arc ((u:ℤ)^2) (phase n)) :
    ∀j, 3<j → 2*j≤n → Good n 3 j := by
  intro j hj hh
  by_cases left : j≤r
  · by_contra bad
    have endp:=Windmill.CubicDyadicShelves.endpoint hj hh du cu bad
    have small:=Nat.pow_le_pow_left left 3
    omega
  by_cases right : 3^k≤j
  · exact center hj hh (by omega) du cu high
  have nrepr : 9*(n/9)+n%9=n := by omega
  have ef:=Windmill.ThreeColors.fixed_col (n/9) (n%9) (by omega)
  rw [nrepr,if_pos res] at ef
  have mask:=Windmill.TernaryRowCrown.low_mask k 2 r j hr (by omega)
  rw [Nat.mul_comm (3^k) 2,←hn] at mask
  have ej : Windmill.ThreeColors.nz n j = 0 := by rw [mask];simp [Windmill.ThreeColors.nz,Nat.choose_eq_zero_of_lt (show r<j by omega)]
  have conv (x:ℕ) (eq:Windmill.ThreeColors.nz n x=0) : 3∣n.choose x := by
    apply Nat.dvd_of_mod_eq_zero;simpa [Windmill.ThreeColors.nz] using eq
  exact ⟨3,by decide,by decide,conv 3 ef,conv j ej⟩
#print axioms arc_le_abs
#print axioms height_bound
#print axioms center
#print axioms double_shelf


abbrev N242 : ℕ := 6659792732278172547992660785948068540931941052211999596448256805128110080
abbrev U242 : ℕ := 1060966193161105
abbrev R242 : ℕ := 1645887035348046701817528945575425245196986067774937509696641598

/-- This second leading-trit family has a midpoint cluster as well as an edge.
The residue-aware hypothesis is checked by exact kernel arithmetic. -/
theorem example242 (j : ℕ) (hj:3<j) (hh:2*j≤N242) : Good N242 3 j := by
  apply double_shelf (k:=152) (r:=R242) (u:=U242) _ _ _ _ _ _ _ j hj hh <;> decide +kernel
#print axioms example242
end Windmill.CubicPhaseShelf
