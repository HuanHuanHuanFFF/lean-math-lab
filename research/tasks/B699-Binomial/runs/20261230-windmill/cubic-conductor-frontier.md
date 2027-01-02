# What the public conductor theorem already excludes on the cubic shell

**Attribution / correction, 2027-01-02.** The overview's bare condition \(3u^4<n\) is not the whole public frontier. [Plasma AI's conductor note, §3, formulas (2)–(5)](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_conductor) already implies effective finiteness for every fixed outer portion \(u\ge\epsilon n^{1/4}\) of the dyadic shell. Thus our [mixed-radix complete-row theorem](mixed-radix-complete-rows.md) explains how two named colors cover its interior and gives a concrete Lean-checked interior, but **its asymptotic whole-row subfamily at \(u\asymp n^{1/4}\) was already excluded by public results**. Likewise the [fixed-color statistics](bounded-carry-jordan.md) on such rows measure color loss, not newly unresolved original triples. The difference matters.

Here is the quantitative deduction and how much remains. For a hypothetical bad cubic triple use the source's \(n=2^h u,\ t=v_2(j)=v_2(n-j),\ w=2^t u,\ m=h-t\). Its primitive totally real irreducible cubic has positive discriminant \(D\). The cited result gives, **unconditionally** (not the separate abc or Szpiro statements),
\[
 D\le48n/w^4,\quad D\le384j^3/(w^4n^2),\quad
 \log n\ll D\,\log^2(2D).
\]
The last inequality follows directly by taking logarithms of the explicit upper bound for \(n\) in §3 with \(B=D\), including the additive constants. These are public proof inputs, not all Lean-replayed here. In particular \(w\ge\epsilon n^{1/4}\) forces \(D\le48/\epsilon^4\) and hence an effective finite range. Inverting the monotone estimate also gives
\[
 D\gg \log n/(\log\log n)^2,\quad
 w\ll n^{1/4}(\log\log n)^{1/2}/(\log n)^{1/4},\quad
 j\gg w^{4/3} n^{2/3}(\log n)^{1/3}/(\log\log n)^{2/3}.
\]
For the inversion, if \(D>\log n\) there is nothing to prove; otherwise use \(\log(2D)\ll\log\log n\). Bounds are for growing rows; finitely many small values can be absorbed in constants. The original prime threshold and both binomial coefficients remain unchanged.

There are consequently at most
\[
 O\!\left(X^{1/4}\sqrt{\log\log X}/(\log X)^{1/4}\right)
\]
*distinct* rows \(n\le X\) still capable of containing a bad cubic column; this is an upper bound and is compatible with none. Indeed on \([Y,2Y]\) the dyadic divisor \(2^h=n/u\) is at least a constant times \(Y^{3/4}(\log Y)^{1/4}/\sqrt{\log\log Y}\); all rows are multiples of its common least admissible dyadic. Sum over doubling shelves. The original looser shell has order \(X^{1/4}\). Thus the residual row fraction within it tends to zero. This count is a **direct corollary of the public paper arguments**, not a new solution, a new conductor bound, or a proof that all sufficiently large rows are good. In particular nothing here excludes \(u\) fixed and \(t\) bounded uniformly over growing \(h\).

The degree-six connector singled out by maximal vanishing at the origin in our [five-point hexagon](cubic-jet-hexagon.md) is \(X^2Y^2(T-X)(T-Y)\). It is exactly the numerator of the public normalized discriminant apart from its scalar 108, not a new arithmetic invariant. This is a geometric explanation of why that previously published expression is distinguished among near-critical certificates.
