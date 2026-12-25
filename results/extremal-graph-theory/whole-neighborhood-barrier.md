# Keeping an entire neighborhood obstructs a sparse-half template

**保留整邻域的模板为何达不到稀疏半集阈值** · Counterexample · restricted claim

On the same graph family a whole-neighborhood constraint forces at least 6t² edges of cost, while unrestricted optimum is 4t².

## 命题与适用条件

在 Clebsch 图均匀 t 重独立吹胀中，若半权重在某个完整邻域上均为 1，则其成本至少 6t²=3N²/128，高于 N²/50，N=16t。

## 为什么成立，或实验如何判别

完整邻域占 5t，半权重还要放 3t 质量；邻域外每个点已有至少 2t 个邻点连回被固定的部分。仅跨边就足够给出下界。

## 边界

这是对保留整邻域约束的反例；原图族的真正最优值是 4t²=N²/64，满足而不违反 1/50 目标。

## 证据与复用

- [CLEBSCH_CERTIFICATE.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/results/proofs/CLEBSCH_CERTIFICATE.md)
- [FAILURE_BOUNDARIES.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/results/FAILURE_BOUNDARIES.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b128-delivery/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B128-SparseHalf/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Clebsch blowup neighborhood template counterexample weighted half-set 独立吹胀 邻域模板 受限反例。
