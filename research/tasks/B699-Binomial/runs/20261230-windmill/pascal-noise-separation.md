# Sharp error tolerance for identifying Boolean rank profiles

If several consecutive sizes of subsets of an unknown finite ground set are recorded only up to a positive scale and with roundoff, how close can a *different* original row and column come? This question is about the provenance of a table, not about divisibility of its entries. Its bounded-row answer depends on whether a central window is admissible. In the strictly positive lower half, short windows exhibit exceptional near-collisions which widths at least three rule out.

## Metric and main result

Take consecutive entries $x_t=\binom n{k+t}$, $0\le t\le h+1$, with $h\ge1$. The observations are the $h+1$ ratios
$$P_t=\frac{x_t}{x_t+x_{t+1}}=\frac{a+t}{m},\qquad a=k+1,\ m=n+1.$$
They are invariant under common scaling. Use the maximum absolute difference between corresponding ratios, **not** absolute or relative error of the raw binomial coefficients. The cap is $m\le M$ (that is, $n\le M-1$). Write $B_w=(h+w)/(M(M-1))$.

**Any part of the row.** For $M\ge h+3$, the minimum distance between distinct legal coordinates is
$$\min\!\left(B_1,\ \frac{h}{S(S-2)}\right),\qquad
S=M-((M-h)\bmod 2),$$
omitting the second term if $S<h+4$. The first candidate uses $m=M-1,s=M$, both starting at $a=b=1$, i.e. $k=0$. The second uses $m=S-2,s=S$, $a=(m-h)/2,b=a+1$: these are centered windows in rows two apart. The assumptions guarantee at least two admissible rows.

**Strictly positive lower-half indices.** Require $1\le k$ and $2(k+h+1)\le n$ for both windows, including the last entry. For $M\ge2h+6$ the answer is the minimum of $B_2$ and the applicable extra terms in this table:

| Span $h$ | Additional candidate | Which $S$? | Availability |
|---|---|---|---|
| $1$ | $2/[S(S-3)]$ | largest $S\le M$ not divisible by 3 | $S\ge10$ |
| $1$ | $2/[S(S-4)]$ | largest $S\le M$ congruent to 2 modulo 4 | $S\ge14$ |
| $2$ | $3/[S(S-3)]$ | largest $S\le M$ divisible by 3 | $S\ge12$ |
| $h\ge3$ | none | | |

Here the boundary candidate uses $a=b=2$, or actual starting index $k=1$. In particular, bounds obtained by analyzing only centered triples give the wrong answer on this restricted domain. At $M=18,h=1$ the second exception genuinely matters: the closest pair lies four rows apart.

**Decoding interpretation.** The exact uniform unique-identification radius for *arbitrary independent coordinate perturbations* is half the displayed minimum, with a strict error inequality. The triangle inequality rules out two explanations inside that radius. The coordinatewise midpoint of an attaining pair shows why the boundary cannot be included. This is a worst-case certificate, not a probabilistic measurement model. Two ratios from nearby rows can be arbitrarily close when the row height cap is removed.

## Why there are so few mechanisms

For $s=m+d>m$, write $X=a d-(b-a)m$. The coordinate differences are $(X+dt)/(ms)$, so the maximum over the entire interval is attained at its endpoints, with numerator $J=\max(|X|,|X+dh|)$. In particular $dh\le2J$. Equal rows with different columns have distance at least $1/m$ and cannot improve the boundary candidate.

For a whole window $1\le a$, $a+h<m$. If $J\le h$, then $d\le2$. For $d=1$, if $b\le a$ then $X+h\ge h+1$; otherwise $X\le a-m\le-h-1$. For $d=2$, $X=-h$ is forced, so $2a+h=(b-a)m$; since $0<2a+h<2m$, this gives precisely the centered construction. Any remaining numerator is at least $h+1$, and $ms\le M(M-1)$.

In the positive lower half, $a\ge2$ and $2(a+h)<m$. If $J\le h+1$, neither $d=1$ nor $d=2$ works: for $b\le a$ use $X+dh$; for $b\ge a+1$ use $-X\ge m-da$. For $d=2$ the latter is at least $2h+1$; for $h=1$ this is already 3. Thus $d\ge3$. Now $dh\le2(h+1)$ leaves only $(h,d)=(1,3),(1,4),(2,3)$. In each case $b=a+1$: for $b\le a$ the positive endpoint is too large; for $b\ge a+2$ the negative endpoint is too large. Writing $m=da+j$ leaves exactly
$$(h,d,j)=(1,3,1),(1,3,2),(1,4,2),(2,3,3).$$
Conversely each family occurs for every $a\ge2$; the numerator is $\max(j,dh-j)$ and the denominator increases with $a$. The maximum allowable $a$ gives the table. Any other pair has numerator at least $h+2$, which is achieved at the boundary.

## Evidence, scope and attribution

The identity for $P_t$ is the elementary adjacent-binomial recurrence. Exact identification from three consecutive entries using their ratios already appears in [Leroy F. Meyers, *Crux Mathematicorum* 10 (1984), Problem 857, pp. 304–306](https://cms.math.ca/wp-content/uploads/crux-pdfs/Crux_v10n09_Nov.pdf#page=33). [Our earlier fixed-gap note](pascal-profile-rigidity.md) deals with exact, not noisy, observations. The contribution investigated here is the sharp finite-cap separation in this specified metric and domain; priority for these refinements is not established.

[PascalSeparation.lean](PascalSeparation.lean) proves the actual `Nat.choose` observation formula, endpoint reduction and complete exceptional-numerator dichotomies. [PascalSharp.lean](PascalSharp.lean) proves the matching lower bounds **and** legal examples attaining them for both domains, in the half-domain evaluating the four finite families directly. Both files compiled on Lean/Mathlib 4.33.1; all nine explicit axiom audits contain only `propext`, `Classical.choice`, `Quot.sound`. The midpoint interpretation is not a claim of a formal error-correcting-channel implementation.

[Independent exact verifier](verify-pascal-separation.py): reconstructs rows by Pascal addition, makes each ratio from the raw entries, and compares **every coordinate** of each pair rather than using linearity or the endpoints. For $M\le36$ it matched 786 parameter/domain formulas after 1,411,187 full-profile distances. Examples at $M=36$: $h=1$ gives $1/1155$ for the whole row and $1/560$ in the positive lower half; $h=3$ gives $1/385$ and $1/252$.

~~~sh
# In the mathlib 4.33.1 checkout, with its normal build cache.
src=/absolute/path/to/this/note/directory
out=$(mktemp -d)
lake env lean --root="$src" -o "$out/PascalSeparation.olean" "$src/PascalSeparation.lean"
LEAN_PATH="$out${LEAN_PATH:+:$LEAN_PATH}" lake env lean "$src/PascalSharp.lean"
python3 "$src/verify-pascal-separation.py" --max-M 36
~~~

This does not shrink the open cases of Erdős #699. It quantifies when a rounded or rescaled consecutive block identifies the original coordinates uniquely; nonconsecutive observations require a separate error analysis.
