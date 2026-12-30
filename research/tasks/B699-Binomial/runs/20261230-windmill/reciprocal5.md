# Every reciprocal column at the quintic index

**Theorem.** If `5<j≤n/2` and `j∣n`, some prime p≥5 divides both original coefficients `choose(n,5)` and `choose(n,j)`. Both j and n/j are unbounded. This is not a complete exclusion of index 5.

Write n=bj, b≥2, and assume the contrary. If b divides 60, use the denominator check below. Otherwise n is not tame: the zero-shift lemma at i=5 would make n divide 60j. Only 2 and 3 can spoil shifts 0,1,2, and each spoils at most one. Thus n−t is tame for some t=1 or 2. In this case b>2. The [symmetric trace](numerator.md) simplifies to
```
                 bj−t | 60(b+j−t−1).
```

**Why this is finite even though both coordinates are free.** Let k be the positive quotient, x=min(b,j), y=max(b,j). Then
`(kx−60)(x+y−t−1)=k(x−1)(x−t)>0` and
`(60−kt)(x+y−t−1)=k(x−t)(y−t)>0`.
Consequently 1≤k≤60 and kx>60. From `kxy=60(x+y−t−1)+kt≤120y` obtain x≤120. Finally
```
          (kx−60)y=60(x−t−1)+kt.
```
Every pair can therefore be tested by these bounded k,x, checking the exact quotient and **both** coordinate orders. An independent parametrization uses `(kb−60)(kj−60)=(60−k)(60−tk)`. The two methods give the same 45 ordered pairs for t=1 and 86 for t=2 with b>2,j>5; their union has 131 pairs.

**Fixed denominator branch.** For every t in {1,2,3,4} coprime to 6 after shifting, i.e. gcd(n−t,6)=1, a necessary condition is
```
              n−t | 5 ∏_{r=0}^t |t−br|.
```
This is the original full-power row divisibility specialized to a=1; the factor 5 is necessary for the possible inactive boundary prime. Select t from [1,2,1,2,3,4] at the six residues of n mod 6. For each b≥2 dividing 60 and every j mod 6 this choice has nonzero product. Thus n is bounded by that product times five plus t. The maximum candidate multiplier caps, before testing further shifts, are:
```
b    2   3    4     5   6    10   12   15     20  30  60
j   24  14  169  4224   4  4819    4  242  26889   4   4
```
There is no elementary primality heuristic in this cutoff. Applying the necessary condition at *all* clean t to each branch leaves exactly n=28, j=7 in both. The original p=5 works there. This small example and the clean-shift determinant step for quintic rows already occur in [Plasma AI's i=4,5 row-zero analysis](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/indices_4_5_row_zero); prior B699 notes already prove the reciprocal families at i=3 and i=4. The trace step handles the previously unbounded denominator in this i=5 reciprocal subfamily. This is not a priority assertion.

**Evidence.** Run `python3 verify/reciprocal5.py` in this directory. It independently reconstructs both finite trace enumerations and checks their literal equality. For Lean use `verify/replay-reciprocal.sh` with a fresh external build directory from the repository root; the top declaration is `Windmill699.index_five_of_column_dvd`. No finite scan is substituted for the reduction from all unbounded rows.
