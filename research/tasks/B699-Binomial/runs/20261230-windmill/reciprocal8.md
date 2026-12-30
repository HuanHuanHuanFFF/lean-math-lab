# Index eight: all reciprocal columns by an integer-gap argument

**Complete locked Lean 4.33.1 certification and two independent finite checks, 2026-12-30.**
For every original triple with i=8, 8<j≤⌊n/2⌋ and j|n, the required common
prime exists. The potential ratio b=n/j and the column j are *both*
unbounded in the statement. This differs from the earlier fixed list of
denominators and from a numerical row cutoff. The entire implication is now checked by the Lean kernel.

Assume a bad reciprocal triple n=bj. The zero-shift transfer implies that b
has no prime factors above seven. If the 2,3,5,7-part of n divides L=420,
then b|420 and the finite check below also covers this case. Otherwise
there exist four distinct tame shifts T⊂{1,...,7} for which
G=∏_{t∈T} gcd(n−t,420)≤5040. Here tame means 8,9,25,49 do not divide the
position. This assertion depends only on n mod 88200; both checkers enumerate
all classes, in very different orders. Of these, 23,688 classes are not tame
at shift zero. The maximum of the least available products is exactly 5040.
Write S=∏_{t∈T}(n−t). The four numbers z_t=(n−t)/gcd(n−t,420) are
coprime to 210 and pairwise coprime, since differences between shifts
are at most six.

Define
~~~
 A=(b−1)(5b−6)(5b−7)(6b−7),    B=(j−1)(j−2)(j−3)(j−4).
~~~
Each z_t divides AB. For any primary component q of z_t, its prime is ≥11.
No carry in the original column gives r=j mod q≤t. It is nonzero because
bj≡t (mod q) and t≥1 is a unit. Values r=1,...,4 use B. For r>4
the possibilities for t/r are 1, 6/5, 7/5, 7/6, giving exactly the four
linear factors of A (r is a unit). This uses the entire q, not only its
prime. Pairwise coprimality gives S | GAB. Separately, every z_t divides
Y₇=∏_{r=1}^7(j−r), hence S | GY₇.

**The missing unit of an integer.** AB>0. Each (db−c)(j−r) paired with
any t∈T is strictly less than d(bj−t), since c≥d, j>t and db−c>0.
The four leading coefficients d multiply to 150, hence
0<AB<150S. The integer GAB/S is therefore ≤150G−1. Using S≤b⁴j⁴ gives
~~~
                        b⁴j⁴ ≤ G(150b⁴j⁴−AB).
~~~
Dropping all second and higher order overlap terms in a *product-loss*
bound (equivalently, the inequality 1−∏(1−u_h)≤Σu_h for 0≤u_h≤1),
~~~
 150b⁴−A ≤ 715 b³,         j⁴−B ≤ 10 j³.
~~~
Here 715=150·(1+6/5+7/5+7/6) and 10=1+2+3+4. Expand the loss as
(150b⁴−A)j⁴ + A(j⁴−B), and cancel b³j³. This yields
~~~
                 bj ≤ G(715 j+1500 b),    min(b,j) ≤ 2215G.
~~~
In fact b≤2215G: it is immediate for b<7, and for b≥7 each n−t is
at least b(j−r) for each r≥1. Thus b⁴B≤S≤GY₇, so b⁴≤Gj³. If j≤2215G
this implies b≤2215G as well. In all cases b≤11,163,600. The integer—not
just asymptotic—separation from 150G is essential at this four-by-four
boundary.

### Kernel checkpoint: the entire unbounded analytic reduction

`eight_reciprocal_den_certified` in [EightDenCertified.lean](lean/EightDenCertified.lean)
has no table assumption: it takes the original legal column, n=bj and absence
of a common prime and proves b≤11,163,600. Its dependencies include a kernel
proof of the complete periodic row cover, not an axiom or a Python Boolean.
The locked compiler reports only `propext`, `Classical.choice`, and `Quot.sound`.
Rebuild from the repository root with a fresh output directory:
`bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-eight-den.sh /tmp/windmill-eight-bound`.
This earlier standalone checkpoint covered the height; the subsequent complete kernel certificate also covers the finite denominator elimination below.

### Exhausting the bounded ratios

Only 2,203 positive 7-smooth denominators in [2,11163600] remain. For a
nonresonant tame shift, n−t must divide gcd(n−t,420) times the least common
multiple of the 2,3,5,7-free parts of |t−br|, r=0,...,t. Every potentially
bad residue pattern has at least one such shift; this is checked for the
whole period of j, 88200/gcd(b,88200). The final finite enumeration covers
arbitrarily large j without iterating over all rows below a global height.

- `python3 verify/reciprocal8.py`: masked shift cover, bounded small-form
  primary exponents, divisor expansion of the lcm. Its coarse superset
  has 616 pairs (b,n); the largest is at row 1,396,983,242,035,000,000,000.
  Intersecting the other necessary shift conditions leaves none.
- `python3 verify/reciprocal8_independent.py`: builds the row cover by CRT
  cells, the smooth denominators by a separate exponent box, and uses
  individual divisors found by paired trial divisors on fixed |t−br|≤78,145,200.
  The rough parts of distinct forms at a fixed shift are pairwise coprime
  (a large common prime would divide b(r−r') but cannot divide b or 1≤|r−r'|≤7).
  This permits simple cartesian products instead of the first program's
  prime-exponent tables. It obtains 10,462 (shift,small-part) assignments and
  174 coarse pairs before the initial-row filter; zero survive. The two
  coarse counts need not agree: their chosen covers and filters differ.

The common-prime conclusion is only for the original indicated family.
No claim of worldwide priority; see the [public frontier](frontier.md).

### Complete kernel replay

The final theorem `Windmill699.index_eight_of_column_dvd` compiled through all 809 local modules, with only `propext`, `Classical.choice`, and `Quot.sound`. It does not assume a height cutoff, an external finite search, or a primality oracle. The generator supplies fixed denominators, prime-power lists, and a balanced lookup tree; Lean checks the list coverage, primality, modular masks, exclusions, and the original conclusion. The fixed prime lists are checked by integer identities, not trusted from Python. See [packet soundness](lean/EightPacket.lean), [coverage and gluing](lean/EightIndex.lean), and the [separate generator](verify/generate_eight_packets.py). The roughly two million small divisor endpoints are not stored as duplicated proof artifacts.

From the repository root with the pinned Lake environment:
~~~sh
bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-eight.sh /tmp/windmill-full-eight
~~~
