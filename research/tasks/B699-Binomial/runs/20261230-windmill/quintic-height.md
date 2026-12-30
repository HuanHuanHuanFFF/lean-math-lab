# A cubic reduced-numerator height bound at index five

**Unconditional, kernel-checked on 2026-12-30.** Write a legal column as
j=am, n=bm with a,b coprime, so a=j/gcd(n,j). If the original assertion
at i=5 fails, then

```
                         n ≤ 12 + 360 a³ .
```

This reduces our [previous seventh-power upper bound](numerator.md) to a
cubic, with a small explicit coefficient. It is not a proof that no
counterexample exists: the reduced numerator a may grow. For instance a
search restricted to a≤A, no matter how large a row is otherwise allowed,
has an explicit stopping row 12+360A³. The separate j|n theorem is stronger
when a=1. We do not claim worldwide priority.

## Proof in the original coordinates

Call a row x **safe** if its 2,3-part divides 12, equivalently
gcd(x,72)=gcd(x,12). If n is safe the row-zero argument gives n|60j.
These are exactly the 30 possible slopes k/60 with 1≤k≤30 in the original
half-row, and the finite proof below excludes every one. This recovers
a row condition already reported in
[Plasma AI's remaining-indices guide](https://erdosproblems.ai/wiki/research/erdos_699/remaining);
the conclusion that a bad n has 8|n or 9|n is not claimed as new.

When n is not safe, among n−1,…,n−4 choose three safe shifts t<u<v for
which G=∏gcd(n−w,12)≤24. This assertion depends only on n mod 72 and all
72 classes are checked. The rough parts are pairwise coprime: a common
prime would divide the nonzero difference |w−w'|≤3 but could be neither
two nor three.

For each of the three shifts, let q be a full prime-power component with
prime ≥5. The possibly inactive single power q=5 costs one factor 5.
Otherwise badness and the base-p no-carry condition give r=j mod q≤w.
If r=0 then q|a, since its prime cannot divide m (otherwise it would
divide w). If r=1 or 2 then q|(j−1)(j−2). If r=w then q|b−a; the only
case not yet listed is w=4,r=3 and q|3b−4a. Thus every rough part
divides the **same** number 5a(b−a)(3b−4a)(j−1)(j−2); the exceptional
factor 5 need not be paid three times. Recombining yields
```
 S=(n−t)(n−u)(n−v) | G·5a(b−a)(3b−4a)(j−1)(j−2).
```
The right side is positive for 2a≤b and j>5. Dropping shifts and using
bj=an gives (n−4)³≤S≤360a³n². Since n³≤(n−4)³+12n² for n≥4,
division by n² proves the stated bound.

## The bounded-slope branch is checked, not assumed

For a fixed slope a/b above and any shift t≤4 coprime to six in the sense
gcd(n−t,6)=1, badness implies that n−t divides 5 times the product of
|at−br| for r=0,…,t. Strip only factors 2 and 3 from this fixed integer;
they are coprime to the row. On each multiplier residue mod 6 select a
nonzero such certificate to get a finite cap for m, then try all the
eligible shifts below the cap. The 30 intervals contain 5,898 points
before filtering. Seven actual pairs (n,j) remain: (28,7), (36,15),
(210,77), (540,99), (780,247), (900,435), (5800,870). Respectively the
small witnesses 5,11,7,11,7,5,5 pass the original carry test for both
columns. In particular the endpoint p=i is retained. The generator's
arithmetic is *not* trusted: the Lean kernel checks all caps, coefficient
divisibilities, interval exclusions, and the seven direct cases.

Lean 4.33.1, pinned Mathlib: `quintic_of_denominator` and
`quintic_cubic_height` compile with only `propext`, `Classical.choice`,
`Quot.sound`. From the repository root:
```sh
bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-five-height.sh /tmp/windmill-quintic
```
[Geometry and inequalities](lean/FiveHeight.lean) · [finite-certificate soundness](lean/FiveSlopes.lean) · [certificate generator](verify/generate_five_height.py).
