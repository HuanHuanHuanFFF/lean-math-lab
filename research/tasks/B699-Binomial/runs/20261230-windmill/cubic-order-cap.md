# The small totally-real cubic-order obstruction

*2027-01-02. Original triple at index 3; explicit numerical necessary condition,
not a solution of the index. Paper reduction and finite Lean kernel certificate.*

Write \(n=2^h u\), \(u\) odd, \(c=n-j\), \(t=\nu_2j=\nu_2c\), \(w=2^tu\).
Call \((n,j)\) **bad** if \(4\le j\le n/2\) and there is no prime \(p\ge3\)
dividing both original binomials. We use without claiming to formalize the
[public irreducibility theorem](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_irreducibility),
[discriminant](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_conductor)
and [local residue conditions](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_residue_groups).
They give a primitive irreducible integral cubic with three negative roots,
a simple root \(1\bmod2\) and positive integer discriminant
\[
 D=\frac{108j^2c^2(j-1)(c-1)}{w^4(n-1)^3(n-2)^2}.
\]
We assume \(8\mid n\) in the local table. This holds for remaining possible
bad triples by the public row restrictions (and also for all remaining rows
above the published finite verification range). No hypothesis about the
coefficient cubic being monic or generating the full ring of integers is used.

**Theorem.** For any such bad triple, the following lower bounds hold; the
second line additionally assumes \(n\bmod9\in\{0,1,2,5,8\}\).
These are lower bounds, not a claim that the indicated numbers occur for bad triples.

| | \(t=0\) | \(t=1\) | \(t\ge2\) |
|---|---:|---:|---:|
| all | 568 | 961 | 229 |
| indicated residues | 1944 | 3969 | 621 |

Consequently
\[
 u^4\le\frac{27n^4}{9088(n-1)^3},\qquad
 336u^4<n\quad(n\ge2048).
\]
In the second line \(u^4\le n^4/[1152(n-1)^3]\), in particular
\(1151u^4<n\) for \(n\ge3457\). These explicit constants improve the public
elementary odd-part inequality, not the asymptotic order: the public
[conductor estimate](cubic-conductor-frontier.md) is eventually stronger.

## Local and geometric reductions

1. The coefficient cubic \(aX^3+bX^2+c'X+d\) defines a totally real cubic
   field. Its simple residue root lifts to \(\mathbb Q_2\). Inside the field
   take the order with basis \(1,e=a\alpha,f=a\alpha^2+b\alpha\):
   \(e^2=af-be,\ ef=-c'e-ad,\ f^2=-c'f-de-bd\).
   These identities establish closure and integrality. Its discriminant equals
   the polynomial discriminant \(D\), by the Vandermonde determinant and the
   determinant \(a^2\) of the basis change from \(1,\alpha,\alpha^2\).
   This elementary construction is standard; see also [Delone–Faddeev cubic
   rings](https://arxiv.org/abs/1005.0672).
2. For odd \(j\), \((j-1)(c-1)\) is divisible by 8 since \(n\equiv0\bmod4\);
   after canceling the two-part of \((n-2)^2\), this gives \(8\mid D\).
   For even \(j\), divide \(j,c\) by \(2^t\), cancel that factor against \(w\),
   and cancel the 4 in 108 against \((n-2)^2\). All remaining odd squares
   are \(1\bmod8\); \(D\equiv 27(j-1)(c-1)/(n-1)^3\bmod8\) is \(1\) for \(t=1\)
   and \(5\) for \(t\ge2\).
3. At 3 write \(e=\nu_3(n-r)\), \(r\in\{0,1,2\}\). For \(r=0,1\) the indicated
   residues ensure \(e\ge2\). The public full-power labels give respectively
   \(j,c\equiv0\bmod3^e\), or \(j\equiv0,1\bmod3^e\); hence
   \(j^2c^2(j-1)(c-1)\) supplies at least \(4e\) or \(3e\) powers of 3.
   For \(r=2\), \(j\equiv0,1,2\bmod3^e\) supplies \(2e\), including \(e=1\)
   where the residue restriction is automatic. The explicit 27 in 108 remains.
4. Here is the short-vector argument (a degree-three instance of [Hunter's
   bound](https://doc.sagemath.org/html/en/reference/number_fields/sage/rings/number_field/totallyreal.html)).
   Project the three real embeddings of the order onto the plane perpendicular
   to \((1,1,1)\). Since \(1\) is primitive, the projected lattice has area
   \(\sqrt{D/3}\). Its shortest nonzero vector has squared length at most
   \(2\sqrt{D}/3\): extend a shortest vector to a basis and reduce the other
   projection along it to at most half its length; the altitude is at least
   \(\sqrt3/2\) times that length. Lift the vector back to the order, translate
   by an integer and change sign to obtain trace \(T=0,1\). The lift has
   degree 3 (a cubic field has no intermediate field) and squared length
   \(S=\mathrm{Tr}(\alpha^2)\) with \((3S-T^2)^2\le4D\).
5. Its monic minimal polynomial is \(x^3-Tx^2+bx+c\), \(S=T^2-2b\).
   The three real squared roots give \(27c^2\le S^3\) by AM–GM;
   \(b\le0\) by integrality and \(3S>T^2\). Its discriminant
   \(d=T^2b^2-4b^3+4T^3c-27c^2-18Tbc=Dq^2\), since the generated
   suborder has finite index \(q\) in our order. The embedding in \(\mathbb Q_2\)
   sends each integral element into \(\mathbb Z_2\), so this polynomial has
   a root modulo 16. It has no integral root. For \(D\le3969\) the inequalities
   give \(-21\le b\le0,\ |c|\le52,\ S\le42,\ q\le256\): indeed the depressed
   cubic gives \(d\le4(T^2/3-b)^3\le4\cdot21^3<256^2\).
   Any integer root must have absolute value at most 6. These are all the
   finite predicates checked below; none presupposes a table of number fields.

## Finite certificate and conclusion

[CubicOrderCap.lean](CubicOrderCap.lean) proves the complete Boolean screen
by kernel reduction (no native evaluator axiom), and the sharp centralized
numerator inequality. [Independent D-first Python replay](verify/cubic-order-cap.py)
uses the opposite loop order and bounds each coefficient individually. The
finite argument shows no integer satisfying the necessary predicates falls
below any indicated threshold. A survivor is not an example of a bad triple.
For perspective, the field of smallest positive totally-real cubic discriminant
[49](https://www.lmfdb.org/NumberField/3.3.49.1) does not pass the dyadic test;
a real cubic field of discriminant [568](https://www.lmfdb.org/NumberField/3.3.568.1)
does exist. The finite proof does not use these database entries.

Finally \(jc\le n^2/4\) and \((j-1)(c-1)\le(n-2)^2/4\) give
\(D w^4\le27 n^4/[16(n-1)^3]\). The two table rows imply respectively
\(Dw^4\ge568u^4,\ 1944u^4\), since an even column contributes a factor
\(2^{4t}\). Use \((1-1/n)^3>1-3/n\) for the stated rounded constants.
This avoids any appeal to effective but unspecified eventual thresholds.
