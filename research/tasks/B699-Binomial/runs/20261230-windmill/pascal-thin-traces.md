# When a complete ternary borrow trace contains only a few columns

The complete trace of a column \(j\) in the full Pascal row \(n\) is the sequence of truth values \(j\bmod3^e>n\bmod3^e\), \(e\ge1\). It contains the positions, not just the number, of the ternary borrows. Define \(m(n)\) as the smallest nonempty trace-class size. The trace may be chosen *after* seeing the entire row.

There are two motivations. A singleton prevents an arbitrary complete trace in one color from looking uniform in another. On the rows \(4\cdot2^h\), singleton existence [is exactly the digit condition in Erdős #406](pascal-mid-trace.md). And in the original index-three problem, a trace of the named color 3 may disclose far more than whether the color occurs. The following results describe exactly what small classes mean, how frequently they occur, and how their size controls uniform residue estimates both on the full and on the legal half row. They do not prove Erdős #406 or #699.

## 1. Exact digital rectangles and the first gap

For a column \(j\), let \(x_i,y_i\in\{0,1,2\}\) be the low-first ordinary digits of \(j,n-j\). Put \(s_i=x_i+y_i\), BEFORE carrying. Two columns have the same complete trace exactly when they have the same list of sums \(s_i\), padded with zeros. Indeed at every cut \(q=3^e\) the low residue sum is \(n\bmod q\) plus \(q\) times the recorded carry. Subtracting consecutive cuts recovers every \(s_i\); conversely the sums recover all cuts. Each coordinate can vary independently. Therefore
\[
 V(s)=\prod_i f(s_i),\qquad (f(0),f(1),f(2),f(3),f(4))=(1,2,3,2,1).
\]
Every finite word \(s_i\in\{0,\ldots,4\}\) with \(\sum s_i3^i=n\) is realized. For \(3^L>n\) there are no positive summands above the first \(L\) digits. In particular the formula describes actual full-row classes, not a surrogate automaton.

Write \(a=\#\{i:s_i=1,3\}\), \(b=\#\{i:s_i=2\}\). For \(n\) even, \(a\) is even. For \(4\mid n\) and \(a=0\), reducing \(\sum s_i3^i\) modulo four makes \(b\) even too. Consequently if \(4\mid n\), every odd-sized class has size \(9^k\); every even-sized class has size divisible by four. There are **no sizes 2 or 3**. Size four means exactly two entries equal to 1 or 3, all others 0 or 4. Equivalently the row is \(4C+\epsilon_i3^i+\epsilon_j3^j\) with \(i<j\), \(C\) a 0/1-trit integer, and \(\epsilon=+1\) at a 0 trit of \(C\), or \(-1\) at a 1 trit of \(C\). Divisibility by four constrains the signs and parities; the formula does not require \(i,j\) to be consecutive. This class has four columns with offsets from \(n/2\) exactly \((\pm3^i\pm3^j)/2\). All four sign choices occur. A row can have classes of more than one small size.

[Lean: PascalTraceCubes.lean](PascalTraceCubes.lean) proves trace/signature equivalence, an exact finite cardinality theorem for the set of ACTUAL Pascal columns, and the preceding parity spectrum on every row divisible by four. In particular the finite-volume statement is not only a paper analogy.

## 2. Sharp frequency of bounded-size classes

For an integer \(K\ge1\), define the small integer
\[
 d(K)=\max\{a+b:\; a,b\ge0,\ a\ {\rm even},\quad
       (a>0\ \text{or}\ b\ {\rm even}),\quad 2^a3^b\le K\}.
\]
The zero pair is allowed. With absolute row size \(X\to\infty\),
\[
 \#\{0\le n<X:4\mid n,\ m(n)\le K\}
   =\Theta_K\!\left(X^{\log_3 2}(1+\log X)^{d(K)}\right).                 \tag{1}
\]
This counts ROWS only once, not witness words. The polynomial correction is real: \(d(1)=d(2)=d(3)=0,\ d(4)=\cdots=d(8)=2\). There is no universal constant times the singleton count that covers even the first genuinely larger class.

**Upper bound.** In a length-\(L\) witness at most \(d(K)\) digits differ from the two anchors 0,4. Choosing their locations and values and choosing all the other anchor bits gives \(O_K(2^L(1+L)^{d(K)})\). Use \(L=\lceil\log_3 X\rceil\), allowing a spare digit for small \(X\).

**Matching lower bound, including possible duplicate word representations.** Take a maximizing pair \((a,b)\) and \(s=a+b\). Choose \(s\) marked positions of the same even parity, distance at least six apart, away from both boundaries. There are \(\gg_K L^s\) choices. At the \(a\) designated positions put 1 or 3, and at the other \(b\) put 2. Choose the letters 1,3 so the row is \(0\bmod4\): when \(a\ge2\) is even their residues \(\pm1\) can give either even class modulo four; if \(a=0\), \(b\) is even. Other digits are freely chosen from 0,4 except the following two guards per marked digit.

In normalization to ordinary ternary digits a 0/4 anchor emits \(c+c'\), with incoming and outgoing binary carries \(c,c'\), and its outgoing carry is its anchor bit. Thus adjacent ordinary digits 02 or 20 are impossible across two unchanged anchors. Guard 1 with previous 4 and following 0: it emits 20 starting at that mark. Guard 3 with previous 0 and following 4: it emits 02. Guard 2 with previous 0 and following 0: it emits 20. The guards are disjoint. There are \(\gg_K 2^L\) free anchor choices per set of marks. In the normalized row there are at most \(2s\) forbidden adjacent pairs touching marks (including upper zero padding). Every one of the \(s\) original marks starts such a pair. Hence the row identifies the possible mark positions up to a \(K\)-dependent bounded ambiguity. Once marks and their letters are fixed, the other bits form an ordinary base-three 0/1 word after subtracting those marked contributions and dividing by four, so are unique. Distinct rows have thus been counted \(\gg_K 2^L L^s\) times in total, after bounded multiplicity correction. The case \(s=0\) is immediate from unique expansion. Since each resulting \(n<2\cdot3^L\), taking \(L=\lfloor\log_3(X/2)\rfloor\) concludes (1).

For any fixed odd \(u\) coprime to 3 and any interval of \(H\) nonnegative integer exponents, at most
\[
 O_K(H^{\log_3 2}(1+\log H)^{d(K)})
\]
of its rows \(4u2^h\) can have \(m\le K\). This is an **upper bound**, not an orbit asymptotic. Choose \(3^L\asymp H\). Powers of 2 run once through the units modulo \(3^L\) per \(2\cdot3^{L-1}\) steps. The admissible low \(L\) digits of a witness have at most \(d(K)\) nonanchors by the *global* parity constraint; there are \(O_K(2^L L^{d(K)})\) possibilities, each low residue repeated \(O(1)\) times in the given interval. For \(K=1\) this is the familiar exponent in [Jeffrey Lagarias, *Ternary expansions of powers of 2*, Theorem 1.4](https://arxiv.org/abs/math/0512006), not a new proof of finiteness of exceptional powers. The thickening by arbitrary fixed class size and the exact integer-row count are the distinct statements. Compare also the established valuation-distribution literature of [Barat and Grabner (2001)](https://doi.org/10.1112/S0024610701002630). No priority claim is made.

## 3. Exact count at the first nontrivial threshold

When \(L\ge2\), among \(0\le n<3^L\) divisible by four,
\[
 \#\{m(n)\le4\}=2^{L-5}(L^2-L+14),\qquad
 \#\{m(n)=4\}=2^{L-5}(L-2)(L+1).
\]
For low \(L\) the powers of two on the right may be fractional; the displayed products are integers. The singleton count is \(2^{L-1}\): write \(n=4C\), equivalently all sums are anchors. Among \(L\)-digit binary-trit \(C\) and its partner \((3^L-1)/2-C\), exactly one lies below \(3^L/4\). More explicitly the midpoint is \((3^L-1)/4\) and if integral its \(L\) ternary digits are NOT all 0/1 (otherwise it coincides with its digitwise-complement partner, impossible for \(L\ge1\)); the integer cutoff \(4C<3^L\) includes exactly one of each pair.

Here is an exact transfer certificate for the nontrivial formula. In finite prefix normalization keep the two cheapest possible products with outgoing carry 0 and 1, capped at the rejecting value 5. Write them \(A,B\). An observed ordinary ternary digit \(d=0,1,2\) respectively gives
\[
 (A,\min(2A,3B)),\quad(\min(2A,B),\min(A,2B)),\quad(\min(3A,2B),B)
\]
with each new component capped again. Start at \((1,5)\). The extra state \(r\mapsto d-r\pmod4\) tracks the normalized processed word modulo four up to a sign. Reject the dead pair \((5,5)\); at length \(L\) accept iff \(A\le4,\ r=0\). There are 15 reachable nondead states including the initial state. Let \(T\) count their digit transitions, \(v\) the acceptance column, \(e\) the initial unit row, and \(D=T-2I\). The finite integer certificate is
\[
 u=eT^2D^3=(0,0,0,-1,1,1,-1,0,0,0,-1,-1,0,1,1),\qquad
 uT=u,\quad uv=0.
\]
The ordering is deterministic breadth first from the start, exposing digits 0,1,2 in that order. Thus the third difference at growth base 2 of \(eT^Lv\) vanishes for all \(L\ge2\); \(L=2,3,4\) give \(2,5,13\), which yield the displayed quadratic. [Executable certificate](verify/pascal-thin-traces.py); it builds the transition relation rather than trusting this vector or a recurrence fitted to sample values.

## 4. A criterion for actual conditional mixing, not only a counting curiosity

Write \(D(n)\) for the supremum, over all complete ternary trace classes, of the largest absolute discrepancy of a single residue \(J\bmod5\) from \(1/5\) for a uniform column in the class. There are absolute constants \(c,C>0\) such that for every \(n\),
\[
        (5m(n))^{-1}\le D(n)\le C m(n)^{-c}.                          \tag{2}
\]
Hence on **any** prescribed sequence of rows, uniform residue mixing over *all* complete traces holds if and only if their minimum class size tends to infinity. This characterizes exactly what remains beyond the singleton/digit condition; eliminating singletons alone is insufficient as a deduction.

Indeed no ternary class size \(V\) is divisible by five. Its residue counts are integers, so a size-\(m(n)\) class has discrepancy at least \(1/(5m(n))\). In the other direction a width-2 or width-3 coordinate gives a uniform consecutive interval of two or three trits times a unit \(3^i\bmod5\). At each nontrivial fifth-root character its normalized modulus is at most some fixed \(\gamma<1\). There are \(t\ge\log_3 V\) such independent coordinates. Fourier inversion gives \(4\gamma^t/5\) as upper bound. For any fixed power of 5 the same proof works, with constants depending on that power.

The **upper** assertion persists for the true legal half \(4\le J\le\lfloor n/2\rfloor\) of every sufficiently large class, including nonsymmetric residue tests. Reveal the uppermost \(\lfloor t/2\rfloor\) nontrivial coordinates; the first trit where \(J\) and \(n-J\) differ determines the half. The chance that all revealed coordinates tie is at most \(3^{-\lfloor t/2\rfloor}\) (a width-2 digit cannot tie; width 3 ties with probability \(1/3\)). On the branches where the half has been decided the lower free coordinates remain independent. Removing \(J=0,1,2,3\) costs at most \(4/V\) before normalization, and the full lower half has mass at least \(1/2\). This proves a uniform \(O(V^{-c'})\) bound for a possibly smaller \(c'>0\); it applies as \(V\to\infty\). Do **not** assert the converse for the trimmed half: its denominator can be divisible by five and tiny full-row classes may disappear on trimming.

**Independent arithmetic controls.** Literal modular subtraction classified 2,003,001 columns in 35,489 actual classes for rows through 2000, checked every cardinality against the product and minima against a separate two-carry recurrence. The 15-state certificate is exact for every length. In the finite orbit \(0\le h<1,000,000\) of \(4\cdot2^h\), the ONLY exponents with \(m\le4\) are \(h=0,2,4,6,8\), with minima \(1,1,4,4,1\). The scan rejects by exact low digits (514 exponents required extension beyond 30 trits), then computes full exact integers for the surviving cases. No claim is made about higher exponents. The code requires only Python's standard library. The growth theorem, first nontrivial count, Fourier conclusions and orbit screen are **paper/computational**, not Lean-certified; Lean covers the underlying true-class cardinality and congruence gap. These results alone do not remove a complete original-problem indicator.