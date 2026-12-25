# An equal interval LCM divides a short difference-window LCM

**等长不交区间的公共最小公倍数整除差值窗 LCM** · Lean-checked · library module

Equality of two interval LCMs imposes a divisibility condition on a window centered at the distance between their starts.

## 命题与适用条件

M(n,k)=lcm(n+1,…,n+k)。若 n,m,k 为自然数，k>0，n+k≤m，M(n,k)=M(m,k)，则公共值整除 [m−n+1−k,m−n+k−1] 内整数的最小公倍数。

## 为什么成立，或实验如何判别

逐个考虑公共值的素数幂：在两段各有一个倍数，它们之差是同一素数幂的正倍数，落在差值窗内。由全部素数幂拼回整除结论。

## 边界

只给必要条件。反过来满足整除，并不保证两段的 LCM 相等。

## 证据与复用

- [IntervalLcm.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Math/B677/IntervalLcm.lean)
- [B677IntervalLcm.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Tests/B677IntervalLcm.lean)
- [IntervalLcm.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Examples/IntervalLcm.lean)

来源：[原问题与研究记录](../../research/tasks/B677-Lcm/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：lcm nonoverlapping intervals prime powers gap intervalLcm 最小公倍数 区间 差值窗 整除。
