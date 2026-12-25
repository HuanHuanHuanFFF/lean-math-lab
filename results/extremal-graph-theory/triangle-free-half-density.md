# An explicit sparse-half bound for triangle-free graphs

**无三角图稀疏半集的显式边数上界** · Paper proof · AI-reviewed

Every finite triangle-free graph has a floor-half inducing at most (110637361403/4196188620800)·N² edges under the cited published inequalities.

## 命题与适用条件

对 N 顶点有限简单无向三角形自由图，有恰含 ⌊N/2⌋ 点的 S，e(G[S])≤C₊N²，C₊=110637361403/4196188620800，边无序计一次。相对 27/1024 的改善是 4330747/4196188620800。

## 为什么成立，或实验如何判别

以边为根分割邻域和剩余块，平均局部半权重。大独立数分支采用 Razborov 不等式，其他分支用剩余质量的二阶矩改善常数；舍入时保留奇数 N 的向下取整。

## 边界

C₊≈0.02636615543，仍大于 1/50。审读核对 R1/R2/R3 的条件、正规化与舍入，没有完整重放外部 PSD 证书；非 Lean，非世界纪录声明。

## 证据与复用

- [GENERAL_BOUND_REFINED.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/results/proofs/GENERAL_BOUND_REFINED.md)
- [GENERAL_BOUND.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/results/proofs/GENERAL_BOUND.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b128-delivery/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B128-SparseHalf/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：sparse halves triangle-free graph flag inequalities rounding Razborov extremal graph theory 无三角图 稀疏半集 诱导边 舍入。
