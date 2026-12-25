# A missing term in a second-order recurrence factorization

**旧递推分解式遗漏的边界项** · Counterexample · restricted claim

The proposed algebraic factorization differs from the expanded recurrence by b²z₀.

## 命题与适用条件

对交换环中 z₀,z₁,a,b，比较 (az₁+bz₀)(a²+2b) 与 a(a(az₁+bz₀)+bz₁)+b(az₁+bz₀)。前者减后者为 b²z₀，故两式不恒等。

## 为什么成立，或实验如何判别

直接展开消去同类项即可；独立 Lean 文件中的 factorization_error 不需要关于根、系数或正性的假设。

## 边界

反驳的是一个证明步骤，不是超梳单峰性猜想。应区分 Galvin–Sharpe 原文的版本：采用 v5 中递推，不采用 v3 中撤回的证明。

## 证据与复用

- [AlgebraAudit.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/AlgebraAudit.lean)
- [verification.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/verification.json)
- [README.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/README.md)

来源：[原问题与研究记录](../../research/tasks/M1-Hypercomb/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Galvin Sharpe factorization log-concavity counterexample 二阶递推 对数凹 单峰 反例。
