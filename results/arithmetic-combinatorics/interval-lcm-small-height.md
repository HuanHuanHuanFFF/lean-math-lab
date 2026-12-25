# Noncollision of interval LCMs below 89,693

**后起点小于 89693 的区间 LCM 不相等** · Lean-checked · bounded certificate

A bounded universal theorem certifies all admissible lengths and starts with m<89693.

## 命题与适用条件

对全部自然数 k>0、n+k≤m<89693，两段 (n,n+k]、(m,m+k] 的最小公倍数不相等。

## 为什么成立，或实验如何判别

短长度用逐行可核验的模 LCM 更新；较长长度由互补分支处理。生成器给出证书，Lean 的最终消费者覆盖这整个有界命题，而不是仅随机抽取若干端点。

## 边界

不能删掉 m 的高度上限。这是研究目录的结果，非 v0.1.0 库模块。

## 证据与复用

- [report.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260908-formalization-92c221/report.md)
- [Consumer.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260908-formalization-92c221/lean/finite/Consumer.lean)
- [ledger.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260908-formalization-92c221/ledger.md)

来源：[原问题与研究记录](../../research/tasks/B677-Lcm/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：finite certificate interval LCM exhaustive kernel 区间 碰撞 有限证书 内核。
