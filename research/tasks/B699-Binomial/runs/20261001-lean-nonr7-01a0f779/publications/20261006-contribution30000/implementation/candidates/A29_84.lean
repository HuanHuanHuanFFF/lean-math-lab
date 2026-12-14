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
namespace Contribution.B699A29_84
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option Elab.async false
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000
set_option exponentiation.threshold 1000000
namespace B699
theorem d179 {n k p e:ℕ}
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
theorem d77 {n i j p ei ej:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (hjn:j ≤ n)
    (hei:1 ≤ ei) (hej:1 ≤ ej)
    (hmi:n % p ^ ei < i % p ^ ei)
    (hmj:n % p ^ ej < j % p ^ ej):Common n i j:= by
  exact ⟨p,hp,hpi,Nat.dvd_gcd
    (B699.d179 hp hin hei hmi)
    (B699.d179 hp hjn hej hmj)⟩
theorem d80 {n i j p:ℕ}
    (_hi:1 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hp:p.Prime) (hlo:n - i < p) (hpn:p ≤ n):Common n i j:= by
  have hi:i ≤ n:= by omega
  have hj:j ≤ n:= by omega
  have hip:i < p:= by omega
  have hjp:j < p:= by omega
  have hn2:n < 2 * p:= by omega
  have hnmod:n % p = n - p:= by
    rw [Nat.mod_eq_sub_mod hpn,Nat.mod_eq_of_lt (by omega)]
  apply d77 hp hip.le hi hj (ei:= 1) (ej:= 1) (by decide) (by decide)
  · simpa [hnmod,Nat.mod_eq_of_lt hip] using (show n - p < i by omega)
  · simpa [hnmod,Nat.mod_eq_of_lt hjp] using (show n - p < j by omega)
end N4
namespace N3
def d178 (threshold a:ℕ):ℕ:=
  (a.primeFactors.filter (fun p ↦ threshold ≤ p)).prod (fun p ↦ p ^ a.factorization p)
end N3
namespace N4
theorem d184 {n i p e:ℕ}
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
theorem d89 {N k t Q:ℕ}
    (hk:k ≤ N) (hlo:N - k < t) (hhi:t ≤ N) (hQt:Q ∣ t):
    Q ∣ N.descFactorial k:= by
  rw [Nat.descFactorial_eq_prod_range]
  have hmem:N - t ∈ Finset.range k:= Finset.mem_range.mpr (by omega)
  have hd:= Finset.dvd_prod_of_mem (fun r:ℕ ↦ N - r) hmem
  have heq:N - (N - t) = t:= by omega
  rw [heq] at hd
  exact hQt.trans hd
theorem d182 (s:Finset ℕ) (f:ℕ → ℕ) (B:ℕ):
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
    d13 n i j = N3.d178 i (n.choose i):= by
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
  unfold d13 N3.d178
  rw [hsets]
end N4
namespace N4
def d394 (i:ℕ):ℕ:= ((Finset.range i).filter Nat.Prime).card
def d395 (n i:ℕ):ℕ:=
  ((n.choose i).primeFactors.filter (fun p ↦ p < i)).prod
    (fun p ↦ p ^ (n.choose i).factorization p)
theorem d397 {n i:ℕ} (hin:i ≤ n):
    d395 n i * N3.d178 i (n.choose i) = n.choose i:= by
  classical
  unfold d395 N3.d178
  calc
    _ = (n.choose i).primeFactors.prod (fun p ↦ p ^ (n.choose i).factorization p):= by
      simpa only [Nat.not_lt] using Finset.prod_filter_mul_prod_filter_not
        (n.choose i).primeFactors (fun p ↦ p < i)
        (fun p ↦ p ^ (n.choose i).factorization p)
    _ = n.choose i:=
      (Nat.prod_primeFactors_pow_factorization (Nat.ne_of_gt (Nat.choose_pos hin))).symm
theorem d396 {n i:ℕ} (hn:0 < n):
    d395 n i ≤ n ^ d394 i:= by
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
def d112 (n i r:ℕ):ℕ:=
  ∏ h ∈ Finset.Icc 1 (i - r - 1),(n - i + h).choose h
def d402 (n i j r s:ℕ):ℕ:=
  d19 j s * d19 (n - j) s * d112 n i r
theorem d400 {j k Q:ℕ} (hQ:0 < Q)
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
theorem d185 {n i j p e:ℕ}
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
  have ha:a < i:= d184 hp hpi (by omega) he heval
  have hb:b ≤ a:= by
    by_contra h
    apply havoid
    apply B699.d179 hp (by omega)
      (by omega:1 ≤ e + if p = i then 1 else 0)
    change a < b
    omega
  have hsum:b + c = a:= by
    have hn:j + (n - j) = n:= by omega
    simpa only [hn] using d400 (j:= j) (k:= n - j) hQ
      (by simpa only [hn] using hb)
  have hpow:p ^ e ∣ Q:= Nat.pow_dvd_pow p (by omega)
  have hd:∀ N:ℕ,Q ∣ N - N % Q:= by
    intro N
    refine ⟨N / Q,?_⟩
    have hm:= Nat.mod_add_div N Q
    omega
  exact ⟨a,b,c,ha,hsum,hpow.trans (hd n),hpow.trans (hd j),
    hpow.trans (hd (n - j))⟩
theorem d181 {N h b p e:ℕ}
    (hp:p.Prime) (hhp:h < p) (hhN:h ≤ N)
    (hbh:b < h) (hdiv:p ^ e ∣ N - b):
    p ^ e ∣ N.choose h:= by
  have hd:p ^ e ∣ N.descFactorial h:=
    d89 hhN (by omega) (Nat.sub_le N b) hdiv
  rw [Nat.descFactorial_eq_factorial_mul_choose] at hd
  exact ((hp.coprime_factorial_of_lt hhp).pow_left e).dvd_of_dvd_mul_left hd
theorem d180 {N i s b p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hsi:s < i) (hiN:i ≤ N)
    (hdiv:p ^ e ∣ N - b):
    p ^ (e * (s - b)) ∣ d19 N s:= by
  have hlocal:∀ h ∈ Finset.Icc (b + 1) s,p ^ e ∣ N.choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    exact d181 hp (by omega) (by omega) (by omega) hdiv
  have hd:= Finset.prod_dvd_prod_of_dvd (s:= Finset.Icc (b + 1) s)
    (fun _ ↦ p ^ e) (fun h ↦ N.choose h) hlocal
  have hsub:Finset.Icc (b + 1) s ⊆ Finset.Icc 1 s:= by
    intro h hh
    simp only [Finset.mem_Icc] at hh ⊢
    omega
  have hd2:= hd.trans (Finset.prod_dvd_prod_of_subset _ _ _ hsub)
  simpa only [Finset.prod_const,Nat.card_Icc,Nat.add_sub_add_right,← pow_mul,
    d19] using hd2
theorem d183 {n i r a p e:ℕ}
    (hp:p.Prime) (hpi:i ≤ p) (hin:i ≤ n) (ha:a < i)
    (hdiv:p ^ e ∣ n - a):
    p ^ (e * (a - r)) ∣ d112 n i r:= by
  have hlocal:∀ h ∈ Finset.Icc (i - a) (i - r - 1),
      p ^ e ∣ (n - i + h).choose h:= by
    intro h hh
    obtain ⟨hlo,hhi⟩:= Finset.mem_Icc.mp hh
    have hhN:h ≤ n - i + h:= by omega
    have hd:p ^ e ∣ (n - i + h).descFactorial h:=
      d89 hhN (by omega) (by omega) hdiv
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
  simpa only [Finset.prod_const,hcard,← pow_mul,d112] using hd2
theorem d404 (a b c r s:ℕ) (hsplit:b + c = a):
    2 * s - r ≤ (s - b) + (s - c) + (a - r):= by
  omega
theorem d186 {n i j r s p e:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2)
    (hsi:s < i) (hp:p.Prime) (hpi:i ≤ p) (he:0 < e)
    (heval:e ≤ (n.choose i).factorization p)
    (havoid:¬ p ∣ n.choose j):
    p ^ (e * (2 * s - r)) ∣ d402 n i j r s:= by
  obtain ⟨a,b,c,ha,hsum,hn,hj,hk⟩:=
    d185 hi hij hjn hp hpi he heval havoid
  have hleft:= d180 hp hpi hsi (by omega:i ≤ j) hj
  have hright:= d180 hp hpi hsi (by omega:i ≤ n - j) hk
  have hmother:= d183 (r:= r) hp hpi (by omega:i ≤ n) ha hn
  have hmul:= Nat.mul_dvd_mul (Nat.mul_dvd_mul hleft hright) hmother
  have hcover:= d404 a b c r s hsum
  have hexp:e * (2 * s - r) ≤ e * (s - b) + e * (s - c) + e * (a - r):= by
    simpa only [Nat.mul_add] using Nat.mul_le_mul_left e hcover
  have hpow:= Nat.pow_dvd_pow p hexp
  apply hpow.trans
  simpa only [pow_add,d402] using hmul
theorem d11 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i):
    d13 n i j ^ (2 * s - r) ∣ d402 n i j r s:= by
  classical
  unfold d13
  rw [← Finset.prod_pow]
  simp_rw [← pow_mul]
  apply d182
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
    exact d186 hi hij hjn hsi hprime hpi he le_rfl havoid
theorem d12 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    N3.d178 i (n.choose i) ^ (2 * s - r) ∣
      d402 n i j r s:= by
  rw [← d14 hno]
  exact d11 hi hij hjn hsi
theorem d20 {N i s:ℕ} (hsi:s < i) (hiN:i ≤ N):
    0 < d19 N s:= by
  unfold d19
  apply Finset.prod_pos
  intro h hh
  have:= (Finset.mem_Icc.mp hh).2
  exact Nat.choose_pos (by omega)
theorem d113 {n i r:ℕ} (hin:i ≤ n):
    0 < d112 n i r:= by
  unfold d112
  apply Finset.prod_pos
  intro h _
  exact Nat.choose_pos (by omega)
end N5
namespace N5
open N4
def d410 (s:ℕ):ℕ:= ∑ h ∈ Finset.Icc 1 s,h
def d409 (s:ℕ):ℕ:= ∏ h ∈ Finset.Icc 1 s,h.factorial
def d408 (i r s:ℕ):ℕ:=
  2 * d410 s + d410 (i - r - 1)
def d407 (i r s:ℕ):ℕ:=
  2 ^ (2 * d410 s) * (d409 s) ^ 2 *
    d409 (i - r - 1)
theorem d21 (N s:ℕ):
    d409 s * d19 N s ≤ N ^ d410 s:= by
  unfold d409 d19
  calc
    _ = ∏ h ∈ Finset.Icc 1 s,h.factorial * N.choose h:=
      (Finset.prod_mul_distrib).symm
    _ ≤ ∏ h ∈ Finset.Icc 1 s,N ^ h:= by
      apply Finset.prod_le_prod (fun _ _ ↦ Nat.zero_le _)
      intro h _
      rw [← Nat.descFactorial_eq_factorial_mul_choose]
      exact Nat.descFactorial_le_pow N h
    _ = _:= by rw [Finset.prod_pow_eq_pow_sum]; rfl
theorem d114 {n i r:ℕ} (hin:i ≤ n):
    d409 (i - r - 1) * d112 n i r ≤
      n ^ d410 (i - r - 1):= by
  unfold d409 d112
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
theorem d100 (j k:ℕ):
    4 * (j * k) ≤ (j + k) ^ 2:= by
  rcases le_total j k with h | h
  · have he:k = j + (k - j):= by omega
    rw [he]
    nlinarith
  · have he:j = k + (j - k):= by omega
    rw [he]
    nlinarith
theorem d403 {n i j r s:ℕ}
    (hin:i ≤ n) (hjn:j ≤ n):
    d407 i r s * d402 n i j r s ≤
      n ^ d408 i r s:= by
  let T:= d410 s
  let L:= i - r - 1
  let B:= d409 s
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
    simpa only [hn] using d100 j (n - j)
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
  have hm:= d114 (r:= r) hin
  calc
    d407 i r s * d402 n i j r s =
        (2 ^ (2 * T) * (B ^ 2 * (d19 j s * d19 (n - j) s))) *
          (d409 L * d112 n i r):= by
      unfold d407 d402
      dsimp only [T,B,L]
      ring
    _ ≤ n ^ (2 * T) * n ^ d410 L:= Nat.mul_le_mul hchildren hm
    _ = n ^ d408 i r s:= by
      rw [← pow_add]
      rfl
theorem d118 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    d407 i r s * N3.d178 i (n.choose i) ^ (2 * s - r) ≤
      n ^ d408 i r s:= by
  have hZ:0 < d402 n i j r s:= by
    unfold d402
    exact Nat.mul_pos (Nat.mul_pos
      (d20 hsi (by omega:i ≤ j))
      (d20 hsi (by omega:i ≤ n - j)))
      (d113 (by omega:i ≤ n))
  have hv:= Nat.le_of_dvd hZ
    (d12 hi hij hjn hsi hno)
  exact (Nat.mul_le_mul_left (d407 i r s) hv).trans
    (d403 (by omega) (by omega))
theorem d79 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hcompare:n ^ d408 i r s <
      d407 i r s * N3.d178 i (n.choose i) ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  by_contra hno
  exact (Nat.not_le_of_gt hcompare) (d118 hi hij hjn hsi hno)
end N5
namespace N6
lemma d401 {N r:ℕ} (hr:r ≤ N + 1):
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
        Nat.mul_le_mul_right _ (d401 (by omega))
      _ = (N ^ i * j.choose i) * (N + 1):= by ring
      _ ≤ (j ^ i * N.choose i) * (N + 1):= Nat.mul_le_mul_right _ ih
      _ = j ^ i * (N.choose i * (N + 1)):= by ring
      _ = j ^ i * ((N + 1).choose i * (N + 1 - i)):= by
        rw [Nat.choose_mul_succ_eq]
      _ = (j ^ i * (N + 1).choose i) * (N + 1 - i):= by ring
end N6
namespace N5
open N4
def d107 (i r s:ℕ):ℕ:=
  d394 i * (2 * s - r) + d408 i r s
theorem d117 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hno:¬ Common n i j):
    d407 i r s * (n.choose i) ^ (2 * s - r) ≤
      n ^ d107 i r s:= by
  have hn:0 < n:= by omega
  have hu:= d396 (i:= i) hn
  have hv:= d118 (r:= r) hi hij hjn hsi hno
  calc
    _ = d407 i r s *
        (d395 n i * N3.d178 i (n.choose i)) ^
          (2 * s - r):= by
      rw [d397 (by omega:i ≤ n)]
    _ = (d395 n i) ^ (2 * s - r) *
        (d407 i r s *
          N3.d178 i (n.choose i) ^ (2 * s - r)):= by
      rw [mul_pow]
      ring
    _ ≤ (n ^ d394 i) ^ (2 * s - r) * n ^ d408 i r s:=
      Nat.mul_le_mul (Nat.pow_le_pow_left hu _) hv
    _ = _:= by rw [← pow_mul,← pow_add]; rfl
theorem d175 {N n a b:ℕ} (hNn:N ≤ n) (hab:a ≤ b):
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
theorem d75 {N n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hiN:i ≤ N) (hNn:N ≤ n)
    (hdegree:d107 i r s ≤ i * (2 * s - r))
    (hcertificate:i.factorial ^ (2 * s - r) * N ^ d107 i r s <
      d407 i r s * (N.descFactorial i) ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  have hpoint:N ^ d107 i r s <
      d407 i r s * (N.choose i) ^ (2 * s - r):= by
    by_contra h
    have hle:d407 i r s * (N.choose i) ^ (2 * s - r) ≤
        N ^ d107 i r s:= by omega
    have hm:= Nat.mul_le_mul_left (i.factorial ^ (2 * s - r)) hle
    apply (Nat.not_le_of_gt hcertificate)
    simpa only [Nat.descFactorial_eq_factorial_mul_choose,mul_pow,
      Nat.mul_assoc,Nat.mul_left_comm,Nat.mul_comm] using hm
  by_contra hno
  have hn:0 < n:= by omega
  have hsize:= d117 (r:= r) hi hij hjn hsi hno
  have hr:= Nat.pow_le_pow_left
    (N6.d22 (n:= n) hiN hNn) (2 * s - r)
  have hratio:n ^ (i * (2 * s - r)) * (N.choose i) ^ (2 * s - r) ≤
      N ^ (i * (2 * s - r)) * (n.choose i) ^ (2 * s - r):= by
    simpa only [mul_pow,← pow_mul] using hr
  have hbound:
      n ^ (i * (2 * s - r)) *
          (d407 i r s * (N.choose i) ^ (2 * s - r)) ≤
        n ^ (i * (2 * s - r)) * N ^ d107 i r s:= by
    calc
      _ = d407 i r s *
          (n ^ (i * (2 * s - r)) * (N.choose i) ^ (2 * s - r)):= by ring
      _ ≤ d407 i r s *
          (N ^ (i * (2 * s - r)) * (n.choose i) ^ (2 * s - r)):=
        Nat.mul_le_mul_left _ hratio
      _ = N ^ (i * (2 * s - r)) *
          (d407 i r s * (n.choose i) ^ (2 * s - r)):= by ring
      _ ≤ N ^ (i * (2 * s - r)) * n ^ d107 i r s:=
        Nat.mul_le_mul_left _ hsize
      _ ≤ _:= d175 hNn hdegree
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
def d104:List d5:= [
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
  d107 row.i row.r row.s ≤ row.i * (2 * row.s - row.r) ∧
  row.i.factorial ^ (2 * row.s - row.r) *
      row.n0 ^ d107 row.i row.r row.s <
    d407 row.i row.r row.s *
      row.n0.descFactorial row.i ^ (2 * row.s - row.r)
instance (row:d5):Decidable (d6 row):= by
  unfold d6
  infer_instance
def d108 (row:d5):Bool:=
  decide (d6 row)
theorem d105:
    List.all d104 d108 = true:= by
  decide +kernel
theorem d106 {row:d5}
    (hrow:row ∈ d104):d6 row:= by
  have hall:= List.all_eq_true.mp d105
  have hcheck:= hall row hrow
  exact of_decide_eq_true (by simpa [d108] using hcheck)
theorem d78
    {row:d5} (hrow:row ∈ d104)
    {n j:ℕ} (hij:row.i < j) (hjn:j ≤ n / 2)
    (hNn:row.n0 ≤ n):
    ∃ p:ℕ,p.Prime ∧ row.i ≤ p ∧
      p ∣ Nat.gcd (n.choose row.i) (n.choose j):= by
  have hvalid:= d106 hrow
  rcases hvalid with ⟨hi,_,_,hsi,_,hiN,hdegree,hcertificate⟩
  exact d75
    (N:= row.n0) (n:= n) (i:= row.i) (j:= j)
    (r:= row.r) (s:= row.s) hi hij hjn hsi hiN hNn hdegree hcertificate
end N5
namespace N5
open N4
theorem d115 {S:Finset ℕ} {g:ℕ → ℕ} {n:ℕ}
    (hn:0 < n) (hS:S.Nonempty) (hg:∀ p ∈ S,g p < n):
    S.prod g < n ^ S.card:= by
  have hle:S.prod g ≤ (n - 1) ^ S.card:=
    Finset.prod_le_pow_card S g (n - 1) (by
      intro p hp
      have:= hg p hp
      omega)
  have hcard:S.card ≠ 0:= Nat.ne_of_gt (Finset.card_pos.mpr hS)
  exact hle.trans_lt (Nat.pow_lt_pow_left (by omega:n - 1 < n) hcard)
theorem d392 {S:Finset ℕ} {f:ℕ → ℕ}
    {n M p:ℕ} (hn:0 < n) (ht:2 ≤ S.card) (hp:p ∈ S)
    (hfp:f p ≤ n) (hsmall:∀ q ∈ S.erase p,M * f q < n):
    M ^ (S.card - 1) * S.prod f < n ^ S.card:= by
  have hcard:(S.erase p).card = S.card - 1:= Finset.card_erase_of_mem hp
  have hnonempty:(S.erase p).Nonempty:=
    Finset.card_pos.mp (by omega)
  have hrest:(S.erase p).prod (fun q ↦ M * f q) < n ^ (S.card - 1):= by
    simpa only [hcard] using d115 hn hnonempty hsmall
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
theorem d92 {S:Finset ℕ} {f:ℕ → ℕ}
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
    (d392 hn ht hp (hf p hp) hsmall)) hprod
theorem d399 (n i:ℕ):
    d395 n i = ((Finset.range i).filter Nat.Prime).prod
      (fun p ↦ p ^ (n.choose i).factorization p):= by
  classical
  unfold d395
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
theorem d93 {n i M:ℕ}
    (_hi:2 ≤ i) (_hin:i ≤ n) (hcount:2 ≤ d394 i)
    (hn:0 < n) (hM:0 < M)
    (hU:n ^ d394 i ≤
      M ^ (d394 i - 1) * d395 n i):
    ∃ p q:ℕ,p.Prime ∧ p < i ∧ q.Prime ∧ q < i ∧ p ≠ q ∧
      n ≤ M * p ^ (n.choose i).factorization p ∧
      n ≤ M * q ^ (n.choose i).factorization q:= by
  classical
  let S:= (Finset.range i).filter Nat.Prime
  let f:ℕ → ℕ:= fun p ↦ p ^ (n.choose i).factorization p
  have hcard:S.card = d394 i:= rfl
  have hfull:S.prod f = d395 n i:=
    (d399 n i).symm
  have hprod:n ^ S.card ≤ M ^ (S.card - 1) * S.prod f:= by
    simpa only [hcard,hfull] using hU
  obtain ⟨p,hp,q,hq,hpq,hpbig,hqbig⟩:=
    d92 (S:= S) (f:= f) hn hM
      (by simpa only [hcard] using hcount)
      (fun _ _ ↦ Nat.pow_factorization_choose_le hn) hprod
  obtain ⟨hpRange,hpPrime⟩:= Finset.mem_filter.mp hp
  obtain ⟨hqRange,hqPrime⟩:= Finset.mem_filter.mp hq
  exact ⟨p,q,hpPrime,Finset.mem_range.mp hpRange,hqPrime,
    Finset.mem_range.mp hqRange,hpq,hpbig,hqbig⟩
end N5
namespace N5
open N4
theorem d412 (s:ℕ):0 < d409 s:= by
  unfold d409
  apply Finset.prod_pos
  intro h _
  exact Nat.factorial_pos h
theorem d411 (i r s:ℕ):0 < d407 i r s:= by
  unfold d407
  exact Nat.mul_pos
    (Nat.mul_pos (Nat.pow_pos (by decide:0 < 2))
      (Nat.pow_pos (d412 s)))
    (d412 _)
theorem d87 (n:ℕ):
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
theorem d173 {n i:ℕ} (hn:0 < n) (hin:i ≤ n)
    (hlarge:i * (i - 1) ≤ n):
    n ^ i ≤ 2 * n.descFactorial i:= by
  have he:= d87 n i hin
  have hs:2 * (∑ a ∈ Finset.range i,a) ≤ n:= by
    have hsum:= Finset.sum_range_id_mul_two i
    nlinarith
  have hm:= Nat.mul_le_mul_right (n ^ i) hs
  rw [pow_succ'] at he
  have hmul:n * n ^ i ≤ n * (2 * n.descFactorial i):= by
    nlinarith
  exact Nat.le_of_mul_le_mul_left hmul hn
theorem d116 {n i j r s:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hlarge:i * (i - 1) ≤ n) (hno:¬ Common n i j):
    d407 i r s * n ^ (i * (2 * s - r)) ≤
      (2 * i.factorial) ^ (2 * s - r) *
        (d395 n i) ^ (2 * s - r) * n ^ d408 i r s:= by
  have hn:0 < n:= by omega
  have hin:i ≤ n:= by omega
  have hhalf:= d173 hn hin hlarge
  have hv:= d118 (r:= r) hi hij hjn hsi hno
  have hdesc:n.descFactorial i =
      i.factorial * (d395 n i * N3.d178 i (n.choose i)):= by
    rw [d397 hin,Nat.descFactorial_eq_factorial_mul_choose]
  calc
    _ = d407 i r s * (n ^ i) ^ (2 * s - r):= by rw [← pow_mul]
    _ ≤ d407 i r s * (2 * n.descFactorial i) ^ (2 * s - r):=
      Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hhalf _)
    _ = (2 * i.factorial) ^ (2 * s - r) * (d395 n i) ^ (2 * s - r) *
        (d407 i r s *
          N3.d178 i (n.choose i) ^ (2 * s - r)):= by
      rw [hdesc]
      simp only [mul_pow]
      ring
    _ ≤ _:= Nat.mul_le_mul_left _ hv
theorem d119 {n i j r s H M d:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (hlambda:0 < 2 * s - r)
    (hH:i * (i - 1) ≤ H) (hHn:H ≤ n)
    (hexponent:i * (2 * s - r) = d107 i r s + d)
    (hcertificate:(2 * i.factorial) ^ (2 * s - r) ≤
      d407 i r s * M ^ ((2 * s - r) * (d394 i - 1)) * H ^ d)
    (hno:¬ Common n i j):
    n ^ d394 i ≤ M ^ (d394 i - 1) * d395 n i:= by
  have hn:0 < n:= by omega
  have hbase:= d116 (r:= r) hi hij hjn hsi
    (hH.trans hHn) hno
  have hcert:(2 * i.factorial) ^ (2 * s - r) ≤
      d407 i r s * M ^ ((2 * s - r) * (d394 i - 1)) * n ^ d:=
    hcertificate.trans (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hHn d))
  have hMpow:M ^ ((2 * s - r) * (d394 i - 1)) =
      (M ^ (d394 i - 1)) ^ (2 * s - r):= by
    rw [← pow_mul,Nat.mul_comm]
  have hbound:
      d407 i r s * n ^ (i * (2 * s - r)) ≤
        d407 i r s * n ^ (d408 i r s + d) *
          (M ^ (d394 i - 1) * d395 n i) ^ (2 * s - r):= by
    calc
      _ ≤ (2 * i.factorial) ^ (2 * s - r) *
          (d395 n i) ^ (2 * s - r) * n ^ d408 i r s:= hbase
      _ ≤ (d407 i r s * M ^ ((2 * s - r) * (d394 i - 1)) *
            n ^ d) * (d395 n i) ^ (2 * s - r) * n ^ d408 i r s:=
        Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ hcert)
      _ = _:= by
        rw [hMpow]
        simp only [mul_pow,pow_add]
        ring
  have hnpow:n ^ (i * (2 * s - r)) =
      n ^ (d408 i r s + d) * (n ^ d394 i) ^ (2 * s - r):= by
    rw [← pow_mul,← pow_add]
    congr 1
    unfold d107 at hexponent
    omega
  have hmul:
      (d407 i r s * n ^ (d408 i r s + d)) *
          (n ^ d394 i) ^ (2 * s - r) ≤
        (d407 i r s * n ^ (d408 i r s + d)) *
          (M ^ (d394 i - 1) * d395 n i) ^ (2 * s - r):= by
    simpa only [hnpow,Nat.mul_assoc] using hbound
  have hpowers:= Nat.le_of_mul_le_mul_left hmul
    (Nat.mul_pos (d411 i r s) (Nat.pow_pos hn))
  by_contra h
  have hlt:M ^ (d394 i - 1) * d395 n i <
      n ^ d394 i:= by omega
  exact (Nat.not_le_of_gt (Nat.pow_lt_pow_left hlt hlambda.ne')) hpowers
end N5
namespace N0
def product (k t:ℕ):ℕ:= ∏ i ∈ Finset.Icc 1 k,(t + i)
end N0
namespace N1
open N0
theorem d88 (k j:ℕ) (hj:j ∈ Finset.Icc 1 k):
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
theorem d398 (k n p:ℕ) (hk:1 ≤ k) (hp:p.Prime):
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
  rw [d88 k j hj] at hprod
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
private theorem d393 {n i:ℕ} (hin:i ≤ n):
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
    N1.d398 i (n - i) p hi hp
  have hjBounds:= Finset.mem_Icc.mp hj
  have hchoose:n.choose i ≠ 0:= (Nat.choose_pos hin).ne'
  have hfactorial:i.factorial = i * (i - 1).factorial:= by
    simpa only [show i - 1 + 1 = i by omega] using Nat.factorial_succ (i - 1)
  have hfactorization:i.factorial.factorization p =
      i.factorization p + (i - 1).factorial.factorization p:= by
    rw [hfactorial,Nat.factorization_mul (by omega:i ≠ 0)
      (Nat.factorial_ne_zero (i - 1)),Finsupp.add_apply]
  rw [d393 hin,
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
theorem d90 {n i a p e M:ℕ}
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
theorem d110 {n a A Q:ℕ}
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
    d90 hi hin ha hp.pos hlarge hdiv
  exact ⟨he,a,ha,A,hA,hbound,hrepr⟩
theorem d94 {n i M:ℕ}
    (hi:2 ≤ i) (hin:i ≤ n) (hcount:2 ≤ d394 i)
    (hn:0 < n) (hM:0 < M) (hMn:M < n)
    (hU:n ^ d394 i ≤
      M ^ (d394 i - 1) * d395 n i):
    ∃ p q:ℕ,p.Prime ∧ p < i ∧ q.Prime ∧ q < i ∧ p ≠ q ∧
      (0 < (n.choose i).factorization p ∧
        ∃ a < i,∃ A:ℕ,1 ≤ A ∧ A * p ^ i.factorization p ≤ M ∧
          n = A * p ^ ((n.choose i).factorization p + i.factorization p) + a) ∧
      (0 < (n.choose i).factorization q ∧
        ∃ b < i,∃ B:ℕ,1 ≤ B ∧ B * q ^ i.factorization q ≤ M ∧
          n = B * q ^ ((n.choose i).factorization q + i.factorization q) + b):= by
  obtain ⟨p,q,hp,hpi,hq,hqi,hpq,hpbig,hqbig⟩:=
    d93 hi hin hcount hn hM hU
  have hi1:1 ≤ i:= by omega
  exact ⟨p,q,hp,hpi,hq,hqi,hpq,
    d16 hi1 hin hp hMn hpbig,
    d16 hi1 hin hq hMn hqbig⟩
end N5
namespace N5
open N4
def d174 (i M lo upper:ℕ):List (ℕ × ℕ × ℕ):=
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
theorem d177 {i M lo upper p h A:ℕ}
    (hp:p.Prime) (hpi:p < i) (hh:h < Nat.log p upper + 1)
    (hindex:i.factorization p < h)
    (hAlo:max 1 ((lo - i) / p ^ h) ≤ A)
    (hAhi:A ≤ min (M / p ^ i.factorization p) ((upper - 1) / p ^ h)):
    (p,max lo (A * p ^ h),min (upper - 1) (A * p ^ h + i - 1)) ∈
      d174 i M lo upper:= by
  unfold d174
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
theorem d176 {n i M lo upper p e a A:ℕ}
    (hp:p.Prime) (hpi:p < i) (_hilo:i ≤ lo)
    (hlon:lo ≤ n) (hnupper:n < upper) (he:0 < e)
    (ha:a < i) (hA:1 ≤ A)
    (hbound:A * p ^ i.factorization p ≤ M)
    (hrepr:n = A * p ^ (e + i.factorization p) + a):
    ∃ I ∈ d174 i M lo upper,
      I.1 = p ∧ I.2.1 ≤ n ∧ n ≤ I.2.2:= by
  let h:= e + i.factorization p
  let Q:= p ^ h
  have hrepr':n = A * Q + a:= hrepr
  have hQpos:0 < Q:= pow_pos hp.pos h
  have hQle:Q ≤ n:= d110 hA hrepr'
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
      d174 i M lo upper:=
    d177 hp hpi hh hindex hAlo hAhi
  refine ⟨(p,max lo (A * Q),min (upper - 1) (A * Q + i - 1)),
    hmem,rfl,?_,?_⟩
  · change max lo (A * Q) ≤ n
    exact max_le hlon (by omega)
  · change n ≤ min (upper - 1) (A * Q + i - 1)
    exact le_min (by omega) (by omega)
theorem d91 {n i M lo upper:ℕ}
    (hi:2 ≤ i) (hin:i ≤ n) (hcount:2 ≤ d394 i)
    (hn:0 < n) (hM:0 < M) (hMn:M < n)
    (hU:n ^ d394 i ≤
      M ^ (d394 i - 1) * d395 n i)
    (hilo:i ≤ lo) (hlon:lo ≤ n) (hnupper:n < upper):
    ∃ I ∈ d174 i M lo upper,
      ∃ J ∈ d174 i M lo upper,
        I.1 ≠ J.1 ∧ I.2.1 ≤ n ∧ n ≤ I.2.2 ∧ J.2.1 ≤ n ∧ n ≤ J.2.2:= by
  obtain ⟨p,q,hp,hpi,hq,hqi,hpq,hpInterval,hqInterval⟩:=
    d94 hi hin hcount hn hM hMn hU
  obtain ⟨hep,a,ha,A,hA,hAbound,hreprp⟩:= hpInterval
  obtain ⟨heq,b,hb,B,hB,hBbound,hreprq⟩:= hqInterval
  obtain ⟨I,hI,hIp,hIlo,hIhi⟩:=
    d176 hp hpi hilo hlon hnupper hep ha hA hAbound hreprp
  obtain ⟨J,hJ,hJq,hJlo,hJhi⟩:=
    d176 hq hqi hilo hlon hnupper heq hb hB hBbound hreprq
  have hcolours:I.1 ≠ J.1:= by
    simpa only [hIp,hJq] using hpq
  exact ⟨I,hI,J,hJ,hcolours,hIlo,hIhi,hJlo,hJhi⟩
end N5
namespace N5
open N4
theorem d111 {n i D:ℕ}
    (hin:i ≤ n) (hD:D ∣ n.choose i)
    (hcop:D.Coprime (i - 1).factorial):
    D ∣ N3.d178 i (n.choose i):= by
  classical
  have hcopSmall:D.Coprime (d395 n i):= by
    unfold d395
    apply Nat.Coprime.prod_right
    intro p hp
    obtain ⟨hmem,hpi⟩:= Finset.mem_filter.mp hp
    have hprime:= Nat.prime_of_mem_primeFactors hmem
    have hpfact:p ∣ (i - 1).factorial:=
      hprime.dvd_factorial.mpr (by omega)
    exact (hcop.of_dvd_right hpfact).pow_right _
  apply hcopSmall.dvd_of_dvd_mul_left
  rw [d397 hin]
  exact hD
theorem d76 {n i j r s D:ℕ}
    (hi:2 ≤ i) (hij:i < j) (hjn:j ≤ n / 2) (hsi:s < i)
    (_hDpos:0 < D) (hcop:D.Coprime (i - 1).factorial)
    (hnum:i.factorial * D ∣ n.descFactorial i)
    (hcompare:n ^ d408 i r s <
      d407 i r s * D ^ (2 * s - r)):
    ∃ p:ℕ,p.Prime ∧ i ≤ p ∧ p ∣ Nat.gcd (n.choose i) (n.choose j):= by
  have hin:i ≤ n:= by omega
  have hDchoose:D ∣ n.choose i:= by
    apply Nat.dvd_of_mul_dvd_mul_left (Nat.factorial_pos i)
    simpa only [Nat.descFactorial_eq_factorial_mul_choose] using hnum
  have hDprime:= d111 hin hDchoose hcop
  have hprimePos:0 < N3.d178 i (n.choose i):= by
    by_contra h
    have hzero:N3.d178 i (n.choose i) = 0:= by omega
    have hsplit:= d397 hin
    rw [hzero,Nat.mul_zero] at hsplit
    have hchoose:= Nat.choose_pos hin
    omega
  have hDle:= Nat.le_of_dvd hprimePos hDprime
  apply d79 hi hij hjn hsi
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
def d101 (g:d4):ℕ × ℕ:= (g.lower,g.upper)
def d102 (i r s:ℕ) (g:d4):Bool:=
  match g.witness with
  | .topPrime p =>
      decide (g.lower ≤ g.upper ∧ p.Prime ∧ p ≤ g.lower ∧ g.upper < p + i)
  | .largeDivisor D =>
      decide (g.lower = g.upper ∧ 0 < D ∧ D.Coprime (i - 1).factorial ∧
        i.factorial * D ∣ g.lower.descFactorial i ∧
        g.lower ^ d408 i r s < d407 i r s * D ^ (2 * s - r))
theorem d103 {i r s:ℕ} {g:d4}
    (hi:2 ≤ i) (hsi:s < i) (hcheck:d102 i r s g = true)
    {n j:ℕ} (hlo:g.lower ≤ n) (hup:n ≤ g.upper)
    (hij:i < j) (hjn:j ≤ n / 2):Common n i j:= by
  cases hw:g.witness with
  | topPrime p =>
      have hc:g.lower ≤ g.upper ∧ p.Prime ∧ p ≤ g.lower ∧ g.upper < p + i:=
        of_decide_eq_true (by simpa only [d102,hw] using hcheck)
      obtain ⟨_,hp,hplower,hupper⟩:= hc
      exact d80 (by omega) hij hjn hp (by omega) (by omega)
  | largeDivisor D =>
      have hc:g.lower = g.upper ∧ 0 < D ∧ D.Coprime (i - 1).factorial ∧
          i.factorial * D ∣ g.lower.descFactorial i ∧
          g.lower ^ d408 i r s < d407 i r s * D ^ (2 * s - r):=
        of_decide_eq_true (by simpa only [d102,hw] using hcheck)
      obtain ⟨heq,hDpos,hcop,hnum,hcompare⟩:= hc
      have hn:n = g.lower:= by omega
      subst n
      exact d76 hi hij hjn hsi hDpos hcop hnum hcompare
end N5
namespace N5
abbrev d8:= ℕ × ℕ
abbrev d0:= ℕ × ℕ × ℕ
def d109 (n:ℕ) (I:d8):Prop:=
  I.1 ≤ n ∧ n ≤ I.2
def d81 (lo hi:ℕ):List d8 → Bool
  | [] => decide (hi < lo)
  | (a,b)::rest =>
      if hi < lo then true
      else if b < lo then d81 lo hi rest
      else if lo < a then false
      else if hi ≤ b then true
      else d81 (b + 1) hi rest
theorem d82 (cover:List d8):
    ∀ lo hi n:ℕ,d81 lo hi cover = true → lo ≤ n → n ≤ hi →
      ∃ I ∈ cover,d109 n I:= by
  induction cover with
  | nil =>
      intro lo hi n hcheck hlo hhi
      simp only [d81,decide_eq_true_eq] at hcheck
      omega
  | cons I rest ih =>
      obtain ⟨a,b⟩:= I
      intro lo hi n hcheck hlo hhi
      by_cases hempty:hi < lo
      · omega
      by_cases hbefore:b < lo
      · have hr:d81 lo hi rest = true:= by
          simpa only [d81,if_neg hempty,if_pos hbefore] using hcheck
        obtain ⟨J,hJ,hnJ⟩:= ih lo hi n hr hlo hhi
        exact ⟨J,List.mem_cons_of_mem _ hJ,hnJ⟩
      by_cases hgap:lo < a
      · simp only [d81,if_neg hempty,if_neg hbefore,if_pos hgap,
          Bool.false_eq_true] at hcheck
      by_cases hdone:hi ≤ b
      · refine ⟨(a,b),List.mem_cons_self,?_⟩
        unfold d109
        dsimp only
        omega
      by_cases hnhead:n ≤ b
      · refine ⟨(a,b),List.mem_cons_self,?_⟩
        unfold d109
        dsimp only
        omega
      · have hr:d81 (b + 1) hi rest = true:= by
          simpa only [d81,if_neg hempty,if_neg hbefore,if_neg hgap,
            if_neg hdone] using hcheck
        obtain ⟨J,hJ,hnJ⟩:= ih (b + 1) hi n hr (by omega) hhi
        exact ⟨J,List.mem_cons_of_mem _ hJ,hnJ⟩
def d171 (intervals:List d0) (cover:List d8):Bool:=
  intervals.all fun I =>
    intervals.all fun J =>
      if I.1 = J.1 then true
      else d81 (max I.2.1 J.2.1) (min I.2.2 J.2.2) cover
theorem d172 {intervals:List d0}
    {cover:List d8} {I J:d0} {n:ℕ}
    (hcheck:d171 intervals cover = true)
    (hI:I ∈ intervals) (hJ:J ∈ intervals) (hcolours:I.1 ≠ J.1)
    (hIlow:I.2.1 ≤ n) (hIhigh:n ≤ I.2.2)
    (hJlow:J.2.1 ≤ n) (hJhigh:n ≤ J.2.2):
    ∃ K ∈ cover,d109 n K:= by
  unfold d171 at hcheck
  have hrow:= List.all_eq_true.mp hcheck I hI
  have hpair:= List.all_eq_true.mp hrow J hJ
  have hc:d81 (max I.2.1 J.2.1) (min I.2.2 J.2.2) cover = true:= by
    simpa only [if_neg hcolours] using hpair
  exact d82 cover _ _ n hc (by omega) (by omega)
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
  2 ≤ d394 height.i ∧
  0 < layer.M ∧
  layer.M < layer.lower ∧
  height.i * (height.i - 1) ≤ layer.lower ∧
  height.i ≤ layer.lower ∧
  layer.lower < layer.upper ∧
  layer.upper ≤ height.n0 ∧
  (2 * height.i.factorial) ^ (2 * height.s - height.r) ≤
    d407 height.i height.r height.s *
      layer.M ^ ((2 * height.s - height.r) * (d394 height.i - 1)) *
      layer.lower ^ (height.i * (2 * height.s - height.r) -
        d107 height.i height.r height.s)
instance (height:d5) (layer:d1):
    Decidable (d7 height layer):= by
  unfold d7
  infer_instance
def d10 (i M lo upper:ℕ):List d0:=
  (d174 i M lo upper).filter (fun I => decide (I.2.1 ≤ I.2.2))
def d83 (height:d5) (goods:List d4)
    (layer:d1):Bool:=
  decide (d7 height layer) &&
    d171 (d10 height.i layer.M layer.lower layer.upper)
      (goods.map d101)
def d99 (row:d3):Bool:=
  decide (row.height ∈ d104) &&
  row.goods.all (d102 row.height.i row.height.r row.height.s) &&
  d81 (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1)
    (row.goods.map d101) &&
  d81 (row.height.i * (row.height.i - 1)) (row.height.n0 - 1)
    (row.layers.map d1.bounds) &&
  row.layers.all (d83 row.height row.goods)
theorem d18 {i r s:ℕ} {goods:List d4}
    (hi:2 ≤ i) (hsi:s < i)
    (hgoods:goods.all (d102 i r s) = true)
    {n j:ℕ} (hij:i < j) (hjn:j ≤ n / 2)
    {I:d8} (hI:I ∈ goods.map d101) (hIn:d109 n I):
    Common n i j:= by
  obtain ⟨g,hg,heq⟩:= List.mem_map.mp hI
  rw [← heq] at hIn
  have hcheck:= List.all_eq_true.mp hgoods g hg
  exact d103 hi hsi hcheck hIn.1 hIn.2 hij hjn
theorem d84 {height:d5}
    {goods:List d4} {layer:d1}
    (hregistered:height ∈ d104)
    (hgoods:goods.all (d102 height.i height.r height.s) = true)
    (hcheck:d83 height goods layer = true)
    {n j:ℕ} (hlo:layer.lower ≤ n) (hup:n ≤ layer.upper - 1)
    (hij:height.i < j) (hjn:j ≤ n / 2):Common n height.i j:= by
  have hv:= d106 hregistered
  obtain ⟨hi,_,_,hsi,hlambda,_,hdegree,_⟩:= hv
  have hc:= hcheck
  simp only [d83,Bool.and_eq_true] at hc
  have hmeta:d7 height layer:= of_decide_eq_true hc.1
  obtain ⟨hcount,hM,hMH,hH,hilo,hinterval,_,hcertificate⟩:= hmeta
  have hupper:n < layer.upper:= by omega
  have hexponent:height.i * (2 * height.s - height.r) =
      d107 height.i height.r height.s +
        (height.i * (2 * height.s - height.r) -
          d107 height.i height.r height.s):=
    (Nat.add_sub_of_le hdegree).symm
  by_contra hno
  have hU:= d119
    (r:= height.r) (s:= height.s) (H:= layer.lower) (M:= layer.M)
    hi hij hjn hsi hlambda hH hlo hexponent hcertificate hno
  obtain ⟨I,hI,J,hJ,hcolours,hIlo,hIhi,hJlo,hJhi⟩:=
    d91 hi (by omega) hcount (by omega)
      hM (by omega) hU hilo hlo hupper
  have hIactive:I ∈ d10 height.i layer.M layer.lower layer.upper:= by
    simp only [d10,List.mem_filter,decide_eq_true_eq]
    exact ⟨hI,hIlo.trans hIhi⟩
  have hJactive:J ∈ d10 height.i layer.M layer.lower layer.upper:= by
    simp only [d10,List.mem_filter,decide_eq_true_eq]
    exact ⟨hJ,hJlo.trans hJhi⟩
  obtain ⟨K,hK,hnK⟩:=
    d172 hc.2 hIactive hJactive hcolours hIlo hIhi hJlo hJhi
  exact hno (d18 hi hsi hgoods hij hjn hK hnK)
theorem d74 {row:d3}
    (hcheck:d99 row = true) {n j:ℕ}
    (hij:row.height.i < j) (hjn:j ≤ n / 2):
    ∃ p:ℕ,p.Prime ∧ row.height.i ≤ p ∧
      p ∣ Nat.gcd (n.choose row.height.i) (n.choose j):= by
  have hc:= hcheck
  simp only [d99,Bool.and_eq_true,decide_eq_true_eq,and_assoc] at hc
  obtain ⟨hregistered,hgoods,hsmall,hlayercover,hlayers⟩:= hc
  have hv:= d106 hregistered
  obtain ⟨hi,_,_,hsi,_,_,_,_⟩:= hv
  by_cases htail:row.height.n0 ≤ n
  · exact d78 hregistered hij hjn htail
  by_cases hlow:n < row.height.i * (row.height.i - 1)
  · obtain ⟨I,hI,hIn⟩:=
      d82 (row.goods.map d101)
        (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1) n
        hsmall (by omega) (by omega)
    exact d18 hi hsi hgoods hij hjn hI hIn
  · obtain ⟨I,hI,hIn⟩:=
      d82 (row.layers.map d1.bounds)
        (row.height.i * (row.height.i - 1)) (row.height.n0 - 1) n
        hlayercover (by omega) (by omega)
    obtain ⟨layer,hLayer,heq⟩:= List.mem_map.mp hI
    rw [← heq] at hIn
    have hLayerCheck:= List.all_eq_true.mp hlayers layer hLayer
    exact d84 hregistered hgoods hLayerCheck hIn.1 hIn.2 hij hjn
end N5
namespace N5
def digit37 (c:Char):ℕ:=
  let n:= c.toNat
  if n ≤ 44 then n - 35 else if n = 46 then 10 else if n ≤ 64 then n - 37
    else if n = 91 then 28 else if n ≤ 96 then n - 64 else n - 90
end N5
namespace N5
def d187 (a b c d:Char):ℕ:=
  37 * (37 * (37 * digit37 a + digit37 b) + digit37 c) + digit37 d
end N5
namespace N5
def double37 (a b:Char):ℕ:= 37 * digit37 a + digit37 b
end N5
namespace N5
def d85 (divisors:List ℕ):ℕ → List Char → List d4
  | previous,k::a::b::c::d::e::f::g::h::rest =>
    let lo:= previous + d187 a b c d
    let witness:= if k.toNat = 35 then d9.topPrime (lo - double37 g h)
      else d9.largeDivisor (divisors[double37 g h]?.getD 0)
    ⟨lo,lo + double37 e f,witness⟩::d85 divisors lo rest
  | _,_ => []
end N5
namespace N5
def d86 (stop:ℕ):ℕ → List Char → List d1
  | lower,a::b::cs =>
    let upper:= min (2 * lower) stop
    ⟨lower,upper,double37 a b⟩::d86 stop upper cs
  | _,_ => []
end N5
namespace N5
def d97 (i r s:ℕ) (g:d4):Bool:=
  match g.witness with
  | .topPrime p => decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d405 p
  | .largeDivisor _ => d102 i r s g
end N5
namespace N5
theorem d98 {i r s:ℕ} {g:d4}
    (h:d97 i r s g = true):d102 i r s g = true:= by
  cases hw:g.witness with
  | largeDivisor D => simpa only [d97,hw] using h
  | topPrime p =>
    have hc:decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d405 p = true:= by
      simpa only [d97,hw] using h
    obtain ⟨hb,hp⟩:= Bool.and_eq_true_iff.mp hc
    obtain ⟨hlo,hplower,hupper⟩:= of_decide_eq_true hb
    simp only [d102,hw,decide_eq_true_eq]
    exact ⟨hlo,d406 hp,hplower,hupper⟩
end N5
namespace N5
def d95 (row:d3):Bool:=
  decide (row.height ∈ d104) &&
  row.goods.all (d97 row.height.i row.height.r row.height.s) &&
  d81 (2 * row.height.i + 2) (row.height.i * (row.height.i - 1) - 1)
    (row.goods.map d101) &&
  d81 (row.height.i * (row.height.i - 1)) (row.height.n0 - 1)
    (row.layers.map d1.bounds) &&
  row.layers.all (d83 row.height row.goods)
end N5
namespace N5
theorem d96 {row:d3}
    (h:d95 row = true):d99 row = true:= by
  unfold d95 at h
  unfold d99
  simp only [Bool.and_eq_true] at h ⊢
  refine ⟨⟨⟨⟨h.1.1.1.1,?_⟩,h.1.1.2⟩,h.1.2⟩,h.2⟩
  apply List.all_eq_true.mpr
  intro g hg
  exact d98 (List.all_eq_true.mp h.1.1.1.2 g hg)
end N5
namespace N5.N9
def d190:d5:= { i:= 29,r:= 9,s:= 19,n0Power10:= 37 }
def d189:List d4:=
  N5.d85 [1815068943375751502988867192965646653087223540945133,1290229730833365526221001980541845211230676974888709,282510798850646627637555738403067687334933784569311,42659130626447640773270916498863220787575001469965961,60421990750951813132935796085831089696994808504804701818967609664746561,1599393369684335078023765979521119447092836559551135567799388628574914560984441069761,277864952332438311946331093736932694502651256920421324580787985003384871304054691249560169441,1668770040258140503379583660228689920328434877559141443937530979556512044311446717029864888957,7908862750038580584737363318619383508665568140090717743779767675623279830859937047534904687,1033973427904115647109081359474360505774031656437536637963102062442578092673543868157263,10867011051129528417420290224866768994452811774212764953417283378300067490123525911525167,2417180116804613713607506872032264519780568564458202440452252783603838791351745779261399,2448857270529854737796421877610385964024890535579733836204445775735122145557178965231,75006049339058920763966605689328511692118372214271667669105969664991056196270834526060299,2502571039350974089082379804869266051359526094924066948470873338386192228240662790467879,79151417224128815605412941307060434965575198636617814853139977938763458226043835282876365259,9979693530181152194675566556556775476019828575073965468702383789045648590339031231876437626647,9570216362714487349233854725198843604831219091194023697761412755092171162644952096639003573581] 0 "###$<#@#$####[#<#(####=#>#&####?#@#$####[#>#&####?#@#$####[#8#,####9#@#$####[#<#(####=#8#,####9#@#$####[#>#&####?#:#*####;#<#(####=#>#&####?#<#(####=#@#$####[#>#&####?#:#*####;#2#4####3#<#(####=#<#(####=#@#$####[#8#,####9#@#$####[#>#&####?#@#$####[#>#&####?#<#(####=#:#*####;#<#(####=#>#&####?#4#2####5#<#(####=#<#(####=#&#(####4#>#%###$##@#$####[#<#(####=#@#$####[#8#,####9#<#(####=#=#$####}#=#'####>#@#$####[#8#,####9#'#*####.#$#,####(#?#%####@#%#(####+#&#$####=#'#4####)#@#$####[###$####4#$#%####+#=#'$###>####$###$###$$###$###%$###$###&$###$###&####$#[######]#2#,####_#4#1####<#<#(####=#8#,####9#.#$####1###$####8#9#+####:#8#,####9#'#$####2#?#%####@#4#&####6#=#'####>#)#(###$0#%#:####'#@#$####[#@#$####[#1#&###$(#>#&####?#4#*###$'#5#1####6#4#&###$<#>#&####?#%#0###$$#1#$####<#;#)####<#:#*####;#6#(###$0#>#&####?#%#$####|#2#4####3#6#0####7#*#$###$<#.#$####~#:#*####;#)#4###$&#8#,####9#+#&####4#%#%####8#>#&####?#1#(###$[#9#+####:#@#$####[#,#&###$'#8#+####=#'#'####9#+#1####6#>#&####?#2#$####5#1#(###$,#;#$###&3#3#3####4#>#&####?#5#*####[###(###%*#&#%####6#0#$###$+#2#'###$;#*#,####2#)#;####*#>#&####?#4#$####8#6#%###$%#*#:####+#9#$###&0#:#*####;#3#0####[###6####?#%#*####1#5#$###$'#7#.####8###$###%+#%#&####4#?#%####@#)#,###$<#>#&####?#%#(####2#5#1####6#6#$###&+#;#)####<#(#&###$=#=#'####>#&#*###$<#7#(###$<#+#(####4#2#%###%@#:#$###%]#9#+####:#*#*####7#@#$####[#$#(###(^#3#3####4#2#0###).#=#&###$1#5#'###',#1#0###$2#0#$####>#%#?####&###$###(2#)#2###&|#9#+####:#'#(###&,#8#,####9#$#$###&6#=#$###$3#=#'####>#&#(###(|#;#%###$`#:#$###(]#7#(###'0#%#?$###&###'####$#(#####&<#?#%####@#$#&###'^#>#&####?#6#&###$2#'#8###*>#@#$####[###$###'[#.#*###%5#3#*###0:#:#(###8>#;#$###%)#>#&####?###4###57#6#,###,[#,#'###=2#(#,###5=#3#&###.^#%#*###,+#%#7###^.#=#'####>###&###'3#>#&####?###$###0,#=#&###%<#$#.##$&]#,#$####8#,#%##$91#=#&##&*,#<#'##$~##6#(##$72#$#@$###%###(####$#:####%{`#&#>$###'###)$###$###*$###$###+$###$###,$###$###.$###$###0$###$###1$###$###2$###$###3####$#.####%@<#1#.$#)^}###4$###$###5$###$###6####$#4#####(%#0#*##%~.#:#&###^;#)#2##1$+#2#+#$>.^#<#%".toList
def d191:List d1:=
  N5.d86 d190.n0 812 "#{#`#_#^#]#[#@#@#?#>#=#=#<#;#;#:#9#9#8#8#7#7#6#6#5#5#4#4#3#3#3#2#2#1#1#1#0#0#0#0#.#.#.#,#,#,#,#+#+#+#+#*#*#*#*#*#*#)#)#)#)#)#)#(#(#(#(#(#(#(#'#'#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row029:d3:= {
  height:= d190,
  goods:= d189,
  layers:= d191
}
end N5.N9
namespace N5
def d405 (p:ℕ):Bool:=
  decide (2 ≤ p) &&
    (List.range (Nat.sqrt p + 1)).all
      (fun d => if d < 2 then true else decide (p % d ≠ 0))
theorem d406 {p:ℕ} (hcheck:d405 p = true):
    p.Prime:= by
  have hc:= hcheck
  simp only [d405,Bool.and_eq_true,decide_eq_true_eq] at hc
  refine Nat.prime_def_le_sqrt.mpr ⟨hc.1,?_⟩
  intro d hd hsqrt
  have hmem:d ∈ List.range (Nat.sqrt p + 1):= List.mem_range.mpr (by omega)
  have htest:= List.all_eq_true.mp hc.2 d hmem
  have hnot:¬ d < 2:= by omega
  simp only [if_neg hnot,decide_eq_true_eq] at htest
  exact fun hdiv => htest (Nat.mod_eq_zero_of_dvd hdiv)
end N5
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d188:d99 row029 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d23:
    ∀ n j:ℕ,1 ≤ 29 ∧ 29 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 29 ≤ p ∧ p ∣ Nat.choose n 29 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d188 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d194:d5:= { i:= 35,r:= 11,s:= 23,n0Power10:= 49 }
def d193:List d4:=
  N5.d85 [14303490897463494516675862543180546846166241569527665681170565565386068032859947087143100170929235154267,85919125847893581790795252762321429564860916460690894714370122122418097230528989867053542878092085416757,415750841188148564020862336826209381922857799556234139826407083824591835414076296939628754874559332751227] 0 "###$}#{#$####|#_#&####`#{#$####|#]#(####^#_#&####`#{#$####|#]#(####^#]#(####^#<#0####=#_#&####`#{#$####|#>#,####?#{#$####|#<#0####=#_#&####`#<#0####=#{#$####|#]#(####^#_#&####`#{#$####|#]#(####^#>#,####?#{#$####|#]#(####^#<#0####=#_#&####`#{#$####|#<#0####=#_#&####`#{#$####|#]#(####^#]#(####^#>#,####?#]#(####^#{#$####|#>#,####?#{#$####|#]#(####^#;#(###$4#'#$####5#7#(###$0#6#6####7#{#$####|#.#4####1#&#,###$##[#)####]#7#&###$>#]#(####^#'#*####*###%####3#^#'####_#5#(###$@#:#2####;#]#(####^#[#$###$:#_#&####`#4#$####}#;#1####<#4#&###$&#>#,####?#8#4####9#%#6###$9#?#+####@#:#2####;#+#(###$$#{#$####|###&####^#8#4####9#6#6####7#*#$###$6#)#$####_#&#%####(#@#*####[#)#:####|#>#,####?#.#&####[#_#&####`#1#(###$;#?#+####@#@#*####[#,#,####?#%#$####,#>#+###$=#_#&####`#[#$###%4#(#)####{#$#2####8#4#%###$0#^#'####_#=#(####^#)#(###%*#)#%####6#6#$####^#'#(###%##>#,####?#_#&####`#^#$###$?#5#+###&%#@#*####[#3#$###$<#;#$###&_#+#&####9#@#*####[#)#4###$6#_#&####`#%#(####)#<#0####=#0#(###${#<#0####=#.#(####8#[#)####]#(#(###$7#^#'####_#&#$###$6#=#(###$:#_#&####`#%#*###%'#]#(####^#1#$###%*#?#+####@#]#(####^#6#$###%3#6#6####7#2#(###&+#9#3####:#2#$###%=#<#&####>#(#%###$*#^#'####_###(####[#^#&###$1#;#'###&^#_#&####`#%#(####6#$#%####6#6#$###(8###$####;#1#2####^#'#>####`#%#$####*#@#%###'?#;#+###']#6#6####7#?#$###$0#:#(###$8#@#*####[#)#2###'0#`#%####{#$#*####~#@#$###(8#'#(####.#=#(###)0#'#.###$@#`#%####{#$#,###$&#>#,####?#*#6###&1#5#)###$;#.#8###*>#{#$####|###$###';#5#*###%}#4#'###$0#;#'###%{#?#$###&'#*#.###&;#_#&####`#%#(###$3#$#%###.:#(#:###$6#7#&###(4#{#$####|###(####)###(###)|#>#,####?#+#4###$%#%#1###)$#@#*####[#)#8###%~#<#,###'&#8#'###$~#>#,####?#%#(###&##4#'###,[#]#(####^#'#(###%[###6###,*#:#2####;#&#$###,##+#?####,#<#(###55#3#$###&$#+#*###&$#$#{####%#^#$###)(#+#7###*=#9#*###(@#@#&###&=#3#5###70#_#&####`###(###&$#]#(####^#%#,###,`#*#.###1%#9#'###[+#%#.####8#{#$####|#5#&###1|#:#2####;#.#(###%0#@#)###02#5#7####6#%#(###.|#:#,###%|#%#$###.(#]#'###>_###%###)|#:#1###_:#&#%###29#_#$###>{#_#&####`#$#(###7^#@#*####[#%#(###8?#)#)###>##^#&###2=#%#+###3$#<#(##$72#*#@####+#;#(###*:#>#,####?#'#0##$*[#$#&##$6?#,#>$###.####$###$###$$###$###%####$#5#####&.#%#>####)#[#$###?=#&#&##+{<#6#*##&]`#1#2##6}+#$#$#$82^#]#%#$2'##:#.#%($1#2#1".toList
def d195:List d1:=
  N5.d86 d194.n0 1190 "$$$##~#}#|#|#{#`#_#_#^#]#]#[#@#@#?#>#>#=#=#<#<#;#;#:#:#9#9#8#8#7#7#7#6#6#5#5#5#4#4#4#3#3#3#2#2#2#1#1#1#1#0#0#0#0#.#.#.#.#,#,#,#,#,#+#+#+#+#+#+#*#*#*#*#*#*#)#)#)#)#)#)#)#)#(#(#(#(#(#(#(#(#(#'#'#'#'#'#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row035:d3:= {
  height:= d194,
  goods:= d193,
  layers:= d195
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d192:d99 row035 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d24:
    ∀ n j:ℕ,1 ≤ 35 ∧ 35 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 35 ≤ p ∧ p ∣ Nat.choose n 35 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d192 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d198:d5:= { i:= 36,r:= 11,s:= 24,n0Power10:= 26 }
def d197:List d4:=
  N5.d85 [] 0 "###%##|#$####}#}######~#]#)####^#{#%####|#>#.####?#{#%####|#}######~#<#1####=#<#1####=#}######~#}######~#_#'####`#}######~#{#%####|#_#'####`#{#%####|#}######~#>#.####?#{#%####|#]#)####^#}######~#_#'####`#}######~#}######~#}######~#@#+####[#_#'####`#{#%####|#]#)####^#}######~#_#'####`#}######~#}######~#]#)####^#{#%####|#}######~#$######4#9#4####:#3#'####~#_#'####`#&#%####,#^#(####_#'#'###$'#^#(####_#7#'####>#(#$####8#@#+####[#,#'####:#&#$####(#{#%####|#$######.#(#'####+#@#'###$9#;#2####<#=#)####]#|#$####}###.####~#_#'####`#&#)###$$#8#%###$=#:#&###%2#]#)####^#}######~#&######~#<#1####=#%#)####]#7#6####8#6#7####7#*#%###%<#;#$###$?#_#'####`#&#+####2#5#&###%]#{#%####|#8#####$_#0#'####9#4#1####6#7#&###%3#]#$####{#%#)###%7#:#3####;#[#####&6#.#%####6#7#$####^#(#(####4#9#'###$;#3#,####[#^#(####_#'#%####)#&#%###$%#3#:####4#9#)###%~#{#%####|#)#%###%6#&#$####,#>#.####?###%###$1###$####?#,#&####4#{#%####|#$#####$;#9#,####`#=#0####>#6#)###%<#?#,####@#0#.###%9#_#'####`#&#'####_#>#(###$<#4#(###%}#]#)####^#(#%###%)#@#+####[#'######1#{#%####|#$#####,8#)#%###$*#_#'####`###)###%%#<#'###&^#`#&####{#%#####$:#,#?####.###%###':#$#$###'8#@#+####[#'#####)}#+#@####,#?#%###$,#<#'###+6#[#$####^#(#$###'~#>#(###'0#,#?####.#)#)###$@#(#.###$@#@#%###$~#?#,####@#*#7###%_#`#&####{#6#.###+3###.####6#|#$####}###%###*##:#*####`#&#(####<#@#+####[#*#)###,1#[#(###'}#%#%###*?#)#:###)`#|#$####}#######*}#$#;####`#&#1###)3#>#'###&3#=#,###)%#?#,####@#%#)###1@#8#(###1[#;#2####<#&#%###$+#1#,###~>#,#7###23#[#&###5{#_#'####`###)###+&#^#(####_#%#####*'#3#:####4#9#%###33#:#'###%}#'#(####,#?#'###>~###&####&#`#%###5+#[#)###;@#;#,###2%#^#'##$3^#<#$###18#'#%###29#`#$##$+?#?#'##$:'#9#%###3{#=#(###06#:#0##)_^#8#.##)~&#7#*##%~.#[#&###^;#2#2##319#&#(#(''^#3#1".toList
def d199:List d1:=
  N5.d86 d198.n0 1260 "#|#`#_#]#[#@#>#=#<#;#:#9#8#7#7#6#5#4#4#3#2#2#1#1#0#0#.#.#,#,#,#+#+#+#*#*#*#)#)#)#)#(#(#(#(#(#'#'#'#'#'#'#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#$#$".toList
def row036:d3:= {
  height:= d198,
  goods:= d197,
  layers:= d199
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d196:d99 row036 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d25:
    ∀ n j:ℕ,1 ≤ 36 ∧ 36 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 36 ≤ p ∧ p ∣ Nat.choose n 36 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d196 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d202:d5:= { i:= 37,r:= 12,s:= 25,n0Power10:= 18 }
def d201:List d4:=
  N5.d85 [12089236669596647848536258343394961775881123110993437634153872729971791492211219811840006525763101782550942319] 0 "###%%#{#&####|#}#$####~#]#*####^#{#&####|#>#0####?#{#&####|#}#$####~#<#2####=#<#2####=#}#$####~#}#$####~#_#(####`#}#$####~#{#&####|#_#(####`#{#&####|#}#$####~#>#0####?#{#&####|#]#*####^#}#$####~#_#(####`#}#$####~#}#$####~#}#$####~#@#,####[#_#(####`#{#&####|#]#*####^#}#$####~#_#(####`#}#$####~#}#$####~#]#*####^#{#&####|#}#$####~#}#$####~#_#(####`#}#$####~#{#&####|#4#6####<#=#1####>#]#*####^#_#(####`###,####2#?#.####@#@#(###$%#`#'####{#}#$####~###8####?#<#2####=#]#*####^#{#&####|###0####1#'#(####.#{#&####|#4#&####{#=#1####>#4#(###$$#@#,####[#;#$###$~#^#)####_#}#$####~#&#$####?#{#&####|#%#*####?#:#4####;#6#8####7#*#&###$4#7#$####_#|#%####}#)#$####`#@#,####[#6#$####?#{#&####|#1#*###$`#|#%####}#8#$###$^#1#'####9#=#1####>#]#*####^#=#$###$2#^#$####{#&#)####{#&#2###$;#;#3####<#}#$####~#)#*####.#+#(###%*#0#%####6#8#$####^#)#(####4#:#'###$;#@#,####[#_#(####`#^#&###$*#4#:####5#9#*###%=###&####0#|#%####}#3#&####9#+#6####?#.#*####1#=#$####`#'#$###%.#$#$####?#.#&####}#$#%###$~#:#,####`#'#0####*#7#7####8#6#*###$_#>#0####?#)#*####7#]#*####^#(#$###%$#3#'###$?#?#(###$<#_#(####`#'#,###%&#^#)####_#(#&###%(#[#+####]#*#$####.#}#$####~#$#$###(;#;#3####<#2#$###&.#*#%###$*#`#'####{###*####?#`#&###((#[#&###$]#8#$####>#.#?####0###&###'9#%#$####;#3#2####^#)#>###&'#[#+####]#'#$###%_###%####*#@#,####[#$#$###&(#,#@####.#?#&###$+#`#'####{#&#&####=#]#*####^#(#4###',#^#%###$`#}#$####~###*###'9#)#(####.#?#(###'0#.#?####0#)#*###$?#)#.###$@#|#%####}#$#$###$$#@#,####[#*#8###%^#{#&####|#6#0###+2#$#.####6#}#$####~###&###)~#;#*####`#'#(####<#[#+####]#*#*###%5#[#$###)`#]#(###%&#&#%###65#:#$###%1#{#&####|###$###)8#'#1###)'#$#.###&=#>#,###)%#@#,####[#%#*###5.#%#6###,*#<#2####=#&#&###$*#2#,###*[#.#?####0#<#*###+;#;#&###.^#.#*###&$#&#{####'#^#$###)&#.#7###23#]#&###5{#`#'####{###*###')#{#&####|###*###%~#_#(####`#%#$###*&#'#:###6@#(#(####,#@#'###>~#{#&####|#%#,###43#]#)###;@#<#,###2%#_#'##$3^#=#$###18#(#%###29#{#$##$+?#_#'##$~##>#(##$72#,#@####.#;#$##%{>#0#>$###1########$#7####%@<#9#.##)^}#*#]####+#7#(###'|#8#*##%~.#]#&###^;#3#2##1$+#:#+##(|##&#$#(#8(#4#1".toList
def d203:List d1:=
  N5.d86 d202.n0 1332 "#^#[#?#=#<#:#9#7#6#5#4#3#2#1#1#0#.#,#,#+#+#*#*#)#)#)#(#(#(#'#'#'#'#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#$".toList
def row037:d3:= {
  height:= d202,
  goods:= d201,
  layers:= d203
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d200:d99 row037 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d26:
    ∀ n j:ℕ,1 ≤ 37 ∧ 37 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 37 ≤ p ∧ p ∣ Nat.choose n 37 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d200 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d206:d5:= { i:= 38,r:= 12,s:= 25,n0Power10:= 54 }
def d205:List d4:=
  N5.d85 [] 0 "###%'#`#(####{#}#%####~#]#+####^#{#'####|$######$$#]#+####^#}#%####~#}#%####~#}#%####~#{#'####|$######$$#}#%####~#{#'####|#_#)####`#{#'####|#}#%####~$######$$#]#+####^#]#+####^#}#%####~#{#'####|#}#%####~#_#)####`#{#'####|#<#3####=#_#)####`#{#'####|$######$$#]#+####^#]#+####^#}#%####~#}#%####~#]#+####^#{#'####|#}#%####~#}#%####~$######$$#]#+####^#{#'####|$######$$#{#'####|$######$$#+#.####.#]#+####^$######$$#<#'####^#{#'####|#)#3####4#|#&####}#}#%####~#{#'####|#>#1####?#]#+####^#<#'####}#~#$###$##$#.####1#$#'####,#^#*####_#^#####$}#_#)####`#}#%####~#&#%####>#|#&####}#%#+####@#9#6####:#6#9####7#*#'###$3#8#$####_#}#%####~#)#%####3###%####6#[#,####]#6#%####>#|#&####}#1#+###$8#]#+####^#}#%####~#$#9####4#(#$####,#]#+####^#*#.####3#>#1####?#[######{#)#(####|#&#*####)#|#&####}#1#%###$##'#2####8#7#%###$&#<#3####=#}#%####~#)#+###$[#~#$###$#########(#9#$####^#`#(####{#.#5###$'#[#,####]#_#)####`#,#'####{#+#0####.#5#:####6#9#+###%<#$#&####0#}#%####~#3#'####8#,#6###${#(#$####,#@#.####[###'###$.#%#$###$,#^#*####_#)#%###$9#;#,####`#?#0####@#6#+###$^#?#0####@#]#+####^#<#1###%>#?#0####@#&######]#@#(###$3#]#+####^#>#'###%3#_#)####`#4#'###%:#|#&####}#<#3####=#$#%###$]#8#3####<#3#*###%=#%#$####.#`#(####{#9#%###%6#|#&####}#9#+###$$#{#'####|#&#+####:#+#]####,#]#+####^#@#.####[#0#+###&`#2#0####{#'#%####6#9#$####>#0#?####1###'###%+###%###%0#&#$####;#4#2###&_#`#(####{#'#####$_#>#+####~#$#%####*#[#,####]#$#%###%_#9#6####:#5#'###$*#{#'####|#&#'###$2#,#1###'1#}#%####~#$#.###$?#*#$###%(#_#)####`#%#+###$?#*#(####.#@#(###)0#*#.###$@#}#%####~#$#####$##[#,####]#*#9###%[#}#%####~#6#1###+1#%#.####;#4#)###*^#^#*####_#{#'####|#'#%###%}#]#$###&'#.#.###(_#'#%###%`#'#%###%4#4#(####7#8#$####^#*#8###'##+#:###*$#5#$####|#&#(###$,#|#&####}###%###(:#6#9####7#8#%###)&#^#*####_#<#+###*2#;#'###$^#|#&####}#%#+###1`#3#'###&3#&#6###,*#=#2####>#&#'####[#}#%####~#$#%###**#0#?####1#>#+####]#|#&####}#+#+###)_#<#&###.[#`#(####{#'#)###+3#0#7###+9#'#9####@#.#$###''#^#&###(0#^#*####_#$#)###.[#{#'####|#######'(#|#&####}###+###%}#`#(####{#%#%###)*#,#*####`#5#:####6#9#'###31#<#'###%}#)#(####,#[#'###>$#(#.####8#~#$###$##5#)###4@#^#)###02#8#7####9#%#%####,#+#$###.;#=#,###2%#`#'###(1#{#&###98#&#%###)|#=#1###8%#>#$###'*#(#%###+1#)#%###+:#%#&###'~#|#$###>{#|#&####}#$#+###7@#^#*####_#0#+###5}#,#6###%>#,#)##$#]#;#%####`#(#+###3$#?#(###06#<#0##$){#.#@####0#;#%###*7#[#,####]#'#3##$*>#'#&###)3#8#2##$01#1#>####2#8#####&.#1#>####2#=#%###2'###$##$($###%###;5#5#)###95#:#.###(^#@#&###??###$##(}5#+#]####,#7#####'{#9#*##%{6#`#(####{#&#%###`8#4#2##1$+#;#+##%01#(#(###;~#[#,####]#(####%}|#'#$#(#8(#5#1#)8<;#:#5####;#$#7".toList
def d207:List d1:=
  N5.d86 d206.n0 1406 "$&$&$%$$$##~#~#}#|#{#{#`#_#_#^#]#]#[#[#@#?#?#>#>#=#=#<#<#;#;#:#:#:#9#9#8#8#7#7#7#6#6#6#5#5#5#4#4#4#3#3#3#3#2#2#2#1#1#1#1#0#0#0#0#0#.#.#.#.#.#,#,#,#,#,#+#+#+#+#+#+#*#*#*#*#*#*#*#)#)#)#)#)#)#)#)#)#(#(#(#(#(#(#(#(#(#(#'#'#'#'#'#'#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row038:d3:= {
  height:= d206,
  goods:= d205,
  layers:= d207
}
end N5.N9
namespace N5.N9
theorem d204:d99 row038 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d27:
    ∀ n j:ℕ,1 ≤ 38 ∧ 38 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 38 ≤ p ∧ p ∣ Nat.choose n 38 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d204 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d210:d5:= { i:= 39,r:= 12,s:= 26,n0Power10:= 29 }
def d209:List d4:=
  N5.d85 [] 0 "###%)$##$###$$#{#(####|$##$###$$#]#,####^#]#,####^#]#,####^#}#&####~#}#&####~#}#&####~#{#(####|$##$###$$#}#&####~#{#(####|#_#*####`#{#(####|#}#&####~$##$###$$#]#,####^#]#,####^#}#&####~#{#(####|#}#&####~#_#*####`#{#(####|#<#4####=#_#*####`#{#(####|$##$###$$#]#,####^#]#,####^#}#&####~#}#&####~#]#,####^#{#(####|#}#&####~#}#&####~$##$###$$#]#,####^#{#(####|$##$###$$#{#(####|$##$###$$###0####,#^#+####_#*#$####7$##$###$$#{#(####|#4#&####?#}#&####~#}#&####~#{#(####|#5#2####9#.#&####2#|#'####}#&#,####}#8#%###$.#]#,####^#;#$###$0$##$###$$###,####.#]#,####^#6#,###$$#}#&####~#%#,####=#<#4####=#6#:####7#*#(####`#[#*###$6#_#*####`#)#&###$[#1#%####8#}#&####~#1#,###$^#~#%###$##8#&###$[#3#'####9#?#1####@$##$###$$#$#&####|#}#&####~#+#&####~#(#2###$^#|#'####}#=#$####?#.#(###%*#2#%###$>#<#'###$$###'####:#6#,####[#{#(####|#,#(###$(#6#:####7#9#,###%;#%#&####0#~#%###$##$#(###$*#_#*####`#)#8####1#)#$####,#[#.####]###(###$}#1#&####4#~#%###$##)#&###$2#]#&###$$#@#0####[#6#,###$]#@#0####[#]#,####^#+#2###$`#|#'####}#>#&###%@#^#+####_#5#(###%1#{#(####|#4#(###%&#^#+####_#}#&####~#0#(###%'#6#6###&{#;#&###'{#|#'####}###,###(]#^#&###$]#:#$####>#1#?####2###(###'7#'#$###'5#{#(####|#'#$###%~#]#,####^#$#&###&&#0#@####1#?#(###$)#|#'####}#&#(####;#_#*####`#(#6###)%$##$###$$###,###'[#[#(###'0#1#?####2#)#$###&3#~#%###$##$#$####~#]#,####^#*#:###%@#~#%###$##8#2###$&#3#8###*+#&#.####6$##$###$$###(###'7#9#*###%5#=#*####`#)#(####<#^#+####_#*#,###%3#^#$###)?#}#&####~#%#,###$.#(#%###%`#(#%###%4#5#(####7#9#$###'^#,#:###$$###$####5#;#&###(4$##$###$$###&####%#'#(###$,#}#&####~###&###(;#'#;####`#)#1###)$#_#*####`#,#&###%`#@#,###'&#<#'###$^#}#&####~#%#,###%{#8#'###,[#;#(###1[#>#2####?#&#(####@#~#%###$##$#&###*)#1#?####2#>#,####[#3#&###*]#=#&###*]#7#$###)%#(#{####)#^#&###)$#1#7###+9#(#9###'_#_#&###5{#|#'####}###$###''#}#&####~###,###%|#{#(####|#%#&###))#.#*####`#6#:####7#9#(###30#=#'###%}#*#(####,#]#'###0?#%#(###21#)#.####8$##$###$$###*###1^#>#2####?#.#,###%*#_#)###02#9#7####:#%#&####+#,#$###.;#>#,###2%#{#'###(1#|#&##$,7#?#$###'*#)#%###+1#*#%###+:#&#&###'~#}#$##$+:#_#*####`#0#,##$*;#|#&###1]#<#%###3{#@#(###06#=#0##$){#0#@####1#;#&##$;0#9#2##$[4#$#$##$($#$#%##$(`#;#.##,}2#_#&###^;#5#2##*6[#:#(##)_]#)#(###;~#]#,####^#(#$##%:[###5###3(#(#$#(#8(#6#1".toList
def d211:List d1:=
  N5.d86 d210.n0 1482 "#~#}#{#`#_#]#[#@#?#>#=#<#;#:#9#8#8#7#6#5#5#4#3#3#2#2#1#1#0#0#.#.#.#,#,#,#+#+#+#*#*#*#)#)#)#)#)#(#(#(#(#(#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#$".toList
def row039:d3:= {
  height:= d210,
  goods:= d209,
  layers:= d211
}
end N5.N9
namespace N5.N9
theorem d208:d99 row039 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d28:
    ∀ n j:ℕ,1 ≤ 39 ∧ 39 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 39 ≤ p ∧ p ∣ Nat.choose n 39 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d208 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d214:d5:= { i:= 40,r:= 13,s:= 27,n0Power10:= 20 }
def d213:List d4:=
  N5.d85 [] 0 "###%+#~#&###$##{#)####|$##%###$$$%#####$&$##%###$$$%#####$&$##%###$$$%#####$&#}#'####~$##%###$$$%#####$&$##%###$$#<#5####=$%#####$&$##%###$$$%#####$&#}#'####~#_#+####`#{#)####|#]#.####^$##%###$$#@#1####[$##%###$$#{#)####|#}#'####~#}#'####~$##%###$$$%#####$&#}#'####~#_#+####`#{#)####|$##%###$$#}#'####~$%#####$&#]#.####^#8#9####9$%#####$&#_#+####`$%#####$&#_#+####`$%#####$&$##%###$$#<#)####_#)#$###${#7#:####8$%#####$&#(#%###$8#}#'####~#&#.####;$##%###$$#$######}#~#&###$##%#####$4#_#+####`#}#'####~#&#'####<#]#&###$>#;#6####<#6#;####7#*#)###%)#+#%####2#?#$###$##%#%####6#;#,####}#'#%####8#~#&###$##%#.###$6#_#+####`#_#####$:#^#+###$=#~#&###$##%######(#+#(####|#`#*####{#)#'####1###)###%?#}#'####~#=#%###&1#;#$####^#,#(####4#=#'###$$#$#'####:#^#,####_#_#+####`#,#####$&#$#9####7#:#+###&%#`#*####{#3######6#0#6###$$#$#$###'3#`#*####{#)#'###$7#=#,####`#[#0####]#6#####%}#`#*####{#(#%###$}#6#'###$?#]#(###$3#_#+####`#5#####%1#{#)####|#(#####%%#_#+####`#'#'####*###$####9#8#&###)+#`#&###%|###&####]#.#%###$*#}#'####~###.###$}#@#'###&^#~#&###$##%#'####1#)#%###(~#(#$####;#6#2###&_#|#(####}#'#%###)_#1#@####2#?#)####^###)####1#}#'####~#&#####(<#{#%###$`$$#$###$%###.###'6#|#(####}#'#'###&<#2#?####3#)#%###$<#,#.###$@#_#%###$~#^#,####_#*#;###%?$##%###$$#%#3###+@$$#$###$%###)###*[#*#(####<#_#+####`#*#.###,+#`#(###%&#)#%###(.#|#(####}#'#)###'2#.#:###)`#=#$###,[#*#1###)3#]#'###&3#[#,###({#~#&###$##%#.###1<#<#(###1[#?#2####@#&#####+`#2#?####3#>######~#)#)###72#2#*###,+#2#7###+9#)#9###'_#`#&###>_#|#(####}#%#'###)(#0#*####~#&#&###3>#>#'###&*#^#'###?%#~#%###5+#`#)###;@#?#,###2%#|#'###>_#(#%###>~#@#$###18#+#%###29#~#$##$+:#`#*####{#)#.##$92#=#%####`#*#+###3$#[#(##'40#3#>####4#8#%###5>#%#$##$($#%#%##+'}#;#*##%~.#`#&###^;#6#2##6:&#$#5".toList
def d215:List d1:=
  N5.d86 d214.n0 1560 "#`#^#]#@#>#=#;#:#9#8#6#5#4#4#3#2#1#0#0#.#.#,#+#+#+#*#*#)#)#)#(#(#(#'#'#'#'#'#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#$".toList
def row040:d3:= {
  height:= d214,
  goods:= d213,
  layers:= d215
}
end N5.N9
namespace N5.N9
theorem d212:d99 row040 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d29:
    ∀ n j:ℕ,1 ≤ 40 ∧ 40 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 40 ≤ p ∧ p ∣ Nat.choose n 40 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d212 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d218:d5:= { i:= 41,r:= 13,s:= 28,n0Power10:= 16 }
def d217:List d4:=
  N5.d85 [] 0 "###%.$%#$###$&#]#0####^$##&###$$$%#$###$&$##&###$$$%#$###$&$##&###$$$%#$###$&#}#(####~$##&###$$$%#$###$&$##&###$$#<#6####=$%#$###$&$##&###$$$%#$###$&#}#(####~#_#,####`#{#*####|#]#0####^$##&###$$#@#2####[$##&###$$#{#*####|#}#(####~#}#(####~$##&###$$$%#$###$&#}#(####~#_#,####`#{#*####|$##&###$$#}#(####~$%#$###$&#]#0####^#8#:####9$%#$###$&#_#,####`$%#$###$&#_#,####`$%#$###$&$##&###$$#{#*####|#~#&###$&#$#$####7#@#2####[$%#$###$&#=#&####`#+#(####.$##&###$$#4#*####]#[#1####]#4#,####|#_#,####`#;#&###$`#|#)####}#}#(####~#&#(####;$##&###$$#%#$####;#>#4####?#6#<####7#*#*###$0#;#$####_$$#%###$%#)#(####0#&#%####6#_#,####`#6#(####;$##&###$$#1#0###$[$$#%###$%#8#(###$?#5#'####9#[#1####]$##&###$$#5#$####?#{#*####|#7#(###$*#*#2###$;#?#3####@#}#(####~#7#0###%2#4#%####6#<#$####^#.#(####4#>#'###$$#%#'####:#_#,####`#_#,####`#^#$###$%#9#9####:#9#0###%9#'#&####0$$#%###$%#)#$####5#1#6####?#{#*####|#)#:###%9#(#$####?#3#&####}#(#%###$~#>#,####`#]#0####^#6#$###$@#]#0####^#)#0####3#{#*####|#(#&###$|#7#'###$?#^#(###$&###&####0#`#+####{#5#$###%0#|#)####}#(#$###%$#`#+####{#}#(####~#0#*###([#?#3####@#2#$###'2#~#'###$####0####;#~#&###((#`#&###$]#<#$####>#3#?####4###*###'5#)#$####;#7#2####^#.#>###$%#$#%###$~#}#(####~#'#&###%@#'#%####*#_#,####`#$#(###&$#2#@####3#?#*####]#$#)####1#~#'###$##&#$####9#{#*####|#(#8###'(#|#%###$`$%#$###$&###0###'5#}#(####~#'#(###&;#3#?####4#)#&###$;#.#.###$@$$#%###$%#$#&####|#_#,####`#*#<###%>$$#%###$%#6#4###+,#(#.####6#<#$###,5#`#+####{#*#0###%1#`#$###)`#{#(###%&#*#%###(.#}#(####~#'#*###0*#>#$###$&###(###$,$##&###$$#%#(###18#(#.###,9$##&###$$#%#0###5)#)#6###,*#@#2####[#&#$###$&#6#,###*[#3#?####4#>#$####}#*#)###*9#?#&###.^#3#*###&$#*#{####+#^#$###(~#3#7###+9#*#9###'_#{#&###5{#~#'###$####&###'%$##&###$$###0###%`#}#(####~#%#(###)'#1#*####`#+#:###4_#$#,###$%#$#)####_#}#(####~#'#(###>,$##&###$$#%#$###4.#{#)###;3###9####2#@#,###2%#}#'##$3^#[#$###18#,#%##$;,#~#'###$##&#$##$}##]#(##$72#2#@####3#;#(##&#2#%#$###20#&#$##$($#&#%##$(`#=#.##)^}#0#]####1#7#&###'^#<#*##%~.#{#&###^;#7#2##6:&#%#5###3(#*#$#(#8(#8#1".toList
def d219:List d1:=
  N5.d86 d218.n0 1640 "#]#@#=#<#:#8#7#5#4#3#2#1#0#.#,#,#+#*#*#)#)#(#(#(#'#'#'#&#&#&#&#&#%#%#%#%#%#%#%#%#%#$#$".toList
def row041:d3:= {
  height:= d218,
  goods:= d217,
  layers:= d219
}
end N5.N9
namespace N5.N9
theorem d216:d99 row041 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d30:
    ∀ n j:ℕ,1 ≤ 41 ∧ 41 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 41 ≤ p ∧ p ∣ Nat.choose n 41 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d216 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d222:d5:= { i:= 42,r:= 13,s:= 28,n0Power10:= 31 }
def d221:List d4:=
  N5.d85 [15252308274176420322607459461125192974792464609526589494741313699706859719643023027756649516881116428731573421498689507624026773,407263590622988282401327424497889695829358776711691558528256213869570154228903585923551002519202431906709933405944699150547537,6932594024504581039427177698525345589474609629576588698207945812118612678618912346213840213900392595552098605356067705146054531,4338574198350250183558782157303389264237165600208225518746871760200836577625185821181146633393633347952848923502371421866709777,47787129045117388526457692613690174822533661642003940020861355861322761518392817147259971863780340009354492124326533623890719581,14723083879781717347459640065737083193004229169722447301488745638898389046403803528198171326293817465905407576033419359178163541,268044738324606830409991253664439110554803908990340672521071701695232790272321933064366795367928679462634092741999080239479617,3623366183545319743054856388367519550291587866199376705196009855910684875610118313453851655151238951314693345035246450140782843] 0 "###%1$$#&###$%#]#1####^$##'###$$$'#####$($%#%###$&$##'###$$$'#####$($%#%###$&#}#)####~$'#####$(#}#)####~$'#####$($##'###$$$%#%###$&#_#.####`$'#####$($%#%###$&$'#####$(#]#1####^$##'###$$$'#####$(#{#+####|$'#####$($'#####$($'#####$($##'###$$$'#####$(#}#)####~$'#####$($'#####$(#}#)####~$'#####$(#}#)####~$%#%###$&$'#####$($'#####$($'#####$($##'###$$$%#%###$&$'#####$(#<#7####=#_#.####`$%#%###$&#=#'###$6$##'###$$#&#1####`#>#%###$.#`#,####{#;#'###$_#}#)####~#^#)###$]#]#1####^#%#%####0###(####.#?#4####@#>#####%@#|#*####}#)######~$##'###$$#&#%####*$$#&###$%#1#####$@$%#%###$&#8#)###$$###+####=#6#'####9#]#1####^$##'###$$#$######>#*#*####1#]#$####{#+#)####{#+#2###$;#@#3####[$'#####$(###)###%)$%#%###$&#$#'####*#0#(###%##`#,####{#_#.####`#,#%###$$#:#9####;#9#####%6$&#$###$'#7#1###%<$&#$###$'########+#$#%####}#)#$####?$$#&###$%#;#)###$`#?#,####`#^#0####_#0#%###$?#^#0####_#]#1####^#0#5###%3$##'###$$#&#'####>#_#(###$&#$#&####0#{#+####|#3#%###%.#}#)####~#4#####%##{#+####|#}#)####~#0#+###%:#7#*###&2$$#&###$%#%#####$`#%#&####]#1#%###$'###$####&$##'###$$###1###${#]#'###&;#|#*####}#3######;#+#%####6#=#$###&+#'#%###%0#*#$###%6#|#%###%%#?#+###&^#`#,####{#$#)###%@#=#6####>#?######[#%#)####2#[#(###%,#2#1###':#?#(###$<#|#$###%}#}#)####~#%#%###$`#_#(###)0#0#.###$@$%#%###$&#$#'####`#{#+####|#*#####%=$%#%###$&#6#####++#)#.####6$&#$###$'###+###)_#@#*###$^#]#'###%{#{#$###)`#|#(###%&#+#%###%`#+#%###%4#8#(###()#>#5####?#4#####)0$&#$###$'#)#)###$+$$#&###$%#%#)###(8#*#;####`#,#1###)$#|#*####}#)#####%]#^#,###'&#?#'###$^$$#&###$%#%#####0~#|#*####}#[#.###14#[#2####]#&#%###$%#7#,###*[#4#?####5#>#%####|#+#)###*9#@#&###*]#:#$###)##.#_####0#<#%###&6#&#'###%7#4#7###*=#@#*####{#+#9###'_#|#&###&=#:#5###2,$##'###$$#######'$$$#&###$%###1###%]$$#&###$%#%#)###)&#2#*####`#9#:####:#9#+###3+#@#'###$%#%#,###$%#%#)###$&#$#'###89#`#$###(7#,#.####8$&#$###$'#5#####4<#|#)###02#<#7####=#%#%####(#1#$###.1#7#<####8#;#####1^#~#'###(+#%#(####'$##&###@&#`#,####{#+#1###;?#,#%###+1#.#%###+:#)#&###'{$##'###$$#&####$*8$$#&###$%#0#1##$*4#@#,###2[#,#+###3$#^#(###06#@#0###)+#?#$##$#>#3#@####4#;#)###*.#~#(###$##'#7##$*'#>#'##$:]#5#>####6#=#)###_[#'$#$###(####$###$###$$###$###%$###$###&$###$###'$###$###($###$###)$###$###*####$#<#####;|#'#%###;$#}#$###9_#>#.##${$#;#&##(&%#=#*##&8[#1#0###.'#8#2###|9#`#*##0&>#?#+##%01#,#(##&+9#&#5###3(#+#$#(#8(#9#1#)8<;#>#5####?#$#;".toList
def d223:List d1:=
  N5.d86 d222.n0 1722 "$%$##~#}#{#`#_#^#]#@#?#>#=#=#<#;#:#9#8#8#7#6#6#5#5#4#3#3#2#2#1#1#1#0#0#.#.#.#,#,#,#+#+#+#*#*#*#*#)#)#)#)#)#(#(#(#(#(#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row042:d3:= {
  height:= d222,
  goods:= d221,
  layers:= d223
}
end N5.N9
namespace N5.N9
theorem d220:d99 row042 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d31:
    ∀ n j:ℕ,1 ≤ 42 ∧ 42 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 42 ≤ p ∧ p ∣ Nat.choose n 42 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d220 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d226:d5:= { i:= 43,r:= 14,s:= 29,n0Power10:= 22 }
def d225:List d4:=
  N5.d85 [25184043894570368439654177249764853516517790401776461723875192387888070699875689185365630597640913173021900300614115233518741881,302615790325467409558251454421676131894042843598029232245030564868526418552737173810311118174210160508169513540775327501375450109,321962564347340658970606368929188724236762684424754596053982971786066733004696929195093928073467070077152114299908539701783044149,1074654739223918946629874157149730210543954669949251395352858863206956055541531492590706809122688111373157997307529256146565717089,1365822827824401639512011726098261043183578375767973076410200147757341253630343541255407102804326462127829553972030461017713822443,28418975860974012554398840126887858256263977234580537814501532279734099787244550996289493490288066271398809972343576902599711021,16600072980428557892600156011823287242033553712587842114502649804986160941748681575590901768948699381604525324928919783203121397] 0 "###%3$##(###$$#]#2####^$##(###$$$'#$###$($%#&###$&$##(###$$$'#$###$($%#&###$&#}#*####~$'#$###$(#}#*####~$'#$###$($##(###$$$%#&###$&#_#0####`$'#$###$($%#&###$&$'#$###$(#]#2####^$##(###$$$'#$###$(#{#,####|$'#$###$($'#$###$($'#$###$($##(###$$$'#$###$(#}#*####~$'#$###$($'#$###$(#}#*####~$'#$###$(#}#*####~$%#&###$&$'#$###$($'#$###$($'#$###$($##(###$$$%#&###$&$'#$###$(#<#8####=#_#0####`$%#&###$&$##(###$$$'#$###$(#4#$####=#$#,####&#^#1####_#4#$####`#{#,####|#;#(####[#%#(####5$'#$###$($%#&###$&#6#$####^$'#$###$(#'#$####1#$#(####.#@#4####[#>#$###$,#}#*####~#)#(####2$&#%###$'#)#$####,#(#%####6#{#,####|#6#$####9$%#&###$&#1#$###$3#|#+####}$##&###$,$'#$###$(#,#$####0#^#1####_$##(###$$#5#$####=#}#*####~#;#*###$(#,#2####8#<#%###$$#^#1####_$'#$###$(#1#*###%($&#%###$'#$#(####)#1#(####4#@#'###$$#'#'####:#{#,####|#_#0####`#^#&###$##;#9####<#9#$###%5$'#$###$(#]#2####^#.#$####;#}#*####~#)#$####+$'#$###$(###$####*#%#%####}#*#$####?$%#&###$&#;#*###$>$%#&###$&#]#2####^#6#&###$>#_#0####`#]#2####^#<#6###$[$$#'###$%#>#&###$,#`#(###$&#%#&####0#|#+####}#>#&###%+$##(###$$#(#$###$~#|#+####}#}#*####~#0#,###(?#[#3####]#2#&###%1#&#&####]#2#%###$'#$#$####&$$#'###$%###2####9$%#&###$&#%#$####,#^#'###&;#}#*####~#3#$####:#,#%####6$'#$###$(###,###%&#(#%###%0#+#$####;#9#2####^#1#>####`$'#$###$(###$###$$$##(###$$#'#(###$?#^#+####~$&#%###$'#$#*###%~#4#@####5#^#$###$%$$#'###$%#&#$####7#}#*####~#(#$###'&#~#%###$`$'#$###$(###2###'3$##(###$$#'#*####3###&###&)#5#?####6#)#(###$9#1#.###$@$&#%###$'#$#(####_#|#+####}#*#$###%,#$#'####3$&#%###$'#8#$####~#7#8###*+#*#.####6$'#$###$(###,###'3#=#*###%5#}#*####~$'#$###$(#8#$###%;#|#$###)?$%#&###$&#%#2###$)#,#%###%`#,#%###%4$##(###$$#'#,###'(#?#5####@#4#$###).$'#$###$(#)#*###$*$%#&###$&#%#*###':#$#+####|#+#;####`#.#1###)'#*#.####.#`#'###&3#_#,###({$%#&###$&#%#$###%]#<#'###,)#}#*####~#1#0###&*#+#6###,*#]#2####^#&#&####<$&#%###$'#$#*###*%#5#?####6#>#&####{#,#)###*9#[#&###.^#5#*###%~#0#_####1#^#&###(|#5#7###+9#,#9###'_#}#&###5{$$#'###$%###$###'#$%#&###$&###2###%[$%#&###$&#%#*###)%#3#*####`#:#:####;#9#,###%(#4#.###1%#[#'###$%#&#,###$%#&#)####_$##(###$$#'#*###.|#)#(###*_#{#$###(7#.#.####8$'#$###$(#5#$###4;#}#)###;3#;#9####<#;#$###1]$##'###(1$$#&###98#+#%###):#_#,###8&###$####1#^#$###18#0#%###26$$#'###$%#&#$###,=###3###4.$%#&###$&#$#&###77$%#&###$&#0#2##$*3#{#,####|#+#$###0~#@#%####`#.#+###3$#_#(###06#[#0##$){#4#@####5#;#*###*,#^#(##$+'#?#'##$7)#6#>####7#8#(###&0#'#$###20#(#$###7[#($#$###)####$###$###$$###$###%$###$###&$###$###'$###$###($###$###)####$#=#####;|#(#%###;$#~#$###9_#?#.##${$#<#&##'|=#+#8####.#2#]####3#7#(###'[#>#*##%08#)#0###=[#}#&###^;#9#2##1$+#@#+##%01#.#(##&+9#'#5###3(#,#$#$82^$##%#&7(1#:#1#)62]###&".toList
def d227:List d1:=
  N5.d86 d226.n0 1806 "#}#{#_#]#[#?#>#<#;#:#9#8#7#6#5#4#3#2#2#1#0#0#.#.#,#,#+#+#*#*#*#)#)#)#(#(#(#(#'#'#'#'#'#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#$".toList
def row043:d3:= {
  height:= d226,
  goods:= d225,
  layers:= d227
}
end N5.N9
namespace N5.N9
theorem d224:d99 row043 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d32:
    ∀ n j:ℕ,1 ≤ 43 ∧ 43 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 43 ≤ p ∧ p ∣ Nat.choose n 43 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d224 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d230:d5:= { i:= 44,r:= 14,s:= 29,n0Power10:= 66 }
def d229:List d4:=
  N5.d85 [10043284475396850876113164237332660150614874788659569251777115293107166683579801494461919968002247363569864717630636698195278591166228672827,980565441030043368105691041937020667411134090054061833393523086816826989231751084175096347161492195681691986301169043963041885838639133409,291154584830857301130969299739904714004132058864147777056268672404996357059634213612339300878148439929350488819117196624179944992014465037,744618175904405185300547755628794620412444069229575745700590170005272153199424169449540151033951170452623494079227795275756528591774288613] 0 "###%5$(#$###$)$'#%###$($'#%###$($##)###$$$%#'###$&$'#%###$($)#####$*$'#%###$($'#%###$($'#%###$($%#'###$&$)#####$*$%#'###$&$)#####$*$'#%###$(#}#+####~$'#%###$(#}#+####~$'#%###$(#{#.####|$)#####$*$%#'###$&$)#####$*$'#%###$(#}#+####~$%#'###$&$)#####$*$%#'###$&$)#####$*$'#%###$($'#%###$($%#'###$&$##)###$$$%#'###$&$)#####$*$%#'###$&$)#####$*$'#%###$(#@#5####[#_#1####`$%#'###$&$)#####$*#}#+####~$'#%###$($'#%###$($%#'###$&$##)###$$$'#%###$(#}#+####~#7#'####|#}#+####~$)#####$*#}#+####~#6#%####_$&#&###$'#%#%####,#~#*###$##)######+#)#%####6#|#,####}#6#%####]#3#*###%*#}#+####~#_#'###$+$(#$###$)$'#%###$($%#####$=#~#*###$##7#+###$<#=#%###$$#_#1####`#[#%###%:$&#$###$(#$#$####^$$#(###$%#.#%####3#(#'####|#,#;####4$$#(###$%#,#'####@#`#0####{#8#%###%4$(#$###$)#7#3####>#4#6###$$#(#$####4#]#3####^#2#%###$3$$#(###$%#'#.####*$&#&###$'#6#+###$4$'#%###$($##)###$$#6#'###%7#_#1####`#<#####%1$%#'###$&#&#)####<#{#(###$&#&#&####0#}#+####~#>#'###%+$##)###$$#1#%###$}#}#+####~#}#+####~#0#.###%8#%#*###&)#]#3####^#9#'###%0#'#&####7#?#6####@#5#7####>$(#$###$)###3####^$%#'###$&#]#)###&6###'####&#~#*###$##3#%####9#.#%####6$(#$###$)#(#.###%%#)#%####0#^#2####_#$######,#&#,####|#,#$####;#:#2####]#3#=####{$(#$###$)###%###$#$$#(###$%#*#####$2$%#'###$&#&#?####+$'#%###$(#$#+###%>#?#6####@#^#%###$$$%#'###$&#&#%###$*#4#1###'1$'#%###$(#$#'####@$(#$###$)###3###$]$##)###$$#%#'###$9$$#(###$%#'#+###&8#6#?####7#)#)###$8#2#.###&>#}#+####~#+#####%+#%#'####3$'#%###$(#6#%####}#=#8####>#0#####)9#+#.####6$(#$###$)###.####'#$#3####<#9#*###&(#^#2####_#1#'###%&#~#*###$#$'#%###$(#8#%###(>#5#.###&[#~#(###'}#.#%###%4$$#(###$%#'#.####,#2#8###$'#%#)###%[#@#5####[#4#%###$}#%#'###'0$(#$###$)#######$)$&#&###$'#%#+###'9#%#+####`#<#9####=#:#%###(|#~#*###$##<#3###&'#`#,###'&#[#'###$^$&#&###$'#%#%###%[#5#'###(_#@#3###$##)#@###%1#~#*###$##[#1###&)#,#6###)*#<#)###&##^#2####_#&#'####;#}#%###$<$'#%###$(###%###(4#6#?####7$%#'###$&#`#####&(#@#5####[###)###&5$&#&###$'#%#)###)>$(#$###$)###%###$^$$#(###$%#'#####$~#1#_####2#<#'###%3#6#+###$$#(#'###)`#3#'###&.#]#*####{#.#9####@#5#$###%(#,#)###$~#~#&###&=#<#5###$=#~#*###$##)#1###+(#(#$###%6$%#'###$&###%###$<###)###''#<#.###%&$&#&###$'#%#+###)$#~#*###$#$$#'###+[#@#+###({#]#'###$%#'#,###$%#'#)####_$$#(###$%#2#+###++#{#%###$)###,####,$%#'###$&#&#.###)]#.#$###$##)#+####,$(#$###$)###+###'1#0#.####}$&#&###$'#%#'###?9#>#7####?#6#'###.1#<#9####=#;#####6~$$#(###$%#'#5###8:#,#%###).#{#.####|#9#%###76#$#$####1#_#$###'*#0#%###+1#1#%###26$%#'###$&#&#%###,<#$#3###$6$##'###2^$&#&###$'#%#'###76$&#&###$'#0#3###+4#2#>###30#&#)###:=#]#,###1{$'#%###$(#2#)###+1#%#%####3#]#.###(%#`#(###06#]#0###)+#[#$###@:$##$###66$&#&###$'#3#.###::#.#%####7#>#%###;.$%#'###$&#&#.###([#>#2###68###(###::#>#(###2$$##$###20#)#$###8(#=#$###;@$'#%###$(#$#%###:%$(#$###$)#4#5###8>#@#.###9:#;#&###';#;#(###*2#)#$###=~#;#:####<#&#####0`$(#$###$)###%###1{#;#*###>4#8#,###>~#+#'###>~#>#$##%60#=#8####>#7#)###'@#?#*##%~.#~#&###%9#&#(###6}#3#0###.'#:#2###|9#|#*##&>0$%#'###$&###%##$*2#0#(###((#7#2##$')#*#~$###+####$###$###$$###$###%$###$###&##&=(#[#4####]#(####$*=#9#%###$]#[#+##$)=#_#,##$'>#0#(##$'(#$#*##%79#.#$##(82#'#)##$<1#+#=##%{9#<#,##)+^#9#<####:#+#%##$@1#6#1#$$0{$$#%#$2'##^#.#%($1#;#1#)62]#$#&##%,^#@#5####[#$#=".toList
def d231:List d1:=
  N5.d86 d230.n0 1892 "$,$+$*$)$)$($'$&$&$%$$$$$##~#~#}#|#|#{#{#`#_#_#^#^#]#]#[#[#@#@#?#?#>#>#=#=#=#<#<#;#;#;#:#:#9#9#9#8#8#8#7#7#7#6#6#6#6#5#5#5#4#4#4#4#3#3#3#3#2#2#2#2#1#1#1#1#1#0#0#0#0#0#0#.#.#.#.#.#,#,#,#,#,#,#,#+#+#+#+#+#+#+#*#*#*#*#*#*#*#*#*#)#)#)#)#)#)#)#)#)#)#(#(#(#(#(#(#(#(#(#(#(#(#'#'#'#'#'#'#'#'#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row044:d3:= {
  height:= d230,
  goods:= d229,
  layers:= d231
}
end N5.N9
namespace N5.N9
theorem d228:d99 row044 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d33:
    ∀ n j:ℕ,1 ≤ 44 ∧ 44 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 44 ≤ p ∧ p ∣ Nat.choose n 44 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d228 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d234:d5:= { i:= 45,r:= 14,s:= 30,n0Power10:= 34 }
def d233:List d4:=
  N5.d85 [1606896806791409430504735062762551958908401062490937977893453935154867258622661105887749674660773959132071804800328426864836171714142507,6436652083164837098272257673367409144164490303343730877225715631190105743358391665592486568188004301886309436979427632394648388464585123,4214515402349272665837296047186225806168438243372107217959725365334384634303390174221185930902001751208457271202832477470976488770897771,109622305984014299988873573148372529586957184017513287085759074059151966357625002964700229478178046176841727831349136831742729103097623,301886453811199669979700439807772540113823144817619321105870128458657379948661202580141376525737473597652038484883920768284268460753847] 0 "###%7$'#&###$($'#&###$($'#&###$($##*###$$$%#(###$&$'#&###$($)#$###$*$'#&###$($'#&###$($'#&###$($%#(###$&$)#$###$*$%#(###$&$)#$###$*$'#&###$(#}#,####~$'#&###$(#}#,####~$'#&###$(#{#0####|$)#$###$*$%#(###$&$)#$###$*$'#&###$(#}#,####~$%#(###$&$)#$###$*$%#(###$&$)#$###$*$'#&###$($'#&###$($%#(###$&$##*###$$$%#(###$&$)#$###$*$%#(###$&$)#$###$*$'#&###$(#@#6####[#_#2####`$%#(###$&$)#$###$*#}#,####~$'#&###$($'#&###$($%#(###$&#;#*####?#9#(####>$$#)###$%#}#,####~#6#$####`$&#&###$<#]#4####^#>#&####|#$#$###$@$##*###$$#)#$####?#{#0####|#.#&####7$'#&###$(#%#&###$$#:#<####;$)#$###$*#8#,####}#&#+####<$'#&###$($'#&###$(#=#$####^$##*###$$#1#,###$&#0#2###$^$&#'###$'#~#*###&*#@#$####^$%#(###$&#'#&####2#)#'####:#<#,####[$%#(###$&#^#(####}#)#9####7#?#+###%:$)#$###$*#7#4####=#%#6####?$##*###$$#)#&####4#&#.###$&#'#%####}#,#$####?#7#&####9#=#*###$~$(#%###$)$##*###$$#6#(###$<#{#0####|$$#$###%8$&#'###$'#&#(###$*#|#(###$&#'#&####0#~#+###$##3#(###%)$%#(###$&#1#&###$|#~#+###$##}#,####~#0#0###$`#^#3####_#2#$###%5$)#$###$*#.#&###%&#[#5####]#]#4####^#%#8####=$)#$###$*#&#4####7#9#&###$##*#1####1#`#'###%2#~#$###$)#$#'####&$##*###$$#3#&###$=#7#?####8###0###%$#*#%###%0#.#$###%.$)#$###$*###&####~$%#(###$&#'#$###$1#3#'###('#@#6####[#^#&###$##`#'###$9$##*###$$#)#&###'.#]#(###$<$)#$###$*###4###$[$$#)###$%#%#(###$]#|#(###$(#%#&####;#;#$###%:#7#?####8#)#*####>###+####^#3#.###$@$(#%###$)#$#*####]#~#+###$##+#$###%:$(#%###$)#%#&####.#,#$####=#9#8###*+#,#.####6$)#$###$*###0###&_#_#2####`#1#(###%|#1#(####<#~#+###$##*#&###%+#~#$###)?$'#&###$(#%#4####+###<###))$%#(###$&#'#0###'&#[#5####]#9#&####^#[#&###(4$)#$###$*#)#$###$&###$###$&#'#(###'<#~#+###$##+#>####]#1#1###(}$&#'###$'#,#&###%?#{#,###'&#]#'###$^$'#&###$(#%#&###%@#>#'###)4#*#0###%[$##*###$$#[#2###11#_#2####`#&#(####~#]#,###++$'#&###$(#`#$###&'#[#5####]###*###&;#|#.####}#%#*###)=#=#$###%~#9#(###&$#2#_####3#^#(###(`#7#7###*=#^#*####{#0#9####@#6#$###''$##&###&=#=#5###$=$##*###$$#$#2###+'#)#$###()#$#)###%2$'#&###$(###4####<#=#.###%&$'#&###$(#%#,###)##5#*####~#+#&###3>#^#'###$%#(#,###%(#}#'###.@#=#4####~#+#(###*_#}#$###)#$)#$###$*#5#&###1=#_#2####`#.#&###%$$##)###02#?#7####@#6#(###.3#:#<####;#;#$###%;#1#$###.($%#'###`'#|#.####}#9#&###75#%#$####1#`#$###18#2#%###26$&#'###$'#&#&###,;#%#3###|_$'#&###$(#0#4##$*1#}#,####~#+#&###0|$(#%###$)#$#*###2@#{#(###6>#]#$##$#>#6#@####7#;#$###**$%#(###$&#'#$###:[#?#%###;.$&#'###$'#&#0###(@#?#2###68#$#(###::#?#(###1`#8#>####9#=#,###1|#*#$###22#2#&###(4#*$#$###+####$###$###$$###$###%$###$###&$###$###'####$#?#####}^#,#}####.#@#&###+`$)#$###$*###6###>6#|#&###3[#<#&##$14$)#$###$*###&##($|#@#*##$|7#(#1###3$#+#0###:}$%#(###$&#&#(###$@$##&###97#4#0###.'#;#2###|9#}#*##&>0$&#'###$'###&##$*1#1#(###((#8#2##+~'#}#,####~#(#*##%:;#)#5###3(#0#$##6}+###(#%38;#_#.#%($1#<#1#)62]#%#&##%,^#[#5####]#$#>".toList
def d235:List d1:=
  N5.d86 d234.n0 1980 "$'$&$%$##~#}#{#`#_#^#]#[#@#?#>#=#=#<#;#:#9#9#8#7#7#6#6#5#4#4#3#3#2#2#2#1#1#0#0#0#.#.#.#,#,#,#+#+#+#+#*#*#*#*#)#)#)#)#)#(#(#(#(#(#(#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row045:d3:= {
  height:= d234,
  goods:= d233,
  layers:= d235
}
end N5.N9
namespace N5.N9
theorem d232:d99 row045 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d34:
    ∀ n j:ℕ,1 ≤ 45 ∧ 45 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 45 ≤ p ∧ p ∣ Nat.choose n 45 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d232 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9.N8
theorem d124:
    ∀ n j:ℕ,1 ≤ 38 ∧ 38 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 38 ≤ p ∧ p ∣ Nat.choose n 38 ∧ p ∣ Nat.choose n j:=
  N5.N9.d27
theorem d125:
    ∀ n j:ℕ,1 ≤ 39 ∧ 39 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 39 ≤ p ∧ p ∣ Nat.choose n 39 ∧ p ∣ Nat.choose n j:=
  N5.N9.d28
theorem d126:
    ∀ n j:ℕ,1 ≤ 40 ∧ 40 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 40 ≤ p ∧ p ∣ Nat.choose n 40 ∧ p ∣ Nat.choose n j:=
  N5.N9.d29
theorem d127:
    ∀ n j:ℕ,1 ≤ 41 ∧ 41 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 41 ≤ p ∧ p ∣ Nat.choose n 41 ∧ p ∣ Nat.choose n j:=
  N5.N9.d30
theorem d128:
    ∀ n j:ℕ,1 ≤ 42 ∧ 42 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 42 ≤ p ∧ p ∣ Nat.choose n 42 ∧ p ∣ Nat.choose n j:=
  N5.N9.d31
theorem d129:
    ∀ n j:ℕ,1 ≤ 43 ∧ 43 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 43 ≤ p ∧ p ∣ Nat.choose n 43 ∧ p ∣ Nat.choose n j:=
  N5.N9.d32
theorem d130:
    ∀ n j:ℕ,1 ≤ 44 ∧ 44 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 44 ≤ p ∧ p ∣ Nat.choose n 44 ∧ p ∣ Nat.choose n j:=
  N5.N9.d33
theorem d131:
    ∀ n j:ℕ,1 ≤ 45 ∧ 45 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 45 ≤ p ∧ p ∣ Nat.choose n 45 ∧ p ∣ Nat.choose n j:=
  N5.N9.d34
end N5.N9.N8
namespace N5.N9
def d238:d5:= { i:= 46,r:= 15,s:= 31,n0Power10:= 24 }
def d237:List d4:=
  N5.d85 [17115057889135301844305933153483940914333379716590980402543177863334491171589963438810421784811903438715696792928298074537370064927331842057,7910645410209584793776604680568545838178158582809445248110404510732639958587463357013165992303057287018274298047716560213022869422975116167,349804778394989631264495571916456741911980374199884899090657205322753924647181384460358432264866145350301953509835095630091048567984514993,291924200835430080870370325294116046290066981038637883509376414219521686410355382894996711100388136968929521214882751382930887601548970049] 0 "###%9$&#(###$'$'#'###$($'#'###$($##+###$$$+#####$,#}#.####~$)#%###$*$+#####$,$##+###$$$+#####$,$'#'###$($##+###$$$+#####$,$##+###$$$+#####$,$'#'###$($'#'###$(#}#.####~$'#'###$($)#%###$*$+#####$,$'#'###$($'#'###$($##+###$$$+#####$,#_#3####`$'#'###$($+#####$,$'#'###$($)#%###$*#<#;####=$+#####$,#}#.####~$)#%###$*$+#####$,$)#%###$*$%#)###$&$)#%###$*$'#'###$($%#)###$&$)#%###$*#}#.####~$'#'###$($+#####$,#}#.####~$##+###$$$+#####$,$'#'###$(#6#%###$&#?#1###$'#'#(####.#^#4####_#>#####$=#@#$####_$)#%###$*#3#%####<#~#,###$#$'#'###$(#^#'###$]$##+###$$$######$)$*#$###$+#,#'####>#+#&####0$)#%###$*#$#'####:$$#*###$%#;#####$%#1#2####8#?#%###$$#{#1####|$'#'###$(###.###$3$*#$###$+#>#'####@$&#(###$'#.#'####1#*#'####:#~#,###$##:#%####[#2#%###$$#>#9####?#9#'###%2$*#$###$+$&#####$=#*#$####`$*#$###$+###'####'#(#%####}#.#$####?$(#&###$)#;#.###$[#>#,####`#|#0####}#6#)###$;#|#0####}$)#%###$*#,#####${$'#'###$(#&#+####:#}#(###$&#(#&####0$##+###$$#>#)###%)$%#)###$&#4#'###${$##+###$$$+#####$,#$#.###%*#'#*###%|###(####,#_#3####`#2#####%,#)#&###$~$'#'###$(###5###$6#'#1####1#{#'###&8$'#'###$(#3#'####7#1#%####6$*#$###$+###1###%##+#%###%{#<#2###$`$$#%###$~$&#(###$'#'#%###$0$'#'###$(#&#[####)$)#%###$*#$#####%<#[#6####]#?#'###$#$&#(###$'#&#'###$(#6#1###'1$)#%###$*#$#)####>$*#$###$+###5###':#(#(###'0#8#?####9#)#+####=#$#+####^#4#.###$@$)#%###$*#$#+####[$##+###$$#*#%###%)#'#'####3$)#%###$*#%#'###+'#.#.####6$*#$###$+###1###)@$$#*###$%$'#'###$(#8#'###%8$##$###&'#7#.###'}#$#<####{#1#%###%`#1#%###%4$&#(###$'#'#1####*#4#8###$'#'#)###%[#]#5####^#4#'###)*$*#$###$+#)#%###$%$*#$###$+#%#.###'7#'#+###*@$'#'###$(#,#'###%>#|#,###({$(#&###$)#%#'###1$$*#$###$+###'###%]#0#6###.<$)#%###$*#$#.###)~#8#?####9$%#)###$&#?#%###*.#_#&###*]#>#$###&$$$#*###$%#'#%###$|#3#_####4#<#####&2#*#'###%7#8#7###*=#_#*####{#1#9###'_$$#&###5{$'#'###$(###'###&|$(#&###$)###5###%>$(#&###$)#%#.###(~#6#*####`#2#:###4_#)#,###$%#)#)####_$&#(###$'#'#####7>#~#$###)5$(#&###$)#%#)###4($$#)###1(#$#$###.,#>#9####?#;#%###1?$&#'###(1$'#&###98#0#%###).#}#.####~#,#'###74#&#$####1#{#$###'*#2#%###+1#3#%###+:#.#&###'{$'#'###$(#&#'###,:#&#3###4.$(#&###$)#$#)###74$(#&###$)#0#5###84#6#)###={#_#,###1{$)#%###$*#2#+###2?#|#(###06#_#0###)+#^#$##$#>#7#@####8#;#%###*)$&#(###$'#'#%##$*##]#'###)_#@#2##$01#9#>####:#8#%###&%#9#>####:#=#####1{#+#$###7[#+$#$###,####$###$###$$###$###%$###$###&####$#@#####;|#+#%###1{#.#}####0#@#'###+_$%#$###9_#]#.###9:#=#&##$14$*#$###$+###'##'{7#?#8####@#7#+###'>#[#*##%~.$$#&###%9#(#(###6}#5#0###.'#<#2###|9#~#*##0&>#^#+##%01#2#(##&+9#*#5###3(#1#$##6}+#$#(#$$4;$&#%#&7(1#=#1#)62]#&#&".toList
def d239:List d1:=
  N5.d86 d238.n0 2070 "$$#~#|#`#^#]#@#?#>#<#;#:#9#8#7#6#5#4#4#3#2#2#1#0#0#.#.#,#,#+#+#+#*#*#*#)#)#)#(#(#(#(#'#'#'#'#'#'#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#$".toList
def row046:d3:= {
  height:= d238,
  goods:= d237,
  layers:= d239
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d236:d99 row046 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d35:
    ∀ n j:ℕ,1 ≤ 46 ∧ 46 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 46 ≤ p ∧ p ∣ Nat.choose n 46 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d236 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d242:d5:= { i:= 47,r:= 15,s:= 32,n0Power10:= 19 }
def d241:List d4:=
  N5.d85 [447540556292495446098978549907058795398206886631708827972884374341235949997533299282936348373060198429395560819337836885243144889270017742299,13969863171221181657094855074195517118484833241982637353046033497676789714101265077278569731088377762181207802935329244631508471534190098763,19819789890762923150156419319436687313012845457325393325072768888819014922030723974849670321730607341869236216950869354530477922054101349497] 0 "###%;$%#*###$&$'#(###$($'#(###$($##,###$$$+#$###$,#}#0####~$)#&###$*$+#$###$,$##,###$$$+#$###$,$'#(###$($##,###$$$+#$###$,$##,###$$$+#$###$,$'#(###$($'#(###$(#}#0####~$'#(###$($)#&###$*$+#$###$,$'#(###$($'#(###$($##,###$$$+#$###$,#_#4####`$'#(###$($+#$###$,$'#(###$($)#&###$*#<#<####=$+#$###$,#}#0####~$)#&###$*$+#$###$,$)#&###$*$%#*###$&$)#&###$*$'#(###$($%#*###$&$)#&###$*#}#0####~$'#(###$($+#$###$,#}#0####~$##,###$$$+#$###$,$'#(###$($)#&###$*#`#$####~#(#(####.#_#4####`#>#$###$<#[#$####_$*#%###$+#3#&####;$##,###$$$'#(###$(#^#(###$[$$#+###$%$##$###$($+#$###$,$'#(###$($)#&###$*#.#(####3$%#*###$&#;#$###$$#2#2###$;#`#3####{$'#(###$(#1#0###%$$*#%###$+$)#&###$*#'#(####0#+#'####:$##,###$$$)#&###$*#7#*####:#?#9####@#9#(###%1$+#$###$,$&#$###$0$%#*###$&$'#(###$(#+#(####0#)#%####}#0#$####?$)#&###$*#;#0###$1$*#%###$+$##,###$$#6#*###$:#}#0####~$)#&###$*#,#$###$.$(#'###$)#>#$####`###8####.#~#(###$&#)#&####0$$#+###$%#>#*###%'$'#(###$(#1#(###$`$$#+###$%$+#$###$,#$#0###(&#$#(####,#`#3####{#2#$###%+#*#&####]#6#%###$'$+#$###$,###6####5$)#&###$*#%#(####(#|#'###&8$(#'###$)#3#(####6#2#%####6$+#$###$,###2###$~#,#%###%0#1#$####;#=#2####^#5#>####`$+#$###$,###(####|$'#(###$(#'#&###$;#'#+####~$*#%###$+#$#$###%`#8#@####9#^#(####}$(#'###$)#&#(####3$%#*###$&#(#$###&~$&#%###$`$+#$###$,###6###'.$'#(###$(#'#$####.#'#&###&)#9#?####:#)#,####<#%#+####^#5#.###$@$*#%###$+#$#,####@$$#+###$%#*#&###%(#(#'####3$*#%###$+#8#(####`#;#8###*+#0#.####6$+#$###$,###2###&]#{#2####|#1#*###%#$%#*###$&$'#(###$(#8#(###%7$$#$###&'#8#.###&:$*#%###$+#%#6####)#%#<####{#2#%###%`#2#%###%4$'#(###$(#'#2###'$#^#5####_#4#(###))$+#$###$,#)#&###$$$+#$###$,#%#0###),#3#1###(}$(#'###$)#,#(###%=#}#,###&>#$#$###%+$)#&###$*#%#(###%>#@#'###,)$%#*###$&#1#4###&&#1#6###,*#{#2####|#&#$####0#$#1####<#<#,###*[#9#?####:#>#*####]#2#)###&2#^#5####_###,###&2#`#&###.^#9#*###%~#4#_####5#^#$###(^#9#7###+9#2#9###'_$%#&###5{$(#'###$)###(###$9#&#)###%2$)#&###$*###6###%=$)#&###$*#%#0###(}#7#*####`#>#:####?#9#2###%$#8#.###1%#`#'###$%#*#,###$%#*#)####_$'#(###$(#'#$###,_#?#4####~#.#(###*_$##$###(7#3#.####8$+#$###$,#5#(###47$%#)###1(#%#$###.,#?#9####@#;#&###1>$'#'###(1$(#&###98#1#%###).#~#.###$##,#(###73#'#$####1#|#$###18#4#%###26$(#'###$)#&#(###,9#'#3###|_$)#&###$*#0#6##$*.$##,###$$#+#(###0`$*#%###$+#2#,###2>#}#(###06#`#0##$){#8#@####9#;#&###*(#|#(##$+'#^#'##$7)#:#>####;#8#&###&*#+#$###20#,#$###7[#,$#$###.####$###$###$$###$###%####$#[#####;|#,#%###1{#0#}####1#@#(###+^$&#$###9_#^#.###9:#>#&##$16$)#&###$*###(##'{6#@#8####[#7#,###'=#]#*##%~.$%#&###%9#)#(###[%#=#2##1$+#_#+##%01#3#(##&+9#+#5###3(#2#$##6}+#%#(#'89|#>#1".toList
def d243:List d1:=
  N5.d86 d242.n0 2162 "#|#`#^#[#?#=#;#:#9#7#6#5#4#3#2#1#0#0#.#,#,#+#+#*#*#)#)#(#(#(#(#'#'#'#'#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#$#$#$".toList
def row047:d3:= {
  height:= d242,
  goods:= d241,
  layers:= d243
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d240:d99 row047 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d36:
    ∀ n j:ℕ,1 ≤ 47 ∧ 47 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 47 ≤ p ∧ p ∣ Nat.choose n 47 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d240 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d246:d5:= { i:= 48,r:= 15,s:= 32,n0Power10:= 37 }
def d245:List d4:=
  N5.d85 [37145866172277122026215219642285880018051171590431832721749403070322583849795263840483716914963996469639831548005040461475181025809411472610817,37201745624962006752843599062582662086525110923399763271161587204313291008651668900792831193888349980688556379216781778453707059695548233005869] 0 "###%=$,#$###$.$'#)###$($'#)###$($.#####$0$.#####$0$%#+###$&$'#)###$($'#)###$($.#####$0$'#)###$(#_#5####`$.#####$0$.#####$0$'#)###$($.#####$0$.#####$0$%#+###$&$'#)###$($.#####$0$'#)###$($.#####$0$)#'###$*$.#####$0$.#####$0$+#%###$,$##.###$$$.#####$0$.#####$0#]#7####^$+#%###$,#}#1####~$)#'###$*$+#%###$,$)#'###$*$%#+###$&$)#'###$*$'#)###$($%#+###$&$)#'###$*$.#####$0$+#%###$,$'#)###$($)#'###$*$+#%###$,$.#####$0$'#)###$($)#'###$*$.#####$0$+#%###$,#$#'###$9#|#$###$?$)#'###$*$+#%###$,#%#)###$:$+#%###$,#2#1###$8$)#'###$*$'#)###$(#,######@$&#*###$'#7#%###%;#{#3####|$(#####&($+#%###$,#$#'####5#%#'###$$#,#'####:$$#,###$%$'#'###$@#@#9####[#9#)###%2$*#&###$+$&#%###$;#,#$####`$,#$###$.########%#*#%###%%$+#%###$,#)######`$+#%###$,$##.###$$#6#+###%0$$#,###$%#0#####%+$)#'###$*#&#.####,#$#8####.$##(###$&#*#&####0$%#+###$&#5#+###%'$'#)###$(#4#)###$_$%#+###$&$+#%###$,#9#####$$#)#%####7#{#3####|#2#'###%2#1#$####?$*#&###$+#%#)###$2#_#5####`$,#####$3$,#$###$.#&#7####?#1#'####?#}#1####~#0#####$?#+#$###$)$)#'###$*$.#####$0#_#5####`#(######~$'#)###$($%#+###$&#$#'####(#*#,####|#2#$###%.$,#$###$.###)####{$(#(###$)#'#####$,#6#'###('#^#6####_#^#)####|$)#'###$*#&#)###$&#8#1###':#`#(###%5#.#$###%($'#)###$(#%#+###$?$##(###'0#:#?####;#)#.####;#&#+####^#6#.####~#0#+####9$##.###$$#,#)###$($%#+###$&#+#'###%7$+#%###$,#6#)####_#[#8####]#0#'###){$,#$###$.#(#3####<#=#*###&(#|#2####}#%#+###$~$&#*###$'#)#)####3$%#+###$&#*#%###+^#$#%####*$&#(###$*#&#<####{#3#%###%`#3#%###%4$(#(###$)#'#3###'##_#5####`#4#)###)($,#$###$.###'###$%$*#&###$+#%#1###'5#)#+####|#2#;####`#4#1###)$$&#*###$'#,#)###%<#~#,###&>#%#$####4#`#'###$,#$#`####:$*#&###$+#%#####0^$&#*###$'#[#5###1,#|#2####}#&#%####.#%#1####+$+#%###$,#$#1####3#%#%###)9#:#?####;$.#####$0#=#%###%^#_#5####`###.###&8#?#.###*;$,#$###$.###%###$?#<#(###&$#5#_####6#<#%###%.#:#+###$$#,#'###%7#:#7###+9###9####@#9#$###''$&#&###&=#@#5###$=$&#*###$'#$#5###+$#,#$###%6$)#'###$*###)###$8#'#)####]#7#(###%]###7####9#@#.###%&$*#&###$+#%#####(|$&#*###$'$$#####+=#_#+###({#{#'###%}$(#(###$)#2#####,8$)#'###$*#&#%###*|$$#$###(7#4#.####}$*#&###$+#%#+###4&$&#)###.}###&####4#]#7####^#6#%###.0#=#<####>#;#'###1=$(#'###(+$(#(###$)#'#####&;#~#&###;($##.###$$#9#)###72#(#$####1#}#$###'*#4#%###+1#5#%###+:#1#&###'{$)#'###$*#&#)###,8#(#3###$6$'#'###30#]#&###&>#$#2###44$*#&###$+#0#####(*#|#.##$%%#{#,###1{$+#%###$,#2#####*'#1#(###$'#)#%####3#{#.###58#{#0###)+#`#$###_|###'###25$(#(###$)#'#####:>#]#%###;.$)#'###$*#&#####&6#4#9###%*#]#2###68#'#(###::#]#(###2$$'#$###20#.#$###7[#.$#$###0####$###$###$####$#|#####;[$+#%###$,#$#%###0^#1#}####2#@#)###+]$,#$###$.#4#9###8:#_#.###(^$##&###3[#?#&###(*#'#(###)[#.#$###=~#?#:####@#&#'###0[$,#$###$.###)###1]#?#*##'9|#&#]###((#^#*###*7#.#.##$@##+#1###}~$(#(###$)#&#+###$=$&#&###97#7#0###2>#.#(###^~$$#*###'####@##&3;$'#)###$(#&#+###(:$)#'###$*###)##$*,#4#(##'{@#`#4####{#(#'##$*9#=#%###$]#`#+##%01#4#(##$'(#(#*##%'4#,#5##';]#5#_####6#2#'##$.,#+#)#%?}6#|#.#+==|#_#5####`#$#[".toList
def d247:List d1:=
  N5.d86 d246.n0 2256 "$*$)$'$&$%$##~#}#|#{#`#_#^#]#[#@#?#>#=#=#<#;#:#:#9#8#8#7#7#6#6#5#4#4#4#3#3#2#2#1#1#1#0#0#0#.#.#.#,#,#,#+#+#+#+#*#*#*#*#*#)#)#)#)#)#(#(#(#(#(#(#(#'#'#'#'#'#'#'#'#'#&#&#&#&#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%#%".toList
def row048:d3:= {
  height:= d246,
  goods:= d245,
  layers:= d247
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d244:d99 row048 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d37:
    ∀ n j:ℕ,1 ≤ 48 ∧ 48 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 48 ≤ p ∧ p ∣ Nat.choose n 48 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d244 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d250:d5:= { i:= 49,r:= 16,s:= 33,n0Power10:= 26 }
def d249:List d4:=
  N5.d85 [98919441616773975955811129907407298488070269945319970538018660376269040792004787607208138144549122598650871412337422748908407071730462751562605671] 0 "###%?$+#&###$,$'#*###$($'#*###$($.#$###$0$.#$###$0$%#,###$&$'#*###$($'#*###$($.#$###$0$'#*###$(#_#6####`$.#$###$0$.#$###$0$'#*###$($.#$###$0$.#$###$0$%#,###$&$'#*###$($.#$###$0$'#*###$($.#$###$0$)#(###$*$.#$###$0$.#$###$0$+#&###$,$##0###$$$.#$###$0$.#$###$0#]#8####^$+#&###$,#}#2####~$)#(###$*$+#&###$,$)#(###$*$%#,###$&$)#(###$*$'#*###$($%#,###$&$)#(###$*$.#$###$0$+#&###$,$'#*###$($)#(###$*$+#&###$,$.#$###$0$'#*###$($)#(###$*$.#$###$0$+#&###$,$)#(###$*$+#&###$,#3#(####9$%#,###$&#.#*####3#&#&####.$'#*###$(#)#(####[#>#<####?$)#(###$*#8#2####;$.#$###$0$'#*###$($)#(###$*#.#*####1$'#*###$(#;#&####~#4#2####8#]#%###$$#~#1###$#$.#$###$0#)#$###$($.#$###$0$'#*###$(#^#$####}#$#'####:$%#,###$&$)#(###$*$.#$###$0#9#*###%.$.#$###$0#?#&###$:$.#$###$0$'#(###$_#2#$####?$+#&###$,#;#2###$.$,#%###$.$##0###$$#0#,###$8$##0###$$$.#$###$0#(#$###$'$*#'###$+#>#&####^#%#8####.$$#(###$&#+#&####0$&#+###$'#>#,###%%$)#(###$*#4#*###$^$&#+###$'$+#&###$,#9#$###$:#_#6####`#5#(###%1$.#$###$0#?#&###%1$+#&###$,#9#8####@#'#'###$;$+#&###$,$%#$###&;$*#'###$+#^#$####`#_#$###&+#0#%###%0#3#$####;#?#2####^#7#>####`$.#$###$0###*####}#{#+###%1$*#'###$+#6#_####7#{#$###&4#_#6####`#^#*####|#}#(###$8$'#*###$(#)#&###&|$,#%###$.#$#$####;$'#$###%}$(#)###$)#%#,###$4$)#(###$*#'#&####+#)#&####;#?#$###':#7#.####~#1#+####9$$#.###$%#6#*###$'$&#+###$'#*#(###%&#*#'####3$,#%###$.#8#*####^#=#8###*^$(#)###$)###4###&@#}#2####~#1#,###$}$'#*###$(#)#*####2$&#+###$'#*#&###%'$&#$###&'#:#.###&;$+#&###$,#%#8####'#'#<####{#4#%###%`#4#%###%4#?#(###$0###8###$'#*#)###%[#`#5####{#9#*####?#`#&###$'#*#'###'0$.#$###$0#)#(####~$.#$###$0#%#2###$&###(###&2$%#,###$&$'#$###)1$'#*###$(#9#8###%~$##,###&>#&#$####4#{#'###$,#%#`####@#:#,###&?#]#'###,)$'#*###$(#[#6###&$#3#6###,*#}#2####~#&#&####,#&#1####<#>#,###*[#;#?####<#>#$####@#4#)###&2#`#5####{###0###&0#|#&###*]#[#$###&$#;#*###%~#6#_####7#^#&###&.#.#'###.($'#*###$(#)#$###';$'#&###&=#[#5###2,$*#'###$+###*###$7#(#)####]#8#(###$:$+#&###$,###8###%;$+#&###$,#%#$###({#9#*####`#@#:####[#9#4###$~#:#.###1%#|#'###$%#,#,###$%#,#)###$&#+#'###.@#[#4####~#1#(###*_$%#$###(7#5#.####8$.#$###$0#5#*###19#}#2####~#.#$###$|$'#)###.}#$#&####4#^#7####_#6#&###..#(#<####.$$#,###%%#@#*####`#5#$###.($)#'###(+$)#(###$*#'#$###&:$##&###4`#3#%###).$$#.###$%#9#*###;_#5#%###+1#6#%###+:#2#&###'{$*#'###$+#&#*###,7#)#3###$0###3###2~$+#&###$,#$#$###%|#%#2###44$+#&###$,#0#$###()#}#.###3)#9#)###={$%#,###$&#+#*###1($&#+###$'#*#$###)|#2#(###)9$##(###06#|#0###)+#{#$##$#>#:#@####;#;#(###*&$)#(###$*#'#$###:=#^#%###;.$*#'###$+#&#$###%:#&#)####`#5#9###8?#(#(###^^#<#>####=#8#(###%~#<#>####=#=#&###?)#6#&###(4#0$#$###1########$#^#####;|#0#%###1{#2#}####3#@#*###,)#{#)###95#`#.###9:#@#&###(*#(#(##$*+$.#$###$0###*##'{4#]#8####^#7#0###';#_#*###*7#0#.##%'$#1#0###@0#+#(###6}#8#0###.'#?#2##';_$*#'###$+###*##$12#<#2##$72#_#(##'96#{#+##%01#5#(##&+9#.#5###3(#4#$##6}+#'#(#$$4;$)#%#&7(1#@#1#)62]#)#&##%,^#`#5####{#$#]".toList
def d251:List d1:=
  N5.d86 d250.n0 2352 "$&$$#~#}#{#_#^#]#@#?#>#<#;#:#9#8#7#7#6#5#4#4#3#2#2#1#0#0#.#.#,#,#,#+#+#+#*#*#*#)#)#)#(#(#(#(#(#'#'#'#'#'#'#&#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#%#%#%#%#$".toList
def row049:d3:= {
  height:= d250,
  goods:= d249,
  layers:= d251
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d248:d99 row049 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d38:
    ∀ n j:ℕ,1 ≤ 49 ∧ 49 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 49 ≤ p ∧ p ∣ Nat.choose n 49 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d248 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d254:d5:= { i:= 50,r:= 16,s:= 34,n0Power10:= 20 }
def d253:List d4:=
  N5.d85 [] 0 "###%[$0#$###$1$1#####$2$.#%###$0$'#+###$($'#+###$($.#%###$0$.#%###$0$'#+###$($+#'###$,$'#+###$($.#%###$0$1#####$2$+#'###$,$.#%###$0$1#####$2$+#'###$,$'#+###$($.#%###$0$1#####$2$+#'###$,$1#####$2#}#3####~$.#%###$0$+#'###$,$1#####$2$+#'###$,$.#%###$0#8#^####9$+#'###$,$1#####$2$.#%###$0$%#.###$&$.#%###$0$1#####$2$.#%###$0$'#+###$($.#%###$0$'#+###$($'#+###$($.#%###$0#{#5####|$##1###$$$.#%###$0$%#.###$&$1#####$2$.#%###$0$'#+###$($'#+###$($.#%###$0$'#+###$($+#'###$,$'#+###$(#9#%###%#$.#%###$0#8#3####:$0#$###$1###+####'#(#1####6$,#&###$.#2#%####]$(#*###$)#;#'####}#5#2####8#^#%###$$$##1###$$$(#%###&&$.#%###$0$)#)###$*#'#+####+#0#'####:$&#,###$'$'#####$>#0#9####7#_#+###%:$0#$###$1$&#'###$9#0#$###$'#+#.###$&#,#%####}#3#$####?$,#&###$.#;#3###$,$.#%###$0$##1###$$#6#.###$7$$#0###$%$.#%###$0#(#####$>#@#'###$?$*#(###$+#'#%####)$'#+###$(#5#.###%%$)#)###$*#1#+###$]$'#+###$($+#'###$,#9######~#+#%####7#_#3###&9#'#(####,#}#3####~#2#%###%(#.#&####]#9#%###$'$0#$###$1###9###$2#+#1####1$##'###&;$(#*###$)$.#%###$0#_#7####`###%###${#1#%###%0#4#$####;#@#2###$`$(#%###$~$*#(###$+#'#%###$*$+#'###$,#&######,#)#,###&<#`#6####{#^#+####`$+#'###$,#&#+###(2$)#%###$`$0#$###$1###9###'*$*#(###$+#'#'###&2#<#?####=#)#1####9#(#+####^#8#.####~#2#+####9$%#.###$&#6#+###$&$'#+###$(#*#)###%%#+#'####3$.#%###$0#%#####+##3#.####6$0#$###$1###5###&?#~#2###$##%#.###%5$+#'###$,$%#%###%}$'#$###&'#;#.###&:#&#%####*$(#(###$*#(#<####{#5#%###(.$*#(###$+#;#5###$*#+#)###%[#{#5####|#4#+###)&$0#$###$1#)######}#(#$###$&#,#(###$0#$#(###&1#+#+####|#4#;####`#6#1###(}$+#'###$,#,#+###),#'#$####4#|#'###$,#&#`####:$,#&###$.#%#%###0[$(#*###$)#1#7###&##4#6###,*#~#2###$##&#'####_#|#,###*[#<#?####=$.#%###$0#7#'###%2###$####4#{#5####|###1###0%#]#$###&$#<#*###%~#7#_####8#<#'###(@#<#7###+9#5#9###=5#)#)####]#9#(###$:$,#&###$.###9###%:$,#&###$.#%#%###(`#:#*####~#2#&###3>#}#'###$%#.#,###%($&#'###.@#]#4###+^$&#$###(7#6#.####8$0#$###$1#5#+###44$(#)###.}#%#&####4#_#7####`#6#'###.)#]#9####^#;#)###1;$*#'###,~$$#&###4`#4#%###).$%#.###$&#,#+###70#*#$####1$##$###18#7#%###26$+#'###$,#&#+###,6#*#3###4.$,#&###$.#$#%###70$,#&###$.#)#%###((#~#.##$%%#}#,###1{$.#%###$0#2#%###*%#3#(###)9$$#(###6>#|#$###_|#%#'###([#;#@####<#;#####*%$##(##$+'#{#'###&]#'#)####`#6#9###%*#_#2##$01#=#>####>#8#####&'#0#$###`%#1$#####2#_#####;|#1#%###1{#3#}####4#@#+###+@$)#$##$'4#[#&###(*#)#(##$*+$0#$###$1###+##'{3#4#8###(4#`#*###*7#1#.##%[]$(#&###%9#,#(###[%#@#2##'5($)#)###$*#&#.##2&[#0#5###3(#5#$##6}+#(#(#$$4;$*#%#&7(1#[#1#)62]#*#&".toList
def d255:List d1:=
  N5.d86 d254.n0 2450 "$##|#`#^#[#?#>#<#;#9#8#7#6#5#4#3#2#1#1#0#.#.#,#+#+#*#*#*#)#)#)#(#(#(#'#'#'#'#&#&#&#&#&#&#&#%#%#%#%#%#%#%#%#%#%#$".toList
def row050:d3:= {
  height:= d254,
  goods:= d253,
  layers:= d255
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d252:d99 row050 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d39:
    ∀ n j:ℕ,1 ≤ 50 ∧ 50 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 50 ≤ p ∧ p ∣ Nat.choose n 50 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d252 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d258:d5:= { i:= 51,r:= 16,s:= 35,n0Power10:= 17 }
def d257:List d4:=
  N5.d85 [] 0 "###%^$1#$###$2$.#&###$0$.#&###$0$'#,###$($'#,###$($.#&###$0$.#&###$0$'#,###$($+#(###$,$'#,###$($.#&###$0$1#$###$2$+#(###$,$.#&###$0$1#$###$2$+#(###$,$'#,###$($.#&###$0$1#$###$2$+#(###$,$1#$###$2#}#4####~$.#&###$0$+#(###$,$1#$###$2$+#(###$,$.#&###$0#8#_####9$+#(###$,$1#$###$2$.#&###$0$%#0###$&$.#&###$0$1#$###$2$.#&###$0$'#,###$($.#&###$0$'#,###$($'#,###$($.#&###$0#{#6####|$##2###$$$.#&###$0$%#0###$&$1#$###$2$.#&###$0$'#,###$($'#,###$($.#&###$0$'#,###$($+#(###$,$'#,###$($.#&###$0#]#:####^$)#*###$*#8#4###$~$$#1###$%$1#$###$2$.#&###$0#7#(####|#6#2###$;#~#3###$#$.#&###$0#)#&###$[$0#%###$1$)#*###$*#'#,####*#1#'####:$'#,###$(#+#$####1$'#,###$($##2###$$#9#,###%+$1#$###$2#?#(###$*#=#*###$*#)#$####,$&#.###$'#,#&####|#4#$####?$.#&###$0#;#4###$+$0#%###$1$##2###$$#0#0###$6$%#0###$&$'#&###%2$,#'###$.#>#(###%'$.#&###$0#;#(###%)$+#(###$,#(#,###%+$.#&###$0$*#&###$;#,#%###'$#(#(###&2#0#&####]#:#%###$'$1#$###$2###:###$1$$#1###$%#0#&###%]$,#'###$.$.#&###$0#_#8####`###&###')#5#$###%6#0#%###$~$$#(###&{$'#,###$(#$#(###%[#<#@####=#5#,####8#*#)####1$,#'###$.#&#,####.$)#*###$*#(#(###(@$1#$###$2###:###+@#=#?####>#)#2####8#)#+####^#9#.####~#3#+####[$0#%###$1#$#$####<$(#+###$)#*#*###%4$0#%###$1#8#$###*~#4#.####6#{#$###($$##2###$$#1#0###%[#'#(####<$(#+###$)#*#(###%%$(#$###)>$0#%###$1#+#:###)+$+#(###$,#'#6###'%#]#:####^#4#,###)%#}#$###$&#.#(###$*$1#$###$2#%#4###$$#%#(###('#7#1###(}$,#'###$.#,#,###%9$%#,###({$.#&###$0#%#&###%:#_#'###,)$)#*###$*#1#8###1)$##2###$$#&#(####*#(#1####<#@#,###*[#=#?####>$(#&###&<#$#$####4#|#5####}###2###&,#~#&###2]#8#_####9#^#(###(?#=#7###+9#6#9###'_$)#&###5{$,#'###$.###$###$5#*#)####]#:#(###$:$.#&###$0###:###%9$.#&###$0#%#&###(_#;#*####`#]#:####^#9#6###2~#~#'###$%#0#,###$%#0#)####_$+#(###$,#'#&###,@#^#4###+^$'#$###)5$.#&###$0#%#0###4#$)#)###.}#&#&###$*#)#$###.1#@#<####[#;#*###1:$+#'###(1$,#&###'=$%#&###;($&#.###$'#,#,###7.#+#$####1$$#$###>~$,#'###$.#&#,###,5#+#3###|_$.#&###$0#0#&###('$##.##$%)#`#&###1]$0#%###$1#$#&###*$#4#(###7##~#0##$$(#&#'###([#<#@####=#;#$##$4(#|#'###&]#(#)####`#7#9##$60#1#$###20#2#$###7[#2$#####3#_#$###;{#2#%###1{#4#}####5#@#,###+?$*#$##$'4#]#&###(*#*#(##$*.$.#&###$0###,##($[#{#*##%~.$)#&##73>#1#5#(#{.#]#1".toList
def d259:List d1:=
  N5.d86 d258.n0 2550 "#{#_#[#?#=#;#:#8#7#5#4#3#2#1#0#.#,#,#+#*#*#)#)#)#(#(#'#'#'#'#&#&#&#&#&#%#%#%#%#%#%#%#%#$#$#$".toList
def row051:d3:= {
  height:= d258,
  goods:= d257,
  layers:= d259
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d256:d99 row051 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d40:
    ∀ n j:ℕ,1 ≤ 51 ∧ 51 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 51 ≤ p ∧ p ∣ Nat.choose n 51 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d256 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d262:d5:= { i:= 52,r:= 17,s:= 35,n0Power10:= 14 }
def d261:List d4:=
  N5.d85 [] 0 "###%`$0#&###$1$.#'###$0$.#'###$0$3#####$4$'#.###$($)#+###$*$3#####$4$1#%###$2$3#####$4$1#%###$2$3#####$4$1#%###$2$.#'###$0$3#####$4$)#+###$*$3#####$4$.#'###$0$1#%###$2$+#)###$,$1#%###$2#}#5####~$.#'###$0$+#)###$,$1#%###$2$+#)###$,$.#'###$0#8#`####9$+#)###$,$1#%###$2$.#'###$0$3#####$4$.#'###$0$1#%###$2$.#'###$0$3#####$4$##3###$$$3#####$4$1#%###$2$3#####$4$##3###$$$3#####$4$1#%###$2$+#)###$,$)#+###$*#}#5####~$'#.###$($3#####$4$##3###$$$+#)###$,$'#.###$($.#'###$0#]#;####^$)#+###$*#}#5####~$3#####$4$1#%###$2#%######{$0#&###$1#+#%###%5$.#'###$0#=#'###%9#?#%###$.#'#(####4#~#'###$$#2#'####:$(#,###$)#~#%###$=#^#:####_#9#.###%,$0#&###$1$&#####$7#2#$####`$2#$###$3###'###$;$0#&###$1#;#####$*$1#%###$2$##3###$$#6#1###%*$(#,###$)#0#'###%'$.#'###$0#&#3####(#(#8###$2#$#&####0$)#+###$*#5#1###%*#=#$###%]$)#+###$*$+#)###$,#9#%####|#.#%###'6$*#&###'^$2#$###$3###;###(($.#'###$0#)#'####1#%#%####6$2#$###$3#######'(#6#$####;#]#2###&_$,#(###$.#'#'###$6#,#+####~#4#%###'&#=#@####>$3#####$4#]#%###)#$+#%###$`$2#$###$3###;###'($,#(###$.#'#)###&0#>#?####?#)#3####7#*#+###%1$'#.###$(#,#####$$$)#+###$*#*#+###%##.#'####3$1#%###$2#6#%###*}$'#.###$(#?#%###'2$$#2###$%#%#1###$`$*#*###$+#)######.$)#+###$*#*#)###+?#(#%####*$,#(###$.#'#?####^#7#%###%`#7#%###%4$,#(###$.#'#7###&{#}#5####~#4#.###)$#~#$###%1$0#&###$1###5###)'#8#1###)'$'#.###$(#,#####%8$&#,###&>#)#$###%+$0#&###$1#%#'###.[###1####}$*#*###$+#1#9###%}#6#6###,*$$#2###$%#&#)####)#)#1####<#[#,###*[#>#?####?#>#'###&;#%#$####4#}#5####~###3###3$#>#*###%~#9#_####:#<#)###(>#>#7###+9#7#9###'_$*#&###5{$.#'###$0###%###%*#;#(###(4$0#&###$1#%#'###(^#<#*####`#^#:####_#9#####5{$,#(###$.#'#'###78$(#$###;@$*#)###.}#'#&###$*#*#$###.,#_#9####`#;#+###19$,#'###,~$&#&###4`#6#%###).$'#.###$(#,#.###7,#,#$####1$%#$###18#9#%###26$.#'###$0#&#.###,4#,#3###|}$*#*###$+#0#'###(&$$#.##$4.$)#+###$*#*#'###)_#5#(###)9$&#(##%|(#}#'###'=#8#9##$28#?#>####@#8#%###52#3#$###7[#3$#####4#_#%###;`#3#%###$3###2###9=$+#$###9_#}#.###>[#+#(##$*.$0#&###$1###.##'{;#;#]####<#7#3###1##3#.##%[]$*#&###^;#]#2##1$+#~#+##%01#8#(##&+9#2#5##712#*#(".toList
def d263:List d1:=
  N5.d86 d262.n0 2652 "#`#]#?#=#;#9#7#5#4#2#1#0#.#,#+#+#*#)#)#(#(#'#'#'#&#&#&#&#%#%#%#%#%#%#%#$".toList
def row052:d3:= {
  height:= d262,
  goods:= d261,
  layers:= d263
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d260:d99 row052 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d41:
    ∀ n j:ℕ,1 ≤ 52 ∧ 52 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 52 ≤ p ∧ p ∣ Nat.choose n 52 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d260 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d266:d5:= { i:= 53,r:= 17,s:= 36,n0Power10:= 13 }
def d265:List d4:=
  N5.d85 [] 0 "###%|$3#$###$4$1#&###$2$'#0###$($3#$###$4$'#0###$($)#,###$*$3#$###$4$1#&###$2$3#$###$4$1#&###$2$3#$###$4$1#&###$2$.#(###$0$3#$###$4$)#,###$*$3#$###$4$.#(###$0$1#&###$2$+#*###$,$1#&###$2#}#6####~$.#(###$0$+#*###$,$1#&###$2$+#*###$,$.#(###$0#8#{####9$+#*###$,$1#&###$2$.#(###$0$3#$###$4$.#(###$0$1#&###$2$.#(###$0$3#$###$4$##4###$$$3#$###$4$1#&###$2$3#$###$4$##4###$$$3#$###$4$1#&###$2$+#*###$,$)#,###$*#}#6####~$'#0###$($3#$###$4$##4###$$$+#*###$,$'#0###$($.#(###$0#]#<####^$)#,###$*#}#6####~$3#$###$4$1#&###$2$3#$###$4$$#0###$4#8#2###$;$$#3###$%$.#(###$0#)#(###$?$2#%###$3$)#,###$*#8#$####?$)#,###$*$1#&###$2$'#0###$(#9#0###%)$3#$###$4$&#$###$($+#*###$,$1#&###$2#,#(####`#6#$####?$1#&###$2#6#$###$)$2#%###$3$##4###$$#6#2###$4$'#0###$($.#(###$0#(#&###$;#^#'###$?$.#(###$0$.#(###$0#5#2###$~$,#)###$.#(#$###$?$*#+###$+$+#*###$,#9#&####{#0#%###'$#*#(####,$$#3###$%#2#(###%%#2#&####]#<#%###$'$3#$###$4###<####.$1#&###$2$%#(###&7$0#'###$1#)#(####0#&#%####6$3#$###$4###$###''#7#$####;$%#2###$&#1#(####]#2#%###$~$.#(###$0#'#(###$5#.#+####~$2#%###$3#$#*###%?#>#@####?$3#$###$4#]#&####|$+#*###$,#(#*###&^$,#%###$`$3#$###$4###<###''$.#(###$0#3#*###&.#?#?####@#)#4####6#+#+####^#;#.####~#5#+####9$(#.###$)#6#$###$#$*#+###$+#*#,###%2$2#%###$3#6#&###*|$(#.###$)#?#&###'1$%#2###$&#%#2###$_$+#*###$,#)#$####,$*#+###$+#*#*###%#$*#$###)>$2#%###$3#+#<####{#8#%###(.$.#(###$0#'#8###'##_#:####`#4#0###)#$##$###$&#1#(###$*$3#$###$4#%#6####~#'#(###('#9#1###(}$0#'###$1#&#$###%7$'#,###&>#*#$###%+$1#&###$2#%#(###.@#$#1####}$+#*###$,#)#:###%|#7#6###,*$%#2###$&#&#*####(#*#1####<#]#,###*[#?#?####@$(#(###&:#&#$####4#~#5###$####4###&*$$#&###.^#?#*###%~#:#_####;#^#*###(=#?#7###+9#8#9###'_$+#&###5{$0#'###$1###&###&@$1#&###$2###<###%7$1#&###$2#%#(###(]#=#*####`#9#:###4_#2#,###$%#2#)####_$.#(###$0#'#(###77$)#$###)##$#$####5$1#&###$2#%#2###3}$+#)###.}#(#&###$*#+#$###.,#`#9####{#;#,###18$.#'###,~$'#&###;($(#.###$)#,#0###7+#.#$####1$&#$###18#:#%###26$)#'###.?#.#3###|}$+#*###$,#0#(##$8;###&####@$*#+###$+#*#(###)^#6#(###)9$'#(##$1;#(#'###([#>#@####?#;#&##$4&#~#'###&]#*#)####`#9#9##$60#3#$###20#4#$##$($#4#%###;$$,#$###9_#~#.###9:#_#&###(*#,#(##)(*#<#]####=#7#4###'7#}#*##&]`#^#2##6:&#3#5###3(#8#$#(#8(#_#1".toList
def d267:List d1:=
  N5.d86 d266.n0 2756 "#]#?#<#:#7#6#4#2#1#0#.#,#+#*#)#)#(#(#'#'#&#&#&#&#%#%#%#%#%#%#$#$".toList
def row053:d3:= {
  height:= d266,
  goods:= d265,
  layers:= d267
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d264:d99 row053 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d42:
    ∀ n j:ℕ,1 ≤ 53 ∧ 53 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 53 ≤ p ∧ p ∣ Nat.choose n 53 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d264 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d270:d5:= { i:= 54,r:= 17,s:= 37,n0Power10:= 18 }
def d269:List d4:=
  N5.d85 [] 0 "###%~$4#$###$5$5#####$6$.#)###$0$3#%###$4$5#####$6$1#'###$2$5#####$6$+#+###$,$5#####$6$1#'###$2$.#)###$0$5#####$6$5#####$6$+#+###$,$5#####$6$5#####$6$.#)###$0$5#####$6$1#'###$2$5#####$6$'#1###$($3#%###$4$1#'###$2$3#%###$4$)#.###$*$5#####$6$3#%###$4$5#####$6$)#.###$*$3#%###$4$5#####$6#_#;####`$5#####$6$5#####$6$5#####$6$.#)###$0$5#####$6$5#####$6$3#%###$4$1#'###$2$5#####$6#}#7####~$'#1###$($3#%###$4$##5###$$$+#+###$,$5#####$6$.#)###$0$)#.###$*$5#####$6$3#%###$4$5#####$6$1#'###$2$5#####$6$'#%###$6$%#3###$&#[#)###%~$3#%###$4$)#.###$*#8######>$*#,###$+$'#####$:#{#9####|#9#1###%($4#$###$5#?#%###$5#4#$####`$4#$###$5#,#)####_#7#$####?$2#&###$3#6#%###$($3#%###$4$##5###$$#6#####$3$(#0###$)$'#)###%`$1#'###$2#.#5####2$0#(###$1$.#)###$0#5#####$}$.#)###$0#4#####$>$+#+###$,$+#+###$,#9#'####`#1#%###$'#1#*###%|#+#(####5$##&###%|#3#&####]#=#%###$'$4#$###$5###=###$:$'#'###&8$1#'###$2#3#)####@#&#$####>#@#?####[###%###$]#5#%###$3#%#,####|#8#$###%6$,#%###$~$0#(###$1#'#)###$&#<#'###$'#?#@####@#{#'###&9#?#@####@$3#%###$4#6#'###*^$4#$###$5#######'2$)#(###'0#@#?####[#)#5####5#,#+####^#<#.####~#6#+####9$)#.###$*#6######~$+#+###$,#*#.###%1$3#%###$4#6#####*{$)#.###$*#?#####'0$&#2###$'#%#3###$^$,#*###$.#)######+$+#+###$,#*#+###$~$+#$###)>$3#%###$4#+#=###&@#9#%###%4$0#(###$1#'#####&_$##5###$$$######(~$4#$###$5###'###$|#4#(###$0#(#(###&1#1#+####|#8#;####`#:#1###(}$1#'###$2#,#%###%6$(#,###'&$$#'###$,#*#`####:$2#&###$3#%#)###,1###@###$3#%#1####}$,#*###$.#1#####',#&#$###*_$&#2###$'$+#+###$,#8#####*?$2#&###$3#?#####%6#'#$####4$##5###$$###5###%4#+#<####3$,#*###$.#)#.###1{#;#_####<#<#+###(<#@#7###+9#9#9###'_$,#&###8;#.#)####]#=#(###$:$2#&###$3###=###%6$2#&###$3#%#)###([#>#*####`#`#:####{#9#%###2{$1#'###$2#&######[#3#)####_$0#(###$1#'#)###,'###,####9#{#4###+^$*#$###)#$4#$###$5#5#####40$,#)###.}#)#&####4#}#7####~#6#%###.(#^#<####_#`#.####|#`#'###0:$0#'###,~$(#&###;($)#.###$*#,#1###7*$4#$###$5###%###&&#:#%###*]$3#%###$4#$#)###1;$1#'###$2#&#####,2#0#3###|_$2#&###$3#0#)###($$&#.##$%%$%#,###17#$#&####4$3#%###$4#$#####)}#7#(###)9$(#(###06$%#0###*^#>#[####?#8#)###]<#)#'###([#?#@####@#;#'###)}$'#(###`{#7#%###1+$##'###&]#+#)####`#:#9##$:_#?#4###+[#5#$###7[#5$#####6#_#'###}?#7#}####8#@#####+<$.#$###9_$##.###9:#`#&###(*#.#(###_?#{#9####|#&#####0;$4#$###$5###1###3%###'##$.|#_#&###~9##$%##%,$#,#]###((#~#*###*7#5#.##%[]$,#&###^;#_#2##$$'#;#0##&)|###)###+'$.#)###$0#&#3##%?5#9#.##*(>#:#(##&&|#:#4###'<#4#5###3(#9#$##6}+#,#(#'89|#`#1".toList
def d271:List d1:=
  N5.d86 d270.n0 2862 "#~#{#_#]#@#>#<#:#9#7#6#5#4#3#2#1#0#.#,#,#+#+#*#*#)#)#(#(#(#'#'#'#'#&#&#&#&#&#%#%#%#%#%#%#%#%#%#$#$".toList
def row054:d3:= {
  height:= d270,
  goods:= d269,
  layers:= d271
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d268:d99 row054 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d43:
    ∀ n j:ℕ,1 ≤ 54 ∧ 54 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 54 ≤ p ∧ p ∣ Nat.choose n 54 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d268 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d274:d5:= { i:= 55,r:= 18,s:= 37,n0Power10:= 15 }
def d273:List d4:=
  N5.d85 [] 0 "###&$$3#&###$4$5#$###$6$.#*###$0$3#&###$4$5#$###$6$1#(###$2$5#$###$6$+#,###$,$5#$###$6$1#(###$2$.#*###$0$5#$###$6$5#$###$6$+#,###$,$5#$###$6$5#$###$6$.#*###$0$5#$###$6$1#(###$2$5#$###$6$'#2###$($3#&###$4$1#(###$2$3#&###$4$)#0###$*$5#$###$6$3#&###$4$5#$###$6$)#0###$*$3#&###$4$5#$###$6#_#<####`$5#$###$6$5#$###$6$5#$###$6$.#*###$0$5#$###$6$5#$###$6$3#&###$4$1#(###$2$5#$###$6#}#8####~$'#2###$($3#&###$4$##6###$$$+#,###$,$5#$###$6$.#*###$0$)#0###$*$5#$###$6$3#&###$4$5#$###$6$1#(###$2$5#$###$6$3#&###$4$'#2###$($.#*###$0#)#$###%|$1#(###$2#8#$###$##`#;####{$5#$###$6#8#6###&($5#$###$6$3#&###$4$(#$###&(#8#$####?#[#&####}#8#%###$5#$#$####($4#%###$5$##6###$$#6#$###$2$)#0###$*$.#*###$0#(#(####}$2#'###$3#&#$####=#$#8####.$1#(###$2$.#*###$0#5#$###${$1#(###$2#(#$###$=$,#+###$.$+#,###$,#9#(####_#2#%###'$$1#(###$2#2#$###%##4#&####]#>#%###$'$5#$###$6###>####+$3#&###$4$%#*###&8$.#*###$0$.#*###$0#_#<####`###&###$[#6#%###$3#&#,###%1#=#>####`$5#$###$6###2####?$1#(###$2#'#*###$%$2#'###$3$*#(###&@$##6###$$$3#&###$4#]#(####`$.#*###$0#(#,###&[$0#%###$`$5#$###$6###$###'%$1#(###$2#3#$###&+#[#?####]#)#6####4#.#+####^#=#.####~#7#+####9$*#.###$+#,#$####}$,#+###$.#*#0###$|$2#'###$3#}#2###$&#^#8###*+$*#.###$+#?#$###'.$'#2###$(#1#4###%0$2#'###$3$%#$###%^$,#$###)>$4#%###$5#%#>###)'$1#(###$2#'#$###&^$$#5###$%$##$###(}$5#$###$6#)#(####^#.#$###$&#3#(###$0#)#(###&1#2#+####|#9#;####`#;#1###(}$2#'###$3#,#&###%5$)#,###&>#,#$###%+$3#&###$4#%#*###%6#}#'###,)$.#*###$0#1#$###%`#9#6###$2#'#$###*_$'#2###$(#&#,####0#$#%###+)#[#?####]$(#*###&8#(#$####4$$#5###$%###6###%3#,#<####[#?#&###.^#[#*###%~#<#_####=#^#,###3(#:#9###'_$.#&###8;#0#)####]#>#(###(4$3#&###$4#%#*###(@#?#*####~#7#&###%<#@#.###1%$2#'###$3#&#$###$^$+#'###.*#$#,####9#|#4####~#7#(###*_$+#$###(7$*#.###$+$*#&###?~#*#&###$*#.#$###.,#|#9####}#`#0###;5$)#&###4`#9#%###).$*#.###$+#,#2###7)$5#$###$6###&###._$4#%###$5#$#*###1:$2#'###$3#&#$###,1#1#3###4.$3#&###$4#$#$###7)$3#&###$4#)#*###(#$'#.##$%%$+#,###$,#+#$###0=$4#%###$5#2#$###)|#8#(###)9$)#(##$1;#*#'##$:9$$#'###&]#,#)####`#;#9##$60#5#$###'9#@#4###+[#6#$###)4###)###}<#6#%###$3#&#2###9=$0#$##$'4#{#&###(*#0#(###_?#|#9####}#&#$###0<$3#&###$4###2##$=}#`#&###$&#3#*##$|`###%##$,2#9#8###1{#6#.##%[]$.#&###^;#`#2##$$'#<#0##)([#:#.##.[2#:#$##6}+#.#(#'89|#{#1".toList
def d275:List d1:=
  N5.d86 d274.n0 2970 "#|#_#]#?#=#;#9#7#6#4#3#2#1#0#.#,#+#+#*#)#)#(#(#(#'#'#'#&#&#&#&#%#%#%#%#%#%#%#%".toList
def row055:d3:= {
  height:= d274,
  goods:= d273,
  layers:= d275
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d272:d99 row055 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d44:
    ∀ n j:ℕ,1 ≤ 55 ∧ 55 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 55 ≤ p ∧ p ∣ Nat.choose n 55 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d272 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d278:d5:= { i:= 56,r:= 18,s:= 38,n0Power10:= 13 }
def d277:List d4:=
  N5.d85 [] 0 "###&&$6#$###$7$5#%###$6$7#####$8$5#%###$6$5#%###$6$3#'###$4$7#####$8$3#'###$4$7#####$8$5#%###$6$3#'###$4$7#####$8$3#'###$4$1#)###$2$3#'###$4$7#####$8$3#'###$4$1#)###$2$.#+###$0$5#%###$6$.#+###$0$3#'###$4$7#####$8$.#+###$0$5#%###$6$3#'###$4$7#####$8$5#%###$6$5#%###$6$%#5###$&$7#####$8$5#%###$6$5#%###$6$+#.###$,$5#%###$6$1#)###$2$3#'###$4$1#)###$2$+#.###$,$5#%###$6$5#%###$6$)#1###$*$+#.###$,$5#%###$6$.#+###$0$.#+###$0$7#####$8$5#%###$6$3#'###$4$5#%###$6$7#####$8$.#+###$0$3#'###$4$'#3###$($7#####$8$5#%###$6$3#'###$4#7#####$,#%#'####:$,#,###$.$'#%###$8#}#9####~#9#3###%($4#&###$5#?#'###%,$6#$###$7#,#+###${$5#%###$6#)#%####8#%#$####($5#%###$6$##7###$$#0#%###%)$)#1###$*#<#####%##{#'###$5#%#8####.$2#(###$3$.#+###$0#*#%###${$1#)###$2#(#%###$<$.#+###$0$+#.###$,#9#)###(&#$#3####*$0#&###%|#5#&####]#?#%###$'$6#$###$7###?####&###]###$'$)#1###$*#0#%###%=$3#'###$4#^#+###&{#7#%###$3#'#,####|$6#$###$7###[###&$$&#+###%=#2#+####]#[#@####]#?#####&7#[#@####]$3#'###$4#6######^###)###(&$1#%###$`$0#$###(8$2#(###$3#'#%###(*#>#.####~$.#+###$0#@#%###$4$.#+###$0#*#1###${$3#'###$4#{#3###+@$6#$###$7###;###&9$(#2###$)#%#5###$[$'#*###$7###+####1$)#'###,[$2#(###$3#'######?#;#%###%`#;#%###%4#{#(###(0#|#:####}$##%###(|$&#$###%1$4#&###$5#%######{#*#(###('#<#1###)'$+#.###$,#&#'###%4$*#,###&>#.#$###%+$4#&###$5#%#+###.=#'#1####}$0#*###$1#1#%###1$$(#2###$)#1#.####>#`#,###*[#]#?####^$(#+###&7#)#$####4$%#5###$&#######%@$'#*###0*#]#*###%~#=#_####>#<#.###3'#;#9###'_$0#&###5{$3#'###$4#######$0#1#)####]#?#(###(4$4#&###$5#%#+###(?#@#*####`#<#:###6~#4#'###.*#%#,###,2$,#$###)8$4#%###5+$0#)###.}#+#&###$*#0#$###.,#}#9####~#`#####15$2#'###,~$*#&###4`#:#%###).$+#.###$,#,#3###76#$#$###0~$5#%###$6#$#####19$3#'###$4#&#####,0#2#3###|}$0#*###$1#0#+###'~$(#.##$4.$.#+###$0#*#%###)@#9#(###$7###.###(%$*#(###8.#@#[####[#8#+##%${#9#%###1+$%#'###'=#<#9##$28#^#>####_#8#####*7#[#4###4)#$#)###}<#7#%###;$$1#$###9_$%#.###9:#|#&###(*#1#(###_?#}#9####~#&#%###0;$4#&###$5###3###3##%#'##$.|#{#&###$&#4#*###}6#%$%##%,$#?#]####@#7#####'4$$#*###*7#7#.##.],#;#.##'_2$&#+##(8`#6#5".toList
def d279:List d1:=
  N5.d86 d278.n0 3080 "#_#[#>#<#:#8#6#4#3#1#0#.#,#+#*#*#)#(#(#(#'#'#&#&#&#&#%#%#%#%#%#%".toList
def row056:d3:= {
  height:= d278,
  goods:= d277,
  layers:= d279
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d276:d99 row056 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d45:
    ∀ n j:ℕ,1 ≤ 56 ∧ 56 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 56 ≤ p ∧ p ∣ Nat.choose n 56 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d276 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d282:d5:= { i:= 57,r:= 18,s:= 39,n0Power10:= 12 }
def d281:List d4:=
  N5.d85 [] 0 "###&($5#&###$6$5#&###$6$7#$###$8$5#&###$6$5#&###$6$3#(###$4$7#$###$8$3#(###$4$7#$###$8$5#&###$6$3#(###$4$7#$###$8$3#(###$4$1#*###$2$3#(###$4$7#$###$8$3#(###$4$1#*###$2$.#,###$0$5#&###$6$.#,###$0$3#(###$4$7#$###$8$.#,###$0$5#&###$6$3#(###$4$7#$###$8$5#&###$6$5#&###$6$%#6###$&$7#$###$8$5#&###$6$5#&###$6$+#0###$,$5#&###$6$1#*###$2$3#(###$4$1#*###$2$+#0###$,$5#&###$6$5#&###$6$)#2###$*$+#0###$,$5#&###$6$.#,###$0$.#,###$0$7#$###$8$5#&###$6$3#(###$4$5#&###$6$7#$###$8$.#,###$0$3#(###$4$'#4###$($7#$###$8$5#&###$6$3#(###$4$7#$###$8$'#4###$($.#,###$0$3#(###$4#[#*###%.$7#$###$8#?#(###$$$1#*###$2$1#*###$2#,#,####[#:#$###$'#4#%####9#~#%###$5#&#$####($6#%###$7$##8###$$#6#&###$0$+#0###$,#.#$###'+#&#8####.$3#(###$4$.#,###$0#*#&###$`$2#)###$3#(#&###%%$5#&###$6$*#,###$5#4#%###'$#0#(####5$&#&###&?#@#%###$'$7#$###$8###@###$)$*#1###$+#0#&###%<$4#'###$5#&#,####=$7#$###$8###(###'##;#$###$4#'#>###&$$3#(###$4#'#,####*###5###%'$6#%###$7#$#0###%?$7#$###$8$.#,###$0$5#&###$6#(#0###)3#?#$###'~$3#(###$4#'#2###'&#1#+####^#?#.####~$0#+###$1#}#&###$3$0#+###$1#*#2###%,$6#%###$7#6#&###*^$,#.###$.#,#&###'+$)#2###$*#%#6###%;#.#(####<#{#+###&+$0#$###)>#.#%###$3#(#<###))$3#(###$4#'#&###&{#}#:####~$##&###)~#$#(###$*$7#$###$8#%#$####`#+#(###0%$4#'###$5#&#(###+.$5#&###$6#%#,###.<#(#1####}$1#*###$2#)#&###1#$)#2###$*#1#0####=#{#,###*[#^#?####_$(#,###&6#*#$####4$&#5###$'###$###%?$1#*###$2#)#$###1^#>#_####?#^#0###(9#^#7###+9#<#9###'_$1#&###5{$4#'###$5###$###&:###$####%$5#&###$6###@###%3$5#&###$6#%#,###;3#6#,###$%#6#)####_$3#(###$4#'#,###,$#&#,###,2$.#$###)##(#$####5$5#&###$6#%#&###3_$1#)###.}#,#&###$*#1#$###.1#{#<####|#`#$###14$3#'###,~$+#&###;($,#.###$.#,#4###7'$7#$###$8###(###.]$6#%###$7#$#$###18$.#'###,:#$#%###~+$4#'###$5#&#6###'@$)#.###07###6###@>$$#&###13#'#&####@#]#+###+$#:#(###$7#$#.###(%$+#(###8.#[#[####]#8#,###]9#,#'###([#]#@####^#;#*##$%[#:#%###1+$&#'###&]#0#)##$7)#7#$###'9#]#4###+[#8#$##$($#8#%###;$$2#$###9_$&#.###9:#}#&###~{#~#9###$##&#&###@##&#'##$.|#|#&###$&#5#*##&1<$%#*###*7#8#.##&;3#|#2##6:&#7#5###3(#<#$#(#8(#}#1".toList
def d283:List d1:=
  N5.d86 d282.n0 3192 "#]#>#<#9#7#5#3#1#0#.#,#+#*#)#)#(#'#'#'#&#&#&#%#%#%#%#%#%#$".toList
def row057:d3:= {
  height:= d282,
  goods:= d281,
  layers:= d283
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d280:d99 row057 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d46:
    ∀ n j:ℕ,1 ≤ 57 ∧ 57 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 57 ≤ p ∧ p ∣ Nat.choose n 57 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d280 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d286:d5:= { i:= 58,r:= 19,s:= 40,n0Power10:= 11 }
def d285:List d4:=
  N5.d85 [] 0 "###&*$4#(###$5$5#'###$6$7#%###$8$9#####$:$7#%###$8$3#)###$4$5#'###$6$7#%###$8$9#####$:$7#%###$8$.#.###$0$9#####$:$5#'###$6$7#%###$8$9#####$:$5#'###$6$7#%###$8$5#'###$6$9#####$:$5#'###$6$5#'###$6$'#5###$($.#.###$0$5#'###$6$.#.###$0$1#+###$2$3#)###$4$7#%###$8$5#'###$6$.#.###$0$5#'###$6$5#'###$6$5#'###$6$9#####$:$)#3###$*$5#'###$6$3#)###$4$1#+###$2$5#'###$6#}#;####~$9#####$:$7#%###$8$9#####$:$.#.###$0$.#.###$0$7#%###$8$5#'###$6$3#)###$4$5#'###$6$7#%###$8$9#####$:$7#%###$8$5#'###$6$3#)###$4#_#?####`$3#)###$4$7#%###$8$9#####$:$5#'###$6$##9###$$#8#5###%$$8#$###$9$&#)###$1#8#$###&(#;#$####?#_#&####}#;#%###$5$8#$###$9$'#5###$(#6#####%5$3#)###$4#(#+###$6#}#'###$5#'#8####.$4#(###$5$.#.###$0#5#####%$$2#$###%]$1#+###$2$+#1###$,#9#+####[#5#%###'.$)#3###$*#2#'###&^$8#$###$9#&#[###$6#'#'###&8$5#'###$6#&#.####)#+#%####6$8#$###$9###)####>###(###&0$8#$###$9#######%{$4#(###$5#'#.####)#$#5###$(#4#+####]#^#@####_#{#%###&5#^#@####_$9#####$:#<#'###(>$3#%###$`$8#$###$9###%###&~$4#(###$5#'#'###&(#_#?####`#)#%####1#2#+####^#@#.####~$1#+###$2#@#'###$2$1#+###$2#'#3###%+$7#%###$8#6#'###*]$.#.###$0#,#'###'*$*#2###$+#%#####%:#0#(####}#;#'###,:$7#%###$8#+#[####[#=#%###(.#}#(###([#}#'###$##9#&###*@$6#&###$7#%#%####_#,#(###0%#[#'###*7#1#$###%+$6#&###$7#%#.###.;#)#1####}#;#*###')#<#6###,*$*#2###$+#1#1####<#|#,###++$6#&###$7#%#'###%2#+#$####4$'#5###$(###%###%>$2#*###$3#)#%###,^#_#*###,+#_#7###+9#=#9###'_$2#&###5{$5#'###$6###%####&###(###&6#$#$###&{$3#&###*(#]#*###7_$0#'###.*#'#,###4`$6#%###@)#.#&###$*#2#$###.1#|#<####}#;#%###13$4#'###`'$.#.###$0#+#####7&$8#$###$9###)###.[$7#%###$8#$#%###;%#%#%###$(#4#3###|}$2#*###$3#0#.##$86#(#&####@$1#+###$2#*#'###)>#;#(###)9$,#(###8.#]#[####^#8#.###]8#.#'##$,1#;#%###1+$'#'###&]#1#)##$;?#^#4###+[#9#$##$($#9#%##$(`$'#.##$96$##9###$$#&#'###?~#'#'##$.|#}#&###$&#6#*##*(7#}#2#(762#~#1".toList
def d287:List d1:=
  N5.d86 d286.n0 3306 "#?#<#9#7#4#2#1#.#,#+#*#)#(#(#'#'#&#&#&#%#%#%#%#%#$".toList
def row058:d3:= {
  height:= d286,
  goods:= d285,
  layers:= d287
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d284:d99 row058 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d47:
    ∀ n j:ℕ,1 ≤ 58 ∧ 58 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 58 ≤ p ∧ p ∣ Nat.choose n 58 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d284 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d290:d5:= { i:= 59,r:= 19,s:= 41,n0Power10:= 10 }
def d289:List d4:=
  N5.d85 [] 0 "###&,$3#*###$4$5#(###$6$7#&###$8$9#$###$:$7#&###$8$3#*###$4$5#(###$6$7#&###$8$9#$###$:$7#&###$8$.#0###$0$9#$###$:$5#(###$6$7#&###$8$9#$###$:$5#(###$6$7#&###$8$5#(###$6$9#$###$:$5#(###$6$5#(###$6$'#6###$($.#0###$0$5#(###$6$.#0###$0$1#,###$2$3#*###$4$7#&###$8$5#(###$6$.#0###$0$5#(###$6$5#(###$6$5#(###$6$9#$###$:$)#4###$*$5#(###$6$3#*###$4$1#,###$2$5#(###$6#}#<####~$9#$###$:$7#&###$8$9#$###$:$.#0###$0$.#0###$0$7#&###$8$5#(###$6$3#*###$4$5#(###$6$7#&###$8$9#$###$:$7#&###$8$5#(###$6$3#*###$4#_#@####`$3#*###$4$7#&###$8$9#$###$:$5#(###$6$##:###$$$'#6###$($9#$###$:$)#4###$*#[#8####~#9#$###&(#<#$####?#`#&####}#<#%###$5$9#$###$:$'#6###$(#6#$###$,$.#0###$0$5#&###%@#~#'###$5#(#8####.$5#(###$6$.#0###$0#5#$###%##_#$###%]$2#+###$3$+#2###$,#9#,####@#6#%###'.$*#3###$+#2#(###&]$9#$###$:#]#]####^#`#$###'($6#'###$7#3#0####;$9#$###$:###*####=#$#(###&0$9#$###$:#;#$####{#8#%###$~$5#(###$6#*#0###$.#5#+####]#_#@####`#{#&###&4#_#@####`$9#$###$:$5#(###$6#>#6###)%$9#$###$:###&###'+$0#(###'0#`#?####{#)#&####0#3#+####^#[#.####~$2#+###$3#}#(###$1$2#+###$3#*#4###%*$8#%###$9#6#(###*[$0#.###$1#,#(###')$+#2###$,#%#$###&7$,#'###%{$2#$###+%#*#<####{#>#%###(.#~#(###(0$##:###$$$##$###)|#&#(###$*$9#$###$:#%#&####^#.#(###0%$6#'###$7#&#*###%$###'###&~#2#$###%+$7#&###$8#%#0###.:#*#1####}$3#*###$4#)#(###%[#=#6###,*$+#2###$,#1#2####;#}#,###*[#`#?####{$(#0###&4#,#$####4$(#5###$)###&###%=$3#*###$4#)#&###1[#@#_####[#<#$###(7#`#7###+9#>#9###'_$3#&###5{$6#'###$7###&####%#$#(###&6$9#$###$:###$###%1$7#&###$8#%#0###(<#^#*###5?#8#,###%($1#'###.*#(#,###,2$1#$###)##*#$####5$7#&###$8#%#(###>@#0#&###$*#3#$###.1#}#<####~#;#&###12$5#'###`&$1#,###$2#+#$###7%#5#$###10$8#%###$9#$#&###;$#&#%###$(#5#3###|}$3#*###$4#0#0###53#%#6##$&%#)#&####@$2#+###$3#*#(###)=#<#(###$7#&#.###(%$.#(##$1;#0#'##$,1#<#%###5##2#)##$7)#9#$###'9#_#4###+[#:#$##$($#:#%##$(`$(#.##$96$$#9###$%#&#(##%#`#~#&###$&#7#*##*(7#~#2##6:&#9#5".toList
def d291:List d1:=
  N5.d86 d290.n0 3422 "#=#:#7#4#2#0#.#,#*#)#)#(#'#'#&#&#&#%#%#%#%#$".toList
def row059:d3:= {
  height:= d290,
  goods:= d289,
  layers:= d291
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d288:d99 row059 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d48:
    ∀ n j:ℕ,1 ≤ 59 ∧ 59 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 59 ≤ p ∧ p ∣ Nat.choose n 59 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d288 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d294:d5:= { i:= 60,r:= 19,s:= 41,n0Power10:= 13 }
def d293:List d4:=
  N5.d85 [] 0 "###&0$2#,###$3$;#####$<$;#####$<$;#####$<$;#####$<$7#'###$8$9#%###$:$7#'###$8$5#)###$6$5#)###$6$;#####$<$;#####$<$;#####$<$3#+###$4$7#'###$8$9#%###$:$7#'###$8$;#####$<$;#####$<$;#####$<$+#3###$,$;#####$<$5#)###$6$;#####$<$;#####$<$;#####$<$;#####$<$7#'###$8$5#)###$6$;#####$<$.#1###$0$9#%###$:$;#####$<$5#)###$6$;#####$<$1#.###$2$.#1###$0$;#####$<$;#####$<$;#####$<$9#%###$:$;#####$<$)#5###$*$5#)###$6$;#####$<$;#####$<$5#)###$6$;#####$<$;#####$<$9#%###$:$;#####$<$5#)###$6$;#####$<$5#)###$6$5#)###$6$;#####$<$7#'###$8$5#)###$6$3#+###$4$7#'###$8#0######9#8#%####}#=#$####?$8#&###$9#;#+####_$:#$###$;$'#7###$(#6#%###%3#5#)###%`$##'###$5#)#8####.$6#(###$7$7#####&&$5#)###$6#(#)###$8$3#+###$4$+#3###$,#9#.####?#7#%###*3#9#&####]#^#%###$'$:#$###$;#######$4$.#'###&;$4#*###$5$;#####$<#9#)###$)#%#(###$##;#%###$3#+#,####|#>#$###'5$6#(###$7#*#1###)0#`#@####{$9#%###$:#=#####*7$:#$###$;#######'*$1#(###'0#{#?####|#)######.#4#+####^#]#.####~$3#+###$4#@#####$0$3#+###$4#*#####%)$9#%###$:#%######8###8####?#{#$###)8$1#.###$2#?#####'($,#2###$.#%#%###%8$6#(###$7#@#.###,$$9#%###$:#+#####(~$6#(###$7#'#####&^$$#:###$%$##%###(^$*#$###&2#8#(###$0#0#(###('#@#1###)'$1#.###$2#,#+####5#&#)###$:#$#'####0$0#,###({$8#&###$9#%#####07$4#*###$5#1#####0|$,#2###$.#&#####+1#{#?####|$(#1###&3#.#$####4$)#5###$*###'###5]#[#_####]#<#%###(6#{#7###+9#?#9###'_$4#&###8;#5#)####]#^#(###$8#&#$###&{$8#&###$9#%#1###(;#_#*####~#<#&###6`$2#'###.*#)#,###,2$2#$###)8$8#%###5+$4#)###.}#1#&###$*#4#$###.1#~#<###$##`#'###11$6#'###,~$0#&###;($1#.###$2#,#####7$$:#$###$;#######.?$9#%###$:#$#'###15$7#'###$8#&#'###+%#'#%###$(#6#3###}`#+#0###(3$,#.##$39#*#&####4$9#%###$:#$#####)]#=#(####{$3#+###$4#*#####',$0#(###8.#_#[####`#8#####]6#1#'###@?#&#(###^_$)#'###'=#@#9##$:_#`#4###+[#;#$##$($#;#%###;$$5#$##$'4$$#&###(*#5#(###_?$%#9###$&#&#)###07$8#&###$9######$=^$##&###$&#8#*##$[$#^#$##$:;$(#*###*7#;#.##%[]$4#&###97#4#0###.'$##2##6:&#:#5##712#4#(".toList
def d295:List d1:=
  N5.d86 d294.n0 3540 "#_#[#>#;#9#7#5#3#2#0#.#,#+#*#*#)#(#(#'#'#'#&#&#&#%#%#%#%#%#%#$#$".toList
def row060:d3:= {
  height:= d294,
  goods:= d293,
  layers:= d295
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d292:d99 row060 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d49:
    ∀ n j:ℕ,1 ≤ 60 ∧ 60 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 60 ≤ p ∧ p ∣ Nat.choose n 60 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d292 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d298:d5:= { i:= 61,r:= 20,s:= 42,n0Power10:= 12 }
def d297:List d4:=
  N5.d85 [] 0 "###&2$1#0###$2$;#$###$<$;#$###$<$;#$###$<$;#$###$<$7#(###$8$9#&###$:$7#(###$8$5#*###$6$5#*###$6$;#$###$<$;#$###$<$;#$###$<$3#,###$4$7#(###$8$9#&###$:$7#(###$8$;#$###$<$;#$###$<$;#$###$<$+#4###$,$;#$###$<$5#*###$6$;#$###$<$;#$###$<$;#$###$<$;#$###$<$7#(###$8$5#*###$6$;#$###$<$.#2###$0$9#&###$:$;#$###$<$5#*###$6$;#$###$<$1#0###$2$.#2###$0$;#$###$<$;#$###$<$;#$###$<$9#&###$:$;#$###$<$)#6###$*$5#*###$6$;#$###$<$;#$###$<$5#*###$6$;#$###$<$;#$###$<$9#&###$:$;#$###$<$5#*###$6$;#$###$<$5#*###$6$5#*###$6$;#$###$<$7#(###$8$5#*###$6$3#,###$4$7#(###$8$;#$###$<$5#*###$6#?#$###$6$;#$###$<$'#8###$(#6#&###$*$1#0###$2$5#(###%>$$#'###$5#*#8####.$7#(###$8$;#$###$<#'#2###$5$6#)###$7#(#*###$7$4#+###$5$+#4###$,#9#0####>#8#%###'$$7#(###$8#2#$###$_#:#&####]#_#%###$'$;#$###$<$;#$###$<#%#&###&.$8#'###$9#3#$####9$;#$###$<###$####;#&#(###&0$;#$###$<#;#&####_#:#%###$~$7#(###$8#*#2###$+#7#+####]#{#@####|#{#$###&2#{#@####|$9#&###$:$;#$###$<#8#$###&~$6#%###$`$;#$###$<###$###&{$7#(###$8#3#*###&%#|#?####}#)#$####,#5#+####^#^#.####~$4#+###$5#}#$###$.$4#+###$5#*#$###$[$8#'###$9$9#&###$:#~#$###):$2#.###$3#?#$###''$.#2###$0#%#&###%7#3#(####<$4#+###$5#*#$###$]$4#$###)>$:#%###$;#+#$####>#@#%###(.$7#(###$8#'#$###&]$%#:###$&$##&###(]$;#$###$<###(####=$;#$###$<#%#$####[#1#(###('#[#1###(}$8#'###$9#&#,###$~#%#'###&~#4#$###%+$9#&###$:#%#$###.8#,#1####}$5#*###$6#)#$###%?#?#6###,*$.#2###$0#1#$####9$##,###*[#|#?####}$(#2###%$###7###$1#0#$####4$*#5###$+###(###%;$5#*###$6#)#(###,@#|#*###%~#]#_####^#^#&###(5#|#7###+9#@#9###'_$5#&###5{$8#'###$9#&#(###$)#6#)####]#_#(###$8$;#$###$<###&###%.$9#&###$:#%#2###(:$5#*###$6#)#,###4,#:#,###$%#:#)####_$7#(###$8#'#$###+|#*#,###,2$3#$###)##,#$####5$9#&###$:#%#*###3@$5#)###$;#$#(###,2#2#&###$*#5#$###.1$##<###$$#`#(###10$7#'###%_$5#*###$6#&#2###(>$1#&###;'$3#,###$4#,#$###7#$;#$###$<###$###.>$:#%###$;#$#(###14$3#'###,:#(#%###$(#7#3###|}$5#*###$6#0#2###51#'#6##$&%#+#&####@$4#+###$5#*#*###);#>#(####{$4#+###$5#*#$###'+$1#(###8.#`#[####{#8#$###]5#2#'###([#{#@####|#;#0###:$#'#(###7<#>#%###1+$*#'###&]#4#)####`#[#9##$60#;#$###'9#{#4###+[#<#$##$($#<#%###;$$6#$###9_$*#.###07$3#,###$4#%#8###*>$%#&###~{$&#9###$'#&#*###?{#*#'##$.|$$#&###$&#9#*##$[$#_#$##$56#_#]####`#7#$###'.$)#*###*7#<#.##%[]$5#&###97#5#0###.'$$#2##6:&#;#5###3(#@#$#(#8($%#1".toList
def d299:List d1:=
  N5.d86 d298.n0 3660 "#[#>#;#9#6#4#2#1#0#,#+#*#)#)#(#(#'#'#&#&#&#%#%#%#%#%#$#$#$".toList
def row061:d3:= {
  height:= d298,
  goods:= d297,
  layers:= d299
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d296:d99 row061 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d50:
    ∀ n j:ℕ,1 ≤ 61 ∧ 61 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 61 ≤ p ∧ p ∣ Nat.choose n 61 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d296 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d302:d5:= { i:= 62,r:= 20,s:= 42,n0Power10:= 15 }
def d301:List d4:=
  N5.d85 [] 0 "###&4$0#2###$1$;#%###$<$;#%###$<$;#%###$<$;#%###$<$7#)###$8$9#'###$:$7#)###$8$5#+###$6$5#+###$6$;#%###$<$;#%###$<$;#%###$<$3#.###$4$7#)###$8$9#'###$:$=#####$>$9#'###$:$7#)###$8$;#%###$<$+#5###$,$=#####$>$;#%###$<$9#'###$:$;#%###$<$;#%###$<$=#####$>$.#3###$0$5#+###$6$;#%###$<$.#3###$0$9#'###$:$=#####$>$;#%###$<$9#'###$:$=#####$>$.#3###$0$;#%###$<$9#'###$:$;#%###$<$;#%###$<$;#%###$<$=#####$>$5#+###$6$5#+###$6$;#%###$<$;#%###$<$3#.###$4$;#%###$<$;#%###$<$=#####$>$;#%###$<$;#%###$<$;#%###$<$.#3###$0$'#9###$($;#%###$<$;#%###$<$9#'###$:$=#####$>$;#%###$<$;#%###$<$;#%###$<$.#3###$0#6#'###$|$4#,###$5#<#%###$_$9#'###$:$=#####$>$;#%###$<#2#3###$4$7#)###$8#4#+###$6$5#+###$6$+#5###$,#9#1####=#9#%###$'#9#*###%|$8#(###$9#2#%###$^#;#&####]#`#%###$'#9#$###$:#&#]###$'$1#1###$2#0#####%7$9#'###$:$=#####$>#7#.###$%#'#(###$##=#%###$3#.#,####|$<#$###$=###'####^$6#%###$=###(####1$8#(###$9#*#3####`$9#'###$:$1#1###$2#$#%###%6#|#@####}$9#'###$:#=#####$,#{#1###'1$;#%###$<$;#%###$<#.#;###'($8#(###$9#'#+###&$#}#?####~#)######+#6#+####^#_#.####~$5#+###$6#}#%###$.$4#,###$5#'#####$@$9#'###$:#}#'###$;#}#$###)8$3#.###$4#?#%###'&$0#2###$1#1#'###$+#&#$####3$6#*###$7$5#+###$6#*#%###'`#|#.###&:$;#%###$<#+#%####=#[#%###%`#[#%###%4$8#(###$9#'#%###&<$+#5###$,$##'###(|$7#$###%)$:#&###$;#%#%####@#2#(###&1#9#+####|#@#;####`#]#1###(}$9#'###$:#,#.####3#(#)###$:#&#'####0$2#,###&>$<#$###$=#4#`####:$&#&###.?#+#@###$3#.#1####}$6#*###$7#1#####%>#@#6###$2#0#$###'_#}#)###'+$1#1###$2#8#+###*$#}#?####~$.#3###$0#7#5####?#$#7###$1#1#$####4$+#5###$,###)####+#*#%####[#{#3###$+$$#<###$%#~#%###$*#)#%###,1#}#*###%~#^#_####_#<#'###%|#<#'###%7#}#7###+9#[#9###:@$9#'###$:#&#####$(#7#)####]#`#(###$8$<#$###$=###'###%0$5#(###*&$6#*###$7$$#.###3)$9#'###$:#&#+####9#;#)####_#^#(###)2###%###'&#+#,####9$'#4###)>#%#)###%($4#$###(7$3#.###$4#[#%###4_$6#)###$;#%#(###.9#6#$###.,$'#9###$($7#)###$8#.#%###5&$9#&###'=$2#&###;'$4#,###$5#,#%###%6#`#6###48#8#$###10$;#%###$<#$#)###16$1#$###,7#)#%###$(#8#3###|_$:#&###$;#0#3###50#(#6###@:$.#,###17#,#&####@$5#+###$6#*#####):#?#(####{$5#+###$6#*#####'*$2#(###6>$,#$###$3$'#9###$(#8#%###8:#>#)###,_#3#'###([#|#@####}#;#1###:##(#(###7<#?#%###1+$+#'###&]#5#)####`#]#9##$28#~#>###$##8#)###*1#|#4###+[#=#$###)4#*#)###12#=$#####>#_#)###;;#=#%###$3#.#2###08#?#}####@#@#+###+4$7#$###9_$+#.###9:$&#&###(*#7#(###_?$'#9###$(#&#####03$<#$###$=###%###':#^#,###,.#+#'##$.|$:#&###$;#%#%###|}#+$%###*<#`#0###:}#`#$###)_#*#%##$,2$(#8###$)#7#####',$*#*###*7#=#.##%[]$:#&###$;#%######}#:#(###*##;#%###.}#6#0###.'$%#2##$$'#^#0##&)|#+#)###+'$7#)###$8#&#;##%?+#[#.###$<#$#9###+^#(#)##'9|$,#+##%01#]#(##&+9#<#5###3(#[#$##&+.$+#%##%[(#&#$##$){$$#*##.[|#6#(##[`;###0##,9#$8#%".toList
def d303:List d1:=
  N5.d86 d302.n0 3782 "#~#{#^#@#>#<#:#8#6#5#3#2#1#0#.#,#+#+#*#)#)#(#(#(#'#'#'#&#&#&#&#%#%#%#%#%#%#%".toList
def row062:d3:= {
  height:= d302,
  goods:= d301,
  layers:= d303
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d300:d99 row062 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d51:
    ∀ n j:ℕ,1 ≤ 62 ∧ 62 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 62 ≤ p ∧ p ∣ Nat.choose n 62 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d300 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d306:d5:= { i:= 63,r:= 20,s:= 43,n0Power10:= 14 }
def d305:List d4:=
  N5.d85 [] 0 "###&6$=#$###$>$5#,###$6$;#&###$<$3#0###$4$;#&###$<$7#*###$8$9#(###$:$7#*###$8$5#,###$6$5#,###$6$;#&###$<$;#&###$<$;#&###$<$3#0###$4$7#*###$8$9#(###$:$=#$###$>$9#(###$:$7#*###$8$;#&###$<$+#6###$,$=#$###$>$;#&###$<$9#(###$:$;#&###$<$;#&###$<$=#$###$>$.#4###$0$5#,###$6$;#&###$<$.#4###$0$9#(###$:$=#$###$>$;#&###$<$9#(###$:$=#$###$>$.#4###$0$;#&###$<$9#(###$:$;#&###$<$;#&###$<$;#&###$<$=#$###$>$5#,###$6$5#,###$6$;#&###$<$;#&###$<$3#0###$4$;#&###$<$;#&###$<$=#$###$>$;#&###$<$;#&###$<$;#&###$<$.#4###$0$'#:###$($;#&###$<$;#&###$<$9#(###$:$=#$###$>$;#&###$<$;#&###$<$;#&###$<$.#4###$0$9#(###$:$7#*###$8#:#(###$7$:#'###$;$;#&###$<$3#0###$4#@#&###%+$9#(###$:#(#,###$5$6#+###$7$+#6###$,#9#2###'=$9#(###$:#'#&###$]#<#&####]#{#%###$'$=#$###$>#&#&###$#$2#1###$3#0#$###%6$:#'###$;#3#$####7#1#$###&+#>#%###$3#0#,####|#[#$###$4#.#>####`$=#$###$>###:####)#$#(####4$.#+###$8#)#5####^#`#'###$'#}#@####~#{#$###&0#}#@####~#^#(###%%$7#*###$8#(#(###(4$7#$###(]$9#(###$:#'#8###'@#`#.####~$6#+###$7#}#&###$+$6#+###$7#*#$###%&$<#%###$=$;#&###$<#7#&###)$$4#.###$5#?#&###'%$1#2###$2#^#(###$*#'#$####3$0#*###$7#*#+####1$2#'###%{$6#$###)`$9#(###$:#'#*###&3#]#%###%4$&#(###()$,#5###$.$##(###(@$=#$###$>#)#*####=#5#&###$$#=#(###$0#3#(###('#^#1###(}$:#'###$;#&#0###$|#'#'####0$3#,###(1#$#`####:$;#&###$<#%#&###%,$)#'###++#0#1####}$7#*###$8#1#$###+_#~#)###&#$1#2###$2#1#&####7$%#,###++$;#&###$<#%#,####{#%#7###$1#2#$####4$,#5###$.###*####*#+#%###%2$7#*###$8#)#*###1=#_#_####`#^#(###2|#]#9###'_$7#&###5{$:#'###$;#&#$###$'#8#)####]#{#(###$8$=#$###$>###(###%+$;#&###$<#%#$###(8$7#*###$8$$#0###3($:#'###$;#&#,####8#<#)###$&#;#'###.*#,#,####9$.#4###$0#3#,####=#?#(###'@#&#)###%($5#$###)#$=#$###$>#5#,###4%$7#)###.}#4#&###$*#7#$###.1$%#<###$&$7#*###$8#.#&###.@$9#'###%_$7#*###$8#&#4###(<$3#&###;'$5#,###$6#,#&###%5#{#6###4_#+#$###0~$<#%###$=#$#*###12$:#'###$;#&#*###*~#*#%###$(#9#3###|_$;#&###$<#0#4###']$1#.###07#)#6###@>$*#&###2'$2#+###+$#@#(####{$6#+###$7#*#$###')$3#(###06$0#0###*^#|#[####}#8#&###5_#$#'###%?#?#)###4;#}#@####~#;#2###9~#)#(###7<#@#%###1+$,#'###&]#6#)####`#^#9###[)$%#%###?(#=#$###'9#}#4###4)#+#)###12#>$#####?#_#*##$*;$8#$###9_$,#.###07$5#,###$6#%#:###*<$'#&###(*#8#(###_?$(#9###$)#&#$###04$;#&###$<###&###2^#,#'##$.|$;#&###$<#%#&###||#,$%###*<#{#0###:}#{#$##$:;$+#*###*7#>#.##&$1#<#%###.}#7#0###.'$&#2##$$'#_#0##)([#]#.###$<#%#9###34#5#$##)?=#^#(###;~$2#,##%;:#=#5###3(#]#$##&+.$,#%##%[(#'#$##0}^#7#(#'89|$'#1".toList
def d307:List d1:=
  N5.d86 d306.n0 3906 "#{#^#@#=#;#9#7#5#3#2#1#0#.#,#+#*#)#)#(#(#'#'#'#&#&#&#%#%#%#%#%#%#%#$#$".toList
def row063:d3:= {
  height:= d306,
  goods:= d305,
  layers:= d307
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d304:d99 row063 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d52:
    ∀ n j:ℕ,1 ≤ 63 ∧ 63 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 63 ≤ p ∧ p ∣ Nat.choose n 63 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d304 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d310:d5:= { i:= 64,r:= 21,s:= 44,n0Power10:= 12 }
def d309:List d4:=
  N5.d85 [] 0 "###&8$<#&###$=$?#####$@$;#'###$<$=#%###$>$;#'###$<$;#'###$<$9#)###$:$7#+###$8$;#'###$<$5#.###$6$9#)###$:$5#.###$6$7#+###$8$9#)###$:$;#'###$<$=#%###$>$;#'###$<$;#'###$<$?#####$@$7#+###$8$9#)###$:$;#'###$<$=#%###$>$?#####$@$;#'###$<$;#'###$<$7#+###$8$?#####$@$7#+###$8$9#)###$:$;#'###$<$)#9###$*$;#'###$<$9#)###$:$=#%###$>$.#5###$0$?#####$@$5#.###$6$;#'###$<$;#'###$<$;#'###$<$=#%###$>$5#.###$6$?#####$@$=#%###$>$9#)###$:$;#'###$<$;#'###$<$;#'###$<$=#%###$>$?#####$@$5#.###$6$5#.###$6$=#%###$>$;#'###$<$;#'###$<$;#'###$<$9#)###$:$7#+###$8$;#'###$<$?#####$@$=#%###$>$?#####$@$7#+###$8$?#####$@$1#3###$2#&#'####4$*#8###$+$?#####$@#=#%###${$9#)###$:#(#####$4$7#+###$8$?#####$@#%#'####'#;#%###'.$1#3###$2#2#'###$[#=#&####]#|#%###$'$>#$###$?#&#'####~$3#1###$4#0#%###%5$;#'###$<#^#%###$(#:#?###$9#)#(###$##?#%###$3#1#,####|$>#$###$?#######%4#%#(####1$:#(###$;#*#5###$(#:#+####]#~#@###$##?#%###&.#~#@###$#$?#####$@#7#+###(2$9#%###$>#$#'###$##?#$###'?$:#(###$;#'#.###%~$##?###$$#>#%####~#{#.####~$7#+###$8#@#'###$*$7#+###$8#*#%###$>$;#'###$<#}#)###$9$##$###)~$>#$###$?#######&1$2#2###$3#1#####$)#(#$####3$8#*###$9$5#.###$6#*#'###+3$=#%###$>#+#'####;#^#%###([$+#$###'^$(#:###$)$##)###(?$0#$###%1$<#&###$=#%#'####>#4#(###('#_#1###)'$5#.###$6#,#1####1#*#)###$:#(#'####0$4#,###&>#7#$###$=#%#`####:$<#&###$=#%#'###.5#1#1####}$8#*###$9#)#%###0^$2#2###$3#1######6$&#,###*[$##?###$$$(#####$}#&#7###$1$>#$###$?###+####)#,#%###%2$1#*###0*$##*###%~#`#_####{#<#####(2$##7###23$8#&###5{$;#'###$<#&#%###$&#9#)####]#|#(###$8#*#$###&{$<#&###$=#%#%###(7$8#*###$9$$#1###3'$1#'###%}$:#(###$;#'#'###'[#%#%###'&#.#,###*+#'#)###%($6#$###)8$<#%###5+$8#)###$;#'#(###9]$)#9###$*#`#+###1+$:#'###,~$4#&###;($5#.###$6#,#'###%4#|#6###48$>#$###$?###'###.;$=#%###$>#$#+###11$;#'###$<#&#+###,&#:#3###|}$8#*###$9#0#5###'[$2#.##$39#0#&####@$7#+###$8#*#%###)8#[#(####{$7#+###$8#*#%###<4#}#[####~#8#'###88#@#)###,_#5#'###@?#*#(###7<#[#%###1+$.#'###'=#_#9###$?###(###?6$&#%###;2$$#>###$%#8#+###*.#~#4###+[#?#$###)4#,#)###12#?$#####@#_#+##$*:$9#$###9_$.#.###9:$(#&###(*#9#(###_?$)#9###$*#&#%###03$<#&###$=###'###'8#`#,###,.#.#'##$.|$<#&###$=#%#'###|{#.$%###]:#|#$##$56#|#]####}#7#%###'*$,#*###*7#?#.##%[]$8#&###,9#=#%###.}#8#0##*5~#^#.###$<#&#9###34#6#$##,}*#>#5#$.*}#%#0".toList
def d311:List d1:=
  N5.d86 d310.n0 4032 "#_#@#=#;#8#6#4#2#1#0#.#,#+#*#)#(#(#'#'#'#&#&#&#%#%#%#%#%".toList
def row064:d3:= {
  height:= d310,
  goods:= d309,
  layers:= d311
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d308:d99 row064 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d53:
    ∀ n j:ℕ,1 ≤ 64 ∧ 64 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 64 ≤ p ∧ p ∣ Nat.choose n 64 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d308 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d314:d5:= { i:= 65,r:= 21,s:= 45,n0Power10:= 11 }
def d313:List d4:=
  N5.d85 [] 0 "###&:$?#$###$@$=#&###$>$?#$###$@$;#(###$<$=#&###$>$?#$###$@$;#(###$<$;#(###$<$7#,###$8$?#$###$@$;#(###$<$5#0###$6$=#&###$>$;#(###$<$?#$###$@$7#,###$8$?#$###$@$;#(###$<$;#(###$<$;#(###$<$)#:###$*$5#0###$6$9#*###$:$;#(###$<$;#(###$<$=#&###$>$.#6###$0$?#$###$@$7#,###$8$9#*###$:$;#(###$<$)#:###$*$;#(###$<$9#*###$:$=#&###$>$.#6###$0$?#$###$@$5#0###$6$;#(###$<$;#(###$<$;#(###$<$=#&###$>$5#0###$6$?#$###$@$=#&###$>$9#*###$:$;#(###$<$;#(###$<$;#(###$<$=#&###$>$?#$###$@$5#0###$6$5#0###$6$=#&###$>$;#(###$<$;#(###$<$;#(###$<$9#*###$:$7#,###$8$;#(###$<$?#$###$@$=#&###$>$?#$###$@$7#,###$8$?#$###$@$1#4###$2$;#(###$<$?#$###$@#=#&###%%$##$###%]$8#+###$9$?#$###$@#?#(###'2$2#3###$3#2#(###&<$?#$###$@$;#(###$<#%#*###&,$9#*###$:#3#&####5$?#$###$@###(####7#*#(###&0$?#$###$@#;#$####@#>#%###$=#&#(####1$;#(###$<#*#6###$'#;#+####]$##@###$$#?#&###&,$##@###$$$?#$###$@$7#,###$8#6#*###&^$:#%###$>#%#'####*$?#$###$@###(###&]$;#(###$<#3#0###%}$$#?###$%#>#&###%6$6#.###$7#6#$####>$8#+###$9#*#&###$=$<#'###$=$9#*###$:#~#&###)6$6#.###$7#?#(###'#$3#2###$4#1#$###%3$;#(###$<#@#&###%+$8#$###)>$>#%###$?#+#(####:#_#%###(.$;#(###$<#'#$###&>$)#:###$*$##*###(>$?#$###$@###,####9#9#$###*7#`#1###(}$<#'###$=#&#2###$`#)#'###&~#8#$###$=#&#`####:$=#&###$>#%#(###02$9#*###$:#)#&###%;#^#6###,*$3#2###$4#&#$###+*$$#?###$%#>#$###&,$?#$###$@###,####(#.#%###%@#~#&###.^$$#*###%~#{#_####|#^#$###(1$$#7###+9#_#9###'_$9#&###93#}#(###$8$?#$###$@###*###%)$=#&###$>#%#&###(6#~#*###5?#>#,###%($7#'###)'#&#%###'&#0#,###,2$7#$###)##2#$####5$0#&###50$9#)###$;#(#(###,2#6#&###$*#9#$###.1$'#<###$(#`#,###1*$;#'###%_$9#*###$:#&#6###(:$5#&###;'$7#,###$8#,#(###%3#}#6###48$?#$###$@###(###.:$>#%###$?#$#,###10$7#'###,:#,#%###$(#;#3###|}$9#*###$:#)#6###5+#+#6##$&%#1#&####@$8#+###$9#*#&###)7#]#(####{$8#+###$9#*#&###''$5#(###8.#~#[###$##8#(###87#[#)###4;$##@###$$#;#4###9|#+#(###^_$0#'###&]#8#)####`#`#9###$?#$#(###?6$'#%###^>$##4###+[#@#$##$($#@#%##$62$7#,###$8#%#$##$*6$*#9###$+#&#&###68#{#,##$9*$=#&###$>#%#(##$(7#}#0##(?0#9#0###.'$(#2##*;{#7#$##,}*#?#5###3(#_#$#$,^^#&#0#&@>1$)#1".toList
def d315:List d1:=
  N5.d86 d314.n0 4160 "#[#>#;#8#6#4#2#0#.#,#+#*#)#(#(#'#'#&#&#&#%#%#%#%#%".toList
def row065:d3:= {
  height:= d314,
  goods:= d313,
  layers:= d315
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d312:d99 row065 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d54:
    ∀ n j:ℕ,1 ≤ 65 ∧ 65 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 65 ≤ p ∧ p ∣ Nat.choose n 65 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d312 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d318:d5:= { i:= 66,r:= 21,s:= 45,n0Power10:= 11 }
def d317:List d4:=
  N5.d85 [] 0 "###&<$>#&###$?$[#####$]$[#####$]$5#1###$6$[#####$]$[#####$]$;#)###$<$=#'###$>$;#)###$<$;#)###$<$[#####$]$[#####$]$?#%###$@$[#####$]$[#####$]$1#5###$2$;#)###$<$?#%###$@$[#####$]$=#'###$>$;#)###$<$[#####$]$?#%###$@$;#)###$<$[#####$]$=#'###$>$;#)###$<$?#%###$@$[#####$]$=#'###$>$[#####$]$[#####$]$;#)###$<$?#%###$@$[#####$]$[#####$]$;#)###$<$;#)###$<$=#'###$>$9#+###$:$5#1###$6$[#####$]$5#1###$6$[#####$]$;#)###$<$;#)###$<$=#'###$>$[#####$]$5#1###$6$[#####$]$[#####$]$[#####$]$5#1###$6$;#)###$<$[#####$]$;#)###$<$?#%###$@$5#1###$6$=#'###$>$?#%###$@$;#)###$<$[#####$]$;#)###$<$=#'###$>$;#)###$<$[#####$]$.#####%7$9#+###$:$?#%###$@#?#####'&$<#(###$=#'#)###&;$@#$###$[###)###'[$=#'###$>$=#'###$>#7######}#+#(###*4#'#(####1$<#(###$=#*#7###%%$?#%###$@#$#####%2$$#@###$%$?#%###$@#7#####*)$@#$###$[###)###'$$7#(###'0$%#?###$&#>#'####|$7#.###$8$7#.###$8#,######=$9#+###$:#*#'###%#$?#%###$@#8#)###$%$%#$###)8$7#.###$8#?#)###&~$4#2###$5#1#####$'#*#$####3$:#*###$;$=#####,]$?#%###$@#$#)###(^$<#(###$=#'#%###&=$*#:###$+$##+###*~$>#&###$?#%#)####<#6#(###0%$=#'###$>#&#3###*6#'#`####:$>#&###$?#%#)###.3#3#1####}$:#*###$;#)#'###0[$4#2###$5#1#%###+)$%#?###$&$(#%###${#(#7###$1$@#$###$[########'#0#%###%2$:#*###$;#)#.###1:#|#_####}#<#%###2_#`#9###'_$:#&###5{$=#'###$>#&#####*+$>#&###$?#%#'###(5$:#*###$;#)#3###4'#?#,###$%#?#)####_$<#(###$=#'#)###+]#1#,###,2$8#$###)8$>#%###@)#7#&###$*#:#$###.1$(#<###$)#`#.##$*,$8#,###$9#+#)###6`$@#$###$[#######.9$?#%###$@#$#####:_#.#%###$(#<#3###}&$=#'###$>#&####$8[$$#+###+$#^#(####{$9#+###$:#*#'###'&$6#(##$%[#]#)###,_#7#'###@?#,#(###7<#^#%###1+$1#'###&]#9#)###]$$(#%###^>$$#4###+[#[#$##$($#[#%###;$$;#$###9_$1#.##$96$+#9###$,#&#####?[#1#'##$.|$>#&###$?#%#)##$(6#~#0##(?0#:#0###.'$)#2##*;{#8#$#(._6$*#1".toList
def d319:List d1:=
  N5.d86 d318.n0 4290 "#@#<#9#7#4#2#0#.#,#*#*#)#(#'#'#&#&#&#%#%#%#%#%#$#$".toList
def row066:d3:= {
  height:= d318,
  goods:= d317,
  layers:= d319
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d316:d99 row066 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d55:
    ∀ n j:ℕ,1 ≤ 66 ∧ 66 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 66 ≤ p ∧ p ∣ Nat.choose n 66 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d316 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d322:d5:= { i:= 67,r:= 22,s:= 46,n0Power10:= 10 }
def d321:List d4:=
  N5.d85 [] 0 "###&>$=#(###$>$[#$###$]$[#$###$]$5#2###$6$[#$###$]$[#$###$]$;#*###$<$=#(###$>$;#*###$<$;#*###$<$[#$###$]$[#$###$]$?#&###$@$[#$###$]$[#$###$]$1#6###$2$;#*###$<$?#&###$@$[#$###$]$=#(###$>$;#*###$<$[#$###$]$?#&###$@$;#*###$<$[#$###$]$=#(###$>$;#*###$<$?#&###$@$[#$###$]$=#(###$>$[#$###$]$[#$###$]$;#*###$<$?#&###$@$[#$###$]$[#$###$]$;#*###$<$;#*###$<$=#(###$>$9#,###$:$5#2###$6$[#$###$]$5#2###$6$[#$###$]$;#*###$<$;#*###$<$=#(###$>$[#$###$]$5#2###$6$[#$###$]$[#$###$]$[#$###$]$5#2###$6$;#*###$<$[#$###$]$;#*###$<$?#&###$@$5#2###$6$=#(###$>$?#&###$@$;#*###$<$[#$###$]$;#*###$<$=#(###$>$;#*###$<$[#$###$]$[#$###$]$5#2###$6$[#$###$]$6#*###(%$4#3###$5#2#*###&:$[#$###$]$;#*###$<#%#,###&'$>#'###$?$=#(###$>#7#$####|#,#(###&0$[#$###$]#;#&####>#@#%###$=#(#(####1$=#(###$>#*#8###$%#=#+####]$%#@###$&#{#$###&*$%#@###$&$?#&###$@$[#$###$]#*#*###&7$<#%###$>#'#'####*$[#$###$]###*###'#$=#(###$>#'#<###%<$&#?###$'#>#(####{$8#.###$9$7#0###$8#6#$####<$:#+###$;#*#(###$~$@#%###$[#8#*###$$$&#$###)8$8#.###$9#?#*####^#$#*###&($5#2###$6#1#$###$&#+#$###$,#9#(####<$:#+###$;#*#*###$<$:#$###)>$@#%###$[#+#*####8#{#%###(.$=#(###$>#'#&###&<$+#:###$,$##,###(<$[#$###$]###0####7$[#$###$]#%#*####;#7#(###0%$>#'###$?#&#4####,###)###$:#+#'###&~#:#$###$=#(#`####:$?#&###$@#%#*###.2#4#1####}$;#*###$<#)#(###%9#`#6###,*$5#2###$6#1#&####3$)#,###*[$&#?###$'$(#&###$`#)#7###$1$[#$###$]###$####&#1#%###%2$;#*###$<#)#0###19#}#_####~#<#&###(.$&#7###+9#{#9###'_$;#&###5{$>#'###$?#&#$###&0$[#$###$]###,###%'$?#&###$@#%#(###(4$$#*###5?#@#,###%($9#'###)'#(#%###'&#2#,###,2$9#$###)#$[#$###$]#5#2###3}$;#)###.}#8#&###$*#;#$###.1$)#<###$*#`#0###1($=#'###%_$;#*###$<#&#$###(8#4#&###;'$9#,###$:#+#*###%1$##6###48#=#$###10$@#%###$[#$#$###:^#0#%###$(#=#3###|}$;#*###$<#0#$###$&###,###4&#.#6##$&%#3#&####@$:#+###$;#*#(###)5#_#(####{$:#+###$;#*#(###'%$7#(###$]###0###6.###9###^9#8#'##$,1#_#%###1+$2#'###&]#:#)###]$$)#%###?(#[#$###'9$%#4###+[#]#$##$($#]#%##$(`$2#.###07$9#,###$:#%#&##$*4$,#9###$.#&#$##%#=$?#&###$@#%#*##$(5$##0##(>'###$###$*#;#0###.'$*#2##*;{#9#$##,}*#[#5#$.*}#(#0".toList
def d323:List d1:=
  N5.d86 d322.n0 4422 "#>#:#7#5#2#0#.#+#*#)#(#(#'#&#&#&#%#%#%#%#$#$".toList
def row067:d3:= {
  height:= d322,
  goods:= d321,
  layers:= d323
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d320:d99 row067 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d56:
    ∀ n j:ℕ,1 ≤ 67 ∧ 67 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 67 ≤ p ∧ p ∣ Nat.choose n 67 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d320 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d326:d5:= { i:= 68,r:= 22,s:= 47,n0Power10:= 12 }
def d325:List d4:=
  N5.d85 [288305496407015086792952523880145369208044970036396164958445775786992236688736286008616094989109063867653691394505436093480470695466293680882883828072259014539010435954115480014981669999501,866789676088585583893277672120452339719123163306443887500712285583173869639573473681168932249885897540568608199838338631516958809816777848524825390227565655597601985260099149068547031168001,289555620003604388339010462208077473528261500682228412879230904279814985147599801440866936219913155810790921093286548422114761010101219237974995812544887931512571968005133283689926106242911,14509134156486342185114619784655703721317409081955993147266939643116589096536099604683440683070425457092306855037485837176922451378766189459549630938156900364391106192970595813940437438299241] 0 "###&@$]#$###$^$=#)###$>$?#'###$@$^#####$_$[#%###$]$[#%###$]$;#+###$<$?#'###$@$[#%###$]$[#%###$]$^#####$_$[#%###$]$[#%###$]$?#'###$@$^#####$_$[#%###$]$?#'###$@$^#####$_$9#.###$:$[#%###$]$[#%###$]$;#+###$<$^#####$_$;#+###$<$[#%###$]$[#%###$]$?#'###$@$[#%###$]$=#)###$>$[#%###$]$[#%###$]$;#+###$<$?#'###$@$[#%###$]$^#####$_$9#.###$:$^#####$_$?#'###$@$=#)###$>$[#%###$]$;#+###$<$9#.###$:$[#%###$]$[#%###$]$=#)###$>$[#%###$]$3#5###$4$.#9###$0$[#%###$]$^#####$_$;#+###$<$;#+###$<$[#%###$]$;#+###$<$[#%###$]$;#+###$<$[#%###$]$;#+###$<$?#'###$@$7#1###$8$9#.###$:$[#%###$]$[#%###$]$;#+###$<$=#)###$>$;#+###$<$[#%###$]$?#'###$@$[#%###$]#^#%###%7#2#3###&'$@#&###$[#%#'####($]#$###$^#&#+####`$7#1###$8#0#####%1$?#'###$@$^#####$_#1#'###&'#5#,####|$]#$###$^###'###%0#)#(####1$7#(###$;#+#5###$(#>#+####]$&#@###$'#?#####&)$&#@###$'$?#'###$@#7#####)|#(#'####*$]#$###$^#######&?$##(###':$'#?###$(#>#)####`$9#.###$:$+#1###%'$;#+###$<#*#)###$:$?#'###$@#{#%###*}$9#.###$:#,#+###&|$6#2###$7#1#%###$%#,#$####{$?#'###$@$%#)###,($[#%###$]#+#+####7#|#%###'>###$####;$>#(###$?#'#'###&;$,#:###$.$##.###(;$4#$###%1$@#&###$[#%#+####:#8#(###&_#*#*####4$+#;###$,#:#.###(@$9#.###$:#8#5###$]#,#'####0$8#,###&>#;#$###$=#)#`####:$@#&###$[#%#+###.1#5#1####}$<#*###$=#)#)###%8#{#6###,*$6#2###$7$9#'###+'$'#?###$($(#'###$_#*#7###$1$]#$###$^########%#2#%###%2$5#*###0*$'#*###%~#~#_###$##<#'###(,$'#7###+9#|#9###'_$<#&###5{$?#'###$@#&#%####~#=#)####]$$#(###$8#0#$###&{$@#&###$[#'#)###(3$<#*###$=$$#5###3#$5#'###%}$>#(###$?#'#+###'=#)#%###00#+#)###%($:#$###)5###&####&$@#%###5+$=#)###$>#(#+###,.#9#&###$*#<#$###.,$.#9###$0$7#1###$8#.#+###.;$>#'###,~$8#&###;($9#.###$:#,#+###%0$$#6###48$]#$###$^###%###0$$.#%###26$?#'###$@#&#1###*_#1#%###$(#>#3###|}$<#*###$=#0#%###$%#$#,###&;$6#.###,~$&#&##$':#4#&####@$;#+###$<#*#####)4$>#(###$?$##)###)<#$#0###6.#$#9####+$%#[###$&#8#+###84#_#)###,_#9#'###3(#]#*###2:#0#(###7<#`#%###1+$3#'###'=#}#9###$?#'#(###?6$*#%###;2$(#>###$)#8#####*)$&#4###+[#^#$###'}#_#~$###`####$###$###$$###$###%$###$###&####$#_#####1_#^$#####_#_#%###;5#^#%###$3#5#2###9=$=#$##$'4$,#&###(*#=#(###_?$.#9###$0#&#%###65#~#,###,.#3#'##$1##@#*##$)&$$#0###:}$$#$##$56$$#]###$%#7#####'&$2#*###@(#2#(##%,($<#&###80#$#$###$*#<#0##*7;#*#9###34#:#$##'41$4#+##(8`#]#5##+^?#{#|####|#_#3#$$21#)#0".toList
def d327:List d1:=
  N5.d86 d326.n0 4556 "#_#@#=#:#8#5#4#2#0#.#,#+#*#)#)#(#'#'#'#&#&#&#%#%#%#%#%#$".toList
def row068:d3:= {
  height:= d326,
  goods:= d325,
  layers:= d327
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d324:d99 row068 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d57:
    ∀ n j:ℕ,1 ≤ 68 ∧ 68 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 68 ≤ p ∧ p ∣ Nat.choose n 68 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d324 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d330:d5:= { i:= 69,r:= 22,s:= 47,n0Power10:= 11 }
def d329:List d4:=
  N5.d85 [4535910374971568360513522058206327093750171513582620863291227390456748859823887987773557022463652901829795526709754026058728245451771198481330411267060851075742251188866098847075706614102149233,534809230146657305262152323698319093606698991760075878587939480204818277567616833261281231198179598782530831259300254935645963585656951932539817265770408009503720424905481174975293518230656617,2277934062568355723062995306190945484246833225867090924120909523969304488156167637935300187242056796763492176240885276436776824866466291745149292057290633357209403672296383542788648677812980837] 0 "###&]$^#$###$_$;#,###$<$?#(###$@$^#$###$_$[#&###$]$[#&###$]$;#,###$<$?#(###$@$[#&###$]$[#&###$]$^#$###$_$[#&###$]$[#&###$]$?#(###$@$^#$###$_$[#&###$]$?#(###$@$^#$###$_$9#0###$:$[#&###$]$[#&###$]$;#,###$<$^#$###$_$;#,###$<$[#&###$]$[#&###$]$?#(###$@$[#&###$]$=#*###$>$[#&###$]$[#&###$]$;#,###$<$?#(###$@$[#&###$]$^#$###$_$9#0###$:$^#$###$_$?#(###$@$=#*###$>$[#&###$]$;#,###$<$9#0###$:$[#&###$]$[#&###$]$=#*###$>$[#&###$]$3#6###$4$.#:###$0$[#&###$]$^#$###$_$;#,###$<$;#,###$<$[#&###$]$;#,###$<$[#&###$]$;#,###$<$[#&###$]$;#,###$<$?#(###$@$7#2###$8$9#0###$:$[#&###$]$[#&###$]$;#,###$<$=#*###$>$;#,###$<$[#&###$]$?#(###$@$[#&###$]$[#&###$]$^#$###$_#_#&###$}#]#&###$~$@#'###$[#&#,####_$8#1###$9#0#$###%0$@#'###$[$^#$###$_#1#(####?#0#(###'?#5#>###$%#]#%###$=#*#(####1$?#(###$@#*#:###$~$]#%###$^#$#&###%.$'#@###$($?#(###$@$^#$###$_#(#0###(%###'####*$^#$###$_###$###(&#?#&###&)$(#?###$)#>#*####_$:#.###$;$7#2###$8#7#&####:$<#+###$=#*#*###$|$]#%###$^$;#,###$<#7#&###(`$:#.###$;#?#,###'3$=#*###$>#)#(####3#.#$####3$=#*###$>$=#&###&$$<#$###)`#4#(###$*#=#<###&[#}#%###$^#$#$####;$?#(###$@#'#(###&5$4#5###$5#9#0###(:$^#$###$_###$####5$^#$###$_#%#,####9#9#(###&_#+#*###$.#:#1###(}$@#'###$[#8#6###$[$@#'###$[#&#$###'5$[#&###$]#%#,###04$>#$###34#3#1####<$+#,###*[$(#?###$)$(#(###$^#+#7###$1#8#$###'+$=#*###$>#)#$###17$##_###$$#^#(###(+$(#7###+9#}#9###'_$=#&###5{$@#'###$[#&#&###&,$^#$###$_###0###%%$[#&###$]#'#*###(2$=#*###$>#)#6###4$#]#,###$%#]#)####_$?#(###$@#'#,###+?#4#,###*+#,#)###%($;#$###)#$^#$###$_#5#$###3{$=#)###.}#:#&###$*#=#$###.1$+#<###$,#`#2###1&$?#'###%_$=#*###$>#&#&###(6$9#&###;'$;#,###$<#,#,###%.$%#6###48$^#$###$_###&###.6$]#%###$^#$#&###1*$;#'###,:#2#%###$(#?#3###}&$@#'###$[#&#&####^#%#,###2:$'#&###$8#1#6##$&%#5#&####@$'#+###+|###+####;$,#.###(%$9#(###$]#%#0###6.#%#9####+$&#[###$'#8#,###83#`#)###,_#:#'###([$'#@###$(#;#8###*,#^#*###2:#1#(###7<#{#%###1+$4#'###&]#<#)####`#~#9###$?#(#(###?6$+#%###?(#^#$###'9$'#4###+[#_#$###'}#`#~$###{####$###$###$$###$###%####$#;#####~'#_#%###;$$>#$###9_$4#.###07$;#,###$<#%#(###*6$.#&###(*#>#(##$*.$[#&###$]###,###2=#4#'##$.|$[#&###$]#%#,##$(3$%#0###:}$%#$##%0@#3#(##%]<#=#0###.'$,#2##*;{#;#$##,}*#^#5###3(#}#$#(#8($.#1".toList
def d331:List d1:=
  N5.d86 d330.n0 4692 "#]#?#;#8#6#4#2#0#.#,#+#*#)#(#(#'#'#&#&#%#%#%#%#%#$".toList
def row069:d3:= {
  height:= d330,
  goods:= d329,
  layers:= d331
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d328:d99 row069 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d58:
    ∀ n j:ℕ,1 ≤ 69 ∧ 69 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 69 ≤ p ∧ p ∣ Nat.choose n 69 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d328 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d334:d5:= { i:= 70,r:= 23,s:= 48,n0Power10:= 11 }
def d333:List d4:=
  N5.d85 [2798656701357457678436843109913303816843855823880477072650687299911814046511338888456284682860073840428983839979918234078235327443742829462980863751776545113732968983530382988645710980901026076761,4207344213563753020497352330534676309403900968176516936851319890771305389624441627266499445836078903622170049516915105578726795528363240853290742429815799810765768582731420403530634107920575605939] 0 "###&_$]#&###$^$;#.###$<$`#####${$^#%###$_$?#)###$@$[#'###$]$7#3###$8$`#####${$^#%###$_$[#'###$]$`#####${$[#'###$]$[#'###$]$^#%###$_$[#'###$]$[#'###$]$?#)###$@$[#'###$]$^#%###$_$5#5###$6$`#####${$;#.###$<$^#%###$_$9#1###$:$=#+###$>$;#.###$<$?#)###$@$[#'###$]$=#+###$>$[#'###$]$`#####${$[#'###$]$^#%###$_$[#'###$]$`#####${$[#'###$]$5#5###$6$[#'###$]$[#'###$]$^#%###$_$?#)###$@$=#+###$>$9#1###$:$[#'###$]$)#?###$*$`#####${$^#%###$_$;#.###$<$;#.###$<$`#####${$=#+###$>$3#7###$4$7#3###$8$`#####${$^#%###$_$`#####${$=#+###$>$?#)###$@$;#.###$<$^#%###$_$`#####${$7#3###$8$`#####${$1#9###$2$[#'###$]$5#5###$6$[#'###$]$;#.###$<$`#####${$^#%###$_$;#.###$<$`#####${$^#%###$_$+#1###%.#5#'###&;$>#*###$?$?#%###(^$_#$###$`########;###%###$=#+#(####4$6#+###$8#2#5###$(#@#+####]$(#@###$)#?#%###&'$(#@###$)$?#)###$@#7#%###(*$^#%###$_$?#####'@#$#$####^$@#(###$[#'#5###'##)#+####^$;#.###$<$7#3###$8#7#'####9$=#+###$>#*#+###${$^#%###$_#$#.####,#.#8####?$)#$###)8$;#.###$<#_#.###&`$8#2###$9#1#'###%`$=#+###$>#*#.###+4$@#(###$[#'#3####1#~#%###(.$.#(###(0$0#:###$1$##1###(9$6#$###&2#]#(###$0#:#(###',$.#;###$0#:#####(8$[#'###$]#&######)#&#)###$:$[#'###$]#&#%###%*#=#$###$=#+#`####@$(#,###1`$>#*###$?#)#+###%6#}#6###,*$8#2###$9#&#)####0#$#,###*[$)#?###$*$(#####$]#,#7###$1$_#$###$`#4#%###%@$'#&###.^$)#*###%~$$#_###$%#<#####2@#~#9###'_$>#&###75#,#(###&6#2#$###&{$]#&###$^#'#+###(1$'#*###5?#^#,###+,#+#%###'&#5#,###,2$<#$###)5$]#&###$^#%#####37$?#)###$@#(#.###,+#;#&###$*#>#$###.,$1#9###$2#`#3###1%$@#'###,~$:#&###;'$<#,###$=#,#.###%,$&#6###4_#4#$###0~$^#%###$_#$#'###:@#3#%###$(#@#3###|}$>#*###$?#)#'###$##&#,###2:$(#&##$(_$1#+###*7$@#(###$[$##+###']$:#(###$]#&#0###6.#&#9####+$'#[###$(#8#.###82#{#)###<~#_#*###2:#2#(###^_$5#'###&]#=#)###]$$,#%###^>$(#4###2?#{#~$###|####$###$###$####$#<#####~'#`#%###;$$?#$##$'4$0#&###~{$1#9###$2#&#'###63$$#,##$9*$]#&###$^#%#.##$(2$&#0##%{>#4#(##%[5#&#$###$*#>#0###.'$.#2##*;{#<#$##,}*#_#5#$.*}#+#0#&@>1$0#1".toList
def d335:List d1:=
  N5.d86 d334.n0 4830 "#@#<#9#6#4#2#0#.#+#*#)#(#(#'#'#&#&#%#%#%#%#%#$#$#$".toList
def row070:d3:= {
  height:= d334,
  goods:= d333,
  layers:= d335
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d332:d99 row070 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d59:
    ∀ n j:ℕ,1 ≤ 70 ∧ 70 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 70 ≤ p ∧ p ∣ Nat.choose n 70 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d332 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d338:d5:= { i:= 71,r:= 23,s:= 49,n0Power10:= 10 }
def d337:List d4:=
  N5.d85 [310099046050410134595248517544900860945219912203770607472436013921214663435277507542050585916340857783870646043972066866105314380280631540637612044158113808587848830893429901009518426573920734448997] 0 "###&{$[#(###$]$;#0###$<$`#$###${$^#&###$_$?#*###$@$[#(###$]$7#4###$8$`#$###${$^#&###$_$[#(###$]$`#$###${$[#(###$]$[#(###$]$^#&###$_$[#(###$]$[#(###$]$?#*###$@$[#(###$]$^#&###$_$5#6###$6$`#$###${$;#0###$<$^#&###$_$9#2###$:$=#,###$>$;#0###$<$?#*###$@$[#(###$]$=#,###$>$[#(###$]$`#$###${$[#(###$]$^#&###$_$[#(###$]$`#$###${$[#(###$]$5#6###$6$[#(###$]$[#(###$]$^#&###$_$?#*###$@$=#,###$>$9#2###$:$[#(###$]$)#@###$*$`#$###${$^#&###$_$;#0###$<$;#0###$<$`#$###${$=#,###$>$3#8###$4$7#4###$8$`#$###${$^#&###$_$`#$###${$=#,###$>$?#*###$@$;#0###$<$^#&###$_$`#$###${$7#4###$8$`#$###${$1#:###$2$[#(###$]$5#6###$6$[#(###$]$;#0###$<$`#$###${$^#&###$_$;#0###$<$`#$###${$^#&###$_$9#2###$:$;#0###$<#:#(###%:$]#'###$^$^#&###$_#1#*####=#2#(###&0$`#$###${$4#$###%+#,#(####1$[#(###$]#*#<####}$>#+###$?$)#$###&2$)#@###$*$?#*###$@$^#&###$_#(#2###&1$_#%###$`$`#$###${###&###&{$[#(###$]#'#&###%8$*#?###$+#>#,####]$<#.###$=$7#4###$8$[#(###$]#<#0###%0$_#%###$`#8#0####|$*#$###)8$<#.###$=#_#0###&_$9#2###$:#1#(####~#1#$###$,$[#(###$]#@#(###%%$>#$###)>$_#%###$`#+#0####4$##%###'>#&#$####;$[#(###$]#'#*###&8$1#:###$2$##2###(8$`#$###${###&####3$`#$###${#%#0####7#;#(###',$0#;###$1#:#$###(7$]#'###$^#&#$####(#'#)###$:#1#'###&~#>#$###$=#,#`####:$^#&###$_#%#0###.,#8#1####}$?#*###$@#)#,###%5#~#6###,*$9#2###$:$9#*###+$$*#?###$+$(#$###$[#.#7###$1$`#$###${#4#&###%1$?#*###$@#)#&###15$%#_###$&#<#$###()$*#7###+9$##9###'_$?#&###5{$]#'###$^#&#(###&*$`#$###${###2###%#$^#&###$_#'#,###(0$(#*###5?#_#,###${###(####,$=#'###)'#,#%###'&#6#,###,'###+####,$=#$###)#$`#$###${#5#&###3_$?#)###.}#<#&###$*#?#$###.1$.#<###$0#`#4###1$$[#'###%_$?#*###$@#&#$###(4$;#&###;'$=#,###$>#+#0###%+$'#6###48$`#$###${###(###.4$_#%###$`#$#(###:?#4#%###$(#[#3###|}$?#*###$@#0#(####~#'#,###2:$)#&###$8#3#6##$&%#7#&####@$>#+###$?#*#&###)1$[#(###$]$##,###'[$;#(###$]#'#0###6.#'#9###^9#<#'###3(#`#*###`*#}#%###1+$6#'###&]#>#)###]$$.#%###?(#`#$###'9$)#4###+[#{#$###'}#|#~$###}########$#=#####~'#{#%##$(`$6#.###07$=#,###$>#%#$##$*0$2#9###$3#&#(###62$%#,###,.#6#'##$.|$^#&###$_#%#0##$(1$'#0##(>'#'#$###$*#?#0###.'$0#2##6:&#`#5###3($##$#$,^^#,#0".toList
def d339:List d1:=
  N5.d86 d338.n0 4970 "#>#:#7#4#2#0#.#+#*#)#(#'#'#&#&#&#%#%#%#%#$".toList
def row071:d3:= {
  height:= d338,
  goods:= d337,
  layers:= d339
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d336:d99 row071 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d60:
    ∀ n j:ℕ,1 ≤ 71 ∧ 71 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 71 ≤ p ∧ p ∣ Nat.choose n 71 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d336 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d342:d5:= { i:= 72,r:= 23,s:= 49,n0Power10:= 12 }
def d341:List d4:=
  N5.d85 [] 0 "###&}$@#*###$[$|#####$}$|#####$}$`#%###${$^#'###$_$`#%###${$|#####$}$^#'###$_$`#%###${$|#####$}$[#)###$]$|#####$}$|#####$}$^#'###$_$|#####$}$`#%###${$[#)###$]$^#'###$_$|#####$}$|#####$}$|#####$}$`#%###${$7#5###$8$|#####$}$`#%###${$^#'###$_$|#####$}$[#)###$]$|#####$}$|#####$}$;#1###$<$|#####$}$?#+###$@$[#)###$]$5#7###$6$|#####$}$|#####$}$|#####$}$;#1###$<$[#)###$]$^#'###$_$`#%###${$[#)###$]$[#)###$]$.#=###$0$|#####$}$=#.###$>$|#####$}$`#%###${$7#5###$8$|#####$}$|#####$}$?#+###$@$=#.###$>$?#+###$@$;#1###$<$^#'###$_$|#####$}$`#%###${$[#)###$]$|#####$}$|#####$}$[#)###$]$|#####$}$|#####$}$^#'###$_$;#1###$<$`#%###${$^#'###$_$|#####$}$|#####$}$`#%###${$[#)###$]#3#'###%6#3#(###$##|#%###$3#9#,####|$##$###%6$`#%###${#$#%####&$]#(###$^#*#=###$?###@####*$@#%###'&$*#@###$+$|#####$}#,#1###);#&#'####*${#$###$|###'###&`$=#(###'0$+#?###$,#>######[$=#.###$>$[#####$|$]#(###$^#*#####$_$`#%###${#8#1####{$+#$###)~${#$###$|###+###&'$:#2###$;#1#)####}${#$###$|$=#.###$>#*#1###+)$`#%###${#+#1###&,$$#%###$^#'#$####;$]#(###$^#'#+####;###)###%[$7#5###$8$######(7${#$###$|###'###$5#{#(###$0#<#(###&1$?#+###$@$'#.###)&$@#*###$[#8#%###$>$^#'###$_#&#'###&]#.#`####:$_#&###$`#%#1###+_#7#@###$3#9#1####_$_#&###$`#1#####0;$:#2###$;$9#####+6$_#&###$`#%#7####=#0#7###$1${#$###$|#4#'###%0$9#*###3)$&#_###$'#<#%###(($+#7###+9$$#9###'_$@#&###5{$^#'###$_#&#)####`$[#)###$]#(######8#4#$###&{$_#&###$`#'#####(.$@#*###$[$$#%###2{$9#'###%}$]#(###$^#'#1###+<#7#,####9$3#4###)>#1#)###$@$`#%###${#*#####($$_#%###5+$@#)###.}#=#&###$*#@#$###.1$0#<###$1$7#5###$8#.#1###.7$]#'###,~$<#&###;($=#.###$>#,#####%*$(#6###48${#$###$|###)###.3$`#%###${#$#)###0`$<#0###$=#8#####,0#]#3###}&$^#'###$_#&######@#(#,###&;$:#.###,~$*#&##$':#8#&####@$*#+###+$$]#(###$^$##.###'@$<#(###$]#(#0###47$+#?###$,#4######9#(#9####+$)#[###$*#8#1###80#}#)###,_#=#'###3(#{#*###2:#4#(###7<#~#%###1+$7#'###'=$%#9###$?#+#(###?6$0#%###1<$;#(###7%$*#4###+[#|#$###'}#}#~####~#}#####1_#|$#####}#_#)##$*2$[#$###9_$7#.###9:$2#&###'$$=#.###$>#,#####_*$3#9###$4#&#)###0)$_#&###$`###%###2:#7#'##$.|$_#&###$`#%#1###>=$7#$###$9#3#3###*7#7$%###]:$(#$##$:;$6#*###*7#|#.###8=#6#(##%,($@#&###80#(#$###$*#@#0##$*4$<#'##',9#$#$##%#$$$#.###$<#0#9###34#>#$##'1|$8#4###$9#0#)##(8?#(#?###$$#{#5##&;4$7#%##(8+$9#)".toList
def d343:List d1:=
  N5.d86 d342.n0 5112 "#`#[#=#:#8#5#4#2#0#.#,#+#*#)#(#(#'#'#&#&#&#%#%#%#%#%#$#$".toList
def row072:d3:= {
  height:= d342,
  goods:= d341,
  layers:= d343
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d340:d99 row072 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d61:
    ∀ n j:ℕ,1 ≤ 72 ∧ 72 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 72 ≤ p ∧ p ∣ Nat.choose n 72 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d340 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d346:d5:= { i:= 73,r:= 24,s:= 50,n0Power10:= 11 }
def d345:List d4:=
  N5.d85 [] 0 "###'#$?#,###$@$|#$###$}$|#$###$}$`#&###${$^#(###$_$`#&###${$|#$###$}$^#(###$_$`#&###${$|#$###$}$[#*###$]$|#$###$}$|#$###$}$^#(###$_$|#$###$}$`#&###${$[#*###$]$^#(###$_$|#$###$}$|#$###$}$|#$###$}$`#&###${$7#6###$8$|#$###$}$`#&###${$^#(###$_$|#$###$}$[#*###$]$|#$###$}$|#$###$}$;#2###$<$|#$###$}$?#,###$@$[#*###$]$5#8###$6$|#$###$}$|#$###$}$|#$###$}$;#2###$<$[#*###$]$^#(###$_$`#&###${$[#*###$]$[#*###$]$.#>###$0$|#$###$}$=#0###$>$|#$###$}$`#&###${$7#6###$8$|#$###$}$|#$###$}$?#,###$@$=#0###$>$?#,###$@$;#2###$<$^#(###$_$|#$###$}$`#&###${$[#*###$]$|#$###$}$|#$###$}$[#*###$]$|#$###$}$|#$###$}$^#(###$_$;#2###$<$`#&###${$^#(###$_$|#$###$}$|#$###$}$`#&###${$[#*###$]$^#(###$_$|#$###$}#&#4###$}$|#$###$}$4#&###%)$^#(###$_#8#2###$+$@#+###$[$)#$###&0$+#@###$,$|#$###$}$;#2###$<#(#$###&.${#%###$|$`#&###${###(###%[#'#$####^$^#(###$_#3#8###%@$,#?###$.#>#$####@$>#.###$?$|#$###$}$[#*###$]#*#$###$5$_#'###$`$`#&###${#=#$###(|$>#.###$?#_#2###&]$;#2###$<#^#*####|$|#$###$}$=#0###$>#*#2###$6$@#$###)>${#%###$|#+#2####2$%#%###%`$%#%###$^#(#$####;$^#(###$_#'#,####:#$#)###%[$8#5###$9$##$###(6$|#$###$}###(####1$|#$###$}#%#$####5#=#(###&_#1#*####4$2#;###$3#:#$###(5$_#'###$`#8#&###$=$_#'###$`#&#(###%'#@#$###$=#0#`####:$`#&###${#%#2###$~$5#'###)_#8#@###$3#:#1####_$`#&###${#1#$###%3$$#6###)*$(#)###&#$;#2###$<$9#$###*~$,#?###$.$(#&###$?#1#7###$1$|#$###$}#4#(###%.$[#*###$]#)#(###,4$,#*###%~$'#_###$(#^#&###('$,#7###+9$%#9###$}###%###%{$[#&###5{$_#'###$`#&#*####_$]#)###$^#(#$####7$|#$###$}###$###$}$`#&###${#'#$###(,$[#*###$]#)#&###3|#{#,###$%$]#)###$^#~#(###(3#0#%###'&#8#,###*+#2#)###$@${#%###$|#*#$###'7$|#$###$}#5#(###3]$]#)###$^#(#2###,(#>#&###$*#[#$###.,$4#9###$5#`#6###0~$^#'###%_$[#*###$]#&#&###(2$=#&###4`$$#%###),$?#,###$@#,#$###%)$)#6###48$|#$###$}###*###.2${#%###$|#$#*###0_$=#0###$>#8#$###+(#6#%###$(#^#3###|}$[#*###$]#0#*####|#)#,###2:$+#&###$8#5#6##$&%#9#&####@$@#+###$[#*#(###).$^#(###$_$##0###'?$=#(###$]#)#0###47$,#?###$.#4#$####8#)#9####+$*#[###$+#8#2###8.#~#)###,_#>#'###([$+#@###$,#;#$###*(#|#*###2:#5#(###7<$##%###1+$8#'###&]#@#)####`$&#9###$?#,#(###?6$1#%###1<$<#(###28#|#$###'9$+#4###+[#}#$###'}#~#~###$##>#$###~&#}#%###;$$]#$###9_$8#.###07$?#,###$@#%#&###*2$3#&###'$$>#.###$?#,#$###_)$4#9###$5#&#*###0($`#&###${###&###'.$'#,###,.#8#'##$.|$`#&###${#%#2###|=#8$%###*<$)#0###:}$)#$##%0@#7#(##%[5#)#$###$*#[#0###.'$2#2###|0$=#'##)>;#?#$##'1|$9#4###$:#0#*##(9?#|#5###3($%#$##+@7$:#)#$$&1#0#0#&@>1$3#1".toList
def d347:List d1:=
  N5.d86 d346.n0 5256 "#]#>#;#8#6#3#2#0#.#+#*#)#)#(#'#'#&#&#&#%#%#%#%#%#$".toList
def row073:d3:= {
  height:= d346,
  goods:= d345,
  layers:= d347
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d344:d99 row073 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d62:
    ∀ n j:ℕ,1 ≤ 73 ∧ 73 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 73 ≤ p ∧ p ∣ Nat.choose n 73 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d344 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d350:d5:= { i:= 74,r:= 24,s:= 51,n0Power10:= 13 }
def d349:List d4:=
  N5.d85 [] 0 "###'%$}#$###$~$~#####%#$`#'###${$~#####%#$|#%###$}$`#'###${$^#)###$_$`#'###${$|#%###$}$^#)###$_$|#%###$}$`#'###${$^#)###$_$|#%###$}$;#3###$<$|#%###$}$9#5###$:$^#)###$_$|#%###$}$|#%###$}$|#%###$}$`#'###${$7#7###$8$|#%###$}$`#'###${$^#)###$_$|#%###$}$[#+###$]$|#%###$}$|#%###$}$;#3###$<$|#%###$}$?#.###$@$[#+###$]$5#9###$6$~#####%#$`#'###${$|#%###$}$~#####%#$`#'###${$|#%###$}$=#1###$>$`#'###${$^#)###$_$|#%###$}$|#%###$}$`#'###${$^#)###$_$|#%###$}$`#'###${$~#####%#$`#'###${$=#1###$>$?#.###$@$~#####%#$`#'###${$~#####%#$|#%###$}$[#+###$]$|#%###$}$[#+###$]$[#+###$]$;#3###$<$`#'###${$~#####%#$|#%###$}$?#.###$@$7#7###$8$|#%###$}$|#%###$}$`#'###${$[#+###$]$~#####%#$[#+###$]$9#5###$:$|#%###$}#8#%####>$}#$###$~###%####*###(####&$[#+###$]#*######9$`#'###${$3#####&+$8#6###$9$|#%###$}#.#3####9$+#1###'1$|#%###$}$`#'###${#######%@#(#$####^$_#(###$`#'#9###%?$.#?###$0$|#%###$}$~#####%#$|#%###$}#6#%###%%$|#%###$}#8#3####_$.#$###)8$?#.###$@#_#3###&[$<#2###$=#1#+####{$}#$###$~$`#####&'$[#$###&'$,#.###&:$|#%###$}#+#3####1$&#%###$~###&####{$&#%###$^#)#$###$&$}#$###$~#^#+###%?$9#5###$:$##%###$(#`#'###${#&#%###%4$}#$###$~#)######0$}#$###$~#%######4#>#(###&1$[#+###$]$'#1###(}$`#'###${#8#'###$<$`#'###${#&#)###%&$}#$###$~###+####,${#&###$|#%#3###+]#9#@###$3#;#1####_${#&###$|#[#%###%2$%#6###$2#<#$###'_$.#)###&#$<#2###$=$|#%###$}#+#%###)#$.#?###$0#>#'###$>#2#7###$1$}#$###$~#4#)####=$;#3###$<$}#####0)$.#*###%~$(#_###$)#<#'###(&$.#7###23$]#&###5{$`#'###${#&#+####^$^#)###$_#(#%####6$}#$###$~###%###$|${#&###$|#'#%###)&$4#:###$5#9#'###&.###&###.&$`#'###${#&#9####+$^#)###$_#~#)###(2#1#%###'&$@#,###$[#+#)####@#$#(###)<$[#+###$]#*#%###&}$?#.###$@$*#'###48$^#)###$_#2#3###,'${#&###$|#%#%###,8$5#9###$6$7#7###$8#.#3###.5$_#'###(1$`#&###'=$>#&###4`$%#%###),$@#,###$[#,#%###%($*#6###4_$=#$###'*$'#%###*]$|#%###$}#$#+###0^$>#0###$?#8#%###']###$###$_#(#$###6{${#&###$|#$#%###%]$5#&###3`${#&###$|#)#####'7$<#.###,~$,#&###$8#6#6###@:$;#,###17${#&###$|#]#'###)_$_#(###$`$##1###'>$>#(###06$;#0###(^$.#?###$0#4#%####7$5#9###$6#8#3###59#1#'###19#?#'###([$,#@###$.#?#%###)4$_#(###$`#'#7###_$$$#%###1+$9#'###&]#[#)###]$$2#%###1<$=#(###,@$0#>###$1#8#)###*#$,#4###+[#~#$###'}$##~###$$#>#%###1]#~$####$##~#####;.#~#%###1{$$#}###$%#@#'###+&$^#$###9_$9#.###9:$4#&###'$$?#.###$@#,#%###46$0#'###4>$5#9###$6#&#####0'${#&###$|###'###',$(#,###$:#4#4####}$$#?###$,#@#.###(8#9#'##$.|${#&###$|#%#####>;$}#$###$~###^###*%#9$%###*<$*#0###:}$*#$###)_#8#%##$,<$*#]###$+#7#%###&|$8#*###*7#~#.###8=#8#(##%+}$'#`###$(#_#)###+;#|#%###*~#&#*###$]#*#$###$*#]#0###.'$3#2###|0$>#'###&^$(#0##&)|#9#)###+'$^#)###$_#&#%###>`#&#$##$@$#7#)###.#$&#.###$<#2#9###34#@#$##$;{#)#6##%@$$:#4###$;#0#+####^$:#+##%01$'#(##%,;#;#+###||#*#?###$$#}#5###3($&#$##&+.$9#%##%[(#4#$##$){$2#*##$.+$'#`###$(#_#####,_$;#)##,*@#]#(##$_;$3#2##@$##1#0#&@>1$4#1".toList
def d351:List d1:=
  N5.d86 d350.n0 5402 "#}#_#[#>#;#9#7#5#3#2#1#.#,#+#+#*#)#(#(#'#'#'#&#&#&#%#%#%#%#%#%".toList
def row074:d3:= {
  height:= d350,
  goods:= d349,
  layers:= d351
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d348:d99 row074 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d63:
    ∀ n j:ℕ,1 ≤ 74 ∧ 74 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 74 ≤ p ∧ p ∣ Nat.choose n 74 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d348 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d354:d5:= { i:= 75,r:= 24,s:= 51,n0Power10:= 13 }
def d353:List d4:=
  N5.d85 [] 0 "###''$~#$###%#$|#&###$}$`#(###${$~#$###%#$|#&###$}$`#(###${$^#*###$_$`#(###${$|#&###$}$^#*###$_$|#&###$}$`#(###${$^#*###$_$|#&###$}$;#4###$<$|#&###$}$9#6###$:$^#*###$_$|#&###$}$|#&###$}$|#&###$}$`#(###${$7#8###$8$|#&###$}$`#(###${$^#*###$_$|#&###$}$[#,###$]$|#&###$}$|#&###$}$;#4###$<$|#&###$}$?#0###$@$[#,###$]$5#:###$6$~#$###%#$`#(###${$|#&###$}$~#$###%#$`#(###${$|#&###$}$=#2###$>$`#(###${$^#*###$_$|#&###$}$|#&###$}$`#(###${$^#*###$_$|#&###$}$`#(###${$~#$###%#$`#(###${$=#2###$>$?#0###$@$~#$###%#$`#(###${$~#$###%#$|#&###$}$[#,###$]$|#&###$}$[#,###$]$[#,###$]$;#4###$<$`#(###${$~#$###%#$|#&###$}$?#0###$@$7#8###$8$|#&###$}$|#&###$}$`#(###${$[#,###$]$~#$###%#$[#,###$]$9#6###$:$|#&###$}$|#&###$}$^#*###$_$'#&###$5${#'###$|$*#$###&*$9#6###$:$|#&###$}$;#4###$<#(#&###'{${#'###$|#.#(###'%$`#(###${#'#$###%4$0#?###$1$|#&###$}$~#$###%#$|#&###$}#6#&###%$$}#%###$~$;#4###$<#7#$###(?$@#.###$[#_#4###&@$=#2###$>#^#,###$,#%#*####`$`#(###${#@#,###$}$]#$###)>$}#%###$~#+#4####0$'#%###$~#$#&###&0$`#(###${#'#0####8#&#)###%[$:#5###$;$:#&###(####%####4$~#$###%##)#$####.#^#$###$&#|#(###$0#?#(###&1$]#+###$^$'#2###(|${#'###$|#8#(###${#(#,###'&${#'###$|$^#*###$_#%#4###$|$7#'###,%$|#&###$}#1#&###&>#=#$###'_$0#)###&#$=#2###$>$|#&###$}#+#&###(~$0#?###$1$`#(###${#(#*###$&$~#$###%##4#*###$_#$#<####[$,#&###2]$)#_###$*#^#(###(%$0#7###+9$'#9###<.#3#(###$)$_#)###$`#(#&####5$~#$###%####&###${$|#&###$}#'#&###(*$^#*###$_#)#(###$$#'#6###1]${#'###$|#&#:###$$#'#(####,$[#'###.*$[#,###$]$@#*###*)$}#%###$~#*#&###&|$@#.###$[$*#(###47$_#)###$`#(#4###,&#@#&###$*#^#$###.1$3#<###$4#`#8###0|$`#'###%_$^#*###$_#&#(###(0$?#&###;'$[#,###$]#,#&###%'$+#6###48$~#$###%####,###.0$}#%###$~#$#,###0]$?#0###$@#8#&###+&#8#%###$(#`#3###8~$6#&###3`$|#&###$}#)#$####`#+#,###&;$=#.###,~$.#&###$8#7#6###@>$8#&###13$|#&###$}#6#(###)^$`#(###${$##2###'=$?#(###$]#+#0###47$0#?###$1#4#&####6$6#9###$7#8#4###8+$$#)###,_#@#'###([$.#@###$0#?#&###*&#~#*###2:#7#(###^_$:#'###&]#]#)####`$(#9###$?#0#(###?6$3#%###1<$>#(###28#~#$###'9$.#4###2?$$#~###$%#}#&###1[$#$####$$#~#$###;,$##%###$3#<#2###08$%#}###$&#@#(###+%$_#$###7,#'#1###3&$[#,###$]#%#(###*0$5#&###'$$@#.###$[#,#&###_'$6#9###$7#&#$###0&$|#&###$}###(###*~#[#.##$55$|#&###$}#%#$###>:$~#$###%####_###3=$+#0###:}$+#$###)_#9#%##$3[$9#*###*7$##.###8=#9#(##%+}$(#`###$)#_#*###+:#}#%###*~#'#*###$]#+#$###$*#^#0###.'$4#2###|0$?#'###&^$)#0##$~@#`#,##&{$#8#)###.#$'#.###$<#3#9###34#[#$##$;{#*#6##%@$$;#4###$<#0#,##%}&$>#,##%:9#+#?###$$#~#5###3($'#$##(~4#5#$##%6'$(#`###$)#'#$###,^$<#)##,*@#^#(##$_;$4#2###19#8#2##?>6#2#0#&@>1$5#1".toList
def d355:List d1:=
  N5.d86 d354.n0 5550 "#|#^#?#<#:#7#5#3#2#0#.#,#+#*#)#)#(#'#'#'#&#&#&#%#%#%#%#%#$#$#$".toList
def row075:d3:= {
  height:= d354,
  goods:= d353,
  layers:= d355
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d352:d99 row075 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d64:
    ∀ n j:ℕ,1 ≤ 75 ∧ 75 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 75 ≤ p ∧ p ∣ Nat.choose n 75 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d352 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d358:d5:= { i:= 76,r:= 25,s:= 52,n0Power10:= 12 }
def d357:List d4:=
  N5.d85 [] 0 "###')$}#&###$~%$#####%%$[#.###$]$~#%###%#%$#####%%$[#.###$]$^#+###$_%$#####%%$~#%###%#$`#)###${$[#.###$]$~#%###%#%$#####%%$~#%###%#%$#####%%$~#%###%#$`#)###${$~#%###%#$|#'###$}$`#)###${$~#%###%#$|#'###$}$|#'###$}$`#)###${$^#+###$_$|#'###$}%$#####%%$|#'###$}$=#3###$>%$#####%%$~#%###%#$|#'###$}%$#####%%$|#'###$}$=#3###$>$`#)###${$^#+###$_$|#'###$}%$#####%%$~#%###%#$`#)###${$[#.###$]$~#%###%#$[#.###$]$|#'###$}$|#'###$}%$#####%%$^#+###$_%$#####%%$[#.###$]$~#%###%#$`#)###${$~#%###%#$`#)###${$~#%###%#$|#'###$}$[#.###$]$|#'###$}$[#.###$]%$#####%%$~#%###%#%$#####%%$~#%###%#%$#####%%$;#5###$<$^#+###$_%$#####%%$~#%###%#$|#'###$}%$#####%%$|#'###$}$[#.###$]$|#'###$}$|#'###$}$^#+###$_$|#'###$}$`#)###${#`#+###&%%##$###%$$4#'###(}$~#%###%##$#)####>$+#$###&{#*#$####^${#(###$|#'#;###&_$^#+###$_$[#.###$]#@#'####]${#(###$|#*#%###$2$|#'###$}#}#####$+$1#$###)8$[#.###$]#,#5####:#.#*###&($>#2###$?#1#.####_%##$###%$$,#%###))$0#.###&:#]#%###$3#=#<####{$(#%###$~#%#&####{$(#%###$^#+#$####;${#(###$|#'#1###&,$;#5###$<$##'###'~#$#%####:$6#$###%)$}#&###$~#%#%####2#@#(###&1$^#+###$_#?#3###(~$_#*###$`#8#)###$:#6#'###&~#^#$###$=#3#`####:$}#&###$~#%#####+@#;#@###$3#=#1####_$}#&###$~#)#'###%0$'#6###$2#>#$###*_$>#2###$?$|#'###$}#+#'###(}$1#?###$2$`#)###${#(#+###$%%##$###%$#4#+###$^#%#<####3$=#*###0*$1#*###%~$*#_###$+#<#)###($$1#7###+9$(#9###$}#&#%###%{$_#&###5{$|#'###$}#&#.####[$`#)###${#(#'####4#8#$###&{$}#&###$~#'#'###)$$6#:###$7#9#)###&+#%#&###.&$|#'###$}#&######)$`#)###${#~#+###(0#3#%###'&$]#,###$^#+#+####>#&#(###'@#5#)###$@$~#%###%##*#'###'_$}#&###$~#%#)###31$`#)###${#2#5###,%#[#&###$*#_#$###.,$7#9###$8$7#9###$8#.#5###.3${#'###(1$|#&###'=$@#&###4`$'#%###).$[#.###$]#,#'###%&$,#6###48%##$###%$###.###..$~#%###%##$#.###0[$@#0###$[#8#'###'@#%#$###$_#*#$###$7#9#%###:'$7#&###3`$}#&###$~#0#%####_#,#,###&;$>#.###,~$0#&##$':#<#&####@$^#+###$_#*#%###)*${#(###$|$##3###'<$@#(###$]#,#0###47$1#?###$2$|#'###$}#8#5###8*$%#)###,_#[#'###)1$2#'###*^$##*###`*$&#%###1+$;#'###'=$)#9###$?#1#(###?6$4#%###1<$?#(###,@$2#>###$3#8#+###)}$0#4###+[$$#$###'}$%#~###$&#}#'###1@$$$####$%#~#%###;+$$#%###$3#=#2###9=$`#$###9_$;#.###9:$6#&###'$$[#.###$]#,#'###_&$7#9###$8#&#%###0%$}#&###$~###)###'*$*#,###&[#]#.###(8#;#'##$.|$}#&###$~#%#%###>9%##$###%$###`###*##;$%###*<$,#0###:}$,#$##$56$,#]###$.#7#'###&`$:#*###*7$$#.###8=#:#(##%,(#5#&###80#,#$###$*#_#0###.'$5#2###|0$@#'##',9#(#$##$@$#9#)###.#$(#.###$<#4#9###34#]#$##'1|$<#4###$=#0#.####2#$#$####4$<#+##(7_#,#?###$$$##5##&;4$;#%##(+,$)#`###$*#_#%###,]$=#)#$$&1#3#0".toList
def d359:List d1:=
  N5.d86 d358.n0 5700 "#`#[#=#:#7#5#3#1#0#,#+#*#)#)#(#'#'#&#&#&#%#%#%#%#%#$#$#$".toList
def row076:d3:= {
  height:= d358,
  goods:= d357,
  layers:= d359
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d356:d99 row076 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d65:
    ∀ n j:ℕ,1 ≤ 76 ∧ 76 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 76 ≤ p ∧ p ∣ Nat.choose n 76 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d356 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d362:d5:= { i:= 77,r:= 25,s:= 53,n0Power10:= 11 }
def d361:List d4:=
  N5.d85 [] 0 "###'+$|#(###$}%$#$###%%$[#0###$]$~#&###%#%$#$###%%$[#0###$]$^#,###$_%$#$###%%$~#&###%#$`#*###${$[#0###$]$~#&###%#%$#$###%%$~#&###%#%$#$###%%$~#&###%#$`#*###${$~#&###%#$|#(###$}$`#*###${$~#&###%#$|#(###$}$|#(###$}$`#*###${$^#,###$_$|#(###$}%$#$###%%$|#(###$}$=#4###$>%$#$###%%$~#&###%#$|#(###$}%$#$###%%$|#(###$}$=#4###$>$`#*###${$^#,###$_$|#(###$}%$#$###%%$~#&###%#$`#*###${$[#0###$]$~#&###%#$[#0###$]$|#(###$}$|#(###$}%$#$###%%$^#,###$_%$#$###%%$[#0###$]$~#&###%#$`#*###${$~#&###%#$`#*###${$~#&###%#$|#(###$}$[#0###$]$|#(###$}$[#0###$]%$#$###%%$~#&###%#%$#$###%%$~#&###%#%$#$###%%$;#6###$<$^#,###$_%$#$###%%$~#&###%#$|#(###$}%$#$###%%$|#(###$}$[#0###$]$|#(###$}$|#(###$}$^#,###$_$|#(###$}$`#*###${$^#,###$_$9#8###$:$~#&###%#%$#$###%%#8#(###&9%##%###%$$?#*###'9#+#$####^$|#(###$}#3#<###&^#2#+####^$]#.###$^$|#(###$}$[#0###$]#+#&###$1$}#'###$~%$#$###%%#7#&###(=$]#.###$^#_#6###&>$?#2###$@$[#0###$]$`#*###${$%#&###%+$_#$###)`$`#(###'%#&#&####{$)#%###$^#,#$####;$6#(###()$<#5###$=$##(###(2%$#$###%%###&####+%$#$###%%#%#&####1#[#(###',$6#;###$7#:#(###(1$}#'###$~#&#*###$_$[#,###&>#_#$###$=#4#`####:$~#&###%##%#$###$`$9#'###++#>#1####_$~#&###%##1#(###%.$(#6###)*$2#)###&#$?#2###$@#1#(####3$)#$###*7$2#?###$3$(#*###$;#5#7###$1%$#$###%%#4#,###$]#&#<####3$`#*###${#)#&###,0$2#*###%~$+#_###$,#^#*###29$)#9###$}#'#%###%{$`#&###5{$}#'###$~#&#0####@${#)###$|#(#(####5#7#&###&_$~#&###%##'#(###(($`#*###${#)#*###&>#&#&###0($##,###$%$##)###$&#~#'###)'#4#%###'&#<#,###*+#6#)###$@%##%###%$#*#(###'3%$#$###%%#5#,###3{$>#3###$?#2#6###,$#]#&###$*#`#$###.,$8#9###$9#`#:###3?$`#*###${#&#$###(,$[#&###4`$(#%###),$^#,###$_#,#(###6{#;#$###0~%##%###%$#$#0###0@$[#0###$]#8#(###+$#:#%###$(#|#3###|}$`#*###${#0#&####^#.#,###&;$?#.###,~$1#&###$8#9#6##$'1$8#+###*7$|#(###$}$##4###';$|#(###$}#'#6###41$2#?###$3#>#(###:'$&#)###5)$7#'###*^$$#*###2:#9#(###7<$'#%###1+$<#'###&]${#)###$|#(#6###@'$5#%###1<$@#(###28$$#$###'9$1#4###2?$&#~###$'#>#(###28$'#$###;6$%#%###;$${#$###9_$<#.###07$^#,###$_#%#$###*,$7#&###'$$]#.###$^#,#(###_%$8#9###$9#&#&###0$$~#&###%####*###')$+#,###&[#^#.###(8#<#'##$.|$~#&###%##%#&###@%#&#3###*7#<$%###*<$.#0###:}$.#$##$56$.#]###$0#7#(###01$%#.###8=#;#(##%+}#=#`###87#.#$###$*#`#0###.'$6#2##&#_#|#,##';%#^#$##'1|$=#4###$>#3#0##(|@$)#$##+58$*#`###$+#_#&###,[$>#)#$$&1#4#0#&@>1$7#1".toList
def d363:List d1:=
  N5.d86 d362.n0 5852 "#]#>#;#8#5#3#1#0#,#+#*#)#(#(#'#'#&#&#%#%#%#%#%#$#$".toList
def row077:d3:= {
  height:= d362,
  goods:= d361,
  layers:= d363
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d360:d99 row077 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d66:
    ∀ n j:ℕ,1 ≤ 77 ∧ 77 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 77 ≤ p ∧ p ∣ Nat.choose n 77 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d360 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d366:d5:= { i:= 78,r:= 25,s:= 54,n0Power10:= 10 }
def d365:List d4:=
  N5.d85 [] 0 "###'.%%#$###%&%$#%###%%%&#####%'%&#####%'%&#####%'$~#'###%#%&#####%'$|#)###$}%&#####%'$`#+###${$|#)###$}$|#)###$}%&#####%'$^#.###$_$|#)###$}%&#####%'$.#^###$0$|#)###$}$|#)###$}%&#####%'%&#####%'$|#)###$}%&#####%'$`#+###${$[#1###$]$~#'###%#%$#%###%%%&#####%'$|#)###$}$~#'###%#$`#+###${$[#1###$]$5#=###$6$~#'###%#$`#+###${%&#####%'%&#####%'$~#'###%#%$#%###%%$~#'###%#%&#####%'$9#9###$:$|#)###$}$=#5###$>%$#%###%%$[#1###$]%&#####%'$^#.###$_%&#####%'$|#)###$}$`#+###${$~#'###%#%&#####%'%$#%###%%$|#)###$}%&#####%'$~#'###%#$[#1###$]%$#%###%%%&#####%'$|#)###$}$~#'###%#%$#%###%%%&#####%'$[#1###$]$|#)###$}%&#####%'$|#)###$}$~#'###%#%$#%###%%$|#)###$}$|#)###$}$~#'###%#%$#%###%%$~#'###%#$[#1###$]%&#####%'%&#####%'%&#####%'$`#+###${###7###&:$~#'###%##.#####$%#$#&###%|$^#(###'0$3#?###$4#>#####$:#0#+####9$^#.###$_$|#)###$}#6#)###$}%$#%###%%#8#7####@$3#$###)8$^#.###$_#?#7###&=$@#2###$[#1#1####]%%#$###%&$`#####,>%$#%###%%#+#####'{#.#$####;$}#(###$~#'######5#)#)###%{$8#:###$9$######'|#&#%####4$>#$###%1%##&###%$###'###'(${#*###$|#:#####(0$~#'###%##8#####$8$~#'###%##&#.###&<#5#`####:%##&###%$#%#####.%#?#1####_%##&###%$#)#)###05$@#2###$[$|#)###$}#+#)###({$3#?###$4#>#####%{%%#$###%&#4#####$[#'#<####3${#*###$|#)#####1,$,#_###$.#<#####'~$3#7###+9$*#9###'_${#&###5{$~#'###%####1###&##:#$###&{%##&###%$#'#)###('${#*###$|#)#####3]$_#,###$`$~#'###%##'#####+6#=#,###+}%$#%###%%#*#####']#.#&###50$|#)###$}#(#7###,##^#&###$*#{#$###.1$6#<###$7#`#;###0_$}#'###,~$]#&###;'$_#,###$`#,#)###%$$0#6###48%%#$###%&###1###.+%$#%###%%#$#####0?$]#0###$^#.#)###+##;#%###$(#}#3###8~$9#&###4'$~#'###%##&#)###')$@#.###,~$2#&###$8#:#6##$&%#>#&####@$2#+###+$$}#(###$~$######':$}#(###$~#'#7###40$3#?###$4$|#)###$}#8#####8($'#)###5)$4#'###*^$%#*###2:#:#(###7<$(#%###1+$=#'###&]#`#)###]$$6#%###1<$[#(###7%$2#4###+[$&#$###'}$'#~###$(#>#)###27$(#$###;6$&#%###;$$|#$###9_$=#.###>[#9#(###_?$9#9###$:#&#'###?5#=#'##$.|%##&###%$#%#'###@$#'#3###4'$0#0##%3$$&#.###8=#<#(##%+}#|#`###87#0#$###$*#{#0###.'$7#2###|0$]#'##(~:#;#)###?$#_#$##'1|$>#4###$?#0####(9:$%#5#$568#$#&#&:4[$8#1".toList
def d367:List d1:=
  N5.d86 d366.n0 6006 "#@#<#9#6#4#2#0#,#+#*#)#(#'#'#&#&#&#%#%#%#%".toList
def row078:d3:= {
  height:= d366,
  goods:= d365,
  layers:= d367
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d364:d99 row078 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d67:
    ∀ n j:ℕ,1 ≤ 78 ∧ 78 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 78 ≤ p ∧ p ∣ Nat.choose n 78 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d364 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d370:d5:= { i:= 79,r:= 26,s:= 55,n0Power10:= 10 }
def d369:List d4:=
  N5.d85 [] 0 "###'1%$#&###%%%$#&###%%%&#$###%'%&#$###%'%&#$###%'$~#(###%#%&#$###%'$|#*###$}%&#$###%'$`#,###${$|#*###$}$|#*###$}%&#$###%'$^#0###$_$|#*###$}%&#$###%'$.#_###$0$|#*###$}$|#*###$}%&#$###%'%&#$###%'$|#*###$}%&#$###%'$`#,###${$[#2###$]$~#(###%#%$#&###%%%&#$###%'$|#*###$}$~#(###%#$`#,###${$[#2###$]$5#>###$6$~#(###%#$`#,###${%&#$###%'%&#$###%'$~#(###%#%$#&###%%$~#(###%#%&#$###%'$9#:###$:$|#*###$}$=#6###$>%$#&###%%$[#2###$]%&#$###%'$^#0###$_%&#$###%'$|#*###$}$`#,###${$~#(###%#%&#$###%'%$#&###%%$|#*###$}%&#$###%'$~#(###%#$[#2###$]%$#&###%%%&#$###%'$|#*###$}$~#(###%#%$#&###%%%&#$###%'$[#2###$]$|#*###$}%&#$###%'$|#*###$}$~#(###%#%$#&###%%$|#*###$}$|#*###$}$~#(###%#%$#&###%%$~#(###%#$[#2###$]%&#$###%'%&#$###%'%&#$###%'$`#,###${$;#8###$<$[#2###$]%&#$###%'#1#*###$&#%#&###%|$~#(###%##'#(###%0$4#?###$5%&#$###%'$^#0###$_$|#*###$}#6#*###$|%%#%###%&#8#8####?$4#$###)8$_#.###$`#_#8###&<$[#2###$]#1#2####[#9#$###$,$~#(###%##@#2###$_${#$###)>%%#%###%&$4#$###'`#0#$####;$~#(###%##'#$####4#*#)###%{$9#:###$:$##$###'{#'#%####4%&#$###%'###$####)%&#$###%'#%#(####.#^#(###',$8#;###$9#:#$###(.%##'###%$#,#$###$7#9#'###&~#{#$###$=#6#`####:%$#&###%%#%#$###.$#@#1####_%$#&###%%#)#*###%+$*#6###,*$[#2###$]$|#*###$}#+#*###(`$4#?###$5$(#$###$9#7#7###$1%&#$###%'#4#$###$@#(#<####3$|#*###$}#)#$###,,$4#*###%~$.#_###$0#^#$###'}$4#7###+9$+#9###$}#)#%###%{$|#&###5{%##'###%$#&#2###$6#)#(###$8%&#$###%'###*###$]%$#&###%%#'#*###(&$2#*###(:#(#&###0($%#,###${$~#(###%##'#$###'2#6#%###'&#>#,###+}%%#%###%&#*#$###'1%&#$###%'#5#0###3<$}#)###$~#(#8###+~#_#&###$*#|#$###.1$7#<###$8#`#<###0^$~#'###%_$|#*###$}#&#&###(*$^#&###;'$`#,###${#+#*###%#$1#6###48%&#$###%'###2###.*%%#%###%&#$#$###0>$^#0###$_#.#*###*~#<#%###$(#~#3###8~$:#&###3~$|#*###$}#0#(####[#1#,###2:$3#&###$8#;#6##$&%%$#&###%%#]#&###)?$~#(###%#$##$###'9$~#(###%##'#8###4.$4#?###$5#>#*###^{#_#'###)1$9#'###*^$&#*###`*$)#%###1+$>#'###&]#{#)###]$$7#%###1<$]#(###28$&#$###'9$3#4###+[$'#$###'}$(#~###$)#>#*###}|$'#%##$(`$>#.###07$`#,###${#%#&###13#:#(###_?$:#9###$;#&#(###6($.#,###&[#`#.###(8#>#'##$.|%$#&###%%#%#(###@##(#3###4'$1#0##%{>#=#(##%+}#?#`###87#1#$###$*#|#0###.'$8#2###|0$^#'##%&9#~#,##&{$#<#)##($}$?#4###$@#3#$##(99$&#5###3($+#$#$,^^#6#0##),:#%#&##$_]###)#&89~$9#1".toList
def d371:List d1:=
  N5.d86 d370.n0 6162 "#>#:#7#4#2#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$#$".toList
def row079:d3:= {
  height:= d370,
  goods:= d369,
  layers:= d371
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d368:d99 row079 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d68:
    ∀ n j:ℕ,1 ≤ 79 ∧ 79 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 79 ≤ p ∧ p ∣ Nat.choose n 79 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d368 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d374:d5:= { i:= 80,r:= 26,s:= 55,n0Power10:= 12 }
def d373:List d4:=
  N5.d85 [] 0 "###'3%##(###%$%$#'###%%%(#####%)%$#'###%%%&#%###%'%(#####%)$|#+###$}$|#+###$}%&#%###%'$`#.###${%(#####%)%&#%###%'$|#+###$}$;#9###$<$|#+###$}%&#%###%'$.#`###$0$|#+###$}$|#+###$}%&#%###%'%&#%###%'$|#+###$}%&#%###%'$`#.###${$[#3###$]%(#####%)%$#'###%%$~#)###%#%&#%###%'%$#'###%%%(#####%)$`#.###${$~#)###%#$|#+###$}%&#%###%'%&#%###%'$`#.###${%&#%###%'$~#)###%#%&#%###%'$|#+###$}$`#.###${%(#####%)%$#'###%%$[#3###$]%&#%###%'%(#####%)$|#+###$}%$#'###%%%&#%###%'%(#####%)$`#.###${%(#####%)$|#+###$}%&#%###%'%$#'###%%$~#)###%#$`#.###${$[#3###$]$;#9###$<%(#####%)%$#'###%%%(#####%)$|#+###$}%&#%###%'%&#%###%'$|#+###$}$;#9###$<%&#%###%'%$#'###%%%&#%###%'%(#####%)%$#'###%%$~#)###%#%&#%###%'%&#%###%'%$#'###%%$^#1###$_$|#+###$}%$#'###%%$|#+###$}$|#+###$}$~#)###%##%#'####:%##(###%$#'#%###%9$5#?###$6%(#####%)$[#3###$]$|#+###$}#7#+###$8%$#'###%%#}#'###$'$5#$###)~%'#$###%(#(#%###%{$]#2###$^#1#3###$'#*#*####8%$#'###%%$%#%###+^%&#%###%'$4#%###%(#)#&###&0%##(###%$#'#%####3#+#)###%'#$#'####=$?#5###$@$##%###'`#(#%####4%'#$###%(###%####(#$#$###$&$%#(###$0#_#(###&1$|#+###$}$'#%###(}$`#.###${#8#%###$6%$#'###%%#&#1###$|#|#$###$=#7#`####:%%#&###%&#%#%###&|###,###)|%%#&###%&#1#####+3$5#)###&#$]#2###$^$|#+###$}#+#+###(_$5#?###$6$(#%###$8#8#7###$1%'#$###%(#4######7$[#3###$]#2#####0#$5#*###%~$0#_###$1#<#%###'|$5#7###.7#*#%###%?%&#%###%'#$#%###58#8#(###$)$~#)###%##(#%####0#<#$###&{%%#&###%&#'#+###(%$}#*###$~#)#%###&;#)#&###.&$[#'###&*${#'###)'#7#%###'&#?#,###+}%&#%###%'#*#%###'@%%#&###%&#%#%###3+$~#)###%##2#9###+}#`#&###$*#}#$###.,$;#9###$<#`#=###0]%##'###,~$_#&###4`$+#%###).$`#.###${#,#+###$~$2#6###48%'#$###%(###3###.)%&#%###%'#$#%###0=$_#0###$`#8#+###,&$##3###8~$;#&###3`%%#&###%&#)######@#2#,###&;$]#.###,~$4#&##$':%%#&###%&#]#'###)>%##(###%$$##%###)0#%#0###,0$9#*###)*$5#?###$6$|#+###$}#8#%###8&$)#)###,_#`#'###)1$6#'###*^$'#*###2:#<#(###^_$?#'###'=$.#9###$?#5#(###?6$8#%###1<$^#(###,@$6#>###$7#8#%###)_$4#4###*[$;#9###$<#8#%###$8###%###%^$)#~###$*#}#####1<$($####$)#~#)###;'$(#%###$3#[#2###9=$~#$##$'4$:#&###'$$`#.###${#,#+###^~$;#9###$<#&#)###.}%%#&###%&###%###'&$0#,###&[#{#.##$55%%#&###%&#%#)###>5%'#$###%(#######~6$2#$##$5*#?#8###(4$>#*###*7$(#.###8=#>#(##%+}$.#`###$0#_#1###+5$&#%###*~#,#*###$]#2#$###$*#}#0##$*4$_#'##'*=$_#$##$[|#=#)###.#$,#.###$<#8#9###34#{#$##&*####8##$(|$@#4###$[#3#%##%+5#7#1##&0%#2#?###$$$'#5##&;4$?#%##(+,$.#`###$0#_#)###,>$[#)##0%1$9#2##@$##7#0##),:#&#&##$_]#$#)".toList
def d375:List d1:=
  N5.d86 d374.n0 6320 "#_#@#=#:#7#5#3#1#.#,#+#*#)#(#(#'#'#&#&#&#%#%#%#%#%#$#$#$".toList
def row080:d3:= {
  height:= d374,
  goods:= d373,
  layers:= d375
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d372:d99 row080 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d69:
    ∀ n j:ℕ,1 ≤ 80 ∧ 80 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 80 ≤ p ∧ p ∣ Nat.choose n 80 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d372 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d378:d5:= { i:= 81,r:= 26,s:= 56,n0Power10:= 11 }
def d377:List d4:=
  N5.d85 [] 0 "###'5%(#$###%)%&#&###%'%$#(###%%%(#$###%)$`#0###${%(#$###%)$|#,###$}$|#,###$}%&#&###%'$`#0###${%(#$###%)%&#&###%'$|#,###$}$;#:###$<$|#,###$}%&#&###%'$.#{###$0$|#,###$}$|#,###$}%&#&###%'%&#&###%'$|#,###$}%&#&###%'$`#0###${$[#4###$]%(#$###%)%$#(###%%$~#*###%#%&#&###%'%$#(###%%%(#$###%)$`#0###${$~#*###%#$|#,###$}%&#&###%'%&#&###%'$`#0###${%&#&###%'$~#*###%#%&#&###%'$|#,###$}$`#0###${%(#$###%)%$#(###%%$[#4###$]%&#&###%'%(#$###%)$|#,###$}%$#(###%%%&#&###%'%(#$###%)$`#0###${%(#$###%)$|#,###$}%&#&###%'%$#(###%%$~#*###%#$`#0###${$[#4###$]$;#:###$<%(#$###%)%$#(###%%%(#$###%)$|#,###$}%&#&###%'%&#&###%'$|#,###$}$;#:###$<%&#&###%'%$#(###%%%&#&###%'%(#$###%)%$#(###%%$~#*###%#%&#&###%'%&#&###%'%$#(###%%$^#2###$_$|#,###$}%$#(###%%$|#,###$}$|#,###$}$~#*###%#%$#(###%%$~#*###%##$#(###$%$6#?###$7#)#$####8#)#.####~$}#+###$~$|#,###$}#}#,###%2%'#%###%($;#:###$<#7#$###(9${#.###$|#?#:###&:$^#2###$_$[#4###$]%&#&###%'#_#0###${$}#$###)>%'#%###%(#+#&###&#$.#%###$^#2#$####;%$#(###%%#'#&####2#,#)###%'#%#'####=$@#5###$[$##&###'_#)#%####4%(#$###%)###&####)#|#&###$$$(#(###$0#`#(###&_$~#*###%##:#&###(+%%#'###%&#8#&###$5%%#'###%&#&#2###&9#8#`####:%&#&###%'#%#&###$[$=#'###%(#$#,###'?#@#@###$3#]#1####_%&#&###%'#1#$###+2$6#)###&#$^#2###$_$|#,###$}#+#,###).%&#&###%'#%#&####4#9#7###$1%(#$###%)#4#$###$>#*#<####3$~#*###%##)#&###1)$1#_###$2#^#&###'{$6#7###+9$.#9###'=%'#%###%(#$#&###57#<#(###$)%##)###%$#(#&####.%(#$###%)###,###$@%&#&###%'#'#,###($$~#*###%##)#&###3?$|#,###$}%'#$###.3#@#,###*+#:#)###$@%'#%###%(#*#&###'?%&#&###%'#%#&###3*%##)###%$#(#:###+|#{#&###$*#~#$###.1$9#<###$:#`#>###0[%$#'###%_$~#*###%##&#(###(($`#&###;'$|#,###$}#,#,###$}$3#6###&($5#$###13%(#$###%)###4###.($`#%###2[$`#0###${#8#,###*|#>#%###$($$#3###8~$<#&###4'%%#'###%&#&#,####7#3#,###&;$^#.###,~$5#&###$8#=#6###@>$>#&###13%&#&###%'#6#(###)=%$#(###%%$##&###'7%$#(###%%#'#:###,4$*#0###(^$6#?###$7$|#,###$}#8#&###8%$*#)###,_#{#'###([$5#@###$6#?#,###)|$(#*###2:#=#(###7<$+#%###1+$@#'###&]%##)###%$#(#&####9#6#(###?6$9#%###1<$_#(###28$(#$###'9$5#4###*[$<#9###$=#8#&###$7#$#%###%^$*#~###$+#>#$###24$+#$##$*7%##$###94###)####5$@#.###07$|#,###$}#%#(###*($;#&###'$${#.###$|#,#,###^}$<#9###$=#&#*###.|%&#&###%'###&###*^#|#.###'&#?#*###$5#@#'##$.|$:#&###]%#*#3###*7#@$%###*<$3#0###:}$3#$##$56#6#]###(($?#*###*7$)#.###8=#?#(##%+}$0#`###$1#_#2###+4$'#%###*~#.#*###$]#3#$###$*#~#0###.'$:#2###;|#+#$###03$`#'##%&9$$#,##&{$#>#)###?$#|#$##&*##$#8##$(|$[#4###$]#0#&##%+4#8#1##&1&$(#5###3($.#$##+58$0#`###$1#'#*###,=$]#)##03`#>#2##`}$#'#&##$_]#%#)#&89~$;#1".toList
def d379:List d1:=
  N5.d86 d378.n0 6480 "#]#>#;#8#5#3#1#.#,#+#*#)#(#'#'#&#&#&#%#%#%#%#%#$".toList
def row081:d3:= {
  height:= d378,
  goods:= d377,
  layers:= d379
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d376:d99 row081 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d70:
    ∀ n j:ℕ,1 ≤ 81 ∧ 81 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 81 ≤ p ∧ p ∣ Nat.choose n 81 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d376 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d382:d5:= { i:= 82,r:= 27,s:= 57,n0Power10:= 10 }
def d381:List d4:=
  N5.d85 [] 0 "###'7%'#&###%(%&#'###%'%$#)###%%%(#%###%)%*#####%+%&#'###%'$~#+###%#%&#'###%'%&#'###%'%$#)###%%%&#'###%'%(#%###%)%*#####%+%&#'###%'%&#'###%'$^#3###$_%*#####%+%(#%###%)%*#####%+$[#5###$]$|#.###$}%(#%###%)%*#####%+%(#%###%)%&#'###%'%*#####%+$^#3###$_$|#.###$}%*#####%+%&#'###%'$[#5###$]%(#%###%)%$#)###%%%(#%###%)%&#'###%'$`#1###${%&#'###%'%(#%###%)$`#1###${%(#%###%)%*#####%+%(#%###%)%*#####%+%&#'###%'%(#%###%)$|#.###$}%$#)###%%%&#'###%'%(#%###%)$`#1###${%(#%###%)$|#.###$}%&#'###%'%*#####%+%(#%###%)%*#####%+$|#.###$}$~#+###%#%*#####%+%(#%###%)$|#.###$}%$#)###%%%(#%###%)%*#####%+%(#%###%)%&#'###%'%*#####%+$|#.###$}%(#%###%)%$#)###%%$~#+###%#%&#'###%'%*#####%+%(#%###%)%*#####%+%&#'###%'$|#.###$}%(#%###%)%&#'###%'%$#)###%%%(#%###%)%*#####%+%(#%###%)%&#'###%'%*#####%+$##+###%3%(#%###%)#8#;####<$7#$###)8$|#.###$}#_#;###&9$_#2###$`#1#5####>%)#$###%*$`#'###,:%(#%###%)$4#'###']#3#$####;%%#(###%&#'######1#.#)###&2%&#'###%'#&#'###&{#*#%####4$]#$###%1%'#&###%(#%#+####*#{#(###&_%##*###%$#:#'###(*%&#'###%'#8#####$4%&#'###%'#&#3###$`#~#$###$=$1#`###$2$4#%###(+#%#,###)&$`#1###${$(#.###&+$.#6###,*$_#2###$`$|#.###$}#+#.###(]$7#?###$8$(#'###$6#:#7###$1%)#$###%*#4#%###$=#+#<####3%##*###%$#)#'###,)$7#*###,+$7#7###+9$0#9###$}#,#%###%?%(#%###%)#$#'###&1###*###0;%&#'###%'#&#5####;$:#)###%0#>#$###&}%%#(###%&#'#.###(#%##*###%$#)#'###&9#+#&###0($}#,###$~%'#%###).#9#%###'&#[#,###+}%(#%###%)#$#'###'>%'#&###%(#%#'###3)%$#)###%%#2#;###+{#|#&###$*$##$###.,$=#9###$>#`#?###0@%%#'###*3#$#&###%;${#&###;'$}#,###$~#+#.###$|$4#6###&($6#$###13%)#$###%*#######.'%(#%###%)#$#'###0_$@#'###,:#?#%###$($%#3###8~$=#&###4'%&#'###%'#&#.####6#4#,###&;$_#.###,~$6#&###$8#>#6##$&%%'#&###%(#]#)###)<%%#(###%&$##'###'6%%#(###%&#'#;###,3$+#0###*;#(#9####+$5#[###$6#8#####8$$+#)###,_#|#'###)1$8#'###:3#>#(###7<$,#%###5##~#)###]$$:#%###^>$6#4###*[$=#9###$>#8#'###$6#%#%###%^$+#~###$,#>#%###}_$*#%##$(5#$#)####5$[#.###9:$<#&###(*#=#(###_?$=#9###$>#&#+###6%$2#,###&[#}#.###'&#@#*###$5#[#'##$.|%'#&###%(#%#+###?|#+#3###4'$4#0###:}$4#$##$5*$>#8###$?#7#%###&?$@#*###*7$*#.###8=#@#(##%+}$1#`###$2#_#3###7(#4#$###$*$##0###.'$;#2###;|#,#$###03${#'##(~:#?#)###?$#}#$##&*##%#8##$(|$]#4###$^#3#'##%+3#9#1##&1&$)#5##+^?$.#|###$0#'#+###,<$^#)#$*1{#(#&##$_]#&#)#&89~$<#1".toList
def d383:List d1:=
  N5.d86 d382.n0 6642 "#@#<#9#6#3#1#0#,#+#*#)#(#'#'#&#&#%#%#%#%#%".toList
def row082:d3:= {
  height:= d382,
  goods:= d381,
  layers:= d383
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d380:d99 row082 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d71:
    ∀ n j:ℕ,1 ≤ 82 ∧ 82 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 82 ≤ p ∧ p ∣ Nat.choose n 82 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d380 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d386:d5:= { i:= 83,r:= 27,s:= 57,n0Power10:= 10 }
def d385:List d4:=
  N5.d85 [] 0 "###'9%*#$###%+$~#,###%#%$#*###%%%(#&###%)%*#$###%+%&#(###%'$~#,###%#%&#(###%'%&#(###%'%$#*###%%%&#(###%'%(#&###%)%*#$###%+%&#(###%'%&#(###%'$^#4###$_%*#$###%+%(#&###%)%*#$###%+$[#6###$]$|#0###$}%(#&###%)%*#$###%+%(#&###%)%&#(###%'%*#$###%+$^#4###$_$|#0###$}%*#$###%+%&#(###%'$[#6###$]%(#&###%)%$#*###%%%(#&###%)%&#(###%'$`#2###${%&#(###%'%(#&###%)$`#2###${%(#&###%)%*#$###%+%(#&###%)%*#$###%+%&#(###%'%(#&###%)$|#0###$}%$#*###%%%&#(###%'%(#&###%)$`#2###${%(#&###%)$|#0###$}%&#(###%'%*#$###%+%(#&###%)%*#$###%+$|#0###$}$~#,###%#%*#$###%+%(#&###%)$|#0###$}%$#*###%%%(#&###%)%*#$###%+%(#&###%)%&#(###%'%*#$###%+$|#0###$}%(#&###%)%$#*###%%$~#,###%#%&#(###%'%*#$###%+%(#&###%)%*#$###%+%&#(###%'$|#0###$}%(#&###%)%&#(###%'%$#*###%%%(#&###%)%*#$###%+%(#&###%)%&#(###%'%*#$###%+$##,###%2%)#%###%*#8#<####;$8#$###)8$}#.###$~#_#<###&8$`#2###${#1#6####=%*#$###%+$`#(###%`%##$###)>%)#%###%*$4#(###'[#4#$####;%&#(###%'#'#$####0#0#)###%{$=#:###$>$##(###']#+#%####4%*#$###%+###(####%%*#$###%+#%#,####)#|#(###%+###>###$<%$#*###%%#:#(###()%'#'###%(#,#$###$3%'#'###%(#&#4###$_$##$###$=$2#`###$3$4#&###0.${#1###$|$,#0###&*$0#6###,*$`#2###${$|#0###$}#+#0###([$8#?###$9$(#(###$5#;#7###$1%*#$###%+#4#&###$<#,#<####3%$#*###%%#)#(###,($8#*###%~$3#_###$4#^#(###'_$8#7###+9$1#9###$}#.#%###%?%)#%###%*#$#(###&0#$#*###0;%'#'###%(#&#6####:%%#)###%&#(#(####+%*#$###%+###0###$>%(#&###%)#'#0###'~%$#*###%%#)#(###&8#,#&###0($)#,###${%&#(###%'#'#(###',#:#%###'&#]#,###+}%)#%###%*#*#(###'+%*#$###%+#5#&###38%%#)###%&#2#<###+`#}#&###$*$$#$###.1$;#<###$<#`#@###0?%&#'###%_%$#*###%%#&#$###%7#%#&###%;$|#&###;'$~#,###%##,#0###${$5#6###&($7#$###13%*#$###%+###$###.&%)#%###%*#$#(###0:$|#0###$}#.#0###*`#@#%###$($&#3###8~$>#&###3~%$#*###%%#0#&####=#5#,###2:%(#&###%)#%#&##$%4%(#&###%)#]#*###);%&#(###%'$##(###'5%&#(###%'#'#<###,2$,#0###(^$8#?###$9$|#0###$}#8#$###8#$,#)###,_#}#'###([$7#@###$8#?#0###)`$*#*###`*$.#%###1+$]#'###&]$##)###]$$;#%###1<${#(###28$*#$###'9$7#4###*[$>#9###$?#8#(###$5#&#%###%^$,#~###$.#>#&###22$.#$###;6$+#%##$(5#%#)####5$]#.###07$~#,###%##%#*###*&$=#&###(*#>#(###_?$>#9###$?#&#,###6$$3#,###&[#~#.###'&#[#*###$5#]#'##$.|%(#&###%)#%#,###?{#,#3###4'$5#0###:}$5#$##$56#8#]###`.#[#(##%+}#^#`###87#5#$###$*$$#0###.'$<#2###;|#.#$###03$|#'##%&9$&#,###%*#$#1##&^_#@#)###?$#~#$##&*##&#8##$(|$^#4###$_#3#(##%+2#:#1##&1&$*#5###3($1#$##+5:$0#|###$1#'#,#$$1|#:#0##),:#)#&##$_]#'#)#&89~$=#1".toList
def d387:List d1:=
  N5.d86 d386.n0 6806 "#?#;#8#5#2#0#,#+#*#)#(#'#'#&#&#%#%#%#%#$#$".toList
def row083:d3:= {
  height:= d386,
  goods:= d385,
  layers:= d387
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d384:d99 row083 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d72:
    ∀ n j:ℕ,1 ≤ 83 ∧ 83 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 83 ≤ p ∧ p ∣ Nat.choose n 83 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d384 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9
def d390:d5:= { i:= 84,r:= 27,s:= 58,n0Power10:= 11 }
def d389:List d4:=
  N5.d85 [] 0 "###';%)#&###%*%,#####%.%(#'###%)%&#)###%'%*#%###%+%(#'###%)%*#%###%+%(#'###%)%&#)###%'%$#+###%%%,#####%.%(#'###%)%&#)###%'%,#####%.%,#####%.%,#####%.%&#)###%'%,#####%.%,#####%.%*#%###%+%(#'###%)%,#####%.%&#)###%'%&#)###%'%,#####%.$[#7###$]$|#1###$}%*#%###%+%,#####%.$;#=###$<%(#'###%)%$#+###%%%(#'###%)%,#####%.%*#%###%+%,#####%.%&#)###%'%(#'###%)%*#%###%+$^#5###$_%$#+###%%$[#7###$]%&#)###%'%(#'###%)$|#1###$}%,#####%.%$#+###%%%&#)###%'$[#7###$]%(#'###%)%,#####%.$[#7###$]%,#####%.%&#)###%'%,#####%.%,#####%.%,#####%.%*#%###%+%&#)###%'%(#'###%)%&#)###%'%,#####%.%,#####%.%$#+###%%%,#####%.$|#1###$}%,#####%.%,#####%.%(#'###%)%,#####%.%$#+###%%%,#####%.%(#'###%)$|#1###$}%,#####%.%,#####%.%*#%###%+%,#####%.%(#'###%)%,#####%.%&#)###%'%&#)###%'%,#####%.$|#1###$}%&#)###%'%$#+###%%#7#####(6$~#.###%##_#=###&7${#2###$|#1######<%+#$###%,$`#####,?%'#(###%(#'#'###%^$2#%###$^#5#$####;$=#(###'8#(#'####=$^#5###$_$##)###()%+#$###%,%,#####%.#%######(#}#(###&_%%#*###%&#:#)###(0$~#.###%##,#%###$2%(#'###%)#&#5###&6$3#`###$4$4#'###()#'#,###)&$|#1###$}$4#1###,2$9#)###&#${#2###$|%)#####*>$9#?###$:$(#####$4#<#7###$1%+#$###%,%,#####%.$:#####2`$4#_###$5#<#####22$2#9###'=%*#%###%+#$#)###&.#%#*###0;%(#'###%)#&#7####9%&#)###%'#(#)####*#@#$###&{%)#&###%*#'#1###'}%%#*###%&$(#)###2:$`#'###%'#(#)###$&$)#'###.*#^#,###*+#=#)###$@%*#%###%+#*#)###'<%)#&###%*#%#)###3'%&#)###%'#(#####+_#~#&###$*$%#$###.1$<#<###$=$]#####0>%'#'###*3#&#&###%;$}#&###;($~#.###%##,#1###$`$6#6###&($8#$###1?#]#$###0~%*#%###%+#$#)###09$}#0###$~#8#1###*_#[#%###$($'#3###8~$?#&###3`%)#&###%*#0#'####<#6#,###&;${#.###,~$8#&###)2#&#+###}<%*#%###%+#$#####)(%'#(###%($######'4%'#(###%(#'#=###+}%%#*###%&#)#)###''$9#?###$:$|#1###$}#8#%###5.#;#'###$@#8#+####~$.#)###5)$:#'###*^$+#*###2:#@#(###7<$0#%###1+$^#'###'=$3#9###[)$<#%###1<$|#(###7%$8#4###+[$$#$###%(#'#%###%^$.#~###$0#}#####18$,$####$.#~#####;#$,#%###$3#`#2###9=%&#$###94#&#)####5$~#.###%##,#+###7:$>#&###'$$~#.###%##,#1###^`$?#9###$@#&#.###._%)#&###%*###%###*@$##.###'&#]#*###$5#^#'##$.|%)#&###%*#%#.###>1%+#$###%,#######)]#^$%###*<$6#0###:}$6#$##$56#9#]###(($]#*###*7$,#.###8=#]#(##%+}#_#`###,@$*#%###*~#2#*###$]#6#$###$*$%#0###.'$=#2###;|#0#$###03$}#'###&^$4#0##%$|#%#1##%$|%+#$###%,######$?>#[#)###?$$##$##&*##'#8##$(|$_#4###$`#0#)##%+1#;#1###*0$4#'##&']$+#5##+^=$3#`###$4#'#.###,:$`#)##,*@$%#(##%*(#[#2##09<$_#$##:34#*#&##$_]#(#)#$(.5#*#1".toList
def d391:List d1:=
  N5.d86 d390.n0 6972 "#_#@#=#9#7#4#2#1#.#,#+#*#)#(#(#'#'#&#&#%#%#%#%#%".toList
def row084:d3:= {
  height:= d390,
  goods:= d389,
  layers:= d391
}
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
end N5.N9
namespace N5.N9
theorem d388:d99 row084 = true:= by
  exact N5.d96 (by decide +kernel)
end N5.N9
namespace N5.N9
theorem d73:
    ∀ n j:ℕ,1 ≤ 84 ∧ 84 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 84 ≤ p ∧ p ∣ Nat.choose n 84 ∧ p ∣ Nat.choose n j:= by
  intro n j h
  obtain ⟨p,hp,hpi,hgcd⟩:=
    d74 d388 h.2.1 h.2.2
  exact ⟨p,hp,hpi,dvd_trans hgcd (Nat.gcd_dvd_left _ _),
    dvd_trans hgcd (Nat.gcd_dvd_right _ _)⟩
end N5.N9
namespace N5.N9.N7
theorem d120:
    ∀ n j:ℕ,1 ≤ 29 ∧ 29 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 29 ≤ p ∧ p ∣ Nat.choose n 29 ∧ p ∣ Nat.choose n j:=
  N5.N9.d23
theorem d121:
    ∀ n j:ℕ,1 ≤ 35 ∧ 35 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 35 ≤ p ∧ p ∣ Nat.choose n 35 ∧ p ∣ Nat.choose n j:=
  N5.N9.d24
theorem d122:
    ∀ n j:ℕ,1 ≤ 36 ∧ 36 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 36 ≤ p ∧ p ∣ Nat.choose n 36 ∧ p ∣ Nat.choose n j:=
  N5.N9.d25
theorem d123:
    ∀ n j:ℕ,1 ≤ 37 ∧ 37 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 37 ≤ p ∧ p ∣ Nat.choose n 37 ∧ p ∣ Nat.choose n j:=
  N5.N9.d26
theorem d124:
    ∀ n j:ℕ,1 ≤ 38 ∧ 38 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 38 ≤ p ∧ p ∣ Nat.choose n 38 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d124
theorem d125:
    ∀ n j:ℕ,1 ≤ 39 ∧ 39 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 39 ≤ p ∧ p ∣ Nat.choose n 39 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d125
theorem d126:
    ∀ n j:ℕ,1 ≤ 40 ∧ 40 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 40 ≤ p ∧ p ∣ Nat.choose n 40 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d126
theorem d127:
    ∀ n j:ℕ,1 ≤ 41 ∧ 41 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 41 ≤ p ∧ p ∣ Nat.choose n 41 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d127
theorem d128:
    ∀ n j:ℕ,1 ≤ 42 ∧ 42 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 42 ≤ p ∧ p ∣ Nat.choose n 42 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d128
theorem d129:
    ∀ n j:ℕ,1 ≤ 43 ∧ 43 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 43 ≤ p ∧ p ∣ Nat.choose n 43 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d129
theorem d130:
    ∀ n j:ℕ,1 ≤ 44 ∧ 44 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 44 ≤ p ∧ p ∣ Nat.choose n 44 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d130
theorem d131:
    ∀ n j:ℕ,1 ≤ 45 ∧ 45 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 45 ≤ p ∧ p ∣ Nat.choose n 45 ∧ p ∣ Nat.choose n j:=
  N5.N9.N8.d131
theorem d132:
    ∀ n j:ℕ,1 ≤ 46 ∧ 46 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 46 ≤ p ∧ p ∣ Nat.choose n 46 ∧ p ∣ Nat.choose n j:=
  N5.N9.d35
theorem d133:
    ∀ n j:ℕ,1 ≤ 47 ∧ 47 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 47 ≤ p ∧ p ∣ Nat.choose n 47 ∧ p ∣ Nat.choose n j:=
  N5.N9.d36
theorem d134:
    ∀ n j:ℕ,1 ≤ 48 ∧ 48 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 48 ≤ p ∧ p ∣ Nat.choose n 48 ∧ p ∣ Nat.choose n j:=
  N5.N9.d37
theorem d135:
    ∀ n j:ℕ,1 ≤ 49 ∧ 49 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 49 ≤ p ∧ p ∣ Nat.choose n 49 ∧ p ∣ Nat.choose n j:=
  N5.N9.d38
theorem d136:
    ∀ n j:ℕ,1 ≤ 50 ∧ 50 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 50 ≤ p ∧ p ∣ Nat.choose n 50 ∧ p ∣ Nat.choose n j:=
  N5.N9.d39
theorem d137:
    ∀ n j:ℕ,1 ≤ 51 ∧ 51 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 51 ≤ p ∧ p ∣ Nat.choose n 51 ∧ p ∣ Nat.choose n j:=
  N5.N9.d40
theorem d138:
    ∀ n j:ℕ,1 ≤ 52 ∧ 52 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 52 ≤ p ∧ p ∣ Nat.choose n 52 ∧ p ∣ Nat.choose n j:=
  N5.N9.d41
theorem d139:
    ∀ n j:ℕ,1 ≤ 53 ∧ 53 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 53 ≤ p ∧ p ∣ Nat.choose n 53 ∧ p ∣ Nat.choose n j:=
  N5.N9.d42
theorem d140:
    ∀ n j:ℕ,1 ≤ 54 ∧ 54 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 54 ≤ p ∧ p ∣ Nat.choose n 54 ∧ p ∣ Nat.choose n j:=
  N5.N9.d43
theorem d141:
    ∀ n j:ℕ,1 ≤ 55 ∧ 55 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 55 ≤ p ∧ p ∣ Nat.choose n 55 ∧ p ∣ Nat.choose n j:=
  N5.N9.d44
theorem d142:
    ∀ n j:ℕ,1 ≤ 56 ∧ 56 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 56 ≤ p ∧ p ∣ Nat.choose n 56 ∧ p ∣ Nat.choose n j:=
  N5.N9.d45
theorem d143:
    ∀ n j:ℕ,1 ≤ 57 ∧ 57 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 57 ≤ p ∧ p ∣ Nat.choose n 57 ∧ p ∣ Nat.choose n j:=
  N5.N9.d46
theorem d144:
    ∀ n j:ℕ,1 ≤ 58 ∧ 58 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 58 ≤ p ∧ p ∣ Nat.choose n 58 ∧ p ∣ Nat.choose n j:=
  N5.N9.d47
theorem d145:
    ∀ n j:ℕ,1 ≤ 59 ∧ 59 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 59 ≤ p ∧ p ∣ Nat.choose n 59 ∧ p ∣ Nat.choose n j:=
  N5.N9.d48
theorem d146:
    ∀ n j:ℕ,1 ≤ 60 ∧ 60 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 60 ≤ p ∧ p ∣ Nat.choose n 60 ∧ p ∣ Nat.choose n j:=
  N5.N9.d49
theorem d147:
    ∀ n j:ℕ,1 ≤ 61 ∧ 61 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 61 ≤ p ∧ p ∣ Nat.choose n 61 ∧ p ∣ Nat.choose n j:=
  N5.N9.d50
theorem d148:
    ∀ n j:ℕ,1 ≤ 62 ∧ 62 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 62 ≤ p ∧ p ∣ Nat.choose n 62 ∧ p ∣ Nat.choose n j:=
  N5.N9.d51
theorem d149:
    ∀ n j:ℕ,1 ≤ 63 ∧ 63 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 63 ≤ p ∧ p ∣ Nat.choose n 63 ∧ p ∣ Nat.choose n j:=
  N5.N9.d52
theorem d150:
    ∀ n j:ℕ,1 ≤ 64 ∧ 64 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 64 ≤ p ∧ p ∣ Nat.choose n 64 ∧ p ∣ Nat.choose n j:=
  N5.N9.d53
theorem d151:
    ∀ n j:ℕ,1 ≤ 65 ∧ 65 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 65 ≤ p ∧ p ∣ Nat.choose n 65 ∧ p ∣ Nat.choose n j:=
  N5.N9.d54
theorem d152:
    ∀ n j:ℕ,1 ≤ 66 ∧ 66 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 66 ≤ p ∧ p ∣ Nat.choose n 66 ∧ p ∣ Nat.choose n j:=
  N5.N9.d55
theorem d153:
    ∀ n j:ℕ,1 ≤ 67 ∧ 67 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 67 ≤ p ∧ p ∣ Nat.choose n 67 ∧ p ∣ Nat.choose n j:=
  N5.N9.d56
theorem d154:
    ∀ n j:ℕ,1 ≤ 68 ∧ 68 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 68 ≤ p ∧ p ∣ Nat.choose n 68 ∧ p ∣ Nat.choose n j:=
  N5.N9.d57
theorem d155:
    ∀ n j:ℕ,1 ≤ 69 ∧ 69 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 69 ≤ p ∧ p ∣ Nat.choose n 69 ∧ p ∣ Nat.choose n j:=
  N5.N9.d58
theorem d156:
    ∀ n j:ℕ,1 ≤ 70 ∧ 70 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 70 ≤ p ∧ p ∣ Nat.choose n 70 ∧ p ∣ Nat.choose n j:=
  N5.N9.d59
theorem d157:
    ∀ n j:ℕ,1 ≤ 71 ∧ 71 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 71 ≤ p ∧ p ∣ Nat.choose n 71 ∧ p ∣ Nat.choose n j:=
  N5.N9.d60
theorem d158:
    ∀ n j:ℕ,1 ≤ 72 ∧ 72 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 72 ≤ p ∧ p ∣ Nat.choose n 72 ∧ p ∣ Nat.choose n j:=
  N5.N9.d61
theorem d159:
    ∀ n j:ℕ,1 ≤ 73 ∧ 73 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 73 ≤ p ∧ p ∣ Nat.choose n 73 ∧ p ∣ Nat.choose n j:=
  N5.N9.d62
theorem d160:
    ∀ n j:ℕ,1 ≤ 74 ∧ 74 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 74 ≤ p ∧ p ∣ Nat.choose n 74 ∧ p ∣ Nat.choose n j:=
  N5.N9.d63
theorem d161:
    ∀ n j:ℕ,1 ≤ 75 ∧ 75 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 75 ≤ p ∧ p ∣ Nat.choose n 75 ∧ p ∣ Nat.choose n j:=
  N5.N9.d64
theorem d162:
    ∀ n j:ℕ,1 ≤ 76 ∧ 76 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 76 ≤ p ∧ p ∣ Nat.choose n 76 ∧ p ∣ Nat.choose n j:=
  N5.N9.d65
theorem d163:
    ∀ n j:ℕ,1 ≤ 77 ∧ 77 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 77 ≤ p ∧ p ∣ Nat.choose n 77 ∧ p ∣ Nat.choose n j:=
  N5.N9.d66
theorem d164:
    ∀ n j:ℕ,1 ≤ 78 ∧ 78 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 78 ≤ p ∧ p ∣ Nat.choose n 78 ∧ p ∣ Nat.choose n j:=
  N5.N9.d67
theorem d165:
    ∀ n j:ℕ,1 ≤ 79 ∧ 79 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 79 ≤ p ∧ p ∣ Nat.choose n 79 ∧ p ∣ Nat.choose n j:=
  N5.N9.d68
theorem d166:
    ∀ n j:ℕ,1 ≤ 80 ∧ 80 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 80 ≤ p ∧ p ∣ Nat.choose n 80 ∧ p ∣ Nat.choose n j:=
  N5.N9.d69
theorem d167:
    ∀ n j:ℕ,1 ≤ 81 ∧ 81 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 81 ≤ p ∧ p ∣ Nat.choose n 81 ∧ p ∣ Nat.choose n j:=
  N5.N9.d70
theorem d168:
    ∀ n j:ℕ,1 ≤ 82 ∧ 82 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 82 ≤ p ∧ p ∣ Nat.choose n 82 ∧ p ∣ Nat.choose n j:=
  N5.N9.d71
theorem d169:
    ∀ n j:ℕ,1 ≤ 83 ∧ 83 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 83 ≤ p ∧ p ∣ Nat.choose n 83 ∧ p ∣ Nat.choose n j:=
  N5.N9.d72
theorem d170:
    ∀ n j:ℕ,1 ≤ 84 ∧ 84 < j ∧ j ≤ n / 2 →
      ∃ p:ℕ,p.Prime ∧ 84 ≤ p ∧ p ∣ Nat.choose n 84 ∧ p ∣ Nat.choose n j:=
  N5.N9.d73
end N5.N9.N7
end Contribution.B699A29_84
