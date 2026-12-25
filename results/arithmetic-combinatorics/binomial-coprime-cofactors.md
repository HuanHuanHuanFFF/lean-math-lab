# Coprime cofactors force a common large binomial prime

**互素余因子迫使两个二项式系数有公共大素因子** · Lean-checked · library module

Two suitable prime-power decompositions of n guarantee that p or q divides both binomial coefficients.

## 命题与适用条件

设 n,i,j 为自然数且 1≤i<j≤⌊n/2⌋。目标是存在同一个素数 p≥i，同时整除 C(n,i) 和 C(n,j)。 若 n=u·pᵉ+a=v·qᶠ+b，其中 p,q 都是严格大于 i 的素数，e,f≥1，a,b<i，gcd(u,v)=1 且 uv(a+b)<n，则结论成立。

## 为什么成立，或实验如何判别

当 k 在模素数幂下的余数大于 n 的余数，进位推出素数整除 C(n,k)。若 j 在两处分解都躲开进位，余因子互素及乘积界会强迫矛盾。先得到 p 或 q 的明确二择一，再取 gcd。

## 边界

无条件成立的是这个充分条件本身；不是说每个 n,i 都有这样的分解。此处 p,q 的假设严格大于 i，全文原题的见证阈值是 ≥i。

## 证据与复用

- [CofactorCriterion.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Math/B699/CofactorCriterion.lean)
- [B699CofactorCriterion.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Tests/B699CofactorCriterion.lean)
- [CofactorCriterion.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Examples/CofactorCriterion.lean)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Kummer binomial gcd prime divisibility cofactor carries 互素 余因子 进位 二项式系数 公共大素因子。
