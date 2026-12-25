# Asymmetric Padé constraints give absolute heights, not exhaustive exclusions

**非对称 Padé 析取约束给出绝对高度，而非全域排除** · Author paper proof · not independently replayed

The historical result provides explicit strict bounds on n for a putative counterexample at seven specified indices.

## 命题与适用条件

设 n,i,j 为自然数且 1≤i<j≤⌊n/2⌋。目标是存在同一个素数 p≥i，同时整除 C(n,i) 和 C(n,j)。 假设其结论不成立。i=11,19,22,24,25 时 n<2^4096；i=16 时 n<2^65536；i=21 时 n<2^32768。上界不依赖未知的 j、幂指数或余因子。

## 为什么成立，或实验如何判别

对小素数端点保留“左端过门槛或右端过另一门槛”的非对称析取，针对每种取向合并有效数值约束。把两个方向误当同时成立会改变证明。

## 边界

该次原作者计算辅助纸证有文献输入，并未穷尽高度内的候选。后续其他路线的独立进展与这份高度证明应分别引用。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260910-asymmetric-pade-022987af/delivery/REPORT.md)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260910-asymmetric-pade-022987af/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Padé approximation disjunctive cofactor binomial absolute height 丢番图逼近 帕德 余因子 非对称析取 高度。
