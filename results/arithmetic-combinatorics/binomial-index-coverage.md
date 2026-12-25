# Common large binomial primes: complete index ranges

**公共大素因子：哪些指标对全部合法 n,j 已验收** · Lean-checked · research artifact

Every legal n,j is covered for i in {1,2,11,29} or 35 through 30,000.

## 命题与适用条件

设 n,i,j 为自然数且 1≤i<j≤⌊n/2⌋。目标是存在同一个素数 p≥i，同时整除 C(n,i) 和 C(n,j)。 在整理基线的原验收链中，i∈{1,2,11,29}∪[35,30000] 时已得到全部合法 n,j 的无额外数学输入结论；并非只验 n≤30000。

## 为什么成立，或实验如何判别

不同指标段由各自证明或证书供给，再用保持原量词的消费者接回。独立验收把固定源码、编译对象、预期类型、传递公理和正常内核回放同已保存成员对应。

## 边界

不是 [1,30000] 全段。低指标 3…10、12…28、30…34 不能因落在端点内被填上；对整个无界高尾也未闭合。后续便携重打包只重新接受 {1,2}，两者不可混称。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-formal-seventyfive/REPORT.md)
- [CURRENT-SCOPE.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-formal-seventyfive/reviews/CURRENT-SCOPE.json)
- [TAIL30000-INDEPENDENT-ACCEPTED.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-formal-seventyfive/reviews/TAIL30000-INDEPENDENT-ACCEPTED.json)
- [FINAL-REPORT-20261007.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/FINAL-REPORT-20261007.md)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：binomial coefficient common prime exact coverage all n 30000 组合数 二项式系数 公共素因子 指标 范围。
