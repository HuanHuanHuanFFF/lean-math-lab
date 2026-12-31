# Explicit exchange-band margin beyond the short-domain boundary

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. This is a purely combinatorial counting certificate, not a common-prime theorem or a factor-finding method. The finite certificate and its supporting exchange-band estimates are **Lean-certified** in the legal band range h²j≤k(j−k), with independent exact tests. The optimization/asymptotic discussion remains a paper proof. Priority has not been established. Vandermonde, product union bounds, and local Gaussian scaling are classical ingredients.

## 1. A quantitative form of the diagonal gap

Let j≥2 and 0<k<j be integers, and put
\[
v=\frac{k(j-k)}j,\qquad
T_r=\binom j{k-r}\binom j{k+r}\quad(0\le r<\min(k,j-k)).
\]
For r=0, T₀=\(\binom jk^2\). The adjacent-column recurrence gives
\[
\frac{T_r}{T_0}
=\prod_{s=0}^{r-1}\frac{(k-s)(j-k-s)}{(k+s+1)(j-k+s+1)}
=\prod_{s=0}^{r-1}(1-a_s)(1-b_s),
\]
where
\[
a_s=\frac{2s+1}{k+s+1},\quad b_s=\frac{2s+1}{j-k+s+1}.
\]
All a_s,b_s lie in [0,1], so the elementary product/union inequality yields
\[
\frac{T_r}{T_0}\ge1-\sum_{s=0}^{r-1}(a_s+b_s)
\ge1-r^2\left(\frac1k+\frac1{j-k}\right)=1-\frac{r^2}{v}.
\]
The product bound is valid even when its right side is negative; no probabilistic independence is assumed.

Vandermonde contains the diagonal and both reflected terms for every r. Therefore, for every integer 0≤h<min(k,j−k),
\[
\binom{2j}{2k}
\ge\left(1+2h-\frac{h(h+1)(2h+1)}{3v}\right)\binom jk^2.
\tag{1}
\]
We denote the parenthesis by M_h(v).

**Optimal band for this particular lower bound.** Since
\[
M_{h+1}(v)-M_h(v)=2-\frac{2(h+1)^2}{v},
\]
h=⌊√v⌋ maximizes the bound among the admissible integer bands. If v is an integer square, h−1 ties with h. This choice is admissible because v<min(k,j−k), and h≤h²≤v when h≥1. Moreover,
\[
M_{\lfloor\sqrt v\rfloor}(v)=\frac43\sqrt v+O(v^{-1/2})
\quad(v\to\infty).
\tag{2}
\]
Substitute h=√v−θ, 0≤θ<1; both constant terms cancel. This is the explicit slack previously discarded when one retained only a single strict Vandermonde term.

## 2. An exact integer certificate

Let 1≤i<j, k=j−i, and suppose δ=2j−3i>0. Set
\[
h=\left\lfloor\sqrt{\frac{ki}{j}}\right\rfloor,\qquad
L=3ki(1+2h)-j h(h+1)(2h+1).
\]
If
\[
L(i+1)^\delta>3ki(2j-i)^\delta,
\tag{3}
\]
then
\[
\binom ji^2<\binom{2j}i\le\binom ni\qquad(n\ge2j).
\tag{4}
\]

**Proof.** Since 2k=i+δ, repeated adjacent-column recurrence gives
\[
\frac{\binom{2j}{2k}}{\binom{2j}i}
=\prod_{r=i}^{2k-1}\frac{2j-r}{r+1}
\le\left(\frac{2j-i}{i+1}\right)^\delta.
\]
The last quotient decreases with r. Equation (1) gives a lower bound of L/(3ki) times \(\binom jk^2\) for the numerator. Condition (3) makes the resulting lower bound for \(\binom{2j}i\) strictly larger than \(\binom jk^2=\binom ji^2\). Increasing the upper row to n preserves the inequality. All denominators are positive under the stated hypotheses. □

If δ≤0, the previously Lean-certified short-domain theorem already applies; a failure of (3) is **not** a counterexample to (4). Formula (3) uses integer arithmetic only. No floating-point square root is needed: h is the integer square root of ⌊ki/j⌋.

## 3. How much does the certificate gain?

In the transition regime i=(2j−δ)/3 with δ=O(log j), one has
\[
v=\frac{2j}{9}+O(\log j),\quad
M_h(v)=\frac{4\sqrt2}{9}\sqrt j\,(1+o(1)),\quad
\log\frac{2j-i}{i+1}=\log2+O((\log j)/j).
\]
Consequently (3) succeeds up to
\[
\delta<\frac{\log j}{2\log2}
 +\frac{\log(4\sqrt2/9)}{\log2}+o(1).
\tag{5}
\]
The actual transition derived independently in [the main note](README.md) is
\[
\delta<\frac{\log j}{2\log2}
 +\frac{\log(\sqrt{2\pi}/3)}{\log2}+o(1).
\tag{6}
\]
Thus the explicit finite certificate recovers the exact leading logarithmic improvement over the old 2j≤3i bound. Its continuous threshold is asymptotically only
\[
\frac{\log\bigl((\sqrt{2\pi}/3)/(4\sqrt2/9)\bigr)}{3\log2}
=\frac{\log(3\sqrt\pi/4)}{3\log2}\approx0.137
\]
columns behind the true comparison. This is a statement about this counting inequality, not about the boundary of Erdős #699. Integer rounding can produce zero or one-column differences even when the continuous difference is small; no exact ceil formula is asserted.

## 4. Exact evidence and limitations

`verify-exchange-band.py` uses Python integer binomial coefficients and `Fraction`, independently of the analytic expansion. It checked:

- All 19,900 pairs (j,k), 2≤j≤200, 0<k<j, for (1).
- 78,981 individual exchange terms for the quadratic lower bound.
- 8,716 tested certificate positions over 2,003 rows (all 2≤j≤2000, plus j=3000,5000,10000,20000).
- In these rows the best certificate found, combined with the old short-domain theorem, missed the exact first successful column by at most one. This is a **finite observation**, not a uniform theorem.

Examples from exact integer comparisons:

| j | Exact first successful i | Old short-domain sufficient i | Certified i |
|---:|---:|---:|---:|
| 100 | 66 | 67 | 66 |
| 1000 | 666 | 667 | 666 |
| 2000 | 1332 | 1334 | 1332 |
| 10000 | 6665 | 6667 | 6665 |
| 20000 | 13332 | 13334 | 13332 |

This proof and its asymptotic interpretation are not a new number-theoretic existence proof. The exact counters, data, and independently replayable assertions are in [exchange-band-results.json](exchange-band-results.json). The finite proof chain is now available as `ExchangeDeficit.lean` → `ChooseExchange.lean` → `VandermondeBand.lean` → `ExchangeCertificate.lean`. It includes the literal signed-integer certificate (3), and two large-row examples proved from small integer certificates without evaluating the enormous binomial coefficients. The asymptotic/optimal-floor analysis and the unused h²>v range of (1) remain paper proofs; they are not claimed Lean-certified.

Reproduce:

```sh
python3 research/tasks/B699-Binomial/runs/20261231-sol61-counting/verify-exchange-band.py
```
