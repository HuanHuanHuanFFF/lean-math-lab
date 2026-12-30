# Cubic index: primitive rational strips and the central complementary family

**Scope.** Suppose the original admissible pair is bad at $i=3$. Write $n=bm, j=am$; the strongest choice is $m=\gcd(n,j)$. Put $D=b-2a$. All three assertions below keep the original pair and the full prime threshold. They do not exclude arbitrary rows and columns.

* $D>0,\quad m^2\le7a,\quad m^2\le2D,\quad m^2\le b$. In particular $m^3\le n$.
* $n\le1+21a^3$ and $n\le1+6D^3$. Consequently if **$n-2j$ divides $n$** the original pair is good, with no bound assumed on either input.
* For every reduced $0\le r\le s, s\ge2$, set $q=|sa-rb|$. Then **$n\le\max(2+162s^3,15625q^6)$**. This concerns distance in the *primitive* lattice: the unnormalized determinant $|sj-rn|=mq$ may grow with the row. For fixed $r,s,Q$, the whole strip $q\le Q$ is effectively reduced to finite height, not just one original affine line. Nothing bounds $q$ on the entire triangle.

## Proof

The existing row-power lemma, with all powers of two and the exceptional single factor of three accounted for, shows that $4\nmid n$ would give $n\mid 6j$. In the admissible range $n=2j,3j,6j$. The tame shift $n-1$ if $n$ is even and $n-2$ if $n$ is odd rules these out above 100. All admissible pairs at $n\le100$ are checked by small-prime base-digit certificates inside Lean. Thus badness implies $4\mid n$ and $n>100$.

For $t=1,2$, at every active full large-prime power of $n-t$ a bad column is congruent to some $0\le r\le t$; the same power divides $br-at$. The endpoint cells cost just $a$ or $b-a$, since the prime is larger than $t$; the only other cell $(t,r)=(2,1)$ costs $b-2a$. The two consecutive row factors are coprime, so both divide the *same* product jointly:
$$
 (n-1)(n-2)\mid 6a(b-a)(b-2a).
$$
The central case is impossible: $n-1\mid3j(j-1)$ and $n-1\mid3((n-2j)^2-1)$ in the signed sense. Since $n\ge8$ and $n$ is even, any bad pair satisfies $n-2j\ge2, n\le1+3(n-2j)^2, n\le1+3j^2$. All right-hand sides used as heights are now positive.

Since $6n^2\le7(n-1)(n-2)$, we get $b^2m^2\le7a(b-a)D$. Apply $4a(b-a)\le b^2$ and $8aD\le b^2$ to obtain the three displayed scale restrictions. Substitute in the two shift-one heights for the endpoint and central cubic bounds. If $m=\gcd(n,j)$ and $n-2j\mid n$, then $D\mid b, D\mid2a$. Since $(a,b)=1$, $D\mid2$, and the central bound puts $n\le49$, already excluded.

For the last assertion, if $mq\le s$, the general affine theorem gives $n\le2+6(3s)^3$. Otherwise the cheaper offset version gives $n\le1+6(s+mq)^2\le25m^2q^2$. Thus $b\le25m q^2$, and $m^2\le b$ implies $m\le25q^2$, giving $n\le15625q^6$. This uses no information about the prime factors of the comparison direction.

## Independent context and replay

Plasma AI's [index-three research note](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three) and [residue-group proof](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_residue_groups) contain stronger *different* restrictions in original coordinates, including a claimed effective boundedness theorem for $j\ll n^{3/4}$ or $n-2j\ll n^{3/4}$ and qualitative finiteness on each fixed algebraic curve. They also give bounds with the odd part of the row. We do not claim the first cubic restrictions or use those external papers as Lean assumptions. A strip defined using a variable gcd is not a fixed original line. Neither result proves global finiteness. Priority of the exact normalized bounds has not been established.

From the repository root with its pinned Lake environment:
```sh
bash research/tasks/B699-Binomial/runs/20261230-windmill/verify/replay-cubic.sh /tmp/windmill-cubic
```
Kernel results: `cubic_endpoint_heights`, `cubic_farey_separation`, `cubic_of_central_gap_dvd`. See [the two-row argument](lean/CubicFarey.lean) and [the consequences and finite base](lean/CubicTransverse.lean).
