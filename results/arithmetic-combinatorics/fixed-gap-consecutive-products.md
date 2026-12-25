# A fixed excess gap leaves finitely many ratio-four product triples

**连续乘积比为四时，固定额外间隙只剩有限三元组** · Lean-checked · research artifact

Each fixed excess gap admits only finitely many solutions; gaps zero through seven have none.

## 命题与适用条件

令 Pₖ(t)=(t+1)⋯(t+k)，自然数 k≥2、n+k≤m、Pₖ(m)=4Pₖ(n)。 设 h=m−n−k。每个固定自然数 h 的解集有限；且任意解都须 h≥8。定量的 B(h) 与 k,n 的上界见所链消费者。

## 为什么成立，或实验如何判别

统一距离界 k²<64(m−n) 将 h≤7 化到 k≤70，再用符号证书覆盖所有 n。固定 h 的结论用该界和素数间距把 k 与 n 同时界住。

## 边界

有限性是逐 h 的；还不能给出 h 的统一上界，更不说明全题没有解。

## 证据与复用

- [FixedGap.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/lean/shortgap/FixedGap.lean)
- [Consumer.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/lean/shortgap/Consumer.lean)
- [report.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/report.md)
- [acceptance.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/notes/shortgap/acceptance.md)

来源：[原问题与研究记录](../../research/tasks/B686-Four/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：short gap reflected product fixed gap ratio four 连续乘积 短间隙 固定间隙 有效有限性。
