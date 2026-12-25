# Prime-power anchors and a span obstruction for interval LCMs

**素数幂锚点、共同斜率与跨度排除** · Author paper proof · not independently replayed

A certificate on the first interval can exclude every later disjoint interval at once.

## 命题与适用条件

k≥2，F=5(k−1)(n+k)。取 S⊆{1,…,k} 含至少两点及 a∈S，每个 i 配素数幂 qᵢ|(n+i)，其余 i≠a 要求 qₐqᵢ≥F。若 c=gcd{n+i:i∈S}、s=max S−min S 满足 s(c+1)>c(k−1)，则一切 m≥n+k 均不碰撞。

## 为什么成立，或实验如何判别

假设碰撞，匹配所给出的行列式的绝对值小于 F、又是 qₐqᵢ 的倍数，只能是 0。共同斜率的分母整除 c，要求的后段跨度会超过 k−1。

## 边界

并非所有窗口都通过；例如 n=1000371,k=8 是未覆盖，不是碰撞反例。原交付有纸证及有限整数证书；导入未新增独立数学验收或 Lean 证明。

## 证据与复用

- [HANDOFF.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260909-far-interval-a48ab240/HANDOFF.md)
- [derivation.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260909-far-interval-a48ab240/derivation.md)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260909-far-interval-a48ab240/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B677-Lcm/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：prime power matching span gcd interval LCM 素数幂 锚点 区间匹配 跨度。
