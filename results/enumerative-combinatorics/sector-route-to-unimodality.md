# From a root sector to hypercomb unimodality: candidate route

**由复根扇区到超梳单峰性的候选论证** · Candidate paper proof · partial Lean

The candidate targets strong independent sets of a uniform linear hypercomb, not arbitrary hypertrees.

## 命题与适用条件

Galvin–Sharpe 的 Cₙ,ℓ，n≥1、ℓ≥3；强独立集每条超边至多取一点。草稿猜测其计数多项式各根满足 Re z<0 且 |Im z|<√3(−Re z)，并由此推出系数对数凹、从而单峰（允许平台）。

## 为什么成立，或实验如何判别

草稿用修正递推构造三对角行列式，排除扇区边界上的根，最后按实根和共轭根对分解、卷积。已有单独核验的代数消元和正性证书。

## 边界

原超图计数对应、三对角归约、根连续性及卷积结论没有组成完整 Lean 链。文档有同任务 AI 交叉检查，不等于独立人类审稿；不是公开 API。

## 证据与复用

- [proof-draft.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/proof-draft.md)
- [BoundaryElimination.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/lean/BoundaryElimination.lean)
- [SectorCertificate.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/SectorCertificate.lean)
- [verification.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/verification.json)

来源：[原问题与研究记录](../../research/tasks/M1-Hypercomb/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：log concavity root sector strong independent sets hypergraph real-rootedness 根扇区 对数凹 强独立集 单峰。
