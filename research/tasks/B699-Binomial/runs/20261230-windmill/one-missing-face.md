# 删除一个正中层面就足以破坏秩数推广

**方法边界，2027-01-01；纸证与独立有限核验。** 这比[一般秩层反例](shadow-obstruction.md)更贴近 Boolean 格。原题本身一项也没有被推翻或解决；这里针对将其推广到接近 Boolean 的拟阵秩数的猜想。没有以有限实验代替数学证明，也不主张已获文献优先权。

## 1. 两个接近 Boolean 的族

给定 $j\ge3$，设 $N=2j+1$（底集点数），$i=j-1$。以下两个拟阵的秩均为 $2j$；不论用点数或用秩定义半行边界，都有 $i<j\le\lfloor n/2\rfloor$。记 $A=\binom{N}{j-1}, B=\binom{N}{j}$。

**独立集层。** 选一个固定 $j$ 元集 $F$，禁止所有包含 $F$ 的集合，其他集合保留。这是 $U_{j-1,j}\oplus U_{j+1,j+1}$ 的独立集：第一块可自由选至多 $j-1$ 个点，其余全部自由。低于 $j$ 的所有层完全没有变化；第 $j$ 层恰少了一个集合，故目标层数为 $(A,B-1)$。从整座幂集删除的比例恰为 $2^{-j}$。

**平坦集层。** 令第一块大小为 $j+1$，秩为 $j$，其余 $j$ 点自由。这次取 $U_{j,j+1}\oplus U_{j,j}$ 的 **平坦集几何格**，不是独立集。第一块的平坦集为大小至多 $j-1$ 的子集或整个第一块；后者的秩是 $j$。所以低于 $j$ 的层均保持不变；原来第一块的 $j+1$ 个 $j$ 元集在该层变成一个秩 $j$ 的平坦集，秩数为 $(A,B-j)$。按实际保留的底集子集数计算，只有第一块恰选 $j$ 个点的集合不闭，损失比例 $(j+1)/2^{j+1}$。

**两例皆无满足门槛的公共素因子。** 双计数相邻层的包含对得 $jB=(j+2)A$。若某数同时整除 $A$ 和 $B-1$，则也整除 $j$；若同时整除 $A$ 和 $B-j$，则也整除 $j^2$。当 $j$ 为合数，其任何素因子至多 $j/2<j-1$；其平方没有新素因子。当 $j=p\ge3$ 为素数时，由
$$
(1+x)^{2p+1}\equiv (1+x)(1+x^p)^2\pmod p
$$
的 $x^p$ 系数可知 $B\equiv2\pmod p$。于是 $B-1,B-j$ 均非 $p$ 的倍数，此时每对甚至互素。最小示例 $j=3$ 给出独立集数 $(21,34)$、平坦集数 $(21,32)$。素数 $j$ 任意大，且两个删除比例均趋零。这不能用来推出对**真实** Boolean 秩数的否定。

## 2. 即使保留严格归一化上影增长

本节给出**独立集反模型的关键 $j-1,j$ 两层**的显式正权耦合。任意多点删除的精确阈值另见 [Boolean shadow faults](boolean-shadow-faults.md)。更一般地，在 $N\ge2j+1$ 个点上，从 $j$ 层删去一个 $F$，其余包含边全部保留。仍有一份给每条剩余边严格正权的耦合，且左右边际分别在两个完整保留的顶点集上均匀。因此对任何非空真左族，右邻域的比例严格大于其左侧比例。

证明：在**未删点**的两层上，均匀取左集 $X$，再从其缺少的点中均匀选一个加入，得均匀右集 $Y$。令 $T=|X\cap F|, V=|Y\cap F|$，所以 $V=T$ 或 $T+1$。记 $L_t=P(T=t)$，$H(t)=P(V\le t)$，$A=\binom{N}{j-1}$、$B=\binom{N}{j}$。从 $t$ 跃迁到 $t+1$ 的质量为
$$
d_t=L_t\frac{j-t}{N-j+1}
=\frac{\binom{j-1}{t}\binom{N-j}{j-1-t}}{B}.
$$
在右侧删去 $F$ 后，目标右分布为条件 $V<j$ 下的分布，故对 $0\le t<j$，目标累计概率为 $B H(t)/(B-1)$。由于 $H(t)=P(T\le t)-d_t$，所需的新向上质量唯一地为 $d'_t=d_t-H(t)/(B-1)$。当 $t=j-1$，它恰为零。当 $0\le t\le j-2$ 时，$1\le j-1-t\le j-1<N-j$，所以 $d_t\ge2/B>1/(B-1)$，从而 $d'_t>0$。对所有 $t$，$d'_t\le d_t<L_t$，保持原 $t$ 的质量严格为正。

从类型 $t$ 的左集以概率 $d'_t/L_t$ 加入一个随机的 $F$ 内缺失点，否则加入随机的 $F$ 外缺失点。只有通往被删结点的类型失去正权；其余边皆为正。上述累计概率已保证右端各类型有精确质量；在每个类型内，保持 $F$ 的置换群传递，故右边际在剩余集合上均匀。最后，左层的单点交换通常可经二者之并到达。若其并恰是 $F$，则取 $z\notin F$，经中间左集 $(X\cap X')\cup\{z\}$ 绕过；每次交换的并都不等于 $F$。故关联图连通。根据正权和均匀边际，若非空真左族与右邻域的比例相等，就没有任何边从其左侧补集进入该邻域，与连通矛盾。

**结论。** 在 $j=3$ 时，原来的 $(21,35)$ 有公共素数 $7$，单删面后的 $(21,34)$ 则互素。一般地，无穷多反模型中，精确到“$j$ 层只有一处偏差”、连通、严格归一化匹配、任意低阶层完全一致，仍不足以保证类比结论。这是对近似计数/联合层结构的限制，不是对原题其他路线的不可能性证明。严格归一化匹配与正权耦合为经典背景，见 [Aydinian–Erdős](https://arxiv.org/abs/1204.5146)；本文自给单删点的显式分层权重，不声称首创该耦合。

### Lean scope

[OneForbiddenFace.lean](OneForbiddenFace.lean) 已使用仓库锁定的 Lean 4.33.1、Mathlib `0df444a360eaa60ab8c11dca51a86af692955474` 重放；从项目根目录可运行 `lake env lean research/tasks/B699-Binomial/runs/20261230-windmill/OneForbiddenFace.lean`。文件证明独立集族的两层实际基数、增广交换公理及所有 $j\ge3$ 的推广失败。7 个公理审计只含 Lean 的标准公理或其子集。平坦集与显式耦合不在此文件认证范围。

### Independent checks (Python 3.10+, no dependencies)

以下按所有子集的实际成员与闭性计数，而非只比对二项式公式。耦合则在每一条实际剩余关联边上累加精确分数，验证每个端点。两项均在 2027-01-01 运行通过；不是 Lean 认证。

```python
from itertools import combinations
from math import comb, gcd

def layer_counts(j):
    n = 2*j+1
    cut = (1<<j)-1; circ=(1<<(j+1))-1
    ind=[0]*(n+1); flats=[0]*(n+1)
    for s in range(1<<n):
        t=s.bit_count()
        if s&cut != cut:
            ind[t]+=1
        u=(s&circ).bit_count()
        if u!=j:
            flats[t-int(u==j+1)]+=1
    assert sum(ind)==2**n-2**(n-j)
    assert sum(flats)==2**n-(j+1)*2**(n-j-1)
    a,b=comb(n,j-1),comb(n,j)
    assert ind[j-1:j+1]==[a,b-1] and flats[j-1:j+1]==[a,b-j]
    assert ind[2*j]>0 and flats[2*j]>0 and ind[2*j+1]==flats[2*j+1]==0
    print(j,ind[j-1:j+1],flats[j-1:j+1],gcd(a,b-1),gcd(a,b-j))
for j in range(3,10): layer_counts(j)

from fractions import Fraction as Q
from itertools import combinations
from math import comb
def verify(N, j):
    F = set(range(j))
    left = list(combinations(range(N), j-1))
    right = {y for y in combinations(range(N), j) if set(y)!=F}
    A, B = len(left), len(right)+1
    assert A==comb(N,j-1) and B==comb(N,j)
    mass = {y:Q(0) for y in right}
    probs = []
    for t in range(j):
        L = comb(j,t)*comb(N-j,j-1-t)
        FY = Q(sum(comb(j,k)*comb(N-j,j-k) for k in range(t+1)),B)
        delta = Q(L,A)*Q(j-t,N-j+1)-FY/(B-1)
        p = delta/Q(L,A)
        assert 0<=p<1 and (p==0)==(t==j-1)
        probs.append(p)
    for x in left:
        u=set(x); t=len(u&F); p=probs[t]; total=0
        for e in range(N):
            if e in u: continue
            y=tuple(sorted((*x,e)))
            if y not in right: continue
            w = (p/(j-t) if e in F else (1-p)/(N-2*j+1+t))/A
            assert w>0
            total+=w; mass[y]+=w
        assert total==Q(1,A)
    assert all(v==Q(1,B-1) for v in mass.values())
    return sum(len(y) for y in mass)
print([(j,verify(2*j+1,j)) for j in range(3,8)])
```
