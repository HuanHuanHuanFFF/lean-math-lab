# Index four: an explicit two-row bottleneck and fifth-power height

Let $n=bm$ and $j=am$ in an admissible triple at $i=4$. A hypothetical failure in the original two binomial coefficients would imply
$$
 b\le7a^3,\qquad m\le14a^2,\qquad n\le98a^5.
$$
Taking $m=\gcd(n,j)$ sharpens the earlier seventh-power bound in the reduced numerator; no coprimality hypothesis is required in the proof. In particular **every $j\mid n$ is good at $i=4$**, for all sizes, as $a=1$ gives $n\le98$ for a failure and all $n\le100$ are checked. The reduced numerator is not bounded in general.

There is a more informative estimate. Set $g=\gcd(2b-3a,j-2)$. Every bad triple has $n\le7a^2g$, and $g\mid2(n-3)$. Unless $n\bmod36$ is one of $9,18,20,28$, badness even forces $n\le7a^2$. This identifies a particular original shift and residue, rather than just counting powers of $a$.

## Where the extra factor comes from

A shift $x$ is safe if $\gcd(x,36)=\gcd(x,6)$, i.e. $4\nmid x$ and $9\nmid x$. If $n$ is safe, the zero-shift lemma forces $n\mid6j$, hence $n=2j,3j$ or $6j$. For these fixed ratios $b$, a single safe positive shift $t\le3$ with $0<\prod_{r=0}^t|t-br|$ forces $n\le t+6\prod_{r=0}^t|t-br|\le100$; existence is checked on the 36 residue classes for each ratio. Every admissible pair in the finite base is checked inside Lean using both original binomial carry conditions at the same explicit prime.

If $n$ is not safe, choose two safe shifts $1\le t<u\le3$ with $G=\gcd(n-t,6)\gcd(n-u,6)\le6$. A 36-class table certifies this; one can choose $u=2$ outside the four exceptional residues. The remaining parts of the two row factors are coprime: a common prime would divide $u-t\le2$ but would not divide six.

At a safe shift $w$, let a full component $q$ have prime base at least five. Badness forces $r=j\bmod q\le w$ and $br\equiv aw\bmod q$. For $r=0$ we have $q\mid a$; for $r=1$ we have $q\mid j-1$; for $r=w$ we can cancel the unit $w$ to obtain $q\mid b-a$. The only remaining cell is $(w,r)=(3,2)$. It requires **both** $q\mid 2b-3a$ and $q\mid j-2$. Thus the product $S=(n-t)(n-u)$ divides
$$
 G a(b-a)(j-1)c,\quad c=1\ \text{if }u=2,\quad c=g\ \text{otherwise}.
$$
No inactive prime at the original threshold is lost: four is not prime. The location assertion follows from
$2(n-3)=m(2b-3a)+3(j-2)$.

For $n>100$ we have $6n^2\le7(n-3)^2\le7S$. Using $bj=an$ and $G\le6$ gives $n\le7a^2 c$. Now $g\le j$ gives $b\le7a^3$, and $g\le2b$ gives $m\le14a^2$. This is effective and elementary; it does not replace whole-index results with ineffective constants or settle $i=4$. Compare the [original fixed-numerator bounds](numerator.md) and [Plasma AI's different small-cofactor estimates at four and five](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/small_cofactors_effective); we make no priority claim.

Kernel replay from the locked repository root:
~~~sh
bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-four.sh /tmp/windmill-quartic
~~~
The statements are quartic_bottleneck, quartic_fifth_height, and quartic_of_column_dvd (only the three standard axioms). [Cell identity and residue cover](lean/FourCell.lean) · [small original rows](lean/FourBase.lean) · [height and divisibility family](lean/FourHeight.lean).
