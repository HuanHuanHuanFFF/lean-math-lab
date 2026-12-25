# Replaying a packaged proof is not the same as inheriting its earlier certificate

**移植证明的验收范围不等于旧证明的验收范围** · Partial replay · not a new theorem

Of the new portable proof packages, only the leaf for complete indices {1,2} cleared all five recorded stages.

## 命题与适用条件

针对旧链已覆盖的 {1,2,11,29}∪[35,30000]，新打包希望可自包含重验。截至所引验收，只有 {1,2} 完成五个阶段，其余不能借用旧链签件给新包背书。

## 为什么成立，或实验如何判别

对照独立交接中的每份固定源码与运行阶段：中段遇到内存上限，i=11 的两种域超时；A 段归约未结束并非布尔值已算为假，高段退出原因没有完全查明。

## 边界

一次移植没通过不是数学反例；也不撤销旧链已验结论。该项是证明工程负结果，无新数学覆盖。

## 证据与复用

- [FINAL-REPORT-20261007.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/FINAL-REPORT-20261007.md)
- [FINAL-INDEPENDENT-HANDOFF.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/reviews/FINAL-INDEPENDENT-HANDOFF.json)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：proof packaging fresh compiler kernel replay timeout out of memory portability 复验 移植 资源耗尽 签件 30000。
