# A bounded reduced numerator at indices 6 and 8, via simultaneous tame shifts

**Certificate-assisted paper theorem, 2026-12-30.** At each of the indices
`i=3,4,5,6,8`, a hypothetical bad original triple satisfies an explicit
polynomial bound in the single parameter `a=j/gcd(n,j)`. In particular the
bound is `O(a^12)` at 6 and `O(a^16)` at 8. The constant is explicit but
large; this is a finiteness theorem at fixed reduced numerator, **not** a
practical exhaustive check, an upper bound on a, or the full conjecture.
The argument below does not assume a result about small columns.
The fixed polynomial witnesses have been independently checked by exact
integer substitution. The entire theorem is not presently claimed Lean-verified.

Write n=bm, j=am in lowest coordinates, let s=i−1,
L=lcm(1,...,s), C=L·(i if prime, 1 otherwise), k=s+1−π(s).
If n itself is tame, b divides C by [row-zero transfer](affine.md).
The earlier affine bound then already gives n≤s+C(sC)^i.
Otherwise at least k **nonzero** tame shifts t in [1,s] exist: at most π(s)
positions *including t=0* are spoiled. Choose any set T of k of them.
Put x=b/a=n/j and y=j. Both are positive, xy=n, x≥2 and y>i.

### A common divisor condition on a finite grid

Set G(T)={(t/r,r): t∈T, r=1,...,t}. Let P∈ℤ[X,Y] vanish on
G(T), let D be its X-degree, and put Q=a^D P(b/a,j)∈ℤ. Then each
n−t (t∈T) divides **C a Q**. Indeed take any prime power q dividing n−t.
The small primes are paid for by L, and the only possible exceptional
large prime power at most i (aside from 1) is q=p=i, paid for by C.
For all others, badness and the original no-carry conditions imply
r=j mod q≤t. The prime below q is greater than t. If r=0 then q|a:
the prime cannot divide m because it would then divide n and n−t and
hence t. Otherwise r is a unit modulo q, and br≡at mod q since bj=an.
For P=Σ c[d,e]X^d Y^e, it follows that
~~~
 r^D Q ≡ a^D Σ c[d,e] t^d r^(D−d+e) = 0 (mod q).
~~~
This is exactly the finite grid identity, without division modulo q.
It proves the claim, with no replacement of prime powers by radicals.

### Combining the rows

If an integer W is divisible by each n−t, then
~~~
      product(t in T)(n−t) divides L^(k−1) W.                  (1)
~~~
For k=1 this is the hypothesis. Inductively delete the smallest and the
largest shift in turn. With M=L^(k−2)W and P0 the product over the k−2
internal shifts, the induction hypothesis gives x0·P0 | M and y0·P0 | M,
where x0=n−min(T), y0=n−max(T). Subtracting the integer quotients
M/(y0·P0)−M/(x0·P0) gives (x0−y0)M/(x0·y0·P0). As x0−y0 divides L,
(1) follows. This proof is also valid for signed W. In our setting n≥2s.

### Two geometric regimes

If x≥y, take P=∏_{h=1}^s(Y−h), D=0. Since y>i, this P is nonzero
and |P|≤y^s≤n^(s/2). Since 2k−s≥1 at each stated index, (1) yields
n^k/2^k≤L^(k−1)Ca n^(k−1/2). This already gives a quadratic height.

If x≤y, for each T the files in [verify/grid](verify/grid/) supply P with:

- P(0,Y)=c00 is a **nonzero constant**.
- Each nonzero monomial satisfies e<k and d+e<2k.
- P vanishes on the entire G(T).

If Q=0, reducing the homogeneous expression modulo b gives b | c00 a^D;
as gcd(a,b)=1 this implies b | c00. The old affine bound gives
n≤s+C(s|c00|)^i. If Q≠0, every monomial at (x,y) is at most n^(k−1/2):
for d≥e use x≤√n and x^d y^e=n^e x^(d−e); for d<e use
x^d y^e=n^d y^(e−d)≤n^e. Consequently, writing N(P) for the sum of
absolute coefficients, (1) gives
~~~
    n^k/2^k ≤ L^(k−1) C a^(D+1) N(P) n^(k−1/2).
~~~
Cancel and square. With B the maximum of C and the |c00|, M the greatest
N(P), and D* the greatest D among all the fixed certificates, both regimes
and the zero cases give
~~~
n ≤ max(s+C(s B)^i, (2^k L^(k−1) C M)^2 a^(2D*+2)).
~~~

### What was actually checked

Run `python3 verify/grid/check.py` here. The checker uses the standard
library, no polynomial solvers and no floating-point arithmetic. It confirms
every required subset T occurs exactly once and checks every coefficient
condition and every grid equation as an **integer identity**. There are
53 polynomials and 695 grid evaluations. Per-index constants, l1 norms and
degrees are in [counts.txt](verify/grid/counts.txt). An optional independent
generation route is `python3 verify/grid/generate.py` (SymPy, exact rational
linear algebra), followed by the separate checker; certificate validity
does not depend on choosing the same linear-system solution.

The comparable estimates [previously recorded here](numerator.md) are
stronger at 3–5; the extension to 6 and 8 is the point of this construction.
A bounded reduced **denominator** or bounded smooth part of n is different.
External claims about finiteness at a whole index, when accepted, do not
supply these explicit polynomial bounds by themselves. No priority claim.
