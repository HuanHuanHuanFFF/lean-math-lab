# One prime for many binomial coefficients on a smooth four-term window

**三光滑四项窗口中的同一素数与多指标整除** · Lean-checked · research artifact

The same prime can serve every eligible lower index at a fixed row and j; the order of these quantifiers matters.

## 命题与适用条件

令 n=2ᵃ3ᵇ+r，a,b≥0、r∈{0,1,2,3}、5≤j≤⌊n/2⌋。则有素数 p≥5 同时整除 C(n,4)、C(n,j)。若还给出 m≥4 且 n≡4 mod primeProduct(m)，则存在同一个 p>m 整除 C(n,j) 以及所有 4≤i≤m、i<j 的 C(n,i)；这里 primeProduct(m) 是所有 5≤p≤m 的素数之积。

## 为什么成立，或实验如何判别

在没有公共素数的分支上，算术界把 a,b 压到精确有限覆盖，记录逐项核对生成完备性；再用同余把 i=4 的见证传给其他指标。

## 边界

p 可依赖 n,j，不要求对所有 j 共用一个 p。只证明所述行族，不是完整 i=4 已闭合；该 Lean 文件位于研究目录。

## 证据与复用

- [Main.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260911-smooth-window-lean-894d6b50/lean/Main.lean)
- [Congruence.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260911-smooth-window-lean-894d6b50/lean/Congruence.lean)
- [ExplicitFamilies.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260911-smooth-window-lean-894d6b50/lean/ExplicitFamilies.lean)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20260911-smooth-window-lean-894d6b50/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：smooth window 3-smooth Kummer binomial simultaneous prime periodic congruences 三光滑 窗口 同一素数 共同进位。
