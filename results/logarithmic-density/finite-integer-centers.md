# Logarithmic density for forbidden residues with finitely many centers

**有限个整数中心保证剩余集的对数密度存在** · Paper proof · AI-reviewed

Finite integer centers suffice even with negative centers and without a convergent reciprocal sum.

## 命题与适用条件

模数 nᵢ 是严格递增正整数，每个只禁一个整数剩余类 aᵢ；第 i 行从 x≥nᵢ 才生效。 若有固定有限集 C⊂ℤ，使每个 aᵢ 都模 nᵢ 同余于某个 c∈C，则剩余集合的对数密度存在，等于有限头部剩余周期密度的递减极限。

## 为什么成立，或实验如何判别

按中心分组，把删除集与平移的倍数集比较。倍数并集有调和尾控制，固定整数平移只造成有界调和误差；有限个组的误差可逐个控制。

## 边界

不允许令中心数目随截断增长；任取标准余数并不保证存在有限中心集。零中心对应经典倍数集现象；没有首次性或完整 #25 解答的主张。

## 证据与复用

- [finite-integer-centers.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/finite-integer-centers.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B25-LogDensity/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：arithmetic progressions sets of multiples logarithmic density congruences activation 对数密度 倍数集 同余覆盖 有限中心。
