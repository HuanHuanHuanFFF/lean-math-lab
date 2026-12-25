# From explicit height bounds to coverage of seven whole binomial indices

**如何从高度界走到七个低指标的全 n,j 纸面证书** · Author paper proof · not independently replayed

The original paper-and-certificate delivery covers indices 17,23,26,27,30,32,33 for all legal n,j; its evidence level is not Lean.

## 命题与适用条件

设 n,i,j 为自然数且 1≤i<j≤⌊n/2⌋。目标是存在同一个素数 p≥i，同时整除 C(n,i) 和 C(n,j)。 对 i∈{17,23,26,27,30,32,33}，所引计算辅助纸面证明涵盖该 i 的全部 n,j。不是仅列一张高度表。

## 为什么成立，或实验如何判别

采用 BFT 高度论证与三窗口结构，把候选压成 47113 行。46290 行用顶端素数覆盖，另 823 行用大除子排除；每行的判据覆盖全部合法 j，不需要枚举每个 j。

## 边界

记录采用外部文献输入与精确有限证书；接收者未重跑这批原检查。不能把这些低指标插入独立内核验收的完整指标集合。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260910-seven-index-closure-77927828/delivery/REPORT.md)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260910-seven-index-closure-77927828/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：BFT height exact finite covering binomial prime gcd exhaustive coverage 低指标 高度界 全域 覆盖证书。
