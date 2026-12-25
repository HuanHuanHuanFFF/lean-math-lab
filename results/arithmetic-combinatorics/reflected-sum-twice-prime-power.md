# The reflected sum cannot be twice a prime power

**连续乘积比为四的反射和不能是素数幂的两倍** · Lean-checked · research artifact

A simple obstruction rules out an entire shape of the reflected sum, for every legal length.

## 命题与适用条件

令 Pₖ(t)=(t+1)⋯(t+k)，自然数 k≥2、n+k≤m、Pₖ(m)=4Pₖ(n)。 对任意素数 p 和自然数 a，反射和 S=m+n+k+1 不等于 2pᵃ；包括 p=2 或 a=0 的边界。

## 为什么成立，或实验如何判别

把两段沿 S 反射，考察对应位置的完整素数幂接触和分组乘积。已验消费者从原等式出发，而不是假定孤立的中间方程自带原题对应。

## 边界

仅在反射和为这一形态时给出排除，不限制其他形态都不可能。相关成果在研究目录，不是发布库导入。

## 证据与复用

- [TwicePrimePower.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/lean/reflected/TwicePrimePower.lean)
- [report.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/report.md)
- [ledger.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260908-formalization-92c221/ledger.md)

来源：[原问题与研究记录](../../research/tasks/B686-Four/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：reflected sum prime power product ratio 对称乘积 反射和 素数幂 连续整数。
