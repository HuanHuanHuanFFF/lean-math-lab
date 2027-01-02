# A sharp degree hierarchy of bounded certificates at every rational direction

**Consequence for the original Erdős 699 question at \(i=3\).** Fix a rational
\(0\le\rho\le1/2\), \(C>0\) and \(\epsilon>0\). Only finitely many actual bad
pairs satisfy
\[
                 |j-\rho n|\le C n^{5/6-\epsilon}. \tag{1}
\]
Here bad means \(3<j\le n/2\) and no prime \(p\ge3\) divides both original
binomial coefficients. No lower bound on the odd part is needed. The word
**finite** is qualitative: this argument does not give a cutoff or certify
that the finite exception set is empty. The earlier [effective \(2/3\)
corridors](cubic-rational-corridors.md) remain useful for precisely this distinction.
The stronger effective critical result at the [midpoint](cubic-central-sextic.md)
is not superseded. Nothing below controls moving slopes with denominators
growing with \(n\), or all columns.

More precisely, at degree \(6s\), \(s\ge1\), the reachable exponent at every
noncentral rational direction is **exactly**
\[
               \alpha_s=1-\frac{s}{6s-1}
                     =4/5,\ 9/11,\ 14/17,\ldots \longrightarrow 5/6 .
\]
“Exactly” is a theorem about a specified polynomial-certificate space and
uniform real-tube boundedness, **not** a lower bound on where true counterexamples
can occur. At the central direction the complete critical algebra has a single
generator. These statements also show why a fixed numerator chosen separately
after inspecting each row would not constitute the same result.

## 1. Integral values and the geometric input

Use coordinates \((N,J,T)\) in the plane. Let \(V_s\) be the rational degree
\(6s\) homogeneous forms with multiplicity \(3s\) at \((1,0),(1,1)\) and
\(2s\) at \((2,0),(2,1),(2,2)\) in the affine chart \(T=1\).
Its dimension is \(d_s=3s(s+1)+1\), from the [five-point hexagon calculation](cubic-jet-hexagon.md)
(\(X=J,Y=N-J\)); even just the count of local linear conditions gives
\(\dim V_s\ge d_s\). Put
\[
               D=T(N-T)^3(N-2T)^2,\qquad A(n)=D(n,j,1).
\]
For every fixed \(G\in V_s\), \(G(n,j,1)/A(n)^s\) belongs to a **fixed rational
lattice** on all bad pairs. To prove this, on bad pairs we have
\((n-1)\mid3j(j-1)\), \((n-2)\mid12j(j-1)(j-2)\). For either row \(a=1,2\),
over \(\mathbb Q[N,J]\) the point ideals \((N-a,J-b)\) for the marked \(b\)'s are
pairwise comaximal. Their intersection is \((N-a,\prod_b(J-b))\), as also
follows by reducing modulo \(N-a\). Thus the simultaneous multiplicity
\(m\) ideal is exactly \((N-a,\prod_b(J-b))^m\). Clear the finitely many
coefficient denominators and evaluate the products; the indicated row
factor to the power \(m\) divides a fixed integer multiple of \(G(n,j,1)\).
The two row factors are relatively prime, giving the assertion.

**Independent Lean bridge.** [CubicAuxiliaryJets.lean](CubicAuxiliaryJets.lean)
starts at the original bad predicate, proves both row divisibilities and
verifies them on the whole seven-generator algebra: on a word of length \(s\),
\(A(n)^s\mid432^s\prod G_i(n,j)\). The seven generators use the sign-normalized
factors \(J-i(N-1), J-1+(1-i)(N-1)\), for \(i=0,1,2\).
At row one group factors into three pairs; at row two group them into two triples.
This Lean check is not a formalization of the final Diophantine finiteness theorem.

We use [Plasma AI's theorem: finitely many bad pairs on each fixed algebraic
curve](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_curves)
as a public **paper** input, not a result reproved in Lean here. Its strict half-row condition is harmless: if \(n=2j\), then \(2j-1\) is coprime to both \(j\) and \(j-1\), so the necessary condition \(2j-1\mid 3j(j-1)\) would force \(2j-1\mid3\), impossible for \(j\ge4\). If \(G/D^s\)
is nonconstant and bounded on the specified tube at large \(n\), its finitely
many possible lattice levels give finitely many **nonzero, fixed** polynomial
equations \(G(n,j,1)-kA(n)^s=0\). The public theorem yields (1). Without
this input, the containment in an explicit finite set of algebraic levels
is still a separate conclusion. The [published critical five-point
obstruction](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_weighted)
does not by itself establish these shrinking-direction tube statements.

## 2. The filtration at infinity

Set \(N=1,\ J=\rho+x,\ T=h=1/n\). Then \(x=j/n-\rho\), and
\(D=h(1-h)^3(1-2h)^2\). For \(|x|\le C h^\delta\), the quotient \(G/D^s\)
is bounded if all coefficients \([h^k x^\ell]G(1,\rho+x,h)\) vanish for
\(k+\delta\ell<s\). Conversely these conditions are necessary for boundedness
on the full real tube: substitute \(x=t h^\delta\); the least-weight part
is a nonzero polynomial in \(t\), so cannot vanish on the entire interval.
This argument concerns the continuum tube, not an assumed density of bad points.

At \(\delta=s/(6s-1)\), for \(k=0\) one imposes \(6s-1\) linear conditions.
For \(1\le k<s\) one imposes \(6(s-k)\). Their sum is
\(3s(s+1)-1=d_s-2\). Thus at least two independent forms have bounded
quotients; one is \(D^s\). Since \(\rho\) is rational these are linear
conditions over \(\mathbb Q\). Any independent second choice is nonconstant
after dividing by \(D^s\). This proves the stated exponents and, by choosing
\(s\) large, (1).

## 3. Why noncentral directions cannot reach the critical width in this algebra

Write \(f(z)=G(1,z,0)\). Its two highest coefficients satisfy
\[
                    [z^{6s-1}]f=-3s[z^{6s}]f. \tag{2}
\]
There is a short proof independent of the hexagonal basis. In \(G(n,j,1)\)
the coefficient of \(j^{6s}\) is a constant \(c\), and the coefficient of
\(j^{6s-1}\) is affine in \(n\). At the two marked rows the restrictions are
necessarily \(cj^{3s}(j-1)^{3s}\) and \(cj^{2s}(j-1)^{2s}(j-2)^{2s}\),
respectively. The next coefficients there are \(-3sc,-6sc\), giving (2).

If \(f=0\), then \(T\mid G\), and in fact \(G=D H\) with \(H\in V_{s-1}\).
After division by \(T\), restrict successively to the lines of row numbers
\(1,2,1,2,1\): at each step the sum of required zero multiplicities exceeds
the remaining degree, forcing that line as a factor. What remains has degree
\(6(s-1)\) and precisely the required *lower bounds* on the two multiplicities.
Conversely \(D V_{s-1}\) has zero top restriction. This kernel step does
not depend on the direction.

For \(\rho\ne1/2\) a nonzero \(f\) cannot vanish to order \(6s\) at \(\rho\):
it would be \(c(z-\rho)^{6s}\), contrary to (2). Thus for any
\(\alpha>\alpha_s\), boundedness forces \(T\mid G\), and one descends inductively,
leaving only \(D^s\). At equality the top restriction space of bounded
forms has dimension at most one: of the two coefficients in
\((z-\rho)^{6s-1}(az+b)\), (2) imposes one nontrivial relation.
The kernel is just the constants from lower level since
\(\alpha_{s-1}<\alpha_s\) (with level zero handled directly). Thus **exactly two**
sections are bounded at \(\alpha_s\), not merely at least two.

At the midpoint the [existing sextic](CubicCentralSextic.lean) homogenizes
to a member \(S\) of \(V_1\) with top restriction proportional to
\((z-1/2)^6\). This can be read off either from its expansions on the
two marked rows or the signed-connector basis; see the independent verification.
Its quotient is bounded at \(\alpha=5/6\). For any bounded \(G\in V_s\)
at that exponent, subtract a multiple of \(S^s\) to kill the top restriction
and use the same kernel step. By induction the critical quotients are exactly
the polynomials in \(S/D\) of degree at most \(s\); their dimension is \(s+1\).
Above \(5/6\) all are constant. Below this critical width the noncentral rational
result is qualitative, not the effective midpoint theorem.

## 4. Verification and scope

[Independent matrix check](verify/cubic-auxiliary-jets.py): no connector basis
is assumed. It imposes the Taylor equations at the five original points directly
on every affine monomial of degree at most \(6s\). Over two finite fields,
levels 1–3 reproduce the predicted dimensions at the slope-specific boundary,
at \(5/6\), and above it. Checks in positive characteristic support, rather than
replace, the rational proof above. [Odd-part and algebraic-slope refinements](cubic-weighted-directions.md)
give separate results, with different hypotheses and proof status.
