# 秩层影子扩张不是整除判据

**方法边界，2027-01-01。** 这是对 Boolean 格两层计数的一次独立探索。下面的分配格满足半行约束、秩对称、单峰、对数凹和严格的归一化上影扩张，但两层大小互素。它说明仅保留上述公理的证明缺少信息，**不是 Erdős #699 的反例，也没有新增已解指标**。

## 任意大指标的诊断例

取整数 $b\ge3$，令 $L=[0,b]\times[0,b]$ 按坐标偏序，总秩 $n=2b$。秩 $t\le b$ 的元素是 $(a,t-a)$，其中 $0\le a\le t$。整个秩数列为 $1,2,\ldots,b,b+1,b,\ldots,1$，有以上三个秩数列性质。取 $i=b-1,j=b=n/2$，两个层的基数却是相邻整数 $b,b+1$。

不但有反例，还能精确计算由一族元素生成的上影。对 $0\le i<j\le b$ 及非空 $S\subseteq\{0,\ldots,i\}$，第 $j$ 层上影的坐标集恰为 $S+\{0,\ldots,j-i\}$；这是因为包含关系等价于 $a\le a'\le a+j-i$。设 $S=\{a_1<\cdots<a_s\}$，记 $d=j-i$。并入这些长度为 $d+1$ 的整数区间，每个后续区间恰增加 $\min(a_{h+1}-a_h,d+1)$ 个位置。于是影子基数至少 $s+d$，且当且仅当 $S$ 是连续区间取等。对非空真子族，影子占比的增加量至少为严格正数
$$
\frac{s+j-i}{j+1}-\frac{s}{i+1}
=\frac{(j-i)(i+1-s)}{(j+1)(i+1)}.
$$
这个反例保留的是**抽象的**秩和扩张性质，不保留 Boolean 格具体的关联关系或层基数。另一个不同的边界：在 Boolean 格本身，取 $n=8,i=3,j=7$，两层大小 $56,8$ 的最大公约数为 $8$，但这里违反 $j\le n/2$。

## 二阶矩的等号：文献已有的基准，不主张原创

以图 $G$ 的边作为第二层的集合族，从 $n$ 个顶点中均匀取 $j$ 个，记诱导边数为 $X$。上影密度是 $P(X>0)$，非空图时 Cauchy–Schwarz 给出 $P(X>0)\ge (EX)^2/E(X^2)$。取等当且仅当所有**正**计数相同；空图按交叉相乘等式另算。对 $3\le j\le n-2$：

- $j=3$：匹配（允许孤立点）、覆盖所有顶点的完全二部图、完全图分别取等，且只有这些情形。
- $j\ge4$：空图、单边加孤点、覆盖所有顶点的星、完全图取等，且只有这些情形。

若所有 $j$ 元集计数相同，由 [Širáň (1980)，主定理](https://dml.cz/dmlcz/136244)，图是完全或空。否则存在独立 $j$ 元集，以及一种正计数 $h$。若 $h=1$，有公共端点的两条边能装入一个三元集，任意两条边能装入一个四元集，立即得到匹配或单边的结论。

若 $h\ge2$，取最大独立集 $I$，有 $|I|\ge j$。对任意外部顶点 $x$，它在 $I$ 中至少有一个邻居。若也有一个非邻居，在 $I$ 的同一 $j$ 元集中同时纳入二者，分别换出其中一个、换入 $x$。两次计数相差一，不可能均属于 $\{0,h\}$。所以每个外部顶点与整个 $I$ 相连，且 $h=j-1$。若外部顶点至少两个，可用二者及 $j-2$ 个内部顶点形成 $2(j-2)$ 或 $2(j-2)+1$ 条边。当 $j\ge4$ 两值都大于 $h$；当 $j=3$ 只有前者可能，外部顶点两两不相邻。最后直接验证所有列举情形。

**来源。** [Axenovich–Balogh，Theorem 2 及附录 Case 1](https://iag.math.kit.edu/downloads/discrete-math/MA-papers/a-balogh.pdf) 已覆盖 $j\ge4$ 的核心论证；其正文有更强的任意二值分类。$j=3$ 是同一思路的初等边界情形。严格归一化匹配的一般背景见 [Aydinian–P. L. Erdős](https://arxiv.org/abs/1204.5146)。查核日期 2027-01-01。该二阶矩等号不提供原题的算术结论。以上为纸证与有限验证，未作 Lean 认证。

<details><summary>独立有限核验（Python 3.10+，无需依赖）</summary>

直接枚举各顶点子集并计算二阶矩，不以分类代替证据。穷举 5、6 点全部带标记图；8、9 点作确定性抽样并显式加入等号类代表。输出依次为顶点数、所验图数、所验(图,层)数：`(5,1024,1024), (6,32768,65536), (8,1182,4728), (9,1318,6590)`。

```python
"""Second-moment equality for the upper shadow of a graph, Python 3.10+.
Default: exhaustive labeled n=5,6 and deterministic sampled n=8,9.
Every candidate is compared to the theorem using the actual moments.
"""
from itertools import combinations
from math import comb
import random

def check(n, samples=None):
    edges = list(combinations(range(n), 2))
    bit = {e: 1 << i for i, e in enumerate(edges)}
    allbits = (1 << len(edges)) - 1
    star = [sum(b for e,b in bit.items() if v in e) for v in range(n)]
    cuts = {sum(b for (u,v),b in bit.items() if ((h >> u) ^ (h >> v)) & 1)
            for h in range(1 << n)}
    masks = {j: [sum(bit[e] for e in combinations(s,2))
                 for s in combinations(range(n),j)] for j in range(3,n-1)}
    if samples is None:
        pool = range(1 << len(edges))
    else:
        rng = random.Random(6990+n)
        # Guarantee hits in every relevant equality class, not just random controls.
        match = sum(bit[(v,v+1)] for v in range(0,n-1,2))
        pool = sorted({0, allbits, match, *star, *cuts, *bit.values(),
                       *(rng.getrandbits(len(edges)) for _ in range(samples))})
    verified = 0
    for g in pool:
        matching = all((g&s).bit_count() <= 1 for s in star)
        for j, cards in masks.items():
            counts = [(g&x).bit_count() for x in cards]
            pos = sum(x>0 for x in counts); s1=sum(counts); s2=sum(x*x for x in counts)
            actual = pos*s2 == s1*s1  # includes empty by convention
            pred = (g in (0,allbits) or ((matching or g in cuts) if j==3 else
                    (g.bit_count()==1 or g in star)))
            assert actual == pred, (n,j,g,counts)
            verified += 1
    print(n, len(pool), verified)
if __name__ == '__main__':
    check(5); check(6); check(8, 1024); check(9, 1024)
```

</details>
