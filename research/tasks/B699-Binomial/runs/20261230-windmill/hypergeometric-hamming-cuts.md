# Hypergeometric root locations as Hamming-ball spectral counts

**Question.** For the ordinary without-replacement polynomial
\[
 H_i(x)=[z^i](1+z)^j(1+xz)^c
       =\sum_{r=0}^i {j\choose i-r}{c\choose r}x^r,\qquad n=j+c,
\]
how many zeros are strictly to the left of a designated negative point? Work with integers \(1\le i\le\min(j,c)\). The cubic for the publicly studied \(i=3\) branch of Erdős #699 is a positive scalar multiple of this polynomial. All counts below concern this *fixed* polynomial, not unknown factors of integers.

## Exact count at every cut

Let \(D=\operatorname{diag}(0,1,\ldots,i-1)\). Let \(J\) be the symmetric \(i\)-by-\(i\) matrix with zero diagonal, whose entries between levels \(h-1,h\) are \(\sqrt{h(n-h+1)}\), \(1\le h<i\). At any real \(s>0\), put
\[
 B_s=(s-1)D+\sqrt{s}\,J,\qquad L_s=sc-j .
\]
Then
\[
 \#\{x:\ H_i(x)=0,\ x<-s\}=\#\{\lambda\in\operatorname{Spec}(B_s):\lambda>L_s\}.
\]
Equality at the cut is likewise equivalence to \(L_s\) being an eigenvalue. Every root is simple and negative. In particular, if \(s=q-1\) with integer \(q\ge2\), \(B_s\) is exactly the radial adjacency matrix for the radius-\((i-1)\) Hamming ball over a \(q\)-letter alphabet. The threshold is the ambient Hamming eigenvalue \((q-1)n-qj\). Count the eigenvalues **on the radial subspace**, not with the multiplicities of the whole Hamming ball. For the largest eigenvalue of the ball the two notions agree by the positive eigenvector and coordinate and alphabet symmetries.

**Proof.** Write \(S_k=k!H_k\), \(S_0=1\). Logarithmically differentiating the generating polynomial in \(z\), clearing the two linear denominators, and comparing coefficients gives
\[
 S_{k+1}=[j+cx-k(1+x)]S_k+k(n-k+1)x\,S_{k-1}
\]
(the last term is zero when \(k=0\)). On writing \(x=-t\), \(t>0\), the usual tridiagonal determinant recurrence therefore gives
\[
 S_i(-t)/t^{i/2}=\det A(t),\quad
 A(t)=\operatorname{diag}_{0\le h<i}
 \left(\frac{j-h}{\sqrt t}-(c-h)\sqrt t\right)-J .
\]
Every diagonal entry decreases strictly from \(+\infty\) to \(-\infty\), since \(j-h,c-h>0\). All the ordered eigenvalues are continuous and strictly decreasing: between two distinct \(t\)'s, the difference of the two matrices is diagonal positive definite, so min–max even gives a strictly positive gap. As \(t\) ranges from zero to infinity each eigenvalue crosses zero once. They cannot cross zero together because every real symmetric tridiagonal matrix with nonzero off-diagonals has simple spectrum (its first coordinate determines an eigenvector by recurrence). This already gives \(i\) distinct roots of a degree \(i\) polynomial, exhausting its roots. At \(t=s\), \(\sqrt{s}A(s)=(j-sc)I+(s-1)D-\sqrt{s}J\). Alternating coordinate signs reverse the sign of \(J\) without changing \(D\). Thus the positive eigenvalues of \(A(s)\) count the future crossings, proving the claim, including ties. For the graph interpretation there are \(h\) neighbors down one level, \((q-1)(n-h)\) up one level, and \(h(q-2)\) within the level. Normalizing the level indicators gives the displayed entries.

**Root movement.** Keep \(n\) fixed and vary \(j\) continuously with \(c=n-j\), through the region \(j,c>i-1\). The determinant recurrence still describes the polynomial, interpreting the binomial coefficients by falling factorials. Each positive root magnitude \(t\) grows strictly with \(j\). If \(v\) is its normalized kernel eigenvector and \(\bar h=\sum h\,|v_h|^2\), implicit differentiation of its simple zero gives the more precise identity
\[
 \frac{d}{dj}\log t=\frac{2(1+t)}
 {j+ct-(1+t)\bar h}.
\]
Indeed \(\partial_j A=(1+t)I/\sqrt t\); the eigenvalue derivative in \(t\) is the Rayleigh quotient of the diagonal derivative. The denominator is positive term by term. This is a real root trajectory statement, not a divisibility test.

## Exact cubic threshold, and a limitation for Erdős #699

Take \(j\le c\), \(d=c-j\). At \(s=1\) the threshold is \(L=d\). For \(i=3\), \(J\) has eigenvalues \(0,\ \pm\sqrt{3n-2}\). Thus **all three roots are in \((-1,0)\) iff \(d^2>3n-2\)**. When \(d>0\) crosses below that threshold exactly one root lies below \(-1\); at \(d=0\) the middle root is also exactly \(-1\). For \(d^2=3n-2\), the extreme root hits the endpoint. The endpoint identity is \(6H_3(-1)=d(3n-2-d^2)\). Classical integral Krawtchouk zeros already include these cubic equalities.

The [external cubic necessary conditions](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three) include \(v(d^2-3n+2)\ge u(n-1)(n-2)>0\). Thus root confinement, although a genuine geometric property of a possible counterexample, is *already implied* by the publicly known imbalance inequality. Conversely the geometry alone gives no information beyond its strict sign. This explains why taking only the three root locations' membership in this interval cannot supply a new obstruction. Nothing here rules out a previously open index.

[HammingBallCubic.lean](HammingBallCubic.lean) independently proves the cubic cut test over the reals: its coefficients are identified with six times the actual binomial polynomial for natural inputs, the strict good regime has three distinct roots inside by the intermediate value theorem, and in the complementary regime there is a root at or left of the endpoint. The all-rank spectral proof above is a paper proof.

## Why the fourth degree touches differently

For \(i=4\), the monic radial polynomial at \(s=1\) is
\[
 P(n,d)=d^4-(6n-8)d^2+3n(n-2).
\]
Its positive eigenvalue squares are \(3n-4\pm\sqrt{6n^2-18n+16}\). Put \(y=n-d^2-1\); the exact identity
\[
 P(n,d)=3(y^2-1)-2d^2(d^2-1)
\]
reduces endpoint enumeration to the [1996 theorem of Stroeker and de Weger](https://deweger.net/papers/%5B18%5DStdW-Quartic-PrEdinbMS%5B1996%5D.pdf). They proved that the nonnegative values of \(d\) for integral \(y\) are precisely \(0,1,2,3,6,91\). Filtering \(4<j\le n/2,\ j=(n-d)/2\) leaves:

| \(n\) | \(j\) | roots strictly below the root at \(-1\) |
|---:|---:|---:|
|17|7|1|
|66|30|1|
|1521|715|0|
|15043|7476|1|

Only **\((1521,715)\)** touches the boundary with its *extreme* root; the three others already have another root outside. The four equality rows are classical, not new discoveries. Distinguishing the extreme from the interior boundary, with the exact cut count, is the point of the comparison. [HammingQuartic.lean](HammingQuartic.lean) proves the integer reduction and four-row classification **conditional** on the statement of the published quartic Diophantine theorem, named explicitly as an argument. It does not add a new axiom or claim that the authors' proof has been replayed.

## Checks, external provenance, scope

- [Reproduction: two exact counts](verify/hamming-ball-root-cuts.py): 43,380 comparisons, including 186 exact threshold hits. Independent mechanisms: integer pseudo-Euclidean Sturm division of the combinatorially defined polynomial versus signed leading minors of the tridiagonal matrix. Endpoint zeros are separated from strict counts. Four quartic endpoint rows also checked directly.
- [Jim Pitman, *Probabilistic bounds on the coefficients of polynomials with only real zeros*](https://www.stat.berkeley.edu/~pitman/453.pdf): hypergeometric generating polynomials' real-rootedness has long been known; not claimed here. [NIST DLMF, 18.23.3](https://dlmf.nist.gov/18.23): classical Krawtchouk generating function. [Avni and Samorodnitsky, *Eigenvalues and eigenfunctions of a Hamming ball*](https://arxiv.org/abs/2411.14597); [Bollobás, Lee and Letzter](https://arxiv.org/abs/1605.06360): Hamming-ball spectra and radii are established subjects. [Chihara and Stanton, *Zeros of generalized Krawtchouk polynomials*](https://www-users.cse.umn.edu/~stant001/PAPERS/krlaur.pdf): cubic integral zeros and prior quartic examples. Formal originality of the assembled spectral-flow identity has not been established.
- The real-root cut proof generalizes the cubic interpretation to arbitrary rank and arbitrary real cuts. It is not a solution to Erdős #699. No external publication or peer review is claimed.
