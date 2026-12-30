# An exact quadratic height bound at index five under a local column condition

Define $a=j/\gcd(n,j)$ and write $n=bm,\ j=am$ in coprime reduced coordinates. For $5<j\le n/2$, suppose no prime above four divides both the specified column $j$ and any of the four positive shifts $n-1,n-2,n-3,n-4$. Every hypothetical bad pair then satisfies
$$n<45a^2.$$
This includes, for instance, $j\mid n^s$ with arbitrary exponent $s$, since a prime above four dividing $j$ must divide $n$ and cannot divide a positive shift of size at most four. The result is a sufficient existence condition outside this quadratic-height range, not an unrestricted solution of the quintic index.

More precisely, the two classes of [the first-shift obstruction](quintic-local.md) have the following necessary bounds:

| row class | unrestricted column within the local hypothesis | extra restriction |
|---|---|---|
| $n\equiv9\pmod{72}$ | $n<45a^2$ | if $j$ odd then $2n<45a^2$; if $3\nmid j$ then $n<15a^2$, and if both then $2n<15a^2$ |
| $n\equiv64\pmod{72}$ | $n<15a^2$ | no further hypothesis |

The previously established general reduced-coordinate bound $n\le12+360a^3$ remains valid without this local condition. The new result intentionally trades scope for a lower degree and smaller coefficients.

## Exact product inequality

The local condition removes the zero-label factor $a$ from the three safe rows $n-2,n-3,n-4$. The one possibly inactive fifth-prime factor remains paid once, as in the earlier quintic proof. Put
$$
S=(n-2)(n-3)(n-4),\qquad
P=(b-a)(3b-4a),\qquad
W=P(j-1)(j-2).
$$
The three-row divisibility gives $kS=5GW$ for a positive integer $k$, with $G=6$ in row class 9 and $G=24$ in row class 64.

The important strict inequality needs no asymptotic estimate:
$$P+5ab\le3b^2.$$
Indeed the difference is $a(2b-4a)\ge0$. Hence $nP+5jb^2\le3b^2n$, using $bj=an$ (specifically $abn=jb^2$). Since $j\ge6$, this implies $nP<3b^2(n-3)$. The original half-row inequality also gives
$$n(j-1)\le j(n-2),\qquad n(j-2)\le j(n-4).$$
Multiplying these three inequalities yields
$$n^3W<3b^2 j^2 S=3a^2n^2S,$$
or $nW<3a^2S$. Substituting $kS=5GW$ and cancelling $S>0$ proves **$nk<15Ga^2$**.

## Divisibility of the small quotient

In class 9, $S\equiv66\pmod{72}$, hence $66k\equiv30W\pmod{72}$. In particular $11k\equiv5W\pmod{12}$. The product $(j-1)(j-2)$ is even, so $k$ is even. If $j$ is odd then $a,b$ are odd, so $(b-a)(j-1)$ is divisible by four and $4\mid k$. If $3\nmid j$, a consecutive factor is divisible by three, giving $3\mid k$. These combine to give all the bounds in the first row of the table.

In class 64, $n$ is a multiple of eight and is not divisible by three. The zero-row lemma gives $b\mid5\cdot2^{v_2(n)}$; if $4\nmid b$ then $b\mid10$, implying $n\mid60j$, an already excluded finite set of slopes. Thus $4\mid b$ and $8\mid W$. The valuation of $S$ at two is exactly three, and $kS=120W$ gives $8\mid k$. Also $3\mid W$: if $j$ is not divisible by three, one consecutive factor is divisible by three; otherwise $m$ is not divisible by three (since $n=bm$), so $3\mid a$ and $3\mid3b-4a$. Modulo 72, $S=48$ and $120=48$, so $k\equiv W\pmod3$ and $3\mid k$. Thus $k\ge24$, implying $n<15a^2$.

## Lean

[LocalQuinticGap.lean](lean/LocalQuinticGap.lean) includes the exact homogeneous product inequality, the reduced-coordinate row-specific scale bounds, and original-coordinate necessary and sufficient conditions. The proof uses the already-certified quintic local obstruction and fixed-slope theorem, and does not require any unproved numerical estimate or arbitrary search for prime factors. Reproduce via the pinned dependencies and verify/replay-local-quintic-gap.sh. The remaining local-family case $n<45a^2$ has not been excluded.

The top-level theorem names are quintic_local_scale, quintic_local_quadratic_height, and quintic_local_quadratic_sufficient. All three compile in Lean 4.33.1 with only propext, Classical.choice, and Quot.sound. An independent exact arithmetic check ([quintic_local_gap.py](verify/quintic_local_gap.py)) of the product inequality on 20,434 small admissible reduced-coordinate triples was also consistent with the symbolic proof; this finite check is auxiliary, not the universal justification.

The fully fresh replay from committed sources, including all generated fixed-slope modules, completed 44/44 local modules on 2026-12-30, with the same three axiom reports for the final theorems.
