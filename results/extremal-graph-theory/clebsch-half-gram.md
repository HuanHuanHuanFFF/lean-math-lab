# An integer Gram certificate for the sparsest Clebsch half

**Clebsch 图最稀疏半集的整数 Gram 证书** · Paper proof · AI-reviewed

The optimum is four edges on eight of the sixteen vertices, and exactly 4t² after a uniform independent t-blowup.

## 命题与适用条件

Clebsch 图实现为五位偶重量掩码，异或重量为 4 时连边。取其 8 个顶点，最少诱导 4 条边。对每个正整数 t，把每个顶点换成 t 个独立孪生点，8t 点半集的最小边数为 4t²。

## 为什么成立，或实验如何判别

写 M=2A+6I−J，整数矩阵满足 MᵀM=8M。对八点示性向量得到 4e(S)−16≥0；坐标半空间达界。吹胀改用各簇人数 xᵢ，0≤xᵢ≤t 可从同一矩阵界推出下界。

## 边界

原记录独立枚举 12870 个八点集并检查 Gram 恒等式。无界 t 的结论靠推导，不是靠枚举外推；非任意三角形自由图定理。

## 证据与复用

- [CLEBSCH_CERTIFICATE.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/results/proofs/CLEBSCH_CERTIFICATE.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b128-delivery/REVIEW.md)
- [clebsch.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B128-SparseHalf/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b128-delivery/clebsch.json)

来源：[原问题与研究记录](../../research/tasks/B128-SparseHalf/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Clebsch graph sparse halves positive semidefinite Gram certificate strongly regular blow-up 克莱布施图 半正定 吹胀 整数证书。
