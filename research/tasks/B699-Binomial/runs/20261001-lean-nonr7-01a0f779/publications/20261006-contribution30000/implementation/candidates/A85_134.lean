import Lean.Elab.Tactic.Omega
import Mathlib.Algebra.BigOperators.Associated
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.BigOperators.Ring.Nat
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Data.Finset.Max
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Range
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Choose.Factorization
import Mathlib.Data.Nat.Dist
import Mathlib.Data.Nat.Factorial.BigOperators
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.GCD.BigOperators
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.Data.Nat.Prime.Factorial
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Data.Int.GCD
namespace Contribution.B699A85_134
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option Elab.async false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000
set_option exponentiation.threshold 1000000
namespace B699
theorem d177 {n k p e:ℕ}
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
theorem d76 {n i j p ei ej:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (hjn:j ≤ n)
    (hei:1 ≤ ei) (hej:1 ≤ ej)
    (hmi:n % p ^ ei < i % p ^ ei)
    (hmj:n % p ^ ej < j % p ^ ej):Common n i j:= by
  exact ⟨p,hp,hpi,Nat.dvd_gcd
    (B699.d177 hp hin hei hmi)
    (B699.d177 hp hjn hej hmj)⟩
theorem d79 {n i j p:ℕ}
    (_hi:1 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hp:p.Prime) (hlo:n - i < p) (hpn:p ≤ n):Common n i j:= by
  have hi:i ≤ n:= by omega
  have hj:j ≤ n:= by omega
  have hip:i < p:= by omega
  have hjp:j < p:= by omega
  have hn2:n < 2 * p:= by omega
  have hnmod:n % p = n - p:= by
    rw [Nat.mod_eq_sub_mod hpn,Nat.mod_eq_of_lt (by omega)]
  apply d76 hp hip.le hi hj (ei:= 1) (ej:= 1) (by decide) (by decide)
  · simpa [hnmod,Nat.mod_eq_of_lt hip] using (show n - p < i by omega)
  · simpa [hnmod,Nat.mod_eq_of_lt hjp] using (show n - p < j by omega)
end N4
namespace N3
def d176 (threshold a:ℕ):ℕ:=
  (a.primeFactors.filter (fun p ↦ threshold ≤ p)).prod (fun p ↦ p ^ a.factorization p)
end N3
namespace N4
theorem d182 {n i p e:ℕ}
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
theorem d88 {N k t Q:ℕ}
    (hk:k ≤ N) (hlo:N - k < t) (hhi:t ≤ N) (hQt:Q ∣ t):
    Q ∣ N.descFactorial k:= by
  rw [Nat.descFactorial_eq_prod_range]
  have hmem:N - t ∈ Finset.range k:= Finset.mem_range.mpr (by omega)
  have hd:= Finset.dvd_prod_of_mem (fun r:ℕ ↦ N - r) hmem
  have heq:N - (N - t) = t:= by omega
  rw [heq] at hd
  exact hQt.trans hd
theorem d180 (s:Finset ℕ) (f:ℕ → ℕ) (B:ℕ):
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
def d13 (n i j:ℕ):ℕ:=
  ((n.choose i).primeFactors.filter (fun p ↦ i ≤ p ∧ ¬ p ∣ n.choose j)).prod
    (fun p ↦ p ^ (n.choose i).factorization p)
theorem d14 {n i j:ℕ}
    (hno:¬ Common n i j):
    d13 n i j = N3.d176 i (n.choose i):= by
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
  unfold d13 N3.d176
  rw [hsets]
end N4
namespace N4
def d388 (i:ℕ):ℕ:= ((Finset.range i).filter Nat.Prime).card
def d389 (n i:ℕ):ℕ:=
  ((n.choose i).primeFactors.filter (fun p ↦ p < i)).prod
    (fun p ↦ p ^ (n.choose i).factorization p)
theorem d391 {n i:ℕ} (hin:i ≤ n):
    d389 n i * N3.d176 i (n.choose i) = n.choose i:= by
  classical
  unfold d389 N3.d176
  calc
    _ = (n.choose i).primeFactors.prod (fun p ↦ p ^ (n.choose i).factorization p):= by
      simpa only [Nat.not_lt] using Finset.prod_filter_mul_prod_filter_not
        (n.choose i).primeFactors (fun p ↦ p < i)
        (fun p ↦ p ^ (n.choose i).factorization p)
    _ = n.choose i:=
      (Nat.prod_primeFactors_pow_factorization (Nat.ne_of_gt (Nat.choose_pos hin))).symm
theorem d390 {n i:ℕ} (hn:0 < n):
    d389 n i ≤ n ^ d388 i:= by
  classical
  let S:= (n.choose i).primeFactors.filter (fun p ↦ p < i)
  have hsub:S ⊆ (Finset.range i).filter Nat.Prime:= by
    intro p hp
    obtain ⟨hmem,hpi⟩:= Finset.mem_filter.mp hp
    exact Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hpi,
      Nat.prime_of_mem_primeFactors hmem⟩
  have hprod:S.prod (fun p ↦ p ^ (n.choose i).factorization p) ≤ n ^ S.card:=
    Finset.prod_le_pow_card S _ n (fun _ _ ↦ Nat.pow_factorization_choose_le hn)
  exact hprod.trans (pow_le_pow_right' (by omega:1 ≤ n) (Finset.card_le_card hsub))
end N4
namespace N5
open N4
def d19 (N s:ℕ):ℕ:=
  ∏ h ∈ Finset.Icc 1 s,N.choose h
def d111 (n i r:ℕ):ℕ:=
  ∏ h ∈ Finset.Icc 1 (i - r - 1),(n - i + h).choose h
def d396 (n i j r s:ℕ):ℕ:=
  d19 j s * d19 (n - j) s * d111 n i r
theorem d394 {j k Q:ℕ} (hQ:0 < Q)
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
theorem d183 {n i j p e:ℕ}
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
  have ha:a < i:= d182 hp hpi (by omega) he heval
  have hb:b ≤ a:= by
    by_contra h
    apply havoid
    apply B699.d177 hp (by omega)
      (by omega:1 ≤ e + if p = i then 1 else 0)
    change a < b
    omega
  have hsum:b + c = a:= by
    have hn:j + (n - j) = n:= by omega
    simpa only [hn] using d394 (j:= j) (k:= n - j) hQ
      (by simpa only [hn] using hb)
  have hpow:p ^ e ∣ Q:= Nat.pow_dvd_pow p (by omega)
  have hd:∀ N:ℕ,Q ∣ N - N % Q:= by
    intro N
    refine ⟨N / Q,?_⟩
    have hm:= Nat.mod_add_div N Q
    omega
  exact ⟨a,b,c,ha,hsum,hpow.trans (hd n),hpow.trans (hd j),
    hpow.trans (hd (n - j))⟩
theorem d179 {N h b p e:ℕ}
    (hp:p.Prime) (hhp:h < p) (hhN:h ≤ N)
    (hbh:b < h) (hdiv:p ^ e ∣ N - b):
    p ^ e ∣ N.choose h:= by
  have hd:p ^ e ∣ N.descFactorial h:=
    d88 hhN (by omega) (Nat.sub_le N b) hdiv
  rw [Nat.descFactorial_eq_factorial_mul_choose] at hd
  exact ((hp.coprime_factorial_of_lt hhp).pow_left e).dvd_of_dvd_mul_left hd
theorem d178 {N i s b p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hsi:s < i) (hiN:i ≤ N)
    (hdiv:p ^ e ∣ N - b):
    p ^ (e * (s - b)) ∣ d19 N s:= by
  have hlocal:∀ h ∈ Finset.Icc (b + 1) s,p ^ e ∣ N.choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    exact d179 hp (by omega) (by omega) (by omega) hdiv
  have hd:= Finset.prod_dvd_prod_of_dvd (s:= Finset.Icc (b + 1) s)
    (fun _ ↦ p ^ e) (fun h ↦ N.choose h) hlocal
  have hsub:Finset.Icc (b + 1) s ⊆ Finset.Icc 1 s:= by
    intro h hh
    simp only [Finset.mem_Icc] at hh ⊢
    omega
  have hd2:= hd.trans (Finset.prod_dvd_prod_of_subset _ _ _ hsub)
  simpa only [Finset.prod_const,Nat.card_Icc,Nat.add_sub_add_right,← pow_mul,
    d19] using hd2
theorem d181 {n i r a p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (ha:a < i)
    (hdiv:p ^ e ∣ n - a):
    p ^ (e * (a - r)) ∣ d111 n i r:= by
  have hlocal:∀ h ∈ Finset.Icc (i - a) (i - r - 1),
      p ^ e ∣ (n - i + h).choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    have hhN:h ≤ n - i + h:= by omega
    have hd:p ^ e ∣ (n - i + h).descFactorial h:=
      d88 hhN (by omega) (by omega) hdiv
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
  simpa only [Finset.prod_const,hcard,← pow_mul,d111] using hd2
theorem d398 (a b c r s:ℕ) (hsplit:b + c = a):
    2 * s - r ≤ (s - b) + (s - c) + (a - r):= by
  omega
theorem d184 {n i j r s p e:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hsi:s < i) (hp:p.Prime) (hpi:i ≤ p) (he:0 < e)
    (heval:e ≤ (n.choose i).factorization p)
    (havoid:¬ p ∣ n.choose j):
    p ^ (e * (2 * s - r)) ∣ d396 n i j r s:= by
  obtain ⟨a,b,c,ha,hsum,hn,hj,hk⟩:=
    d183 hi hij hjn hp hpi he heval havoid
  have hleft:= d178 hp hpi hsi (by omega:i ≤ j) hj
  have hright:= d178 hp hpi hsi (by omega:i ≤ n - j) hk
  have hmother:= d181 (r:= r) hp hpi (by omega:i ≤ n) ha hn
  have hmul:= Nat.mul_dvd_mul (Nat.mul_dvd_mul hleft hright) hmother
  have hcover:= d398 a b c r s hsum
  have hexp:e * (2 * s - r) ≤ e * (s - b) + e * (s - c) + e * (a - r):= by
    simpa only [Nat.mul_add] using Nat.mul_le_mul_left e hcover
  have hpow:= Nat.pow_dvd_pow p hexp
  apply hpow.trans
  simpa only [pow_add,d396] using hmul
theorem d11 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i):
    d13 n i j ^ (2 * s - r) ∣ d396 n i j r s:= by
  classical
  unfold d13
  rw [← Finset.prod_pow]
  simp_rw [← pow_mul]
  apply d180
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
    exact d184 hi hij hjn hsi hprime hpi he le_rfl havoid
theorem d12 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    N3.d176 i (n.choose i) ^ (2 * s - r) ∣
      d396 n i j r s:= by
  rw [← d14 hno]
  exact d11 hi hij hjn hsi
theorem d20 {N i s:ℕ} (hsi:s < i) (hiN:i ≤ N):
    0 < d19 N s:= by
  unfold d19
  apply Finset.prod_pos
  intro h hh
  have:= (Finset.mem_Icc.mp hh).2
  exact Nat.choose_pos (by omega)
theorem d112 {n i r:ℕ} (hin:i ≤ n):
    0 < d111 n i r:= by
  unfold d111
  apply Finset.prod_pos
  intro h _
  exact Nat.choose_pos (by omega)
end N5
namespace N5
open N4
def d404 (s:ℕ):ℕ:= ∑ h ∈ Finset.Icc 1 s,h
def d403 (s:ℕ):ℕ:= ∏ h ∈ Finset.Icc 1 s,h.factorial
def d402 (i r s:ℕ):ℕ:=
  2 * d404 s + d404 (i - r - 1)
def d401 (i r s:ℕ):ℕ:=
  2 ^ (2 * d404 s) * (d403 s) ^ 2 *
    d403 (i - r - 1)
theorem d21 (N s:ℕ):
    d403 s * d19 N s ≤ N ^ d404 s:= by
  unfold d403 d19
  calc
    _ = ∏ h ∈ Finset.Icc 1 s,h.factorial * N.choose h:=
      (Finset.prod_mul_distrib).symm
    _ ≤ ∏ h ∈ Finset.Icc 1 s,N ^ h:= by
      apply Finset.prod_le_prod (fun _ _ ↦ Nat.zero_le _)
      intro h _
      rw [← Nat.descFactorial_eq_factorial_mul_choose]
      exact Nat.descFactorial_le_pow N h
    _ = _:= by rw [Finset.prod_pow_eq_pow_sum]; rfl
theorem d113 {n i r:ℕ} (hin:i ≤ n):
    d403 (i - r - 1) * d111 n i r ≤
      n ^ d404 (i - r - 1):= by
  unfold d403 d111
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
theorem d99 (j k:ℕ):
    4 * (j * k) ≤ (j + k) ^ 2:= by
  rcases le_total j k with h | h
  · have he:k = j + (k - j):= by omega
    rw [he]
    nlinarith
  · have he:j = k + (j - k):= by omega
    rw [he]
    nlinarith
theorem d397 {n i j r s:ℕ}
    (hin:i ≤ n) (hjn:j ≤ n):
    d401 i r s * d396 n i j r s ≤
      n ^ d402 i r s:= by
  let T:= d404 s
  let L:= i - r - 1
  let B:= d403 s
  have hx:= d21 j s
  have hy:= d21 (n - j) s
  have hc:B ^ 2 * (d19 j s * d19 (n - j) s) ≤
      (j * (n - j)) ^ T:= by
    calc
      _ = (B * d19 j s) * (B * d19 (n - j) s):= by ring
      _ ≤ j ^ T * (n - j) ^ T:= Nat.mul_le_mul hx hy
      _ = _:= (mul_pow _ _ _).symm
  have hjk:4 * (j * (n - j)) ≤ n ^ 2:= by
    have hn:j + (n - j) = n:= by omega
    simpa only [hn] using d99 j (n - j)
  have hchildren:
      2 ^ (2 * T) * (B ^ 2 * (d19 j s * d19 (n - j) s)) ≤
        n ^ (2 * T):= by
    calc
      _ ≤ 2 ^ (2 * T) * (j * (n - j)) ^ T:= Nat.mul_le_mul_left _ hc
      _ = (4 * (j * (n - j))) ^ T:= by
        rw [show (4:ℕ) = 2 ^ 2 by decide]
        simp only [mul_pow,pow_mul]
      _ ≤ (n ^ 2) ^ T:= Nat.pow_le_pow_left hjk T
      _ = _:= by rw [← pow_mul]
  have hm:= d113 (r:= r) hin
  calc
    d401 i r s * d396 n i j r s =
        (2 ^ (2 * T) * (B ^ 2 * (d19 j s * d19 (n - j) s))) *
          (d403 L * d111 n i r):= by
      unfold d401 d396
      dsimp only [T,B,L]
      ring
    _ ≤ n ^ (2 * T) * n ^ d404 L:= Nat.mul_le_mul hchildren hm
    _ = n ^ d402 i r s:= by
      rw [← pow_add]
      rfl
theorem d117 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    d401 i r s * N3.d176 i (n.choose i) ^ (2 * s - r) ≤
      n ^ d402 i r s:= by
  have hZ:0 < d396 n i j r s:= by
    unfold d396
    exact Nat.mul_pos (Nat.mul_pos
      (d20 hsi (by omega:i ≤ j))
      (d20 hsi (by omega:i ≤ n - j)))
      (d112 (by omega:i ≤ n))
  have hv:= Nat.le_of_dvd hZ
    (d12 hi hij hjn hsi hno)
  exact (Nat.mul_le_mul_left (d401 i r s) hv).trans
    (d397 (by omega) (by omega))
theorem d78 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hcompare:n ^ d402 i r s <
      d401 i r s * N3.d176 i (n.choose i) ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  by_contra hno
  exact (Nat.not_le_of_gt hcompare) (d117 hi hij hjn hsi hno)
end N5
namespace N6
lemma d395 {N r:ℕ} (hr:r ≤ N + 1):
    (N + 1) ^ r * (N + 1 - r) ≤ N ^ r * (N + 1):= by
  induction r with
  | zero => simp
  | succ r ih =>
      have hr':r ≤ N + 1:= by omega
      have ih':= ih hr'
      have hsub:N + 1 - (r + 1) = N - r:= by omega
      have hsub2:N + 1 - r = N - r + 1:= by omega
      have hmul_step:(N + 1) * (N - r) ≤ N * (N + 1 - r):= by
        rw [hsub2,Nat.mul_add,Nat.mul_one,Nat.succ_mul]
        exact Nat.add_le_add_left (Nat.sub_le N r) (N * (N - r))
      calc
        (N + 1) ^ (r + 1) * (N + 1 - (r + 1))
            = (N + 1) ^ r * ((N + 1) * (N - r)):= by
              rw [pow_succ,hsub]
              ring
        _ ≤ (N + 1) ^ r * (N * (N + 1 - r)):=
              Nat.mul_le_mul_left _ hmul_step
        _ = ((N + 1) ^ r * (N + 1 - r)) * N:= by ring
        _ ≤ (N ^ r * (N + 1)) * N:= Nat.mul_le_mul_right _ ih'
        _ = N ^ (r + 1) * (N + 1):= by
              rw [pow_succ]
              ring
theorem d22 {n i j:ℕ} (hij:i ≤ j) (hjn:j ≤ n):
    n ^ i * j.choose i ≤ j ^ i * n.choose i:= by
  refine Nat.le_induction (m:= j)
    (P:= fun N _ ↦ N ^ i * j.choose i ≤ j ^ i * N.choose i) ?_ ?_ n hjn
  · exact le_rfl
  · intro N hjN ih
    have hsub_pos:0 < N + 1 - i:= by omega
    refine Nat.le_of_mul_le_mul_right ?_ hsub_pos
    calc
      (N + 1) ^ i * j.choose i * (N + 1 - i) =
          ((N + 1) ^ i * (N + 1 - i)) * j.choose i:= by ring
      _ ≤ (N ^ i * (N + 1)) * j.choose i:=
        Nat.mul_le_mul_right _ (d395 (by omega))
      _ = (N ^ i * j.choose i) * (N + 1):= by ring
      _ ≤ (j ^ i * N.choose i) * (N + 1):= Nat.mul_le_mul_right _ ih
      _ = j ^ i * (N.choose i * (N + 1)):= by ring
      _ = j ^ i * ((N + 1).choose i * (N + 1 - i)):= by
        rw [Nat.choose_mul_succ_eq]
      _ = (j ^ i * (N + 1).choose i) * (N + 1 - i):= by ring
end N6
namespace N5
open N4
def d106 (i r s:ℕ):ℕ:=
  d388 i * (2 * s - r) + d402 i r s
theorem d116 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    d401 i r s * (n.choose i) ^ (2 * s - r) ≤
      n ^ d106 i r s:= by
  have hn:0 < n:= by omega
  have hu:= d390 (i:= i) hn
  have hv:= d117 (r:= r) hi hij hjn hsi hno
  calc
    _ = d401 i r s *
        (d389 n i * N3.d176 i (n.choose i)) ^
          (2 * s - r):= by
      rw [d391 (by omega:i ≤ n)]
    _ = (d389 n i) ^ (2 * s - r) *
        (d401 i r s *
          N3.d176 i (n.choose i) ^ (2 * s - r)):= by
      rw [mul_pow]
      ring
    _ ≤ (n ^ d388 i) ^ (2 * s - r) * n ^ d402 i r s:=
      Nat.mul_le_mul (Nat.pow_le_pow_left hu _) hv
    _ = _:= by rw [← pow_mul,← pow_add]; rfl
theorem d173 {N n a b:ℕ} (hNn:N ≤ n) (hab:a ≤ b):
    N ^ b * n ^ a ≤ n ^ b * N ^ a:= by
  have hN:N ^ b = N ^ a * N ^ (b - a):= by
    rw [← pow_add,Nat.add_sub_of_le hab]
  have hn:n ^ b = n ^ a * n ^ (b - a):= by
    rw [← pow_add,Nat.add_sub_of_le hab]
  calc
    _ = N ^ (b - a) * (N ^ a * n ^ a):= by rw [hN]; ring
    _ ≤ n ^ (b - a) * (N ^ a * n ^ a):=
      Nat.mul_le_mul_right _ (Nat.pow_le_pow_left hNn _)
    _ = _:= by rw [hn]; ring
theorem d74 {N n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hiN:i ≤ N) (hNn:N ≤ n)
    (hdegree:d106 i r s ≤ i * (2 * s - r))
    (hcertificate:i.factorial ^ (2 * s - r) * N ^ d106 i r s <
      d401 i r s * (N.descFactorial i) ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  have hpoint:N ^ d106 i r s <
      d401 i r s * (N.choose i) ^ (2 * s - r):= by
    by_contra h
    have hle:d401 i r s * (N.choose i) ^ (2 * s - r) ≤
        N ^ d106 i r s:= by omega
    have hm:= Nat.mul_le_mul_left (i.factorial ^ (2 * s - r)) hle
    apply (Nat.not_le_of_gt hcertificate)
    simpa only [Nat.descFactorial_eq_factorial_mul_choose,mul_pow,
      Nat.mul_assoc,Nat.mul_left_comm,Nat.mul_comm] using hm
  by_contra hno
  have hn:0 < n:= by omega
  have hsize:= d116 (r:= r) hi hij hjn hsi hno
  have hr:= Nat.pow_le_pow_left
    (N6.d22 (n:= n) hiN hNn) (2 * s - r)
  have hratio:n ^ (i * (2 * s - r)) * (N.choose i) ^ (2 * s - r) ≤
      N ^ (i * (2 * s - r)) * (n.choose i) ^ (2 * s - r):= by
    simpa only [mul_pow,← pow_mul] using hr
  have hbound:
      n ^ (i * (2 * s - r)) *
          (d401 i r s * (N.choose i) ^ (2 * s - r)) ≤
        n ^ (i * (2 * s - r)) * N ^ d106 i r s:= by
    calc
      _ = d401 i r s *
          (n ^ (i * (2 * s - r)) * (N.choose i) ^ (2 * s - r)):= by ring
      _ ≤ d401 i r s *
          (N ^ (i * (2 * s - r)) * (n.choose i) ^ (2 * s - r)):=
        Nat.mul_le_mul_left _ hratio
      _ = N ^ (i * (2 * s - r)) *
          (d401 i r s * (n.choose i) ^ (2 * s - r)):= by ring
      _ ≤ N ^ (i * (2 * s - r)) * n ^ d106 i r s:=
        Nat.mul_le_mul_left _ hsize
      _ ≤ _:= d173 hNn hdegree
  have hstrict:= Nat.mul_lt_mul_of_pos_left hpoint
    (Nat.pow_pos hn:0 < n ^ (i * (2 * s - r)))
  exact (Nat.not_le_of_gt hstrict) hbound
end N5
namespace N5
structure d5 where
  i:ℕ
  r:ℕ
  s:ℕ
  n0Power10:ℕ
deriving Repr,DecidableEq
def d103:List d5:= [
  { i:= 29,r:= 9,s:= 19,n0Power10:= 37 },
  { i:= 35,r:= 11,s:= 23,n0Power10:= 49 },
  { i:= 36,r:= 11,s:= 24,n0Power10:= 26 },
  { i:= 37,r:= 12,s:= 25,n0Power10:= 18 },
  { i:= 38,r:= 12,s:= 25,n0Power10:= 54 },
  { i:= 39,r:= 12,s:= 26,n0Power10:= 29 },
  { i:= 40,r:= 13,s:= 27,n0Power10:= 20 },
  { i:= 41,r:= 13,s:= 28,n0Power10:= 16 },
  { i:= 42,r:= 13,s:= 28,n0Power10:= 31 },
  { i:= 43,r:= 14,s:= 29,n0Power10:= 22 },
  { i:= 44,r:= 14,s:= 29,n0Power10:= 66 },
  { i:= 45,r:= 14,s:= 30,n0Power10:= 34 },
  { i:= 46,r:= 15,s:= 31,n0Power10:= 24 },
  { i:= 47,r:= 15,s:= 32,n0Power10:= 19 },
  { i:= 48,r:= 15,s:= 32,n0Power10:= 37 },
  { i:= 49,r:= 16,s:= 33,n0Power10:= 26 },
  { i:= 50,r:= 16,s:= 34,n0Power10:= 20 },
  { i:= 51,r:= 16,s:= 35,n0Power10:= 17 },
  { i:= 52,r:= 17,s:= 35,n0Power10:= 14 },
  { i:= 53,r:= 17,s:= 36,n0Power10:= 13 },
  { i:= 54,r:= 17,s:= 37,n0Power10:= 18 },
  { i:= 55,r:= 18,s:= 37,n0Power10:= 15 },
  { i:= 56,r:= 18,s:= 38,n0Power10:= 13 },
  { i:= 57,r:= 18,s:= 39,n0Power10:= 12 },
  { i:= 58,r:= 19,s:= 40,n0Power10:= 11 },
  { i:= 59,r:= 19,s:= 41,n0Power10:= 10 },
  { i:= 60,r:= 19,s:= 41,n0Power10:= 13 },
  { i:= 61,r:= 20,s:= 42,n0Power10:= 12 },
  { i:= 62,r:= 20,s:= 42,n0Power10:= 15 },
  { i:= 63,r:= 20,s:= 43,n0Power10:= 14 },
  { i:= 64,r:= 21,s:= 44,n0Power10:= 12 },
  { i:= 65,r:= 21,s:= 45,n0Power10:= 11 },
  { i:= 66,r:= 21,s:= 45,n0Power10:= 11 },
  { i:= 67,r:= 22,s:= 46,n0Power10:= 10 },
  { i:= 68,r:= 22,s:= 47,n0Power10:= 12 },
  { i:= 69,r:= 22,s:= 47,n0Power10:= 11 },
  { i:= 70,r:= 23,s:= 48,n0Power10:= 11 },
  { i:= 71,r:= 23,s:= 49,n0Power10:= 10 },
  { i:= 72,r:= 23,s:= 49,n0Power10:= 12 },
  { i:= 73,r:= 24,s:= 50,n0Power10:= 11 },
  { i:= 74,r:= 24,s:= 51,n0Power10:= 13 },
  { i:= 75,r:= 24,s:= 51,n0Power10:= 13 },
  { i:= 76,r:= 25,s:= 52,n0Power10:= 12 },
  { i:= 77,r:= 25,s:= 53,n0Power10:= 11 },
  { i:= 78,r:= 25,s:= 54,n0Power10:= 10 },
  { i:= 79,r:= 26,s:= 55,n0Power10:= 10 },
  { i:= 80,r:= 26,s:= 55,n0Power10:= 12 },
  { i:= 81,r:= 26,s:= 56,n0Power10:= 11 },
  { i:= 82,r:= 27,s:= 57,n0Power10:= 10 },
  { i:= 83,r:= 27,s:= 57,n0Power10:= 10 },
  { i:= 84,r:= 27,s:= 58,n0Power10:= 11 },
  { i:= 85,r:= 28,s:= 59,n0Power10:= 11 },
  { i:= 86,r:= 28,s:= 59,n0Power10:= 10 },
  { i:= 87,r:= 28,s:= 60,n0Power10:= 10 },
  { i:= 88,r:= 29,s:= 61,n0Power10:= 9 },
  { i:= 89,r:= 29,s:= 62,n0Power10:= 9 },
  { i:= 90,r:= 29,s:= 62,n0Power10:= 10 },
  { i:= 91,r:= 30,s:= 63,n0Power10:= 10 },
  { i:= 92,r:= 30,s:= 64,n0Power10:= 9 },
  { i:= 93,r:= 30,s:= 65,n0Power10:= 9 },
  { i:= 94,r:= 31,s:= 65,n0Power10:= 9 },
  { i:= 95,r:= 31,s:= 66,n0Power10:= 9 },
  { i:= 96,r:= 31,s:= 67,n0Power10:= 8 },
  { i:= 97,r:= 32,s:= 68,n0Power10:= 8 },
  { i:= 98,r:= 32,s:= 68,n0Power10:= 9 },
  { i:= 99,r:= 32,s:= 69,n0Power10:= 9 },
  { i:= 100,r:= 33,s:= 70,n0Power10:= 8 },
  { i:= 101,r:= 33,s:= 71,n0Power10:= 8 },
  { i:= 102,r:= 33,s:= 71,n0Power10:= 9 },
  { i:= 103,r:= 34,s:= 72,n0Power10:= 9 },
  { i:= 104,r:= 34,s:= 72,n0Power10:= 10 },
  { i:= 105,r:= 34,s:= 73,n0Power10:= 9 },
  { i:= 106,r:= 35,s:= 74,n0Power10:= 9 },
  { i:= 107,r:= 35,s:= 75,n0Power10:= 9 },
  { i:= 108,r:= 35,s:= 75,n0Power10:= 10 },
  { i:= 109,r:= 36,s:= 76,n0Power10:= 9 },
  { i:= 110,r:= 36,s:= 76,n0Power10:= 10 },
  { i:= 111,r:= 36,s:= 77,n0Power10:= 10 },
  { i:= 112,r:= 37,s:= 78,n0Power10:= 10 },
  { i:= 113,r:= 37,s:= 79,n0Power10:= 9 },
  { i:= 114,r:= 37,s:= 79,n0Power10:= 10 },
  { i:= 115,r:= 38,s:= 80,n0Power10:= 10 },
  { i:= 116,r:= 38,s:= 81,n0Power10:= 10 },
  { i:= 117,r:= 38,s:= 81,n0Power10:= 9 },
  { i:= 118,r:= 39,s:= 82,n0Power10:= 9 },
  { i:= 119,r:= 39,s:= 83,n0Power10:= 9 },
  { i:= 120,r:= 39,s:= 84,n0Power10:= 9 },
  { i:= 121,r:= 40,s:= 85,n0Power10:= 8 },
  { i:= 122,r:= 40,s:= 86,n0Power10:= 8 },
  { i:= 123,r:= 40,s:= 86,n0Power10:= 8 },
  { i:= 124,r:= 41,s:= 87,n0Power10:= 8 },
  { i:= 125,r:= 41,s:= 88,n0Power10:= 8 },
  { i:= 126,r:= 41,s:= 89,n0Power10:= 8 },
  { i:= 127,r:= 42,s:= 90,n0Power10:= 8 },
  { i:= 128,r:= 42,s:= 90,n0Power10:= 8 },
  { i:= 129,r:= 42,s:= 91,n0Power10:= 8 },
  { i:= 130,r:= 43,s:= 92,n0Power10:= 8 },
  { i:= 131,r:= 43,s:= 92,n0Power10:= 8 },
  { i:= 132,r:= 43,s:= 93,n0Power10:= 8 },
  { i:= 133,r:= 44,s:= 94,n0Power10:= 8 },
  { i:= 134,r:= 44,s:= 94,n0Power10:= 8 },
  { i:= 135,r:= 44,s:= 95,n0Power10:= 8 },
  { i:= 136,r:= 45,s:= 96,n0Power10:= 8 },
  { i:= 137,r:= 45,s:= 97,n0Power10:= 7 },
  { i:= 138,r:= 45,s:= 97,n0Power10:= 8 },
  { i:= 139,r:= 46,s:= 98,n0Power10:= 8 },
  { i:= 140,r:= 46,s:= 98,n0Power10:= 8 },
  { i:= 141,r:= 46,s:= 99,n0Power10:= 8 },
  { i:= 142,r:= 47,s:= 100,n0Power10:= 8 },
  { i:= 143,r:= 47,s:= 101,n0Power10:= 8 },
  { i:= 144,r:= 47,s:= 102,n0Power10:= 8 },
  { i:= 145,r:= 48,s:= 102,n0Power10:= 8 },
  { i:= 146,r:= 48,s:= 103,n0Power10:= 7 },
  { i:= 147,r:= 48,s:= 104,n0Power10:= 7 },
  { i:= 148,r:= 49,s:= 105,n0Power10:= 7 },
  { i:= 149,r:= 49,s:= 106,n0Power10:= 7 },
  { i:= 150,r:= 49,s:= 106,n0Power10:= 8 },
  { i:= 151,r:= 50,s:= 107,n0Power10:= 7 },
  { i:= 152,r:= 50,s:= 107,n0Power10:= 8 },
  { i:= 153,r:= 50,s:= 108,n0Power10:= 8 },
  { i:= 154,r:= 51,s:= 109,n0Power10:= 8 },
  { i:= 155,r:= 51,s:= 110,n0Power10:= 8 },
  { i:= 156,r:= 51,s:= 111,n0Power10:= 7 },
  { i:= 157,r:= 52,s:= 111,n0Power10:= 7 },
  { i:= 158,r:= 52,s:= 112,n0Power10:= 8 },
  { i:= 159,r:= 52,s:= 112,n0Power10:= 8 },
  { i:= 160,r:= 53,s:= 113,n0Power10:= 8 },
  { i:= 161,r:= 53,s:= 114,n0Power10:= 7 },
  { i:= 162,r:= 53,s:= 115,n0Power10:= 7 },
  { i:= 163,r:= 54,s:= 116,n0Power10:= 7 },
  { i:= 164,r:= 54,s:= 116,n0Power10:= 8 },
  { i:= 165,r:= 54,s:= 117,n0Power10:= 7 },
  { i:= 166,r:= 55,s:= 118,n0Power10:= 7 },
  { i:= 167,r:= 55,s:= 119,n0Power10:= 7 },
  { i:= 168,r:= 55,s:= 119,n0Power10:= 8 },
  { i:= 169,r:= 56,s:= 120,n0Power10:= 8 },
  { i:= 170,r:= 56,s:= 121,n0Power10:= 7 },
  { i:= 171,r:= 56,s:= 121,n0Power10:= 7 },
  { i:= 172,r:= 57,s:= 122,n0Power10:= 7 },
  { i:= 173,r:= 57,s:= 123,n0Power10:= 7 },
  { i:= 174,r:= 57,s:= 123,n0Power10:= 8 },
  { i:= 175,r:= 58,s:= 124,n0Power10:= 7 },
  { i:= 176,r:= 58,s:= 125,n0Power10:= 7 },
  { i:= 177,r:= 58,s:= 126,n0Power10:= 7 },
  { i:= 178,r:= 59,s:= 127,n0Power10:= 7 },
  { i:= 179,r:= 59,s:= 128,n0Power10:= 7 },
  { i:= 180,r:= 59,s:= 128,n0Power10:= 7 },
  { i:= 181,r:= 60,s:= 129,n0Power10:= 7 },
  { i:= 182,r:= 60,s:= 129,n0Power10:= 8 },
  { i:= 183,r:= 60,s:= 130,n0Power10:= 8 },
  { i:= 184,r:= 61,s:= 130,n0Power10:= 7 }
]
end N5
namespace N5
open N4
def d6 (row:d5):Prop:=
  2 ≤ row.i ∧
  row.r < row.i ∧
  0 < row.s ∧
  row.s < row.i ∧
  0 < 2 * row.s - row.r ∧
  row.i ≤ row.n0 ∧
  d106 row.i row.r row.s ≤ row.i * (2 * row.s - row.r) ∧
  row.i.factorial ^ (2 * row.s - row.r) *
      row.n0 ^ d106 row.i row.r row.s <
    d401 row.i row.r row.s *
      row.n0.descFactorial row.i ^ (2 * row.s - row.r)
instance (row:d5):Decidable (d6 row):= by
  unfold d6
  infer_instance
def d107 (row:d5):Bool:=
  decide (d6 row)
theorem d104:
    List.all d103 d107 = true:= by
  decide +kernel
theorem d105 {row:d5}
    (hrow:row ∈ d103):d6 row:= by
  have hall:= List.all_eq_true.mp d104
  have hcheck:= hall row hrow
  exact of_decide_eq_true (by simpa [d107] using hcheck)
theorem d77
    {row:d5} (hrow:row ∈ d103)
    {n j:ℕ} (hij:row.i < j) (hjn:j ≤ n / 2)
    (hNn:row.n0 ≤ n):
    ∃ p:ℕ,p.Prime ∧ row.i ≤ p ∧
      p ∣ Nat.gcd (n.choose row.i) (n.choose j):= by
  have hvalid:= d105 hrow
  rcases hvalid with ⟨hi,_,_,hsi,_,hiN,hdegree,hcertificate⟩
  exact d74
    (N:= row.n0) (n:= n) (i:= row.i) (j:= j)
    (r:= row.r) (s:= row.s) hi hij hjn hsi hiN hNn hdegree hcertificate
end N5
namespace N5
open N4
theorem d114 {S:Finset ℕ} {g:ℕ → ℕ} {n:ℕ}
    (hn:0 < n) (hS:S.Nonempty) (hg:∀ p ∈ S,g p < n):
    S.prod g < n ^ S.card:= by
  have hle:S.prod g ≤ (n - 1) ^ S.card:=
    Finset.prod_le_pow_card S g (n - 1) (by
      intro p hp
      have:= hg p hp
      omega)
  have hcard:S.card ≠ 0:= Nat.ne_of_gt (Finset.card_pos.mpr hS)
  exact hle.trans_lt (Nat.pow_lt_pow_left (by omega:n - 1 < n) hcard)
theorem d386 {S:Finset ℕ} {f:ℕ → ℕ}
    {n M p:ℕ} (hn:0 < n) (ht:2 ≤ S.card) (hp:p ∈ S)
    (hfp:f p ≤ n) (hsmall:∀ q ∈ S.erase p,M * f q < n):
    M ^ (S.card - 1) * S.prod f < n ^ S.card:= by
  have hcard:(S.erase p).card = S.card - 1:= Finset.card_erase_of_mem hp
  have hnonempty:(S.erase p).Nonempty:=
    Finset.card_pos.mp (by omega)
  have hrest:(S.erase p).prod (fun q ↦ M * f q) < n ^ (S.card - 1):= by
    simpa only [hcard] using d114 hn hnonempty hsmall
  have hsplit:M ^ (S.card - 1) * S.prod f =
      f p * (S.erase p).prod (fun q ↦ M * f q):= by
    rw [← Finset.mul_prod_erase S f hp]
    simp only [Finset.prod_mul_distrib,Finset.prod_const,hcard]
    ring
  calc
    M ^ (S.card - 1) * S.prod f =
        f p * (S.erase p).prod (fun q ↦ M * f q):= hsplit
    _ ≤ n * (S.erase p).prod (fun q ↦ M * f q):=
      Nat.mul_le_mul_right _ hfp
    _ < n * n ^ (S.card - 1):= Nat.mul_lt_mul_of_pos_left hrest hn
    _ = n ^ S.card:= by
      rw [← pow_succ',Nat.sub_add_cancel (by omega:1 ≤ S.card)]
theorem d91 {S:Finset ℕ} {f:ℕ → ℕ}
    {n M:ℕ} (hn:0 < n) (_hM:0 < M) (ht:2 ≤ S.card)
    (hf:∀ p ∈ S,f p ≤ n)
    (hprod:n ^ S.card ≤ M ^ (S.card - 1) * S.prod f):
    ∃ p ∈ S,∃ q ∈ S,p ≠ q ∧ n ≤ M * f p ∧ n ≤ M * f q:= by
  classical
  by_contra htwo
  have hS:S.Nonempty:= Finset.card_pos.mp (by omega)
  have hdistinguished:∃ p ∈ S,∀ q ∈ S.erase p,M * f q < n:= by
    by_cases hlarge:∃ p ∈ S,n ≤ M * f p
    · obtain ⟨p,hp,hpbig⟩:= hlarge
      refine ⟨p,hp,?_⟩
      intro q hq
      by_contra hqsmall
      have hqS:q ∈ S:= Finset.mem_of_mem_erase hq
      have hpq:p ≠ q:= Ne.symm (Finset.mem_erase.mp hq).1
      exact htwo ⟨p,hp,q,hqS,hpq,hpbig,by omega⟩
    · obtain ⟨p,hp⟩:= hS
      refine ⟨p,hp,?_⟩
      intro q hq
      by_contra hqsmall
      exact hlarge ⟨q,Finset.mem_of_mem_erase hq,by omega⟩
  obtain ⟨p,hp,hsmall⟩:= hdistinguished
  exact (Nat.not_le_of_gt
    (d386 hn ht hp (hf p hp) hsmall)) hprod
theorem d393 (n i:ℕ):
    d389 n i = ((Finset.range i).filter Nat.Prime).prod
      (fun p ↦ p ^ (n.choose i).factorization p):= by
  classical
  unfold d389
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
theorem d92 {n i M:ℕ}
    (_hi:2 ≤ i) (_hin:i ≤ n) (hcount:2 ≤ d388 i)
    (hn:0 < n) (hM:0 < M)
    (hU:n ^ d388 i ≤
      M ^ (d388 i - 1) * d389 n i):
    ∃ p q:ℕ,p.Prime ∧ p < i ∧ q.Prime ∧ q < i ∧ p ≠ q ∧
      n ≤ M * p ^ (n.choose i).factorization p ∧
      n ≤ M * q ^ (n.choose i).factorization q:= by
  classical
  let S:= (Finset.range i).filter Nat.Prime
  let f:ℕ → ℕ:= fun p ↦ p ^ (n.choose i).factorization p
  have hcard:S.card = d388 i:= rfl
  have hfull:S.prod f = d389 n i:=
    (d393 n i).symm
  have hprod:n ^ S.card ≤ M ^ (S.card - 1) * S.prod f:= by
    simpa only [hcard,hfull] using hU
  obtain ⟨p,hp,q,hq,hpq,hpbig,hqbig⟩:=
    d91 (S:= S) (f:= f) hn hM
      (by simpa only [hcard] using hcount)
      (fun _ _ ↦ Nat.pow_factorization_choose_le hn) hprod
  obtain ⟨hpRange,hpPrime⟩:= Finset.mem_filter.mp hp
  obtain ⟨hqRange,hqPrime⟩:= Finset.mem_filter.mp hq
  exact ⟨p,q,hpPrime,Finset.mem_range.mp hpRange,hqPrime,
    Finset.mem_range.mp hqRange,hpq,hpbig,hqbig⟩
end N5
namespace N5
open N4
theorem d406 (s:ℕ):0 < d403 s:= by
  unfold d403
  apply Finset.prod_pos
  intro h _
  exact Nat.factorial_pos h
theorem d405 (i r s:ℕ):0 < d401 i r s:= by
  unfold d401
  exact Nat.mul_pos
    (Nat.mul_pos (Nat.pow_pos (by decide:0 < 2))
      (Nat.pow_pos (d406 s)))
    (d406 _)
theorem d86 (n:ℕ):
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
theorem d171 {n i:ℕ} (hn:0 < n) (hin:i ≤ n)
    (hlarge:i * (i - 1) ≤ n):
    n ^ i ≤ 2 * n.descFactorial i:= by
  have he:= d86 n i hin
  have hs:2 * (∑ a ∈ Finset.range i,a) ≤ n:= by
    have hsum:= Finset.sum_range_id_mul_two i
    nlinarith
  have hm:= Nat.mul_le_mul_right (n ^ i) hs
  rw [pow_succ'] at he
  have hmul:n * n ^ i ≤ n * (2 * n.descFactorial i):= by
    nlinarith
  exact Nat.le_of_mul_le_mul_left hmul hn
theorem d115 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hlarge:i * (i - 1) ≤ n) (hno:¬ Common n i j):
    d401 i r s * n ^ (i * (2 * s - r)) ≤
      (2 * i.factorial) ^ (2 * s - r) *
        (d389 n i) ^ (2 * s - r) * n ^ d402 i r s:= by
  have hn:0 < n:= by omega
  have hin:i ≤ n:= by omega
  have hhalf:= d171 hn hin hlarge
  have hv:= d117 (r:= r) hi hij hjn hsi hno
  have hdesc:n.descFactorial i =
      i.factorial * (d389 n i * N3.d176 i (n.choose i)):= by
    rw [d391 hin,Nat.descFactorial_eq_factorial_mul_choose]
  calc
    _ = d401 i r s * (n ^ i) ^ (2 * s - r):= by rw [← pow_mul]
    _ ≤ d401 i r s * (2 * n.descFactorial i) ^ (2 * s - r):=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hhalf _)
    _ = (2 * i.factorial) ^ (2 * s - r) * (d389 n i) ^ (2 * s - r) *
        (d401 i r s *
          N3.d176 i (n.choose i) ^ (2 * s - r)):= by
      rw [hdesc]
      simp only [mul_pow]
      ring
    _ ≤ _:= Nat.mul_le_mul_left _ hv
theorem d118 {n i j r s H M d:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hlambda:0 < 2 * s - r)
    (hH:i * (i - 1) ≤ H) (hHn:H ≤ n)
    (hexponent:i * (2 * s - r) = d106 i r s + d)
    (hcertificate:(2 * i.factorial) ^ (2 * s - r) ≤
      d401 i r s * M ^ ((2 * s - r) * (d388 i - 1)) * H ^ d)
    (hno:¬ Common n i j):
    n ^ d388 i ≤ M ^ (d388 i - 1) * d389 n i:= by
  have hn:0 < n:= by omega
  have hbase:= d115 (r:= r) hi hij hjn hsi
    (hH.trans hHn) hno
  have hcert:(2 * i.factorial) ^ (2 * s - r) ≤
      d401 i r s * M ^ ((2 * s - r) * (d388 i - 1)) * n ^ d:=
    hcertificate.trans (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hHn d))
  have hMpow:M ^ ((2 * s - r) * (d388 i - 1)) =
      (M ^ (d388 i - 1)) ^ (2 * s - r):= by
    rw [← pow_mul,Nat.mul_comm]
  have hbound:
      d401 i r s * n ^ (i * (2 * s - r)) ≤
        d401 i r s * n ^ (d402 i r s + d) *
          (M ^ (d388 i - 1) * d389 n i) ^ (2 * s - r):= by
    calc
      _ ≤ (2 * i.factorial) ^ (2 * s - r) *
          (d389 n i) ^ (2 * s - r) * n ^ d402 i r s:= hbase
      _ ≤ (d401 i r s * M ^ ((2 * s - r) * (d388 i - 1)) *
            n ^ d) * (d389 n i) ^ (2 * s - r) * n ^ d402 i r s:=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ hcert)
      _ = _:= by
        rw [hMpow]
        simp only [mul_pow,pow_add]
        ring
  have hnpow:n ^ (i * (2 * s - r)) =
      n ^ (d402 i r s + d) * (n ^ d388 i) ^ (2 * s - r):= by
    rw [← pow_mul,← pow_add]
    congr 1
    unfold d106 at hexponent
    omega
  have hmul:
      (d401 i r s * n ^ (d402 i r s + d)) *
          (n ^ d388 i) ^ (2 * s - r) ≤
        (d401 i r s * n ^ (d402 i r s + d)) *
          (M ^ (d388 i - 1) * d389 n i) ^ (2 * s - r):= by
    simpa only [hnpow,Nat.mul_assoc] using hbound
  have hpowers:= Nat.le_of_mul_le_mul_left hmul
    (Nat.mul_pos (d405 i r s) (Nat.pow_pos hn))
  by_contra h
  have hlt:M ^ (d388 i - 1) * d389 n i <
      n ^ d388 i:= by omega
  exact (Nat.not_le_of_gt (Nat.pow_lt_pow_left hlt hlambda.ne')) hpowers
end N5
namespace N0
def product (k t:ℕ):ℕ:= ∏ i ∈ Finset.Icc 1 k,(t + i)
end N0
namespace N1
open N0
theorem d87 (k j:ℕ) (hj:j ∈ Finset.Icc 1 k):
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
theorem d392 (k n p:ℕ) (hk:1 ≤ k) (hp:p.Prime):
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
  rw [d87 k j hj] at hprod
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
private theorem d387 {n i:ℕ} (hin:i ≤ n):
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
theorem d15 {n i p:ℕ}
    (hi:1 ≤ i) (hin:i ≤ n) (hp:p.Prime):
    ∃ a < i,(n.choose i).factorization p + i.factorization p ≤
      (n - a).factorization p:= by
  obtain ⟨j,hj,hbound⟩:=
    N1.d392 i (n - i) p hi hp
  have hjBounds:= Finset.mem_Icc.mp hj
  have hchoose:n.choose i ≠ 0:= (Nat.choose_pos hin).ne'
  have hfactorial:i.factorial = i * (i - 1).factorial:= by
    simpa only [show i - 1 + 1 = i by omega] using Nat.factorial_succ (i - 1)
  have hfactorization:i.factorial.factorization p =
      i.factorization p + (i - 1).factorial.factorization p:= by
    rw [hfactorial,Nat.factorization_mul (by omega:i ≠ 0)
      (Nat.factorial_ne_zero (i - 1)),Finsupp.add_apply]
  rw [d387 hin,
    Nat.descFactorial_eq_factorial_mul_choose,
    Nat.factorization_mul (Nat.factorial_ne_zero i) hchoose,
    Finsupp.add_apply,hfactorization] at hbound
  have hposition:n - i + j = n - (i - j):= by omega
  rw [hposition] at hbound
  exact ⟨i - j,by omega,by omega⟩
theorem d17 {n i p:ℕ}
    (hi:1 ≤ i) (hin:i ≤ n) (hp:p.Prime):
    ∃ a < i,p ^ ((n.choose i).factorization p + i.factorization p) ∣ n - a:= by
  obtain ⟨a,ha,hval⟩:= d15 hi hin hp
  exact ⟨a,ha,(hp.pow_dvd_iff_le_factorization (by omega:n - a ≠ 0)).2 hval⟩
end N5
namespace N5
open N4
theorem d89 {n i a p e M:ℕ}
    (_hi:1 ≤ i) (hin:i ≤ n) (ha:a < i) (hp:0 < p)
    (hlarge:n ≤ M * p ^ e)
    (hdiv:p ^ (e + i.factorization p) ∣ n - a):
    ∃ A:ℕ,1 ≤ A ∧ A * p ^ i.factorization p ≤ M ∧
      n = A * p ^ (e + i.factorization p) + a:= by
  obtain ⟨A,hAeq⟩:= hdiv
  have hA:1 ≤ A:= by
    by_contra h
    have hzero:A = 0:= by omega
    rw [hzero,Nat.mul_zero] at hAeq
    omega
  have hrepr:n = A * p ^ (e + i.factorization p) + a:= by
    calc
      n = (n - a) + a:= (Nat.sub_add_cancel (by omega:a ≤ n)).symm
      _ = p ^ (e + i.factorization p) * A + a:= by rw [hAeq]
      _ = A * p ^ (e + i.factorization p) + a:= by ac_rfl
  have hmul:(A * p ^ i.factorization p) * p ^ e ≤ M * p ^ e:= by
    calc
      (A * p ^ i.factorization p) * p ^ e =
          A * p ^ (e + i.factorization p):= by rw [pow_add]; ring
      _ ≤ n:= by omega
      _ ≤ M * p ^ e:= hlarge
  have hbound:A * p ^ i.factorization p ≤ M:=
    Nat.le_of_mul_le_mul_right hmul (pow_pos hp e)
  exact ⟨A,hA,hbound,hrepr⟩
theorem d109 {n a A Q:ℕ}
    (hA:1 ≤ A) (hrepr:n = A * Q + a):Q ≤ n:= by
  have hQ:Q ≤ A * Q:= by
    simpa only [one_mul] using Nat.mul_le_mul_right Q hA
  omega
theorem d16 {n i p M:ℕ}
    (hi:1 ≤ i) (hin:i ≤ n) (hp:p.Prime) (hMn:M < n)
    (hlarge:n ≤ M * p ^ (n.choose i).factorization p):
    0 < (n.choose i).factorization p ∧
      ∃ a < i,∃ A:ℕ,1 ≤ A ∧ A * p ^ i.factorization p ≤ M ∧
        n = A * p ^ ((n.choose i).factorization p + i.factorization p) + a:= by
  have he:0 < (n.choose i).factorization p:= by
    by_contra h
    have hzero:(n.choose i).factorization p = 0:= by omega
    rw [hzero,pow_zero,mul_one] at hlarge
    omega
  obtain ⟨a,ha,hdiv⟩:= d17 hi hin hp
  obtain ⟨A,hA,hbound,hrepr⟩:=
    d89 hi hin ha hp.pos hlarge hdiv
  exact ⟨he,a,ha,A,hA,hbound,hrepr⟩
theorem d93 {n i M:ℕ}
    (hi:2 ≤ i) (hin:i ≤ n) (hcount:2 ≤ d388 i)
    (hn:0 < n) (hM:0 < M) (hMn:M < n)
    (hU:n ^ d388 i ≤
      M ^ (d388 i - 1) * d389 n i):
    ∃ p q:ℕ,p.Prime ∧ p < i ∧ q.Prime ∧ q < i ∧ p ≠ q ∧
      (0 < (n.choose i).factorization p ∧
        ∃ a < i,∃ A:ℕ,1 ≤ A ∧ A * p ^ i.factorization p ≤ M ∧
          n = A * p ^ ((n.choose i).factorization p + i.factorization p) + a) ∧
      (0 < (n.choose i).factorization q ∧
        ∃ b < i,∃ B:ℕ,1 ≤ B ∧ B * q ^ i.factorization q ≤ M ∧
          n = B * q ^ ((n.choose i).factorization q + i.factorization q) + b):= by
  obtain ⟨p,q,hp,hpi,hq,hqi,hpq,hpbig,hqbig⟩:=
    d92 hi hin hcount hn hM hU
  have hi1:1 ≤ i:= by omega
  exact ⟨p,q,hp,hpi,hq,hqi,hpq,
    d16 hi1 hin hp hMn hpbig,
    d16 hi1 hin hq hMn hqbig⟩
end N5
namespace N5
open N4
def d172 (i M lo upper:ℕ):List (ℕ × ℕ × ℕ):=
  (List.range i).flatMap fun p ↦
    if p.Prime then
      (List.range (Nat.log p upper + 1)).flatMap fun h ↦
        if i.factorization p < h then
          let Q:= p ^ h
          let amin:= max 1 ((lo - i) / Q)
          let amax:= min (M / p ^ i.factorization p) ((upper - 1) / Q)
          (List.range' amin (amax + 1 - amin)).map fun A ↦
            (p,max lo (A * Q),min (upper - 1) (A * Q + i - 1))
        else []
    else []
theorem d175 {i M lo upper p h A:ℕ}
    (hp:p.Prime) (hpi:p < i) (hh:h < Nat.log p upper + 1)
    (hindex:i.factorization p < h)
    (hAlo:max 1 ((lo - i) / p ^ h) ≤ A)
    (hAhi:A ≤ min (M / p ^ i.factorization p) ((upper - 1) / p ^ h)):
    (p,max lo (A * p ^ h),min (upper - 1) (A * p ^ h + i - 1)) ∈
      d172 i M lo upper:= by
  unfold d172
  apply List.mem_flatMap.mpr
  refine ⟨p,List.mem_range.mpr hpi,?_⟩
  rw [if_pos hp]
  apply List.mem_flatMap.mpr
  refine ⟨h,List.mem_range.mpr hh,?_⟩
  rw [if_pos hindex]
  dsimp only
  apply List.mem_map.mpr
  refine ⟨A,?_,rfl⟩
  apply List.mem_range'_1.mpr
  exact ⟨hAlo,by omega⟩
theorem d174 {n i M lo upper p e a A:ℕ}
    (hp:p.Prime) (hpi:p < i) (_hilo:i ≤ lo)
    (hlon:lo ≤ n) (hnupper:n < upper) (he:0 < e)
    (ha:a < i) (hA:1 ≤ A)
    (hbound:A * p ^ i.factorization p ≤ M)
    (hrepr:n = A * p ^ (e + i.factorization p) + a):
    ∃ I ∈ d172 i M lo upper,
      I.1 = p ∧ I.2.1 ≤ n ∧ n ≤ I.2.2:= by
  let h:= e + i.factorization p
  let Q:= p ^ h
  have hrepr':n = A * Q + a:= hrepr
  have hQpos:0 < Q:= pow_pos hp.pos h
  have hQle:Q ≤ n:= d109 hA hrepr'
  have hhlog:h ≤ Nat.log p upper:=
    Nat.le_log_of_pow_le hp.one_lt (hQle.trans hnupper.le)
  have hh:h < Nat.log p upper + 1:= by omega
  have hindex:i.factorization p < h:= by dsimp only [h]; omega
  have hloProd:lo - i ≤ Q * A:= by
    calc
      lo - i ≤ A * Q:= by omega
      _ = Q * A:= Nat.mul_comm A Q
  have hAlo:max 1 ((lo - i) / Q) ≤ A:=
    max_le hA (Nat.div_le_of_le_mul hloProd)
  have hMdiv:A ≤ M / p ^ i.factorization p:=
    (Nat.le_div_iff_mul_le (pow_pos hp.pos _)).mpr hbound
  have hUpperDiv:A ≤ (upper - 1) / Q:=
    (Nat.le_div_iff_mul_le hQpos).mpr (by omega)
  have hAhi:A ≤ min (M / p ^ i.factorization p) ((upper - 1) / Q):=
    le_min hMdiv hUpperDiv
  have hmem:(p,max lo (A * Q),min (upper - 1) (A * Q + i - 1)) ∈
      d172 i M lo upper:=
    d175 hp hpi hh hindex hAlo hAhi
  refine ⟨(p,max lo (A * Q),min (upper - 1) (A * Q + i - 1)),
    hmem,rfl,?_,?_⟩
  · change max lo (A * Q) ≤ n
    exact max_le hlon (by omega)
  · change n ≤ min (upper - 1) (A * Q + i - 1)
    exact le_min (by omega) (by omega)
theorem d90 {n i M lo upper:ℕ}
    (hi:2 ≤ i) (hin:i ≤ n) (hcount:2 ≤ d388 i)
    (hn:0 < n) (hM:0 < M) (hMn:M < n)
    (hU:n ^ d388 i ≤
      M ^ (d388 i - 1) * d389 n i)
    (hilo:i ≤ lo) (hlon:lo ≤ n) (hnupper:n < upper):
    ∃ I ∈ d172 i M lo upper,
      ∃ J ∈ d172 i M lo upper,
        I.1 ≠ J.1 ∧ I.2.1 ≤ n ∧ n ≤ I.2.2 ∧ J.2.1 ≤ n ∧ n ≤ J.2.2:= by
  obtain ⟨p,q,hp,hpi,hq,hqi,hpq,hpInterval,hqInterval⟩:=
    d93 hi hin hcount hn hM hMn hU
  obtain ⟨hep,a,ha,A,hA,hAbound,hreprp⟩:= hpInterval
  obtain ⟨heq,b,hb,B,hB,hBbound,hreprq⟩:= hqInterval
  obtain ⟨I,hI,hIp,hIlo,hIhi⟩:=
    d174 hp hpi hilo hlon hnupper hep ha hA hAbound hreprp
  obtain ⟨J,hJ,hJq,hJlo,hJhi⟩:=
    d174 hq hqi hilo hlon hnupper heq hb hB hBbound hreprq
  have hcolours:I.1 ≠ J.1:= by
    simpa only [hIp,hJq] using hpq
  exact ⟨I,hI,J,hJ,hcolours,hIlo,hIhi,hJlo,hJhi⟩
end N5
namespace N5
open N4
theorem d110 {n i D:ℕ}
    (hin:i ≤ n) (hD:D ∣ n.choose i)
    (hcop:D.Coprime (i - 1).factorial):
    D ∣ N3.d176 i (n.choose i):= by
  classical
  have hcopSmall:D.Coprime (d389 n i):= by
    unfold d389
    apply Nat.Coprime.prod_right
    intro p hp
    obtain ⟨hmem,hpi⟩:= Finset.mem_filter.mp hp
    have hprime:= Nat.prime_of_mem_primeFactors hmem
    have hpfact:p ∣ (i - 1).factorial:=
      hprime.dvd_factorial.mpr (by omega)
    exact (hcop.of_dvd_right hpfact).pow_right _
  apply hcopSmall.dvd_of_dvd_mul_left
  rw [d391 hin]
  exact hD
theorem d75 {n i j r s D:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (_hDpos:0 < D) (hcop:D.Coprime (i - 1).factorial)
    (hnum:i.factorial * D ∣ n.descFactorial i)
    (hcompare:n ^ d402 i r s <
      d401 i r s * D ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  have hin:i ≤ n:= by omega
  have hDchoose:D ∣ n.choose i:= by
    apply Nat.dvd_of_mul_dvd_mul_left (Nat.factorial_pos i)
    simpa only [Nat.descFactorial_eq_factorial_mul_choose] using hnum
  have hDprime:= d110 hin hDchoose hcop
  have hprimePos:0 < N3.d176 i (n.choose i):= by
    by_contra h
    have hzero:N3.d176 i (n.choose i) = 0:= by omega
    have hsplit:= d391 hin
    rw [hzero,Nat.mul_zero] at hsplit
    have hchoose:= Nat.choose_pos hin
    omega
  have hDle:= Nat.le_of_dvd hprimePos hDprime
  apply d78 hi hij hjn hsi
  exact hcompare.trans_le (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hDle _))
inductive d9 where
  | topPrime (p:ℕ)
  | largeDivisor (D:ℕ)
  deriving DecidableEq,Repr
structure d4 where
  lower:ℕ
  upper:ℕ
  witness:d9
  deriving DecidableEq,Repr
def d100 (g:d4):ℕ × ℕ:= (g.lower,g.upper)
def d101 (i r s:ℕ) (g:d4):Bool:=
  match g.witness with
  | .topPrime p =>
      decide (g.lower ≤ g.upper ∧ p.Prime ∧ p ≤ g.lower ∧ g.upper < p + i)
  | .largeDivisor D =>
      decide (g.lower = g.upper ∧ 0 < D ∧ D.Coprime (i - 1).factorial ∧
        i.factorial * D ∣ g.lower.descFactorial i ∧
        g.lower ^ d402 i r s < d401 i r s * D ^ (2 * s - r))
theorem d102 {i r s:ℕ} {g:d4}
    (hi:2 ≤ i) (hsi:s < i) (hcheck:d101 i r s g = true)
    {n j:ℕ} (hlo:g.lower ≤ n) (hup:n ≤ g.upper)
    (hij:i < j) (hjn:j ≤ n / 2):Common n i j:= by
  cases hw:g.witness with
  | topPrime p =>
      have hc:g.lower ≤ g.upper ∧ p.Prime ∧ p ≤ g.lower ∧ g.upper < p + i:=
        of_decide_eq_true (by simpa only [d101,hw] using hcheck)
      obtain ⟨_,hp,hplower,hupper⟩:= hc
      exact d79 (by omega) hij hjn hp (by omega) (by omega)
  | largeDivisor D =>
      have hc:g.lower = g.upper ∧ 0 < D ∧ D.Coprime (i - 1).factorial ∧
          i.factorial * D ∣ g.lower.descFactorial i ∧
          g.lower ^ d402 i r s < d401 i r s * D ^ (2 * s - r):=
        of_decide_eq_true (by simpa only [d101,hw] using hcheck)
      obtain ⟨heq,hDpos,hcop,hnum,hcompare⟩:= hc
      have hn:n = g.lower:= by omega
      subst n
      exact d75 hi hij hjn hsi hDpos hcop hnum hcompare
end N5
namespace N5
abbrev d8:= ℕ × ℕ
abbrev d0:= ℕ × ℕ × ℕ
def d108 (n:ℕ) (I:d8):Prop:=
  I.1 ≤ n ∧ n ≤ I.2
def d80 (lo hi:ℕ):List d8 → Bool
  | [] => decide (hi < lo)
  | (a,b)::rest =>
      if hi < lo then true
      else if b < lo then d80 lo hi rest
      else if lo < a then false
      else if hi ≤ b then true
      else d80 (b + 1) hi rest
theorem d81 (cover:List d8):
    ∀ lo hi n:ℕ,d80 lo hi cover = true → lo ≤ n → n ≤ hi →
      ∃ I ∈ cover,d108 n I:= by
  induction cover with
  | nil =>
      intro lo hi n hcheck hlo hhi
      simp only [d80,decide_eq_true_eq] at hcheck
      omega
  | cons I rest ih =>
      obtain ⟨a,b⟩:= I
      intro lo hi n hcheck hlo hhi
      by_cases hempty:hi < lo
      · omega
      by_cases hbefore:b < lo
      · have hr:d80 lo hi rest = true:= by
          simpa only [d80,if_neg hempty,if_pos hbefore] using hcheck
        obtain ⟨J,hJ,hnJ⟩:= ih lo hi n hr hlo hhi
        exact ⟨J,List.mem_cons_of_mem _ hJ,hnJ⟩
      by_cases hgap:lo < a
      · simp only [d80,if_neg hempty,if_neg hbefore,if_pos hgap,
          Bool.false_eq_true] at hcheck
      by_cases hdone:hi ≤ b
      · refine ⟨(a,b),List.mem_cons_self,?_⟩
        unfold d108
        dsimp only
        omega
      by_cases hnhead:n ≤ b
      · refine ⟨(a,b),List.mem_cons_self,?_⟩
        unfold d108
        dsimp only
        omega
      · have hr:d80 (b + 1) hi rest = true:= by
          simpa only [d80,if_neg hempty,if_neg hbefore,if_neg hgap,
            if_neg hdone] using hcheck
        obtain ⟨J,hJ,hnJ⟩:= ih (b + 1) hi n hr (by omega) hhi
        exact ⟨J,List.mem_cons_of_mem _ hJ,hnJ⟩
def d169 (intervals:List d0) (cover:List d8):Bool:=
  intervals.all fun I =>
    intervals.all fun J =>
      if I.1 = J.1 then true
      else d80 (max I.2.1 J.2.1) (min I.2.2 J.2.2) cover
theorem d170 {intervals:List d0}
    {cover:List d8} {I J:d0} {n:ℕ}
    (hcheck:d169 intervals cover = true)
    (hI:I ∈ intervals) (hJ:J ∈ intervals) (hcolours:I.1 ≠ J.1)
    (hIlow:I.2.1 ≤ n) (hIhigh:n ≤ I.2.2)
    (hJlow:J.2.1 ≤ n) (hJhigh:n ≤ J.2.2):
    ∃ K ∈ cover,d108 n K:= by
  unfold d169 at hcheck
  have hrow:= List.all_eq_true.mp hcheck I hI
  have hpair:= List.all_eq_true.mp hrow J hJ
  have hc:d80 (max I.2.1 J.2.1) (min I.2.2 J.2.2) cover = true:= by
    simpa only [if_neg hcolours] using hpair
  exact d81 cover _ _ n hc (by omega) (by omega)
end N5
namespace N5
open N4
structure d1 where
  lower:ℕ
  upper:ℕ
  M:ℕ
  deriving DecidableEq,Repr
def d1.bounds (layer:d1):d8:=
  (layer.lower,layer.upper - 1)
structure d3 where
  height:d5
  goods:List d4
  layers:List d1
  deriving DecidableEq,Repr
def d7 (height:d5) (layer:d1):Prop:=
  2 ≤ d388 height.i ∧
  0 < layer.M ∧
  layer.M < layer.lower ∧
  height.i * (height.i - 1) ≤ layer.lower ∧
  height.i ≤ layer.lower ∧
  layer.lower < layer.upper ∧
  layer.upper ≤ height.n0 ∧
  (2 * height.i.factorial) ^ (2 * height.s - height.r) ≤
    d401 height.i height.r height.s *
      layer.M ^ ((2 * height.s - height.r) * (d388 height.i - 1)) *
      layer.lower ^ (height.i * (2 * height.s - height.r) -
        d106 height.i height.r height.s)
instance (height:d5) (layer:d1):
    Decidable (d7 height layer):= by
  unfold d7
  infer_instance
def d10 (i M lo upper:ℕ):List d0:=
  (d172 i M lo upper).filter (fun I => decide (I.2.1 ≤ I.2.2))
def d82 (height:d5) (goods:List d4)
    (layer:d1):Bool:=
  decide (d7 height layer) &&
    d169 (d10 height.i layer.M layer.lower layer.upper)
      (goods.map d100)
def d98 (row:d3):Bool:=
  decide (row.height ∈ d103) &&
  row.goods.all (d101 row.height.i row.height.r row.height.s) &&
  d80 (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1)
    (row.goods.map d100) &&
  d80 (row.height.i * (row.height.i - 1)) (row.height.n0 - 1)
    (row.layers.map d1.bounds) &&
  row.layers.all (d82 row.height row.goods)
theorem d18 {i r s:ℕ} {goods:List d4}
    (hi:2 ≤ i) (hsi:s < i)
    (hgoods:goods.all (d101 i r s) = true)
    {n j:ℕ} (hij:i < j) (hjn:j ≤ n / 2)
    {I:d8} (hI:I ∈ goods.map d100) (hIn:d108 n I):
    Common n i j:= by
  obtain ⟨g,hg,heq⟩:= List.mem_map.mp hI
  rw [← heq] at hIn
  have hcheck:= List.all_eq_true.mp hgoods g hg
  exact d102 hi hsi hcheck hIn.1 hIn.2 hij hjn
theorem d83 {height:d5}
    {goods:List d4} {layer:d1}
    (hregistered:height ∈ d103)
    (hgoods:goods.all (d101 height.i height.r height.s) = true)
    (hcheck:d82 height goods layer = true)
    {n j:ℕ} (hlo:layer.lower ≤ n) (hup:n ≤ layer.upper - 1)
    (hij:height.i < j) (hjn:j ≤ n / 2):Common n height.i j:= by
  have hv:= d105 hregistered
  obtain ⟨hi,_,_,hsi,hlambda,_,hdegree,_⟩:= hv
  have hc:= hcheck
  simp only [d82,Bool.and_eq_true] at hc
  have hmeta:d7 height layer:= of_decide_eq_true hc.1
  obtain ⟨hcount,hM,hMH,hH,hilo,hinterval,_,hcertificate⟩:= hmeta
  have hupper:n < layer.upper:= by omega
  have hexponent:height.i * (2 * height.s - height.r) =
      d106 height.i height.r height.s +
        (height.i * (2 * height.s - height.r) -
          d106 height.i height.r height.s):=
    (Nat.add_sub_of_le hdegree).symm
  by_contra hno
  have hU:= d118
    (r:= height.r) (s:= height.s) (H:= layer.lower) (M:= layer.M)
    hi hij hjn hsi hlambda hH hlo hexponent hcertificate hno
  obtain ⟨I,hI,J,hJ,hcolours,hIlo,hIhi,hJlo,hJhi⟩:=
    d90 hi (by omega) hcount (by omega)
      hM (by omega) hU hilo hlo hupper
  have hIactive:I ∈ d10 height.i layer.M layer.lower layer.upper:= by
    simp only [d10,List.mem_filter,decide_eq_true_eq]
    exact ⟨hI,hIlo.trans hIhi⟩
  have hJactive:J ∈ d10 height.i layer.M layer.lower layer.upper:= by
    simp only [d10,List.mem_filter,decide_eq_true_eq]
    exact ⟨hJ,hJlo.trans hJhi⟩
  obtain ⟨K,hK,hnK⟩:=
    d170 hc.2 hIactive hJactive hcolours hIlo hIhi hJlo hJhi
  exact hno (d18 hi hsi hgoods hij hjn hK hnK)
theorem d73 {row:d3}
    (hcheck:d98 row = true) {n j:ℕ}
    (hij:row.height.i < j) (hjn:j ≤ n / 2):
    ∃ p:ℕ,p.Prime ∧ row.height.i ≤ p ∧
      p ∣ Nat.gcd (n.choose row.height.i) (n.choose j):= by
  have hc:= hcheck
  simp only [d98,Bool.and_eq_true,decide_eq_true_eq,and_assoc] at hc
  obtain ⟨hregistered,hgoods,hsmall,hlayercover,hlayers⟩:= hc
  have hv:= d105 hregistered
  obtain ⟨hi,_,_,hsi,_,_,_,_⟩:= hv
  by_cases htail:row.height.n0 ≤ n
  · exact d77 hregistered hij hjn htail
  by_cases hlow:n < row.height.i * (row.height.i - 1)
  · obtain ⟨I,hI,hIn⟩:=
      d81 (row.goods.map d100)
        (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1) n
        hsmall (by omega) (by omega)
    exact d18 hi hsi hgoods hij hjn hI hIn
  · obtain ⟨I,hI,hIn⟩:=
      d81 (row.layers.map d1.bounds)
        (row.height.i * (row.height.i - 1)) (row.height.n0 - 1) n
        hlayercover (by omega) (by omega)
    obtain ⟨layer,hLayer,heq⟩:= List.mem_map.mp hI
    rw [← heq] at hIn
    have hLayerCheck:= List.all_eq_true.mp hlayers layer hLayer
    exact d83 hregistered hgoods hLayerCheck hIn.1 hIn.2 hij hjn
end N5
namespace N5
def digit37 (c:Char):ℕ:=
  let n:= c.toNat
  if n ≤ 44 then n - 35 else if n = 46 then 10 else if n ≤ 64 then n - 37
    else if n = 91 then 28 else if n ≤ 96 then n - 64 else n - 90
end N5
namespace N5
def d185 (a b c d:Char):ℕ:=
  37 * (37 * (37 * digit37 a + digit37 b) + digit37 c) + digit37 d
end N5
namespace N5
def double37 (a b:Char):ℕ:= 37 * digit37 a + digit37 b
end N5
namespace N5
def d84 (divisors:List ℕ):ℕ → List Char → List d4
  | previous,k::a::b::c::d::e::f::g::h::rest =>
    let lo:= previous + d185 a b c d
    let witness:= if k.toNat = 35 then d9.topPrime (lo - double37 g h)
      else d9.largeDivisor (divisors[double37 g h]?.getD 0)
    ⟨lo,lo + double37 e f,witness⟩::d84 divisors lo rest
  | _,_ => []
end N5
namespace N5
def d85 (stop:ℕ):ℕ → List Char → List d1
  | lower,a::b::cs =>
    let upper:= min (2 * lower) stop
    ⟨lower,upper,double37 a b⟩::d85 stop upper cs
  | _,_ => []
end N5
namespace N5
def d96 (i r s:ℕ) (g:d4):Bool:=
  match g.witness with
  | .topPrime p => decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d399 p
  | .largeDivisor _ => d101 i r s g
end N5
namespace N5
theorem d97 {i r s:ℕ} {g:d4}
    (h:d96 i r s g = true):d101 i r s g = true:= by
  cases hw:g.witness with
  | largeDivisor D => simpa only [d96,hw] using h
  | topPrime p =>
    have hc:decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d399 p = true:= by
      simpa only [d96,hw] using h
    obtain ⟨hb,hp⟩:= Bool.and_eq_true_iff.mp hc
    obtain ⟨hlo,hplower,hupper⟩:= of_decide_eq_true hb
    simp only [d101,hw,decide_eq_true_eq]
    exact ⟨hlo,d400 hp,hplower,hupper⟩
end N5
namespace N5
def d94 (row:d3):Bool:=
  decide (row.height ∈ d103) &&
  row.goods.all (d96 row.height.i row.height.r row.height.s) &&
  d80 (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1)
    (row.goods.map d100) &&
  d80 (row.height.i * (row.height.i - 1)) (row.height.n0 - 1)
    (row.layers.map d1.bounds) &&
  row.layers.all (d82 row.height row.goods)
end N5
namespace N5
theorem d95 {row:d3}
    (h:d94 row = true):d98 row = true:= by
  unfold d94 at h
  unfold d98
  simp only [Bool.and_eq_true] at h ⊢
  refine ⟨⟨⟨⟨h.1.1.1.1,?_⟩,h.1.1.2⟩,h.1.2⟩,h.2⟩
  apply List.all_eq_true.mpr
  intro g hg
  exact d97 (List.all_eq_true.mp h.1.1.1.2 g hg)
end N5
namespace N5
def d399 (p:ℕ):Bool:=
  decide (2 ≤ p) &&
    (List.range (Nat.sqrt p + 1)).all
      (fun d => if d < 2 then true else decide (p % d ≠ 0))
theorem d400 {p:ℕ} (hcheck:d399 p = true):
    p.Prime:= by
  have hc:= hcheck
  simp only [d399,Bool.and_eq_true,decide_eq_true_eq] at hc
  refine Nat.prime_def_le_sqrt.mpr ⟨hc.1,?_⟩
  intro d hd hsqrt
  have hmem:d ∈ List.range (Nat.sqrt p + 1):= List.mem_range.mpr (by omega)
  have htest:= List.all_eq_true.mp hc.2 d hmem
  have hnot:¬ d < 2:= by omega
  simp only [if_neg hnot,decide_eq_true_eq] at htest
  exact fun hdiv => htest (Nat.mod_eq_zero_of_dvd hdiv)
end N5
namespace N5.N8
def d188:d5:= { i:= 85,r:= 28,s:= 59,n0Power10:= 11 }
def d187:List d4:=
  N5.d84 [] 0 "###'=%(#(###%)%,#$###%.%(#(###%)%&#*###%'%*#&###%+%(#(###%)%*#&###%+%(#(###%)%&#*###%'%$#,###%%%,#$###%.%(#(###%)%&#*###%'%,#$###%.%,#$###%.%,#$###%.%&#*###%'%,#$###%.%,#$###%.%*#&###%+%(#(###%)%,#$###%.%&#*###%'%&#*###%'%,#$###%.$[#8###$]$|#2###$}%*#&###%+%,#$###%.$;#>###$<%(#(###%)%$#,###%%%(#(###%)%,#$###%.%*#&###%+%,#$###%.%&#*###%'%(#(###%)%*#&###%+$^#6###$_%$#,###%%$[#8###$]%&#*###%'%(#(###%)$|#2###$}%,#$###%.%$#,###%%%&#*###%'$[#8###$]%(#(###%)%,#$###%.$[#8###$]%,#$###%.%&#*###%'%,#$###%.%,#$###%.%,#$###%.%*#&###%+%&#*###%'%(#(###%)%&#*###%'%,#$###%.%,#$###%.%$#,###%%%,#$###%.$|#2###$}%,#$###%.%,#$###%.%(#(###%)%,#$###%.%$#,###%%%,#$###%.%(#(###%)$|#2###$}%,#$###%.%,#$###%.%*#&###%+%,#$###%.%(#(###%)%,#$###%.%&#*###%'%&#*###%'%,#$###%.$|#2###$}%&#*###%'%$#,###%%%,#$###%.$5#*###&)%##.###%$#,#>####1#3#*###&($|#2###$}#^#$###%6%%#+###%&#*#&###$(%%#$###)>%+#%###%,$4#$###(0%(#(###%)#'#$####,#2#)###%{$?#:###$@$##*###'@#.#%####4%,#$###%.%,#$###%.###$####'#~#(###%+#%#>###$<%&#*###%'#:#*###('%)#'###%*#8#&###$1%)#'###%*#&#6###$]$%#$###$=$4#`###$5$4#(###&#$[#'###,%%*#&###%+#1#$###%%$2#6###)*$:#)###&#$|#2###$}%)#$###*=$:#?###$;$(#$###$3#=#7###$1%,#$###%.#4#$###$:#0#<####[$8#&###.^$:#*###%~$5#_###$6#^#$###']$:#7###+9$3#9###$}#1#%###%?%+#%###%,#$#*###&,#&#*###2(#=#(###$)%'#)###%(%&#*###%'#1#$###$}%*#&###%+#'#2###'|%&#*###%'%&#*###%'#|#$###$2#0#&###0($+#,###${%(#(###%)#'#*###'*#<#%###2$%+#%###%,#*#*###')%,#$###%.#5#$####8###%###2}%'#)###%(#2#$###+^$##&###$*$&#$###.,$@#9###$[#`#$###0=%(#'###%_%&#*###%'#&#&###%5#'#&###%;$~#&###4`$2#%###),%$#,###%%#,#2###$_$7#6###48%,#$###%.###&###.:$@#%###*<###%###(;$~#0###%##8#2###*^#]#%###$($(#3###8~$@#&###3~%&#*###%'#)#(####;#7#,###&;$|#.###,~%*#&###%+#%#(###?~$]#&###13%*#&###%+#]#$###)9%(#(###%)$##$###))#7#0###47$:#?###$;$|#2###$}#8#&###7}$0#)###,_$##'###([$9#@###$:#?#$###)^$,#*###2:#[#(###^_$_#'###&]%'#)###%(#(#&####5#:#(###?6$=#%###1<$}#(###28$,#$###'9$9#4###*[$@#9###$[#8#$###$3#(#%###%^$0#~###$1#>#$###20$1#$###;6$.#%###;$%'#$###`1%$#,###%%#%#,###*$$?#&###'$%##.###%$#,#2###^_$@#9###$[#&#0###.^%*#&###%+###&###&}$5#,###&[$$#.##$(,#$#,###1.$*#*###@~#0#3###4'$7#0###:}$7#$##$5*#_#8###(4$^#*###@(#^#(##%+}$4#`###$5#_#6###+0$+#%###*~#3#*###$]#7#$###$*$&#0##$*4$~#'##%&9$(#,###%*#&#1##%$|$~#$##$[|#]#)###?$$$#$##'1|$`#4###${#3#*##%+0#<#1###*0$5#'##&']$,#5##+^=$4#`###$5#_#0###,9${#)##03`#]#2##?>6#<#0##),:#+#&##$_]#)#)#&89~$?#1".toList
def d189:List d1:=
  N5.d85 d188.n0 7140 "#]#>#;#8#5#3#1#.#,#+#*#)#(#'#'#&#&#&#%#%#%#%#$#$".toList
def row085:d3:= {
  height:= d188,
  goods:= d187,
  layers:= d189
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d186:d98 row085 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d23:
    ∀ n j:ℕ,1 ≤ 85 ∧ 85 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 85 ≤ p ∧ p ∣ Nat.choose n 85 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d186 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d192:d5:= { i:= 86,r:= 28,s:= 59,n0Power10:= 10 }
def d191:List d4:=
  N5.d84 [] 0 "###'?%.#$###%0%,#%###%.%(#)###%)%,#%###%.%*#'###%+%,#%###%.%0#####%1%,#%###%.%*#'###%+%(#)###%)%&#+###%'$|#3###$}%,#%###%.%,#%###%.%,#%###%.%&#+###%'%,#%###%.%,#%###%.$`#5###${%0#####%1%&#+###%'%&#+###%'$|#3###$}%&#+###%'%,#%###%.$[#9###$]$|#3###$}%*#'###%+%,#%###%.%0#####%1%$#.###%%%,#%###%.%0#####%1%,#%###%.%,#%###%.%,#%###%.%*#'###%+%0#####%1%,#%###%.%&#+###%'%*#'###%+%0#####%1%,#%###%.%$#.###%%%(#)###%)%,#%###%.%,#%###%.%*#'###%+%,#%###%.%0#####%1%,#%###%.%,#%###%.%*#'###%+%,#%###%.$~#1###%#%,#%###%.%*#'###%+%,#%###%.%0#####%1%,#%###%.$|#3###$}$;#?###$<%&#+###%'%,#%###%.$`#5###${%0#####%1%,#%###%.$`#5###${%&#+###%'%(#)###%)%&#+###%'%$#.###%%%,#%###%.%0#####%1%&#+###%'%&#+###%'%*#'###%+%0#####%1%,#%###%.%*#'###%+$~#1###%#%*#'###%+%,#%###%.%(#)###%)%,#%###%.%$#.###%%%0#####%1%,#%###%.#0#%###&`$1#,###$:%.#$###%0$`#%###,6%,#%###%.$4#%###$~#1#&####{$4#%###$^#7#$####;%)#(###%*#'#%####+#3#)###%{$@#:###$[$##+###'?#0#%####4${#$###%.%.#$###%0$&#%###%0#&#>###$<%'#*###%(#:#+###(,%$#.###%%#8#'###$0%*#'###%+#&#7###$[$&#$###$=$5#`###$6$4#)###('#)#,###)&$~#1###%#$4#3###&'$3#6###,*$}#2###$~%)#%###*<$;#?###$<$(#%###$2#>#7###$@#:#5###$6#_#%###$~#1#<####3%'#*###%(#)#####,%$;#*###%~$6#_###$7#<#%###'[$;#7###+9$4#9###$}#2#%###%?%,#%###%.#$#####&+#'#*###0;%*#'###%+#&#9####7%(#)###%)%&#+###%'#1#%###$|%+#&###%,#'#####'{%'#*###%($(#+###$6#1#.###$~#1#&###.&%*#'###%+%$#.###%%#~#)###($#=#%###00#?#)###$@%,#%###%.#*#+###':%+#&###%,#%#+####'#$#%###2}%(#)###%)#2#%###+]$$#&###$*$'#$###.,$[#9###$]#`#%###0<%)#'###*3#(#&###%0###%####0%##&###;(%$#.###%%#,#3###$^$8#6###&($:#$###13%.#$###%0###'###.#%,#%###%.#$#+###({#$#%###(;%##0###%$#8#3###*]#^#%###$($)#3###8~$[#&###3~%'#*###%(#0#)####:#8#,###&;$}#.###,~%+#&###%,#%#)##$%1#{#&###$.$$#+###*7%)#(###%*$##%###'2%)#(###%*#'#?###,.$1#0###(^$;#?###$<$|#3###$}#8#'###7|$1#)###,_$$#'###)1$<#'###*^$.#*###2:#]#(###7<$2#%###1+$`#'###&]%(#)###%)#(#'####4#;#(###?6$>#%###1<$~#(###7%$:#4###*[$[#9###$]#8#%###$2#)#%###65$2#$###;6$0#%###;$%(#$###94#(#)####5%$#.###%%#,#.###<?#[#(###_?$[#9###$]#&#####5}$6#,###&[$%#.###'&#_#*###$5#`#'##$.|%+#&###%,#%#####?^#1#3###4'$8#0###:}$8#$##$5*$]#8###$^#7#)###&;$_#*###*7$0#.###8=#_#(##%+}$5#`###$6#_#7###7$#8#$###$*$'#0###.'$?#2###;|#2#$###03%##'##%(@#'#1##%$|%.#$###%0###%##$?<#^#)###?$$%#$##&*##)#8##$(|${#4###$|#3#+##%+.#=#1###*0$6#'##&']$.#5##+^?$3#|###$4#'#1###,8$|#)#$$&1#=#0##),:#,#&##$_]#*#)#&89~$@#1".toList
def d193:List d1:=
  N5.d85 d192.n0 7310 "#[#=#9#6#4#2#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$".toList
def row086:d3:= {
  height:= d192,
  goods:= d191,
  layers:= d193
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d190:d98 row086 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d24:
    ∀ n j:ℕ,1 ≤ 86 ∧ 86 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 86 ≤ p ∧ p ∣ Nat.choose n 86 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d190 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d196:d5:= { i:= 87,r:= 28,s:= 60,n0Power10:= 10 }
def d195:List d4:=
  N5.d84 [] 0 "###'[%,#&###%.%,#&###%.%(#*###%)%,#&###%.%*#(###%+%,#&###%.%0#$###%1%,#&###%.%*#(###%+%(#*###%)%&#,###%'$|#4###$}%,#&###%.%,#&###%.%,#&###%.%&#,###%'%,#&###%.%,#&###%.$`#6###${%0#$###%1%&#,###%'%&#,###%'$|#4###$}%&#,###%'%,#&###%.$[#:###$]$|#4###$}%*#(###%+%,#&###%.%0#$###%1%$#0###%%%,#&###%.%0#$###%1%,#&###%.%,#&###%.%,#&###%.%*#(###%+%0#$###%1%,#&###%.%&#,###%'%*#(###%+%0#$###%1%,#&###%.%$#0###%%%(#*###%)%,#&###%.%,#&###%.%*#(###%+%,#&###%.%0#$###%1%,#&###%.%,#&###%.%*#(###%+%,#&###%.$~#2###%#%,#&###%.%*#(###%+%,#&###%.%0#$###%1%,#&###%.$|#4###$}$;#@###$<%&#,###%'%,#&###%.$`#6###${%0#$###%1%,#&###%.$`#6###${%&#,###%'%(#*###%)%&#,###%'%$#0###%%%,#&###%.%0#$###%1%&#,###%'%&#,###%'%*#(###%+%0#$###%1%,#&###%.%*#(###%+$~#2###%#%*#(###%+%,#&###%.%(#*###%)%,#&###%.%$#0###%%%0#$###%1%,#&###%.%,#&###%.$|#4###$}#~#(###$*%0#$###%1$,#&###%[%'#$###)>%.#%###%0#+#&###'=#8#$####;%*#(###%+#'#&####*#4#)###&2%+#'###%,#&#,###&[#1#%####4%0#$###%1%,#&###%.$&#&###%.#'#>###$<%(#*###%)#:#,###(%$9#'###$}#3#)###$:%+#'###%,#&#8###&3$6#`###$7$4#*###0)%##1###%$$(#4###1.$~#2###%#%)#&###+%%,#&###%.#%#,####,#?#7###$1%0#$###%1#4#&###$8$?#<###$@#~#$###1`$5#{###$6#<#&###'@$<#7###+9$5#9###'=%.#%###%0#$#$###3]%+#'###%,#&#:####6%)#)###%*%&#,###%'#1#&###${%,#&###%.#%#$###'`%(#*###%)$(#,###4;%)#)###%*#~#*###,&#{#,###+}%.#%###%0#$#,###''%0#$###%1#8#&###3<$|#3###.@$%#&###$*$(#$###.1$?#<###$@#;#&###0;%*#'###%_%(#*###%)#&#(###@&%&#,###%'#+#4###$]$9#6###&($;#$###13%0#$###%1###(###,~%.#%###%0#$#,###(`#%#%###(;%$#0###%%#.#4###*[#_#%###$($*#3###8~$]#&###4'%+#'###%,#&#4####1#9#,###2:%,#&###%.#%#*##$%0%,#&###%.#%#&###)7%*#(###%+#'#&###'1%*#(###%+#'#@###,,$2#0###(^$<#?###$=$|#4###$}#8#(###7{$2#)###,_$%#'###([$;#@###$<#?#$###)[$0#*###2:#^#(###7<$3#%###1+${#'###&]%)#)###%*#(#(####3#<#(###?6$?#%###1<%##(###28$0#$###'9$;#4###*[$]#9###$^#8#&###$1#*#%###%^$2#~###$3#>#&###2,$3#$###;6$1#%##$(5#)#)####5%%#.###%&#,#0###,4%&#,###%'#%#0###)~$[#&###(*#]#(###_?$]#9###$^#&#$###9>$&#.###'&#`#*###$5#{#'##$.|%,#&###%.#%#$###?]#2#3###4'$9#0###:}$9#$##$56#<#]###`.#`#(##%+}#|#`###87#9#$###00$@#2###;|#3#$###03%$#'##%&9$*#,###%*#(#1##%&^#(#$##$@$#_#)###?$$&#$##&*##*#8##$(|$|#4###$}#0#,##%+,#>#1###*0$7#'##&7|$5#$#$6})#+#)#&89~$[#1".toList
def d197:List d1:=
  N5.d85 d196.n0 7482 "#?#;#8#5#2#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$#$".toList
def row087:d3:= {
  height:= d196,
  goods:= d195,
  layers:= d197
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d194:d98 row087 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d25:
    ∀ n j:ℕ,1 ≤ 87 ∧ 87 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 87 ≤ p ∧ p ∣ Nat.choose n 87 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d194 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d200:d5:= { i:= 88,r:= 29,s:= 61,n0Power10:= 9 }
def d199:List d4:=
  N5.d84 [] 0 "###'^%+#(###%,%,#'###%.%(#+###%)%,#'###%.%2#####%3%,#'###%.%,#'###%.%,#'###%.%&#.###%'%(#+###%)%&#.###%'$|#5###$}%,#'###%.%,#'###%.%,#'###%.%2#####%3%,#'###%.%0#%###%1%2#####%3%0#%###%1%&#.###%'%*#)###%+%0#%###%1%2#####%3$~#3###%#%*#)###%+$^#9###$_%2#####%3%&#.###%'%(#+###%)%$#1###%%%0#%###%1%,#'###%.%,#'###%.%,#'###%.%&#.###%'%2#####%3%,#'###%.%0#%###%1%,#'###%.%&#.###%'%2#####%3%0#%###%1%,#'###%.%$#1###%%%0#%###%1%&#.###%'%,#'###%.%2#####%3%(#+###%)%&#.###%'%$#1###%%%,#'###%.$[#;###$]%(#+###%)%2#####%3$^#9###$_$|#5###$}%2#####%3%,#'###%.%,#'###%.%,#'###%.$[#;###$]%0#%###%1%,#'###%.%$#1###%%%0#%###%1%2#####%3%0#%###%1%,#'###%.%$#1###%%%,#'###%.%0#%###%1%&#.###%'%&#.###%'%2#####%3%(#+###%)%,#'###%.%2#####%3%,#'###%.%,#'###%.%0#%###%1%2#####%3%0#%###%1%*#)###%+%(#+###%)%2#####%3%0#%###%1%,#'###%.%*#)###%+$`#'###,4%0#%###%1#+#'###'<#9#$####;%+#(###%,#'######)#5#)###%{$]#:###$^$##.###'=#2#%####4$}#$###%.%1#$###%2$&#'###'.$[#;###$]#:#####(*%&#.###%'#&#)###(+$(#$###$=$7#`###$8$4#+###0(%$#1###%%$,#5###1,%##2###%$$9#'###*:$=#?###$>$(#'###$0#@#7###$1%1#$###%2#4#'###$7$@#<###$[#;#%###,^$=#*###%~$8#_###$9#<#####2,$6#9###$}#4#%###%?%0#%###%1#$#%###&)#)#*###0;%,#'###%.#&#;####5%*#)###%+#(#.###&~%.#&###%0#'#%###'_%)#*###%*$$#####$4#3#.###$~#3#&###1*#,#)####_%+#(###%,#'#####''#?#%###'&#|#,###*+#[#)###$@%0#%###%1#*#.###'8%.#&###%0#(#####3+$~#3###%##(#####+@$&#&###$*$)#$###.1$@#<###$[#`#'###7}#*#&###=@%&#.###%'#+#5###'{$<#$###13%1#$###%2###)###,}%0#%###%1#$#.###05%%#0###%&#%#####+`$+#3###|}%)#*###%*#0#+####8#:#,###2:$<#&##$(0%(#+###%)#*#'###(`%+#(###%,$##'###)&#.#0###,>$3#0###(^$=#?###$>#>#5###9^$3#)###,_$&#'###3($1#*###2:#_#(###7<$4#%###1+$|#'###`^$@#%###1<%$#(###7%$<#4###*[$^#9###$_#8#'###$0#+#%###%^$3#~###$4#>#'###}>$2#%##$(5#*#)####5%&#.###%'#,#####<=#^#(###_?$^#9###$_#&#%###5{$8#,###&[$'#.###'&#{#*###$5#|#'##$.|%.#&###%0#%#%###?[#3#3##%58#=#]###`.#{#(##%+}#}#`###87#:#$###$*$)#0###{$#4#$###03%%#'##)>;$'#$##&*##+#8##$(|$}#4###$~#3####%++#?#1###*0$8#'#$21@#?#0##+'2#,#)".toList
def d201:List d1:=
  N5.d85 d200.n0 7656 "#>#9#6#3#1#.#+#*#)#(#'#'#&#&#%#%#%".toList
def row088:d3:= {
  height:= d200,
  goods:= d199,
  layers:= d201
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d198:d98 row088 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d26:
    ∀ n j:ℕ,1 ≤ 88 ∧ 88 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 88 ≤ p ∧ p ∣ Nat.choose n 88 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d198 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d204:d5:= { i:= 89,r:= 29,s:= 62,n0Power10:= 9 }
def d203:List d4:=
  N5.d84 [] 0 "###'`%2#$###%3%,#(###%.%0#&###%1%,#(###%.%2#$###%3%0#&###%1%,#(###%.%*#*###%+%0#&###%1%2#$###%3%0#&###%1%,#(###%.%,#(###%.%2#$###%3%,#(###%.%0#&###%1%,#(###%.%,#(###%.%*#*###%+%(#,###%)%2#$###%3$~#4###%#%2#$###%3$~#4###%#$[#<###$]%2#$###%3%,#(###%.%0#&###%1%,#(###%.%2#$###%3%,#(###%.%,#(###%.%,#(###%.%&#0###%'%,#(###%.%0#&###%1%*#*###%+%(#,###%)%2#$###%3$~#4###%#%,#(###%.%$#2###%%%,#(###%.%,#(###%.%0#&###%1%,#(###%.%2#$###%3%(#,###%)%&#0###%'%,#(###%.%2#$###%3$~#4###%#%,#(###%.%,#(###%.%2#$###%3%(#,###%)$|#6###$}%2#$###%3%,#(###%.%,#(###%.%,#(###%.$[#<###$]%0#&###%1%,#(###%.%$#2###%%%0#&###%1%2#$###%3%0#&###%1%,#(###%.%$#2###%%%,#(###%.%0#&###%1%&#0###%'%&#0###%'%2#$###%3%(#,###%)%,#(###%.%2#$###%3%,#(###%.%,#(###%.%0#&###%1%2#$###%3%0#&###%1%*#*###%+%(#,###%)%2#$###%3%0#&###%1%,#(###%.%*#*###%+%,#(###%.%0#&###%1$~#$###']%1#%###%2$4#(###';%2#$###%3###*###&8$^#:###$_$##0###)'#{#(###$*%2#$###%3$&#(###',$]#;###$^#)#$###(#%.#'###%0#,#*###$+#^#'###&~$)#$###$=$8#`###$9$4#,###0'%%#1###%&$,#6###&$$6#6###,*%$#2###%%%)#(###*9$>#?###$?$(#(###$.#[#7###$1%2#$###%3#4#(###$6$[#<###$]#~#&###,]$>#*###%~$9#_###$:#^#$###'>$>#7###+9$7#9###$}#5#%###%?%1#%###%2#$#&###3@%.#'###%0#&#<###$*#5#(###$8%2#$###%3###$###$8%0#&###%1#'#&###'^%*#*###%+$$#$###$3#4#.###$~#4#&###0(%(#,###%)%'#(###)&#@#%###'&#}#,###+}%1#%###%2#*#0###'%%2#$###%3#8#(###32%+#)###%,#(#$###+?$'#&###$*$*#$###.1$[#<###$]#;#(###09%,#'###%_%*#*###%+#&#$####)###(###%)#+#&###=?%(#,###%)#+#6###$@$;#6###&($=#$###13$,#$###10%1#%###%2#$#0###(^#'#%###(;%&#0###%'#%#$###*?#{#%###$($,#3###8~$_#&###3~%*#*###%+#0#,####7#;#,###2:%0#&###%1#%#,##$%,%0#&###%1#]#(###)5%,#(###%.$##(###'.%,#(###%.#'#$###,*$4#0###(^$>#?###$?$|#6###$}#8#$###7_$4#)###,_$'#'###)1$^#'###*^$2#*###`*$5#%###1+$}#'###&]$)#)###]$$[#%###1<%%#(###28$2#$###'9$=#4###*[$_#9###$`#8#(###$.#,#%##$%{$3#%##$(5#+#)####5%'#.###%(#,#$###<<#_#(###_?$_#9###$`#&#&###=?#|#*##$12%0#&###%1#%#&###?@#4#3###4'$;#0##%$4#>#]###`.#|#(##%+}#~#`###87#;#$###$*$*#0###.'$]#2###;|#5#$###03%&#'##%&9$,#,##&{$#{#)###?$$(#$##&*##,#8##$(|$~#4###%##3#$##%+*#@#1###*0$9#'##&']$2#5#$.*}#@#0##),:#1#&##$_]#.#)".toList
def d205:List d1:=
  N5.d85 d204.n0 7832 "#<#8#5#2#0#,#*#)#(#'#'#&#&#%#%#%#$".toList
def row089:d3:= {
  height:= d204,
  goods:= d203,
  layers:= d205
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d202:d98 row089 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d27:
    ∀ n j:ℕ,1 ≤ 89 ∧ 89 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 89 ≤ p ∧ p ∣ Nat.choose n 89 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d202 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d208:d5:= { i:= 90,r:= 29,s:= 62,n0Power10:= 10 }
def d207:List d4:=
  N5.d84 [] 0 "###'|%3#$###%4%4#####%5%2#%###%3%4#####%5$~#5###%#%4#####%5%2#%###%3%0#'###%1%4#####%5%4#####%5%,#)###%.%&#1###%'%2#%###%3%4#####%5$~#5###%#%4#####%5%2#%###%3%&#1###%'%0#'###%1%2#%###%3%4#####%5%0#'###%1%*#+###%+%,#)###%.%4#####%5%4#####%5%4#####%5%(#.###%)%4#####%5%4#####%5%,#)###%.%4#####%5%*#+###%+%,#)###%.%0#'###%1%*#+###%+%(#.###%)%4#####%5%2#%###%3%4#####%5%,#)###%.%0#'###%1%2#%###%3%,#)###%.%0#'###%1%4#####%5%*#+###%+%4#####%5$^#;###$_%$#3###%%%4#####%5%0#'###%1%4#####%5%4#####%5%2#%###%3%0#'###%1%4#####%5%2#%###%3%4#####%5%4#####%5%4#####%5%4#####%5%4#####%5$;#^###$<%&#1###%'%(#.###%)%4#####%5%2#%###%3%,#)###%.%4#####%5$|#7###$}%4#####%5%4#####%5$~#5###%#$?#?###$@%4#####%5%(#.###%)%$#3###%%%4#####%5%4#####%5%,#)###%.%&#1###%'%(#.###%)%2#%###%3%0#'###%1%,#)###%.%4#####%5%,#)###%.%4#####%5%&#1###%'%*#+###%+%0#'###%1#3#####(1%.#(###%0#;#%###&#$_#:###$`$##1###';%2#%###%3#$#####%>$'#(###%+#*#>###$<%+#*###%,#:#%###'~%0#'###%1#8#+###$*%0#'###%1#&#####&0$9#`###$:$4#.###(##.#,###)|%1#&###%2#1#####0'%%#2###%&%)#####*~%1#&###%2#%#1####)#]#7###$1%3#$###%4#4#)###$5#5#<####[$=#&###2]$:#_###$;#<#####'=$?#7###+9$8#9###'=%2#%###%3#$#'###&'#+#*###2(#]#(###$)%,#)###%.%4#####%5#######$7%1#&###%2#'#'###']%+#*###%,$(#%###24%0#'###%1#&#3####<%.#(###%0#'#%###+(%)#,###%*#+#'####0#6#(###)6%2#%###%3#*#1###'9%2#%###%3#$#####2_%,#)###%.#(#####+>$(#&###$*$+#$###.1$]#<###$^#`#)###08%.#'###,>#'#%####0%'#&###;'%)#,###%*#,#7###$?$<#6###%4###'###2'%3#$###%4###+###,{%2#%###%3#$#####(]#(#%###(;%'#0###%(#8#%###*>#|#%###$($.#3###8~$`#&###4{$$#0###$]#<#,###&;%%#.###%0#'#6###*>%1#&###%2#%#.##$%+%1#&###%2#%#####)4%.#(###%0$######',%.#(###%0#'#%###3~$?#?###$@$|#7###$}#8#%###7^$5#)###,_$(#'###)1$@#'###*^$3#*###2:#{#(###^_$~#'###&]%,#)###%.#(#+####0#?#(###?6$]#%###1<%&#(###7%$>#4###*[$`#9###${#8#)###$,#.#%###%^$5#~###$6#}#)###12$4$####$5#~#)##$)`%,#$###%3#$#(###8|#}#)###8'$_#&###(*#`#(###_?$`#9###${#&#####9;$)#.##$55%1#&###%2#%#'###(*#^#=###:8#5#3###4'$<#0###:}$<#$##$:;$}#*###*7$4#.###8=#}#(##%+}$9#`###$:#_#;###6|#<#$###$*$+#0###.'$^#2###|0%'#'##%(@#+#1##$8+%(#.###%)#(#%###69%'#$##$[|#|#)###?$$)#$##&*##.#8##$(|%##4###%$#0#%##%+)#[#1###*0$:#'##&']$3#5##,'<%$#)##1;|#$#)##.1:%##$##:34#2#&##$_]#0#)#&89~$_#1".toList
def d209:List d1:=
  N5.d85 d208.n0 8010 "#[#=#9#6#4#1#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$".toList
def row090:d3:= {
  height:= d208,
  goods:= d207,
  layers:= d209
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d206:d98 row090 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d28:
    ∀ n j:ℕ,1 ≤ 90 ∧ 90 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 90 ≤ p ∧ p ∣ Nat.choose n 90 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d206 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d212:d5:= { i:= 91,r:= 30,s:= 63,n0Power10:= 10 }
def d211:List d4:=
  N5.d84 [] 0 "###'~%2#&###%3%4#$###%5%2#&###%3%4#$###%5$~#6###%#%4#$###%5%2#&###%3%0#(###%1%4#$###%5%4#$###%5%,#*###%.%&#2###%'%2#&###%3%4#$###%5$~#6###%#%4#$###%5%2#&###%3%&#2###%'%0#(###%1%2#&###%3%4#$###%5%0#(###%1%*#,###%+%,#*###%.%4#$###%5%4#$###%5%4#$###%5%(#0###%)%4#$###%5%4#$###%5%,#*###%.%4#$###%5%*#,###%+%,#*###%.%0#(###%1%*#,###%+%(#0###%)%4#$###%5%2#&###%3%4#$###%5%,#*###%.%0#(###%1%2#&###%3%,#*###%.%0#(###%1%4#$###%5%*#,###%+%4#$###%5$^#<###$_%$#4###%%%4#$###%5%0#(###%1%4#$###%5%4#$###%5%2#&###%3%0#(###%1%4#$###%5%2#&###%3%4#$###%5%4#$###%5%4#$###%5%4#$###%5%4#$###%5$;#_###$<%&#2###%'%(#0###%)%4#$###%5%2#&###%3%,#*###%.%4#$###%5$|#8###$}%4#$###%5%4#$###%5$~#6###%#$?#@###$@%4#$###%5%(#0###%)%$#4###%%%4#$###%5%4#$###%5%,#*###%.%&#2###%'%(#0###%)%2#&###%3%0#(###%1%,#*###%.%4#$###%5%,#*###%.%4#$###%5%&#2###%'%*#,###%+%0#(###%1%4#$###%5%*#*###%.%4#$###%5###,####:#$#)###%{$`#:###${$##2###'~%4#$###%5%1#$###)6$_#;###$`#:#&###'}%1#'###%2#,#,###$)%1#'###%2#&#$###$<$+#$###$=$:#`###$;#_#0###0%%'#1###%($,#8###%~$8#6###,*%&#2###%'%)#$###*7$@#?###$[#>#*###%9%4#$###%5#4#*###$4$^#<###$_#~#(###,@$@#*###%~$;#_###$<#^#$###2)$9#9###$}#7#%###%4#$#&####0%3#%###%4#$#(###&&#,#*###0;%1#'###%2###>###$(%0#(###%1$<#$###&&%2#&###%3#'#(###'[%,#*###%.$(#&###$1#6#.###$~#6#&###0(%*#,###%+$.#*###)$#]#%###'&$##,###*+#_#)###$@%3#%###%4#*#2###'#%4#$###%5###*####2#&#%###2}%.#)###%0#2#$###*3#&#'###$.%2#&###%3#%#8###,($^#<###$_#`#*###07%0#'###%_%,#*###%.#)#$###'`%(#&###;'%*#,###%+#,#8###$>$=#6###%4#$#'####@$?#$###1?#~#$###0~%3#%###%4#$#$###([#)#%###(;%(#0###%)#.#&###*=#}#%###$($0#3###%5###'###69${#&###3~%,#*###%.#0#0###3#%2#&###%3#%#0##$%|#0#+####9${#+###*7%0#(###%1$##$###'+%0#(###%1#'#&###,($6#0###(^$@#?###$[$|#8###$}#8#&###7]$6#)###4;$?#@###$@#?#$###)=$4#*###2:#|#(###7<$7#%###1+%##'###&]%.#)###%0#(#,###?@$^#%###1<%'#(###7%$?#4###+[$+#$###%(#0#%###%^$6#~###$7#>#*###2($7#$###;6$5#%##$(5#.#)####5%)#.###%*#,#$###,0%*#,###%+#%#$###1%#{#(###_?${#9###$|#&#$###5^$;#,###*_#~#*###$5$##'##$.|%2#&###%3#%#(###?>#6#3###4'$=#0##%$4#@#]###`.#~#(##%+}$$#`###87#=#$###$*$,#0###.'$_#2###;|#7#$##%3|$0#,###%*#,#1##$8+%)#.###%*#(#&###84#,#$##$@$#}#)###?$$*#$##%'`###&##$%(#0#8##$(|%$#4###%%#3#&##%+(#]#1###*0$;#'##&']$4#5###3($9#$##+5:$8#|###$9#'#6##1`0#%#)##>64#]#0##),:#3#&##$_]#1#)#&89~$`#1".toList
def d213:List d1:=
  N5.d85 d212.n0 8190 "#?#;#8#5#2#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$#$".toList
def row091:d3:= {
  height:= d212,
  goods:= d211,
  layers:= d213
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d210:d98 row091 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d29:
    ∀ n j:ℕ,1 ≤ 91 ∧ 91 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 91 ≤ p ∧ p ∣ Nat.choose n 91 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d210 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d216:d5:= { i:= 92,r:= 30,s:= 64,n0Power10:= 9 }
def d215:List d4:=
  N5.d84 [] 0 "###($%1#(###%2%4#%###%5%2#'###%3%4#%###%5%6#####%7%4#%###%5%2#'###%3%6#####%7%$#5###%%%4#%###%5%6#####%7%,#+###%.%,#+###%.%4#%###%5%*#.###%+%4#%###%5%,#+###%.%0#)###%1%4#%###%5%2#'###%3%0#)###%1%,#+###%.%*#.###%+%(#1###%)%4#%###%5%2#'###%3%4#%###%5%6#####%7%*#.###%+%6#####%7%4#%###%5%,#+###%.%,#+###%.%4#%###%5%$#5###%%%6#####%7%4#%###%5%2#'###%3%6#####%7%,#+###%.%4#%###%5%2#'###%3%6#####%7%4#%###%5%,#+###%.%,#+###%.%4#%###%5%2#'###%3%,#+###%.%4#%###%5%0#)###%1%4#%###%5%4#%###%5%2#'###%3%6#####%7%4#%###%5%2#'###%3%6#####%7%*#.###%+%4#%###%5%6#####%7%2#'###%3%6#####%7%2#'###%3%4#%###%5%(#1###%)$|#9###$}%4#%###%5%4#%###%5%2#'###%3%4#%###%5%0#)###%1%,#+###%.%4#%###%5%4#%###%5%$#5###%%%6#####%7%2#'###%3%,#+###%.%&#3###%'%(#1###%)%2#'###%3%0#)###%1%,#+###%.%4#%###%5%,#+###%.%4#%###%5%&#3###%'%*#.###%+%6#####%7%,#+###%.%,#+###%.%4#%###%5%*#.###%+#)#%###$+${#:###$|#9#3###'9%4#%###%5#$#%####,%5#$###%6$&#####($$*#1###)'%*#.###%+#,#.###$(#{#'###)*%3#&###%4#%#'###.8%3#&###%4#)#%###$`$9#6###.4%(#1###%)#|#3###)+$[#?###$]$(#+###$*#_#7###$1$(#$###$`#;#%###$~$_#<###$`#;#)###1>$<#_###$=#<#%###';$[#7###+9$:#9###$}#8#%###%4#%#&####0%4#%###%5#$#####3=%2#'###%3#&#?###$'#8#(###$8#}#$###&{%3#&###%4#'#)###'@%.#*###%0$$#'###$0#7#.###$~#7#&###1*#2#)####_%1#(###%2#'#'###'##^#%###'&$$#,###*+#`#)###$@%4#%###%5#*#3###'4%3#&###%4#(#'###2{%0#)###%1#2#%###+<%3#&###%4#%#9###,'$_#<###$`#`#####06%1#'###(+###(###%)#0#&###%0#)#%####0%)#&###;(%*#.###%+#+#9###$=$>#6###%4#%#'####@$@#$###13%5#$###%6###.###,_%4#%###%5#$######9#$#.###(*#*#%###(;%)#0###%*#.#'###*<#~#%###$($1#3###%5#$#'###69$|#&###3~%.#*###%0#0#1####4#>#,###2:$@#&##$':%3#&###%4#]#%###*,%,#+###%.#*#+###&3%1#(###%2#'#'###,'$7#0###(^$[#?###$]$|#9###$}#8#'###7[$7#)###,_$*#'###)1$]#'###*^$5#*###2:#}#(###7<$8#%###1+%$#'###'=$;#9###$?#[#(###?6$_#%###1<%(#(###7%$@#4###*[$|#9###$}#8#+###$*#1#%###%^$7#~###$8#>#####2'$8#$###;6$6#%##$(5#0#)####5%*#.###%+#,#%###<9#|#(##$25$<#,###&[$+#.###'&$##*###$5$$#'##$.|%3#&###%4#%#)###?=#7#3##%58#[#]###`.$##(##%+}$%#`###9>$.#0###.'$`#2###;|#8#$###03%)#'##&=}%*#.###%+#(#'##%,4#~#)###?$$+#$##%'`#$#&##$%(#1#8##$(|%%#4###%&#3#'##%+'#^#1###*0$<#'##&']$5#5#$.*}#^#0##),:#4#&##$_]#2#)".toList
def d217:List d1:=
  N5.d85 d216.n0 8372 "#>#:#6#3#1#.#+#*#)#(#'#'#&#&#%#%#%".toList
def row092:d3:= {
  height:= d216,
  goods:= d215,
  layers:= d217
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d214:d98 row092 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d30:
    ∀ n j:ℕ,1 ≤ 92 ∧ 92 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 92 ≤ p ∧ p ∣ Nat.choose n 92 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d214 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d220:d5:= { i:= 93,r:= 30,s:= 65,n0Power10:= 9 }
def d219:List d4:=
  N5.d84 [] 0 "###(&%0#*###%1%4#&###%5%2#(###%3%4#&###%5%6#$###%7%4#&###%5%2#(###%3%6#$###%7%$#6###%%%4#&###%5%6#$###%7%,#,###%.%,#,###%.%4#&###%5%*#0###%+%4#&###%5%,#,###%.%0#*###%1%4#&###%5%2#(###%3%0#*###%1%,#,###%.%*#0###%+%(#2###%)%4#&###%5%2#(###%3%4#&###%5%6#$###%7%*#0###%+%6#$###%7%4#&###%5%,#,###%.%,#,###%.%4#&###%5%$#6###%%%6#$###%7%4#&###%5%2#(###%3%6#$###%7%,#,###%.%4#&###%5%2#(###%3%6#$###%7%4#&###%5%,#,###%.%,#,###%.%4#&###%5%2#(###%3%,#,###%.%4#&###%5%0#*###%1%4#&###%5%4#&###%5%2#(###%3%6#$###%7%4#&###%5%2#(###%3%6#$###%7%*#0###%+%4#&###%5%6#$###%7%2#(###%3%6#$###%7%2#(###%3%4#&###%5%(#2###%)$|#:###$}%4#&###%5%4#&###%5%2#(###%3%4#&###%5%0#*###%1%,#,###%.%4#&###%5%4#&###%5%$#6###%%%6#$###%7%2#(###%3%,#,###%.%&#4###%'%(#2###%)%2#(###%3%0#*###%1%,#,###%.%4#&###%5%,#,###%.%4#&###%5%&#4###%'%*#0###%+%6#$###%7%,#,###%.%,#,###%.%4#&###%5%*#0###%+%4#&###%5%,#,###%.#4#$###(<%6#$###%7$&#$###'(${#;###$|#)#(###'{%3#'###%4#,#0###$'#|#'###(<$<#`###$=#_#$###0#%)#1###%*$,#:###21%)#1###%*#|#4###)*$]#?###$^%$#,###%7%6#$###%7#4#,###$2$`#<###${#~#*###1=$=#_###$>#^#&###':$]#7###+9$;#9###'_%##&###5{%3#'###%4#&#@###$&#9#(###$8%6#$###%7###&###$6%2#(###%3#'#*###'?%0#*###%1$$#(###33%,#,###%.$.#$###.%$%#,###%7###(###)6%5#%###%6#*#4###&}%6#$###%7###$####0#+#%###2}%1#)###%2#(#&###,]$0#$###.1$`#<###${#`#$###3.%0#*###%1#&#&###?|%,#,###%.#+#:###$<$?#6###%4#&#'####@$[#$###13$2#$###10%5#%###%6#$#$####8#%#.###(*#+#%###(;%*#0###%+#%#(###*;$##%###$($2#3###%5#%#'###69$}#&###4'%3#'###%4#&#&####)#?#,###2:%4#&###%5#%#2##$%(%4#&###%5#%#&###)1%2#(###%3$##$###')%2#(###%3#'#(###,&$8#0###(^$]#?###$^$|#:###$}#8#(###7@$8#)###,_$+#'###)1$|#'###*^$6#*###`*$9#%###1+%%#'###&]$.#)##$'=%)#(###28$6#$###'9$[#4###*[$}#9###$~#8#,###$)#2#%###%^$8#~###$9#>#$###2&$9#$###;6$7#%##$(5#1#)####5%+#.###%,#,#&###<8#}#(###_?$}#9###$~#&#&###=;$$#*##$12%4#&###%5#%#*###?<#8#3###4'$?#0##%$4#]#]###`.$$#(##%+}$&#`###87#?#$###$*$0#0###.'${#2###;|#9#$###03%*#'##%&9$2#,##$:4%+#.###%,#(#(##%,3$##)##%^{#%#&##$%(#2#8##$(|%&#4###%'#0#(##%+&#_#1###*0$=#'##&']$6#5#$568#5#&".toList
def d221:List d1:=
  N5.d85 d220.n0 8556 "#<#8#5#2#0#,#*#)#(#'#'#&#&#%#%#%#$".toList
def row093:d3:= {
  height:= d220,
  goods:= d219,
  layers:= d221
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d218:d98 row093 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d31:
    ∀ n j:ℕ,1 ≤ 93 ∧ 93 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 93 ≤ p ∧ p ∣ Nat.choose n 93 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d218 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d224:d5:= { i:= 94,r:= 31,s:= 65,n0Power10:= 9 }
def d223:List d4:=
  N5.d84 [] 0 "###((%.#,###%0%4#'###%5%2#)###%3%4#'###%5%6#%###%7%4#'###%5%2#)###%3%6#%###%7%$#7###%%%4#'###%5%6#%###%7%8#####%9%0#+###%1%&#5###%'%*#1###%+%4#'###%5%,#.###%.%0#+###%1%4#'###%5%2#)###%3%0#+###%1%8#####%9%0#+###%1%8#####%9%4#'###%5%6#%###%7%2#)###%3%(#3###%)%4#'###%5%8#####%9%6#%###%7%8#####%9%6#%###%7%4#'###%5%8#####%9$^#?###$_%4#'###%5%2#)###%3%6#%###%7%4#'###%5%2#)###%3%,#.###%.%0#+###%1%&#5###%'%4#'###%5%*#1###%+%6#%###%7$[#[###$]%8#####%9%6#%###%7%,#.###%.%4#'###%5%8#####%9%(#3###%)%2#)###%3%6#%###%7%4#'###%5%2#)###%3%6#%###%7$`#=###${%6#%###%7%2#)###%3%6#%###%7%8#####%9%4#'###%5%4#'###%5%4#'###%5%6#%###%7%8#####%9%4#'###%5%4#'###%5$~#9###%#%8#####%9%0#+###%1%8#####%9%6#%###%7%4#'###%5%8#####%9%6#%###%7%4#'###%5%8#####%9%(#3###%)%,#.###%.%4#'###%5%,#.###%.%4#'###%5%&#5###%'%8#####%9%,#.###%.%(#3###%)%8#####%9%(#3###%)%*#1###%+%4#'###%5%,#.###%.%6#%###%7%4#'###%5#7#'####@%5#&###%6#%#%###''$|#;###$}#)#)###'`%4#'###%5#,#1###$&#}#'###&~$0#$###$=$=#`###$>$4#%###.~%*#1###%+$,#####%{$;#6###,*%)#2###%*%)#'###*4$^#?###$_$(#####%`%&#5###%'#4#.###$1${#<###$|#~#+###,=$^#*###%~$>#_###$?#<#'###'9$^#7###+9$<#9###$}#:#%###%4#'#&####0%6#%###%7#$#%###3;%4#'###%5#&#[###)6%5#&###%6#'#+###'>%1#*###%2$$#)###$,#9#.###$~#9#&###0($6#,###${%3#(###%4#'#)###&}#`#%###'&$&#,###%7#$#(###)6%6#%###%7#*#5###'2%5#&###%6#%#####2_%2#)###%3#2#####+:%5#&###%6#%#;###,%${#<###$|#`#%###04%3#'###(+#%#(###%)#2#&###=?%.#,###%0#+#;###$;$@#6###%4#'#'####@$]#$###13$3#$###10%6#%###%7#$#%####7#&#.###.]%+#0###%,#%#)###*:$$#%###$($3#3###%5#&#'###69$~#&###3~%1#*###%2#0#3####2#@#,###2:$]#&##$':%5#&###%6#]#'###**%0#+###%1#*#.###&1%3#(###%4#'#)###,%$9#0###(^$^#?###$_#>#;###^7$,#'###3($7#*###`*$:#%###1+%&#'###`^${#%###1<%*#(###>^$~#9###%##8#.###$(#3#%###%^$9#~###$:#>#%###}8$8#%##$(5#2#)####5%,#.###%.#,#'##$7*$~#9###%##&#'###8,###?###(1$%#*##$12%5#&###%6#%#+###?;#9#3###4'$@#0##%$4#^#]##&'+$'#`###87#@#$###$*$1#0###.'$|#2###|0%+#'##&=}%,#.###%.#(#)##%,2$$#)###0<###9##%8.#&#&##$%(#3#8##$(|%'#4###%(#3#)##%+%#`#1###*0$>#'##&']$7#5#$.*}#`#0##),:#6#&##$_]#4#)".toList
def d225:List d1:=
  N5.d85 d224.n0 8742 "#;#7#4#1#.#+#*#)#(#'#&#&#%#%#%#$#$".toList
def row094:d3:= {
  height:= d224,
  goods:= d223,
  layers:= d225
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d222:d98 row094 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d32:
    ∀ n j:ℕ,1 ≤ 94 ∧ 94 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 94 ≤ p ∧ p ∣ Nat.choose n 94 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d222 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d228:d5:= { i:= 95,r:= 31,s:= 66,n0Power10:= 9 }
def d227:List d4:=
  N5.d84 [] 0 "###(*%8#$###%9%6#&###%7%4#(###%5%8#$###%9%4#(###%5%4#(###%5%6#&###%7%4#(###%5%4#(###%5%8#$###%9%4#(###%5%4#(###%5%4#(###%5%4#(###%5%0#,###%1%8#$###%9%,#0###%.%0#,###%1%2#*###%3%4#(###%5%6#&###%7%8#$###%9%6#&###%7%8#$###%9%,#0###%.%4#(###%5%6#&###%7%8#$###%9%0#,###%1%,#0###%.%8#$###%9$~#:###%#%4#(###%5%$#8###%%%6#&###%7%8#$###%9%4#(###%5%0#,###%1%8#$###%9%,#0###%.%6#&###%7%8#$###%9%,#0###%.%(#4###%)%,#0###%.%4#(###%5%2#*###%3%,#0###%.%4#(###%5%0#,###%1%8#$###%9%4#(###%5%,#0###%.%6#&###%7%8#$###%9%,#0###%.%6#&###%7%8#$###%9%&#6###%'%6#&###%7%2#*###%3%6#&###%7%8#$###%9%4#(###%5%4#(###%5%4#(###%5%6#&###%7%8#$###%9%4#(###%5%4#(###%5$~#:###%#%8#$###%9%0#,###%1%8#$###%9%6#&###%7%4#(###%5%8#$###%9%6#&###%7%4#(###%5%8#$###%9%(#4###%)%,#0###%.%4#(###%5%,#0###%.%4#(###%5%&#6###%'%8#$###%9%,#0###%.%(#4###%)%8#$###%9%(#4###%)%*#2###%+%4#(###%5%,#0###%.%6#&###%7%4#(###%5%4#(###%5%2#*###%3#@#,###%6$}#;###$~#)#*###'_%5#'###%6#,#2###$%#~#'###&~$1#$###$=$>#`###$?$4#&###0]%6#&###%7#)#(###$]$<#6###,*%*#2###%+%)#(###%5###2###'}$_#?###$`%$#$###%5%8#$###%9#4#0###$0#:#<####[$]#&###2]$?#_###$@#<#(###'8$_#7###+9$=#9###$}#;#%###%4#(#&####0%7#%###%8#$#&###5'#|#(###$}#;#(###$8%8#$###%9###(###$2%6#&###%7#'#,###).#)#4###$~#:#.###$~#:#&###0($7#,###${%4#(###%5#'#*###&|#{#%###'&$'#,###%7#%#(###)6%7#%###%8#*#6###&{%8#$###%9#8#&###3*%3#)###%4#(#$###+9%6#&###%7#%#<###,$$|#<###$}#`#&###03%4#'###%_%2#*###%3#)#(###%)#3#&###%0#,#%####0%,#&###;'%0#,###%1#+#<###$:$[#6###%4#(#'###2'$4#$###10%7#%###%8#$#&####6#'#.###(*#.#%###(;%,#0###%.#%#*###*9$%#%###:'%##&###3~%2#*###%3#)#4####1#[#,###2:%6#&###%7#%#4##$%^%1#+###%2#*#&###(>%4#(###%5$##&###''%,#(###6.$_#?###$`#>#<###^6$.#'###)1$~#'###*^$8#*##$*4%'#'###&]$1#)###]$$|#%###?($8#$###'9$^#4###*[%##9###%$#8#0###$'#4#%###%9###?####.$:#~###$;#>#&###}7$9#%###=4###(###8|$&#)###.$%0#,###%1#%#(###0}$##(###_?%##9###%$#&#(###8+#$#?##$6>%6#&###%7#%#,###?:#:#3###4'$[#0##(>'#[#$###$*$2#0###.'$}#2###|0%,#'##%&9$4#,##$:4%.#.###%0#(#*##%,1$%#)###0<#$#9##&:4#4#8##$(|%(#4###%)#3#*##%41$?#'##&']$8#5#$.*}#{#0##+'2#5#)".toList
def d229:List d1:=
  N5.d85 d228.n0 8930 "#:#6#3#0#,#*#)#(#'#&#&#%#%#%#$#$#$".toList
def row095:d3:= {
  height:= d228,
  goods:= d227,
  layers:= d229
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d226:d98 row095 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d33:
    ∀ n j:ℕ,1 ≤ 95 ∧ 95 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 95 ≤ p ∧ p ∣ Nat.choose n 95 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d226 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d232:d5:= { i:= 96,r:= 31,s:= 67,n0Power10:= 8 }
def d231:List d4:=
  N5.d84 [] 0 "###(,%9#$###%:%4#)###%5%:#####%;%2#+###%3%:#####%;%:#####%;%6#'###%7%2#+###%3%4#)###%5%6#'###%7%:#####%;%:#####%;%8#%###%9%6#'###%7%8#%###%9%4#)###%5%0#.###%1%4#)###%5%2#+###%3%0#.###%1%:#####%;%,#1###%.%8#%###%9%4#)###%5%:#####%;%,#1###%.%(#5###%)%4#)###%5%8#%###%9%:#####%;%4#)###%5%:#####%;%:#####%;%4#)###%5%6#'###%7%4#)###%5%&#7###%'%4#)###%5%,#1###%.%:#####%;%8#%###%9%:#####%;%6#'###%7%4#)###%5%4#)###%5%:#####%;%8#%###%9%6#'###%7%,#1###%.%:#####%;%:#####%;$|#=###$}%2#+###%3%6#'###%7%:#####%;%4#)###%5%,#1###%.$`#?###${%6#'###%7%2#+###%3%6#'###%7%8#%###%9%:#####%;%4#)###%5%,#1###%.%6#'###%7%8#%###%9%:#####%;%6#'###%7%4#)###%5%:#####%;%4#)###%5%:#####%;%:#####%;%2#+###%3%:#####%;%:#####%;%,#1###%.%4#)###%5%0#.###%1%4#)###%5%4#)###%5%8#%###%9%,#1###%.%:#####%;%:#####%;%6#'###%7%4#)###%5%4#)###%5%:#####%;%4#)###%5%4#)###%5%:#####%;%,#1###%.%8#%###%9%:#####%;%:#####%;%5#####)#%0#.###%1#,#####$$$##'###(<$?#`###$@$4#'###.|%,#1###%.$,#%###2,%,#1###%.#|#####)'$`#?###${%$#%###%4$,#$###$`#?#%###$~$}#<###$~#;#.###1:$@#_###$[#<#####'7$`#7###2*%8#%###%9#$#'###5&#}#(###$}#<#(###$8$%#$###&{%7#&###%8#'#.###'<%3#*###%4#)#####55%1#'###.*$(#,###%7#&#(###)6%8#%###%9#*#####'3%8#%###%9#$#####2>%4#)###%5#(#####,?#'#$###.1$}#<###$~#;#####02%5#'###`'%0#.###%1#+#=###$9$]#6###%4#)#'####@$_#$###13$5#$###10%8#%###%9#$#'####5#(#.###(*#0#%###(;%.#0###%0#%#+###+=$5#3###%5#(#'###69%$#&###4'%6#'###%7#`#)###2=$_#&##$(0$_#+###+$%5#(###%6$##'###49$;#0###(^$`#?###${#>#=###^5$0#'###3($9#*###`*$<#%###7:###(###?6$}#%###^>$_#4###*[%$#9###%%#8#1###$&#5#%###%9#$#?##$=[#$#(###7$%4#)###%5#:#+###<[$$#(##$4}#%#?###(1$'#*##$25#{#*###@~#;#3##(9@$)#`##$[&%.#'##&=}%0#.###%1#(#+##%,0$&#)###0<#%#9##%8.#(#&##'7,#|#1###*0$@#'##&']$9#5#$710#6#)".toList
def d233:List d1:=
  N5.d85 d232.n0 9120 "#8#5#1#.#+#*#(#'#'#&#%#%#%#$".toList
def row096:d3:= {
  height:= d232,
  goods:= d231,
  layers:= d233
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d230:d98 row096 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d34:
    ∀ n j:ℕ,1 ≤ 96 ∧ 96 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 96 ≤ p ∧ p ∣ Nat.choose n 96 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d230 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d236:d5:= { i:= 97,r:= 32,s:= 68,n0Power10:= 8 }
def d235:List d4:=
  N5.d84 [] 0 "###(0%8#&###%9%4#*###%5%:#$###%;%2#,###%3%:#$###%;%:#$###%;%6#(###%7%2#,###%3%4#*###%5%6#(###%7%:#$###%;%:#$###%;%8#&###%9%6#(###%7%8#&###%9%4#*###%5%0#0###%1%4#*###%5%2#,###%3%0#0###%1%:#$###%;%,#2###%.%8#&###%9%4#*###%5%:#$###%;%,#2###%.%(#6###%)%4#*###%5%8#&###%9%:#$###%;%4#*###%5%:#$###%;%:#$###%;%4#*###%5%6#(###%7%4#*###%5%&#8###%'%4#*###%5%,#2###%.%:#$###%;%8#&###%9%:#$###%;%6#(###%7%4#*###%5%4#*###%5%:#$###%;%8#&###%9%6#(###%7%,#2###%.%:#$###%;%:#$###%;$|#>###$}%2#,###%3%6#(###%7%:#$###%;%4#*###%5%,#2###%.$`#@###${%6#(###%7%2#,###%3%6#(###%7%8#&###%9%:#$###%;%4#*###%5%,#2###%.%6#(###%7%8#&###%9%:#$###%;%6#(###%7%4#*###%5%:#$###%;%4#*###%5%:#$###%;%:#$###%;%2#,###%3%:#$###%;%:#$###%;%,#2###%.%4#*###%5%0#0###%1%4#*###%5%4#*###%5%8#&###%9%,#2###%.%:#$###%;%:#$###%;%6#(###%7%4#*###%5%4#*###%5%:#$###%;%4#*###%5%4#*###%5%:#$###%;%,#2###%.%8#&###%9%:#$###%;%:#$###%;%:#$###%;%(#6###%)%8#&###%9$.#*###%$$$#'###&~$3#$###$=$@#`###$[$4#(###0@%8#&###%9#)#*###$@$>#6###.4%.#1###%0#|#$###)&${#?###$|%$#&###%3$.#$###$`#@#%###$~$~#<###%##~#0###19$[#_###$]#<#$###'6${#7###+9$?#9###$}#=#%###%4#*#&####0%9#%###%:#$#(###5%#~#(###$}#=#(###$8%:#$###%;###*###$0%8#&###%9#'#0###';%4#*###%5#)#$###3.$9#,###${%6#(###%7#'#,###*}$)#,###%7#'#(###)6%9#%###%:#*#$###&_%:#$###%;#8#(###32%*#3###.@%8#&###%9#%#$###+~$~#<###%##;#$###01%6#'###%_%4#*###%5#)#$###%'#5#&###%;###&###;'%2#,###%3#+#>###$8$^#6###%4#*#'####@$`#$###13$6#$###10%9#%###%:#$#(####4#)#.###.]%0#0###%1#%#,###0%#)#'###`8%4#*###%5#)#6####.#$#,###2:%8#&###%9#%#6##$%[%3#+###%4#*#(###(<%6#(###%7$##(###'%%0#(###06$<#0###*;#9#9###^9$1#'###)1%$#'##$&#$=#%###5#$3#)###%:#$#(###?6$~#%###^>$`#4###*[%%#9###%&#8#2###$%#6#%###%9#%#?##$#2$;#%###=4#%#(###7$%5#)###%6#:#,##$75%%#9###%&#&#*###8)#&#?##$7[#|#*###@~#<#3###4'$^#0##((<$*#`###^]%##2###|0%0#'##&=}%1#.###%2#(#,##%,.$'#)##%^{#)#&##%.%#;#$##%+*#}#1###*0$[#'##&']$:#5#$.*}#}#0##+'2#7#)".toList
def d237:List d1:=
  N5.d85 d236.n0 9312 "#7#3#0#,#*#)#(#'#&#&#%#%#%#$".toList
def row097:d3:= {
  height:= d236,
  goods:= d235,
  layers:= d237
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d234:d98 row097 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d35:
    ∀ n j:ℕ,1 ≤ 97 ∧ 97 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 97 ≤ p ∧ p ∣ Nat.choose n 97 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d234 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d240:d5:= { i:= 98,r:= 32,s:= 68,n0Power10:= 9 }
def d239:List d4:=
  N5.d84 [] 0 "###(2%;#$###%<%:#%###%;%:#%###%;%<#####%=%4#+###%5%:#%###%;%:#%###%;%8#'###%9%4#+###%5%<#####%=%&#9###%'%8#'###%9%<#####%=%2#.###%3%4#+###%5%<#####%=%:#%###%;%:#%###%;%4#+###%5%8#'###%9%:#%###%;%6#)###%7%4#+###%5%:#%###%;%8#'###%9%<#####%=%8#'###%9%<#####%=%2#.###%3%<#####%=%8#'###%9%<#####%=%8#'###%9%<#####%=%4#+###%5%&#9###%'%4#+###%5%,#3###%.%:#%###%;%8#'###%9%<#####%=%:#%###%;%,#3###%.%4#+###%5%:#%###%;%8#'###%9%6#)###%7%,#3###%.%:#%###%;%:#%###%;$|#?###$}%2#.###%3%6#)###%7%:#%###%;%4#+###%5%,#3###%.$`#[###${%<#####%=%*#5###%+%6#)###%7%8#'###%9%:#%###%;%4#+###%5%,#3###%.%6#)###%7%8#'###%9%<#####%=%:#%###%;%,#3###%.%:#%###%;%4#+###%5%:#%###%;%:#%###%;%2#.###%3%:#%###%;%:#%###%;%<#####%=%4#+###%5%:#%###%;%:#%###%;%8#'###%9%<#####%=%&#9###%'%8#'###%9%<#####%=%2#.###%3%,#3###%.%<#####%=%:#%###%;$|#?###$}%&#9###%'%:#%###%;%,#3###%.%8#'###%9%<#####%=%8#'###%9%:#%###%;%<#####%=%8#'###%9%<#####%=%4#'###%_$4#$###$=$[#`###$]#_#####.`%0#1###%1$,#'###%]$?#6###,*%.#2###%0%)#%###*0$|#?###$}%$#'###%2%;#$###%<#4#3###$+%##<###%$#~#####,9$|#*###%~$]#_###$^#<#%###1~$@#9###$}#>#%###%4#+#&####0%:#%###%;#$#####37%8#'###%9#&######}#>#(###$8$'#$###&{%9#&###%:#'#1###':%5#*###%6$$#%###$(#=#.###$~#=#&###0(%3#,###%4$.#%###(_#~#%###'&$*#,###%7#(#(###)6%:#%###%;#*#%###',%9#&###%:#(#'###2@%6#)###%7#2#%###+6%9#&###%:#%#%###+}%##<###%$#`#%###00%7#'###(+#)#(###%)#6#&###%0%:#%###%;#$#+###8^%3#,###%4#,#?###$7$_#6###%4#+#'####@%;#$###%<###+###;%%:#%###%;#$######3#*#.###(*#2#%###(;%1#0###%2#%#.###*6%:#%###%;#$#'####~#*#'###69%&#&###3~%5#*###%6$&#####2^${#&##$(0#7#+####9%&#+###*7%7#(###%8$##)###'$%7#(###%8#'#.###+}$=#0###(^$|#?###$}#>#?##$*8$;#*###`*$>#%###1+%*#'###%:#%#&###$+$4#)###]$%##%###1<%0#(###7%${#4###+[$4#$###%(#7#%###%9#&#?####.$=#~###$>#>#)###}4$<#%##$(5%6#)###%7#:#.###<?$&#(###_?%&#9###%'#&#+###5<$]#,###%8#'#?###$,$3#.###%<###(###$6$)#*###$5$*#'###%,#3#&##$+>%9#&###%:#%#%###?7#=#3###4'$_#0##%$4#|#]##&'+$+#`###87#_#$###$*$5#0###.'%$#2##';,%2#.###%3#(#.##%,,$(#)###0<#'#9##%8.#*#&##$%(#7#8##$(|%+#4###%,#3#%##%*}#~#1###*0$]#'##&']$;#5#$.*}#~#0##),:#:#&##$_]#8#)".toList
def d241:List d1:=
  N5.d85 d240.n0 9506 "#<#7#4#1#.#+#*#)#(#'#&#&#%#%#%#$#$".toList
def row098:d3:= {
  height:= d240,
  goods:= d239,
  layers:= d241
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d238:d98 row098 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d36:
    ∀ n j:ℕ,1 ≤ 98 ∧ 98 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 98 ≤ p ∧ p ∣ Nat.choose n 98 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d238 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d244:d5:= { i:= 99,r:= 32,s:= 69,n0Power10:= 9 }
def d243:List d4:=
  N5.d84 [] 0 "###(4%<#$###%=%8#(###%9%:#&###%;%<#$###%=%4#,###%5%:#&###%;%:#&###%;%8#(###%9%4#,###%5%<#$###%=%&#:###%'%8#(###%9%<#$###%=%2#0###%3%4#,###%5%<#$###%=%:#&###%;%:#&###%;%4#,###%5%8#(###%9%:#&###%;%6#*###%7%4#,###%5%:#&###%;%8#(###%9%<#$###%=%8#(###%9%<#$###%=%2#0###%3%<#$###%=%8#(###%9%<#$###%=%8#(###%9%<#$###%=%4#,###%5%&#:###%'%4#,###%5%,#4###%.%:#&###%;%8#(###%9%<#$###%=%:#&###%;%,#4###%.%4#,###%5%:#&###%;%8#(###%9%6#*###%7%,#4###%.%:#&###%;%:#&###%;$|#@###$}%2#0###%3%6#*###%7%:#&###%;%4#,###%5%,#4###%.$`#]###${%<#$###%=%*#6###%+%6#*###%7%8#(###%9%:#&###%;%4#,###%5%,#4###%.%6#*###%7%8#(###%9%<#$###%=%:#&###%;%,#4###%.%:#&###%;%4#,###%5%:#&###%;%:#&###%;%2#0###%3%:#&###%;%:#&###%;%<#$###%=%4#,###%5%:#&###%;%:#&###%;%8#(###%9%<#$###%=%&#:###%'%8#(###%9%<#$###%=%2#0###%3%,#4###%.%<#$###%=%:#&###%;$|#@###$}%&#:###%'%:#&###%;%,#4###%.%8#(###%9%<#$###%=%8#(###%9%:#&###%;%<#$###%=%8#(###%9%<#$###%=%8#(###%9%<#$###%=%4#,###%5#%#&###&4###,###)&%1#1###%2$,#(###0}%0#2###%1$9#&###%1#'#2###(4%:#&###%;#}#$###$,%<#$###%=#4#4###$*%$#<###%%#~#$###17$^#_###$_#<#&###1}$[#9###'=%;#%###%<#$#$###36%9#'###%:#&#$####|#?#(###$:$&#&###&_%:#&###%;#'#2###'9%6#*###%7#)#&###3+$;#,###${%8#(###%9#'#0###)6###%###$5$+#,###%7#)#(###)6%;#%###%<#*#&###'+%:#&###%;#(#(###2|%.#3###%0#(#&###+5%:#&###%;#%#&###+|%$#<###%%#`#&###3'%6#*###%7#&#&###'2%;#%###%<#$#,###8]%4#,###%5#+#@###';%<#$###%=###,###,@%<#$###%=###(###,=%;#%###%<#$#$####2#+#.###.]%2#0###%3#%#0###*5%;#%###%<#$#(####}#+#'###`=%9#'###%:#`#,###({###6###*>%:#&###%;#%#$##$%?$|#+###+$%8#(###%9$##*###'#%2#(###06$>#0###(^$}#?###$~#>#@###^2$3#'###%<#$#*###&?%&#'###*^$<#*###`*$?#%###1+%+#'###%:#&#&###$+$5#)###%:#&#(###?6%$#%###?($<#$###'9$|#4###*[%'#9###%(#8#4###$##8#%###%9#'#?####.$>#~###$?#>#*##$;]#'#(###7$%7#)###%8#:#0###,4%4#,###%5#%#,###0_$'#(###_?%'#9###%(#&#,###8'#(#?###$,$4#.###%<#$#(###$6$*#*###$5$+#'###%,#4#&##$+>%%#&###]%#>#3###4'$`#0##%$4#}#]##&'+$,#`###87#`#$###$*$6#0###.'%%#2###|0%2#'##%&9$8#,##$:4%3#.###%4#(#0##%9_#(#9##%8.#+#&##$%(#8#8##$(|%,#4###%.#0#&##%*|$##1###*0$^#'#$:6&#9#)".toList
def d245:List d1:=
  N5.d85 d244.n0 9702 "#:#6#3#0#,#*#)#(#'#&#&#%#%#%#$#$#$".toList
def row099:d3:= {
  height:= d244,
  goods:= d243,
  layers:= d245
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d242:d98 row099 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d37:
    ∀ n j:ℕ,1 ≤ 99 ∧ 99 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 99 ≤ p ∧ p ∣ Nat.choose n 99 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d242 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d248:d5:= { i:= 100,r:= 33,s:= 70,n0Power10:= 8 }
def d247:List d4:=
  N5.d84 [] 0 "###(6%;#&###%<%8#)###%9%:#'###%;%<#%###%=%>#####%?%:#'###%;%4#.###%5%4#.###%5%4#.###%5%<#%###%=%>#####%?%<#%###%=%&#;###%'%>#####%?%:#'###%;%<#%###%=%>#####%?%4#.###%5%:#'###%;%:#'###%;%:#'###%;%(#9###%)%8#)###%9%<#%###%=%:#'###%;%4#.###%5%>#####%?%:#'###%;%<#%###%=%2#1###%3%<#%###%=%>#####%?%6#+###%7%>#####%?%,#5###%.%<#%###%=%:#'###%;%8#)###%9%:#'###%;%6#+###%7%>#####%?%4#.###%5%<#%###%=%:#'###%;%>#####%?%4#.###%5%<#%###%=%:#'###%;%8#)###%9%(#9###%)%>#####%?%6#+###%7%:#'###%;%4#.###%5%>#####%?%<#%###%=%>#####%?%,#5###%.%<#%###%=%8#)###%9%<#%###%=%>#####%?%<#%###%=%8#)###%9%<#%###%=%:#'###%;%,#5###%.%>#####%?%0#3###%1%>#####%?%:#'###%;%,#5###%.%:#'###%;%:#'###%;%<#%###%=%>#####%?%0#3###%1%:#'###%;%>#####%?%<#%###%=$|#[###$}%8#)###%9%<#%###%=%2#1###%3%,#5###%.%<#%###%=%:#'###%;$|#[###$}%&#;###%'%:#'###%;%>#####%?%<#%###%=%>#####%?%4#.###%5%<#%###%=%2#1###%3%4#.###%5%:#'###%;%<#%###%=%>#####%?%<#%###%=%>#####%?%)#%###*'%;#&###%<#)#%###$=$[#6###,*%1#2###%2%)#####*,$~#?###%#%$#)###%0$2#$###$`#^#%###$~#?#<###39$_#_###$`#<#'###'3$~#7###+9$]#9###$}#@#%###%4%;#&###%<#%#%###50$%#(###$}#@#(###$8$)#$###&{%;#&###%<#'#3###'8%7#*###%8#)#'###$&#?#.###$~#?#&###2.%5#'###)'$$#%###%=#$#%###$5$,#,###%7#*#(###)6%<#%###%=#*#'###'*%;#&###%<#(#####2>%8#)###%9#(#####+4%;#&###%<#%#####+{%%#<###%&#`#'###0,%9#'###(+#+#(###%)#8#&###%;#&#&###;(%4#.###%5#+#[###$5${#6###%4#.#'###%:#'#4###.9%=#$###%>###)###,<%<#%###%=#$#%####1#,#.###(*#4#%###(;%3#0###%4#%#####+9$9#3###%5#,#'###69%(#&###3~%7#*###%8$&#%###)&#$#6###*>$}#&##$(0%6#+###%7#*#+###(9%9#(###%:$##+###&~%3#(###6.$~#?###%##>#[###^1$4#'###%<#%#*###08$=#*##$2[#'#(###?6%%#%###^>$}#4###*[%(#9###%)#0#5###&8#(#?##$#2$>#%###=4#(#(###76#&#.###$6$+#)###=0$(#(###_?%(#9###%)#&#.###8&#)#?##$6>%;#&###%<#%#'###?5#?#3##(9@$.#`###^]%&#2###|0%3#'##&=}%4#.###%5#(####%,*$*#)###0<#)#9##&:4#9#8##$(|%.#4###%0#3#'##%*{$$#1###*0$_#'##&']$=#5#$.*}$$#0##),:#<#&##$_]#:#)".toList
def d249:List d1:=
  N5.d85 d248.n0 9900 "#9#5#2#.#+#*#(#'#'#&#%#%#%#$".toList
def row100:d3:= {
  height:= d248,
  goods:= d247,
  layers:= d249
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d246:d98 row100 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d38:
    ∀ n j:ℕ,1 ≤ 100 ∧ 100 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 100 ≤ p ∧ p ∣ Nat.choose n 100 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d246 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d252:d5:= { i:= 101,r:= 33,s:= 71,n0Power10:= 8 }
def d251:List d4:=
  N5.d84 [] 0 "###(8%:#(###%;%8#*###%9%:#(###%;%<#&###%=%>#$###%?%:#(###%;%4#0###%5%4#0###%5%4#0###%5%<#&###%=%>#$###%?%<#&###%=%&#<###%'%>#$###%?%:#(###%;%<#&###%=%>#$###%?%4#0###%5%:#(###%;%:#(###%;%:#(###%;%(#:###%)%8#*###%9%<#&###%=%:#(###%;%4#0###%5%>#$###%?%:#(###%;%<#&###%=%2#2###%3%<#&###%=%>#$###%?%6#,###%7%>#$###%?%,#6###%.%<#&###%=%:#(###%;%8#*###%9%:#(###%;%6#,###%7%>#$###%?%4#0###%5%<#&###%=%:#(###%;%>#$###%?%4#0###%5%<#&###%=%:#(###%;%8#*###%9%(#:###%)%>#$###%?%6#,###%7%:#(###%;%4#0###%5%>#$###%?%<#&###%=%>#$###%?%,#6###%.%<#&###%=%8#*###%9%<#&###%=%>#$###%?%<#&###%=%8#*###%9%<#&###%=%:#(###%;%,#6###%.%>#$###%?%0#4###%1%>#$###%?%:#(###%;%,#6###%.%:#(###%;%:#(###%;%<#&###%=%>#$###%?%0#4###%1%:#(###%;%>#$###%?%<#&###%=$|#]###$}%8#*###%9%<#&###%=%2#2###%3%,#6###%.%<#&###%=%:#(###%;$|#]###$}%&#<###%'%:#(###%;%>#$###%?%<#&###%=%>#$###%?%4#0###%5%<#&###%=%2#2###%3%4#0###%5%:#(###%;%<#&###%=%>#$###%?%<#&###%=%>#$###%?%<#&###%=%4#0###%5%>#$###%?%'#(###&:$]#6###.4%3#1###%4#|#&###(~%##?###%$%$#*###%.$3#$###$`#_#%###$~%&#<###%'#~#&###15$`#_###${#<#(###'2%##7###+9$^#9###$}#[#%###%4%<#&###%=#2#&###5.$&#(###$}#[#(###$8%>#$###%?###0###$*%<#&###%=#'#4###'7%8#*###%9#)#(###$%#@#.###$~#@#&###0($=#,###${%:#(###%;#'#2###)4#%#%###$5$.#,###%7#+#(###)6%=#%###%>#*#(###&@%>#$###%?#8#,###3$%9#)###%:#(#$###+3%<#&###%=#%#$###+`%&#<###%'#;#(###0+%:#'###%_%8#*###%9#)#(###%##9#&###%;#'#&###;'%6#,###%7#+#]###$4$|#6###%4#0#'####@%>#$###%?###0###,>$:#$###10%=#%###%>#$#&####0#.#.###(*#5#%###(;%4#0###%5#%#$###*3%=#%###%>#$#*####{#.#'###`8%8#*###%9#0#&###)%#%#6###*>%<#&###%=#%#&##$%=%7#+###%8#*#,###(8%:#(###%;$##,###&}%4#(###06$@#0###(^%##?###%$#>#]###^0$5#'###%<#&#*###&?%(#'##$&#$[#%###5#$7#)###%:#(#(###?6%&#%###?($>#$###'9$~#4###*[%)#9###%*#8#6####}#:#%###%9#)#?##$#2$?#%###=4#)#(###7$%9#)###%:#:#$##$71%)#9###%*#&#0###8%#*#?###(1$,#*##$12%<#&###%=#%#(###?4#@#3###4'$|#0##((<$0#`###^]%'#2###|0%4#'##&=}%5#.###%6#(#$##%,)$+#)###0<#*#9##%8.#.#&##%.%#?#$##%+*$%#1###*0$`#'##&']$>#5#$.*}$%#0##+'2#;#)".toList
def d253:List d1:=
  N5.d85 d252.n0 10100 "#8#4#1#,#*#)#(#'#&#&#%#%#%#$".toList
def row101:d3:= {
  height:= d252,
  goods:= d251,
  layers:= d253
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d250:d98 row101 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d39:
    ∀ n j:ℕ,1 ≤ 101 ∧ 101 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 101 ≤ p ∧ p ∣ Nat.choose n 101 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d250 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d256:d5:= { i:= 102,r:= 33,s:= 71,n0Power10:= 9 }
def d255:List d4:=
  N5.d84 [] 0 "###(:%9#*###%:%8#+###%9%:#)###%;%@#####%[%@#####%[%<#'###%=%:#)###%;%>#%###%?%:#)###%;%0#5###%1%@#####%[%2#3###%3%@#####%[%<#'###%=%>#%###%?%<#'###%=%@#####%[%@#####%[%4#1###%5%@#####%[%>#%###%?%<#'###%=%>#%###%?%:#)###%;%@#####%[%<#'###%=%@#####%[%@#####%[%@#####%[%:#)###%;%2#3###%3%6#.###%7%@#####%[%@#####%[%>#%###%?%<#'###%=%@#####%[%>#%###%?%<#'###%=%:#)###%;%@#####%[%@#####%[%:#)###%;%:#)###%;%>#%###%?%<#'###%=%@#####%[%8#+###%9%@#####%[%@#####%[%<#'###%=%4#1###%5%>#%###%?%<#'###%=%>#%###%?%,#7###%.%@#####%[%<#'###%=%4#1###%5%>#%###%?%<#'###%=%8#+###%9%<#'###%=%@#####%[%>#%###%?%<#'###%=%@#####%[%4#1###%5%>#%###%?%<#'###%=%:#)###%;%@#####%[%8#+###%9%<#'###%=%>#%###%?%<#'###%=%>#%###%?%6#.###%7%>#%###%?%:#)###%;%@#####%[%,#7###%.%<#'###%=%:#)###%;%@#####%[%@#####%[%@#####%[%:#)###%;%@#####%[%@#####%[%4#1###%5%:#)###%;%>#%###%?%@#####%[%@#####%[%<#'###%=%@#####%[%,#7###%.%8#+###%9%:#)###%;%0#5###%1%:#)###%;%>#%###%?#_#####+2%3#2###%4%)#%###**%$#?###%%%$#+###%,%?#$###%@#4#7###$'%'#<###%(#~#'###14${#_###$|#<#)####^###+###&8%$#7###+9$_#9###'=%>#%###%?#$#'###33%<#'###%=#&#'####_#]#(###$8$+#$###&{%=#&###%>#'#####'6%9#*###%:$$#)###3(%7#,###%8%'#)###10#,#(###)6%>#%###%?#*#)###'(%=#&###%>#(#%###2<%:#)###%;#(#%###+2%=#&###%>#%#%###+_%'#<###%(#`#####0*%;#'###,>%>#%###%?#$#####8?%7#,###%8#,#####$3$}#6###%4#1#'####@%?#$###%@###1###,=%?#$###%@#######.'%*#%###%5#0#.###(*#6#%###(;%5#0###%6#.#%###&[$$#&###%'#<#$###$7%>#%###%?#$#+####`#0#'###69%*#&###4'%<#'###%=#`#1###(^#&#6###*>%##&##$':%=#&###%>#%#####)&%;#(###%<$##.###(?#}#0###,>$[#0###(^%$#?###%%$|#^###$}#8#)###77$[#)###,_$6#'###%<#'#*###08$?#*###`*$]#%###1+%0#'###%:#)#&###$+$8#)###%:#)#(###?6%'#%###1<%4#(###7%%##4###*[%*#9###%+#8#7####|#;#%###%9#*#?####.$[#~###$]#>#.###1_$]#$###;6$@#%###=4#*#(###7$#:#)###${#_#)###8'%)#&###(*$*#(###_?%*#9###%+#&#####8$#+#?###$,$7#.###%<#'#(###$6$.#*###$5$0#'###%,#7#&##$,[$=#*###)6$(#=###:8#[#3###0,%3#'###&`$}#0##%$4$$#]##&'+$1#`###87#}#$###$*$9#0##$*4%5#'##&=}%6#.###%7#(#%##%,($,#)##%^{#0#&##%+%%1#4###%2#0#)##%*_$&#1###*0${#'##&']$?#5#$568#>#&##$_]#<#)".toList
def d257:List d1:=
  N5.d85 d256.n0 10302 "#<#8#4#1#.#+#*#)#(#'#&#&#%#%#%#$#$".toList
def row102:d3:= {
  height:= d256,
  goods:= d255,
  layers:= d257
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d254:d98 row102 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d40:
    ∀ n j:ℕ,1 ≤ 102 ∧ 102 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 102 ≤ p ∧ p ∣ Nat.choose n 102 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d254 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d260:d5:= { i:= 103,r:= 34,s:= 72,n0Power10:= 9 }
def d259:List d4:=
  N5.d84 [] 0 "###(<%8#,###%9%8#,###%9%:#*###%;%@#$###%[%@#$###%[%<#(###%=%:#*###%;%>#&###%?%:#*###%;%0#6###%1%@#$###%[%2#4###%3%@#$###%[%<#(###%=%>#&###%?%<#(###%=%@#$###%[%@#$###%[%4#2###%5%@#$###%[%>#&###%?%<#(###%=%>#&###%?%:#*###%;%@#$###%[%<#(###%=%@#$###%[%@#$###%[%@#$###%[%:#*###%;%2#4###%3%6#0###%7%@#$###%[%@#$###%[%>#&###%?%<#(###%=%@#$###%[%>#&###%?%<#(###%=%:#*###%;%@#$###%[%@#$###%[%:#*###%;%:#*###%;%>#&###%?%<#(###%=%@#$###%[%8#,###%9%@#$###%[%@#$###%[%<#(###%=%4#2###%5%>#&###%?%<#(###%=%>#&###%?%,#8###%.%@#$###%[%<#(###%=%4#2###%5%>#&###%?%<#(###%=%8#,###%9%<#(###%=%@#$###%[%>#&###%?%<#(###%=%@#$###%[%4#2###%5%>#&###%?%<#(###%=%:#*###%;%@#$###%[%8#,###%9%<#(###%=%>#&###%?%<#(###%=%>#&###%?%6#0###%7%>#&###%?%:#*###%;%@#$###%[%,#8###%.%<#(###%=%:#*###%;%@#$###%[%@#$###%[%@#$###%[%:#*###%;%@#$###%[%@#$###%[%4#2###%5%:#*###%;%>#&###%?%@#$###%[%@#$###%[%<#(###%=%@#$###%[%,#8###%.%8#,###%9%:#*###%;%0#6###%1%:#*###%;%>#&###%?%@#$###%[%<#(###%=#{#,###%|%4#2###%5%)#&###%+#+#2###'}%%#?###%&%$#,###%+%@#$###%[#4#8###$&%(#<###%)#~#(###13$|#_###$}#<#*####]#$#+###&8%%#7###+9$`#9###$}#^#%###%4%>#&###%?#2#(###3>%=#'###%>#&#(####^#^#(###$8%@#$###%[###$###$(%>#&###%?#'#$###'5%:#*###%;#)#*###$##]#.###$~#]#&###0($?#,###${%<#(###%=#'#$###&?$'#%###%=#'#%###$5$1#,###%7#.#(###)6%?#%###%@#*#*###&>%@#$###%[#8#$###2~%;#)###%<#(#&###+1%>#&###%?#%#&###+^%(#<###%)#`#$###0)%<#'###%[###'####&%:#*###%;#)#*###$}#;#&###%0%?#%###%@#$#$###8>%8#,###%9#+#$###$2$~#6###%4#2#'####@%@#$###%[###2###,<%@#$###%[###$###,9%?#%###%@#$#$####,#1#.###(*#7#%###(;%6#0###%7#.#&###&@$%#&###%'#=#$###$7%?#%###%@#$#,####_#1#'###69%+#&###3~%:#*###%;$&#(###)##'#6###*>%>#&###%?#%#$###$7#&#)##$$'%9#+###%:#*#0###(6%<#(###%=$##0###&{%6#(###06$]#0###(^%%#?###%&#>#_###^,$7#'###%<#(#*###&?%*#'###*^$@#*###`*$^#%###%[###+###,6%1#'###%:#*#&###$+$9#)###%:#*#(###?6%(#%###;2%&#>###%'#,#*####=###*###$$$@#$###'9%$#4###*[%+#9###%,#8#8####{#<#%###%9#+#?####.$]#~###$^#>#0###}.$[#%###=4#+#(###7$%;#)###%<#:#$###,0%8#,###%9#%#2###0@$+#(###_?%+#9###%,#&#$###57$|#,###%8#,#?###$,$8#.###%<#(#(###$6$0#*###$5$1#'###%,#8#&##$+>%>#&###%?#%#*###?2#]#3###0,%4#'###&`$~#0##%$4$%#]##&'+$2#`###87#~#$###$*$:#0###.'%)#2###|0%6#'##%&9$<#,##$:4%7#.###%8#(#&##%,'$.#)###0<#,#9##%8.#1#&##$%(#<#8##$(|%2#4###%3#3#*##%*^$'#1###*0$|#'##&']$@#5#$.*}$'#0##),:#?#&##$_]#=#)".toList
def d261:List d1:=
  N5.d85 d260.n0 10506 "#:#6#3#0#,#*#)#(#'#&#&#%#%#%#$#$#$".toList
def row103:d3:= {
  height:= d260,
  goods:= d259,
  layers:= d261
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d258:d98 row103 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d41:
    ∀ n j:ℕ,1 ≤ 103 ∧ 103 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 103 ≤ p ∧ p ∣ Nat.choose n 103 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d258 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d264:d5:= { i:= 104,r:= 34,s:= 72,n0Power10:= 10 }
def d263:List d4:=
  N5.d84 [] 0 "###(>%7#0###%8%8#.###%9%]#####%^%@#%###%[%@#%###%[%>#'###%?%:#+###%;%4#3###%5%]#####%^%@#%###%[%>#'###%?%]#####%^%@#%###%[%>#'###%?%@#%###%[%<#)###%=%@#%###%[%>#'###%?%@#%###%[%:#+###%;%]#####%^%8#.###%9%@#%###%[%]#####%^%4#3###%5%>#'###%?%]#####%^%>#'###%?%]#####%^%2#5###%3%@#%###%[%(#=###%)%@#%###%[%:#+###%;%@#%###%[%@#%###%[%:#+###%;%8#.###%9%]#####%^%4#3###%5%@#%###%[%@#%###%[%@#%###%[%>#'###%?%]#####%^%:#+###%;%:#+###%;%@#%###%[%:#+###%;%@#%###%[%8#.###%9%,#9###%.%:#+###%;%]#####%^%8#.###%9%6#1###%7%8#.###%9%]#####%^%@#%###%[%2#5###%3%@#%###%[%]#####%^%>#'###%?%]#####%^%>#'###%?%<#)###%=%>#'###%?%]#####%^%8#.###%9%@#%###%[%@#%###%[%<#)###%=%@#%###%[%:#+###%;%>#'###%?%]#####%^%@#%###%[%>#'###%?%]#####%^%4#3###%5%>#'###%?%]#####%^%:#+###%;%@#%###%[%@#%###%[%@#%###%[%:#+###%;%@#%###%[%@#%###%[%4#3###%5%:#+###%;%>#'###%?%@#%###%[%@#%###%[%<#)###%=%@#%###%[%,#9###%.%8#.###%9%:#+###%;%0#7###%1%:#+###%;%>#'###%?%]#####%^%:#+###%;%8#.###%9%]#####%^%)#'###*(%&#?###%'#>#.####`#.#7###$1%[#$###%]#4#####$%%)#<###%*#;#####,3%&#*###%]###=####*$}#_###$~#<#+####[#%#+###&8%&#7###+9${#9###$}#_#%###%4%?#&###%@#2#####&%#;#*###0;%>#'###%?#&#)####]%=#(###%>#'#3###%@%?#&###%@#'#%###'4%;#*###%<$]#+###%}#^#&###1*#>#)####_%=#(###%>#'#%###&>$(#%###%=#(#%###$5$2#,###%7#0#(###'@$*#)###$@%@#%###%[#*#+###'&#~#&###%2#5#%###2}%<#)###%=#2#'###*$#5#'###$.%?#&###%@#%#'###+?%,#9###%.#`#%###0(%=#'###%[#$#'###%6#1#(###'[%7#&###4`$`#%###).%8#.###%9#,#%####9###1####]%##6###%4#3#'####@%[#$###%]###3###,;%[#$###%]###%###,8%@#%###%[#$#%###(4#8#%###(;%7#0###%8#8#'###&?$&#&###'@$=#3###%5#2#'###3{#@#*###%'%5#2###%6#1#'###2%%;#*###%<#0#)###(~#(#6###*>%%#&##$':%?#&###%@#]#%###)$%=#(###%>$##1###(=#?#0###,>$^#0###(^%&#?###%'$|#`###$}#8#+###75$^#)###16#)#*###&?%'#'###*^$[#*###2:$.#(###2|###'###'?$_#%###%[#$#+###,6%2#'###'=%,#9###%.#8#5###>{%)#%###1<%6#(###,@%'#>###%(#,#####)*%%#4###*[%,#9###%.#8#9####`#=#%###%9%&#?###%'#>#1###1]$_#$###;6$]#%###;$%[#$###%]###%###6<%<#)###%=#:#%###;3%8#.###%9#,#%###5[###%###2:%,#9###%.#&#%###.0%?#&###%@###;###&5$}#,###%8#.#?###(1$1#*###$5$2#'###%,#9#&##$+>%?#&###%@#%#+###?1#^#3###*7$2$%###&[%5#'##%(.$&#]###`.$1#(##%+}$3#`###87$##$###$*$;#0###{$#_#$###03%7#'###).#1#%##$]^#<#+##$>`%8#.###%9#(#'###8%#;#$##$@$$0#)###0<#.#9###34$9#$##%'`#2#&##$%(#=#8##$(|%3#4###%4#3#+##%*]$(#1###*0$}#'##&']$[#5##+]|#+#(####]$`#|###${#'####'@5$:#2##+'8#4#)##3*3#+#0##)^{$<#.##'5($(#0###%$#[#)##)*9#@#&##$_]#>#)".toList
def d265:List d1:=
  N5.d85 d264.n0 10712 "#?#;#7#4#1#.#+#*#)#(#'#'#&#&#%#%#%#$#$#$".toList
def row104:d3:= {
  height:= d264,
  goods:= d263,
  layers:= d265
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d262:d98 row104 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d42:
    ∀ n j:ℕ,1 ≤ 104 ∧ 104 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 104 ≤ p ∧ p ∣ Nat.choose n 104 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d262 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d268:d5:= { i:= 105,r:= 34,s:= 73,n0Power10:= 9 }
def d267:List d4:=
  N5.d84 [] 0 "###(@%]#$###%^%@#&###%[%:#,###%;%>#(###%?%]#$###%^%:#,###%;%@#&###%[%>#(###%?%@#&###%[%]#$###%^%>#(###%?%]#$###%^%@#&###%[%>#(###%?%]#$###%^%:#,###%;%>#(###%?%4#4###%5%]#$###%^%:#,###%;%>#(###%?%<#*###%=%>#(###%?%6#2###%7%4#4###%5%>#(###%?%]#$###%^%>#(###%?%]#$###%^%2#6###%3%@#&###%[%(#>###%)%@#&###%[%:#,###%;%@#&###%[%@#&###%[%:#,###%;%8#0###%9%]#$###%^%4#4###%5%@#&###%[%@#&###%[%@#&###%[%>#(###%?%]#$###%^%:#,###%;%:#,###%;%@#&###%[%:#,###%;%@#&###%[%8#0###%9%,#:###%.%:#,###%;%]#$###%^%8#0###%9%6#2###%7%8#0###%9%]#$###%^%@#&###%[%2#6###%3%@#&###%[%]#$###%^%>#(###%?%]#$###%^%>#(###%?%<#*###%=%>#(###%?%]#$###%^%8#0###%9%@#&###%[%@#&###%[%<#*###%=%@#&###%[%:#,###%;%>#(###%?%]#$###%^%@#&###%[%>#(###%?%]#$###%^%4#4###%5%>#(###%?%]#$###%^%:#,###%;%@#&###%[%@#&###%[%@#&###%[%:#,###%;%@#&###%[%@#&###%[%4#4###%5%:#,###%;%>#(###%?%@#&###%[%@#&###%[%<#*###%=%@#&###%[%,#:###%.%8#0###%9%:#,###%;%0#8###%1%:#,###%;%>#(###%?%]#$###%^%:#,###%;%8#0###%9%]#$###%^%>#(###%?%]#$###%^$)#,###$;%'#?###%(%$#0###%)%]#$###%^#4#$###$$%*#<###%+#;#$###11$~#_###%##^#,###1]$|#9###'=%[#%###%]#$#*###%?#<#*###%^###$###.1%>#(###%?%4#4###%5$(#(###%+%@#&###%[#'#&###'3%<#*###%=#)#,###3%$[#,###%(#>#'###+[#)#%###$5$3#,###%7#1#(###)6%[#%###%]#*#,###&<%]#$###%^#8#&###2|%=#)###%>#(#(###+.%@#&###%[#%#(###+[%*#<###%+#`#&###0'%>#'###%[%?#'###%@#)#,###${#=#&###%0%[#%###%]#$#&###8<%:#,###%;#,#&####8#$#1####]%$#6###%4#4#'###%:#,#4###.`$2#$###0~%[#%###%]#$#&####*#3#.###(*#9#%###(;%8#0###%9#8#(###&>$'#&###%'#?#$###$7%[#%###%]#$#0####]#3#'###3{#[#*###%'%6#2###%7#1#(###2}$5#0###$]$$#,###({#)#6###*>%@#&###%[#%#$###$5#(#)##$$'#>#+###+$%>#(###%?$##2###&_%>#(###%?#'#(###3:%'#?###%($|#{###$}#8#,###74$_#)###4;%&#@###%'#?#$###).$]#*###2:$0#(###^_%3#'###%:#,#&###$+$;#)###]$%*#%###1<%7#(###28$]#$###'9%&#4###+[$;#$###%(#>#%###%9%'#?###%(#>#2###1[$`#$###;6$^#%###;$%]#$###%^###&###7$#+#.###$6$2#)###.$%:#,###%;#%#4###)7%,#&###(*$.#(###_?%.#9###%0#&#&###7}#0#?###$,$:#.###%<#*#(###((#:#&##$+>%@#&###%[#%#,###']$+#=###:8#_#3###4'%$#0###:}%$#$##%0@$2#(##%+}$4#`###87$$#$###$*$<#0###.'%+#2##&#_$>#,##$:4%9#.###%:#(#(##%,%$1#)###0<#0#9###34$:#$##&*##>#8##$(|%4#4###%5#0#,##%*[$)#1###*0$~#'##&']$]#5###3($|#$##+4]#,#(###0?%5#)##?^0#,#0##)^{$=#.##'7)#]#)##&:2%:#&##%<*#[#&##$_]#?#)#&89~%,#1".toList
def d269:List d1:=
  N5.d85 d268.n0 10920 "#>#9#6#3#0#,#+#)#(#'#'#&#&#%#%#%#$".toList
def row105:d3:= {
  height:= d268,
  goods:= d267,
  layers:= d269
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d266:d98 row105 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d43:
    ∀ n j:ℕ,1 ≤ 105 ∧ 105 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 105 ≤ p ∧ p ∣ Nat.choose n 105 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d266 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d272:d5:= { i:= 106,r:= 35,s:= 74,n0Power10:= 9 }
def d271:List d4:=
  N5.d84 [] 0 "###(]%[#&###%]%_#####%`%]#%###%^%@#'###%[%:#.###%;%>#)###%?%]#%###%^%_#####%`%]#%###%^%:#.###%;%@#'###%[%:#.###%;%_#####%`%<#+###%=%_#####%`%]#%###%^%_#####%`%]#%###%^%@#'###%[%>#)###%?%<#+###%=%_#####%`%@#'###%[%<#+###%=%_#####%`%]#%###%^%8#1###%9%@#'###%[%]#%###%^%@#'###%[%@#'###%[%@#'###%[%:#.###%;%@#'###%[%_#####%`%@#'###%[%@#'###%[%0#9###%1%_#####%`%]#%###%^%_#####%`%4#5###%5%4#5###%5%]#%###%^%_#####%`%0#9###%1%@#'###%[%_#####%`%6#3###%7%8#1###%9%,#;###%.%:#.###%;%]#%###%^%8#1###%9%6#3###%7%8#1###%9%]#%###%^%_#####%`%@#'###%[%]#%###%^%:#.###%;%>#)###%?%<#+###%=%@#'###%[%4#5###%5%>#)###%?%]#%###%^%8#1###%9%@#'###%[%@#'###%[%<#+###%=%@#'###%[%:#.###%;%_#####%`%<#+###%=%_#####%`%@#'###%[%]#%###%^%_#####%`%,#;###%.%<#+###%=%:#.###%;%_#####%`%]#%###%^%@#'###%[%@#'###%[%_#####%`%]#%###%^%@#'###%[%8#1###%9%]#%###%^%@#'###%[%:#.###%;%>#)###%?%]#%###%^%_#####%`%@#'###%[%<#+###%=%4#5###%5%@#'###%[%_#####%`%:#.###%;%4#5###%5%<#+###%=%>#)###%?%@#'###%[%]#%###%^%@#'###%[%2#7###%3%*#%###&)%=#*###%>#)#9###+8%(#*###%]#%#=####*%##_###%$#<#.####?#'#+###%^#$#+####?%(#7###+9%0#9###%1#8#)###%$%[#&###%]#2#%###3;%@#'###%[#&#+####@#{#(###$8$1#$###&{%[#&###%]#'#'###'2%=#*###%>$]#.###%{#`#&###0(%;#,###%<%'#%###(<$*#%###%=#*#%###$5$4#,###%7#2#(###)6%]#%###%^#*#####'$%[#&###%]#(#)###28%>#)###%?#2#)###+,%[#&###%]#%#####+=%0#9###%1#;#'###0&%?#'###%[#&#'###%6#3#(###%)#>#&###%0%]#%###%^#$#'###8;%;#,###%<#,######7#%#1####]%%#6###%4#5#'####@%^#$###%_###5###,9%^#$###%_###'###.#%##%###%5#4#.###(*#:#%###(;%9#0###%:#.#)###&=$(#&###%'#@#$###$7%]#%###%^#$######[#4#'###3{#]#*###%'%7#2###%8#1#)###2#%=#*###%>$&#+###&<%:#.###%;#,#)##$0}%[#&###%]#]#####(~%?#(###%@$##3###&^%?#(###%@#'#####+@$`#0###(^%(#?###%)#>#|###91$`#)###,_$:#'###%<#+#*###08$^#*###|}#&#+###,6%4#'###%:#.#&###$+$<#)###%:#.#(###?6%+#%###1<%8#(###,@%)#>###%*#,#%###2{%0#9###%1#8#;####^#?#%###%9%(#?###%)#>#3###1@${#$###;6$_#%##$(5%>#)###%?#:#'###70%.#&###(*$0#(###7(#%#%###`0%##,###%8#1#?###$,$;#.###%<#+#(###$6$3#*###$5$4#'###%,#;#&##$,[$)#*###)6$,#=###:8#`#3###0,%7#'###&`%%#0###:}%%#$##$56$(#]##&'+$5#`###87$%#$###$*$=#0###.'%,#2###|0%9#'##&=}%:#.###%;#(####%,$$2#)###0<#1#9##%8.#4#&##$%(#?#8##$(|%5#4###%6#3#.##%*@$*#1###*0%##'##&']$^#5#$.*}$*#0##),:#]#&".toList
def d273:List d1:=
  N5.d85 d272.n0 11130 "#<#8#4#1#.#+#*#)#(#'#&#&#%#%#%#$#$".toList
def row106:d3:= {
  height:= d272,
  goods:= d271,
  layers:= d273
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d270:d98 row106 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d44:
    ∀ n j:ℕ,1 ≤ 106 ∧ 106 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 106 ≤ p ∧ p ∣ Nat.choose n 106 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d270 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d276:d5:= { i:= 107,r:= 35,s:= 75,n0Power10:= 9 }
def d275:List d4:=
  N5.d84 [] 0 "###(_%@#(###%[%_#$###%`%]#&###%^%@#(###%[%:#0###%;%>#*###%?%]#&###%^%_#$###%`%]#&###%^%:#0###%;%@#(###%[%:#0###%;%_#$###%`%<#,###%=%_#$###%`%]#&###%^%_#$###%`%]#&###%^%@#(###%[%>#*###%?%<#,###%=%_#$###%`%@#(###%[%<#,###%=%_#$###%`%]#&###%^%8#2###%9%@#(###%[%]#&###%^%@#(###%[%@#(###%[%@#(###%[%:#0###%;%@#(###%[%_#$###%`%@#(###%[%@#(###%[%0#:###%1%_#$###%`%]#&###%^%_#$###%`%4#6###%5%4#6###%5%]#&###%^%_#$###%`%0#:###%1%@#(###%[%_#$###%`%6#4###%7%8#2###%9%,#<###%.%:#0###%;%]#&###%^%8#2###%9%6#4###%7%8#2###%9%]#&###%^%_#$###%`%@#(###%[%]#&###%^%:#0###%;%>#*###%?%<#,###%=%@#(###%[%4#6###%5%>#*###%?%]#&###%^%8#2###%9%@#(###%[%@#(###%[%<#,###%=%@#(###%[%:#0###%;%_#$###%`%<#,###%=%_#$###%`%@#(###%[%]#&###%^%_#$###%`%,#<###%.%<#,###%=%:#0###%;%_#$###%`%]#&###%^%@#(###%[%@#(###%[%_#$###%`%]#&###%^%@#(###%[%8#2###%9%]#&###%^%@#(###%[%:#0###%;%>#*###%?%]#&###%^%_#$###%`%@#(###%[%<#,###%=%4#6###%5%@#(###%[%_#$###%`%:#0###%;%4#6###%5%<#,###%=%>#*###%?%@#(###%[%]#&###%^%@#(###%[%2#8###%3%]#&###%^%*#>###%+#~#&###+;###(####?%)#*###%]#&#=####*%$#_###%%#<#0####>#(#+###%^#%#+####?%)#7###+9%1#9###%2#8#*###%#%]#&###%^#2#&###3:%[#'###%]#&#,####?#|#(###$8%_#$###%`###(###$$%]#&###%^#'#(###'1%>#*###%?$]#0###%`#{#&###0($^#,###${%@#(###%[#'#(###&;$+#%###%=#+#%###$5$5#,###%7#3#(###)6%^#%###%_#*#$###&:%_#$###%`#8#(###2`%?#)###%@#2#*###++%]#&###%^#%#$###+?%,#<###%.#`#(###0%%[#'###%]%@#(###%[#)#0###$_#?#&###%0%^#%###%_#$#(###8:%<#,###%=#,#$####6#&#1####]%&#6###%4#6#'####@%_#$###%`###6###,8%_#$###%`###(###,5%^#%###%_#$#(####(#5#.###(*#;#%###(;%:#0###%;#.#*###&<$)#&###%'#[#$###$7%^#%###%_#$#$####@#5#'###3{#^#*###%'%8#2###%9#1#*###(|#$#+###*%%>#*###%?$&#,###({#+#6###*>%]#&###%^#%#&###$3#*#)##$#3%]#&###%^#]#$###(}%@#(###%[$##4###&]%@#(###%[#'#$###+?${#0###(^%)#?###%*#>#}###^($;#'###%<#,#*###&?%0#'###*^$_#*###`*$|#%###%[#'#+###,6%5#'###%:#0#&###$+$=#)###%:#0#(###9`###&###(;%,#%###1<%9#(###,@%*#>###%+#,#&####9#'#*###$$$_#$###'9%(#4###*[%1#9###%2#8#<####]#@#%###%9%)#?###%*#>#4###})$`#%###=4#1#(###7$%?#)###%@#:#(###,*%<#,###%=#%#$###0<$1#(###7(#&#%###2:%1#9###%2#&#(###53%$#,###%8#2#?###$,$<#.###%<#,#(###$6%>#*###%?#)#,####~#<#&##$+>%]#&###%^#%#0###'@$.#=###:8#{#3###0,%8#'###&`%&#0##%$4$)#]###`.$4#(##%+}$6#`###87$&#$###$*$>#0###.'%.#2###|0%:#'##%&9$@#,##$:4%;#.###%<#(#$##%,#$3#)###0<#2#9##%8.#5#&##$%(#@#8##$(|%6#4###%7#3#0##%*?$+#1###*0%$#'##&']$_#5#$.*}$+#0##),:#^#&##$_]#[#)".toList
def d277:List d1:=
  N5.d85 d276.n0 11342 "#;#7#3#0#,#+#)#(#'#&#&#%#%#%#$#$#$".toList
def row107:d3:= {
  height:= d276,
  goods:= d275,
  layers:= d277
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d274:d98 row107 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d45:
    ∀ n j:ℕ,1 ≤ 107 ∧ 107 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 107 ≤ p ∧ p ∣ Nat.choose n 107 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d274 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d280:d5:= { i:= 108,r:= 35,s:= 75,n0Power10:= 10 }
def d279:List d4:=
  N5.d84 [] 0 "###({%?#*###%@%_#%###%`%]#'###%^%@#)###%[%{#####%|%{#####%|%>#+###%?%{#####%|%]#'###%^%@#)###%[%_#%###%`%{#####%|%]#'###%^%{#####%|%4#7###%5%{#####%|%@#)###%[%{#####%|%@#)###%[%4#7###%5%{#####%|%_#%###%`%,#=###%.%@#)###%[%{#####%|%]#'###%^%_#%###%`%]#'###%^%{#####%|%{#####%|%_#%###%`%4#7###%5%]#'###%^%_#%###%`%]#'###%^%_#%###%`%<#.###%=%:#1###%;%_#%###%`%{#####%|%{#####%|%{#####%|%]#'###%^%@#)###%[%:#1###%;%@#)###%[%{#####%|%{#####%|%@#)###%[%@#)###%[%_#%###%`%:#1###%;%{#####%|%@#)###%[%{#####%|%@#)###%[%{#####%|%@#)###%[%{#####%|%{#####%|%<#.###%=%@#)###%[%{#####%|%>#+###%?%]#'###%^%{#####%|%{#####%|%@#)###%[%8#3###%9%<#.###%=%{#####%|%@#)###%[%{#####%|%4#7###%5%{#####%|%:#1###%;%_#%###%`%@#)###%[%@#)###%[%]#'###%^%4#7###%5%_#%###%`%{#####%|%@#)###%[%]#'###%^%,#=###%.%:#1###%;%_#%###%`%{#####%|%:#1###%;%@#)###%[%{#####%|%@#)###%[%@#)###%[%:#1###%;%0#;###%1%_#%###%`%@#)###%[%{#####%|%@#)###%[%{#####%|%{#####%|%]#'###%^%2#9###%3%]#'###%^%>#+###%?%4#7###%5%]#'###%^%@#)###%[%>#+###%?$1#'###&9#$#(###&>%%#_###%&#^#1###&6#&#+####?%*#7###+9%##9###'=%_#%###%`#$#.###%<#?#*###2(%[#(###%]%%#7###':%^#&###%_#'#)###'0%?#*###%@$(#1###4$#]#)####_%[#(###%]#'#)###)+#,#%###$5$6#,###%7#4#(###'@$0#)###$@%_#%###%`#*#%###'%%_#%###%`#$#1###22%@#)###%[#(#+###)|#9#'###$.%^#&###%_#%#%###+>%.#<###%0#`#)###0$%]#'###%^#&#)###)`%_#%###%`#$#)###8:%<#.###%=#,#%####5#'#1####]%'#6###%4#7#'####@%`#$###%{###7###,7%`#$###%{###)###,4%;#%###+)#<#%###(;%;#0###%<#8#####&;$*#&###%'#]#$###$7%_#%###%`#$######?#6#'###3{#_#*###%'%9#2###%:#1#####1_%^#&###%_$&#.###&:%<#.###%=#,#+###*1%)#&##$':%^#&###%_#%#%###(|%[#(###%]$##5###&[%[#(###%]#'#%###+>$|#0###(^%*#?###%+$|#~###$}#8#%###71$|#)###,_$<#'###%<#.#*###&?%+#'###*^$`#*###2:$3#(###2|#'#'###'?$}#%###%[#(#+###,6%6#'###'=%2#9###%3#8#####9*#$#&###(;%.#%###1<%:#(###7%%)#4###*[%2#9###%3#8#=####[#[#%###%9%*#?###%+#>#5###1>$}#$##$*7%`#$###%{###)###5[%<#.###%=$5#)###8'%1#&###'$%<#.###%=#,#)###5=#'#%###2:%2#9###%3#&#)###.*%^#&###%_#######(_#3#?###$,$=#.###%<#.#(###$6%?#*###%@#)#.####}#=#&##$+>%0#&###*9$0#=###:8#|#3###*7$6$%###&[%9#'###&`%'#0###:}%'#$##$56$*#]###((%5#*###*7${#.###8=$5#(##%+}$7#`###87$'#$###$*$?#0###.'%0#2###;|#}#$###03%;#'###).#5#%##$]^#@#+##$>`%<#.###%=#(#%###7}#?#$##$@$$4#)###?$$=#$##%'`#6#&##$%(#[#8##$(|%7#4###%8#0####$,'###[###}:%:#1###%;#0#'####}#8#(###&[%%#'##&']$`#5##+]|#1#(###0?%8#)##1;|#8#)###$_$%#|##3(9#1#0##)^{$@#.##'7)#`#)##&:2%=#&##%<*#_#&##$]>$^#'###%'#]#)".toList
def d281:List d1:=
  N5.d85 d280.n0 11556 "#?#;#7#4#1#.#,#*#)#(#'#'#&#&#%#%#%#$#$#$".toList
def row108:d3:= {
  height:= d280,
  goods:= d279,
  layers:= d281
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d278:d98 row108 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d46:
    ∀ n j:ℕ,1 ≤ 108 ∧ 108 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 108 ≤ p ∧ p ∣ Nat.choose n 108 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d278 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d284:d5:= { i:= 109,r:= 36,s:= 76,n0Power10:= 9 }
def d283:List d4:=
  N5.d84 [] 0 "###(}%>#,###%?%_#&###%`%]#(###%^%@#*###%[%{#$###%|%{#$###%|%>#,###%?%{#$###%|%]#(###%^%@#*###%[%_#&###%`%{#$###%|%]#(###%^%{#$###%|%4#8###%5%{#$###%|%@#*###%[%{#$###%|%@#*###%[%4#8###%5%{#$###%|%_#&###%`%,#>###%.%@#*###%[%{#$###%|%]#(###%^%_#&###%`%]#(###%^%{#$###%|%{#$###%|%_#&###%`%4#8###%5%]#(###%^%_#&###%`%]#(###%^%_#&###%`%<#0###%=%:#2###%;%_#&###%`%{#$###%|%{#$###%|%{#$###%|%]#(###%^%@#*###%[%:#2###%;%@#*###%[%{#$###%|%{#$###%|%@#*###%[%@#*###%[%_#&###%`%:#2###%;%{#$###%|%@#*###%[%{#$###%|%@#*###%[%{#$###%|%@#*###%[%{#$###%|%{#$###%|%<#0###%=%@#*###%[%{#$###%|%>#,###%?%]#(###%^%{#$###%|%{#$###%|%@#*###%[%8#4###%9%<#0###%=%{#$###%|%@#*###%[%{#$###%|%4#8###%5%{#$###%|%:#2###%;%_#&###%`%@#*###%[%@#*###%[%]#(###%^%4#8###%5%_#&###%`%{#$###%|%@#*###%[%]#(###%^%,#>###%.%:#2###%;%_#&###%`%{#$###%|%:#2###%;%@#*###%[%{#$###%|%@#*###%[%@#*###%[%:#2###%;%0#<###%1%_#&###%`%@#*###%[%{#$###%|%@#*###%[%{#$###%|%{#$###%|%]#(###%^%2#:###%3%]#(###%^%>#,###%?%4#8###%5%]#(###%^%@#*###%[%>#,###%?%]#(###%^%8#4###%9$]#(###$_%&#_###%'#`#2###&5#'#+####?%+#7###+9%3#9###%4#8#$###$}%_#&###%`#2#(###%|#@#*###%^#'#$###+]%^#'###%_%{#$###%|%)#$###&(%_#&###%`#'#*###'.%@#*###%[$]#2###%^#}#&###0(%>#,###%?%'#(###(9$.#%###%=#.#%###$5$7#,###%7#5#(###'@$1#)###$@%`#%###%{#*#&###&8%{#$###%|#8#$###2^%[#)###%]#2#,###+)%_#&###%`#%#&###+:%3#9###%4#`#*###0#%^#'###%_%@#*###%[#)#$###$]#[#&###%0%`#%###%{#$#*###2.%##%###),%>#,###%?#,#&####4#(#1####]%(#6###%4#8#'####@%{#$###%|###8###,6%{#$###%|###*###,3%`#%###%{#$#*####&#7#.###%|###3###%.#=#%###(;%<#0###%=#8#$###&:$+#&###%'#^#$###$7%`#%###%{#$#$####>#7#'###3{#`#*###%'%:#2###%;#1#$###(`#&#+###*%%@#*###%[$&#0###&9%=#.###%>#,#,###*0%_#&###%`#%#(###$1#,#)##$#3%_#&###%`#]#&###({%]#(###%^$##6###&@%]#(###%^#'#&###+=$}#0###(^%+#?###%,$|$####$}#8#&###70$}#)###,_$=#'###%<#0#*###&(%*#@###%+#?#(###))${#*###2:$4#(###7<$~#%###%[#)#+###,6%7#'###%:#2#&###$+$?#)###%:#2#(###9`#%#&###(;%0#%###1<%;#(###,@%,#>###%.#,#(####7#)#*###$$${#$###'9%*#4###*[%3#9###%4#8#>####@#]#%###%9%+#?###%,#>#6###1=$~#$###;6$|#%###;$%{#$###%|###*###5@%=#.###%>$5#*###.#%>#,###%?#%#&###)3%2#&###(*$3#(###7(#(#%###2:%3#9###%4#&#*###51%&#,###%8#4#?###$,$>#.###%<#0#(###$6%@#*###%[#)#0####|#>#&##$+>%_#&###%`#%#2###'>$1#=###:8#}#3###0,%:#'###&`%(#0###:}%(#$##$5*%4#8###%5#7#]###%~%6#*###*7$|#.###8=$6#(##%+}$8#`###87$(#$###$*$@#0###.'%1#2###;|#~#$###03%<#'##$~&#[#+###'6$]#,##$:4%=#.###%>#(#&##$07#,#2###|6$5#)###0<#4#9###34$>#$##%'`#7#&##$%(#]#8##$(|%8#4###%9#3#$##$,&#$#[###}:%;#1###%<#0#(####|#9#(###%|###,####_%&#'##&']${#5###3(%$#$##+4]#2#(####]%##|###%$#'#(###+{%9#)##'74$?#2##+)2$&#|##3(9#2#0##)^{$[#.##'5($.#0###%$#{#)##&:2%>#&##%<*#`#&##$]>$_#'###%'#^#)#&89~%2#1".toList
def d285:List d1:=
  N5.d85 d284.n0 11772 "#>#9#6#3#0#,#+#)#(#'#'#&#&#%#%#%#$".toList
def row109:d3:= {
  height:= d284,
  goods:= d283,
  layers:= d285
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d282:d98 row109 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d47:
    ∀ n j:ℕ,1 ≤ 109 ∧ 109 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 109 ≤ p ∧ p ∣ Nat.choose n 109 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d282 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d288:d5:= { i:= 110,r:= 36,s:= 76,n0Power10:= 10 }
def d287:List d4:=
  N5.d84 [] 0 "###)#%=#0###%>%_#'###%`%]#)###%^%@#+###%[%{#%###%|%{#%###%|%>#.###%?%{#%###%|%]#)###%^%@#+###%[%_#'###%`%{#%###%|%]#)###%^%{#%###%|%4#9###%5%{#%###%|%@#+###%[%{#%###%|%@#+###%[%4#9###%5%{#%###%|%_#'###%`%}#####%~%_#'###%`%}#####%~%>#.###%?%{#%###%|%}#####%~%>#.###%?%6#7###%7%@#+###%[%@#+###%[%{#%###%|%@#+###%[%:#3###%;%{#%###%|%>#.###%?%}#####%~%@#+###%[%@#+###%[%@#+###%[%>#.###%?%]#)###%^%_#'###%`%}#####%~%_#'###%`%}#####%~%{#%###%|%@#+###%[%>#.###%?%}#####%~%{#%###%|%:#3###%;%8#5###%9%}#####%~%>#.###%?%}#####%~%_#'###%`%]#)###%^%_#'###%`%<#1###%=%@#+###%[%{#%###%|%@#+###%[%{#%###%|%_#'###%`%@#+###%[%{#%###%|%}#####%~%:#3###%;%_#'###%`%{#%###%|%}#####%~%_#'###%`%}#####%~%_#'###%`%{#%###%|%:#3###%;%}#####%~%{#%###%|%@#+###%[%_#'###%`%}#####%~%{#%###%|%,#?###%.%:#3###%;%_#'###%`%}#####%~%{#%###%|%_#'###%`%]#)###%^%:#3###%;%_#'###%`%]#)###%^%@#+###%[%@#+###%[%>#.###%?%}#####%~%{#%###%|%@#+###%[%{#%###%|%>#.###%?%{#%###%|%}#####%~%@#+###%[%@#+###%[%>#.###%?%{#%###%|%@#+###%[%{#%###%|%}#####%~%>#.###%?%5#%###04%4#9###%5#8#%###$|%`#&###%{#2#####%{#[#*###2(%^#(###%_%%#9###'8%`#&###%{#'#+###',%[#*###%]$]#3###%]#~#&###.&%_#'###%`%{#%###%|#'#+###&8$0#%###%=#0#%###$5%?#,###%@#[#%###)+%{#%###%|#*#'###%~%>#.###%?$.#%###0;%*#0###%}###)####+%:#3###%;#2#.###+(%`#&###%{#%#'###+9%4#9###%5#`#+###2@#%#'###%6#7#(###%)#]#&###%0%{#%###%|#$#+###2,%$#%###),%?#,###%@#,#'####3#)#1###&|%|#$###%}#######,5%|#$###%}###+###,2%{#%###%|#:#+###%~#$#3###*`%=#0###%>#8#%###&9%`#&###%{#1######?%{#%###%|#$#%####=#8#'###1_%`#&###%{#%#%###$^#0#&###3`%`#&###%{$&#1###&8%>#.###%?#,#.###*.%`#&###%{#%#)###?*%:#,###(^%{#%###%|###%###')%{#%###%|#2#####(5%^#(###%_$######&?%^#(###%_#'#'###35%,#?###%.#>$$###9+$~#)###,_$>#'###%<#1#*###08$|#*###2:$5#(###^_%8#'###%:#3#&###$+%]#)###%^$##'###9<#&#&###(;%1#%###1<%<#(###,@%.#>###%0#,#####)$%+#4###*[%4#9###%5#8#?####?#^#%###%9%,#?###%.#}#7###1<%##$###;6%{#%###%|#$#%###$(#.#3###6~%|#$###%}###+###40$%#1###$4%>#.###%?$5#+###8%%3#&###'$%>#.###%?#,#####5;#)#%###2:%4#9###%5#&#####.(%`#&###%{###%###&.%'#,###%8#5#?###$,$?#.###%<#1#(###%{#%#'###%,#?#&##$+>%`#&###%{#%#3###'=$2#=###8~%|#$###%}###9###,_%;#'###&`%)#0###:}%)#$###)_$7#%###2:#7#7###%_#'#:###]}$8#8###1{$}#.###8=$7#(###|<#:#)###})%^#(###%_#%#%###.1%&#`###%'#_#####63%|#$###%}###9###+2%2#2###|0%=#'###).#7#%##$~6#[#1##$8+%>#.###%?#(#'###6#%=#$###_6#.#2##$*6%>#.###%?#,#)###21$?#$##%'`#8#&##$%(#^#8##$(|%9#4###%:#3#%##$,%#%#[###}:%<#1###%=#0######{#:#(###%|#$#,####_%'#'##$@#%`#%##$0~#.#.###$]$)#?###4)%%#$##&+.%8#%##(*8#3#(####@%&#`###%'#_#####+`%:#)##'74$@#2##%15%.#>###%0#9#)###=$#(#,##(%[#:#)###$_$'#|##%+;%>#.###%?#%#+##*=_#2#.##$9*%:#3###%;#+#'##%9<#3#0##0.$$0#0###%$#|#)##&3~%]#(###)3%?#&##'4`$`#'###%'#_#)#&89~%3#1".toList
def d289:List d1:=
  N5.d85 d288.n0 11990 "#^#>#:#7#4#1#.#,#*#)#(#(#'#&#&#%#%#%#%#$".toList
def row110:d3:= {
  height:= d288,
  goods:= d287,
  layers:= d289
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d286:d98 row110 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d48:
    ∀ n j:ℕ,1 ≤ 110 ∧ 110 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 110 ≤ p ∧ p ∣ Nat.choose n 110 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d286 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d292:d5:= { i:= 111,r:= 36,s:= 77,n0Power10:= 10 }
def d291:List d4:=
  N5.d84 [] 0 "###)%%}#$###%~%{#&###%|%{#&###%|%{#&###%|%_#(###%`%{#&###%|%@#,###%[%{#&###%|%<#2###%=%@#,###%[%{#&###%|%@#,###%[%{#&###%|%{#&###%|%@#,###%[%@#,###%[%_#(###%`%}#$###%~%:#4###%;%{#&###%|%4#:###%5%_#(###%`%]#*###%^%>#0###%?%}#$###%~%_#(###%`%@#,###%[%}#$###%~%2#<###%3%6#8###%7%@#,###%[%@#,###%[%{#&###%|%@#,###%[%:#4###%;%{#&###%|%>#0###%?%}#$###%~%@#,###%[%@#,###%[%@#,###%[%>#0###%?%]#*###%^%_#(###%`%}#$###%~%_#(###%`%}#$###%~%{#&###%|%@#,###%[%>#0###%?%}#$###%~%{#&###%|%:#4###%;%8#6###%9%}#$###%~%>#0###%?%}#$###%~%_#(###%`%]#*###%^%_#(###%`%<#2###%=%@#,###%[%{#&###%|%@#,###%[%{#&###%|%_#(###%`%@#,###%[%{#&###%|%}#$###%~%:#4###%;%_#(###%`%{#&###%|%}#$###%~%_#(###%`%}#$###%~%_#(###%`%{#&###%|%:#4###%;%}#$###%~%{#&###%|%@#,###%[%_#(###%`%}#$###%~%{#&###%|%,#@###%.%:#4###%;%_#(###%`%}#$###%~%{#&###%|%_#(###%`%]#*###%^%:#4###%;%_#(###%`%]#*###%^%@#,###%[%@#,###%[%>#0###%?%}#$###%~%{#&###%|%@#,###%[%{#&###%|%>#0###%?%{#&###%|%}#$###%~%@#,###%[%@#,###%[%>#0###%?%{#&###%|%@#,###%[%{#&###%|%}#$###%~%>#0###%?%{#&###%|%}#$###%~%6#(###.(%|#%###%}#$#$###%9#]#*###%^#)#$###+]%`#'###%{%{#&###%|%)#$###&&%{#&###%|#'#,###(&%4#:###%5$0#,###%.#.#&###.&%`#'###%{%{#&###%|#'#,###)(#1#%###$5%@#,###%[#[#&###)2%[#+###%]#*#(###&6%}#$###%~#8#&###2[%^#)###%_#(#0###)_#<#'###$.$?#&###08%2#<###%3$]#,###.}%`#'###%{%@#,###%[%=#&###'$%|#%###%}#$#,###86%@#,###%[#,#(####2#*#1####]%*#6###%4#:#'####@%}#$###%~###$###,@%=#$###0~%|#%###%}#:#,###%}#%#3###%.#?#%###(;%>#0###%?#8#&###&8$.#&###%'#`#$###%<#2#3###%5#9#'###3{#|#*###%'%<#2###%=#1#&###(^#(#+###)}%{#&###%|#0#2###&7%?#.###%@#,#0###*,%{#&###%|#%#*###$.#0#)###%)#^#+###;@%@#,###%[#+#6###&%%|#%###%}###&###&@%{#&###%|#6#(###(_%_#(###%`$##$###&>%>#(###06%##0###(^%.#?###%0$|$%###$}#8#(###[&$?#'###%<#2#*###&(%,#@###%.#?#*###)'$}#*###@7#*#'###'?%$#%###%[#+#+###,6%`#'###%{#&#4####{$[#)###%:#4#(###9`#'#&###(;%2#%###1<%=#(###,;%5#9###%6#,#$####5#&#*###$$$}#$###'9%,#4###*[%5#9###%6#8#@####>#_#%###%9%.#?###%0#>#8###1;%$#$###;6$~#%###;$%}#$###%~###,###5>%?#.###%@$5#,###,}%@#,###%[#%#(###)1%4#&###'$%?#.###%@#,#$###5:#*#%###2:%5#9###%6#&#$###.'%{#&###%|###&###([#6#?###$,$@#.###%<#2#(###$6%]#*###%^#)#2####`#@#&###|7#@#,###0*%{#&###%|#%#4###'<$3#=###:8$##3###*7$9$%###&[%<#'###&`%*#0###:}%*#$###94#8#7###%_#(#:###^+$.#]###((%8#*###*7$~#.###8=$8#(##$:3$3#0###04%_#(###%`#%#&###.0%'#`###%(#_#$###*;$|#%###*~$&#*###$]%}#$###%~###:###+1%3#2###;|$$#$###03%>#'##$~&#^#+###'6$_#,###%*#]#1##$8+%?#.###%@#(#(###7`#]#$###]:#0#2###|6$7#)###0<#6#9###,<%)#)###']$@#$##%'`#9#&##$%(#_#8##$(|%:#4###%;#0#&##$,$#&#[###}:%=#1###%>#0#$####`#;#(###%|#%#,####_%(#'##$@#%{#%##$3]$}#5###3(%&#$##+4]#4#(####@%'#`###%(#'#$###+_%;#)##)^_%0#>###%1#9#*###=##)#,##(%[#;#)###$_$(#|##081%;#3###%<#+#(##%9;#4#0##)^{$^#.##'7)#}#)##&:2%@#&##%<*#|#&##$]>${#'###%'#`#)#&89~%4#1".toList
def d293:List d1:=
  N5.d85 d292.n0 12210 "#[#<#8#5#2#0#,#+#*#)#(#'#&#&#%#%#%#%#$#$".toList
def row111:d3:= {
  height:= d292,
  goods:= d291,
  layers:= d293
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d290:d98 row111 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d49:
    ∀ n j:ℕ,1 ≤ 111 ∧ 111 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 111 ≤ p ∧ p ∣ Nat.choose n 111 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d290 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d296:d5:= { i:= 112,r:= 37,s:= 78,n0Power10:= 10 }
def d295:List d4:=
  N5.d84 [] 0 "###)'%|#&###%}%{#'###%|&######&$%]#+###%^&######&$%}#%###%~&######&$%}#%###%~&######&$%}#%###%~%{#'###%|&######&$%}#%###%~%8#7###%9%}#%###%~%>#1###%?%]#+###%^&######&$%<#3###%=&######&$%}#%###%~%8#7###%9%@#.###%[%}#%###%~&######&$%{#'###%|%}#%###%~%@#.###%[%{#'###%|%@#.###%[%@#.###%[%{#'###%|%@#.###%[%:#5###%;&######&$%:#5###%;%}#%###%~%@#.###%[&######&$%@#.###%[%}#%###%~%{#'###%|&######&$%}#%###%~%_#)###%`%]#+###%^%:#5###%;&######&$%@#.###%[%}#%###%~%2#=###%3%}#%###%~%{#'###%|&######&$%6#9###%7%>#1###%?%}#%###%~%{#'###%|%{#'###%|&######&$%{#'###%|%}#%###%~%8#7###%9%{#'###%|%{#'###%|%}#%###%~%{#'###%|&######&$%}#%###%~%@#.###%[&######&$%0#?###%1%{#'###%|%:#5###%;%_#)###%`%}#%###%~&######&$%<#3###%=&######&$%{#'###%|%}#%###%~&######&$%}#%###%~%{#'###%|&######&$%:#5###%;%6#9###%7&######&$%4#;###%5%}#%###%~%{#'###%|%@#.###%[%@#.###%[%_#)###%`%@#.###%[%{#'###%|%}#%###%~%@#.###%[&######&$%}#%###%~%{#'###%|%{#'###%|%{#'###%|&######&$%@#.###%[%{#'###%|%@#.###%[%{#'###%|%}#%###%~&######&$%{#'###%|%@#.###%[%{#'###%|%{#'###%|%8#.###&`%|#&###%}#2#%###%_#^#*###0;%{#'###%|%{#'###%|#=#%###&%%|#&###%}#'#.###'*%^#*###%_$]#5###%@$$#&###1*#{#)###$&$|#'###)'$2#%###%=#2#%###$5$:#,###%7#8#(###'@$4#)###$@%}#%###%~#*#####&`%|#&###%}#(#1###22%_#)###%`#2#1###)^#=#'###$.%|#&###%}#%#####+7%6#9###%7#`#.###.|%{#'###%|#&#.###%0#9#(###%)#_#&###%0%}#%###%~#$#.###2*%&#%###).%@#.###%[#,######1#+#1####]%+#6###%4#;#'####@%~#$###&####%###,?$9#$###0~%}#%###%~#:#.###%|#&#3###%.#@#%###(;%?#0###%@#8#'###&7$0#&###'@$`#3###%5#:#'###3{#}#*###%'%=#2###%>#1#'###1@%|#&###%}$&#3###&6%@#.###%[#,#1###*+%.#&###|{%}#%###%~#######''%}#%###%~#2#%####`#$#5###'8%`#(###%{$##%###(5#|#0###,>%$#0###(^%0#?###%1%6#####9)%$#)###5)%1#'###*^$~#*###2:$7#(###2|#+#'###'?%%#%###%[#,#+###,6%:#'###'=%(#9###;:#(#&###(;%3#%###1<%>#(###,@%1#>###%2#,#%###(~%.#4###+[$]#$###%(#`#%###%9%0#?###%1#>#9###1:%%#$###;6%##%###;$%~#$###&####.###5=%@#.###%[$5#.###8#%5#&###'$%@#.###%[#,#%###^'%6#9###%7#&#%###.&%|#&###%}###'###&+%)#,###%8#7#?###$,$[#.###%<#3#(###$6%^#*###%_#)#3####_#[#&##$+>%|#&###%}#%#5###';$4#=###:8$$#3###*7$:$%###]:%+#$##$5*%7#8###%8#7#`###%{%9#*###*7%##.###8=$9#(##$`]%`#(###%{#%#'###..$;#`###%@#.#(###%}#%#%###&####:###$%$}#%###*~$'#*###$]%~#$###&####;###_+$%#$###6=#9#%##$]^#_#+##$>`%@#.###%[#(#)###7_#^#$##$@$$8#)###0<#7#9###34$[#$##%'`#:#&###<6###$###4>#`#8##$(|%;#4###%<#3####%*:%>#1###%?#0#%####_#<#(###%|#&#,####_%)#'##$@#%|#%##$3]$~#5##+]|#5#(####]%&#|###%'#'#%###+^%<#)##'74$]#2##%15%1#>###%2#9#+###<~#*#,##(%[#<#)###$_$)#|##081%<#3###%=#+####%9:#5#0##)^{$_#.##'5($2#0###%$#~#)##&:2%[#&##%<*#}#&##$]>$|#'###%'#{#)".toList
def d297:List d1:=
  N5.d85 d296.n0 12432 "#?#;#7#4#1#.#,#*#)#(#'#'#&#&#%#%#%#$#$#$".toList
def row112:d3:= {
  height:= d296,
  goods:= d295,
  layers:= d297
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d294:d98 row112 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d50:
    ∀ n j:ℕ,1 ≤ 112 ∧ 112 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 112 ≤ p ∧ p ∣ Nat.choose n 112 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d294 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d300:d5:= { i:= 113,r:= 37,s:= 79,n0Power10:= 9 }
def d299:List d4:=
  N5.d84 [] 0 "###))&##$###&$%}#&###%~&##$###&$%{#(###%|%]#,###%^&##$###&$%}#&###%~%{#(###%|&##$###&$%}#&###%~%{#(###%|&##$###&$%}#&###%~%8#8###%9%}#&###%~%>#2###%?%]#,###%^&##$###&$%<#4###%=&##$###&$%}#&###%~%8#8###%9%@#0###%[%}#&###%~&##$###&$%{#(###%|%}#&###%~%@#0###%[%{#(###%|%@#0###%[%@#0###%[%{#(###%|%@#0###%[%:#6###%;&##$###&$%:#6###%;%}#&###%~%@#0###%[&##$###&$%@#0###%[%}#&###%~%{#(###%|&##$###&$%}#&###%~%_#*###%`%]#,###%^%:#6###%;&##$###&$%@#0###%[%}#&###%~%2#>###%3%}#&###%~%{#(###%|&##$###&$%6#:###%7%>#2###%?%}#&###%~%{#(###%|%{#(###%|&##$###&$%{#(###%|%}#&###%~%8#8###%9%{#(###%|%{#(###%|%}#&###%~%{#(###%|&##$###&$%}#&###%~%@#0###%[&##$###&$%0#@###%1%{#(###%|%:#6###%;%_#*###%`%}#&###%~&##$###&$%<#4###%=&##$###&$%{#(###%|%}#&###%~&##$###&$%}#&###%~%{#(###%|&##$###&$%:#6###%;%6#:###%7&##$###&$%4#<###%5%}#&###%~%{#(###%|%@#0###%[%@#0###%[%_#*###%`%@#0###%[%{#(###%|%}#&###%~%@#0###%[&##$###&$%}#&###%~%{#(###%|%{#(###%|%{#(###%|&##$###&$%@#0###%[%{#(###%|%@#0###%[%{#(###%|%}#&###%~&##$###&$%{#(###%|%@#0###%[%{#(###%|%{#(###%|%@#0###%[%{#(###%|%_#&###&}#_#*###%^#+#$###+]%|#'###%}%{#(###%|%)#&###&$%}#&###%~#'#0###')%_#*###%`$]#6###%?$%#&###0(%]#,###%^%'#&###(5$3#%###%=#3#%###$5$;#,###%7#9#(###'@$5#)###$@%~#%###&##*#$###&4&##$###&$#8#(###2?%`#)###%{#2#2###+%%}#&###%~#%#$###+6%7#9###%8#`#0###.{%|#'###%}%@#0###%[#)#(###$>#`#&###%0%~#%###&##$#0###2)%'#%###),%]#,###%^#,#$####0#,#1####]%,#6###%4#<#'####@&##$###&$###&###,2&##$###&$###$###,.%~#%###&##:#0###%{#'#3###%.#[#%###(;%@#0###%[#8#(###&6$1#&###%'#|#$###$7%~#%###&##$#(####:#;#'###3{#~#*###%'%>#2###%?#1#(###([#*#+###*%%_#*###%`$&#4###&5%[#.###%]#,#2###**%}#&###%~#%#,###$+#2#)###>#%9#&###(?%~#%###&####$###&>%}#&###%~#]#*###$.#%#5###'8%{#(###%|$##&###&<%{#(###%|#'#$###+9%%#0###(^%1#?###%2%6#$###9(%%#)###,_$[#'###%<#4#*###&$###<####'%0#@###%1#?#,###)%%##*###2:$8#(###2|#,#'###'?%&#%###%[#.#+###,6%|#'###%}#&#6####_%`#)###%{$##*###99#)#&###(;%4#%###1<%?#(###,@%2#>###%3#,#&####3#.#*###$$%##$###'9%0#4###*[%7#9###%8#8#]####<#{#%###%9%1#?###%2#>#:###0;###`####}%&#$###;6%$#%###;$&##$###&$###0###5<%[#.###%]$5#0###,{%]#,###%^#%#$###).%6#&###'$%[#.###%]#,#&###58#,#%###2:%7#9###%8#&#&###5+%*#,###%8#8#?###$,$]#.###%<#4#(###$6%_#*###%`#)#4####^#]#&###|7#]#,###0*%}#&###%~#%#6###':$5#=###:8$%#3###0,%>#'###&`%,#0###:}%,#$##$5*%8#8###%9#7#{###%`%:#*###*7%$#.###8=$:#(###&$###&##$][%{#(###%|#%#(###.,%)#`###%*#_#&###60&##$###&$###<###+.%5#2###;|$&#$###03%@#'##$~&#`#+###'6${#,##$:4%[#.###%]#(#*##$03#2#2###|6$9#)###0<#8#9###34$]#$##%'`#;#&###<6#$#$###4>#{#8##$(|%<#4###%=#3#$##$+~#(#[###}:%?#1###%@#0#&####^#=#(###%|#'#,####_%*#'##$@#%}#%##$3]%##5###3(%(#$##+4]#6#(####]%'#|###%(#'#&###+]%=#)##'74$^#2##%15%2#>###%3#9#,##%38#$#'##&3$$*#|##3(9#6#0##)^{$`#.##'5($3#0###%$$##)##&:2%]#&##%<*#~#&##$]>$}#'###%'#|#)#&89~%6#1".toList
def d301:List d1:=
  N5.d85 d300.n0 12656 "#>#:#6#3#0#,#+#)#(#'#'#&#&#%#%#%#$".toList
def row113:d3:= {
  height:= d300,
  goods:= d299,
  layers:= d301
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d298:d98 row113 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d51:
    ∀ n j:ℕ,1 ≤ 113 ∧ 113 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 113 ≤ p ∧ p ∣ Nat.choose n 113 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d298 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d304:d5:= { i:= 114,r:= 37,s:= 79,n0Power10:= 10 }
def d303:List d4:=
  N5.d84 [] 0 "###)+&$#$###&%%{#)###%|&##%###&$&%#####&&&%#####&&%}#'###%~%>#3###%?%}#'###%~&##%###&$&%#####&&%]#.###%^&##%###&$&%#####&&&%#####&&%}#'###%~&##%###&$&%#####&&%}#'###%~%{#)###%|&##%###&$&%#####&&%}#'###%~&%#####&&%_#+###%`%}#'###%~&%#####&&%{#)###%|&##%###&$%}#'###%~%@#1###%[&%#####&&&##%###&$%}#'###%~&##%###&$%{#)###%|%}#'###%~&##%###&$%0#[###%1&##%###&$&%#####&&&%#####&&&%#####&&%}#'###%~&##%###&$&%#####&&%}#'###%~&##%###&$%}#'###%~&##%###&$%}#'###%~%{#)###%|&##%###&$%6#;###%7&%#####&&%_#+###%`&%#####&&%}#'###%~%8#9###%9%{#)###%|%}#'###%~&%#####&&%8#9###%9%}#'###%~%@#1###%[&%#####&&%{#)###%|%{#)###%|&%#####&&&%#####&&%_#+###%`&%#####&&%}#'###%~%_#+###%`&%#####&&%6#;###%7&%#####&&%>#3###%?%]#.###%^&%#####&&%_#+###%`%]#.###%^%:#7###%;&%#####&&&##%###&$%}#'###%~%{#)###%|&##%###&$%}#'###%~%_#+###%`%}#'###%~&##%###&$%{#)###%|%]#.###%^%:#7###%;%{#)###%|&##%###&$%@#1###%[%{#)###%|%}#'###%~%8#9###%9&%#####&&%:#7###%;%{#)###%|%@#1###%[%]#.###%^%_#+###%`%}#'###%~%:#7###%;&%#####&&%:#7###%;&%#####&&&%#####&&&%#####&&&##%###&$%}#'###%~%{#)###%|$,#)###*_%}#'###%~%{#)###%|%)#'###&#%~#&###&##'#1###(#%7#:###%8#=#%###1.%}#'###%~&$#####+~#4#%###$5%^#,###%_#[#####'3$6#)###$@&##%###&$#*#%###%`%]#.###%^$.#%###07%0#0###%[&$#$###&%#*#1###)^#?#'###$.%~#&###&##%#%###+8%5#<###%6$]#####.`%}#'###%~#&#1###%,%|#(###%}#+#)###$8&##%###&$#$#1###83%^#,###%_#9#%###$%%.#6###%4#=#'####@&$#$###&%###'###,1&$#$###&%###%###,,&##%###&$#:#1###%`#(#3###%.#]#%###(;%[#0###%]#8#)###&5$2#&###%'#}#$###$7$:#%###76$##*###%'%?#2###%@#1#####1>%~#&###&#$&#####&4%]#.###%^#,#3###*)%~#&###&##%#.###$*#3#)###%)#{#+###;@%>#,###(^&##%###&$###%###&=%~#&###&##6#####([%|#(###%}$######&;%|#(###%}#'#%###+(%`#*###%{#)#)###&0%2#?###%3%6#####9'%&#)###,_$]#'###%<#5#*###&$#$#<####>%3#'###*^%$#*###=?###$###%]#.#'###'?%'#%###%[#0#+###,6%}#'###%~#&######^%{#)###%|$##+###98#*#&###(;%5#%###1<%@#(###,;%8#9###%9#,#####(|%1#4###*[%8#9###%9#8######;#|#%###%9%2#?###%3#}#####0:#$#`####(%%$####%&#~#1###:*&##%###&$#$#####$$#3#3###+_%'#}###%(#@#%###*#&$#$###&%###1###62%{#)###%|#:#####7&%7#&###'$%]#.###%^#,#'###57#.#%###2:%8#9###%9#&#'###.$%~#&###&####)###(>#9#?###$,$^#.###%<#5#(###$6%`#*###%{#)######]#^#&###7(%<#'###%}#'#<###=;%~#&###&##%#7###'9$6#=###8~&$#$###&%###=###(~$<$%###&[%?#'###&`%.#0###:}%.#$###)_$;#%###%~#&#'###.;#;#7###%_#+#:###^+$2#]###((%;#*###*7%%#.###8=$;#(###&$#$#&###_;#>#)###})%|#(###%}#%#)###.4$6#&###+7#%#:###$%%##%###*~$)#*###$]&$#$###&%#######+,%6#2###;|$'#$###03%[#'###%~#&#'####_%+#0###%6#;#%###05$(#(##$73#{#+###)=#`#1##$8+%]#.###%^#(#+###5{&$#$###&%###=###[4#3#2###|6$:#)###.#%]#.###%^#,#####+5%,#)###']$^#$##%'`#<#&###<6#%#$###29%{#)###%|#(####$((%=#4###%>#3#%##$+}#)#[###~@${#*###%3#>#(###%|#(#,####_%+#'##$@#%~#%##$0~#3#.###$]%2#?###%3#>#1###1]%)#$##&+.%<#%##(*8#7#(####@%*#`###%+#'#'###+[%>#)##%><%]#%##'(+%3#>###%4#9#.##%07$`#(###&##%#'##$[;%6#2###19$:#2##$,{$+#|##%+;%]#.###%^#%#1##*~1%=#$##$+;%>#3###%?#+#%##%98#7#0##)^{${#.##'7)$$#)##&3~%{#(###)3%^#&##%<*$##&##$]>$~#'###%'#}#)##:[?%8#,##0;{%##$#%<)3%7#1".toList
def d305:List d1:=
  N5.d85 d304.n0 12882 "#^#>#:#7#4#1#.#,#*#)#(#'#'#&#&#%#%#%#%#$".toList
def row114:d3:= {
  height:= d304,
  goods:= d303,
  layers:= d305
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d302:d98 row114 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d52:
    ∀ n j:ℕ,1 ≤ 114 ∧ 114 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 114 ≤ p ∧ p ∣ Nat.choose n 114 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d302 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d308:d5:= { i:= 115,r:= 38,s:= 80,n0Power10:= 10 }
def d307:List d4:=
  N5.d84 [] 0 "###).&##&###&$%{#*###%|&##&###&$&%#$###&&&%#$###&&%}#(###%~%>#4###%?%}#(###%~&##&###&$&%#$###&&%]#0###%^&##&###&$&%#$###&&&%#$###&&%}#(###%~&##&###&$&%#$###&&%}#(###%~%{#*###%|&##&###&$&%#$###&&%}#(###%~&%#$###&&%_#,###%`%}#(###%~&%#$###&&%{#*###%|&##&###&$%}#(###%~%@#2###%[&%#$###&&&##&###&$%}#(###%~&##&###&$%{#*###%|%}#(###%~&##&###&$%0#]###%1&##&###&$&%#$###&&&%#$###&&&%#$###&&%}#(###%~&##&###&$&%#$###&&%}#(###%~&##&###&$%}#(###%~&##&###&$%}#(###%~%{#*###%|&##&###&$%6#<###%7&%#$###&&%_#,###%`&%#$###&&%}#(###%~%8#:###%9%{#*###%|%}#(###%~&%#$###&&%8#:###%9%}#(###%~%@#2###%[&%#$###&&%{#*###%|%{#*###%|&%#$###&&&%#$###&&%_#,###%`&%#$###&&%}#(###%~%_#,###%`&%#$###&&%6#<###%7&%#$###&&%>#4###%?%]#0###%^&%#$###&&%_#,###%`%]#0###%^%:#8###%;&%#$###&&&##&###&$%}#(###%~%{#*###%|&##&###&$%}#(###%~%_#,###%`%}#(###%~&##&###&$%{#*###%|%]#0###%^%:#8###%;%{#*###%|&##&###&$%@#2###%[%{#*###%|%}#(###%~%8#:###%9&%#$###&&%:#8###%;%{#*###%|%@#2###%[%]#0###%^%_#,###%`%}#(###%~%:#8###%;&%#$###&&%:#8###%;&%#$###&&&%#$###&&&%#$###&&&##&###&$%}#(###%~%{#*###%|%{#*###%|&##&###&$$5#*###&4$6#(###$}$(#(###$8&%#$###&&###&####^&##&###&$#'#2###''%{#*###%|%:#8###%;$)#$###0*%_#,###%`%'#(###(3$5#%###%=#5#%###$5$=#,###%7#;#(###)6&$#%###&%#*#&###&2&%#$###&&#8#$###2=%|#)###%}#2#$###+#&##&###&$#%#&###+4%9#9###%:#`#$###._%~#'###&#%@#2###%[#)#*###$<#|#&###%0&$#%###&%#$#2###2'%)#%###),%_#,###%`#9#&###$$%0#6###%4#>#'###%:#8#4###.9&%#$###&&###&###&<#$#,###(;&$#%###&%#:#2###%_#)#3###%.#^#%###(;%]#0###%^#8#*###&4&##&###&$#1#(####:&$#%###&%#$#*####8#=#'###3{$$#*###%'%@#2###%[#1#$###(?#,#+###)}&##&###&$$&#$###&3%^#.###%_#,#4###*(&##&###&$#%#0###$)#4#)###%)#|#+###;@%_#,###%`#+#:###%}&$#%###&%###&###&<&##&###&$#]#$###$+#'#5###(4%`#+###%{#*#$###%[%}#(###%~#'#&###+'%7#*###)*%3#?###%4%6#$###+#$4#0###,3$5#'###$@%`#+###%{#*#(###*|$^#'###%<#6#*###&$#%#<####'%2#@###%3#?#$###)#%%#*###2:$:#(###0(#$#$###%]#0#'###5|%~#'###&##&#$####]%|#)###%}$##,###97#+#&###(;%6#%###1<%[#(###,;%9#9###%:#=#$###$2%%#$###'9%2#4###*[%9#9###%:#8#$####:#}#%###%9%3#?###%4#}#$###09#%#`####}%(#$###;6%&#%###;$&%#$###&&###2###5:%^#.###%_$5#2###,_%_#,###%`#%#&###)+%8#&###'$%^#.###%_#,#(###56#0#%###?(&##&###&$###*###&(%,#,###%8#:#?###$,$_#.###%<#6#(###%{#*#'###%,#_#&###7(%=#'###%}#(#<###24#_#,###0*&##&###&$#%#8###'8$7#=###:8$'#3###0,%@#'###&&###'####]%0#0###:}%0#$###94#<#7###%_#,#:###]}$=#8###(4%<#*###*7%&#.###8=$<#(###&$#%#&##$72$7#0###04%}#(###%~#%#*###.*%+#`###%,$$#(###&5#(#%###&##&#:###$%%$#%###.}${#0###.'%7#2###|##(#<####0%]#'###%~#'#'####_%,#0###%6#<#%###05$)#(##$;_$}#,###%*#{#1##$8+%^#.###%_#(#,###5`%]#$###_6#4#2###|6$;#)###0<#:#9###34$_#$##%'`#=#&###<6#&#$###29%|#)###%}#(#$##$('%>#4###%?#3#&##$+|#*#[###}:%[#1###%]#0#(####[#?#(###%|#)#,####_%,#'###8+%[#,##$*]&##%##$3]%%#5###3(%*#$##+58%+#`###%,#_#(###+@%?#)##%><%^#%##$]]$`#2##%15%4#>###%5#9#0###<{#.#,##$=:${#(###&##&#'##$[;%7#2###19$;#2##$+%#?#)###$_$,#|##081%?#3###%@#+#&##%97#8#0##)^{$|#.##'5($5#0###%$$%#)##&:2%_#&##%<*$$#&##$]>%##'###%'#~#)##:[?%9#,#%|].%8#1".toList
def d309:List d1:=
  N5.d85 d308.n0 13110 "#[#<#9#5#3#0#,#+#*#)#(#'#&#&#%#%#%#%#$#$".toList
def row115:d3:= {
  height:= d308,
  goods:= d307,
  layers:= d309
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d306:d98 row115 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d53:
    ∀ n j:ℕ,1 ≤ 115 ∧ 115 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 115 ≤ p ∧ p ∣ Nat.choose n 115 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d306 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d312:d5:= { i:= 116,r:= 38,s:= 81,n0Power10:= 10 }
def d311:List d4:=
  N5.d84 [] 0 "###)1&&#$###&'&'#####&(&%#%###&&&%#%###&&&%#%###&&%_#.###%`&%#%###&&%}#)###%~%{#+###%|%{#+###%|%4#?###%5&##'###&$&%#%###&&&'#####&(&%#%###&&%_#.###%`&%#%###&&%}#)###%~%{#+###%|&##'###&$&%#%###&&%}#)###%~&%#%###&&%_#.###%`%}#)###%~&%#%###&&%{#+###%|&##'###&$%}#)###%~%@#3###%[&%#%###&&&##'###&$%}#)###%~&##'###&$%{#+###%|%}#)###%~&##'###&$&'#####&(&%#%###&&%{#+###%|&%#%###&&%:#9###%;&##'###&$&'#####&(&%#%###&&%{#+###%|&%#%###&&&%#%###&&%8#;###%9&'#####&(%@#3###%[&##'###&$%6#=###%7&%#%###&&%_#.###%`&%#%###&&%}#)###%~%8#;###%9&'#####&(&##'###&$&%#%###&&&'#####&(%{#+###%|%@#3###%[%8#;###%9&'#####&(&##'###&$%}#)###%~&##'###&$&%#%###&&&'#####&(%_#.###%`%{#+###%|&'#####&(&%#%###&&%4#?###%5&%#%###&&&##'###&$&%#%###&&&'#####&(%_#.###%`%{#+###%|%]#1###%^%{#+###%|&%#%###&&%2#[###%3%}#)###%~%{#+###%|&%#%###&&%4#?###%5%_#.###%`&%#%###&&%}#)###%~%:#9###%;&%#%###&&&%#%###&&&##'###&$&%#%###&&%]#1###%^&%#%###&&%_#.###%`%}#)###%~&##'###&$%]#1###%^&%#%###&&&%#%###&&%{#+###%|&%#%###&&%:#9###%;&%#%###&&&%#%###&&&%#%###&&&##'###&$&'#####&(%@#3###%[%{#+###%|&##'###&$%{#+###%|&%#%###&&%5#1###'@&$#&###&%#%#####'&%|#*###%}$]#9###%<$(#&###1*#<#)####_%~#(###&##'#3###&2$6#%###%=#6#%###$5$>#,###%7#<#(###'@$8#)###$@&%#%###&&#$#'###&[&$#&###&%#(#5###26%@#3###%[#2#%###)?#[#'###$.&$#&###&%#%#'###+3%:#9###%;$]#####.^&##'###&$#&#3###%*#=#(###%)#}#&###%;#8#&###4`%*#%###).%_#.###%`#,#'###$#%1#6###%4&##'###&$#^#`###.&&&#$###&'###'###,*&%#%###&&#:#####%^#*#3###%.#_#%###(;%^#0###%_#.#+###&3$4#&###%'$##$###$7&%#%###&&#$#+####7#>#'###3{$%#*###%'%[#2###%]#1#%###1@%|#*###%}$&#%###&2%_#.###%`#,#5###*'%3#&###|{&%#%###&&###'###&;&$#&###&%#]#%###$*#(#5###'8%~#(###&##'#%###&9%~#(###&##'#'###+&%|#*###%}#)#+###&,%4#?###%5%6#%###62$6#'###$@%{#+###%|#*#####*{$_#'###%<#7#*###&$#&#<####>%5#'###*^%&#*###2:$;#(###0(#%#$###%]#1#'###'?%)#%###%[#2#+###,6%>#'###'=%:#9###%;#8#%###8~#,#&###(;%7#%###1<%]#(###,@%5#>###%6#,#%###(`%3#4###*[%:#9###%;$8#%###&&%4#?###%5#>#####08#&#`####}%)#$###;6%'#%###;$&&#$###&'###3###59%_#.###%`$5#3###7{%9#&###'$%_#.###%`#,#####55#1#%###2:%:#9###%;#&#)###,~&$#&###&%###+###&'%.#,###%8#;#?###$,$`#.###%<#7#(###$6%|#*###%}#)#%####@#`#&###7(%>#'###%}#)#<###=;&$#&###&%#%#####'7$8#=###:8$(#3###*7$>$%###&[%[#'###&&#$#'####]%1#0###:}%1#$##$5*%;#8###%<#7#~###%]%=#*###*7%'#.###8=$=#(##$`]%~#(###&##%#+###.)%,#`###%.$$#)###&4#)#%###&##'#:###$%%%#%###*~$+#*###$]$1#$###00%8#2###;|$)#$###03%^#'###).#=#%###05$*#(##$73#}#+##$>`%_#.###%`#(#.###7@#|#$##$@$$<#)###0<#;#9###34$`#$##%'`#>#&###<6#'#$###29%}#)###%~#(#%##$(&%?#4###%@#3#'##$+{#+#[###}:%]#1###%^#0#)####@#@#(###%|#*#,####_%.#'##$@#&$#%##.*?#9#(####]%*#|###%+#'#)###+?%@#)##%><%_#%##$]]${#2##%15%5#>###%6#9#####<`#0#,##$@:#'#'##&1*#@#)###$_$.#|##%+;%_#.###%`#%#3##,*`%@#3###%[#+#'##%96#9#0##)^{$}#.##'5($6#0###%$$&#)##&:2%`#&##'4`%$#'###%'$##)##:[?%:#,".toList
def d313:List d1:=
  N5.d85 d312.n0 13340 "#@#;#7#4#1#.#,#*#)#(#'#'#&#&#%#%#%#$#$#$".toList
def row116:d3:= {
  height:= d312,
  goods:= d311,
  layers:= d313
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d310:d98 row116 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d54:
    ∀ n j:ℕ,1 ≤ 116 ∧ 116 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 116 ≤ p ∧ p ∣ Nat.choose n 116 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d310 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d316:d5:= { i:= 117,r:= 38,s:= 81,n0Power10:= 9 }
def d315:List d4:=
  N5.d84 [] 0 "###)3&%#&###&&&'#$###&(&%#&###&&&%#&###&&&%#&###&&%_#0###%`&%#&###&&%}#*###%~%{#,###%|%{#,###%|%4#@###%5&##(###&$&%#&###&&&'#$###&(&%#&###&&%_#0###%`&%#&###&&%}#*###%~%{#,###%|&##(###&$&%#&###&&%}#*###%~&%#&###&&%_#0###%`%}#*###%~&%#&###&&%{#,###%|&##(###&$%}#*###%~%@#4###%[&%#&###&&&##(###&$%}#*###%~&##(###&$%{#,###%|%}#*###%~&##(###&$&'#$###&(&%#&###&&%{#,###%|&%#&###&&%:#:###%;&##(###&$&'#$###&(&%#&###&&%{#,###%|&%#&###&&&%#&###&&%8#<###%9&'#$###&(%@#4###%[&##(###&$%6#>###%7&%#&###&&%_#0###%`&%#&###&&%}#*###%~%8#<###%9&'#$###&(&##(###&$&%#&###&&&'#$###&(%{#,###%|%@#4###%[%8#<###%9&'#$###&(&##(###&$%}#*###%~&##(###&$&%#&###&&&'#$###&(%_#0###%`%{#,###%|&'#$###&(&%#&###&&%4#@###%5&%#&###&&&##(###&$&%#&###&&&'#$###&(%_#0###%`%{#,###%|%]#2###%^%{#,###%|&%#&###&&%2#]###%3%}#*###%~%{#,###%|&%#&###&&%4#@###%5%_#0###%`&%#&###&&%}#*###%~%:#:###%;&%#&###&&&%#&###&&&##(###&$&%#&###&&%]#2###%^&%#&###&&%_#0###%`%}#*###%~&##(###&$%]#2###%^&%#&###&&&%#&###&&%{#,###%|&%#&###&&%:#:###%;&%#&###&&&%#&###&&&%#&###&&&##(###&$&'#$###&(%@#4###%[%{#,###%|&##(###&$%{#,###%|&%#&###&&%]#2###%^&%#&###&&%##0###(}%}#*###%~$(#:###2@%{#,###%|%'#*###*~#7#%###$5$?#,###%7#=#(###&(###6###$;$9#)###$@&&#%###&'#*#(###&@&%#&###&&#%#6###2+%~#)###&##(#&###)>#]#'###$.&%#&###&&#%#(###+5%8#<###%9#`#$###.]&$#'###&%%@#4###%[#&#,###')%_#&###;'%{#,###%|#9#(####~%2#6###%4&$#'###&%#^#{###.%&'#$###&(###(###&:#&#,###(;&&#%###&'#$#$###(%#`#%###(;%_#0###%`#8#,###&2$5#&###%'$$#$###$7&&#%###&'#$#,####6#?#'###3{$&#*###%'%]#2###%^#1#&###(=#0#+###)}&%#&###&&#0#&###&1%`#.###%{#,#6###*&&%#&###&&#%#2###$'#6#)###>#%=#&###(?&&#%###&'###(###&:&%#&###&&#6#&###(>&##(###&$$##&###&8&##(###&$#'#(###+%%}#*###%~#)#,###&+%5#?###%6%6#&###*}$6#0###1&%)#)###16#8#*###&$%8#<###%9#?#$###(}%'#*###2:$<#(###0(#&#$###%]#2#'###'?%*#%###%[#3#+###,6&$#'###&%#&#&####@%~#)###&#$##0###95#.#&###(;%8#%###1<%^#(###7%%4#4###*[%;#9###%<$8#&###&%%5#?###%6#>#$###07#'#`####}%*#$##$*7&'#$###&(###4###58%`#.###%{$5#4###,]%{#,###%|#%#(###.*%`#.###%{#,#$###54#2#%###2:%;#9###%<#&#*###,{###$###+@#<#?###(1%}#*###%~#)#&####?#{#&###7(%?#'###%}#*#<###24#{#,###0*&%#&###&&#%#$###>~$)#3###0,%]#'###&&#%#'####]%2#0##%$4$5#]###1<%(#.###8=$>#(###&$#'#&###+6###+##$:0&##(###&$#%#,###.(%.#`###%0#_#*###6*&'#$###&(###&###+)%9#2###;|$*#$###03%_#'###).#>#%###05$+#(##$73#~#+###'6%##,###%*#}#1##$8+%`#.###%{#(#0##$0.#6#2###|6$=#)###0<#<#9###34${#$##%'`#?#&###<6#(#$###29%~#)###&##(#&##$(%%@#4###%[#0#(##$+`#,#[###}:%^#1###%_#0#*####?#[#(###%|#+#,####_%0#'##$@#&%#%##$3]%'#5###3(%,#$##+4]#:#(##&#1%`#%##'(+%6#>###%7#9#$##(?;#[#)###$_$0#|##%+;%`#.###%{#%#4##0_%#:#0##)^{$~#.##'7)$'#)##)*9$&#&##$]>%%#'###%'$$#)##:[?%;#,#%|].%:#1".toList
def d317:List d1:=
  N5.d85 d316.n0 13572 "#?#:#6#3#1#.#+#*#(#'#'#&#&#%#%#%#$".toList
def row117:d3:= {
  height:= d316,
  goods:= d315,
  layers:= d317
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d314:d98 row117 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d55:
    ∀ n j:ℕ,1 ≤ 117 ∧ 117 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 117 ≤ p ∧ p ∣ Nat.choose n 117 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d314 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d320:d5:= { i:= 118,r:= 39,s:= 82,n0Power10:= 9 }
def d319:List d4:=
  N5.d84 [] 0 "###)5&$#(###&%&'#%###&(&)#####&*%}#+###%~&%#'###&&&)#####&*%}#+###%~&%#'###&&&)#####&*%{#.###%|&%#'###&&&'#%###&(&)#####&*&'#%###&(%{#.###%|&)#####&*&%#'###&&&'#%###&(&)#####&*&%#'###&&%}#+###%~&##)###&$&'#%###&(&##)###&$%}#+###%~&)#####&*&%#'###&&&'#%###&(&%#'###&&&%#'###&&&##)###&$%}#+###%~&##)###&$%{#.###%|%}#+###%~&)#####&*%}#+###%~&%#'###&&%{#.###%|&%#'###&&%:#;###%;&)#####&*&'#%###&(&%#'###&&%@#5###%[&%#'###&&&)#####&*&'#%###&(&##)###&$&%#'###&&&%#'###&&&%#'###&&%}#+###%~%{#.###%|&%#'###&&%{#.###%|&)#####&*%}#+###%~&%#'###&&&)#####&*&'#%###&(%@#5###%[&)#####&*%]#3###%^%{#.###%|&)#####&*&%#'###&&%@#5###%[&%#'###&&%}#+###%~%_#1###%`&%#'###&&&'#%###&(&%#'###&&&%#'###&&&)#####&*%{#.###%|&'#%###&(&)#####&*&'#%###&(%>#7###%?&%#'###&&%{#.###%|%{#.###%|%}#+###%~&%#'###&&&)#####&*%}#+###%~&##)###&$&'#%###&(%@#5###%[&)#####&*&%#'###&&%}#+###%~%2#^###%3%}#+###%~&)#####&*%]#3###%^&##)###&$%}#+###%~&)#####&*&'#%###&(&%#'###&&&##)###&$&%#'###&&&'#%###&(&)#####&*&'#%###&(&%#'###&&&##)###&$&'#%###&(%@#5###%[%{#.###%|&##)###&$%{#.###%|&%#'###&&%]#3###%^&%#'###&&&)#####&*&%#'###&&&'#%###&($0#)###2+%|#,###%}%'#+###(0$8#%###%=#8#%###$5$@#,###%7#>#(###&(#$#6###$;$:#)###$@&'#%###&(#*#)###&?&&#&###&'#(#7###2*&##)###&$#2#####*|&&#&###&'#%#)###+1%<#9###%=#`#%###.[&$#'###*3$##&###%0&'#%###&(#$#5###8.%|#,###%}#9#)####}%?#6###%@&%#'###&&#7#.###,?&(#$###&)###)###,(&'#%###&(#:#%###%[#,#3###%.#{#%###(;%`#0###%{#8#.###&1$6#&###%'$%#$###$7&'#%###&(#$#.####5#@#'###3{$'#*###%'%^#2###%_#1#####1>%~#*###&#$&#'###&0%{#.###%|#,#7###*%&&#&###&'#%#3###$&#7#)###^?&'#%###&(#######&9&&#&###&'#]#'###$(#*#5###'8&$#(###&%#'#'###&7&$#(###&%#'#)###+4%*#0###(^%6#?###%7%6#####9#%*#)###,_${#'###%<#9#*###&$#(#<####>%7#'###*^%(#*###2:$=#(###7<%+#%###%[#4#+###,6&%#'###&&#&#'####?$}#)###%:#;#(###9`#0#&###(;%9#%###1<%_#(###,@%7#>###%8#,#'###(^%5#4###*[%<#9###%=#8#'###&0%*#~###%+#>#%###06#(#`####}%+#$###;6%)#%###;$&(#$###&)###5###57%{#.###%|$5#5###7_%;#&###(*$<#(###7(#3#%###2:%<#9###%=#&#+###,`#$#$###)+%1#,###%8#=#?###$,$|#.###%<#9#(###$6%~#*###&##)#'####>#|#&###:&#+#<###=;&&#&###&'#%#%###'5$:#=###:8$*#3###0,%^#'###&&#&#'####]%3#0##%$(%=#8###%>#7$$###%@%?#*###*7%)#.###8=$?#(##$`]&$#(###&%#%#####.'%0#`###%1#_#+###72#*#0###.'%:#2###;|$+#$###03%`#'###).#?#%###05$,#(##$73$##+###)=#~#1##$8+%{#.###%|#(#1##$0,#7#2###|6$>#)###0<#=#9###34$|#$##%'`#@#&##$##&##)###&$#(#'##$($%[#4###%]#3#)##$+_#.#[###}:%_#1###%`#0#+####>#]#(###%|#,#,####_%1#'##$@#&&#%##$3]%(#5##+]|#;#(####]%,#|###%.#'#+##%|.%{#%##$]]$}#2##%15%7#>###%8#9#%##%33#)#'##&1*#]#)###$_$1#|##3(9#;#0##0.$$8#0###%$$(#)##)*9$'#&##$]>&%#'###&&#&###&89#%;#1".toList
def d321:List d1:=
  N5.d85 d320.n0 13806 "#=#9#5#2#0#,#*#)#(#'#&#&#%#%#%#$#$".toList
def row118:d3:= {
  height:= d320,
  goods:= d319,
  layers:= d321
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d318:d98 row118 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d56:
    ∀ n j:ℕ,1 ≤ 118 ∧ 118 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 118 ≤ p ∧ p ∣ Nat.choose n 118 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d318 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d324:d5:= { i:= 119,r:= 39,s:= 83,n0Power10:= 9 }
def d323:List d4:=
  N5.d84 [] 0 "###)7&)#$###&*&%#(###&&&%#(###&&%}#,###%~&%#(###&&&)#$###&*%}#,###%~&%#(###&&&)#$###&*%{#0###%|&%#(###&&&'#&###&(&)#$###&*&'#&###&(%{#0###%|&)#$###&*&%#(###&&&'#&###&(&)#$###&*&%#(###&&%}#,###%~&##*###&$&'#&###&(&##*###&$%}#,###%~&)#$###&*&%#(###&&&'#&###&(&%#(###&&&%#(###&&&##*###&$%}#,###%~&##*###&$%{#0###%|%}#,###%~&)#$###&*%}#,###%~&%#(###&&%{#0###%|&%#(###&&%:#<###%;&)#$###&*&'#&###&(&%#(###&&%@#6###%[&%#(###&&&)#$###&*&'#&###&(&##*###&$&%#(###&&&%#(###&&&%#(###&&%}#,###%~%{#0###%|&%#(###&&%{#0###%|&)#$###&*%}#,###%~&%#(###&&&)#$###&*&'#&###&(%@#6###%[&)#$###&*%]#4###%^%{#0###%|&)#$###&*&%#(###&&%@#6###%[&%#(###&&%}#,###%~%_#2###%`&%#(###&&&'#&###&(&%#(###&&&%#(###&&&)#$###&*%{#0###%|&'#&###&(&)#$###&*&'#&###&(%>#8###%?&%#(###&&%{#0###%|%{#0###%|%}#,###%~&%#(###&&&)#$###&*%}#,###%~&##*###&$&'#&###&(%@#6###%[&)#$###&*&%#(###&&%}#,###%~%2#_###%3%}#,###%~&)#$###&*%]#4###%^&##*###&$%}#,###%~&)#$###&*&'#&###&(&%#(###&&&##*###&$&%#(###&&&'#&###&(&)#$###&*&'#&###&(&%#(###&&&##*###&$&'#&###&(%@#6###%[%{#0###%|&##*###&$%{#0###%|&%#(###&&%]#4###%^&%#(###&&&)#$###&*&%#(###&&&'#&###&(&##*###&$%*#@###.)%}#,###%~$.#,###(.$9#%###):#?#(###)6&(#%###&)#*#*###&,&)#$###&*#8#(###29&$#)###&%#2#$###*{&'#&###&(#%#*###+0%=#9###%>#`#&###.@&&#'###&'%|#$###'.$$#&###%0&(#%###&)#$#6###8,%}#,###%~#9#*####|%@#6###%[&%#(###&&#7#0###.#$@#$###)3#(#,###)(&(#%###&)#$#*###%*#.#3###%.#|#%###(;%{#0###%|#.#0###&0$7#&###%'$&#$###$7&(#%###&)#$#0####4#[#'###3{$(#*###%'%_#2###%`#1#$###1=&##*###&$$&#(###&.%|#.###%}#,#8###*$&'#&###&(#%#4###$%#8#)###>#%?#&###(?&(#%###&)###$###',%~#+###&##*#0####8#+#5###'8&%#(###&&$##(###(,$4#0###,>%+#0###(^%7#?###%8%6#$###8~%+#)###47%:#<###%;#?#&###({%)#*###2:$>#(###0(#(#$###%]#4#'###'?%,#%###%[#5#+###,6&&#'###&'#&#(####>$~#)###]$%:#%###1<%`#(###,@%8#>###%9#=#(###$,%)#$###'9%6#4###+[$~#$###%($%#%###%9%7#?###%8#>#&###05#)#`####}%,#$###;6%*#%###=4#=#(###6.%|#.###%}$##6###,@%}#,###%~#%#*###)'%<#&###(*$=#(###_?%=#9###%>#&#,###5%%2#,###%8#>#?###$,$}#.###%<#:#(###$6&##*###&$#)#(####=#}#&###7(%[#'###[<%'#*###)6$;#=###:8$+#3###4'%4#0###:}%4#$##$56$7#]###`.$@#(###&$#)#&###+6#%#+##$:0&%#(###&&#%#$###.&$]#`###87&)#$###&*###(###_$$,#$###6=#@#%###05$.#(##$73$$#+###'6%%#,###%*$##1##$8+%|#.###%}#(#2##$0+#8#2###|6$?#)##%^{#[#&##$%(#4#8##$(|%]#4###%^#3#*##%*3%`#1###%{#0#,###'4%2#'##$@#&'#%###&*###+##$0;%)#5##0^,%|#%##$]]$~#2##%15%8#>###%9#9#&##%32#*#'##&1*#^#)###$_$2#|##>4:$9#0##),:$(#&##$_]$&#)".toList
def d325:List d1:=
  N5.d85 d324.n0 14042 "#<#8#4#1#.#+#*#(#'#'#&#%#%#%#%#$#$".toList
def row119:d3:= {
  height:= d324,
  goods:= d323,
  layers:= d325
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d322:d98 row119 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d57:
    ∀ n j:ℕ,1 ≤ 119 ∧ 119 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 119 ≤ p ∧ p ∣ Nat.choose n 119 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d322 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d328:d5:= { i:= 120,r:= 39,s:= 84,n0Power10:= 9 }
def d327:List d4:=
  N5.d84 [] 0 "###)9&*#$###&+&)#%###&*&+#####&,&+#####&,&+#####&,&+#####&,&%#)###&&&'#'###&(&)#%###&*&+#####&,&+#####&,&'#'###&(&+#####&,&+#####&,&)#%###&*&'#'###&(&+#####&,&%#)###&&&+#####&,%_#3###%`&'#'###&(&+#####&,&+#####&,&+#####&,&%#)###&&&+#####&,&+#####&,%_#3###%`&+#####&,%}#.###%~&)#%###&*&+#####&,&+#####&,%}#.###%~&+#####&,&)#%###&*&%#)###&&&+#####&,&+#####&,&%#)###&&&+#####&,&%#)###&&&+#####&,%}#.###%~&)#%###&*&+#####&,&+#####&,%}#.###%~&+#####&,&)#%###&*&%#)###&&&+#####&,&'#'###&(&%#)###&&&+#####&,&+#####&,&##+###&$&%#)###&&%}#.###%~%@#7###%[&)#%###&*%]#5###%^%{#1###%|&)#%###&*&%#)###&&%@#7###%[&%#)###&&%}#.###%~%_#3###%`&+#####&,&+#####&,%]#5###%^&%#)###&&&)#%###&*&+#####&,&%#)###&&&'#'###&(&##+###&$&+#####&,&'#'###&(&%#)###&&&+#####&,&)#%###&*%}#.###%~&%#)###&&&+#####&,&)#%###&*&+#####&,%@#7###%[%<#;###%=&+#####&,&+#####&,&+#####&,&##+###&$&'#'###&(&+#####&,&%#)###&&&)#%###&*&'#'###&(&%#)###&&&+#####&,&+#####&,%{#1###%|&%#)###&&&)#%###&*&+#####&,&'#'###&(&+#####&,&+#####&,%:#=###%;&+#####&,&+#####&,%8#?###%9%}#.###%~&+#####&,&+#####&,&##+###&$&%#)###&&&+#####&,&'#'###&(%{#1###%|$4#)###'_&&#(###&'#'#%###({#:#%###$5$]#,###%7#@#(###)6&)#%###&*#*#####&=&(#&###&)#(#####2(&%#)###&&#(#%###*`&(#&###&)#%#+###+2%;#<###%<#`#'###.?&'#'###&(#&#####)9&)#%###&*#$#7###8,%}#.###%~#9#+####{%[#6###%]#5#)###%*#=#4###.9&*#$###&+###+###,&&)#%###&*#:#'###%?#0#3###%.#}#%###(;%|#0###%}#.#1###&.$8#&###'@%&#3###%5#]#'###3{$)#*###%'%`#2###%{#1#%###29%|#0###%}#.#####'@#:#6###)}###'####@%7#&###|{&)#%###&*###%###&7&(#&###&)#%#)###(;&&#(###&'$##)###(+$(#0###47%8#?###%9%6#####8}%,#)###,_$}#'###%<#;#*###&$#*#<####>%9#'###*^%*#*###2:$?#(###0(#)#$###%]#5#'###5|%]#'###)2#=#(###9`#2#&###(;%;#%###^>%7#4###*[%>#9###%?$8#)###%~%8#?###%9#>#####|^%+#%###=4#>#(###6.%}#.###%~$5#####<~$>#(###7(#5#%###2:%>#9###%?#&#.###79#?#?###$,$~#.###%<#;#(###%{#1#'###%,#~#&###7(%]#'###%}#.#<###=;&(#&###&)#%#####>{$,#3###0,%`#'###&&#(#'##%|6$[#(###07#&#+##$:0&&#(###&'#%#%###.%$^#`###87&*#$###&+###)##$(3%|#'###6?$0#(##&*,%}#.###%~#(#3###)`###%##%$]$@#)###0<#?#9##&8.&%#)###&&#(#)##$'~%^#4###%_#0#+##%*2%{#1###%|#0#.####<#_#(###%|#0#,####_%3#'##$@#&(#%###&*#$#+##$0;%*#5##0^,%}#%##'(+%9#>###%:#9#'##([2$3#|##_>($)#&##$_]$'#)".toList
def d329:List d1:=
  N5.d85 d328.n0 14280 "#;#6#3#0#,#*#)#(#'#&#&#%#%#%#$#$#$".toList
def row120:d3:= {
  height:= d328,
  goods:= d327,
  layers:= d329
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d326:d98 row120 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d58:
    ∀ n j:ℕ,1 ≤ 120 ∧ 120 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 120 ≤ p ∧ p ∣ Nat.choose n 120 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d326 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d332:d5:= { i:= 121,r:= 40,s:= 85,n0Power10:= 8 }
def d331:List d4:=
  N5.d84 [] 0 "###);&)#&###&*&)#&###&*&+#$###&,&+#$###&,&+#$###&,&+#$###&,&%#*###&&&'#(###&(&)#&###&*&+#$###&,&+#$###&,&'#(###&(&+#$###&,&+#$###&,&)#&###&*&'#(###&(&+#$###&,&%#*###&&&+#$###&,%_#4###%`&'#(###&(&+#$###&,&+#$###&,&+#$###&,&%#*###&&&+#$###&,&+#$###&,%_#4###%`&+#$###&,%}#0###%~&)#&###&*&+#$###&,&+#$###&,%}#0###%~&+#$###&,&)#&###&*&%#*###&&&+#$###&,&+#$###&,&%#*###&&&+#$###&,&%#*###&&&+#$###&,%}#0###%~&)#&###&*&+#$###&,&+#$###&,%}#0###%~&+#$###&,&)#&###&*&%#*###&&&+#$###&,&'#(###&(&%#*###&&&+#$###&,&+#$###&,&##,###&$&%#*###&&%}#0###%~%@#8###%[&)#&###&*%]#6###%^%{#2###%|&)#&###&*&%#*###&&%@#8###%[&%#*###&&%}#0###%~%_#4###%`&+#$###&,&+#$###&,%]#6###%^&%#*###&&&)#&###&*&+#$###&,&%#*###&&&'#(###&(&##,###&$&+#$###&,&'#(###&(&%#*###&&&+#$###&,&)#&###&*%}#0###%~&%#*###&&&+#$###&,&)#&###&*&+#$###&,%@#8###%[%<#<###%=&+#$###&,&+#$###&,&+#$###&,&##,###&$&'#(###&(&+#$###&,&%#*###&&&)#&###&*&'#(###&(&%#*###&&&+#$###&,&+#$###&,%{#2###%|&%#*###&&&)#&###&*&+#$###&,&'#(###&(&+#$###&,&+#$###&,%:#>###%;&+#$###&,&+#$###&,%8#@###%9%}#0###%~&+#$###&,&+#$###&,&##,###&$&%#*###&&&+#$###&,&'#(###&(%{#2###%|&%#*###&&&+#$###&,$@#$###+|$^#,###%7#[#(###)6&*#%###&+#*#$###&*&+#$###&,#8#*###2?%`#3###%{#(#&###*_&)#&###&*#%#,###+1%<#<###%=#`#(###25&(#'###&)#)#&###$6$&#&###%0&*#%###&+#$#8###8*&##,###&$#,#,###&.#%#'####@&+#$###&,###$###,(&+#$###&,###,###,%&*#%###&+#:#(###%>#1#3###*`%}#0###%~#.#2###&,$9#&###%'$(#$###$7&*#%###&+#$#2####2#^#'###69#;#&###*|#4#+###*%&%#*###&&$&#*###%`###0###%=#;#6###)}#$#'####@&)#&###&*#%#6###_?&*#%###&+###&###'*&$#+###&%#*#2####6#.#5###'8&'#(###&($##*###&4&'#(###&(#'#$###+1%.#0###(^%9#?###%:#>#$###8|%.#)###+:###*###$.$~#'###%<#<#*###&(#'#@####:%>#'###*^%+#*###2:$@#(###&,###(###*{#*#$###*7%0#%###%[#7#+###,6&(#'###&)#&#*####<&&#)###&'$##4###91#3#&###(;%<#%###;2%:#>###%;#=#$###$*%+#$###'9%8#4###*[%?#9###%@$8#*###%}#?#?##$#2%,#%###=4#?#(###6.%~#.###&#$5#$###<}$?#(###7(#6#%###2:%?#9###%@#&#0###78#@#?###(1$]#*###:^%^#'###%}#0#<###=;&)#&###&*#%#$###>`$.#3###4'%6#0##%$4$9#]###`.$]#(###&$#+#&###+6#'#+##$:0&'#(###&(#%#&###.$$_#`###87&+#$###&,###*###+%%=#2###;|$0#$###03%}#'###6?$1#(##$;_%'#,##$:4%~#.###&##(#4###)_#$#%##$'1#:#2##$,&#@#9##%8.#^#&##$##&&#)###&'#(#*##$'}%_#4###%`#3#,##%*1%|#1###%}#0#0###'2%4#'##$@#&*#%###&+#$#,##2'^%~#%##'(+%:#>###%;#9#(##%30#,#'##&3$$4#|##>4:$;#0##+'2$(#)".toList
def d333:List d1:=
  N5.d85 d332.n0 14520 "#:#5#2#.#+#*#(#'#'#&#%#%#%".toList
def row121:d3:= {
  height:= d332,
  goods:= d331,
  layers:= d333
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d330:d98 row121 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d59:
    ∀ n j:ℕ,1 ≤ 121 ∧ 121 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 121 ≤ p ∧ p ∣ Nat.choose n 121 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d330 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d336:d5:= { i:= 122,r:= 40,s:= 86,n0Power10:= 8 }
def d335:List d4:=
  N5.d84 [] 0 "###)=&(#(###&)&)#'###&*&+#%###&,&.#####&0&)#'###&*&+#%###&,&%#+###&&&'#)###&(&)#'###&*&+#%###&,&.#####&0&+#%###&,&+#%###&,&+#%###&,&)#'###&*&.#####&0&%#+###&&%{#3###%|&+#%###&,%_#5###%`&'#)###&(&+#%###&,&+#%###&,&+#%###&,&%#+###&&&+#%###&,&+#%###&,%_#5###%`&+#%###&,%}#1###%~&)#'###&*&+#%###&,&.#####&0%{#3###%|&+#%###&,&)#'###&*&%#+###&&&+#%###&,&+#%###&,&%#+###&&&+#%###&,&.#####&0&+#%###&,&)#'###&*&.#####&0&##.###&$&.#####&0%:#?###%;&+#%###&,&)#'###&*&%#+###&&&+#%###&,&.#####&0%{#3###%|&+#%###&,&+#%###&,&##.###&$&%#+###&&&.#####&0&+#%###&,%8#[###%9&'#)###&(&+#%###&,&)#'###&*&+#%###&,&%#+###&&&.#####&0&)#'###&*%}#1###%~&+#%###&,&+#%###&,&##.###&$&+#%###&,&+#%###&,%}#1###%~&+#%###&,&+#%###&,%{#3###%|%{#3###%|&)#'###&*&+#%###&,%}#1###%~&+#%###&,&%#+###&&%{#3###%|&+#%###&,&%#+###&&&)#'###&*&.#####&0&)#'###&*&.#####&0&%#+###&&&+#%###&,%_#5###%`&+#%###&,&'#)###&(&)#'###&*%]#7###%^%_#5###%`&.#####&0&)#'###&*&%#+###&&%{#3###%|&.#####&0%_#5###%`%}#1###%~&+#%###&,&+#%###&,&##.###&$&%#+###&&&+#%###&,&+#%###&,%]#7###%^&%#+###&&&)#'###&*&+#%###&,%}#1###%~&##.###&$&.#####&0&+#%###&,&%#+###&&%_#5###%`&+#%###&,&+#%###&,%<#+###&5$_#,###+}&+#%###&,#*#%###&;&*#&###&+#(#%###2&&'#)###&(#(#'###*^&*#&###&+#%#.###+0%=#<###%>#`#)###.=&)#'###&*#&#%###%$#^#(###%)$'#&###%;#>#&###;'&$#,###&%#+#.###&,&)#'###&*#^#%###,|&,#$###&.###.###,$&+#%###&,#:#)###%=#2#3###%.$##%###(;%~#0###&##%#3###&+$:#&###%'$)#$###$7&+#%###&,#$#3####1#_#'###6#%|#2###%}#1#'###1:&&#*###&'$&#+###%_#$#0###%=#<#6###*>%9#&###|{&+#%###&,###'###&5&*#&###&+#]#+###$$#0#5###'8&(#(###&)$##+###&3&(#(###&)#'#%###+0%0#0###(^%:#?###%;%6#%###[6#$#*###$.%##'###%<#=#*###&$#,#<####>%;#'###*^%,#*###2:$[#(###&,#$#(###*{#+#$###*7%1#%###%[#8#+###,6&)#'###&*#&#+####;%%#)###%:#?#(##$0^%;#>###%<#,#%###(?%9#4###*[%@#9###%[$8#+###%|#@#?##$#2%.#%###=4#@#(###6.&##.###&$$5#%##$(%#7#%###2:%@#9###%[#&#1###<^$^#*###:^%_#'###@9&*#&###&+#%#%###>_$0#3##%58$:#]##$)[#(#+##$:0&(#(###&)#%#'###.#$`#`###87&,#$###&.###+###+$%>#2###|0%~#'###6?$2#(##&*,&##.###&$#(#5##$0(#;#2###|6$]#)###0<#[#9##%8.#_#&##$%(#7#8##$*|$.#$##%+*%}#1###%~#0#1###'1%5#'##$@#&+#%###&,#$#.##$09%,#5##0^,&##%##'(+%;#>###%<#9#)##%3.#.#'##[];$<#0##),:$+#&##$_]$)#)".toList
def d337:List d1:=
  N5.d85 d336.n0 14762 "#9#4#1#.#+#)#(#'#&#&#%#%#%".toList
def row122:d3:= {
  height:= d336,
  goods:= d335,
  layers:= d337
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d334:d98 row122 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d60:
    ∀ n j:ℕ,1 ≤ 122 ∧ 122 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 122 ≤ p ∧ p ∣ Nat.choose n 122 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d334 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d340:d5:= { i:= 123,r:= 40,s:= 86,n0Power10:= 8 }
def d339:List d4:=
  N5.d84 [] 0 "###)?&'#*###&(&)#(###&*&+#&###&,&.#$###&0&)#(###&*&+#&###&,&%#,###&&&'#*###&(&)#(###&*&+#&###&,&.#$###&0&+#&###&,&+#&###&,&+#&###&,&)#(###&*&.#$###&0&%#,###&&%{#4###%|&+#&###&,%_#6###%`&'#*###&(&+#&###&,&+#&###&,&+#&###&,&%#,###&&&+#&###&,&+#&###&,%_#6###%`&+#&###&,%}#2###%~&)#(###&*&+#&###&,&.#$###&0%{#4###%|&+#&###&,&)#(###&*&%#,###&&&+#&###&,&+#&###&,&%#,###&&&+#&###&,&.#$###&0&+#&###&,&)#(###&*&.#$###&0&##0###&$&.#$###&0%:#@###%;&+#&###&,&)#(###&*&%#,###&&&+#&###&,&.#$###&0%{#4###%|&+#&###&,&+#&###&,&##0###&$&%#,###&&&.#$###&0&+#&###&,%8#]###%9&'#*###&(&+#&###&,&)#(###&*&+#&###&,&%#,###&&&.#$###&0&)#(###&*%}#2###%~&+#&###&,&+#&###&,&##0###&$&+#&###&,&+#&###&,%}#2###%~&+#&###&,&+#&###&,%{#4###%|%{#4###%|&)#(###&*&+#&###&,%}#2###%~&+#&###&,&%#,###&&%{#4###%|&+#&###&,&%#,###&&&)#(###&*&.#$###&0&)#(###&*&.#$###&0&%#,###&&&+#&###&,%_#6###%`&+#&###&,&'#*###&(&)#(###&*%]#8###%^%_#6###%`&.#$###&0&)#(###&*&%#,###&&%{#4###%|&.#$###&0%_#6###%`%}#2###%~&+#&###&,&+#&###&,&##0###&$&%#,###&&&+#&###&,&+#&###&,%]#8###%^&%#,###&&&)#(###&*&+#&###&,%}#2###%~&##0###&$&.#$###&0&+#&###&,&%#,###&&%_#6###%`&+#&###&,&+#&###&,&%#,###&&&.#$###&0%]#(###(~&,#%###&.#$#&###&:&+#&###&,#(#&###2%&(#)###&)#(#(###*]&+#&###&,#%#0###,6%$#0###1(&*#'###&+%_#&###)[#?#&###;'$@#,###&'#*#1####]%_#6###%`&%#,###&&#7#4###,:%)#$###10&,#%###&.#:#*###%<#3#3###%.$$#%###0^$;#&###%'$*#$###$7&,#%###&.#$#4####0#`#'###6#%}#2###%~#1#(###26&##0###&$#.#&###%##%#0###%=#=#6###)}#&#'####@&+#&###&,#%#8####}#<#)###^?&,#%###&.###(###&4&+#&###&,#%#,###(8&)#(###&*$##,###&2&)#(###&*#'#&###+.%1#0###*;%[#9###%]#8#0###6|%1#)###+:#%#*###$.%$#'###%<#>#*###&(#)#@####:%@#'###=<#%#(###*{#,#$###*7%2#%###%[#9#+###1$#0#&###$+%&#)###%:#@#(###9`#5#&###(;%>#%###>'#(#*###$$%.#$###'9%:#4###*[%[#9###%]$8#,###%{#[#?##$#2%0#%###=4#[#(###6.&$#.###&%$5#&##$($#8#%###2:%[#9###%]#&#2###76#]#?###(1$_#*###:^%`#'###@9&+#&###&,#%#&###>^$1#3###4'%8#0##%$4$;#]##$)[#)#+##$:0&)#(###&*#%#(###,~${#`###87&.#$###&0###,###+#%?#2###|0&##'###6?$3#(###^]#$#3###]%%)#,##$:4&$#.###&%#(#6##$0'#<#2###|6$^#)###0<#]#9##%8.#`#&##$%(#8#8##&5'%~#1###&##0#2##$_0&,#%###&.#$#0##$08%.#5##0^,&$#%##'(+%<#>###%=#9#*#$%0*$*#)".toList
def d341:List d1:=
  N5.d85 d340.n0 15006 "#8#4#1#,#*#)#(#'#&#%#%#%#$".toList
def row123:d3:= {
  height:= d340,
  goods:= d339,
  layers:= d341
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d338:d98 row123 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d61:
    ∀ n j:ℕ,1 ≤ 123 ∧ 123 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 123 ≤ p ∧ p ∣ Nat.choose n 123 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d338 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d344:d5:= { i:= 124,r:= 41,s:= 87,n0Power10:= 8 }
def d343:List d4:=
  N5.d84 [] 0 "###)[&&#,###&'&)#)###&*&+#'###&,&.#%###&0&)#)###&*&+#'###&,&%#.###&&&'#+###&(&1#####&2&%#.###&&&.#%###&0&1#####&2&'#+###&(&+#'###&,&1#####&2&'#+###&(&1#####&2&+#'###&,&+#'###&,%}#3###%~&)#)###&*&+#'###&,&+#'###&,%}#3###%~&)#)###&*&+#'###&,&.#%###&0&)#)###&*&.#%###&0&+#'###&,&##1###&$&+#'###&,%]#9###%^&##1###&$&.#%###&0&##1###&$&+#'###&,%}#3###%~&+#'###&,%{#5###%|&+#'###&,%{#5###%|&+#'###&,&1#####&2&'#+###&(&##1###&$&.#%###&0%:#[###%;&+#'###&,&)#)###&*&%#.###&&&+#'###&,&.#%###&0%{#5###%|&+#'###&,&+#'###&,&##1###&$&%#.###&&&.#%###&0&+#'###&,&1#####&2%}#3###%~&1#####&2&.#%###&0&+#'###&,&1#####&2%}#3###%~&1#####&2&+#'###&,&'#+###&(&%#.###&&&%#.###&&&)#)###&*&.#%###&0&+#'###&,&)#)###&*&.#%###&0&##1###&$&+#'###&,&+#'###&,&'#+###&(&+#'###&,&)#)###&*&.#%###&0&1#####&2&+#'###&,&'#+###&(&)#)###&*&+#'###&,&.#%###&0&1#####&2&+#'###&,&+#'###&,&+#'###&,&'#+###&(&)#)###&*%]#9###%^%_#7###%`&.#%###&0&1#####&2%{#5###%|%{#5###%|&.#%###&0%_#7###%`%}#3###%~&+#'###&,&+#'###&,&1#####&2&+#'###&,&.#%###&0&1#####&2&.#%###&0&##1###&$&'#+###&(&##1###&$&%#.###&&&+#'###&,&'#+###&(%{#5###%|&%#.###&&&+#'###&,&+#'###&,%@#;###%[&+#'###&,&%#.###&&%>#=###%?&+#'###&,&##%###)5$5#%###%.$%#%###3)%|#3###0|%(#$###.1%?#<###%@#;#+###22#:#'###%6#`#(###%)$)#&###%;#@#&###;(&%#.###&&#,#1####]%`#6###%{&%#.###&&#7#5###,9%*#$###10&.#%###&0#:#+###%;#4#3###%.$%#%###(;&$#0###&%#%#5###&)$<#&###'@%*#3###%5#{#'###6#%~#2###&##1#####18&(#*###&)$&#.###%]#&#0###%=#>#6###)}#'#'####@%;#&###|{&.#%###&0###)###&3&,#&###&.#]#.####~#2#5###'8&*#(###&+$##.###&1&*#(###&+#'#'###+,%2#0###(^%<#?###%=#>#'###[4#&#*###$.%%#'###%<#?#*###08%0#*###5^#&#(###*{#.#$###*7%3#%###%[#:#+###,6%{#'###)2#[#(###9`#6#&###7+&##(###,@%=#>###%>#,#'###(=%;#4###*[%]#9###%^$8#.###%`#]#?##$#2%1#%###=4#]#(###6.&%#.###&&$5#'##$7:%]#9###%^#&#3###75#^#?###(1$`#*###:^%{#'###@9&,#&###&.#%#'###>]$2#3##%58$<#]##$)[#*#+##$:0&*#(###&+#%#)###,}$|#`###87&0#$###&1#######*~%@#2###|0&$#'###6?$4#(##&*,&%#.###&&#(#7##$+4###'##$#($_#)###0<#^#9##%8.#{#&##%.%$1#$##%+*&##1###&$#0#3###'.%7#'##$@#&.#%###&0#$####$07%0#5#$.*}$>#0".toList
def d345:List d1:=
  N5.d85 d344.n0 15252 "#7#3#0#+#*#(#'#&#&#%#%#$#$".toList
def row124:d3:= {
  height:= d344,
  goods:= d343,
  layers:= d345
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d342:d98 row124 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d62:
    ∀ n j:ℕ,1 ≤ 124 ∧ 124 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 124 ≤ p ∧ p ∣ Nat.choose n 124 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d342 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d348:d5:= { i:= 125,r:= 41,s:= 88,n0Power10:= 8 }
def d347:List d4:=
  N5.d84 [] 0 "###)^&1#$###&2&.#&###&0&)#*###&*&.#&###&0&+#(###&,&1#$###&2&+#(###&,&+#(###&,&+#(###&,%}#4###%~&1#$###&2&+#(###&,&.#&###&0&)#*###&*&.#&###&0&+#(###&,%{#6###%|&+#(###&,&)#*###&*&.#&###&0&##2###&$&+#(###&,%{#6###%|%}#4###%~&)#*###&*&+#(###&,&.#&###&0&)#*###&*&.#&###&0&+#(###&,&##2###&$&+#(###&,%]#:###%^&##2###&$&.#&###&0&##2###&$&+#(###&,%}#4###%~&+#(###&,%{#6###%|&+#(###&,%{#6###%|&+#(###&,&1#$###&2&'#,###&(&##2###&$&.#&###&0%:#]###%;&+#(###&,&)#*###&*&%#0###&&&+#(###&,&.#&###&0%{#6###%|&+#(###&,&+#(###&,&##2###&$&%#0###&&&.#&###&0&+#(###&,&1#$###&2%}#4###%~&1#$###&2&.#&###&0&+#(###&,&1#$###&2%}#4###%~&1#$###&2&+#(###&,&'#,###&(&%#0###&&&%#0###&&&)#*###&*&.#&###&0&+#(###&,&)#*###&*&.#&###&0&##2###&$&+#(###&,&+#(###&,&'#,###&(&+#(###&,&)#*###&*&.#&###&0&1#$###&2&+#(###&,&'#,###&(&)#*###&*&+#(###&,&.#&###&0&1#$###&2&+#(###&,&+#(###&,&+#(###&,&'#,###&(&)#*###&*%]#:###%^%_#8###%`&.#&###&0&1#$###&2%{#6###%|%{#6###%|&.#&###&0%_#8###%`%}#4###%~&+#(###&,&+#(###&,&1#$###&2&+#(###&,&.#&###&0&1#$###&2&.#&###&0&##2###&$&'#,###&(&##2###&$&%#0###&&&+#(###&,&'#,###&(%{#6###%|&%#0###&&&+#(###&,&+#(###&,%@#<###%[&+#(###&,&%#0###&&%>#>###%?&+#(###&,&.#&###&0&1#$###&2&'#(###5*%}#3###.@&.#&###&0#%#2###++%@#<###%[#;#,###21&,#'###&.#)#*###$2$*#&###%;#[#&###;'&'#,###&(#,#2####[%{#6###%|#5#0###%%#]#4###.9%+#$###10&0#%###&1#:#,###%:#5#3###%.$&#%###(;&%#0###&&#%#6###&($=#&###%'$,#$###$7&0#%###&1#$#6####,#|#'###6#&##2###&$#1#$###17&)#*###&*$&#0###%[#'#0###%=#?#6###)}#(#'####@&.#&###&0#%#:####{#>#)###^?&0#%###&1###*###'&&(#+###&)#*#&####2#3#5###'8&+#(###&,$##0###&0&%#(###6.%=#?###%>#>#(###[3#'#*###$.%&#'###%<#@#*###&(#+#@####:%]#'###*^%1#*###5^#'#(###*{#0#$###8?&,#'###&.#&#$####8%(#)###%:#]#(###9`#7#&###(;%@#%###;2%>#>###%?#=#(###$&%1#$###'9$~#4###*[%^#9###%_#8#0###%_#^#?##$#2%2#%###=4#^#(###6.&&#.###&'$5#(##$79%^#9###%_#&#4###74#_#?###@(%|#'###[<$>#*###@~$3#3###4'%:#0##&+)#+#+##$:0&+#(###&,#%#*###,|$}#`###9>#3#0###.'%[#2###|0&%#'###6?$5#(##$;_%+#,##$:4&&#.###&'#(#8##$+3#$#'###%>#>#2###|6$`#)###0<#_#9##']1$2#$##%,2#9#*###)(%8#'##$@#&0#%###&1#$#$##$06%1#5##0^,&&#%##);'#2#'##[];$?#0##+'2$,#)".toList
def d349:List d1:=
  N5.d85 d348.n0 15500 "#6#2#.#+#)#(#'#&#%#%#%#$#$".toList
def row125:d3:= {
  height:= d348,
  goods:= d347,
  layers:= d349
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d346:d98 row125 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d63:
    ∀ n j:ℕ,1 ≤ 125 ∧ 125 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 125 ≤ p ∧ p ∣ Nat.choose n 125 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d346 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d352:d5:= { i:= 126,r:= 41,s:= 89,n0Power10:= 8 }
def d351:List d4:=
  N5.d84 [] 0 "###)`&0#&###&1&.#'###&0&3#####&4&+#)###&,&1#%###&2&+#)###&,&+#)###&,&3#####&4&.#'###&0%:#^###%;&3#####&4&3#####&4&+#)###&,&1#%###&2&3#####&4&+#)###&,%}#5###%~&)#+###&*&3#####&4&3#####&4&.#'###&0&3#####&4&+#)###&,&1#%###&2&3#####&4%]#;###%^&+#)###&,&3#####&4&3#####&4&3#####&4&+#)###&,&1#%###&2&3#####&4&.#'###&0&##3###&$&+#)###&,%}#5###%~&3#####&4%@#=###%[&3#####&4&1#%###&2&'#.###&(&3#####&4&3#####&4&1#%###&2&+#)###&,&+#)###&,&3#####&4&%#1###&&&+#)###&,&3#####&4&.#'###&0&3#####&4&3#####&4&+#)###&,&1#%###&2&3#####&4&'#.###&(&1#%###&2%}#5###%~&1#%###&2&3#####&4&'#.###&(&1#%###&2&3#####&4&%#1###&&&+#)###&,&3#####&4%<#[###%=&%#1###&&&3#####&4&1#%###&2&+#)###&,&'#.###&(&+#)###&,&1#%###&2&3#####&4&%#1###&&&3#####&4&3#####&4&3#####&4%}#5###%~&1#%###&2&3#####&4%}#5###%~&%#1###&&&3#####&4&%#1###&&&%#1###&&&3#####&4&3#####&4&1#%###&2&3#####&4&.#'###&0&3#####&4&3#####&4&1#%###&2&+#)###&,&3#####&4&3#####&4%{#7###%|&3#####&4&'#.###&(&1#%###&2&'#.###&(&1#%###&2%}#5###%~&1#%###&2&3#####&4%{#7###%|&'#.###&(&##3###&$&%#1###&&&+#)###&,&3#####&4%<#[###%=&%#1###&&&3#####&4&%#1###&&%@#=###%[&+#)###&,&%#1###&&&3#####&4%{#7###%|&)#+###&*&.#'###&0&+#)###&,&+#)###&,&$#+###,6%~#3###0|%*#$###.1%[#<###%]#;#.###20#<#'###*+#]#&###&3###)###7[&'#.###&(#,#3####@%|#6###%}&3#####&4#)#####:6&1#%###&2#:#.###%9#6#3###%.$'#%###(;&&#0###&'#%#####&'$>#&###%'$.#$###$7&1#%###&2#$#7####+#}#'###6#&$#2###&%#1#%###1;&.#'###&0#`#####%8#(#0###%=#@#6###)}#)#'####@%=#&###|{&1#%###&2#######1&&,#(###&.$##1###&.&&#(###06%4#0###(^%>#?###%?#>#)##$)[%2#*###5^#(#(###*{#1#$###*7%5#%###%[#<#+###1$#3#&###$+%)#)###<5#8#&###(;%[#%###^>%=#4###+[&2#$###&3###7###$0#_#?##%($&'#.###&($5#)##%%[#`#?###(1$|#*###:^%}#'##$8;$4#3###4'%;#0##']6&,#(###&.#%#+###,{$~#`###9>#4#0###.'%]#2##$4#$6#(##&*,&'#.###&(#(#9##$+2#%#'##$#(${#)###0<#`#9##%8.#}#&##)49&1#%###&2#$####$05%2#5##0^,&'#%#$)8%$.#)".toList
def d353:List d1:=
  N5.d85 d352.n0 15750 "#5#1#,#*#)#'#&#&#%#%#$#$#$".toList
def row126:d3:= {
  height:= d352,
  goods:= d351,
  layers:= d353
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d350:d98 row126 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d64:
    ∀ n j:ℕ,1 ≤ 126 ∧ 126 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 126 ≤ p ∧ p ∣ Nat.choose n 126 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d350 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d356:d5:= { i:= 127,r:= 42,s:= 90,n0Power10:= 8 }
def d355:List d4:=
  N5.d84 [] 0 "###)|&.#(###&0&.#(###&0&3#$###&4&+#*###&,&1#&###&2&+#*###&,&+#*###&,&3#$###&4&.#(###&0%:#_###%;&3#$###&4&3#$###&4&+#*###&,&1#&###&2&3#$###&4&+#*###&,%}#6###%~&)#,###&*&3#$###&4&3#$###&4&.#(###&0&3#$###&4&+#*###&,&1#&###&2&3#$###&4%]#<###%^&+#*###&,&3#$###&4&3#$###&4&3#$###&4&+#*###&,&1#&###&2&3#$###&4&.#(###&0&##4###&$&+#*###&,%}#6###%~&3#$###&4%@#>###%[&3#$###&4&1#&###&2&'#0###&(&3#$###&4&3#$###&4&1#&###&2&+#*###&,&+#*###&,&3#$###&4&%#2###&&&+#*###&,&3#$###&4&.#(###&0&3#$###&4&3#$###&4&+#*###&,&1#&###&2&3#$###&4&'#0###&(&1#&###&2%}#6###%~&1#&###&2&3#$###&4&'#0###&(&1#&###&2&3#$###&4&%#2###&&&+#*###&,&3#$###&4%<#]###%=&%#2###&&&3#$###&4&1#&###&2&+#*###&,&'#0###&(&+#*###&,&1#&###&2&3#$###&4&%#2###&&&3#$###&4&3#$###&4&3#$###&4%}#6###%~&1#&###&2&3#$###&4%}#6###%~&%#2###&&&3#$###&4&%#2###&&&%#2###&&&3#$###&4&3#$###&4&1#&###&2&3#$###&4&.#(###&0&3#$###&4&3#$###&4&1#&###&2&+#*###&,&3#$###&4&3#$###&4%{#8###%|&3#$###&4&'#0###&(&1#&###&2&'#0###&(&1#&###&2%}#6###%~&1#&###&2&3#$###&4%{#8###%|&'#0###&(&##4###&$&%#2###&&&+#*###&,&3#$###&4%<#]###%=&%#2###&&&3#$###&4&%#2###&&%@#>###%[&+#*###&,&%#2###&&&3#$###&4%{#8###%|&)#,###&*&.#(###&0&+#*###&,&+#*###&,&)#,###&*&+#*###&,%}#6###%~&$#2###0}%+#$###.1%]#<###%^#;#0###2.#=#'###%6#}#(###%)$,#&###%;#^#&###&3#$#)###7@&)#,###&*#,#4####?%}#6###%~&3#$###&4#)#$###,(%.#$###10&2#%###&3#:#0###%8#7#3###%.$(#%###(;&'#0###&(#%#$###&&$?#&###%'$0#$###$7&2#%###&3#$#8####*#~#'###69#[#&###3~&+#*###&,#0#2###%?#)#0###%=#[#6###)}#*#'####@&1#&###&2#%#<###_9&2#%###&3###$###'$&*#+###&+#*#(####0#5#5###'8&.#(###&0$##2###&,&'#(###06%5#0###(^%?#?###%@#>#*###[1#)#*###$.%(#'###%<#]#*###&(#.#@####:%_#'###=<#)#(###*{#2#$###*7%6#%###%[#=#+###1$#4#&###$+%*#)###%:#_#(###?6%]#%###;2%@#>###%[#=#*###$$%3#$###'9%>#4###*[%`#9###%{$8#$###%]#`#?##$#2%4#%###:`#$#$###8^&(#.###&)$5#*##%%@#{#?###@(%~#'###[<$@#*###@~$5#3###4'%<#0##']6&.#(###&0#%#,###,`%##`###9>#5#0###.'%^#2###|0&'#'###6?$7#(##&*,&(#.###&)#(#:##$+1#&#'###%>#@#2###|6$|#)##%^{#~#&##)49&2#%###&3#$#$##$04%3#5##0^,&(#%##);'#4#'##[];$[#0##+'2$0#)".toList
def d357:List d1:=
  N5.d85 d356.n0 16002 "#4#0#,#*#(#'#&#&#%#%#$#$#$".toList
def row127:d3:= {
  height:= d356,
  goods:= d355,
  layers:= d357
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d354:d98 row127 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d65:
    ∀ n j:ℕ,1 ≤ 127 ∧ 127 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 127 ≤ p ∧ p ∣ Nat.choose n 127 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d354 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d360:d5:= { i:= 128,r:= 42,s:= 90,n0Power10:= 8 }
def d359:List d4:=
  N5.d84 [] 0 "###)~&4#$###&5&3#%###&4&3#%###&4&.#)###&0&3#%###&4&3#%###&4&3#%###&4&+#+###&,&+#+###&,&1#'###&2&3#%###&4&5#####&6&3#%###&4&3#%###&4&1#'###&2&5#####&6&+#+###&,&3#%###&4&3#%###&4&)#.###&*&5#####&6&##5###&$%}#7###%~&)#.###&*&5#####&6&3#%###&4&3#%###&4&1#'###&2&3#%###&4&5#####&6&+#+###&,&3#%###&4&3#%###&4&+#+###&,&1#'###&2&5#####&6&##5###&$&5#####&6&3#%###&4&1#'###&2&5#####&6&1#'###&2&'#1###&(&1#'###&2&5#####&6&3#%###&4&3#%###&4&3#%###&4&1#'###&2&3#%###&4&.#)###&0&3#%###&4&3#%###&4&3#%###&4&+#+###&,&+#+###&,&1#'###&2&5#####&6&##5###&$&5#####&6&3#%###&4%_#;###%`&3#%###&4&+#+###&,&5#####&6&3#%###&4&3#%###&4&1#'###&2&3#%###&4&%#3###&&%}#7###%~&+#+###&,&1#'###&2&+#+###&,&+#+###&,&+#+###&,&3#%###&4&3#%###&4&.#)###&0%@#?###%[&3#%###&4&1#'###&2&+#+###&,&+#+###&,&3#%###&4&.#)###&0&3#%###&4&+#+###&,&3#%###&4&%#3###&&&1#'###&2&3#%###&4%]#=###%^&3#%###&4&1#'###&2&3#%###&4&.#)###&0&%#3###&&&3#%###&4&1#'###&2&5#####&6&)#.###&*&.#)###&0&3#%###&4&3#%###&4&3#%###&4%{#9###%|&%#3###&&&)#.###&*&5#####&6&1#'###&2&5#####&6&+#+###&,%{#9###%|&%#3###&&&3#%###&4&%#3###&&%@#?###%[&+#+###&,&%#3###&&&3#%###&4%{#9###%|&)#.###&*&5#####&6&1#'###&2&3#%###&4&.#)###&0&1#'###&2&5#####&6%_#;###%`&+#+###&,###%###'>#~#$###.1%^#<###%_#;#1###.7&1#'###&2#&#+###$`#~#(###%)$.#&###%;#_#&###&3#%#)###7[&)#.###&*#,#5####>%~#6###&#&3#%###&4#)#%###,'%0#$###10&3#%###&4#:#1###%7#8#3###%.$)#%###(;&(#0###&)#%#%###&%$@#&###'@%0#3###%5$##'###6#&&#2###&'#1#'###14&,#*###&.$&#####%>#*#0###%=#]#6###)}#+#'####@%?#&###|{&3#%###&4###%###&.&2#&###&3#]#%####`#6#5###'8&0#(###&1$##3###(#$2#0###,>%6#0###(^%@#?###%[#>#+###[0#*#*###$.%)#'###%<#^#*###08%4#*###5^#*#(###*{#3#$###*7%7#%###%[#>#+###,6&##'###)2#`#(###9`#:#&###(;%^#%###1<&'#(###,@%[#>###%]#,#+###(9%?#4###*[%{#9###%|$8#####%[%@#?###%[#>#+##$86#%#$###%9#{#(###6.&)#.###&*$5#+##$76%{#9###%|#&#7###71#|#?###(1$~#*###:^&##'###@9&2#&###&3#%#####>>$6#3###31###'##%%*$@#]##$)[#0#+##$:0&0#(###&1#%#.###,_%$#`###.'&%#'###,3&4#$###&5###%##$()&(#'###6?$8#(##&*,&)#.###&*#(#;##$+0#'#'##$#($}#)###0<#|#9##%8.$##&##$##&.#)###&0#(#3##&3}&'#1###&(#0#####')%;#'##$@#&3#%###&4#$#%##$03%4#5##0^,&)#%##}3?$]#0##+'2$1#)".toList
def d361:List d1:=
  N5.d85 d360.n0 16256 "#7#3#0#,#*#(#'#&#&#%#%#%#$".toList
def row128:d3:= {
  height:= d360,
  goods:= d359,
  layers:= d361
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d358:d98 row128 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d66:
    ∀ n j:ℕ,1 ≤ 128 ∧ 128 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 128 ≤ p ∧ p ∣ Nat.choose n 128 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d358 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d364:d5:= { i:= 129,r:= 42,s:= 91,n0Power10:= 8 }
def d363:List d4:=
  N5.d84 [] 0 "###*$&3#&###&4&3#&###&4&3#&###&4&.#*###&0&3#&###&4&3#&###&4&3#&###&4&+#,###&,&+#,###&,&1#(###&2&3#&###&4&5#$###&6&3#&###&4&3#&###&4&1#(###&2&5#$###&6&+#,###&,&3#&###&4&3#&###&4&)#0###&*&5#$###&6&##6###&$%}#8###%~&)#0###&*&5#$###&6&3#&###&4&3#&###&4&1#(###&2&3#&###&4&5#$###&6&+#,###&,&3#&###&4&3#&###&4&+#,###&,&1#(###&2&5#$###&6&##6###&$&5#$###&6&3#&###&4&1#(###&2&5#$###&6&1#(###&2&'#2###&(&1#(###&2&5#$###&6&3#&###&4&3#&###&4&3#&###&4&1#(###&2&3#&###&4&.#*###&0&3#&###&4&3#&###&4&3#&###&4&+#,###&,&+#,###&,&1#(###&2&5#$###&6&##6###&$&5#$###&6&3#&###&4%_#<###%`&3#&###&4&+#,###&,&5#$###&6&3#&###&4&3#&###&4&1#(###&2&3#&###&4&%#4###&&%}#8###%~&+#,###&,&1#(###&2&+#,###&,&+#,###&,&+#,###&,&3#&###&4&3#&###&4&.#*###&0%@#@###%[&3#&###&4&1#(###&2&+#,###&,&+#,###&,&3#&###&4&.#*###&0&3#&###&4&+#,###&,&3#&###&4&%#4###&&&1#(###&2&3#&###&4%]#>###%^&3#&###&4&1#(###&2&3#&###&4&.#*###&0&%#4###&&&3#&###&4&1#(###&2&5#$###&6&)#0###&*&.#*###&0&3#&###&4&3#&###&4&3#&###&4%{#:###%|&%#4###&&&)#0###&*&5#$###&6&1#(###&2&5#$###&6&+#,###&,%{#:###%|&%#4###&&&3#&###&4&%#4###&&%@#@###%[&+#,###&,&%#4###&&&3#&###&4%{#:###%|&)#0###&*&5#$###&6&1#(###&2&3#&###&4&.#*###&0&1#(###&2&5#$###&6%_#<###%`&+#,###&,&3#&###&4&5#$###&6#%#6###+'%_#<###%`#;#2###2+&2#'###&3#&#0###&_#`#&###&3#&#)###7[$`#.###&&#3#1####]&##6###&$&3#&###&4#)#&###,&%1#$###10&4#%###&5#:#2###%6#9#3###%.$*#%###(;&)#0###&*#%#&###(($2#$###$7&4#%###&5#$#:####($$#'###6#&'#2###&(#1#(###18&2#'###&3#`#&###%5#+#0###,;#,#'####@&3#&###&4#%#>####]#]#)###^?&4#%###&5###&###1#&1#(###&2$##4###&*&)#(###06%7#0###(^%[#?###%]#>#,###[.#+#*###$.%*#'###%<#_#*###&(#1#@####:%{#'###*^%5#*###5^#+#(###43%8#%###%[#?#+###,6&2#'###&3#&#(####4%,#)###%:#{#(###?6%_#%###>'#0#*###$$%5#$###'9%@#4###*[%|#9###%}$8#$###%@#|#?##$#2%6#%###:`#&#$###%9#|#(###6.&*#.###&+$5#,##$75%|#9###%}#&#8###70#}#?###(1%##*###:^&$#'###[<$]#*###@~$7#3###31#$#'####]%>#0##&+)#1#+##$:0&1#(###&2#%#0###,^%%#`###.'&&#'###.:#7#0###.'%`#2###|0&)#'###6?$9#(##$;_%1#,##$:4&*#.###&+#(#<##$+.#(#'###%>#]#2###|6$~#)###0<#}#9##%8.$$#&##$##&0#)###&1#(#4##$'@&%#4###&&#0#&##%+.#=#*###)(%<#'##$@#&4#%###&5#$#&##$02%5#5##0^,&*#%##3>]###;##[^.$2#)".toList
def d365:List d1:=
  N5.d85 d364.n0 16512 "#6#2#.#+#)#(#'#&#%#%#%#$#$".toList
def row129:d3:= {
  height:= d364,
  goods:= d363,
  layers:= d365
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d362:d98 row129 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d67:
    ∀ n j:ℕ,1 ≤ 129 ∧ 129 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 129 ≤ p ∧ p ∣ Nat.choose n 129 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d362 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d368:d5:= { i:= 130,r:= 43,s:= 92,n0Power10:= 8 }
def d367:List d4:=
  N5.d84 [] 0 "###*&&2#(###&3&3#'###&4&3#'###&4&.#+###&0&7#####&8&3#'###&4&3#'###&4&'#3###&(&7#####&8&.#+###&0&7#####&8&3#'###&4&.#+###&0&7#####&8&5#%###&6&3#'###&4&7#####&8&3#'###&4&.#+###&0&3#'###&4&7#####&8&3#'###&4&+#.###&,&%#5###&&&.#+###&0&7#####&8&5#%###&6&3#'###&4&3#'###&4&+#.###&,&7#####&8&+#.###&,&.#+###&0&7#####&8&5#%###&6&7#####&8%}#9###%~&7#####&8&.#+###&0%{#;###%|&)#1###&*&%#5###&&&5#%###&6&##7###&$&3#'###&4&3#'###&4%}#9###%~&3#'###&4&1#)###&2&3#'###&4&.#+###&0&7#####&8&5#%###&6&1#)###&2&5#%###&6&)#1###&*&5#%###&6&3#'###&4&3#'###&4&7#####&8&5#%###&6&1#)###&2&.#+###&0&7#####&8&5#%###&6%{#;###%|&)#1###&*&3#'###&4&3#'###&4&.#+###&0&7#####&8&'#3###&(&+#.###&,&1#)###&2&5#%###&6&##7###&$&5#%###&6&1#)###&2&5#%###&6&7#####&8&+#.###&,&.#+###&0&7#####&8&3#'###&4&5#%###&6&##7###&$%}#9###%~&)#1###&*&.#+###&0&7#####&8&+#.###&,&5#%###&6&7#####&8&3#'###&4&3#'###&4&5#%###&6&3#'###&4&3#'###&4&1#)###&2&5#%###&6&7#####&8&5#%###&6&1#)###&2&3#'###&4&5#%###&6&+#.###&,&1#)###&2&'#3###&(&##7###&$&%#5###&&&+#.###&,&5#%###&6%:#|###%;&%#5###&&&3#'###&4&%#5###&&&7#####&8&3#'###&4&3#'###&4&3#'###&4&.#+###&0&3#'###&4&%#5###&&&7#####&8&.#+###&0%>#^###%?&3#'###&4&5#%###&6&7#####&8&3#'###&4&3#'###&4&5#%###&6&3#'###&4$]#####%{%`#<###%{#;#3###2*#@#'###%6$$#(###+(#'#)###7[&+#.###&,#,#7####<&$#6###&%#5#'###$|#|#4###.9%2#$###10&5#%###&6#$#3###'?$+#%###(;&*#0###&+#%#'###&#$]#&###%'$3#$###$7&5#%###&6#$######'$%#'###6#&(#2###&)#1#)###12&0#*###&1#)#%###(.#_#6###)}#.#'####@%[#&###|{&5#%###&6###'###&}&.#+###&0#*#+###'@&2#(###&3$##5###&)&*#(###6.%]#?###%^#>#.###`(#`#*###08%6#*###5^#,#(###*{#5#$###;.#7#&###$+%.#)###%:#|#(###9`#<#&###(;%`#%###;2%^#>###%_#,#.###(7%[#4###*[%}#9###%~$8#%###%?#}#?##$#2%7#%###:`#'#$###%9#}#(###6.&+#.###&,$5#.##%%=#~#?###@(&%#'###[<$^#*###@~$8#3###31#%#'####]%?#0##']6&2#(###&3#%#1###,]%&#`###9>#8#0###.'%{#2###|0&*#'###6?$:#(##&*,&+#.###&,#(#=##%+3%##)###0<#~#9##&:4#?#8##$*|$7#$##%,2#>#*###)(%=#'##$@#&5#%###&6#$#'##$01%6#5##0^,&+#%##);'#7#'##[];$_#0##+'2$3#)".toList
def d369:List d1:=
  N5.d85 d368.n0 16770 "#5#1#.#*#)#(#'#&#%#%#%#$#$".toList
def row130:d3:= {
  height:= d368,
  goods:= d367,
  layers:= d369
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d366:d98 row130 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d68:
    ∀ n j:ℕ,1 ≤ 130 ∧ 130 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 130 ≤ p ∧ p ∣ Nat.choose n 130 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d366 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d372:d5:= { i:= 131,r:= 43,s:= 92,n0Power10:= 8 }
def d371:List d4:=
  N5.d84 [] 0 "###*(&7#$###&8&3#(###&4&+#0###&,&.#,###&0&7#$###&8&3#(###&4&3#(###&4&'#4###&(&7#$###&8&.#,###&0&7#$###&8&3#(###&4&.#,###&0&7#$###&8&5#&###&6&3#(###&4&7#$###&8&3#(###&4&.#,###&0&3#(###&4&7#$###&8&3#(###&4&+#0###&,&%#6###&&&.#,###&0&7#$###&8&5#&###&6&3#(###&4&3#(###&4&+#0###&,&7#$###&8&+#0###&,&.#,###&0&7#$###&8&5#&###&6&7#$###&8%}#:###%~&7#$###&8&.#,###&0%{#<###%|&)#2###&*&%#6###&&&5#&###&6&##8###&$&3#(###&4&3#(###&4%}#:###%~&3#(###&4&1#*###&2&3#(###&4&.#,###&0&7#$###&8&5#&###&6&1#*###&2&5#&###&6&)#2###&*&5#&###&6&3#(###&4&3#(###&4&7#$###&8&5#&###&6&1#*###&2&.#,###&0&7#$###&8&5#&###&6%{#<###%|&)#2###&*&3#(###&4&3#(###&4&.#,###&0&7#$###&8&'#4###&(&+#0###&,&1#*###&2&5#&###&6&##8###&$&5#&###&6&1#*###&2&5#&###&6&7#$###&8&+#0###&,&.#,###&0&7#$###&8&3#(###&4&5#&###&6&##8###&$%}#:###%~&)#2###&*&.#,###&0&7#$###&8&+#0###&,&5#&###&6&7#$###&8&3#(###&4&3#(###&4&5#&###&6&3#(###&4&3#(###&4&1#*###&2&5#&###&6&7#$###&8&5#&###&6&1#*###&2&3#(###&4&5#&###&6&+#0###&,&1#*###&2&'#4###&(&##8###&$&%#6###&&&+#0###&,&5#&###&6%:#}###%;&%#6###&&&3#(###&4&%#6###&&&7#$###&8&3#(###&4&3#(###&4&3#(###&4&.#,###&0&3#(###&4&%#6###&&&7#$###&8&.#,###&0%>#_###%?&3#(###&4&5#&###&6&7#$###&8&3#(###&4&3#(###&4&5#&###&6&3#(###&4&7#$###&8&5#&###&6$^#8###0~#[#'###%6$%#(###%)$2#&###%;#|#&###&3#(#)###7@&.#,###&0#,#8####;&%#6###&&&3#(###&4#)#(###,$%3#$###10&6#%###&7#:#4###%4#;#3###%.$,#%###(;&+#0###&,#%#(###%~$^#&###%'$4#$###$7&6#%###&7#$#$####&$&#'###6#&)#2###&*#1#*###11&1#*###&2$&#&###%;#.#0###%=#`#6###)}#0#'####@&5#&###&6#%#@###_5&6#%###&7###(###&|&0#+###&1#@#,###'?&3#(###&4$##6###&(&+#(###06%9#0###(^%^#?###%_#>#0###[+#.#*###$.%,#'###%<#{#*###&(#3#@####:%}#'###*^%7#*###5^#.#(###*{#6#$###*7%:#%###%[#[#+###,$###%###&##8#&###$+%0#)###%:#}#(###9`#=#&###(;%{#%###;2%_#>###%`#=#0####|%7#$###'9%]#4###*[%~#9###&#$8#&###%>#~#?##$#2%8#%###:`#(#$###%9#~#(###6.&,#.###&.$5#0##%%<$##?###(1%%#*###:^&&#'###[<$_#*###@~$9#3###31#&#'####]%@#0##']6&3#(###&4#%#2###,[%'#`###9>#9#0###.'%|#2###|0&+#'###6?$;#(##&*,&,#.###&.#(#>##$++#*#'###%>#_#2###|6%$#)###0<$##9##%8.$&#&##$%(#@#8##$*|$8#$##'(7&6#%###&7#$#(##$00%7#5##0^,&,#%##);'#8#'##+&>#%#;##9>|$`#0##+'2$4#)".toList
def d373:List d1:=
  N5.d85 d372.n0 17030 "#5#1#,#*#(#'#&#&#%#%#$#$#$".toList
def row131:d3:= {
  height:= d372,
  goods:= d371,
  layers:= d373
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d370:d98 row131 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d69:
    ∀ n j:ℕ,1 ≤ 131 ∧ 131 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 131 ≤ p ∧ p ∣ Nat.choose n 131 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d370 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d376:d5:= { i:= 132,r:= 43,s:= 93,n0Power10:= 8 }
def d375:List d4:=
  N5.d84 [] 0 "###**&6#&###&7&3#)###&4&9#####&:&9#####&:&+#1###&,&%#7###&&&9#####&:&9#####&:&9#####&:&3#)###&4&.#.###&0&9#####&:&3#)###&4&1#+###&2&3#)###&4&.#.###&0&9#####&:&7#%###&8&5#'###&6&9#####&:&+#1###&,&1#+###&2&.#.###&0&9#####&:&9#####&:&+#1###&,&3#)###&4&9#####&:&9#####&:&1#+###&2&9#####&:&9#####&:&5#'###&6&1#+###&2&5#'###&6&9#####&:%{#=###%|&3#)###&4&7#%###&8&.#.###&0&1#+###&2&'#5###&(&9#####&:&7#%###&8&9#####&:%}#;###%~&3#)###&4&9#####&:&9#####&:&7#%###&8&3#)###&4&+#1###&,&.#.###&0&7#%###&8&9#####&:&3#)###&4&.#.###&0&7#%###&8&3#)###&4&+#1###&,&3#)###&4%}#;###%~&7#%###&8&5#'###&6&9#####&:&%#7###&&&9#####&:&9#####&:&9#####&:%{#=###%|&9#####&:&1#+###&2&.#.###&0&7#%###&8&.#.###&0&9#####&:&3#)###&4&%#7###&&&7#%###&8&+#1###&,&+#1###&,&+#1###&,&3#)###&4&.#.###&0&3#)###&4&+#1###&,&7#%###&8&3#)###&4&'#5###&(&)#3###&*&9#####&:&.#.###&0&9#####&:&3#)###&4&%#7###&&&7#%###&8&3#)###&4&5#'###&6&9#####&:&9#####&:&9#####&:&7#%###&8&3#)###&4&9#####&:&3#)###&4&9#####&:&5#'###&6&9#####&:&1#+###&2&5#'###&6&9#####&:%{#=###%|&)#3###&*&+#1###&,&9#####&:&9#####&:&3#)###&4%]#[###%^&1#+###&2&3#)###&4&5#'###&6&9#####&:&3#)###&4&7#%###&8&9#####&:&3#)###&4&9#####&:&5#'###&6&%#7###&&&##9###&$&3#)###&4&5#'###&6&9#####&:&9#####&:&3#)###&4#;#1###&>#=#'###*+#}#&###&3#)#)###7[&.#.###&0#,#9###%~#2#'####@&8#$###&9###1###+_%4#$###10&7#%###&8#:#####%3#<#3###*`&,#0###&.#%#)###%}$_#&###'@&)#3###&*#2#%###5]#{#&###4'&5#'###&6#`#####%2#0#0###%=#{#6###)}#1#'####@%^#&###|{&7#%###&8#######&{%^#+###&8#$#5###'8&4#(###&5$##7###&'&4#(###&5#'#)###+$%:#0###(^%_#?###%`#>#####[*#0#*###$.%.#'###%<#|#*###08%8#*###5^#0#(###*{#7#$###*7%;#%###%[#]#+###,6&'#'###)2#~#(###9`#>#&###(;%|#%###1<&+#(###7%%^#4###*[&##9###&$$8#'###%=%_#?###%`#>#1###|7%9#%###:`#)#$###%9$##(###5;&6#&###&7$|#1##$7_&##9###&$#&#####7+$$#?###(1%&#*###:^&'#'###@9&6#&###&7#%#'###>:$:#3###31#'#'##%%*$_#]##$)[#4#+##$:0&4#(###&5#%#####,@%(#`###.'&)#'###,3&8#$###&9###)###*[%}#2###|0&,#'###6?$<#(##&*,&.#.###&0#(#?##$+*#+#'##$0[$$#9##%8.$'#&##$##&3#)###&4#(#7##$'=&(#4###&)#0#%##%)_&4#(###&5$6#####&+#<#,####_%?#'##$@#&7#%###&8#$####.7^#,#1##%;?&.#%##,~($8#|##'?=#&#;##[^.$5#)".toList
def d377:List d1:=
  N5.d85 d376.n0 17292 "#7#3#0#,#*#(#'#&#&#%#%#%#$".toList
def row132:d3:= {
  height:= d376,
  goods:= d375,
  layers:= d377
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d374:d98 row132 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d70:
    ∀ n j:ℕ,1 ≤ 132 ∧ 132 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 132 ≤ p ∧ p ∣ Nat.choose n 132 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d374 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d380:d5:= { i:= 133,r:= 44,s:= 94,n0Power10:= 8 }
def d379:List d4:=
  N5.d84 [] 0 "###*,&5#(###&6&3#*###&4&9#$###&:&9#$###&:&+#2###&,&%#8###&&&9#$###&:&9#$###&:&9#$###&:&3#*###&4&.#0###&0&9#$###&:&3#*###&4&1#,###&2&3#*###&4&.#0###&0&9#$###&:&7#&###&8&5#(###&6&9#$###&:&+#2###&,&1#,###&2&.#0###&0&9#$###&:&9#$###&:&+#2###&,&3#*###&4&9#$###&:&9#$###&:&1#,###&2&9#$###&:&9#$###&:&5#(###&6&1#,###&2&5#(###&6&9#$###&:%{#>###%|&3#*###&4&7#&###&8&.#0###&0&1#,###&2&'#6###&(&9#$###&:&7#&###&8&9#$###&:%}#<###%~&3#*###&4&9#$###&:&9#$###&:&7#&###&8&3#*###&4&+#2###&,&.#0###&0&7#&###&8&9#$###&:&3#*###&4&.#0###&0&7#&###&8&3#*###&4&+#2###&,&3#*###&4%}#<###%~&7#&###&8&5#(###&6&9#$###&:&%#8###&&&9#$###&:&9#$###&:&9#$###&:%{#>###%|&9#$###&:&1#,###&2&.#0###&0&7#&###&8&.#0###&0&9#$###&:&3#*###&4&%#8###&&&7#&###&8&+#2###&,&+#2###&,&+#2###&,&3#*###&4&.#0###&0&3#*###&4&+#2###&,&7#&###&8&3#*###&4&'#6###&(&)#4###&*&9#$###&:&.#0###&0&9#$###&:&3#*###&4&%#8###&&&7#&###&8&3#*###&4&5#(###&6&9#$###&:&9#$###&:&9#$###&:&7#&###&8&3#*###&4&9#$###&:&3#*###&4&9#$###&:&5#(###&6&9#$###&:&1#,###&2&5#(###&6&9#$###&:%{#>###%|&)#4###&*&+#2###&,&9#$###&:&9#$###&:&3#*###&4%]#]###%^&1#,###&2&3#*###&4&5#(###&6&9#$###&:&3#*###&4&7#&###&8&9#$###&:&3#*###&4&9#$###&:&5#(###&6&%#8###&&&##:###&$&3#*###&4&5#(###&6&9#$###&:&9#$###&:&3#*###&4&+#2###&,&9#$###&:#{#&###$6$4#&###%;#~#&###&3#*#)###7@&1#,###&2#,#:####9&'#6###&(&9#$###&:###2###:'&8#%###&9#:#$###%2#=#3###%.$0#%###(;&.#0###&0#%#*###%|$`#&###%'&9#$###&:###$###$7###'###6#&+#2###&,#1#,###1.&3#*###&4$&#(###%9#1#0###%=#|#6###)}#2#'####@&7#&###&8#%#]####>#{#)###^?&8#%###&9###$###&`&2#+###&3#@#0###&?###7####}&5#(###&6$##8###&&&5#(###&6#'#*###+#%;#0###(^%`#?###%{#>#$###[)#1#*###*$#5#@####:&##'###*^%9#*###=?#8#$###*7%<#%###%[#^#+###,$#%#%####5&6#'###&7#&#&####0%2#)###<5#?#&###(;%}#%###1<&,#(###,@%{#>###%|#=#2####`%9#$###'9%_#4###+[&9#$###&:###&###$'%`#?###%{#>#2###|6%:#%###:`#*#$###%9$$#(###6.&0#.###&1$5#$###,2&1#,###&2#%#$##$(<&$#9###&%#&#$###7*$%#?###(1%'#*###:^&(#'###@9&7#&###&8#%#(###>9$;#3###31#(#'####]%]#0##%$4$`#]##$)[#5#+###4&#$#|##$)+&5#(###&6#%#$###8^&*#'###,3&9#$###&:###*###*@%~#2##$4#$=#(##$;_%5#,##$:4&0#.###&1#(#@##$+)#,#'###%>#{#2###|6%&#)###0<$%#9##%8.$(#&##$##&4#)###&5#(#8##$'<&)#4###&*#3#&##%*#&,#1###&.$6#$###&*#=#,####_%@#'##$@#&8#%###&9#$#$##$0,%9#5##,*9#.#1##%;?&0#%##);'#:#'##&3$$9#|##'?=#'#;##9>|$|#0##+'2$6#)".toList
def d381:List d1:=
  N5.d85 d380.n0 17556 "#7#3#0#+#)#(#'#&#&#%#%#$#$".toList
def row133:d3:= {
  height:= d380,
  goods:= d379,
  layers:= d381
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d378:d98 row133 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d71:
    ∀ n j:ℕ,1 ≤ 133 ∧ 133 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 133 ≤ p ∧ p ∣ Nat.choose n 133 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d378 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8
def d384:d5:= { i:= 134,r:= 44,s:= 94,n0Power10:= 8 }
def d383:List d4:=
  N5.d84 [] 0 "###*0&:#$###&;&9#%###&:&.#1###&0&7#'###&8&;#####&<&9#%###&:&9#%###&:&7#'###&8&3#+###&4&9#%###&:&9#%###&:&5#)###&6&9#%###&:&+#3###&,&9#%###&:&7#'###&8&;#####&<&7#'###&8&9#%###&:&9#%###&:&+#3###&,%}#=###%~&)#5###&*&9#%###&:&3#+###&4&.#1###&0&1#.###&2&;#####&<&3#+###&4&%#9###&&&9#%###&:&9#%###&:&9#%###&:&7#'###&8&5#)###&6&7#'###&8&3#+###&4&;#####&<%{#?###%|&)#5###&*&%#9###&&&9#%###&:%{#?###%|&3#+###&4&;#####&<&7#'###&8&9#%###&:&;#####&<&9#%###&:&##;###&$&5#)###&6&)#5###&*&;#####&<&7#'###&8&5#)###&6&1#.###&2&'#7###&(&7#'###&8&.#1###&0&9#%###&:&7#'###&8&;#####&<&7#'###&8&3#+###&4&'#7###&(&9#%###&:&3#+###&4&9#%###&:&%#9###&&&+#3###&,&1#.###&2&+#3###&,&;#####&<&7#'###&8&5#)###&6&9#%###&:&3#+###&4&9#%###&:&7#'###&8&;#####&<&7#'###&8&;#####&<&1#.###&2%{#?###%|%}#=###%~&)#5###&*&;#####&<&3#+###&4&1#.###&2&'#7###&(&7#'###&8&9#%###&:&;#####&<&3#+###&4&%#9###&&&3#+###&4&9#%###&:&9#%###&:&)#5###&*&5#)###&6&1#.###&2&3#+###&4&;#####&<&7#'###&8&5#)###&6&3#+###&4&7#'###&8&;#####&<&9#%###&:&1#.###&2&;#####&<&3#+###&4&9#%###&:&%#9###&&&7#'###&8&5#)###&6&9#%###&:&1#.###&2&;#####&<&9#%###&:&1#.###&2&9#%###&:&9#%###&:&5#)###&6&)#5###&*&;#####&<&9#%###&:%{#?###%|&##;###&$&3#+###&4&5#)###&6&9#%###&:&9#%###&:&3#+###&4&+#3###&,&9#%###&:&7#'###&8%{#?###%|$<#####8@&1#.###&2#,#;####8&(#6###&)&9#%###&:###3###+]%6#$###10&9#%###&:#:#%###%1#>#3###%.$1#%###(;&0#0###&1#%#+###%{${#&###%'&:#$###&;%<#%###76&,#2###&.#1#.###1,&4#*###&5$&#####%8#2#0###%=#}#6##$(:&9#%###&:###%###&_&3#+###&4#@#1###&>#$#7####}&6#(###&7$##9###&%&0#(###06%<#0###(^%{#?###%|#>#%###[(#2#*###$.%1#'###%<#~#*###[1#2#(###*{#9#$###*7%=#%###%[#_#+###,$#&#%####5&7#'###&8#&#'####.%3#)###%:$$#(###9`#@#&###(;%~#%###;2%|#>###%}#,#####(3%`#4###*[&%#9###&&$8#####%`#]#~##$#&%;#%###:`#+#$###%9$%#(###5;&8#&###&9$|#3###=&%%#(###_?&%#9###&&#&#%###7)$&#?###(1%(#*###:^&)#'###[<$|#*##$(0#)#'####]%^#0##&+)#6#+###4&#%#|##$)+&6#(###&7#%#%###,>%*#`###.'&+#'###.:#<#0###.'&##2###|0&0#'###6?$>#(##&*,&1#.###&2#(#[##$+(#.#'##$#(%'#)###0<$&#9##%8.$)#&##$##&5#)###&6#(####$';&*#4###&+#3#'##%)]&6#(###&7#0#%###'#%[#'##$@#&9#%###&:#$#%##$0+%:#5##,*9#0#1##%;?&1#%##);'#;#'##&3$$:#|##'?=#(#;##9>|$}#0##+'2$7#)".toList
def d385:List d1:=
  N5.d85 d384.n0 17822 "#6#2#.#+#)#(#'#&#%#%#%#$#$".toList
def row134:d3:= {
  height:= d384,
  goods:= d383,
  layers:= d385
}
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
end N5.N8
namespace N5.N8
theorem d382:d98 row134 = true:= by
  exact N5.d95 (by decide +kernel)
end N5.N8
namespace N5.N8
theorem d72:
    ∀ n j:ℕ,1 ≤ 134 ∧ 134 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 134 ≤ p ∧ p ∣ Nat.choose n 134 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d73 d382 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N8
namespace N5.N8.N7
theorem d119:
    ∀ n j:ℕ,1 ≤ 85 ∧ 85 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 85 ≤ p ∧ p ∣ Nat.choose n 85 ∧ p ∣ Nat.choose n j:=
  N5.N8.d23
theorem d120:
    ∀ n j:ℕ,1 ≤ 86 ∧ 86 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 86 ≤ p ∧ p ∣ Nat.choose n 86 ∧ p ∣ Nat.choose n j:=
  N5.N8.d24
theorem d121:
    ∀ n j:ℕ,1 ≤ 87 ∧ 87 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 87 ≤ p ∧ p ∣ Nat.choose n 87 ∧ p ∣ Nat.choose n j:=
  N5.N8.d25
theorem d122:
    ∀ n j:ℕ,1 ≤ 88 ∧ 88 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 88 ≤ p ∧ p ∣ Nat.choose n 88 ∧ p ∣ Nat.choose n j:=
  N5.N8.d26
theorem d123:
    ∀ n j:ℕ,1 ≤ 89 ∧ 89 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 89 ≤ p ∧ p ∣ Nat.choose n 89 ∧ p ∣ Nat.choose n j:=
  N5.N8.d27
theorem d124:
    ∀ n j:ℕ,1 ≤ 90 ∧ 90 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 90 ≤ p ∧ p ∣ Nat.choose n 90 ∧ p ∣ Nat.choose n j:=
  N5.N8.d28
theorem d125:
    ∀ n j:ℕ,1 ≤ 91 ∧ 91 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 91 ≤ p ∧ p ∣ Nat.choose n 91 ∧ p ∣ Nat.choose n j:=
  N5.N8.d29
theorem d126:
    ∀ n j:ℕ,1 ≤ 92 ∧ 92 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 92 ≤ p ∧ p ∣ Nat.choose n 92 ∧ p ∣ Nat.choose n j:=
  N5.N8.d30
theorem d127:
    ∀ n j:ℕ,1 ≤ 93 ∧ 93 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 93 ≤ p ∧ p ∣ Nat.choose n 93 ∧ p ∣ Nat.choose n j:=
  N5.N8.d31
theorem d128:
    ∀ n j:ℕ,1 ≤ 94 ∧ 94 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 94 ≤ p ∧ p ∣ Nat.choose n 94 ∧ p ∣ Nat.choose n j:=
  N5.N8.d32
theorem d129:
    ∀ n j:ℕ,1 ≤ 95 ∧ 95 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 95 ≤ p ∧ p ∣ Nat.choose n 95 ∧ p ∣ Nat.choose n j:=
  N5.N8.d33
theorem d130:
    ∀ n j:ℕ,1 ≤ 96 ∧ 96 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 96 ≤ p ∧ p ∣ Nat.choose n 96 ∧ p ∣ Nat.choose n j:=
  N5.N8.d34
theorem d131:
    ∀ n j:ℕ,1 ≤ 97 ∧ 97 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 97 ≤ p ∧ p ∣ Nat.choose n 97 ∧ p ∣ Nat.choose n j:=
  N5.N8.d35
theorem d132:
    ∀ n j:ℕ,1 ≤ 98 ∧ 98 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 98 ≤ p ∧ p ∣ Nat.choose n 98 ∧ p ∣ Nat.choose n j:=
  N5.N8.d36
theorem d133:
    ∀ n j:ℕ,1 ≤ 99 ∧ 99 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 99 ≤ p ∧ p ∣ Nat.choose n 99 ∧ p ∣ Nat.choose n j:=
  N5.N8.d37
theorem d134:
    ∀ n j:ℕ,1 ≤ 100 ∧ 100 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 100 ≤ p ∧ p ∣ Nat.choose n 100 ∧ p ∣ Nat.choose n j:=
  N5.N8.d38
theorem d135:
    ∀ n j:ℕ,1 ≤ 101 ∧ 101 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 101 ≤ p ∧ p ∣ Nat.choose n 101 ∧ p ∣ Nat.choose n j:=
  N5.N8.d39
theorem d136:
    ∀ n j:ℕ,1 ≤ 102 ∧ 102 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 102 ≤ p ∧ p ∣ Nat.choose n 102 ∧ p ∣ Nat.choose n j:=
  N5.N8.d40
theorem d137:
    ∀ n j:ℕ,1 ≤ 103 ∧ 103 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 103 ≤ p ∧ p ∣ Nat.choose n 103 ∧ p ∣ Nat.choose n j:=
  N5.N8.d41
theorem d138:
    ∀ n j:ℕ,1 ≤ 104 ∧ 104 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 104 ≤ p ∧ p ∣ Nat.choose n 104 ∧ p ∣ Nat.choose n j:=
  N5.N8.d42
theorem d139:
    ∀ n j:ℕ,1 ≤ 105 ∧ 105 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 105 ≤ p ∧ p ∣ Nat.choose n 105 ∧ p ∣ Nat.choose n j:=
  N5.N8.d43
theorem d140:
    ∀ n j:ℕ,1 ≤ 106 ∧ 106 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 106 ≤ p ∧ p ∣ Nat.choose n 106 ∧ p ∣ Nat.choose n j:=
  N5.N8.d44
theorem d141:
    ∀ n j:ℕ,1 ≤ 107 ∧ 107 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 107 ≤ p ∧ p ∣ Nat.choose n 107 ∧ p ∣ Nat.choose n j:=
  N5.N8.d45
theorem d142:
    ∀ n j:ℕ,1 ≤ 108 ∧ 108 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 108 ≤ p ∧ p ∣ Nat.choose n 108 ∧ p ∣ Nat.choose n j:=
  N5.N8.d46
theorem d143:
    ∀ n j:ℕ,1 ≤ 109 ∧ 109 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 109 ≤ p ∧ p ∣ Nat.choose n 109 ∧ p ∣ Nat.choose n j:=
  N5.N8.d47
theorem d144:
    ∀ n j:ℕ,1 ≤ 110 ∧ 110 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 110 ≤ p ∧ p ∣ Nat.choose n 110 ∧ p ∣ Nat.choose n j:=
  N5.N8.d48
theorem d145:
    ∀ n j:ℕ,1 ≤ 111 ∧ 111 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 111 ≤ p ∧ p ∣ Nat.choose n 111 ∧ p ∣ Nat.choose n j:=
  N5.N8.d49
theorem d146:
    ∀ n j:ℕ,1 ≤ 112 ∧ 112 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 112 ≤ p ∧ p ∣ Nat.choose n 112 ∧ p ∣ Nat.choose n j:=
  N5.N8.d50
theorem d147:
    ∀ n j:ℕ,1 ≤ 113 ∧ 113 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 113 ≤ p ∧ p ∣ Nat.choose n 113 ∧ p ∣ Nat.choose n j:=
  N5.N8.d51
theorem d148:
    ∀ n j:ℕ,1 ≤ 114 ∧ 114 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 114 ≤ p ∧ p ∣ Nat.choose n 114 ∧ p ∣ Nat.choose n j:=
  N5.N8.d52
theorem d149:
    ∀ n j:ℕ,1 ≤ 115 ∧ 115 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 115 ≤ p ∧ p ∣ Nat.choose n 115 ∧ p ∣ Nat.choose n j:=
  N5.N8.d53
theorem d150:
    ∀ n j:ℕ,1 ≤ 116 ∧ 116 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 116 ≤ p ∧ p ∣ Nat.choose n 116 ∧ p ∣ Nat.choose n j:=
  N5.N8.d54
theorem d151:
    ∀ n j:ℕ,1 ≤ 117 ∧ 117 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 117 ≤ p ∧ p ∣ Nat.choose n 117 ∧ p ∣ Nat.choose n j:=
  N5.N8.d55
theorem d152:
    ∀ n j:ℕ,1 ≤ 118 ∧ 118 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 118 ≤ p ∧ p ∣ Nat.choose n 118 ∧ p ∣ Nat.choose n j:=
  N5.N8.d56
theorem d153:
    ∀ n j:ℕ,1 ≤ 119 ∧ 119 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 119 ≤ p ∧ p ∣ Nat.choose n 119 ∧ p ∣ Nat.choose n j:=
  N5.N8.d57
theorem d154:
    ∀ n j:ℕ,1 ≤ 120 ∧ 120 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 120 ≤ p ∧ p ∣ Nat.choose n 120 ∧ p ∣ Nat.choose n j:=
  N5.N8.d58
theorem d155:
    ∀ n j:ℕ,1 ≤ 121 ∧ 121 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 121 ≤ p ∧ p ∣ Nat.choose n 121 ∧ p ∣ Nat.choose n j:=
  N5.N8.d59
theorem d156:
    ∀ n j:ℕ,1 ≤ 122 ∧ 122 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 122 ≤ p ∧ p ∣ Nat.choose n 122 ∧ p ∣ Nat.choose n j:=
  N5.N8.d60
theorem d157:
    ∀ n j:ℕ,1 ≤ 123 ∧ 123 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 123 ≤ p ∧ p ∣ Nat.choose n 123 ∧ p ∣ Nat.choose n j:=
  N5.N8.d61
theorem d158:
    ∀ n j:ℕ,1 ≤ 124 ∧ 124 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 124 ≤ p ∧ p ∣ Nat.choose n 124 ∧ p ∣ Nat.choose n j:=
  N5.N8.d62
theorem d159:
    ∀ n j:ℕ,1 ≤ 125 ∧ 125 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 125 ≤ p ∧ p ∣ Nat.choose n 125 ∧ p ∣ Nat.choose n j:=
  N5.N8.d63
theorem d160:
    ∀ n j:ℕ,1 ≤ 126 ∧ 126 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 126 ≤ p ∧ p ∣ Nat.choose n 126 ∧ p ∣ Nat.choose n j:=
  N5.N8.d64
theorem d161:
    ∀ n j:ℕ,1 ≤ 127 ∧ 127 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 127 ≤ p ∧ p ∣ Nat.choose n 127 ∧ p ∣ Nat.choose n j:=
  N5.N8.d65
theorem d162:
    ∀ n j:ℕ,1 ≤ 128 ∧ 128 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 128 ≤ p ∧ p ∣ Nat.choose n 128 ∧ p ∣ Nat.choose n j:=
  N5.N8.d66
theorem d163:
    ∀ n j:ℕ,1 ≤ 129 ∧ 129 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 129 ≤ p ∧ p ∣ Nat.choose n 129 ∧ p ∣ Nat.choose n j:=
  N5.N8.d67
theorem d164:
    ∀ n j:ℕ,1 ≤ 130 ∧ 130 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 130 ≤ p ∧ p ∣ Nat.choose n 130 ∧ p ∣ Nat.choose n j:=
  N5.N8.d68
theorem d165:
    ∀ n j:ℕ,1 ≤ 131 ∧ 131 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 131 ≤ p ∧ p ∣ Nat.choose n 131 ∧ p ∣ Nat.choose n j:=
  N5.N8.d69
theorem d166:
    ∀ n j:ℕ,1 ≤ 132 ∧ 132 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 132 ≤ p ∧ p ∣ Nat.choose n 132 ∧ p ∣ Nat.choose n j:=
  N5.N8.d70
theorem d167:
    ∀ n j:ℕ,1 ≤ 133 ∧ 133 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 133 ≤ p ∧ p ∣ Nat.choose n 133 ∧ p ∣ Nat.choose n j:=
  N5.N8.d71
theorem d168:
    ∀ n j:ℕ,1 ≤ 134 ∧ 134 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 134 ≤ p ∧ p ∣ Nat.choose n 134 ∧ p ∣ Nat.choose n j:=
  N5.N8.d72
end N5.N8.N7
end Contribution.B699A85_134
