# Positive-part root-lattice summation for binomial convolution

HuanF with GPT-6.1 Sol Ultra, 2026-12-31. Pure counting; no common-prime conclusion. This note reuses the now Lean-certified sharp zero-sum inequality, rather than replacing it with an unrelated experiment. Finite summation and asymptotics below are paper proofs with independent exact checks; no Lean certification of the lattice asymptotics is claimed. Priority has not been established.

## A finite bound that retains every useful displacement

Write d=q−1, l=j−k, C=(j+1)/((k+1)(l+1)), and let

\[
\Lambda=\{z\in\mathbb Z^q:\sum z_a=0\},\quad
\mathcal L=\{z\in\Lambda:-k\le z_a\le l\}.
\]

The q-fold Vandermonde identity and the sharp quadratic theorem give

\[
\frac{\binom{qj}{qk}}{\binom jk^q}
 =\sum_{z\in\mathcal L}W(z)
 \ge \boxed{\sum_{z\in\mathcal L}(1-C\|z\|^2/2)_+}=:B_{q,j,k}.
\tag{1}
\]

Here x₊=max(x,0). Legality is needed for the sharp theorem; W is positive, so replacing negative lower estimates by zero is valid. The sum is finite. It can be computed by the integer energies E=∑z²/2, which are integers since ∑z²≡∑z=0 mod 2. Rational arithmetic therefore gives an exact certificate without evaluating the large convolution coefficient.

Among bounds obtained solely by selecting a subset of displacement points and summing the same pointwise quadratic estimate, (1) is the largest: including every positive term and excluding every negative term is optimal. **This does not assert that (1) is the strongest possible binomial inequality.** Stronger nonlinear pointwise estimates, or other proof methods, might improve it.

## Fixed-dimensional asymptotics and the loss relative to the Gaussian

Fix q≥2 and let k/j→α∈(0,1). Put v=k(j−k)/j. Then C~1/v and the contributing displacements have size O(√v), so feasibility does not truncate the positive ball for large j.

The root lattice Λ has covolume √q in its zero-sum Euclidean hyperplane: the basis eₐ−e_q has Gram matrix I+11ᵀ, whose determinant is q. Apply a lattice Riemann sum to the compactly supported continuous function (1−‖x‖²/2)₊. It gives

\[
B_{q,j,k}\sim\frac{(2v)^{d/2}}{\sqrt q}
 \frac{2\operatorname{vol}(\mathbb B_d)}{d+2}.
\tag{2}
\]

Indeed the radial integral over the radius √2 ball is

\[
\int_{\mathbb R^d}(1-\|x\|^2/2)_+\,dx
 =2^{d/2}\operatorname{vol}(\mathbb B_d)\frac2{d+2}.
\]

No local central-limit theorem is needed for (2). The compact support and its measure-zero boundary justify ordinary Riemann-sum convergence for a fixed full-rank lattice.

Stirling applied directly to the exact ratio gives

\[
\frac{\binom{qj}{qk}}{\binom jk^q}
 \sim\frac{(2\pi v)^{d/2}}{\sqrt q}.
\tag{3}
\]

Combining (2), (3), and vol(𝔹_d)=π^(d/2)/Γ(d/2+1), the limiting retained fraction is exactly

\[
\boxed{\frac1{\Gamma(d/2+2)}}.
\tag{4}
\]

For q=2 this is 4/(3√π)≈0.75225; for q=3 it is 1/2. Thus the sharp pointwise quadratic coefficient does **not** make its summed bound asymptotically exact. In growing dimension the lost fraction can be large. Fixed q is an essential hypothesis here; no uniform-in-q assertion is made.

## Comparison with the earlier coordinate box

For a box z₁,…,z_d∈[−h,h], z_q=−∑zₐ, the asymptotically optimal h is √(3v/(d+2)), and its lower-bound constant is

\[
\left(2\sqrt{\frac3{d+2}}\right)^d\frac2{d+2}v^{d/2}.
\]

The ball-to-box improvement factor is

\[
\frac{\operatorname{vol}(\mathbb B_d)}{\sqrt q}
 \left(\frac{d+2}{6}\right)^{d/2}.
\tag{5}
\]

It is 1 in dimension one, 2π/(3√3)≈1.2092 in dimension two, and about 1.5933 in dimension three. This improves a finite certificate's constant but not its leading logarithmic comparison-threshold shift: both recover the j^(d/2) prefactor. In the fixed-q short-domain comparison, the difference is O(1) columns, not a new constant-proportion domain.

## Evidence and attribution

`verify-lattice-ball.py` enumerates the contributing lattice points independently using integer energy and `fractions.Fraction`, compares (1) with exact `math.comb` convolution ratios, and preserves the shell counts in JSON. It also compares the ball sum with the best finite coordinate box at the same parameters. Finite checks are not proofs of (2)–(5).

Classical inputs: q-fold Vandermonde (coefficient extraction from (1+x)^(qj)); the elementary root-lattice Gram determinant; Euclidean ball volume; and [NIST DLMF §5.11](https://dlmf.nist.gov/5.11) for Stirling. This is a direct application of the newly derived finite inequality to classical lattice Riemann sums. It is not advertised as a new distribution, local CLT, or solution to Erdős #699.
