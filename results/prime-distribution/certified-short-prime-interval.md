# A certified nearby prime on a finite integer interval

**有限整数区间内的短素数间隔证书** · Lean-checked · bounded certificate

For every integer y in a specified half-open range, a prime lies strictly above y with relative gap at most 1/4095.

## 命题与适用条件

对每个自然数 10000000≤y<122568684，有素数 p>y 且 4095(p−y)≤y。左端包含，右端不包含；不是在该区间只做有限抽样。

## 为什么成立，或实验如何判别

已验的素数链及覆盖引理给逐点存在性，端点与先前分段拼合，来源签件核对实际对象与语句。可把同一结论当作其他条件引理的有限前缀输入。

## 边界

这段不推出任意大 y 的素数间隔。它是素数分布的辅助定理，不能将 y 的数目计作新解决的二项式指标数。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-formal-seventyfive/REPORT.md)
- [THETA-INITIAL-INDEPENDENT-ACCEPTED.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-formal-seventyfive/reviews/THETA-INITIAL-INDEPENDENT-ACCEPTED.json)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：prime gaps short interval prime chain Chebyshev 4095 10000000 122568684 素数间隔 素数链 有限证书。
