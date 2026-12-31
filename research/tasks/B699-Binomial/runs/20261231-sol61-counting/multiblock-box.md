# Multiblock exchange boxes and the dimension behind the logarithmic threshold

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. Pure combinatorial paper proof; **not Lean-certified in this general q-block form**. This is a systematic extension of [the two-block exchange band](exchange-band.md). It neither proves a common-prime theorem nor provides a factor-finding algorithm. Originality has not been established; the tools are classical Vandermonde counting, the elementary product union bound, and Stirling asymptotics.

**Classical probabilistic interpretation.** The reciprocal of the diagonal ratio is the probability of the balanced sample (k,…,k) in the multivariate hypergeometric distribution with q populations of size j and sample size qk; this follows directly from its [documented PMF](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.multivariate_hypergeom.html). This terminology identifies an established literature, not a new probability distribution.

**Later sharpening:** [the zero-sum transport theorem](sharp-zero-sum-deficit.md) improves the coefficient here to the symmetric sharp C₀=(j+1)/((k+1)(j−k+1)), with a path-energy proof. The original weaker proof below is retained so its assumptions and the research progression remain explicit.

## A finite root-lattice-box bound

Let q≥2, d=q−1, 0<k<j, and h≥0 be integers with
\[
dh\le\min(k,j-k).
\]
Put
\[
C=\frac1{k+1}+\frac1{j-k}=\frac{j+1}{(k+1)(j-k)},\qquad N=(2h+1)^d.
\]
Then
\[
\boxed{\frac{\binom{qj}{qk}}{\binom jk^q}
\ge N\left(1-\frac{Cd\,h(h+1)}3\right).}
\tag{1}
\]
The right side is allowed to be negative, in which case it is uninformative but still valid.

### Step 1: an individual zero-sum displacement

Choose a reference adjacent ratio R=(j−k)/(k+1)>0. For a positive displacement z=s,
\[
\frac{\binom j{k+s}}{\binom jk R^s}
=\prod_{t=0}^{s-1}\frac{1-t/(j-k)}{1+t/(k+1)}.
\]
For z=−s,
\[
\frac{\binom j{k-s}}{\binom jk R^{-s}}
=\prod_{t=0}^{s-1}\frac{1-(t+1)/(k+1)}{1+(t+1)/(j-k)}.
\]
All factors lie in (0,1] whenever the displaced index lies in [0,j]. Since
\[
1-\frac{1-x}{1+y}=\frac{x+y}{1+y}\le x+y
\quad(0\le x<1,\ y\ge0),
\]
the sum of one-step deficits for a coordinate z is at most
\[
\frac C2 z(z-1).
\]
Now let z=(z₁,…,z_q) be any feasible integer vector with Σz_a=0. Apply the elementary product union bound to all normalized one-step factors simultaneously. The reference powers cancel, and
\[
\frac{\prod_{a=1}^q\binom j{k+z_a}}{\binom jk^q}
\ge1-\frac C2\sum_{a=1}^q z_a^2.
\tag{2}
\]
This remains valid when the lower bound is negative. In particular, no unjustified multiplication of possibly negative coordinate lower bounds is used.

### Step 2: a box in the zero-sum lattice

Take z₁,…,z_d independently from {−h,…,h} and put z_q=−Σ_{a=1}^d z_a. The feasibility hypothesis ensures every resulting coordinate index is in [0,j]. There are N distinct vectors. By symmetry and the variance of the discrete uniform interval,
\[
\frac1N\sum_z\sum_{a=1}^q z_a^2
=\frac{2d\,h(h+1)}3.
\]
Indeed the first d coordinates contribute d times the variance, and the final coordinate contributes the same amount; cross terms vanish by symmetry. Summing (2) over this box and keeping these terms in the q-fold Vandermonde convolution proves (1). □

Reflecting k↔j−k gives another valid constant 1/k+1/(j−k+1). Taking the smaller of the two constants can improve the finite bound. The experiments here deliberately use the original asymmetric constant, not an unproved optimized substitute.

## A finite comparison certificate

Set k=j−i and δ=qj−(q+1)i>0. Under the box feasibility condition, define
\[
D=3(k+1)i,\quad
B=D-(j+1)(q-1)h(h+1),\quad N=(2h+1)^{q-1}.
\]
If the signed-integer inequality
\[
NB(i+1)^\delta>D(qj-i)^\delta
\tag{3}
\]
holds, then
\[
\binom ji^q<\binom{qj}i\le\binom ni\qquad(n\ge qj).
\]
This follows from (1) and the already Lean-certified general column transport bound
\[
\binom n{i+\delta}(i+1)^\delta
\le\binom ni(n-i)^\delta.
\]
Formula (3) for general q remains a paper consequence of (1), not an additional Lean certification.

Examples checked by exact integers:

| q | j | i | Old qj≤(q+1)i sufficient column | h |
|---:|---:|---:|---:|---:|
| 3 | 1000 | 749 | 750 | 11 |
| 4 | 1000 | 799 | 800 | 9 |
| 5 | 1000 | 833 | 834 | 8 |

These examples certify counting comparisons, not new solved domains of Erdős #699.

## Why q−1 dimensions matter

For fixed q and k/j→α∈(0,1), let v=jα(1−α). Then C∼1/v. Choose
\[
h\sim\sqrt{\frac3{C(d+2)}}.
\]
Feasibility holds for all sufficiently large j. The finite bound grows as
\[
\frac2{d+2}\left(2\sqrt{\frac3{d+2}}\right)^d v^{d/2}.
\]
Independently, Stirling gives the actual diagonal ratio
\[
\frac{\binom{qj}{qk}}{\binom jk^q}
\sim\frac{(2\pi v)^{(q-1)/2}}{\sqrt q}.
\tag{4}
\]
The same exponent is thus obtained by an elementary finite exchange box, although its constant is weaker.

The geometry is the integer lattice Σz_a=0. In coordinates z₁,…,z_d, the quadratic form Σz_a² has Gram matrix I_d+11ᵀ, determinant d+1=q (eigenvalues 1 with multiplicity d−1, q with multiplicity one). Its Gaussian volume is (2πv)^(d/2)/√q, agreeing with (4). This is an explanatory connection, not a claim that a full local central limit theorem was independently formalized here.

Near the comparison threshold i/j=q/(q+1), the column transport factor has base q. A diagonal margin of order j^((q−1)/2) therefore pays for
\[
\delta=\frac{q-1}{2\log q}\log j+O(1)
\]
columns of qj−(q+1)i. Equivalently the sufficient i moves left by
\[
\frac{q-1}{2(q+1)\log q}\log j+O(1),
\]
matching the leading displacement independently derived by entropy in [the main note](README.md). This explains the logarithm as the combinatorial volume of q−1 available exchange directions; it is not an arbitrary tuning parameter.

## Reproduction and evidence boundary

`verify-multiblock-box.py` checks individual vector weights by exact `Fraction` arithmetic and the whole box bound by independent integer binomial coefficients. It covers 110,694 boxes for 2≤q≤6, 2≤j≤80, and 15,191 individual vectors in small boxes. The finite tests support, but do not replace, the uniform proof above. General q-step normalization, box embeddings and the asymptotic geometry are not claimed Lean-verified. Sources for classical identities and Stirling are linked in the main note.

```sh
python3 research/tasks/B699-Binomial/runs/20261231-sol61-counting/verify-multiblock-box.py
```
