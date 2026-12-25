# A certified 17-point maximal strong Sidon set in [1,513]

**区间 [1,513] 上 17 点极大强 Sidon 集的有限证书** · Finite check · fixed scope

Two independent finite sweeps and a direct maximality check have different search scopes.

## 命题与适用条件

固定 p=7。取 q=57、M=9；低层向量固定为零时 40320 个间隔排列的最少漏点数为 5；固定所选间隔后 40320 个低层向量的最少漏点数为 2。两点 314、455 为一组最优低层向量的剩余；加 314 后，314+314=455+173 排除 455，留下 [1,513] 上的 17 元极大强 Sidon 集。

## 为什么成立，或实验如何判别

独立实现以整数二项和检查 Sidon 性，并对每个未选点尝试加入以判极大；重现用脚本及确切向量在证据中。

## 边界

两次 40320 规模扫描不是 40320² 联合空间穷举。这个例子不提供无限族、最小基数或渐近常数。

## 证据与复用

- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b156-inventory/REVIEW.md)
- [independent_p7.py](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b156-inventory/independent_p7.py)
- [independent-results.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b156-inventory/independent-results.json)

来源：[原问题与研究记录](../../research/tasks/B156-Sidon/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：finite witness exhaustive Sidon integer bitset 40320 513 有限见证 极大 Sidon 二项和。
