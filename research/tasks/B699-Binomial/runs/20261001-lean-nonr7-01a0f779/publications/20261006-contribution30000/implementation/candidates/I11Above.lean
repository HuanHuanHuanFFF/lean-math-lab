import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Associated
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.BigOperators.Ring.Nat
import Mathlib.Algebra.Field.Rat
import Mathlib.Algebra.GCDMonoid.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Order.Group.Unbundled.Int
import Mathlib.Algebra.Order.Monoid.Unbundled.Pow
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Order.Ring.Cast
import Mathlib.Algebra.Order.Ring.Pow
import Mathlib.Algebra.Polynomial.Basic
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Ring.Commute
import Mathlib.Data.Finset.Max
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Choose.Factorization
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Data.Nat.Dist
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Factorial.BigOperators
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Find
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.GCD.BigOperators
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Factorial
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.NatFactorial
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Data.Int.GCD
namespace Contribution.B699I11Above
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option Elab.async false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000
set_option exponentiation.threshold 1000000
namespace B699
theorem d477 {n k p e:ℕ}
    (hp:p.Prime) (hk:k ≤ n) (he:1 ≤ e)
    (hm:n % p ^ e < k % p ^ e):p ∣ n.choose k:= by
  have hmod:(k % p ^ e + (n - k) % p ^ e) % p ^ e = n % p ^ e:= by
    rw [← Nat.add_mod,Nat.add_sub_of_le hk]
  have hcarry:p ^ e ≤ k % p ^ e + (n - k) % p ^ e:= by
    by_contra h
    have hsmall:k % p ^ e + (n - k) % p ^ e < p ^ e:= Nat.lt_of_not_ge h
    rw [Nat.mod_eq_of_lt hsmall] at hmod
    have hle:k % p ^ e ≤ n % p ^ e:= by
      rw [← hmod]
      exact Nat.le_add_right _ _
    exact (Nat.not_lt_of_ge hle) hm
  have hbound:Nat.log p n < Nat.log p n + e + 1:= by omega
  have he_mem:e ∈ Finset.Ico 1 (Nat.log p n + e + 1):= by
    simp only [Finset.mem_Ico]
    omega
  have hfactor:0 < (n.choose k).factorization p:= by
    rw [Nat.factorization_choose hp hk hbound]
    exact Finset.card_pos.mpr ⟨e,Finset.mem_filter.mpr ⟨he_mem,hcarry⟩⟩
  exact Nat.dvd_of_factorization_pos (Nat.ne_of_gt hfactor)
end B699
namespace N4
def Common (n i j:ℕ):Prop:=
  ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j)
end N4
namespace N3
def d473 (threshold a:ℕ):ℕ:=
  (a.primeFactors.filter (fun p ↦ threshold ≤ p)).prod (fun p ↦ p ^ a.factorization p)
end N3
namespace N4
theorem d482 {n i p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (he:0 < e)
    (heval:e ≤ (n.choose i).factorization p):
    n % p ^ (e + if p = i then 1 else 0) < i:= by
  classical
  let δ:ℕ:= if p = i then 1 else 0
  let S:= (Finset.Ico 1 (Nat.log p n + 1)).filter
    (fun t ↦ p ^ t ≤ i % p ^ t + (n - i) % p ^ t)
  have hcard:S.card = (n.choose i).factorization p:= by
    simpa only [S] using
      (Nat.factorization_choose hp hin (Nat.lt_add_one (Nat.log p n))).symm
  have hlow:∀ t ∈ S,δ + 1 ≤ t:= by
    intro t ht
    obtain ⟨htI,hcarry⟩:= Finset.mem_filter.mp ht
    have ht1:1 ≤ t:= (Finset.mem_Ico.mp htI).1
    by_cases h:p = i
    · have hne:t ≠ 1:= by
        intro htEq
        have hc:= hcarry
        rw [htEq,pow_one,h,Nat.mod_self,Nat.zero_add] at hc
        have hmod:= Nat.mod_lt (n - i) (by simpa only [h] using hp.pos:0 < i)
        omega
      simpa only [δ,h,↓reduceIte] using (show 2 ≤ t by omega)
    · simpa only [δ,h,↓reduceIte,Nat.zero_add] using ht1
  have hex:∃ t ∈ S,e + δ ≤ t:= by
    by_contra h
    have hsub:S ⊆ Finset.Ico (δ + 1) (e + δ):= by
      intro t ht
      refine Finset.mem_Ico.mpr ⟨hlow t ht,?_⟩
      by_contra hlt
      exact h ⟨t,ht,by omega⟩
    have hle:= Finset.card_le_card hsub
    rw [hcard,Nat.card_Ico] at hle
    omega
  obtain ⟨t,ht,het⟩:= hex
  have ht1:1 ≤ t:= (Finset.mem_Ico.mp (Finset.mem_filter.mp ht).1).1
  have hipow:i < p ^ t:= by
    by_cases h:p = i
    · have ht2:2 ≤ t:= by
        have hh:= hlow t ht
        simpa only [δ,h,↓reduceIte] using hh
      have hh:= Nat.pow_lt_pow_right hp.one_lt (show 1 < t by omega)
      simpa only [pow_one,h] using hh
    · have hip:i < p:= by omega
      exact hip.trans_le (le_self_pow hp.one_lt.le (by omega))
  have hcarry:p ^ t ≤ i + (n - i) % p ^ t:= by
    simpa only [Nat.mod_eq_of_lt hipow] using (Finset.mem_filter.mp ht).2
  have hmod:(i + (n - i) % p ^ t) % p ^ t = n % p ^ t:= by
    have hh:(i % p ^ t + (n - i) % p ^ t) % p ^ t = n % p ^ t:= by
      rw [← Nat.add_mod,Nat.add_sub_of_le hin]
    simpa only [Nat.mod_eq_of_lt hipow] using hh
  have hrem:(n - i) % p ^ t < p ^ t:= Nat.mod_lt _ (pow_pos hp.pos _)
  have hsmall:n % p ^ t < i:= by
    rw [← hmod,Nat.mod_eq_sub_mod hcarry]
    exact (Nat.mod_le _ _).trans_lt (by omega)
  change n % p ^ (e + δ) < i
  rw [← Nat.mod_mod_of_dvd n (Nat.pow_dvd_pow p het)]
  exact (Nat.mod_le _ _).trans_lt hsmall
theorem d203 {N k t Q:ℕ}
    (hk:k ≤ N) (hlo:N - k < t) (hhi:t ≤ N) (hQt:Q ∣ t):
    Q ∣ N.descFactorial k:= by
  rw [Nat.descFactorial_eq_prod_range]
  have hmem:N - t ∈ Finset.range k:= Finset.mem_range.mpr (by omega)
  have hd:= Finset.dvd_prod_of_mem (fun r:ℕ ↦ N - r) hmem
  have heq:N - (N - t) = t:= by omega
  rw [heq] at hd
  exact hQt.trans hd
theorem d480 (s:Finset ℕ) (f:ℕ → ℕ) (B:ℕ):
    (∀ p ∈ s,p.Prime) → (∀ p ∈ s,p ^ f p ∣ B) →
      s.prod (fun p ↦ p ^ f p) ∣ B:= by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert p s hps ih =>
      intro hprime hdvd
      rw [Finset.prod_insert hps]
      have hcop:(p ^ f p).Coprime (s.prod (fun q ↦ q ^ f q)):= by
        apply Nat.coprime_prod_right_iff.mpr
        intro q hq
        apply Nat.coprime_pow_primes _ _
          (hprime p (Finset.mem_insert_self p s))
          (hprime q (Finset.mem_insert_of_mem hq))
        intro heq
        subst q
        exact hps hq
      apply hcop.mul_dvd_of_dvd_of_dvd (hdvd p (Finset.mem_insert_self p s))
      exact ih (fun q hq ↦ hprime q (Finset.mem_insert_of_mem hq))
        (fun q hq ↦ hdvd q (Finset.mem_insert_of_mem hq))
def d65 (n i j:ℕ):ℕ:=
  ((n.choose i).primeFactors.filter (fun p ↦ i ≤ p ∧ ¬ p ∣ n.choose j)).prod
    (fun p ↦ p ^ (n.choose i).factorization p)
theorem d66 {n i j:ℕ}
    (hno:¬ Common n i j):
    d65 n i j = N3.d473 i (n.choose i):= by
  classical
  have hsets:(n.choose i).primeFactors.filter (fun p ↦ i ≤ p ∧ ¬ p ∣ n.choose j) =
      (n.choose i).primeFactors.filter (fun p ↦ i ≤ p):= by
    ext p
    simp only [Finset.mem_filter]
    constructor
    · exact fun h ↦ ⟨h.1,h.2.1⟩
    · rintro ⟨hmem,hpi⟩
      refine ⟨hmem,hpi,?_⟩
      intro hpj
      exact hno ⟨p,Nat.prime_of_mem_primeFactors hmem,hpi,
        Nat.dvd_gcd (Nat.dvd_of_mem_primeFactors hmem) hpj⟩
  unfold d65 N3.d473
  rw [hsets]
end N4
namespace N4
def d661 (n i:ℕ):ℕ:=
  ((n.choose i).primeFactors.filter (fun p ↦ p < i)).prod
    (fun p ↦ p ^ (n.choose i).factorization p)
theorem d663 {n i:ℕ} (hin:i ≤ n):
    d661 n i * N3.d473 i (n.choose i) = n.choose i:= by
  classical
  unfold d661 N3.d473
  calc
    _ = (n.choose i).primeFactors.prod (fun p ↦ p ^ (n.choose i).factorization p):= by
      simpa only [Nat.not_lt] using Finset.prod_filter_mul_prod_filter_not
        (n.choose i).primeFactors (fun p ↦ p < i)
        (fun p ↦ p ^ (n.choose i).factorization p)
    _ = n.choose i:=
      (Nat.prod_primeFactors_pow_factorization (Nat.ne_of_gt (Nat.choose_pos hin))).symm
end N4
namespace N5
open N4
def d105 (N s:ℕ):ℕ:=
  ∏ h ∈ Finset.Icc 1 s,N.choose h
def d385 (n i r:ℕ):ℕ:=
  ∏ h ∈ Finset.Icc 1 (i - r - 1),(n - i + h).choose h
def d686 (n i j r s:ℕ):ℕ:=
  d105 j s * d105 (n - j) s * d385 n i r
theorem d670 {j k Q:ℕ} (hQ:0 < Q)
    (hno:j % Q ≤ (j + k) % Q):
    j % Q + k % Q = (j + k) % Q:= by
  have hj:= Nat.mod_lt j hQ
  have hk:= Nat.mod_lt k hQ
  have hmod:= Nat.add_mod j k Q
  by_cases hlt:j % Q + k % Q < Q
  · simpa only [Nat.mod_eq_of_lt hlt] using hmod.symm
  · have hle:Q ≤ j % Q + k % Q:= by omega
    have hsub:j % Q + k % Q - Q < Q:= by omega
    rw [Nat.mod_eq_sub_mod hle,Nat.mod_eq_of_lt hsub] at hmod
    omega
theorem d483 {n i j p e:ℕ}
    (_hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hp:p.Prime) (hpi:i ≤ p) (he:0 < e)
    (heval:e ≤ (n.choose i).factorization p)
    (havoid:¬ p ∣ n.choose j):
    ∃ a b c:ℕ,a < i ∧ b + c = a ∧
      p ^ e ∣ n - a ∧ p ^ e ∣ j - b ∧ p ^ e ∣ (n - j) - c:= by
  let Q:= p ^ (e + if p = i then 1 else 0)
  let a:= n % Q
  let b:= j % Q
  let c:= (n - j) % Q
  have hQ:0 < Q:= pow_pos hp.pos _
  have ha:a < i:= d482 hp hpi (by omega) he heval
  have hb:b ≤ a:= by
    by_contra h
    apply havoid
    apply B699.d477 hp (by omega)
      (by omega:1 ≤ e + if p = i then 1 else 0)
    change a < b
    omega
  have hsum:b + c = a:= by
    have hn:j + (n - j) = n:= by omega
    simpa only [hn] using d670 (j:= j) (k:= n - j) hQ
      (by simpa only [hn] using hb)
  have hpow:p ^ e ∣ Q:= Nat.pow_dvd_pow p (by omega)
  have hd:∀ N:ℕ,Q ∣ N - N % Q:= by
    intro N
    refine ⟨N / Q,?_⟩
    have hm:= Nat.mod_add_div N Q
    omega
  exact ⟨a,b,c,ha,hsum,hpow.trans (hd n),hpow.trans (hd j),
    hpow.trans (hd (n - j))⟩
theorem d479 {N h b p e:ℕ}
    (hp:p.Prime) (hhp:h < p) (hhN:h ≤ N)
    (hbh:b < h) (hdiv:p ^ e ∣ N - b):
    p ^ e ∣ N.choose h:= by
  have hd:p ^ e ∣ N.descFactorial h:=
    d203 hhN (by omega) (Nat.sub_le N b) hdiv
  rw [Nat.descFactorial_eq_factorial_mul_choose] at hd
  exact ((hp.coprime_factorial_of_lt hhp).pow_left e).dvd_of_dvd_mul_left hd
theorem d478 {N i s b p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hsi:s < i) (hiN:i ≤ N)
    (hdiv:p ^ e ∣ N - b):
    p ^ (e * (s - b)) ∣ d105 N s:= by
  have hlocal:∀ h ∈ Finset.Icc (b + 1) s,p ^ e ∣ N.choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    exact d479 hp (by omega) (by omega) (by omega) hdiv
  have hd:= Finset.prod_dvd_prod_of_dvd (s:= Finset.Icc (b + 1) s)
    (fun _ ↦ p ^ e) (fun h ↦ N.choose h) hlocal
  have hsub:Finset.Icc (b + 1) s ⊆ Finset.Icc 1 s:= by
    intro h hh
    simp only [Finset.mem_Icc] at hh ⊢
    omega
  have hd2:= hd.trans (Finset.prod_dvd_prod_of_subset _ _ _ hsub)
  simpa only [Finset.prod_const,Nat.card_Icc,Nat.add_sub_add_right,← pow_mul,
    d105] using hd2
theorem d481 {n i r a p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (ha:a < i)
    (hdiv:p ^ e ∣ n - a):
    p ^ (e * (a - r)) ∣ d385 n i r:= by
  have hlocal:∀ h ∈ Finset.Icc (i - a) (i - r - 1),
      p ^ e ∣ (n - i + h).choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    have hhN:h ≤ n - i + h:= by omega
    have hd:p ^ e ∣ (n - i + h).descFactorial h:=
      d203 hhN (by omega) (by omega) hdiv
    rw [Nat.descFactorial_eq_factorial_mul_choose] at hd
    exact ((hp.coprime_factorial_of_lt (by omega:h < p)).pow_left e).dvd_of_dvd_mul_left hd
  have hd:= Finset.prod_dvd_prod_of_dvd (s:= Finset.Icc (i - a) (i - r - 1))
    (fun _ ↦ p ^ e) (fun h ↦ (n - i + h).choose h) hlocal
  have hsub:Finset.Icc (i - a) (i - r - 1) ⊆ Finset.Icc 1 (i - r - 1):= by
    intro h hh
    simp only [Finset.mem_Icc] at hh ⊢
    omega
  have hd2:= hd.trans (Finset.prod_dvd_prod_of_subset _ _ _ hsub)
  have hcard:(Finset.Icc (i - a) (i - r - 1)).card = a - r:= by
    rw [Nat.card_Icc]
    omega
  simpa only [Finset.prod_const,hcard,← pow_mul,d385] using hd2
theorem d690 (a b c r s:ℕ) (hsplit:b + c = a):
    2 * s - r ≤ (s - b) + (s - c) + (a - r):= by
  omega
theorem d484 {n i j r s p e:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hsi:s < i) (hp:p.Prime) (hpi:i ≤ p) (he:0 < e)
    (heval:e ≤ (n.choose i).factorization p)
    (havoid:¬ p ∣ n.choose j):
    p ^ (e * (2 * s - r)) ∣ d686 n i j r s:= by
  obtain ⟨a,b,c,ha,hsum,hn,hj,hk⟩:=
    d483 hi hij hjn hp hpi he heval havoid
  have hleft:= d478 hp hpi hsi (by omega:i ≤ j) hj
  have hright:= d478 hp hpi hsi (by omega:i ≤ n - j) hk
  have hmother:= d481 (r:= r) hp hpi (by omega:i ≤ n) ha hn
  have hmul:= Nat.mul_dvd_mul (Nat.mul_dvd_mul hleft hright) hmother
  have hcover:= d690 a b c r s hsum
  have hexp:e * (2 * s - r) ≤ e * (s - b) + e * (s - c) + e * (a - r):= by
    simpa only [Nat.mul_add] using Nat.mul_le_mul_left e hcover
  have hpow:= Nat.pow_dvd_pow p hexp
  apply hpow.trans
  simpa only [pow_add,d686] using hmul
theorem d20 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i):
    d65 n i j ^ (2 * s - r) ∣ d686 n i j r s:= by
  classical
  unfold d65
  rw [← Finset.prod_pow]
  simp_rw [← pow_mul]
  apply d480
  · intro p hp
    exact Nat.prime_of_mem_primeFactors (Finset.mem_filter.mp hp).1
  · intro p hp
    obtain ⟨hmem,hpi,havoid⟩:= Finset.mem_filter.mp hp
    have hprime:= Nat.prime_of_mem_primeFactors hmem
    have hchoose:n.choose i ≠ 0:= Nat.ne_of_gt (Nat.choose_pos (by omega))
    have he:0 < (n.choose i).factorization p:= by
      have hh:= (hprime.dvd_iff_one_le_factorization hchoose).mp
        (Nat.dvd_of_mem_primeFactors hmem)
      omega
    exact d484 hi hij hjn hsi hprime hpi he le_rfl havoid
theorem d41 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    N3.d473 i (n.choose i) ^ (2 * s - r) ∣
      d686 n i j r s:= by
  rw [← d66 hno]
  exact d20 hi hij hjn hsi
theorem d106 {N i s:ℕ} (hsi:s < i) (hiN:i ≤ N):
    0 < d105 N s:= by
  unfold d105
  apply Finset.prod_pos
  intro h hh
  have:= (Finset.mem_Icc.mp hh).2
  exact Nat.choose_pos (by omega)
theorem d386 {n i r:ℕ} (hin:i ≤ n):
    0 < d385 n i r:= by
  unfold d385
  apply Finset.prod_pos
  intro h _
  exact Nat.choose_pos (by omega)
end N5
namespace N5
open N4
def d710 (s:ℕ):ℕ:= ∑ h ∈ Finset.Icc 1 s,h
def d709 (s:ℕ):ℕ:= ∏ h ∈ Finset.Icc 1 s,h.factorial
def d708 (i r s:ℕ):ℕ:=
  2 * d710 s + d710 (i - r - 1)
def d707 (i r s:ℕ):ℕ:=
  2 ^ (2 * d710 s) * (d709 s) ^ 2 *
    d709 (i - r - 1)
theorem d107 (N s:ℕ):
    d709 s * d105 N s ≤ N ^ d710 s:= by
  unfold d709 d105
  calc
    _ = ∏ h ∈ Finset.Icc 1 s,h.factorial * N.choose h:=
      (Finset.prod_mul_distrib).symm
    _ ≤ ∏ h ∈ Finset.Icc 1 s,N ^ h:= by
      apply Finset.prod_le_prod (fun _ _ ↦ Nat.zero_le _)
      intro h _
      rw [← Nat.descFactorial_eq_factorial_mul_choose]
      exact Nat.descFactorial_le_pow N h
    _ = _:= by rw [Finset.prod_pow_eq_pow_sum]; rfl
theorem d387 {n i r:ℕ} (hin:i ≤ n):
    d709 (i - r - 1) * d385 n i r ≤
      n ^ d710 (i - r - 1):= by
  unfold d709 d385
  calc
    _ = ∏ h ∈ Finset.Icc 1 (i - r - 1),
        h.factorial * (n - i + h).choose h:= (Finset.prod_mul_distrib).symm
    _ ≤ ∏ h ∈ Finset.Icc 1 (i - r - 1),n ^ h:= by
      apply Finset.prod_le_prod (fun _ _ ↦ Nat.zero_le _)
      intro h hh
      have hh':= (Finset.mem_Icc.mp hh).2
      rw [← Nat.descFactorial_eq_factorial_mul_choose]
      exact (Nat.descFactorial_le_pow (n - i + h) h).trans
        (Nat.pow_le_pow_left (by omega:n - i + h ≤ n) h)
    _ = _:= by rw [Finset.prod_pow_eq_pow_sum]; rfl
theorem d314 (j k:ℕ):
    4 * (j * k) ≤ (j + k) ^ 2:= by
  rcases le_total j k with h | h
  · have he:k = j + (k - j):= by omega
    rw [he]
    nlinarith
  · have he:j = k + (j - k):= by omega
    rw [he]
    nlinarith
theorem d689 {n i j r s:ℕ}
    (hin:i ≤ n) (hjn:j ≤ n):
    d707 i r s * d686 n i j r s ≤
      n ^ d708 i r s:= by
  let T:= d710 s
  let L:= i - r - 1
  let B:= d709 s
  have hx:= d107 j s
  have hy:= d107 (n - j) s
  have hc:B ^ 2 * (d105 j s * d105 (n - j) s) ≤
      (j * (n - j)) ^ T:= by
    calc
      _ = (B * d105 j s) * (B * d105 (n - j) s):= by ring
      _ ≤ j ^ T * (n - j) ^ T:= Nat.mul_le_mul hx hy
      _ = _:= (mul_pow _ _ _).symm
  have hjk:4 * (j * (n - j)) ≤ n ^ 2:= by
    have hn:j + (n - j) = n:= by omega
    simpa only [hn] using d314 j (n - j)
  have hchildren:
      2 ^ (2 * T) * (B ^ 2 * (d105 j s * d105 (n - j) s)) ≤
        n ^ (2 * T):= by
    calc
      _ ≤ 2 ^ (2 * T) * (j * (n - j)) ^ T:= Nat.mul_le_mul_left _ hc
      _ = (4 * (j * (n - j))) ^ T:= by
        rw [show (4:ℕ) = 2 ^ 2 by decide]
        simp only [mul_pow,pow_mul]
      _ ≤ (n ^ 2) ^ T:= Nat.pow_le_pow_left hjk T
      _ = _:= by rw [← pow_mul]
  have hm:= d387 (r:= r) hin
  calc
    d707 i r s * d686 n i j r s =
        (2 ^ (2 * T) * (B ^ 2 * (d105 j s * d105 (n - j) s))) *
          (d709 L * d385 n i r):= by
      unfold d707 d686
      dsimp only [T,B,L]
      ring
    _ ≤ n ^ (2 * T) * n ^ d710 L:= Nat.mul_le_mul hchildren hm
    _ = n ^ d708 i r s:= by
      rw [← pow_add]
      rfl
theorem d396 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    d707 i r s * N3.d473 i (n.choose i) ^ (2 * s - r) ≤
      n ^ d708 i r s:= by
  have hZ:0 < d686 n i j r s:= by
    unfold d686
    exact Nat.mul_pos (Nat.mul_pos
      (d106 hsi (by omega:i ≤ j))
      (d106 hsi (by omega:i ≤ n - j)))
      (d386 (by omega:i ≤ n))
  have hv:= Nat.le_of_dvd hZ
    (d41 hi hij hjn hsi hno)
  exact (Nat.mul_le_mul_left (d707 i r s) hv).trans
    (d689 (by omega) (by omega))
end N5
namespace N5
open N4
theorem d666 (n i:ℕ):
    d661 n i = ((Finset.range i).filter Nat.Prime).prod
      (fun p ↦ p ^ (n.choose i).factorization p):= by
  classical
  unfold d661
  apply Finset.prod_subset
  · intro p hp
    obtain ⟨hmem,hpi⟩:= Finset.mem_filter.mp hp
    exact Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hpi,
      Nat.prime_of_mem_primeFactors hmem⟩
  · intro p hp hnot
    have hpi:p < i:= Finset.mem_range.mp (Finset.mem_filter.mp hp).1
    have hpnot:p ∉ (n.choose i).primeFactors:= by
      intro hmem
      exact hnot (Finset.mem_filter.mpr ⟨hmem,hpi⟩)
    have he:(n.choose i).factorization p = 0:= by
      apply Finsupp.notMem_support_iff.mp
      simpa only [Nat.support_factorization] using hpnot
    simp only [he,pow_zero]
end N5
namespace N5
open N4
theorem d712 (s:ℕ):0 < d709 s:= by
  unfold d709
  apply Finset.prod_pos
  intro h _
  exact Nat.factorial_pos h
theorem d711 (i r s:ℕ):0 < d707 i r s:= by
  unfold d707
  exact Nat.mul_pos
    (Nat.mul_pos (Nat.pow_pos (by decide:0 < 2))
      (Nat.pow_pos (d712 s)))
    (d712 _)
theorem d160 (n:ℕ):
    ∀ k:ℕ,k ≤ n →
      n ^ (k + 1) ≤ n * n.descFactorial k +
        (∑ a ∈ Finset.range k,a) * n ^ k:= by
  intro k
  induction k with
  | zero => intro _; simp
  | succ k ih =>
      intro hkn
      have hk:k ≤ n:= by omega
      have hh:= ih hk
      have hdecomp:n * n.descFactorial k =
          n.descFactorial (k + 1) + k * n.descFactorial k:= by
        rw [Nat.descFactorial_succ,← Nat.add_mul,Nat.sub_add_cancel hk]
      have hD:n * n.descFactorial k ≤ n ^ (k + 1):= by
        simpa only [pow_succ'] using
          Nat.mul_le_mul_left n (Nat.descFactorial_le_pow n k)
      calc
        n ^ (k + 1 + 1) = n * n ^ (k + 1):= by rw [pow_succ']
        _ ≤ n * (n * n.descFactorial k +
            (∑ a ∈ Finset.range k,a) * n ^ k):= Nat.mul_le_mul_left n hh
        _ = n * (n.descFactorial (k + 1) + k * n.descFactorial k +
            (∑ a ∈ Finset.range k,a) * n ^ k):= by rw [hdecomp]
        _ = n * n.descFactorial (k + 1) + k * (n * n.descFactorial k) +
            (∑ a ∈ Finset.range k,a) * n ^ (k + 1):= by rw [pow_succ']; ring
        _ ≤ n * n.descFactorial (k + 1) + k * n ^ (k + 1) +
            (∑ a ∈ Finset.range k,a) * n ^ (k + 1):=
          Nat.add_le_add_right (Nat.add_le_add_left (Nat.mul_le_mul_left k hD) _) _
        _ = n * n.descFactorial (k + 1) +
            (∑ a ∈ Finset.range (k + 1),a) * n ^ (k + 1):= by
          rw [Finset.sum_range_succ]
          ring
theorem d467 {n i:ℕ} (hn:0 < n) (hin:i ≤ n)
    (hlarge:i * (i - 1) ≤ n):
    n ^ i ≤ 2 * n.descFactorial i:= by
  have he:= d160 n i hin
  have hs:2 * (∑ a ∈ Finset.range i,a) ≤ n:= by
    have hsum:= Finset.sum_range_id_mul_two i
    nlinarith
  have hm:= Nat.mul_le_mul_right (n ^ i) hs
  rw [pow_succ'] at he
  have hmul:n * n ^ i ≤ n * (2 * n.descFactorial i):= by
    nlinarith
  exact Nat.le_of_mul_le_mul_left hmul hn
theorem d395 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hlarge:i * (i - 1) ≤ n) (hno:¬ Common n i j):
    d707 i r s * n ^ (i * (2 * s - r)) ≤
      (2 * i.factorial) ^ (2 * s - r) *
        (d661 n i) ^ (2 * s - r) * n ^ d708 i r s:= by
  have hn:0 < n:= by omega
  have hin:i ≤ n:= by omega
  have hhalf:= d467 hn hin hlarge
  have hv:= d396 (r:= r) hi hij hjn hsi hno
  have hdesc:n.descFactorial i =
      i.factorial * (d661 n i * N3.d473 i (n.choose i)):= by
    rw [d663 hin,Nat.descFactorial_eq_factorial_mul_choose]
  calc
    _ = d707 i r s * (n ^ i) ^ (2 * s - r):= by rw [← pow_mul]
    _ ≤ d707 i r s * (2 * n.descFactorial i) ^ (2 * s - r):=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hhalf _)
    _ = (2 * i.factorial) ^ (2 * s - r) * (d661 n i) ^ (2 * s - r) *
        (d707 i r s *
          N3.d473 i (n.choose i) ^ (2 * s - r)):= by
      rw [hdesc]
      simp only [mul_pow]
      ring
    _ ≤ _:= Nat.mul_le_mul_left _ hv
end N5
namespace N5.N44
open N4
def d472 (n p:ℕ):ℕ:= p ^ (n.choose 11).factorization p
theorem d329:
    (Finset.range 11).filter Nat.Prime = ({2,3,5,7}:Finset ℕ):= by decide
theorem d662 (n:ℕ):
    d661 n 11 =
      d472 n 2 * d472 n 3 * d472 n 5 * d472 n 7:= by
  rw [d666,d329]
  simp [d472,Nat.mul_assoc]
end N5.N44
namespace N0
def product (k t:ℕ):ℕ:= ∏ i ∈ Finset.Icc 1 k,(t + i)
end N0
namespace N1
open N0
theorem d167 (k j:ℕ) (hj:j ∈ Finset.Icc 1 k):
    (∏ i ∈ (Finset.Icc 1 k).erase j,Nat.dist i j) =
      (j - 1).factorial * (k - j).factorial:= by
  have hj':= Finset.mem_Icc.mp hj
  have hsplit:(Finset.Icc 1 k).erase j =
      Finset.Icc 1 (j - 1) ∪ Finset.Icc (j + 1) k:= by
    ext i
    simp only [Finset.mem_erase,Finset.mem_Icc,Finset.mem_union]
    omega
  have hdisj:Disjoint (Finset.Icc 1 (j - 1)) (Finset.Icc (j + 1) k):= by
    apply Finset.disjoint_left.mpr
    intro i hi hi'
    simp only [Finset.mem_Icc] at hi hi'
    omega
  rw [hsplit,Finset.prod_union hdisj]
  congr 1
  · rw [← Finset.prod_Ico_id_eq_factorial]
    refine Finset.prod_bij (fun i _ ↦ j - i) ?_ ?_ ?_ ?_
    · intro i hi
      simp only [Finset.mem_Icc] at hi
      simp only [Finset.mem_Ico]
      omega
    · intro i hi i' hi' heq
      simp only [Finset.mem_Icc] at hi hi'
      omega
    · intro b hb
      simp only [Finset.mem_Ico] at hb
      refine ⟨j - b,?_,?_⟩
      · simp only [Finset.mem_Icc]
        omega
      · omega
    · intro i hi
      apply Nat.dist_eq_sub_of_le
      have hi':= Finset.mem_Icc.mp hi
      omega
  · rw [← Finset.prod_Ico_id_eq_factorial]
    refine Finset.prod_bij (fun i _ ↦ i - j) ?_ ?_ ?_ ?_
    · intro i hi
      simp only [Finset.mem_Icc] at hi
      simp only [Finset.mem_Ico]
      omega
    · intro i hi i' hi' heq
      simp only [Finset.mem_Icc] at hi hi'
      omega
    · intro b hb
      simp only [Finset.mem_Ico] at hb
      refine ⟨b + j,?_,?_⟩
      · simp only [Finset.mem_Icc]
        omega
      · omega
    · intro i hi
      apply Nat.dist_eq_sub_of_le_right
      have hi':= Finset.mem_Icc.mp hi
      omega
theorem d665 (k n p:ℕ) (hk:1 ≤ k) (hp:p.Prime):
    ∃ j ∈ Finset.Icc 1 k,
      (product k n).factorization p ≤
        (k - 1).factorial.factorization p + (n + j).factorization p:= by
  have hnon:(Finset.Icc 1 k).Nonempty:= ⟨1,Finset.mem_Icc.mpr ⟨le_rfl,hk⟩⟩
  obtain ⟨j,hj,hmax⟩:= (Finset.Icc 1 k).exists_max_image
    (fun i ↦ (n + i).factorization p) hnon
  have hterm:∀ i ∈ (Finset.Icc 1 k).erase j,
      p ^ (n + i).factorization p ∣ Nat.dist i j:= by
    intro i hi
    have hi':= (Finset.mem_erase.mp hi).2
    have hpi:p ^ (n + i).factorization p ∣ n + i:= Nat.ordProj_dvd _ _
    have hpj:p ^ (n + i).factorization p ∣ n + j:=
      (pow_dvd_pow p (hmax i hi')).trans (Nat.ordProj_dvd _ _)
    have hsub1:n + i - (n + j) = i - j:= by omega
    have hsub2:n + j - (n + i) = j - i:= by omega
    have h1:= Nat.dvd_sub hpi hpj
    have h2:= Nat.dvd_sub hpj hpi
    rw [hsub1] at h1
    rw [hsub2] at h2
    exact dvd_add h1 h2
  have hprod:= Finset.prod_dvd_prod_of_dvd (s:= (Finset.Icc 1 k).erase j) (fun i ↦ p ^ (n + i).factorization p) (fun i ↦ Nat.dist i j) hterm
  rw [d167 k j hj] at hprod
  have hfact:(j - 1).factorial * (k - j).factorial ∣ (k - 1).factorial:= by
    have hs:j - 1 + (k - j) = k - 1:= by
      have hj':= Finset.mem_Icc.mp hj
      omega
    rw [← hs]
    exact Nat.factorial_mul_factorial_dvd_factorial_add _ _
  have hpfull:= hprod.trans hfact
  rw [Finset.prod_pow_eq_pow_sum] at hpfull
  have hsum:= (hp.pow_dvd_iff_le_factorization (Nat.factorial_ne_zero (k - 1))).mp hpfull
  refine ⟨j,hj,?_⟩
  have hne:∀ i ∈ Finset.Icc 1 k,n + i ≠ 0:= by
    intro i hi
    have hi':= Finset.mem_Icc.mp hi
    omega
  rw [product,Nat.factorization_prod_apply hne]
  have hsplit:= Finset.sum_erase_add (s:= Finset.Icc 1 k)
    (f:= fun i ↦ (n + i).factorization p) hj
  omega
end N1
namespace N5
private theorem d659 {n i:ℕ} (hin:i ≤ n):
    N0.product i (n - i) = n.descFactorial i:= by
  rw [N0.product,Nat.descFactorial_eq_prod_range]
  refine Finset.prod_bij (fun j _ ↦ i - j) ?_ ?_ ?_ ?_
  · intro j hj
    simp only [Finset.mem_Icc] at hj
    simp only [Finset.mem_range]
    omega
  · intro j hj j' hj' hsame
    simp only [Finset.mem_Icc] at hj hj'
    omega
  · intro a ha
    simp only [Finset.mem_range] at ha
    refine ⟨i - a,?_,?_⟩
    · simp only [Finset.mem_Icc]
      omega
    · omega
  · intro j hj
    simp only [Finset.mem_Icc] at hj
    omega
theorem d90 {n i p:ℕ}
    (hi:1 ≤ i) (hin:i ≤ n) (hp:p.Prime):
    ∃ a < i,(n.choose i).factorization p + i.factorization p ≤
      (n - a).factorization p:= by
  obtain ⟨j,hj,hbound⟩:=
    N1.d665 i (n - i) p hi hp
  have hjBounds:= Finset.mem_Icc.mp hj
  have hchoose:n.choose i ≠ 0:= (Nat.choose_pos hin).ne'
  have hfactorial:i.factorial = i * (i - 1).factorial:= by
    simpa only [show i - 1 + 1 = i by omega] using Nat.factorial_succ (i - 1)
  have hfactorization:i.factorial.factorization p =
      i.factorization p + (i - 1).factorial.factorization p:= by
    rw [hfactorial,Nat.factorization_mul (by omega:i ≠ 0)
      (Nat.factorial_ne_zero (i - 1)),Finsupp.add_apply]
  rw [d659 hin,
    Nat.descFactorial_eq_factorial_mul_choose,
    Nat.factorization_mul (Nat.factorial_ne_zero i) hchoose,
    Finsupp.add_apply,hfactorization] at hbound
  have hposition:n - i + j = n - (i - j):= by omega
  rw [hposition] at hbound
  exact ⟨i - j,by omega,by omega⟩
theorem d91 {n i p:ℕ}
    (hi:1 ≤ i) (hin:i ≤ n) (hp:p.Prime):
    ∃ a < i,p ^ ((n.choose i).factorization p + i.factorization p) ∣ n - a:= by
  obtain ⟨a,ha,hval⟩:= d90 hi hin hp
  exact ⟨a,ha,(hp.pow_dvd_iff_le_factorization (by omega:n - a ≠ 0)).2 hval⟩
end N5
namespace N5.N44
structure d2 (n p:ℕ) where
  offset:ℕ
  cofactor:ℕ
  offset_lt:offset < 11
  cofactor_pos:1 ≤ cofactor
  equation:cofactor * d472 n p = n - offset
theorem d475 {n p:ℕ} (hn:11 ≤ n) (hp:p.Prime):
    Nonempty (d2 n p):= by
  obtain ⟨a,ha,hraw⟩:= d91 (by decide:1 ≤ 11) hn hp
  have hsubpower:d472 n p ∣
      p ^ ((n.choose 11).factorization p + (11:ℕ).factorization p):= by
    unfold d472
    exact Nat.pow_dvd_pow p (by omega)
  have hdiv:d472 n p ∣ n - a:= Nat.dvd_trans hsubpower hraw
  obtain ⟨C,hC⟩:= hdiv
  have hCpos:0 < C:= by
    apply Nat.pos_of_ne_zero
    intro hzero
    rw [hzero,Nat.mul_zero] at hC
    omega
  refine ⟨{
    offset:= a
    cofactor:= C
    offset_lt:= ha
    cofactor_pos:= by omega
    equation:= ?_ }⟩
  calc
    C * d472 n p = d472 n p * C:= Nat.mul_comm _ _
    _ = n - a:= Eq.symm hC
theorem d136 {C A n Y weight exponent:ℕ}
    (hproduct:C * A ≤ n) (hcofactor:Y ^ weight ≤ C ^ exponent):
    A ^ exponent * Y ^ weight ≤ n ^ exponent:= by
  calc
    A ^ exponent * Y ^ weight ≤ A ^ exponent * C ^ exponent:=
      Nat.mul_le_mul_left _ hcofactor
    _ = (C * A) ^ exponent:= by
      simpa only [Nat.mul_pow] using Nat.mul_comm (A ^ exponent) (C ^ exponent)
    _ ≤ n ^ exponent:= Nat.pow_le_pow_left hproduct exponent
theorem d474 {n p Y weight:ℕ} (window:d2 n p)
    (hcofactor:Y ^ weight ≤ window.cofactor ^ 1000):
    (d472 n p) ^ 1000 * Y ^ weight ≤ n ^ 1000:= by
  have hproduct:window.cofactor * d472 n p ≤ n:= by
    rw [window.equation]
    exact Nat.sub_le n window.offset
  exact d136 hproduct hcofactor
end N5.N44
namespace N5.N32
def ceilHalf (n:ℕ):ℕ:= (n + 1) / 2
theorem d713 {n a:ℕ} (hn:20 ≤ n) (ha:a < 11):
    ceilHalf n ≤ n - a ∧ n - a ≤ 2 * ceilHalf n:= by
  dsimp only [ceilHalf]
  omega
theorem d96 {n H:ℕ} (h:2 * H ≤ n):
    H ≤ ceilHalf n:= by
  dsimp only [ceilHalf]
  omega
theorem d97 {n k:ℕ} (h:(2:ℕ) ^ (k + 1) ≤ n):
    (2:ℕ) ^ k ≤ ceilHalf n:= by
  apply d96
  calc
    2 * (2:ℕ) ^ k = (2:ℕ) ^ (k + 1):= by
      rw [Nat.pow_succ]
      exact Nat.mul_comm _ _
    _ ≤ n:= h
theorem d693 {n k:ℕ} (hk:5 ≤ k) (hn:(2:ℕ) ^ k ≤ n):
    20 ≤ n:= by
  have h32:32 ≤ (2:ℕ) ^ k:= by
    change (2:ℕ) ^ 5 ≤ (2:ℕ) ^ k
    exact Nat.pow_le_pow_right (by decide) hk
  exact Nat.le_trans (by decide:20 ≤ 32) (Nat.le_trans h32 hn)
end N5.N32
namespace Math.B699.N37
open N5.N44 N5.N32
theorem d476 {n p:ℕ} (window:d2 n p):
    d472 n p ≤ n:= by
  calc
    d472 n p = 1 * d472 n p:= by rw [one_mul]
    _ ≤ window.cofactor * d472 n p:=
      Nat.mul_le_mul_right _ window.cofactor_pos
    _ = n - window.offset:= window.equation
    _ ≤ n:= Nat.sub_le _ _
theorem d40 {n p:ℕ} (hn:11 ≤ n) (hp:p.Prime):
    d472 n p ≤ n:= by
  obtain ⟨window⟩:= d475 (n:= n) (p:= p) hn hp
  exact d476 window
theorem d98 {n:ℕ} (hn:1 ≤ n):1 ≤ ceilHalf n:= by
  dsimp only [ceilHalf]
  omega
theorem d393 (n:ℕ):n ≤ 2 * ceilHalf n:= by
  dsimp only [ceilHalf]
  omega
end Math.B699.N37
namespace Math.B699.N54
theorem d714 {n Y A:ℕ} (hA:A ≤ n):
    A ^ 1000 * Y ^ 0 ≤ n ^ 1000:= by
  simpa only [pow_zero,mul_one] using Nat.pow_le_pow_left hA 1000
theorem d315 {n Y A2 A3 A5 A7:ℕ}
    (w2 w3 w5 w7:ℕ) (hY:1 ≤ Y) (hsum:640 ≤ w2 + w3 + w5 + w7)
    (h2:A2 ^ 1000 * Y ^ w2 ≤ n ^ 1000)
    (h3:A3 ^ 1000 * Y ^ w3 ≤ n ^ 1000)
    (h5:A5 ^ 1000 * Y ^ w5 ≤ n ^ 1000)
    (h7:A7 ^ 1000 * Y ^ w7 ≤ n ^ 1000):
    (A2 * A3 * A5 * A7) ^ 1000 * Y ^ 640 ≤ n ^ 4000:= by
  have hYpow:Y ^ 640 ≤ Y ^ (w2 + w3 + w5 + w7):=
    pow_le_pow_right' hY hsum
  calc
    (A2 * A3 * A5 * A7) ^ 1000 * Y ^ 640 ≤
        (A2 * A3 * A5 * A7) ^ 1000 * Y ^ (w2 + w3 + w5 + w7):=
      Nat.mul_le_mul_left _ hYpow
    _ = (A2 ^ 1000 * Y ^ w2 * (A3 ^ 1000 * Y ^ w3)) *
        (A5 ^ 1000 * Y ^ w5 * (A7 ^ 1000 * Y ^ w7)):= by
      simp only [mul_pow,pow_add]
      ring
    _ ≤ (n ^ 1000 * n ^ 1000) * (n ^ 1000 * n ^ 1000):=
      Nat.mul_le_mul (Nat.mul_le_mul h2 h3) (Nat.mul_le_mul h5 h7)
    _ = n ^ ((1000 + 1000) + (1000 + 1000)):= by
      simp only [pow_add]
    _ = n ^ 4000:= by rfl
theorem d327 {n Y A2 A3 A5 A7:ℕ}
    (hY:1 ≤ Y) (h2n:A2 ≤ n) (h3n:A3 ≤ n)
    (h5n:A5 ≤ n) (h7n:A7 ≤ n)
    (h25:A2 ^ 1000 * Y ^ 248 ≤ n ^ 1000 ∨ A5 ^ 1000 * Y ^ 252 ≤ n ^ 1000)
    (h72:A7 ^ 1000 * Y ^ 60 ≤ n ^ 1000 ∨ A2 ^ 1000 * Y ^ 330 ≤ n ^ 1000)
    (h32:A3 ^ 1000 * Y ^ 226 ≤ n ^ 1000 ∨ A2 ^ 1000 * Y ^ 268 ≤ n ^ 1000)
    (h53:A5 ^ 1000 * Y ^ 354 ≤ n ^ 1000 ∨ A3 ^ 1000 * Y ^ 228 ≤ n ^ 1000)
    (h57:A5 ^ 1000 * Y ^ 352 ≤ n ^ 1000 ∨ A7 ^ 1000 * Y ^ 216 ≤ n ^ 1000):
    (A2 * A3 * A5 * A7) ^ 1000 * Y ^ 640 ≤ n ^ 4000:= by
  have h2zero:A2 ^ 1000 * Y ^ 0 ≤ n ^ 1000:= d714 (Y:= Y) h2n
  have h3zero:A3 ^ 1000 * Y ^ 0 ≤ n ^ 1000:= d714 (Y:= Y) h3n
  have h5zero:A5 ^ 1000 * Y ^ 0 ≤ n ^ 1000:= d714 (Y:= Y) h5n
  have h7zero:A7 ^ 1000 * Y ^ 0 ≤ n ^ 1000:= d714 (Y:= Y) h7n
  rcases h25 with h25 | h25
  · rcases h72 with h72 | h72
    · rcases h32 with h32 | h32
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 248 226 354 60 hY (by decide) h25 h32 h53 h72
          · exact d315 248 226 354 216 hY (by decide) h25 h32 h53 h57
        · rcases h57 with h57 | h57
          · exact d315 248 228 352 60 hY (by decide) h25 h53 h57 h72
          · exact d315 248 228 0 216 hY (by decide) h25 h53 h5zero h57
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 268 0 354 60 hY (by decide) h32 h3zero h53 h72
          · exact d315 268 0 354 216 hY (by decide) h32 h3zero h53 h57
        · rcases h57 with h57 | h57
          · exact d315 268 228 352 60 hY (by decide) h32 h53 h57 h72
          · exact d315 268 228 0 216 hY (by decide) h32 h53 h5zero h57
    · rcases h32 with h32 | h32
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 330 226 354 0 hY (by decide) h72 h32 h53 h7zero
          · exact d315 330 226 354 216 hY (by decide) h72 h32 h53 h57
        · rcases h57 with h57 | h57
          · exact d315 330 228 352 0 hY (by decide) h72 h53 h57 h7zero
          · exact d315 330 228 0 216 hY (by decide) h72 h53 h5zero h57
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 330 0 354 0 hY (by decide) h72 h3zero h53 h7zero
          · exact d315 330 0 354 216 hY (by decide) h72 h3zero h53 h57
        · rcases h57 with h57 | h57
          · exact d315 330 228 352 0 hY (by decide) h72 h53 h57 h7zero
          · exact d315 330 228 0 216 hY (by decide) h72 h53 h5zero h57
  · rcases h72 with h72 | h72
    · rcases h32 with h32 | h32
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 0 226 354 60 hY (by decide) h2zero h32 h53 h72
          · exact d315 0 226 354 216 hY (by decide) h2zero h32 h53 h57
        · rcases h57 with h57 | h57
          · exact d315 0 228 352 60 hY (by decide) h2zero h53 h57 h72
          · exact d315 0 228 252 216 hY (by decide) h2zero h53 h25 h57
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 268 0 354 60 hY (by decide) h32 h3zero h53 h72
          · exact d315 268 0 354 216 hY (by decide) h32 h3zero h53 h57
        · rcases h57 with h57 | h57
          · exact d315 268 228 352 60 hY (by decide) h32 h53 h57 h72
          · exact d315 268 228 252 216 hY (by decide) h32 h53 h25 h57
    · rcases h32 with h32 | h32
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 330 226 354 0 hY (by decide) h72 h32 h53 h7zero
          · exact d315 330 226 354 216 hY (by decide) h72 h32 h53 h57
        · rcases h57 with h57 | h57
          · exact d315 330 228 352 0 hY (by decide) h72 h53 h57 h7zero
          · exact d315 330 228 252 216 hY (by decide) h72 h53 h25 h57
      · rcases h53 with h53 | h53
        · rcases h57 with h57 | h57
          · exact d315 330 0 354 0 hY (by decide) h72 h3zero h53 h7zero
          · exact d315 330 0 354 216 hY (by decide) h72 h3zero h53 h57
        · rcases h57 with h57 | h57
          · exact d315 330 228 352 0 hY (by decide) h72 h53 h57 h7zero
          · exact d315 330 228 252 216 hY (by decide) h72 h53 h25 h57
end Math.B699.N54
namespace Math.B699.N66
open Polynomial
noncomputable def moment (p:ℚ[X]):ℚ:=
  p.sum fun n a => a / ((n:ℚ) + 1)
@[simp] theorem moment_zero:moment (0:ℚ[X]) = 0:= by
  simp [moment]
@[simp] theorem moment_monomial (n:ℕ) (a:ℚ):
    moment (Polynomial.monomial n a) = a / ((n:ℚ) + 1):= by
  simp [moment,Polynomial.sum_monomial_index]
@[simp] theorem moment_X_pow (n:ℕ):
    moment ((X:ℚ[X]) ^ n) = 1 / ((n:ℚ) + 1):= by
  rw [Polynomial.X_pow_eq_monomial,moment_monomial]
@[simp] theorem moment_add (p q:ℚ[X]):
    moment (p + q) = moment p + moment q:= by
  unfold moment
  apply Polynomial.sum_add_index
  · intro n
    exact zero_div _
  · intro n a b
    exact add_div a b _
@[simp] theorem moment_smul (c:ℚ) (p:ℚ[X]):
    moment (c • p) = c * moment p:= by
  unfold moment
  rw [Polynomial.sum_smul_index p c _ (by intro n; exact zero_div _)]
  simpa only [smul_eq_mul,mul_div_assoc] using
    (Polynomial.smul_sum p c (fun n a => a / ((n:ℚ) + 1))).symm
noncomputable def d370:ℚ[X] →ₗ[ℚ] ℚ where
  toFun:= moment
  map_add':= moment_add
  map_smul' c p:= by
    simpa only [smul_eq_mul,RingHom.id_apply] using moment_smul c p
@[simp] theorem momentLinear_apply (p:ℚ[X]):d370 p = moment p:= rfl
@[simp] theorem moment_sub (p q:ℚ[X]):
    moment (p - q) = moment p - moment q:= by
  exact map_sub d370 p q
@[simp] theorem moment_C_mul (c:ℚ) (p:ℚ[X]):
    moment (Polynomial.C c * p) = c * moment p:= by
  simpa only [Polynomial.smul_eq_C_mul] using moment_smul c p
@[simp] theorem moment_one:moment (1:ℚ[X]) = 1:= by
  simpa only [pow_zero,Nat.cast_zero,zero_add,div_one] using moment_X_pow 0
noncomputable def d82 (a b:ℕ):ℚ[X]:=
  X ^ a * (1 - X) ^ b
theorem d84 (a b:ℕ):
    d82 a (b + 1) =
      d82 a b - d82 (a + 1) b:= by
  unfold d82
  simp only [pow_succ]
  ring
def d87 (a b:ℕ):ℚ:=
  (a.factorial:ℚ) * (b.factorial:ℚ) / ((a + b + 1).factorial:ℚ)
private theorem d253 (n:ℕ):(n.factorial:ℚ) ≠ 0:=
  Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
private theorem d394 (n:ℕ):(n:ℚ) + 1 ≠ 0:= by
  have h:((n + 1:ℕ):ℚ) ≠ 0:= Nat.cast_ne_zero.mpr (Nat.succ_ne_zero n)
  simpa only [Nat.cast_add,Nat.cast_one] using h
@[simp] theorem betaMoment_zero_right (a:ℕ):
    d87 a 0 = 1 / ((a:ℚ) + 1):= by
  unfold d87
  simp only [Nat.add_zero,Nat.factorial_zero,Nat.cast_one,mul_one]
  rw [Nat.factorial_succ]
  simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_one]
  field_simp [d253 a,d394 a] <;> ring
theorem d88 (a b:ℕ):
    d87 a (b + 1) = d87 a b - d87 (a + 1) b:= by
  have hleft:a + (b + 1) + 1 = (a + b + 1) + 1:= by
    simp only [Nat.add_assoc]
  have hright:(a + 1) + b + 1 = (a + b + 1) + 1:= by
    simp only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm]
  have hden:(a:ℚ) + (b:ℚ) + 1 + 1 ≠ 0:= by
    simpa only [Nat.cast_add,Nat.cast_one] using d394 (a + b + 1)
  unfold d87
  rw [hleft,hright]
  simp only [Nat.factorial_succ (a + b + 1),Nat.factorial_succ a,
    Nat.factorial_succ b,Nat.cast_mul,Nat.cast_add,Nat.cast_one]
  field_simp [d253 (a + b + 1),hden] <;> ring
theorem d373 (a b:ℕ):
    moment (d82 a b) = d87 a b:= by
  induction b generalizing a with
  | zero =>
      simp only [d82,pow_zero,mul_one,moment_X_pow,
        betaMoment_zero_right]
  | succ b ih =>
      rw [d84,moment_sub,ih a,ih (a + 1)]
      exact (d88 a b).symm
theorem d83 (a b c d:ℕ):
    d82 a b * d82 c d =
      d82 (a + c) (b + d):= by
  unfold d82
  simp only [pow_add]
  ring
end Math.B699.N66
namespace Math.B699.N66
open Polynomial
theorem d374 (a b:ℕ):
    0 < moment (d82 a b):= by
  rw [d373]
  unfold d87
  exact div_pos
    (mul_pos (Nat.cast_pos.mpr (Nat.factorial_pos a))
      (Nat.cast_pos.mpr (Nat.factorial_pos b)))
    (Nat.cast_pos.mpr (Nat.factorial_pos (a + b + 1)))
inductive d0:ℚ[X] → Prop
  | zero:d0 0
  | basis (a b:ℕ):d0 (d82 a b)
  | add {p q:ℚ[X]}:d0 p → d0 q → d0 (p + q)
  | scale (c:ℚ) (hc:0 ≤ c) {p:ℚ[X]}:
      d0 p → d0 (Polynomial.C c * p)
theorem d79:d0 (1:ℚ[X]):= by
  simpa only [d82,pow_zero,mul_one] using d0.basis 0 0
theorem d77 {p:ℚ[X]} (hp:d0 p):
    0 ≤ moment p:= by
  induction hp with
  | zero => simp only [moment_zero,le_refl]
  | basis a b => exact (d374 a b).le
  | @add p q hp hq ihp ihq =>
      rw [moment_add]
      exact add_nonneg ihp ihq
  | @scale c hc p hp ihp =>
      rw [moment_C_mul]
      exact mul_nonneg hc ihp
theorem d76 (a b:ℕ) {q:ℚ[X]} (hq:d0 q):
    d0 (d82 a b * q):= by
  induction hq with
  | zero => simpa only [mul_zero] using d0.zero
  | basis c d =>
      simpa only [d83] using d0.basis (a + c) (b + d)
  | @add p q hp hq ihp ihq =>
      simpa only [mul_add] using d0.add ihp ihq
  | @scale c hc p hp ihp =>
      have h:= d0.scale c hc ihp
      convert h using 1 <;> ring
theorem d78 {p q:ℚ[X]} (hp:d0 p) (hq:d0 q):
    d0 (p * q):= by
  induction hp with
  | zero => simpa only [zero_mul] using d0.zero
  | basis a b => exact d76 a b hq
  | @add p r hp hr ihp ihr =>
      simpa only [add_mul] using d0.add ihp ihr
  | @scale c hc p hp ihp =>
      simpa only [mul_assoc] using d0.scale c hc ihp
theorem d80 {p:ℚ[X]} (hp:d0 p) (n:ℕ):
    d0 (p ^ n):= by
  induction n with
  | zero => simpa only [pow_zero] using d79
  | succ n ih => simpa only [pow_succ] using d78 ih hp
theorem d377 {p q:ℚ[X]} (h:d0 (q - p)):
    moment p ≤ moment q:= by
  have h':0 ≤ moment q - moment p:= by
    simpa only [moment_sub] using d77 h
  exact sub_nonneg.mp h'
theorem d81 (F:ℚ[X]) (lam:ℚ) (hlam:0 ≤ lam)
    (hF:d0 F) (hgap:d0 (Polynomial.C lam - F)) (n:ℕ):
    d0 (Polynomial.C (lam ^ n) - F ^ n):= by
  induction n with
  | zero => simpa only [pow_zero,map_one,sub_self] using d0.zero
  | succ n ih =>
      have h:= d0.add (d0.scale lam hlam ih)
        (d78 (d80 hF n) hgap)
      convert h using 1 <;> simp only [pow_succ,map_mul] <;> ring
theorem d384 (g F:ℚ[X]) (lam:ℚ) (hlam:0 ≤ lam)
    (hg:d0 g) (hF:d0 F)
    (hgap:d0 (Polynomial.C lam - F)) (n:ℕ):
    moment (g * F ^ n) ≤ lam ^ n * moment g:= by
  have hprod:= d78 hg (d81 F lam hlam hF hgap n)
  have hsub:d0 (Polynomial.C (lam ^ n) * g - g * F ^ n):= by
    convert hprod using 1 <;> ring
  have hle:= d377 hsub
  simpa only [moment_C_mul] using hle
end Math.B699.N66
namespace Math.B699.N66
open Polynomial
noncomputable def d85:List (ℕ × ℕ × ℚ) → ℚ[X]
  | [] => 0
  | (a,b,c)::cs => Polynomial.C c * d82 a b + d85 cs
end Math.B699.N66
namespace Math.B699.N66
open Polynomial
theorem d86 {cs:List (ℕ × ℕ × ℚ)}
    (h:∀ t ∈ cs,0 ≤ t.2.2):d0 (d85 cs):= by
  induction cs with
  | nil => exact d0.zero
  | cons t cs ih =>
    exact d0.add
      (d0.scale t.2.2 (h t (by simp)) (d0.basis t.1 t.2.1))
      (ih (by intro u hu; exact h u (by simp [hu])))
end Math.B699.N66
namespace Math.B699.N18
open Polynomial Math.B699.N66
theorem cone_X:d0 (X:ℚ[X]):= by
  simpa only [d82,pow_one,pow_zero,mul_one] using d0.basis 1 0
theorem d143:d0 (1 - X:ℚ[X]):= by
  simpa only [d82,pow_zero,pow_one,one_mul] using d0.basis 0 1
noncomputable def affine (a b:ℚ):ℚ[X]:=
  Polynomial.C a * (1 - X) + Polynomial.C b * X
theorem d138 (a b:ℚ) (ha:0 ≤ a) (hb:0 ≤ b):
    d0 (affine a b):= by
  exact d0.add (d0.scale a ha d143)
    (d0.scale b hb cone_X)
theorem d430 (a b:ℚ):
    1 - affine a b = affine (1 - a) (1 - b):= by
  unfold affine
  simp only [map_sub,map_one]
  ring
theorem d139 {p:ℚ[X]} (hp:d0 p)
    (a b:ℚ) (ha:0 ≤ a) (hab:a ≤ b) (hb:b ≤ 1):
    d0 (p.comp (affine a b)):= by
  have ht:d0 (affine a b):= d138 a b ha (ha.trans hab)
  have hcomp:d0 (1 - affine a b):= by
    rw [d430]
    exact d138 (1 - a) (1 - b)
      (sub_nonneg.mpr (hab.trans hb)) (sub_nonneg.mpr hb)
  induction hp with
  | zero => simpa only [Polynomial.zero_comp] using d0.zero
  | basis i j =>
      simpa only [d82,Polynomial.mul_comp,Polynomial.pow_comp,
        Polynomial.sub_comp,Polynomial.one_comp,Polynomial.X_comp] using
        d78 (d80 ht i) (d80 hcomp j)
  | @add p q hp hq ihp ihq =>
      simpa only [Polynomial.add_comp] using d0.add ihp ihq
  | @scale c hc p hp ih =>
      simpa only [Polynomial.mul_comp,Polynomial.C_comp] using d0.scale c hc ih
noncomputable def qFactor (z:ℚ):ℚ[X]:= (1 - X) + Polynomial.C z * X
noncomputable def eFactor (z:ℚ):ℚ[X]:= 1 - Polynomial.C z * X
theorem d145 (z:ℚ) (hz:0 ≤ z):d0 (qFactor z):= by
  exact d0.add d143 (d0.scale z hz cone_X)
theorem d141 (z:ℚ) (hz:z ≤ 1):d0 (eFactor z):= by
  have h:eFactor z = qFactor (1 - z):= by
    unfold eFactor qFactor
    rw [map_sub,map_one]
    ring
  rw [h]
  exact d145 (1 - z) (sub_nonneg.mpr hz)
noncomputable def qCore (c d:ℕ) (z:ℚ):ℚ[X]:=
  X ^ (c - d) * (1 - X) ^ d * qFactor z ^ d
noncomputable def eCore (c d:ℕ) (z:ℚ):ℚ[X]:=
  X ^ d * (1 - X) ^ d * eFactor z ^ (c - d)
noncomputable def qWeight (c d delta:ℕ) (z:ℚ):ℚ[X]:=
  X ^ (c - d - 1 + delta) * (1 - X) ^ (d - delta) * qFactor z ^ (d - delta)
noncomputable def eWeight (c d delta:ℕ) (z:ℚ):ℚ[X]:=
  X ^ (d - delta) * (1 - X) ^ (d - delta) * eFactor z ^ (c - d - 1 + delta)
theorem d144 (c d:ℕ) (z:ℚ) (hz:0 ≤ z):d0 (qCore c d z):= by
  exact d78
    (d78 (d80 cone_X (c - d)) (d80 d143 d))
    (d80 (d145 z hz) d)
theorem d140 (c d:ℕ) (z:ℚ) (hz:z ≤ 1):d0 (eCore c d z):= by
  exact d78
    (d78 (d80 cone_X d) (d80 d143 d))
    (d80 (d141 z hz) (c - d))
theorem d146 (c d delta:ℕ) (z:ℚ) (hz:0 ≤ z):
    d0 (qWeight c d delta z):= by
  exact d78
    (d78 (d80 cone_X (c - d - 1 + delta))
      (d80 d143 (d - delta)))
    (d80 (d145 z hz) (d - delta))
theorem d142 (c d delta:ℕ) (z:ℚ) (hz:z ≤ 1):
    d0 (eWeight c d delta z):= by
  exact d78
    (d78 (d80 cone_X (d - delta))
      (d80 d143 (d - delta)))
    (d80 (d141 z hz) (c - d - 1 + delta))
end Math.B699.N18
namespace Math.B699.N67
open Math.B699.N66
noncomputable def d469 (A B C:ℕ):ℚ:=
  ((A + B + C + 1).factorial:ℚ) /
    ((A.factorial:ℚ) * (B.factorial:ℚ) * (C.factorial:ℚ))
private theorem d258 (n:ℕ):(n.factorial:ℚ) ≠ 0:=
  Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
theorem d109 (n r:ℕ) (hr:r ≤ n):
    (n.choose r:ℚ) = (n.factorial:ℚ) /
      ((r.factorial:ℚ) * ((n - r).factorial:ℚ)):= by
  apply (eq_div_iff (mul_ne_zero (d258 r)
    (d258 (n - r)))).2
  have h:= Nat.choose_mul_factorial_mul_factorial hr
  have hc:(n.choose r:ℚ) * (r.factorial:ℚ) * ((n - r).factorial:ℚ) =
      (n.factorial:ℚ):= by exact_mod_cast h
  simpa only [mul_assoc] using hc
theorem d452 (A B C r:ℕ) (hr:r ≤ C):
    d469 A B C * (C.choose r:ℚ) * d87 (A + C - r) B =
      ((A + B + C + 1).choose r:ℚ) * ((A + C - r).choose A:ℚ):= by
  have hrN:r ≤ A + B + C + 1:= by omega
  have hA:A ≤ A + C - r:= by omega
  rw [d109 C r hr,
    d109 (A + B + C + 1) r hrN,
    d109 (A + C - r) A hA]
  dsimp [d469,d87]
  have hsub:A + C - r - A = C - r:= by omega
  have htotal:A + C - r + B + 1 = A + B + C + 1 - r:= by omega
  rw [hsub,htotal]
  field_simp [d258]
  <;> ring
theorem d566 (A B C r:ℕ) (hr:r ≤ A):
    d469 A B C * (A.choose r:ℚ) * d87 (B + r) (A + C - r) =
      ((A + C - r).choose C:ℚ) * ((B + r).choose r:ℚ):= by
  have hC:C ≤ A + C - r:= by omega
  have hrB:r ≤ B + r:= by omega
  rw [d109 A r hr,
    d109 (A + C - r) C hC,
    d109 (B + r) r hrB]
  dsimp [d469,d87]
  have hsub:A + C - r - C = A - r:= by omega
  have hsubB:B + r - r = B:= by omega
  have htotal:B + r + (A + C - r) + 1 = A + B + C + 1:= by omega
  rw [hsub,hsubB,htotal]
  field_simp [d258]
  <;> ring
theorem d233 (A B C r:ℕ) (hr:r ≤ B):
    d469 A B C * (B.choose r:ℚ) * d87 (A + r) C =
      ((A + r).choose r:ℚ) *
        ((A + B + C + 1).choose (A + C + r + 1):ℚ):= by
  have hrA:r ≤ A + r:= by omega
  have hN:A + C + r + 1 ≤ A + B + C + 1:= by omega
  rw [d109 B r hr,
    d109 (A + r) r hrA,
    d109 (A + B + C + 1) (A + C + r + 1) hN]
  dsimp [d469,d87]
  have hsubA:A + r - r = A:= by omega
  have hsub:A + B + C + 1 - (A + C + r + 1) = B - r:= by omega
  have htotal:A + r + C + 1 = A + C + r + 1:= by omega
  rw [hsubA,hsub,htotal]
  field_simp [d258]
  <;> ring
end Math.B699.N67
namespace Math.B699.N67
open Polynomial Math.B699.N66
open scoped BigOperators
theorem d383 {ι:Type*} (s:Finset ι) (f:ι → ℚ[X]):
    moment (∑ i ∈ s,f i) = ∑ i ∈ s,moment (f i):= by
  classical
  simpa only [momentLinear_apply] using (map_sum d370 f s)
private theorem d264 (n:ℕ):(n.factorial:ℚ) ≠ 0:=
  Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
theorem d113 (n r:ℕ) (hr:r ≤ n):
    (n.choose r:ℚ) * d87 r (n - r) = 1 / ((n:ℚ) + 1):= by
  rw [d109 n r hr]
  unfold d87
  have htotal:r + (n - r) + 1 = n + 1:= by omega
  rw [htotal,Nat.factorial_succ n]
  have hn:(n:ℚ) + 1 ≠ 0:= by
    have h:((n + 1:ℕ):ℚ) ≠ 0:= Nat.cast_ne_zero.mpr (Nat.succ_ne_zero n)
    simpa only [Nat.cast_add,Nat.cast_one] using h
  simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_one]
  field_simp [d264,hn] <;> ring
theorem d63 (n:ℕ) (z:ℚ):
    ((1 - X:ℚ[X]) + Polynomial.C z * X) ^ n =
      ∑ r ∈ Finset.range (n + 1),
        Polynomial.C ((n.choose r:ℚ) * z ^ r) * d82 r (n - r):= by
  classical
  calc
    ((1 - X:ℚ[X]) + Polynomial.C z * X) ^ n =
        (Polynomial.C z * X + (1 - X)) ^ n:= by rw [add_comm]
    _ = ∑ r ∈ Finset.range (n + 1),
        (Polynomial.C z * X) ^ r * (1 - X) ^ (n - r) * (n.choose r:ℚ[X]):=
      add_pow _ _ _
    _ = _:= by
      apply Finset.sum_congr rfl
      intro r hr
      unfold d82
      rw [mul_pow,map_mul,map_pow,map_natCast]
      ring
theorem d372 (n:ℕ) (z:ℚ):
    moment (((1 - X:ℚ[X]) + Polynomial.C z * X) ^ n) =
      (1 / ((n:ℚ) + 1)) * ∑ r ∈ Finset.range (n + 1),z ^ r:= by
  classical
  rw [d63,d383]
  simp only [moment_C_mul,d373]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have hmass:= d113 n r (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))
  calc
    ((n.choose r:ℚ) * z ^ r) * d87 r (n - r) =
        z ^ r * ((n.choose r:ℚ) * d87 r (n - r)):= by ring
    _ = z ^ r * (1 / ((n:ℚ) + 1)):= by rw [hmass]
    _ = _:= by ring
theorem d431 (n:ℕ) (z:ℚ):
    (1 - z) * (∑ r ∈ Finset.range (n + 1),z ^ r) = 1 - z ^ (n + 1):= by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Finset.sum_range_succ,mul_add,ih]
      simp only [pow_succ]
      ring
theorem d378 (n:ℕ) (a z:ℚ):
    moment ((Polynomial.monomial n a).comp (Polynomial.C z * X)) =
      a * z ^ n / ((n:ℚ) + 1):= by
  rw [Polynomial.monomial_comp]
  have hpow:(Polynomial.C z * (X:ℚ[X])) ^ n = Polynomial.C (z ^ n) * X ^ n:= by
    rw [mul_pow,map_pow]
  rw [hpow,← mul_assoc,← map_mul,moment_C_mul,moment_X_pow]
  ring
theorem d382 (p:ℚ[X]) (z:ℚ):
    moment p = z * moment (p.comp (Polynomial.C z * X)) +
      (1 - z) * moment (p.comp ((1 - X) + Polynomial.C z * X)):= by
  induction p using Polynomial.induction_on' with
  | add p q ihp ihq =>
      simp only [Polynomial.add_comp,moment_add]
      rw [ihp,ihq]
      ring
  | monomial n a =>
      rw [moment_monomial,d378,Polynomial.monomial_comp,
        moment_C_mul,d372]
      have hsum:z * z ^ n +
          (1 - z) * (∑ r ∈ Finset.range (n + 1),z ^ r) = 1:= by
        rw [← pow_succ',d431]
        ring
      calc
        a / ((n:ℚ) + 1) = (a / ((n:ℚ) + 1)) * 1:= by ring
        _ = (a / ((n:ℚ) + 1)) *
            (z * z ^ n + (1 - z) * (∑ r ∈ Finset.range (n + 1),z ^ r)):= by rw [hsum]
        _ = _:= by ring
end Math.B699.N67
namespace Math.B699.N65
open Polynomial Math.B699.N66 Math.B699.N67
noncomputable def halfLeft:ℚ[X]:= Polynomial.C (1 / 2:ℚ) * X
noncomputable def d322:ℚ[X]:= Polynomial.C (1 / 2:ℚ) + Polynomial.C (1 / 2:ℚ) * X
noncomputable def d320:ℚ[X]:= (1 - X) + Polynomial.C (1 / 2:ℚ) * X
theorem d381 (p:ℚ[X]):
    moment (p.comp (1 - X)) = moment p:= by
  simpa using (d382 p (0:ℚ)).symm
theorem d321:
    d320.comp (1 - X) = d322:= by
  unfold d320 d322
  simp only [Polynomial.add_comp,Polynomial.sub_comp,Polynomial.one_comp,
    Polynomial.X_comp,Polynomial.mul_comp,Polynomial.C_comp]
  have htwo:(Polynomial.C (1 / 2:ℚ):ℚ[X]) + Polynomial.C (1 / 2:ℚ) = 1:= by
    rw [← map_add]
    norm_num
  have hsub:(1:ℚ[X]) - Polynomial.C (1 / 2:ℚ) = Polynomial.C (1 / 2:ℚ):=
    (sub_eq_iff_eq_add).2 htwo.symm
  calc
    (1:ℚ[X]) - (1 - X) + Polynomial.C (1 / 2:ℚ) * (1 - X) =
        Polynomial.C (1 / 2:ℚ) + (1 - Polynomial.C (1 / 2:ℚ)) * X:= by ring
    _ = _:= by rw [hsub]
theorem d376 (p:ℚ[X]):
    moment p = (1 / 2:ℚ) * moment (p.comp halfLeft) +
      (1 / 2:ℚ) * moment (p.comp d322):= by
  have hr:moment (p.comp d320) = moment (p.comp d322):= by
    calc
      moment (p.comp d320) =
          moment ((p.comp d320).comp (1 - X)):=
        (d381 (p.comp d320)).symm
      _ = moment (p.comp d322):= by
        rw [Polynomial.comp_assoc,d321]
  have h:= d382 p (1 / 2:ℚ)
  change moment p = (1 / 2:ℚ) * moment (p.comp halfLeft) +
    (1 - (1 / 2:ℚ)) * moment (p.comp d320) at h
  have hhalf:1 - (1 / 2:ℚ) = (1 / 2:ℚ):= by norm_num
  rw [hhalf,hr] at h
  exact h
inductive d1 (lam:ℚ):ℚ[X] → ℚ[X] → Prop
  | leaf {w f:ℚ[X]}:d0 w → d0 f →
      d0 (Polynomial.C lam - f) → d1 lam w f
  | split {w f:ℚ[X]}:
      d1 lam (w.comp halfLeft) (f.comp halfLeft) →
      d1 lam (w.comp d322) (f.comp d322) → d1 lam w f
theorem d379 (lam:ℚ) {w f:ℚ[X]}
    (certificate:d1 lam w f) (n:ℕ):
    0 ≤ moment (w * f ^ n):= by
  induction certificate with
  | @leaf w f hw hf hgap =>
      exact d77 (d78 hw (d80 hf n))
  | @split w f left right ihl ihr =>
      have h:= d376 (w * f ^ n)
      simp only [Polynomial.mul_comp,Polynomial.pow_comp] at h
      rw [h]
      exact add_nonneg (mul_nonneg (by norm_num) ihl) (mul_nonneg (by norm_num) ihr)
theorem d375 (lam:ℚ) (hlam:0 ≤ lam)
    {w f:ℚ[X]} (certificate:d1 lam w f) (n:ℕ):
    moment (w * f ^ n) ≤ lam ^ n * moment w:= by
  induction certificate with
  | @leaf w f hw hf hgap =>
      exact d384 w f lam hlam hw hf hgap n
  | @split w f left right ihl ihr =>
      have hproduct:moment (w * f ^ n) =
          (1 / 2:ℚ) * moment (w.comp halfLeft * (f.comp halfLeft) ^ n) +
          (1 / 2:ℚ) * moment (w.comp d322 * (f.comp d322) ^ n):= by
        simpa only [Polynomial.mul_comp,Polynomial.pow_comp] using d376 (w * f ^ n)
      have hweight:= d376 w
      calc
        moment (w * f ^ n) =
            (1 / 2:ℚ) * moment (w.comp halfLeft * (f.comp halfLeft) ^ n) +
            (1 / 2:ℚ) * moment (w.comp d322 * (f.comp d322) ^ n):= hproduct
        _ ≤ (1 / 2:ℚ) * (lam ^ n * moment (w.comp halfLeft)) +
            (1 / 2:ℚ) * (lam ^ n * moment (w.comp d322)):=
          add_le_add (mul_le_mul_of_nonneg_left ihl (by norm_num))
            (mul_le_mul_of_nonneg_left ihr (by norm_num))
        _ = lam ^ n * ((1 / 2:ℚ) * moment (w.comp halfLeft) +
            (1 / 2:ℚ) * moment (w.comp d322)):= by ring
        _ = lam ^ n * moment w:= by rw [← hweight]
theorem d371 (lam:ℚ) (hlam:0 ≤ lam)
    {w f:ℚ[X]} (certificate:d1 lam w f) (n:ℕ):
    |moment (w * f ^ n)| ≤ lam ^ n * moment w:= by
  rw [abs_of_nonneg (d379 lam certificate n)]
  exact d375 lam hlam certificate n
end Math.B699.N65
namespace Math.B699.N34.N80
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
def qSeedC:ℕ:= 5
def qSeedD:ℕ:= 3
def qSeedZ:ℚ:= (1:ℚ) / 4375
def qLam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def d519:ℚ[X]:= Math.B699.N18.qCore qSeedC qSeedD qSeedZ
noncomputable def d520:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 0 qSeedZ
noncomputable def d521:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 1 qSeedZ
def eSeedC:ℕ:= 5
def eSeedD:ℕ:= 3
def eSeedZ:ℚ:= (1:ℚ) / 4375
def eLam:ℚ:= (618834739845914957406423393:ℚ) / 39614081257132168796771975168
noncomputable def d210:ℚ[X]:= Math.B699.N18.eCore eSeedC eSeedD eSeedZ
noncomputable def d211:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 0 eSeedZ
noncomputable def d212:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 1 eSeedZ
end Math.B699.N34.N80
namespace Math.B699.N34.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 3317292449022542455393746944000000000000
end Math.B699.N34.N69
namespace Math.B699.N34.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(36909228879831617813000760988525390625:ℚ)/gapDen),
  (1,7,(295273831038652942504006087908203125000:ℚ)/gapDen),
  (2,6,(826127630571376395301912123678710937500:ℚ)/gapDen),
  (3,5,(1133892773563883861850814925783021875000:ℚ)/gapDen),
  (4,4,(834159295571373984129418659786401663750:ℚ)/gapDen),
  (5,3,(317363445155895638782770632848704237368:ℚ)/gapDen),
  (6,2,(49297147248269634624366598402114172828:ℚ)/gapDen),
  (7,1,(14205408044888849452781368760031496:ℚ)/gapDen),
  (8,0,(369731348118972293105074115177249:ℚ)/gapDen)
]
end Math.B699.N34.N69
namespace Math.B699.N34.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 3317292449022542455393746944000000000000
end Math.B699.N34.N70
namespace Math.B699.N34.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(369731348118972293105074115177249:ℚ)/gapDen),
  (1,7,(145961469967510567855398961764616:ℚ)/gapDen),
  (2,6,(3066173119398862843668300148508571548:ℚ)/gapDen),
  (3,5,(18073144570397805625582072178467893048:ℚ)/gapDen),
  (4,4,(44298947152573876250644748998341708550:ℚ)/gapDen),
  (5,3,(57817636381350243413549991788656947000:ℚ)/gapDen),
  (6,2,(42389552473714285118364440616295577500:ℚ)/gapDen),
  (7,1,(16555285804664137647791841254251125000:ℚ)/gapDen),
  (8,0,(2691169469009177187125260430598990625:ℚ)/gapDen)
]
end Math.B699.N34.N70
namespace Math.B699.N34.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 3317292449022542455393746944000000000000
end Math.B699.N34.N71
namespace Math.B699.N34.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(2691169469009177187125260430598990625:ℚ)/gapDen),
  (1,7,(26503425699482697346212325635332725000:ℚ)/gapDen),
  (2,6,(112026531737444203007307831283866777500:ℚ)/gapDen),
  (3,5,(265856907827544995424425303158143283000:ℚ)/gapDen),
  (4,4,(388125511746248457415587399170061388550:ℚ)/gapDen),
  (5,3,(357557011042997523340922336122041495352:ℚ)/gapDen),
  (6,2,(203307348272339034441465616632920258460:ℚ)/gapDen),
  (7,1,(65325780774702899425247501265449998600:ℚ)/gapDen),
  (8,0,(9092563347849409659925453311042382625:ℚ)/gapDen)
]
end Math.B699.N34.N71
namespace Math.B699.N34.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 3317292449022542455393746944000000000000
end Math.B699.N34.N72
namespace Math.B699.N34.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(9092563347849409659925453311042382625:ℚ)/gapDen),
  (1,7,(87569958798980032987715876934117185800:ℚ)/gapDen),
  (2,6,(360872564209885596206681647765461514140:ℚ)/gapDen),
  (3,5,(832483636375041716121875636549909704504:ℚ)/gapDen),
  (4,4,(1178243447961023974189693915762754472710:ℚ)/gapDen),
  (5,3,(1049926567061688469425057340392333864760:ℚ)/gapDen),
  (6,2,(576403945999552930753732657752502548380:ℚ)/gapDen),
  (7,1,(178574724488000175941433751503879756040:ℚ)/gapDen),
  (8,0,(23942167614913024364697160554187320097:ℚ)/gapDen)
]
end Math.B699.N34.N72
namespace Math.B699.N34.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 3317292449022542455393746944000000000000
end Math.B699.N34.N73
namespace Math.B699.N34.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(23942167614913024364697160554187320097:ℚ)/gapDen),
  (1,7,(243387806644520270822151416151973779720:ℚ)/gapDen),
  (2,6,(981519038111939315547009701427998996380:ℚ)/gapDen),
  (3,5,(2066845667428145794457251657255608872760:ℚ)/gapDen),
  (4,4,(2583645989079907815275967250345775221510:ℚ)/gapDen),
  (5,3,(2066916817265618837370901094257825378104:ℚ)/gapDen),
  (6,2,(1033458408635285298764021307678710937500:ℚ)/gapDen),
  (7,1,(295273831038652942504006087908203125000:ℚ)/gapDen),
  (8,0,(36909228879831617813000760988525390625:ℚ)/gapDen)
]
end Math.B699.N34.N73
namespace Math.B699.N34.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 758238274062295418375713587200000000
end Math.B699.N34.N7
namespace Math.B699.N34.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(11844883692363215981607322756640625:ℚ)/gapDen),
  (1,7,(94759069538905727852858582053125000:ℚ)/gapDen),
  (2,6,(331656743386170047485005037185937500:ℚ)/gapDen),
  (3,5,(651466013740116729057889549571875000:ℚ)/gapDen),
  (4,4,(778791452075393781970676033481963750:ℚ)/gapDen),
  (5,3,(578164174804532423499171599261917368:ℚ)/gapDen),
  (6,2,(260021886170266223237558392443252828:ℚ)/gapDen),
  (7,1,(64773009448057178190038771559791496:ℚ)/gapDen),
  (8,0,(6847302208023252834919031166267249:ℚ)/gapDen)
]
end Math.B699.N34.N7
namespace Math.B699.N34.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 758238274062295418375713587200000000
end Math.B699.N34.N8
namespace Math.B699.N34.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(6847302208023252834919031166267249:ℚ)/gapDen),
  (1,7,(49781121772250444924008988215311240:ℚ)/gapDen),
  (2,6,(156327211045731298911585010896744540:ℚ)/gapDen),
  (3,5,(276656491138576400407140845414015160:ℚ)/gapDen),
  (4,4,(301437065879447359434859538320292070:ℚ)/gapDen),
  (5,3,(206802527257461734273892799267233976:ℚ)/gapDen),
  (6,2,(87123921690327299434953637705166940:ℚ)/gapDen),
  (7,1,(20579900800695817066393139962936200:ℚ)/gapDen),
  (8,0,(2084540145457547238359989593632625:ℚ)/gapDen)
]
end Math.B699.N34.N8
namespace Math.B699.N34.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 758238274062295418375713587200000000
end Math.B699.N34.N9
namespace Math.B699.N34.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(2084540145457547238359989593632625:ℚ)/gapDen),
  (1,7,(12772741526624938747366693535185800:ℚ)/gapDen),
  (2,6,(32473806771831151201768512710914140:ℚ)/gapDen),
  (3,5,(43846850932998388153802434255544504:ℚ)/gapDen),
  (4,4,(33159833442092111166258963204372710:ℚ)/gapDen),
  (5,3,(13317908321168107669548495831064760:ℚ)/gapDen),
  (6,2,(2219472994958227907729262657548380:ℚ)/gapDen),
  (7,1,(271072778523688323275150556040:ℚ)/gapDen),
  (8,0,(118499233281928165605428490097:ℚ)/gapDen)
]
end Math.B699.N34.N9
namespace Math.B699.N34.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def gapDen:ℚ:= 758238274062295418375713587200000000
end Math.B699.N34.N10
namespace Math.B699.N34.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N34.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,8,(118499233281928165605428490097:ℚ)/gapDen),
  (1,7,(3655678217182373331116537379720:ℚ)/gapDen),
  (2,6,(35556567193635679874333481385996380:ℚ)/gapDen),
  (3,5,(213261146823264256539302525698072760:ℚ)/gapDen),
  (4,4,(497542584887895445248199557617121510:ℚ)/gapDen),
  (5,3,(568577025464167998841146245723218104:ℚ)/gapDen),
  (6,2,(331656743386170047485005037185937500:ℚ)/gapDen),
  (7,1,(94759069538905727852858582053125000:ℚ)/gapDen),
  (8,0,(11844883692363215981607322756640625:ℚ)/gapDen)
]
end Math.B699.N34.N10
namespace Math.B699.N34.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d144 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N69
namespace Math.B699.N34.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (5:ℚ) / 16
def lam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d144 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N70
namespace Math.B699.N34.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (5:ℚ) / 16
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d144 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N71
namespace Math.B699.N34.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d144 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N72
namespace Math.B699.N34.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (440758604932333255282947863:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d144 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N73
namespace Math.B699.N34.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (618834739845914957406423393:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d140 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N7
namespace Math.B699.N34.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (618834739845914957406423393:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d140 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N8
namespace Math.B699.N34.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (618834739845914957406423393:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d140 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N9
namespace Math.B699.N34.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N34.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 3
def seedZ:ℚ:= (1:ℚ) / 4375
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (618834739845914957406423393:ℚ) / 39614081257132168796771975168
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact Math.B699.N18.d140 seedC seedD seedZ (by norm_num [seedZ])
    |> fun h => d139 h leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N34.N10
namespace Math.B699.N34.Tree
open Polynomial Math.B699.N66 Math.B699.N65
open Math.B699.N34.N80
theorem d554:d1 qLam ((d520).comp (((halfLeft).comp d322).comp halfLeft)) ((d519).comp (((halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Math.B699.N34.N70.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N70.d348,Math.B699.N34.N70.d648,Math.B699.N34.N70.d347,Math.B699.N34.N70.seedCore,Math.B699.N34.N70.d336,Polynomial.comp_assoc] using Math.B699.N34.N70.d337)
    (by simpa only [Math.B699.N34.N71.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N71.d348,Math.B699.N34.N71.d648,Math.B699.N34.N71.d347,Math.B699.N34.N71.seedCore,Math.B699.N34.N71.d336,Polynomial.comp_assoc] using Math.B699.N34.N71.d337)
theorem d552:d1 qLam ((d520).comp ((halfLeft).comp d322)) ((d519).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((halfLeft).comp d322))) (f:= ((d519).comp ((halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d554)
    (by simpa only [Math.B699.N34.N72.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N72.d348,Math.B699.N34.N72.d648,Math.B699.N34.N72.d347,Math.B699.N34.N72.seedCore,Math.B699.N34.N72.d336,Polynomial.comp_assoc] using Math.B699.N34.N72.d337)
theorem d524:d1 qLam ((d520).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Math.B699.N34.N69.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N69.d348,Math.B699.N34.N69.d648,Math.B699.N34.N69.d347,Math.B699.N34.N69.seedCore,Math.B699.N34.N69.d336,Polynomial.comp_assoc] using Math.B699.N34.N69.d337)
    (by simpa only [Polynomial.comp_assoc] using d552)
theorem d562:d1 qLam (d520) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d520)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d524)
    (by simpa only [Math.B699.N34.N73.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N73.d348,Math.B699.N34.N73.d648,Math.B699.N34.N73.d347,Math.B699.N34.N73.seedCore,Math.B699.N34.N73.d336,Polynomial.comp_assoc] using Math.B699.N34.N73.d337)
theorem d581:d1 qLam (d520) (d519):= by
  exact d562
theorem d555:d1 qLam ((d521).comp (((halfLeft).comp d322).comp halfLeft)) ((d519).comp (((halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Math.B699.N34.N70.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N70.d349,Math.B699.N34.N70.d649,Math.B699.N34.N70.d347,Math.B699.N34.N70.seedCore,Math.B699.N34.N70.d336,Polynomial.comp_assoc] using Math.B699.N34.N70.d338)
    (by simpa only [Math.B699.N34.N71.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N71.d349,Math.B699.N34.N71.d649,Math.B699.N34.N71.d347,Math.B699.N34.N71.seedCore,Math.B699.N34.N71.d336,Polynomial.comp_assoc] using Math.B699.N34.N71.d338)
theorem d553:d1 qLam ((d521).comp ((halfLeft).comp d322)) ((d519).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((halfLeft).comp d322))) (f:= ((d519).comp ((halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d555)
    (by simpa only [Math.B699.N34.N72.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N72.d349,Math.B699.N34.N72.d649,Math.B699.N34.N72.d347,Math.B699.N34.N72.seedCore,Math.B699.N34.N72.d336,Polynomial.comp_assoc] using Math.B699.N34.N72.d338)
theorem d525:d1 qLam ((d521).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Math.B699.N34.N69.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N69.d349,Math.B699.N34.N69.d649,Math.B699.N34.N69.d347,Math.B699.N34.N69.seedCore,Math.B699.N34.N69.d336,Polynomial.comp_assoc] using Math.B699.N34.N69.d338)
    (by simpa only [Polynomial.comp_assoc] using d553)
theorem d563:d1 qLam (d521) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d521)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d525)
    (by simpa only [Math.B699.N34.N73.lam,Math.B699.N34.N80.qLam,Math.B699.N34.N73.d349,Math.B699.N34.N73.d649,Math.B699.N34.N73.d347,Math.B699.N34.N73.seedCore,Math.B699.N34.N73.d336,Polynomial.comp_assoc] using Math.B699.N34.N73.d338)
theorem d582:d1 qLam (d521) (d519):= by
  exact d563
theorem d217:d1 eLam ((d211).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N34.N8.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N8.d348,Math.B699.N34.N8.d648,Math.B699.N34.N8.d347,Math.B699.N34.N8.seedCore,Math.B699.N34.N8.d336,Polynomial.comp_assoc] using Math.B699.N34.N8.d337)
    (by simpa only [Math.B699.N34.N9.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N9.d348,Math.B699.N34.N9.d648,Math.B699.N34.N9.d347,Math.B699.N34.N9.seedCore,Math.B699.N34.N9.d336,Polynomial.comp_assoc] using Math.B699.N34.N9.d337)
theorem d215:d1 eLam ((d211).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N34.N7.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N7.d348,Math.B699.N34.N7.d648,Math.B699.N34.N7.d347,Math.B699.N34.N7.seedCore,Math.B699.N34.N7.d336,Polynomial.comp_assoc] using Math.B699.N34.N7.d337)
    (by simpa only [Polynomial.comp_assoc] using d217)
theorem d229:d1 eLam (d211) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d211)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d215)
    (by simpa only [Math.B699.N34.N10.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N10.d348,Math.B699.N34.N10.d648,Math.B699.N34.N10.d347,Math.B699.N34.N10.seedCore,Math.B699.N34.N10.d336,Polynomial.comp_assoc] using Math.B699.N34.N10.d337)
theorem d237:d1 eLam (d211) (d210):= by
  exact d229
theorem d218:d1 eLam ((d212).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N34.N8.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N8.d349,Math.B699.N34.N8.d649,Math.B699.N34.N8.d347,Math.B699.N34.N8.seedCore,Math.B699.N34.N8.d336,Polynomial.comp_assoc] using Math.B699.N34.N8.d338)
    (by simpa only [Math.B699.N34.N9.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N9.d349,Math.B699.N34.N9.d649,Math.B699.N34.N9.d347,Math.B699.N34.N9.seedCore,Math.B699.N34.N9.d336,Polynomial.comp_assoc] using Math.B699.N34.N9.d338)
theorem d216:d1 eLam ((d212).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N34.N7.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N7.d349,Math.B699.N34.N7.d649,Math.B699.N34.N7.d347,Math.B699.N34.N7.seedCore,Math.B699.N34.N7.d336,Polynomial.comp_assoc] using Math.B699.N34.N7.d338)
    (by simpa only [Polynomial.comp_assoc] using d218)
theorem d230:d1 eLam (d212) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d212)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d216)
    (by simpa only [Math.B699.N34.N10.lam,Math.B699.N34.N80.eLam,Math.B699.N34.N10.d349,Math.B699.N34.N10.d649,Math.B699.N34.N10.d347,Math.B699.N34.N10.seedCore,Math.B699.N34.N10.d336,Polynomial.comp_assoc] using Math.B699.N34.N10.d338)
theorem d238:d1 eLam (d212) (d210):= by
  exact d230
end Math.B699.N34.Tree
namespace Math.B699.N35
def d99:ℕ:= 5726930071079973414170
def d4:ℕ:= 1694801261684299070333536458252484608
def d3:ℕ:= 1476369155193264712520030439541015625
theorem d70:(5:ℕ) ^ 512 ≤ 2 ^ 1189:= by decide
theorem d72:(3:ℕ) ^ 128 ≤ 2 ^ 203:= by decide
theorem d68:(2:ℕ) ^ 289 ≤ d99 ^ 4:= by decide
theorem d69:d99 ^ 8 ≤ (2:ℕ) ^ 579:= by decide
theorem d10:0 < d3:= by decide
theorem d11:d3 ≤ d4:= by decide
theorem d12:2 * d3 ^ 6 ≤ d4 ^ 6:= by decide
end Math.B699.N35
namespace Math.B699.N6
theorem d595 (p Z N alpha a b u v:ℕ)
    (hb:0 < b) (hv:0 < v)
    (hp:p ^ b ≤ 2 ^ a) (hZ:2 ^ u ≤ Z ^ v)
    (hexponent:a * v * N ≤ u * b * alpha):p ^ N ≤ Z ^ alpha:= by
  have hpowered:(p ^ N) ^ (b * v) ≤ (Z ^ alpha) ^ (b * v):= by
    calc
      _ = (p ^ b) ^ (v * N):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ (2 ^ a) ^ (v * N):= Nat.pow_le_pow_left hp (v * N)
      _ = 2 ^ (a * v * N):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ 2 ^ (u * b * alpha):= Nat.pow_le_pow_right (by decide) hexponent
      _ = (2 ^ u) ^ (b * alpha):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ (Z ^ v) ^ (b * alpha):= Nat.pow_le_pow_left hZ (b * alpha)
      _ = (Z ^ alpha) ^ (b * v):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
  exact Iff.mp (Nat.pow_le_pow_iff_left (Nat.ne_of_gt (Nat.mul_pos hb hv))) hpowered
theorem d67 (p N alpha M H a b:ℕ)
    (hb:0 < b) (hp:p ^ b ≤ 2 ^ a)
    (hexponent:a * N * M ≤ b * H * alpha):
    (p ^ N) ^ M ≤ (2 ^ H) ^ alpha:= by
  have hpowered:((p ^ N) ^ M) ^ b ≤ ((2 ^ H) ^ alpha) ^ b:= by
    calc
      _ = (p ^ b) ^ (N * M):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ (2 ^ a) ^ (N * M):= Nat.pow_le_pow_left hp (N * M)
      _ = 2 ^ (a * N * M):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ 2 ^ (b * H * alpha):= Nat.pow_le_pow_right (by decide) hexponent
      _ = ((2 ^ H) ^ alpha) ^ b:= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
  exact Iff.mp (Nat.pow_le_pow_iff_left (Nat.ne_of_gt hb)) hpowered
theorem d354 (p Z N alpha M a b u v:ℕ)
    (hb:0 < b) (hv:0 < v)
    (hp:p ^ b ≤ 2 ^ a) (hZ:2 ^ u ≤ Z ^ v)
    (hexponent:2 * alpha * b * v + a * v * N * (M + 1) ≤ u * b * alpha * M):
    4 ^ alpha * (p ^ N) ^ (M + 1) ≤ Z ^ (alpha * M):= by
  have hleft:
      (4 ^ alpha * (p ^ N) ^ (M + 1)) ^ (b * v) =
        2 ^ (2 * alpha * b * v) * (p ^ b) ^ (v * N * (M + 1)):= by
    rw [Nat.mul_pow]
    congr 1
    · change (((2:ℕ) ^ 2) ^ alpha) ^ (b * v) = _
      simp only [← Nat.pow_mul] <;> congr 1 <;> ring
    · simp only [← Nat.pow_mul] <;> congr 1 <;> ring
  have hpowered:
      (4 ^ alpha * (p ^ N) ^ (M + 1)) ^ (b * v) ≤
        (Z ^ (alpha * M)) ^ (b * v):= by
    calc
      _ = 2 ^ (2 * alpha * b * v) * (p ^ b) ^ (v * N * (M + 1)):= hleft
      _ ≤ 2 ^ (2 * alpha * b * v) * (2 ^ a) ^ (v * N * (M + 1)):=
        Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hp (v * N * (M + 1)))
      _ = 2 ^ (2 * alpha * b * v + a * v * N * (M + 1)):= by
        simp only [← Nat.pow_mul,← Nat.pow_add] <;> congr 1 <;> ring
      _ ≤ 2 ^ (u * b * alpha * M):= Nat.pow_le_pow_right (by decide) hexponent
      _ = (2 ^ u) ^ (b * alpha * M):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
      _ ≤ (Z ^ v) ^ (b * alpha * M):= Nat.pow_le_pow_left hZ (b * alpha * M)
      _ = (Z ^ (alpha * M)) ^ (b * v):= by
        simp only [← Nat.pow_mul] <;> congr 1 <;> ring
  exact Iff.mp (Nat.pow_le_pow_iff_left (Nat.ne_of_gt (Nat.mul_pos hb hv))) hpowered
theorem d137 (p Z N alpha M H a b u v:ℕ)
    (hb:0 < b) (hv:0 < v)
    (hp:p ^ b ≤ 2 ^ a) (hZ:2 ^ u ≤ Z ^ v)
    (hrate:a * v * N ≤ u * b * alpha)
    (hbase:a * N * M ≤ b * H * alpha)
    (hlookahead:2 * alpha * b * v + a * v * N * (M + 1) ≤ u * b * alpha * M):
    p ^ N ≤ Z ^ alpha ∧
      (p ^ N) ^ M ≤ (2 ^ H) ^ alpha ∧
      4 ^ alpha * (p ^ N) ^ (M + 1) ≤ Z ^ (alpha * M):= by
  exact ⟨d595 p Z N alpha a b u v hb hv hp hZ hrate,
    d67 p N alpha M H a b hb hp hbase,
    d354 p Z N alpha M a b u v hb hv hp hZ hlookahead⟩
end Math.B699.N6
namespace Math.B699.N35
open Math.B699.N6
private theorem d701 (k:ℕ):(2:ℕ) ^ (k + 2) = 4 * (2:ℕ) ^ k:= by
  calc
    (2:ℕ) ^ (k + 2) = (2:ℕ) ^ k * 2 ^ 2:= Nat.pow_add 2 k 2
    _ = (2:ℕ) ^ k * 4:= by rw [show (2:ℕ) ^ 2 = 4 by decide]
    _ = 4 * (2:ℕ) ^ k:= Nat.mul_comm _ _
theorem d468:d99 ^ (213 - 1) ≤ 4 * (2:ℕ) ^ 15359:= by
  have h:= d67 d99 212 1 1 15361 579 8
    (by decide)
    (by
      set_option exponentiation.threshold 579 in
        exact d69)
    (by decide)
  have h212:d99 ^ 212 ≤ (2:ℕ) ^ 15361:= by
    simpa only [Nat.pow_one] using h
  calc
    d99 ^ (213 - 1) = d99 ^ 212:= rfl
    _ ≤ (2:ℕ) ^ 15361:= h212
    _ = 4 * (2:ℕ) ^ 15359:= d701 15359
theorem d453:(5:ℕ) ^ 20000 ≤ d99 ^ 646 ∧
    ((5:ℕ) ^ 20000) ^ 213 ≤ ((2:ℕ) ^ 15359) ^ 646 ∧
    (4:ℕ) ^ 646 * (5 ^ 20000) ^ (213 + 1) ≤ d99 ^ (646 * 213):= by
  exact d137 5 d99 20000 646 213 15359 1189 512 289 4
    (by decide) (by decide)
    (by
      set_option exponentiation.threshold 1189 in
        exact d70)
    (by
      set_option exponentiation.threshold 289 in
        exact d68)
    (by decide) (by decide) (by decide)
theorem d567:(3:ℕ) ^ 35000 ≤ d99 ^ 772 ∧
    ((3:ℕ) ^ 35000) ^ 213 ≤ ((2:ℕ) ^ 15359) ^ 772 ∧
    (4:ℕ) ^ 772 * (3 ^ 35000) ^ (213 + 1) ≤ d99 ^ (772 * 213):= by
  exact d137 3 d99 35000 772 213 15359 203 128 289 4
    (by decide) (by decide) d72
    (by
      set_option exponentiation.threshold 289 in
        exact d68)
    (by decide) (by decide) (by decide)
theorem p_rate:(5:ℕ) ^ 20000 ≤ d99 ^ 646:= d453.1
theorem p_base:((5:ℕ) ^ 20000) ^ 213 ≤ ((2:ℕ) ^ 15359) ^ 646:= d453.2.1
theorem d457:(4:ℕ) ^ 646 * (5 ^ 20000) ^ (213 + 1) ≤
    d99 ^ (646 * 213):= d453.2.2
theorem q_rate:(3:ℕ) ^ 35000 ≤ d99 ^ 772:= d567.1
theorem q_base:((3:ℕ) ^ 35000) ^ 213 ≤ ((2:ℕ) ^ 15359) ^ 772:= d567.2.1
theorem d573:(4:ℕ) ^ 772 * (3 ^ 35000) ^ (213 + 1) ≤
    d99 ^ (772 * 213):= d567.2.2
end Math.B699.N35
namespace Math.B699.N35
def d5:ℚ:= (d4:ℚ) / (d3:ℚ)
theorem d9:(0:ℚ) < (d3:ℚ):= by
  exact_mod_cast d10
theorem d6:(1:ℚ) ≤ d5:= by
  unfold d5
  apply (le_div_iff₀ d9).mpr
  have h:(d3:ℚ) ≤ (d4:ℚ):= by
    exact_mod_cast d11
  simpa only [one_mul] using h
theorem d8:(2:ℚ) ≤ d5 ^ 6:= by
  unfold d5
  rw [div_pow]
  apply (le_div_iff₀ (pow_pos d9 6)).mpr
  exact_mod_cast d12
theorem d7:(48:ℚ) < d5 ^ 213:= by
  have h64:(64:ℚ) ≤ d5 ^ 36:= by
    calc
      (64:ℚ) = (2:ℚ) ^ 6:= by norm_num
      _ ≤ (d5 ^ 6) ^ 6:=
        pow_le_pow_left₀ (by norm_num:(0:ℚ) ≤ 2) d8 6
      _ = d5 ^ 36:= by rw [← pow_mul]
  exact lt_of_lt_of_le (by norm_num:(48:ℚ) < 64)
    (le_trans h64 (pow_le_pow_right₀ d6 (by decide:36 ≤ 213)))
end Math.B699.N35
namespace Math.B699.N39
theorem d401 (g l t x v H:ℚ)
    (hl:0 ≤ l) (hgl:l ≤ g) (ht:0 ≤ t)
    (hid:g * x = t * v) (hv:|v| ≤ H):l * |x| ≤ t * H:= by
  have hg:0 ≤ g:= le_trans hl hgl
  have habs:g * |x| = t * |v|:= by
    simpa only [abs_mul,abs_of_nonneg hg,abs_of_nonneg ht] using congrArg abs hid
  calc
    l * |x| ≤ g * |x|:= mul_le_mul_of_nonneg_right hgl (abs_nonneg x)
    _ = t * |v|:= habs
    _ ≤ t * H:= mul_le_mul_of_nonneg_left hv ht
theorem d705 (l r k x D:ℚ)
    (hl:0 < l) (hk:0 ≤ k) (hbound:l * x ≤ D)
    (hsmall:k * D < r * l):k * x < r:= by
  apply (Rat.mul_lt_mul_left hl).mp
  calc
    l * (k * x) = k * (l * x):= by ring
    _ ≤ k * D:= mul_le_mul_of_nonneg_left hbound hk
    _ < l * r:= by simpa only [mul_comm l r] using hsmall
theorem d612 (N D:ℚ) (hD:D ≠ 0) (m:ℕ):
    (N / D) ^ m * D ^ m = N ^ m:= by
  rw [← mul_pow,div_mul_cancel₀ _ hD]
theorem d674 (a b r:ℚ)
    (ha:2 * a < r) (hb:2 * b < r):a + b < r:= by linarith
end Math.B699.N39
namespace Math.B699.N6
theorem d242 (Z Y:ℕ) (hZ:1 < Z):
    ∃ m:ℕ,4 * Y < Z ^ m:= by
  exact ⟨4 * Y,Nat.lt_pow_self hZ⟩
def d339 (Z Y:ℕ) (hZ:1 < Z):ℕ:=
  Nat.find (d242 Z Y hZ)
theorem d345 (Z Y:ℕ) (hZ:1 < Z):
    4 * Y < Z ^ d339 Z Y hZ:= by
  exact Nat.find_spec (d242 Z Y hZ)
theorem d342 (Z Y:ℕ) (hZ:1 < Z)
    {k:ℕ} (hk:k < d339 Z Y hZ):Z ^ k ≤ 4 * Y:= by
  exact Nat.le_of_not_gt (Nat.find_min (d242 Z Y hZ) hk)
theorem d343 (Z Y:ℕ) (hZ:1 < Z) (hY:0 < Y):
    0 < d339 Z Y hZ:= by
  apply Nat.pos_of_ne_zero
  intro hz
  have hthreshold:= d345 Z Y hZ
  rw [hz,Nat.pow_zero] at hthreshold
  omega
theorem d344 (Z Y:ℕ) (hZ:1 < Z) (hY:0 < Y):
    Z ^ (d339 Z Y hZ - 1) ≤ 4 * Y:= by
  have hpos:= d343 Z Y hZ hY
  exact d342 Z Y hZ (by omega)
theorem d341 (Z Y0 Y M:ℕ) (hZ:1 < Z)
    (hY:Y0 ≤ Y) (hM:0 < M) (hprevious:Z ^ (M - 1) ≤ 4 * Y0):
    M ≤ d339 Z Y hZ:= by
  apply Nat.le_of_not_gt
  intro h
  have hsmall:d339 Z Y hZ ≤ M - 1:= by omega
  have hpower:Z ^ d339 Z Y hZ ≤ Z ^ (M - 1):=
    Nat.pow_le_pow_right (by omega) hsmall
  have hupper:Z ^ d339 Z Y hZ ≤ 4 * Y:=
    Nat.le_trans hpower (Nat.le_trans hprevious (Nat.mul_le_mul_left 4 hY))
  exact Nat.not_le_of_gt (d345 Z Y hZ) hupper
theorem d355 (Z J alpha M k:ℕ)
    (hrate:J ≤ Z ^ alpha)
    (hlookahead:4 ^ alpha * J ^ (M + 1) ≤ Z ^ (alpha * M)):
    4 ^ alpha * J ^ (M + 1 + k) ≤ Z ^ (alpha * (M + k)):= by
  calc
    _ = (4 ^ alpha * J ^ (M + 1)) * J ^ k:= by
      simp only [Nat.pow_add,Nat.mul_assoc]
    _ ≤ Z ^ (alpha * M) * (Z ^ alpha) ^ k:=
      Nat.mul_le_mul hlookahead (Nat.pow_le_pow_left hrate k)
    _ = Z ^ (alpha * (M + k)):= by
      simp only [← Nat.pow_mul,← Nat.pow_add,Nat.mul_add]
theorem d95 (Z J alpha M m Y0 Y:ℕ)
    (hY:Y0 ≤ Y) (hMm:M ≤ m) (hprevious:Z ^ (m - 1) ≤ 4 * Y)
    (hrate:J ≤ Z ^ alpha) (hbase:J ^ M ≤ Y0 ^ alpha)
    (hlookahead:4 ^ alpha * J ^ (M + 1) ≤ Z ^ (alpha * M)):
    J ^ m ≤ Y ^ alpha:= by
  by_cases heq:m = M
  · rw [heq]
    exact Nat.le_trans hbase (Nat.pow_le_pow_left hY alpha)
  · let k:= m - (M + 1)
    have hm:m = M + 1 + k:= by dsimp [k]; omega
    have hpred:m - 1 = M + k:= by omega
    have hscaled:4 ^ alpha * J ^ m ≤ (Z ^ (m - 1)) ^ alpha:= by
      calc
        _ = 4 ^ alpha * J ^ (M + 1 + k):= by rw [hm]
        _ ≤ Z ^ (alpha * (M + k)):=
          d355 Z J alpha M k hrate hlookahead
        _ = (Z ^ (m - 1)) ^ alpha:= by
          rw [hpred,← Nat.pow_mul,Nat.mul_comm alpha (M + k)]
    have hcombined:= Nat.le_trans hscaled (Nat.pow_le_pow_left hprevious alpha)
    have hcancel:4 ^ alpha * J ^ m ≤ 4 ^ alpha * Y ^ alpha:= by
      simpa only [Nat.mul_pow] using hcombined
    exact Nat.le_of_mul_le_mul_left hcancel (Nat.pow_pos (by decide:0 < (4:ℕ)))
theorem d340 (Z J alpha M Y0 Y:ℕ) (hZ:1 < Z)
    (hY0:0 < Y0) (hY:Y0 ≤ Y) (hM:0 < M)
    (hprevious:Z ^ (M - 1) ≤ 4 * Y0)
    (hrate:J ≤ Z ^ alpha) (hbase:J ^ M ≤ Y0 ^ alpha)
    (hlookahead:4 ^ alpha * J ^ (M + 1) ≤ Z ^ (alpha * M)):
    J ^ d339 Z Y hZ ≤ Y ^ alpha:= by
  exact d95 Z J alpha M (d339 Z Y hZ) Y0 Y
    hY (d341 Z Y0 Y M hZ hY hM hprevious)
    (d344 Z Y hZ (Nat.lt_of_lt_of_le hY0 hY))
    hrate hbase hlookahead
end Math.B699.N6
namespace Math.B699.N19
open Math.B699.N6
theorem d664 (p e A Y k T weight:ℕ)
    (hp:0 < p) (hweight:weight ≤ T)
    (hwindow:Y ≤ p ^ e * A) (hsmall:A ^ T < Y ^ weight)
    (hcapacity:(p ^ k) ^ T ≤ Y ^ (T - weight)):k < e:= by
  apply Nat.lt_of_not_ge
  intro he
  have hupper:(p ^ e) ^ T ≤ Y ^ (T - weight):=
    Nat.le_trans (Nat.pow_le_pow_left (Nat.pow_le_pow_right hp he) T) hcapacity
  have hsmallPower:(p ^ e * A) ^ T < Y ^ T:= by
    calc
      _ = (p ^ e) ^ T * A ^ T:= Nat.mul_pow _ _ _
      _ < (p ^ e) ^ T * Y ^ weight:=
        Nat.mul_lt_mul_of_pos_left hsmall (Nat.pow_pos (Nat.pow_pos hp))
      _ ≤ Y ^ (T - weight) * Y ^ weight:= Nat.mul_le_mul_right _ hupper
      _ = Y ^ T:= by
        rw [← Nat.pow_add]
        congr 1
        omega
  exact Nat.not_lt_of_ge (Nat.pow_le_pow_left hwindow T) hsmallPower
theorem d346
    (p k T weight Z M Y0 Y e A:ℕ) (hp:0 < p) (hweight:weight ≤ T)
    (hZ:1 < Z) (hY0:0 < Y0) (hY:Y0 ≤ Y) (hM:0 < M)
    (hprevious:Z ^ (M - 1) ≤ 4 * Y0)
    (hrate:p ^ (k * T) ≤ Z ^ (T - weight))
    (hbase:(p ^ (k * T)) ^ M ≤ Y0 ^ (T - weight))
    (hlookahead:4 ^ (T - weight) * (p ^ (k * T)) ^ (M + 1) ≤
      Z ^ ((T - weight) * M))
    (hwindow:Y ≤ p ^ e * A) (hsmall:A ^ T < Y ^ weight):
    k * d339 Z Y hZ < e:= by
  have hcap:= d340 Z (p ^ (k * T)) (T - weight) M Y0 Y
    hZ hY0 hY hM hprevious hrate hbase hlookahead
  have heq:(p ^ (k * d339 Z Y hZ)) ^ T =
      (p ^ (k * T)) ^ d339 Z Y hZ:= by
    simp only [← Nat.pow_mul]
    congr 1
    ring
  exact d664 p e A Y (k * d339 Z Y hZ) T weight
    hp hweight hwindow hsmall (by rw [heq]; exact hcap)
theorem d244 (p e k A:ℕ) (hke:k ≤ e):
    p ^ k * (p ^ (e - k) * A) = p ^ e * A:= by
  have hexp:k + (e - k) = e:= by omega
  rw [← Nat.mul_assoc,← Nat.pow_add,hexp]
end Math.B699.N19
namespace Math.B699.N62
open scoped BigOperators
open Polynomial
noncomputable def d118 (n:ℕ) (a:ℕ → ℤ):ℤ[X]:=
  ∑ r ∈ Finset.range (n + 1),Polynomial.monomial r (a r)
theorem d119 (n r:ℕ) (a:ℕ → ℤ):
    (d118 n a).coeff r = if r ≤ n then a r else 0:= by
  classical
  simp [d118,Polynomial.finsetSum_coeff,Polynomial.coeff_monomial,
    Finset.sum_ite_eq',Nat.lt_succ_iff]
def d432 (A B C r:ℕ):ℤ:=
  (-1:ℤ) ^ (C + r) * ((A + B + C + 1).choose r:ℤ) *
    ((A + C - r).choose A:ℤ)
def d505 (A B C r:ℕ):ℕ:=
  (A + C - r).choose C * (B + r).choose r
def d485 (A B C r:ℕ):ℤ:=
  (-1:ℤ) ^ C * (d505 A B C r:ℤ)
def d204 (A B C r:ℕ):ℤ:=
  (-1:ℤ) ^ r * ((A + r).choose r:ℤ) *
    ((A + B + C + 1).choose (A + C + r + 1):ℤ)
noncomputable def d440 (A B C:ℕ):ℤ[X]:=
  d118 C (d432 A B C)
noncomputable def d511 (A B C:ℕ):ℤ[X]:=
  d118 A (d485 A B C)
noncomputable def d209 (A B C:ℕ):ℤ[X]:=
  d118 B (d204 A B C)
def qContent (A B C:ℕ):ℕ:=
  (Finset.range (A + 1)).gcd (d505 A B C)
@[simp] theorem pPolynomial_coeff_zero (A B C:ℕ):
    (d440 A B C).coeff 0 = (-1:ℤ) ^ C * ((A + C).choose A:ℤ):= by
  simp [d440,d119,d432]
@[simp] theorem qPolynomial_coeff_zero (A B C:ℕ):
    (d511 A B C).coeff 0 = (-1:ℤ) ^ C * ((A + C).choose C:ℤ):= by
  simp [d511,d119,d485,d505]
@[simp] theorem ePolynomial_coeff_zero (A B C:ℕ):
    (d209 A B C).coeff 0 =
      ((A + B + C + 1).choose (A + C + 1):ℤ):= by
  simp [d209,d119,d204]
theorem d489 (A B C r:ℕ) (hr:r ≤ A):
    qContent A B C ∣ d505 A B C r:= by
  exact Finset.gcd_dvd (Finset.mem_range.mpr (Nat.lt_succ_iff.mpr hr))
theorem d488 (A B C r:ℕ) (hr:r ≤ A):
    (qContent A B C:ℤ) ∣ d485 A B C r:= by
  obtain ⟨k,hk⟩:= d489 A B C r hr
  refine ⟨(-1:ℤ) ^ C * (k:ℤ),?_⟩
  simp only [d485,hk,Nat.cast_mul]
  ring
theorem d498 (A B C:ℕ):0 < qContent A B C:= by
  have hd:= d489 A B C 0 (Nat.zero_le A)
  have hp:0 < d505 A B C 0:= by
    simpa [d505] using (Nat.choose_pos (show C ≤ A + C by omega))
  apply Nat.pos_of_ne_zero
  intro hz
  rw [hz] at hd
  have hzero:d505 A B C 0 = 0:= Nat.zero_dvd.mp hd
  omega
def d323 (n:ℕ) (a:ℕ → ℤ) (x y:ℤ):ℤ:=
  ∑ r ∈ Finset.range (n + 1),a r * x ^ r * y ^ (n - r)
theorem d324 (n:ℕ) (a:ℕ → ℤ) (x y:ℤ) (hy:y ≠ 0):
    (d323 n a x y:ℝ) =
      (y:ℝ) ^ n * (d118 n a).eval₂ (Int.castRingHom ℝ)
        ((x:ℝ) / (y:ℝ)):= by
  classical
  have hyr:(y:ℝ) ≠ 0:= Int.cast_ne_zero.mpr hy
  simp only [d323,d118,Int.cast_sum,Int.cast_mul,
    Int.cast_pow,Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,
    Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have hle:r ≤ n:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  have hpow:(y:ℝ) ^ n = (y:ℝ) ^ (n - r) * (y:ℝ) ^ r:= by
    rw [← pow_add,Nat.sub_add_cancel hle]
  change (a r:ℝ) * (x:ℝ) ^ r * (y:ℝ) ^ (n - r) =
    (y:ℝ) ^ n * ((a r:ℝ) * ((x:ℝ) / (y:ℝ)) ^ r)
  rw [hpow,div_pow]
  field_simp
  <;> ring
def d508 (A B C r:ℕ):ℤ:=
  d485 A B C r / (qContent A B C:ℤ)
def d509 (A B C:ℕ) (x y:ℤ):ℤ:=
  d323 A (d508 A B C) x y
theorem d492 (A B C r:ℕ) (hr:r ≤ A):
    (qContent A B C:ℤ) * d508 A B C r = d485 A B C r:= by
  rw [d508,mul_comm]
  exact Int.ediv_mul_cancel (d488 A B C r hr)
theorem d493 (A B C:ℕ) (x y:ℤ):
    (qContent A B C:ℤ) * d509 A B C x y =
      d323 A (d485 A B C) x y:= by
  classical
  simp only [d509,d323,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  rw [← mul_assoc,← mul_assoc,d492 A B C r
    (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))]
end Math.B699.N62
namespace Math.B699.N61
open Math.B699.N62
private theorem d362 (n k:ℕ) (hn:1 ≤ n):
    (n - 1).choose k * n = n.choose k * (n - k):= by
  have h:= Nat.choose_mul_succ_eq (n - 1) k
  rwa [Nat.sub_add_cancel hn] at h
private theorem d356 (n k:ℕ) (hk:1 ≤ k) (hkn:k ≤ n):
    (n - 1).choose (k - 1) * n = n.choose k * k:= by
  have hn:1 ≤ n:= hk.trans hkn
  have h:= Nat.add_one_mul_choose_eq (n - 1) (k - 1)
  rw [Nat.sub_add_cancel hn,Nat.sub_add_cancel hk] at h
  calc
    (n - 1).choose (k - 1) * n = n * (n - 1).choose (k - 1):= by ring
    _ = n.choose k * k:= h
private theorem d358 (n k:ℕ) (hk:1 ≤ k) (hkn:k ≤ n):
    n.choose (k - 1) * (n - k + 1) = n.choose k * k:= by
  have h:= Nat.choose_succ_right_eq n (k - 1)
  rw [Nat.sub_add_cancel hk] at h
  have hsub:n - (k - 1) = n - k + 1:= by omega
  rw [hsub] at h
  exact h.symm
private theorem d357 (n k:ℕ) (hk:2 ≤ k) (hkn:k ≤ n):
    (n - 2).choose (k - 2) * n * (n - 1) = n.choose k * k * (k - 1):= by
  have h0:= d356 n k (by omega) hkn
  have h1:= d356 (n - 1) (k - 1) (by omega) (by omega)
  have hnsub:n - 1 - 1 = n - 2:= by omega
  have hksub:k - 1 - 1 = k - 2:= by omega
  rw [hnsub,hksub] at h1
  calc
    (n - 2).choose (k - 2) * n * (n - 1) =
        n * ((n - 2).choose (k - 2) * (n - 1)):= by ring
    _ = n * ((n - 1).choose (k - 1) * (k - 1)):= by rw [h1]
    _ = ((n - 1).choose (k - 1) * n) * (k - 1):= by ring
    _ = n.choose k * k * (k - 1):= by rw [h0]
private theorem d363 (n k:ℕ)
    (hn:2 ≤ n) (hk:1 ≤ k) (hkn:k ≤ n):
    (n - 2).choose (k - 1) * n * (n - 1) = n.choose k * k * (n - k):= by
  have h0:= d356 n k hk hkn
  have h1:= d362 (n - 1) (k - 1) (by omega)
  have hnsub:n - 1 - 1 = n - 2:= by omega
  have hdiff:n - 1 - (k - 1) = n - k:= by omega
  rw [hnsub,hdiff] at h1
  calc
    (n - 2).choose (k - 1) * n * (n - 1) =
        n * ((n - 2).choose (k - 1) * (n - 1)):= by ring
    _ = n * ((n - 1).choose (k - 1) * (n - k)):= by rw [h1]
    _ = ((n - 1).choose (k - 1) * n) * (n - k):= by ring
    _ = n.choose k * k * (n - k):= by rw [h0]
private theorem d359 (n k:ℕ) (hk:2 ≤ k) (hkn:k ≤ n):
    n.choose (k - 2) * (n - k + 1) * (n - k + 2) = n.choose k * k * (k - 1):= by
  have h0:= d358 n k (by omega) hkn
  have h1:= d358 n (k - 1) (by omega) (by omega)
  have hksub:k - 1 - 1 = k - 2:= by omega
  have hdiff:n - (k - 1) + 1 = n - k + 2:= by omega
  rw [hksub,hdiff] at h1
  calc
    n.choose (k - 2) * (n - k + 1) * (n - k + 2) =
        (n.choose (k - 2) * (n - k + 2)) * (n - k + 1):= by ring
    _ = (n.choose (k - 1) * (k - 1)) * (n - k + 1):= by rw [h1]
    _ = (n.choose (k - 1) * (n - k + 1)) * (k - 1):= by ring
    _ = n.choose k * k * (k - 1):= by rw [h0]
private theorem d506 (u v r:ℕ):
    d505 u v u r = (2 * u - r).choose u * (v + r).choose r:= by
  simp only [d505,two_mul]
def d667 (u v r:ℕ):ℕ:=
  (2 * u + v + 1).choose r * (2 * u - r).choose u
theorem d434 (u v r:ℕ):
    d432 u v u r = (-1:ℤ) ^ (u + r) * (d667 u v r:ℤ):= by
  have htop:u + v + u + 1 = 2 * u + v + 1:= by omega
  have hdouble:u + u = 2 * u:= by omega
  simp only [d432,d667,htop,hdouble,Nat.cast_mul]
  ring
theorem d441 (u v r:ℕ) (hr:r ≤ u):
    (d440 u v u).coeff r = (-1:ℤ) ^ (u + r) * (d667 u v r:ℤ):= by
  rw [d440,d119,if_pos hr]
  exact d434 u v r
theorem d512 (u v r:ℕ) (hr:r ≤ u):
    (d511 u v u).coeff r = (-1:ℤ) ^ u * (d505 u v u r:ℤ):= by
  rw [d511,d119,if_pos hr]
  rfl
theorem d576 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    d505 (u - 1) (v + 1) (u - 1) r * (2 * u - r) * (2 * u - r - 1) * (v + 1) =
      d505 u v u r * u * (u - r) * (v + r + 1):= by
  by_cases heq:r = u
  · subst r
    have hz:(u - 1 + (u - 1) - u).choose (u - 1) = 0:=
      Nat.choose_eq_zero_of_lt (by omega)
    simp [d505,hz]
  · have hcentral:= d363 (2 * u - r) u (by omega) (by omega) (by omega)
    have hdiff:2 * u - r - u = u - r:= by omega
    rw [hdiff] at hcentral
    have houter:= d362 (v + r + 1) r (by omega)
    have hone:v + r + 1 - 1 = v + r:= by omega
    have hv:v + r + 1 - r = v + 1:= by omega
    rw [hone,hv] at houter
    have houter':(v + 1 + r).choose r * (v + 1) = (v + r).choose r * (v + r + 1):= by
      have ht:v + 1 + r = v + r + 1:= by omega
      simpa only [ht] using houter.symm
    rw [d506,d506]
    have hprev:2 * (u - 1) - r = 2 * u - r - 2:= by omega
    rw [hprev]
    calc
      (2 * u - r - 2).choose (u - 1) * (v + 1 + r).choose r *
          (2 * u - r) * (2 * u - r - 1) * (v + 1) =
        ((2 * u - r - 2).choose (u - 1) * (2 * u - r) * (2 * u - r - 1)) *
          ((v + 1 + r).choose r * (v + 1)):= by ring
      _ = ((2 * u - r).choose u * u * (u - r)) *
          ((v + r).choose r * (v + r + 1)):= by rw [hcentral,houter']
      _ = (2 * u - r).choose u * (v + r).choose r * u * (u - r) * (v + r + 1):= by ring
theorem d577 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u) (hr1:1 ≤ r):
    d505 (u - 1) (v + 1) (u - 1) (r - 1) * (2 * u - r) * (v + 1) =
      d505 u v u r * u * r:= by
  have hcentral:= d356 (2 * u - r) u (by omega) (by omega)
  have houter:= d358 (v + r) r hr1 (by omega)
  have hv:v + r - r + 1 = v + 1:= by omega
  rw [hv] at houter
  rw [d506,d506]
  have hprev:2 * (u - 1) - (r - 1) = 2 * u - r - 1:= by omega
  have hsum:v + 1 + (r - 1) = v + r:= by omega
  rw [hprev,hsum]
  calc
    (2 * u - r - 1).choose (u - 1) * (v + r).choose (r - 1) * (2 * u - r) * (v + 1) =
      ((2 * u - r - 1).choose (u - 1) * (2 * u - r)) *
        ((v + r).choose (r - 1) * (v + 1)):= by ring
    _ = ((2 * u - r).choose u * u) * ((v + r).choose r * r):= by rw [hcentral,houter]
    _ = (2 * u - r).choose u * (v + r).choose r * u * r:= by ring
theorem d579 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u) (hr2:2 ≤ r):
    d505 (u - 2) (v + 2) (u - 2) (r - 2) *
        (2 * u - r) * (2 * u - r - 1) * (v + 1) * (v + 2) =
      d505 u v u r * u * (u - 1) * r * (r - 1):= by
  have hcentral:= d357 (2 * u - r) u hu (by omega)
  have houter:= d359 (v + r) r hr2 (by omega)
  have hv1:v + r - r + 1 = v + 1:= by omega
  have hv2:v + r - r + 2 = v + 2:= by omega
  rw [hv1,hv2] at houter
  rw [d506,d506]
  have hprev:2 * (u - 2) - (r - 2) = 2 * u - r - 2:= by omega
  have hsum:v + 2 + (r - 2) = v + r:= by omega
  rw [hprev,hsum]
  calc
    (2 * u - r - 2).choose (u - 2) * (v + r).choose (r - 2) *
        (2 * u - r) * (2 * u - r - 1) * (v + 1) * (v + 2) =
      ((2 * u - r - 2).choose (u - 2) * (2 * u - r) * (2 * u - r - 1)) *
        ((v + r).choose (r - 2) * (v + 1) * (v + 2)):= by ring
    _ = ((2 * u - r).choose u * u * (u - 1)) *
        ((v + r).choose r * r * (r - 1)):= by rw [hcentral,houter]
    _ = (2 * u - r).choose u * (v + r).choose r * u * (u - 1) * r * (r - 1):= by ring
theorem d460 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    d667 (u - 1) (v + 1) r *
        (2 * u + v + 1) * (2 * u - r) * (2 * u - r - 1) =
      d667 u v r * u * (u - r) * (2 * u + v + 1 - r):= by
  by_cases heq:r = u
  · subst r
    have hz:(2 * (u - 1) - u).choose (u - 1) = 0:=
      Nat.choose_eq_zero_of_lt (by omega)
    simp [d667,hz]
  · have hcentral:= d363 (2 * u - r) u (by omega) (by omega) (by omega)
    have hdiff:2 * u - r - u = u - r:= by omega
    rw [hdiff] at hcentral
    have houter:= d362 (2 * u + v + 1) r (by omega)
    unfold d667
    have hN:2 * (u - 1) + (v + 1) + 1 = 2 * u + v + 1 - 1:= by omega
    have hL:2 * (u - 1) - r = 2 * u - r - 2:= by omega
    rw [hN,hL]
    calc
      (2 * u + v + 1 - 1).choose r * (2 * u - r - 2).choose (u - 1) *
          (2 * u + v + 1) * (2 * u - r) * (2 * u - r - 1) =
        ((2 * u + v + 1 - 1).choose r * (2 * u + v + 1)) *
          ((2 * u - r - 2).choose (u - 1) * (2 * u - r) * (2 * u - r - 1)):= by ring
      _ = ((2 * u + v + 1).choose r * (2 * u + v + 1 - r)) *
          ((2 * u - r).choose u * u * (u - r)):= by rw [houter,hcentral]
      _ = (2 * u + v + 1).choose r * (2 * u - r).choose u *
          u * (u - r) * (2 * u + v + 1 - r):= by ring
theorem d461 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u) (hr1:1 ≤ r):
    d667 (u - 1) (v + 1) (r - 1) * (2 * u + v + 1) * (2 * u - r) =
      d667 u v r * u * r:= by
  have hcentral:= d356 (2 * u - r) u (by omega) (by omega)
  have houter:= d356 (2 * u + v + 1) r hr1 (by omega)
  unfold d667
  have hN:2 * (u - 1) + (v + 1) + 1 = 2 * u + v + 1 - 1:= by omega
  have hL:2 * (u - 1) - (r - 1) = 2 * u - r - 1:= by omega
  rw [hN,hL]
  calc
    (2 * u + v + 1 - 1).choose (r - 1) * (2 * u - r - 1).choose (u - 1) *
        (2 * u + v + 1) * (2 * u - r) =
      ((2 * u + v + 1 - 1).choose (r - 1) * (2 * u + v + 1)) *
        ((2 * u - r - 1).choose (u - 1) * (2 * u - r)):= by ring
    _ = ((2 * u + v + 1).choose r * r) * ((2 * u - r).choose u * u):= by rw [houter,hcentral]
    _ = (2 * u + v + 1).choose r * (2 * u - r).choose u * u * r:= by ring
theorem d463 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u) (hr2:2 ≤ r):
    d667 (u - 2) (v + 2) (r - 2) *
        (2 * u + v + 1) * (2 * u + v + 1 - 1) * (2 * u - r) * (2 * u - r - 1) =
      d667 u v r * u * (u - 1) * r * (r - 1):= by
  have hcentral:= d357 (2 * u - r) u hu (by omega)
  have houter:= d357 (2 * u + v + 1) r hr2 (by omega)
  unfold d667
  have hN:2 * (u - 2) + (v + 2) + 1 = 2 * u + v + 1 - 2:= by omega
  have hL:2 * (u - 2) - (r - 2) = 2 * u - r - 2:= by omega
  rw [hN,hL]
  calc
    (2 * u + v + 1 - 2).choose (r - 2) * (2 * u - r - 2).choose (u - 2) *
        (2 * u + v + 1) * (2 * u + v + 1 - 1) * (2 * u - r) * (2 * u - r - 1) =
      ((2 * u + v + 1 - 2).choose (r - 2) * (2 * u + v + 1) * (2 * u + v + 1 - 1)) *
        ((2 * u - r - 2).choose (u - 2) * (2 * u - r) * (2 * u - r - 1)):= by ring
    _ = ((2 * u + v + 1).choose r * r * (r - 1)) *
        ((2 * u - r).choose u * u * (u - 1)):= by rw [houter,hcentral]
    _ = (2 * u + v + 1).choose r * (2 * u - r).choose u * u * (u - 1) * r * (r - 1):= by ring
end Math.B699.N61
namespace Math.B699.N59
open Math.B699.N62
open Math.B699.N61
def d640 (u:ℕ):ℤ:= (u:ℤ) * ((u:ℤ) - 1)
def d638 (u:ℕ):ℤ:= ((u:ℤ) - 1) * (2 * (u:ℤ) - 1)
def d639 (u v:ℕ):ℤ:= ((v:ℤ) + 2) * (2 * (u:ℤ) + (v:ℤ))
def qCurrent (u v r:ℕ):ℤ:= d505 u v u r
def d517 (u v r:ℕ):ℤ:= d505 (u - 1) (v + 1) (u - 1) r
def d516 (u v r:ℕ):ℤ:=
  if 1 ≤ r then (d505 (u - 1) (v + 1) (u - 1) (r - 1):ℤ) else 0
def d518 (u v r:ℕ):ℤ:=
  if 2 ≤ r then (d505 (u - 2) (v + 2) (u - 2) (r - 2):ℤ) else 0
def pCurrent (u v r:ℕ):ℤ:= d667 u v r
def d446 (u v r:ℕ):ℤ:= d667 (u - 1) (v + 1) r
def d445 (u v r:ℕ):ℤ:=
  if 1 ≤ r then (d667 (u - 1) (v + 1) (r - 1):ℤ) else 0
def d447 (u v r:ℕ):ℤ:=
  if 2 ≤ r then (d667 (u - 2) (v + 2) (r - 2):ℤ) else 0
theorem d641 (u:ℕ) (hu:2 ≤ u):d640 u ≠ 0:= by
  have hui:(2:ℤ) ≤ (u:ℤ):= by exact_mod_cast hu
  unfold d640
  exact mul_ne_zero (by omega) (by omega)
private theorem d564 (U V R cur a b c:ℤ)
    (hU:2 ≤ U) (hV:0 ≤ V) (hR:R ≤ U)
    (ha:a * (2 * U - R) * (2 * U - R - 1) * (V + 1) =
      cur * U * (U - R) * (V + R + 1))
    (hb:b * (2 * U - R) * (V + 1) = cur * U * R)
    (hc:c * (2 * U - R) * (2 * U - R - 1) * (V + 1) * (V + 2) =
      cur * U * (U - 1) * R * (R - 1)):
    U * (U - 1) * cur + ((U - 1) * (2 * U - 1)) * b =
      2 * ((U - 1) * (2 * U - 1)) * a + ((V + 2) * (2 * U + V)) * c:= by
  let L:ℤ:= 2 * U - R
  let D:ℤ:= L * (L - 1) * (V + 1) * (V + 2)
  have hL:0 < L:= by dsimp [L]; omega
  have hL1:0 < L - 1:= by dsimp [L]; omega
  have hV1:0 < V + 1:= by omega
  have hV2:0 < V + 2:= by omega
  have hD:D ≠ 0:= ne_of_gt (mul_pos (mul_pos (mul_pos hL hL1) hV1) hV2)
  have hda:D * a = cur * U * (U - R) * (V + R + 1) * (V + 2):= by
    calc
      D * a = (a * (2 * U - R) * (2 * U - R - 1) * (V + 1)) * (V + 2):= by dsimp [D,L]; ring
      _ = cur * U * (U - R) * (V + R + 1) * (V + 2):= by rw [ha]
  have hdb:D * b = cur * U * R * (L - 1) * (V + 2):= by
    calc
      D * b = (b * (2 * U - R) * (V + 1)) * (L - 1) * (V + 2):= by dsimp [D,L]; ring
      _ = cur * U * R * (L - 1) * (V + 2):= by rw [hb]
  have hdc:D * c = cur * U * (U - 1) * R * (R - 1):= by
    calc
      D * c = c * (2 * U - R) * (2 * U - R - 1) * (V + 1) * (V + 2):= by dsimp [D,L]; ring
      _ = cur * U * (U - 1) * R * (R - 1):= hc
  apply mul_left_cancel₀ hD
  calc
    D * (U * (U - 1) * cur + ((U - 1) * (2 * U - 1)) * b) =
      D * U * (U - 1) * cur + ((U - 1) * (2 * U - 1)) * (D * b):= by ring
    _ = D * U * (U - 1) * cur +
      ((U - 1) * (2 * U - 1)) * (cur * U * R * (L - 1) * (V + 2)):= by rw [hdb]
    _ = 2 * ((U - 1) * (2 * U - 1)) * (cur * U * (U - R) * (V + R + 1) * (V + 2)) +
      ((V + 2) * (2 * U + V)) * (cur * U * (U - 1) * R * (R - 1)):= by dsimp [D,L]; ring
    _ = 2 * ((U - 1) * (2 * U - 1)) * (D * a) + ((V + 2) * (2 * U + V)) * (D * c):= by
      rw [hda,hdc]
    _ = D * (2 * ((U - 1) * (2 * U - 1)) * a + ((V + 2) * (2 * U + V)) * c):= by ring
private theorem d450 (U V R cur a b c:ℤ)
    (hU:2 ≤ U) (hV:0 ≤ V) (hR:R ≤ U)
    (ha:a * (2 * U + V + 1) * (2 * U - R) * (2 * U - R - 1) =
      cur * U * (U - R) * (2 * U + V + 1 - R))
    (hb:b * (2 * U + V + 1) * (2 * U - R) = cur * U * R)
    (hc:c * (2 * U + V + 1) * (2 * U + V) * (2 * U - R) * (2 * U - R - 1) =
      cur * U * (U - 1) * R * (R - 1)):
    U * (U - 1) * cur = 2 * ((U - 1) * (2 * U - 1)) * a +
      ((U - 1) * (2 * U - 1)) * b + ((V + 2) * (2 * U + V)) * c:= by
  let N:ℤ:= 2 * U + V + 1
  let L:ℤ:= 2 * U - R
  let D:ℤ:= N * (N - 1) * L * (L - 1)
  have hN:0 < N:= by dsimp [N]; omega
  have hN1:0 < N - 1:= by dsimp [N]; omega
  have hL:0 < L:= by dsimp [L]; omega
  have hL1:0 < L - 1:= by dsimp [L]; omega
  have hD:D ≠ 0:= ne_of_gt (mul_pos (mul_pos (mul_pos hN hN1) hL) hL1)
  have hda:D * a = cur * U * (U - R) * (N - R) * (N - 1):= by
    calc
      D * a = (a * (2 * U + V + 1) * (2 * U - R) * (2 * U - R - 1)) * (N - 1):= by dsimp [D,N,L]; ring
      _ = cur * U * (U - R) * (N - R) * (N - 1):= by rw [ha]
  have hdb:D * b = cur * U * R * (N - 1) * (L - 1):= by
    calc
      D * b = (b * (2 * U + V + 1) * (2 * U - R)) * (N - 1) * (L - 1):= by dsimp [D,N,L]; ring
      _ = cur * U * R * (N - 1) * (L - 1):= by rw [hb]
  have hdc:D * c = cur * U * (U - 1) * R * (R - 1):= by
    calc
      D * c = c * (2 * U + V + 1) * (2 * U + V) * (2 * U - R) * (2 * U - R - 1):= by dsimp [D,N,L]; ring
      _ = cur * U * (U - 1) * R * (R - 1):= hc
  apply mul_left_cancel₀ hD
  calc
    D * (U * (U - 1) * cur) =
      2 * ((U - 1) * (2 * U - 1)) * (cur * U * (U - R) * (N - R) * (N - 1)) +
        ((U - 1) * (2 * U - 1)) * (cur * U * R * (N - 1) * (L - 1)) +
          ((V + 2) * (2 * U + V)) * (cur * U * (U - 1) * R * (R - 1)):= by dsimp [D,N,L]; ring
    _ = 2 * ((U - 1) * (2 * U - 1)) * (D * a) +
        ((U - 1) * (2 * U - 1)) * (D * b) + ((V + 2) * (2 * U + V)) * (D * c):= by
      rw [hda,hdb,hdc]
    _ = D * (2 * ((U - 1) * (2 * U - 1)) * a +
        ((U - 1) * (2 * U - 1)) * b + ((V + 2) * (2 * U + V)) * c):= by ring
theorem d574 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    d640 u * qCurrent u v r + d638 u * d516 u v r =
      2 * d638 u * d517 u v r + d639 u v * d518 u v r:= by
  have hL:r ≤ 2 * u:= by omega
  have hL1:1 ≤ 2 * u - r:= by omega
  have hU1:1 ≤ u:= by omega
  unfold d640 d638 d639
  apply d564 (u:ℤ) (v:ℤ) (r:ℤ)
  · exact_mod_cast hu
  · exact_mod_cast Nat.zero_le v
  · exact_mod_cast hr
  · have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d576 u v r hu hr)
    simpa only [qCurrent,d517,Nat.cast_mul,Nat.cast_add,Nat.cast_sub hL,
      Nat.cast_sub hL1,Nat.cast_sub hr,Nat.cast_one,Nat.cast_ofNat] using hc
  · by_cases hr1:1 ≤ r
    · have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d577 u v r hu hr hr1)
      simpa only [qCurrent,d516,if_pos hr1,Nat.cast_mul,Nat.cast_add,
        Nat.cast_sub hL,Nat.cast_one,Nat.cast_ofNat] using hc
    · have hz:r = 0:= by omega
      subst r
      simp [qCurrent,d516]
  · by_cases hr2:2 ≤ r
    · have hr1:1 ≤ r:= by omega
      have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d579 u v r hu hr hr2)
      simpa only [qCurrent,d518,if_pos hr2,Nat.cast_mul,Nat.cast_add,
        Nat.cast_sub hL,Nat.cast_sub hL1,Nat.cast_sub hU1,Nat.cast_sub hr1,
        Nat.cast_one,Nat.cast_ofNat] using hc
    · have hz:r = 0 ∨ r = 1:= by omega
      rcases hz with hz | hz <;> subst r <;> simp [qCurrent,d518]
theorem d458 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    d640 u * pCurrent u v r = 2 * d638 u * d446 u v r +
      d638 u * d445 u v r + d639 u v * d447 u v r:= by
  have hL:r ≤ 2 * u:= by omega
  have hL1:1 ≤ 2 * u - r:= by omega
  have hU1:1 ≤ u:= by omega
  have hN:1 ≤ 2 * u + v + 1:= by omega
  have hNr:r ≤ 2 * u + v + 1:= by omega
  unfold d640 d638 d639
  apply d450 (u:ℤ) (v:ℤ) (r:ℤ)
  · exact_mod_cast hu
  · exact_mod_cast Nat.zero_le v
  · exact_mod_cast hr
  · have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d460 u v r hu hr)
    simpa only [pCurrent,d446,Nat.cast_mul,Nat.cast_add,
      Nat.cast_sub hL,Nat.cast_sub hL1,Nat.cast_sub hr,Nat.cast_sub hNr,
      Nat.cast_one,Nat.cast_ofNat] using hc
  · by_cases hr1:1 ≤ r
    · have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d461 u v r hu hr hr1)
      simpa only [pCurrent,d445,if_pos hr1,Nat.cast_mul,Nat.cast_add,
        Nat.cast_sub hL,Nat.cast_one,Nat.cast_ofNat] using hc
    · have hz:r = 0:= by omega
      subst r
      simp [pCurrent,d445]
  · by_cases hr2:2 ≤ r
    · have hr1:1 ≤ r:= by omega
      have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d463 u v r hu hr hr2)
      simpa only [pCurrent,d447,if_pos hr2,Nat.cast_mul,Nat.cast_add,
        Nat.cast_sub hN,Nat.cast_sub hL,Nat.cast_sub hL1,Nat.cast_sub hU1,
        Nat.cast_sub hr1,Nat.cast_one,Nat.cast_ofNat,add_sub_cancel_right] using hc
    · have hz:r = 0 ∨ r = 1:= by omega
      rcases hz with hz | hz <;> subst r <;> simp [pCurrent,d447]
end Math.B699.N59
namespace Math.B699.N59
open Polynomial
open Math.B699.N62
open Math.B699.N61
private theorem d660 (u r:ℕ) (hu:1 ≤ u):
    (-1:ℤ) ^ (u - 1 + r) = -((-1:ℤ) ^ (u + r)):= by
  have he:u + r = (u - 1 + r) + 1:= by omega
  rw [he,pow_succ]
  ring
private theorem d565 (u v r:ℕ) (hr:u < r):
    (d511 u v u).coeff r = 0:= by
  simp only [d511,d119,if_neg (not_le.mpr hr)]
private theorem d451 (u v r:ℕ) (hr:u < r):
    (d440 u v u).coeff r = 0:= by
  simp only [d440,d119,if_neg (not_le.mpr hr)]
private theorem d575 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (d511 (u - 1) (v + 1) (u - 1)).coeff r =
      -((-1:ℤ) ^ u) * d517 u v r:= by
  by_cases hm:r ≤ u - 1
  · have hs:(-1:ℤ) ^ (u - 1) = -((-1:ℤ) ^ u):= by
      simpa only [Nat.add_zero] using d660 u 0 (by omega)
    simpa only [d517,hs] using
      (d512 (u - 1) (v + 1) r hm)
  · have he:r = u:= by omega
    subst r
    have hz:d505 (u - 1) (v + 1) (u - 1) u = 0:= by
      have hc:(u - 1 + (u - 1) - u).choose (u - 1) = 0:=
        Nat.choose_eq_zero_of_lt (by omega)
      simp [d505,hc]
    rw [d565 _ _ _ (by omega)]
    simp [d517,hz]
private theorem d459 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (d440 (u - 1) (v + 1) (u - 1)).coeff r =
      -((-1:ℤ) ^ (u + r)) * d446 u v r:= by
  by_cases hm:r ≤ u - 1
  · simpa only [d446,d660 u r (by omega)] using
      (d441 (u - 1) (v + 1) r hm)
  · have he:r = u:= by omega
    subst r
    have hz:d667 (u - 1) (v + 1) u = 0:= by
      have hc:(2 * (u - 1) - u).choose (u - 1) = 0:= Nat.choose_eq_zero_of_lt (by omega)
      simp [d667,hc]
    rw [d451 _ _ _ (by omega)]
    simp [d446,hz]
private theorem d578 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (if 1 ≤ r then (d511 (u - 1) (v + 1) (u - 1)).coeff (r - 1) else 0) =
      -((-1:ℤ) ^ u) * d516 u v r:= by
  by_cases hs:1 ≤ r
  · simp only [d516,if_pos hs]
    rw [d512 _ _ _ (by omega)]
    have hp:(-1:ℤ) ^ (u - 1) = -((-1:ℤ) ^ u):= by
      simpa only [Nat.add_zero] using d660 u 0 (by omega)
    rw [hp]
  · simp [d516,hs]
private theorem d462 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (if 1 ≤ r then (d440 (u - 1) (v + 1) (u - 1)).coeff (r - 1) else 0) =
      (-1:ℤ) ^ (u + r) * d445 u v r:= by
  by_cases hs:1 ≤ r
  · simp only [d445,if_pos hs]
    rw [d441 _ _ _ (by omega)]
    have hp:(-1:ℤ) ^ (u - 1 + (r - 1)) = (-1:ℤ) ^ (u + r):= by
      rw [neg_one_pow_eq_pow_mod_two (u - 1 + (r - 1)),
        neg_one_pow_eq_pow_mod_two (u + r)]
      congr 1
      omega
    rw [hp]
  · simp [d445,hs]
private theorem d580 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (if 2 ≤ r then (d511 (u - 2) (v + 2) (u - 2)).coeff (r - 2) else 0) =
      (-1:ℤ) ^ u * d518 u v r:= by
  by_cases hs:2 ≤ r
  · simp only [d518,if_pos hs]
    rw [d512 _ _ _ (by omega)]
    have hp:(-1:ℤ) ^ (u - 2) = (-1:ℤ) ^ u:= by
      rw [neg_one_pow_eq_pow_mod_two (u - 2),neg_one_pow_eq_pow_mod_two u]
      congr 1
      omega
    rw [hp]
  · simp [d518,hs]
private theorem d464 (u v r:ℕ) (hu:2 ≤ u) (hr:r ≤ u):
    (if 2 ≤ r then (d440 (u - 2) (v + 2) (u - 2)).coeff (r - 2) else 0) =
      (-1:ℤ) ^ (u + r) * d447 u v r:= by
  by_cases hs:2 ≤ r
  · simp only [d447,if_pos hs]
    rw [d441 _ _ _ (by omega)]
    have hp:(-1:ℤ) ^ (u - 2 + (r - 2)) = (-1:ℤ) ^ (u + r):= by
      rw [neg_one_pow_eq_pow_mod_two (u - 2 + (r - 2)),
        neg_one_pow_eq_pow_mod_two (u + r)]
      congr 1
      omega
    rw [hp]
  · simp [d447,hs]
private theorem d117 (F:ℤ[X]) (r:ℕ):
    ((C (2:ℤ) - X) * F).coeff r =
      2 * F.coeff r - (if 1 ≤ r then F.coeff (r - 1) else 0):= by
  rw [sub_mul,Polynomial.coeff_sub,Polynomial.coeff_C_mul]
  have hx:(X * F).coeff r = if 1 ≤ r then F.coeff (r - 1) else 0:= by
    simpa only [pow_one] using Polynomial.coeff_X_pow_mul' F 1 r
  rw [hx]
theorem d514 (u v:ℕ) (hu:2 ≤ u):
    C (d640 u) * d511 u v u =
      -(C (d638 u) * ((C (2:ℤ) - X) * d511 (u - 1) (v + 1) (u - 1))) +
        C (d639 u v) * (X ^ 2 * d511 (u - 2) (v + 2) (u - 2)):= by
  apply Polynomial.ext
  intro r
  simp only [Polynomial.coeff_C_mul,Polynomial.coeff_add,Polynomial.coeff_neg,
    d117,Polynomial.coeff_X_pow_mul']
  by_cases hr:r ≤ u
  · rw [d512 u v r hr,
      d575 u v r hu hr,d578 u v r hu hr,d580 u v r hu hr]
    have hm:= d574 u v r hu hr
    dsimp [qCurrent] at hm
    linear_combination ((-1:ℤ) ^ u) * hm
  · have hr1:1 ≤ r:= by omega
    have hr2:2 ≤ r:= by omega
    rw [d565 u v r (by omega),d565 (u - 1) (v + 1) r (by omega),
      if_pos hr1,d565 (u - 1) (v + 1) (r - 1) (by omega),
      if_pos hr2,d565 (u - 2) (v + 2) (r - 2) (by omega)]
    ring
theorem d443 (u v:ℕ) (hu:2 ≤ u):
    C (d640 u) * d440 u v u =
      -(C (d638 u) * ((C (2:ℤ) - X) * d440 (u - 1) (v + 1) (u - 1))) +
        C (d639 u v) * (X ^ 2 * d440 (u - 2) (v + 2) (u - 2)):= by
  apply Polynomial.ext
  intro r
  simp only [Polynomial.coeff_C_mul,Polynomial.coeff_add,Polynomial.coeff_neg,
    d117,Polynomial.coeff_X_pow_mul']
  by_cases hr:r ≤ u
  · rw [d441 u v r hr,
      d459 u v r hu hr,d462 u v r hu hr,d464 u v r hu hr]
    have hm:= d458 u v r hu hr
    dsimp [pCurrent] at hm
    linear_combination ((-1:ℤ) ^ (u + r)) * hm
  · have hr1:1 ≤ r:= by omega
    have hr2:2 ≤ r:= by omega
    rw [d451 u v r (by omega),d451 (u - 1) (v + 1) r (by omega),
      if_pos hr1,d451 (u - 1) (v + 1) (r - 1) (by omega),
      if_pos hr2,d451 (u - 2) (v + 2) (r - 2) (by omega)]
    ring
end Math.B699.N59
namespace Math.B699.N59
open Polynomial
open Math.B699.N62
noncomputable def d632 (u v:ℕ):ℤ[X]:=
  d440 u v u * d511 (u - 1) (v + 1) (u - 1) -
    d440 (u - 1) (v + 1) (u - 1) * d511 u v u
def d165 (u v:ℕ):ℕ:=
  (2 * u + v).choose (2 * u - 1) * (2 * u).choose u
def d161 (u v:ℕ):ℤ:=
  (-1:ℤ) ^ (u + 1) * (d165 u v:ℤ)
private theorem d111 (n k:ℕ) (hk:1 ≤ k) (hkn:k ≤ n):
    (n - 1).choose (k - 1) * n = n.choose k * k:= by
  have hn:1 ≤ n:= hk.trans hkn
  have h:= Nat.add_one_mul_choose_eq (n - 1) (k - 1)
  rw [Nat.sub_add_cancel hn,Nat.sub_add_cancel hk] at h
  calc
    (n - 1).choose (k - 1) * n = n * (n - 1).choose (k - 1):= by ring
    _ = n.choose k * k:= h
private theorem d112 (n k:ℕ) (hk:1 ≤ k) (hkn:k ≤ n):
    n.choose (k - 1) * (n - k + 1) = n.choose k * k:= by
  have h:= Nat.choose_succ_right_eq n (k - 1)
  rw [Nat.sub_add_cancel hk] at h
  have hd:n - (k - 1) = n - k + 1:= by omega
  rw [hd] at h
  exact h.symm
theorem d166 (u v:ℕ) (hu:2 ≤ u):
    u * (u - 1) * d165 u v =
      (v + 2) * (2 * u + v) * d165 (u - 1) (v + 1):= by
  have ha0:= d111 (2 * u + v) (2 * u - 1) (by omega) (by omega)
  have ha1:= d112 (2 * u + v - 1) (2 * u - 1 - 1) (by omega) (by omega)
  have hkm1:2 * u - 1 - 1 = 2 * u - 2:= by omega
  have hkm2:2 * u - 1 - 1 - 1 = 2 * u - 3:= by omega
  have hfactor:2 * u + v - 1 - (2 * u - 1 - 1) + 1 = v + 2:= by omega
  rw [hkm1] at ha0
  rw [hkm2,hfactor,hkm1] at ha1
  have ha:(2 * u + v - 1).choose (2 * u - 3) * (2 * u + v) * (v + 2) =
      (2 * u + v).choose (2 * u - 1) * (2 * u - 1) * (2 * u - 2):= by
    calc
      (2 * u + v - 1).choose (2 * u - 3) * (2 * u + v) * (v + 2) =
        ((2 * u + v - 1).choose (2 * u - 3) * (v + 2)) * (2 * u + v):= by ring
      _ = ((2 * u + v - 1).choose (2 * u - 2) * (2 * u - 2)) * (2 * u + v):= by rw [ha1]
      _ = ((2 * u + v - 1).choose (2 * u - 2) * (2 * u + v)) * (2 * u - 2):= by ring
      _ = (2 * u + v).choose (2 * u - 1) * (2 * u - 1) * (2 * u - 2):= by rw [ha0]
  have hb0:= d111 (2 * u - 1) u (by omega) (by omega)
  have hnn:2 * u - 1 - 1 = 2 * u - 2:= by omega
  rw [hnn] at hb0
  have hb1:= Nat.choose_mul_succ_eq (2 * u - 1) u
  have hns:2 * u - 1 + 1 = 2 * u:= by omega
  have hdiff:2 * u - u = u:= by omega
  rw [hns,hdiff] at hb1
  have hb:(2 * u - 2).choose (u - 1) * 2 * (2 * u - 1) = (2 * u).choose u * u:= by
    calc
      (2 * u - 2).choose (u - 1) * 2 * (2 * u - 1) =
        ((2 * u - 2).choose (u - 1) * (2 * u - 1)) * 2:= by ring
      _ = ((2 * u - 1).choose u * u) * 2:= by rw [hb0]
      _ = (2 * u - 1).choose u * (2 * u):= by ring
      _ = (2 * u).choose u * u:= hb1
  have htop:2 * (u - 1) + (v + 1) = 2 * u + v - 1:= by omega
  have hbottom:2 * (u - 1) - 1 = 2 * u - 3:= by omega
  have hcentral:2 * (u - 1) = 2 * u - 2:= by omega
  unfold d165
  rw [htop,hbottom,hcentral]
  symm
  calc
    (v + 2) * (2 * u + v) *
        ((2 * u + v - 1).choose (2 * u - 3) * (2 * u - 2).choose (u - 1)) =
      ((2 * u + v - 1).choose (2 * u - 3) * (2 * u + v) * (v + 2)) *
        (2 * u - 2).choose (u - 1):= by ring
    _ = ((2 * u + v).choose (2 * u - 1) * (2 * u - 1) * (2 * u - 2)) *
        (2 * u - 2).choose (u - 1):= by rw [ha]
    _ = (2 * u + v).choose (2 * u - 1) * (u - 1) *
        ((2 * u - 2).choose (u - 1) * 2 * (2 * u - 1)):= by rw [← hcentral]; ring
    _ = (2 * u + v).choose (2 * u - 1) * (u - 1) * ((2 * u).choose u * u):= by rw [hb]
    _ = u * (u - 1) * ((2 * u + v).choose (2 * u - 1) * (2 * u).choose u):= by ring
theorem d164 (u v:ℕ) (hu:2 ≤ u):
    d640 u * d161 u v =
      -(d639 u v) * d161 (u - 1) (v + 1):= by
  have hu1:1 ≤ u:= by omega
  have hc:= congrArg (fun n:ℕ => (n:ℤ)) (d166 u v hu)
  simp only [Nat.cast_mul,Nat.cast_add,Nat.cast_sub hu1,Nat.cast_one,Nat.cast_ofNat] at hc
  unfold d640 d639 d161
  rw [Nat.sub_add_cancel hu1,pow_succ]
  linear_combination -((-1:ℤ) ^ u) * hc
theorem d162 (u v:ℕ) (hu:1 ≤ u):d161 u v ≠ 0:= by
  have ha:(2 * u + v).choose (2 * u - 1) ≠ 0:= Nat.ne_of_gt (Nat.choose_pos (by omega))
  have hb:(2 * u).choose u ≠ 0:= Nat.ne_of_gt (Nat.choose_pos (by omega))
  have hm:d165 u v ≠ 0:= Nat.mul_ne_zero ha hb
  exact mul_ne_zero (pow_ne_zero _ (by norm_num)) (Nat.cast_ne_zero.mpr hm)
theorem d635 (u v:ℕ) (hu:2 ≤ u):
    C (d640 u) * d632 u v =
      -(C (d639 u v) * (X ^ 2 * d632 (u - 1) (v + 1))):= by
  have hp:= d443 u v hu
  have hq:= d514 u v hu
  have hs:u - 1 - 1 = u - 2:= by omega
  have hv:v + 1 + 1 = v + 2:= by omega
  unfold d632
  rw [hs,hv]
  linear_combination
    (d511 (u - 1) (v + 1) (u - 1)) * hp -
      (d440 (u - 1) (v + 1) (u - 1)) * hq
private theorem d444 (v:ℕ):d440 0 v 0 = 1:= by
  simp [d440,d118,d432]
private theorem d515 (v:ℕ):d511 0 v 0 = 1:= by
  simp [d511,d118,d485,d505]
private theorem d442 (v:ℕ):
    d440 1 v 1 = C (-2:ℤ) + C ((v:ℤ) + 3) * X:= by
  norm_num [d440,d118,Finset.sum_range_succ,d432,
    Nat.choose_one_right,← Polynomial.C_mul_X_pow_eq_monomial,map_add,map_mul,map_neg]
  <;> ring
private theorem d513 (v:ℕ):
    d511 1 v 1 = C (-2:ℤ) - C ((v:ℤ) + 1) * X:= by
  norm_num [d511,d118,Finset.sum_range_succ,d485,d505,
    Nat.choose_one_right,← Polynomial.C_mul_X_pow_eq_monomial,map_add,map_mul,map_neg]
  <;> ring
theorem d163 (v:ℕ):d161 1 v = 2 * ((v:ℤ) + 2):= by
  norm_num [d161,d165,Nat.choose_one_right]
  <;> ring
private theorem d634 (v:ℕ):
    d632 1 v = C (d161 1 v) * X ^ (2 * 1 - 1):= by
  simp only [d632,Nat.sub_self,d442,d513,
    d444,d515,d163]
  norm_num [map_add,map_mul]
  <;> ring
private theorem d636 (t v:ℕ):
    d632 (t + 1) v = C (d161 (t + 1) v) * X ^ (2 * (t + 1) - 1):= by
  induction t generalizing v with
  | zero => simpa using d634 v
  | succ t ih =>
    let u:ℕ:= t + 2
    change d632 u v = C (d161 u v) * X ^ (2 * u - 1)
    have hu:2 ≤ u:= by dsimp [u]; omega
    have hs:u - 1 = t + 1:= by dsimp [u]
    have hprev:d632 (u - 1) (v + 1) =
        C (d161 (u - 1) (v + 1)) * X ^ (2 * (u - 1) - 1):= by
      simpa only [hs] using ih (v + 1)
    have hrec:= d635 u v hu
    rw [hprev] at hrec
    have hscale:(C (d640 u):ℤ[X]) ≠ 0:= Polynomial.C_ne_zero.mpr (d641 u hu)
    have hmatch:C (d640 u) * (C (d161 u v) * X ^ (2 * u - 1)) =
        -(C (d639 u v) * (X ^ 2 *
          (C (d161 (u - 1) (v + 1)) * X ^ (2 * (u - 1) - 1)))):= by
      calc
        C (d640 u) * (C (d161 u v) * X ^ (2 * u - 1)) =
          C (d640 u * d161 u v) * X ^ (2 * u - 1):= by simp only [map_mul]; ring
        _ = C (-(d639 u v) * d161 (u - 1) (v + 1)) * X ^ (2 * u - 1):= by
          rw [d164 u v hu]
        _ = -(C (d639 u v) * (X ^ 2 *
            (C (d161 (u - 1) (v + 1)) * X ^ (2 * (u - 1) - 1)))):= by
          have he:2 * u - 1 = 2 + (2 * (u - 1) - 1):= by omega
          rw [he,pow_add]
          simp only [map_mul,map_neg]
          ring
    apply mul_left_cancel₀ hscale
    exact hrec.trans hmatch.symm
theorem d633 (u v:ℕ) (hu:1 ≤ u):
    d632 u v = C (d161 u v) * X ^ (2 * u - 1):= by
  simpa only [Nat.sub_add_cancel hu] using d636 (u - 1) v
end Math.B699.N59
namespace Math.B699.N59
open Polynomial
open Math.B699.N62
def d629 (u v:ℕ) (x y:ℤ):ℤ:=
  d323 u (d432 u v u) x y *
      d323 (u - 1) (d485 (u - 1) (v + 1) (u - 1)) x y -
    d323 (u - 1) (d432 (u - 1) (v + 1) (u - 1)) x y *
      d323 u (d485 u v u) x y
private theorem d455 (u v:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (d323 u (d432 u v u) x y:ℝ) =
      (y:ℝ) ^ u * (d440 u v u).eval₂ (Int.castRingHom ℝ) ((x:ℝ) / (y:ℝ)):= by
  simpa only [d440] using d324 u (d432 u v u) x y hy
private theorem d570 (u v:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (d323 u (d485 u v u) x y:ℝ) =
      (y:ℝ) ^ u * (d511 u v u).eval₂ (Int.castRingHom ℝ) ((x:ℝ) / (y:ℝ)):= by
  simpa only [d511] using d324 u (d485 u v u) x y hy
theorem d630 (u v:ℕ) (hu:1 ≤ u)
    (x y:ℤ) (hy:y ≠ 0):
    d629 u v x y = d161 u v * x ^ (2 * u - 1):= by
  let z:ℝ:= (x:ℝ) / (y:ℝ)
  have hyr:(y:ℝ) ≠ 0:= Int.cast_ne_zero.mpr hy
  have hp:= congrArg (fun P:ℤ[X] => P.eval₂ (Int.castRingHom ℝ) z)
    (d633 u v hu)
  have heval:
      (d440 u v u).eval₂ (Int.castRingHom ℝ) z *
          (d511 (u - 1) (v + 1) (u - 1)).eval₂ (Int.castRingHom ℝ) z -
        (d440 (u - 1) (v + 1) (u - 1)).eval₂ (Int.castRingHom ℝ) z *
          (d511 u v u).eval₂ (Int.castRingHom ℝ) z =
        (d161 u v:ℝ) * z ^ (2 * u - 1):= by
    simpa only [d632,Polynomial.eval₂_sub,Polynomial.eval₂_mul,
      Polynomial.eval₂_C,Polynomial.eval₂_X_pow,Int.coe_castRingHom] using hp
  have hreal:(d629 u v x y:ℝ) =
      (d161 u v:ℝ) * (x:ℝ) ^ (2 * u - 1):= by
    calc
      (d629 u v x y:ℝ) =
        (y:ℝ) ^ u * (y:ℝ) ^ (u - 1) *
          ((d440 u v u).eval₂ (Int.castRingHom ℝ) z *
              (d511 (u - 1) (v + 1) (u - 1)).eval₂ (Int.castRingHom ℝ) z -
            (d440 (u - 1) (v + 1) (u - 1)).eval₂ (Int.castRingHom ℝ) z *
              (d511 u v u).eval₂ (Int.castRingHom ℝ) z):= by
        simp only [d629,Int.cast_sub,Int.cast_mul]
        rw [d455 u v x y hy,d570 (u - 1) (v + 1) x y hy,
          d455 (u - 1) (v + 1) x y hy,d570 u v x y hy]
        dsimp [z]
        ring
      _ = (y:ℝ) ^ (2 * u - 1) * ((d161 u v:ℝ) * z ^ (2 * u - 1)):= by
        rw [← pow_add,show u + (u - 1) = 2 * u - 1 by omega,heval]
      _ = (d161 u v:ℝ) * (x:ℝ) ^ (2 * u - 1):= by
        dsimp [z]
        rw [div_pow]
        have hyp:(y:ℝ) ^ (2 * u - 1) ≠ 0:= pow_ne_zero _ hyr
        field_simp
        <;> ring
  exact_mod_cast hreal
theorem d631 (u v:ℕ) (hu:1 ≤ u)
    {x y:ℤ} (hx:x ≠ 0) (hy:y ≠ 0):d629 u v x y ≠ 0:= by
  rw [d630 u v hu x y hy]
  exact mul_ne_zero (d162 u v hu) (pow_ne_zero _ hx)
end Math.B699.N59
namespace Math.B699.N63
open scoped BigOperators
open Math.B699.N62
private def d388 (a b k:ℕ):ℕ:=
  ∑ r ∈ Finset.range (k + 1),a.multichoose r * b.multichoose (k - r)
private theorem d391 (b k:ℕ):
    d388 0 b k = b.multichoose k:= by
  simp [d388,Finset.sum_range_succ']
private theorem d390 (a b k:ℕ):
    d388 a b (k + 1) = b.multichoose (k + 1) +
      ∑ r ∈ Finset.range (k + 1),a.multichoose (r + 1) * b.multichoose (k - r):= by
  unfold d388
  rw [Finset.sum_range_succ']
  simp only [Nat.multichoose_zero_right,Nat.sub_zero,one_mul,Nat.add_sub_add_right]
  omega
private theorem d389 (a b k:ℕ):
    d388 (a + 1) b (k + 1) =
      d388 a b (k + 1) + d388 (a + 1) b k:= by
  rw [d390 (a + 1) b k,d390 a b k]
  simp_rw [Nat.multichoose_succ_succ,Nat.add_mul]
  rw [Finset.sum_add_distrib]
  unfold d388
  omega
theorem d392 (a b k:ℕ):
    (∑ r ∈ Finset.range (k + 1),a.multichoose r * b.multichoose (k - r)) =
      (a + b).multichoose k:= by
  change d388 a b k = (a + b).multichoose k
  induction a generalizing k with
  | zero => simpa only [Nat.zero_add] using d391 b k
  | succ a ha =>
    induction k with
    | zero => simp [d388]
    | succ k hk =>
      rw [d389,ha,hk]
      simpa only [Nat.add_assoc,Nat.add_left_comm,Nat.add_comm] using
        (Nat.multichoose_succ_succ (a + b) k).symm
theorem d658 (u B k:ℕ) (hk:k ≤ u):
    (∑ r ∈ Finset.range (k + 1),(B + r).choose r * (2 * u - r).choose (k - r)) =
      (2 * u + B + 1).choose k:= by
  calc
    (∑ r ∈ Finset.range (k + 1),(B + r).choose r * (2 * u - r).choose (k - r)) =
        ∑ r ∈ Finset.range (k + 1),
          (B + 1).multichoose r * (2 * u - k + 1).multichoose (k - r):= by
      apply Finset.sum_congr rfl
      intro r hr
      have hle:r ≤ k:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
      rw [Nat.multichoose_eq,Nat.multichoose_eq]
      congr 2 <;> omega
    _ = (B + 1 + (2 * u - k + 1)).multichoose k:= d392 _ _ _
    _ = (2 * u + B + 1).choose k:= by
      rw [Nat.multichoose_eq]
      congr 1
      omega
private theorem d114 (u k r:ℕ) (hk:k ≤ u) (hr:r ≤ k):
    (2 * u - r).choose u * (u - r).choose (k - r) =
      (2 * u - k).choose u * (2 * u - r).choose (k - r):= by
  have hu:u ≤ 2 * u - r:= by omega
  rw [← Nat.choose_symm hu]
  have hfirst:2 * u - r - u = u - r:= by omega
  rw [hfirst,Nat.choose_mul (show k - r ≤ u - r by omega)]
  have htop:2 * u - r - (k - r) = 2 * u - k:= by omega
  have hbottom:u - r - (k - r) = u - k:= by omega
  rw [htop,hbottom]
  have hsym:(2 * u - k).choose (u - k) = (2 * u - k).choose u:= by
    have hs:= (Nat.choose_symm (show u ≤ 2 * u - k by omega))
    have hh:2 * u - k - u = u - k:= by omega
    simpa only [hh] using hs
  rw [hsym]
  exact Nat.mul_comm _ _
theorem d706 (u B k:ℕ) (hk:k ≤ u):
    (∑ r ∈ Finset.range (k + 1),
      (2 * u - r).choose u * (B + r).choose r * (u - r).choose (k - r)) =
      (2 * u - k).choose u * (2 * u + B + 1).choose k:= by
  calc
    (∑ r ∈ Finset.range (k + 1),
        (2 * u - r).choose u * (B + r).choose r * (u - r).choose (k - r)) =
      ∑ r ∈ Finset.range (k + 1),
        (2 * u - k).choose u * ((B + r).choose r * (2 * u - r).choose (k - r)):= by
      apply Finset.sum_congr rfl
      intro r hr
      have hle:r ≤ k:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
      calc
        (2 * u - r).choose u * (B + r).choose r * (u - r).choose (k - r) =
          ((2 * u - r).choose u * (u - r).choose (k - r)) * (B + r).choose r:= by ring
        _ = ((2 * u - k).choose u * (2 * u - r).choose (k - r)) * (B + r).choose r:= by
          rw [d114 u k r hk hle]
        _ = (2 * u - k).choose u * ((B + r).choose r * (2 * u - r).choose (k - r)):= by ring
    _ = (2 * u - k).choose u *
      (∑ r ∈ Finset.range (k + 1),(B + r).choose r * (2 * u - r).choose (k - r)):= by
      rw [Finset.mul_sum]
    _ = (2 * u - k).choose u * (2 * u + B + 1).choose k:= by
      rw [d658 u B k hk]
theorem d433 (u B k:ℕ) (hk:k ≤ u):
    d432 u B u k = (-1:ℤ) ^ k *
      ∑ r ∈ Finset.range (k + 1),d485 u B u r * ((u - r).choose (k - r):ℤ):= by
  have hz:
      (∑ r ∈ Finset.range (k + 1),
        ((2 * u - r).choose u:ℤ) * ((B + r).choose r:ℤ) *
          ((u - r).choose (k - r):ℤ)) =
        ((2 * u - k).choose u:ℤ) * ((2 * u + B + 1).choose k:ℤ):= by
    exact_mod_cast d706 u B k hk
  have hN:u + B + u + 1 = 2 * u + B + 1:= by omega
  have hU:u + u = 2 * u:= by omega
  calc
    d432 u B u k = (-1:ℤ) ^ (u + k) *
        (((2 * u - k).choose u:ℤ) * ((2 * u + B + 1).choose k:ℤ)):= by
      simp only [d432,hN,hU]
      ring
    _ = (-1:ℤ) ^ k * ((-1:ℤ) ^ u *
        ∑ r ∈ Finset.range (k + 1),
          ((2 * u - r).choose u:ℤ) * ((B + r).choose r:ℤ) *
            ((u - r).choose (k - r):ℤ)):= by
      rw [hz,pow_add]
      ring
    _ = (-1:ℤ) ^ k *
        ∑ r ∈ Finset.range (k + 1),d485 u B u r * ((u - r).choose (k - r):ℤ):= by
      rw [Finset.mul_sum]
      congr 1
      apply Finset.sum_congr rfl
      intro r hr
      simp only [d485,d505,hU,Nat.cast_mul]
      ring
theorem d487 (u B k:ℕ) (hk:k ≤ u):
    (qContent u B u:ℤ) ∣ d432 u B u k:= by
  rw [d433 u B k hk]
  apply dvd_mul_of_dvd_right
  apply Finset.dvd_sum
  intro r hr
  have hrk:r ≤ k:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  exact dvd_mul_of_dvd_left (d488 u B u r (hrk.trans hk)) _
def d438 (u B r:ℕ):ℤ:=
  d432 u B u r / (qContent u B u:ℤ)
def d439 (u B:ℕ) (x y:ℤ):ℤ:=
  d323 u (d438 u B) x y
theorem d494 (u B r:ℕ) (hr:r ≤ u):
    (qContent u B u:ℤ) * d438 u B r = d432 u B u r:= by
  rw [d438,mul_comm]
  exact Int.ediv_mul_cancel (d487 u B r hr)
theorem d495 (u B:ℕ) (x y:ℤ):
    (qContent u B u:ℤ) * d439 u B x y =
      d323 u (d432 u B u) x y:= by
  classical
  simp only [d439,d323,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  rw [← mul_assoc,← mul_assoc,d494 u B r
    (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))]
end Math.B699.N63
namespace Math.B699.N55
theorem d151
    {P₀ Q₀ P₁ Q₁ u v:ℤ}
    (hdet:P₀ * Q₁ - P₁ * Q₀ ≠ 0) (hv:v ≠ 0):
    Q₀ * u - P₀ * v ≠ 0 ∨ Q₁ * u - P₁ * v ≠ 0:= by
  by_cases h₀:Q₀ * u - P₀ * v = 0
  · right
    intro h₁
    have hprod:(P₀ * Q₁ - P₁ * Q₀) * v = 0:= by
      calc
        (P₀ * Q₁ - P₁ * Q₀) * v =
            Q₀ * (Q₁ * u - P₁ * v) - Q₁ * (Q₀ * u - P₀ * v):= by ring
        _ = 0:= by rw [h₀,h₁]; ring
    exact (mul_ne_zero hdet hv) hprod
  · exact Or.inl h₀
theorem d334
    {r s P Q u v D:ℤ}
    (hr:0 ≤ r) (hcross:Q * u - P * v ≠ 0)
    (hgap:|r * u - s * v| ≤ D):
    r ≤ |Q| * D + |r * P - s * Q| * |v|:= by
  calc
    r = r * 1:= by ring
    _ ≤ r * |Q * u - P * v|:=
      mul_le_mul_of_nonneg_left (Int.one_le_abs hcross) hr
    _ = |r * (Q * u - P * v)|:= by rw [abs_mul,abs_of_nonneg hr]
    _ = |Q * (r * u - s * v) - (r * P - s * Q) * v|:= by
      congr 1
      ring
    _ ≤ |Q * (r * u - s * v)| + |(r * P - s * Q) * v|:= by
      simpa only [sub_eq_add_neg,abs_neg] using
        (abs_add_le (Q * (r * u - s * v)) (-((r * P - s * Q) * v)))
    _ = |Q| * |r * u - s * v| + |r * P - s * Q| * |v|:= by
      rw [abs_mul,abs_mul]
    _ ≤ |Q| * D + |r * P - s * Q| * |v|:=
      add_le_add (mul_le_mul_of_nonneg_left hgap (abs_nonneg Q)) (le_refl _)
theorem d241
    {ι:Type*} (P Q:ι → ℤ) (i₀ i₁:ι)
    {r s u v D:ℤ}
    (hr:0 ≤ r) (hv:v ≠ 0)
    (hdet:P i₀ * Q i₁ - P i₁ * Q i₀ ≠ 0)
    (hgap:|r * u - s * v| ≤ D):
    ∃ i,(i = i₀ ∨ i = i₁) ∧ Q i * u - P i * v ≠ 0 ∧
      r ≤ |Q i| * D + |r * P i - s * Q i| * |v|:= by
  rcases d151 (u:= u) hdet hv with h₀ | h₁
  · exact ⟨i₀,Or.inl rfl,h₀,d334 hr h₀ hgap⟩
  · exact ⟨i₁,Or.inr rfl,h₁,d334 hr h₁ hgap⟩
theorem d89
    {ι:Type*} (P Q:ι → ℤ) (i₀ i₁:ι)
    {r s a b u v D:ℤ}
    (hr:0 ≤ r) (ha:a ≠ 0) (hb:0 < b) (hv:v ≠ 0)
    (hdet:P i₀ * Q i₁ - P i₁ * Q i₀ ≠ 0)
    (hgap:|r * u - s * v| ≤ D):
    ∃ i,(i = i₀ ∨ i = i₁) ∧ b * Q i * u - a * P i * v ≠ 0 ∧
      r ≤ b * D * |Q i| + |r * a * P i - s * b * Q i| * |v|:= by
  have hscaled:
      (a * P i₀) * (b * Q i₁) - (a * P i₁) * (b * Q i₀) ≠ 0:= by
    have hid:
        (a * P i₀) * (b * Q i₁) - (a * P i₁) * (b * Q i₀) =
          a * b * (P i₀ * Q i₁ - P i₁ * Q i₀):= by ring
    rw [hid]
    exact mul_ne_zero (mul_ne_zero ha (ne_of_gt hb)) hdet
  obtain ⟨i,hi,hcross,hbound⟩:=
    d241 (fun j => a * P j) (fun j => b * Q j)
      i₀ i₁ hr hv hscaled hgap
  refine ⟨i,hi,hcross,?_⟩
  simpa only [abs_mul,abs_of_pos hb,mul_assoc,mul_left_comm,mul_comm] using hbound
end Math.B699.N55
namespace Math.B699.N60
open Math.B699.N62
open Math.B699.N63
open Math.B699.N59
def d398 (u v:ℕ) (x y:ℤ):ℤ:=
  d439 u v x y * d509 (u - 1) (v + 1) (u - 1) x y -
    d439 (u - 1) (v + 1) x y * d509 u v u x y
theorem d150 (u v:ℕ) (x y:ℤ):
    (qContent u v u:ℤ) * (qContent (u - 1) (v + 1) (u - 1):ℤ) *
      d398 u v x y = d629 u v x y:= by
  unfold d398 d629
  calc
    (qContent u v u:ℤ) * (qContent (u - 1) (v + 1) (u - 1):ℤ) *
        (d439 u v x y * d509 (u - 1) (v + 1) (u - 1) x y -
          d439 (u - 1) (v + 1) x y * d509 u v u x y) =
      ((qContent u v u:ℤ) * d439 u v x y) *
          ((qContent (u - 1) (v + 1) (u - 1):ℤ) * d509 (u - 1) (v + 1) (u - 1) x y) -
        ((qContent (u - 1) (v + 1) (u - 1):ℤ) * d439 (u - 1) (v + 1) x y) *
          ((qContent u v u:ℤ) * d509 u v u x y):= by ring
    _ = d323 u (d432 u v u) x y *
          d323 (u - 1) (d485 (u - 1) (v + 1) (u - 1)) x y -
        d323 (u - 1) (d432 (u - 1) (v + 1) (u - 1)) x y *
          d323 u (d485 u v u) x y:= by
      rw [d495,d493,
        d495,d493]
theorem d38 (u v:ℕ) (hu:1 ≤ u) {x y:ℤ}
    (hx:x ≠ 0) (hy:y ≠ 0):d398 u v x y ≠ 0:= by
  have hraw:= d631 u v hu hx hy
  intro hz
  have hs:= d150 u v x y
  rw [hz,mul_zero] at hs
  exact hraw hs.symm
def d15 (u v:ℕ) (x y:ℤ) (upper:Bool):ℤ:=
  if upper then d439 u v x y else d439 (u - 1) (v + 1) x y
def d16 (u v:ℕ) (x y:ℤ) (upper:Bool):ℤ:=
  if upper then d509 u v u x y else d509 (u - 1) (v + 1) (u - 1) x y
theorem d21 (u v:ℕ) (hu:1 ≤ u) (x y:ℤ)
    {r s a b U V D:ℤ}
    (hx:x ≠ 0) (hy:y ≠ 0)
    (hr:0 ≤ r) (ha:a ≠ 0) (hb:0 < b) (hV:V ≠ 0)
    (hgap:|r * U - s * V| ≤ D):
    ∃ row:Bool,
      b * d16 u v x y row * U - a * d15 u v x y row * V ≠ 0 ∧
      r ≤ b * D * |d16 u v x y row| +
        |r * a * d15 u v x y row - s * b * d16 u v x y row| * |V|:= by
  have hn:= d38 u v hu hx hy
  have hd:d15 u v x y true * d16 u v x y false -
      d15 u v x y false * d16 u v x y true ≠ 0:= by
    simpa [d15,d16,d398] using hn
  obtain ⟨row,_,hc,hbnd⟩:=
    Math.B699.N55.d89
      (d15 u v x y) (d16 u v x y) true false hr ha hb hV hd hgap
  exact ⟨row,hc,hbnd⟩
end Math.B699.N60
namespace Math.B699.N19
open Math.B699.N6
open Math.B699.N60 Math.B699.N63 Math.B699.N62
def d295:ℕ:= 5726930071079973414170
def d294:ℕ:= 2 ^ 15359
def d293:ℕ:= 213
theorem d296:1 < d295:= by decide
def d292 (Y:ℕ):ℕ:= d339 d295 Y d296
theorem d307 (Y:ℕ) (hY:d294 ≤ Y)
    (hprevious:d295 ^ (d293 - 1) ≤ 4 * d294):
    129 ≤ d292 Y:= by
  have h:= d341 d295 d294 Y d293
    d296 hY (by decide) hprevious
  change d293 ≤ d292 Y at h
  dsimp only [d293] at h
  omega
theorem d306 (Y e f A C:ℕ)
    (hY:d294 ≤ Y)
    (hprevious:d295 ^ (d293 - 1) ≤ 4 * d294)
    (hrateP:5 ^ 20000 ≤ d295 ^ 646)
    (hbaseP:(5 ^ 20000) ^ d293 ≤ d294 ^ 646)
    (hlookP:4 ^ 646 * (5 ^ 20000) ^ (d293 + 1) ≤
      d295 ^ (646 * d293))
    (hrateQ:3 ^ 35000 ≤ d295 ^ 772)
    (hbaseQ:(3 ^ 35000) ^ d293 ≤ d294 ^ 772)
    (hlookQ:4 ^ 772 * (3 ^ 35000) ^ (d293 + 1) ≤
      d295 ^ (772 * d293))
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 3 ^ f * C)
    (hsmallP:A ^ 1000 < Y ^ 354) (hsmallQ:C ^ 1000 < Y ^ 228):
    20 * d292 Y < e ∧ 35 * d292 Y < f:= by
  have hY0:0 < d294:= Nat.pow_pos (by decide:0 < (2:ℕ))
  have hM:0 < d293:= by decide
  constructor
  · have hP:= d346 5 20 1000 354 d295 d293
      d294 Y e A (by decide) (by decide) d296 hY0 hY hM
    simp only [show 20 * 1000 = 20000 by decide,
      show 1000 - 354 = 646 by decide] at hP
    exact hP hprevious hrateP hbaseP hlookP hwindowP hsmallP
  · have hQ:= d346 3 35 1000 228 d295 d293
      d294 Y f C (by decide) (by decide) d296 hY0 hY hM
    simp only [show 35 * 1000 = 35000 by decide,
      show 1000 - 228 = 772 by decide] at hQ
    exact hQ hprevious hrateQ hbaseQ hlookQ hwindowQ hsmallQ
def rowDelta (row:Bool):ℕ:= if row then 0 else 1
theorem d644 (row:Bool):rowDelta row = 0 ∨ rowDelta row = 1:= by
  cases row <;> simp [rowDelta]
theorem d308 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (3 * m - rowDelta row) + (2 * m + rowDelta row - 1) + 1 = 5 * m:= by
  cases row <;> simp [rowDelta] <;> omega
theorem d302 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    d15 (3 * m) (2 * m - 1) 1 4375 row =
      d439 (3 * m - rowDelta row) (2 * m + rowDelta row - 1) 1 4375 ∧
    d16 (3 * m) (2 * m - 1) 1 4375 row =
      d509 (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
        (3 * m - rowDelta row) 1 4375:= by
  have hv:2 * m - 1 + 1 = 2 * m:= by omega
  cases row <;> simp [rowDelta,d15,d16,hv]
end Math.B699.N19
namespace Math.B699.N19
open Math.B699.N60
theorem d245 (p:ℤ) (e k:ℕ) (A:ℤ) (hke:k ≤ e):
    p ^ k * (p ^ (e - k) * A) = p ^ e * A:= by
  have hexp:k + (e - k) = e:= by omega
  rw [← mul_assoc,← pow_add,hexp]
theorem d300 (m e f A C:ℕ)
    (hm:1 ≤ m) (he:20 * m ≤ e) (hf:35 * m ≤ f) (hC:1 ≤ C)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (3:ℤ) ^ f * (C:ℤ)| ≤ 24):
    ∃ row:Bool,
      (2:ℤ) ^ (5 * m) * d16 (3 * m) (2 * m - 1) 1 4375 row *
          ((5:ℤ) ^ (e - 20 * m) * (A:ℤ)) -
        (7:ℤ) ^ (5 * m) * d15 (3 * m) (2 * m - 1) 1 4375 row *
          ((3:ℤ) ^ (f - 35 * m) * (C:ℤ)) ≠ 0 ∧
      (625:ℤ) ^ (5 * m) ≤
        (2:ℤ) ^ (5 * m) * 24 * |d16 (3 * m) (2 * m - 1) 1 4375 row| +
        |(4375:ℤ) ^ (5 * m) * d15 (3 * m) (2 * m - 1) 1 4375 row -
          (4374:ℤ) ^ (5 * m) * d16 (3 * m) (2 * m - 1) 1 4375 row| *
          |(3:ℤ) ^ (f - 35 * m) * (C:ℤ)|:= by
  have hp:(625:ℤ) ^ (5 * m) = (5:ℤ) ^ (20 * m):= by
    calc
      _ = ((5:ℤ) ^ 4) ^ (5 * m):= by norm_num
      _ = (5:ℤ) ^ (20 * m):= by rw [← pow_mul]; congr 1 <;> ring
  have hq:(2187:ℤ) ^ (5 * m) = (3:ℤ) ^ (35 * m):= by
    calc
      _ = ((3:ℤ) ^ 7) ^ (5 * m):= by norm_num
      _ = (3:ℤ) ^ (35 * m):= by rw [← pow_mul]; congr 1 <;> ring
  have hgap':|(625:ℤ) ^ (5 * m) * ((5:ℤ) ^ (e - 20 * m) * (A:ℤ)) -
      (2187:ℤ) ^ (5 * m) * ((3:ℤ) ^ (f - 35 * m) * (C:ℤ))| ≤ 24:= by
    rw [hp,hq,d245 5 e (20 * m) A he,
      d245 3 f (35 * m) C hf]
    exact hgap
  have hV:(3:ℤ) ^ (f - 35 * m) * (C:ℤ) ≠ 0:= by
    apply mul_ne_zero (pow_ne_zero _ (by decide:(3:ℤ) ≠ 0))
    exact_mod_cast (by omega:C ≠ 0)
  obtain ⟨row,hnonzero,hlower⟩:= d21
    (3 * m) (2 * m - 1) (by omega) 1 4375
    (r:= (625:ℤ) ^ (5 * m)) (s:= (2187:ℤ) ^ (5 * m))
    (a:= (7:ℤ) ^ (5 * m)) (b:= (2:ℤ) ^ (5 * m))
    (U:= (5:ℤ) ^ (e - 20 * m) * (A:ℤ))
    (V:= (3:ℤ) ^ (f - 35 * m) * (C:ℤ)) (D:= 24)
    (by decide) (by decide) (pow_nonneg (by decide) _)
    (pow_ne_zero _ (by decide)) (pow_pos (by decide) _) hV hgap'
  have hra:(625:ℤ) ^ (5 * m) * (7:ℤ) ^ (5 * m) =
      (4375:ℤ) ^ (5 * m):= by rw [← mul_pow]; norm_num
  have hsb:(2187:ℤ) ^ (5 * m) * (2:ℤ) ^ (5 * m) =
      (4374:ℤ) ^ (5 * m):= by rw [← mul_pow]; norm_num
  exact ⟨row,hnonzero,by simpa only [hra,hsb] using hlower⟩
end Math.B699.N19
namespace Math.B699.N68
open Polynomial Math.B699.N62 Math.B699.N63
open scoped BigOperators
theorem d325 (n:ℕ) (a:ℕ → ℤ) (x y:ℤ) (hy:y ≠ 0):
    (d323 n a x y:ℚ) =
      (y:ℚ) ^ n * (d118 n a).eval₂ (Int.castRingHom ℚ)
        ((x:ℚ) / (y:ℚ)):= by
  classical
  have hyq:(y:ℚ) ≠ 0:= Int.cast_ne_zero.mpr hy
  simp only [d323,d118,Int.cast_sum,Int.cast_mul,
    Int.cast_pow,Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,
    Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have hle:r ≤ n:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  have hpow:(y:ℚ) ^ n = (y:ℚ) ^ (n - r) * (y:ℚ) ^ r:= by
    rw [← pow_add,Nat.sub_add_cancel hle]
  change (a r:ℚ) * (x:ℚ) ^ r * (y:ℚ) ^ (n - r) =
    (y:ℚ) ^ n * ((a r:ℚ) * ((x:ℚ) / (y:ℚ)) ^ r)
  rw [hpow,div_pow]
  field_simp [hyq]
  <;> ring
theorem d454 (A B C:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (d323 C (d432 A B C) x y:ℚ) =
      (y:ℚ) ^ C * (d440 A B C).eval₂ (Int.castRingHom ℚ)
        ((x:ℚ) / (y:ℚ)):= by
  simpa only [d440] using
    d325 C (d432 A B C) x y hy
theorem d569 (A B C:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (d323 A (d485 A B C) x y:ℚ) =
      (y:ℚ) ^ A * (d511 A B C).eval₂ (Int.castRingHom ℚ)
        ((x:ℚ) / (y:ℚ)):= by
  simpa only [d511] using
    d325 A (d485 A B C) x y hy
theorem d496 (u v:ℕ) (x y:ℤ):
    (qContent u v u:ℚ) * (d439 u v x y:ℚ) =
      (d323 u (d432 u v u) x y:ℚ):= by
  have h:= congrArg (fun k:ℤ => (k:ℚ))
    (d495 u v x y)
  simpa only [Int.cast_mul,Int.cast_natCast] using h
theorem d497 (A B C:ℕ) (x y:ℤ):
    (qContent A B C:ℚ) * (d509 A B C x y:ℚ) =
      (d323 A (d485 A B C) x y:ℚ):= by
  have h:= congrArg (fun k:ℤ => (k:ℚ))
    (d493 A B C x y)
  simpa only [Int.cast_mul,Int.cast_natCast] using h
end Math.B699.N68
namespace Math.B699.N67.N56
variable {R:Type*} [CommRing R]
open scoped BigOperators
private theorem d465 (C r:ℕ) (hr:r ≤ C):
    (-1:R) ^ (C - r) = (-1:R) ^ (C + r):= by
  conv_lhs => rw [neg_one_pow_eq_pow_mod_two]
  conv_rhs => rw [neg_one_pow_eq_pow_mod_two]
  congr 1
  omega
theorem d456 (A B C:ℕ) (z u:R):
    u ^ A * (1 - u) ^ B * (z - u) ^ C =
      ∑ r ∈ Finset.range (C + 1),
        ((-1:R) ^ (C + r) * (C.choose r:R) * z ^ r) *
          (u ^ (A + C - r) * (1 - u) ^ B):= by
  have hbin:(z - u) ^ C =
      ∑ r ∈ Finset.range (C + 1),z ^ r * (-u) ^ (C - r) * (C.choose r:R):= by
    simpa only [sub_eq_add_neg] using (add_pow z (-u) C)
  rw [hbin,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have hle:r ≤ C:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  have hexp:A + C - r = A + (C - r):= by omega
  rw [neg_pow,d465 C r hle,hexp,pow_add]
  ring
theorem d571 (A B C:ℕ) (z u:R):
    u ^ B * (1 - u) ^ C * (1 - u + z * u) ^ A =
      ∑ r ∈ Finset.range (A + 1),((A.choose r:R) * z ^ r) *
        (u ^ (B + r) * (1 - u) ^ (A + C - r)):= by
  have hbin:(1 - u + z * u) ^ A =
      ∑ r ∈ Finset.range (A + 1),
        (z * u) ^ r * (1 - u) ^ (A - r) * (A.choose r:R):= by
    simpa only [add_comm (z * u) (1 - u)] using (add_pow (z * u) (1 - u) A)
  rw [hbin,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have hle:r ≤ A:= Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  have hexp:A + C - r = C + (A - r):= by omega
  rw [hexp,mul_pow,pow_add,pow_add]
  ring
theorem d235 (A B C:ℕ) (z u:R):
    u ^ A * (1 - u) ^ C * (1 - z * u) ^ B =
      ∑ r ∈ Finset.range (B + 1),
        ((-1:R) ^ r * (B.choose r:R) * z ^ r) *
          (u ^ (A + r) * (1 - u) ^ C):= by
  have hbin:(1 - z * u) ^ B =
      ∑ r ∈ Finset.range (B + 1),(-(z * u)) ^ r * (B.choose r:R):= by
    have h:= add_pow (-(z * u)) (1:R) B
    simpa only [one_pow,mul_one,neg_add_eq_sub] using h
  rw [hbin,Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  rw [neg_pow,mul_pow,pow_add]
  ring
end Math.B699.N67.N56
namespace Math.B699.N67
open Polynomial Math.B699.N66
noncomputable def pKernel (A B C:ℕ) (z:ℚ):ℚ[X]:=
  X ^ A * (1 - X) ^ B * (Polynomial.C z - X) ^ C
noncomputable def qKernel (A B C:ℕ) (z:ℚ):ℚ[X]:=
  X ^ B * (1 - X) ^ C * (1 - X + Polynomial.C z * X) ^ A
noncomputable def eKernel (A B C:ℕ) (z:ℚ):ℚ[X]:=
  X ^ A * (1 - X) ^ C * (1 - Polynomial.C z * X) ^ B
noncomputable def pMoment (A B C:ℕ) (z:ℚ):ℚ:=
  d469 A B C * moment (pKernel A B C z)
noncomputable def qMoment (A B C:ℕ) (z:ℚ):ℚ:=
  (-1:ℚ) ^ C * d469 A B C * moment (qKernel A B C z)
noncomputable def eMoment (A B C:ℕ) (z:ℚ):ℚ:=
  d469 A B C * moment (eKernel A B C z)
theorem d435 (A B C:ℕ) (z:ℚ):
    (pKernel A B C z).comp (Polynomial.C z * X) =
      Polynomial.C (z ^ (A + C)) * eKernel A B C z:= by
  simp only [pKernel,Polynomial.mul_comp,Polynomial.pow_comp,
    Polynomial.sub_comp,Polynomial.X_comp,Polynomial.C_comp,Polynomial.one_comp]
  have h:Polynomial.C z - Polynomial.C z * (X:ℚ[X]) =
      Polynomial.C z * (1 - X):= by ring
  rw [h]
  unfold eKernel
  simp only [mul_pow,Polynomial.C_mul,Polynomial.C_pow,pow_add]
  ring
theorem d436 (A B C:ℕ) (z:ℚ):
    (pKernel A B C z).comp ((1 - X) + Polynomial.C z * X) =
      Polynomial.C ((-1:ℚ) ^ C * (1 - z) ^ (B + C)) * qKernel A B C z:= by
  simp only [pKernel,Polynomial.mul_comp,Polynomial.pow_comp,
    Polynomial.sub_comp,Polynomial.X_comp,Polynomial.C_comp,Polynomial.one_comp]
  have h1:(1:ℚ[X]) - ((1 - X) + Polynomial.C z * X) =
      Polynomial.C (1 - z) * X:= by
    simp only [map_sub,map_one]
    ring
  have h2:Polynomial.C z - ((1 - X:ℚ[X]) + Polynomial.C z * X) =
      Polynomial.C (-(1 - z)) * (1 - X):= by
    simp only [map_neg,map_sub,map_one]
    ring
  have hneg:(Polynomial.C (-(1 - z)):ℚ[X]) =
      Polynomial.C (-1) * Polynomial.C (1 - z):= by
    rw [← Polynomial.C_mul,neg_one_mul]
  rw [h1,h2,hneg]
  unfold qKernel
  simp only [mul_pow,Polynomial.C_mul,Polynomial.C_pow,pow_add]
  ring
theorem d380 (A B C:ℕ) (z:ℚ):
    pMoment A B C z - (1 - z) ^ (B + C + 1) * qMoment A B C z =
      z ^ (A + C + 1) * eMoment A B C z:= by
  have h:= d382 (pKernel A B C z) z
  simp only [d435,d436,moment_C_mul] at h
  unfold pMoment qMoment eMoment
  rw [h]
  simp only [pow_succ]
  ring
end Math.B699.N67
namespace Math.B699.N67
open Polynomial Math.B699.N66
open scoped BigOperators
def pSource (A B C:ℕ) (z:ℚ):ℚ:=
  ∑ r ∈ Finset.range (C + 1),
    ((-1:ℚ) ^ (C + r) * ((A + B + C + 1).choose r:ℚ) *
      ((A + C - r).choose A:ℚ)) * z ^ r
def qSource (A B C:ℕ) (z:ℚ):ℚ:=
  ∑ r ∈ Finset.range (A + 1),
    ((-1:ℚ) ^ C * ((A + C - r).choose C:ℚ) * ((B + r).choose r:ℚ)) * z ^ r
def eSource (A B C:ℕ) (z:ℚ):ℚ:=
  ∑ r ∈ Finset.range (B + 1),
    ((-1:ℚ) ^ r * ((A + r).choose r:ℚ) *
      ((A + B + C + 1).choose (A + C + r + 1):ℚ)) * z ^ r
theorem d437 (A B C:ℕ) (z:ℚ):
    pKernel A B C z =
      ∑ r ∈ Finset.range (C + 1),
        Polynomial.C ((-1:ℚ) ^ (C + r) * (C.choose r:ℚ) * z ^ r) *
          d82 (A + C - r) B:= by
  simpa only [pKernel,d82,map_mul,map_pow,map_neg,map_one,
    map_natCast] using
    (N56.d456 A B C (Polynomial.C z) (X:ℚ[X]))
theorem d504 (A B C:ℕ) (z:ℚ):
    qKernel A B C z =
      ∑ r ∈ Finset.range (A + 1),
        Polynomial.C ((A.choose r:ℚ) * z ^ r) *
          d82 (B + r) (A + C - r):= by
  simpa only [qKernel,d82,map_mul,map_pow,map_natCast] using
    (N56.d571 A B C (Polynomial.C z) (X:ℚ[X]))
theorem d208 (A B C:ℕ) (z:ℚ):
    eKernel A B C z =
      ∑ r ∈ Finset.range (B + 1),
        Polynomial.C ((-1:ℚ) ^ r * (B.choose r:ℚ) * z ^ r) *
          d82 (A + r) C:= by
  simpa only [eKernel,d82,map_mul,map_pow,map_neg,map_one,
    map_natCast] using
    (N56.d235 A B C (Polynomial.C z) (X:ℚ[X]))
theorem d449 (A B C:ℕ) (z:ℚ):pSource A B C z = pMoment A B C z:= by
  classical
  unfold pSource pMoment
  rw [d437,d383]
  simp only [moment_C_mul,d373]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have h:= d452 A B C r (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))
  calc
    ((-1:ℚ) ^ (C + r) * ((A + B + C + 1).choose r:ℚ) *
        ((A + C - r).choose A:ℚ)) * z ^ r =
      ((-1:ℚ) ^ (C + r) * z ^ r) *
        (((A + B + C + 1).choose r:ℚ) * ((A + C - r).choose A:ℚ)):= by ring
    _ = ((-1:ℚ) ^ (C + r) * z ^ r) *
        (d469 A B C * (C.choose r:ℚ) * d87 (A + C - r) B):= by rw [h]
    _ = _:= by ring
theorem d523 (A B C:ℕ) (z:ℚ):qSource A B C z = qMoment A B C z:= by
  classical
  unfold qSource qMoment
  rw [d504,d383]
  simp only [moment_C_mul,d373]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have h:= d566 A B C r (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))
  calc
    ((-1:ℚ) ^ C * ((A + C - r).choose C:ℚ) * ((B + r).choose r:ℚ)) * z ^ r =
        ((-1:ℚ) ^ C * z ^ r) *
          (((A + C - r).choose C:ℚ) * ((B + r).choose r:ℚ)):= by ring
    _ = ((-1:ℚ) ^ C * z ^ r) *
        (d469 A B C * (A.choose r:ℚ) * d87 (B + r) (A + C - r)):= by rw [h]
    _ = _:= by ring
theorem d214 (A B C:ℕ) (z:ℚ):eSource A B C z = eMoment A B C z:= by
  classical
  unfold eSource eMoment
  rw [d208,d383]
  simp only [moment_C_mul,d373]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro r hr
  have h:= d233 A B C r (Nat.lt_succ_iff.mp (Finset.mem_range.mp hr))
  calc
    ((-1:ℚ) ^ r * ((A + r).choose r:ℚ) *
        ((A + B + C + 1).choose (A + C + r + 1):ℚ)) * z ^ r =
      ((-1:ℚ) ^ r * z ^ r) *
        (((A + r).choose r:ℚ) * ((A + B + C + 1).choose (A + C + r + 1):ℚ)):= by ring
    _ = ((-1:ℚ) ^ r * z ^ r) *
        (d469 A B C * (B.choose r:ℚ) * d87 (A + r) C):= by rw [h]
    _ = _:= by ring
theorem d668 (A B C:ℕ) (z:ℚ):
    pSource A B C z - (1 - z) ^ (B + C + 1) * qSource A B C z =
      z ^ (A + C + 1) * eSource A B C z:= by
  rw [d449,d523,d214]
  exact d380 A B C z
end Math.B699.N67
namespace Math.B699.N67
open Math.B699.N62
open scoped BigOperators
theorem d448 (A B C:ℕ) (z:ℚ):
    pSource A B C z = (d440 A B C).eval₂ (Int.castRingHom ℚ) z:= by
  classical
  unfold pSource d440 d118
  simp only [Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial]
  apply Finset.sum_congr rfl
  intro r hr
  simp [d432]
theorem d522 (A B C:ℕ) (z:ℚ):
    qSource A B C z = (d511 A B C).eval₂ (Int.castRingHom ℚ) z:= by
  classical
  unfold qSource d511 d118
  simp only [Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial]
  apply Finset.sum_congr rfl
  intro r hr
  simp [d485,d505,mul_assoc]
theorem d213 (A B C:ℕ) (z:ℚ):
    eSource A B C z = (d209 A B C).eval₂ (Int.castRingHom ℚ) z:= by
  classical
  unfold eSource d209 d118
  simp only [Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial]
  apply Finset.sum_congr rfl
  intro r hr
  simp [d204]
theorem d37 (A B C:ℕ) (z:ℚ):
    (d440 A B C).eval₂ (Int.castRingHom ℚ) z -
        (1 - z) ^ (B + C + 1) * (d511 A B C).eval₂ (Int.castRingHom ℚ) z =
      z ^ (A + C + 1) * (d209 A B C).eval₂ (Int.castRingHom ℚ) z:= by
  rw [← d448,← d522,← d213]
  exact d668 A B C z
end Math.B699.N67
namespace Math.B699.N68
open Polynomial Math.B699.N62 Math.B699.N63
open Math.B699.N67
theorem d637 (u v:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (y:ℚ) ^ (u + v + 1) * (d323 u (d432 u v u) x y:ℚ) -
        ((y - x:ℤ):ℚ) ^ (u + v + 1) *
          (d323 u (d485 u v u) x y:ℚ) =
      (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) *
        (d209 u v u).eval₂ (Int.castRingHom ℚ) ((x:ℚ) / (y:ℚ)):= by
  let z:ℚ:= (x:ℚ) / (y:ℚ)
  let pEval:ℚ:= (d440 u v u).eval₂ (Int.castRingHom ℚ) z
  let qEval:ℚ:= (d511 u v u).eval₂ (Int.castRingHom ℚ) z
  let eEval:ℚ:= (d209 u v u).eval₂ (Int.castRingHom ℚ) z
  have hyq:(y:ℚ) ≠ 0:= Int.cast_ne_zero.mpr hy
  have hyz:(y:ℚ) * z = (x:ℚ):= by
    dsimp [z]
    field_simp [hyq]
    <;> ring
  have hbase:(y:ℚ) * (1 - z) = (y:ℚ) - (x:ℚ):= by
    calc
      (y:ℚ) * (1 - z) = (y:ℚ) - (y:ℚ) * z:= by ring
      _ = (y:ℚ) - (x:ℚ):= by rw [hyz]
  have hquotient_pow:
      (y:ℚ) ^ (u + v + 1) * (1 - z) ^ (u + v + 1) =
        ((y:ℚ) - (x:ℚ)) ^ (u + v + 1):= by
    rw [← mul_pow,hbase]
  have hsource:pEval - (1 - z) ^ (u + v + 1) * qEval =
      z ^ (2 * u + 1) * eEval:= by
    have hvu:v + u + 1 = u + v + 1:= by omega
    have huu:u + u + 1 = 2 * u + 1:= by omega
    dsimp only [pEval,qEval,eEval]
    simpa only [hvu,huu] using d37 u v u z
  have hy_powers:
      (y:ℚ) ^ u * (y:ℚ) ^ (u + v + 1) =
        (y:ℚ) ^ v * (y:ℚ) ^ (2 * u + 1):= by
    rw [← pow_add,← pow_add]
    congr 1
    omega
  have hyz_pow:(y:ℚ) ^ (2 * u + 1) * z ^ (2 * u + 1) =
      (x:ℚ) ^ (2 * u + 1):= by
    rw [← mul_pow,hyz]
  rw [d454 u v u x y hy,
    d569 u v u x y hy]
  simp only [Int.cast_sub]
  change (y:ℚ) ^ (u + v + 1) * ((y:ℚ) ^ u * pEval) -
      ((y:ℚ) - (x:ℚ)) ^ (u + v + 1) * ((y:ℚ) ^ u * qEval) =
    (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) * eEval
  calc
    (y:ℚ) ^ (u + v + 1) * ((y:ℚ) ^ u * pEval) -
        ((y:ℚ) - (x:ℚ)) ^ (u + v + 1) * ((y:ℚ) ^ u * qEval) =
      (y:ℚ) ^ u * ((y:ℚ) ^ (u + v + 1) * pEval -
        ((y:ℚ) - (x:ℚ)) ^ (u + v + 1) * qEval):= by ring
    _ = (y:ℚ) ^ u * ((y:ℚ) ^ (u + v + 1) *
        (pEval - (1 - z) ^ (u + v + 1) * qEval)):= by
      congr 1
      calc
        (y:ℚ) ^ (u + v + 1) * pEval -
            ((y:ℚ) - (x:ℚ)) ^ (u + v + 1) * qEval =
          (y:ℚ) ^ (u + v + 1) * pEval -
            ((y:ℚ) ^ (u + v + 1) * (1 - z) ^ (u + v + 1)) * qEval:= by
          rw [hquotient_pow]
        _ = (y:ℚ) ^ (u + v + 1) *
            (pEval - (1 - z) ^ (u + v + 1) * qEval):= by ring
    _ = (y:ℚ) ^ u * ((y:ℚ) ^ (u + v + 1) *
        (z ^ (2 * u + 1) * eEval)):= by rw [hsource]
    _ = ((y:ℚ) ^ u * (y:ℚ) ^ (u + v + 1)) *
        z ^ (2 * u + 1) * eEval:= by ring
    _ = ((y:ℚ) ^ v * (y:ℚ) ^ (2 * u + 1)) *
        z ^ (2 * u + 1) * eEval:= by rw [hy_powers]
    _ = (y:ℚ) ^ v * ((y:ℚ) ^ (2 * u + 1) * z ^ (2 * u + 1)) *
        eEval:= by ring
    _ = (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) * eEval:= by rw [hyz_pow]
theorem d412 (u v:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (qContent u v u:ℚ) *
      ((y:ℚ) ^ (u + v + 1) * (d439 u v x y:ℚ) -
        ((y - x:ℤ):ℚ) ^ (u + v + 1) *
          (d509 u v u x y:ℚ)) =
      (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) *
        (d209 u v u).eval₂ (Int.castRingHom ℚ) ((x:ℚ) / (y:ℚ)):= by
  calc
    (qContent u v u:ℚ) *
        ((y:ℚ) ^ (u + v + 1) * (d439 u v x y:ℚ) -
          ((y - x:ℤ):ℚ) ^ (u + v + 1) *
            (d509 u v u x y:ℚ)) =
      (y:ℚ) ^ (u + v + 1) *
          ((qContent u v u:ℚ) * (d439 u v x y:ℚ)) -
        ((y - x:ℤ):ℚ) ^ (u + v + 1) *
          ((qContent u v u:ℚ) * (d509 u v u x y:ℚ)):= by ring
    _ = (y:ℚ) ^ (u + v + 1) *
          (d323 u (d432 u v u) x y:ℚ) -
        ((y - x:ℤ):ℚ) ^ (u + v + 1) *
          (d323 u (d485 u v u) x y:ℚ):= by
      rw [d496 u v x y,
        d497 u v u x y]
    _ = (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) *
        (d209 u v u).eval₂ (Int.castRingHom ℚ) ((x:ℚ) / (y:ℚ)):=
      d637 u v x y hy
theorem d404 (u v:ℕ) (x y:ℤ) (hy:y ≠ 0):
    (qContent u v u:ℚ) *
      ((y ^ (u + v + 1) * d439 u v x y -
          (y - x) ^ (u + v + 1) * d509 u v u x y:ℤ):ℚ) =
      (y:ℚ) ^ v * (x:ℚ) ^ (2 * u + 1) *
        (d209 u v u).eval₂ (Int.castRingHom ℚ) ((x:ℚ) / (y:ℚ)):= by
  simpa only [Int.cast_sub,Int.cast_mul,Int.cast_pow] using
    d412 u v x y hy
end Math.B699.N68
namespace Math.B699.N79
theorem d694 (a b n:ℕ) (hn:0 < n):
    (2 * a + b) / n =
      2 * (a / n) + b / n + (2 * (a % n) + b % n) / n:= by
  have heq:2 * a + b =
      n * (2 * (a / n) + b / n) + (2 * (a % n) + b % n):= by
    calc
      2 * a + b =
          2 * (n * (a / n) + a % n) + (n * (b / n) + b % n):= by
        simp only [Nat.div_add_mod]
      _ = _:= by
        simp only [Nat.mul_add,Nat.add_mul]
        ac_rfl
  rw [heq,Nat.mul_add_div hn]
theorem d692 (a b f n:ℕ) (hn:0 < n):
    (a + b + f) / n =
      a / n + b / n + f / n + (a % n + b % n + f % n) / n:= by
  have heq:a + b + f =
      n * (a / n + b / n + f / n) + (a % n + b % n + f % n):= by
    calc
      a + b + f = (n * (a / n) + a % n) +
          (n * (b / n) + b % n) + (n * (f / n) + f % n):= by
        simp only [Nat.div_add_mod]
      _ = _:= by
        simp only [Nat.mul_add,Nat.add_mul]
        ac_rfl
  rw [heq,Nat.mul_add_div hn]
theorem d369 (A B F n:ℕ):
    (A + B + F) / n ≤ (2 * A + B) / n + (2 * F + B) / n:= by
  by_cases h:A ≤ F
  · have hnum:A + B + F ≤ 2 * F + B:= by omega
    have hdiv:(A + B + F) / n ≤ (2 * F + B) / n:= Nat.div_le_div_right hnum
    exact Nat.le_trans hdiv (Nat.le_add_left _ _)
  · have hnum:A + B + F ≤ 2 * A + B:= by omega
    have hdiv:(A + B + F) / n ≤ (2 * A + B) / n:= Nat.div_le_div_right hnum
    exact Nat.le_trans hdiv (Nat.le_add_right _ _)
theorem d261 (a b f n:ℕ) (hn:0 < n):
    a / n + b / n + (a + b + f) / n + f / n ≤
      (2 * a + b) / n + (2 * f + b) / n:= by
  rw [d694 a b n hn,
    d694 f b n hn,
    d692 a b f n hn]
  have hres:= d369 (a % n) (b % n) (f % n) n
  omega
end Math.B699.N79
open scoped BigOperators
open scoped Nat
namespace Math.B699.N79
theorem d260 (a b f p:ℕ) (hp:p.Prime):
    (a !).factorization p + (b !).factorization p +
        ((a + b + f) !).factorization p + (f !).factorization p ≤
      ((2 * a + b) !).factorization p + ((2 * f + b) !).factorization p:= by
  let bound:= 2 * a + 2 * b + 2 * f
  let cutoff:= Nat.log p bound + 1
  have hlog (k:ℕ) (hk:k ≤ bound):Nat.log p k < cutoff:= by
    exact (Nat.log_mono_right hk).trans_lt (Nat.lt_add_one _)
  have ha:a ≤ bound:= by dsimp [bound]; omega
  have hb:b ≤ bound:= by dsimp [bound]; omega
  have haf:a + b + f ≤ bound:= by dsimp [bound]; omega
  have hf:f ≤ bound:= by dsimp [bound]; omega
  have ha2:2 * a + b ≤ bound:= by dsimp [bound]; omega
  have hf2:2 * f + b ≤ bound:= by dsimp [bound]; omega
  rw [Nat.factorization_factorial hp (hlog a ha),
    Nat.factorization_factorial hp (hlog b hb),
    Nat.factorization_factorial hp (hlog (a + b + f) haf),
    Nat.factorization_factorial hp (hlog f hf),
    Nat.factorization_factorial hp (hlog (2 * a + b) ha2),
    Nat.factorization_factorial hp (hlog (2 * f + b) hf2)]
  have hsum:
      (∑ i ∈ Finset.Ico 1 cutoff,
        (a / p ^ i + b / p ^ i + (a + b + f) / p ^ i + f / p ^ i)) ≤
      ∑ i ∈ Finset.Ico 1 cutoff,
        ((2 * a + b) / p ^ i + (2 * f + b) / p ^ i):= by
    apply Finset.sum_le_sum
    intro i hi
    exact d261 a b f (p ^ i) (pow_pos hp.pos i)
  simpa only [Finset.sum_add_distrib] using hsum
theorem d262 (a b f:ℕ):
    a ! * b ! * (a + b + f) ! * f ! ∣ (2 * a + b) ! * (2 * f + b) !:= by
  have hden:a ! * b ! * (a + b + f) ! * f ! ≠ 0:=
    mul_ne_zero (mul_ne_zero
      (mul_ne_zero (Nat.factorial_ne_zero a) (Nat.factorial_ne_zero b))
      (Nat.factorial_ne_zero (a + b + f))) (Nat.factorial_ne_zero f)
  have hnum:(2 * a + b) ! * (2 * f + b) ! ≠ 0:=
    mul_ne_zero (Nat.factorial_ne_zero (2 * a + b))
      (Nat.factorial_ne_zero (2 * f + b))
  apply (Nat.factorization_le_iff_dvd hden hnum).mp
  intro p
  by_cases hp:p.Prime
  · rw [Nat.factorization_mul
        (mul_ne_zero (mul_ne_zero (Nat.factorial_ne_zero a) (Nat.factorial_ne_zero b))
          (Nat.factorial_ne_zero (a + b + f))) (Nat.factorial_ne_zero f),
      Nat.factorization_mul (mul_ne_zero (Nat.factorial_ne_zero a) (Nat.factorial_ne_zero b))
        (Nat.factorial_ne_zero (a + b + f)),
      Nat.factorization_mul (Nat.factorial_ne_zero a) (Nat.factorial_ne_zero b),
      Nat.factorization_mul (Nat.factorial_ne_zero (2 * a + b))
        (Nat.factorial_ne_zero (2 * f + b))]
    simpa only [Finsupp.add_apply] using d260 a b f p hp
  · simp only [Nat.factorization_eq_zero_of_not_prime _ hp,le_refl]
theorem d263 (a b f v:ℕ) (hv:2 * f ≤ v):
    a ! * b ! * (a + b + f) ! * f ! ∣ (2 * a + b) ! * (v + b) !:= by
  apply (d262 a b f).trans
  exact Nat.mul_dvd_mul_left _
    (Nat.factorial_dvd_factorial (show 2 * f + b ≤ v + b by omega))
end Math.B699.N79
open scoped Nat
namespace Math.B699.N79
open Math.B699.N62
def d249 (u v:ℕ):ℕ:=
  (u + v / 2) ! * (v / 2) !
def d247 (u v:ℕ):ℕ:=
  u ! * v !
theorem d252 (u v:ℕ):0 < d249 u v:= by
  exact Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)
theorem d248 (u v:ℕ):0 < d247 u v:= by
  exact Nat.mul_pos (Nat.factorial_pos _) (Nat.factorial_pos _)
theorem d507 (u v h:ℕ) (hh:h ≤ u):
    ((u - h) ! * h !) * (d247 u v * d505 u v u h) =
      (u + u - h) ! * (v + h) !:= by
  have hfirst:= Nat.choose_mul_factorial_mul_factorial
    (n:= u + u - h) (k:= u) (by omega:u ≤ u + u - h)
  have hsecond:= Nat.choose_mul_factorial_mul_factorial
    (n:= v + h) (k:= h) (by omega:h ≤ v + h)
  have hsubfirst:u + u - h - u = u - h:= by omega
  have hsubsecond:v + h - h = v:= by omega
  rw [hsubfirst] at hfirst
  rw [hsubsecond] at hsecond
  calc
    _ = ((u + u - h).choose u * u ! * (u - h) !) *
        ((v + h).choose h * h ! * v !):= by
      dsimp [d247,d505]
      ring
    _ = _:= by rw [hfirst,hsecond]
theorem d251
    (u v h:ℕ) (hh:h ≤ u):
    d249 u v ∣ d247 u v * d505 u v u h:= by
  have hraw:= d263
    (u - h) h (v / 2) v (by omega:2 * (v / 2) ≤ v)
  have hsum:u - h + h + v / 2 = u + v / 2:= by omega
  have htwice:2 * (u - h) + h = u + u - h:= by omega
  rw [hsum,htwice] at hraw
  have hscaled:
      ((u - h) ! * h !) * d249 u v ∣
        (u + u - h) ! * (v + h) !:= by
    simpa only [d249,Nat.mul_assoc] using hraw
  rw [← d507 u v h hh] at hscaled
  exact (Nat.mul_dvd_mul_iff_left
    (Nat.mul_pos (Nat.factorial_pos (u - h)) (Nat.factorial_pos h))).mp hscaled
end Math.B699.N79
namespace Math.B699.N79
open Math.B699.N62
def d618 (u v:ℕ):ℚ:=
  (d249 u v:ℚ) / (d247 u v:ℚ)
theorem d624 (u v:ℕ):0 < d618 u v:= by
  apply div_pos
  · exact_mod_cast d252 u v
  · exact_mod_cast d248 u v
theorem d250 (u v:ℕ):
    d249 u v ∣ d247 u v * qContent u v u:= by
  have hd:d249 u v ∣
      (Finset.range (u + 1)).gcd
        (fun h => d247 u v * d505 u v u h):= by
    apply Finset.dvd_gcd
    intro h hh
    exact d251 u v h
      (Nat.lt_succ_iff.mp (Finset.mem_range.mp hh))
  simpa [Finset.gcd_mul_left,qContent] using hd
theorem d466 (N V q:ℕ)
    (hN:0 < N) (hV:0 < V) (hq:0 < q) (hd:N ∣ V * q):
    ∃ k:ℕ,0 < k ∧ (q:ℚ) / ((N:ℚ) / (V:ℚ)) = (k:ℚ):= by
  obtain ⟨k,hk⟩:= hd
  have hkpos:0 < k:= by
    apply Nat.pos_of_ne_zero
    intro hz
    rw [hz,Nat.mul_zero] at hk
    have hprod:0 < V * q:= Nat.mul_pos hV hq
    omega
  refine ⟨k,hkpos,?_⟩
  have hNc:(N:ℚ) ≠ 0:= by exact_mod_cast (Nat.ne_of_gt hN)
  have hVc:(V:ℚ) ≠ 0:= by exact_mod_cast (Nat.ne_of_gt hV)
  have hkc:(V:ℚ) * (q:ℚ) = (N:ℚ) * (k:ℚ):= by
    exact_mod_cast hk
  field_simp [hNc,hVc]
  nlinarith only [hkc]
theorem d486 (u v:ℕ):
    ∃ k:ℕ,0 < k ∧ (qContent u v u:ℚ) / d618 u v = (k:ℚ):= by
  exact d466
    (d249 u v) (d247 u v) (qContent u v u)
    (d252 u v) (d248 u v)
    (d498 u v u) (d250 u v)
theorem d622 (u v:ℕ):
    d618 u v ≤ (qContent u v u:ℚ):= by
  obtain ⟨k,hk,heq⟩:= d486 u v
  have hD:= d624 u v
  have hk1:(1:ℚ) ≤ (k:ℚ):= by
    exact_mod_cast (show 1 ≤ k by omega)
  have hmul:(qContent u v u:ℚ) = (k:ℚ) * d618 u v:=
    (div_eq_iff (ne_of_gt hD)).mp heq
  calc
    d618 u v = 1 * d618 u v:= by ring
    _ ≤ (k:ℚ) * d618 u v:=
      mul_le_mul_of_nonneg_right hk1 (le_of_lt hD)
    _ = (qContent u v u:ℚ):= hmul.symm
end Math.B699.N79
namespace Math.B699.N16
def d254 (c d delta m:ℕ):ℚ:=
  ((((c + d) * m - delta).factorial:ℕ):ℚ) /
    (((((d * m - delta).factorial:ℕ):ℚ) ^ 2) *
      ((((c - d) * m + delta - 1).factorial:ℕ):ℚ))
def beta (c d:ℕ):ℚ:=
  (((c + d:ℕ):ℚ) ^ (c + d)) /
    ((d:ℚ) ^ (2 * d) * ((c - d:ℕ):ℚ) ^ (c - d))
theorem d255 (c d delta m:ℕ):
    0 < d254 c d delta m:= by
  unfold d254
  positivity
theorem d256 (n k:ℕ):
    (((n + k).factorial:ℕ):ℚ) =
      ((n.factorial:ℕ):ℚ) * (((n + 1).ascFactorial k:ℕ):ℚ):= by
  rw [← Nat.factorial_mul_ascFactorial,Nat.cast_mul]
theorem d257 (n:ℕ) (hn:0 < n):
    ((n.factorial:ℕ):ℚ) = (n:ℚ) * (((n - 1).factorial:ℕ):ℚ):= by
  have hpred:n - 1 + 1 = n:= Nat.sub_add_cancel (by omega)
  have hnat:n.factorial = n * (n - 1).factorial:= by
    calc
      n.factorial = (n - 1 + 1).factorial:= congrArg Nat.factorial hpred.symm
      _ = n * (n - 1).factorial:= by rw [Nat.factorial_succ,hpred]
  rw [hnat,Nat.cast_mul]
theorem d259 (c d m:ℕ)
    (hc:d < c) (hd:0 < d) (hm:0 < m):
    d254 c d 1 m =
      ((d:ℚ) ^ 2 / (((c + d:ℕ):ℚ) * ((c - d:ℕ):ℚ))) *
        d254 c d 0 m:= by
  have hcp:0 < c + d:= by omega
  have hcm:0 < c - d:= Nat.sub_pos_of_lt hc
  have ha:0 < (c + d) * m:= Nat.mul_pos hcp hm
  have hdm:0 < d * m:= Nat.mul_pos hd hm
  have hb:0 < (c - d) * m:= Nat.mul_pos hcm hm
  simp only [d254,Nat.add_zero,Nat.sub_zero,Nat.add_sub_cancel]
  rw [d257 ((c + d) * m) ha,
    d257 (d * m) hdm,
    d257 ((c - d) * m) hb]
  simp only [Nat.cast_mul]
  field_simp
  <;> ring
theorem d609
    {a b d bn bd U W m:ℚ}
    (hb:0 < b) (hd:0 < d) (hbd:0 < bd)
    (hm:0 < m) (hW:0 < W)
    (hcert:a * bd * (m + 2) * U ≤
      bn * b * d ^ 2 * (m + 1) ^ 3 * W):
    a * U / (b * d ^ 2 * m * (m + 1) * W) ≤
      (bn / bd) * (m + 1) ^ 2 / (m * (m + 2)):= by
  apply sub_nonneg.mp
  have hid:
      (bn / bd) * (m + 1) ^ 2 / (m * (m + 2)) -
        a * U / (b * d ^ 2 * m * (m + 1) * W) =
      (bn * b * d ^ 2 * (m + 1) ^ 3 * W - a * bd * (m + 2) * U) /
        (bd * b * d ^ 2 * m * (m + 1) * (m + 2) * W):= by
    field_simp
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d680
    {F:ℕ → ℚ} {B:ℚ} (hB:0 < B)
    (hstep:∀ m:ℕ,1 ≤ m →
      F (m + 1) ≤ F m * (B * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))))
    {m:ℕ} (hm:1 ≤ m):
    F m ≤ (2 * F 1 / B) * B ^ m * (m:ℚ) / ((m:ℚ) + 1):= by
  induction m,hm using Nat.le_induction with
  | base =>
      apply le_of_eq
      simp only [pow_one,Nat.cast_one]
      field_simp
      <;> ring
  | succ m hm ih =>
      have hmQ:0 < (m:ℚ):= Nat.cast_pos.mpr (by omega)
      calc
        F (m + 1) ≤
            F m * (B * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):=
          hstep m hm
        _ ≤ ((2 * F 1 / B) * B ^ m * (m:ℚ) / ((m:ℚ) + 1)) *
            (B * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):=
          mul_le_mul_of_nonneg_right ih (by positivity)
        _ = (2 * F 1 / B) * B ^ (m + 1) * ((m + 1:ℕ):ℚ) /
            (((m + 1:ℕ):ℚ) + 1):= by
          rw [pow_succ]
          simp only [Nat.cast_add,Nat.cast_one]
          field_simp
          <;> ring
theorem d672
    {F:ℕ → ℚ} {B:ℚ} (hB:0 < B) (hF:0 < F 1)
    (hstep:∀ m:ℕ,1 ≤ m →
      F (m + 1) ≤ F m * (B * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))))
    {m:ℕ} (hm:1 ≤ m):
    F m < (2 * F 1 / B) * B ^ m:= by
  have hmQ:0 < (m:ℚ):= Nat.cast_pos.mpr (by omega)
  have hpos:0 < (2 * F 1 / B) * B ^ m:= by positivity
  calc
    F m ≤ (2 * F 1 / B) * B ^ m * (m:ℚ) / ((m:ℚ) + 1):=
      d680 hB hstep hm
    _ < (2 * F 1 / B) * B ^ m:= by
      apply (div_lt_iff₀ (show 0 < (m:ℚ) + 1 by positivity)).2
      nlinarith
end Math.B699.N16
namespace Math.B699.N22
open Math.B699.N79
open Math.B699.N16
def d169 (m:ℕ):ℚ:= d618 (3 * m) (2 * m - 1)
def d168 (m:ℕ):ℚ:= d618 (3 * m - 1) (2 * m)
def d422 (x:ℚ):ℚ:=
  (4 * x) * (4 * x + 1) * (4 * x + 2) * (4 * x + 3) * x
def d421 (x:ℚ):ℚ:=
  (4 * x) * (4 * x + 1) * (4 * x + 2) * (4 * x + 3) * (x + 1)
def d153 (x:ℚ):ℚ:=
  (3 * x + 1) * (3 * x + 2) * (3 * x + 3) * (2 * x) * (2 * x + 1)
def d598 (x:ℚ):ℚ:= d422 x / d153 x
def ratioOne (x:ℚ):ℚ:= d421 x / d153 x
def d675:ℚ:= 1273397 / 1000000
def d364:ℚ:= 1318089 / 1000000
def d676:ℚ:= d675 ^ 3
def d365:ℚ:= d364 ^ 3
def d332:ℚ:= 64 / 27
def d92:ℚ:= d365 / d676
theorem d199 (m:ℕ):0 < d169 m:=
  d624 _ _
theorem d188 (m:ℕ):0 < d168 m:=
  d624 _ _
theorem d159 (x:ℚ) (hx:0 < x):0 < d153 x:= by
  unfold d153
  positivity
theorem d679:0 < d676:= by norm_num [d676,d675]
theorem d678:d676 ≤ d332:= by
  norm_num [d676,d675,d332]
theorem d94:1 ≤ d92:= by
  norm_num [d92,d365,d676,d364,d675]
theorem d93:(2:ℚ) ≤ 1 + 10 * (d92 - 1):= by
  norm_num [d92,d365,d676,d364,d675]
theorem d195 (m:ℕ) (hm:1 ≤ m):
    d169 m =
      (((4 * m - 1).factorial:ℕ):ℚ) * (((m - 1).factorial:ℕ):ℚ) /
        ((((3 * m).factorial:ℕ):ℚ) * (((2 * m - 1).factorial:ℕ):ℚ)):= by
  have hf:(2 * m - 1) / 2 = m - 1:= by omega
  have hn:3 * m + (m - 1) = 4 * m - 1:= by omega
  simp only [d169,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d184 (m:ℕ) (hm:1 ≤ m):
    d168 m =
      (((4 * m - 1).factorial:ℕ):ℚ) * ((m.factorial:ℕ):ℚ) /
        ((((3 * m - 1).factorial:ℕ):ℚ) * (((2 * m).factorial:ℕ):ℚ)):= by
  have hf:(2 * m) / 2 = m:= by omega
  have hn:3 * m - 1 + m = 4 * m - 1:= by omega
  simp only [d168,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d198:d169 1 = 1:= by
  norm_num [d169,d618,d249,d247,Nat.factorial]
theorem d187:d168 1 = 3 / 2:= by
  norm_num [d168,d618,d249,d247,Nat.factorial]
theorem d202 (k:ℕ):
    d169 (k + 2) = d169 (k + 1) * d598 ((k:ℚ) + 1):= by
  rw [d195 (k + 2) (by omega),d195 (k + 1) (by omega)]
  have hn:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hf:k + 2 - 1 = (k + 1 - 1) + 1:= by omega
  have hu:3 * (k + 2) = 3 * (k + 1) + 3:= by omega
  have hv:2 * (k + 2) - 1 = (2 * (k + 1) - 1) + 2:= by omega
  have hn1:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  have hf1:(k + 1 - 1) + 1 = k + 1:= by omega
  have hv1:(2 * (k + 1) - 1) + 1 = 2 * (k + 1):= by omega
  rw [hn,hf,hu,hv,d256 (4 * (k + 1) - 1) 4,
    d256 (k + 1 - 1) 1,d256 (3 * (k + 1)) 3,
    d256 (2 * (k + 1) - 1) 2,hn1,hf1,hv1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d598 d422 d153
  field_simp
  <;> ring
theorem d190 (k:ℕ):
    d168 (k + 2) = d168 (k + 1) * ratioOne ((k:ℚ) + 1):= by
  rw [d184 (k + 2) (by omega),d184 (k + 1) (by omega)]
  have hn:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hf:k + 2 = (k + 1) + 1:= by omega
  have hu:3 * (k + 2) - 1 = (3 * (k + 1) - 1) + 3:= by omega
  have hv:2 * (k + 2) = 2 * (k + 1) + 2:= by omega
  have hn1:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  have hu1:(3 * (k + 1) - 1) + 1 = 3 * (k + 1):= by omega
  rw [hn,hf,hu,hv,d256 (4 * (k + 1) - 1) 4,
    d256 (k + 1) 1,d256 (3 * (k + 1) - 1) 3,
    d256 (2 * (k + 1)) 2,hn1,hu1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratioOne d421 d153
  field_simp
  <;> ring
theorem d201 (m:ℕ) (hm:1 ≤ m):
    d169 (m + 1) = d169 m * d598 (m:ℚ):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  simpa only [Nat.cast_add,Nat.cast_one] using d202 k
theorem d189 (m:ℕ) (hm:1 ≤ m):
    d168 (m + 1) = d168 m * ratioOne (m:ℚ):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  simpa only [Nat.cast_add,Nat.cast_one] using d190 k
end Math.B699.N22
namespace Math.B699.N22
theorem d643 (x:ℚ) (hx:0 ≤ x):
    64 * d153 (x + 1) * (x + 2) ^ 2 ≤
      27 * d422 (x + 1) * (x + 3) ^ 2:= by
  apply sub_nonneg.mp
  calc
    0 ≤ 24 * (825 + x * (5326 + x * (12310 + x * (13836 + x * (8177 + x * (2438 + x * 288)))))):= by positivity
    _ = 27 * d422 (x + 1) * (x + 3) ^ 2 -
        64 * d153 (x + 1) * (x + 2) ^ 2:= by
      unfold d422 d153
      ring
theorem d615 (m:ℚ) (hm:1 ≤ m):
    d332 * ((m + 1) / (m + 2)) ^ 2 ≤ d598 m:= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hden:0 < d153 m:= d159 m hmpos
  have hmp:m + 2 ≠ 0:= ne_of_gt (by positivity:0 < m + 2)
  have hcert:= d643 (m - 1) (sub_nonneg.mpr hm)
  have hs1:m - 1 + 1 = m:= by ring
  have hs2:m - 1 + 2 = m + 1:= by ring
  have hs3:m - 1 + 3 = m + 2:= by ring
  simp only [hs1,hs2,hs3] at hcert
  apply sub_nonneg.mp
  have hid:d598 m - d332 * ((m + 1) / (m + 2)) ^ 2 =
      (27 * d422 m * (m + 2) ^ 2 - 64 * d153 m * (m + 1) ^ 2) /
        (27 * d153 m * (m + 2) ^ 2):= by
    unfold d598 d332
    field_simp [ne_of_gt hden,hmp]
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d200 (m:ℕ) (hm:1 ≤ m):
    d169 m * (d332 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      d169 (m + 1):= by
  rw [d201 m hm]
  exact mul_le_mul_of_nonneg_left (d615 (m:ℚ) (by exact_mod_cast hm))
    (d199 m).le
theorem d368 (x:ℚ) (hx:0 ≤ x):
    2289993275428338969 * d153 (x + 29) ≤
      1000000000000000000 * d422 (x + 29):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 2 * (1535690967499923506020080 + x * (3444096040212671766946486 + x * (451094264364845154769405 + x * (22726360010714951687520 + x * (512203561213280111915 + x * 4340363126869695674))))):= by positivity
    _ = 1000000000000000000 * d422 (x + 29) -
        2289993275428338969 * d153 (x + 29):= by
      unfold d422 d153
      ring
theorem d614 (m:ℚ) (hm:29 ≤ m):
    d365 ≤ d598 m:= by
  have hden:0 < d153 m:= d159 m (by linarith)
  have hcert:= d368 (m - 29) (sub_nonneg.mpr hm)
  have hs:m - 29 + 29 = m:= by ring
  simp only [hs] at hcert
  have hmid:d365 = (2289993275428338969:ℚ) / 1000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,d598]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  nlinarith only [hcert]
theorem d197 (m:ℕ) (hm:29 ≤ m):
    d169 m * d365 ≤ d169 (m + 1):= by
  rw [d201 m (by omega)]
  exact mul_le_mul_of_nonneg_left (d614 (m:ℚ) (by exact_mod_cast hm))
    (d199 m).le
theorem d367 (x:ℚ) (hx:0 ≤ x):
    2289993275428338969 * d153 (x + 1) ≤
      1000000000000000000 * d421 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 2 * (15602420845797971160 + x * (72868513307722865246 + x * (121061801623265109405 + x * (92008069485993237200 + x * (32552723451522717555 + x * 4340363126869695674))))):= by positivity
    _ = 1000000000000000000 * d421 (x + 1) -
        2289993275428338969 * d153 (x + 1):= by
      unfold d421 d153
      ring
theorem d611 (m:ℚ) (hm:1 ≤ m):
    d365 ≤ ratioOne m:= by
  have hden:0 < d153 m:= d159 m (by linarith)
  have hcert:= d367 (m - 1) (sub_nonneg.mpr hm)
  have hs:m - 1 + 1 = m:= by ring
  simp only [hs] at hcert
  have hmid:d365 = (2289993275428338969:ℚ) / 1000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,ratioOne]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  nlinarith only [hcert]
theorem d186 (m:ℕ) (hm:1 ≤ m):
    d168 m * d365 ≤ d168 (m + 1):= by
  rw [d189 m (by omega)]
  exact mul_le_mul_of_nonneg_left (d611 (m:ℚ) (by exact_mod_cast hm))
    (d188 m).le
end Math.B699.N22
namespace Math.B699.N17
theorem d361 {F:ℕ → ℚ} {R:ℚ} {k0:ℕ}
    (hR:0 ≤ R)
    (hstep:∀ k:ℕ,k0 ≤ k →
      F k * (R * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2) ≤ F (k + 1))
    (n:ℕ):
    F k0 * R ^ n * ((k0:ℚ) + 1) ^ 2 /
      (((k0 + n:ℕ):ℚ) + 1) ^ 2 ≤ F (k0 + n):= by
  induction n with
  | zero =>
      apply le_of_eq
      simp only [pow_zero,mul_one,Nat.add_zero]
      have hk:(k0:ℚ) + 1 ≠ 0:= by positivity
      field_simp
  | succ n ih =>
      have hk:0 < ((k0 + n:ℕ):ℚ) + 1:= by positivity
      have hk2:0 < ((k0 + n:ℕ):ℚ) + 2:= by positivity
      calc
        F k0 * R ^ (n + 1) * ((k0:ℚ) + 1) ^ 2 /
            (((k0 + (n + 1):ℕ):ℚ) + 1) ^ 2 =
          (F k0 * R ^ n * ((k0:ℚ) + 1) ^ 2 /
            (((k0 + n:ℕ):ℚ) + 1) ^ 2) *
            (R * ((((k0 + n:ℕ):ℚ) + 1) / (((k0 + n:ℕ):ℚ) + 2)) ^ 2):= by
              rw [pow_succ]
              simp only [Nat.cast_add,Nat.cast_one] at *
              field_simp
              <;> ring
        _ ≤ F (k0 + n) *
            (R * ((((k0 + n:ℕ):ℚ) + 1) / (((k0 + n:ℕ):ℚ) + 2)) ^ 2):=
          mul_le_mul_of_nonneg_right ih (mul_nonneg hR (sq_nonneg _))
        _ ≤ F (k0 + (n + 1)):= by
          simpa only [Nat.add_assoc] using hstep (k0 + n) (by omega)
theorem d360 {F:ℕ → ℚ} {R:ℚ} {K:ℕ}
    (hR:0 ≤ R)
    (hstep:∀ k:ℕ,K ≤ k → F k * R ≤ F (k + 1))
    (n:ℕ):F K * R ^ n ≤ F (K + n):= by
  induction n with
  | zero => simp
  | succ n ih =>
      calc
        F K * R ^ (n + 1) = (F K * R ^ n) * R:= by rw [pow_succ]; ring
        _ ≤ F (K + n) * R:= mul_le_mul_of_nonneg_right ih hR
        _ ≤ F (K + (n + 1)):= by
          simpa only [Nat.add_assoc] using hstep (K + n) (by omega)
theorem d700 {R:ℚ} {B:ℕ}
    (hR:1 ≤ R) (hlinear:2 ≤ 1 + (B:ℚ) * (R - 1)):
    2 ≤ R ^ B:= by
  exact hlinear.trans (one_add_mul_sub_le_pow (by linarith:-1 ≤ R) B)
theorem d702 {R:ℚ} {B:ℕ}
    (hblock:2 ≤ R ^ B) (t:ℕ):(2:ℚ) ^ t ≤ R ^ (B * t):= by
  rw [pow_mul]
  exact pow_le_pow_left₀ (by norm_num) hblock t
theorem d673 {F:ℕ → ℚ} {R:ℚ} {K T B n:ℕ}
    (hR:1 ≤ R) (hF:0 ≤ F K)
    (hstep:∀ k:ℕ,K ≤ k → F k * R ≤ F (k + 1))
    (hbase:1 ≤ F K * (2:ℚ) ^ T)
    (hlinear:2 ≤ 1 + (B:ℚ) * (R - 1))
    (hn:B * (T + 1) ≤ n):1 < F (K + n):= by
  have hp:(2:ℚ) ^ (T + 1) ≤ R ^ n:=
    (d702 (d700 hR hlinear) (T + 1)).trans
      (pow_le_pow_right₀ hR hn)
  have hbound:(2:ℚ) ≤ F (K + n):= by
    calc
      (2:ℚ) = 1 * 2:= by ring
      _ ≤ (F K * (2:ℚ) ^ T) * 2:= mul_le_mul_of_nonneg_right hbase (by norm_num)
      _ = F K * (2:ℚ) ^ (T + 1):= by rw [pow_succ]; ring
      _ ≤ F K * R ^ n:= mul_le_mul_of_nonneg_left hp hF
      _ ≤ F (K + n):= d360 (by linarith) hstep n
  exact lt_of_lt_of_le (by norm_num:(1:ℚ) < 2) hbound
end Math.B699.N17
namespace Math.B699.N22
open Math.B699.N17 Math.B699.N79
open Math.B699.N62
def d400 (m:ℕ):ℚ:= d169 m / d676 ^ m
def d399 (m:ℕ):ℚ:= d168 m / d676 ^ m
theorem d418 (m:ℕ):0 < d400 m:=
  div_pos (d199 m) (pow_pos d679 m)
theorem d410 (m:ℕ):0 < d399 m:=
  div_pos (d188 m) (pow_pos d679 m)
theorem d417:d400 1 = 1 / d676:= by
  simp only [d400,d198,pow_one]
theorem d409:d399 1 = (3 / 2:ℚ) / d676:= by
  simp only [d399,d187,pow_one]
theorem d419 (m:ℕ) (hm:1 ≤ m):
    d400 m * (1 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      d400 (m + 1):= by
  have hcoef:= mul_le_mul_of_nonneg_right d678
    (sq_nonneg ((((m:ℚ) + 1) / ((m:ℚ) + 2))))
  have hstep:d169 m *
      (d676 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤ d169 (m + 1):=
    (mul_le_mul_of_nonneg_left hcoef (d199 m).le).trans
      (d200 m hm)
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ m ≠ 0:= pow_ne_zero _ ht
  have hd:(m:ℚ) + 2 ≠ 0:= by positivity
  calc
    _ = (d169 m *
        (d676 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2)) / d676 ^ (m + 1):= by
      unfold d400
      rw [pow_succ]
      field_simp [ht,hp,hd]
      <;> ring
    _ ≤ d169 (m + 1) / d676 ^ (m + 1):=
      div_le_div_of_nonneg_right hstep (pow_pos d679 (m + 1)).le
    _ = d400 (m + 1):= rfl
theorem d416 (m:ℕ) (hm:29 ≤ m):
    d400 m * d92 ≤ d400 (m + 1):= by
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ m ≠ 0:= pow_ne_zero _ ht
  calc
    _ = (d169 m * d365) / d676 ^ (m + 1):= by
      unfold d400 d92
      rw [pow_succ]
      field_simp [ht,hp]
      <;> ring
    _ ≤ d169 (m + 1) / d676 ^ (m + 1):=
      div_le_div_of_nonneg_right (d197 m hm)
        (pow_pos d679 (m + 1)).le
    _ = d400 (m + 1):= rfl
theorem d408 (m:ℕ) (hm:1 ≤ m):
    d399 m * d92 ≤ d399 (m + 1):= by
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ m ≠ 0:= pow_ne_zero _ ht
  calc
    _ = (d168 m * d365) / d676 ^ (m + 1):= by
      unfold d399 d92
      rw [pow_succ]
      field_simp [ht,hp]
      <;> ring
    _ ≤ d168 (m + 1) / d676 ^ (m + 1):=
      div_le_div_of_nonneg_right (d186 m hm)
        (pow_pos d679 (m + 1)).le
    _ = d399 (m + 1):= rfl
theorem d414:1 ≤ d400 29 * (2:ℚ) ^ 9:= by
  have h:= d361 (F:= d400) (R:= 1) (k0:= 1)
    (by norm_num) (fun k hk => d419 k hk) 28
  have hsmall:d400 1 * 4 / 900 ≤ d400 29:= by
    convert h using 1 <;> norm_num
  have hc:(1:ℚ) ≤ (d400 1 * 4 / 900) * (2:ℚ) ^ 9:= by
    rw [d417]
    norm_num [d676,d675]
  exact hc.trans (mul_le_mul_of_nonneg_right hsmall (by norm_num))
theorem d406:1 ≤ d399 1 * (2:ℚ) ^ 1:= by
  rw [d409]
  norm_num [d676,d675]
theorem d415 (m:ℕ) (hm:129 ≤ m):1 < d400 m:= by
  have hn:10 * (9 + 1) ≤ m - 29:= by omega
  have h:= d673 (F:= d400) (R:= d92)
    (K:= 29) (T:= 9) (B:= 10) (n:= m - 29)
    d94 (d418 29).le
    (fun k hk => d416 k hk)
    d414 d93 hn
  have hindex:29 + (m - 29) = m:= by omega
  simpa only [hindex] using h
theorem d407 (m:ℕ) (hm:21 ≤ m):1 < d399 m:= by
  have hn:10 * (1 + 1) ≤ m - 1:= by omega
  have h:= d673 (F:= d399) (R:= d92)
    (K:= 1) (T:= 1) (B:= 10) (n:= m - 1)
    d94 (d410 1).le
    (fun k hk => d408 k hk)
    d406 d93 hn
  have hindex:1 + (m - 1) = m:= by omega
  simpa only [hindex] using h
theorem d196 (m:ℕ) (hm:129 ≤ m):
    d675 ^ (3 * m) < d169 m:= by
  have h:= d415 m hm
  change 1 < d169 m / d676 ^ m at h
  have hmul:= (lt_div_iff₀ (pow_pos d679 m)).mp h
  simpa only [one_mul,d676,pow_mul] using hmul
theorem d185 (m:ℕ) (hm:21 ≤ m):
    d675 ^ (3 * m) < d168 m:= by
  have h:= d407 m hm
  change 1 < d168 m / d676 ^ m at h
  have hmul:= (lt_div_iff₀ (pow_pos d679 m)).mp h
  simpa only [one_mul,d676,pow_mul] using hmul
theorem d621 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:129 ≤ m):
    (1273397 / 1000000:ℚ) ^ (3 * m) <
      d618 (3 * m - delta) (2 * m + delta - 1):= by
  rcases hdelta with rfl | rfl
  · simpa only [d675,d169,Nat.sub_zero,Nat.add_zero] using d196 m hm
  · simpa only [d675,d168,Nat.add_sub_cancel] using d185 m (by omega)
theorem d490 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:129 ≤ m):
    (1273397 / 1000000:ℚ) ^ (3 * m) <
      (qContent (3 * m - delta) (2 * m + delta - 1) (3 * m - delta):ℚ):= by
  exact (d621 delta m hdelta hm).trans_le
    (d622 (3 * m - delta) (2 * m + delta - 1))
end Math.B699.N22
namespace Math.B699.N19
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N22
theorem d301 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
        (3 * m - rowDelta row):ℚ) *
      (((4375:ℤ) ^ (5 * m) * d15 (3 * m) (2 * m - 1) 1 4375 row -
        (4374:ℤ) ^ (5 * m) * d16 (3 * m) (2 * m - 1) 1 4375 row:ℤ):ℚ) =
      (4375:ℚ) ^ (2 * m + rowDelta row - 1) *
        (d209 (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
          (3 * m - rowDelta row)).eval₂ (Int.castRingHom ℚ) (1 / 4375):= by
  obtain ⟨hp,hq⟩:= d302 m hm row
  rw [hp,hq]
  have h:= d404 (3 * m - rowDelta row)
    (2 * m + rowDelta row - 1) 1 4375 (by decide)
  simpa only [d308 m hm row,show (4375:ℤ) - 1 = 4374 by decide,
    Int.cast_one,Int.cast_ofNat,one_pow,mul_one] using h
theorem d299 (m:ℕ) (hm:129 ≤ m) (row:Bool):
    (1273397 / 1000000:ℚ) ^ (3 * m) <
      (qContent (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
        (3 * m - rowDelta row):ℚ):= by
  exact d490 (rowDelta row) m (d644 row) hm
end Math.B699.N19
namespace Math.B699.N58
open Polynomial Math.B699.N66 Math.B699.N67
open Math.B699.N18 Math.B699.N65 Math.B699.N62
private theorem d243 (c d delta m:ℕ) (hcd:d < c)
    (hdelta:delta ≤ d) (hm:1 ≤ m):
    d * m - delta = (d - delta) + d * (m - 1) ∧
    (c - d) * m + delta - 1 = (c - d - 1 + delta) + (c - d) * (m - 1):= by
  have hm':m = (m - 1) + 1:= by omega
  have hd:d * m = d * (m - 1) + d:= by
    conv_lhs => rw [hm']
    ring
  have hc:(c - d) * m = (c - d) * (m - 1) + (c - d):= by
    conv_lhs => rw [hm']
    ring
  omega
theorem d503 (c d delta m:ℕ) (z:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m):
    qKernel (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) z =
      qWeight c d delta z * qCore c d z ^ (m - 1):= by
  obtain ⟨hd,hb⟩:= d243 c d delta m hcd hdelta hm
  simp only [qKernel,qWeight,qCore,qFactor,hd,hb,mul_pow,pow_add,pow_mul]
  ring
theorem d207 (c d delta m:ℕ) (z:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m):
    eKernel (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) z =
      eWeight c d delta z * eCore c d z ^ (m - 1):= by
  obtain ⟨hd,hb⟩:= d243 c d delta m hcd hdelta hm
  simp only [eKernel,eWeight,eCore,eFactor,hd,hb,mul_pow,pow_add,pow_mul]
  ring
theorem d502 (c d delta m:ℕ) (z lam:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m) (hlam:0 ≤ lam)
    (tree:d1 lam (qWeight c d delta z) (qCore c d z)):
    |moment (qKernel (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) z)| ≤
      lam ^ (m - 1) * moment (qWeight c d delta z):= by
  rw [d503 c d delta m z hcd hdelta hm]
  exact d371 lam hlam tree (m - 1)
theorem d206 (c d delta m:ℕ) (z lam:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m) (hlam:0 ≤ lam)
    (tree:d1 lam (eWeight c d delta z) (eCore c d z)):
    |moment (eKernel (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) z)| ≤
      lam ^ (m - 1) * moment (eWeight c d delta z):= by
  rw [d207 c d delta m z hcd hdelta hm]
  exact d371 lam hlam tree (m - 1)
theorem d471 (A B C:ℕ):0 < d469 A B C:= by
  unfold d469
  exact div_pos (Nat.cast_pos.mpr (Nat.factorial_pos _))
    (mul_pos (mul_pos (Nat.cast_pos.mpr (Nat.factorial_pos _))
      (Nat.cast_pos.mpr (Nat.factorial_pos _))) (Nat.cast_pos.mpr (Nat.factorial_pos _)))
theorem d44 (c d delta m:ℕ) (z lam:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m) (hlam:0 ≤ lam)
    (tree:d1 lam (qWeight c d delta z) (qCore c d z)):
    |(d511 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta)).eval₂
        (Int.castRingHom ℚ) z| ≤
      d469 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) *
        (lam ^ (m - 1) * moment (qWeight c d delta z)):= by
  rw [← d522,d523]
  simp only [qMoment,abs_mul,abs_pow,abs_neg,abs_one,one_pow,one_mul]
  rw [abs_of_pos (d471 _ _ _)]
  exact mul_le_mul_of_nonneg_left
    (d502 c d delta m z lam hcd hdelta hm hlam tree)
    (le_of_lt (d471 _ _ _))
theorem d26 (c d delta m:ℕ) (z lam:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m) (hlam:0 ≤ lam)
    (tree:d1 lam (eWeight c d delta z) (eCore c d z)):
    |(d209 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta)).eval₂
        (Int.castRingHom ℚ) z| ≤
      d469 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) *
        (lam ^ (m - 1) * moment (eWeight c d delta z)):= by
  rw [← d213,d214]
  simp only [eMoment,abs_mul]
  rw [abs_of_pos (d471 _ _ _)]
  exact mul_le_mul_of_nonneg_left
    (d206 c d delta m z lam hcd hdelta hm hlam tree)
    (le_of_lt (d471 _ _ _))
end Math.B699.N58
namespace Math.B699.N64
open Polynomial Math.B699.N66 Math.B699.N67
open Math.B699.N62 Math.B699.N58 Math.B699.N18
open Math.B699.N16
noncomputable def actualQ (c d delta m:ℕ) (z:ℚ):ℚ:=
  (d511 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta)).eval₂
    (Int.castRingHom ℚ) z
noncomputable def actualE (c d delta m:ℕ) (z:ℚ):ℚ:=
  (d209 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta)).eval₂
    (Int.castRingHom ℚ) z
theorem d470 (c d delta m:ℕ)
    (hcd:d < c) (hdelta:delta ≤ d) (hm:1 ≤ m):
    d469 (d * m - delta) ((c - d) * m + delta - 1) (d * m - delta) =
      d254 c d delta m:= by
  have hm':m = (m - 1) + 1:= by omega
  have hd:d * m = d * (m - 1) + d:= by
    conv_lhs => rw [hm']
    ring
  have he:(c - d) * m = (c - d) * (m - 1) + (c - d):= by
    conv_lhs => rw [hm']
    ring
  have hc:c = d + (c - d):= by omega
  have htotal:(c + d) * m = d * m + (c - d) * m + d * m:= by
    conv_lhs => rw [hc]
    ring
  have hsum:d * m - delta + ((c - d) * m + delta - 1) +
      (d * m - delta) + 1 = (c + d) * m - delta:= by omega
  unfold d469 d254
  rw [hsum]
  congr 1
  ring
theorem d17 (c d delta:ℕ) (z:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hz:0 ≤ z):
    |actualQ c d delta 1 z| = d254 c d delta 1 * moment (qWeight c d delta z):= by
  unfold actualQ
  rw [← d522,d523]
  simp only [qMoment,abs_mul,abs_pow,abs_neg,abs_one,one_pow,one_mul]
  rw [abs_of_pos (d471 _ _ _)]
  rw [d503 c d delta 1 z hcd hdelta (by omega)]
  simp only [Nat.sub_self,pow_zero,mul_one]
  rw [abs_of_nonneg (d77 (d146 c d delta z hz))]
  have hp:d469 (d - delta) (c - d + delta - 1) (d - delta) =
      d254 c d delta 1:= by
    simpa only [Nat.mul_one] using d470 c d delta 1 hcd hdelta (by omega)
  rw [hp]
theorem d14 (c d delta:ℕ) (z:ℚ)
    (hcd:d < c) (hdelta:delta ≤ d) (hz:z ≤ 1):
    |actualE c d delta 1 z| = d254 c d delta 1 * moment (eWeight c d delta z):= by
  unfold actualE
  rw [← d213,d214]
  simp only [eMoment,abs_mul]
  rw [abs_of_pos (d471 _ _ _)]
  rw [d207 c d delta 1 z hcd hdelta (by omega)]
  simp only [Nat.sub_self,pow_zero,mul_one]
  rw [abs_of_nonneg (d77 (d142 c d delta z hz))]
  have hp:d469 (d - delta) (c - d + delta - 1) (d - delta) =
      d254 c d delta 1:= by
    simpa only [Nat.mul_one] using d470 c d delta 1 hcd hdelta (by omega)
  rw [hp]
end Math.B699.N64
namespace Math.B699.N39
open Math.B699.N19 Math.B699.N60
open Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N64
def d147:ℚ:= (1273397 / 1000000:ℚ) ^ 3
noncomputable def qEval (m:ℕ) (row:Bool):ℚ:=
  actualQ 5 3 (rowDelta row) m (1 / 4375)
noncomputable def eEval (m:ℕ) (row:Bool):ℚ:=
  actualE 5 3 (rowDelta row) m (1 / 4375)
noncomputable def content (m:ℕ) (row:Bool):ℚ:=
  (qContent (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
    (3 * m - rowDelta row):ℚ)
def qRow (m:ℕ) (row:Bool):ℤ:= d16 (3 * m) (2 * m - 1) 1 4375 row
def rowError (m:ℕ) (row:Bool):ℤ:=
  (4375:ℤ) ^ (5 * m) * d15 (3 * m) (2 * m - 1) 1 4375 row -
    (4374:ℤ) ^ (5 * m) * qRow m row
theorem d148:0 < d147:= by norm_num [d147]
theorem d149 (m:ℕ) (hm:129 ≤ m) (row:Bool):
    d147 ^ m ≤ content m row:= by
  simpa only [d147,content,← pow_mul] using
    (le_of_lt (d299 m hm row))
theorem d568 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (qRow m row:ℚ) =
      (4375:ℚ) ^ (3 * m - rowDelta row) * qEval m row:= by
  have hq:= (d302 m hm row).2
  change (qContent (3 * m - rowDelta row) (2 * m + rowDelta row - 1)
      (3 * m - rowDelta row):ℚ) *
      (d16 (3 * m) (2 * m - 1) 1 4375 row:ℚ) = _
  rw [hq,d497]
  have h:= d569 (3 * m - rowDelta row)
    (2 * m + rowDelta row - 1) (3 * m - rowDelta row) 1 4375 (by decide)
  simpa only [qEval,actualQ,Int.cast_one,Int.cast_ofNat] using h
theorem d234 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (rowError m row:ℚ) =
      (4375:ℚ) ^ (2 * m + rowDelta row - 1) * eEval m row:= by
  simpa only [content,rowError,qRow,eEval,actualE] using
    d301 m hm row
theorem d42 (m:ℕ) (hm:129 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 ≤ BQ) (hQ:|qEval m row| ≤ BQ ^ m):
    d147 ^ m * |(qRow m row:ℚ)| ≤ ((4375:ℚ) ^ 3 * BQ) ^ m:= by
  have h:= d401 (content m row) (d147 ^ m)
    ((4375:ℚ) ^ (3 * m - rowDelta row)) (qRow m row) (qEval m row) (BQ ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d568 m (by omega) row) hQ
  calc
    _ ≤ (4375:ℚ) ^ (3 * m - rowDelta row) * BQ ^ m:= h
    _ ≤ (4375:ℚ) ^ (3 * m) * BQ ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 4375) (Nat.sub_le _ _))
        (pow_nonneg hBQ m)
    _ = ((4375:ℚ) ^ 3 * BQ) ^ m:= by rw [mul_pow,← pow_mul]
theorem d23 (m:ℕ) (hm:129 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 ≤ BE) (hE:|eEval m row| ≤ BE ^ m):
    d147 ^ m * |(rowError m row:ℚ)| ≤ ((4375:ℚ) ^ 2 * BE) ^ m:= by
  have hv:2 * m + rowDelta row - 1 ≤ 2 * m:= by
    rcases d644 row with h | h <;> rw [h] <;> omega
  have h:= d401 (content m row) (d147 ^ m)
    ((4375:ℚ) ^ (2 * m + rowDelta row - 1)) (rowError m row) (eEval m row) (BE ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d234 m (by omega) row) hE
  calc
    _ ≤ (4375:ℚ) ^ (2 * m + rowDelta row - 1) * BE ^ m:= h
    _ ≤ (4375:ℚ) ^ (2 * m) * BE ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 4375) hv) (pow_nonneg hBE m)
    _ = ((4375:ℚ) ^ 2 * BE) ^ m:= by rw [mul_pow,← pow_mul]
end Math.B699.N39
namespace Math.B699.N39
def d510:ℚ:= (625:ℚ) ^ 5 * d147
def d501 (BQ:ℚ):ℚ:= (2:ℚ) ^ 5 * (4375:ℚ) ^ 3 * BQ
def qRate (BQ:ℚ):ℚ:= d510 / d501 BQ
def d704:ℚ:= ((625:ℚ) * 2187) ^ 5 * d147
def d703 (BE:ℚ):ℚ:= (4375:ℚ) ^ 2 * BE
def wRate (BE:ℚ):ℚ:= d704 / d703 BE
theorem d45 (m:ℕ) (hm:129 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 < BQ) (hQ:|qEval m row| ≤ BQ ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m):
    2 * ((2:ℚ) ^ (5 * m) * 24 * |(qRow m row:ℚ)|) < (625:ℚ) ^ (5 * m):= by
  have hden:0 < d501 BQ:= by unfold d501; positivity
  have hnum:(48:ℚ) * d501 BQ ^ m < d510 ^ m:= by
    calc
      _ < qRate BQ ^ m * d501 BQ ^ m:=
        mul_lt_mul_of_pos_right hA (pow_pos hden m)
      _ = d510 ^ m:= d612 d510 (d501 BQ) (ne_of_gt hden) m
  have hsmall:((48:ℚ) * 2 ^ (5 * m)) * ((4375:ℚ) ^ 3 * BQ) ^ m <
      (625:ℚ) ^ (5 * m) * d147 ^ m:= by
    calc
      _ = (48:ℚ) * d501 BQ ^ m:= by
        simp only [d501,mul_pow,← pow_mul]
        ring
      _ < d510 ^ m:= hnum
      _ = (625:ℚ) ^ (5 * m) * d147 ^ m:= by
        simp only [d510,mul_pow,← pow_mul]
  have h:= d705 (d147 ^ m) ((625:ℚ) ^ (5 * m))
    ((48:ℚ) * 2 ^ (5 * m)) |(qRow m row:ℚ)| (((4375:ℚ) ^ 3 * BQ) ^ m)
    (pow_pos d148 m) (by positivity)
    (d42 m hm row BQ (le_of_lt hBQ) hQ) hsmall
  nlinarith [h]
theorem d27 (m:ℕ) (hm:129 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 < BE) (hE:|eEval m row| ≤ BE ^ m)
    (V Nq:ℕ) (hNV:(2187:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    2 * (|(rowError m row:ℚ)| * (V:ℚ)) < (625:ℚ) ^ (5 * m):= by
  have hden:0 < d703 BE:= by unfold d703; positivity
  have hsmall:(2 * (V:ℚ)) * d703 BE ^ m <
      (625:ℚ) ^ (5 * m) * d147 ^ m:= by
    apply (Rat.mul_lt_mul_right (pow_pos (by norm_num:(0:ℚ) < 2187) (5 * m))).mp
    calc
      (2 * (V:ℚ)) * d703 BE ^ m * (2187:ℚ) ^ (5 * m) =
          (2 * (Nq:ℚ)) * d703 BE ^ m:= by rw [← hNV]; ring
      _ < wRate BE ^ m * d703 BE ^ m:=
        mul_lt_mul_of_pos_right hNsmall (pow_pos hden m)
      _ = d704 ^ m:= d612 d704 (d703 BE) (ne_of_gt hden) m
      _ = ((625:ℚ) ^ (5 * m) * d147 ^ m) * (2187:ℚ) ^ (5 * m):= by
        simp only [d704,mul_pow,← pow_mul]
        ring
  have h:= d705 (d147 ^ m) ((625:ℚ) ^ (5 * m))
    (2 * (V:ℚ)) |(rowError m row:ℚ)| (d703 BE ^ m)
    (pow_pos d148 m) (by positivity)
    (d23 m hm row BE (le_of_lt hBE) hE) hsmall
  nlinarith [h]
theorem d36 (m:ℕ) (hm:129 ≤ m) (row:Bool)
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:|qEval m row| ≤ BQ ^ m) (hE:|eEval m row| ≤ BE ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m)
    (V Nq:ℕ) (hNV:(2187:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    (2:ℤ) ^ (5 * m) * 24 * |qRow m row| + |rowError m row| * (V:ℤ) <
      (625:ℤ) ^ (5 * m):= by
  have h:= d674
    ((2:ℚ) ^ (5 * m) * 24 * |(qRow m row:ℚ)|)
    (|(rowError m row:ℚ)| * (V:ℚ)) ((625:ℚ) ^ (5 * m))
    (d45 m hm row BQ hBQ hQ hA)
    (d27 m hm row BE hBE hE V Nq hNV hNsmall)
  exact_mod_cast h
end Math.B699.N39
namespace Math.B699.N39
open Math.B699.N19 Math.B699.N6
theorem d303
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:∀ m:ℕ,129 ≤ m → ∀ row:Bool,|qEval m row| ≤ BQ ^ m)
    (hE:∀ m:ℕ,129 ≤ m → ∀ row:Bool,|eEval m row| ≤ BE ^ m)
    (hAone:1 ≤ qRate BQ) (hAbase:(48:ℚ) < qRate BQ ^ 213)
    (hW:(d295:ℚ) ≤ wRate BE)
    (hprevious:d295 ^ (d293 - 1) ≤ 4 * d294)
    (hrateP:(5:ℕ) ^ 20000 ≤ d295 ^ 646)
    (hbaseP:((5:ℕ) ^ 20000) ^ d293 ≤ d294 ^ 646)
    (hlookP:(4:ℕ) ^ 646 * (5 ^ 20000) ^ (d293 + 1) ≤
      d295 ^ (646 * d293))
    (hrateQ:(3:ℕ) ^ 35000 ≤ d295 ^ 772)
    (hbaseQ:((3:ℕ) ^ 35000) ^ d293 ≤ d294 ^ 772)
    (hlookQ:(4:ℕ) ^ 772 * (3 ^ 35000) ^ (d293 + 1) ≤
      d295 ^ (772 * d293))
    (Y e f A C:ℕ) (hY:d294 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 3 ^ f * C)
    (hupperQ:3 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (3:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 354 ≤ A ^ 1000 ∨ Y ^ 228 ≤ C ^ 1000:= by
  by_cases hP:Y ^ 354 ≤ A ^ 1000
  · exact Or.inl hP
  by_cases hQcofactor:Y ^ 228 ≤ C ^ 1000
  · exact Or.inr hQcofactor
  exfalso
  have hsmallP:A ^ 1000 < Y ^ 354:= Nat.lt_of_not_ge hP
  have hsmallQ:C ^ 1000 < Y ^ 228:= Nat.lt_of_not_ge hQcofactor
  let m:= d292 Y
  obtain ⟨he,hf⟩:= d306 Y e f A C hY hprevious
    hrateP hbaseP hlookP hrateQ hbaseQ hlookQ hwindowP hwindowQ hsmallP hsmallQ
  change 20 * m < e at he
  change 35 * m < f at hf
  have hm:129 ≤ m:= d307 Y hY hprevious
  have hmM:213 ≤ m:= by
    have h:= d341 d295 d294 Y d293
      d296 hY (by decide) hprevious
    exact h
  have hAm:(48:ℚ) < qRate BQ ^ m:=
    lt_of_lt_of_le hAbase (pow_le_pow_right₀ hAone hmM)
  have hthreshold:(4:ℚ) * (Y:ℚ) < (d295:ℚ) ^ m:= by
    have h:= d345 d295 Y d296
    change 4 * Y < d295 ^ m at h
    exact_mod_cast h
  have hWm:(4:ℚ) * (Y:ℚ) < wRate BE ^ m:=
    lt_of_lt_of_le hthreshold (pow_le_pow_left₀ (Nat.cast_nonneg d295) hW m)
  let V:ℕ:= 3 ^ (f - 35 * m) * C
  let Nq:ℕ:= 3 ^ f * C
  have hNVnat:(2187:ℕ) ^ (5 * m) * V = Nq:= by
    have hpow:(2187:ℕ) ^ (5 * m) = (3:ℕ) ^ (35 * m):= by
      calc
        _ = ((3:ℕ) ^ 7) ^ (5 * m):= by norm_num
        _ = (3:ℕ) ^ (35 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
    dsimp only [V,Nq]
    rw [hpow]
    exact d244 3 f (35 * m) C (Nat.le_of_lt hf)
  have hNV:(2187:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ):= by exact_mod_cast hNVnat
  have hNsmall:2 * (Nq:ℚ) < wRate BE ^ m:= by
    have hN:(Nq:ℚ) ≤ 2 * (Y:ℚ):= by exact_mod_cast hupperQ
    linarith
  obtain ⟨row,_,hlower⟩:= d300 m e f A C
    (by omega) (Nat.le_of_lt he) (Nat.le_of_lt hf) hC hgap
  have hVcast:(3:ℤ) ^ (f - 35 * m) * (C:ℤ) = (V:ℤ):= by
    dsimp only [V]
    simp only [Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have hVabs:|(3:ℤ) ^ (f - 35 * m) * (C:ℤ)| = (V:ℤ):= by
    rw [hVcast,abs_of_nonneg (Int.natCast_nonneg V)]
  have hlow:(625:ℤ) ^ (5 * m) ≤
      (2:ℤ) ^ (5 * m) * 24 * |qRow m row| + |rowError m row| * (V:ℤ):= by
    simpa only [qRow,rowError,hVabs] using hlower
  have hstrict:= d36 m hm row BQ BE hBQ hBE
    (hQ m hm row) (hE m hm row) hAm V Nq hNV hNsmall
  exact (not_lt_of_ge hlow) hstrict
end Math.B699.N39
namespace Math.B699.N16
def d425 (m:ℚ):ℚ:=
  (8 * m + 1) * (8 * m + 2) * (8 * m + 3) * (8 * m + 4) * (8 * m + 5) * (8 * m + 6) * (8 * m + 7)
def d156 (m:ℚ):ℚ:=
  (3 * m + 1) * (3 * m + 2) * (3 * m + 1) * (3 * m + 2) * (2 * m + 1)
def d601 (m:ℚ):ℚ:=
  8 * d425 m /
    (2 * 3 ^ 2 * m * (m + 1) * d156 m)
theorem d102 (x:ℚ) (hx:0 ≤ x):
    8 * 729 * (x + 3) * d425 (x + 1) ≤
      4194304 * 2 * 3 ^ 2 * (x + 2) ^ 3 * d156 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 1152 * (136578525 + x * (531865645 + x * (860032554 + x * (739144464 + x * (356098016 + x * (91183104 + x * 9695232)))))):= by positivity
    _ = 4194304 * 2 * 3 ^ 2 * (x + 2) ^ 3 * d156 (x + 1) -
        8 * 729 * (x + 3) * d425 (x + 1):= by
      unfold d425 d156
      ring
theorem d606 (m:ℚ) (hm:1 ≤ m):
    d601 m ≤ beta 5 3 * (m + 1) ^ 2 / (m * (m + 2)):= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hcert:= d102 (m - 1) (sub_nonneg.mpr hm)
  have hs₁:m - 1 + 1 = m:= by ring
  have hs₂:m - 1 + 2 = m + 1:= by ring
  have hs₃:m - 1 + 3 = m + 2:= by ring
  simp only [hs₁,hs₂,hs₃] at hcert
  have hW:0 < d156 m:= by
    unfold d156
    positivity
  have hbeta:beta 5 3 = (4194304:ℚ) / 729:= by norm_num [beta]
  rw [hbeta]
  exact d609 (by norm_num) (by norm_num) (by norm_num)
    hmpos hW hcert
theorem d277 (k:ℕ):
    d254 5 3 0 (k + 2) =
      d254 5 3 0 (k + 1) * d601 ((k:ℚ) + 1):= by
  change (((8 * (k + 2)).factorial:ℕ):ℚ) /
      (((((3 * (k + 2)).factorial:ℕ):ℚ) ^ 2) *
        (((2 * (k + 2) - 1).factorial:ℕ):ℚ)) =
    (((8 * (k + 1)).factorial:ℕ):ℚ) /
      (((((3 * (k + 1)).factorial:ℕ):ℚ) ^ 2) *
        (((2 * (k + 1) - 1).factorial:ℕ):ℚ)) * d601 ((k:ℚ) + 1)
  have ha:8 * (k + 2) = 8 * (k + 1) + 8:= by omega
  have hd:3 * (k + 2) = 3 * (k + 1) + 3:= by omega
  have hb:2 * (k + 2) - 1 = (2 * (k + 1) - 1) + 2:= by omega
  have hp:(2 * (k + 1) - 1) + 1 = 2 * (k + 1):= by omega
  rw [ha,hd,hb,d256 (8 * (k + 1)) 8,
    d256 (3 * (k + 1)) 3,
    d256 (2 * (k + 1) - 1) 2,hp]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d601 d425 d156
  field_simp
  <;> ring
theorem d272 (m:ℕ) (hm:1 ≤ m):
    d254 5 3 0 (m + 1) ≤ d254 5 3 0 m *
      (beta 5 3 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  rw [d277]
  have hk:0 ≤ (k:ℚ):= Nat.cast_nonneg k
  have hratio:= d606 ((k:ℚ) + 1) (by linarith)
  have hmul:= mul_le_mul_of_nonneg_left hratio (d255 5 3 0 (k + 1)).le
  simpa only [Nat.cast_add,Nat.cast_one] using hmul
theorem d267 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 5 3 delta (m + 1) ≤ d254 5 3 delta m *
      (beta 5 3 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  rcases hdelta with rfl | rfl
  · exact d272 m hm
  · rw [d259 5 3 (m + 1) (by norm_num) (by norm_num) (by omega),
      d259 5 3 m (by norm_num) (by norm_num) (by omega)]
    have hmul:= mul_le_mul_of_nonneg_left (d272 m hm)
      (show (0:ℚ) ≤ (3:ℚ) ^ 2 / ((8:ℚ) * (2:ℚ)) by norm_num)
    convert hmul using 1 <;> norm_num [mul_assoc] <;> rfl
theorem d282 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 5 3 delta m <
      (2 * d254 5 3 delta 1 / beta 5 3) * beta 5 3 ^ m:= by
  exact d672 (by norm_num [beta]) (d255 5 3 delta 1)
    (fun n hn => d267 delta n hdelta hn) hm
end Math.B699.N16
namespace Math.B699.N39
open Math.B699.N64 Math.B699.N58
open Math.B699.N65 Math.B699.N18 Math.B699.N66
open Math.B699.N16 Math.B699.N19
def qLambda:ℚ:= 440758604932333255282947863 / 39614081257132168796771975168
def eLambda:ℚ:= 618834739845914957406423393 / 39614081257132168796771975168
def qBase:ℚ:= beta 5 3 * qLambda
def eBase:ℚ:= beta 5 3 * eLambda
theorem d309:0 < qLambda ∧ 0 < eLambda ∧ 0 < qBase ∧ 0 < eBase:= by
  norm_num [qLambda,eLambda,qBase,eBase,beta]
theorem d319 (F K beta lam weight:ℚ) (m:ℕ)
    (hm:1 ≤ m) (hbeta:0 ≤ beta) (hlam:0 ≤ lam) (hweight:0 ≤ weight)
    (hF:F ≤ K * beta ^ m) (hcap:K * weight ≤ lam):
    F * (lam ^ (m - 1) * weight) ≤ (beta * lam) ^ m:= by
  calc
    _ ≤ (K * beta ^ m) * (lam ^ (m - 1) * weight):=
      mul_le_mul_of_nonneg_right hF (mul_nonneg (pow_nonneg hlam _) hweight)
    _ = (beta ^ m * lam ^ (m - 1)) * (K * weight):= by ring
    _ ≤ (beta ^ m * lam ^ (m - 1)) * lam:=
      mul_le_mul_of_nonneg_left hcap (mul_nonneg (pow_nonneg hbeta _) (pow_nonneg hlam _))
    _ = (beta * lam) ^ m:= by
      simp only [mul_pow]
      rw [mul_assoc,← pow_succ,Nat.sub_add_cancel hm]
theorem d46 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (qWeight 5 3 delta (1 / 4375)) (qCore 5 3 (1 / 4375)))
    (hcap:2 * |actualQ 5 3 delta 1 (1 / 4375)| ≤ beta 5 3 * lam):
    |actualQ 5 3 delta m (1 / 4375)| ≤ (beta 5 3 * lam) ^ m:= by
  have hd:delta ≤ 3:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 5 3:= by norm_num [beta]
  have hw:0 ≤ moment (qWeight 5 3 delta (1 / 4375)):=
    d77 (d146 5 3 delta (1 / 4375) (by norm_num))
  have heq:(2 * d254 5 3 delta 1 / beta 5 3) *
      moment (qWeight 5 3 delta (1 / 4375)) =
      2 * |actualQ 5 3 delta 1 (1 / 4375)| / beta 5 3:= by
    rw [d17 5 3 delta (1 / 4375) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 5 3 delta 1 / beta 5 3) *
      moment (qWeight 5 3 delta (1 / 4375)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 5 3)] using hcap)
  have hsource:= d44 5 3 delta m (1 / 4375) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 5 3 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d282 delta m hdelta hm)) hcap')
theorem d28 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (eWeight 5 3 delta (1 / 4375)) (eCore 5 3 (1 / 4375)))
    (hcap:2 * |actualE 5 3 delta 1 (1 / 4375)| ≤ beta 5 3 * lam):
    |actualE 5 3 delta m (1 / 4375)| ≤ (beta 5 3 * lam) ^ m:= by
  have hd:delta ≤ 3:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 5 3:= by norm_num [beta]
  have hw:0 ≤ moment (eWeight 5 3 delta (1 / 4375)):=
    d77 (d142 5 3 delta (1 / 4375) (by norm_num))
  have heq:(2 * d254 5 3 delta 1 / beta 5 3) *
      moment (eWeight 5 3 delta (1 / 4375)) =
      2 * |actualE 5 3 delta 1 (1 / 4375)| / beta 5 3:= by
    rw [d14 5 3 delta (1 / 4375) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 5 3 delta 1 / beta 5 3) *
      moment (eWeight 5 3 delta (1 / 4375)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 5 3)] using hcap)
  have hsource:= d26 5 3 delta m (1 / 4375) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 5 3 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d282 delta m hdelta hm)) hcap')
theorem d671
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375))
      (qCore 5 3 (1 / 4375)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375))
      (eCore 5 3 (1 / 4375)))
    (qc:∀ row:Bool,2 * |actualQ 5 3 (rowDelta row) 1 (1 / 4375)| ≤ qBase)
    (ec:∀ row:Bool,2 * |actualE 5 3 (rowDelta row) 1 (1 / 4375)| ≤ eBase):
    (∀ m:ℕ,129 ≤ m → ∀ row:Bool,|qEval m row| ≤ qBase ^ m) ∧
      (∀ m:ℕ,129 ≤ m → ∀ row:Bool,|eEval m row| ≤ eBase ^ m):= by
  constructor
  · intro m hm row
    exact d46 (rowDelta row) m (d644 row) (by omega)
      qLambda d309.1 (qt row) (qc row)
  · intro m hm row
    exact d28 (rowDelta row) m (d644 row) (by omega)
      eLambda d309.2.1 (et row) (ec row)
end Math.B699.N39
namespace Math.B699.N39
open Math.B699.N64 Math.B699.N62
open Math.B699.N16 Math.B699.N19
theorem d311 (row:Bool):
    2 * |actualQ 5 3 (rowDelta row) 1 (1 / 4375)| ≤ qBase:= by
  cases row <;>
    norm_num [actualQ,rowDelta,qBase,beta,qLambda,d511,
      d118,d485,d505,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d310 (row:Bool):
    2 * |actualE 5 3 (rowDelta row) 1 (1 / 4375)| ≤ eBase:= by
  cases row <;>
    norm_num [actualE,rowDelta,eBase,beta,eLambda,d209,
      d118,d204,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d312:1 ≤ qRate qBase:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda]
theorem d313:(d295:ℚ) ≤ wRate eBase:= by
  norm_num [d295,wRate,d704,d703,d147,eBase,beta,eLambda]
end Math.B699.N39
namespace Math.B699.N39
open Math.B699.N19 Math.B699.N65 Math.B699.N18
theorem d304
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375))
      (qCore 5 3 (1 / 4375)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375))
      (eCore 5 3 (1 / 4375)))
    (hAbase:(48:ℚ) < qRate qBase ^ 213)
    (hprevious:d295 ^ (d293 - 1) ≤ 4 * d294)
    (hrateP:(5:ℕ) ^ 20000 ≤ d295 ^ 646)
    (hbaseP:((5:ℕ) ^ 20000) ^ d293 ≤ d294 ^ 646)
    (hlookP:(4:ℕ) ^ 646 * (5 ^ 20000) ^ (d293 + 1) ≤
      d295 ^ (646 * d293))
    (hrateQ:(3:ℕ) ^ 35000 ≤ d295 ^ 772)
    (hbaseQ:((3:ℕ) ^ 35000) ^ d293 ≤ d294 ^ 772)
    (hlookQ:(4:ℕ) ^ 772 * (3 ^ 35000) ^ (d293 + 1) ≤
      d295 ^ (772 * d293))
    (Y e f A C:ℕ) (hY:d294 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 3 ^ f * C)
    (hupperQ:3 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (3:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 354 ≤ A ^ 1000 ∨ Y ^ 228 ≤ C ^ 1000:= by
  obtain ⟨hQ,hE⟩:= d671 qt et
    d311 d310
  exact d303 qBase eBase
    d309.2.2.1 d309.2.2.2 hQ hE
    d312 hAbase d313
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N39
namespace Math.B699.N35
open Math.B699.N19 Math.B699.N39
open Math.B699.N65 Math.B699.N18
open Math.B699.N16
theorem d18:qRate qBase = d5:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda,
    d5,d4,d3]
theorem d19:(48:ℚ) < qRate qBase ^ 213:= by
  rw [d18]
  exact d7
theorem d39:
    (48:ℚ) < qRate qBase ^ 213 ∧
    d295 ^ (d293 - 1) ≤ 4 * d294 ∧
    (5:ℕ) ^ 20000 ≤ d295 ^ 646 ∧
    ((5:ℕ) ^ 20000) ^ d293 ≤ d294 ^ 646 ∧
    (4:ℕ) ^ 646 * (5 ^ 20000) ^ (d293 + 1) ≤ d295 ^ (646 * d293) ∧
    (3:ℕ) ^ 35000 ≤ d295 ^ 772 ∧
    ((3:ℕ) ^ 35000) ^ d293 ≤ d294 ^ 772 ∧
    (4:ℕ) ^ 772 * (3 ^ 35000) ^ (d293 + 1) ≤ d295 ^ (772 * d293):= by
  have h:= And.intro d19
    (And.intro d468
      (And.intro p_rate
        (And.intro p_base
          (And.intro d457
            (And.intro q_rate (And.intro q_base d573))))))
  simpa only [d295,d99,d293,d294] using h
theorem d305
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375))
      (qCore 5 3 (1 / 4375)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375))
      (eCore 5 3 (1 / 4375)))
    (Y e f A C:ℕ) (hY:d294 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 3 ^ f * C)
    (hupperQ:3 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (3:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 354 ≤ A ^ 1000 ∨ Y ^ 228 ≤ C ^ 1000:= by
  obtain ⟨hA,hprevious,hrateP,hbaseP,hlookP,hrateQ,hbaseQ,hlookQ⟩:=
    d39
  exact d304 qt et hA
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N35
namespace N5.N32
open N5.N44
open Math.B699.N19 Math.B699.N39 Math.B699.N35
open Math.B699.N65 Math.B699.N18
theorem d335 {n a b:ℕ} (ha:a < 11) (hb:b < 11):
    |((n - a:ℕ):ℤ) - ((n - b:ℕ):ℤ)| ≤ 10:= by
  apply abs_le.mpr
  constructor <;> omega
theorem d62 {n p:ℕ} (hn:20 ≤ n) (window:d2 n p):
    ceilHalf n ≤ p ^ (n.choose 11).factorization p * window.cofactor ∧
      p ^ (n.choose 11).factorization p * window.cofactor ≤ 2 * ceilHalf n:= by
  have hrepr:p ^ (n.choose 11).factorization p * window.cofactor = n - window.offset:= by
    simpa only [d472,Nat.mul_comm] using window.equation
  rw [hrepr]
  exact d713 hn window.offset_lt
theorem d135
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375))
      (qCore 5 3 (1 / 4375)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375))
      (eCore 5 3 (1 / 4375)))
    {n:ℕ} (hn:20 ≤ n) (hY:d294 ≤ ceilHalf n)
    (wp:d2 n 5) (wq:d2 n 3):
    (d472 n 5) ^ 1000 * (ceilHalf n) ^ 354 ≤ n ^ 1000 ∨
      (d472 n 3) ^ 1000 * (ceilHalf n) ^ 228 ≤ n ^ 1000:= by
  have hpBounds:= d62 hn wp
  have hqBounds:= d62 hn wq
  have hpNat:(5:ℕ) ^ (n.choose 11).factorization 5 * wp.cofactor = n - wp.offset:= by
    simpa only [d472,Nat.mul_comm] using wp.equation
  have hqNat:(3:ℕ) ^ (n.choose 11).factorization 3 * wq.cofactor = n - wq.offset:= by
    simpa only [d472,Nat.mul_comm] using wq.equation
  have hpInt:(5:ℤ) ^ (n.choose 11).factorization 5 * (wp.cofactor:ℤ) =
      ((n - wp.offset:ℕ):ℤ):= by exact_mod_cast hpNat
  have hqInt:(3:ℤ) ^ (n.choose 11).factorization 3 * (wq.cofactor:ℤ) =
      ((n - wq.offset:ℕ):ℤ):= by exact_mod_cast hqNat
  have hgap:|(5:ℤ) ^ (n.choose 11).factorization 5 * (wp.cofactor:ℤ) -
      (3:ℤ) ^ (n.choose 11).factorization 3 * (wq.cofactor:ℤ)| ≤ 24:= by
    rw [hpInt,hqInt]
    exact le_trans (d335 wp.offset_lt wq.offset_lt) (by decide:(10:ℤ) ≤ 24)
  have hcof:= d305 qt et (ceilHalf n)
    ((n.choose 11).factorization 5) ((n.choose 11).factorization 3) wp.cofactor wq.cofactor
    hY wq.cofactor_pos hpBounds.1 hqBounds.1 hqBounds.2 hgap
  rcases hcof with hP | hQ
  · exact Or.inl (d474 wp hP)
  · exact Or.inr (d474 wq hQ)
end N5.N32
namespace N5.N32
open N5.N44
open Math.B699.N19 Math.B699.N39
open Math.B699.N65 Math.B699.N18
theorem d32
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375))
      (qCore 5 3 (1 / 4375)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375))
      (eCore 5 3 (1 / 4375)))
    {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 5) ^ 1000 * ((n + 1) / 2) ^ 354 ≤ n ^ 1000 ∨
      (d472 n 3) ^ 1000 * ((n + 1) / 2) ^ 228 ≤ n ^ 1000:= by
  have hn20:20 ≤ n:= d693 (k:= 15360) (by decide:5 ≤ 15360) hn
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hn20
  have hY:d294 ≤ ceilHalf n:= by
    change (2:ℕ) ^ 15359 ≤ ceilHalf n
    exact d97 (k:= 15359) hn
  obtain ⟨wp⟩:= d475 (p:= 5) hn11 (by decide:Nat.Prime 5)
  obtain ⟨wq⟩:= d475 (p:= 3) hn11 (by decide:Nat.Prime 3)
  exact d135 qt et hn20 hY wp wq
end N5.N32
namespace N5.N33
open N5.N44
open Math.B699.N19 Math.B699.N39
open Math.B699.N65 Math.B699.N18
theorem d572:Math.B699.N34.N80.qLam = qLambda:= rfl
theorem d236:Math.B699.N34.N80.eLam = eLambda:= rfl
theorem d646:rowDelta false = 1:= rfl
theorem d647:rowDelta true = 0:= rfl
theorem d47 (row:Bool):
    d1 qLambda (qWeight 5 3 (rowDelta row) (1 / 4375)) (qCore 5 3 (1 / 4375)):= by
  cases row with
  | false =>
    simpa only [d646,d572,
      Math.B699.N34.N80.d521,
      Math.B699.N34.N80.d519,
      Math.B699.N34.N80.qSeedC,
      Math.B699.N34.N80.qSeedD,
      Math.B699.N34.N80.qSeedZ] using
        Math.B699.N34.Tree.d582
  | true =>
    simpa only [d647,d572,
      Math.B699.N34.N80.d520,
      Math.B699.N34.N80.d519,
      Math.B699.N34.N80.qSeedC,
      Math.B699.N34.N80.qSeedD,
      Math.B699.N34.N80.qSeedZ] using
        Math.B699.N34.Tree.d581
theorem d29 (row:Bool):
    d1 eLambda (eWeight 5 3 (rowDelta row) (1 / 4375)) (eCore 5 3 (1 / 4375)):= by
  cases row with
  | false =>
    simpa only [d646,d236,
      Math.B699.N34.N80.d212,
      Math.B699.N34.N80.d210,
      Math.B699.N34.N80.eSeedC,
      Math.B699.N34.N80.eSeedD,
      Math.B699.N34.N80.eSeedZ] using
        Math.B699.N34.Tree.d238
  | true =>
    simpa only [d647,d236,
      Math.B699.N34.N80.d211,
      Math.B699.N34.N80.d210,
      Math.B699.N34.N80.eSeedC,
      Math.B699.N34.N80.eSeedD,
      Math.B699.N34.N80.eSeedZ] using
        Math.B699.N34.Tree.d237
theorem d32 {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 5) ^ 1000 * ((n + 1) / 2) ^ 354 ≤ n ^ 1000 ∨
      (d472 n 3) ^ 1000 * ((n + 1) / 2) ^ 228 ≤ n ^ 1000:= by
  exact N5.N32.d32
    d47 d29 hn
end N5.N33
namespace Math.B699.N49
def d584:ℕ:= 83682878107040006334695941930360399789273674382573568
def d583:ℕ:= 80167724078165772891757631585792600333690643310546875
def d585:ℚ:= (d584:ℚ) / (d583:ℚ)
theorem d594:0 < d583:= by decide
theorem d596:d583 ≤ d584:= by decide
theorem d597:
    2 * d583 ^ 32 ≤ d584 ^ 32:= by decide
theorem d593:(0:ℚ) < (d583:ℚ):= by
  exact_mod_cast d594
theorem d586:(1:ℚ) ≤ d585:= by
  unfold d585
  apply (le_div_iff₀ d593).mpr
  have h:(d583:ℚ) ≤ (d584:ℚ):= by
    exact_mod_cast d596
  simpa only [one_mul] using h
theorem d592:(2:ℚ) ≤ d585 ^ 32:= by
  unfold d585
  rw [div_pow]
  apply (le_div_iff₀ (pow_pos d593 32)).mpr
  exact_mod_cast d597
theorem d590:(48:ℚ) < d585 ^ 329:= by
  have h64:(64:ℚ) ≤ d585 ^ 192:= by
    calc
      (64:ℚ) = (2:ℚ) ^ 6:= by norm_num
      _ ≤ (d585 ^ 32) ^ 6:=
        pow_le_pow_left₀ (by norm_num:(0:ℚ) ≤ 2) d592 6
      _ = d585 ^ 192:= by rw [← pow_mul]
  exact lt_of_lt_of_le (by norm_num:(48:ℚ) < 64)
    (h64.trans (pow_le_pow_right₀ d586 (by decide:192 ≤ 329)))
end Math.B699.N49
namespace Math.B699.N51
def d99:ℕ:= 115572769905797
theorem d73:(2:ℕ) ^ 11959 ≤ d99 ^ 256:= by
  set_option exponentiation.threshold 11960 in
    decide
theorem d75:d99 ^ 256 ≤ (2:ℕ) ^ 11960:= by
  set_option exponentiation.threshold 11960 in
    decide
theorem d70:(5:ℕ) ^ 4096 ≤ (2:ℕ) ^ 9511:= by
  set_option exponentiation.threshold 9511 in
    decide
theorem d74:(2:ℕ) ^ 1 ≤ (2:ℕ) ^ 1:= by
  decide
end Math.B699.N51
namespace Math.B699.N51
open Math.B699.N6
private theorem d701 (k:ℕ):(2:ℕ) ^ (k + 2) = 4 * (2:ℕ) ^ k:= by
  calc
    (2:ℕ) ^ (k + 2) = (2:ℕ) ^ k * 2 ^ 2:= Nat.pow_add 2 k 2
    _ = (2:ℕ) ^ k * 4:= by rw [show (2:ℕ) ^ 2 = 4 by decide]
    _ = 4 * (2:ℕ) ^ k:= Nat.mul_comm _ _
theorem d468:d99 ^ (329 - 1) ≤ 4 * (2:ℕ) ^ 15359:= by
  have h:= d67 d99 1 1 328 15361 11960 256
    (by decide)
    (by
      set_option exponentiation.threshold 11960 in
        exact d75)
    (by decide)
  have h328:d99 ^ 328 ≤ (2:ℕ) ^ 15361:= by
    simpa only [Nat.pow_one] using h
  calc
    d99 ^ (329 - 1) = d99 ^ 328:= rfl
    _ ≤ (2:ℕ) ^ 15361:= h328
    _ = 4 * (2:ℕ) ^ 15359:= d701 15359
theorem d453:(2:ℕ) ^ 35000 ≤ d99 ^ 752 ∧
    ((2:ℕ) ^ 35000) ^ 329 ≤ ((2:ℕ) ^ 15359) ^ 752 ∧
    (4:ℕ) ^ 752 * (2 ^ 35000) ^ (329 + 1) ≤
      d99 ^ (752 * 329):= by
  exact d137 2 d99 35000 752 329 15359
    1 1 11959 256
    (by decide) (by decide)
    (by
      set_option exponentiation.threshold 1 in
        exact d74)
    (by
      set_option exponentiation.threshold 11960 in
        exact d73)
    (by decide) (by decide) (by decide)
theorem d567:(5:ℕ) ^ 15000 ≤ d99 ^ 748 ∧
    ((5:ℕ) ^ 15000) ^ 329 ≤ ((2:ℕ) ^ 15359) ^ 748 ∧
    (4:ℕ) ^ 748 * (5 ^ 15000) ^ (329 + 1) ≤
      d99 ^ (748 * 329):= by
  exact d137 5 d99 15000 748 329 15359
    9511 4096 11959 256
    (by decide) (by decide)
    (by
      set_option exponentiation.threshold 9511 in
        exact d70)
    (by
      set_option exponentiation.threshold 11960 in
        exact d73)
    (by decide) (by decide) (by decide)
theorem p_rate:(2:ℕ) ^ 35000 ≤ d99 ^ 752:= d453.1
theorem p_base:((2:ℕ) ^ 35000) ^ 329 ≤ ((2:ℕ) ^ 15359) ^ 752:=
  d453.2.1
theorem d457:(4:ℕ) ^ 752 * (2 ^ 35000) ^ (329 + 1) ≤
    d99 ^ (752 * 329):= d453.2.2
theorem q_rate:(5:ℕ) ^ 15000 ≤ d99 ^ 748:= d567.1
theorem q_base:((5:ℕ) ^ 15000) ^ 329 ≤ ((2:ℕ) ^ 15359) ^ 748:=
  d567.2.1
theorem d573:(4:ℕ) ^ 748 * (5 ^ 15000) ^ (329 + 1) ≤
    d99 ^ (748 * 329):= d567.2.2
end Math.B699.N51
namespace Math.B699.N53
open Math.B699.N6
def twoFiveZ:ℕ:= 115572769905797
def d696:ℕ:= 2 ^ 15359
def twoFiveM:ℕ:= 329
theorem d697:1 < twoFiveZ:= by decide
def d695 (Y:ℕ):ℕ:= d339 twoFiveZ Y d697
theorem d330 (Y:ℕ) (hY:d696 ≤ Y)
    (hprevious:twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696):
    twoFiveM ≤ d695 Y:= by
  exact d341 twoFiveZ d696 Y twoFiveM
    d697 hY (by decide) hprevious
theorem d331 (Y:ℕ) (hY:d696 ≤ Y)
    (hprevious:twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696):
    141 ≤ d695 Y:= by
  have h:= d330 Y hY hprevious
  dsimp only [twoFiveM] at h
  omega
theorem d246 (Y e f A C:ℕ)
    (hY:d696 ≤ Y)
    (hprevious:twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696)
    (hrateP:2 ^ 35000 ≤ twoFiveZ ^ 752)
    (hbaseP:(2 ^ 35000) ^ twoFiveM ≤ d696 ^ 752)
    (hlookP:4 ^ 752 * (2 ^ 35000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (752 * twoFiveM))
    (hrateQ:5 ^ 15000 ≤ twoFiveZ ^ 748)
    (hbaseQ:(5 ^ 15000) ^ twoFiveM ≤ d696 ^ 748)
    (hlookQ:4 ^ 748 * (5 ^ 15000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (748 * twoFiveM))
    (hwindowP:Y ≤ 2 ^ e * A) (hwindowQ:Y ≤ 5 ^ f * C)
    (hsmallP:A ^ 1000 < Y ^ 248) (hsmallQ:C ^ 1000 < Y ^ 252):
    35 * d695 Y < e ∧ 15 * d695 Y < f:= by
  have hY0:0 < d696:= Nat.pow_pos (by decide:0 < (2:ℕ))
  have hM:0 < twoFiveM:= by decide
  constructor
  · have hP:= Math.B699.N19.d346
      2 35 1000 248 twoFiveZ twoFiveM d696 Y e A
      (by decide) (by decide) d697 hY0 hY hM
    simp only [show 35 * 1000 = 35000 by decide,
      show 1000 - 248 = 752 by decide] at hP
    exact hP hprevious hrateP hbaseP hlookP hwindowP hsmallP
  · have hQ:= Math.B699.N19.d346
      5 15 1000 252 twoFiveZ twoFiveM d696 Y f C
      (by decide) (by decide) d697 hY0 hY hM
    simp only [show 15 * 1000 = 15000 by decide,
      show 1000 - 252 = 748 by decide] at hQ
    exact hQ hprevious hrateQ hbaseQ hlookQ hwindowQ hsmallQ
end Math.B699.N53
namespace Math.B699.N52
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N64
def rowDelta (row:Bool):ℕ:= if row then 0 else 1
theorem d644 (row:Bool):rowDelta row = 0 ∨ rowDelta row = 1:= by
  cases row <;> simp [rowDelta]
theorem d645 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (4 * m - rowDelta row) + (m + rowDelta row - 1) + 1 = 5 * m:= by
  rcases d644 row with h | h <;> rw [h] <;> omega
theorem d54 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    d15 (4 * m) (m - 1) 3 128 row =
      d439 (4 * m - rowDelta row) (m + rowDelta row - 1) 3 128 ∧
    d16 (4 * m) (m - 1) 3 128 row =
      d509 (4 * m - rowDelta row) (m + rowDelta row - 1)
        (4 * m - rowDelta row) 3 128:= by
  have hv:m - 1 + 1 = m:= by omega
  cases row <;> simp [rowDelta,d15,d16,hv]
theorem d43 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (4 * m - rowDelta row) (m + rowDelta row - 1)
        (4 * m - rowDelta row):ℚ) *
      (d16 (4 * m) (m - 1) 3 128 row:ℚ) =
    (128:ℚ) ^ (4 * m - rowDelta row) *
      actualQ 5 4 (rowDelta row) m (3 / 128):= by
  have hq:= (d54 m hm row).2
  rw [hq,d497]
  have h:= d569 (4 * m - rowDelta row)
    (m + rowDelta row - 1) (4 * m - rowDelta row) 3 128 (by decide)
  simpa only [actualQ,show (5:ℕ) - 4 = 1 by decide,one_mul,
    Int.cast_ofNat] using h
theorem d53 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (4 * m - rowDelta row) (m + rowDelta row - 1)
        (4 * m - rowDelta row):ℚ) *
      (((128:ℤ) ^ (5 * m) * d15 (4 * m) (m - 1) 3 128 row -
        (125:ℤ) ^ (5 * m) * d16 (4 * m) (m - 1) 3 128 row:ℤ):ℚ) =
    (128:ℚ) ^ (m + rowDelta row - 1) *
      (3:ℚ) ^ (2 * (4 * m - rowDelta row) + 1) *
      actualE 5 4 (rowDelta row) m (3 / 128):= by
  obtain ⟨hp,hq⟩:= d54 m hm row
  rw [hp,hq]
  have h:= d404 (4 * m - rowDelta row)
    (m + rowDelta row - 1) 3 128 (by decide)
  simpa only [d645 m hm row,show (128:ℤ) - 3 = 125 by decide,
    Int.cast_ofNat,actualE,show (5:ℕ) - 4 = 1 by decide,one_mul] using h
theorem d240 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (128:ℚ) ^ (m + rowDelta row - 1) *
      (3:ℚ) ^ (2 * (4 * m - rowDelta row) + 1) ≤
    ((128:ℚ) * 3 ^ 8) ^ m:= by
  have hbase:((128:ℚ) * 3 ^ 8) ^ m = (128:ℚ) ^ m * 3 ^ (8 * m):= by
    rw [mul_pow,← pow_mul]
  rw [hbase]
  rcases d644 row with h | h
  · rw [h]
    simp only [Nat.add_zero,Nat.sub_zero]
    have he:2 * (4 * m) + 1 = 8 * m + 1:= by omega
    rw [he,pow_succ]
    calc
      (128:ℚ) ^ (m - 1) * (3 ^ (8 * m) * 3) =
          ((128:ℚ) ^ (m - 1) * 3) * 3 ^ (8 * m):= by ring
      _ ≤ ((128:ℚ) ^ (m - 1) * 128) * 3 ^ (8 * m):=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left (by norm_num:(3:ℚ) ≤ 128)
            (pow_nonneg (by norm_num:(0:ℚ) ≤ 128) (m - 1)))
          (pow_nonneg (by norm_num:(0:ℚ) ≤ 3) (8 * m))
      _ = (128:ℚ) ^ m * 3 ^ (8 * m):= by
        rw [← pow_succ,Nat.sub_add_cancel hm]
  · rw [h]
    have hv:m + 1 - 1 = m:= by omega
    rw [hv]
    exact mul_le_mul_of_nonneg_left
      (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 3)
        (by omega:2 * (4 * m - 1) + 1 ≤ 8 * m))
      (pow_nonneg (by norm_num:(0:ℚ) ≤ 128) m)
end Math.B699.N52
namespace Math.B699.N25
open Math.B699.N79 Math.B699.N16
inductive Track
  | evenZero | evenOne | oddZero | oddOne
  deriving DecidableEq,Repr
def rho:Track → ℕ
  | .evenZero => 0
  | .evenOne => 0
  | .oddZero => 1
  | .oddOne => 1
def delta:Track → ℕ
  | .evenZero => 0
  | .evenOne => 1
  | .oddZero => 0
  | .oddOne => 1
def kMin:Track → ℕ
  | .evenZero => 1
  | .evenOne => 1
  | .oddZero => 0
  | .oddOne => 0
def cutoff:Track → ℕ
  | .evenZero => 16
  | .evenOne => 1
  | .oddZero => 0
  | .oddOne => 15
def loss:Track → ℕ
  | .evenZero => 9
  | .evenOne => 1
  | .oddZero => 2
  | .oddOne => 10
def d333:Track → ℚ
  | .evenZero => 1
  | .evenOne => 4
  | .oddZero => 1
  | .oddOne => 1
def divisor:Track → ℕ → ℚ
  | .evenZero,k => d618 (8 * k) (2 * k - 1)
  | .evenOne,k => d618 (8 * k - 1) (2 * k)
  | .oddZero,k => d618 (8 * k + 4) (2 * k)
  | .oddOne,k => d618 (8 * k + 3) (2 * k + 1)
def d420:Track → ℚ → ℚ
  | .evenZero,x => (9 * x) * (9 * x + 1) * (9 * x + 2) * (9 * x + 3) * (9 * x + 4) * (9 * x + 5) * (9 * x + 6) * (9 * x + 7) * (9 * x + 8) * (x)
  | .evenOne,x => (9 * x) * (9 * x + 1) * (9 * x + 2) * (9 * x + 3) * (9 * x + 4) * (9 * x + 5) * (9 * x + 6) * (9 * x + 7) * (9 * x + 8) * (x + 1)
  | .oddZero,x => (9 * x + 5) * (9 * x + 6) * (9 * x + 7) * (9 * x + 8) * (9 * x + 9) * (9 * x + 10) * (9 * x + 11) * (9 * x + 12) * (9 * x + 13) * (x + 1)
  | .oddOne,x => (9 * x + 4) * (9 * x + 5) * (9 * x + 6) * (9 * x + 7) * (9 * x + 8) * (9 * x + 9) * (9 * x + 10) * (9 * x + 11) * (9 * x + 12) * (x + 1)
def d153:Track → ℚ → ℚ
  | .evenZero,x => (8 * x + 1) * (8 * x + 2) * (8 * x + 3) * (8 * x + 4) * (8 * x + 5) * (8 * x + 6) * (8 * x + 7) * (8 * x + 8) * (2 * x) * (2 * x + 1)
  | .evenOne,x => (8 * x) * (8 * x + 1) * (8 * x + 2) * (8 * x + 3) * (8 * x + 4) * (8 * x + 5) * (8 * x + 6) * (8 * x + 7) * (2 * x + 1) * (2 * x + 2)
  | .oddZero,x => (8 * x + 5) * (8 * x + 6) * (8 * x + 7) * (8 * x + 8) * (8 * x + 9) * (8 * x + 10) * (8 * x + 11) * (8 * x + 12) * (2 * x + 1) * (2 * x + 2)
  | .oddOne,x => (8 * x + 4) * (8 * x + 5) * (8 * x + 6) * (8 * x + 7) * (8 * x + 8) * (8 * x + 9) * (8 * x + 10) * (8 * x + 11) * (2 * x + 2) * (2 * x + 3)
def ratio (t:Track) (x:ℚ):ℚ:= d420 t x / d153 t x
def d675:ℚ:= 602791 / 500000
def d364:ℚ:= 1235039 / 1000000
def d676:ℚ:= d675 ^ 8
def d365:ℚ:= d364 ^ 8
def d332:ℚ:= 387420489 / 67108864
def d92:ℚ:= d365 / d676
theorem d677:0 < d675:= by norm_num [d675]
theorem d679:0 < d676:= by norm_num [d676,d675]
theorem d678:d676 ≤ d332:= by
  norm_num [d676,d675,d332]
theorem d94:1 ≤ d92:= by
  norm_num [d92,d365,d676,d364,d675]
theorem d93:(2:ℚ) ≤ 1 + 5 * (d92 - 1):= by
  norm_num [d92,d365,d676,d364,d675]
theorem d152 (t:Track):kMin t ≤ cutoff t:= by cases t <;> decide
theorem d191 (t:Track) (k:ℕ):0 < divisor t k:= by
  cases t <;> exact d624 _ _
theorem d159 (t:Track) (x:ℚ) (hx:(kMin t:ℚ) ≤ x):
    0 < d153 t x:= by
  cases t <;> simp only [kMin,Nat.cast_zero,Nat.cast_one] at hx
  · have hpos:0 < x:= by linarith
    unfold d153
    positivity
  · have hpos:0 < x:= by linarith
    unfold d153
    positivity
  · unfold d153
    positivity
  · unfold d153
    positivity
theorem d170 (t:Track) (k:ℕ):
    divisor t k = d618 (4 * (2 * k + rho t) - delta t)
      (2 * k + rho t + delta t - 1):= by
  cases t <;> dsimp only [divisor,rho,delta] <;> congr 1 <;> omega
theorem d173 (k:ℕ) (hk:1 ≤ k):
    divisor .evenZero k =
      (((9 * k - 1).factorial:ℕ):ℚ) * (((k - 1).factorial:ℕ):ℚ) /
        ((((8 * k).factorial:ℕ):ℚ) * (((2 * k - 1).factorial:ℕ):ℚ)):= by
  have hf:(2 * k - 1) / 2 = k - 1:= by omega
  have hn:(8 * k) + (k - 1) = 9 * k - 1:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d171 (k:ℕ) (hk:1 ≤ k):
    divisor .evenOne k =
      (((9 * k - 1).factorial:ℕ):ℚ) * (((k).factorial:ℕ):ℚ) /
        ((((8 * k - 1).factorial:ℕ):ℚ) * (((2 * k).factorial:ℕ):ℚ)):= by
  have hf:(2 * k) / 2 = k:= by omega
  have hn:(8 * k - 1) + (k) = 9 * k - 1:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d182 (k:ℕ) (hk:0 ≤ k):
    divisor .oddZero k =
      (((9 * k + 4).factorial:ℕ):ℚ) * (((k).factorial:ℕ):ℚ) /
        ((((8 * k + 4).factorial:ℕ):ℚ) * (((2 * k).factorial:ℕ):ℚ)):= by
  have hf:(2 * k) / 2 = k:= by omega
  have hn:(8 * k + 4) + (k) = 9 * k + 4:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d180 (k:ℕ) (hk:0 ≤ k):
    divisor .oddOne k =
      (((9 * k + 3).factorial:ℕ):ℚ) * (((k).factorial:ℕ):ℚ) /
        ((((8 * k + 3).factorial:ℕ):ℚ) * (((2 * k + 1).factorial:ℕ):ℚ)):= by
  have hf:(2 * k + 1) / 2 = k:= by omega
  have hn:(8 * k + 3) + (k) = 9 * k + 3:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d176 (t:Track):divisor t (kMin t) = d333 t:= by
  cases t <;> norm_num [divisor,kMin,d333,d618,
    d249,d247,Nat.factorial]
theorem d174 (k:ℕ):
    divisor .evenZero (k + 2) = divisor .evenZero (k + 1) * ratio .evenZero ((k:ℚ) + 1):= by
  rw [d173 (k + 2) (by omega),d173 (k + 1) (by omega)]
  have hn:9 * (k + 2) - 1 = (9 * (k + 1) - 1) + 9:= by omega
  have hf:(k + 2) - 1 = ((k + 1) - 1) + 1:= by omega
  have hu:8 * (k + 2) = (8 * (k + 1)) + 8:= by omega
  have hv:2 * (k + 2) - 1 = (2 * (k + 1) - 1) + 2:= by omega
  have hn1:(9 * (k + 1) - 1) + 1 = 9 * (k + 1):= by omega
  have hf1:((k + 1) - 1) + 1 = (k + 1):= by omega
  have hv1:(2 * (k + 1) - 1) + 1 = 2 * (k + 1):= by omega
  rw [hn,
    hf,
    hu,
    hv,
    d256 (9 * (k + 1) - 1) 9,
    d256 ((k + 1) - 1) 1,
    d256 (8 * (k + 1)) 8,
    d256 (2 * (k + 1) - 1) 2,
    hn1,
    hf1,
    hv1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d172 (k:ℕ):
    divisor .evenOne (k + 2) = divisor .evenOne (k + 1) * ratio .evenOne ((k:ℚ) + 1):= by
  rw [d171 (k + 2) (by omega),d171 (k + 1) (by omega)]
  have hn:9 * (k + 2) - 1 = (9 * (k + 1) - 1) + 9:= by omega
  have hf:(k + 2) = ((k + 1)) + 1:= by omega
  have hu:8 * (k + 2) - 1 = (8 * (k + 1) - 1) + 8:= by omega
  have hv:2 * (k + 2) = (2 * (k + 1)) + 2:= by omega
  have hn1:(9 * (k + 1) - 1) + 1 = 9 * (k + 1):= by omega
  have hu1:(8 * (k + 1) - 1) + 1 = 8 * (k + 1):= by omega
  rw [hn,
    hf,
    hu,
    hv,
    d256 (9 * (k + 1) - 1) 9,
    d256 ((k + 1)) 1,
    d256 (8 * (k + 1) - 1) 8,
    d256 (2 * (k + 1)) 2,
    hn1,
    hu1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d183 (k:ℕ):
    divisor .oddZero (k + 1) = divisor .oddZero k * ratio .oddZero (k:ℚ):= by
  rw [d182 (k + 1) (by omega),d182 k (by omega)]
  have hn:9 * (k + 1) + 4 = (9 * k + 4) + 9:= by omega
  have hf:(k + 1) = (k) + 1:= by omega
  have hu:8 * (k + 1) + 4 = (8 * k + 4) + 8:= by omega
  have hv:2 * (k + 1) = (2 * k) + 2:= by omega
  rw [hn,
    hf,
    hu,
    hv,
    d256 (9 * k + 4) 9,
    d256 (k) 1,
    d256 (8 * k + 4) 8,
    d256 (2 * k) 2]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d181 (k:ℕ):
    divisor .oddOne (k + 1) = divisor .oddOne k * ratio .oddOne (k:ℚ):= by
  rw [d180 (k + 1) (by omega),d180 k (by omega)]
  have hn:9 * (k + 1) + 3 = (9 * k + 3) + 9:= by omega
  have hf:(k + 1) = (k) + 1:= by omega
  have hu:8 * (k + 1) + 3 = (8 * k + 3) + 8:= by omega
  have hv:2 * (k + 1) + 1 = (2 * k + 1) + 2:= by omega
  rw [hn,
    hf,
    hu,
    hv,
    d256 (9 * k + 3) 9,
    d256 (k) 1,
    d256 (8 * k + 3) 8,
    d256 (2 * k + 1) 2]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d193 (t:Track) (k:ℕ) (hk:kMin t ≤ k):
    divisor t (k + 1) = divisor t k * ratio t (k:ℚ):= by
  cases t
  · obtain ⟨j,rfl⟩:∃ j,k = j + 1:= Nat.exists_eq_add_of_le' hk
    simpa only [Nat.cast_add,Nat.cast_one] using d174 j
  · obtain ⟨j,rfl⟩:∃ j,k = j + 1:= Nat.exists_eq_add_of_le' hk
    simpa only [Nat.cast_add,Nat.cast_one] using d172 j
  · exact d183 k
  · exact d181 k
end Math.B699.N25
namespace Math.B699.N25
theorem d642 (t:Track) (x:ℚ) (hx:0 ≤ x):
    387420489 * d153 t (x + (kMin t:ℚ)) * (x + (kMin t:ℚ) + 1) ^ 2 ≤
      67108864 * d420 t (x + (kMin t:ℚ)) * (x + (kMin t:ℚ) + 2) ^ 2:= by
  cases t <;> simp only [kMin,Nat.cast_zero,Nat.cast_one]
  · apply sub_nonneg.mp
    calc
      0 ≤ 20736 * (24263350511400 + x * (242777113253700 + x * (1033716033970858 + x * (2524411128531755 + x * (3973462600211233 + x * (4261694937172776 + x * (3192124902952356 + x * (1674717415752384 + x * (604329429638592 + x * (143052330369024 + x * (20010434420736 + x * (1253826625536)))))))))))):= by positivity
      _ = 67108864 * d420 .evenZero (x + 1) * (x + 1 + 2) ^ 2 -
          387420489 * d153 .evenZero (x + 1) * (x + 1 + 1) ^ 2:= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 20736 * (281211446716200 + x * (2083020128933700 + x * (6966620453921450 + x * (13886565142317867 + x * (18330264815295265 + x * (16824035069070120 + x * (10955864659676580 + x * (5061831722156736 + x * (1626012377357760 + x * (345847177543680 + x * (43833140305920 + x * (2507653251072)))))))))))):= by positivity
      _ = 67108864 * d420 .evenOne (x + 1) * (x + 1 + 2) ^ 2 -
          387420489 * d153 .evenOne (x + 1) * (x + 1 + 1) ^ 2:= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 20736 * (2613014201875 + x * (30059191750260 + x * (155530009153318 + x * (477933347740812 + x * (969447703495915 + x * (1363309493026680 + x * (1356630018031764 + x * (955489636118016 + x * (466881158208960 + x * (150763944591360 + x * (28961363386368 + x * (2507653251072)))))))))))):= by positivity
      _ = 67108864 * d420 .oddZero (x + 0) * (x + 0 + 2) ^ 2 -
          387420489 * d153 .oddZero (x + 0) * (x + 0 + 1) ^ 2:= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 20736 * (287692064275 + x * (4064657165940 + x * (25292075863846 + x * (91894917569676 + x * (217310178493675 + x * (352020572471160 + x * (399314332221588 + x * (317635104665088 + x * (173822833483200 + x * (62376907161600 + x * (13218873532416 + x * (1253826625536)))))))))))):= by positivity
      _ = 67108864 * d420 .oddOne (x + 0) * (x + 0 + 2) ^ 2 -
          387420489 * d153 .oddOne (x + 0) * (x + 0 + 1) ^ 2:= by
        unfold d420 d153
        ring
theorem d366 (t:Track) (x:ℚ) (hx:0 ≤ x):
    5413091590980161748469798877616017917092297780481 * d153 t (x + (cutoff t:ℚ)) ≤
      1000000000000000000000000000000000000000000000000 * d420 t (x + (cutoff t:ℚ)):= by
  cases t <;> simp only [cutoff,Nat.cast_zero,Nat.cast_one,Nat.cast_ofNat]
  · apply sub_nonneg.mp
    calc
      0 ≤ 256 * (7642594268262588524703707747581488570059128670741711743572133200 + x * (12489408185551690524412584511824350903355160039547169816312344805 + x * (5563670642460919695073211199964689529881137503187585696424789321 + x * (1250179026357213779777890221231468289356325001998481197644405960 + x * (170065066762123898263031146509787890596985340701215754040332100 + x * (15110951798131466346778068630269129287427354166517443203791680 + x * (902565301599461670575068275737284931713355423895170085624768 + x * (36114701181445680057032272401465331629537756674256222781440 + x * (931844525345161625835793162261140079017098957676019507200 + x * (14054686231350918970506952099327388858389853954542141440 + x * (94351803130346478609133043026226599141756690633588736))))))))))):= by positivity
      _ = 1000000000000000000000000000000000000000000000000 * d420 .evenZero (x + 16) -
          5413091590980161748469798877616017917092297780481 * d153 .evenZero (x + 16):= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 256 * (3084018106760625790848035580602347689635910549123005850 + x * (23259991115004030757515010554804208042889777491859138175 + x * (77541535920391966898001943202483394381340735868437856121 + x * (150711327626051822855414990492022151742924371235027919960 + x * (189370046181709120734965322564371696228180575650825948100 + x * (160896032394758065502000959996550749429502210661496666560 + x * (93691178295542426801339341864399191891627642832740293568 + x * (36946089639342281144522509058599248032239078321789501440 + x * (9447587514576910734826689492486899444755166477916364800 + x * (1415277046955197179136995645393398987126350359503831040 + x * (94351803130346478609133043026226599141756690633588736))))))))))):= by positivity
      _ = 1000000000000000000000000000000000000000000000000 * d420 .evenOne (x + 1) -
          5413091590980161748469798877616017917092297780481 * d153 .evenOne (x + 1):= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 256 * (169476193676418279369846610007722406277383468578500075 + x * (1599483961942247962515004046914457304796914630896474430 + x * (6714697330938548038973886038903339135922785386037122671 + x * (16559249571812852078755917204233182907359019947207641040 + x * (26667828660881992745150541406443564694410479903510538100 + x * (29447775347799147729596198507232412365966953149609272960 + x * (22712653764091388840103803519798654640985911841667218368 + x * (12159468495738715638311716251798842150229215286154690560 + x * (4350487655877733813062955822261653243031352629776998400 + x * (943518031303464786091330430262265991417566906335887360 + x * (94351803130346478609133043026226599141756690633588736))))))))))):= by positivity
      _ = 1000000000000000000000000000000000000000000000000 * d420 .oddZero (x + 0) -
          5413091590980161748469798877616017917092297780481 * d153 .oddZero (x + 0):= by
        unfold d420 d153
        ring
  · apply sub_nonneg.mp
    calc
      0 ≤ 256 * (3149544096945003945981416195545085436934436472615834260435040000 + x * (8038471699138458207788044990800398681115162979954625757459406560 + x * (3981814064310372988300491815509012642164853553029659445142004471 + x * (952754056206966669233543174650378769999551091313440792679927040 + x * (136078189955992102589929120436552273862520908770858190594402100 + x * (12614670987127929507073556376354207874442033003433999259822080 + x * (783429772950280897123397296342131033204193610329047315807168 + x * (32528411715166642877244525325669324414207743178783520194560 + x * (869786008529728575852864624548211878394689377650207744000 + x * (13582927215699186577461286884196255862681070501374197760 + x * (94351803130346478609133043026226599141756690633588736))))))))))):= by positivity
      _ = 1000000000000000000000000000000000000000000000000 * d420 .oddOne (x + 15) -
          5413091590980161748469798877616017917092297780481 * d153 .oddOne (x + 15):= by
        unfold d420 d153
        ring
end Math.B699.N25
namespace Math.B699.N25
theorem d613 (t:Track) (x:ℚ) (hx:(kMin t:ℚ) ≤ x):
    d332 * ((x + 1) / (x + 2)) ^ 2 ≤ ratio t x:= by
  have hden:0 < d153 t x:= d159 t x hx
  have hx0:0 ≤ x:= le_trans (Nat.cast_nonneg _) hx
  have hmp:x + 2 ≠ 0:= ne_of_gt (by linarith:0 < x + 2)
  have hcert:= d642 t (x - (kMin t:ℚ)) (sub_nonneg.mpr hx)
  have hs:x - (kMin t:ℚ) + (kMin t:ℚ) = x:= by ring
  simp only [hs] at hcert
  apply sub_nonneg.mp
  have hid:ratio t x - d332 * ((x + 1) / (x + 2)) ^ 2 =
      (67108864 * d420 t x * (x + 2) ^ 2 -
        387420489 * d153 t x * (x + 1) ^ 2) /
      (67108864 * d153 t x * (x + 2) ^ 2):= by
    unfold ratio d332
    field_simp [ne_of_gt hden,hmp]
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d192 (t:Track) (k:ℕ) (hk:kMin t ≤ k):
    divisor t k * (d332 * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2) ≤
      divisor t (k + 1):= by
  rw [d193 t k hk]
  exact mul_le_mul_of_nonneg_left
    (d613 t (k:ℚ) (by exact_mod_cast hk)) (d191 t k).le
theorem d610 (t:Track) (x:ℚ) (hx:(cutoff t:ℚ) ≤ x):
    d365 ≤ ratio t x:= by
  have hstart:(kMin t:ℚ) ≤ (cutoff t:ℚ):= by
    exact_mod_cast d152 t
  have hden:0 < d153 t x:= d159 t x (hstart.trans hx)
  have hcert:= d366 t (x - (cutoff t:ℚ)) (sub_nonneg.mpr hx)
  have hs:x - (cutoff t:ℚ) + (cutoff t:ℚ) = x:= by ring
  simp only [hs] at hcert
  have hmid:d365 = (5413091590980161748469798877616017917092297780481:ℚ) / 1000000000000000000000000000000000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,ratio]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  simpa only [mul_comm (d420 t x) (1000000000000000000000000000000000000000000000000:ℚ)] using hcert
theorem d179 (t:Track) (k:ℕ) (hk:cutoff t ≤ k):
    divisor t k * d365 ≤ divisor t (k + 1):= by
  rw [d193 t k ((d152 t).trans hk)]
  exact mul_le_mul_of_nonneg_left
    (d610 t (k:ℚ) (by exact_mod_cast hk)) (d191 t k).le
end Math.B699.N25
namespace Math.B699.N25
open Math.B699.N17 Math.B699.N79
open Math.B699.N62
def d397 (t:Track) (k:ℕ):ℚ:=
  divisor t k / (d675 ^ (4 * rho t) * d676 ^ k)
theorem d411 (t:Track) (k:ℕ):0 < d397 t k:=
  div_pos (d191 t k)
    (mul_pos (pow_pos d677 _) (pow_pos d679 _))
theorem d413 (t:Track) (k:ℕ) (hk:kMin t ≤ k):
    d397 t k * (1 * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2) ≤
      d397 t (k + 1):= by
  have hcoef:= mul_le_mul_of_nonneg_right d678
    (sq_nonneg ((((k:ℚ) + 1) / ((k:ℚ) + 2))))
  have hstep:divisor t k *
      (d676 * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2) ≤ divisor t (k + 1):=
    (mul_le_mul_of_nonneg_left hcoef (d191 t k).le).trans
      (d192 t k hk)
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ k ≠ 0:= pow_ne_zero _ ht
  have hs:d675 ^ (4 * rho t) ≠ 0:=
    pow_ne_zero _ (ne_of_gt d677)
  have hd:(k:ℚ) + 2 ≠ 0:= by positivity
  calc
    _ = (divisor t k * (d676 * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2)) /
        (d675 ^ (4 * rho t) * d676 ^ (k + 1)):= by
      unfold d397
      rw [pow_succ d676 k]
      field_simp [ht,hp,hs,hd]
      <;> ring
    _ ≤ divisor t (k + 1) / (d675 ^ (4 * rho t) * d676 ^ (k + 1)):=
      div_le_div_of_nonneg_right hstep
        (mul_pos (pow_pos d677 _) (pow_pos d679 _)).le
    _ = d397 t (k + 1):= rfl
theorem d405 (t:Track) (k:ℕ) (hk:cutoff t ≤ k):
    d397 t k * d92 ≤ d397 t (k + 1):= by
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ k ≠ 0:= pow_ne_zero _ ht
  have hs:d675 ^ (4 * rho t) ≠ 0:=
    pow_ne_zero _ (ne_of_gt d677)
  calc
    _ = (divisor t k * d365) /
        (d675 ^ (4 * rho t) * d676 ^ (k + 1)):= by
      unfold d397 d92
      rw [pow_succ d676 k]
      field_simp [ht,hp,hs]
      <;> ring
    _ ≤ divisor t (k + 1) / (d675 ^ (4 * rho t) * d676 ^ (k + 1)):=
      div_le_div_of_nonneg_right (d179 t k hk)
        (mul_pos (pow_pos d677 _) (pow_pos d679 _)).le
    _ = d397 t (k + 1):= rfl
theorem d286 (t:Track):
    1 ≤ (d397 t (kMin t) * ((kMin t:ℚ) + 1) ^ 2 /
      ((cutoff t:ℚ) + 1) ^ 2) * (2:ℚ) ^ loss t:= by
  rw [d397,d176]
  cases t <;> norm_num [d333,kMin,cutoff,loss,rho,d676,d675]
theorem d402 (t:Track):
    1 ≤ d397 t (cutoff t) * (2:ℚ) ^ loss t:= by
  have hstart:= d152 t
  have hindex:kMin t + (cutoff t - kMin t) = cutoff t:= by omega
  have h:= d361 (F:= d397 t) (R:= 1) (k0:= kMin t)
    (by norm_num) (fun k hk => d413 t k hk) (cutoff t - kMin t)
  have htel:d397 t (kMin t) * ((kMin t:ℚ) + 1) ^ 2 /
      ((cutoff t:ℚ) + 1) ^ 2 ≤ d397 t (cutoff t):= by
    simpa only [one_pow,mul_one,hindex] using h
  exact (d286 t).trans
    (mul_le_mul_of_nonneg_right htel (by positivity))
theorem d403 (t:Track) (k:ℕ)
    (hk:cutoff t + 5 * (loss t + 1) ≤ k):1 < d397 t k:= by
  have hn:5 * (loss t + 1) ≤ k - cutoff t:= by omega
  have h:= d673 (F:= d397 t) (R:= d92)
    (K:= cutoff t) (T:= loss t) (B:= 5) (n:= k - cutoff t)
    d94 (d411 t (cutoff t)).le
    (fun j hj => d405 t j hj)
    (d402 t) d93 hn
  have hindex:cutoff t + (k - cutoff t) = k:= by omega
  simpa only [hindex] using h
theorem d178 (t:Track) (k:ℕ)
    (hk:cutoff t + 5 * (loss t + 1) ≤ k):
    d675 ^ (4 * (2 * k + rho t)) < divisor t k:= by
  have h:= d403 t k hk
  change 1 < divisor t k / (d675 ^ (4 * rho t) * d676 ^ k) at h
  have hmul:= (lt_div_iff₀
    (mul_pos (pow_pos d677 _) (pow_pos d679 _))).mp h
  have hden:d675 ^ (4 * rho t) * d676 ^ k =
      d675 ^ (4 * (2 * k + rho t)):= by
    rw [d676,← pow_mul,← pow_add]
    congr 1
    ring
  simpa only [one_mul,hden] using hmul
theorem d691 (t:Track) (k:ℕ) (hm:141 ≤ 2 * k + rho t):
    cutoff t + 5 * (loss t + 1) ≤ k:= by
  cases t <;> simp only [rho,cutoff,loss] at * <;> omega
theorem d669 (d m:ℕ) (hd:d = 0 ∨ d = 1) (hm:1 ≤ m):
    ∃ t:Track,∃ k:ℕ,kMin t ≤ k ∧ d = delta t ∧ m = 2 * k + rho t:= by
  have hmod:m % 2 = 0 ∨ m % 2 = 1:= by omega
  have hdiv:= Nat.mod_add_div m 2
  rcases hd with rfl | rfl
  · rcases hmod with hz | ho
    · refine ⟨.evenZero,m / 2,?_,rfl,?_⟩ <;> simp only [kMin,rho] <;> omega
    · refine ⟨.oddZero,m / 2,?_,rfl,?_⟩ <;> simp only [kMin,rho] <;> omega
  · rcases hmod with hz | ho
    · refine ⟨.evenOne,m / 2,?_,rfl,?_⟩ <;> simp only [kMin,rho] <;> omega
    · refine ⟨.oddOne,m / 2,?_,rfl,?_⟩ <;> simp only [kMin,rho] <;> omega
theorem d626 (d m:ℕ)
    (hd:d = 0 ∨ d = 1) (hm:141 ≤ m):
    (602791 / 500000:ℚ) ^ (4 * m) <
      d618 (4 * m - d) (m + d - 1):= by
  obtain ⟨t,k,_hk,hdrep,hmrep⟩:= d669 d m hd (by omega)
  have hlarge:141 ≤ 2 * k + rho t:= by omega
  have h:= d178 t k (d691 t k hlarge)
  rw [d170] at h
  change d675 ^ (4 * m) < d618 (4 * m - d) (m + d - 1)
  rw [hdrep,hmrep]
  exact h
theorem d500 (d m:ℕ)
    (hd:d = 0 ∨ d = 1) (hm:141 ≤ m):
    (602791 / 500000:ℚ) ^ (4 * m) <
      (qContent (4 * m - d) (m + d - 1) (4 * m - d):ℚ):= by
  exact (d626 d m hd hm).trans_le
    (d622 (4 * m - d) (m + d - 1))
end Math.B699.N25
namespace Math.B699.N53
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N52 Math.B699.N64
def d147:ℚ:= (602791 / 500000:ℚ) ^ 4
noncomputable def qEval (m:ℕ) (row:Bool):ℚ:=
  actualQ 5 4 (rowDelta row) m (3 / 128)
noncomputable def eEval (m:ℕ) (row:Bool):ℚ:=
  actualE 5 4 (rowDelta row) m (3 / 128)
noncomputable def content (m:ℕ) (row:Bool):ℚ:=
  (qContent (4 * m - rowDelta row) (m + rowDelta row - 1)
    (4 * m - rowDelta row):ℚ)
def qRow (m:ℕ) (row:Bool):ℤ:= d16 (4 * m) (m - 1) 3 128 row
def rowError (m:ℕ) (row:Bool):ℤ:=
  (128:ℤ) ^ (5 * m) * d15 (4 * m) (m - 1) 3 128 row -
    (125:ℤ) ^ (5 * m) * qRow m row
theorem d148:0 < d147:= by norm_num [d147]
theorem d149 (m:ℕ) (hm:141 ≤ m) (row:Bool):
    d147 ^ m ≤ content m row:= by
  have h:= Math.B699.N25.d500
    (rowDelta row) m (d644 row) hm
  simpa only [d147,content,← pow_mul] using le_of_lt h
theorem d568 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (qRow m row:ℚ) =
      (128:ℚ) ^ (4 * m - rowDelta row) * qEval m row:= by
  simpa only [content,qRow,qEval] using
    Math.B699.N52.d43 m hm row
theorem d234 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (rowError m row:ℚ) =
      (128:ℚ) ^ (m + rowDelta row - 1) *
        (3:ℚ) ^ (2 * (4 * m - rowDelta row) + 1) * eEval m row:= by
  simpa only [content,rowError,qRow,eEval] using
    Math.B699.N52.d53 m hm row
theorem d42 (m:ℕ) (hm:141 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 ≤ BQ) (hQ:|qEval m row| ≤ BQ ^ m):
    d147 ^ m * |(qRow m row:ℚ)| ≤ ((128:ℚ) ^ 4 * BQ) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((128:ℚ) ^ (4 * m - rowDelta row))
    (qRow m row) (qEval m row) (BQ ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d568 m (by omega) row) hQ
  calc
    _ ≤ (128:ℚ) ^ (4 * m - rowDelta row) * BQ ^ m:= h
    _ ≤ (128:ℚ) ^ (4 * m) * BQ ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 128) (Nat.sub_le _ _))
        (pow_nonneg hBQ m)
    _ = ((128:ℚ) ^ 4 * BQ) ^ m:= by rw [mul_pow,← pow_mul]
theorem d23 (m:ℕ) (hm:141 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 ≤ BE) (hE:|eEval m row| ≤ BE ^ m):
    d147 ^ m * |(rowError m row:ℚ)| ≤ ((128:ℚ) * 3 ^ 8 * BE) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m)
    ((128:ℚ) ^ (m + rowDelta row - 1) *
      (3:ℚ) ^ (2 * (4 * m - rowDelta row) + 1))
    (rowError m row) (eEval m row) (BE ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (by positivity) (d234 m (by omega) row) hE
  calc
    _ ≤ ((128:ℚ) ^ (m + rowDelta row - 1) *
          (3:ℚ) ^ (2 * (4 * m - rowDelta row) + 1)) * BE ^ m:= h
    _ ≤ ((128:ℚ) * 3 ^ 8) ^ m * BE ^ m:=
      mul_le_mul_of_nonneg_right
        (Math.B699.N52.d240 m (by omega) row) (pow_nonneg hBE m)
    _ = ((128:ℚ) * 3 ^ 8 * BE) ^ m:= by rw [← mul_pow]
theorem d35 (m e f A C:ℕ)
    (hm:1 ≤ m) (he:35 * m ≤ e) (hf:15 * m ≤ f) (hC:1 ≤ C)
    (hgap:|(2:ℤ) ^ e * (A:ℤ) - (5:ℤ) ^ f * (C:ℤ)| ≤ 24):
    ∃ row:Bool,(128:ℤ) ^ (5 * m) ≤
      24 * |qRow m row| +
        |rowError m row| * |(5:ℤ) ^ (f - 15 * m) * (C:ℤ)|:= by
  have hp:(128:ℕ) ^ (5 * m) = (2:ℕ) ^ (35 * m):= by
    calc
      _ = ((2:ℕ) ^ 7) ^ (5 * m):= by norm_num
      _ = (2:ℕ) ^ (35 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hq:(125:ℕ) ^ (5 * m) = (5:ℕ) ^ (15 * m):= by
    calc
      _ = ((5:ℕ) ^ 3) ^ (5 * m):= by norm_num
      _ = (5:ℕ) ^ (15 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hPnat:(128:ℕ) ^ (5 * m) * (2 ^ (e - 35 * m) * A) = 2 ^ e * A:= by
    rw [hp]
    exact Math.B699.N19.d244 2 e (35 * m) A he
  have hQnat:(125:ℕ) ^ (5 * m) * (5 ^ (f - 15 * m) * C) = 5 ^ f * C:= by
    rw [hq]
    exact Math.B699.N19.d244 5 f (15 * m) C hf
  have hPint:(128:ℤ) ^ (5 * m) * ((2:ℤ) ^ (e - 35 * m) * (A:ℤ)) =
      (2:ℤ) ^ e * (A:ℤ):= by exact_mod_cast hPnat
  have hQint:(125:ℤ) ^ (5 * m) * ((5:ℤ) ^ (f - 15 * m) * (C:ℤ)) =
      (5:ℤ) ^ f * (C:ℤ):= by exact_mod_cast hQnat
  have hgap':|(128:ℤ) ^ (5 * m) * ((2:ℤ) ^ (e - 35 * m) * (A:ℤ)) -
      (125:ℤ) ^ (5 * m) * ((5:ℤ) ^ (f - 15 * m) * (C:ℤ))| ≤ 24:= by
    rw [hPint,hQint]
    exact hgap
  have hV:(5:ℤ) ^ (f - 15 * m) * (C:ℤ) ≠ 0:= by
    apply mul_ne_zero (pow_ne_zero _ (by decide:(5:ℤ) ≠ 0))
    exact_mod_cast (by omega:C ≠ 0)
  obtain ⟨row,_hne,hlower⟩:= d21
    (4 * m) (m - 1) (by omega) 3 128
    (r:= (128:ℤ) ^ (5 * m)) (s:= (125:ℤ) ^ (5 * m))
    (a:= 1) (b:= 1)
    (U:= (2:ℤ) ^ (e - 35 * m) * (A:ℤ))
    (V:= (5:ℤ) ^ (f - 15 * m) * (C:ℤ)) (D:= 24)
    (by decide) (by decide) (pow_nonneg (by decide) _)
    (by decide) (by decide) hV hgap'
  exact ⟨row,by simpa only [qRow,rowError,one_mul,mul_one] using hlower⟩
end Math.B699.N53
namespace Math.B699.N53
def d510:ℚ:= (128:ℚ) ^ 5 * d147
def d501 (BQ:ℚ):ℚ:= (128:ℚ) ^ 4 * BQ
def qRate (BQ:ℚ):ℚ:= d510 / d501 BQ
def d704:ℚ:= ((128:ℚ) * 125) ^ 5 * d147
def d703 (BE:ℚ):ℚ:= (128:ℚ) * 3 ^ 8 * BE
def wRate (BE:ℚ):ℚ:= d704 / d703 BE
theorem d45 (m:ℕ) (hm:141 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 < BQ) (hQ:|qEval m row| ≤ BQ ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m):
    2 * (24 * |(qRow m row:ℚ)|) < (128:ℚ) ^ (5 * m):= by
  have hden:0 < d501 BQ:= by unfold d501; positivity
  have hnum:(48:ℚ) * d501 BQ ^ m < d510 ^ m:= by
    calc
      _ < qRate BQ ^ m * d501 BQ ^ m:=
        mul_lt_mul_of_pos_right hA (pow_pos hden m)
      _ = d510 ^ m:=
        Math.B699.N39.d612 d510 (d501 BQ)
          (ne_of_gt hden) m
  have hsmall:(48:ℚ) * ((128:ℚ) ^ 4 * BQ) ^ m <
      (128:ℚ) ^ (5 * m) * d147 ^ m:= by
    calc
      _ < d510 ^ m:= hnum
      _ = (128:ℚ) ^ (5 * m) * d147 ^ m:= by
        simp only [d510,mul_pow,← pow_mul]
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((128:ℚ) ^ (5 * m)) 48 |(qRow m row:ℚ)|
    (((128:ℚ) ^ 4 * BQ) ^ m) (pow_pos d148 m) (by norm_num)
    (d42 m hm row BQ hBQ.le hQ) hsmall
  nlinarith only [h]
theorem d27 (m:ℕ) (hm:141 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 < BE) (hE:|eEval m row| ≤ BE ^ m)
    (V Nq:ℕ) (hNV:(125:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    2 * (|(rowError m row:ℚ)| * (V:ℚ)) < (128:ℚ) ^ (5 * m):= by
  have hden:0 < d703 BE:= by unfold d703; positivity
  have hsmall:(2 * (V:ℚ)) * d703 BE ^ m <
      (128:ℚ) ^ (5 * m) * d147 ^ m:= by
    apply (Rat.mul_lt_mul_right
      (pow_pos (by norm_num:(0:ℚ) < 125) (5 * m))).mp
    calc
      (2 * (V:ℚ)) * d703 BE ^ m * (125:ℚ) ^ (5 * m) =
          (2 * (Nq:ℚ)) * d703 BE ^ m:= by rw [← hNV]; ring
      _ < wRate BE ^ m * d703 BE ^ m:=
        mul_lt_mul_of_pos_right hNsmall (pow_pos hden m)
      _ = d704 ^ m:=
        Math.B699.N39.d612 d704 (d703 BE)
          (ne_of_gt hden) m
      _ = ((128:ℚ) ^ (5 * m) * d147 ^ m) * (125:ℚ) ^ (5 * m):= by
        simp only [d704,mul_pow,← pow_mul]
        ring
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((128:ℚ) ^ (5 * m)) (2 * (V:ℚ))
    |(rowError m row:ℚ)| (d703 BE ^ m)
    (pow_pos d148 m) (by positivity)
    (d23 m hm row BE hBE.le hE) hsmall
  nlinarith only [h]
theorem d36 (m:ℕ) (hm:141 ≤ m) (row:Bool)
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:|qEval m row| ≤ BQ ^ m) (hE:|eEval m row| ≤ BE ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m)
    (V Nq:ℕ) (hNV:(125:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    24 * |qRow m row| + |rowError m row| * (V:ℤ) < (128:ℤ) ^ (5 * m):= by
  have h:= Math.B699.N39.d674
    (24 * |(qRow m row:ℚ)|) (|(rowError m row:ℚ)| * (V:ℚ))
    ((128:ℚ) ^ (5 * m))
    (d45 m hm row BQ hBQ hQ hA)
    (d27 m hm row BE hBE hE V Nq hNV hNsmall)
  exact_mod_cast h
end Math.B699.N53
namespace Math.B699.N53
open Math.B699.N6
theorem d239
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:∀ m:ℕ,141 ≤ m → ∀ row:Bool,|qEval m row| ≤ BQ ^ m)
    (hE:∀ m:ℕ,141 ≤ m → ∀ row:Bool,|eEval m row| ≤ BE ^ m)
    (hAone:1 ≤ qRate BQ) (hAbase:(48:ℚ) < qRate BQ ^ 329)
    (hW:(twoFiveZ:ℚ) ≤ wRate BE)
    (hprevious:twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696)
    (hrateP:2 ^ 35000 ≤ twoFiveZ ^ 752)
    (hbaseP:(2 ^ 35000) ^ twoFiveM ≤ d696 ^ 752)
    (hlookP:4 ^ 752 * (2 ^ 35000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (752 * twoFiveM))
    (hrateQ:5 ^ 15000 ≤ twoFiveZ ^ 748)
    (hbaseQ:(5 ^ 15000) ^ twoFiveM ≤ d696 ^ 748)
    (hlookQ:4 ^ 748 * (5 ^ 15000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (748 * twoFiveM))
    (Y e f A C:ℕ) (hY:d696 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 2 ^ e * A) (hwindowQ:Y ≤ 5 ^ f * C)
    (hupperQ:5 ^ f * C ≤ 2 * Y)
    (hgap:|(2:ℤ) ^ e * (A:ℤ) - (5:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 248 ≤ A ^ 1000 ∨ Y ^ 252 ≤ C ^ 1000:= by
  by_cases hP:Y ^ 248 ≤ A ^ 1000
  · exact Or.inl hP
  by_cases hQcofactor:Y ^ 252 ≤ C ^ 1000
  · exact Or.inr hQcofactor
  exfalso
  have hsmallP:A ^ 1000 < Y ^ 248:= Nat.lt_of_not_ge hP
  have hsmallQ:C ^ 1000 < Y ^ 252:= Nat.lt_of_not_ge hQcofactor
  let m:= d695 Y
  obtain ⟨he,hf⟩:= d246 Y e f A C hY hprevious
    hrateP hbaseP hlookP hrateQ hbaseQ hlookQ hwindowP hwindowQ hsmallP hsmallQ
  change 35 * m < e at he
  change 15 * m < f at hf
  have hm:141 ≤ m:= d331 Y hY hprevious
  have hmM:329 ≤ m:= d330 Y hY hprevious
  have hAm:(48:ℚ) < qRate BQ ^ m:=
    lt_of_lt_of_le hAbase (pow_le_pow_right₀ hAone hmM)
  have hthreshold:(4:ℚ) * (Y:ℚ) < (twoFiveZ:ℚ) ^ m:= by
    have h:= d345 twoFiveZ Y d697
    change 4 * Y < twoFiveZ ^ m at h
    exact_mod_cast h
  have hWm:(4:ℚ) * (Y:ℚ) < wRate BE ^ m:=
    lt_of_lt_of_le hthreshold (pow_le_pow_left₀ (Nat.cast_nonneg twoFiveZ) hW m)
  let V:ℕ:= 5 ^ (f - 15 * m) * C
  let Nq:ℕ:= 5 ^ f * C
  have hNVnat:(125:ℕ) ^ (5 * m) * V = Nq:= by
    have hpow:(125:ℕ) ^ (5 * m) = (5:ℕ) ^ (15 * m):= by
      calc
        _ = ((5:ℕ) ^ 3) ^ (5 * m):= by norm_num
        _ = (5:ℕ) ^ (15 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
    dsimp only [V,Nq]
    rw [hpow]
    exact Math.B699.N19.d244 5 f (15 * m) C (Nat.le_of_lt hf)
  have hNV:(125:ℚ) ^ (5 * m) * (V:ℚ) = (Nq:ℚ):= by exact_mod_cast hNVnat
  have hNsmall:2 * (Nq:ℚ) < wRate BE ^ m:= by
    have hN:(Nq:ℚ) ≤ 2 * (Y:ℚ):= by exact_mod_cast hupperQ
    linarith
  obtain ⟨row,hlower⟩:= d35 m e f A C
    (by omega) (Nat.le_of_lt he) (Nat.le_of_lt hf) hC hgap
  have hVcast:(5:ℤ) ^ (f - 15 * m) * (C:ℤ) = (V:ℤ):= by
    dsimp only [V]
    simp only [Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have hVabs:|(5:ℤ) ^ (f - 15 * m) * (C:ℤ)| = (V:ℤ):= by
    rw [hVcast,abs_of_nonneg (Int.natCast_nonneg V)]
  have hlow:(128:ℤ) ^ (5 * m) ≤
      24 * |qRow m row| + |rowError m row| * (V:ℤ):= by
    simpa only [hVabs] using hlower
  have hstrict:= d36 m hm row BQ BE hBQ hBE
    (hQ m hm row) (hE m hm row) hAm V Nq hNV hNsmall
  exact (not_lt_of_ge hlow) hstrict
end Math.B699.N53
namespace Math.B699.N16
def d426 (m:ℚ):ℚ:=
  (9 * m + 1) * (9 * m + 2) * (9 * m + 3) * (9 * m + 4) * (9 * m + 5) * (9 * m + 6) * (9 * m + 7) * (9 * m + 8)
def d157 (m:ℚ):ℚ:=
  (4 * m + 1) * (4 * m + 2) * (4 * m + 3) * (4 * m + 1) * (4 * m + 2) * (4 * m + 3)
def d602 (m:ℚ):ℚ:=
  9 * d426 m /
    (1 * 4 ^ 2 * m * (m + 1) * d157 m)
theorem d103 (x:ℚ) (hx:0 ≤ x):
    9 * 65536 * (x + 3) * d426 (x + 1) ≤
      387420489 * 1 * 4 ^ 2 * (x + 2) ^ 3 * d157 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 5184 * (87290032200 + x * (402300498380 + x * (791641303398 + x * (862210695105 + x * (561361285764 + x * (218489584356 + x * (47072918016 + x * 4330889856))))))):= by positivity
    _ = 387420489 * 1 * 4 ^ 2 * (x + 2) ^ 3 * d157 (x + 1) -
        9 * 65536 * (x + 3) * d426 (x + 1):= by
      unfold d426 d157
      ring
theorem d607 (m:ℚ) (hm:1 ≤ m):
    d602 m ≤ beta 5 4 * (m + 1) ^ 2 / (m * (m + 2)):= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hcert:= d103 (m - 1) (sub_nonneg.mpr hm)
  have hs₁:m - 1 + 1 = m:= by ring
  have hs₂:m - 1 + 2 = m + 1:= by ring
  have hs₃:m - 1 + 3 = m + 2:= by ring
  simp only [hs₁,hs₂,hs₃] at hcert
  have hW:0 < d157 m:= by
    unfold d157
    positivity
  have hbeta:beta 5 4 = (387420489:ℚ) / 65536:= by norm_num [beta]
  rw [hbeta]
  exact d609 (by norm_num) (by norm_num) (by norm_num)
    hmpos hW hcert
theorem d278 (k:ℕ):
    d254 5 4 0 (k + 2) =
      d254 5 4 0 (k + 1) * d602 ((k:ℚ) + 1):= by
  change (((9 * (k + 2)).factorial:ℕ):ℚ) /
      (((((4 * (k + 2)).factorial:ℕ):ℚ) ^ 2) *
        (((1 * (k + 2) - 1).factorial:ℕ):ℚ)) =
    (((9 * (k + 1)).factorial:ℕ):ℚ) /
      (((((4 * (k + 1)).factorial:ℕ):ℚ) ^ 2) *
        (((1 * (k + 1) - 1).factorial:ℕ):ℚ)) * d602 ((k:ℚ) + 1)
  have ha:9 * (k + 2) = 9 * (k + 1) + 9:= by omega
  have hd:4 * (k + 2) = 4 * (k + 1) + 4:= by omega
  have hb:1 * (k + 2) - 1 = (1 * (k + 1) - 1) + 1:= by omega
  have hp:(1 * (k + 1) - 1) + 1 = 1 * (k + 1):= by omega
  rw [ha,hd,hb,d256 (9 * (k + 1)) 9,
    d256 (4 * (k + 1)) 4,
    d256 (1 * (k + 1) - 1) 1,hp]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d602 d426 d157
  field_simp
  <;> ring
theorem d273 (m:ℕ) (hm:1 ≤ m):
    d254 5 4 0 (m + 1) ≤ d254 5 4 0 m *
      (beta 5 4 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  rw [d278]
  have hk:0 ≤ (k:ℚ):= Nat.cast_nonneg k
  have hratio:= d607 ((k:ℚ) + 1) (by linarith)
  have hmul:= mul_le_mul_of_nonneg_left hratio (d255 5 4 0 (k + 1)).le
  simpa only [Nat.cast_add,Nat.cast_one] using hmul
theorem d268 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 5 4 delta (m + 1) ≤ d254 5 4 delta m *
      (beta 5 4 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  rcases hdelta with rfl | rfl
  · exact d273 m hm
  · rw [d259 5 4 (m + 1) (by norm_num) (by norm_num) (by omega),
      d259 5 4 m (by norm_num) (by norm_num) (by omega)]
    have hmul:= mul_le_mul_of_nonneg_left (d273 m hm)
      (show (0:ℚ) ≤ (4:ℚ) ^ 2 / ((9:ℚ) * (1:ℚ)) by norm_num)
    convert hmul using 1 <;> norm_num [mul_assoc] <;> rfl
theorem d283 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 5 4 delta m <
      (2 * d254 5 4 delta 1 / beta 5 4) * beta 5 4 ^ m:= by
  exact d672 (by norm_num [beta]) (d255 5 4 delta 1)
    (fun n hn => d268 delta n hdelta hn) hm
end Math.B699.N16
namespace Math.B699.N53
open Math.B699.N64 Math.B699.N58
open Math.B699.N65 Math.B699.N18 Math.B699.N66
open Math.B699.N16 Math.B699.N52
def qLambda:ℚ:= 3471657440109699659204039683 / 79228162514264337593543950336
def eLambda:ℚ:= 305863978762465520211566521 / 79228162514264337593543950336
def qBase:ℚ:= beta 5 4 * qLambda
def eBase:ℚ:= beta 5 4 * eLambda
theorem d309:0 < qLambda ∧ 0 < eLambda ∧ 0 < qBase ∧ 0 < eBase:= by
  norm_num [qLambda,eLambda,qBase,eBase,beta]
theorem d319 (F K beta lam weight:ℚ) (m:ℕ)
    (hm:1 ≤ m) (hbeta:0 ≤ beta) (hlam:0 ≤ lam) (hweight:0 ≤ weight)
    (hF:F ≤ K * beta ^ m) (hcap:K * weight ≤ lam):
    F * (lam ^ (m - 1) * weight) ≤ (beta * lam) ^ m:= by
  calc
    _ ≤ (K * beta ^ m) * (lam ^ (m - 1) * weight):=
      mul_le_mul_of_nonneg_right hF (mul_nonneg (pow_nonneg hlam _) hweight)
    _ = (beta ^ m * lam ^ (m - 1)) * (K * weight):= by ring
    _ ≤ (beta ^ m * lam ^ (m - 1)) * lam:=
      mul_le_mul_of_nonneg_left hcap (mul_nonneg (pow_nonneg hbeta _) (pow_nonneg hlam _))
    _ = (beta * lam) ^ m:= by
      simp only [mul_pow]
      rw [mul_assoc,← pow_succ,Nat.sub_add_cancel hm]
theorem d46 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (qWeight 5 4 delta (3 / 128)) (qCore 5 4 (3 / 128)))
    (hcap:2 * |actualQ 5 4 delta 1 (3 / 128)| ≤ beta 5 4 * lam):
    |actualQ 5 4 delta m (3 / 128)| ≤ (beta 5 4 * lam) ^ m:= by
  have hd:delta ≤ 4:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 5 4:= by norm_num [beta]
  have hw:0 ≤ moment (qWeight 5 4 delta (3 / 128)):=
    d77 (d146 5 4 delta (3 / 128) (by norm_num))
  have heq:(2 * d254 5 4 delta 1 / beta 5 4) *
      moment (qWeight 5 4 delta (3 / 128)) =
      2 * |actualQ 5 4 delta 1 (3 / 128)| / beta 5 4:= by
    rw [d17 5 4 delta (3 / 128) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 5 4 delta 1 / beta 5 4) *
      moment (qWeight 5 4 delta (3 / 128)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 5 4)] using hcap)
  have hsource:= d44 5 4 delta m (3 / 128) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 5 4 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d283 delta m hdelta hm)) hcap')
theorem d28 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (eWeight 5 4 delta (3 / 128)) (eCore 5 4 (3 / 128)))
    (hcap:2 * |actualE 5 4 delta 1 (3 / 128)| ≤ beta 5 4 * lam):
    |actualE 5 4 delta m (3 / 128)| ≤ (beta 5 4 * lam) ^ m:= by
  have hd:delta ≤ 4:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 5 4:= by norm_num [beta]
  have hw:0 ≤ moment (eWeight 5 4 delta (3 / 128)):=
    d77 (d142 5 4 delta (3 / 128) (by norm_num))
  have heq:(2 * d254 5 4 delta 1 / beta 5 4) *
      moment (eWeight 5 4 delta (3 / 128)) =
      2 * |actualE 5 4 delta 1 (3 / 128)| / beta 5 4:= by
    rw [d14 5 4 delta (3 / 128) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 5 4 delta 1 / beta 5 4) *
      moment (eWeight 5 4 delta (3 / 128)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 5 4)] using hcap)
  have hsource:= d26 5 4 delta m (3 / 128) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 5 4 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d283 delta m hdelta hm)) hcap')
theorem d671
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 4 (rowDelta row) (3 / 128))
      (qCore 5 4 (3 / 128)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 4 (rowDelta row) (3 / 128))
      (eCore 5 4 (3 / 128)))
    (qc:∀ row:Bool,2 * |actualQ 5 4 (rowDelta row) 1 (3 / 128)| ≤ qBase)
    (ec:∀ row:Bool,2 * |actualE 5 4 (rowDelta row) 1 (3 / 128)| ≤ eBase):
    (∀ m:ℕ,141 ≤ m → ∀ row:Bool,|qEval m row| ≤ qBase ^ m) ∧
      (∀ m:ℕ,141 ≤ m → ∀ row:Bool,|eEval m row| ≤ eBase ^ m):= by
  constructor
  · intro m hm row
    exact d46 (rowDelta row) m (d644 row) (by omega)
      qLambda d309.1 (qt row) (qc row)
  · intro m hm row
    exact d28 (rowDelta row) m (d644 row) (by omega)
      eLambda d309.2.1 (et row) (ec row)
end Math.B699.N53
namespace Math.B699.N53
open Math.B699.N64 Math.B699.N62
open Math.B699.N16 Math.B699.N52
theorem d311 (row:Bool):
    2 * |actualQ 5 4 (rowDelta row) 1 (3 / 128)| ≤ qBase:= by
  cases row <;>
    norm_num [actualQ,rowDelta,qBase,beta,qLambda,d511,
      d118,d485,d505,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d310 (row:Bool):
    2 * |actualE 5 4 (rowDelta row) 1 (3 / 128)| ≤ eBase:= by
  cases row <;>
    norm_num [actualE,rowDelta,eBase,beta,eLambda,d209,
      d118,d204,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d312:1 ≤ qRate qBase:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda]
theorem d313:(twoFiveZ:ℚ) ≤ wRate eBase:= by
  norm_num [twoFiveZ,wRate,d704,d703,d147,eBase,beta,eLambda]
end Math.B699.N53
namespace Math.B699.N53
open Math.B699.N52 Math.B699.N65 Math.B699.N18
theorem d698
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 4 (rowDelta row) (3 / 128))
      (qCore 5 4 (3 / 128)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 4 (rowDelta row) (3 / 128))
      (eCore 5 4 (3 / 128)))
    (hAbase:(48:ℚ) < qRate qBase ^ 329)
    (hprevious:twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696)
    (hrateP:2 ^ 35000 ≤ twoFiveZ ^ 752)
    (hbaseP:(2 ^ 35000) ^ twoFiveM ≤ d696 ^ 752)
    (hlookP:4 ^ 752 * (2 ^ 35000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (752 * twoFiveM))
    (hrateQ:5 ^ 15000 ≤ twoFiveZ ^ 748)
    (hbaseQ:(5 ^ 15000) ^ twoFiveM ≤ d696 ^ 748)
    (hlookQ:4 ^ 748 * (5 ^ 15000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (748 * twoFiveM))
    (Y e f A C:ℕ) (hY:d696 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 2 ^ e * A) (hwindowQ:Y ≤ 5 ^ f * C)
    (hupperQ:5 ^ f * C ≤ 2 * Y)
    (hgap:|(2:ℤ) ^ e * (A:ℤ) - (5:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 248 ≤ A ^ 1000 ∨ Y ^ 252 ≤ C ^ 1000:= by
  obtain ⟨hQ,hE⟩:= d671 qt et
    d311 d310
  exact d239 qBase eBase
    d309.2.2.1 d309.2.2.2 hQ hE
    d312 hAbase d313
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N53
namespace Math.B699.N49
open Math.B699.N53 Math.B699.N52
open Math.B699.N65 Math.B699.N18
open Math.B699.N16
theorem d48:qRate qBase = d585:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda,
    d585,d584,d583]
theorem d52:(48:ℚ) < qRate qBase ^ 329:= by
  rw [d48]
  exact d590
theorem d39:
    (48:ℚ) < qRate qBase ^ 329 ∧
    twoFiveZ ^ (twoFiveM - 1) ≤ 4 * d696 ∧
    (2:ℕ) ^ 35000 ≤ twoFiveZ ^ 752 ∧
    ((2:ℕ) ^ 35000) ^ twoFiveM ≤ d696 ^ 752 ∧
    (4:ℕ) ^ 752 * (2 ^ 35000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (752 * twoFiveM) ∧
    (5:ℕ) ^ 15000 ≤ twoFiveZ ^ 748 ∧
    ((5:ℕ) ^ 15000) ^ twoFiveM ≤ d696 ^ 748 ∧
    (4:ℕ) ^ 748 * (5 ^ 15000) ^ (twoFiveM + 1) ≤ twoFiveZ ^ (748 * twoFiveM):= by
  have h:= And.intro d52
    (And.intro Math.B699.N51.d468
      (And.intro Math.B699.N51.p_rate
        (And.intro Math.B699.N51.p_base
          (And.intro Math.B699.N51.d457
            (And.intro Math.B699.N51.q_rate
              (And.intro Math.B699.N51.q_base
                Math.B699.N51.d573))))))
  simpa only [twoFiveZ,Math.B699.N51.d99,
    twoFiveM,d696] using h
theorem d699
    (qt:∀ row:Bool,d1 qLambda (qWeight 5 4 (rowDelta row) (3 / 128))
      (qCore 5 4 (3 / 128)))
    (et:∀ row:Bool,d1 eLambda (eWeight 5 4 (rowDelta row) (3 / 128))
      (eCore 5 4 (3 / 128)))
    (Y e f A C:ℕ) (hY:d696 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 2 ^ e * A) (hwindowQ:Y ≤ 5 ^ f * C)
    (hupperQ:5 ^ f * C ≤ 2 * Y)
    (hgap:|(2:ℤ) ^ e * (A:ℤ) - (5:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 248 ≤ A ^ 1000 ∨ Y ^ 252 ≤ C ^ 1000:= by
  obtain ⟨hA,hprevious,hrateP,hbaseP,hlookP,hrateQ,hbaseQ,hlookQ⟩:=
    d39
  exact d698 qt et hA
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N49
namespace Math.B699.N50.N80
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
def qSeedC:ℕ:= 5
def qSeedD:ℕ:= 4
def qSeedZ:ℚ:= (3:ℚ) / 128
def qLam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def d519:ℚ[X]:= Math.B699.N18.qCore qSeedC qSeedD qSeedZ
noncomputable def d520:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 0 qSeedZ
noncomputable def d521:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 1 qSeedZ
def eSeedC:ℕ:= 5
def eSeedD:ℕ:= 4
def eSeedZ:ℚ:= (3:ℚ) / 128
def eLam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def d210:ℚ[X]:= Math.B699.N18.eCore eSeedC eSeedD eSeedZ
noncomputable def d211:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 0 eSeedZ
noncomputable def d212:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 1 eSeedZ
end Math.B699.N50.N80
namespace Math.B699.N50.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N69
namespace Math.B699.N50.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(3471657440109699659204039683:ℚ)/gapDen),
  (1,8,(26293156803845775833239860251:ℚ)/gapDen),
  (2,7,(87812452445717028384178753644:ℚ)/gapDen),
  (3,6,(169569032783523327727530184956:ℚ)/gapDen),
  (4,5,(208405982520537271110555457914:ℚ)/gapDen),
  (5,4,(168833072792296894463676832122:ℚ)/gapDen),
  (6,3,(90015091346454684239248527612:ℚ)/gapDen),
  (7,2,(30403941736921434228733562988:ℚ)/gapDen),
  (8,1,(5892355187708056186663941147:ℚ)/gapDen),
  (9,0,(498334822890731326670279683:ℚ)/gapDen)
]
end Math.B699.N50.N69
namespace Math.B699.N50.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N70
namespace Math.B699.N50.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(498334822890731326670279683:ℚ)/gapDen),
  (1,8,(3781342515170844816716805147:ℚ)/gapDen),
  (2,7,(12611974962131258897492398188:ℚ)/gapDen),
  (3,6,(24227194517830490551629680892:ℚ)/gapDen),
  (4,5,(29479410965155413321802635642:ℚ)/gapDen),
  (5,4,(23504356623344446915791870330:ℚ)/gapDen),
  (6,3,(12243142361502000894618145020:ℚ)/gapDen),
  (7,2,(4003416580632775266772242540:ℚ)/gapDen),
  (8,1,(742846832268291980877575195:ℚ)/gapDen),
  (9,0,(59399706967090870550434819:ℚ)/gapDen)
]
end Math.B699.N50.N70
namespace Math.B699.N50.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N71
namespace Math.B699.N50.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(59399706967090870550434819:ℚ)/gapDen),
  (1,8,(430472627921580761992082459:ℚ)/gapDen),
  (2,7,(1355149415882802446012829804:ℚ)/gapDen),
  (3,6,(2418717437692349366854521084:ℚ)/gapDen),
  (4,5,(2676407923273431623966447994:ℚ)/gapDen),
  (5,4,(1882783663668329364961155450:ℚ)/gapDen),
  (6,3,(828066441400975383768109308:ℚ)/gapDen),
  (7,2,(214108611716368045586829420:ℚ)/gapDen),
  (8,1,(28555313181133195901776923:ℚ)/gapDen),
  (9,0,(1496459706801980805010435:ℚ)/gapDen)
]
end Math.B699.N50.N71
namespace Math.B699.N50.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 649037107316853453566312041152512
end Math.B699.N50.N72
namespace Math.B699.N50.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(12258997918121826754645483520:ℚ)/gapDen),
  (1,8,(94881713223503103287365951488:ℚ)/gapDen),
  (2,7,(322790728666797307912872886272:ℚ)/gapDen),
  (3,6,(632552518522339516137457287168:ℚ)/gapDen),
  (4,5,(785452256456556836922790920192:ℚ)/gapDen),
  (5,4,(639562819119856208449401544704:ℚ)/gapDen),
  (6,3,(340723694417948947003623696384:ℚ)/gapDen),
  (7,2,(114270212062226145356149092096:ℚ)/gapDen),
  (8,1,(21862070058630426715783577224:ℚ)/gapDen),
  (9,0,(1820484590130372079098547511:ℚ)/gapDen)
]
end Math.B699.N50.N72
namespace Math.B699.N50.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 649037107316853453566312041152512
end Math.B699.N50.N73
namespace Math.B699.N50.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(1820484590130372079098547511:ℚ)/gapDen),
  (1,8,(10906652563716270707990277974:ℚ)/gapDen),
  (2,7,(26626872102912897293802698096:ℚ)/gapDen),
  (3,6,(33873072454219332968926871264:ℚ)/gapDen),
  (4,5,(25465846767863997114070109984:ℚ)/gapDen),
  (5,4,(17089048827971428323285604160:ℚ)/gapDen),
  (6,3,(17070491114098660144512899840:ℚ)/gapDen),
  (7,2,(14555048861624642981451630080:ℚ)/gapDen),
  (8,1,(6644775057001567847889923840:ℚ)/gapDen),
  (9,0,(1204646924475819497475655168:ℚ)/gapDen)
]
end Math.B699.N50.N73
namespace Math.B699.N50.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 1267650600228229401496703205376
end Math.B699.N50.N74
namespace Math.B699.N50.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(2352826024366834956007139:ℚ)/gapDen),
  (1,8,(37570150091492169406372738:ℚ)/gapDen),
  (2,7,(253079289532400063299223536:ℚ)/gapDen),
  (3,6,(916470256730564754343941472:ℚ)/gapDen),
  (4,5,(1991636209048903331167092544:ℚ)/gapDen),
  (5,4,(2735447857537020278104306528:ℚ)/gapDen),
  (6,3,(2403350359869083961625933504:ℚ)/gapDen),
  (7,2,(1314074788411170050187716800:ℚ)/gapDen),
  (8,1,(408361162287877037974695088:ℚ)/gapDen),
  (9,0,(55216793992383976736473648:ℚ)/gapDen)
]
end Math.B699.N50.N74
namespace Math.B699.N50.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N75
namespace Math.B699.N50.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(3451049624523998546029603:ℚ)/gapDen),
  (1,8,(42133194576163330995962395:ℚ)/gapDen),
  (2,7,(221575288584936927536435308:ℚ)/gapDen),
  (3,6,(660821395576402788864790780:ℚ)/gapDen),
  (4,5,(1236481166626218478401280378:ℚ)/gapDen),
  (5,4,(1510728548076191274097236346:ℚ)/gapDen),
  (6,3,(1208966065517240900007792892:ℚ)/gapDen),
  (7,2,(612607039341921944898162796:ℚ)/gapDen),
  (8,1,(178731704658249836955120667:ℚ)/gapDen),
  (9,0,(22915097440490794778006531:ℚ)/gapDen)
]
end Math.B699.N50.N75
namespace Math.B699.N50.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N76
namespace Math.B699.N50.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(22915097440490794778006531:ℚ)/gapDen),
  (1,8,(646302633863094209753068571:ℚ)/gapDen),
  (2,7,(6315886506046601549967052908:ℚ)/gapDen),
  (3,6,(26661969551795591217400025340:ℚ)/gapDen),
  (4,5,(61089346061790075214171527546:ℚ)/gapDen),
  (5,4,(84134804573804827854675695994:ℚ)/gapDen),
  (6,3,(72107184896878154575463878908:ℚ)/gapDen),
  (7,2,(37838004543365295999474782316:ℚ)/gapDen),
  (8,1,(11171769284969757016056345627:ℚ)/gapDen),
  (9,0,(1426020007425357869133239299:ℚ)/gapDen)
]
end Math.B699.N50.N76
namespace Math.B699.N50.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N77
namespace Math.B699.N50.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(1426020007425357869133239299:ℚ)/gapDen),
  (1,8,(16159001630545148434484769819:ℚ)/gapDen),
  (2,7,(77137574900728796826364072044:ℚ)/gapDen),
  (3,6,(205176559683613738453959217404:ℚ)/gapDen),
  (4,5,(338783560849243958230399113594:ℚ)/gapDen),
  (5,4,(363408404820850889824927537530:ℚ)/gapDen),
  (6,3,(254996832077617459698350985468:ℚ)/gapDen),
  (7,2,(113436229648576701821535178860:ℚ)/gapDen),
  (8,1,(29138372620574590784617788443:ℚ)/gapDen),
  (9,0,(3301889794096740873958495235:ℚ)/gapDen)
]
end Math.B699.N50.N77
namespace Math.B699.N50.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N78
namespace Math.B699.N50.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(3301889794096740873958495235:ℚ)/gapDen),
  (1,8,(30874279199462822027643794459:ℚ)/gapDen),
  (2,7,(124915326094070492787039326316:ℚ)/gapDen),
  (3,6,(291614886101317822112648958204:ℚ)/gapDen),
  (4,5,(437428706214461444653104028026:ℚ)/gapDen),
  (5,4,(437428835959635887089235319162:ℚ)/gapDen),
  (6,3,(291619224969214771373139333372:ℚ)/gapDen),
  (7,2,(124979667843949187731345428588:ℚ)/gapDen),
  (8,1,(31244916960987296932836357147:ℚ)/gapDen),
  (9,0,(3471657440109699659204039683:ℚ)/gapDen)
]
end Math.B699.N50.N78
namespace Math.B699.N50.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N7
namespace Math.B699.N50.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(305863978762465520211566521:ℚ)/gapDen),
  (1,8,(2752775808862189681904098689:ℚ)/gapDen),
  (2,7,(11011103235448758727616394756:ℚ)/gapDen),
  (3,6,(25692574216047103697771587764:ℚ)/gapDen),
  (4,5,(38229376314249310477932600590:ℚ)/gapDen),
  (5,4,(37302734673514697215520316686:ℚ)/gapDen),
  (6,3,(23725047444624294715937286324:ℚ)/gapDen),
  (7,2,(9450455560189998377394140676:ℚ)/gapDen),
  (8,1,(2135656956880784445378305409:ℚ)/gapDen),
  (9,0,(208514754901349218953830329:ℚ)/gapDen)
]
end Math.B699.N50.N7
namespace Math.B699.N50.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N8
namespace Math.B699.N50.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(208514754901349218953830329:ℚ)/gapDen),
  (1,8,(1747120712727822233187556737:ℚ)/gapDen),
  (2,7,(6438367295772079657338959364:ℚ)/gapDen),
  (3,6,(13682553787708502445161736372:ℚ)/gapDen),
  (4,5,(18461015704100695805433519374:ℚ)/gapDen),
  (5,4,(16382517599975075261693336846:ℚ)/gapDen),
  (6,3,(9551433343878287809600579764:ℚ)/gapDen),
  (7,2,(3523984867671710191593354756:ℚ)/gapDen),
  (8,1,(745741230604975294908898689:ℚ)/gapDen),
  (9,0,(68895375009335709881966521:ℚ)/gapDen)
]
end Math.B699.N50.N8
namespace Math.B699.N50.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N9
namespace Math.B699.N50.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(68895375009335709881966521:ℚ)/gapDen),
  (1,8,(557216947323544435952098689:ℚ)/gapDen),
  (2,7,(1987074209044268278884234756:ℚ)/gapDen),
  (3,6,(4097521160743405238639683764:ℚ)/gapDen),
  (4,5,(5379707129417295628320152846:ℚ)/gapDen),
  (5,4,(4658898791479798528506371342:ℚ)/gapDen),
  (6,3,(2658290023288400305109625012:ℚ)/gapDen),
  (7,2,(962448857877484369497191940:ℚ)/gapDen),
  (8,1,(200371850660411323065998721:ℚ)/gapDen),
  (9,0,(18252830022500270430855097:ℚ)/gapDen)
]
end Math.B699.N50.N9
namespace Math.B699.N50.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N10
namespace Math.B699.N50.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(18252830022500270430855097:ℚ)/gapDen),
  (1,8,(146227279973547989283544449:ℚ)/gapDen),
  (2,7,(516860342329425058877568516:ℚ)/gapDen),
  (3,6,(1057106014593216422359886004:ℚ)/gapDen),
  (4,5,(1377416095139311150813715726:ℚ)/gapDen),
  (5,4,(1184548396170295267250969870:ℚ)/gapDen),
  (6,3,(671530965918734747678828724:ℚ)/gapDen),
  (7,2,(241678484790857418837489156:ℚ)/gapDen),
  (8,1,(50033641577177364826594689:ℚ)/gapDen),
  (9,0,(4533699459284271453806521:ℚ)/gapDen)
]
end Math.B699.N50.N10
namespace Math.B699.N50.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N11
namespace Math.B699.N50.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(4533699459284271453806521:ℚ)/gapDen),
  (1,8,(36188121911748982213090689:ℚ)/gapDen),
  (2,7,(127447427936676153508132356:ℚ)/gapDen),
  (3,6,(259708738862162846104971444:ℚ)/gapDen),
  (4,5,(337143453241763800565980430:ℚ)/gapDen),
  (5,4,(288823746172386016518511886:ℚ)/gapDen),
  (6,3,(163079325323658461060819124:ℚ)/gapDen),
  (7,2,(58440702101359546209039876:ℚ)/gapDen),
  (8,1,(12043264488866157305437569:ℚ)/gapDen),
  (9,0,(1085861402591555927777209:ℚ)/gapDen)
]
end Math.B699.N50.N11
namespace Math.B699.N50.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N12
namespace Math.B699.N50.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(1085861402591555927777209:ℚ)/gapDen),
  (1,8,(8637496690552926372273537:ℚ)/gapDen),
  (2,7,(30305362202058972869588484:ℚ)/gapDen),
  (3,6,(61500803586033651569682612:ℚ)/gapDen),
  (4,5,(79473384699204869000305934:ℚ)/gapDen),
  (5,4,(67736314972251651449855246:ℚ)/gapDen),
  (6,3,(38027264416567709948995764:ℚ)/gapDen),
  (7,2,(13539406018803759327114756:ℚ)/gapDen),
  (8,1,(2769862183774066313698689:ℚ)/gapDen),
  (9,0,(247713636555185542766521:ℚ)/gapDen)
]
end Math.B699.N50.N12
namespace Math.B699.N50.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N13
namespace Math.B699.N50.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(247713636555185542766521:ℚ)/gapDen),
  (1,8,(1959203001607971670498689:ℚ)/gapDen),
  (2,7,(6830482963026570913674756:ℚ)/gapDen),
  (3,6,(13763689921800916982851764:ℚ)/gapDen),
  (4,5,(17645440365236173022207246:ℚ)/gapDen),
  (5,4,(14906464795787392922197262:ℚ)/gapDen),
  (6,3,(8285772880565088656320692:ℚ)/gapDen),
  (7,2,(2917733786840388068865540:ℚ)/gapDen),
  (8,1,(589766362440821475286401:ℚ)/gapDen),
  (9,0,(52084701787169966235577:ℚ)/gapDen)
]
end Math.B699.N50.N13
namespace Math.B699.N50.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N14
namespace Math.B699.N50.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(52084701787169966235577:ℚ)/gapDen),
  (1,8,(347758269728237916953985:ℚ)/gapDen),
  (2,7,(981669045139719602206212:ℚ)/gapDen),
  (3,6,(1509587142806556386027700:ℚ)/gapDen),
  (4,5,(1354256753045557833669902:ℚ)/gapDen),
  (5,4,(705486746190347643952398:ℚ)/gapDen),
  (6,3,(212053885484038015707316:ℚ)/gapDen),
  (7,2,(54869227548837687227908:ℚ)/gapDen),
  (8,1,(23383400781833226853761:ℚ)/gapDen),
  (9,0,(5746399964339010903993:ℚ)/gapDen)
]
end Math.B699.N50.N14
namespace Math.B699.N50.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def gapDen:ℚ:= 79228162514264337593543950336
end Math.B699.N50.N15
namespace Math.B699.N50.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N50.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,9,(5746399964339010903993:ℚ)/gapDen),
  (1,8,(3678495058522938622254465:ℚ)/gapDen),
  (2,7,(1252654019519472029388142084:ℚ)/gapDen),
  (3,6,(8651555862759290851113330868:ℚ)/gapDen),
  (4,5,(23973723049353603249797373198:ℚ)/gapDen),
  (5,4,(33703158045612138847832677646:ℚ)/gapDen),
  (6,3,(25692574216047103697771587764:ℚ)/gapDen),
  (7,2,(11011103235448758727616394756:ℚ)/gapDen),
  (8,1,(2752775808862189681904098689:ℚ)/gapDen),
  (9,0,(305863978762465520211566521:ℚ)/gapDen)
]
end Math.B699.N50.N15
namespace Math.B699.N50.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 16
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N69
namespace Math.B699.N50.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 16
def leafB:ℚ:= (3:ℚ) / 32
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N70
namespace Math.B699.N50.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (3:ℚ) / 32
def leafB:ℚ:= (7:ℚ) / 64
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N71
namespace Math.B699.N50.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (7:ℚ) / 64
def leafB:ℚ:= (57:ℚ) / 512
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N72
namespace Math.B699.N50.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (57:ℚ) / 512
def leafB:ℚ:= (29:ℚ) / 256
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N73
namespace Math.B699.N50.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (29:ℚ) / 256
def leafB:ℚ:= (15:ℚ) / 128
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N74
namespace Math.B699.N50.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (15:ℚ) / 128
def leafB:ℚ:= (1:ℚ) / 8
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N75
namespace Math.B699.N50.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 8
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N76
namespace Math.B699.N50.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N77
namespace Math.B699.N50.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (3471657440109699659204039683:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N78
namespace Math.B699.N50.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N7
namespace Math.B699.N50.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N8
namespace Math.B699.N50.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (7:ℚ) / 16
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N9
namespace Math.B699.N50.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (7:ℚ) / 16
def leafB:ℚ:= (15:ℚ) / 32
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N10
namespace Math.B699.N50.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (15:ℚ) / 32
def leafB:ℚ:= (31:ℚ) / 64
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N11
namespace Math.B699.N50.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (31:ℚ) / 64
def leafB:ℚ:= (63:ℚ) / 128
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N12
namespace Math.B699.N50.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (63:ℚ) / 128
def leafB:ℚ:= (127:ℚ) / 256
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N13
namespace Math.B699.N50.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (127:ℚ) / 256
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N14
namespace Math.B699.N50.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N50.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 5
def seedD:ℕ:= 4
def seedZ:ℚ:= (3:ℚ) / 128
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (305863978762465520211566521:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N50.N15
namespace Math.B699.N50.Tree
open Polynomial Math.B699.N66 Math.B699.N65
open Math.B699.N50.N80
theorem d538:d1 qLam ((d520).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N50.N72.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N72.d348,Math.B699.N50.N72.d648,Math.B699.N50.N72.d347,Math.B699.N50.N72.seedCore,Math.B699.N50.N72.d336,Polynomial.comp_assoc] using Math.B699.N50.N72.d337)
    (by simpa only [Math.B699.N50.N73.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N73.d348,Math.B699.N50.N73.d648,Math.B699.N50.N73.d347,Math.B699.N50.N73.seedCore,Math.B699.N50.N73.d336,Polynomial.comp_assoc] using Math.B699.N50.N73.d337)
theorem d536:d1 qLam ((d520).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d538)
    (by simpa only [Math.B699.N50.N74.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N74.d348,Math.B699.N50.N74.d648,Math.B699.N50.N74.d347,Math.B699.N50.N74.seedCore,Math.B699.N50.N74.d336,Polynomial.comp_assoc] using Math.B699.N50.N74.d337)
theorem d534:d1 qLam ((d520).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d536)
    (by simpa only [Math.B699.N50.N75.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N75.d348,Math.B699.N50.N75.d648,Math.B699.N50.N75.d347,Math.B699.N50.N75.seedCore,Math.B699.N50.N75.d336,Polynomial.comp_assoc] using Math.B699.N50.N75.d337)
theorem d532:d1 qLam ((d520).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N71.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N71.d348,Math.B699.N50.N71.d648,Math.B699.N50.N71.d347,Math.B699.N50.N71.seedCore,Math.B699.N50.N71.d336,Polynomial.comp_assoc] using Math.B699.N50.N71.d337)
    (by simpa only [Polynomial.comp_assoc] using d534)
theorem d530:d1 qLam ((d520).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N50.N70.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N70.d348,Math.B699.N50.N70.d648,Math.B699.N50.N70.d347,Math.B699.N50.N70.seedCore,Math.B699.N50.N70.d336,Polynomial.comp_assoc] using Math.B699.N50.N70.d337)
    (by simpa only [Polynomial.comp_assoc] using d532)
theorem d528:d1 qLam ((d520).comp (((halfLeft).comp halfLeft).comp halfLeft)) ((d519).comp (((halfLeft).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((halfLeft).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N50.N69.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N69.d348,Math.B699.N50.N69.d648,Math.B699.N50.N69.d347,Math.B699.N50.N69.seedCore,Math.B699.N50.N69.d336,Polynomial.comp_assoc] using Math.B699.N50.N69.d337)
    (by simpa only [Polynomial.comp_assoc] using d530)
theorem d526:d1 qLam ((d520).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d528)
    (by simpa only [Math.B699.N50.N76.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N76.d348,Math.B699.N50.N76.d648,Math.B699.N50.N76.d347,Math.B699.N50.N76.seedCore,Math.B699.N50.N76.d336,Polynomial.comp_assoc] using Math.B699.N50.N76.d337)
theorem d524:d1 qLam ((d520).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d526)
    (by simpa only [Math.B699.N50.N77.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N77.d348,Math.B699.N50.N77.d648,Math.B699.N50.N77.d347,Math.B699.N50.N77.seedCore,Math.B699.N50.N77.d336,Polynomial.comp_assoc] using Math.B699.N50.N77.d337)
theorem d562:d1 qLam (d520) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d520)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d524)
    (by simpa only [Math.B699.N50.N78.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N78.d348,Math.B699.N50.N78.d648,Math.B699.N50.N78.d347,Math.B699.N50.N78.seedCore,Math.B699.N50.N78.d336,Polynomial.comp_assoc] using Math.B699.N50.N78.d337)
theorem d581:d1 qLam (d520) (d519):= by
  exact d562
theorem d539:d1 qLam ((d521).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp ((((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N50.N72.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N72.d349,Math.B699.N50.N72.d649,Math.B699.N50.N72.d347,Math.B699.N50.N72.seedCore,Math.B699.N50.N72.d336,Polynomial.comp_assoc] using Math.B699.N50.N72.d338)
    (by simpa only [Math.B699.N50.N73.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N73.d349,Math.B699.N50.N73.d649,Math.B699.N50.N73.d347,Math.B699.N50.N73.seedCore,Math.B699.N50.N73.d336,Polynomial.comp_assoc] using Math.B699.N50.N73.d338)
theorem d537:d1 qLam ((d521).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d539)
    (by simpa only [Math.B699.N50.N74.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N74.d349,Math.B699.N50.N74.d649,Math.B699.N50.N74.d347,Math.B699.N50.N74.seedCore,Math.B699.N50.N74.d336,Polynomial.comp_assoc] using Math.B699.N50.N74.d338)
theorem d535:d1 qLam ((d521).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d537)
    (by simpa only [Math.B699.N50.N75.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N75.d349,Math.B699.N50.N75.d649,Math.B699.N50.N75.d347,Math.B699.N50.N75.seedCore,Math.B699.N50.N75.d336,Polynomial.comp_assoc] using Math.B699.N50.N75.d338)
theorem d533:d1 qLam ((d521).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N71.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N71.d349,Math.B699.N50.N71.d649,Math.B699.N50.N71.d347,Math.B699.N50.N71.seedCore,Math.B699.N50.N71.d336,Polynomial.comp_assoc] using Math.B699.N50.N71.d338)
    (by simpa only [Polynomial.comp_assoc] using d535)
theorem d531:d1 qLam ((d521).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N50.N70.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N70.d349,Math.B699.N50.N70.d649,Math.B699.N50.N70.d347,Math.B699.N50.N70.seedCore,Math.B699.N50.N70.d336,Polynomial.comp_assoc] using Math.B699.N50.N70.d338)
    (by simpa only [Polynomial.comp_assoc] using d533)
theorem d529:d1 qLam ((d521).comp (((halfLeft).comp halfLeft).comp halfLeft)) ((d519).comp (((halfLeft).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((halfLeft).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N50.N69.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N69.d349,Math.B699.N50.N69.d649,Math.B699.N50.N69.d347,Math.B699.N50.N69.seedCore,Math.B699.N50.N69.d336,Polynomial.comp_assoc] using Math.B699.N50.N69.d338)
    (by simpa only [Polynomial.comp_assoc] using d531)
theorem d527:d1 qLam ((d521).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d529)
    (by simpa only [Math.B699.N50.N76.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N76.d349,Math.B699.N50.N76.d649,Math.B699.N50.N76.d347,Math.B699.N50.N76.seedCore,Math.B699.N50.N76.d336,Polynomial.comp_assoc] using Math.B699.N50.N76.d338)
theorem d525:d1 qLam ((d521).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d527)
    (by simpa only [Math.B699.N50.N77.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N77.d349,Math.B699.N50.N77.d649,Math.B699.N50.N77.d347,Math.B699.N50.N77.seedCore,Math.B699.N50.N77.d336,Polynomial.comp_assoc] using Math.B699.N50.N77.d338)
theorem d563:d1 qLam (d521) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d521)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d525)
    (by simpa only [Math.B699.N50.N78.lam,Math.B699.N50.N80.qLam,Math.B699.N50.N78.d349,Math.B699.N50.N78.d649,Math.B699.N50.N78.d347,Math.B699.N50.N78.seedCore,Math.B699.N50.N78.d336,Polynomial.comp_assoc] using Math.B699.N50.N78.d338)
theorem d582:d1 qLam (d521) (d519):= by
  exact d563
theorem d227:d1 eLam ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N13.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N13.d348,Math.B699.N50.N13.d648,Math.B699.N50.N13.d347,Math.B699.N50.N13.seedCore,Math.B699.N50.N13.d336,Polynomial.comp_assoc] using Math.B699.N50.N13.d337)
    (by simpa only [Math.B699.N50.N14.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N14.d348,Math.B699.N50.N14.d648,Math.B699.N50.N14.d347,Math.B699.N50.N14.seedCore,Math.B699.N50.N14.d336,Polynomial.comp_assoc] using Math.B699.N50.N14.d337)
theorem d225:d1 eLam ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N12.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N12.d348,Math.B699.N50.N12.d648,Math.B699.N50.N12.d347,Math.B699.N50.N12.seedCore,Math.B699.N50.N12.d336,Polynomial.comp_assoc] using Math.B699.N50.N12.d337)
    (by simpa only [Polynomial.comp_assoc] using d227)
theorem d223:d1 eLam ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N11.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N11.d348,Math.B699.N50.N11.d648,Math.B699.N50.N11.d347,Math.B699.N50.N11.seedCore,Math.B699.N50.N11.d336,Polynomial.comp_assoc] using Math.B699.N50.N11.d337)
    (by simpa only [Polynomial.comp_assoc] using d225)
theorem d221:d1 eLam ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N10.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N10.d348,Math.B699.N50.N10.d648,Math.B699.N50.N10.d347,Math.B699.N50.N10.seedCore,Math.B699.N50.N10.d336,Polynomial.comp_assoc] using Math.B699.N50.N10.d337)
    (by simpa only [Polynomial.comp_assoc] using d223)
theorem d219:d1 eLam ((d211).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N9.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N9.d348,Math.B699.N50.N9.d648,Math.B699.N50.N9.d347,Math.B699.N50.N9.seedCore,Math.B699.N50.N9.d336,Polynomial.comp_assoc] using Math.B699.N50.N9.d337)
    (by simpa only [Polynomial.comp_assoc] using d221)
theorem d217:d1 eLam ((d211).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N50.N8.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N8.d348,Math.B699.N50.N8.d648,Math.B699.N50.N8.d347,Math.B699.N50.N8.seedCore,Math.B699.N50.N8.d336,Polynomial.comp_assoc] using Math.B699.N50.N8.d337)
    (by simpa only [Polynomial.comp_assoc] using d219)
theorem d215:d1 eLam ((d211).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N50.N7.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N7.d348,Math.B699.N50.N7.d648,Math.B699.N50.N7.d347,Math.B699.N50.N7.seedCore,Math.B699.N50.N7.d336,Polynomial.comp_assoc] using Math.B699.N50.N7.d337)
    (by simpa only [Polynomial.comp_assoc] using d217)
theorem d229:d1 eLam (d211) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d211)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d215)
    (by simpa only [Math.B699.N50.N15.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N15.d348,Math.B699.N50.N15.d648,Math.B699.N50.N15.d347,Math.B699.N50.N15.seedCore,Math.B699.N50.N15.d336,Polynomial.comp_assoc] using Math.B699.N50.N15.d337)
theorem d237:d1 eLam (d211) (d210):= by
  exact d229
theorem d228:d1 eLam ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N13.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N13.d349,Math.B699.N50.N13.d649,Math.B699.N50.N13.d347,Math.B699.N50.N13.seedCore,Math.B699.N50.N13.d336,Polynomial.comp_assoc] using Math.B699.N50.N13.d338)
    (by simpa only [Math.B699.N50.N14.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N14.d349,Math.B699.N50.N14.d649,Math.B699.N50.N14.d347,Math.B699.N50.N14.seedCore,Math.B699.N50.N14.d336,Polynomial.comp_assoc] using Math.B699.N50.N14.d338)
theorem d226:d1 eLam ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N12.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N12.d349,Math.B699.N50.N12.d649,Math.B699.N50.N12.d347,Math.B699.N50.N12.seedCore,Math.B699.N50.N12.d336,Polynomial.comp_assoc] using Math.B699.N50.N12.d338)
    (by simpa only [Polynomial.comp_assoc] using d228)
theorem d224:d1 eLam ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N11.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N11.d349,Math.B699.N50.N11.d649,Math.B699.N50.N11.d347,Math.B699.N50.N11.seedCore,Math.B699.N50.N11.d336,Polynomial.comp_assoc] using Math.B699.N50.N11.d338)
    (by simpa only [Polynomial.comp_assoc] using d226)
theorem d222:d1 eLam ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N10.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N10.d349,Math.B699.N50.N10.d649,Math.B699.N50.N10.d347,Math.B699.N50.N10.seedCore,Math.B699.N50.N10.d336,Polynomial.comp_assoc] using Math.B699.N50.N10.d338)
    (by simpa only [Polynomial.comp_assoc] using d224)
theorem d220:d1 eLam ((d212).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N50.N9.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N9.d349,Math.B699.N50.N9.d649,Math.B699.N50.N9.d347,Math.B699.N50.N9.seedCore,Math.B699.N50.N9.d336,Polynomial.comp_assoc] using Math.B699.N50.N9.d338)
    (by simpa only [Polynomial.comp_assoc] using d222)
theorem d218:d1 eLam ((d212).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N50.N8.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N8.d349,Math.B699.N50.N8.d649,Math.B699.N50.N8.d347,Math.B699.N50.N8.seedCore,Math.B699.N50.N8.d336,Polynomial.comp_assoc] using Math.B699.N50.N8.d338)
    (by simpa only [Polynomial.comp_assoc] using d220)
theorem d216:d1 eLam ((d212).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N50.N7.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N7.d349,Math.B699.N50.N7.d649,Math.B699.N50.N7.d347,Math.B699.N50.N7.seedCore,Math.B699.N50.N7.d336,Polynomial.comp_assoc] using Math.B699.N50.N7.d338)
    (by simpa only [Polynomial.comp_assoc] using d218)
theorem d230:d1 eLam (d212) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d212)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d216)
    (by simpa only [Math.B699.N50.N15.lam,Math.B699.N50.N80.eLam,Math.B699.N50.N15.d349,Math.B699.N50.N15.d649,Math.B699.N50.N15.d347,Math.B699.N50.N15.seedCore,Math.B699.N50.N15.d336,Polynomial.comp_assoc] using Math.B699.N50.N15.d338)
theorem d238:d1 eLam (d212) (d210):= by
  exact d230
end Math.B699.N50.Tree
namespace Math.B699.N49
open Math.B699.N53 Math.B699.N52
open Math.B699.N65 Math.B699.N18
theorem d572:Math.B699.N50.N80.qLam = qLambda:= rfl
theorem d236:Math.B699.N50.N80.eLam = eLambda:= rfl
theorem d646:rowDelta false = 1:= rfl
theorem d647:rowDelta true = 0:= rfl
theorem d47 (row:Bool):
    d1 qLambda (qWeight 5 4 (rowDelta row) (3 / 128)) (qCore 5 4 (3 / 128)):= by
  cases row with
  | false =>
    simpa only [d646,d572,
      Math.B699.N50.N80.d521,
      Math.B699.N50.N80.d519,
      Math.B699.N50.N80.qSeedC,
      Math.B699.N50.N80.qSeedD,
      Math.B699.N50.N80.qSeedZ] using
        Math.B699.N50.Tree.d582
  | true =>
    simpa only [d647,d572,
      Math.B699.N50.N80.d520,
      Math.B699.N50.N80.d519,
      Math.B699.N50.N80.qSeedC,
      Math.B699.N50.N80.qSeedD,
      Math.B699.N50.N80.qSeedZ] using
        Math.B699.N50.Tree.d581
theorem d29 (row:Bool):
    d1 eLambda (eWeight 5 4 (rowDelta row) (3 / 128)) (eCore 5 4 (3 / 128)):= by
  cases row with
  | false =>
    simpa only [d646,d236,
      Math.B699.N50.N80.d212,
      Math.B699.N50.N80.d210,
      Math.B699.N50.N80.eSeedC,
      Math.B699.N50.N80.eSeedD,
      Math.B699.N50.N80.eSeedZ] using
        Math.B699.N50.Tree.d238
  | true =>
    simpa only [d647,d236,
      Math.B699.N50.N80.d211,
      Math.B699.N50.N80.d210,
      Math.B699.N50.N80.eSeedC,
      Math.B699.N50.N80.eSeedD,
      Math.B699.N50.N80.eSeedZ] using
        Math.B699.N50.Tree.d237
theorem d60
    (Y e f A C:ℕ) (hY:d696 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 2 ^ e * A) (hwindowQ:Y ≤ 5 ^ f * C)
    (hupperQ:5 ^ f * C ≤ 2 * Y)
    (hgap:|(2:ℤ) ^ e * (A:ℤ) - (5:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 248 ≤ A ^ 1000 ∨ Y ^ 252 ≤ C ^ 1000:= by
  exact d699 d47 d29
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N49
namespace Math.B699.N49
open Math.B699.N53
open N5.N44
open N5.N32
theorem d335 {n a b:ℕ} (ha:a < 11) (hb:b < 11):
    |((n - a:ℕ):ℤ) - ((n - b:ℕ):ℤ)| ≤ 10:= by
  apply abs_le.mpr
  constructor <;> omega
theorem d62 {n p:ℕ} (hn:20 ≤ n) (window:d2 n p):
    ceilHalf n ≤ p ^ ((n.choose 11).factorization p) * window.cofactor ∧
      p ^ ((n.choose 11).factorization p) * window.cofactor ≤ 2 * ceilHalf n:= by
  have hrepr:p ^ ((n.choose 11).factorization p) * window.cofactor = n - window.offset:= by
    simpa only [d472,Nat.mul_comm] using window.equation
  simpa only [← hrepr] using d713 hn window.offset_lt
theorem d135 {n:ℕ}
    (hn:20 ≤ n) (hY:d696 ≤ ceilHalf n)
    (wp:d2 n 2) (wq:d2 n 5):
    (d472 n 2) ^ 1000 * (ceilHalf n) ^ 248 ≤ n ^ 1000 ∨
      (d472 n 5) ^ 1000 * (ceilHalf n) ^ 252 ≤ n ^ 1000:= by
  have hpBounds:= d62 hn wp
  have hqBounds:= d62 hn wq
  have hpNat:(2:ℕ) ^ ((n.choose 11).factorization 2) * wp.cofactor = n - wp.offset:= by
    simpa only [d472,Nat.mul_comm] using wp.equation
  have hqNat:(5:ℕ) ^ ((n.choose 11).factorization 5) * wq.cofactor = n - wq.offset:= by
    simpa only [d472,Nat.mul_comm] using wq.equation
  have hpInt:(2:ℤ) ^ ((n.choose 11).factorization 2) * (wp.cofactor:ℤ) =
      ((n - wp.offset:ℕ):ℤ):= by exact_mod_cast hpNat
  have hqInt:(5:ℤ) ^ ((n.choose 11).factorization 5) * (wq.cofactor:ℤ) =
      ((n - wq.offset:ℕ):ℤ):= by exact_mod_cast hqNat
  have hgap:|(2:ℤ) ^ ((n.choose 11).factorization 2) * (wp.cofactor:ℤ) -
      (5:ℤ) ^ ((n.choose 11).factorization 5) * (wq.cofactor:ℤ)| ≤ 24:= by
    rw [hpInt,hqInt]
    exact le_trans (d335 wp.offset_lt wq.offset_lt)
      (by decide:(10:ℤ) ≤ 24)
  have hcof:= d60 (ceilHalf n)
    ((n.choose 11).factorization 2) ((n.choose 11).factorization 5)
    wp.cofactor wq.cofactor hY wq.cofactor_pos
    hpBounds.1 hqBounds.1 hqBounds.2 hgap
  rcases hcof with hP | hQ
  · exact Or.inl (d474 wp hP)
  · exact Or.inr (d474 wq hQ)
theorem d61 {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 2) ^ 1000 * ((n + 1) / 2) ^ 248 ≤ n ^ 1000 ∨
      (d472 n 5) ^ 1000 * ((n + 1) / 2) ^ 252 ≤ n ^ 1000:= by
  have hlarge:20 ≤ n:=
    d693 (by decide:5 ≤ 15360) hn
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hlarge
  have hY:d696 ≤ ceilHalf n:= by
    have h:= d97 (n:= n) (k:= 15359)
    simp only [show 15359 + 1 = 15360 by decide] at h
    simpa only [d696] using h hn
  obtain ⟨wp⟩:= d475 (n:= n) (p:= 2) hn11 (by decide:Nat.Prime 2)
  obtain ⟨wq⟩:= d475 (n:= n) (p:= 5) hn11 (by decide:Nat.Prime 5)
  simpa only [ceilHalf] using d135 hlarge hY wp wq
end Math.B699.N49
namespace Math.B699.N40
def d584:ℕ:= 4330188673454998956186527952585840960990059954176
def d583:ℕ:= 4199440704612936599415011687195348453521728515625
def d585:ℚ:= (d584:ℚ) / (d583:ℚ)
theorem d594:0 < d583:= by decide
theorem d596:d583 ≤ d584:= by decide
set_option maxRecDepth 8192 in
theorem d597:
    2 * d583 ^ 32 ≤ d584 ^ 32:= by decide
theorem d593:(0:ℚ) < (d583:ℚ):= by
  exact_mod_cast d594
theorem d586:(1:ℚ) ≤ d585:= by
  unfold d585
  apply (le_div_iff₀ d593).mpr
  have h:(d583:ℚ) ≤ (d584:ℚ):= by
    exact_mod_cast d596
  simpa only [one_mul] using h
theorem d592:(2:ℚ) ≤ d585 ^ 32:= by
  unfold d585
  rw [div_pow]
  apply (le_div_iff₀ (pow_pos d593 32)).mpr
  exact_mod_cast d597
theorem d589:(48:ℚ) < d585 ^ 285:= by
  have h64:(64:ℚ) ≤ d585 ^ 192:= by
    calc
      (64:ℚ) = (2:ℚ) ^ 6:= by norm_num
      _ ≤ (d585 ^ 32) ^ 6:=
        pow_le_pow_left₀ (by norm_num:(0:ℚ) ≤ 2) d592 6
      _ = d585 ^ 192:= by rw [← pow_mul]
  exact lt_of_lt_of_le (by norm_num:(48:ℚ) < 64)
    (h64.trans (pow_le_pow_right₀ d586 (by decide:192 ≤ 285)))
end Math.B699.N40
namespace Math.B699.N42
def d99:ℕ:= 17498099772305953
theorem d73:(2:ℕ) ^ 13813 ≤ d99 ^ 256:= by
  set_option exponentiation.threshold 13814 in
    decide
theorem d75:d99 ^ 256 ≤ (2:ℕ) ^ 13814:= by
  set_option exponentiation.threshold 13814 in
    decide
theorem d71:(7:ℕ) ^ 4096 ≤ (2:ℕ) ^ 11499:= by
  set_option exponentiation.threshold 11499 in
    decide
theorem d74:(2:ℕ) ^ 1 ≤ (2:ℕ) ^ 1:= by
  decide
end Math.B699.N42
namespace Math.B699.N42
open Math.B699.N6
private theorem d701 (k:ℕ):(2:ℕ) ^ (k + 2) = 4 * (2:ℕ) ^ k:= by
  calc
    (2:ℕ) ^ (k + 2) = (2:ℕ) ^ k * 2 ^ 2:= Nat.pow_add 2 k 2
    _ = (2:ℕ) ^ k * 4:= by rw [show (2:ℕ) ^ 2 = 4 by decide]
    _ = 4 * (2:ℕ) ^ k:= Nat.mul_comm _ _
theorem d468:d99 ^ (285 - 1) ≤ 4 * (2:ℕ) ^ 15359:= by
  have h:= d67 d99 1 1 284 15361 13814 256
    (by decide)
    (by
      set_option exponentiation.threshold 13814 in
        exact d75)
    (by decide)
  have h284:d99 ^ 284 ≤ (2:ℕ) ^ 15361:= by
    simpa only [Nat.pow_one] using h
  calc
    d99 ^ (285 - 1) = d99 ^ 284:= rfl
    _ ≤ (2:ℕ) ^ 15361:= h284
    _ = 4 * (2:ℕ) ^ 15359:= d701 15359
theorem d453:(7:ℕ) ^ 18000 ≤ d99 ^ 940 ∧
    ((7:ℕ) ^ 18000) ^ 285 ≤ ((2:ℕ) ^ 15359) ^ 940 ∧
    (4:ℕ) ^ 940 * (7 ^ 18000) ^ (285 + 1) ≤
      d99 ^ (940 * 285):= by
  exact d137 7 d99 18000 940 285 15359
    11499 4096 13813 256
    (by decide) (by decide)
    (by
      set_option exponentiation.threshold 11499 in
        exact d71)
    (by
      set_option exponentiation.threshold 13814 in
        exact d73)
    (by decide) (by decide) (by decide)
theorem d567:(2:ℕ) ^ 36000 ≤ d99 ^ 670 ∧
    ((2:ℕ) ^ 36000) ^ 285 ≤ ((2:ℕ) ^ 15359) ^ 670 ∧
    (4:ℕ) ^ 670 * (2 ^ 36000) ^ (285 + 1) ≤
      d99 ^ (670 * 285):= by
  exact d137 2 d99 36000 670 285 15359
    1 1 13813 256
    (by decide) (by decide)
    (by
      set_option exponentiation.threshold 1 in
        exact d74)
    (by
      set_option exponentiation.threshold 13814 in
        exact d73)
    (by decide) (by decide) (by decide)
theorem p_rate:(7:ℕ) ^ 18000 ≤ d99 ^ 940:= d453.1
theorem p_base:((7:ℕ) ^ 18000) ^ 285 ≤ ((2:ℕ) ^ 15359) ^ 940:=
  d453.2.1
theorem d457:(4:ℕ) ^ 940 * (7 ^ 18000) ^ (285 + 1) ≤
    d99 ^ (940 * 285):= d453.2.2
theorem q_rate:(2:ℕ) ^ 36000 ≤ d99 ^ 670:= d567.1
theorem q_base:((2:ℕ) ^ 36000) ^ 285 ≤ ((2:ℕ) ^ 15359) ^ 670:=
  d567.2.1
theorem d573:(4:ℕ) ^ 670 * (2 ^ 36000) ^ (285 + 1) ≤
    d99 ^ (670 * 285):= d567.2.2
end Math.B699.N42
namespace Math.B699.N43
open Math.B699.N6
def d654:ℕ:= 17498099772305953
def d653:ℕ:= 2 ^ 15359
def d652:ℕ:= 285
theorem d655:1 < d654:= by decide
def d651 (Y:ℕ):ℕ:= d339 d654 Y d655
theorem d330 (Y:ℕ) (hY:d653 ≤ Y)
    (hprevious:d654 ^ (d652 - 1) ≤ 4 * d653):
    d652 ≤ d651 Y:= by
  exact d341 d654 d653 Y d652
    d655 hY (by decide) hprevious
theorem d331 (Y:ℕ) (hY:d653 ≤ Y)
    (hprevious:d654 ^ (d652 - 1) ≤ 4 * d653):
    224 ≤ d651 Y:= by
  have h:= d330 Y hY hprevious
  dsimp only [d652] at h
  omega
theorem d246 (Y e f A C:ℕ)
    (hY:d653 ≤ Y)
    (hprevious:d654 ^ (d652 - 1) ≤ 4 * d653)
    (hrateP:7 ^ 18000 ≤ d654 ^ 940)
    (hbaseP:(7 ^ 18000) ^ d652 ≤ d653 ^ 940)
    (hlookP:4 ^ 940 * (7 ^ 18000) ^ (d652 + 1) ≤ d654 ^ (940 * d652))
    (hrateQ:2 ^ 36000 ≤ d654 ^ 670)
    (hbaseQ:(2 ^ 36000) ^ d652 ≤ d653 ^ 670)
    (hlookQ:4 ^ 670 * (2 ^ 36000) ^ (d652 + 1) ≤ d654 ^ (670 * d652))
    (hwindowP:Y ≤ 7 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hsmallP:A ^ 1000 < Y ^ 60) (hsmallQ:C ^ 1000 < Y ^ 330):
    18 * d651 Y < e ∧ 36 * d651 Y < f:= by
  have hY0:0 < d653:= Nat.pow_pos (by decide:0 < (2:ℕ))
  have hM:0 < d652:= by decide
  constructor
  · have hP:= Math.B699.N19.d346
      7 18 1000 60 d654 d652 d653 Y e A
      (by decide) (by decide) d655 hY0 hY hM
    simp only [show 18 * 1000 = 18000 by decide,
      show 1000 - 60 = 940 by decide] at hP
    exact hP hprevious hrateP hbaseP hlookP hwindowP hsmallP
  · have hQ:= Math.B699.N19.d346
      2 36 1000 330 d654 d652 d653 Y f C
      (by decide) (by decide) d655 hY0 hY hM
    simp only [show 36 * 1000 = 36000 by decide,
      show 1000 - 330 = 670 by decide] at hQ
    exact hQ hprevious hrateQ hbaseQ hlookQ hwindowQ hsmallQ
end Math.B699.N43
namespace Math.B699.N43
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N64
def rowDelta (row:Bool):ℕ:= if row then 0 else 1
theorem d644 (row:Bool):rowDelta row = 0 ∨ rowDelta row = 1:= by
  cases row <;> simp [rowDelta]
theorem d645 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (5 * m - rowDelta row) + (4 * m + rowDelta row - 1) + 1 = 9 * m:= by
  rcases d644 row with h | h <;> rw [h] <;> omega
theorem d54 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    d15 (5 * m) (4 * m - 1) 1 49 row =
      d439 (5 * m - rowDelta row) (4 * m + rowDelta row - 1) 1 49 ∧
    d16 (5 * m) (4 * m - 1) 1 49 row =
      d509 (5 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (5 * m - rowDelta row) 1 49:= by
  have hv:4 * m - 1 + 1 = 4 * m:= by omega
  cases row <;> simp [rowDelta,d15,d16,hv]
theorem d43 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (5 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (5 * m - rowDelta row):ℚ) *
      (d16 (5 * m) (4 * m - 1) 1 49 row:ℚ) =
    (49:ℚ) ^ (5 * m - rowDelta row) *
      actualQ 9 5 (rowDelta row) m (1 / 49):= by
  have hq:= (d54 m hm row).2
  rw [hq,d497]
  have h:= d569 (5 * m - rowDelta row)
    (4 * m + rowDelta row - 1) (5 * m - rowDelta row) 1 49 (by decide)
  simpa only [actualQ,show (9:ℕ) - 5 = 4 by decide,one_mul,
    Int.cast_one,Int.cast_ofNat] using h
theorem d53 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (5 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (5 * m - rowDelta row):ℚ) *
      (((49:ℤ) ^ (9 * m) * d15 (5 * m) (4 * m - 1) 1 49 row -
        (48:ℤ) ^ (9 * m) * d16 (5 * m) (4 * m - 1) 1 49 row:ℤ):ℚ) =
    (49:ℚ) ^ (4 * m + rowDelta row - 1) *
      (1:ℚ) ^ (2 * (5 * m - rowDelta row) + 1) *
      actualE 9 5 (rowDelta row) m (1 / 49):= by
  obtain ⟨hp,hq⟩:= d54 m hm row
  rw [hp,hq]
  have h:= d404 (5 * m - rowDelta row)
    (4 * m + rowDelta row - 1) 1 49 (by decide)
  simpa only [d645 m hm row,show (49:ℤ) - 1 = 48 by decide,
    Int.cast_one,Int.cast_ofNat,actualE,show (9:ℕ) - 5 = 4 by decide,one_mul] using h
end Math.B699.N43
namespace Math.B699.N79
open Math.B699.N16
theorem d619 (u r:ℕ) (hu:1 ≤ u):
    d618 (u - 1) (2 * r + 2) =
      ((u:ℚ) / 2) * d618 u (2 * r + 1):= by
  obtain ⟨k,rfl⟩:∃ k,u = k + 1:= Nat.exists_eq_add_of_le' hu
  have hf₀:(2 * r + 1) / 2 = r:= by omega
  have hf₁:(2 * r + 2) / 2 = r + 1:= by omega
  have hs:k + (r + 1) = (k + 1) + r:= by omega
  simp only [d618,d249,d247,
    Nat.add_sub_cancel,hf₀,hf₁,hs,Nat.cast_mul]
  have he:2 * r + 2 = (2 * r + 1) + 1:= by omega
  rw [he,d256 r 1,d256 (2 * r + 1) 1,
    d256 k 1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  have hkfac:(((k.factorial:ℕ):ℚ)) ≠ 0:= by positivity
  have hrfac:((((2 * r + 1).factorial:ℕ):ℚ)) ≠ 0:= by positivity
  have hk:(k:ℚ) + 1 ≠ 0:= by positivity
  have hr:(2:ℚ) * (r:ℚ) + 1 + 1 ≠ 0:= by positivity
  field_simp [hkfac,hrfac,hk,hr]
  <;> ring
theorem d620 (u r:ℕ) (hu:2 ≤ u):
    d618 u (2 * r + 1) ≤ d618 (u - 1) (2 * r + 2):= by
  rw [d619 u r (by omega)]
  have huQ:(2:ℚ) ≤ (u:ℚ):= by exact_mod_cast hu
  have hfactor:(1:ℚ) ≤ (u:ℚ) / 2:= by linarith
  calc
    d618 u (2 * r + 1) = 1 * d618 u (2 * r + 1):= by ring
    _ ≤ ((u:ℚ) / 2) * d618 u (2 * r + 1):=
      mul_le_mul_of_nonneg_right hfactor (d624 u (2 * r + 1)).le
end Math.B699.N79
namespace Math.B699.N23
open Math.B699.N79 Math.B699.N16
def d675:ℚ:= 1302991 / 1000000
def d364:ℚ:= 660547 / 500000
def d676:ℚ:= d675 ^ 5
def d365:ℚ:= d364 ^ 5
def d332:ℚ:= 823543 / 200000
def d92:ℚ:= d365 / d676
def divisor (m:ℕ):ℚ:= d618 (5 * m) (4 * m - 1)
def d420 (x:ℚ):ℚ:= (7 * x) * (7 * x + 1) * (7 * x + 2) * (7 * x + 3) * (7 * x + 4) * (7 * x + 5) * (7 * x + 6) * (2 * x) * (2 * x + 1)
def d153 (x:ℚ):ℚ:= (5 * x + 1) * (5 * x + 2) * (5 * x + 3) * (5 * x + 4) * (5 * x + 5) * (4 * x) * (4 * x + 1) * (4 * x + 2) * (4 * x + 3)
def ratio (x:ℚ):ℚ:= d420 x / d153 x
theorem d679:0 < d676:= by norm_num [d676,d675]
theorem d678:d676 ≤ d332:= by
  norm_num [d676,d675,d332]
theorem d94:1 ≤ d92:= by
  norm_num [d92,d365,d676,d364,d675]
theorem d93:(2:ℚ) ≤ 1 + 15 * (d92 - 1):= by
  norm_num [d92,d365,d676,d364,d675]
theorem d191 (m:ℕ):0 < divisor m:= d624 _ _
theorem d159 (x:ℚ) (hx:1 ≤ x):0 < d153 x:= by
  have hxpos:0 < x:= by linarith
  unfold d153
  positivity
theorem d175 (m:ℕ) (hm:1 ≤ m):
    divisor m =
      (((7 * m - 1).factorial:ℕ):ℚ) * (((2 * m - 1).factorial:ℕ):ℚ) /
        ((((5 * m).factorial:ℕ):ℚ) * (((4 * m - 1).factorial:ℕ):ℚ)):= by
  have hf:(4 * m - 1) / 2 = 2 * m - 1:= by omega
  have hn:5 * m + (2 * m - 1) = 7 * m - 1:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d176:divisor 1 = 1:= by
  norm_num [divisor,d618,d249,d247,Nat.factorial]
theorem d194 (k:ℕ):
    divisor (k + 2) = divisor (k + 1) * ratio ((k:ℚ) + 1):= by
  rw [d175 (k + 2) (by omega),d175 (k + 1) (by omega)]
  have hn:7 * (k + 2) - 1 = (7 * (k + 1) - 1) + 7:= by omega
  have hf:2 * (k + 2) - 1 = (2 * (k + 1) - 1) + 2:= by omega
  have hu:5 * (k + 2) = (5 * (k + 1)) + 5:= by omega
  have hv:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hn1:(7 * (k + 1) - 1) + 1 = 7 * (k + 1):= by omega
  have hf1:(2 * (k + 1) - 1) + 1 = 2 * (k + 1):= by omega
  have hv1:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  rw [hn,hf,hu,hv,
    d256 (7 * (k + 1) - 1) 7,
    d256 (2 * (k + 1) - 1) 2,
    d256 (5 * (k + 1)) 5,
    d256 (4 * (k + 1) - 1) 4,
    hn1,hf1,hv1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d193 (m:ℕ) (hm:1 ≤ m):
    divisor (m + 1) = divisor m * ratio (m:ℚ):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  simpa only [Nat.cast_add,Nat.cast_one] using d194 k
theorem d177 (m:ℕ) (hm:1 ≤ m):
    divisor m ≤ d618 (5 * m - 1) (4 * m):= by
  have ho:2 * (2 * m - 1) + 1 = 4 * m - 1:= by omega
  have he:2 * (2 * m - 1) + 2 = 4 * m:= by omega
  simpa only [divisor,ho,he] using
    d620 (5 * m) (2 * m - 1) (by omega)
end Math.B699.N23
namespace Math.B699.N23
theorem d642 (x:ℚ) (hx:0 ≤ x):
    823543 * d153 (x + 1) * (x + 1 + 1) ^ 2 ≤
      200000 * d420 (x + 1) * (x + 1 + 2) ^ 2:= by
  apply sub_nonneg.mp
  calc
    0 ≤ 280 * (34743116160 + x * (311831874288 + x * (1182975546528 + x * (2545550033552 + x * (3476878706540 + x * (3169740079477 + x * (1961292435907 + x * (815487285193 + x * (218446881625 + x * (34080394250 + x * (2352980000))))))))))):= by positivity
    _ = 200000 * d420 (x + 1) * (x + 1 + 2) ^ 2 -
        823543 * d153 (x + 1) * (x + 1 + 1) ^ 2:= by
      unfold d420 d153
      ring
theorem d366 (x:ℚ) (hx:0 ≤ x):
    125753077556736983843483347507 * d153 (x + 44) ≤
      31250000000000000000000000000 * d420 (x + 44):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 40 * (888990068964266031222412587094676826041752320 + x * (1049907701632704461760931593102015037856855496 + x * (172804445017786172780861565916462523721247850 + x * (13184792740869286998683247713790279231268815 + x * (583821996052614144233518347071584266586965 + x * (16260558498122644149413365137112662146499 + x * (290787678779857519193466249948595121625 + x * (3256172179982886255755021529086472750 + x * (20859812833036759413698386468930000 + x * (58510323865260323130333049860000)))))))))):= by positivity
    _ = 31250000000000000000000000000 * d420 (x + 44) -
        125753077556736983843483347507 * d153 (x + 44):= by
      unfold d420 d153
      ring
end Math.B699.N23
namespace Math.B699.N23
theorem d613 (x:ℚ) (hx:1 ≤ x):
    d332 * ((x + 1) / (x + 2)) ^ 2 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x hx
  have hmp:x + 2 ≠ 0:= ne_of_gt (by linarith:0 < x + 2)
  have hcert:= d642 (x - 1) (sub_nonneg.mpr hx)
  have hs:x - 1 + 1 = x:= by ring
  simp only [hs] at hcert
  apply sub_nonneg.mp
  have hid:ratio x - d332 * ((x + 1) / (x + 2)) ^ 2 =
      (200000 * d420 x * (x + 2) ^ 2 -
        823543 * d153 x * (x + 1) ^ 2) /
      (200000 * d153 x * (x + 2) ^ 2):= by
    unfold ratio d332
    field_simp [ne_of_gt hden,hmp]
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d192 (m:ℕ) (hm:1 ≤ m):
    divisor m * (d332 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      divisor (m + 1):= by
  rw [d193 m hm]
  exact mul_le_mul_of_nonneg_left
    (d613 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
theorem d610 (x:ℚ) (hx:44 ≤ x):d365 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x (by linarith)
  have hcert:= d366 (x - 44) (sub_nonneg.mpr hx)
  have hs:x - 44 + 44 = x:= by ring
  simp only [hs] at hcert
  have hmid:d365 =
      (125753077556736983843483347507:ℚ) / 31250000000000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,ratio]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  simpa only [mul_comm (d420 x) (31250000000000000000000000000:ℚ)] using hcert
theorem d179 (m:ℕ) (hm:44 ≤ m):
    divisor m * d365 ≤ divisor (m + 1):= by
  rw [d193 m (by omega)]
  exact mul_le_mul_of_nonneg_left
    (d610 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
end Math.B699.N23
namespace Math.B699.N23
open Math.B699.N17 Math.B699.N79
open Math.B699.N62
def d397 (m:ℕ):ℚ:= divisor m / d676 ^ m
theorem d411 (m:ℕ):0 < d397 m:=
  div_pos (d191 m) (pow_pos d679 m)
theorem d413 (m:ℕ) (hm:1 ≤ m):
    d397 m * (1 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      d397 (m + 1):= by
  have hcoef:= mul_le_mul_of_nonneg_right d678
    (sq_nonneg ((((m:ℚ) + 1) / ((m:ℚ) + 2))))
  have hstep:divisor m *
      (d676 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤ divisor (m + 1):=
    (mul_le_mul_of_nonneg_left hcoef (d191 m).le).trans (d192 m hm)
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ m ≠ 0:= pow_ne_zero _ ht
  have hd:(m:ℚ) + 2 ≠ 0:= by positivity
  calc
    _ = (divisor m * (d676 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2)) /
        d676 ^ (m + 1):= by
      unfold d397
      rw [pow_succ d676 m]
      field_simp [ht,hp,hd]
      <;> ring
    _ ≤ divisor (m + 1) / d676 ^ (m + 1):=
      div_le_div_of_nonneg_right hstep (pow_pos d679 _).le
    _ = d397 (m + 1):= rfl
theorem d405 (m:ℕ) (hm:44 ≤ m):
    d397 m * d92 ≤ d397 (m + 1):= by
  have ht:d676 ≠ 0:= ne_of_gt d679
  have hp:d676 ^ m ≠ 0:= pow_ne_zero _ ht
  calc
    _ = (divisor m * d365) / d676 ^ (m + 1):= by
      unfold d397 d92
      rw [pow_succ d676 m]
      field_simp [ht,hp]
      <;> ring
    _ ≤ divisor (m + 1) / d676 ^ (m + 1):=
      div_le_div_of_nonneg_right (d179 m hm) (pow_pos d679 _).le
    _ = d397 (m + 1):= rfl
theorem d286:
    1 ≤ (d397 1 * ((1:ℚ) + 1) ^ 2 / ((44:ℚ) + 1) ^ 2) * (2:ℚ) ^ 11:= by
  rw [d397,d176]
  norm_num [d676,d675]
theorem d402:1 ≤ d397 44 * (2:ℚ) ^ 11:= by
  have h:= d361 (F:= d397) (R:= 1) (k0:= 1)
    (by norm_num) (fun m hm => d413 m hm) 43
  have htel:d397 1 * ((1:ℚ) + 1) ^ 2 / ((44:ℚ) + 1) ^ 2 ≤ d397 44:= by
    simpa only [one_pow,mul_one,Nat.cast_one,Nat.cast_ofNat,
      show (1:ℕ) + 43 = 44 by decide] using h
  exact d286.trans (mul_le_mul_of_nonneg_right htel (by positivity))
theorem d403 (m:ℕ) (hm:224 ≤ m):1 < d397 m:= by
  have hn:15 * (11 + 1) ≤ m - 44:= by omega
  have h:= d673 (F:= d397) (R:= d92)
    (K:= 44) (T:= 11) (B:= 15) (n:= m - 44)
    d94 (d411 44).le
    (fun k hk => d405 k hk)
    d402 d93 hn
  have hindex:44 + (m - 44) = m:= by omega
  simpa only [hindex] using h
theorem d178 (m:ℕ) (hm:224 ≤ m):d675 ^ (5 * m) < divisor m:= by
  have h:= d403 m hm
  change 1 < divisor m / d676 ^ m at h
  have hmul:= (lt_div_iff₀ (pow_pos d679 m)).mp h
  simpa only [one_mul,d676,← pow_mul] using hmul
theorem d625 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:224 ≤ m):
    (1302991 / 1000000:ℚ) ^ (5 * m) <
      d618 (5 * m - delta) (4 * m + delta - 1):= by
  rcases hdelta with rfl | rfl
  · simpa only [d675,divisor,Nat.sub_zero,Nat.add_zero] using d178 m hm
  · have h:= (d178 m hm).trans_le (d177 m (by omega))
    simpa only [d675,Nat.add_sub_cancel] using h
theorem d499 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:224 ≤ m):
    (1302991 / 1000000:ℚ) ^ (5 * m) <
      (qContent (5 * m - delta) (4 * m + delta - 1) (5 * m - delta):ℚ):= by
  exact (d625 delta m hdelta hm).trans_le
    (d622 (5 * m - delta) (4 * m + delta - 1))
end Math.B699.N23
namespace Math.B699.N43
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N64
def d147:ℚ:= (1302991 / 1000000:ℚ) ^ 5
noncomputable def qEval (m:ℕ) (row:Bool):ℚ:=
  actualQ 9 5 (rowDelta row) m (1 / 49)
noncomputable def eEval (m:ℕ) (row:Bool):ℚ:=
  actualE 9 5 (rowDelta row) m (1 / 49)
noncomputable def content (m:ℕ) (row:Bool):ℚ:=
  (qContent (5 * m - rowDelta row) (4 * m + rowDelta row - 1)
    (5 * m - rowDelta row):ℚ)
def qRow (m:ℕ) (row:Bool):ℤ:= d16 (5 * m) (4 * m - 1) 1 49 row
def rowError (m:ℕ) (row:Bool):ℤ:=
  (49:ℤ) ^ (9 * m) * d15 (5 * m) (4 * m - 1) 1 49 row -
    (48:ℤ) ^ (9 * m) * qRow m row
theorem d148:0 < d147:= by norm_num [d147]
theorem d149 (m:ℕ) (hm:224 ≤ m) (row:Bool):
    d147 ^ m ≤ content m row:= by
  have h:= Math.B699.N23.d499
    (rowDelta row) m (d644 row) hm
  simpa only [d147,content,← pow_mul] using le_of_lt h
theorem d568 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (qRow m row:ℚ) =
      (49:ℚ) ^ (5 * m - rowDelta row) * qEval m row:= by
  simpa only [content,qRow,qEval] using
    d43 m hm row
theorem d234 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (rowError m row:ℚ) =
      (49:ℚ) ^ (4 * m + rowDelta row - 1) * eEval m row:= by
  simpa only [content,rowError,qRow,eEval,one_pow,mul_one] using
    d53 m hm row
theorem d42 (m:ℕ) (hm:224 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 ≤ BQ) (hQ:|qEval m row| ≤ BQ ^ m):
    d147 ^ m * |(qRow m row:ℚ)| ≤ ((49:ℚ) ^ 5 * BQ) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((49:ℚ) ^ (5 * m - rowDelta row))
    (qRow m row) (qEval m row) (BQ ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d568 m (by omega) row) hQ
  calc
    _ ≤ (49:ℚ) ^ (5 * m - rowDelta row) * BQ ^ m:= h
    _ ≤ (49:ℚ) ^ (5 * m) * BQ ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 49) (Nat.sub_le _ _))
        (pow_nonneg hBQ m)
    _ = ((49:ℚ) ^ 5 * BQ) ^ m:= by rw [mul_pow,← pow_mul]
theorem d23 (m:ℕ) (hm:224 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 ≤ BE) (hE:|eEval m row| ≤ BE ^ m):
    d147 ^ m * |(rowError m row:ℚ)| ≤ ((49:ℚ) ^ 4 * BE) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((49:ℚ) ^ (4 * m + rowDelta row - 1))
    (rowError m row) (eEval m row) (BE ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (by positivity) (d234 m (by omega) row) hE
  have hexp:4 * m + rowDelta row - 1 ≤ 4 * m:= by
    rcases d644 row with hr | hr <;> rw [hr] <;> omega
  calc
    _ ≤ (49:ℚ) ^ (4 * m + rowDelta row - 1) * BE ^ m:= h
    _ ≤ (49:ℚ) ^ (4 * m) * BE ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 49) hexp) (pow_nonneg hBE m)
    _ = ((49:ℚ) ^ 4 * BE) ^ m:= by rw [mul_pow,← pow_mul]
theorem d35 (m e f A C:ℕ)
    (hm:1 ≤ m) (he:18 * m ≤ e) (hf:36 * m ≤ f) (hC:1 ≤ C)
    (hgap:|(7:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    ∃ row:Bool,(49:ℤ) ^ (9 * m) ≤
      (3:ℤ) ^ (9 * m) * 24 * |qRow m row| +
        |rowError m row| * |(2:ℤ) ^ (f - 36 * m) * (C:ℤ)|:= by
  have hp:(49:ℕ) ^ (9 * m) = (7:ℕ) ^ (18 * m):= by
    calc
      _ = ((7:ℕ) ^ 2) ^ (9 * m):= by norm_num
      _ = (7:ℕ) ^ (18 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hq:(16:ℕ) ^ (9 * m) = (2:ℕ) ^ (36 * m):= by
    calc
      _ = ((2:ℕ) ^ 4) ^ (9 * m):= by norm_num
      _ = (2:ℕ) ^ (36 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hPnat:(49:ℕ) ^ (9 * m) * (7 ^ (e - 18 * m) * A) = 7 ^ e * A:= by
    rw [hp]
    exact Math.B699.N19.d244 7 e (18 * m) A he
  have hQnat:(16:ℕ) ^ (9 * m) * (2 ^ (f - 36 * m) * C) = 2 ^ f * C:= by
    rw [hq]
    exact Math.B699.N19.d244 2 f (36 * m) C hf
  have hPint:(49:ℤ) ^ (9 * m) * ((7:ℤ) ^ (e - 18 * m) * (A:ℤ)) =
      (7:ℤ) ^ e * (A:ℤ):= by exact_mod_cast hPnat
  have hQint:(16:ℤ) ^ (9 * m) * ((2:ℤ) ^ (f - 36 * m) * (C:ℤ)) =
      (2:ℤ) ^ f * (C:ℤ):= by exact_mod_cast hQnat
  have hgap':|(49:ℤ) ^ (9 * m) * ((7:ℤ) ^ (e - 18 * m) * (A:ℤ)) -
      (16:ℤ) ^ (9 * m) * ((2:ℤ) ^ (f - 36 * m) * (C:ℤ))| ≤ 24:= by
    rw [hPint,hQint]
    exact hgap
  have hV:(2:ℤ) ^ (f - 36 * m) * (C:ℤ) ≠ 0:= by
    apply mul_ne_zero (pow_ne_zero _ (by decide:(2:ℤ) ≠ 0))
    exact_mod_cast (by omega:C ≠ 0)
  obtain ⟨row,_hne,hlower⟩:= d21
    (5 * m) (4 * m - 1) (by omega) 1 49
    (r:= (49:ℤ) ^ (9 * m)) (s:= (16:ℤ) ^ (9 * m))
    (a:= 1) (b:= (3:ℤ) ^ (9 * m))
    (U:= (7:ℤ) ^ (e - 18 * m) * (A:ℤ))
    (V:= (2:ℤ) ^ (f - 36 * m) * (C:ℤ)) (D:= 24)
    (by decide) (by decide) (pow_nonneg (by decide) _)
    (by decide) (pow_pos (by decide) _) hV hgap'
  have hsb:(16:ℤ) ^ (9 * m) * (3:ℤ) ^ (9 * m) = (48:ℤ) ^ (9 * m):= by
    rw [← mul_pow]
    norm_num
  exact ⟨row,by simpa only [qRow,rowError,mul_one,hsb] using hlower⟩
end Math.B699.N43
namespace Math.B699.N43
open Math.B699.N39
def d510:ℚ:= (49:ℚ) ^ 9 * d147
def d501 (BQ:ℚ):ℚ:= (3:ℚ) ^ 9 * (49:ℚ) ^ 5 * BQ
def qRate (BQ:ℚ):ℚ:= d510 / d501 BQ
def d704:ℚ:= ((49:ℚ) * 16) ^ 9 * d147
def d703 (BE:ℚ):ℚ:= (49:ℚ) ^ 4 * BE
def wRate (BE:ℚ):ℚ:= d704 / d703 BE
theorem d45 (m:ℕ) (hm:224 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 < BQ) (hQ:|qEval m row| ≤ BQ ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m):
    2 * ((3:ℚ) ^ (9 * m) * 24 * |(qRow m row:ℚ)|) < (49:ℚ) ^ (9 * m):= by
  have hden:0 < d501 BQ:= by unfold d501; positivity
  have hnum:(48:ℚ) * d501 BQ ^ m < d510 ^ m:= by
    calc
      _ < qRate BQ ^ m * d501 BQ ^ m:=
        mul_lt_mul_of_pos_right hA (pow_pos hden m)
      _ = d510 ^ m:= d612 d510 (d501 BQ) (ne_of_gt hden) m
  have hsmall:((48:ℚ) * 3 ^ (9 * m)) * ((49:ℚ) ^ 5 * BQ) ^ m <
      (49:ℚ) ^ (9 * m) * d147 ^ m:= by
    calc
      _ = (48:ℚ) * d501 BQ ^ m:= by
        simp only [d501,mul_pow,← pow_mul]
        ring
      _ < d510 ^ m:= hnum
      _ = (49:ℚ) ^ (9 * m) * d147 ^ m:= by
        simp only [d510,mul_pow,← pow_mul]
  have h:= d705 (d147 ^ m) ((49:ℚ) ^ (9 * m))
    ((48:ℚ) * 3 ^ (9 * m)) |(qRow m row:ℚ)| (((49:ℚ) ^ 5 * BQ) ^ m)
    (pow_pos d148 m) (by positivity)
    (d42 m hm row BQ (le_of_lt hBQ) hQ) hsmall
  nlinarith [h]
theorem d27 (m:ℕ) (hm:224 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 < BE) (hE:|eEval m row| ≤ BE ^ m)
    (V Nq:ℕ) (hNV:(16:ℚ) ^ (9 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    2 * (|(rowError m row:ℚ)| * (V:ℚ)) < (49:ℚ) ^ (9 * m):= by
  have hden:0 < d703 BE:= by unfold d703; positivity
  have hsmall:(2 * (V:ℚ)) * d703 BE ^ m <
      (49:ℚ) ^ (9 * m) * d147 ^ m:= by
    apply (Rat.mul_lt_mul_right (pow_pos (by norm_num:(0:ℚ) < 16) (9 * m))).mp
    calc
      (2 * (V:ℚ)) * d703 BE ^ m * (16:ℚ) ^ (9 * m) =
          (2 * (Nq:ℚ)) * d703 BE ^ m:= by rw [← hNV]; ring
      _ < wRate BE ^ m * d703 BE ^ m:=
        mul_lt_mul_of_pos_right hNsmall (pow_pos hden m)
      _ = d704 ^ m:= d612 d704 (d703 BE) (ne_of_gt hden) m
      _ = ((49:ℚ) ^ (9 * m) * d147 ^ m) * (16:ℚ) ^ (9 * m):= by
        simp only [d704,mul_pow,← pow_mul]
        ring
  have h:= d705 (d147 ^ m) ((49:ℚ) ^ (9 * m))
    (2 * (V:ℚ)) |(rowError m row:ℚ)| (d703 BE ^ m)
    (pow_pos d148 m) (by positivity)
    (d23 m hm row BE (le_of_lt hBE) hE) hsmall
  nlinarith [h]
theorem d36 (m:ℕ) (hm:224 ≤ m) (row:Bool)
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:|qEval m row| ≤ BQ ^ m) (hE:|eEval m row| ≤ BE ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m)
    (V Nq:ℕ) (hNV:(16:ℚ) ^ (9 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    (3:ℤ) ^ (9 * m) * 24 * |qRow m row| + |rowError m row| * (V:ℤ) <
      (49:ℤ) ^ (9 * m):= by
  have h:= d674
    ((3:ℚ) ^ (9 * m) * 24 * |(qRow m row:ℚ)|)
    (|(rowError m row:ℚ)| * (V:ℚ)) ((49:ℚ) ^ (9 * m))
    (d45 m hm row BQ hBQ hQ hA)
    (d27 m hm row BE hBE hE V Nq hNV hNsmall)
  exact_mod_cast h
end Math.B699.N43
namespace Math.B699.N43
open Math.B699.N6
theorem d239
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:∀ m:ℕ,224 ≤ m → ∀ row:Bool,|qEval m row| ≤ BQ ^ m)
    (hE:∀ m:ℕ,224 ≤ m → ∀ row:Bool,|eEval m row| ≤ BE ^ m)
    (hAone:1 ≤ qRate BQ) (hAbase:(48:ℚ) < qRate BQ ^ 285)
    (hW:(d654:ℚ) ≤ wRate BE)
    (hprevious:d654 ^ (d652 - 1) ≤ 4 * d653)
    (hrateP:7 ^ 18000 ≤ d654 ^ 940)
    (hbaseP:(7 ^ 18000) ^ d652 ≤ d653 ^ 940)
    (hlookP:4 ^ 940 * (7 ^ 18000) ^ (d652 + 1) ≤ d654 ^ (940 * d652))
    (hrateQ:2 ^ 36000 ≤ d654 ^ 670)
    (hbaseQ:(2 ^ 36000) ^ d652 ≤ d653 ^ 670)
    (hlookQ:4 ^ 670 * (2 ^ 36000) ^ (d652 + 1) ≤ d654 ^ (670 * d652))
    (Y e f A C:ℕ) (hY:d653 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 7 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(7:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 60 ≤ A ^ 1000 ∨ Y ^ 330 ≤ C ^ 1000:= by
  by_cases hP:Y ^ 60 ≤ A ^ 1000
  · exact Or.inl hP
  by_cases hQcofactor:Y ^ 330 ≤ C ^ 1000
  · exact Or.inr hQcofactor
  exfalso
  have hsmallP:A ^ 1000 < Y ^ 60:= Nat.lt_of_not_ge hP
  have hsmallQ:C ^ 1000 < Y ^ 330:= Nat.lt_of_not_ge hQcofactor
  let m:= d651 Y
  obtain ⟨he,hf⟩:= d246 Y e f A C hY hprevious
    hrateP hbaseP hlookP hrateQ hbaseQ hlookQ hwindowP hwindowQ hsmallP hsmallQ
  change 18 * m < e at he
  change 36 * m < f at hf
  have hm:224 ≤ m:= d331 Y hY hprevious
  have hmM:285 ≤ m:= d330 Y hY hprevious
  have hAm:(48:ℚ) < qRate BQ ^ m:=
    lt_of_lt_of_le hAbase (pow_le_pow_right₀ hAone hmM)
  have hthreshold:(4:ℚ) * (Y:ℚ) < (d654:ℚ) ^ m:= by
    have h:= d345 d654 Y d655
    change 4 * Y < d654 ^ m at h
    exact_mod_cast h
  have hWm:(4:ℚ) * (Y:ℚ) < wRate BE ^ m:=
    lt_of_lt_of_le hthreshold (pow_le_pow_left₀ (Nat.cast_nonneg d654) hW m)
  let V:ℕ:= 2 ^ (f - 36 * m) * C
  let Nq:ℕ:= 2 ^ f * C
  have hNVnat:(16:ℕ) ^ (9 * m) * V = Nq:= by
    have hpow:(16:ℕ) ^ (9 * m) = (2:ℕ) ^ (36 * m):= by
      calc
        _ = ((2:ℕ) ^ 4) ^ (9 * m):= by norm_num
        _ = (2:ℕ) ^ (36 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
    dsimp only [V,Nq]
    rw [hpow]
    exact Math.B699.N19.d244 2 f (36 * m) C (Nat.le_of_lt hf)
  have hNV:(16:ℚ) ^ (9 * m) * (V:ℚ) = (Nq:ℚ):= by exact_mod_cast hNVnat
  have hNsmall:2 * (Nq:ℚ) < wRate BE ^ m:= by
    have hN:(Nq:ℚ) ≤ 2 * (Y:ℚ):= by exact_mod_cast hupperQ
    linarith
  obtain ⟨row,hlower⟩:= d35 m e f A C
    (by omega) (Nat.le_of_lt he) (Nat.le_of_lt hf) hC hgap
  have hVcast:(2:ℤ) ^ (f - 36 * m) * (C:ℤ) = (V:ℤ):= by
    dsimp only [V]
    simp only [Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have hVabs:|(2:ℤ) ^ (f - 36 * m) * (C:ℤ)| = (V:ℤ):= by
    rw [hVcast,abs_of_nonneg (Int.natCast_nonneg V)]
  have hlow:(49:ℤ) ^ (9 * m) ≤
      (3:ℤ) ^ (9 * m) * 24 * |qRow m row| + |rowError m row| * (V:ℤ):= by
    simpa only [hVabs] using hlower
  have hstrict:= d36 m hm row BQ BE hBQ hBE
    (hQ m hm row) (hE m hm row) hAm V Nq hNV hNsmall
  exact (not_lt_of_ge hlow) hstrict
end Math.B699.N43
namespace Math.B699.N16
def d427 (m:ℚ):ℚ:=
  (14 * m + 1) * (14 * m + 2) * (14 * m + 3) * (14 * m + 4) * (14 * m + 5) * (14 * m + 6) * (14 * m + 7) * (14 * m + 8) * (14 * m + 9) * (14 * m + 10) * (14 * m + 11) * (14 * m + 12) * (14 * m + 13)
def d158 (m:ℚ):ℚ:=
  (5 * m + 1) * (5 * m + 2) * (5 * m + 3) * (5 * m + 4) * (5 * m + 1) * (5 * m + 2) * (5 * m + 3) * (5 * m + 4) * (4 * m + 1) * (4 * m + 2) * (4 * m + 3)
def d603 (m:ℚ):ℚ:=
  14 * d427 m /
    (4 * 5 ^ 2 * m * (m + 1) * d158 m)
theorem d104 (x:ℚ) (hx:0 ≤ x):
    14 * 9765625 * (x + 3) * d427 (x + 1) ≤
      43406276662336 * 4 * 5 ^ 2 * (x + 2) ^ 3 * d158 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 156800 * (98562781215544167360 + x * (789346936801347608088 + x * (2890477402203689589150 + x * (6399635854652157487167 + x * (9541482199828211005548 + x * (10092262381016943798944 + x * (7765448394674013829828 + x * (4379592135435513341625 + x * (1796862337914711422250 + x * (523028549778973297500 + x * (102526656268974840000 + x * (12152526579556562500 + x * (658696971261875000))))))))))))):= by positivity
    _ = 43406276662336 * 4 * 5 ^ 2 * (x + 2) ^ 3 * d158 (x + 1) -
        14 * 9765625 * (x + 3) * d427 (x + 1):= by
      unfold d427 d158
      ring
theorem d608 (m:ℚ) (hm:1 ≤ m):
    d603 m ≤ beta 9 5 * (m + 1) ^ 2 / (m * (m + 2)):= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hcert:= d104 (m - 1) (sub_nonneg.mpr hm)
  have hs₁:m - 1 + 1 = m:= by ring
  have hs₂:m - 1 + 2 = m + 1:= by ring
  have hs₃:m - 1 + 3 = m + 2:= by ring
  simp only [hs₁,hs₂,hs₃] at hcert
  have hW:0 < d158 m:= by
    unfold d158
    positivity
  have hbeta:beta 9 5 = (43406276662336:ℚ) / 9765625:= by norm_num [beta]
  rw [hbeta]
  exact d609 (by norm_num) (by norm_num) (by norm_num)
    hmpos hW hcert
theorem d279 (k:ℕ):
    d254 9 5 0 (k + 2) =
      d254 9 5 0 (k + 1) * d603 ((k:ℚ) + 1):= by
  change (((14 * (k + 2)).factorial:ℕ):ℚ) /
      (((((5 * (k + 2)).factorial:ℕ):ℚ) ^ 2) *
        (((4 * (k + 2) - 1).factorial:ℕ):ℚ)) =
    (((14 * (k + 1)).factorial:ℕ):ℚ) /
      (((((5 * (k + 1)).factorial:ℕ):ℚ) ^ 2) *
        (((4 * (k + 1) - 1).factorial:ℕ):ℚ)) * d603 ((k:ℚ) + 1)
  have ha:14 * (k + 2) = 14 * (k + 1) + 14:= by omega
  have hd:5 * (k + 2) = 5 * (k + 1) + 5:= by omega
  have hb:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hp:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  rw [ha,hd,hb,d256 (14 * (k + 1)) 14,
    d256 (5 * (k + 1)) 5,
    d256 (4 * (k + 1) - 1) 4,hp]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d603 d427 d158
  field_simp
  <;> ring
theorem d274 (m:ℕ) (hm:1 ≤ m):
    d254 9 5 0 (m + 1) ≤ d254 9 5 0 m *
      (beta 9 5 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  rw [d279]
  have hk:0 ≤ (k:ℚ):= Nat.cast_nonneg k
  have hratio:= d608 ((k:ℚ) + 1) (by linarith)
  have hmul:= mul_le_mul_of_nonneg_left hratio (d255 9 5 0 (k + 1)).le
  simpa only [Nat.cast_add,Nat.cast_one] using hmul
theorem d269 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 9 5 delta (m + 1) ≤ d254 9 5 delta m *
      (beta 9 5 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  rcases hdelta with rfl | rfl
  · exact d274 m hm
  · rw [d259 9 5 (m + 1) (by norm_num) (by norm_num) (by omega),
      d259 9 5 m (by norm_num) (by norm_num) (by omega)]
    have hmul:= mul_le_mul_of_nonneg_left (d274 m hm)
      (show (0:ℚ) ≤ (5:ℚ) ^ 2 / ((14:ℚ) * (4:ℚ)) by norm_num)
    convert hmul using 1 <;> norm_num [mul_assoc] <;> rfl
theorem d284 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 9 5 delta m <
      (2 * d254 9 5 delta 1 / beta 9 5) * beta 9 5 ^ m:= by
  exact d672 (by norm_num [beta]) (d255 9 5 delta 1)
    (fun n hn => d269 delta n hdelta hn) hm
end Math.B699.N16
namespace Math.B699.N43
open Math.B699.N64 Math.B699.N58
open Math.B699.N65 Math.B699.N18 Math.B699.N66
open Math.B699.N16
def qLambda:ℚ:= 19015678853391498507418691 / 79228162514264337593543950336
def eLambda:ℚ:= 18567076935738840000672813 / 19807040628566084398385987584
def qBase:ℚ:= beta 9 5 * qLambda
def eBase:ℚ:= beta 9 5 * eLambda
theorem d309:0 < qLambda ∧ 0 < eLambda ∧ 0 < qBase ∧ 0 < eBase:= by
  norm_num [qLambda,eLambda,qBase,eBase,beta]
theorem d319 (F K beta lam weight:ℚ) (m:ℕ)
    (hm:1 ≤ m) (hbeta:0 ≤ beta) (hlam:0 ≤ lam) (hweight:0 ≤ weight)
    (hF:F ≤ K * beta ^ m) (hcap:K * weight ≤ lam):
    F * (lam ^ (m - 1) * weight) ≤ (beta * lam) ^ m:= by
  calc
    _ ≤ (K * beta ^ m) * (lam ^ (m - 1) * weight):=
      mul_le_mul_of_nonneg_right hF (mul_nonneg (pow_nonneg hlam _) hweight)
    _ = (beta ^ m * lam ^ (m - 1)) * (K * weight):= by ring
    _ ≤ (beta ^ m * lam ^ (m - 1)) * lam:=
      mul_le_mul_of_nonneg_left hcap (mul_nonneg (pow_nonneg hbeta _) (pow_nonneg hlam _))
    _ = (beta * lam) ^ m:= by
      simp only [mul_pow]
      rw [mul_assoc,← pow_succ,Nat.sub_add_cancel hm]
theorem d46 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (qWeight 9 5 delta (1 / 49)) (qCore 9 5 (1 / 49)))
    (hcap:2 * |actualQ 9 5 delta 1 (1 / 49)| ≤ beta 9 5 * lam):
    |actualQ 9 5 delta m (1 / 49)| ≤ (beta 9 5 * lam) ^ m:= by
  have hd:delta ≤ 5:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 9 5:= by norm_num [beta]
  have hw:0 ≤ moment (qWeight 9 5 delta (1 / 49)):=
    d77 (d146 9 5 delta (1 / 49) (by norm_num))
  have heq:(2 * d254 9 5 delta 1 / beta 9 5) *
      moment (qWeight 9 5 delta (1 / 49)) =
      2 * |actualQ 9 5 delta 1 (1 / 49)| / beta 9 5:= by
    rw [d17 9 5 delta (1 / 49) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 9 5 delta 1 / beta 9 5) *
      moment (qWeight 9 5 delta (1 / 49)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 9 5)] using hcap)
  have hsource:= d44 9 5 delta m (1 / 49) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 9 5 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d284 delta m hdelta hm)) hcap')
theorem d28 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (eWeight 9 5 delta (1 / 49)) (eCore 9 5 (1 / 49)))
    (hcap:2 * |actualE 9 5 delta 1 (1 / 49)| ≤ beta 9 5 * lam):
    |actualE 9 5 delta m (1 / 49)| ≤ (beta 9 5 * lam) ^ m:= by
  have hd:delta ≤ 5:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 9 5:= by norm_num [beta]
  have hw:0 ≤ moment (eWeight 9 5 delta (1 / 49)):=
    d77 (d142 9 5 delta (1 / 49) (by norm_num))
  have heq:(2 * d254 9 5 delta 1 / beta 9 5) *
      moment (eWeight 9 5 delta (1 / 49)) =
      2 * |actualE 9 5 delta 1 (1 / 49)| / beta 9 5:= by
    rw [d14 9 5 delta (1 / 49) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 9 5 delta 1 / beta 9 5) *
      moment (eWeight 9 5 delta (1 / 49)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 9 5)] using hcap)
  have hsource:= d26 9 5 delta m (1 / 49) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 9 5 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d284 delta m hdelta hm)) hcap')
theorem d671
    (qt:∀ row:Bool,d1 qLambda (qWeight 9 5 (rowDelta row) (1 / 49))
      (qCore 9 5 (1 / 49)))
    (et:∀ row:Bool,d1 eLambda (eWeight 9 5 (rowDelta row) (1 / 49))
      (eCore 9 5 (1 / 49)))
    (qc:∀ row:Bool,2 * |actualQ 9 5 (rowDelta row) 1 (1 / 49)| ≤ qBase)
    (ec:∀ row:Bool,2 * |actualE 9 5 (rowDelta row) 1 (1 / 49)| ≤ eBase):
    (∀ m:ℕ,224 ≤ m → ∀ row:Bool,|qEval m row| ≤ qBase ^ m) ∧
      (∀ m:ℕ,224 ≤ m → ∀ row:Bool,|eEval m row| ≤ eBase ^ m):= by
  constructor
  · intro m hm row
    exact d46 (rowDelta row) m (d644 row) (by omega)
      qLambda d309.1 (qt row) (qc row)
  · intro m hm row
    exact d28 (rowDelta row) m (d644 row) (by omega)
      eLambda d309.2.1 (et row) (ec row)
end Math.B699.N43
namespace Math.B699.N43
open Math.B699.N64 Math.B699.N62
open Math.B699.N16
theorem d311 (row:Bool):
    2 * |actualQ 9 5 (rowDelta row) 1 (1 / 49)| ≤ qBase:= by
  cases row <;>
    norm_num [actualQ,rowDelta,qBase,beta,qLambda,d511,
      d118,d485,d505,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d310 (row:Bool):
    2 * |actualE 9 5 (rowDelta row) 1 (1 / 49)| ≤ eBase:= by
  cases row <;>
    norm_num [actualE,rowDelta,eBase,beta,eLambda,d209,
      d118,d204,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d312:1 ≤ qRate qBase:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda]
theorem d313:(d654:ℚ) ≤ wRate eBase:= by
  norm_num [d654,wRate,d704,d703,d147,eBase,beta,eLambda]
end Math.B699.N43
namespace Math.B699.N43
open Math.B699.N65 Math.B699.N18
theorem d656
    (qt:∀ row:Bool,d1 qLambda (qWeight 9 5 (rowDelta row) (1 / 49))
      (qCore 9 5 (1 / 49)))
    (et:∀ row:Bool,d1 eLambda (eWeight 9 5 (rowDelta row) (1 / 49))
      (eCore 9 5 (1 / 49)))
    (hAbase:(48:ℚ) < qRate qBase ^ 285)
    (hprevious:d654 ^ (d652 - 1) ≤ 4 * d653)
    (hrateP:7 ^ 18000 ≤ d654 ^ 940)
    (hbaseP:(7 ^ 18000) ^ d652 ≤ d653 ^ 940)
    (hlookP:4 ^ 940 * (7 ^ 18000) ^ (d652 + 1) ≤ d654 ^ (940 * d652))
    (hrateQ:2 ^ 36000 ≤ d654 ^ 670)
    (hbaseQ:(2 ^ 36000) ^ d652 ≤ d653 ^ 670)
    (hlookQ:4 ^ 670 * (2 ^ 36000) ^ (d652 + 1) ≤ d654 ^ (670 * d652))
    (Y e f A C:ℕ) (hY:d653 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 7 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(7:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 60 ≤ A ^ 1000 ∨ Y ^ 330 ≤ C ^ 1000:= by
  obtain ⟨hQ,hE⟩:= d671 qt et
    d311 d310
  exact d239 qBase eBase
    d309.2.2.1 d309.2.2.2 hQ hE
    d312 hAbase d313
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N43
namespace Math.B699.N40
open Math.B699.N43
open Math.B699.N65 Math.B699.N18
open Math.B699.N16
theorem d48:qRate qBase = d585:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda,
    d585,d584,d583]
theorem d51:(48:ℚ) < qRate qBase ^ 285:= by
  rw [d48]
  exact d589
theorem d39:
    (48:ℚ) < qRate qBase ^ 285 ∧
    d654 ^ (d652 - 1) ≤ 4 * d653 ∧
    (7:ℕ) ^ 18000 ≤ d654 ^ 940 ∧
    ((7:ℕ) ^ 18000) ^ d652 ≤ d653 ^ 940 ∧
    (4:ℕ) ^ 940 * (7 ^ 18000) ^ (d652 + 1) ≤ d654 ^ (940 * d652) ∧
    (2:ℕ) ^ 36000 ≤ d654 ^ 670 ∧
    ((2:ℕ) ^ 36000) ^ d652 ≤ d653 ^ 670 ∧
    (4:ℕ) ^ 670 * (2 ^ 36000) ^ (d652 + 1) ≤ d654 ^ (670 * d652):= by
  have h:= And.intro d51
    (And.intro Math.B699.N42.d468
      (And.intro Math.B699.N42.p_rate
        (And.intro Math.B699.N42.p_base
          (And.intro Math.B699.N42.d457
            (And.intro Math.B699.N42.q_rate
              (And.intro Math.B699.N42.q_base
                Math.B699.N42.d573))))))
  simpa only [d654,Math.B699.N42.d99,
    d652,d653] using h
theorem d657
    (qt:∀ row:Bool,d1 qLambda (qWeight 9 5 (rowDelta row) (1 / 49))
      (qCore 9 5 (1 / 49)))
    (et:∀ row:Bool,d1 eLambda (eWeight 9 5 (rowDelta row) (1 / 49))
      (eCore 9 5 (1 / 49)))
    (Y e f A C:ℕ) (hY:d653 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 7 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(7:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 60 ≤ A ^ 1000 ∨ Y ^ 330 ≤ C ^ 1000:= by
  obtain ⟨hA,hprevious,hrateP,hbaseP,hlookP,hrateQ,hbaseQ,hlookQ⟩:=
    d39
  exact d656 qt et hA
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N40
namespace Math.B699.N41.N80
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
def qSeedC:ℕ:= 9
def qSeedD:ℕ:= 5
def qSeedZ:ℚ:= (1:ℚ) / 49
def qLam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def d519:ℚ[X]:= Math.B699.N18.qCore qSeedC qSeedD qSeedZ
noncomputable def d520:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 0 qSeedZ
noncomputable def d521:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 1 qSeedZ
def eSeedC:ℕ:= 9
def eSeedD:ℕ:= 5
def eSeedZ:ℚ:= (1:ℚ) / 49
def eLam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def d210:ℚ[X]:= Math.B699.N18.eCore eSeedC eSeedD eSeedZ
noncomputable def d211:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 0 eSeedZ
noncomputable def d212:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 1 eSeedZ
end Math.B699.N41.N80
namespace Math.B699.N41.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N69
namespace Math.B699.N41.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(5371458619015798035366223087479059:ℚ)/gapDen),
  (1,13,(75200420666221172495127123224706826:ℚ)/gapDen),
  (2,12,(488802734330437621218326300960594369:ℚ)/gapDen),
  (3,11,(1955210937321750484873305203842377476:ℚ)/gapDen),
  (4,10,(5289408222423761939598634669302455115:ℚ)/gapDen),
  (5,9,(10095766091819109588439106703456941718:ℚ)/gapDen),
  (6,8,(13902548258016995238493327843278770657:ℚ)/gapDen),
  (7,7,(13963817379845794534417128785869448888:ℚ)/gapDen),
  (8,6,(10242327799149667736243019691611181537:ℚ)/gapDen),
  (9,5,(5436316134211852198121096388934317718:ℚ)/gapDen),
  (10,4,(2042207474845120528300803317455231819:ℚ)/gapDen),
  (11,3,(521236984068029012487136274613167876:ℚ)/gapDen),
  (12,2,(84129390440815070990705565822720449:ℚ)/gapDen),
  (13,1,(7526147938798670594248493498908426:ℚ)/gapDen),
  (14,0,(278682840884341960113661799639315:ℚ)/gapDen)
]
end Math.B699.N41.N69
namespace Math.B699.N41.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N70
namespace Math.B699.N41.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(278682840884341960113661799639315:ℚ)/gapDen),
  (1,13,(3448486251578552047509111656955658:ℚ)/gapDen),
  (2,12,(19652207839997737491584889868622273:ℚ)/gapDen),
  (3,11,(68290426624834849624937350416459524:ℚ)/gapDen),
  (4,10,(161451498085455898153608805165669195:ℚ)/gapDen),
  (5,9,(274282707899809297112391070871402134:ℚ)/gapDen),
  (6,8,(344621725127062015472035039965401569:ℚ)/gapDen),
  (7,7,(324521010337560543130677980020254392:ℚ)/gapDen),
  (8,6,(229426527498551290768181576858128865:ℚ)/gapDen),
  (9,5,(120683627457196132394105737670506134:ℚ)/gapDen),
  (10,4,(46245476707801484335737366092028747:ℚ)/gapDen),
  (11,3,(12428552034054300569238018299684612:ℚ)/gapDen),
  (12,2,(2193678056417877008085063340235201:ℚ)/gapDen),
  (13,1,(225012665702620138466308337975050:ℚ)/gapDen),
  (14,0,(10027114565649810879569348339987:ℚ)/gapDen)
]
end Math.B699.N41.N70
namespace Math.B699.N41.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N69
namespace Math.B699.N41.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (9:ℚ) / 32
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N70
namespace Math.B699.N41.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N71
namespace Math.B699.N41.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(10027114565649810879569348339987:ℚ)/gapDen),
  (1,13,(119221338473216655775886511456010:ℚ)/gapDen),
  (2,12,(648721276412555484924705552832961:ℚ)/gapDen),
  (3,11,(2135174155749616326983904258320132:ℚ)/gapDen),
  (4,10,(4731463512462128897375200560913227:ℚ)/gapDen),
  (5,9,(7429763894617272912308521758570134:ℚ)/gapDen),
  (6,8,(8465158441769164017853875375100385:ℚ)/gapDen),
  (7,7,(7034408713931238954516089907619512:ℚ)/gapDen),
  (8,6,(4213646489301564275239889133949409:ℚ)/gapDen),
  (9,5,(1759934808828945459852280279545494:ℚ)/gapDen),
  (10,4,(477658774395334584047290781899595:ℚ)/gapDen),
  (11,3,(71750905039614227746221595191044:ℚ)/gapDen),
  (12,2,(3510884395277994577122272057793:ℚ)/gapDen),
  (13,1,(17460090349267977376023199498:ℚ)/gapDen),
  (14,0,(84783428578740262627245107475:ℚ)/gapDen)
]
end Math.B699.N41.N71
namespace Math.B699.N41.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N72
namespace Math.B699.N41.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(84783428578740262627245107475:ℚ)/gapDen),
  (1,13,(2356475909855459376186839809802:ℚ)/gapDen),
  (2,12,(33918090048858482761662887991745:ℚ)/gapDen),
  (3,11,(253952116279377677933931448919812:ℚ)/gapDen),
  (4,10,(1143955049275191055992312071822155:ℚ)/gapDen),
  (5,9,(3419020240924677096430108401153686:ℚ)/gapDen),
  (6,8,(7184029424312703726808426137309665:ℚ)/gapDen),
  (7,7,(10968305646217492042283661900293816:ℚ)/gapDen),
  (8,6,(12367126073867596696956719164084705:ℚ)/gapDen),
  (9,5,(10328309220642589292476083168032406:ℚ)/gapDen),
  (10,4,(6324038781190167934836033440291659:ℚ)/gapDen),
  (11,3,(2764229897371500019354046995785476:ℚ)/gapDen),
  (12,2,(817866530211014300130528831314369:ℚ)/gapDen),
  (13,1,(146969611154964939089981106306826:ℚ)/gapDen),
  (14,0,(12124476166345589195690018679059:ℚ)/gapDen)
]
end Math.B699.N41.N72
namespace Math.B699.N41.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (9:ℚ) / 32
def leafB:ℚ:= (37:ℚ) / 128
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N71
namespace Math.B699.N41.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (37:ℚ) / 128
def leafB:ℚ:= (19:ℚ) / 64
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N72
namespace Math.B699.N41.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N73
namespace Math.B699.N41.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(12124476166345589195690018679059:ℚ)/gapDen),
  (1,13,(215288776676584868039018571906826:ℚ)/gapDen),
  (2,12,(1737782430993829502773714331474369:ℚ)/gapDen),
  (3,11,(8472958872687735196871806065993476:ℚ)/gapDen),
  (4,10,(27944780740524857228118830074403659:ℚ)/gapDen),
  (5,9,(66088936314488856483343202262922902:ℚ)/gapDen),
  (6,8,(115788057870651365464852485762503137:ℚ)/gapDen),
  (7,7,(152899363281979675700734451300345528:ℚ)/gapDen),
  (8,6,(153118389295614375987020366998983137:ℚ)/gapDen),
  (9,5,(115846950462899084489117696045823638:ℚ)/gapDen),
  (10,4,(65243596245601759734677548357753675:ℚ)/gapDen),
  (11,3,(26543870619023163888535811426510596:ℚ)/gapDen),
  (12,2,(7379576921418212849115641679288769:ℚ)/gapDen),
  (13,1,(1255641135460966024970388793474826:ℚ)/gapDen),
  (14,0,(98701482245320295857053566839059:ℚ)/gapDen)
]
end Math.B699.N41.N73
namespace Math.B699.N41.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N74
namespace Math.B699.N41.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(98701482245320295857053566839059:ℚ)/gapDen),
  (1,13,(1886539215328556610112194504834826:ℚ)/gapDen),
  (2,12,(16152407630943912168346045124024769:ℚ)/gapDen),
  (3,11,(82502710510540313011628782894081796:ℚ)/gapDen),
  (4,10,(282199244163701345887876778277313355:ℚ)/gapDen),
  (5,9,(686604280477424827868440783060940438:ℚ)/gapDen),
  (6,8,(1229553368678075083136762454968160737:ℚ)/gapDen),
  (7,7,(1650836577829115928489875394574329528:ℚ)/gapDen),
  (8,6,(1673608371042525257756841986354631137:ℚ)/gapDen),
  (9,5,(1277219912295299477180901887970064022:ℚ)/gapDen),
  (10,4,(723344524365272762699866798384061259:ℚ)/gapDen),
  (11,3,(295164125393984016472305456029001476:ℚ)/gapDen),
  (12,2,(82119106899230726676231535044434369:ℚ)/gapDen),
  (13,1,(13955308724806221528620255307906826:ℚ)/gapDen),
  (14,0,(1093730184504652380176483157879059:ℚ)/gapDen)
]
end Math.B699.N41.N74
namespace Math.B699.N41.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (19:ℚ) / 64
def leafB:ℚ:= (5:ℚ) / 16
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N73
namespace Math.B699.N41.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (5:ℚ) / 16
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N74
namespace Math.B699.N41.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N75
namespace Math.B699.N41.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(1093730184504652380176483157879059:ℚ)/gapDen),
  (1,13,(18026050299582956910171782015106826:ℚ)/gapDen),
  (2,12,(135727368171347926837085932463954369:ℚ)/gapDen),
  (3,11,(619765194021141075790535421500745476:ℚ)/gapDen),
  (4,10,(1920130422319224786313563596743613259:ℚ)/gapDen),
  (5,9,(4275390812052381585531282819326359190:ℚ)/gapDen),
  (6,8,(7063874483525343805282751449655726561:ℚ)/gapDen),
  (7,7,(8807115656207390415522151773684803256:ℚ)/gapDen),
  (8,6,(8334428704293943531137165950427124193:ℚ)/gapDen),
  (9,5,(5962415228343005070476733941699786390:ℚ)/gapDen),
  (10,4,(3176602122269954472242507596837002059:ℚ)/gapDen),
  (11,3,(1223007273685747480529370896309577476:ℚ)/gapDen),
  (12,2,(321856123270755405337276926240594369:ℚ)/gapDen),
  (13,1,(51853040774913646558614099224706826:ℚ)/gapDen),
  (14,0,(3860301344497511566983503087479059:ℚ)/gapDen)
]
end Math.B699.N41.N75
namespace Math.B699.N41.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 22379994934029284813556388163605233664
end Math.B699.N41.N76
namespace Math.B699.N41.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(3860301344497511566983503087479059:ℚ)/gapDen),
  (1,13,(62808931015171223454388819224706826:ℚ)/gapDen),
  (2,12,(450092929586377195044234545440594369:ℚ)/gapDen),
  (3,11,(1899405954347683510465528354741577476:ℚ)/gapDen),
  (4,10,(5342392113824130547045172503261322059:ℚ)/gapDen),
  (5,9,(10748027373193631770969180709160957590:ℚ)/gapDen),
  (6,8,(16130071962675727913059006115203305953:ℚ)/gapDen),
  (7,7,(18434829883527888029577163122915845816:ℚ)/gapDen),
  (8,6,(16130489918467671521718178107322061281:ℚ)/gapDen),
  (9,5,(10753660152793747588232418071334827670:ℚ)/gapDen),
  (10,4,(5376830077634813833401589310566538059:ℚ)/gapDen),
  (11,3,(1955210937321750484873305203842377476:ℚ)/gapDen),
  (12,2,(488802734330437621218326300960594369:ℚ)/gapDen),
  (13,1,(75200420666221172495127123224706826:ℚ)/gapDen),
  (14,0,(5371458619015798035366223087479059:ℚ)/gapDen)
]
end Math.B699.N41.N76
namespace Math.B699.N41.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N75
namespace Math.B699.N41.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (19015678853391498507418691:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N76
namespace Math.B699.N41.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N7
namespace Math.B699.N41.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(107035503686224200574718633055213:ℚ)/gapDen),
  (1,13,(1498497051607138808046060862772982:ℚ)/gapDen),
  (2,12,(9740230835446402252299395608024383:ℚ)/gapDen),
  (3,11,(38960923341785609009197582432097532:ℚ)/gapDen),
  (4,10,(107142539189910424775293351688268213:ℚ)/gapDen),
  (5,9,(214173570911439405808491097966760810:ℚ)/gapDen),
  (6,8,(320565710352395114788763513249447199:ℚ)/gapDen),
  (7,7,(364392305612365358253630664538267976:ℚ)/gapDen),
  (8,6,(315538458199850961068818464219446559:ℚ)/gapDen),
  (9,5,(206755118408139690581417839182467946:ℚ)/gapDen),
  (10,4,(100739843819597052069640934337931701:ℚ)/gapDen),
  (11,3,(35340381137635320047800889780229372:ℚ)/gapDen),
  (12,2,(8427296704247701187768316748043583:ℚ)/gapDen),
  (13,1,(1221428307508107528651940592948982:ℚ)/gapDen),
  (14,0,(81110165346823481053675709535213:ℚ)/gapDen)
]
end Math.B699.N41.N7
namespace Math.B699.N41.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N8
namespace Math.B699.N41.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(81110165346823481053675709535213:ℚ)/gapDen),
  (1,13,(1092599318529239337801219603764982:ℚ)/gapDen),
  (2,12,(6805204532619984638325759933093183:ℚ)/gapDen),
  (3,11,(25968791671646451174215136276403452:ℚ)/gapDen),
  (4,10,(67809089656809645443086666625051061:ℚ)/gapDen),
  (5,9,(128126044558261062037234781919630186:ℚ)/gapDen),
  (6,8,(180600931616976767398584746966367519:ℚ)/gapDen),
  (7,7,(192851039297770547066505577911492936:ℚ)/gapDen),
  (8,6,(156709483056794202249037720822070559:ℚ)/gapDen),
  (9,5,(96393686235711030962044625615049578:ℚ)/gapDen),
  (10,4,(44162379329746916630921714844953013:ℚ)/gapDen),
  (11,3,(14606193590181447172310070769505532:ℚ)/gapDen),
  (12,2,(3294995402416118226707993275864383:ℚ)/gapDen),
  (13,1,(453565087957088934259203800372982:ℚ)/gapDen),
  (14,0,(28725999346408621155937346655213:ℚ)/gapDen)
]
end Math.B699.N41.N8
namespace Math.B699.N41.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N7
namespace Math.B699.N41.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N8
namespace Math.B699.N41.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N9
namespace Math.B699.N41.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(28725999346408621155937346655213:ℚ)/gapDen),
  (1,13,(376463442296036577145082379572982:ℚ)/gapDen),
  (2,12,(2283137609199577629327932992984383:ℚ)/gapDen),
  (3,11,(8491258840928288232471107778401532:ℚ)/gapDen),
  (4,10,(21630525230653128012763852686617013:ℚ)/gapDen),
  (5,9,(39914343933461288386348430430294890:ℚ)/gapDen),
  (6,8,(55004327456786101286845450604625183:ℚ)/gapDen),
  (7,7,(57487197898857634847852171472085320:ℚ)/gapDen),
  (8,6,(45773333010532965388636350527159583:ℚ)/gapDen),
  (9,5,(27620604707444859141679169630622570:ℚ)/gapDen),
  (10,4,(12428006891751630347475054990322101:ℚ)/gapDen),
  (11,3,(4041473627014086727760085749880060:ℚ)/gapDen),
  (12,2,(897401360653104550808063801234751:ℚ)/gapDen),
  (13,1,(121718502094024129148547517454070:ℚ)/gapDen),
  (14,0,(7603393173302205392226886620141:ℚ)/gapDen)
]
end Math.B699.N41.N9
namespace Math.B699.N41.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N10
namespace Math.B699.N41.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(7603393173302205392226886620141:ℚ)/gapDen),
  (1,13,(98812005592334248662490860295926:ℚ)/gapDen),
  (2,12,(594389696980167432562132690605375:ℚ)/gapDen),
  (3,11,(2193091874213351629231961943069948:ℚ)/gapDen),
  (4,10,(5543514633918291352090399215315381:ℚ)/gapDen),
  (5,9,(10152235046383168926437147004883818:ℚ)/gapDen),
  (6,8,(13887277681283399901811472180559135:ℚ)/gapDen),
  (7,7,(14409281144660565603053715816390984:ℚ)/gapDen),
  (8,6,(11391641483834144950865693697228063:ℚ)/gapDen),
  (9,5,(6825702977472838475585469696693098:ℚ)/gapDen),
  (10,4,(3049843641838663220626643784165813:ℚ)/gapDen),
  (11,3,(984872338176761697757778720609532:ℚ)/gapDen),
  (12,2,(217155524597026947342853942744383:ℚ)/gapDen),
  (13,1,(29244156177759099343897918772982:ℚ)/gapDen),
  (14,0,(1813487051783669381039580255213:ℚ)/gapDen)
]
end Math.B699.N41.N10
namespace Math.B699.N41.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (7:ℚ) / 16
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N9
namespace Math.B699.N41.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (7:ℚ) / 16
def leafB:ℚ:= (15:ℚ) / 32
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N10
namespace Math.B699.N41.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N11
namespace Math.B699.N41.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(1813487051783669381039580255213:ℚ)/gapDen),
  (1,13,(23461149998577507329882225972982:ℚ)/gapDen),
  (2,12,(140469832268811824000562834904383:ℚ)/gapDen),
  (3,11,(515784956932402918003202373473532:ℚ)/gapDen),
  (4,10,(1297212983353466616672854118885813:ℚ)/gapDen),
  (5,9,(2363199119551313405382470979015530:ℚ)/gapDen),
  (6,8,(3214757178462898969134217870032159:ℚ)/gapDen),
  (7,7,(3316072659646947098172645321679176:ℚ)/gapDen),
  (8,6,(2605264026089981126870212339612959:ℚ)/gapDen),
  (9,5,(1550601123114907657650031472464746:ℚ)/gapDen),
  (10,4,(687838903481116407423310176201141:ℚ)/gapDen),
  (11,3,(220381363508081742509385548682492:ℚ)/gapDen),
  (12,2,(48176497720220989988651290379583:ℚ)/gapDen),
  (13,1,(6426957266192005282644484916982:ℚ)/gapDen),
  (14,0,(394421590142730859414195935213:ℚ)/gapDen)
]
end Math.B699.N41.N11
namespace Math.B699.N41.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 1826938361961574270494399033763692544
end Math.B699.N41.N12
namespace Math.B699.N41.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(6310745442283693750627134963408:ℚ)/gapDen),
  (1,13,(81109996158421526502013954895712:ℚ)/gapDen),
  (2,12,(482225786662517431302971398226928:ℚ)/gapDen),
  (3,11,(1757247882951690149976700289068992:ℚ)/gapDen),
  (4,10,(4383226494353782977454161649221456:ℚ)/gapDen),
  (5,9,(7913769566798690742055635920738976:ℚ)/gapDen),
  (6,8,(10660266637309166980321837933169904:ℚ)/gapDen),
  (7,7,(10878354628897106924858755418933376:ℚ)/gapDen),
  (8,6,(8445576246606789537322212612087984:ℚ)/gapDen),
  (9,5,(4960901555229526092516037597446368:ℚ)/gapDen),
  (10,4,(2168641120800484387315075141859808:ℚ)/gapDen),
  (11,3,(683554070728678946486125878772512:ℚ)/gapDen),
  (12,2,(146714369317621801055557226657628:ℚ)/gapDen),
  (13,1,(19173465301560931744985882905212:ℚ)/gapDen),
  (14,0,(1149765573028505617811846574033:ℚ)/gapDen)
]
end Math.B699.N41.N12
namespace Math.B699.N41.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (15:ℚ) / 32
def leafB:ℚ:= (31:ℚ) / 64
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N11
namespace Math.B699.N41.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (31:ℚ) / 64
def leafB:ℚ:= (63:ℚ) / 128
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N12
namespace Math.B699.N41.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 29932558122378432847780233769184338640896
end Math.B699.N41.N13
namespace Math.B699.N41.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(18837759148499036042229294268956672:ℚ)/gapDen),
  (1,13,(238523914368092604031890826888593408:ℚ)/gapDen),
  (2,12,(1395127201247607046098985523148337152:ℚ)/gapDen),
  (3,11,(4993611027935406117660001507409092608:ℚ)/gapDen),
  (4,10,(12212567582199990316334344245371446272:ℚ)/gapDen),
  (5,9,(21573648601705803398282453489628062720:ℚ)/gapDen),
  (6,8,(28365638276985585077991373580540689152:ℚ)/gapDen),
  (7,7,(28175122929897151733561792326607877120:ℚ)/gapDen),
  (8,6,(21223286321046216072746547885236989632:ℚ)/gapDen),
  (9,5,(12050551314603248850991163076803304000:ℚ)/gapDen),
  (10,4,(5070292934322827945757964430039416464:ℚ)/gapDen),
  (11,3,(1530722783597656019427835371380300640:ℚ)/gapDen),
  (12,2,(312987802151492390022802311375119724:ℚ)/gapDen),
  (13,1,(38747306290271665221670627798349340:ℚ)/gapDen),
  (14,0,(2190001295412504182559956534624769:ℚ)/gapDen)
]
end Math.B699.N41.N13
namespace Math.B699.N41.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 29932558122378432847780233769184338640896
end Math.B699.N41.N14
namespace Math.B699.N41.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80 Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(2190001295412504182559956534624769:ℚ)/gapDen),
  (1,13,(22572729981278451890008155171144192:ℚ)/gapDen),
  (2,12,(102718310134580616711190167221452800:ℚ)/gapDen),
  (3,11,(269108677714613971572777657364905984:ℚ)/gapDen),
  (4,10,(444395418353483445063263918631419904:ℚ)/gapDen),
  (5,9,(485885795594410045785485261614350336:ℚ)/gapDen),
  (6,8,(407076236582293692470856834208235520:ℚ)/gapDen),
  (7,7,(420489232424725051336000726999498752:ℚ)/gapDen),
  (8,6,(611380275917008812500507026486198272:ℚ)/gapDen),
  (9,5,(758283833320095322359989591236673536:ℚ)/gapDen),
  (10,4,(648684761725686815392691134355734528:ℚ)/gapDen),
  (11,3,(368151821853554480062882145700413440:ℚ)/gapDen),
  (12,2,(133666787838001993599307312980033536:ℚ)/gapDen),
  (13,1,(28285729923451187981409495373316096:ℚ)/gapDen),
  (14,0,(2666028965660631068176683042603008:ℚ)/gapDen)
]
end Math.B699.N41.N14
namespace Math.B699.N41.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (63:ℚ) / 128
def leafB:ℚ:= (127:ℚ) / 256
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N13
namespace Math.B699.N41.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (127:ℚ) / 256
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N14
namespace Math.B699.N41.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def gapDen:ℚ:= 114183647622598391905899939610230784
end Math.B699.N41.N15
namespace Math.B699.N41.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N41.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,14,(10170093405382656357485515757:ℚ)/gapDen),
  (1,13,(4555797125935927000071236294390:ℚ)/gapDen),
  (2,12,(593358303403150794588771765130559:ℚ)/gapDen),
  (3,11,(6746582768986281677394617068967164:ℚ)/gapDen),
  (4,10,(35273628055114021714067285501143477:ℚ)/gapDen),
  (5,9,(109020152400407803612205522059776874:ℚ)/gapDen),
  (6,8,(220244246787289874792044264457878815:ℚ)/gapDen),
  (7,7,(305804343452053946710260369150648648:ℚ)/gapDen),
  (8,6,(299933333992261416594101955514449183:ℚ)/gapDen),
  (9,5,(210999328024029278941907248668201834:ℚ)/gapDen),
  (10,4,(107142539189910424775293351688268213:ℚ)/gapDen),
  (11,3,(38960923341785609009197582432097532:ℚ)/gapDen),
  (12,2,(9740230835446402252299395608024383:ℚ)/gapDen),
  (13,1,(1498497051607138808046060862772982:ℚ)/gapDen),
  (14,0,(107035503686224200574718633055213:ℚ)/gapDen)
]
end Math.B699.N41.N15
namespace Math.B699.N41.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N41.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 9
def seedD:ℕ:= 5
def seedZ:ℚ:= (1:ℚ) / 49
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (18567076935738840000672813:ℚ) / 19807040628566084398385987584
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N41.N15
namespace Math.B699.N41.Tree
open Polynomial Math.B699.N66 Math.B699.N65
open Math.B699.N41.N80
theorem d560:d1 qLam ((d520).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Math.B699.N41.N71.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N71.d348,Math.B699.N41.N71.d648,Math.B699.N41.N71.d347,Math.B699.N41.N71.seedCore,Math.B699.N41.N71.d336,Polynomial.comp_assoc] using Math.B699.N41.N71.d337)
    (by simpa only [Math.B699.N41.N72.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N72.d348,Math.B699.N41.N72.d648,Math.B699.N41.N72.d347,Math.B699.N41.N72.seedCore,Math.B699.N41.N72.d336,Polynomial.comp_assoc] using Math.B699.N41.N72.d337)
theorem d558:d1 qLam ((d520).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d560)
    (by simpa only [Math.B699.N41.N73.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N73.d348,Math.B699.N41.N73.d648,Math.B699.N41.N73.d347,Math.B699.N41.N73.seedCore,Math.B699.N41.N73.d336,Polynomial.comp_assoc] using Math.B699.N41.N73.d337)
theorem d556:d1 qLam ((d520).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N41.N70.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N70.d348,Math.B699.N41.N70.d648,Math.B699.N41.N70.d347,Math.B699.N41.N70.seedCore,Math.B699.N41.N70.d336,Polynomial.comp_assoc] using Math.B699.N41.N70.d337)
    (by simpa only [Polynomial.comp_assoc] using d558)
theorem d554:d1 qLam ((d520).comp (((halfLeft).comp d322).comp halfLeft)) ((d519).comp (((halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d556)
    (by simpa only [Math.B699.N41.N74.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N74.d348,Math.B699.N41.N74.d648,Math.B699.N41.N74.d347,Math.B699.N41.N74.seedCore,Math.B699.N41.N74.d336,Polynomial.comp_assoc] using Math.B699.N41.N74.d337)
theorem d552:d1 qLam ((d520).comp ((halfLeft).comp d322)) ((d519).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((halfLeft).comp d322))) (f:= ((d519).comp ((halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d554)
    (by simpa only [Math.B699.N41.N75.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N75.d348,Math.B699.N41.N75.d648,Math.B699.N41.N75.d347,Math.B699.N41.N75.seedCore,Math.B699.N41.N75.d336,Polynomial.comp_assoc] using Math.B699.N41.N75.d337)
theorem d524:d1 qLam ((d520).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Math.B699.N41.N69.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N69.d348,Math.B699.N41.N69.d648,Math.B699.N41.N69.d347,Math.B699.N41.N69.seedCore,Math.B699.N41.N69.d336,Polynomial.comp_assoc] using Math.B699.N41.N69.d337)
    (by simpa only [Polynomial.comp_assoc] using d552)
theorem d562:d1 qLam (d520) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d520)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d524)
    (by simpa only [Math.B699.N41.N76.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N76.d348,Math.B699.N41.N76.d648,Math.B699.N41.N76.d347,Math.B699.N41.N76.seedCore,Math.B699.N41.N76.d336,Polynomial.comp_assoc] using Math.B699.N41.N76.d337)
theorem d581:d1 qLam (d520) (d519):= by
  exact d562
theorem d561:d1 qLam ((d521).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Math.B699.N41.N71.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N71.d349,Math.B699.N41.N71.d649,Math.B699.N41.N71.d347,Math.B699.N41.N71.seedCore,Math.B699.N41.N71.d336,Polynomial.comp_assoc] using Math.B699.N41.N71.d338)
    (by simpa only [Math.B699.N41.N72.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N72.d349,Math.B699.N41.N72.d649,Math.B699.N41.N72.d347,Math.B699.N41.N72.seedCore,Math.B699.N41.N72.d336,Polynomial.comp_assoc] using Math.B699.N41.N72.d338)
theorem d559:d1 qLam ((d521).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((((halfLeft).comp d322).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d561)
    (by simpa only [Math.B699.N41.N73.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N73.d349,Math.B699.N41.N73.d649,Math.B699.N41.N73.d347,Math.B699.N41.N73.seedCore,Math.B699.N41.N73.d336,Polynomial.comp_assoc] using Math.B699.N41.N73.d338)
theorem d557:d1 qLam ((d521).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp ((((halfLeft).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N41.N70.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N70.d349,Math.B699.N41.N70.d649,Math.B699.N41.N70.d347,Math.B699.N41.N70.seedCore,Math.B699.N41.N70.d336,Polynomial.comp_assoc] using Math.B699.N41.N70.d338)
    (by simpa only [Polynomial.comp_assoc] using d559)
theorem d555:d1 qLam ((d521).comp (((halfLeft).comp d322).comp halfLeft)) ((d519).comp (((halfLeft).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((halfLeft).comp d322).comp halfLeft))) (f:= ((d519).comp (((halfLeft).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d557)
    (by simpa only [Math.B699.N41.N74.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N74.d349,Math.B699.N41.N74.d649,Math.B699.N41.N74.d347,Math.B699.N41.N74.seedCore,Math.B699.N41.N74.d336,Polynomial.comp_assoc] using Math.B699.N41.N74.d338)
theorem d553:d1 qLam ((d521).comp ((halfLeft).comp d322)) ((d519).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((halfLeft).comp d322))) (f:= ((d519).comp ((halfLeft).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d555)
    (by simpa only [Math.B699.N41.N75.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N75.d349,Math.B699.N41.N75.d649,Math.B699.N41.N75.d347,Math.B699.N41.N75.seedCore,Math.B699.N41.N75.d336,Polynomial.comp_assoc] using Math.B699.N41.N75.d338)
theorem d525:d1 qLam ((d521).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Math.B699.N41.N69.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N69.d349,Math.B699.N41.N69.d649,Math.B699.N41.N69.d347,Math.B699.N41.N69.seedCore,Math.B699.N41.N69.d336,Polynomial.comp_assoc] using Math.B699.N41.N69.d338)
    (by simpa only [Polynomial.comp_assoc] using d553)
theorem d563:d1 qLam (d521) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d521)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d525)
    (by simpa only [Math.B699.N41.N76.lam,Math.B699.N41.N80.qLam,Math.B699.N41.N76.d349,Math.B699.N41.N76.d649,Math.B699.N41.N76.d347,Math.B699.N41.N76.seedCore,Math.B699.N41.N76.d336,Polynomial.comp_assoc] using Math.B699.N41.N76.d338)
theorem d582:d1 qLam (d521) (d519):= by
  exact d563
theorem d227:d1 eLam ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N13.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N13.d348,Math.B699.N41.N13.d648,Math.B699.N41.N13.d347,Math.B699.N41.N13.seedCore,Math.B699.N41.N13.d336,Polynomial.comp_assoc] using Math.B699.N41.N13.d337)
    (by simpa only [Math.B699.N41.N14.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N14.d348,Math.B699.N41.N14.d648,Math.B699.N41.N14.d347,Math.B699.N41.N14.seedCore,Math.B699.N41.N14.d336,Polynomial.comp_assoc] using Math.B699.N41.N14.d337)
theorem d225:d1 eLam ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N12.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N12.d348,Math.B699.N41.N12.d648,Math.B699.N41.N12.d347,Math.B699.N41.N12.seedCore,Math.B699.N41.N12.d336,Polynomial.comp_assoc] using Math.B699.N41.N12.d337)
    (by simpa only [Polynomial.comp_assoc] using d227)
theorem d223:d1 eLam ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N11.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N11.d348,Math.B699.N41.N11.d648,Math.B699.N41.N11.d347,Math.B699.N41.N11.seedCore,Math.B699.N41.N11.d336,Polynomial.comp_assoc] using Math.B699.N41.N11.d337)
    (by simpa only [Polynomial.comp_assoc] using d225)
theorem d221:d1 eLam ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N10.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N10.d348,Math.B699.N41.N10.d648,Math.B699.N41.N10.d347,Math.B699.N41.N10.seedCore,Math.B699.N41.N10.d336,Polynomial.comp_assoc] using Math.B699.N41.N10.d337)
    (by simpa only [Polynomial.comp_assoc] using d223)
theorem d219:d1 eLam ((d211).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N9.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N9.d348,Math.B699.N41.N9.d648,Math.B699.N41.N9.d347,Math.B699.N41.N9.seedCore,Math.B699.N41.N9.d336,Polynomial.comp_assoc] using Math.B699.N41.N9.d337)
    (by simpa only [Polynomial.comp_assoc] using d221)
theorem d217:d1 eLam ((d211).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N41.N8.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N8.d348,Math.B699.N41.N8.d648,Math.B699.N41.N8.d347,Math.B699.N41.N8.seedCore,Math.B699.N41.N8.d336,Polynomial.comp_assoc] using Math.B699.N41.N8.d337)
    (by simpa only [Polynomial.comp_assoc] using d219)
theorem d215:d1 eLam ((d211).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N41.N7.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N7.d348,Math.B699.N41.N7.d648,Math.B699.N41.N7.d347,Math.B699.N41.N7.seedCore,Math.B699.N41.N7.d336,Polynomial.comp_assoc] using Math.B699.N41.N7.d337)
    (by simpa only [Polynomial.comp_assoc] using d217)
theorem d229:d1 eLam (d211) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d211)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d215)
    (by simpa only [Math.B699.N41.N15.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N15.d348,Math.B699.N41.N15.d648,Math.B699.N41.N15.d347,Math.B699.N41.N15.seedCore,Math.B699.N41.N15.d336,Polynomial.comp_assoc] using Math.B699.N41.N15.d337)
theorem d237:d1 eLam (d211) (d210):= by
  exact d229
theorem d228:d1 eLam ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N13.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N13.d349,Math.B699.N41.N13.d649,Math.B699.N41.N13.d347,Math.B699.N41.N13.seedCore,Math.B699.N41.N13.d336,Polynomial.comp_assoc] using Math.B699.N41.N13.d338)
    (by simpa only [Math.B699.N41.N14.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N14.d349,Math.B699.N41.N14.d649,Math.B699.N41.N14.d347,Math.B699.N41.N14.seedCore,Math.B699.N41.N14.d336,Polynomial.comp_assoc] using Math.B699.N41.N14.d338)
theorem d226:d1 eLam ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N12.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N12.d349,Math.B699.N41.N12.d649,Math.B699.N41.N12.d347,Math.B699.N41.N12.seedCore,Math.B699.N41.N12.d336,Polynomial.comp_assoc] using Math.B699.N41.N12.d338)
    (by simpa only [Polynomial.comp_assoc] using d228)
theorem d224:d1 eLam ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N11.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N11.d349,Math.B699.N41.N11.d649,Math.B699.N41.N11.d347,Math.B699.N41.N11.seedCore,Math.B699.N41.N11.d336,Polynomial.comp_assoc] using Math.B699.N41.N11.d338)
    (by simpa only [Polynomial.comp_assoc] using d226)
theorem d222:d1 eLam ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N10.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N10.d349,Math.B699.N41.N10.d649,Math.B699.N41.N10.d347,Math.B699.N41.N10.seedCore,Math.B699.N41.N10.d336,Polynomial.comp_assoc] using Math.B699.N41.N10.d338)
    (by simpa only [Polynomial.comp_assoc] using d224)
theorem d220:d1 eLam ((d212).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N41.N9.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N9.d349,Math.B699.N41.N9.d649,Math.B699.N41.N9.d347,Math.B699.N41.N9.seedCore,Math.B699.N41.N9.d336,Polynomial.comp_assoc] using Math.B699.N41.N9.d338)
    (by simpa only [Polynomial.comp_assoc] using d222)
theorem d218:d1 eLam ((d212).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N41.N8.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N8.d349,Math.B699.N41.N8.d649,Math.B699.N41.N8.d347,Math.B699.N41.N8.seedCore,Math.B699.N41.N8.d336,Polynomial.comp_assoc] using Math.B699.N41.N8.d338)
    (by simpa only [Polynomial.comp_assoc] using d220)
theorem d216:d1 eLam ((d212).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N41.N7.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N7.d349,Math.B699.N41.N7.d649,Math.B699.N41.N7.d347,Math.B699.N41.N7.seedCore,Math.B699.N41.N7.d336,Polynomial.comp_assoc] using Math.B699.N41.N7.d338)
    (by simpa only [Polynomial.comp_assoc] using d218)
theorem d230:d1 eLam (d212) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d212)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d216)
    (by simpa only [Math.B699.N41.N15.lam,Math.B699.N41.N80.eLam,Math.B699.N41.N15.d349,Math.B699.N41.N15.d649,Math.B699.N41.N15.d347,Math.B699.N41.N15.seedCore,Math.B699.N41.N15.d336,Polynomial.comp_assoc] using Math.B699.N41.N15.d338)
theorem d238:d1 eLam (d212) (d210):= by
  exact d230
end Math.B699.N41.Tree
namespace Math.B699.N40
open Math.B699.N43
open Math.B699.N65 Math.B699.N18
theorem d572:Math.B699.N41.N80.qLam = qLambda:= rfl
theorem d236:Math.B699.N41.N80.eLam = eLambda:= rfl
theorem d646:rowDelta false = 1:= rfl
theorem d647:rowDelta true = 0:= rfl
theorem d47 (row:Bool):
    d1 qLambda (qWeight 9 5 (rowDelta row) (1 / 49)) (qCore 9 5 (1 / 49)):= by
  cases row with
  | false =>
    simpa only [d646,d572,
      Math.B699.N41.N80.d521,
      Math.B699.N41.N80.d519,
      Math.B699.N41.N80.qSeedC,
      Math.B699.N41.N80.qSeedD,
      Math.B699.N41.N80.qSeedZ] using
        Math.B699.N41.Tree.d582
  | true =>
    simpa only [d647,d572,
      Math.B699.N41.N80.d520,
      Math.B699.N41.N80.d519,
      Math.B699.N41.N80.qSeedC,
      Math.B699.N41.N80.qSeedD,
      Math.B699.N41.N80.qSeedZ] using
        Math.B699.N41.Tree.d581
theorem d29 (row:Bool):
    d1 eLambda (eWeight 9 5 (rowDelta row) (1 / 49)) (eCore 9 5 (1 / 49)):= by
  cases row with
  | false =>
    simpa only [d646,d236,
      Math.B699.N41.N80.d212,
      Math.B699.N41.N80.d210,
      Math.B699.N41.N80.eSeedC,
      Math.B699.N41.N80.eSeedD,
      Math.B699.N41.N80.eSeedZ] using
        Math.B699.N41.Tree.d238
  | true =>
    simpa only [d647,d236,
      Math.B699.N41.N80.d211,
      Math.B699.N41.N80.d210,
      Math.B699.N41.N80.eSeedC,
      Math.B699.N41.N80.eSeedD,
      Math.B699.N41.N80.eSeedZ] using
        Math.B699.N41.Tree.d237
theorem d55
    (Y e f A C:ℕ) (hY:d653 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 7 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(7:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 60 ≤ A ^ 1000 ∨ Y ^ 330 ≤ C ^ 1000:= by
  exact d657 d47 d29
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N40
namespace Math.B699.N40
open Math.B699.N43
open N5.N44
open N5.N32
theorem d335 {n a b:ℕ} (ha:a < 11) (hb:b < 11):
    |((n - a:ℕ):ℤ) - ((n - b:ℕ):ℤ)| ≤ 10:= by
  apply abs_le.mpr
  constructor <;> omega
theorem d62 {n p:ℕ} (hn:20 ≤ n) (window:d2 n p):
    ceilHalf n ≤ p ^ ((n.choose 11).factorization p) * window.cofactor ∧
      p ^ ((n.choose 11).factorization p) * window.cofactor ≤ 2 * ceilHalf n:= by
  have hrepr:p ^ ((n.choose 11).factorization p) * window.cofactor = n - window.offset:= by
    simpa only [d472,Nat.mul_comm] using window.equation
  simpa only [← hrepr] using d713 hn window.offset_lt
theorem d135 {n:ℕ}
    (hn:20 ≤ n) (hY:d653 ≤ ceilHalf n)
    (wp:d2 n 7) (wq:d2 n 2):
    (d472 n 7) ^ 1000 * (ceilHalf n) ^ 60 ≤ n ^ 1000 ∨
      (d472 n 2) ^ 1000 * (ceilHalf n) ^ 330 ≤ n ^ 1000:= by
  have hpBounds:= d62 hn wp
  have hqBounds:= d62 hn wq
  have hpNat:(7:ℕ) ^ ((n.choose 11).factorization 7) * wp.cofactor = n - wp.offset:= by
    simpa only [d472,Nat.mul_comm] using wp.equation
  have hqNat:(2:ℕ) ^ ((n.choose 11).factorization 2) * wq.cofactor = n - wq.offset:= by
    simpa only [d472,Nat.mul_comm] using wq.equation
  have hpInt:(7:ℤ) ^ ((n.choose 11).factorization 7) * (wp.cofactor:ℤ) =
      ((n - wp.offset:ℕ):ℤ):= by exact_mod_cast hpNat
  have hqInt:(2:ℤ) ^ ((n.choose 11).factorization 2) * (wq.cofactor:ℤ) =
      ((n - wq.offset:ℕ):ℤ):= by exact_mod_cast hqNat
  have hgap:|(7:ℤ) ^ ((n.choose 11).factorization 7) * (wp.cofactor:ℤ) -
      (2:ℤ) ^ ((n.choose 11).factorization 2) * (wq.cofactor:ℤ)| ≤ 24:= by
    rw [hpInt,hqInt]
    exact le_trans (d335 wp.offset_lt wq.offset_lt)
      (by decide:(10:ℤ) ≤ 24)
  have hcof:= d55 (ceilHalf n)
    ((n.choose 11).factorization 7) ((n.choose 11).factorization 2)
    wp.cofactor wq.cofactor hY wq.cofactor_pos
    hpBounds.1 hqBounds.1 hqBounds.2 hgap
  rcases hcof with hP | hQ
  · exact Or.inl (d474 wp hP)
  · exact Or.inr (d474 wq hQ)
theorem d56 {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 7) ^ 1000 * ((n + 1) / 2) ^ 60 ≤ n ^ 1000 ∨
      (d472 n 2) ^ 1000 * ((n + 1) / 2) ^ 330 ≤ n ^ 1000:= by
  have hlarge:20 ≤ n:=
    d693 (by decide:5 ≤ 15360) hn
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hlarge
  have hY:d653 ≤ ceilHalf n:= by
    have h:= d97 (n:= n) (k:= 15359)
    simp only [show 15359 + 1 = 15360 by decide] at h
    simpa only [d653] using h hn
  obtain ⟨wp⟩:= d475 (n:= n) (p:= 7) hn11 (by decide:Nat.Prime 7)
  obtain ⟨wq⟩:= d475 (n:= n) (p:= 2) hn11 (by decide:Nat.Prime 2)
  simpa only [ceilHalf] using d135 hlarge hY wp wq
end Math.B699.N40
namespace Math.B699.N45
def d584:ℕ:= 260741021762686709558443326807297290925847691799460950272067512220746702090113368004486096757194589047867047936
def d583:ℕ:= 169902321422021445630803623539282409499132587269699763049402987792287945956193340180107043124735355377197265625
def d585:ℚ:= (d584:ℚ) / (d583:ℚ)
theorem d594:0 < d583:= by decide
theorem d596:d583 ≤ d584:= by decide
set_option maxRecDepth 8192 in
theorem d597:
    64 * d583 ^ 32 ≤ d584 ^ 32:= by decide
theorem d593:(0:ℚ) < (d583:ℚ):= by
  exact_mod_cast d594
theorem d586:(1:ℚ) ≤ d585:= by
  unfold d585
  apply (le_div_iff₀ d593).mpr
  have h:(d583:ℚ) ≤ (d584:ℚ):= by
    exact_mod_cast d596
  simpa only [one_mul] using h
theorem d591:(64:ℚ) ≤ d585 ^ 32:= by
  unfold d585
  rw [div_pow]
  apply (le_div_iff₀ (pow_pos d593 32)).mpr
  exact_mod_cast d597
theorem d587:(48:ℚ) < d585 ^ 162:= by
  exact lt_of_lt_of_le (by norm_num:(48:ℚ) < 64)
    (d591.trans
      (pow_le_pow_right₀ d586 (by decide:32 ≤ 162)))
end Math.B699.N45
namespace Math.B699.N47
def d99:ℕ:= 37002653975761602583641821923
theorem d73:(2:ℕ) ^ 759 ≤ d99 ^ 8:= by
  set_option exponentiation.threshold 760 in decide
theorem d75:d99 ^ 8 ≤ (2:ℕ) ^ 760:= by
  set_option exponentiation.threshold 760 in decide
theorem d72:(3:ℕ) ^ 128 ≤ (2:ℕ) ^ 203:= by
  set_option exponentiation.threshold 203 in decide
theorem d74:(2:ℕ) ^ 1 ≤ (2:ℕ) ^ 1:= by decide
end Math.B699.N47
namespace Math.B699.N47
open Math.B699.N6
private theorem d701 (k:ℕ):(2:ℕ) ^ (k + 2) = 4 * (2:ℕ) ^ k:= by
  calc
    (2:ℕ) ^ (k + 2) = (2:ℕ) ^ k * 2 ^ 2:= Nat.pow_add 2 k 2
    _ = (2:ℕ) ^ k * 4:= by rw [show (2:ℕ) ^ 2 = 4 by decide]
    _ = 4 * (2:ℕ) ^ k:= Nat.mul_comm _ _
theorem d468:d99 ^ (162 - 1) ≤ 4 * (2:ℕ) ^ 15359:= by
  have h:= d67 d99 1 1 161 15361 760 8
    (by decide)
    (by set_option exponentiation.threshold 760 in exact d75)
    (by decide)
  have hpred:d99 ^ 161 ≤ (2:ℕ) ^ 15361:= by
    simpa only [Nat.pow_one] using h
  calc
    d99 ^ (162 - 1) = d99 ^ 161:= rfl
    _ ≤ (2:ℕ) ^ 15361:= hpred
    _ = 4 * (2:ℕ) ^ 15359:= d701 15359
theorem d453:(3:ℕ) ^ 46000 ≤ d99 ^ 774 ∧
    ((3:ℕ) ^ 46000) ^ 162 ≤ ((2:ℕ) ^ 15359) ^ 774 ∧
    (4:ℕ) ^ 774 * (3 ^ 46000) ^ (162+1) ≤ d99 ^ (774*162):= by
  exact d137 3 d99 46000 774 162 15359
    203 128 759 8
    (by decide) (by decide)
    (by set_option exponentiation.threshold 203 in exact d72)
    (by set_option exponentiation.threshold 760 in exact d73)
    (by decide) (by decide) (by decide)
theorem d567:(2:ℕ) ^ 69000 ≤ d99 ^ 732 ∧
    ((2:ℕ) ^ 69000) ^ 162 ≤ ((2:ℕ) ^ 15359) ^ 732 ∧
    (4:ℕ) ^ 732 * (2 ^ 69000) ^ (162+1) ≤ d99 ^ (732*162):= by
  exact d137 2 d99 69000 732 162 15359
    1 1 759 8
    (by decide) (by decide)
    (by set_option exponentiation.threshold 1 in exact d74)
    (by set_option exponentiation.threshold 760 in exact d73)
    (by decide) (by decide) (by decide)
theorem p_rate:(3:ℕ) ^ 46000 ≤ d99 ^ 774:= d453.1
theorem p_base:((3:ℕ) ^ 46000) ^ 162 ≤ ((2:ℕ)^ 15359) ^ 774:= d453.2.1
theorem d457:(4:ℕ) ^ 774 * (3 ^ 46000) ^ (162+1) ≤ d99 ^ (774*162):= d453.2.2
theorem q_rate:(2:ℕ) ^ 69000 ≤ d99 ^ 732:= d567.1
theorem q_base:((2:ℕ) ^ 69000) ^ 162 ≤ ((2:ℕ)^ 15359) ^ 732:= d567.2.1
theorem d573:(4:ℕ) ^ 732 * (2 ^ 69000) ^ (162+1) ≤ d99 ^ (732*162):= d567.2.2
end Math.B699.N47
namespace Math.B699.N48
open Math.B699.N6
def d684:ℕ:= 37002653975761602583641821923
def d683:ℕ:= 2 ^ 15359
def d682:ℕ:= 162
theorem d685:1 < d684:= by decide
def d681 (Y:ℕ):ℕ:= d339 d684 Y d685
theorem d330 (Y:ℕ) (hY:d683 ≤ Y)
    (hprevious:d684 ^ (d682 - 1) ≤ 4 * d683):
    d682 ≤ d681 Y:= by
  exact d341 d684 d683 Y d682
    d685 hY (by decide) hprevious
theorem d331 (Y:ℕ) (hY:d683 ≤ Y)
    (hprevious:d684 ^ (d682 - 1) ≤ 4 * d683):
    160 ≤ d681 Y:= by
  have h:= d330 Y hY hprevious
  dsimp only [d682] at h
  omega
theorem d246 (Y e f A C:ℕ)
    (hY:d683 ≤ Y)
    (hprevious:d684 ^ (d682 - 1) ≤ 4 * d683)
    (hrateP:3 ^ 46000 ≤ d684 ^ 774)
    (hbaseP:(3 ^ 46000) ^ d682 ≤ d683 ^ 774)
    (hlookP:4 ^ 774 * (3 ^ 46000) ^ (d682 + 1) ≤ d684 ^ (774 * d682))
    (hrateQ:2 ^ 69000 ≤ d684 ^ 732)
    (hbaseQ:(2 ^ 69000) ^ d682 ≤ d683 ^ 732)
    (hlookQ:4 ^ 732 * (2 ^ 69000) ^ (d682 + 1) ≤ d684 ^ (732 * d682))
    (hwindowP:Y ≤ 3 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hsmallP:A ^ 1000 < Y ^ 226) (hsmallQ:C ^ 1000 < Y ^ 268):
    46 * d681 Y < e ∧ 69 * d681 Y < f:= by
  have hY0:0 < d683:= Nat.pow_pos (by decide:0 < (2:ℕ))
  have hM:0 < d682:= by decide
  constructor
  · have hP:= Math.B699.N19.d346
      3 46 1000 226 d684 d682 d683 Y e A
      (by decide) (by decide) d685 hY0 hY hM
    simp only [show 46 * 1000 = 46000 by decide,
      show 1000 - 226 = 774 by decide] at hP
    exact hP hprevious hrateP hbaseP hlookP hwindowP hsmallP
  · have hQ:= Math.B699.N19.d346
      2 69 1000 268 d684 d682 d683 Y f C
      (by decide) (by decide) d685 hY0 hY hM
    simp only [show 69 * 1000 = 69000 by decide,
      show 1000 - 268 = 732 by decide] at hQ
    exact hQ hprevious hrateQ hbaseQ hlookQ hwindowQ hsmallQ
end Math.B699.N48
namespace Math.B699.N48
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N64
def rowDelta (row:Bool):ℕ:= if row then 0 else 1
theorem d644 (row:Bool):rowDelta row = 0 ∨ rowDelta row = 1:= by
  cases row <;> simp [rowDelta]
theorem d645 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (15 * m - rowDelta row) + (8 * m + rowDelta row - 1) + 1 = 23 * m:= by
  rcases d644 row with h | h <;> rw [h] <;> omega
theorem d54 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    d15 (15 * m) (8 * m - 1) 1 9 row =
      d439 (15 * m - rowDelta row) (8 * m + rowDelta row - 1) 1 9 ∧
    d16 (15 * m) (8 * m - 1) 1 9 row =
      d509 (15 * m - rowDelta row) (8 * m + rowDelta row - 1)
        (15 * m - rowDelta row) 1 9:= by
  have hv:8 * m - 1 + 1 = 8 * m:= by omega
  cases row <;> simp [rowDelta,d15,d16,hv]
theorem d43 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (15 * m - rowDelta row) (8 * m + rowDelta row - 1)
        (15 * m - rowDelta row):ℚ) *
      (d16 (15 * m) (8 * m - 1) 1 9 row:ℚ) =
    (9:ℚ) ^ (15 * m - rowDelta row) *
      actualQ 23 15 (rowDelta row) m (1 / 9):= by
  have hq:= (d54 m hm row).2
  rw [hq,d497]
  have h:= d569 (15 * m - rowDelta row)
    (8 * m + rowDelta row - 1) (15 * m - rowDelta row) 1 9 (by decide)
  simpa only [actualQ,show (23:ℕ) - 15 = 8 by decide,one_mul,
    Int.cast_one,Int.cast_ofNat] using h
theorem d53 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (15 * m - rowDelta row) (8 * m + rowDelta row - 1)
        (15 * m - rowDelta row):ℚ) *
      (((9:ℤ) ^ (23 * m) * d15 (15 * m) (8 * m - 1) 1 9 row -
        (8:ℤ) ^ (23 * m) * d16 (15 * m) (8 * m - 1) 1 9 row:ℤ):ℚ) =
    (9:ℚ) ^ (8 * m + rowDelta row - 1) *
      (1:ℚ) ^ (2 * (15 * m - rowDelta row) + 1) *
      actualE 23 15 (rowDelta row) m (1 / 9):= by
  obtain ⟨hp,hq⟩:= d54 m hm row
  rw [hp,hq]
  have h:= d404 (15 * m - rowDelta row)
    (8 * m + rowDelta row - 1) 1 9 (by decide)
  simpa only [d645 m hm row,show (9:ℤ) - 1 = 8 by decide,
    Int.cast_one,Int.cast_ofNat,actualE,show (23:ℕ) - 15 = 8 by decide,one_mul] using h
end Math.B699.N48
namespace Math.B699.N24
open Math.B699.N79 Math.B699.N16
def d675:ℚ:= 41069 / 31250
def d364:ℚ:= 132309 / 100000
def d676:ℚ:= d675 ^ 15
def d365:ℚ:= d364 ^ 15
def d332:ℚ:= 1978419655660313589123979 / 28697814000000000000000
def d92:ℚ:= d365 / d676
def divisor (m:ℕ):ℚ:= d618 (15 * m) (8 * m - 1)
def d420 (x:ℚ):ℚ:= (19 * x) * (19 * x + 1) * (19 * x + 2) * (19 * x + 3) * (19 * x + 4) * (19 * x + 5) * (19 * x + 6) * (19 * x + 7) * (19 * x + 8) * (19 * x + 9) * (19 * x + 10) * (19 * x + 11) * (19 * x + 12) * (19 * x + 13) * (19 * x + 14) * (19 * x + 15) * (19 * x + 16) * (19 * x + 17) * (19 * x + 18) * (4 * x) * (4 * x + 1) * (4 * x + 2) * (4 * x + 3)
def d153 (x:ℚ):ℚ:= (15 * x + 1) * (15 * x + 2) * (15 * x + 3) * (15 * x + 4) * (15 * x + 5) * (15 * x + 6) * (15 * x + 7) * (15 * x + 8) * (15 * x + 9) * (15 * x + 10) * (15 * x + 11) * (15 * x + 12) * (15 * x + 13) * (15 * x + 14) * (15 * x + 15) * (8 * x) * (8 * x + 1) * (8 * x + 2) * (8 * x + 3) * (8 * x + 4) * (8 * x + 5) * (8 * x + 6) * (8 * x + 7)
def ratio (x:ℚ):ℚ:= d420 x / d153 x
theorem d679:0 < d676:= by norm_num [d676,d675]
theorem d678:d676 ≤ d332:= by
  norm_num [d676,d675,d332]
theorem d94:1 ≤ d92:= by
  norm_num [d92,d365,d676,d364,d675]
theorem d93:(2:ℚ) ≤ 1 + 10 * (d92 - 1):= by
  norm_num [d92,d365,d676,d364,d675]
theorem d191 (m:ℕ):0 < divisor m:= d624 _ _
theorem d159 (x:ℚ) (hx:1 ≤ x):0 < d153 x:= by
  have hxpos:0 < x:= by linarith
  unfold d153
  positivity
theorem d175 (m:ℕ) (hm:1 ≤ m):
    divisor m =
      (((19 * m - 1).factorial:ℕ):ℚ) * (((4 * m - 1).factorial:ℕ):ℚ) /
        ((((15 * m).factorial:ℕ):ℚ) * (((8 * m - 1).factorial:ℕ):ℚ)):= by
  have hf:(8 * m - 1) / 2 = 4 * m - 1:= by omega
  have hn:15 * m + (4 * m - 1) = 19 * m - 1:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d176:divisor 1 = (204 / 35:ℚ):= by
  norm_num [divisor,d618,d249,d247,Nat.factorial]
theorem d194 (k:ℕ):
    divisor (k + 2) = divisor (k + 1) * ratio ((k:ℚ) + 1):= by
  rw [d175 (k + 2) (by omega),d175 (k + 1) (by omega)]
  have hn:19 * (k + 2) - 1 = (19 * (k + 1) - 1) + 19:= by omega
  have hf:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hu:15 * (k + 2) = (15 * (k + 1)) + 15:= by omega
  have hv:8 * (k + 2) - 1 = (8 * (k + 1) - 1) + 8:= by omega
  have hn1:(19 * (k + 1) - 1) + 1 = 19 * (k + 1):= by omega
  have hf1:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  have hv1:(8 * (k + 1) - 1) + 1 = 8 * (k + 1):= by omega
  rw [hn,hf,hu,hv,
    d256 (19 * (k + 1) - 1) 19,
    d256 (4 * (k + 1) - 1) 4,
    d256 (15 * (k + 1)) 15,
    d256 (8 * (k + 1) - 1) 8,
    hn1,hf1,hv1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d193 (m:ℕ) (hm:1 ≤ m):
    divisor (m + 1) = divisor m * ratio (m:ℚ):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  simpa only [Nat.cast_add,Nat.cast_one] using d194 k
theorem d177 (m:ℕ) (hm:1 ≤ m):
    divisor m ≤ d618 (15 * m - 1) (8 * m):= by
  have ho:2 * (4 * m - 1) + 1 = 8 * m - 1:= by omega
  have he:2 * (4 * m - 1) + 2 = 8 * m:= by omega
  simpa only [divisor,ho,he] using
    d620 (15 * m) (4 * m - 1) (by omega)
end Math.B699.N24
namespace Math.B699.N24
theorem d642 (x:ℚ) (hx:0 ≤ x):
    1978419655660313589123979 * d153 (x + 1) * (x + 1 + 1) ^ 2 ≤
      28697814000000000000000 * d420 (x + 1) * (x + 1 + 2) ^ 2:= by
  apply sub_nonneg.mp
  calc
    0 ≤ 73872000 * (675699554996971565817227337458512392536064000 + x * (12551477065389233118015181024412561499697766400 + x * (110178114840236997968340549856127000382194365440 + x * (609560653394404120004625125147521983558653458944 + x * (2390103497679252740344983664920562906954790475456 + x * (7077408119955490412436529713096863298710595158720 + x * (16460769599474269447505914331622525471627569133392 + x * (30867904973236140454589702237327885264342754008544 + x * (47525472821924305526767448926575800967220466463700 + x * (60850184241810051987891010188112425397077203391532 + x * (65371811112000024055786247925977557949072311904823 + x * (59278105501151188553971960361026950330786610678042 + x * (45528523158101676541447168356012321068845797642124 + x * (29656186885900832892732356824045172779859052946128 + x * (16369386797407212401800809438192359084950326382250 + x * (7633621787592381729509256026047702357160988693500 + x * (2991209102674909950479524161502716024468976215000 + x * (976659006833281014421583207116803376572278872500 + x * (262502917384596113582178616572331821035137734375 + x * (57075485231761043250711072287042955153777656250 + x * (9788018845466899461166733318513665134093750000 + x * (1274257858279675397507418298317645062587500000 + x * (118336394800617475432417352309796300000000000 + x * (6983008256194585323836436789006600000000000 + x * (196755709047723548840727302688000000000000))))))))))))))))))))))))):= by positivity
    _ = 28697814000000000000000 * d420 (x + 1) * (x + 1 + 2) ^ 2 -
        1978419655660313589123979 * d153 (x + 1) * (x + 1 + 1) ^ 2:= by
      unfold d420 d153
      ring
theorem d366 (x:ℚ) (hx:0 ≤ x):
    66656238986904247241148750605161976377727974838251688265049756597279540249149 * d153 (x + 30) ≤
      1000000000000000000000000000000000000000000000000000000000000000000000000000 * d420 (x + 30):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 16000 * (372420896844984971058405833797184070374088400228185973465179278571759700483743740212333817487108338549142221615562047359222579200 + x * (734198576596523963923182577474492579869770988152507804454379118891411859092272411315420887464078238264882142882010248653991249920 + x * (428564677072324184820080674549187660383862036107426690297028317275262565789267548769907828191349196714461137772523614190810526976 + x * (136006763921231157095427600930607496707409171552666426329333431037107418324788053360483789632570857337023100155801996252432704640 + x * (28477827570402163342658762611858698495771636923743531486641901095721427172147231709213090035591803852176668459822187115956668912 + x * (4319452851297762231007442870775706572479275750840313010176055903489376603298501956722059928377631542149190916579162141988658976 + x * (500858885812157820427191344927689586256538605480268649614889893898097996024744640022444288351732653375684650987822634249319736 + x * (45941603371224223508628875968174226377221200474949491709600447541161334832921692728009419949959058777407643777603635909914104 + x * (3410595470091701375724006145306316144917952257369562601487935279960726228047941294615458118873868682114619013531453600317263 + x * (208155181828818474651061631122304867491382424489806268592630015294590340445748357678531075274755644061214984948225597966454 + x * (10556105937209507718749847479650739205231623071489696445992976263253524356547830059273641269269868724089222098340891857988 + x * (447892251472968288898805428105718507734840557729989814137864511531836454352325659779582448824221630292275859863740936456 + x * (15961097609144600712416134656087321868192069493468503315392420486713962700964138741144819103320014047734682079150294250 + x * (478260184365543283129166310680058090950699719829803293436685125903529360265107669432785386274940004813591303973744500 + x * (12032038929628559872299368198552021734851503743830140996477747255799566074172450730582544296868814208092989398337500 + x * (253078512103494405415401517919609538845355947093907960658399250115595293684060024372927448140247223610376559870000 + x * (4417786801481382227824664318521352452376273375476611773520479589670613854291738496804054062645420932242053359375 + x * (63278559139486963085923049570449266669660310953491518584663961046308673655656484244602735757907252379949843750 + x * (731366820327909923054148430786671903082056421919642312720752734670763905884670744870464467644057303443750000 + x * (6654194031828095566420676305576868889341824071131354042251093093900223677194773558065541738453383612500000 + x * (45892097463861955569076769343627609486937936392742457515524704658833101624655894806617466514100000000000 + x * (225542297961420249834674832827139066900967114352555735629053279780349750613314802761807764200000000000 + x * (703868678359400211217480730778766794732120609597821358976143970797411069103559204949936000000000000 + x * (1048500916393393055799664140810786592633101367922767439737910150815981566790533435424000000000000)))))))))))))))))))))))):= by positivity
    _ = 1000000000000000000000000000000000000000000000000000000000000000000000000000 * d420 (x + 30) -
        66656238986904247241148750605161976377727974838251688265049756597279540249149 * d153 (x + 30):= by
      unfold d420 d153
      ring
end Math.B699.N24
namespace Math.B699.N24
theorem d613 (x:ℚ) (hx:1 ≤ x):
    d332 * ((x + 1) / (x + 2)) ^ 2 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x hx
  have hmp:x + 2 ≠ 0:= ne_of_gt (by linarith:0 < x + 2)
  have hcert:= d642 (x - 1) (sub_nonneg.mpr hx)
  have hs:x - 1 + 1 = x:= by ring
  simp only [hs] at hcert
  apply sub_nonneg.mp
  have hid:ratio x - d332 * ((x + 1) / (x + 2)) ^ 2 =
      (28697814000000000000000 * d420 x * (x + 2) ^ 2 -
        1978419655660313589123979 * d153 x * (x + 1) ^ 2) /
      (28697814000000000000000 * d153 x * (x + 2) ^ 2):= by
    unfold ratio d332
    field_simp [ne_of_gt hden,hmp]
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d192 (m:ℕ) (hm:1 ≤ m):
    divisor m * (d332 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      divisor (m + 1):= by
  rw [d193 m hm]
  exact mul_le_mul_of_nonneg_left
    (d613 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
theorem d610 (x:ℚ) (hx:30 ≤ x):d365 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x (by linarith)
  have hcert:= d366 (x - 30) (sub_nonneg.mpr hx)
  have hs:x - 30 + 30 = x:= by ring
  simp only [hs] at hcert
  have hmid:d365 =
      (66656238986904247241148750605161976377727974838251688265049756597279540249149:ℚ) / 1000000000000000000000000000000000000000000000000000000000000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,ratio]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  simpa only [mul_comm (d420 x) (1000000000000000000000000000000000000000000000000000000000000000000000000000:ℚ)] using hcert
theorem d179 (m:ℕ) (hm:30 ≤ m):
    divisor m * d365 ≤ divisor (m + 1):= by
  rw [d193 m (by omega)]
  exact mul_le_mul_of_nonneg_left
    (d610 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
end Math.B699.N24
namespace Math.B699.N20
open Math.B699.N17
def d397 (F:ℕ → ℚ) (rate:ℚ) (m:ℕ):ℚ:= F m / rate ^ m
theorem d411 (F:ℕ → ℚ) (rate:ℚ) (m:ℕ)
    (hrate:0 < rate) (hF:0 < F m):0 < d397 F rate m:=
  div_pos hF (pow_pos hrate m)
theorem d413 (F:ℕ → ℚ) (rate inf:ℚ) (m:ℕ)
    (hrate:0 < rate) (hri:rate ≤ inf) (hF:0 ≤ F m)
    (hstep:F m * (inf * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤ F (m + 1)):
    d397 F rate m * (1 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      d397 F rate (m + 1):= by
  have hcoef:= mul_le_mul_of_nonneg_right hri
    (sq_nonneg ((((m:ℚ) + 1) / ((m:ℚ) + 2))))
  have hsmall:F m * (rate * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤ F (m + 1):=
    (mul_le_mul_of_nonneg_left hcoef hF).trans hstep
  have ht:rate ≠ 0:= ne_of_gt hrate
  have hp:rate ^ m ≠ 0:= pow_ne_zero _ ht
  have hd:(m:ℚ) + 2 ≠ 0:= by positivity
  calc
    _ = (F m * (rate * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2)) / rate ^ (m + 1):= by
      unfold d397
      rw [pow_succ rate m]
      field_simp [ht,hp,hd]
      <;> ring
    _ ≤ F (m + 1) / rate ^ (m + 1):=
      div_le_div_of_nonneg_right hsmall (pow_pos hrate _).le
    _ = d397 F rate (m + 1):= rfl
theorem d405 (F:ℕ → ℚ) (rate mid:ℚ) (m:ℕ)
    (hrate:0 < rate) (hstep:F m * mid ≤ F (m + 1)):
    d397 F rate m * (mid / rate) ≤ d397 F rate (m + 1):= by
  have ht:rate ≠ 0:= ne_of_gt hrate
  have hp:rate ^ m ≠ 0:= pow_ne_zero _ ht
  calc
    _ = (F m * mid) / rate ^ (m + 1):= by
      unfold d397
      rw [pow_succ rate m]
      field_simp [ht,hp]
      <;> ring
    _ ≤ F (m + 1) / rate ^ (m + 1):=
      div_le_div_of_nonneg_right hstep (pow_pos hrate _).le
    _ = d397 F rate (m + 1):= rfl
theorem d650 (F:ℕ → ℚ) (rate inf mid:ℚ) (K loss B m:ℕ)
    (hrate:0 < rate) (hri:rate ≤ inf) (hF:∀ k:ℕ,0 < F k) (hK:1 ≤ K)
    (hrough:∀ k:ℕ,1 ≤ k →
      F k * (inf * (((k:ℚ) + 1) / ((k:ℚ) + 2)) ^ 2) ≤ F (k + 1))
    (hmiddle:∀ k:ℕ,K ≤ k → F k * mid ≤ F (k + 1))
    (hR:1 ≤ mid / rate)
    (hlinear:2 ≤ 1 + (B:ℚ) * (mid / rate - 1))
    (hbase:1 ≤ (F 1 / rate * 4 / ((K:ℚ) + 1) ^ 2) * (2:ℚ) ^ loss)
    (hm:K + B * (loss + 1) ≤ m):rate ^ m < F m:= by
  have hraw:= d361
    (F:= d397 F rate) (R:= 1) (k0:= 1) (by norm_num)
    (fun k hk => d413 F rate inf k hrate hri (hF k).le (hrough k hk))
    (K - 1)
  have hindexK:1 + (K - 1) = K:= by omega
  have htel:F 1 / rate * 4 / ((K:ℚ) + 1) ^ 2 ≤ d397 F rate K:= by
    simpa only [one_pow,mul_one,hindexK,d397,pow_one,Nat.cast_one,
      show ((1:ℚ) + 1) ^ 2 = 4 by norm_num] using hraw
  have hbaseN:1 ≤ d397 F rate K * (2:ℚ) ^ loss:=
    hbase.trans (mul_le_mul_of_nonneg_right htel (by positivity))
  have hn:B * (loss + 1) ≤ m - K:= by omega
  have h:= d673 (F:= d397 F rate) (R:= mid / rate)
    (K:= K) (T:= loss) (B:= B) (n:= m - K)
    hR (d411 F rate K hrate (hF K)).le
    (fun k hk => d405 F rate mid k hrate (hmiddle k hk))
    hbaseN hlinear hn
  have hindex:K + (m - K) = m:= by omega
  have hgt:1 < d397 F rate m:= by simpa only [hindex] using h
  change 1 < F m / rate ^ m at hgt
  have hmul:= (lt_div_iff₀ (pow_pos hrate m)).mp hgt
  simpa only [one_mul] using hmul
end Math.B699.N20
namespace Math.B699.N24
open Math.B699.N79 Math.B699.N62
theorem d286:
    1 ≤ (divisor 1 / d676 * 4 / ((30:ℚ) + 1) ^ 2) * (2:ℚ) ^ 12:= by
  rw [d176]
  norm_num [d676,d675]
theorem d178 (m:ℕ) (hm:160 ≤ m):d675 ^ (15 * m) < divisor m:= by
  have h:= Math.B699.N20.d650
    divisor d676 d332 d365 30 12 10 m
    d679 d678 d191 (by decide)
    (fun k hk => d192 k hk) (fun k hk => d179 k hk)
    d94 d93 d286 (by omega)
  simpa only [d676,← pow_mul] using h
theorem d623 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:160 ≤ m):
    (41069 / 31250:ℚ) ^ (15 * m) < d618 (15 * m - delta) (8 * m + delta - 1):= by
  rcases hdelta with rfl | rfl
  · simpa only [d675,divisor,Nat.sub_zero,Nat.add_zero] using d178 m hm
  · have h:= (d178 m hm).trans_le (d177 m (by omega))
    simpa only [d675,Nat.add_sub_cancel] using h
theorem d491 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:160 ≤ m):
    (41069 / 31250:ℚ) ^ (15 * m) <
      (qContent (15 * m - delta) (8 * m + delta - 1) (15 * m - delta):ℚ):= by
  exact (d623 delta m hdelta hm).trans_le
    (d622 (15 * m - delta) (8 * m + delta - 1))
end Math.B699.N24
namespace Math.B699.N48
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N64
def d147:ℚ:= (41069 / 31250:ℚ) ^ 15
noncomputable def qEval (m:ℕ) (row:Bool):ℚ:=
  actualQ 23 15 (rowDelta row) m (1 / 9)
noncomputable def eEval (m:ℕ) (row:Bool):ℚ:=
  actualE 23 15 (rowDelta row) m (1 / 9)
noncomputable def content (m:ℕ) (row:Bool):ℚ:=
  (qContent (15 * m - rowDelta row) (8 * m + rowDelta row - 1)
    (15 * m - rowDelta row):ℚ)
def qRow (m:ℕ) (row:Bool):ℤ:= d16 (15 * m) (8 * m - 1) 1 9 row
def rowError (m:ℕ) (row:Bool):ℤ:=
  (9:ℤ) ^ (23 * m) * d15 (15 * m) (8 * m - 1) 1 9 row -
    (8:ℤ) ^ (23 * m) * qRow m row
theorem d148:0 < d147:= by norm_num [d147]
theorem d149 (m:ℕ) (hm:160 ≤ m) (row:Bool):
    d147 ^ m ≤ content m row:= by
  have h:= Math.B699.N24.d491
    (rowDelta row) m (d644 row) hm
  simpa only [d147,content,← pow_mul] using le_of_lt h
theorem d568 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (qRow m row:ℚ) =
      (9:ℚ) ^ (15 * m - rowDelta row) * qEval m row:= by
  simpa only [content,qRow,qEval] using
    d43 m hm row
theorem d234 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (rowError m row:ℚ) =
      (9:ℚ) ^ (8 * m + rowDelta row - 1) * eEval m row:= by
  simpa only [content,rowError,qRow,eEval,one_pow,mul_one] using
    d53 m hm row
theorem d42 (m:ℕ) (hm:160 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 ≤ BQ) (hQ:|qEval m row| ≤ BQ ^ m):
    d147 ^ m * |(qRow m row:ℚ)| ≤ ((9:ℚ) ^ 15 * BQ) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((9:ℚ) ^ (15 * m - rowDelta row))
    (qRow m row) (qEval m row) (BQ ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d568 m (by omega) row) hQ
  calc
    _ ≤ (9:ℚ) ^ (15 * m - rowDelta row) * BQ ^ m:= h
    _ ≤ (9:ℚ) ^ (15 * m) * BQ ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 9) (Nat.sub_le _ _))
        (pow_nonneg hBQ m)
    _ = ((9:ℚ) ^ 15 * BQ) ^ m:= by rw [mul_pow,← pow_mul]
theorem d23 (m:ℕ) (hm:160 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 ≤ BE) (hE:|eEval m row| ≤ BE ^ m):
    d147 ^ m * |(rowError m row:ℚ)| ≤ ((9:ℚ) ^ 8 * BE) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((9:ℚ) ^ (8 * m + rowDelta row - 1))
    (rowError m row) (eEval m row) (BE ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (by positivity) (d234 m (by omega) row) hE
  have hexp:8 * m + rowDelta row - 1 ≤ 8 * m:= by
    rcases d644 row with hr | hr <;> rw [hr] <;> omega
  calc
    _ ≤ (9:ℚ) ^ (8 * m + rowDelta row - 1) * BE ^ m:= h
    _ ≤ (9:ℚ) ^ (8 * m) * BE ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 9) hexp) (pow_nonneg hBE m)
    _ = ((9:ℚ) ^ 8 * BE) ^ m:= by rw [mul_pow,← pow_mul]
theorem d35 (m e f A C:ℕ)
    (hm:1 ≤ m) (he:46 * m ≤ e) (hf:69 * m ≤ f) (hC:1 ≤ C)
    (hgap:|(3:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    ∃ row:Bool,(9:ℤ) ^ (23 * m) ≤
      24 * |qRow m row| +
        |rowError m row| * |(2:ℤ) ^ (f - 69 * m) * (C:ℤ)|:= by
  have hp:(9:ℕ) ^ (23 * m) = (3:ℕ) ^ (46 * m):= by
    calc
      _ = ((3:ℕ) ^ 2) ^ (23 * m):= by norm_num
      _ = (3:ℕ) ^ (46 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hq:(8:ℕ) ^ (23 * m) = (2:ℕ) ^ (69 * m):= by
    calc
      _ = ((2:ℕ) ^ 3) ^ (23 * m):= by norm_num
      _ = (2:ℕ) ^ (69 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hPnat:(9:ℕ) ^ (23 * m) * (3 ^ (e - 46 * m) * A) = 3 ^ e * A:= by
    rw [hp]
    exact Math.B699.N19.d244 3 e (46 * m) A he
  have hQnat:(8:ℕ) ^ (23 * m) * (2 ^ (f - 69 * m) * C) = 2 ^ f * C:= by
    rw [hq]
    exact Math.B699.N19.d244 2 f (69 * m) C hf
  have hPint:(9:ℤ) ^ (23 * m) * ((3:ℤ) ^ (e - 46 * m) * (A:ℤ)) =
      (3:ℤ) ^ e * (A:ℤ):= by exact_mod_cast hPnat
  have hQint:(8:ℤ) ^ (23 * m) * ((2:ℤ) ^ (f - 69 * m) * (C:ℤ)) =
      (2:ℤ) ^ f * (C:ℤ):= by exact_mod_cast hQnat
  have hgap':|(9:ℤ) ^ (23 * m) * ((3:ℤ) ^ (e - 46 * m) * (A:ℤ)) -
      (8:ℤ) ^ (23 * m) * ((2:ℤ) ^ (f - 69 * m) * (C:ℤ))| ≤ 24:= by
    rw [hPint,hQint]
    exact hgap
  have hV:(2:ℤ) ^ (f - 69 * m) * (C:ℤ) ≠ 0:= by
    apply mul_ne_zero (pow_ne_zero _ (by decide:(2:ℤ) ≠ 0))
    exact_mod_cast (by omega:C ≠ 0)
  obtain ⟨row,_hne,hlower⟩:= d21
    (15 * m) (8 * m - 1) (by omega) 1 9
    (r:= (9:ℤ) ^ (23 * m)) (s:= (8:ℤ) ^ (23 * m))
    (a:= 1) (b:= 1)
    (U:= (3:ℤ) ^ (e - 46 * m) * (A:ℤ))
    (V:= (2:ℤ) ^ (f - 69 * m) * (C:ℤ)) (D:= 24)
    (by decide) (by decide) (pow_nonneg (by decide) _)
    (by decide) (by decide) hV hgap'
  exact ⟨row,by simpa only [qRow,rowError,mul_one,one_mul] using hlower⟩
end Math.B699.N48
namespace Math.B699.N48
def d510:ℚ:= (9:ℚ) ^ 23 * d147
def d501 (BQ:ℚ):ℚ:= (9:ℚ) ^ 15 * BQ
def qRate (BQ:ℚ):ℚ:= d510 / d501 BQ
def d704:ℚ:= ((9:ℚ) * 8) ^ 23 * d147
def d703 (BE:ℚ):ℚ:= (9:ℚ) ^ 8 * BE
def wRate (BE:ℚ):ℚ:= d704 / d703 BE
theorem d45 (m:ℕ) (hm:160 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 < BQ) (hQ:|qEval m row| ≤ BQ ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m):
    2 * (24 * |(qRow m row:ℚ)|) < (9:ℚ) ^ (23 * m):= by
  have hden:0 < d501 BQ:= by unfold d501; positivity
  have hnum:(48:ℚ) * d501 BQ ^ m < d510 ^ m:= by
    calc
      _ < qRate BQ ^ m * d501 BQ ^ m:=
        mul_lt_mul_of_pos_right hA (pow_pos hden m)
      _ = d510 ^ m:=
        Math.B699.N39.d612 d510 (d501 BQ)
          (ne_of_gt hden) m
  have hsmall:(48:ℚ) * ((9:ℚ) ^ 15 * BQ) ^ m <
      (9:ℚ) ^ (23 * m) * d147 ^ m:= by
    calc
      _ < d510 ^ m:= hnum
      _ = (9:ℚ) ^ (23 * m) * d147 ^ m:= by
        simp only [d510,mul_pow,← pow_mul]
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((9:ℚ) ^ (23 * m)) 48 |(qRow m row:ℚ)|
    (((9:ℚ) ^ 15 * BQ) ^ m) (pow_pos d148 m) (by norm_num)
    (d42 m hm row BQ hBQ.le hQ) hsmall
  nlinarith only [h]
theorem d27 (m:ℕ) (hm:160 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 < BE) (hE:|eEval m row| ≤ BE ^ m)
    (V Nq:ℕ) (hNV:(8:ℚ) ^ (23 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    2 * (|(rowError m row:ℚ)| * (V:ℚ)) < (9:ℚ) ^ (23 * m):= by
  have hden:0 < d703 BE:= by unfold d703; positivity
  have hsmall:(2 * (V:ℚ)) * d703 BE ^ m <
      (9:ℚ) ^ (23 * m) * d147 ^ m:= by
    apply (Rat.mul_lt_mul_right
      (pow_pos (by norm_num:(0:ℚ) < 8) (23 * m))).mp
    calc
      (2 * (V:ℚ)) * d703 BE ^ m * (8:ℚ) ^ (23 * m) =
          (2 * (Nq:ℚ)) * d703 BE ^ m:= by rw [← hNV]; ring
      _ < wRate BE ^ m * d703 BE ^ m:=
        mul_lt_mul_of_pos_right hNsmall (pow_pos hden m)
      _ = d704 ^ m:=
        Math.B699.N39.d612 d704 (d703 BE)
          (ne_of_gt hden) m
      _ = ((9:ℚ) ^ (23 * m) * d147 ^ m) * (8:ℚ) ^ (23 * m):= by
        simp only [d704,mul_pow,← pow_mul]
        ring
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((9:ℚ) ^ (23 * m)) (2 * (V:ℚ))
    |(rowError m row:ℚ)| (d703 BE ^ m)
    (pow_pos d148 m) (by positivity)
    (d23 m hm row BE hBE.le hE) hsmall
  nlinarith only [h]
theorem d36 (m:ℕ) (hm:160 ≤ m) (row:Bool)
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:|qEval m row| ≤ BQ ^ m) (hE:|eEval m row| ≤ BE ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m)
    (V Nq:ℕ) (hNV:(8:ℚ) ^ (23 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    24 * |qRow m row| + |rowError m row| * (V:ℤ) < (9:ℤ) ^ (23 * m):= by
  have h:= Math.B699.N39.d674
    (24 * |(qRow m row:ℚ)|) (|(rowError m row:ℚ)| * (V:ℚ))
    ((9:ℚ) ^ (23 * m))
    (d45 m hm row BQ hBQ hQ hA)
    (d27 m hm row BE hBE hE V Nq hNV hNsmall)
  exact_mod_cast h
end Math.B699.N48
namespace Math.B699.N48
open Math.B699.N6
theorem d239
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:∀ m:ℕ,160 ≤ m → ∀ row:Bool,|qEval m row| ≤ BQ ^ m)
    (hE:∀ m:ℕ,160 ≤ m → ∀ row:Bool,|eEval m row| ≤ BE ^ m)
    (hAone:1 ≤ qRate BQ) (hAbase:(48:ℚ) < qRate BQ ^ 162)
    (hW:(d684:ℚ) ≤ wRate BE)
    (hprevious:d684 ^ (d682 - 1) ≤ 4 * d683)
    (hrateP:3 ^ 46000 ≤ d684 ^ 774)
    (hbaseP:(3 ^ 46000) ^ d682 ≤ d683 ^ 774)
    (hlookP:4 ^ 774 * (3 ^ 46000) ^ (d682 + 1) ≤ d684 ^ (774 * d682))
    (hrateQ:2 ^ 69000 ≤ d684 ^ 732)
    (hbaseQ:(2 ^ 69000) ^ d682 ≤ d683 ^ 732)
    (hlookQ:4 ^ 732 * (2 ^ 69000) ^ (d682 + 1) ≤ d684 ^ (732 * d682))
    (Y e f A C:ℕ) (hY:d683 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 3 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(3:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 226 ≤ A ^ 1000 ∨ Y ^ 268 ≤ C ^ 1000:= by
  by_cases hP:Y ^ 226 ≤ A ^ 1000
  · exact Or.inl hP
  by_cases hQcofactor:Y ^ 268 ≤ C ^ 1000
  · exact Or.inr hQcofactor
  exfalso
  have hsmallP:A ^ 1000 < Y ^ 226:= Nat.lt_of_not_ge hP
  have hsmallQ:C ^ 1000 < Y ^ 268:= Nat.lt_of_not_ge hQcofactor
  let m:= d681 Y
  obtain ⟨he,hf⟩:= d246 Y e f A C hY hprevious
    hrateP hbaseP hlookP hrateQ hbaseQ hlookQ hwindowP hwindowQ hsmallP hsmallQ
  change 46 * m < e at he
  change 69 * m < f at hf
  have hm:160 ≤ m:= d331 Y hY hprevious
  have hmM:162 ≤ m:= d330 Y hY hprevious
  have hAm:(48:ℚ) < qRate BQ ^ m:=
    lt_of_lt_of_le hAbase (pow_le_pow_right₀ hAone hmM)
  have hthreshold:(4:ℚ) * (Y:ℚ) < (d684:ℚ) ^ m:= by
    have h:= d345 d684 Y d685
    change 4 * Y < d684 ^ m at h
    exact_mod_cast h
  have hWm:(4:ℚ) * (Y:ℚ) < wRate BE ^ m:=
    lt_of_lt_of_le hthreshold (pow_le_pow_left₀ (Nat.cast_nonneg d684) hW m)
  let V:ℕ:= 2 ^ (f - 69 * m) * C
  let Nq:ℕ:= 2 ^ f * C
  have hNVnat:(8:ℕ) ^ (23 * m) * V = Nq:= by
    have hpow:(8:ℕ) ^ (23 * m) = (2:ℕ) ^ (69 * m):= by
      calc
        _ = ((2:ℕ) ^ 3) ^ (23 * m):= by norm_num
        _ = (2:ℕ) ^ (69 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
    dsimp only [V,Nq]
    rw [hpow]
    exact Math.B699.N19.d244 2 f (69 * m) C (Nat.le_of_lt hf)
  have hNV:(8:ℚ) ^ (23 * m) * (V:ℚ) = (Nq:ℚ):= by exact_mod_cast hNVnat
  have hNsmall:2 * (Nq:ℚ) < wRate BE ^ m:= by
    have hN:(Nq:ℚ) ≤ 2 * (Y:ℚ):= by exact_mod_cast hupperQ
    linarith
  obtain ⟨row,hlower⟩:= d35 m e f A C
    (by omega) (Nat.le_of_lt he) (Nat.le_of_lt hf) hC hgap
  have hVcast:(2:ℤ) ^ (f - 69 * m) * (C:ℤ) = (V:ℤ):= by
    dsimp only [V]
    simp only [Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have hVabs:|(2:ℤ) ^ (f - 69 * m) * (C:ℤ)| = (V:ℤ):= by
    rw [hVcast,abs_of_nonneg (Int.natCast_nonneg V)]
  have hlow:(9:ℤ) ^ (23 * m) ≤
      24 * |qRow m row| + |rowError m row| * (V:ℤ):= by
    simpa only [hVabs] using hlower
  have hstrict:= d36 m hm row BQ BE hBQ hBE
    (hQ m hm row) (hE m hm row) hAm V Nq hNV hNsmall
  exact (not_lt_of_ge hlow) hstrict
end Math.B699.N48
universe u
namespace Math.B699.N26
open scoped BigOperators
open Math.B699.N62
theorem d124 {R:Type u} [Semiring R]
    (n:ℕ) (a:ℕ → ℤ) (f:ℤ →+* R) (z:R):
    (d118 n a).eval₂ f z =
      ∑ r ∈ Finset.range (n + 1),f (a r) * z ^ r:= by
  classical
  simp only [d118,Polynomial.eval₂_finsetSum,
    Polynomial.eval₂_monomial]
theorem d122 {R:Type u} [Semiring R]
    (a:ℕ → ℤ) (f:ℤ →+* R) (z:R):
    (d118 7 a).eval₂ f z =
      f (a 0) * z ^ 0 +
      f (a 1) * z ^ 1 +
      f (a 2) * z ^ 2 +
      f (a 3) * z ^ 3 +
      f (a 4) * z ^ 4 +
      f (a 5) * z ^ 5 +
      f (a 6) * z ^ 6 +
      f (a 7) * z ^ 7:= by
  rw [d124]
  simp only [Finset.sum_range_succ,Finset.sum_range_zero,zero_add]
theorem d123 {R:Type u} [Semiring R]
    (a:ℕ → ℤ) (f:ℤ →+* R) (z:R)
    (c0 c1 c2 c3 c4 c5 c6 c7:ℤ)
    (h0:a 0 = c0) (h1:a 1 = c1) (h2:a 2 = c2) (h3:a 3 = c3)
    (h4:a 4 = c4) (h5:a 5 = c5) (h6:a 6 = c6) (h7:a 7 = c7):
    (d118 7 a).eval₂ f z =
      f c0 * z ^ 0 +
      f c1 * z ^ 1 +
      f c2 * z ^ 2 +
      f c3 * z ^ 3 +
      f c4 * z ^ 4 +
      f c5 * z ^ 5 +
      f c6 * z ^ 6 +
      f c7 * z ^ 7:= by
  rw [d122,h0,h1,h2,h3,h4,h5,h6,h7]
end Math.B699.N26
universe u
namespace Math.B699.N27
open scoped BigOperators
open Math.B699.N62
open Math.B699.N26
theorem d120 {R:Type u} [Semiring R]
    (a:ℕ → ℤ) (f:ℤ →+* R) (z:R):
    (d118 8 a).eval₂ f z =
      f (a 0) * z ^ 0 +
      f (a 1) * z ^ 1 +
      f (a 2) * z ^ 2 +
      f (a 3) * z ^ 3 +
      f (a 4) * z ^ 4 +
      f (a 5) * z ^ 5 +
      f (a 6) * z ^ 6 +
      f (a 7) * z ^ 7 +
      f (a 8) * z ^ 8:= by
  rw [d124]
  simp only [Finset.sum_range_succ,Finset.sum_range_zero,zero_add]
theorem d121 {R:Type u} [Semiring R]
    (a:ℕ → ℤ) (f:ℤ →+* R) (z:R)
    (c0 c1 c2 c3 c4 c5 c6 c7 c8:ℤ)
    (h0:a 0 = c0) (h1:a 1 = c1) (h2:a 2 = c2) (h3:a 3 = c3)
    (h4:a 4 = c4) (h5:a 5 = c5) (h6:a 6 = c6) (h7:a 7 = c7)
    (h8:a 8 = c8):
    (d118 8 a).eval₂ f z =
      f c0 * z ^ 0 +
      f c1 * z ^ 1 +
      f c2 * z ^ 2 +
      f c3 * z ^ 3 +
      f c4 * z ^ 4 +
      f c5 * z ^ 5 +
      f c6 * z ^ 6 +
      f c7 * z ^ 7 +
      f c8 * z ^ 8:= by
  rw [d120,h0,h1,h2,h3,h4,h5,h6,h7,h8]
end Math.B699.N27
namespace Math.B699.N36
open Math.B699.N62 Math.B699.N64
def d108 (n k:ℕ):ℕ:=
  if k ≤ n then n.factorial / (k.factorial * (n - k).factorial) else 0
theorem d110 (n k:ℕ):Nat.choose n k = d108 n k:= by
  by_cases hk:k ≤ n
  · simpa only [d108,if_pos hk] using
      (Nat.choose_eq_factorial_div_factorial hk)
  · simp only [d108,if_neg hk]
    exact Nat.choose_eq_zero_of_lt (Nat.lt_of_not_ge hk)
def d285 (A B C r:ℕ):ℤ:=
  (-1:ℤ) ^ r * (d108 (A + r) r:ℤ) *
    (d108 (A + B + C + 1) (A + C + r + 1):ℤ)
theorem d205 (A B C:ℕ):
    d204 A B C = d285 A B C:= by
  funext r
  simp only [d204,d285,d110]
theorem d13 (c d delta m:ℕ) (z:ℚ):
    actualE c d delta m z =
      (d118 ((c - d) * m + delta - 1)
        (d285 (d * m - delta) ((c - d) * m + delta - 1)
          (d * m - delta))).eval₂ (Int.castRingHom ℚ) z:= by
  simp only [actualE,d209,d205]
end Math.B699.N36
namespace Math.B699.N27
open Math.B699.N36
theorem d125:d285 14 8 14 0 = (38608020:ℤ):= by
  norm_num [d285,d108]
end Math.B699.N27
namespace Math.B699.N27
open Math.B699.N36
theorem d126:d285 14 8 14 1 = (-154432080:ℤ):= by
  norm_num [d285,d108]
theorem d127:d285 14 8 14 2 = (278974080:ℤ):= by
  norm_num [d285,d108]
theorem d128:d285 14 8 14 3 = (-296409960:ℤ):= by
  norm_num [d285,d108]
theorem d129:d285 14 8 14 4 = (202097700:ℤ):= by
  norm_num [d285,d108]
theorem d130:d285 14 8 14 5 = (-90349560:ℤ):= by
  norm_num [d285,d108]
theorem d131:d285 14 8 14 6 = (25814160:ℤ):= by
  norm_num [d285,d108]
theorem d132:d285 14 8 14 7 = (-4302360:ℤ):= by
  norm_num [d285,d108]
theorem d133:d285 14 8 14 8 = (319770:ℤ):= by
  norm_num [d285,d108]
end Math.B699.N27
namespace Math.B699.N27
def d617:ℚ:=
    (Int.castRingHom ℚ) (38608020:ℤ) * (1 / 9:ℚ) ^ 0 +
    (Int.castRingHom ℚ) (-154432080:ℤ) * (1 / 9:ℚ) ^ 1 +
    (Int.castRingHom ℚ) (278974080:ℤ) * (1 / 9:ℚ) ^ 2 +
    (Int.castRingHom ℚ) (-296409960:ℤ) * (1 / 9:ℚ) ^ 3 +
    (Int.castRingHom ℚ) (202097700:ℤ) * (1 / 9:ℚ) ^ 4 +
    (Int.castRingHom ℚ) (-90349560:ℤ) * (1 / 9:ℚ) ^ 5 +
    (Int.castRingHom ℚ) (25814160:ℤ) * (1 / 9:ℚ) ^ 6 +
    (Int.castRingHom ℚ) (-4302360:ℤ) * (1 / 9:ℚ) ^ 7 +
    (Int.castRingHom ℚ) (319770:ℤ) * (1 / 9:ℚ) ^ 8
theorem d628:
    d617 = (117258057456010:ℚ) / 4782969:= by
  norm_num [d617,Int.coe_castRingHom]
end Math.B699.N27
namespace Math.B699.N27
open Math.B699.N62 Math.B699.N36
theorem d116:
    (d118 8 (d285 14 8 14)).eval₂
      (Int.castRingHom ℚ) (1 / 9) = (117258057456010:ℚ) / 4782969:= by
  have hstage:
      (d118 8 (d285 14 8 14)).eval₂
        (Int.castRingHom ℚ) (1 / 9) = d617:=
    d121
      (d285 14 8 14) (Int.castRingHom ℚ) (1 / 9)
      38608020 (-154432080) 278974080 (-296409960) 202097700 (-90349560) 25814160 (-4302360) 319770
      d125 d126 d127 d128 d129 d130 d131 d132 d133
  exact Eq.trans hstage d628
end Math.B699.N27
namespace Math.B699.N27
open Math.B699.N62 Math.B699.N64
open Math.B699.N36
theorem d25:
    actualE 23 15 1 1 (1 / 9) = (117258057456010:ℚ) / 4782969:= by
  have hfast:actualE 23 15 1 1 (1 / 9) =
      (d118 8 (d285 14 8 14)).eval₂
        (Int.castRingHom ℚ) (1 / 9):=
    Math.B699.N36.d13 23 15 1 1 (1 / 9)
  exact Eq.trans hfast d116
end Math.B699.N27
namespace Math.B699.N16
def d424 (m:ℚ):ℚ:=
  (38 * m + 1) * (38 * m + 2) * (38 * m + 3) * (38 * m + 4) * (38 * m + 5) * (38 * m + 6) * (38 * m + 7) * (38 * m + 8) * (38 * m + 9) * (38 * m + 10) * (38 * m + 11) * (38 * m + 12) * (38 * m + 13) * (38 * m + 14) * (38 * m + 15) * (38 * m + 16) * (38 * m + 17) * (38 * m + 18) * (38 * m + 19) * (38 * m + 20) * (38 * m + 21) * (38 * m + 22) * (38 * m + 23) * (38 * m + 24) * (38 * m + 25) * (38 * m + 26) * (38 * m + 27) * (38 * m + 28) * (38 * m + 29) * (38 * m + 30) * (38 * m + 31) * (38 * m + 32) * (38 * m + 33) * (38 * m + 34) * (38 * m + 35) * (38 * m + 36) * (38 * m + 37)
def d155 (m:ℚ):ℚ:=
  (15 * m + 1) * (15 * m + 2) * (15 * m + 3) * (15 * m + 4) * (15 * m + 5) * (15 * m + 6) * (15 * m + 7) * (15 * m + 8) * (15 * m + 9) * (15 * m + 10) * (15 * m + 11) * (15 * m + 12) * (15 * m + 13) * (15 * m + 14) * (15 * m + 1) * (15 * m + 2) * (15 * m + 3) * (15 * m + 4) * (15 * m + 5) * (15 * m + 6) * (15 * m + 7) * (15 * m + 8) * (15 * m + 9) * (15 * m + 10) * (15 * m + 11) * (15 * m + 12) * (15 * m + 13) * (15 * m + 14) * (8 * m + 1) * (8 * m + 2) * (8 * m + 3) * (8 * m + 4) * (8 * m + 5) * (8 * m + 6) * (8 * m + 7)
def d600 (m:ℚ):ℚ:=
  38 * d424 m /
    (8 * 15 ^ 2 * m * (m + 1) * d155 m)
theorem d101 (x:ℚ) (hx:0 ≤ x):
    38 * 191751059232884086668491363525390625 * (x + 3) * d424 (x + 1) ≤
      64129340766667961004998043349750267214506111671353344 * 8 * 15 ^ 2 * (x + 2) ^ 3 * d155 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 174626316288000000 * (1903139924356617609550013200361382898937643300383986979017412859100571622969016320000 + x * (46837993467208038603096777861250221334488908857640263508241456021232936823144838144000 + x * (559788131567413464296497105690984465712244359260129847638238455649584345299853712870400 + x * (4328444185518785535930753384650518437285643772146102187055608854016957306472696498397440 + x * (24338857839565261878908878878095542598351568977914530917269696482529006785994929163551552 + x * (106061896518866727962057687105396804196901853791010798240539857373757664397056611578875600 + x * (372747472443468654370626566767137466251166326958113633603119523522558940318526960163379296 + x * (1085548724163244262452159789475288840187764141713022901525566083866238332755325853488661240 + x * (2671382867940362715416154435391556212966349886525353228733708217715510677322101336885909764 + x * (5636360459533697236956798969444959397665133961915739279301877498049085819521409072153650045 + x * (10310478591224897150892767791897459880819297278341896547582529016361210547249326354546288536 + x * (16494756251619302721954000733016203125186964134294989443620818476690760517552517748946113445 + x * (23236040087401444521521154181839861581137005198758687149507287615379840229234912451585505354 + x * (28977400995329524488394319187585685402040030018316343615948718983634425285062706358398272230 + x * (32126363700934074295148049046940883758573677021107112451744284179051441784757175280930796688 + x * (31766488109105092911457442397776823970174624014277305101665099624500696524479380391795182250 + x * (28081452179251235848034026785807109019802261991652997153559645958270333256339736683675247000 + x * (22229387207884328224482254649227710455214689212206057634720980131378768801680420464360273125 + x * (15772924723685391889300787672217007844986936972989645814542582584561191241346670987825895000 + x * (10034888714302542355373426565679740255339430663493211350367438759530134851140617405001953125 + x * (5722577645771962638124154657918807107778944755816485929234687757102376454259742856207031250 + x * (2922351021180233644983336261465061325419369683611158763201996649940633862594311634156250000 + x * (1334202546145286468608196805136425415173799796335817146113559736893788436278041402156250000 + x * (543281109557060466191960926050655042580230710073624401691266528829305927688733510742187500 + x * (196671858245932795847539889565618887104881122248586698365028367089411775995895578125000000 + x * (63030807700144165826991841057103712591225856915851469119493977238530837133469487304687500 + x * (17787977832667555088890657130227354456153932456485879618781655432672253108480185546875000 + x * (4390390982004785867975436586425463493100364399231488778456605242025096456860961914062500 + x * (939539694778788725761719667314028602563480387214500070145633959615397200131835937500000 + x * (172394229934031447101793413525098865504839126815207649100942900838374503781127929687500 + x * (26730331028129341207591122077155700783906455793374104012444521812735959429931640625000 + x * (3434701706946471130350012883132770040435656312201291499386450946124115371704101562500 + x * (355955395790910354229581083297710653133345675566476856036485183638039398193359375000 + x * (28590427783718254124769297174285091012419172258762592793386501508453369140625000000 + x * (1670073588409406736750880498675591611153794485800277703377644517199707031250000000 + x * (63119693223957421829871365373274823137748846060582519026809667968750000000000000 + x * (1158578637808315100262511269342916831867422391459811349402539062500000000000000))))))))))))))))))))))))))))))))))))):= by positivity
    _ = 64129340766667961004998043349750267214506111671353344 * 8 * 15 ^ 2 * (x + 2) ^ 3 * d155 (x + 1) -
        38 * 191751059232884086668491363525390625 * (x + 3) * d424 (x + 1):= by
      unfold d424 d155
      ring
theorem d605 (m:ℚ) (hm:1 ≤ m):
    d600 m ≤ beta 23 15 * (m + 1) ^ 2 / (m * (m + 2)):= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hcert:= d101 (m - 1) (sub_nonneg.mpr hm)
  have hs₁:m - 1 + 1 = m:= by ring
  have hs₂:m - 1 + 2 = m + 1:= by ring
  have hs₃:m - 1 + 3 = m + 2:= by ring
  simp only [hs₁,hs₂,hs₃] at hcert
  have hW:0 < d155 m:= by
    unfold d155
    positivity
  have hbeta:beta 23 15 = (64129340766667961004998043349750267214506111671353344:ℚ) / 191751059232884086668491363525390625:= by norm_num [beta]
  rw [hbeta]
  exact d609 (by norm_num) (by norm_num) (by norm_num)
    hmpos hW hcert
theorem d276 (k:ℕ):
    d254 23 15 0 (k + 2) =
      d254 23 15 0 (k + 1) * d600 ((k:ℚ) + 1):= by
  change (((38 * (k + 2)).factorial:ℕ):ℚ) /
      (((((15 * (k + 2)).factorial:ℕ):ℚ) ^ 2) *
        (((8 * (k + 2) - 1).factorial:ℕ):ℚ)) =
    (((38 * (k + 1)).factorial:ℕ):ℚ) /
      (((((15 * (k + 1)).factorial:ℕ):ℚ) ^ 2) *
        (((8 * (k + 1) - 1).factorial:ℕ):ℚ)) * d600 ((k:ℚ) + 1)
  have ha:38 * (k + 2) = 38 * (k + 1) + 38:= by omega
  have hd:15 * (k + 2) = 15 * (k + 1) + 15:= by omega
  have hb:8 * (k + 2) - 1 = (8 * (k + 1) - 1) + 8:= by omega
  have hp:(8 * (k + 1) - 1) + 1 = 8 * (k + 1):= by omega
  rw [ha,hd,hb,d256 (38 * (k + 1)) 38,
    d256 (15 * (k + 1)) 15,
    d256 (8 * (k + 1) - 1) 8,hp]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d600 d424 d155
  field_simp
  <;> ring
theorem d271 (m:ℕ) (hm:1 ≤ m):
    d254 23 15 0 (m + 1) ≤ d254 23 15 0 m *
      (beta 23 15 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  rw [d276]
  have hk:0 ≤ (k:ℚ):= Nat.cast_nonneg k
  have hratio:= d605 ((k:ℚ) + 1) (by linarith)
  have hmul:= mul_le_mul_of_nonneg_left hratio (d255 23 15 0 (k + 1)).le
  simpa only [Nat.cast_add,Nat.cast_one] using hmul
theorem d266 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 23 15 delta (m + 1) ≤ d254 23 15 delta m *
      (beta 23 15 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  rcases hdelta with rfl | rfl
  · exact d271 m hm
  · rw [d259 23 15 (m + 1) (by norm_num) (by norm_num) (by omega),
      d259 23 15 m (by norm_num) (by norm_num) (by omega)]
    have hmul:= mul_le_mul_of_nonneg_left (d271 m hm)
      (show (0:ℚ) ≤ (15:ℚ) ^ 2 / ((38:ℚ) * (8:ℚ)) by norm_num)
    convert hmul using 1 <;> norm_num [mul_assoc] <;> rfl
theorem d281 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 23 15 delta m <
      (2 * d254 23 15 delta 1 / beta 23 15) * beta 23 15 ^ m:= by
  exact d672 (by norm_num [beta]) (d255 23 15 delta 1)
    (fun n hn => d266 delta n hdelta hn) hm
end Math.B699.N16
namespace Math.B699.N48
open Math.B699.N64 Math.B699.N58
open Math.B699.N65 Math.B699.N18 Math.B699.N66
open Math.B699.N16
def qLambda:ℚ:= 50045175481493571025 / 9903520314283042199192993792
def eLambda:ℚ:= 46880976166089921083 / 79228162514264337593543950336
def qBase:ℚ:= beta 23 15 * qLambda
def eBase:ℚ:= beta 23 15 * eLambda
theorem d309:0 < qLambda ∧ 0 < eLambda ∧ 0 < qBase ∧ 0 < eBase:= by
  norm_num [qLambda,eLambda,qBase,eBase,beta]
theorem d319 (F K beta lam weight:ℚ) (m:ℕ)
    (hm:1 ≤ m) (hbeta:0 ≤ beta) (hlam:0 ≤ lam) (hweight:0 ≤ weight)
    (hF:F ≤ K * beta ^ m) (hcap:K * weight ≤ lam):
    F * (lam ^ (m - 1) * weight) ≤ (beta * lam) ^ m:= by
  calc
    _ ≤ (K * beta ^ m) * (lam ^ (m - 1) * weight):=
      mul_le_mul_of_nonneg_right hF (mul_nonneg (pow_nonneg hlam _) hweight)
    _ = (beta ^ m * lam ^ (m - 1)) * (K * weight):= by ring
    _ ≤ (beta ^ m * lam ^ (m - 1)) * lam:=
      mul_le_mul_of_nonneg_left hcap (mul_nonneg (pow_nonneg hbeta _) (pow_nonneg hlam _))
    _ = (beta * lam) ^ m:= by
      simp only [mul_pow]
      rw [mul_assoc,← pow_succ,Nat.sub_add_cancel hm]
theorem d46 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (qWeight 23 15 delta (1 / 9)) (qCore 23 15 (1 / 9)))
    (hcap:2 * |actualQ 23 15 delta 1 (1 / 9)| ≤ beta 23 15 * lam):
    |actualQ 23 15 delta m (1 / 9)| ≤ (beta 23 15 * lam) ^ m:= by
  have hd:delta ≤ 15:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 23 15:= by norm_num [beta]
  have hw:0 ≤ moment (qWeight 23 15 delta (1 / 9)):=
    d77 (d146 23 15 delta (1 / 9) (by norm_num))
  have heq:(2 * d254 23 15 delta 1 / beta 23 15) *
      moment (qWeight 23 15 delta (1 / 9)) =
      2 * |actualQ 23 15 delta 1 (1 / 9)| / beta 23 15:= by
    rw [d17 23 15 delta (1 / 9) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 23 15 delta 1 / beta 23 15) *
      moment (qWeight 23 15 delta (1 / 9)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 23 15)] using hcap)
  have hsource:= d44 23 15 delta m (1 / 9) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 23 15 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d281 delta m hdelta hm)) hcap')
theorem d28 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (eWeight 23 15 delta (1 / 9)) (eCore 23 15 (1 / 9)))
    (hcap:2 * |actualE 23 15 delta 1 (1 / 9)| ≤ beta 23 15 * lam):
    |actualE 23 15 delta m (1 / 9)| ≤ (beta 23 15 * lam) ^ m:= by
  have hd:delta ≤ 15:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 23 15:= by norm_num [beta]
  have hw:0 ≤ moment (eWeight 23 15 delta (1 / 9)):=
    d77 (d142 23 15 delta (1 / 9) (by norm_num))
  have heq:(2 * d254 23 15 delta 1 / beta 23 15) *
      moment (eWeight 23 15 delta (1 / 9)) =
      2 * |actualE 23 15 delta 1 (1 / 9)| / beta 23 15:= by
    rw [d14 23 15 delta (1 / 9) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 23 15 delta 1 / beta 23 15) *
      moment (eWeight 23 15 delta (1 / 9)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 23 15)] using hcap)
  have hsource:= d26 23 15 delta m (1 / 9) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 23 15 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d281 delta m hdelta hm)) hcap')
theorem d671
    (qt:∀ row:Bool,d1 qLambda (qWeight 23 15 (rowDelta row) (1 / 9))
      (qCore 23 15 (1 / 9)))
    (et:∀ row:Bool,d1 eLambda (eWeight 23 15 (rowDelta row) (1 / 9))
      (eCore 23 15 (1 / 9)))
    (qc:∀ row:Bool,2 * |actualQ 23 15 (rowDelta row) 1 (1 / 9)| ≤ qBase)
    (ec:∀ row:Bool,2 * |actualE 23 15 (rowDelta row) 1 (1 / 9)| ≤ eBase):
    (∀ m:ℕ,160 ≤ m → ∀ row:Bool,|qEval m row| ≤ qBase ^ m) ∧
      (∀ m:ℕ,160 ≤ m → ∀ row:Bool,|eEval m row| ≤ eBase ^ m):= by
  constructor
  · intro m hm row
    exact d46 (rowDelta row) m (d644 row) (by omega)
      qLambda d309.1 (qt row) (qc row)
  · intro m hm row
    exact d28 (rowDelta row) m (d644 row) (by omega)
      eLambda d309.2.1 (et row) (ec row)
end Math.B699.N48
namespace Math.B699.N27
open Math.B699.N16
theorem d428:
    2 * |(13515592997264:ℚ) / 1594323| ≤ Math.B699.N48.eBase:= by
  norm_num [Math.B699.N48.eBase,beta,
    Math.B699.N48.eLambda]
theorem d429:
    2 * |(117258057456010:ℚ) / 4782969| ≤ Math.B699.N48.eBase:= by
  norm_num [Math.B699.N48.eBase,beta,
    Math.B699.N48.eLambda]
end Math.B699.N27
namespace Math.B699.N26
open Math.B699.N36
theorem d125:d285 15 7 15 0 = (12620256:ℤ):= by
  norm_num [d285,d108]
end Math.B699.N26
namespace Math.B699.N26
open Math.B699.N36
theorem d126:d285 15 7 15 1 = (-44170896:ℤ):= by
  norm_num [d285,d108]
theorem d127:d285 15 7 15 2 = (68264112:ℤ):= by
  norm_num [d285,d108]
theorem d128:d285 15 7 15 3 = (-60233040:ℤ):= by
  norm_num [d285,d108]
theorem d129:d285 15 7 15 4 = (32697936:ℤ):= by
  norm_num [d285,d108]
theorem d130:d285 15 7 15 5 = (-10899312:ℤ):= by
  norm_num [d285,d108]
theorem d131:d285 15 7 15 6 = (2062032:ℤ):= by
  norm_num [d285,d108]
theorem d132:d285 15 7 15 7 = (-170544:ℤ):= by
  norm_num [d285,d108]
end Math.B699.N26
namespace Math.B699.N26
def d616:ℚ:=
    (Int.castRingHom ℚ) (12620256:ℤ) * (1 / 9:ℚ) ^ 0 +
    (Int.castRingHom ℚ) (-44170896:ℤ) * (1 / 9:ℚ) ^ 1 +
    (Int.castRingHom ℚ) (68264112:ℤ) * (1 / 9:ℚ) ^ 2 +
    (Int.castRingHom ℚ) (-60233040:ℤ) * (1 / 9:ℚ) ^ 3 +
    (Int.castRingHom ℚ) (32697936:ℤ) * (1 / 9:ℚ) ^ 4 +
    (Int.castRingHom ℚ) (-10899312:ℤ) * (1 / 9:ℚ) ^ 5 +
    (Int.castRingHom ℚ) (2062032:ℤ) * (1 / 9:ℚ) ^ 6 +
    (Int.castRingHom ℚ) (-170544:ℤ) * (1 / 9:ℚ) ^ 7
theorem d627:
    d616 = (13515592997264:ℚ) / 1594323:= by
  norm_num [d616,Int.coe_castRingHom]
end Math.B699.N26
namespace Math.B699.N26
open Math.B699.N62 Math.B699.N36
theorem d115:
    (d118 7 (d285 15 7 15)).eval₂
      (Int.castRingHom ℚ) (1 / 9) = (13515592997264:ℚ) / 1594323:= by
  have hstage:
      (d118 7 (d285 15 7 15)).eval₂
        (Int.castRingHom ℚ) (1 / 9) = d616:=
    d123
      (d285 15 7 15) (Int.castRingHom ℚ) (1 / 9)
      12620256 (-44170896) 68264112 (-60233040) 32697936 (-10899312) 2062032 (-170544)
      d125 d126 d127 d128 d129 d130 d131 d132
  exact Eq.trans hstage d627
end Math.B699.N26
namespace Math.B699.N26
open Math.B699.N62 Math.B699.N64
open Math.B699.N36
theorem d24:
    actualE 23 15 0 1 (1 / 9) = (13515592997264:ℚ) / 1594323:= by
  have hfast:actualE 23 15 0 1 (1 / 9) =
      (d118 7 (d285 15 7 15)).eval₂
        (Int.castRingHom ℚ) (1 / 9):=
    Math.B699.N36.d13 23 15 0 1 (1 / 9)
  exact Eq.trans hfast d115
end Math.B699.N26
namespace Math.B699.N27
open Math.B699.N64
theorem d24:
    actualE 23 15 0 1 (1 / 9) = (13515592997264:ℚ) / 1594323:=
  Math.B699.N26.d24
theorem d231:
    2 * |actualE 23 15 0 1 (1 / 9)| ≤ Math.B699.N48.eBase:= by
  calc
    _ = 2 * |(13515592997264:ℚ) / 1594323|:=
      congrArg (fun x:ℚ => 2 * |x|) d24
    _ ≤ Math.B699.N48.eBase:= d428
theorem d232:
    2 * |actualE 23 15 1 1 (1 / 9)| ≤ Math.B699.N48.eBase:= by
  calc
    _ = 2 * |(117258057456010:ℚ) / 4782969|:=
      congrArg (fun x:ℚ => 2 * |x|) d25
    _ ≤ Math.B699.N48.eBase:= d429
theorem d310 (row:Bool):
    2 * |actualE 23 15 (Math.B699.N48.rowDelta row) 1 (1 / 9)| ≤
      Math.B699.N48.eBase:= by
  cases row
  · exact d232
  · exact d231
end Math.B699.N27
namespace Math.B699.N36.N81
open Math.B699.N64
theorem d310 (row:Bool):
    2 * |actualE 23 15 (Math.B699.N48.rowDelta row) 1 (1 / 9)| ≤
      Math.B699.N48.eBase:=
  Math.B699.N27.d310 row
end Math.B699.N36.N81
namespace Math.B699.N48
open Math.B699.N64 Math.B699.N62
open Math.B699.N16
theorem d311 (row:Bool):
    2 * |actualQ 23 15 (rowDelta row) 1 (1 / 9)| ≤ qBase:= by
  cases row <;>
    norm_num [actualQ,rowDelta,qBase,beta,qLambda,d511,
      d118,d485,d505,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d310 (row:Bool):
    2 * |actualE 23 15 (rowDelta row) 1 (1 / 9)| ≤ eBase:= by
  exact Math.B699.N36.N81.d310 row
theorem d312:1 ≤ qRate qBase:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda]
theorem d313:(d684:ℚ) ≤ wRate eBase:= by
  norm_num [d684,wRate,d704,d703,d147,eBase,beta,eLambda]
end Math.B699.N48
namespace Math.B699.N48
open Math.B699.N65 Math.B699.N18
theorem d687
    (qt:∀ row:Bool,d1 qLambda (qWeight 23 15 (rowDelta row) (1 / 9))
      (qCore 23 15 (1 / 9)))
    (et:∀ row:Bool,d1 eLambda (eWeight 23 15 (rowDelta row) (1 / 9))
      (eCore 23 15 (1 / 9)))
    (hAbase:(48:ℚ) < qRate qBase ^ 162)
    (hprevious:d684 ^ (d682 - 1) ≤ 4 * d683)
    (hrateP:3 ^ 46000 ≤ d684 ^ 774)
    (hbaseP:(3 ^ 46000) ^ d682 ≤ d683 ^ 774)
    (hlookP:4 ^ 774 * (3 ^ 46000) ^ (d682 + 1) ≤ d684 ^ (774 * d682))
    (hrateQ:2 ^ 69000 ≤ d684 ^ 732)
    (hbaseQ:(2 ^ 69000) ^ d682 ≤ d683 ^ 732)
    (hlookQ:4 ^ 732 * (2 ^ 69000) ^ (d682 + 1) ≤ d684 ^ (732 * d682))
    (Y e f A C:ℕ) (hY:d683 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 3 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(3:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 226 ≤ A ^ 1000 ∨ Y ^ 268 ≤ C ^ 1000:= by
  obtain ⟨hQ,hE⟩:= d671 qt et
    d311 d310
  exact d239 qBase eBase
    d309.2.2.1 d309.2.2.2 hQ hE
    d312 hAbase d313
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N48
namespace Math.B699.N45
open Math.B699.N48
open Math.B699.N65 Math.B699.N18
open Math.B699.N16
theorem d48:qRate qBase = d585:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda,
    d585,d584,d583]
theorem d49:(48:ℚ) < qRate qBase ^ 162:= by
  rw [d48]
  exact d587
theorem d39:
    (48:ℚ) < qRate qBase ^ 162 ∧
    d684 ^ (d682 - 1) ≤ 4 * d683 ∧
    (3:ℕ) ^ 46000 ≤ d684 ^ 774 ∧
    ((3:ℕ) ^ 46000) ^ d682 ≤ d683 ^ 774 ∧
    (4:ℕ) ^ 774 * (3 ^ 46000) ^ (d682 + 1) ≤ d684 ^ (774 * d682) ∧
    (2:ℕ) ^ 69000 ≤ d684 ^ 732 ∧
    ((2:ℕ) ^ 69000) ^ d682 ≤ d683 ^ 732 ∧
    (4:ℕ) ^ 732 * (2 ^ 69000) ^ (d682 + 1) ≤ d684 ^ (732 * d682):= by
  have h:= And.intro d49
    (And.intro Math.B699.N47.d468
      (And.intro Math.B699.N47.p_rate
        (And.intro Math.B699.N47.p_base
          (And.intro Math.B699.N47.d457
            (And.intro Math.B699.N47.q_rate
              (And.intro Math.B699.N47.q_base
                Math.B699.N47.d573))))))
  simpa only [d684,Math.B699.N47.d99,
    d682,d683] using h
theorem d688
    (qt:∀ row:Bool,d1 qLambda (qWeight 23 15 (rowDelta row) (1 / 9))
      (qCore 23 15 (1 / 9)))
    (et:∀ row:Bool,d1 eLambda (eWeight 23 15 (rowDelta row) (1 / 9))
      (eCore 23 15 (1 / 9)))
    (Y e f A C:ℕ) (hY:d683 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 3 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(3:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 226 ≤ A ^ 1000 ∨ Y ^ 268 ≤ C ^ 1000:= by
  obtain ⟨hA,hprevious,hrateP,hbaseP,hlookP,hrateQ,hbaseQ,hlookQ⟩:=
    d39
  exact d687 qt et hA
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N45
namespace Math.B699.N46.N80
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
def qSeedC:ℕ:= 23
def qSeedD:ℕ:= 15
def qSeedZ:ℚ:= (1:ℚ) / 9
def qLam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def d519:ℚ[X]:= Math.B699.N18.qCore qSeedC qSeedD qSeedZ
noncomputable def d520:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 0 qSeedZ
noncomputable def d521:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 1 qSeedZ
def eSeedC:ℕ:= 23
def eSeedD:ℕ:= 15
def eSeedZ:ℚ:= (1:ℚ) / 9
def eLam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def d210:ℚ[X]:= Math.B699.N18.eCore eSeedC eSeedD eSeedZ
noncomputable def d211:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 0 eSeedZ
noncomputable def d212:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 1 eSeedZ
end Math.B699.N46.N80
namespace Math.B699.N46.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 2039047009230089621022190639415270213419008
end Math.B699.N46.N69
namespace Math.B699.N46.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(10303857835760082203207535303945225:ℚ)/gapDen),
  (1,37,(391546597758883123721886341549918550:ℚ)/gapDen),
  (2,36,(7243612058539337788854897318673493175:ℚ)/gapDen),
  (3,35,(86923344702472053466258767824081918100:ℚ)/gapDen),
  (4,34,(760579266146630467829764218460716783375:ℚ)/gapDen),
  (5,33,(5171939009797087181242396685532874126950:ℚ)/gapDen),
  (6,32,(28445664553883979496833181770430807698225:ℚ)/gapDen),
  (7,31,(130037323674898191985523116664826549477600:ℚ)/gapDen),
  (8,30,(503894507703557828461761236653653666336612:ℚ)/gapDen),
  (9,29,(1679645548476304038931363854074061673061880:ℚ)/gapDen),
  (10,28,(4870940293619629328743197003140585560566300:ℚ)/gapDen),
  (11,27,(12398523289579844011371281847875341628566320:ℚ)/gapDen),
  (12,26,(27895423919354735971313062966932349267292460:ℚ)/gapDen),
  (13,25,(55785636646557574000789833839255379685565016:ℚ)/gapDen),
  (14,24,(99599751171410574590314872166606439775411540:ℚ)/gapDen),
  (15,23,(159311251175103140312815670437781557702517280:ℚ)/gapDen),
  (16,22,(228897168879721662346049551185016582428318990:ℚ)/gapDen),
  (17,21,(295995505777936662542235966403600452111040500:ℚ)/gapDen),
  (18,20,(344943382988144419805518586853626747386462194:ℚ)/gapDen),
  (19,19,(362525635053613164982096459705479450828403320:ℚ)/gapDen),
  (20,18,(343655266717527996691858444510843449909837810:ℚ)/gapDen),
  (21,17,(293714429748799221563288909150375928288509940:ℚ)/gapDen),
  (22,16,(226113622180508987246367286678564816976502030:ℚ)/gapDen),
  (23,15,(156550490350325665183561372184867652189774368:ℚ)/gapDen),
  (24,14,(97266223190474066820621952010103312573209940:ℚ)/gapDen),
  (25,13,(54075413599690216205281746355685558019318360:ℚ)/gapDen),
  (26,12,(26802248969321178370854201412576851521515820:ℚ)/gapDen),
  (27,11,(11788845191127387004952065674476145430063920:ℚ)/gapDen),
  (28,10,(4575093025011780003626660756563351579748892:ℚ)/gapDen),
  (29,9,(1555388781154175236339124676172861160939000:ℚ)/gapDen),
  (30,8,(459064205050533304976123280127213237210980:ℚ)/gapDen),
  (31,7,(116285642323906579836681750596440667693280:ℚ)/gapDen),
  (32,6,(24908441299036258018625963536827043965745:ℚ)/gapDen),
  (33,5,(4423265171298328118600749431200560952934:ℚ)/gapDen),
  (34,4,(633607450582842857187278474075659687695:ℚ)/gapDen),
  (35,3,(70334328016751248182252262522063952020:ℚ)/gapDen),
  (36,2,(5676139212681243775416954529994222775:ℚ)/gapDen),
  (37,1,(296212720991937687166786079754160470:ℚ)/gapDen),
  (38,0,(7501392167020478818910624720972809:ℚ)/gapDen)
]
end Math.B699.N46.N69
namespace Math.B699.N46.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 8
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N69
namespace Math.B699.N46.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 33407746199225788350827571436179787176657027072
end Math.B699.N46.N70
namespace Math.B699.N46.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(122902809264463524969031675428418502656:ℚ)/gapDen),
  (1,37,(4578885517708467389964493934073772081152:ℚ)/gapDen),
  (2,36,(82976093893897134027371406487049720414208:ℚ)/gapDen),
  (3,35,(974431752179173548494794503406167863394304:ℚ)/gapDen),
  (4,34,(8336058260813777694099231015698536920760320:ℚ)/gapDen),
  (5,33,(55365982286429459678831465806067932702801920:ℚ)/gapDen),
  (6,32,(297124745453276889720410389227043160656199680:ℚ)/gapDen),
  (7,31,(1323948012702558652045517630405092157179822080:ℚ)/gapDen),
  (8,30,(4995243885272459398687332356276648911581020160:ℚ)/gapDen),
  (9,29,(16194581822356600272329339010855628617381969920:ℚ)/gapDen),
  (10,28,(45625546468127229591320779525228214987956617216:ℚ)/gapDen),
  (11,27,(112695097659660683829388576721699140733397368832:ℚ)/gapDen),
  (12,26,(245750800437485053484329950531302253754300694528:ℚ)/gapDen),
  (13,25,(475764402623616359182330553911233613919696584704:ℚ)/gapDen),
  (14,24,(821322142740855339769198235431838477845198602240:ℚ)/gapDen),
  (15,23,(1268725989032889159881321529452424272879423062016:ℚ)/gapDen),
  (16,22,(1758392538236967748879204211720669614026948575232:ℚ)/gapDen),
  (17,21,(2190864794392155913668377405521551952516497604608:ℚ)/gapDen),
  (18,20,(2457270757651846491069066891556576158510821965824:ℚ)/gapDen),
  (19,19,(2482917022353600964229459665883020318685522165760:ℚ)/gapDen),
  (20,18,(2260668013857348467948994000272819055071790661632:ℚ)/gapDen),
  (21,17,(1854101768159545245793495026478679932486069714944:ℚ)/gapDen),
  (22,16,(1368574965789336218163994011844051226161779081216:ℚ)/gapDen),
  (23,15,(907831791918011387912999626110213130425194446848:ℚ)/gapDen),
  (24,14,(540050521396411742174505103804709381733194956800:ℚ)/gapDen),
  (25,13,(287304077818471896369949883203561197722779238400:ℚ)/gapDen),
  (26,12,(136196181681709070007002040814246611388116787200:ℚ)/gapDen),
  (27,11,(57270334731307093632708921422809108967894323200:ℚ)/gapDen),
  (28,10,(21240413150180996580898805212557715014192998400:ℚ)/gapDen),
  (29,9,(6898715971227476979608584621716190363552896000:ℚ)/gapDen),
  (30,8,(1944674414730856491614414991859590473433868800:ℚ)/gapDen),
  (31,7,(470361174850758989650599103397720538390998400:ℚ)/gapDen),
  (32,6,(96177711357314234667210822146022877702718400:ℚ)/gapDen),
  (33,5,(16299691572937399506293287895126854383448800:ℚ)/gapDen),
  (34,4,(2227607227000845418666167832895551747566000:ℚ)/gapDen),
  (35,3,(235841350559283677072313456628986661775400:ℚ)/gapDen),
  (36,2,(18145219518005015161277800017803738741700:ℚ)/gapDen),
  (37,1,(902302797596549427822932039985603804450:ℚ)/gapDen),
  (38,0,(21760219542163860430059715725746769525:ℚ)/gapDen)
]
end Math.B699.N46.N70
namespace Math.B699.N46.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (1:ℚ) / 8
def leafB:ℚ:= (3:ℚ) / 16
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N70
namespace Math.B699.N46.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 9183051350959555935143820406623739974398854776500904787968
end Math.B699.N46.N71
namespace Math.B699.N46.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(5981403602391927911693758359624913938401565081600:ℚ)/gapDen),
  (1,37,(216928453119812300728240047600420649659259473100800:ℚ)/gapDen),
  (2,36,(3825373990603309488602477422843362844296300252364800:ℚ)/gapDen),
  (3,35,(43698994056468997663357220054114290331235603028377600:ℚ)/gapDen),
  (4,34,(363495713303605711471039189447001597347303526498304000:ℚ)/gapDen),
  (5,33,(2346401063178373185270710592687357185128977900188467200:ℚ)/gapDen),
  (6,32,(12232115765128741147883644826891667046737025171036569600:ℚ)/gapDen),
  (7,31,(52917401947176103850145413636956443644541151026452889600:ℚ)/gapDen),
  (8,30,(193725315906016503240836554520942320530476868784304947200:ℚ)/gapDen),
  (9,29,(608992577821521503862747456118942142636788263445069824000:ℚ)/gapDen),
  (10,28,(1662430489652075303275054012636337989907764205080648089600:ℚ)/gapDen),
  (11,27,(3975399319710784864251302945030349568504747546473450700800:ℚ)/gapDen),
  (12,26,(8385342141571716188752432051329277766467978711433792716800:ℚ)/gapDen),
  (13,25,(15686853061629701416671580583077920015455273585691171225600:ℚ)/gapDen),
  (14,24,(26139446339512154131015337640572060630063768538425642188800:ℚ)/gapDen),
  (15,23,(38927608148839483152623265710707596260849182293276770697216:ℚ)/gapDen),
  (16,22,(51942300068464359978355377113361742460713253290228964130816:ℚ)/gapDen),
  (17,21,(62212457580649758201138946047321827923576807150176574636032:ℚ)/gapDen),
  (18,20,(66963115701846606198694811309340856117688143071270622199808:ℚ)/gapDen),
  (19,19,(64810136625013761889624535744043363621206038078762065592320:ℚ)/gapDen),
  (20,18,(56401822880467241180771502217999362970791553943689845276672:ℚ)/gapDen),
  (21,17,(44109136870731505941077582878261300114956008648759146708992:ℚ)/gapDen),
  (22,16,(30962292113476651818063180086025654583951598760286255448064:ℚ)/gapDen),
  (23,15,(19472289359235848702245375263979564171248889567873624702976:ℚ)/gapDen),
  (24,14,(10944398491369946561695164702166763315968903875407486976000:ℚ)/gapDen),
  (25,13,(5479412787662644759670861323342772085266272484443756953600:ℚ)/gapDen),
  (26,12,(2433507115247384073340708581981722472297024441551312076800:ℚ)/gapDen),
  (27,11,(953714141273020158792077579605075347510814373155818700800:ℚ)/gapDen),
  (28,10,(327689948787904198488239811571151521659332871023214489600:ℚ)/gapDen),
  (29,9,(97913318213964009987413166643548531367137882518349824000:ℚ)/gapDen),
  (30,8,(25184365255092880863376272410896614983421649505504947200:ℚ)/gapDen),
  (31,7,(5504478812995120015177251237699387913155482130452889600:ℚ)/gapDen),
  (32,6,(1005408782783365323844867614295256578542654294161569600:ℚ)/gapDen),
  (33,5,(150105614907031405686267866658530881397181817688467200:ℚ)/gapDen),
  (34,4,(17769607790535634679723189232665194718856155404554000:ℚ)/gapDen),
  (35,3,(1596241784727511156952446056959100845066540528377600:ℚ)/gapDen),
  (36,2,(101575523313240921729049912524953772840221150802300:ℚ)/gapDen),
  (37,1,(4047818331857617203682732284996170730060254350800:ℚ)/gapDen),
  (38,0,(75291093264468711097423377628082218156203753475:ℚ)/gapDen)
]
end Math.B699.N46.N71
namespace Math.B699.N46.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (3:ℚ) / 16
def leafB:ℚ:= (7:ℚ) / 32
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N71
namespace Math.B699.N46.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 190724514725405228575319921331514826741669990678684224110565027065159616703953162038738419712
end Math.B699.N46.N72
namespace Math.B699.N46.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(1563734828131014434122261446361038246809535799718747633080818523927265258399334400:ℚ)/gapDen),
  (1,37,(56340926698388870964127538891225042702569447602515046857071103909236079819174707200:ℚ)/gapDen),
  (2,36,(986845585760266957218380755629211659691515360128981776647815422320867476654732083200:ℚ)/gapDen),
  (3,35,(11195042223652240158467128002896436253136888848505321954561625067850409719856784998400:ℚ)/gapDen),
  (4,34,(92455671835043197673930292504109293198639748921660434927440881743691085048746868736000:ℚ)/gapDen),
  (5,33,(592387884969006418429565224368960403911726974334226612428021915370699378331478707404800:ℚ)/gapDen),
  (6,32,(3064448325101762690623910602423848851324218438627550767775885614070366580823132890726400:ℚ)/gapDen),
  (7,31,(13151012550564898949567900428501139757828215515447352587870682974377889740905750357606400:ℚ)/gapDen),
  (8,30,(47742432775174013289651171738830068944925149710368047258333727479686427962009782635724800:ℚ)/gapDen),
  (9,29,(148770786612041140081975254387369843143122737657175394493933117176925154162859275452416000:ℚ)/gapDen),
  (10,28,(402389769978462481129864223767405816728892673525795545836266732486813484155663418812006400:ℚ)/gapDen),
  (11,27,(952949730188035454418392700779020777671787886356241808018765818676433577647601999885107200:ℚ)/gapDen),
  (12,26,(1989567191622882569396367915621339225987166689893803371102131047372548129634390587421491200:ℚ)/gapDen),
  (13,25,(3681767344562016967729360210856096782436999190247041931423115405034069700461376047572582400:ℚ)/gapDen),
  (14,24,(6064582561767357922688651978173467262266093508693618553606112347169113800290631812120576000:ℚ)/gapDen),
  (15,23,(8920927261123508163935987163607383617327447821312804393732450208383343281854971184139993088:ℚ)/gapDen),
  (16,22,(11747396528410757324248387847125424837167049521661709389439231009712099152528458745378766848:ℚ)/gapDen),
  (17,21,(13871910140180630253989549068402861094713975997679377147698781027417688236534406092156829696:ℚ)/gapDen),
  (18,20,(14704320908086076503887326120889607293231259146680588030306602319630446672176221275243413504:ℚ)/gapDen),
  (19,19,(13997368745057164705382853612830830456604704630743477820266242407373107958487667880975400960:ℚ)/gapDen),
  (20,18,(11963390619757615909865549110257278008503380839542375727658404123638117627472539047436484608:ℚ)/gapDen),
  (21,17,(9173098827268485433296579275218569902159455190899682830605232773068621993391755251540819968:ℚ)/gapDen),
  (22,16,(6300904725348887185309888124054683869368614068720182701178686594000938254449745268704280576:ℚ)/gapDen),
  (23,15,(3868923961516136949918544221722992154625019083747543950334675844241147784504396682912333824:ℚ)/gapDen),
  (24,14,(2117519347119011188600242255701308981995062826813034320851369123492377919217013719973232640:ℚ)/gapDen),
  (25,13,(1029188398551969759468214782144250304393324709836961298014517404220980976369397998918041600:ℚ)/gapDen),
  (26,12,(442124367409468533787639684498083338029643249747507566033721164080884371704286059178229760:ℚ)/gapDen),
  (27,11,(166885427645286108172380010892547216534744048490277454222443183081710642594623225153454080:ℚ)/gapDen),
  (28,10,(54946569170084778770167153535045423825031863548748908301335811045076281290647927993139200:ℚ)/gapDen),
  (29,9,(15637575212748021727600371620902465229863646435674546312710256405296783048573020610232320:ℚ)/gapDen),
  (30,8,(3803654692003538323754931011256826496263581482013097208505001476090362661173391249113088:ℚ)/gapDen),
  (31,7,(779665690780876859489145219549880324092325272931353354124077043595674744261851488452608:ℚ)/gapDen),
  (32,6,(132314214517229953855597552364494137361951678130891158859525020499714882922415248900096:ℚ)/gapDen),
  (33,5,(18182812332555517823139226872261248933157395242304608200389768298989457174285331267584:ℚ)/gapDen),
  (34,4,(1968491550676059532643533230302265443533708019160295394893770736754424558594086277120:ℚ)/gapDen),
  (35,3,(162439969297474002326436563526673215804034804900696743173097288004925759256686794752:ℚ)/gapDen),
  (36,2,(9832451099728532544724202267594317982054167354909106015858090250220697374342823232:ℚ)/gapDen),
  (37,1,(412640048975260548139915828871858881449355547727439128157551219903972113892182544:ℚ)/gapDen),
  (38,0,(9871643619357932812664949523853509534162563499387293106406221322259859025286351:ℚ)/gapDen)
]
end Math.B699.N46.N72
namespace Math.B699.N46.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (7:ℚ) / 32
def leafB:ℚ:= (57:ℚ) / 256
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N72
namespace Math.B699.N46.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 190724514725405228575319921331514826741669990678684224110565027065159616703953162038738419712
end Math.B699.N46.N73
namespace Math.B699.N46.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(9871643619357932812664949523853509534162563499387293106406221322259859025286351:ℚ)/gapDen),
  (1,37,(337604866095942345622620334941007843146999278225995147929321600587777172029580132:ℚ)/gapDen),
  (2,36,(7056149333193759051584268992152829564866985383355678747413594335521484525426533988:ℚ)/gapDen),
  (3,35,(112440903996114410310102345091311270164345150953510689722111824783456106185747437024:ℚ)/gapDen),
  (4,34,(1384571007073078679190607560750022481363186559061222976855967808176656097656050239120:ℚ)/gapDen),
  (5,33,(13211861779593161763286033439193778586394973651108503664885735718277188693361900179520:ℚ)/gapDen),
  (6,32,(99438833279530599011352225704536683656214282880150322468577956968104956581213358316480:ℚ)/gapDen),
  (7,31,(603882946422988325342974207167358561618009020612751685343776299918864879853045117767680:ℚ)/gapDen),
  (8,30,(3022810803159531688339430772915311968463144036369056283586005824075362249483771070479360:ℚ)/gapDen),
  (9,29,(12699009526681972764675461088233276884098752975303896390885140443597691452559542017413120:ℚ)/gapDen),
  (10,28,(45439556096316764868724223736348200974650647987118314418084111363004068482827286157889536:ℚ)/gapDen),
  (11,27,(140145145448870516796305447647435761240440735344578673828667081074334517520125275917811712:ℚ)/gapDen),
  (12,26,(376160107954041820441925852707548247015312964082020802988607929484114575682575757872939008:ℚ)/gapDen),
  (13,25,(885481701294275930859730040080443328352712126419466224794848291564119779138742398589927424:ℚ)/gapDen),
  (14,24,(1839515350809464083704372153654219457505156662870180384144494360428691758393907162062192640:ℚ)/gapDen),
  (15,23,(3389290904967702920233706203023587061436474120823394593670803118044694385746446837099790336:ℚ)/gapDen),
  (16,22,(5560423351317524722230789276958913183276967394292070660515645622647214308487730287282880512:ℚ)/gapDen),
  (17,21,(8147506458415578906985225786451525847971513360919773745748351305149207309612521146941964288:ℚ)/gapDen),
  (18,20,(10686692279502784577244689438393831548685354046940755537076039220467282783419090839778361344:ℚ)/gapDen),
  (19,19,(12567258049591753331298418592715819677543617083883130398215370481517135385537538901996994560:ℚ)/gapDen),
  (20,18,(13261974305352168384675976715134471080212004109124813515428059206915317046183312307018268672:ℚ)/gapDen),
  (21,17,(12562174993598756557217669585329424174354225113470484314106740303227992261760049604359880704:ℚ)/gapDen),
  (22,16,(10677231077379043250553275674541072635963187152213960183893653321662902492087589129710206976:ℚ)/gapDen),
  (23,15,(8135062975791345979736880896859062015888760460718471269069410194990715517550314294595289088:ℚ)/gapDen),
  (24,14,(5546896171510842753400554374595727917023560354486331035691030300571623257413640894650777600:ℚ)/gapDen),
  (25,13,(3376633319101583943028807089818829477312930327301157012497954956942508264039052736882278400:ℚ)/gapDen),
  (26,12,(1829188292180137928047936122092346980307225003467471742483390082842887128752600311345971200:ℚ)/gapDen),
  (27,11,(878107052763076994347109099559272994241149270256390365807606395618729864903405304230707200:ℚ)/gapDen),
  (28,10,(371550212356110761652914606352585916120327665481928053851541791913002822676116748527206400:ℚ)/gapDen),
  (29,9,(137627572015279970011844429911196324121550415301361190119979027888733274401559246012416000:ℚ)/gapDen),
  (30,8,(44242653525003044390909708195656184643005221077372416409485554752731346340545104235724800:ℚ)/gapDen),
  (31,7,(12206266489422682553676259385407069064152645588923599056708149786819964437028118357606400:ℚ)/gapDen),
  (32,6,(2848439231377587266857347120119255841301888705690404287919429157602722206766172890726400:ℚ)/gapDen),
  (33,5,(551367127348594957035132552864172916311384730720881501247065670773136822570838707404800:ℚ)/gapDen),
  (34,4,(86159235483051835488091605218816211129666636405723506218749591252850013432746868736000:ℚ)/gapDen),
  (35,3,(10444438572456426363868933169357161230036185997185993234876414625643341559856784998400:ℚ)/gapDen),
  (36,2,(921638702691677919016621448043957336281471822931293598727019396060182676654732083200:ℚ)/gapDen),
  (37,1,(52668607478978383740105787950898498923190133977446603323772903169396079819174707200:ℚ)/gapDen),
  (38,0,(1463101145721810989715008459892344313850803499502237355097798270743265258399334400:ℚ)/gapDen)
]
end Math.B699.N46.N73
namespace Math.B699.N46.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (57:ℚ) / 256
def leafB:ℚ:= (29:ℚ) / 128
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N73
namespace Math.B699.N46.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 693851742563875554243422525656623572073549405754180858313939196032732494873755648
end Math.B699.N46.N74
namespace Math.B699.N46.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(5322730960767552422894399423575466476361920284042707335530570237981975:ℚ)/gapDen),
  (1,37,(223576773912390073191270452392674101911730143868633065116603380469096300:ℚ)/gapDen),
  (2,36,(4551711388250291266339843397200547980580127078001839264231467458111875300:ℚ)/gapDen),
  (3,35,(59861554067570681862735804939293751509569949469822367867917661430936253600:ℚ)/gapDen),
  (4,34,(571870312963546568257992698866398099906642019982989799005855067964051594000:ℚ)/gapDen),
  (5,33,(4230759475734263818604867119120563165836636881456785948226431799595863339200:ℚ)/gapDen),
  (6,32,(25233211960681887784460328224763111212801651236169940594408937188638810865600:ℚ)/gapDen),
  (7,31,(124708061610110868649489770351041808647756092796270687039973798195107135385600:ℚ)/gapDen),
  (8,30,(520960119452016776522993450524532733449855666037677714451608861189487549619200:ℚ)/gapDen),
  (9,29,(1867114882379274840103149612387401042406722571628431970056864235747804952064000:ℚ)/gapDen),
  (10,28,(5807382797137283279965212863567305144144695556785337184191957096723246732185600:ℚ)/gapDen),
  (11,27,(15817879788238876476905722922662101966547784588442257024384039877692397436108800:ℚ)/gapDen),
  (12,26,(38000202272728734725033724437375224199115560182999015852892086492165169321164800:ℚ)/gapDen),
  (13,25,(80980419533625260775954258747665393159113251971748837516746028858127159949721600:ℚ)/gapDen),
  (14,24,(153785987925720225210663000404756645231606022923360281774796389402632513419673600:ℚ)/gapDen),
  (15,23,(261197860918174390329242630389107585665348352477479603329883686080013638134923264:ℚ)/gapDen),
  (16,22,(397889140318068133957851479312279963935828997923346761456288039948854065326325760:ℚ)/gapDen),
  (17,21,(544769090636948472580822896939780282488646953864967782398743548967265564038266880:ℚ)/gapDen),
  (18,20,(671374786284905505547262301121738343090275535908389088252489698201787365796085760:ℚ)/gapDen),
  (19,19,(745436675669892802834959890034817768627461194363302464181424288181216956865576960:ℚ)/gapDen),
  (20,18,(745931800402822541736673882501701339511677177382000879994936532448578066337234944:ℚ)/gapDen),
  (21,17,(672577144435025191157647381512759475480479663486053905039536604155403498023813120:ℚ)/gapDen),
  (22,16,(546022623691398515902467829722782854097159508677365643695606840705248305212293120:ℚ)/gapDen),
  (23,15,(398587074559031226359547742950864752235719431781516231279287877102147444397834240:ℚ)/gapDen),
  (24,14,(261111307815916052715933398742977972747665284367757519569780004454251292461629440:ℚ)/gapDen),
  (25,13,(153094819035479625693854234216006789717086185763783599226954156667881292990251008:ℚ)/gapDen),
  (26,12,(80061272080805700640008328859001391907434474996112900947928117968488400221634560:ℚ)/gapDen),
  (27,11,(37178913906960884191104385703162467577267007790077993486489520119152659629342720:ℚ)/gapDen),
  (28,10,(15246534799210896751564659618914132379689604395349762931926613385227302642647040:ℚ)/gapDen),
  (29,9,(5482936526573347908790442292027831706174384142560309049280204961617761104035840:ℚ)/gapDen),
  (30,8,(1713921717382892366455313919010027756465315413161043039275040262744675662692352:ℚ)/gapDen),
  (31,7,(460476472663861700162683123762959851628877729355038242450407947365822203166720:ℚ)/gapDen),
  (32,6,(104782722693071808821245817420717016107861696837124215584995313981839114240000:ℚ)/gapDen),
  (33,5,(19802530372412804925874707194078173208357621521285865264789615483253109555200:ℚ)/gapDen),
  (34,4,(3024668414615738167173878446378718546679438407132245857465777064450719744000:ℚ)/gapDen),
  (35,3,(358773272282167214065128693053804586209282832022362228073309651634592153600:ℚ)/gapDen),
  (36,2,(31008801917785819840898262713550258172848609674355335030892949198916812800:ℚ)/gapDen),
  (37,1,(1737264766358020039732144511393534055997857042082674899662137142856908800:ℚ)/gapDen),
  (38,0,(47353493206173505945161038794586734918219149771778315434023534041497600:ℚ)/gapDen)
]
end Math.B699.N46.N74
namespace Math.B699.N46.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (29:ℚ) / 128
def leafB:ℚ:= (15:ℚ) / 64
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N74
namespace Math.B699.N46.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 2524217934711034301448025964988568637904061345595185624238871954849792
end Math.B699.N46.N75
namespace Math.B699.N46.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(172271004725820624826741691484446109527995394352831919364775:ℚ)/gapDen),
  (1,37,(6998629734108324913119101983450744841980009331809481082580200:ℚ)/gapDen),
  (2,36,(138126710426595682867958609779404447499265137452708274030171200:ℚ)/gapDen),
  (3,35,(1764732899328897541924713272449292575353460722810234709497254400:ℚ)/gapDen),
  (4,34,(16408990362197732718560966888982829378638107611081253319000576000:ℚ)/gapDen),
  (5,33,(118359861804369328787365000372720841730824437356528742469622988800:ℚ)/gapDen),
  (6,32,(689351210395618156104559423473063959953546024246539726706527436800:ℚ)/gapDen),
  (7,31,(3331681988862009666293125369128496378521408104169250518610854543360:ℚ)/gapDen),
  (8,30,(13628222049990345557838192743477932265285292367636243354584694652928:ℚ)/gapDen),
  (9,29,(47883684906987108463401957213930143715317583389353301317399452057600:ℚ)/gapDen),
  (10,28,(146167682239359726397318874971013041607792548922942485740420983685120:ℚ)/gapDen),
  (11,27,(391117396847966376812610349828291764613707056954416061521674947788800:ℚ)/gapDen),
  (12,26,(923913389296664180162813913254151566220808340008476645545287184547840:ℚ)/gapDen),
  (13,25,(1937665742723985411937776097907779039004193202038337541695116568166400:ℚ)/gapDen),
  (14,24,(3624162391589910201871672603409966393461733615524079666187748811735040:ℚ)/gapDen),
  (15,23,(6066879969501380504133068113563973630770855982194550704728270123827200:ℚ)/gapDen),
  (16,22,(9114909762172732895844567633942721689025336084328165584445321112453120:ℚ)/gapDen),
  (17,21,(12315888264153656979819958888690126919150554988485269237597227534254080:ℚ)/gapDen),
  (18,20,(14987549064839160920166599909940420559959157568035758673954232214749184:ℚ)/gapDen),
  (19,19,(16440707711731465612234651643178906384030091182798814953086689424179200:ℚ)/gapDen),
  (20,18,(16261812871089316886428701670760085629675988902758911851428753692426240:ℚ)/gapDen),
  (21,17,(14500180049243617465925747219363258984799366585965629933667268899635200:ℚ)/gapDen),
  (22,16,(11646392569829877195500802247486933791879573619539692625538916108206080:ℚ)/gapDen),
  (23,15,(8414519565841078840012124936732970904447776523906295598704591110144000:ℚ)/gapDen),
  (24,14,(5457851666963670817126687653131175625312573199615424515220933212897280:ℚ)/gapDen),
  (25,13,(3169573053474623641043200922206883654622991455597706970022252694732800:ℚ)/gapDen),
  (26,12,(1642297245152168830948497025606102820756513600231485340740769745469440:ℚ)/gapDen),
  (27,11,(755876760640346557049893069396307449687687204894345572299896761876480:ℚ)/gapDen),
  (28,10,(307311184336650060162077705909425508182346950656316715329742526480384:ℚ)/gapDen),
  (29,9,(109595763298008015086924529202169374054994998949231515112322996633600:ℚ)/gapDen),
  (30,8,(33982734361859913899619927743178448315001314614211973782782156472320:ℚ)/gapDen),
  (31,7,(9058756630066204977753460838221059434979640583293183892800929792000:ℚ)/gapDen),
  (32,6,(2045717516669001351233300112154659507511325409445588779724009635840:ℚ)/gapDen),
  (33,5,(383766423060970563534081933037199485855437814197371577920441548800:ℚ)/gapDen),
  (34,4,(58197541470088981069748778838790059358062970768040771377682186240:ℚ)/gapDen),
  (35,3,(6855087108329128159546106928685620881697296935573545274677657600:ℚ)/gapDen),
  (36,2,(588470708052700338924517426731015597421968782011622706873630720:ℚ)/gapDen),
  (37,1,(32751377289647120430440539524666464041976030267961479905935360:ℚ)/gapDen),
  (38,0,(886976384526706629322413663146486370949577277551025038819328:ℚ)/gapDen)
]
end Math.B699.N46.N75
namespace Math.B699.N46.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (15:ℚ) / 64
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N75
namespace Math.B699.N46.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 2039047009230089621022190639415270213419008
end Math.B699.N46.N76
namespace Math.B699.N46.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(716493817453975593347680047295497:ℚ)/gapDen),
  (1,37,(39553375943930352474174512841492822:ℚ)/gapDen),
  (2,36,(1004064247196977834714200090452929719:ℚ)/gapDen),
  (3,35,(15761704141353432959085612739904411796:ℚ)/gapDen),
  (4,34,(173489825210462485627041697769172883215:ℚ)/gapDen),
  (5,33,(1437023027297278287671303529804545373798:ℚ)/gapDen),
  (6,32,(9373013635885849926668864036114999700273:ℚ)/gapDen),
  (7,31,(49681768110947840707390222270801644593376:ℚ)/gapDen),
  (8,30,(218980719725718726247552147974924893982564:ℚ)/gapDen),
  (9,29,(816708269096963029827069935937594846207480:ℚ)/gapDen),
  (10,28,(2612482600915707432031017699286841203452444:ℚ)/gapDen),
  (11,27,(7244567589806679536069291495539210018450224:ℚ)/gapDen),
  (12,26,(17565810388933216768899426686335086277767468:ℚ)/gapDen),
  (13,25,(37499632340323143360654363479172882475672152:ℚ)/gapDen),
  (14,24,(70879582416639880949937569910956583227694420:ℚ)/gapDen),
  (15,23,(119154538726113425229392053392395992788853280:ℚ)/gapDen),
  (16,22,(178795406144690538576625188662612268201958670:ℚ)/gapDen),
  (17,21,(240144833965474271794461435426111273477865460:ℚ)/gapDen),
  (18,20,(289312510491134125656286110052700896591478770:ℚ)/gapDen),
  (19,19,(313083924526710229594777107033323519204323960:ℚ)/gapDen),
  (20,18,(304585066549888334302534703726563073200619506:ℚ)/gapDen),
  (21,17,(266443184642049751180003582768088142673870836:ℚ)/gapDen),
  (22,16,(209498454494440806464013676686917364379180302:ℚ)/gapDen),
  (23,15,(147910189047621522890816257603838642699854368:ℚ)/gapDen),
  (24,14,(93611181687152988273395673977856189343145300:ℚ)/gapDen),
  (25,13,(52981261987931098640641374535758916828160600:ℚ)/gapDen),
  (26,12,(26728393221945861908392498851093653462528300:ℚ)/gapDen),
  (27,11,(11968729060419156550399972828578115183274800:ℚ)/gapDen),
  (28,10,(4731600578469501853493622273501676562115100:ℚ)/gapDen),
  (29,9,(1640145149361586714691890115207363837419000:ℚ)/gapDen),
  (30,8,(494187140820656982988307846755870079225700:ℚ)/gapDen),
  (31,7,(127992056472796600700480330065914549477600:ℚ)/gapDen),
  (32,6,(28081559997781945663174575874750807698225:ℚ)/gapDen),
  (33,5,(5118229695761799014628791268572874126950:ℚ)/gapDen),
  (34,4,(754190334461129845775929466460716783375:ℚ)/gapDen),
  (35,3,(86334432578062861125737807824081918100:ℚ)/gapDen),
  (36,2,(7204140709965211813712497318673493175:ℚ)/gapDen),
  (37,1,(389835229900482335241886341549918550:ℚ)/gapDen),
  (38,0,(10267829038741118235207535303945225:ℚ)/gapDen)
]
end Math.B699.N46.N76
namespace Math.B699.N46.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N76
namespace Math.B699.N46.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 2039047009230089621022190639415270213419008
end Math.B699.N46.N77
namespace Math.B699.N46.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(10267829038741118235207535303945225:ℚ)/gapDen),
  (1,37,(390862050615522808329886341549918550:ℚ)/gapDen),
  (2,36,(7237696130068823905309297318673493175:ℚ)/gapDen),
  (3,35,(86892545845628362307853647824081918100:ℚ)/gapDen),
  (4,34,(760471366240626946083262586460716783375:ℚ)/gapDen),
  (5,33,(5171669615817890091026085164252874126950:ℚ)/gapDen),
  (6,32,(28445168688697445582332531008190807698225:ℚ)/gapDen),
  (7,31,(130036635724222175449285799897082549477600:ℚ)/gapDen),
  (8,30,(503893898177017732675269731382814079225700:ℚ)/gapDen),
  (9,29,(1679648161203787827412117577889086717419000:ℚ)/gapDen),
  (10,28,(4870981025585392223555278485309788382915100:ℚ)/gapDen),
  (11,27,(12398861585680891269188955148969320866474800:ℚ)/gapDen),
  (12,26,(27897438936542122745631206028099115785728300:ℚ)/gapDen),
  (13,25,(55794878010519910453861634067252598750208600:ℚ)/gapDen),
  (14,24,(99633710774355845620569858846309949606927700:ℚ)/gapDen),
  (15,23,(159413937248991707532528415349887028177887776:ℚ)/gapDen),
  (16,22,(229157534797391148631825389927593669601156366:ℚ)/gapDen),
  (17,21,(296556809738110507988509954945528147128090612:ℚ)/gapDen),
  (18,20,(345982944694501326435703725593432517400461298:ℚ)/gapDen),
  (19,19,(364192573362636846669692825906767828013478520:ℚ)/gapDen),
  (20,18,(345982944694505299509321356249813458763513842:ℚ)/gapDen),
  (21,17,(296556809738147416284959743701736215331733492:ℚ)/gapDen),
  (22,16,(229157534797659367790157364205675155920149774:ℚ)/gapDen),
  (23,15,(159413937250545647174677698383749617224999456:ℚ)/gapDen),
  (24,14,(99633710781591029484362456149158296574172500:ℚ)/gapDen),
  (25,13,(55794878037690976511242975443528646081536600:ℚ)/gapDen),
  (26,12,(27897439018845488255621487721764323040768300:ℚ)/gapDen),
  (27,11,(12398861786153550335831772320784143573674800:ℚ)/gapDen),
  (28,10,(4870981415988894774791053411736627832515100:ℚ)/gapDen),
  (29,9,(1679648764134101646479673590254009597419000:ℚ)/gapDen),
  (30,8,(503894629240230493943902077076202879225700:ℚ)/gapDen),
  (31,7,(130037323674898191985523116664826549477600:ℚ)/gapDen),
  (32,6,(28445664553883979496833181770430807698225:ℚ)/gapDen),
  (33,5,(5171939009797087181242396685532874126950:ℚ)/gapDen),
  (34,4,(760579266146630467829764218460716783375:ℚ)/gapDen),
  (35,3,(86923344702472053466258767824081918100:ℚ)/gapDen),
  (36,2,(7243612058539337788854897318673493175:ℚ)/gapDen),
  (37,1,(391546597758883123721886341549918550:ℚ)/gapDen),
  (38,0,(10303857835760082203207535303945225:ℚ)/gapDen)
]
end Math.B699.N46.N77
namespace Math.B699.N46.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (50045175481493571025:ℚ) / 9903520314283042199192993792
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N77
namespace Math.B699.N46.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 3410512607094195460639097831351648256
end Math.B699.N46.N7
namespace Math.B699.N46.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(2018072301229322493771918843:ℚ)/gapDen),
  (1,37,(76686747446714254763332916034:ℚ)/gapDen),
  (2,36,(1418704827764213713121658946629:ℚ)/gapDen),
  (3,35,(17024457933170564557459907359548:ℚ)/gapDen),
  (4,34,(148964006915242439877774189396045:ℚ)/gapDen),
  (5,33,(1012955247023648591168864487893106:ℚ)/gapDen),
  (6,32,(5571253858630067251428754683412083:ℚ)/gapDen),
  (7,31,(25468589068023164577960021409883808:ℚ)/gapDen),
  (8,30,(98690782638589762739595082963299756:ℚ)/gapDen),
  (9,29,(328969275461965875798650276544332520:ℚ)/gapDen),
  (10,28,(954010898839701039816085801978564308:ℚ)/gapDen),
  (11,27,(2428391378864693555895491132309072784:ℚ)/gapDen),
  (12,26,(5463880602445560500764855047695413764:ℚ)/gapDen),
  (13,25,(10927761204891121001529710095390827528:ℚ)/gapDen),
  (14,24,(19513859294448430359874482313197906300:ℚ)/gapDen),
  (15,23,(31222174867941201193801657687320445536:ℚ)/gapDen),
  (16,22,(44881876316793699364703056557844070250:ℚ)/gapDen),
  (17,21,(58082427703299282823854023281525005660:ℚ)/gapDen),
  (18,20,(67762829783722131546467902148230936470:ℚ)/gapDen),
  (19,19,(71329284737946344534037935759903912040:ℚ)/gapDen),
  (20,18,(67762791848701803302406976696911296406:ℚ)/gapDen),
  (21,17,(58082326589840692868183965375059336540:ℚ)/gapDen),
  (22,16,(44881673018396313097786458787221995370:ℚ)/gapDen),
  (23,15,(31221840113470534783134852021598175840:ℚ)/gapDen),
  (24,14,(19513400405849644886473267364602440060:ℚ)/gapDen),
  (25,13,(10927233178014638193242126283496317960:ℚ)/gapDen),
  (26,12,(5463368068841961904770816054306583044:ℚ)/gapDen),
  (27,11,(2427970715039669125071139065667480464:ℚ)/gapDen),
  (28,10,(953718956704108910928296248590470868:ℚ)/gapDen),
  (29,9,(328798359428098501185338523999093480:ℚ)/gapDen),
  (30,8,(98606787867487532593653032873307564:ℚ)/gapDen),
  (31,7,(25434213731076774184489362960639648:ℚ)/gapDen),
  (32,6,(5559675960772344245134084136058483:ℚ)/gapDen),
  (33,5,(1009800580581674138271487855061106:ℚ)/gapDen),
  (34,4,(148285852418019655824205062996045:ℚ)/gapDen),
  (35,3,(16913735984034016773611152159548:ℚ)/gapDen),
  (36,2,(1405800673746213308903802946629:ℚ)/gapDen),
  (37,1,(75730320091415153026372916034:ℚ)/gapDen),
  (38,0,(1984190765363463626571918843:ℚ)/gapDen)
]
end Math.B699.N46.N7
namespace Math.B699.N46.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N7
namespace Math.B699.N46.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 894045416874100774833775661901846480420864
end Math.B699.N46.N8
namespace Math.B699.N46.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(520143703995439808924069093179392:ℚ)/gapDen),
  (1,37,(19722066612718102171199187460816896:ℚ)/gapDen),
  (2,36,(363967946165699588148228245849112576:ℚ)/gapDen),
  (3,35,(4355794441371039514606285818310950912:ℚ)/gapDen),
  (4,34,(37999016201865164847590999325683220480:ℚ)/gapDen),
  (5,33,(257538091826307052392147269784464523264:ℚ)/gapDen),
  (6,32,(1411290541143513263685156393352346468352:ℚ)/gapDen),
  (7,31,(6425706591603369892533200084268830687232:ℚ)/gapDen),
  (8,30,(24789797974371149714798781902483830603776:ℚ)/gapDen),
  (9,29,(82233168330806857947582196160734376755200:ℚ)/gapDen),
  (10,28,(237214738680316757728491143468131430694912:ℚ)/gapDen),
  (11,27,(600331185502891957814308715663219685851136:ℚ)/gapDen),
  (12,26,(1342239046395571381769590821330332031123456:ℚ)/gapDen),
  (13,25,(2666082735869822937299900548491924310327296:ℚ)/gapDen),
  (14,24,(4725424923230406306720239599917604782735360:ℚ)/gapDen),
  (15,23,(7499655073132441888349579667482710586163200:ℚ)/gapDen),
  (16,22,(10686558407904674434568908022280819564871680:ℚ)/gapDen),
  (17,21,(13699073803528020529148356056396601507184640:ℚ)/gapDen),
  (18,20,(15819417588685647511818155499347887095545856:ℚ)/gapDen),
  (19,19,(16469249939707695258406556673965169070571520:ℚ)/gapDen),
  (20,18,(15461079234595534604446655135002145461370880:ℚ)/gapDen),
  (21,17,(13084324982207444215246291961369999848243200:ℚ)/gapDen),
  (22,16,(9973136214003306843220602542237677303234560:ℚ)/gapDen),
  (23,15,(6836808093328302729802236451134180040900608:ℚ)/gapDen),
  (24,14,(4206463101302735772268355583995924540620800:ℚ)/gapDen),
  (25,13,(2316441274974041937642395592283199437996032:ℚ)/gapDen),
  (26,12,(1137673747497830306415543302475090937430016:ℚ)/gapDen),
  (27,11,(496076957690304754654608442509917115088896:ℚ)/gapDen),
  (28,10,(190968377588499201080854671173255117156352:ℚ)/gapDen),
  (29,9,(64443774715125709994106259596569664122880:ℚ)/gapDen),
  (30,8,(18894466476587458166241832930622851236864:ℚ)/gapDen),
  (31,7,(4758659262674206153410567494640580964352:ℚ)/gapDen),
  (32,6,(1014418561512698648942689550151502085952:ℚ)/gapDen),
  (33,5,(179462835360058418572596256221125379264:ℚ)/gapDen),
  (34,4,(25638515137914164268968297726130570480:ℚ)/gapDen),
  (35,3,(2841776916036990628167786712673850912:ℚ)/gapDen),
  (36,2,(229277457709547290708777712709800076:ℚ)/gapDen),
  (37,1,(11977274936114964438944646870504396:ℚ)/gapDen),
  (38,0,(304036376283540453142947699820017:ℚ)/gapDen)
]
end Math.B699.N46.N8
namespace Math.B699.N46.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N8
namespace Math.B699.N46.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 245753332903228760148436883460427762906900172548079616
end Math.B699.N46.N9
namespace Math.B699.N46.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(83572882747658001237886770160985478474498048:ℚ)/gapDen),
  (1,37,(3117510183950449700592497993157448182030925824:ℚ)/gapDen),
  (2,36,(56586234844302373813809918897655991367572127744:ℚ)/gapDen),
  (3,35,(665870290757271190458457431712385176410865532928:ℚ)/gapDen),
  (4,34,(5710256424127071747708563777733286709595073413120:ℚ)/gapDen),
  (5,33,(38034391728796178990420730360824050663326499209216:ℚ)/gapDen),
  (6,32,(204785229550044730904581117672371375644135745650688:ℚ)/gapDen),
  (7,31,(915905756596415386201340482176282945460990837260288:ℚ)/gapDen),
  (8,30,(3470215639642710435850971236032793948073729894383616:ℚ)/gapDen),
  (9,29,(11303049833307748044910585022856093796000863061278720:ℚ)/gapDen),
  (10,28,(32009064117900799787429687217727768056506234896908288:ℚ)/gapDen),
  (11,27,(79511270156672220126099085965847613507886438703693824:ℚ)/gapDen),
  (12,26,(174463434112935915883067907334171036854268738198831104:ℚ)/gapDen),
  (13,25,(340033668006328158327082798265952954821664305691230208:ℚ)/gapDen),
  (14,24,(591298523524125268418629531326831764289907174303334400:ℚ)/gapDen),
  (15,23,(920610178429267415415010261646547211688035368069758976:ℚ)/gapDen),
  (16,22,(1286764275024023562336326047974983986572302434122596352:ℚ)/gapDen),
  (17,21,(1617872637287701736895665560627991111819758275246686208:ℚ)/gapDen),
  (18,20,(1832349244731735044893041618500234940731767778048999424:ℚ)/gapDen),
  (19,19,(1870837982816491718904852635736882865803356408716984320:ℚ)/gapDen),
  (20,18,(1722399926434663448668350639675507910444277238870835200:ℚ)/gapDen),
  (21,17,(1429459330689324417279548418867389701880056321128529920:ℚ)/gapDen),
  (22,16,(1068513671674577616088714710205429777838124788709457920:ℚ)/gapDen),
  (23,15,(718353305667771538854546280359756632342812956258467840:ℚ)/gapDen),
  (24,14,(433464416694782886999515580777103939295735426662072320:ℚ)/gapDen),
  (25,13,(234116032451502045784705409283681710378945529098993664:ℚ)/gapDen),
  (26,12,(112779245879250319539851878636426996035965480232861696:ℚ)/gapDen),
  (27,11,(48238760738855702317471441102625534246967000854003712:ℚ)/gapDen),
  (28,10,(18217292381684837285168043831743838392100864678162432:ℚ)/gapDen),
  (29,9,(6031474103388198298020329209906281532462020580700160:ℚ)/gapDen),
  (30,8,(1735189284271485758303244498794672475572325382505472:ℚ)/gapDen),
  (31,7,(428864829803501529147306709054226003636542573178880:ℚ)/gapDen),
  (32,6,(89729288794109253431161333135480230604401771157056:ℚ)/gapDen),
  (33,5,(15582371752923090670374307428127470208953975218880:ℚ)/gapDen),
  (34,4,(2185532315179339889103859225657629808057424461680:ℚ)/gapDen),
  (35,3,(237861895671125415694025802162753311642852852640:ℚ)/gapDen),
  (36,2,(18846605449997277875814417896695613098933458108:ℚ)/gapDen),
  (37,1,(967015473781781176773380308814884190430949260:ℚ)/gapDen),
  (38,0,(24114089024227171216545117428777378479740801:ℚ)/gapDen)
]
end Math.B699.N46.N9
namespace Math.B699.N46.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (7:ℚ) / 16
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N9
namespace Math.B699.N46.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 67552161772951568489226529278892835318757000565168572052751253504
end Math.B699.N46.N10
namespace Math.B699.N46.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(6628430318840848131177844061765020789446460086518022144:ℚ)/gapDen),
  (1,37,(244914933466130084441295088169236325288740601957594431488:ℚ)/gapDen),
  (2,36,(4403388015317366903251678936401150655443579807661345996800:ℚ)/gapDen),
  (3,35,(51326406348042707751777992445650759012926413659722437623808:ℚ)/gapDen),
  (4,34,(436001198389225740956135565852770384888635122135526507806720:ℚ)/gapDen),
  (5,33,(2876700179759467942712319574026673804553475718042203709243392:ℚ)/gapDen),
  (6,32,(15342895253647731608680089431778140897376100602359062053519360:ℚ)/gapDen),
  (7,31,(67975711470791795277589169686302012621465276540924915433340928:ℚ)/gapDen),
  (8,30,(255127061313363406050045157034053116556556005965069638789234688:ℚ)/gapDen),
  (9,29,(823179553966860261398458304567784978981034846362146256464117760:ℚ)/gapDen),
  (10,28,(2309252353039621742177074575540214872193386249098572137114894336:ℚ)/gapDen),
  (11,27,(5682322929644700982449681612772892562118763613241797805237862400:ℚ)/gapDen),
  (12,26,(12350891379796534751966057898123997167835464504848116563610435584:ℚ)/gapDen),
  (13,25,(23845625555647636512291603388365973440865915180820562408703524864:ℚ)/gapDen),
  (14,24,(41075321086032222911979149729597746768723423987193342412214763520:ℚ)/gapDen),
  (15,23,(63347546076780961563067236643095356722295616566044015894043033600:ℚ)/gapDen),
  (16,22,(87704759919073339799541732172387076776071345760053955223491706880:ℚ)/gapDen),
  (17,21,(109226126244086657041492736827853622103003591081415190977729003520:ℚ)/gapDen),
  (18,20,(122527543519415240996655808343119799474701834047506551106583920640:ℚ)/gapDen),
  (19,19,(123904549602720654584628937288253221177731282277598463183091138560:ℚ)/gapDen),
  (20,18,(112976940693298354655289788182117406971426395738414566768135110656:ℚ)/gapDen),
  (21,17,(92855575158679201929149894176734674267451056165530039836882763776:ℚ)/gapDen),
  (22,16,(68733493892443518142091207977829260554877917749273810182124470272:ℚ)/gapDen),
  (23,15,(45755801137395502741556150652449018534921025789400579079880572928:ℚ)/gapDen),
  (24,14,(27336581837902531822237325862878070067807389673657755315766886400:ℚ)/gapDen),
  (25,13,(14617143002662878269001032743497439640505572182423821479385956352:ℚ)/gapDen),
  (26,12,(6970331816655492504424159101437198338424557629506576695104946176:ℚ)/gapDen),
  (27,11,(2950934651606260362148187603367642403254362748080556254949113856:ℚ)/gapDen),
  (28,10,(1102874364792541920866548449294429879605795001505817562415951872:ℚ)/gapDen),
  (29,9,(361307266615084426341208319910850662170464571685692556527431680:ℚ)/gapDen),
  (30,8,(102833663000218320676002941616973023566844093845804128286229504:ℚ)/gapDen),
  (31,7,(25139663781897867772767891609149953159494029186989796770639872:ℚ)/gapDen),
  (32,6,(5201510582932451284027265943142138704511464476204739418577472:ℚ)/gapDen),
  (33,5,(893058692485587222600774436439148884750737721146857110195904:ℚ)/gapDen),
  (34,4,(123804957477717328247919480031485105374166162664100172455280:ℚ)/gapDen),
  (35,3,(13314052374475137876139221307909072017120117332281314352032:ℚ)/gapDen),
  (36,2,(1042027170674335333828615767351791553952227541112961091836:ℚ)/gapDen),
  (37,1,(52793449531120607429167147780700145153061785832568209356:ℚ)/gapDen),
  (38,0,(1299394496377220490980804429946158037616239277216535937:ℚ)/gapDen)
]
end Math.B699.N46.N10
namespace Math.B699.N46.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (7:ℚ) / 16
def leafB:ℚ:= (15:ℚ) / 32
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N10
namespace Math.B699.N46.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 18568596837691415299400452581659596210097603379100962156389518119851865931776
end Math.B699.N46.N11
namespace Math.B699.N46.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(357174839458723359241191551385002995994194271625964784628717846528:ℚ)/gapDen),
  (1,37,(13103089395413166096270237269402575462393768381296421815891278168064:ℚ)/gapDen),
  (2,36,(233867721045029933268541787084228677268778745384472225993988646109184:ℚ)/gapDen),
  (3,35,(2705713562849214225131020375523695558923775287620820396407863753310208:ℚ)/gapDen),
  (4,34,(22809453303374019262924409228439138902636328218916873157336807841464320:ℚ)/gapDen),
  (5,33,(149324884790478849659064845623299805266711373396922144029613813321957376:ℚ)/gapDen),
  (6,32,(790086620808237060086246516913775240540733146714129218649270853270765568:ℚ)/gapDen),
  (7,31,(3471884339005883932444261443537710876965749350806274754013160910952071168:ℚ)/gapDen),
  (8,30,(12921737912903281396877709654352753858303974627973884733935685045139275776:ℚ)/gapDen),
  (9,29,(41334701561313500823914555542165732727823299235184545768737981408917585920:ℚ)/gapDen),
  (10,28,(114932808214590879564697719407259800392855282370870543690208679122507399168:ℚ)/gapDen),
  (11,27,(280246784460073717796167234346615389791856846730071842447779310723152216064:ℚ)/gapDen),
  (12,26,(603444660185021628555339158954891123451625818253411845690268669088989446144:ℚ)/gapDen),
  (13,25,(1153842698599292523977238317526526084507747034023481808372514098181243404288:ℚ)/gapDen),
  (14,24,(1967810432076413201768855044349885689901174660702869814995007615344312320000:ℚ)/gapDen),
  (15,23,(3003673865008793334562802984794544248606384653329150260145832624940872892416:ℚ)/gapDen),
  (16,22,(4114460791907102364965304282708465662809541978586677700180618950784350945280:ℚ)/gapDen),
  (17,21,(5067784051563073094591342467973954524886296386813227062030923337232768040960:ℚ)/gapDen),
  (18,20,(5620177855594942200223016756860848663051901247260512830537647926528882769920:ℚ)/gapDen),
  (19,19,(5616142931405408559327063076227740174598838162696937877413403865557541847040:ℚ)/gapDen),
  (20,18,(5057905400347212963249214854603681662457373466515867039573419221423120449536:ℚ)/gapDen),
  (21,17,(4103916953357971347101119737104303826954473313117243242040082193887560990720:ℚ)/gapDen),
  (22,16,(2997306331412795080143828296931148575520867405139470544816371732243432734720:ℚ)/gapDen),
  (23,15,(1967544211792546950087171426319173310731758312928175712804684795479552163840:ℚ)/gapDen),
  (24,14,(1158406039707943983518561058960876367466205375984574925928947839154040668160:ℚ)/gapDen),
  (25,13,(609981994112195128600558905487081383453105136292628983140229533604351508480:ℚ)/gapDen),
  (26,12,(286233284350311623538236786915379950828514121412832516548435768005991645184:ℚ)/gapDen),
  (27,11,(119147397055163017703833910427691681179309595230074605678340690595659218944:ℚ)/gapDen),
  (28,10,(43744577431996792882636712332179918530919796399154604469567527013345456128:ℚ)/gapDen),
  (29,9,(14064631425992992222256141429230167902105242911767859606369027774940999680:ℚ)/gapDen),
  (30,8,(3924479677983169920031176679286232897410009255106911616087849082583860224:ℚ)/gapDen),
  (31,7,(939506765212563793853921498173362629174433922003513428419697713769934848:ℚ)/gapDen),
  (32,6,(190113941341184307107961073285929297269732729946580075462714444937583168:ℚ)/gapDen),
  (33,5,(31879015891770381663537471032655215194103167557719093061642469295261376:ℚ)/gapDen),
  (34,4,(4309622271563234808877493079752535644158122049148479725734252754814320:ℚ)/gapDen),
  (35,3,(451185904491303771371580218667140774521171664831945186399197197410208:ℚ)/gapDen),
  (36,2,(34313083477641407442102972606287102746645485394449162487875510546684:ℚ)/gapDen),
  (37,1,(1685782496069790792051771198070559114738818395076052606490477855564:ℚ)/gapDen),
  (38,0,(40143205274113295623280672895933594946570470031613018048230737153:ℚ)/gapDen)
]
end Math.B699.N46.N11
namespace Math.B699.N46.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (15:ℚ) / 32
def leafB:ℚ:= (31:ℚ) / 64
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N11
namespace Math.B699.N46.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 5104097033631593526456255503732911048123824094797934230004903536765643042659487180652544
end Math.B699.N46.N12
namespace Math.B699.N46.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(11034480243771604486449307284282137707726786313288063913280561070982857490432:ℚ)/gapDen),
  (1,37,(397273191853733456194033106097272578996812849024304334972122869844115944636416:ℚ)/gapDen),
  (2,36,(6952850164078676097195538084419548659661215005408772501241536831398273871773696:ℚ)/gapDen),
  (3,35,(78805605494321528562202714592204365049352413667494157525090955258333879024484352:ℚ)/gapDen),
  (4,34,(650203111682978913400401958415624225787579653284083862909246095566901977630638080:ℚ)/gapDen),
  (5,33,(4161681826059595511122078871549482831648907146085331652113781183687046889360850944:ℚ)/gapDen),
  (6,32,(21504116206726576453268191434287201116597235142501646057356206412509660453422497792:ℚ)/gapDen),
  (7,31,(92170125593253121246626164260977416498059569308997705129162767522152110740578762752:ℚ)/gapDen),
  (8,30,(334154593222539815386151264647664957888273375691929306019871974930918148109852737536:ℚ)/gapDen),
  (9,29,(1039721531323025765461290190789971477112602568972585061673914117625064560069810585600:ℚ)/gapDen),
  (10,28,(2807636488154591996002370185081487488816566007062385218608344432957891553466569981952:ℚ)/gapDen),
  (11,27,(6637262978922779974730405490384307474369291636311407183651957828211403471426374598656:ℚ)/gapDen),
  (12,26,(13830071145336087981105120348111851136372518563774648940246922821948743760726024257536:ℚ)/gapDen),
  (13,25,(25537607573114849154136406598892534571830694860809205132048562566079308845559364714496:ℚ)/gapDen),
  (14,24,(41964480375653326982171043900973185653846972570717326035456403767067185094847323176960:ℚ)/gapDen),
  (15,23,(61564785640982241785608349735336496933155632444618846837481724685943860842287071232000:ℚ)/gapDen),
  (16,22,(80829936849595678305105286362503559463715082174144847025074613476483300131747429089280:ℚ)/gapDen),
  (17,21,(95130694962248871654796670161903640986592358519342307156203282789002383863776469319680:ℚ)/gapDen),
  (18,20,(100462225600274744246318299847028294121385469578932186269850939605993827355592067383296:ℚ)/gapDen),
  (19,19,(95228149038082105812437873501567188982267170810097241173456419318718936158911772753920:ℚ)/gapDen),
  (20,18,(80999491652059289846719736026105622108515765989711696699944074937057244484443981742080:ℚ)/gapDen),
  (21,17,(61766228646496449432465919076891324575926232181195418887911392609637342477172460748800:ℚ)/gapDen),
  (22,16,(42157913127035128089299591811516513582463341373303814985710290295925001237180083732480:ℚ)/gapDen),
  (23,15,(25695635485571441303079743386997012667857247875903213776362269709218443732133140758528:ℚ)/gapDen),
  (24,14,(13942262283477751195153097579448819202245539654964251290593575408994233055145500672000:ℚ)/gapDen),
  (25,13,(6707133228677259124054339572594564066638165067901307026811040881382352434242088271872:ℚ)/gapDen),
  (26,12,(2845942280429006829423293111012084198053410903774665686979289788583642553905266343936:ℚ)/gapDen),
  (27,11,(1058207238905131945316793000378950661136893775144309353529145870342078665210127548416:ℚ)/gapDen),
  (28,10,(341985423614057185806698372668976487750051862379952574182360587390302136714791022592:ℚ)/gapDen),
  (29,9,(95067168583754363928508918592244489248555855706039402782030481383505042898244628480:ℚ)/gapDen),
  (30,8,(22433071571324887844088967179387047482159604106791100143931912787543352099281388544:ℚ)/gapDen),
  (31,7,(4417192469444671217259713493752034158873309508844766962060080020876428185569390592:ℚ)/gapDen),
  (32,6,(709644257656295025703134458164749070734055747279189927612450731165097026968304192:ℚ)/gapDen),
  (33,5,(90279089990603417898456232080289208324978836515039275650239284974346543937418944:ℚ)/gapDen),
  (34,4,(8741552471844545626665737194955011985127135919838323630667009042481009999988080:ℚ)/gapDen),
  (35,3,(613725740191989846738110342025326157787518129281584856544205606489278151784352:ℚ)/gapDen),
  (36,2,(30113988254540126063174523550501377158217562198764516615535135014091864211196:ℚ)/gapDen),
  (37,1,(1089898513655740112852187517834265303510855912502427890475420315474164323916:ℚ)/gapDen),
  (38,0,(30285556056207379869400721337373617654991735672662872594880520998870381057:ℚ)/gapDen)
]
end Math.B699.N46.N12
namespace Math.B699.N46.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (31:ℚ) / 64
def leafB:ℚ:= (63:ℚ) / 128
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N12
namespace Math.B699.N46.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 5104097033631593526456255503732911048123824094797934230004903536765643042659487180652544
end Math.B699.N46.N13
namespace Math.B699.N46.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(30285556056207379869400721337373617654991735672662872594880520998870381057:ℚ)/gapDen),
  (1,37,(1211803746616020757222267303806129638268515998619950426735499280439984636416:ℚ)/gapDen),
  (2,36,(34624481874070509904867475631460357544250985385112850457158056717827215773696:ℚ)/gapDen),
  (3,35,(694903380877331221798343687716960937351308455199664385231100995273926589284352:ℚ)/gapDen),
  (4,34,(9688362575628732540262864420159457507725759588704806921226720534374857656238080:ℚ)/gapDen),
  (5,33,(98323630681803187478492054339956811456188328461906284388713333785828392062418944:ℚ)/gapDen),
  (6,32,(762708789201768054929616793082724676419709752192055721281187952220248796343304192:ℚ)/gapDen),
  (7,31,(4700007064218035724662735701074369668881328231952765546501833426036582529569390592:ℚ)/gapDen),
  (8,30,(23684493376222517951971478572859474481744698751706734864126294513899231273281388544:ℚ)/gapDen),
  (9,29,(99755438232120652780223029643743214292052833857226919369206681633243763480964628480:ℚ)/gapDen),
  (10,28,(357075271207868147988222290660050538575972238780700451918285157116740686573671022592:ℚ)/gapDen),
  (11,27,(1100405899335717344933347966226055006489773815399800678498165576660552103159362748416:ℚ)/gapDen),
  (12,26,(2949376515875597385472069695070636517854171505687413942311558483468244265040856743936:ℚ)/gapDen),
  (13,25,(6930896871355133308566055378366389710787963968734911515537902584202496828748827983872:ℚ)/gapDen),
  (14,24,(14371855662057674884493599975402926210426233969706648085459077757935542967805673472000:ℚ)/gapDen),
  (15,23,(26430741851457270238368187303058784399569958699405405669723326962633276313658785267712:ℚ)/gapDen),
  (16,22,(43282864750767404566688911298063241166945322069345366021497680086666511793115168243712:ℚ)/gapDen),
  (17,21,(63309779636847137192608062826254700896616399187207561469902118935264021414536758165504:ℚ)/gapDen),
  (18,20,(82901939563584850582251905633299291541730885506892822162081479247968888882338920923136:ℚ)/gapDen),
  (19,19,(97336914498531382881634296321061700591465201767153711881569624879379248495174552125440:ℚ)/gapDen),
  (20,18,(102565628503008052039494700189127352582951289158781762976822146540579375808178334728192:ℚ)/gapDen),
  (21,17,(97018664122134019052492154610907372238894956712668207571077425276378972496328017313792:ℚ)/gapDen),
  (22,16,(82353953432374820224843673785750279721073211417748858430105786043936411252638848385024:ℚ)/gapDen),
  (23,15,(62669848321535601616992482989223818677505900077783052723614685854024371021525775548416:ℚ)/gapDen),
  (24,14,(42682910387791059155061575389021480558820270916636751444711787525499318065606437109760:ℚ)/gapDen),
  (25,13,(25955311962209426816069798391968017721421696367270736773560024879485035908154074857472:ℚ)/gapDen),
  (26,12,(14046528930423210446111474931239897998754842933586426706341397490845970126425844350976:ℚ)/gapDen),
  (27,11,(6736806811020770271668688757459992006361700927033372201174268961467893909887370919936:ℚ)/gapDen),
  (28,10,(2848038991933829465364479679199734338845864606019347470408964330080438101607230472192:ℚ)/gapDen),
  (29,9,(1054094494351345465603222576185890434037238520928176565696748276767911068121075548160:ℚ)/gapDen),
  (30,8,(338596988546231329868556056493116168850424322364693315185644255356903986810937409536:ℚ)/gapDen),
  (31,7,(93349744897176161572600368816279575290099833274346686049509545480831976165745885184:ℚ)/gapDen),
  (32,6,(21769309719133017330640975732268998400847221493614119484569737352724594460811329536:ℚ)/gapDen),
  (33,5,(4211178582488263397132797036083397471590870017356189650408287374439787531211898880:ℚ)/gapDen),
  (34,4,(657667124595313482779196990853101784919594452126759553841588566595731247291432960:ℚ)/gapDen),
  (35,3,(79679419712217398002192980566446318683973738426071618598597715056678112507985920:ℚ)/gapDen),
  (36,2,(7027368485774161231331223053602388775146466316835464657851789800202317347160064:ℚ)/gapDen),
  (37,1,(401391372411877828216287954554245894043378400993666848963692149229085138092032:ℚ)/gapDen),
  (38,0,(11145178681341488438557296459200082199855766443299372330652760401037634830336:ℚ)/gapDen)
]
end Math.B699.N46.N13
namespace Math.B699.N46.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (63:ℚ) / 128
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N13
namespace Math.B699.N46.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def gapDen:ℚ:= 3410512607094195460639097831351648256
end Math.B699.N46.N14
namespace Math.B699.N46.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N46.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,38,(7447110066790350676831739:ℚ)/gapDen),
  (1,37,(1229166743085107275411411778:ℚ)/gapDen),
  (2,36,(70208427928050113703546340421:ℚ)/gapDen),
  (3,35,(1757532444401722668863018709820:ℚ)/gapDen),
  (4,34,(26075047809226310753593993330765:ℚ)/gapDen),
  (5,33,(264764701126623610403065257158770:ℚ)/gapDen),
  (6,32,(1992681123880032947069620754660979:ℚ)/gapDen),
  (7,31,(11682745884979484041871890108868256:ℚ)/gapDen),
  (8,30,(55182941429614772622207210375556524:ℚ)/gapDen),
  (9,29,(215157393648538345848222584374379240:ℚ)/gapDen),
  (10,28,(705302677891275328715929419801693908:ℚ)/gapDen),
  (11,27,(1972191071146520927287933983471922064:ℚ)/gapDen),
  (12,26,(4759918607378186544220099733561848324:ℚ)/gapDen),
  (13,25,(10014044128075109690516123456972088328:ℚ)/gapDen),
  (14,24,(18518775187969760204531663695912233340:ℚ)/gapDen),
  (15,23,(30317491537864758889943905152009650784:ℚ)/gapDen),
  (16,22,(44200774578181568945641669951685001066:ℚ)/gapDen),
  (17,21,(57662841948850906501316135041404902748:ℚ)/gapDen),
  (18,20,(67554942417482151655829610278178944918:ℚ)/gapDen),
  (19,19,(71248513805539928259130981746895712360:ℚ)/gapDen),
  (20,18,(67739133362221240040191517715716536214:ℚ)/gapDen),
  (21,17,(58077495190576892798792828817582988636:ℚ)/gapDen),
  (22,16,(44881227340124072974257743008314031978:ℚ)/gapDen),
  (23,15,(31222134306298281272458323806614078048:ℚ)/gapDen),
  (24,14,(19513859294448430359874482313197906300:ℚ)/gapDen),
  (25,13,(10927761204891121001529710095390827528:ℚ)/gapDen),
  (26,12,(5463880602445560500764855047695413764:ℚ)/gapDen),
  (27,11,(2428391378864693555895491132309072784:ℚ)/gapDen),
  (28,10,(954010898839701039816085801978564308:ℚ)/gapDen),
  (29,9,(328969275461965875798650276544332520:ℚ)/gapDen),
  (30,8,(98690782638589762739595082963299756:ℚ)/gapDen),
  (31,7,(25468589068023164577960021409883808:ℚ)/gapDen),
  (32,6,(5571253858630067251428754683412083:ℚ)/gapDen),
  (33,5,(1012955247023648591168864487893106:ℚ)/gapDen),
  (34,4,(148964006915242439877774189396045:ℚ)/gapDen),
  (35,3,(17024457933170564557459907359548:ℚ)/gapDen),
  (36,2,(1418704827764213713121658946629:ℚ)/gapDen),
  (37,1,(76686747446714254763332916034:ℚ)/gapDen),
  (38,0,(2018072301229322493771918843:ℚ)/gapDen)
]
end Math.B699.N46.N14
namespace Math.B699.N46.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N46.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 23
def seedD:ℕ:= 15
def seedZ:ℚ:= (1:ℚ) / 9
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (46880976166089921083:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N46.N14
namespace Math.B699.N46.Tree
open Polynomial Math.B699.N66 Math.B699.N65
open Math.B699.N46.N80
theorem d548:d1 qLam ((d520).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N46.N72.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N72.d348,Math.B699.N46.N72.d648,Math.B699.N46.N72.d347,Math.B699.N46.N72.seedCore,Math.B699.N46.N72.d336,Polynomial.comp_assoc] using Math.B699.N46.N72.d337)
    (by simpa only [Math.B699.N46.N73.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N73.d348,Math.B699.N46.N73.d648,Math.B699.N46.N73.d347,Math.B699.N46.N73.seedCore,Math.B699.N46.N73.d336,Polynomial.comp_assoc] using Math.B699.N46.N73.d337)
theorem d546:d1 qLam ((d520).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d548)
    (by simpa only [Math.B699.N46.N74.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N74.d348,Math.B699.N46.N74.d648,Math.B699.N46.N74.d347,Math.B699.N46.N74.seedCore,Math.B699.N46.N74.d336,Polynomial.comp_assoc] using Math.B699.N46.N74.d337)
theorem d544:d1 qLam ((d520).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d546)
    (by simpa only [Math.B699.N46.N75.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N75.d348,Math.B699.N46.N75.d648,Math.B699.N46.N75.d347,Math.B699.N46.N75.seedCore,Math.B699.N46.N75.d336,Polynomial.comp_assoc] using Math.B699.N46.N75.d337)
theorem d542:d1 qLam ((d520).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N71.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N71.d348,Math.B699.N46.N71.d648,Math.B699.N46.N71.d347,Math.B699.N46.N71.seedCore,Math.B699.N46.N71.d336,Polynomial.comp_assoc] using Math.B699.N46.N71.d337)
    (by simpa only [Polynomial.comp_assoc] using d544)
theorem d540:d1 qLam ((d520).comp (((halfLeft).comp halfLeft).comp d322)) ((d519).comp (((halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N46.N70.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N70.d348,Math.B699.N46.N70.d648,Math.B699.N46.N70.d347,Math.B699.N46.N70.seedCore,Math.B699.N46.N70.d336,Polynomial.comp_assoc] using Math.B699.N46.N70.d337)
    (by simpa only [Polynomial.comp_assoc] using d542)
theorem d526:d1 qLam ((d520).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N46.N69.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N69.d348,Math.B699.N46.N69.d648,Math.B699.N46.N69.d347,Math.B699.N46.N69.seedCore,Math.B699.N46.N69.d336,Polynomial.comp_assoc] using Math.B699.N46.N69.d337)
    (by simpa only [Polynomial.comp_assoc] using d540)
theorem d524:d1 qLam ((d520).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d526)
    (by simpa only [Math.B699.N46.N76.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N76.d348,Math.B699.N46.N76.d648,Math.B699.N46.N76.d347,Math.B699.N46.N76.seedCore,Math.B699.N46.N76.d336,Polynomial.comp_assoc] using Math.B699.N46.N76.d337)
theorem d562:d1 qLam (d520) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d520)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d524)
    (by simpa only [Math.B699.N46.N77.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N77.d348,Math.B699.N46.N77.d648,Math.B699.N46.N77.d347,Math.B699.N46.N77.seedCore,Math.B699.N46.N77.d336,Polynomial.comp_assoc] using Math.B699.N46.N77.d337)
theorem d581:d1 qLam (d520) (d519):= by
  exact d562
theorem d549:d1 qLam ((d521).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N46.N72.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N72.d349,Math.B699.N46.N72.d649,Math.B699.N46.N72.d347,Math.B699.N46.N72.seedCore,Math.B699.N46.N72.d336,Polynomial.comp_assoc] using Math.B699.N46.N72.d338)
    (by simpa only [Math.B699.N46.N73.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N73.d349,Math.B699.N46.N73.d649,Math.B699.N46.N73.d347,Math.B699.N46.N73.seedCore,Math.B699.N46.N73.d336,Polynomial.comp_assoc] using Math.B699.N46.N73.d338)
theorem d547:d1 qLam ((d521).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d549)
    (by simpa only [Math.B699.N46.N74.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N74.d349,Math.B699.N46.N74.d649,Math.B699.N46.N74.d347,Math.B699.N46.N74.seedCore,Math.B699.N46.N74.d336,Polynomial.comp_assoc] using Math.B699.N46.N74.d338)
theorem d545:d1 qLam ((d521).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d547)
    (by simpa only [Math.B699.N46.N75.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N75.d349,Math.B699.N46.N75.d649,Math.B699.N46.N75.d347,Math.B699.N46.N75.seedCore,Math.B699.N46.N75.d336,Polynomial.comp_assoc] using Math.B699.N46.N75.d338)
theorem d543:d1 qLam ((d521).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N71.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N71.d349,Math.B699.N46.N71.d649,Math.B699.N46.N71.d347,Math.B699.N46.N71.seedCore,Math.B699.N46.N71.d336,Polynomial.comp_assoc] using Math.B699.N46.N71.d338)
    (by simpa only [Polynomial.comp_assoc] using d545)
theorem d541:d1 qLam ((d521).comp (((halfLeft).comp halfLeft).comp d322)) ((d519).comp (((halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N46.N70.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N70.d349,Math.B699.N46.N70.d649,Math.B699.N46.N70.d347,Math.B699.N46.N70.seedCore,Math.B699.N46.N70.d336,Polynomial.comp_assoc] using Math.B699.N46.N70.d338)
    (by simpa only [Polynomial.comp_assoc] using d543)
theorem d527:d1 qLam ((d521).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N46.N69.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N69.d349,Math.B699.N46.N69.d649,Math.B699.N46.N69.d347,Math.B699.N46.N69.seedCore,Math.B699.N46.N69.d336,Polynomial.comp_assoc] using Math.B699.N46.N69.d338)
    (by simpa only [Polynomial.comp_assoc] using d541)
theorem d525:d1 qLam ((d521).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d527)
    (by simpa only [Math.B699.N46.N76.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N76.d349,Math.B699.N46.N76.d649,Math.B699.N46.N76.d347,Math.B699.N46.N76.seedCore,Math.B699.N46.N76.d336,Polynomial.comp_assoc] using Math.B699.N46.N76.d338)
theorem d563:d1 qLam (d521) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d521)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d525)
    (by simpa only [Math.B699.N46.N77.lam,Math.B699.N46.N80.qLam,Math.B699.N46.N77.d349,Math.B699.N46.N77.d649,Math.B699.N46.N77.d347,Math.B699.N46.N77.seedCore,Math.B699.N46.N77.d336,Polynomial.comp_assoc] using Math.B699.N46.N77.d338)
theorem d582:d1 qLam (d521) (d519):= by
  exact d563
theorem d225:d1 eLam ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N12.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N12.d348,Math.B699.N46.N12.d648,Math.B699.N46.N12.d347,Math.B699.N46.N12.seedCore,Math.B699.N46.N12.d336,Polynomial.comp_assoc] using Math.B699.N46.N12.d337)
    (by simpa only [Math.B699.N46.N13.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N13.d348,Math.B699.N46.N13.d648,Math.B699.N46.N13.d347,Math.B699.N46.N13.seedCore,Math.B699.N46.N13.d336,Polynomial.comp_assoc] using Math.B699.N46.N13.d337)
theorem d223:d1 eLam ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N11.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N11.d348,Math.B699.N46.N11.d648,Math.B699.N46.N11.d347,Math.B699.N46.N11.seedCore,Math.B699.N46.N11.d336,Polynomial.comp_assoc] using Math.B699.N46.N11.d337)
    (by simpa only [Polynomial.comp_assoc] using d225)
theorem d221:d1 eLam ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N10.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N10.d348,Math.B699.N46.N10.d648,Math.B699.N46.N10.d347,Math.B699.N46.N10.seedCore,Math.B699.N46.N10.d336,Polynomial.comp_assoc] using Math.B699.N46.N10.d337)
    (by simpa only [Polynomial.comp_assoc] using d223)
theorem d219:d1 eLam ((d211).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N9.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N9.d348,Math.B699.N46.N9.d648,Math.B699.N46.N9.d347,Math.B699.N46.N9.seedCore,Math.B699.N46.N9.d336,Polynomial.comp_assoc] using Math.B699.N46.N9.d337)
    (by simpa only [Polynomial.comp_assoc] using d221)
theorem d217:d1 eLam ((d211).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N46.N8.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N8.d348,Math.B699.N46.N8.d648,Math.B699.N46.N8.d347,Math.B699.N46.N8.seedCore,Math.B699.N46.N8.d336,Polynomial.comp_assoc] using Math.B699.N46.N8.d337)
    (by simpa only [Polynomial.comp_assoc] using d219)
theorem d215:d1 eLam ((d211).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N46.N7.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N7.d348,Math.B699.N46.N7.d648,Math.B699.N46.N7.d347,Math.B699.N46.N7.seedCore,Math.B699.N46.N7.d336,Polynomial.comp_assoc] using Math.B699.N46.N7.d337)
    (by simpa only [Polynomial.comp_assoc] using d217)
theorem d229:d1 eLam (d211) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d211)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d215)
    (by simpa only [Math.B699.N46.N14.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N14.d348,Math.B699.N46.N14.d648,Math.B699.N46.N14.d347,Math.B699.N46.N14.seedCore,Math.B699.N46.N14.d336,Polynomial.comp_assoc] using Math.B699.N46.N14.d337)
theorem d237:d1 eLam (d211) (d210):= by
  exact d229
theorem d226:d1 eLam ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N12.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N12.d349,Math.B699.N46.N12.d649,Math.B699.N46.N12.d347,Math.B699.N46.N12.seedCore,Math.B699.N46.N12.d336,Polynomial.comp_assoc] using Math.B699.N46.N12.d338)
    (by simpa only [Math.B699.N46.N13.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N13.d349,Math.B699.N46.N13.d649,Math.B699.N46.N13.d347,Math.B699.N46.N13.seedCore,Math.B699.N46.N13.d336,Polynomial.comp_assoc] using Math.B699.N46.N13.d338)
theorem d224:d1 eLam ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N11.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N11.d349,Math.B699.N46.N11.d649,Math.B699.N46.N11.d347,Math.B699.N46.N11.seedCore,Math.B699.N46.N11.d336,Polynomial.comp_assoc] using Math.B699.N46.N11.d338)
    (by simpa only [Polynomial.comp_assoc] using d226)
theorem d222:d1 eLam ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N10.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N10.d349,Math.B699.N46.N10.d649,Math.B699.N46.N10.d347,Math.B699.N46.N10.seedCore,Math.B699.N46.N10.d336,Polynomial.comp_assoc] using Math.B699.N46.N10.d338)
    (by simpa only [Polynomial.comp_assoc] using d224)
theorem d220:d1 eLam ((d212).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N46.N9.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N9.d349,Math.B699.N46.N9.d649,Math.B699.N46.N9.d347,Math.B699.N46.N9.seedCore,Math.B699.N46.N9.d336,Polynomial.comp_assoc] using Math.B699.N46.N9.d338)
    (by simpa only [Polynomial.comp_assoc] using d222)
theorem d218:d1 eLam ((d212).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N46.N8.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N8.d349,Math.B699.N46.N8.d649,Math.B699.N46.N8.d347,Math.B699.N46.N8.seedCore,Math.B699.N46.N8.d336,Polynomial.comp_assoc] using Math.B699.N46.N8.d338)
    (by simpa only [Polynomial.comp_assoc] using d220)
theorem d216:d1 eLam ((d212).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N46.N7.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N7.d349,Math.B699.N46.N7.d649,Math.B699.N46.N7.d347,Math.B699.N46.N7.seedCore,Math.B699.N46.N7.d336,Polynomial.comp_assoc] using Math.B699.N46.N7.d338)
    (by simpa only [Polynomial.comp_assoc] using d218)
theorem d230:d1 eLam (d212) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d212)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d216)
    (by simpa only [Math.B699.N46.N14.lam,Math.B699.N46.N80.eLam,Math.B699.N46.N14.d349,Math.B699.N46.N14.d649,Math.B699.N46.N14.d347,Math.B699.N46.N14.seedCore,Math.B699.N46.N14.d336,Polynomial.comp_assoc] using Math.B699.N46.N14.d338)
theorem d238:d1 eLam (d212) (d210):= by
  exact d230
end Math.B699.N46.Tree
namespace Math.B699.N45
open Math.B699.N48
open Math.B699.N65 Math.B699.N18
theorem d572:Math.B699.N46.N80.qLam = qLambda:= rfl
theorem d236:Math.B699.N46.N80.eLam = eLambda:= rfl
theorem d646:rowDelta false = 1:= rfl
theorem d647:rowDelta true = 0:= rfl
theorem d47 (row:Bool):
    d1 qLambda (qWeight 23 15 (rowDelta row) (1 / 9)) (qCore 23 15 (1 / 9)):= by
  cases row with
  | false =>
    simpa only [d646,d572,
      Math.B699.N46.N80.d521,
      Math.B699.N46.N80.d519,
      Math.B699.N46.N80.qSeedC,
      Math.B699.N46.N80.qSeedD,
      Math.B699.N46.N80.qSeedZ] using
        Math.B699.N46.Tree.d582
  | true =>
    simpa only [d647,d572,
      Math.B699.N46.N80.d520,
      Math.B699.N46.N80.d519,
      Math.B699.N46.N80.qSeedC,
      Math.B699.N46.N80.qSeedD,
      Math.B699.N46.N80.qSeedZ] using
        Math.B699.N46.Tree.d581
theorem d29 (row:Bool):
    d1 eLambda (eWeight 23 15 (rowDelta row) (1 / 9)) (eCore 23 15 (1 / 9)):= by
  cases row with
  | false =>
    simpa only [d646,d236,
      Math.B699.N46.N80.d212,
      Math.B699.N46.N80.d210,
      Math.B699.N46.N80.eSeedC,
      Math.B699.N46.N80.eSeedD,
      Math.B699.N46.N80.eSeedZ] using
        Math.B699.N46.Tree.d238
  | true =>
    simpa only [d647,d236,
      Math.B699.N46.N80.d211,
      Math.B699.N46.N80.d210,
      Math.B699.N46.N80.eSeedC,
      Math.B699.N46.N80.eSeedD,
      Math.B699.N46.N80.eSeedZ] using
        Math.B699.N46.Tree.d237
theorem d58
    (Y e f A C:ℕ) (hY:d683 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 3 ^ e * A) (hwindowQ:Y ≤ 2 ^ f * C)
    (hupperQ:2 ^ f * C ≤ 2 * Y)
    (hgap:|(3:ℤ) ^ e * (A:ℤ) - (2:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 226 ≤ A ^ 1000 ∨ Y ^ 268 ≤ C ^ 1000:= by
  exact d688 d47 d29
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N45
namespace Math.B699.N45
open Math.B699.N48
open N5.N44
open N5.N32
theorem d335 {n a b:ℕ} (ha:a < 11) (hb:b < 11):
    |((n - a:ℕ):ℤ) - ((n - b:ℕ):ℤ)| ≤ 10:= by
  apply abs_le.mpr
  constructor <;> omega
theorem d62 {n p:ℕ} (hn:20 ≤ n) (window:d2 n p):
    ceilHalf n ≤ p ^ ((n.choose 11).factorization p) * window.cofactor ∧
      p ^ ((n.choose 11).factorization p) * window.cofactor ≤ 2 * ceilHalf n:= by
  have hrepr:p ^ ((n.choose 11).factorization p) * window.cofactor = n - window.offset:= by
    simpa only [d472,Nat.mul_comm] using window.equation
  simpa only [← hrepr] using d713 hn window.offset_lt
theorem d135 {n:ℕ}
    (hn:20 ≤ n) (hY:d683 ≤ ceilHalf n)
    (wp:d2 n 3) (wq:d2 n 2):
    (d472 n 3) ^ 1000 * (ceilHalf n) ^ 226 ≤ n ^ 1000 ∨
      (d472 n 2) ^ 1000 * (ceilHalf n) ^ 268 ≤ n ^ 1000:= by
  have hpBounds:= d62 hn wp
  have hqBounds:= d62 hn wq
  have hpNat:(3:ℕ) ^ ((n.choose 11).factorization 3) * wp.cofactor = n - wp.offset:= by
    simpa only [d472,Nat.mul_comm] using wp.equation
  have hqNat:(2:ℕ) ^ ((n.choose 11).factorization 2) * wq.cofactor = n - wq.offset:= by
    simpa only [d472,Nat.mul_comm] using wq.equation
  have hpInt:(3:ℤ) ^ ((n.choose 11).factorization 3) * (wp.cofactor:ℤ) =
      ((n - wp.offset:ℕ):ℤ):= by exact_mod_cast hpNat
  have hqInt:(2:ℤ) ^ ((n.choose 11).factorization 2) * (wq.cofactor:ℤ) =
      ((n - wq.offset:ℕ):ℤ):= by exact_mod_cast hqNat
  have hgap:|(3:ℤ) ^ ((n.choose 11).factorization 3) * (wp.cofactor:ℤ) -
      (2:ℤ) ^ ((n.choose 11).factorization 2) * (wq.cofactor:ℤ)| ≤ 24:= by
    rw [hpInt,hqInt]
    exact le_trans (d335 wp.offset_lt wq.offset_lt)
      (by decide:(10:ℤ) ≤ 24)
  have hcof:= d58 (ceilHalf n)
    ((n.choose 11).factorization 3) ((n.choose 11).factorization 2)
    wp.cofactor wq.cofactor hY wq.cofactor_pos
    hpBounds.1 hqBounds.1 hqBounds.2 hgap
  rcases hcof with hP | hQ
  · exact Or.inl (d474 wp hP)
  · exact Or.inr (d474 wq hQ)
theorem d59 {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 3) ^ 1000 * ((n + 1) / 2) ^ 226 ≤ n ^ 1000 ∨
      (d472 n 2) ^ 1000 * ((n + 1) / 2) ^ 268 ≤ n ^ 1000:= by
  have hlarge:20 ≤ n:=
    d693 (by decide:5 ≤ 15360) hn
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hlarge
  have hY:d683 ≤ ceilHalf n:= by
    have h:= d97 (n:= n) (k:= 15359)
    simp only [show 15359 + 1 = 15360 by decide] at h
    simpa only [d683] using h hn
  obtain ⟨wp⟩:= d475 (n:= n) (p:= 3) hn11 (by decide:Nat.Prime 3)
  obtain ⟨wq⟩:= d475 (n:= n) (p:= 2) hn11 (by decide:Nat.Prime 2)
  simpa only [ceilHalf] using d135 hlarge hY wp wq
end Math.B699.N45
namespace Math.B699.N28
def d584:ℕ:= 597437736012881227951062430964110589645194856223359405848312938496
def d583:ℕ:= 520943374216082296273222463705031396332518779672682285308837890625
def d585:ℚ:= (d584:ℚ) / (d583:ℚ)
theorem d594:0 < d583:= by decide
theorem d596:d583 ≤ d584:= by decide
set_option maxRecDepth 8192 in
theorem d597:
    2 * d583 ^ 32 ≤ d584 ^ 32:= by decide
theorem d593:(0:ℚ) < (d583:ℚ):= by
  exact_mod_cast d594
theorem d586:(1:ℚ) ≤ d585:= by
  unfold d585
  apply (le_div_iff₀ d593).mpr
  have h:(d583:ℚ) ≤ (d584:ℚ):= by
    exact_mod_cast d596
  simpa only [one_mul] using h
theorem d592:(2:ℚ) ≤ d585 ^ 32:= by
  unfold d585
  rw [div_pow]
  apply (le_div_iff₀ (pow_pos d593 32)).mpr
  exact_mod_cast d597
theorem d588:(48:ℚ) < d585 ^ 194:= by
  have h64:(64:ℚ) ≤ d585 ^ 192:= by
    calc
      (64:ℚ) = (2:ℚ) ^ 6:= by norm_num
      _ ≤ (d585 ^ 32) ^ 6:=
        pow_le_pow_left₀ (by norm_num:(0:ℚ) ≤ 2) d592 6
      _ = d585 ^ 192:= by rw [← pow_mul]
  exact lt_of_lt_of_le (by norm_num:(48:ℚ) < 64)
    (h64.trans (pow_le_pow_right₀ d586 (by decide:192 ≤ 194)))
end Math.B699.N28
namespace Math.B699.N30
def d99:ℕ:= 719422706382292314227864
theorem d73:(2:ℕ) ^ 81153 ≤ d99 ^ 1024:= by
  set_option exponentiation.threshold 81154 in decide
theorem d75:d99 ^ 1024 ≤ (2:ℕ) ^ 81154:= by
  set_option exponentiation.threshold 81154 in decide
theorem d70:(5:ℕ) ^ 4096 ≤ (2:ℕ) ^ 9511:= by
  set_option exponentiation.threshold 9511 in decide
theorem d71:(7:ℕ) ^ 256 ≤ (2:ℕ) ^ 719:= by
  set_option exponentiation.threshold 719 in decide +kernel
end Math.B699.N30
namespace Math.B699.N30
open Math.B699.N6
private theorem d701 (k:ℕ):(2:ℕ) ^ (k + 2) = 4 * (2:ℕ) ^ k:= by
  calc
    (2:ℕ) ^ (k + 2) = (2:ℕ) ^ k * 2 ^ 2:= Nat.pow_add 2 k 2
    _ = (2:ℕ) ^ k * 4:= by rw [show (2:ℕ) ^ 2 = 4 by decide]
    _ = 4 * (2:ℕ) ^ k:= Nat.mul_comm _ _
theorem d468:d99 ^ (194 - 1) ≤ 4 * (2:ℕ) ^ 15359:= by
  have h:= d67 d99 1 1 193 15361 81154 1024
    (by decide)
    (by set_option exponentiation.threshold 81154 in exact d75)
    (by decide)
  have hpred:d99 ^ 193 ≤ (2:ℕ) ^ 15361:= by
    simpa only [Nat.pow_one] using h
  calc
    d99 ^ (194 - 1) = d99 ^ 193:= rfl
    _ ≤ (2:ℕ) ^ 15361:= hpred
    _ = 4 * (2:ℕ) ^ 15359:= d701 15359
theorem d453:(5:ℕ) ^ 22000 ≤ d99 ^ 648 ∧
    ((5:ℕ) ^ 22000) ^ 194 ≤ ((2:ℕ) ^ 15359) ^ 648 ∧
    (4:ℕ) ^ 648 * (5 ^ 22000) ^ (194+1) ≤ d99 ^ (648*194):= by
  exact d137 5 d99 22000 648 194 15359
    9511 4096 81153 1024
    (by decide) (by decide)
    (by set_option exponentiation.threshold 9511 in exact d70)
    (by set_option exponentiation.threshold 81154 in exact d73)
    (by decide) (by decide) (by decide)
theorem d567:(7:ℕ) ^ 22000 ≤ d99 ^ 784 ∧
    ((7:ℕ) ^ 22000) ^ 194 ≤ ((2:ℕ) ^ 15359) ^ 784 ∧
    (4:ℕ) ^ 784 * (7 ^ 22000) ^ (194+1) ≤ d99 ^ (784*194):= by
  exact d137 7 d99 22000 784 194 15359
    719 256 81153 1024
    (by decide) (by decide)
    (by set_option exponentiation.threshold 719 in exact d71)
    (by set_option exponentiation.threshold 81154 in exact d73)
    (by decide) (by decide) (by decide)
theorem p_rate:(5:ℕ) ^ 22000 ≤ d99 ^ 648:= d453.1
theorem p_base:((5:ℕ) ^ 22000) ^ 194 ≤ ((2:ℕ)^ 15359) ^ 648:= d453.2.1
theorem d457:(4:ℕ) ^ 648 * (5 ^ 22000) ^ (194+1) ≤ d99 ^ (648*194):= d453.2.2
theorem q_rate:(7:ℕ) ^ 22000 ≤ d99 ^ 784:= d567.1
theorem q_base:((7:ℕ) ^ 22000) ^ 194 ≤ ((2:ℕ)^ 15359) ^ 784:= d567.2.1
theorem d573:(4:ℕ) ^ 784 * (7 ^ 22000) ^ (194+1) ≤ d99 ^ (784*194):= d567.2.2
end Math.B699.N30
namespace Math.B699.N31
open Math.B699.N6
def d290:ℕ:= 719422706382292314227864
def d289:ℕ:= 2 ^ 15359
def d288:ℕ:= 194
theorem d291:1 < d290:= by decide
def d287 (Y:ℕ):ℕ:= d339 d290 Y d291
theorem d330 (Y:ℕ) (hY:d289 ≤ Y)
    (hprevious:d290 ^ (d288 - 1) ≤ 4 * d289):
    d288 ≤ d287 Y:= by
  exact d341 d290 d289 Y d288
    d291 hY (by decide) hprevious
theorem d331 (Y:ℕ) (hY:d289 ≤ Y)
    (hprevious:d290 ^ (d288 - 1) ≤ 4 * d289):
    149 ≤ d287 Y:= by
  have h:= d330 Y hY hprevious
  dsimp only [d288] at h
  omega
theorem d246 (Y e f A C:ℕ)
    (hY:d289 ≤ Y)
    (hprevious:d290 ^ (d288 - 1) ≤ 4 * d289)
    (hrateP:5 ^ 22000 ≤ d290 ^ 648)
    (hbaseP:(5 ^ 22000) ^ d288 ≤ d289 ^ 648)
    (hlookP:4 ^ 648 * (5 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (648 * d288))
    (hrateQ:7 ^ 22000 ≤ d290 ^ 784)
    (hbaseQ:(7 ^ 22000) ^ d288 ≤ d289 ^ 784)
    (hlookQ:4 ^ 784 * (7 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (784 * d288))
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 7 ^ f * C)
    (hsmallP:A ^ 1000 < Y ^ 352) (hsmallQ:C ^ 1000 < Y ^ 216):
    22 * d287 Y < e ∧ 22 * d287 Y < f:= by
  have hY0:0 < d289:= Nat.pow_pos (by decide:0 < (2:ℕ))
  have hM:0 < d288:= by decide
  constructor
  · have hP:= Math.B699.N19.d346
      5 22 1000 352 d290 d288 d289 Y e A
      (by decide) (by decide) d291 hY0 hY hM
    simp only [show 22 * 1000 = 22000 by decide,
      show 1000 - 352 = 648 by decide] at hP
    exact hP hprevious hrateP hbaseP hlookP hwindowP hsmallP
  · have hQ:= Math.B699.N19.d346
      7 22 1000 216 d290 d288 d289 Y f C
      (by decide) (by decide) d291 hY0 hY hM
    simp only [show 22 * 1000 = 22000 by decide,
      show 1000 - 216 = 784 by decide] at hQ
    exact hQ hprevious hrateQ hbaseQ hlookQ hwindowQ hsmallQ
end Math.B699.N31
namespace Math.B699.N31
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N68 Math.B699.N64
def rowDelta (row:Bool):ℕ:= if row then 0 else 1
theorem d644 (row:Bool):rowDelta row = 0 ∨ rowDelta row = 1:= by
  cases row <;> simp [rowDelta]
theorem d645 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (7 * m - rowDelta row) + (4 * m + rowDelta row - 1) + 1 = 11 * m:= by
  rcases d644 row with h | h <;> rw [h] <;> omega
theorem d54 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    d15 (7 * m) (4 * m - 1) 1 50 row =
      d439 (7 * m - rowDelta row) (4 * m + rowDelta row - 1) 1 50 ∧
    d16 (7 * m) (4 * m - 1) 1 50 row =
      d509 (7 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (7 * m - rowDelta row) 1 50:= by
  have hv:4 * m - 1 + 1 = 4 * m:= by omega
  cases row <;> simp [rowDelta,d15,d16,hv]
theorem d43 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (7 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (7 * m - rowDelta row):ℚ) *
      (d16 (7 * m) (4 * m - 1) 1 50 row:ℚ) =
    (50:ℚ) ^ (7 * m - rowDelta row) *
      actualQ 11 7 (rowDelta row) m (1 / 50):= by
  have hq:= (d54 m hm row).2
  rw [hq,d497]
  have h:= d569 (7 * m - rowDelta row)
    (4 * m + rowDelta row - 1) (7 * m - rowDelta row) 1 50 (by decide)
  simpa only [actualQ,show (11:ℕ) - 7 = 4 by decide,one_mul,
    Int.cast_one,Int.cast_ofNat] using h
theorem d53 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    (qContent (7 * m - rowDelta row) (4 * m + rowDelta row - 1)
        (7 * m - rowDelta row):ℚ) *
      (((50:ℤ) ^ (11 * m) * d15 (7 * m) (4 * m - 1) 1 50 row -
        (49:ℤ) ^ (11 * m) * d16 (7 * m) (4 * m - 1) 1 50 row:ℤ):ℚ) =
    (50:ℚ) ^ (4 * m + rowDelta row - 1) *
      (1:ℚ) ^ (2 * (7 * m - rowDelta row) + 1) *
      actualE 11 7 (rowDelta row) m (1 / 50):= by
  obtain ⟨hp,hq⟩:= d54 m hm row
  rw [hp,hq]
  have h:= d404 (7 * m - rowDelta row)
    (4 * m + rowDelta row - 1) 1 50 (by decide)
  simpa only [d645 m hm row,show (50:ℤ) - 1 = 49 by decide,
    Int.cast_one,Int.cast_ofNat,actualE,show (11:ℕ) - 7 = 4 by decide,one_mul] using h
end Math.B699.N31
namespace Math.B699.N21
open Math.B699.N79 Math.B699.N16
def d675:ℚ:= 1303943 / 1000000
def d364:ℚ:= 661613 / 500000
def d676:ℚ:= d675 ^ 7
def d365:ℚ:= d364 ^ 7
def d332:ℚ:= 387420489 / 52706752
def d92:ℚ:= d365 / d676
def divisor (m:ℕ):ℚ:= d618 (7 * m) (4 * m - 1)
def d420 (x:ℚ):ℚ:= (9 * x) * (9 * x + 1) * (9 * x + 2) * (9 * x + 3) * (9 * x + 4) * (9 * x + 5) * (9 * x + 6) * (9 * x + 7) * (9 * x + 8) * (2 * x) * (2 * x + 1)
def d153 (x:ℚ):ℚ:= (7 * x + 1) * (7 * x + 2) * (7 * x + 3) * (7 * x + 4) * (7 * x + 5) * (7 * x + 6) * (7 * x + 7) * (4 * x) * (4 * x + 1) * (4 * x + 2) * (4 * x + 3)
def ratio (x:ℚ):ℚ:= d420 x / d153 x
theorem d679:0 < d676:= by norm_num [d676,d675]
theorem d678:d676 ≤ d332:= by
  norm_num [d676,d675,d332]
theorem d94:1 ≤ d92:= by
  norm_num [d92,d365,d676,d364,d675]
theorem d93:(2:ℚ) ≤ 1 + 10 * (d92 - 1):= by
  norm_num [d92,d365,d676,d364,d675]
theorem d191 (m:ℕ):0 < divisor m:= d624 _ _
theorem d159 (x:ℚ) (hx:1 ≤ x):0 < d153 x:= by
  have hxpos:0 < x:= by linarith
  unfold d153
  positivity
theorem d175 (m:ℕ) (hm:1 ≤ m):
    divisor m =
      (((9 * m - 1).factorial:ℕ):ℚ) * (((2 * m - 1).factorial:ℕ):ℚ) /
        ((((7 * m).factorial:ℕ):ℚ) * (((4 * m - 1).factorial:ℕ):ℚ)):= by
  have hf:(4 * m - 1) / 2 = 2 * m - 1:= by omega
  have hn:7 * m + (2 * m - 1) = 9 * m - 1:= by omega
  simp only [divisor,d618,d249,d247,
    hf,hn,Nat.cast_mul]
theorem d176:divisor 1 = (4 / 3:ℚ):= by
  norm_num [divisor,d618,d249,d247,Nat.factorial]
theorem d194 (k:ℕ):
    divisor (k + 2) = divisor (k + 1) * ratio ((k:ℚ) + 1):= by
  rw [d175 (k + 2) (by omega),d175 (k + 1) (by omega)]
  have hn:9 * (k + 2) - 1 = (9 * (k + 1) - 1) + 9:= by omega
  have hf:2 * (k + 2) - 1 = (2 * (k + 1) - 1) + 2:= by omega
  have hu:7 * (k + 2) = (7 * (k + 1)) + 7:= by omega
  have hv:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hn1:(9 * (k + 1) - 1) + 1 = 9 * (k + 1):= by omega
  have hf1:(2 * (k + 1) - 1) + 1 = 2 * (k + 1):= by omega
  have hv1:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  rw [hn,hf,hu,hv,
    d256 (9 * (k + 1) - 1) 9,
    d256 (2 * (k + 1) - 1) 2,
    d256 (7 * (k + 1)) 7,
    d256 (4 * (k + 1) - 1) 4,
    hn1,hf1,hv1]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold ratio d420 d153
  field_simp
  <;> ring
theorem d193 (m:ℕ) (hm:1 ≤ m):
    divisor (m + 1) = divisor m * ratio (m:ℚ):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  simpa only [Nat.cast_add,Nat.cast_one] using d194 k
theorem d177 (m:ℕ) (hm:1 ≤ m):
    divisor m ≤ d618 (7 * m - 1) (4 * m):= by
  have ho:2 * (2 * m - 1) + 1 = 4 * m - 1:= by omega
  have he:2 * (2 * m - 1) + 2 = 4 * m:= by omega
  simpa only [divisor,ho,he] using
    d620 (7 * m) (2 * m - 1) (by omega)
end Math.B699.N21
namespace Math.B699.N21
theorem d642 (x:ℚ) (hx:0 ≤ x):
    387420489 * d153 (x + 1) * (x + 1 + 1) ^ 2 ≤
      52706752 * d420 (x + 1) * (x + 1 + 2) ^ 2:= by
  apply sub_nonneg.mp
  calc
    0 ≤ 4536 * (571279688179200 + x * (5934921560683200 + x * (26936135959813584 + x * (71559088294961936 + x * (124901934643076944 + x * (151647147732416264 + x * (131763299733050175 + x * (82743696764446194 + x * (37332814565395314 + x * (11816367156466236 + x * (2492541097896591 + x * (314790947074170 + x * (18006768636192))))))))))))):= by positivity
    _ = 52706752 * d420 (x + 1) * (x + 1 + 2) ^ 2 -
        387420489 * d153 (x + 1) * (x + 1 + 1) ^ 2:= by
      unfold d420 d153
      ring
theorem d366 (x:ℚ) (hx:0 ≤ x):
    55491723087196612863957753449053588269317 * d153 (x + 29) ≤
      7812500000000000000000000000000000000000 * d420 (x + 29):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 8 * (7226922109881597675097176658131795123943811901394182301267200 + x * (27470616272461130970033763513756302700742427915613684210908720 + x * (8869771132277227839753459159696462573549848852666728374459756 + x * (1331986364630748629761904640454340638664406932807116962664668 + x * (119553505316649887308347454466135408059785281327731882861325 + x * (7066475413858819755314416877775885677586635089542271657390 + x * (286909942587512814512888046278346880179486389133278213298 + x * (8097674766300859918165425475593863949542129385748834824 + x * (156815644956091775986989408432421804955947190060513925 + x * (1993736292936908766563111796085322943816865422485790 + x * (15025443763197996025012612215962134889492696719696 + x * (50967041751476875269684475241793944189499835808)))))))))))):= by positivity
    _ = 7812500000000000000000000000000000000000 * d420 (x + 29) -
        55491723087196612863957753449053588269317 * d153 (x + 29):= by
      unfold d420 d153
      ring
end Math.B699.N21
namespace Math.B699.N21
theorem d613 (x:ℚ) (hx:1 ≤ x):
    d332 * ((x + 1) / (x + 2)) ^ 2 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x hx
  have hmp:x + 2 ≠ 0:= ne_of_gt (by linarith:0 < x + 2)
  have hcert:= d642 (x - 1) (sub_nonneg.mpr hx)
  have hs:x - 1 + 1 = x:= by ring
  simp only [hs] at hcert
  apply sub_nonneg.mp
  have hid:ratio x - d332 * ((x + 1) / (x + 2)) ^ 2 =
      (52706752 * d420 x * (x + 2) ^ 2 -
        387420489 * d153 x * (x + 1) ^ 2) /
      (52706752 * d153 x * (x + 2) ^ 2):= by
    unfold ratio d332
    field_simp [ne_of_gt hden,hmp]
    <;> ring
  rw [hid]
  exact div_nonneg (sub_nonneg.mpr hcert) (by positivity)
theorem d192 (m:ℕ) (hm:1 ≤ m):
    divisor m * (d332 * (((m:ℚ) + 1) / ((m:ℚ) + 2)) ^ 2) ≤
      divisor (m + 1):= by
  rw [d193 m hm]
  exact mul_le_mul_of_nonneg_left
    (d613 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
theorem d610 (x:ℚ) (hx:29 ≤ x):d365 ≤ ratio x:= by
  have hden:0 < d153 x:= d159 x (by linarith)
  have hcert:= d366 (x - 29) (sub_nonneg.mpr hx)
  have hs:x - 29 + 29 = x:= by ring
  simp only [hs] at hcert
  have hmid:d365 =
      (55491723087196612863957753449053588269317:ℚ) / 7812500000000000000000000000000000000000:= by
    norm_num [d365,d364]
  rw [hmid,ratio]
  apply (div_le_div_iff₀ (by norm_num) hden).2
  simpa only [mul_comm (d420 x) (7812500000000000000000000000000000000000:ℚ)] using hcert
theorem d179 (m:ℕ) (hm:29 ≤ m):
    divisor m * d365 ≤ divisor (m + 1):= by
  rw [d193 m (by omega)]
  exact mul_le_mul_of_nonneg_left
    (d610 (m:ℚ) (by exact_mod_cast hm)) (d191 m).le
end Math.B699.N21
namespace Math.B699.N21
open Math.B699.N79 Math.B699.N62
theorem d286:
    1 ≤ (divisor 1 / d676 * 4 / ((29:ℚ) + 1) ^ 2) * (2:ℚ) ^ 11:= by
  rw [d176]
  norm_num [d676,d675]
theorem d178 (m:ℕ) (hm:149 ≤ m):d675 ^ (7 * m) < divisor m:= by
  have h:= Math.B699.N20.d650
    divisor d676 d332 d365 29 11 10 m
    d679 d678 d191 (by decide)
    (fun k hk => d192 k hk) (fun k hk => d179 k hk)
    d94 d93 d286 (by omega)
  simpa only [d676,← pow_mul] using h
theorem d623 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:149 ≤ m):
    (1303943 / 1000000:ℚ) ^ (7 * m) < d618 (7 * m - delta) (4 * m + delta - 1):= by
  rcases hdelta with rfl | rfl
  · simpa only [d675,divisor,Nat.sub_zero,Nat.add_zero] using d178 m hm
  · have h:= (d178 m hm).trans_le (d177 m (by omega))
    simpa only [d675,Nat.add_sub_cancel] using h
theorem d491 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:149 ≤ m):
    (1303943 / 1000000:ℚ) ^ (7 * m) <
      (qContent (7 * m - delta) (4 * m + delta - 1) (7 * m - delta):ℚ):= by
  exact (d623 delta m hdelta hm).trans_le
    (d622 (7 * m - delta) (4 * m + delta - 1))
end Math.B699.N21
namespace Math.B699.N31
open Math.B699.N60 Math.B699.N62 Math.B699.N63
open Math.B699.N64
def d147:ℚ:= (1303943 / 1000000:ℚ) ^ 7
noncomputable def qEval (m:ℕ) (row:Bool):ℚ:=
  actualQ 11 7 (rowDelta row) m (1 / 50)
noncomputable def eEval (m:ℕ) (row:Bool):ℚ:=
  actualE 11 7 (rowDelta row) m (1 / 50)
noncomputable def content (m:ℕ) (row:Bool):ℚ:=
  (qContent (7 * m - rowDelta row) (4 * m + rowDelta row - 1)
    (7 * m - rowDelta row):ℚ)
def qRow (m:ℕ) (row:Bool):ℤ:= d16 (7 * m) (4 * m - 1) 1 50 row
def rowError (m:ℕ) (row:Bool):ℤ:=
  (50:ℤ) ^ (11 * m) * d15 (7 * m) (4 * m - 1) 1 50 row -
    (49:ℤ) ^ (11 * m) * qRow m row
theorem d148:0 < d147:= by norm_num [d147]
theorem d149 (m:ℕ) (hm:149 ≤ m) (row:Bool):
    d147 ^ m ≤ content m row:= by
  have h:= Math.B699.N21.d491
    (rowDelta row) m (d644 row) hm
  simpa only [d147,content,← pow_mul] using le_of_lt h
theorem d568 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (qRow m row:ℚ) =
      (50:ℚ) ^ (7 * m - rowDelta row) * qEval m row:= by
  simpa only [content,qRow,qEval] using
    d43 m hm row
theorem d234 (m:ℕ) (hm:1 ≤ m) (row:Bool):
    content m row * (rowError m row:ℚ) =
      (50:ℚ) ^ (4 * m + rowDelta row - 1) * eEval m row:= by
  simpa only [content,rowError,qRow,eEval,one_pow,mul_one] using
    d53 m hm row
theorem d42 (m:ℕ) (hm:149 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 ≤ BQ) (hQ:|qEval m row| ≤ BQ ^ m):
    d147 ^ m * |(qRow m row:ℚ)| ≤ ((50:ℚ) ^ 7 * BQ) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((50:ℚ) ^ (7 * m - rowDelta row))
    (qRow m row) (qEval m row) (BQ ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (pow_nonneg (by norm_num) _) (d568 m (by omega) row) hQ
  calc
    _ ≤ (50:ℚ) ^ (7 * m - rowDelta row) * BQ ^ m:= h
    _ ≤ (50:ℚ) ^ (7 * m) * BQ ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 50) (Nat.sub_le _ _))
        (pow_nonneg hBQ m)
    _ = ((50:ℚ) ^ 7 * BQ) ^ m:= by rw [mul_pow,← pow_mul]
theorem d23 (m:ℕ) (hm:149 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 ≤ BE) (hE:|eEval m row| ≤ BE ^ m):
    d147 ^ m * |(rowError m row:ℚ)| ≤ ((50:ℚ) ^ 4 * BE) ^ m:= by
  have h:= Math.B699.N39.d401
    (content m row) (d147 ^ m) ((50:ℚ) ^ (4 * m + rowDelta row - 1))
    (rowError m row) (eEval m row) (BE ^ m)
    (le_of_lt (pow_pos d148 m)) (d149 m hm row)
    (by positivity) (d234 m (by omega) row) hE
  have hexp:4 * m + rowDelta row - 1 ≤ 4 * m:= by
    rcases d644 row with hr | hr <;> rw [hr] <;> omega
  calc
    _ ≤ (50:ℚ) ^ (4 * m + rowDelta row - 1) * BE ^ m:= h
    _ ≤ (50:ℚ) ^ (4 * m) * BE ^ m:=
      mul_le_mul_of_nonneg_right
        (pow_le_pow_right₀ (by norm_num:(1:ℚ) ≤ 50) hexp) (pow_nonneg hBE m)
    _ = ((50:ℚ) ^ 4 * BE) ^ m:= by rw [mul_pow,← pow_mul]
theorem d35 (m e f A C:ℕ)
    (hm:1 ≤ m) (he:22 * m ≤ e) (hf:22 * m ≤ f) (hC:1 ≤ C)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (7:ℤ) ^ f * (C:ℤ)| ≤ 24):
    ∃ row:Bool,(25:ℤ) ^ (11 * m) ≤
      24 * |qRow m row| +
        |rowError m row| * |(7:ℤ) ^ (f - 22 * m) * (C:ℤ)|:= by
  have hp:(25:ℕ) ^ (11 * m) = (5:ℕ) ^ (22 * m):= by
    calc
      _ = ((5:ℕ) ^ 2) ^ (11 * m):= by norm_num
      _ = (5:ℕ) ^ (22 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hq:(49:ℕ) ^ (11 * m) = (7:ℕ) ^ (22 * m):= by
    calc
      _ = ((7:ℕ) ^ 2) ^ (11 * m):= by norm_num
      _ = (7:ℕ) ^ (22 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
  have hPnat:(25:ℕ) ^ (11 * m) * (5 ^ (e - 22 * m) * A) = 5 ^ e * A:= by
    rw [hp]
    exact Math.B699.N19.d244 5 e (22 * m) A he
  have hQnat:(49:ℕ) ^ (11 * m) * (7 ^ (f - 22 * m) * C) = 7 ^ f * C:= by
    rw [hq]
    exact Math.B699.N19.d244 7 f (22 * m) C hf
  have hPint:(25:ℤ) ^ (11 * m) * ((5:ℤ) ^ (e - 22 * m) * (A:ℤ)) =
      (5:ℤ) ^ e * (A:ℤ):= by exact_mod_cast hPnat
  have hQint:(49:ℤ) ^ (11 * m) * ((7:ℤ) ^ (f - 22 * m) * (C:ℤ)) =
      (7:ℤ) ^ f * (C:ℤ):= by exact_mod_cast hQnat
  have hgap':|(25:ℤ) ^ (11 * m) * ((5:ℤ) ^ (e - 22 * m) * (A:ℤ)) -
      (49:ℤ) ^ (11 * m) * ((7:ℤ) ^ (f - 22 * m) * (C:ℤ))| ≤ 24:= by
    rw [hPint,hQint]
    exact hgap
  have hV:(7:ℤ) ^ (f - 22 * m) * (C:ℤ) ≠ 0:= by
    apply mul_ne_zero (pow_ne_zero _ (by decide:(7:ℤ) ≠ 0))
    exact_mod_cast (by omega:C ≠ 0)
  obtain ⟨row,_hne,hlower⟩:= d21
    (7 * m) (4 * m - 1) (by omega) 1 50
    (r:= (25:ℤ) ^ (11 * m)) (s:= (49:ℤ) ^ (11 * m))
    (a:= (2:ℤ) ^ (11 * m)) (b:= 1)
    (U:= (5:ℤ) ^ (e - 22 * m) * (A:ℤ))
    (V:= (7:ℤ) ^ (f - 22 * m) * (C:ℤ)) (D:= 24)
    (by decide) (by decide) (pow_nonneg (by decide) _)
    (pow_ne_zero _ (by decide)) (by decide) hV hgap'
  have hra:(25:ℤ) ^ (11 * m) * (2:ℤ) ^ (11 * m) = (50:ℤ) ^ (11 * m):= by
    rw [← mul_pow]
    norm_num
  exact ⟨row,by simpa only [qRow,rowError,hra,mul_one,one_mul] using hlower⟩
end Math.B699.N31
namespace Math.B699.N31
def d510:ℚ:= (25:ℚ) ^ 11 * d147
def d501 (BQ:ℚ):ℚ:= (50:ℚ) ^ 7 * BQ
def qRate (BQ:ℚ):ℚ:= d510 / d501 BQ
def d704:ℚ:= ((25:ℚ) * 49) ^ 11 * d147
def d703 (BE:ℚ):ℚ:= (50:ℚ) ^ 4 * BE
def wRate (BE:ℚ):ℚ:= d704 / d703 BE
theorem d45 (m:ℕ) (hm:149 ≤ m) (row:Bool)
    (BQ:ℚ) (hBQ:0 < BQ) (hQ:|qEval m row| ≤ BQ ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m):
    2 * (24 * |(qRow m row:ℚ)|) < (25:ℚ) ^ (11 * m):= by
  have hden:0 < d501 BQ:= by unfold d501; positivity
  have hnum:(48:ℚ) * d501 BQ ^ m < d510 ^ m:= by
    calc
      _ < qRate BQ ^ m * d501 BQ ^ m:=
        mul_lt_mul_of_pos_right hA (pow_pos hden m)
      _ = d510 ^ m:=
        Math.B699.N39.d612 d510 (d501 BQ)
          (ne_of_gt hden) m
  have hsmall:(48:ℚ) * ((50:ℚ) ^ 7 * BQ) ^ m <
      (25:ℚ) ^ (11 * m) * d147 ^ m:= by
    calc
      _ < d510 ^ m:= hnum
      _ = (25:ℚ) ^ (11 * m) * d147 ^ m:= by
        simp only [d510,mul_pow,← pow_mul]
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((25:ℚ) ^ (11 * m)) 48 |(qRow m row:ℚ)|
    (((50:ℚ) ^ 7 * BQ) ^ m) (pow_pos d148 m) (by norm_num)
    (d42 m hm row BQ hBQ.le hQ) hsmall
  nlinarith only [h]
theorem d27 (m:ℕ) (hm:149 ≤ m) (row:Bool)
    (BE:ℚ) (hBE:0 < BE) (hE:|eEval m row| ≤ BE ^ m)
    (V Nq:ℕ) (hNV:(49:ℚ) ^ (11 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    2 * (|(rowError m row:ℚ)| * (V:ℚ)) < (25:ℚ) ^ (11 * m):= by
  have hden:0 < d703 BE:= by unfold d703; positivity
  have hsmall:(2 * (V:ℚ)) * d703 BE ^ m <
      (25:ℚ) ^ (11 * m) * d147 ^ m:= by
    apply (Rat.mul_lt_mul_right
      (pow_pos (by norm_num:(0:ℚ) < 49) (11 * m))).mp
    calc
      (2 * (V:ℚ)) * d703 BE ^ m * (49:ℚ) ^ (11 * m) =
          (2 * (Nq:ℚ)) * d703 BE ^ m:= by rw [← hNV]; ring
      _ < wRate BE ^ m * d703 BE ^ m:=
        mul_lt_mul_of_pos_right hNsmall (pow_pos hden m)
      _ = d704 ^ m:=
        Math.B699.N39.d612 d704 (d703 BE)
          (ne_of_gt hden) m
      _ = ((25:ℚ) ^ (11 * m) * d147 ^ m) * (49:ℚ) ^ (11 * m):= by
        simp only [d704,mul_pow,← pow_mul]
        ring
  have h:= Math.B699.N39.d705
    (d147 ^ m) ((25:ℚ) ^ (11 * m)) (2 * (V:ℚ))
    |(rowError m row:ℚ)| (d703 BE ^ m)
    (pow_pos d148 m) (by positivity)
    (d23 m hm row BE hBE.le hE) hsmall
  nlinarith only [h]
theorem d36 (m:ℕ) (hm:149 ≤ m) (row:Bool)
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:|qEval m row| ≤ BQ ^ m) (hE:|eEval m row| ≤ BE ^ m)
    (hA:(48:ℚ) < qRate BQ ^ m)
    (V Nq:ℕ) (hNV:(49:ℚ) ^ (11 * m) * (V:ℚ) = (Nq:ℚ))
    (hNsmall:2 * (Nq:ℚ) < wRate BE ^ m):
    24 * |qRow m row| + |rowError m row| * (V:ℤ) < (25:ℤ) ^ (11 * m):= by
  have h:= Math.B699.N39.d674
    (24 * |(qRow m row:ℚ)|) (|(rowError m row:ℚ)| * (V:ℚ))
    ((25:ℚ) ^ (11 * m))
    (d45 m hm row BQ hBQ hQ hA)
    (d27 m hm row BE hBE hE V Nq hNV hNsmall)
  exact_mod_cast h
end Math.B699.N31
namespace Math.B699.N31
open Math.B699.N6
theorem d239
    (BQ BE:ℚ) (hBQ:0 < BQ) (hBE:0 < BE)
    (hQ:∀ m:ℕ,149 ≤ m → ∀ row:Bool,|qEval m row| ≤ BQ ^ m)
    (hE:∀ m:ℕ,149 ≤ m → ∀ row:Bool,|eEval m row| ≤ BE ^ m)
    (hAone:1 ≤ qRate BQ) (hAbase:(48:ℚ) < qRate BQ ^ 194)
    (hW:(d290:ℚ) ≤ wRate BE)
    (hprevious:d290 ^ (d288 - 1) ≤ 4 * d289)
    (hrateP:5 ^ 22000 ≤ d290 ^ 648)
    (hbaseP:(5 ^ 22000) ^ d288 ≤ d289 ^ 648)
    (hlookP:4 ^ 648 * (5 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (648 * d288))
    (hrateQ:7 ^ 22000 ≤ d290 ^ 784)
    (hbaseQ:(7 ^ 22000) ^ d288 ≤ d289 ^ 784)
    (hlookQ:4 ^ 784 * (7 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (784 * d288))
    (Y e f A C:ℕ) (hY:d289 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 7 ^ f * C)
    (hupperQ:7 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (7:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 352 ≤ A ^ 1000 ∨ Y ^ 216 ≤ C ^ 1000:= by
  by_cases hP:Y ^ 352 ≤ A ^ 1000
  · exact Or.inl hP
  by_cases hQcofactor:Y ^ 216 ≤ C ^ 1000
  · exact Or.inr hQcofactor
  exfalso
  have hsmallP:A ^ 1000 < Y ^ 352:= Nat.lt_of_not_ge hP
  have hsmallQ:C ^ 1000 < Y ^ 216:= Nat.lt_of_not_ge hQcofactor
  let m:= d287 Y
  obtain ⟨he,hf⟩:= d246 Y e f A C hY hprevious
    hrateP hbaseP hlookP hrateQ hbaseQ hlookQ hwindowP hwindowQ hsmallP hsmallQ
  change 22 * m < e at he
  change 22 * m < f at hf
  have hm:149 ≤ m:= d331 Y hY hprevious
  have hmM:194 ≤ m:= d330 Y hY hprevious
  have hAm:(48:ℚ) < qRate BQ ^ m:=
    lt_of_lt_of_le hAbase (pow_le_pow_right₀ hAone hmM)
  have hthreshold:(4:ℚ) * (Y:ℚ) < (d290:ℚ) ^ m:= by
    have h:= d345 d290 Y d291
    change 4 * Y < d290 ^ m at h
    exact_mod_cast h
  have hWm:(4:ℚ) * (Y:ℚ) < wRate BE ^ m:=
    lt_of_lt_of_le hthreshold (pow_le_pow_left₀ (Nat.cast_nonneg d290) hW m)
  let V:ℕ:= 7 ^ (f - 22 * m) * C
  let Nq:ℕ:= 7 ^ f * C
  have hNVnat:(49:ℕ) ^ (11 * m) * V = Nq:= by
    have hpow:(49:ℕ) ^ (11 * m) = (7:ℕ) ^ (22 * m):= by
      calc
        _ = ((7:ℕ) ^ 2) ^ (11 * m):= by norm_num
        _ = (7:ℕ) ^ (22 * m):= by rw [← Nat.pow_mul]; congr 1 <;> ring
    dsimp only [V,Nq]
    rw [hpow]
    exact Math.B699.N19.d244 7 f (22 * m) C (Nat.le_of_lt hf)
  have hNV:(49:ℚ) ^ (11 * m) * (V:ℚ) = (Nq:ℚ):= by exact_mod_cast hNVnat
  have hNsmall:2 * (Nq:ℚ) < wRate BE ^ m:= by
    have hN:(Nq:ℚ) ≤ 2 * (Y:ℚ):= by exact_mod_cast hupperQ
    linarith
  obtain ⟨row,hlower⟩:= d35 m e f A C
    (by omega) (Nat.le_of_lt he) (Nat.le_of_lt hf) hC hgap
  have hVcast:(7:ℤ) ^ (f - 22 * m) * (C:ℤ) = (V:ℤ):= by
    dsimp only [V]
    simp only [Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat]
  have hVabs:|(7:ℤ) ^ (f - 22 * m) * (C:ℤ)| = (V:ℤ):= by
    rw [hVcast,abs_of_nonneg (Int.natCast_nonneg V)]
  have hlow:(25:ℤ) ^ (11 * m) ≤
      24 * |qRow m row| + |rowError m row| * (V:ℤ):= by
    simpa only [hVabs] using hlower
  have hstrict:= d36 m hm row BQ BE hBQ hBE
    (hQ m hm row) (hE m hm row) hAm V Nq hNV hNsmall
  exact (not_lt_of_ge hlow) hstrict
end Math.B699.N31
namespace Math.B699.N16
def d423 (m:ℚ):ℚ:=
  (18 * m + 1) * (18 * m + 2) * (18 * m + 3) * (18 * m + 4) * (18 * m + 5) * (18 * m + 6) * (18 * m + 7) * (18 * m + 8) * (18 * m + 9) * (18 * m + 10) * (18 * m + 11) * (18 * m + 12) * (18 * m + 13) * (18 * m + 14) * (18 * m + 15) * (18 * m + 16) * (18 * m + 17)
def d154 (m:ℚ):ℚ:=
  (7 * m + 1) * (7 * m + 2) * (7 * m + 3) * (7 * m + 4) * (7 * m + 5) * (7 * m + 6) * (7 * m + 1) * (7 * m + 2) * (7 * m + 3) * (7 * m + 4) * (7 * m + 5) * (7 * m + 6) * (4 * m + 1) * (4 * m + 2) * (4 * m + 3)
def d599 (m:ℚ):ℚ:=
  18 * d423 m /
    (4 * 7 ^ 2 * m * (m + 1) * d154 m)
theorem d100 (x:ℚ) (hx:0 ≤ x):
    18 * 678223072849 * (x + 3) * d423 (x + 1) ≤
      153696906544127099904 * 4 * 7 ^ 2 * (x + 2) ^ 3 * d154 (x + 1):= by
  apply sub_nonneg.mp
  calc
    0 ≤ 164602368 * (110241562556209198845066336000 + x * (1187453905002991933641540241200 + x * (5983779524056672196683729952260 + x * (18725305113472259124139253307552 + x * (40729656441097585706093084110059 + x * (65294335350947065759744925165967 + x * (79804742383095184112811595305588 + x * (75858453630510332238821724032106 + x * (56675430893659432955626359692271 + x * (33392517669322858479192878823831 + x * (15464156259855364037691801651054 + x * (5569801509788070352067060767872 + x * (1529548033875043581131775993216 + x * (309597915550113867297439847952 + x * (43560928625433641348263047648 + x * (3806566550301503678085259920 + x * (155634839555301083447505504))))))))))))))))):= by positivity
    _ = 153696906544127099904 * 4 * 7 ^ 2 * (x + 2) ^ 3 * d154 (x + 1) -
        18 * 678223072849 * (x + 3) * d423 (x + 1):= by
      unfold d423 d154
      ring
theorem d604 (m:ℚ) (hm:1 ≤ m):
    d599 m ≤ beta 11 7 * (m + 1) ^ 2 / (m * (m + 2)):= by
  have hmpos:0 < m:= lt_of_lt_of_le (by norm_num) hm
  have hcert:= d100 (m - 1) (sub_nonneg.mpr hm)
  have hs₁:m - 1 + 1 = m:= by ring
  have hs₂:m - 1 + 2 = m + 1:= by ring
  have hs₃:m - 1 + 3 = m + 2:= by ring
  simp only [hs₁,hs₂,hs₃] at hcert
  have hW:0 < d154 m:= by
    unfold d154
    positivity
  have hbeta:beta 11 7 = (153696906544127099904:ℚ) / 678223072849:= by norm_num [beta]
  rw [hbeta]
  exact d609 (by norm_num) (by norm_num) (by norm_num)
    hmpos hW hcert
theorem d275 (k:ℕ):
    d254 11 7 0 (k + 2) =
      d254 11 7 0 (k + 1) * d599 ((k:ℚ) + 1):= by
  change (((18 * (k + 2)).factorial:ℕ):ℚ) /
      (((((7 * (k + 2)).factorial:ℕ):ℚ) ^ 2) *
        (((4 * (k + 2) - 1).factorial:ℕ):ℚ)) =
    (((18 * (k + 1)).factorial:ℕ):ℚ) /
      (((((7 * (k + 1)).factorial:ℕ):ℚ) ^ 2) *
        (((4 * (k + 1) - 1).factorial:ℕ):ℚ)) * d599 ((k:ℚ) + 1)
  have ha:18 * (k + 2) = 18 * (k + 1) + 18:= by omega
  have hd:7 * (k + 2) = 7 * (k + 1) + 7:= by omega
  have hb:4 * (k + 2) - 1 = (4 * (k + 1) - 1) + 4:= by omega
  have hp:(4 * (k + 1) - 1) + 1 = 4 * (k + 1):= by omega
  rw [ha,hd,hb,d256 (18 * (k + 1)) 18,
    d256 (7 * (k + 1)) 7,
    d256 (4 * (k + 1) - 1) 4,hp]
  simp only [Nat.ascFactorial_succ,Nat.ascFactorial_zero,
    Nat.cast_mul,Nat.cast_add,Nat.cast_one,Nat.cast_ofNat]
  unfold d599 d423 d154
  field_simp
  <;> ring
theorem d270 (m:ℕ) (hm:1 ≤ m):
    d254 11 7 0 (m + 1) ≤ d254 11 7 0 m *
      (beta 11 7 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  obtain ⟨k,rfl⟩:∃ k,m = k + 1:= Nat.exists_eq_add_of_le' hm
  rw [d275]
  have hk:0 ≤ (k:ℚ):= Nat.cast_nonneg k
  have hratio:= d604 ((k:ℚ) + 1) (by linarith)
  have hmul:= mul_le_mul_of_nonneg_left hratio (d255 11 7 0 (k + 1)).le
  simpa only [Nat.cast_add,Nat.cast_one] using hmul
theorem d265 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 11 7 delta (m + 1) ≤ d254 11 7 delta m *
      (beta 11 7 * ((m:ℚ) + 1) ^ 2 / ((m:ℚ) * (m + 2))):= by
  rcases hdelta with rfl | rfl
  · exact d270 m hm
  · rw [d259 11 7 (m + 1) (by norm_num) (by norm_num) (by omega),
      d259 11 7 m (by norm_num) (by norm_num) (by omega)]
    have hmul:= mul_le_mul_of_nonneg_left (d270 m hm)
      (show (0:ℚ) ≤ (7:ℚ) ^ 2 / ((18:ℚ) * (4:ℚ)) by norm_num)
    convert hmul using 1 <;> norm_num [mul_assoc] <;> rfl
theorem d280 (delta m:ℕ)
    (hdelta:delta = 0 ∨ delta = 1) (hm:1 ≤ m):
    d254 11 7 delta m <
      (2 * d254 11 7 delta 1 / beta 11 7) * beta 11 7 ^ m:= by
  exact d672 (by norm_num [beta]) (d255 11 7 delta 1)
    (fun n hn => d265 delta n hdelta hn) hm
end Math.B699.N16
namespace Math.B699.N31
open Math.B699.N64 Math.B699.N58
open Math.B699.N65 Math.B699.N18 Math.B699.N66
open Math.B699.N16
def qLambda:ℚ:= 5962730782212565018186393 / 79228162514264337593543950336
def eLambda:ℚ:= 4645474555000655291530615 / 79228162514264337593543950336
def qBase:ℚ:= beta 11 7 * qLambda
def eBase:ℚ:= beta 11 7 * eLambda
theorem d309:0 < qLambda ∧ 0 < eLambda ∧ 0 < qBase ∧ 0 < eBase:= by
  norm_num [qLambda,eLambda,qBase,eBase,beta]
theorem d319 (F K beta lam weight:ℚ) (m:ℕ)
    (hm:1 ≤ m) (hbeta:0 ≤ beta) (hlam:0 ≤ lam) (hweight:0 ≤ weight)
    (hF:F ≤ K * beta ^ m) (hcap:K * weight ≤ lam):
    F * (lam ^ (m - 1) * weight) ≤ (beta * lam) ^ m:= by
  calc
    _ ≤ (K * beta ^ m) * (lam ^ (m - 1) * weight):=
      mul_le_mul_of_nonneg_right hF (mul_nonneg (pow_nonneg hlam _) hweight)
    _ = (beta ^ m * lam ^ (m - 1)) * (K * weight):= by ring
    _ ≤ (beta ^ m * lam ^ (m - 1)) * lam:=
      mul_le_mul_of_nonneg_left hcap (mul_nonneg (pow_nonneg hbeta _) (pow_nonneg hlam _))
    _ = (beta * lam) ^ m:= by
      simp only [mul_pow]
      rw [mul_assoc,← pow_succ,Nat.sub_add_cancel hm]
theorem d46 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (qWeight 11 7 delta (1 / 50)) (qCore 11 7 (1 / 50)))
    (hcap:2 * |actualQ 11 7 delta 1 (1 / 50)| ≤ beta 11 7 * lam):
    |actualQ 11 7 delta m (1 / 50)| ≤ (beta 11 7 * lam) ^ m:= by
  have hd:delta ≤ 7:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 11 7:= by norm_num [beta]
  have hw:0 ≤ moment (qWeight 11 7 delta (1 / 50)):=
    d77 (d146 11 7 delta (1 / 50) (by norm_num))
  have heq:(2 * d254 11 7 delta 1 / beta 11 7) *
      moment (qWeight 11 7 delta (1 / 50)) =
      2 * |actualQ 11 7 delta 1 (1 / 50)| / beta 11 7:= by
    rw [d17 11 7 delta (1 / 50) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 11 7 delta 1 / beta 11 7) *
      moment (qWeight 11 7 delta (1 / 50)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 11 7)] using hcap)
  have hsource:= d44 11 7 delta m (1 / 50) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 11 7 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d280 delta m hdelta hm)) hcap')
theorem d28 (delta m:ℕ) (hdelta:delta = 0 ∨ delta = 1)
    (hm:1 ≤ m) (lam:ℚ) (hlam:0 < lam)
    (tree:d1 lam (eWeight 11 7 delta (1 / 50)) (eCore 11 7 (1 / 50)))
    (hcap:2 * |actualE 11 7 delta 1 (1 / 50)| ≤ beta 11 7 * lam):
    |actualE 11 7 delta m (1 / 50)| ≤ (beta 11 7 * lam) ^ m:= by
  have hd:delta ≤ 7:= by rcases hdelta with h | h <;> omega
  have hb:0 < beta 11 7:= by norm_num [beta]
  have hw:0 ≤ moment (eWeight 11 7 delta (1 / 50)):=
    d77 (d142 11 7 delta (1 / 50) (by norm_num))
  have heq:(2 * d254 11 7 delta 1 / beta 11 7) *
      moment (eWeight 11 7 delta (1 / 50)) =
      2 * |actualE 11 7 delta 1 (1 / 50)| / beta 11 7:= by
    rw [d14 11 7 delta (1 / 50) (by decide) hd (by norm_num)]
    ring
  have hcap':(2 * d254 11 7 delta 1 / beta 11 7) *
      moment (eWeight 11 7 delta (1 / 50)) ≤ lam:= by
    rw [heq]
    exact (div_le_iff₀ hb).mpr (by simpa only [mul_comm lam (beta 11 7)] using hcap)
  have hsource:= d26 11 7 delta m (1 / 50) lam
    (by decide) hd hm (le_of_lt hlam) tree
  rw [d470 11 7 delta m (by decide) hd hm] at hsource
  exact le_trans hsource (d319 _ _ _ _ _ m hm (le_of_lt hb)
    (le_of_lt hlam) hw (le_of_lt (d280 delta m hdelta hm)) hcap')
theorem d671
    (qt:∀ row:Bool,d1 qLambda (qWeight 11 7 (rowDelta row) (1 / 50))
      (qCore 11 7 (1 / 50)))
    (et:∀ row:Bool,d1 eLambda (eWeight 11 7 (rowDelta row) (1 / 50))
      (eCore 11 7 (1 / 50)))
    (qc:∀ row:Bool,2 * |actualQ 11 7 (rowDelta row) 1 (1 / 50)| ≤ qBase)
    (ec:∀ row:Bool,2 * |actualE 11 7 (rowDelta row) 1 (1 / 50)| ≤ eBase):
    (∀ m:ℕ,149 ≤ m → ∀ row:Bool,|qEval m row| ≤ qBase ^ m) ∧
      (∀ m:ℕ,149 ≤ m → ∀ row:Bool,|eEval m row| ≤ eBase ^ m):= by
  constructor
  · intro m hm row
    exact d46 (rowDelta row) m (d644 row) (by omega)
      qLambda d309.1 (qt row) (qc row)
  · intro m hm row
    exact d28 (rowDelta row) m (d644 row) (by omega)
      eLambda d309.2.1 (et row) (ec row)
end Math.B699.N31
namespace Math.B699.N31
open Math.B699.N64 Math.B699.N62
open Math.B699.N16
theorem d311 (row:Bool):
    2 * |actualQ 11 7 (rowDelta row) 1 (1 / 50)| ≤ qBase:= by
  cases row <;>
    norm_num [actualQ,rowDelta,qBase,beta,qLambda,d511,
      d118,d485,d505,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d310 (row:Bool):
    2 * |actualE 11 7 (rowDelta row) 1 (1 / 50)| ≤ eBase:= by
  cases row <;>
    norm_num [actualE,rowDelta,eBase,beta,eLambda,d209,
      d118,d204,Finset.sum_range_succ,
      Polynomial.eval₂_finsetSum,Polynomial.eval₂_monomial,Nat.choose]
theorem d312:1 ≤ qRate qBase:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda]
theorem d313:(d290:ℚ) ≤ wRate eBase:= by
  norm_num [d290,wRate,d704,d703,d147,eBase,beta,eLambda]
end Math.B699.N31
namespace Math.B699.N31
open Math.B699.N65 Math.B699.N18
theorem d297
    (qt:∀ row:Bool,d1 qLambda (qWeight 11 7 (rowDelta row) (1 / 50))
      (qCore 11 7 (1 / 50)))
    (et:∀ row:Bool,d1 eLambda (eWeight 11 7 (rowDelta row) (1 / 50))
      (eCore 11 7 (1 / 50)))
    (hAbase:(48:ℚ) < qRate qBase ^ 194)
    (hprevious:d290 ^ (d288 - 1) ≤ 4 * d289)
    (hrateP:5 ^ 22000 ≤ d290 ^ 648)
    (hbaseP:(5 ^ 22000) ^ d288 ≤ d289 ^ 648)
    (hlookP:4 ^ 648 * (5 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (648 * d288))
    (hrateQ:7 ^ 22000 ≤ d290 ^ 784)
    (hbaseQ:(7 ^ 22000) ^ d288 ≤ d289 ^ 784)
    (hlookQ:4 ^ 784 * (7 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (784 * d288))
    (Y e f A C:ℕ) (hY:d289 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 7 ^ f * C)
    (hupperQ:7 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (7:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 352 ≤ A ^ 1000 ∨ Y ^ 216 ≤ C ^ 1000:= by
  obtain ⟨hQ,hE⟩:= d671 qt et
    d311 d310
  exact d239 qBase eBase
    d309.2.2.1 d309.2.2.2 hQ hE
    d312 hAbase d313
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N31
namespace Math.B699.N28
open Math.B699.N31
open Math.B699.N65 Math.B699.N18
open Math.B699.N16
theorem d48:qRate qBase = d585:= by
  norm_num [qRate,d510,d501,d147,qBase,beta,qLambda,
    d585,d584,d583]
theorem d50:(48:ℚ) < qRate qBase ^ 194:= by
  rw [d48]
  exact d588
theorem d39:
    (48:ℚ) < qRate qBase ^ 194 ∧
    d290 ^ (d288 - 1) ≤ 4 * d289 ∧
    (5:ℕ) ^ 22000 ≤ d290 ^ 648 ∧
    ((5:ℕ) ^ 22000) ^ d288 ≤ d289 ^ 648 ∧
    (4:ℕ) ^ 648 * (5 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (648 * d288) ∧
    (7:ℕ) ^ 22000 ≤ d290 ^ 784 ∧
    ((7:ℕ) ^ 22000) ^ d288 ≤ d289 ^ 784 ∧
    (4:ℕ) ^ 784 * (7 ^ 22000) ^ (d288 + 1) ≤ d290 ^ (784 * d288):= by
  have h:= And.intro d50
    (And.intro Math.B699.N30.d468
      (And.intro Math.B699.N30.p_rate
        (And.intro Math.B699.N30.p_base
          (And.intro Math.B699.N30.d457
            (And.intro Math.B699.N30.q_rate
              (And.intro Math.B699.N30.q_base
                Math.B699.N30.d573))))))
  simpa only [d290,Math.B699.N30.d99,
    d288,d289] using h
theorem d298
    (qt:∀ row:Bool,d1 qLambda (qWeight 11 7 (rowDelta row) (1 / 50))
      (qCore 11 7 (1 / 50)))
    (et:∀ row:Bool,d1 eLambda (eWeight 11 7 (rowDelta row) (1 / 50))
      (eCore 11 7 (1 / 50)))
    (Y e f A C:ℕ) (hY:d289 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 7 ^ f * C)
    (hupperQ:7 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (7:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 352 ≤ A ^ 1000 ∨ Y ^ 216 ≤ C ^ 1000:= by
  obtain ⟨hA,hprevious,hrateP,hbaseP,hlookP,hrateQ,hbaseQ,hlookQ⟩:=
    d39
  exact d297 qt et hA
    hprevious hrateP hbaseP hlookP hrateQ hbaseQ hlookQ
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N28
namespace Math.B699.N29.N80
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
def qSeedC:ℕ:= 11
def qSeedD:ℕ:= 7
def qSeedZ:ℚ:= (1:ℚ) / 50
def qLam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def d519:ℚ[X]:= Math.B699.N18.qCore qSeedC qSeedD qSeedZ
noncomputable def d520:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 0 qSeedZ
noncomputable def d521:ℚ[X]:= Math.B699.N18.qWeight qSeedC qSeedD 1 qSeedZ
def eSeedC:ℕ:= 11
def eSeedD:ℕ:= 7
def eSeedZ:ℚ:= (1:ℚ) / 50
def eLam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def d210:ℚ[X]:= Math.B699.N18.eCore eSeedC eSeedD eSeedZ
noncomputable def d211:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 0 eSeedZ
noncomputable def d212:ℚ[X]:= Math.B699.N18.eWeight eSeedC eSeedD 1 eSeedZ
end Math.B699.N29.N80
namespace Math.B699.N29.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 483570327845851669882470400000000000000
end Math.B699.N29.N69
namespace Math.B699.N29.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(36393620496902862659829058837890625:ℚ)/gapDen),
  (1,17,(655085168944251527876923059082031250:ℚ)/gapDen),
  (2,16,(5568223936026137986953846002197265625:ℚ)/gapDen),
  (3,15,(29697194325472735930420512011718750000:ℚ)/gapDen),
  (4,14,(111246419558451018608734520043945312500:ℚ)/gapDen),
  (5,13,(310372249646748642952939984123046875000:ℚ)/gapDen),
  (6,12,(667362251074822725466710106826601562500:ℚ)/gapDen),
  (7,11,(1129278123742218548844677268681031250000:ℚ)/gapDen),
  (8,10,(1522842097131282481195594029347777968750:ℚ)/gapDen),
  (9,9,(1647361320137845447941760345234777227500:ℚ)/gapDen),
  (10,8,(1432031573053729101292332517128233187950:ℚ)/gapDen),
  (11,7,(997480999169061997254243815738252816464:ℚ)/gapDen),
  (12,6,(552392257998121363094197742375365935492:ℚ)/gapDen),
  (13,5,(239840248936188638956692985624011427704:ℚ)/gapDen),
  (14,4,(79828157945150185130881948831088623860:ℚ)/gapDen),
  (15,3,(19648591481080796591968171909572456240:ℚ)/gapDen),
  (16,2,(3366955665844844236714854233743883481:ℚ)/gapDen),
  (17,1,(358337830719984506073296383469351058:ℚ)/gapDen),
  (18,0,(17820454356261328306570684526184001:ℚ)/gapDen)
]
end Math.B699.N29.N69
namespace Math.B699.N29.N69
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 8
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N69
namespace Math.B699.N29.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 483570327845851669882470400000000000000
end Math.B699.N29.N70
namespace Math.B699.N29.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(17820454356261328306570684526184001:ℚ)/gapDen),
  (1,17,(301983352259063611240760290472292498:ℚ)/gapDen),
  (2,16,(2407622986924370876281142817340587225:ℚ)/gapDen),
  (3,15,(11997503256920034573374422428066770736:ℚ)/gapDen),
  (4,14,(41865556570810213544077815719150207220:ℚ)/gapDen),
  (5,13,(108613742411088560675264640614546231160:ℚ)/gapDen),
  (6,12,(217057311971079187810446972875510546820:ℚ)/gapDen),
  (7,11,(341555862732929871380509071897652981840:ℚ)/gapDen),
  (8,10,(428882290874538080881719352652208437870:ℚ)/gapDen),
  (9,9,(432795891211500642278285098027288019180:ℚ)/gapDen),
  (10,8,(351681425785073274268361429526079765102:ℚ)/gapDen),
  (11,7,(229458197285403501107467248956664016976:ℚ)/gapDen),
  (12,6,(119255128231680508104219805689280889220:ℚ)/gapDen),
  (13,5,(48671343767638961765312376693117636472:ℚ)/gapDen),
  (14,4,(15244974662922228255089016100404576500:ℚ)/gapDen),
  (15,3,(3533254667565977037479613917079531312:ℚ)/gapDen),
  (16,2,(570055775076505817942274747513765081:ℚ)/gapDen),
  (17,1,(57074240580355383442981602414751890:ℚ)/gapDen),
  (18,0,(2665613426336925842937560682808897:ℚ)/gapDen)
]
end Math.B699.N29.N70
namespace Math.B699.N29.N70
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (1:ℚ) / 8
def leafB:ℚ:= (3:ℚ) / 16
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N70
namespace Math.B699.N29.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 967140655691703339764940800000000000000
end Math.B699.N29.N71
namespace Math.B699.N29.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(5331226852673851685875121365617794:ℚ)/gapDen),
  (1,17,(86868884441838612075646674456928548:ℚ)/gapDen),
  (2,16,(664909596772164074037617042294634930:ℚ)/gapDen),
  (3,15,(3174836768701615765285107392892624480:ℚ)/gapDen),
  (4,14,(10590579812703143045440585956607558120:ℚ)/gapDen),
  (5,13,(26189642478550947680976491240030445296:ℚ)/gapDen),
  (6,12,(49713615701204603488037085704430863112:ℚ)/gapDen),
  (7,11,(73986905677557126354139122044235571360:ℚ)/gapDen),
  (8,10,(87405687993010673088207901880713968860:ℚ)/gapDen),
  (9,9,(82448363315930039034398098104945543640:ℚ)/gapDen),
  (10,8,(62124519504896035339927599784242218716:ℚ)/gapDen),
  (11,7,(37211900804205069259286263890082896032:ℚ)/gapDen),
  (12,6,(17532025221708781626279580705038510600:ℚ)/gapDen),
  (13,5,(6382647644377984956120980724467670000:ℚ)/gapDen),
  (14,4,(1746517076071909396668884976845625000:ℚ)/gapDen),
  (15,3,(344105595809732947899454546687500000:ℚ)/gapDen),
  (16,2,(45528922131388479727258549042968750:ℚ)/gapDen),
  (17,1,(3567149628954531191118316406250000:ℚ)/gapDen),
  (18,0,(123263851936751359892535400390625:ℚ)/gapDen)
]
end Math.B699.N29.N71
namespace Math.B699.N29.N71
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (3:ℚ) / 16
def leafB:ℚ:= (7:ℚ) / 32
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N71
namespace Math.B699.N29.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 17422457186352049329324779900506532426547200000000000000
end Math.B699.N29.N72
namespace Math.B699.N29.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(2220524150602421664363695284473036800000000000000:ℚ)/gapDen),
  (1,17,(36933107179831823832760102776458969088000000000000:ℚ)/gapDen),
  (2,16,(289177242760630416064721381491585245511680000000000:ℚ)/gapDen),
  (3,15,(1415874263143458284010188045024455500496896000000000:ℚ)/gapDen),
  (4,14,(4856553486965595887129767525605156566933176320000000:ℚ)/gapDen),
  (5,13,(12388862972619276459421171251119238396794414039040000:ℚ)/gapDen),
  (6,12,(24349316133136998243490956374997362003085509630361600:ℚ)/gapDen),
  (7,11,(37685604287602294161572900026433670299947250437062656:ℚ)/gapDen),
  (8,10,(46539976937120342387719965119097046346655258432765952:ℚ)/gapDen),
  (9,9,(46179157134738508367821771181024060210621100819742720:ℚ)/gapDen),
  (10,8,(36881106755611401255813456914662579455086902661611520:ℚ)/gapDen),
  (11,7,(23635764424598270441785723844319762291740038691553280:ℚ)/gapDen),
  (12,6,(12054868980194575984327164654932530413489908433813504:ℚ)/gapDen),
  (13,5,(4822328024663996702066159087644854687043989150629888:ℚ)/gapDen),
  (14,4,(1478222100116533350735828637061079293576655523594240:ℚ)/gapDen),
  (15,3,(334646309833436633959922777322407134343310293360640:ℚ)/gapDen),
  (16,2,(52616773858835304187457848632164470048669742477760:ℚ)/gapDen),
  (17,1,(5120164949538599497394873267862053323955902429584:ℚ)/gapDen),
  (18,0,(231755413096222834309037168792712210516366121343:ℚ)/gapDen)
]
end Math.B699.N29.N72
namespace Math.B699.N29.N72
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (7:ℚ) / 32
def leafB:ℚ:= (57:ℚ) / 256
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N72
namespace Math.B699.N29.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 4567192616659071619386515102238384436424789196800000000000000
end Math.B699.N29.N73
namespace Math.B699.N29.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(60753291010696238677108239575996749713602280513339392:ℚ)/gapDen),
  (1,17,(969228597022875130959381639586697188989713530609729536:ℚ)/gapDen),
  (2,16,(7249301685263766170098957903381427939439730206853496832:ℚ)/gapDen),
  (3,15,(33748162920165987703961550192619342448800273438801920000:ℚ)/gapDen),
  (4,14,(109476612368877457975899908330368784325790145368227512320:ℚ)/gapDen),
  (5,13,(262494546799997939898199442699089743221076860322523578368:ℚ)/gapDen),
  (6,12,(481504908382610205898403594632986156519005273464865931264:ℚ)/gapDen),
  (7,11,(689918144037727973589998464493515661227550530300152414208:ℚ)/gapDen),
  (8,10,(781567635236860625686705108310975593034767851971650734080:ℚ)/gapDen),
  (9,9,(704168954262630066066585079731823895909679507331834624000:ℚ)/gapDen),
  (10,8,(505176294899857196101230269138918609407631904143129920000:ℚ)/gapDen),
  (11,7,(287873348308348631333530146259221451739545284402771200000:ℚ)/gapDen),
  (12,6,(129685046509651810149099183117772956973348505361909600000:ℚ)/gapDen),
  (13,5,(45963597040127043549137128655416409962722350005836000000:ℚ)/gapDen),
  (14,4,(12795845787315431263578425330887739036082925366275000000:ℚ)/gapDen),
  (15,3,(2804386885649149654354424643700587719986563630750000000:ℚ)/gapDen),
  (16,2,(478817475828990506404131618671617508486950521210937500:ℚ)/gapDen),
  (17,1,(58673537760764504789162587852423265751501205195312500:ℚ)/gapDen),
  (18,0,(3826752154251441418094279287331189835694805615234375:ℚ)/gapDen)
]
end Math.B699.N29.N73
namespace Math.B699.N29.N73
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (57:ℚ) / 256
def leafB:ℚ:= (115:ℚ) / 512
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N73
namespace Math.B699.N29.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 4567192616659071619386515102238384436424789196800000000000000
end Math.B699.N29.N74
namespace Math.B699.N29.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(3826752154251441418094279287331189835694805615234375:ℚ)/gapDen),
  (1,17,(79089539792287386262231466491499568333511796953125000:ℚ)/gapDen),
  (2,16,(825889510364879491446302555535914652381130581093750000:ℚ)/gapDen),
  (3,15,(5580405861976065522592794549770923230194888478000000000:ℚ)/gapDen),
  (4,14,(26670367669348050483780298972799000177673393284400000000:ℚ)/gapDen),
  (5,13,(94495165460070505568815854367078223249074300884864000000:ℚ)/gapDen),
  (6,12,(255765696648440825193609539143037781446052924549273600000:ℚ)/gapDen),
  (7,11,(539781081302492491421771637027453700280711293535027200000:ℚ)/gapDen),
  (8,10,(900553153719929321330606725196783066792513488846929920000:ℚ)/gapDen),
  (9,9,(1197692735076785477806122021542187534440498590119755776000:ℚ)/gapDen),
  (10,8,(1274294523290601887839585078336866826176108424643037102080:ℚ)/gapDen),
  (11,7,(1083382464850922077691813754864855644810563396601299075072:ℚ)/gapDen),
  (12,6,(731384201771502758851022308067122524872849933961435021312:ℚ)/gapDen),
  (13,5,(387155299500857188449573086005831996601469193055442567168:ℚ)/gapDen),
  (14,4,(157306040485907832327830417640396806787586702861758627840:ℚ)/gapDen),
  (15,3,(47377495910668742983405577202027857240968599914372136960:ℚ)/gapDen),
  (16,2,(9967367763229610532649328158767253589052976949694038016:ℚ)/gapDen),
  (17,1,(1307942181732764675086640376160311785695337874525782016:ℚ)/gapDen),
  (18,0,(80612073818184013495505051261185523454441098779295744:ℚ)/gapDen)
]
end Math.B699.N29.N74
namespace Math.B699.N29.N74
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (115:ℚ) / 512
def leafB:ℚ:= (29:ℚ) / 128
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N74
namespace Math.B699.N29.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 66461399789245793645190353014017228800000000000000
end Math.B699.N29.N75
namespace Math.B699.N29.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(1173060064585064734208645695779494758672679:ℚ)/gapDen),
  (1,17,(29443150803934295461642513820922612912812436:ℚ)/gapDen),
  (2,16,(336421723144123543362924010140772988985844956:ℚ)/gapDen),
  (3,15,(2335420235471563154953607811374019910904711040:ℚ)/gapDen),
  (4,14,(11092459555084942308039908087046155207201576640:ℚ)/gapDen),
  (5,13,(38447554329944458355113184210059727420720825088:ℚ)/gapDen),
  (6,12,(101150587929913541133432775560950951822640529152:ℚ)/gapDen),
  (7,11,(207137589894534367159791755481731113344804964352:ℚ)/gapDen),
  (8,10,(335504651901444211539454551091918788882625200640:ℚ)/gapDen),
  (9,9,(433868521295880599857204809084430422087572224000:ℚ)/gapDen),
  (10,8,(449728914239508108365823279196556211190058240000:ℚ)/gapDen),
  (11,7,(373258077769388891536979888391626512705638400000:ℚ)/gapDen),
  (12,6,(246471172437121532296994452556350778313676800000:ℚ)/gapDen),
  (13,5,(127845591650232710856059378883654862908416000000:ℚ)/gapDen),
  (14,4,(50985072406566304677614640989535268940800000000:ℚ)/gapDen),
  (15,3,(15094320626333036753173601193249819648000000000:ℚ)/gapDen),
  (16,2,(3125690237464505911161619758521020800000000000:ℚ)/gapDen),
  (17,1,(404200832343968673801879605092385280000000000:ℚ)/gapDen),
  (18,0,(24576294621675801921387278324057600000000000:ℚ)/gapDen)
]
end Math.B699.N29.N75
namespace Math.B699.N29.N75
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (29:ℚ) / 128
def leafB:ℚ:= (15:ℚ) / 64
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N75
namespace Math.B699.N29.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 253530120045645880299340641075200000000000000
end Math.B699.N29.N76
namespace Math.B699.N29.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(93751123892501075444745171829443359375:ℚ)/gapDen),
  (1,17,(1978753070383285355190863873727187500000:ℚ)/gapDen),
  (2,16,(19515356997760002756519476192047500000000:ℚ)/gapDen),
  (3,15,(119626030385005170374471385419904000000000:ℚ)/gapDen),
  (4,14,(511220474738570183363215978553651200000000:ℚ)/gapDen),
  (5,13,(1618780769500913992108165058216394752000000:ℚ)/gapDen),
  (6,12,(3939109026612973171283414242447412428800000:ℚ)/gapDen),
  (7,11,(7536696761339811251211119795893829632000000:ℚ)/gapDen),
  (8,10,(11500491923876699777911572521597580738560000:ℚ)/gapDen),
  (9,9,(14107817933454691262395159220922028392448000:ℚ)/gapDen),
  (10,8,(13951973410104548828620613774763418782269440:ℚ)/gapDen),
  (11,7,(11101583797019957345480623533361905350475776:ℚ)/gapDen),
  (12,6,(7057066838559109738492743408149757306077184:ℚ)/gapDen),
  (13,5,(3536388628875031240050589278655988203782144:ℚ)/gapDen),
  (14,4,(1366644012123507235517609814637077992570880:ℚ)/gapDen),
  (15,3,(393106940259328023638639593224689827184640:ℚ)/gapDen),
  (16,2,(79273526215450387436417486612661256323072:ℚ)/gapDen),
  (17,1,(10003268166400123455239862889077028159488:ℚ)/gapDen),
  (18,0,(594561719009867611647144331429502517248:ℚ)/gapDen)
]
end Math.B699.N29.N76
namespace Math.B699.N29.N76
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (15:ℚ) / 64
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N76
namespace Math.B699.N29.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 483570327845851669882470400000000000000
end Math.B699.N29.N77
namespace Math.B699.N29.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(1134036481876120780271805441721921:ℚ)/gapDen),
  (1,17,(41739645680651691208245008835211410:ℚ)/gapDen),
  (2,16,(626842954979790708342612221846420697:ℚ)/gapDen),
  (3,15,(5179607279392033819367065321902960432:ℚ)/gapDen),
  (4,14,(27330900239647265882017318060735840500:ℚ)/gapDen),
  (5,13,(100315403857169854640902037533210660728:ℚ)/gapDen),
  (6,12,(270042169732354923206551876805472715140:ℚ)/gapDen),
  (7,11,(551706936328221916226277461458835828816:ℚ)/gapDen),
  (8,10,(874755742887039393523846399407771777646:ℚ)/gapDen),
  (9,9,(1091479846223969674289265666563202269420:ℚ)/gapDen),
  (10,8,(1079676326551758221504928701969047124590:ℚ)/gapDen),
  (11,7,(848008280986923198458932900075060162640:ℚ)/gapDen),
  (12,6,(526590226758974349901520175325414326660:ℚ)/gapDen),
  (13,5,(255681997347608969940200992112345829240:ℚ)/gapDen),
  (14,4,(95135428882965496900335791524844650740:ℚ)/gapDen),
  (15,3,(26221025131696504938825037276790124336:ℚ)/gapDen),
  (16,2,(5048430212048033060007265397180792025:ℚ)/gapDen),
  (17,1,(606640131139113576779047149698216082:ℚ)/gapDen),
  (18,0,(34274669443676417114381656283366977:ℚ)/gapDen)
]
end Math.B699.N29.N77
namespace Math.B699.N29.N77
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N77
namespace Math.B699.N29.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 483570327845851669882470400000000000000
end Math.B699.N29.N78
namespace Math.B699.N29.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(34274669443676417114381656283366977:ℚ)/gapDen),
  (1,17,(637551887680299370618515139905384594:ℚ)/gapDen),
  (2,16,(5512647295944973775069793021701455065:ℚ)/gapDen),
  (3,15,(29614875814179093919743886818299342640:ℚ)/gapDen),
  (4,14,(111310283645595198303771750050935587060:ℚ)/gapDen),
  (5,13,(311808935073107013885284070138154798968:ℚ)/gapDen),
  (6,12,(675609928622311886833590580380049768836:ℚ)/gapDen),
  (7,11,(1158190501418194112229377599743994982480:ℚ)/gapDen),
  (8,10,(1592512042763721481768259082776599493230:ℚ)/gapDen),
  (9,9,(1769457828491650845702390802310087491820:ℚ)/gapDen),
  (10,8,(1592512045702602619827038194364280109678:ℚ)/gapDen),
  (11,7,(1158190578693431865583121509940332425296:ℚ)/gapDen),
  (12,6,(675611170904504742417066648266601562500:ℚ)/gapDen),
  (13,5,(311820540417463727269415376123046875000:ℚ)/gapDen),
  (14,4,(111364478720522759739076920043945312500:ℚ)/gapDen),
  (15,3,(29697194325472735930420512011718750000:ℚ)/gapDen),
  (16,2,(5568223936026137986953846002197265625:ℚ)/gapDen),
  (17,1,(655085168944251527876923059082031250:ℚ)/gapDen),
  (18,0,(36393620496902862659829058837890625:ℚ)/gapDen)
]
end Math.B699.N29.N78
namespace Math.B699.N29.N78
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (5962730782212565018186393:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d519
noncomputable def d648:ℚ[X]:= d520
noncomputable def d649:ℚ[X]:= d521
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d519,qSeedC,qSeedD,qSeedZ,
    Math.B699.N18.qCore,Math.B699.N18.qFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d144 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d146 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d146 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N78
namespace Math.B699.N29.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 30948500982134506872478105600000000
end Math.B699.N29.N7
namespace Math.B699.N29.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(1814638498047130973254146484375:ℚ)/gapDen),
  (1,17,(32663492964848357518574636718750:ℚ)/gapDen),
  (2,16,(277639690201211038907884412109375:ℚ)/gapDen),
  (3,15,(1480745014406458874175383531250000:ℚ)/gapDen),
  (4,14,(5552793804024220778157688242187500:ℚ)/gapDen),
  (5,13,(15547822651267818178841527078125000:ℚ)/gapDen),
  (6,12,(33686949077746939387489975335937500:ℚ)/gapDen),
  (7,11,(57747166615258748234754479318750000:ℚ)/gapDen),
  (8,10,(79387516420491602397525976231281250:ℚ)/gapDen),
  (9,9,(88154720428250837102079362784552500:ℚ)/gapDen),
  (10,8,(79221902155244037905571222020260450:ℚ)/gapDen),
  (11,7,(57443657949114953425212721687286576:ℚ)/gapDen),
  (12,6,(33330959356706346035889757629212124:ℚ)/gapDen),
  (13,5,(15251973386491134195078879717916104:ℚ)/gapDen),
  (14,4,(5377495105790482407882789377158380:ℚ)/gapDen),
  (15,3,(1408167395035172239282407924916560:ℚ)/gapDen),
  (16,2,(257642526356597344216017912758847:ℚ)/gapDen),
  (17,1,(29363342017488929444893281180318:ℚ)/gapDen),
  (18,0,(1567499747975181831258691233943:ℚ)/gapDen)
]
end Math.B699.N29.N7
namespace Math.B699.N29.N7
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (0:ℚ)
def leafB:ℚ:= (1:ℚ) / 4
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (halfLeft).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N7
namespace Math.B699.N29.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 30948500982134506872478105600000000
end Math.B699.N29.N8
namespace Math.B699.N29.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(1567499747975181831258691233943:ℚ)/gapDen),
  (1,17,(27640822186585444721538022726302:ℚ)/gapDen),
  (2,16,(229639809106621831042419600425535:ℚ)/gapDen),
  (3,15,(1194137211008032093603570123628880:ℚ)/gapDen),
  (4,14,(4354588680397792967563271581871340:ℚ)/gapDen),
  (5,13,(11823332887718355125572882428362184:ℚ)/gapDen),
  (6,12,(24766067460803799946866148379223516:ℚ)/gapDen),
  (7,11,(40913810583540008154390734760956720:ℚ)/gapDen),
  (8,10,(54027910984280752813203986336809570:ℚ)/gapDen),
  (9,9,(57444018204945210777108713217975860:ℚ)/gapDen),
  (10,8,(49281484957374364037552213586444898:ℚ)/gapDen),
  (11,7,(34025460020536672603692716360586032:ℚ)/gapDen),
  (12,6,(18761347587506525680663555978323420:ℚ)/gapDen),
  (13,5,(8147479616824593971842034637241800:ℚ)/gapDen),
  (14,4,(2724618236186763139317603516427500:ℚ)/gapDen),
  (15,3,(676825987710012862370480516850000:ℚ)/gapDen),
  (16,2,(117573038305517051047804181709375:ℚ)/gapDen),
  (17,1,(12740907496130692066280492718750:ℚ)/gapDen),
  (18,0,(647988255489076280963586484375:ℚ)/gapDen)
]
end Math.B699.N29.N8
namespace Math.B699.N29.N8
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (1:ℚ) / 4
def leafB:ℚ:= (3:ℚ) / 8
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((halfLeft).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N8
namespace Math.B699.N29.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 30948500982134506872478105600000000
end Math.B699.N29.N9
namespace Math.B699.N29.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(647988255489076280963586484375:ℚ)/gapDen),
  (1,17,(11125229150139713552876588718750:ℚ)/gapDen),
  (2,16,(90016645952827448638589410509375:ℚ)/gapDen),
  (3,15,(456035790078270890123316817650000:ℚ)/gapDen),
  (4,14,(1620852345984846257937449762827500:ℚ)/gapDen),
  (5,13,(4291413113712151657549039134342600:ℚ)/gapDen),
  (6,12,(8770459784997875942390790662677980:ℚ)/gapDen),
  (7,11,(14145146866249229560880498484040496:ℚ)/gapDen),
  (8,10,(18248185153829167805562552278680162:ℚ)/gapDen),
  (9,9,(18968115651752244502594835158394420:ℚ)/gapDen),
  (10,8,(15921156952662490813700449887683170:ℚ)/gapDen),
  (11,7,(10763585041174711628728857329783600:ℚ)/gapDen),
  (12,6,(5816262602135583484085482475251164:ℚ)/gapDen),
  (13,5,(2477459875576895576596700171369928:ℚ)/gapDen),
  (14,4,(813349317133092193667862920572140:ℚ)/gapDen),
  (15,3,(198530203343950571168451171017040:ℚ)/gapDen),
  (16,2,(33917785838909784653301199176255:ℚ)/gapDen),
  (17,1,(3618104586248563792608769563294:ℚ)/gapDen),
  (18,0,(181298833559858069741442066583:ℚ)/gapDen)
]
end Math.B699.N29.N9
namespace Math.B699.N29.N9
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (3:ℚ) / 8
def leafB:ℚ:= (7:ℚ) / 16
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((halfLeft).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N9
namespace Math.B699.N29.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 30948500982134506872478105600000000
end Math.B699.N29.N10
namespace Math.B699.N29.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(181298833559858069741442066583:ℚ)/gapDen),
  (1,17,(3086016212991885986714551016094:ℚ)/gapDen),
  (2,16,(24760736438039398316054919283263:ℚ)/gapDen),
  (3,15,(124417425543283750322540506866000:ℚ)/gapDen),
  (4,14,(438689222206292115654354798521580:ℚ)/gapDen),
  (5,13,(1152481614841482519294340570316232:ℚ)/gapDen),
  (6,12,(2337566859270250736573814912148956:ℚ)/gapDen),
  (7,11,(3742341558892521241367214162170672:ℚ)/gapDen),
  (8,10,(4793295314152848620527498601718370:ℚ)/gapDen),
  (9,9,(4947649844114296227708752361768500:ℚ)/gapDen),
  (10,8,(4124660546519528089869702197361250:ℚ)/gapDen),
  (11,7,(2770027582983015423273617443550000:ℚ)/gapDen),
  (12,6,(1487150291056951355435361822337500:ℚ)/gapDen),
  (13,5,(629456741433131102285516182125000:ℚ)/gapDen),
  (14,4,(205372860150698866756014342187500:ℚ)/gapDen),
  (15,3,(49825307913301281598046531250000:ℚ)/gapDen),
  (16,2,(8461559673242818954914568359375:ℚ)/gapDen),
  (17,1,(897295777048347143779792968750:ℚ)/gapDen),
  (18,0,(44699409659918823064498046875:ℚ)/gapDen)
]
end Math.B699.N29.N10
namespace Math.B699.N29.N10
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (7:ℚ) / 16
def leafB:ℚ:= (15:ℚ) / 32
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((halfLeft).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N10
namespace Math.B699.N29.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 2028240960365167042394725128601600000000
end Math.B699.N29.N11
namespace Math.B699.N29.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(2929420511472439988354944000000000:ℚ)/gapDen),
  (1,17,(49691765787435640478207232000000000:ℚ)/gapDen),
  (2,16,(397321210191631711960415232000000000:ℚ)/gapDen),
  (3,15,(1989483879813190729796871168000000000:ℚ)/gapDen),
  (4,14,(6990084763050850677232194585600000000:ℚ)/gapDen),
  (5,13,(18298129335624495275604747844608000000:ℚ)/gapDen),
  (6,12,(36979415012924302808940470002329600000:ℚ)/gapDen),
  (7,11,(58983880870782263601912862567731200000:ℚ)/gapDen),
  (8,10,(75263159057763882079054937989415680000:ℚ)/gapDen),
  (9,9,(77386091286726629936910546506200832000:ℚ)/gapDen),
  (10,8,(64256522752861022153550451085017607680:ℚ)/gapDen),
  (11,7,(42975247686616849126972097863357638656:ℚ)/gapDen),
  (12,6,(22973347790872263388655309202639577344:ℚ)/gapDen),
  (13,5,(9680291816839256652277868215741419264:ℚ)/gapDen),
  (14,4,(3143570873027117308463968952466358080:ℚ)/gapDen),
  (15,3,(758886836811999911506752790077352320:ℚ)/gapDen),
  (16,2,(128202386540024679410945804143231332:ℚ)/gapDen),
  (17,1,(13519242227750087361004401444895908:ℚ)/gapDen),
  (18,0,(669453487303715563910791549283713:ℚ)/gapDen)
]
end Math.B699.N29.N11
namespace Math.B699.N29.N11
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (15:ℚ) / 32
def leafB:ℚ:= (31:ℚ) / 64
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N11
namespace Math.B699.N29.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 531691198313966349161522824112137830400000000
end Math.B699.N29.N12
namespace Math.B699.N29.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(175493214975745212785830539895429660672:ℚ)/gapDen),
  (1,17,(2966322687069461294635855670991204384768:ℚ)/gapDen),
  (2,16,(23629560869158030901567900471604859699200:ℚ)/gapDen),
  (3,15,(117855828791084288390981807441966695710720:ℚ)/gapDen),
  (4,14,(412380278641805078976422621197886677647360:ℚ)/gapDen),
  (5,13,(1074793835171857681647217490896859532558336:ℚ)/gapDen),
  (6,12,(2162064563697292894909035230105104256876544:ℚ)/gapDen),
  (7,11,(3431679121448404077401313868790986776412160:ℚ)/gapDen),
  (8,10,(4355929007242353682797498199424496972052480:ℚ)/gapDen),
  (9,9,(4453796932434413465155204255609466921277440:ℚ)/gapDen),
  (10,8,(3676034485984162510392772421626175542062592:ℚ)/gapDen),
  (11,7,(2442757231168443950821910695143751579609088:ℚ)/gapDen),
  (12,6,(1296780652171464243570164956889479655235840:ℚ)/gapDen),
  (13,5,(542331020930334802820545187559430350892800:ℚ)/gapDen),
  (14,4,(174684910532391961672054045949543130120000:ℚ)/gapDen),
  (15,3,(41797708946414261123822921194947279600000:ℚ)/gapDen),
  (16,2,(6992984046591550038182411443475964262500:ℚ)/gapDen),
  (17,1,(729648384465551810078466302000180062500:ℚ)/gapDen),
  (18,0,(35713562291841995226930962738032890625:ℚ)/gapDen)
]
end Math.B699.N29.N12
namespace Math.B699.N29.N12
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (31:ℚ) / 64
def leafB:ℚ:= (63:ℚ) / 128
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N12
namespace Math.B699.N29.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 139379657490816394634598239204052259412377600000000
end Math.B699.N29.N13
namespace Math.B699.N29.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(9362096073432627996768590295998894080000000:ℚ)/gapDen),
  (1,17,(157140120934012149062147202856202539008000000:ℚ)/gapDen),
  (2,16,(1242463713015551436499488979795186251571200000:ℚ)/gapDen),
  (3,15,(6147837366042871857565959634551414939648000000:ℚ)/gapDen),
  (4,14,(21329182541923122483093406853635821968302080000:ℚ)/gapDen),
  (5,13,(55086262774774560572539718062475347255477862400:ℚ)/gapDen),
  (6,12,(109732965450796945559352408060699959661605437440:ℚ)/gapDen),
  (7,11,(172346236802158434511773655300081200720989290496:ℚ)/gapDen),
  (8,10,(216292982533234710779622203067517460751911729152:ℚ)/gapDen),
  (9,9,(218452396393035450430262889617237159799289272320:ℚ)/gapDen),
  (10,8,(177918749393437174988565411787222659944364305920:ℚ)/gapDen),
  (11,7,(116529383600574100119669219834477411934761789440:ℚ)/gapDen),
  (12,6,(60893529790463341216574096815076900100022673664:ℚ)/gapDen),
  (13,5,(25031493287790063898724387273042242771172306688:ℚ)/gapDen),
  (14,4,(7912028469691031767841628421601775099063877440:ℚ)/gapDen),
  (15,3,(1854408189379526044249227789266835146456979840:ℚ)/gapDen),
  (16,2,(303291624425244284340912022619893969098821220:ℚ)/gapDen),
  (17,1,(30867293536838601215889367028729080575595044:ℚ)/gapDen),
  (18,0,(1470215165303041176769482550887547358971393:ℚ)/gapDen)
]
end Math.B699.N29.N13
namespace Math.B699.N29.N13
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (63:ℚ) / 128
def leafB:ℚ:= (127:ℚ) / 256
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp halfLeft:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N13
namespace Math.B699.N29.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 139379657490816394634598239204052259412377600000000
end Math.B699.N29.N14
namespace Math.B699.N29.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(1470215165303041176769482550887547358971393:ℚ)/gapDen),
  (1,17,(22060452414070881147812004803222624347375104:ℚ)/gapDen),
  (2,16,(153575325338193043183596864786284213219082240:ℚ)/gapDen),
  (3,15,(656680707286344795167323363135061190946848768:ℚ)/gapDen),
  (4,14,(1923420165257412324198274656313946236791029760:ℚ)/gapDen),
  (5,13,(4071517028564964244333949795002476428085166080:ℚ)/gapDen),
  (6,12,(6398121242345553873827958157531018910509301760:ℚ)/gapDen),
  (7,11,(7539890809206857218448213658906198886234193920:ℚ)/gapDen),
  (8,10,(6652043671542457938563747283891167892246364160:ℚ)/gapDen),
  (9,9,(4372655998202778478224199435590988161131479040:ℚ)/gapDen),
  (10,8,(2217404085413381477350256979281087564596903936:ℚ)/gapDen),
  (11,7,(1089519731531361551120100068620295255147675648:ℚ)/gapDen),
  (12,6,(754066637769142458142189893182178819770941440:ℚ)/gapDen),
  (13,5,(598269963475697902960528202290368270498267136:ℚ)/gapDen),
  (14,4,(372873373640335334717949245075355244848742400:ℚ)/gapDen),
  (15,3,(160509619229508499609845750437705196100386816:ℚ)/gapDen),
  (16,2,(45038904258278581017367639558297848001855488:ℚ)/gapDen),
  (17,1,(7467475995453249244918117828465569615052800:ℚ)/gapDen),
  (18,0,(558165176978748078780194444557304763252736:ℚ)/gapDen)
]
end Math.B699.N29.N14
namespace Math.B699.N29.N14
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (127:ℚ) / 256
def leafB:ℚ:= (1:ℚ) / 2
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N14
namespace Math.B699.N29.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def gapDen:ℚ:= 30948500982134506872478105600000000
end Math.B699.N29.N15
namespace Math.B699.N29.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18 Math.B699.N29.N80
def d318:List (ℕ × ℕ × ℚ):= [
  (0,18,(123937566205156297356503191:ℚ)/gapDen),
  (1,17,(75544595807083755451681299102:ℚ)/gapDen),
  (2,16,(13965786790523949118454820536895:ℚ)/gapDen),
  (3,15,(212766468115563974963314547319120:ℚ)/gapDen),
  (4,14,(1528496652975360963290781183519980:ℚ)/gapDen),
  (5,13,(6702119887010957710163816048524744:ℚ)/gapDen),
  (6,12,(19954028008744279310615641377498588:ℚ)/gapDen),
  (7,11,(42698532772668529236680164300673840:ℚ)/gapDen),
  (8,10,(67999132019260123517016219622933090:ℚ)/gapDen),
  (9,9,(82537290067384973929770999468779060:ℚ)/gapDen),
  (10,8,(77723236721344583139723260275032674:ℚ)/gapDen),
  (11,7,(57526040625089008608648746899198768:ℚ)/gapDen),
  (12,6,(33686949077746939387489975335937500:ℚ)/gapDen),
  (13,5,(15547822651267818178841527078125000:ℚ)/gapDen),
  (14,4,(5552793804024220778157688242187500:ℚ)/gapDen),
  (15,3,(1480745014406458874175383531250000:ℚ)/gapDen),
  (16,2,(277639690201211038907884412109375:ℚ)/gapDen),
  (17,1,(32663492964848357518574636718750:ℚ)/gapDen),
  (18,0,(1814638498047130973254146484375:ℚ)/gapDen)
]
end Math.B699.N29.N15
namespace Math.B699.N29.N15
open Polynomial Math.B699.N66 Math.B699.N65 Math.B699.N18
open Math.B699.N29.N80
local instance:Infinite ℚ:=
  Infinite.of_injective (fun n:ℕ => (n:ℚ)) Nat.cast_injective
def seedC:ℕ:= 11
def seedD:ℕ:= 7
def seedZ:ℚ:= (1:ℚ) / 50
def leafA:ℚ:= (1:ℚ) / 2
def leafB:ℚ:= (1:ℚ)
def lam:ℚ:= (4645474555000655291530615:ℚ) / 79228162514264337593543950336
noncomputable def seedCore:ℚ[X]:= d210
noncomputable def d648:ℚ[X]:= d211
noncomputable def d649:ℚ[X]:= d212
noncomputable def leafMap:ℚ[X]:= affine leafA leafB
noncomputable def d347:ℚ[X]:= seedCore.comp leafMap
noncomputable def d348:ℚ[X]:= d648.comp leafMap
noncomputable def d349:ℚ[X]:= d649.comp leafMap
noncomputable def d316:ℚ[X]:= Math.B699.N66.d85 d318
theorem d33:Polynomial.C lam - d347 = d316:= by
  apply Polynomial.funext
  intro x
  norm_num [lam,d347,seedCore,d210,eSeedC,eSeedD,eSeedZ,
    Math.B699.N18.eCore,Math.B699.N18.eFactor,seedC,seedD,seedZ,leafMap,affine,leafA,leafB,d316,d318,gapDen,Math.B699.N66.d85,
    d82,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_pow,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d336:leafMap = d322:= by
  apply Polynomial.funext
  intro x
  norm_num [leafMap,affine,leafA,leafB,halfLeft,d322,
    Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_sub,
    Polynomial.eval_mul,Polynomial.eval_C,Polynomial.eval_X] <;> ring
theorem d317:d0 d316:= by
  apply Math.B699.N66.d86
  norm_num [d318,gapDen]
theorem d351:d0 (Polynomial.C lam - d347):= by
  rw [d33]
  exact d317
theorem d350:d0 d347:= by
  exact d139 (d140 seedC seedD seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d352:d0 d348:= by
  exact d139 (d142 seedC seedD 0 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d353:d0 d349:= by
  exact d139 (d142 seedC seedD 1 seedZ (by norm_num [seedZ]))
    leafA leafB (by norm_num [leafA]) (by norm_num [leafA,leafB]) (by norm_num [leafB])
theorem d337:d1 lam d348 d347:= by
  exact d1.leaf (lam:= lam) (w:= d348) (f:= d347)
    d352 d350 d351
theorem d338:d1 lam d349 d347:= by
  exact d1.leaf (lam:= lam) (w:= d349) (f:= d347)
    d353 d350 d351
end Math.B699.N29.N15
namespace Math.B699.N29.Tree
open Polynomial Math.B699.N66 Math.B699.N65
open Math.B699.N29.N80
theorem d550:d1 qLam ((d520).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N73.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N73.d348,Math.B699.N29.N73.d648,Math.B699.N29.N73.d347,Math.B699.N29.N73.seedCore,Math.B699.N29.N73.d336,Polynomial.comp_assoc] using Math.B699.N29.N73.d337)
    (by simpa only [Math.B699.N29.N74.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N74.d348,Math.B699.N29.N74.d648,Math.B699.N29.N74.d347,Math.B699.N29.N74.seedCore,Math.B699.N29.N74.d336,Polynomial.comp_assoc] using Math.B699.N29.N74.d337)
theorem d548:d1 qLam ((d520).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N29.N72.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N72.d348,Math.B699.N29.N72.d648,Math.B699.N29.N72.d347,Math.B699.N29.N72.seedCore,Math.B699.N29.N72.d336,Polynomial.comp_assoc] using Math.B699.N29.N72.d337)
    (by simpa only [Polynomial.comp_assoc] using d550)
theorem d546:d1 qLam ((d520).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d548)
    (by simpa only [Math.B699.N29.N75.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N75.d348,Math.B699.N29.N75.d648,Math.B699.N29.N75.d347,Math.B699.N29.N75.seedCore,Math.B699.N29.N75.d336,Polynomial.comp_assoc] using Math.B699.N29.N75.d337)
theorem d544:d1 qLam ((d520).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d546)
    (by simpa only [Math.B699.N29.N76.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N76.d348,Math.B699.N29.N76.d648,Math.B699.N29.N76.d347,Math.B699.N29.N76.seedCore,Math.B699.N29.N76.d336,Polynomial.comp_assoc] using Math.B699.N29.N76.d337)
theorem d542:d1 qLam ((d520).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((((halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N71.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N71.d348,Math.B699.N29.N71.d648,Math.B699.N29.N71.d347,Math.B699.N29.N71.seedCore,Math.B699.N29.N71.d336,Polynomial.comp_assoc] using Math.B699.N29.N71.d337)
    (by simpa only [Polynomial.comp_assoc] using d544)
theorem d540:d1 qLam ((d520).comp (((halfLeft).comp halfLeft).comp d322)) ((d519).comp (((halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (((halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N70.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N70.d348,Math.B699.N29.N70.d648,Math.B699.N29.N70.d347,Math.B699.N29.N70.seedCore,Math.B699.N29.N70.d336,Polynomial.comp_assoc] using Math.B699.N29.N70.d337)
    (by simpa only [Polynomial.comp_assoc] using d542)
theorem d526:d1 qLam ((d520).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N29.N69.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N69.d348,Math.B699.N29.N69.d648,Math.B699.N29.N69.d347,Math.B699.N29.N69.seedCore,Math.B699.N29.N69.d336,Polynomial.comp_assoc] using Math.B699.N29.N69.d337)
    (by simpa only [Polynomial.comp_assoc] using d540)
theorem d524:d1 qLam ((d520).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d520).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d526)
    (by simpa only [Math.B699.N29.N77.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N77.d348,Math.B699.N29.N77.d648,Math.B699.N29.N77.d347,Math.B699.N29.N77.seedCore,Math.B699.N29.N77.d336,Polynomial.comp_assoc] using Math.B699.N29.N77.d337)
theorem d562:d1 qLam (d520) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d520)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d524)
    (by simpa only [Math.B699.N29.N78.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N78.d348,Math.B699.N29.N78.d648,Math.B699.N29.N78.d347,Math.B699.N29.N78.seedCore,Math.B699.N29.N78.d336,Polynomial.comp_assoc] using Math.B699.N29.N78.d337)
theorem d581:d1 qLam (d520) (d519):= by
  exact d562
theorem d551:d1 qLam ((d521).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)) ((d519).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp ((((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N73.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N73.d349,Math.B699.N29.N73.d649,Math.B699.N29.N73.d347,Math.B699.N29.N73.seedCore,Math.B699.N29.N73.d336,Polynomial.comp_assoc] using Math.B699.N29.N73.d338)
    (by simpa only [Math.B699.N29.N74.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N74.d349,Math.B699.N29.N74.d649,Math.B699.N29.N74.d347,Math.B699.N29.N74.seedCore,Math.B699.N29.N74.d336,Polynomial.comp_assoc] using Math.B699.N29.N74.d338)
theorem d549:d1 qLam ((d521).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)) ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft))) (f:= ((d519).comp (((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N29.N72.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N72.d349,Math.B699.N29.N72.d649,Math.B699.N29.N72.d347,Math.B699.N29.N72.seedCore,Math.B699.N29.N72.d336,Polynomial.comp_assoc] using Math.B699.N29.N72.d338)
    (by simpa only [Polynomial.comp_assoc] using d551)
theorem d547:d1 qLam ((d521).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)) ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft))) (f:= ((d519).comp ((((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322).comp halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d549)
    (by simpa only [Math.B699.N29.N75.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N75.d349,Math.B699.N29.N75.d649,Math.B699.N29.N75.d347,Math.B699.N29.N75.seedCore,Math.B699.N29.N75.d336,Polynomial.comp_assoc] using Math.B699.N29.N75.d338)
theorem d545:d1 qLam ((d521).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)) ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322))) (f:= ((d519).comp (((((halfLeft).comp halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Polynomial.comp_assoc] using d547)
    (by simpa only [Math.B699.N29.N76.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N76.d349,Math.B699.N29.N76.d649,Math.B699.N29.N76.d347,Math.B699.N29.N76.seedCore,Math.B699.N29.N76.d336,Polynomial.comp_assoc] using Math.B699.N29.N76.d338)
theorem d543:d1 qLam ((d521).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)) ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((((halfLeft).comp halfLeft).comp d322).comp d322))) (f:= ((d519).comp ((((halfLeft).comp halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N71.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N71.d349,Math.B699.N29.N71.d649,Math.B699.N29.N71.d347,Math.B699.N29.N71.seedCore,Math.B699.N29.N71.d336,Polynomial.comp_assoc] using Math.B699.N29.N71.d338)
    (by simpa only [Polynomial.comp_assoc] using d545)
theorem d541:d1 qLam ((d521).comp (((halfLeft).comp halfLeft).comp d322)) ((d519).comp (((halfLeft).comp halfLeft).comp d322)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (((halfLeft).comp halfLeft).comp d322))) (f:= ((d519).comp (((halfLeft).comp halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N70.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N70.d349,Math.B699.N29.N70.d649,Math.B699.N29.N70.d347,Math.B699.N29.N70.seedCore,Math.B699.N29.N70.d336,Polynomial.comp_assoc] using Math.B699.N29.N70.d338)
    (by simpa only [Polynomial.comp_assoc] using d543)
theorem d527:d1 qLam ((d521).comp ((halfLeft).comp halfLeft)) ((d519).comp ((halfLeft).comp halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp ((halfLeft).comp halfLeft))) (f:= ((d519).comp ((halfLeft).comp halfLeft)))
    (by simpa only [Math.B699.N29.N69.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N69.d349,Math.B699.N29.N69.d649,Math.B699.N29.N69.d347,Math.B699.N29.N69.seedCore,Math.B699.N29.N69.d336,Polynomial.comp_assoc] using Math.B699.N29.N69.d338)
    (by simpa only [Polynomial.comp_assoc] using d541)
theorem d525:d1 qLam ((d521).comp (halfLeft)) ((d519).comp (halfLeft)):= by
  exact d1.split (lam:= qLam) (w:= ((d521).comp (halfLeft))) (f:= ((d519).comp (halfLeft)))
    (by simpa only [Polynomial.comp_assoc] using d527)
    (by simpa only [Math.B699.N29.N77.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N77.d349,Math.B699.N29.N77.d649,Math.B699.N29.N77.d347,Math.B699.N29.N77.seedCore,Math.B699.N29.N77.d336,Polynomial.comp_assoc] using Math.B699.N29.N77.d338)
theorem d563:d1 qLam (d521) (d519):= by
  exact d1.split (lam:= qLam) (w:= (d521)) (f:= (d519))
    (by simpa only [Polynomial.comp_assoc] using d525)
    (by simpa only [Math.B699.N29.N78.lam,Math.B699.N29.N80.qLam,Math.B699.N29.N78.d349,Math.B699.N29.N78.d649,Math.B699.N29.N78.d347,Math.B699.N29.N78.seedCore,Math.B699.N29.N78.d336,Polynomial.comp_assoc] using Math.B699.N29.N78.d338)
theorem d582:d1 qLam (d521) (d519):= by
  exact d563
theorem d227:d1 eLam ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N13.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N13.d348,Math.B699.N29.N13.d648,Math.B699.N29.N13.d347,Math.B699.N29.N13.seedCore,Math.B699.N29.N13.d336,Polynomial.comp_assoc] using Math.B699.N29.N13.d337)
    (by simpa only [Math.B699.N29.N14.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N14.d348,Math.B699.N29.N14.d648,Math.B699.N29.N14.d347,Math.B699.N29.N14.seedCore,Math.B699.N29.N14.d336,Polynomial.comp_assoc] using Math.B699.N29.N14.d337)
theorem d225:d1 eLam ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N12.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N12.d348,Math.B699.N29.N12.d648,Math.B699.N29.N12.d347,Math.B699.N29.N12.seedCore,Math.B699.N29.N12.d336,Polynomial.comp_assoc] using Math.B699.N29.N12.d337)
    (by simpa only [Polynomial.comp_assoc] using d227)
theorem d223:d1 eLam ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N11.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N11.d348,Math.B699.N29.N11.d648,Math.B699.N29.N11.d347,Math.B699.N29.N11.seedCore,Math.B699.N29.N11.d336,Polynomial.comp_assoc] using Math.B699.N29.N11.d337)
    (by simpa only [Polynomial.comp_assoc] using d225)
theorem d221:d1 eLam ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N10.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N10.d348,Math.B699.N29.N10.d648,Math.B699.N29.N10.d347,Math.B699.N29.N10.seedCore,Math.B699.N29.N10.d336,Polynomial.comp_assoc] using Math.B699.N29.N10.d337)
    (by simpa only [Polynomial.comp_assoc] using d223)
theorem d219:d1 eLam ((d211).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N9.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N9.d348,Math.B699.N29.N9.d648,Math.B699.N29.N9.d347,Math.B699.N29.N9.seedCore,Math.B699.N29.N9.d336,Polynomial.comp_assoc] using Math.B699.N29.N9.d337)
    (by simpa only [Polynomial.comp_assoc] using d221)
theorem d217:d1 eLam ((d211).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N8.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N8.d348,Math.B699.N29.N8.d648,Math.B699.N29.N8.d347,Math.B699.N29.N8.seedCore,Math.B699.N29.N8.d336,Polynomial.comp_assoc] using Math.B699.N29.N8.d337)
    (by simpa only [Polynomial.comp_assoc] using d219)
theorem d215:d1 eLam ((d211).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d211).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N29.N7.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N7.d348,Math.B699.N29.N7.d648,Math.B699.N29.N7.d347,Math.B699.N29.N7.seedCore,Math.B699.N29.N7.d336,Polynomial.comp_assoc] using Math.B699.N29.N7.d337)
    (by simpa only [Polynomial.comp_assoc] using d217)
theorem d229:d1 eLam (d211) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d211)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d215)
    (by simpa only [Math.B699.N29.N15.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N15.d348,Math.B699.N29.N15.d648,Math.B699.N29.N15.d347,Math.B699.N29.N15.seedCore,Math.B699.N29.N15.d336,Polynomial.comp_assoc] using Math.B699.N29.N15.d337)
theorem d237:d1 eLam (d211) (d210):= by
  exact d229
theorem d228:d1 eLam ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N13.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N13.d349,Math.B699.N29.N13.d649,Math.B699.N29.N13.d347,Math.B699.N29.N13.seedCore,Math.B699.N29.N13.d336,Polynomial.comp_assoc] using Math.B699.N29.N13.d338)
    (by simpa only [Math.B699.N29.N14.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N14.d349,Math.B699.N29.N14.d649,Math.B699.N29.N14.d347,Math.B699.N29.N14.seedCore,Math.B699.N29.N14.d336,Polynomial.comp_assoc] using Math.B699.N29.N14.d338)
theorem d226:d1 eLam ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)) ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((((halfLeft).comp d322).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N12.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N12.d349,Math.B699.N29.N12.d649,Math.B699.N29.N12.d347,Math.B699.N29.N12.seedCore,Math.B699.N29.N12.d336,Polynomial.comp_assoc] using Math.B699.N29.N12.d338)
    (by simpa only [Polynomial.comp_assoc] using d228)
theorem d224:d1 eLam ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)) ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322))) (f:= ((d210).comp (((((halfLeft).comp d322).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N11.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N11.d349,Math.B699.N29.N11.d649,Math.B699.N29.N11.d347,Math.B699.N29.N11.seedCore,Math.B699.N29.N11.d336,Polynomial.comp_assoc] using Math.B699.N29.N11.d338)
    (by simpa only [Polynomial.comp_assoc] using d226)
theorem d222:d1 eLam ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322)) ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((((halfLeft).comp d322).comp d322).comp d322))) (f:= ((d210).comp ((((halfLeft).comp d322).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N10.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N10.d349,Math.B699.N29.N10.d649,Math.B699.N29.N10.d347,Math.B699.N29.N10.seedCore,Math.B699.N29.N10.d336,Polynomial.comp_assoc] using Math.B699.N29.N10.d338)
    (by simpa only [Polynomial.comp_assoc] using d224)
theorem d220:d1 eLam ((d212).comp (((halfLeft).comp d322).comp d322)) ((d210).comp (((halfLeft).comp d322).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (((halfLeft).comp d322).comp d322))) (f:= ((d210).comp (((halfLeft).comp d322).comp d322)))
    (by simpa only [Math.B699.N29.N9.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N9.d349,Math.B699.N29.N9.d649,Math.B699.N29.N9.d347,Math.B699.N29.N9.seedCore,Math.B699.N29.N9.d336,Polynomial.comp_assoc] using Math.B699.N29.N9.d338)
    (by simpa only [Polynomial.comp_assoc] using d222)
theorem d218:d1 eLam ((d212).comp ((halfLeft).comp d322)) ((d210).comp ((halfLeft).comp d322)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp ((halfLeft).comp d322))) (f:= ((d210).comp ((halfLeft).comp d322)))
    (by simpa only [Math.B699.N29.N8.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N8.d349,Math.B699.N29.N8.d649,Math.B699.N29.N8.d347,Math.B699.N29.N8.seedCore,Math.B699.N29.N8.d336,Polynomial.comp_assoc] using Math.B699.N29.N8.d338)
    (by simpa only [Polynomial.comp_assoc] using d220)
theorem d216:d1 eLam ((d212).comp (halfLeft)) ((d210).comp (halfLeft)):= by
  exact d1.split (lam:= eLam) (w:= ((d212).comp (halfLeft))) (f:= ((d210).comp (halfLeft)))
    (by simpa only [Math.B699.N29.N7.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N7.d349,Math.B699.N29.N7.d649,Math.B699.N29.N7.d347,Math.B699.N29.N7.seedCore,Math.B699.N29.N7.d336,Polynomial.comp_assoc] using Math.B699.N29.N7.d338)
    (by simpa only [Polynomial.comp_assoc] using d218)
theorem d230:d1 eLam (d212) (d210):= by
  exact d1.split (lam:= eLam) (w:= (d212)) (f:= (d210))
    (by simpa only [Polynomial.comp_assoc] using d216)
    (by simpa only [Math.B699.N29.N15.lam,Math.B699.N29.N80.eLam,Math.B699.N29.N15.d349,Math.B699.N29.N15.d649,Math.B699.N29.N15.d347,Math.B699.N29.N15.seedCore,Math.B699.N29.N15.d336,Polynomial.comp_assoc] using Math.B699.N29.N15.d338)
theorem d238:d1 eLam (d212) (d210):= by
  exact d230
end Math.B699.N29.Tree
namespace Math.B699.N28
open Math.B699.N31
open Math.B699.N65 Math.B699.N18
theorem d572:Math.B699.N29.N80.qLam = qLambda:= rfl
theorem d236:Math.B699.N29.N80.eLam = eLambda:= rfl
theorem d646:rowDelta false = 1:= rfl
theorem d647:rowDelta true = 0:= rfl
theorem d47 (row:Bool):
    d1 qLambda (qWeight 11 7 (rowDelta row) (1 / 50)) (qCore 11 7 (1 / 50)):= by
  cases row with
  | false =>
    simpa only [d646,d572,
      Math.B699.N29.N80.d521,
      Math.B699.N29.N80.d519,
      Math.B699.N29.N80.qSeedC,
      Math.B699.N29.N80.qSeedD,
      Math.B699.N29.N80.qSeedZ] using
        Math.B699.N29.Tree.d582
  | true =>
    simpa only [d647,d572,
      Math.B699.N29.N80.d520,
      Math.B699.N29.N80.d519,
      Math.B699.N29.N80.qSeedC,
      Math.B699.N29.N80.qSeedD,
      Math.B699.N29.N80.qSeedZ] using
        Math.B699.N29.Tree.d581
theorem d29 (row:Bool):
    d1 eLambda (eWeight 11 7 (rowDelta row) (1 / 50)) (eCore 11 7 (1 / 50)):= by
  cases row with
  | false =>
    simpa only [d646,d236,
      Math.B699.N29.N80.d212,
      Math.B699.N29.N80.d210,
      Math.B699.N29.N80.eSeedC,
      Math.B699.N29.N80.eSeedD,
      Math.B699.N29.N80.eSeedZ] using
        Math.B699.N29.Tree.d238
  | true =>
    simpa only [d647,d236,
      Math.B699.N29.N80.d211,
      Math.B699.N29.N80.d210,
      Math.B699.N29.N80.eSeedC,
      Math.B699.N29.N80.eSeedD,
      Math.B699.N29.N80.eSeedZ] using
        Math.B699.N29.Tree.d237
theorem d30
    (Y e f A C:ℕ) (hY:d289 ≤ Y) (hC:1 ≤ C)
    (hwindowP:Y ≤ 5 ^ e * A) (hwindowQ:Y ≤ 7 ^ f * C)
    (hupperQ:7 ^ f * C ≤ 2 * Y)
    (hgap:|(5:ℤ) ^ e * (A:ℤ) - (7:ℤ) ^ f * (C:ℤ)| ≤ 24):
    Y ^ 352 ≤ A ^ 1000 ∨ Y ^ 216 ≤ C ^ 1000:= by
  exact d298 d47 d29
    Y e f A C hY hC hwindowP hwindowQ hupperQ hgap
end Math.B699.N28
namespace Math.B699.N28
open Math.B699.N31
open N5.N44
open N5.N32
theorem d335 {n a b:ℕ} (ha:a < 11) (hb:b < 11):
    |((n - a:ℕ):ℤ) - ((n - b:ℕ):ℤ)| ≤ 10:= by
  apply abs_le.mpr
  constructor <;> omega
theorem d62 {n p:ℕ} (hn:20 ≤ n) (window:d2 n p):
    ceilHalf n ≤ p ^ ((n.choose 11).factorization p) * window.cofactor ∧
      p ^ ((n.choose 11).factorization p) * window.cofactor ≤ 2 * ceilHalf n:= by
  have hrepr:p ^ ((n.choose 11).factorization p) * window.cofactor = n - window.offset:= by
    simpa only [d472,Nat.mul_comm] using window.equation
  simpa only [← hrepr] using d713 hn window.offset_lt
theorem d135 {n:ℕ}
    (hn:20 ≤ n) (hY:d289 ≤ ceilHalf n)
    (wp:d2 n 5) (wq:d2 n 7):
    (d472 n 5) ^ 1000 * (ceilHalf n) ^ 352 ≤ n ^ 1000 ∨
      (d472 n 7) ^ 1000 * (ceilHalf n) ^ 216 ≤ n ^ 1000:= by
  have hpBounds:= d62 hn wp
  have hqBounds:= d62 hn wq
  have hpNat:(5:ℕ) ^ ((n.choose 11).factorization 5) * wp.cofactor = n - wp.offset:= by
    simpa only [d472,Nat.mul_comm] using wp.equation
  have hqNat:(7:ℕ) ^ ((n.choose 11).factorization 7) * wq.cofactor = n - wq.offset:= by
    simpa only [d472,Nat.mul_comm] using wq.equation
  have hpInt:(5:ℤ) ^ ((n.choose 11).factorization 5) * (wp.cofactor:ℤ) =
      ((n - wp.offset:ℕ):ℤ):= by exact_mod_cast hpNat
  have hqInt:(7:ℤ) ^ ((n.choose 11).factorization 7) * (wq.cofactor:ℤ) =
      ((n - wq.offset:ℕ):ℤ):= by exact_mod_cast hqNat
  have hgap:|(5:ℤ) ^ ((n.choose 11).factorization 5) * (wp.cofactor:ℤ) -
      (7:ℤ) ^ ((n.choose 11).factorization 7) * (wq.cofactor:ℤ)| ≤ 24:= by
    rw [hpInt,hqInt]
    exact le_trans (d335 wp.offset_lt wq.offset_lt)
      (by decide:(10:ℤ) ≤ 24)
  have hcof:= d30 (ceilHalf n)
    ((n.choose 11).factorization 5) ((n.choose 11).factorization 7)
    wp.cofactor wq.cofactor hY wq.cofactor_pos
    hpBounds.1 hqBounds.1 hqBounds.2 hgap
  rcases hcof with hP | hQ
  · exact Or.inl (d474 wp hP)
  · exact Or.inr (d474 wq hQ)
theorem d31 {n:ℕ} (hn:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 5) ^ 1000 * ((n + 1) / 2) ^ 352 ≤ n ^ 1000 ∨
      (d472 n 7) ^ 1000 * ((n + 1) / 2) ^ 216 ≤ n ^ 1000:= by
  have hlarge:20 ≤ n:=
    d693 (by decide:5 ≤ 15360) hn
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hlarge
  have hY:d289 ≤ ceilHalf n:= by
    have h:= d97 (n:= n) (k:= 15359)
    simp only [show 15359 + 1 = 15360 by decide] at h
    simpa only [d289] using h hn
  obtain ⟨wp⟩:= d475 (n:= n) (p:= 5) hn11 (by decide:Nat.Prime 5)
  obtain ⟨wq⟩:= d475 (n:= n) (p:= 7) hn11 (by decide:Nat.Prime 7)
  simpa only [ceilHalf] using d135 hlarge hY wp wq
end Math.B699.N28
namespace Math.B699.N37
open N4 N5.N44
open N5.N32
theorem d22 {n:ℕ} (hheight:(2:ℕ) ^ 15360 ≤ n):
    (d472 n 2 * d472 n 3 * d472 n 5 *
      d472 n 7) ^ 1000 * (ceilHalf n) ^ 640 ≤ n ^ 4000:= by
  have hn20:20 ≤ n:=
    d693 (by decide:5 ≤ 15360) hheight
  have hn11:11 ≤ n:= Nat.le_trans (by decide:11 ≤ 20) hn20
  have hn1:1 ≤ n:= Nat.le_trans (by decide:1 ≤ 20) hn20
  have hY:1 ≤ ceilHalf n:= d98 hn1
  have h2n:d472 n 2 ≤ n:= d40 hn11 (by decide)
  have h3n:d472 n 3 ≤ n:= d40 hn11 (by decide)
  have h5n:d472 n 5 ≤ n:= d40 hn11 (by decide)
  have h7n:d472 n 7 ≤ n:= d40 hn11 (by decide)
  have h25:= Math.B699.N49.d61
    (n:= n) hheight
  have h72:= Math.B699.N40.d56
    (n:= n) hheight
  have h32:= Math.B699.N45.d59
    (n:= n) hheight
  have h53:= N5.N33.d32
    (n:= n) hheight
  have h57:= Math.B699.N28.d31
    (n:= n) hheight
  exact Math.B699.N54.d327
    hY h2n h3n h5n h7n
    (by simpa only [ceilHalf] using h25)
    (by simpa only [ceilHalf] using h72)
    (by simpa only [ceilHalf] using h32)
    (by simpa only [ceilHalf] using h53)
    (by simpa only [ceilHalf] using h57)
theorem d57 {n:ℕ} (hheight:(2:ℕ) ^ 15360 ≤ n):
    (d661 n 11) ^ 1000 * (ceilHalf n) ^ 640 ≤ n ^ 4000:= by
  rw [d662 n]
  exact d22 hheight
end Math.B699.N37
namespace Math.B699.N54
open N4 N5
theorem d64 {n Y U C:ℕ}
    (hn:0 < n) (hnY:n ≤ 2 * Y)
    (hbase:n ^ 121 ≤ C * U ^ 11 * n ^ 84)
    (hproduct:U ^ 1000 * Y ^ 640 ≤ n ^ 4000):
    n ^ 40 ≤ C ^ 1000 * 2 ^ 7040:= by
  have hb:n ^ 121000 ≤ C ^ 1000 * U ^ 11000 * n ^ 84000:= by
    simpa only [mul_pow,← pow_mul] using Nat.pow_le_pow_left hbase 1000
  have hp:U ^ 11000 * Y ^ 7040 ≤ n ^ 44000:= by
    simpa only [mul_pow,← pow_mul] using Nat.pow_le_pow_left hproduct 11
  have hy:n ^ 7040 ≤ 2 ^ 7040 * Y ^ 7040:= by
    simpa only [mul_pow] using Nat.pow_le_pow_left hnY 7040
  have hcombined:n ^ 121000 * Y ^ 7040 ≤ C ^ 1000 * n ^ 128000:= by
    calc
      n ^ 121000 * Y ^ 7040 ≤
          (C ^ 1000 * U ^ 11000 * n ^ 84000) * Y ^ 7040:=
        Nat.mul_le_mul_right _ hb
      _ = (C ^ 1000 * n ^ 84000) * (U ^ 11000 * Y ^ 7040):= by ring
      _ ≤ (C ^ 1000 * n ^ 84000) * n ^ 44000:= Nat.mul_le_mul_left _ hp
      _ = C ^ 1000 * n ^ 128000:= by
        rw [mul_assoc,← pow_add]
  have hbig:n ^ 128040 ≤ (C ^ 1000 * 2 ^ 7040) * n ^ 128000:= by
    calc
      n ^ 128040 = n ^ 121000 * n ^ 7040:= by rw [← pow_add]
      _ ≤ n ^ 121000 * (2 ^ 7040 * Y ^ 7040):= Nat.mul_le_mul_left _ hy
      _ = 2 ^ 7040 * (n ^ 121000 * Y ^ 7040):= by ring
      _ ≤ 2 ^ 7040 * (C ^ 1000 * n ^ 128000):=
        Nat.mul_le_mul_left _ hcombined
      _ = (C ^ 1000 * 2 ^ 7040) * n ^ 128000:= by ring
  have hcancel:n ^ 40 * n ^ 128000 ≤ (C ^ 1000 * 2 ^ 7040) * n ^ 128000:= by
    simpa only [← pow_add] using hbig
  exact Nat.le_of_mul_le_mul_right hcancel (Nat.pow_pos hn)
theorem d326:
    ((2 * Nat.factorial 11) ^ 11) ^ 1000 * 2 ^ 7040 < (2:ℕ) ^ 304040:= by
  have hfactorial:2 * Nat.factorial 11 < (2:ℕ) ^ 27:= by decide
  have hp:(2 * Nat.factorial 11) ^ 11000 < ((2:ℕ) ^ 27) ^ 11000:=
    Nat.pow_lt_pow_left hfactorial (by decide:11000 ≠ 0)
  calc
    ((2 * Nat.factorial 11) ^ 11) ^ 1000 * 2 ^ 7040 =
        (2 * Nat.factorial 11) ^ 11000 * 2 ^ 7040:= by rw [← pow_mul]
    _ < ((2:ℕ) ^ 27) ^ 11000 * 2 ^ 7040:=
      Nat.mul_lt_mul_of_pos_right hp (Nat.pow_pos (by decide:0 < 2))
    _ = (2:ℕ) ^ (27 * 11000 + 7040):= by rw [← pow_mul,← pow_add]
    _ = (2:ℕ) ^ 304040:= by rfl
theorem d328 {n j Y:ℕ}
    (hheight:(2:ℕ) ^ 15360 ≤ n) (hij:11 < j) (hjn:j ≤ n / 2)
    (hnY:n ≤ 2 * Y)
    (hproduct:(d661 n 11) ^ 1000 * Y ^ 640 ≤ n ^ 4000)
    (hno:¬ Common n 11 j):False:= by
  have hn:0 < n:= (Nat.pow_pos (by decide:0 < 2)).trans_le hheight
  have hsmall:110 ≤ (2:ℕ) ^ 7:= by decide
  have hpow:(2:ℕ) ^ 7 ≤ 2 ^ 15360:=
    pow_le_pow_right' (by decide:1 ≤ (2:ℕ)) (by decide:7 ≤ 15360)
  have hlarge:11 * (11 - 1) ≤ n:= hsmall.trans (hpow.trans hheight)
  have hd:d708 11 3 7 = 84:= by decide
  have hcounter:d707 11 3 7 * n ^ 121 ≤
      (2 * Nat.factorial 11) ^ 11 * (d661 n 11) ^ 11 * n ^ 84:= by
    have h:= d395 (i:= 11) (r:= 3) (s:= 7)
      (by decide) hij hjn (by decide) hlarge hno
    simpa only [hd] using h
  have hK:1 ≤ d707 11 3 7:= d711 11 3 7
  have hbase:n ^ 121 ≤
      (2 * Nat.factorial 11) ^ 11 * (d661 n 11) ^ 11 * n ^ 84:= by
    calc
      n ^ 121 = 1 * n ^ 121:= by ring
      _ ≤ d707 11 3 7 * n ^ 121:= Nat.mul_le_mul_right _ hK
      _ ≤ (2 * Nat.factorial 11) ^ 11 * (d661 n 11) ^ 11 * n ^ 84:= hcounter
  have hbound:n ^ 40 ≤ ((2 * Nat.factorial 11) ^ 11) ^ 1000 * 2 ^ 7040:=
    d64 (U:= d661 n 11)
      (C:= (2 * Nat.factorial 11) ^ 11) hn hnY hbase hproduct
  have hupper:n ^ 40 < (2:ℕ) ^ 304040:= hbound.trans_lt d326
  have hlower:(2:ℕ) ^ 614400 ≤ n ^ 40:= by
    simpa only [← pow_mul] using Nat.pow_le_pow_left hheight 40
  have horder:(2:ℕ) ^ 304040 ≤ 2 ^ 614400:=
    pow_le_pow_right' (by decide:1 ≤ (2:ℕ)) (by decide:304040 ≤ 614400)
  exact (not_lt_of_ge (horder.trans hlower)) hupper
end Math.B699.N54
namespace Math.B699.N37
open N4 N5.N32
theorem d34 {n j:ℕ}
    (hij:11 < j) (hjn:j ≤ n / 2) (hno:¬ Common n 11 j):
    n < (2:ℕ) ^ 15360:= by
  by_contra hnot
  have hheight:(2:ℕ) ^ 15360 ≤ n:= Nat.le_of_not_gt hnot
  exact Math.B699.N54.d328
    (n:= n) (j:= j) (Y:= ceilHalf n)
    hheight hij hjn (d393 n)
    (d57 hheight) hno
end Math.B699.N37
namespace Math.B699.N38
open N4
theorem d134 {n j:ℕ}
    (hn:(2:ℕ) ^ 15360 ≤ n) (hij:11 < j) (hjn:j ≤ n / 2):Common n 11 j:= by
  classical
  by_contra hno
  exact Nat.not_le_of_gt (Math.B699.N37.d34 hij hjn hno) hn
end Math.B699.N38
namespace Math.B699.N38
open N4
end Math.B699.N38
end Contribution.B699I11Above
