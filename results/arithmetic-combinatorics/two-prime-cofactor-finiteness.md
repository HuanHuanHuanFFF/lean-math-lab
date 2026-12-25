# Two-prime concentration gives subfamily finiteness for ratio-four products

**反射和集中于两个素数时的子族有限性** · Author paper proof · not independently replayed

For two fixed distinct primes and a polynomially bounded remaining cofactor, the triples themselves form a finite set.

## 命题与适用条件

令 Pₖ(t)=(t+1)⋯(t+k)，自然数 k≥2、n+k≤m、Pₖ(m)=4Pₖ(n)。 对固定不同素数 p,q 和固定整数 C≥0，令 S=m+n+k+1、B=S/(p^vₚ(S)q^v_q(S))。满足 B≤k^C 的原解三元组总体有限。

## 为什么成立，或实验如何判别

两处完整素数幂的反射接触给出非零对数线性形式，先得 S 的显式二择一高度界。再与采样高度下界比较，使 k 有界，进而限制 S,n,m。详证还容许报告条件 (F) 中的变动素数。

## 边界

一般反射和未必满足余因子限制；没有给出此子族的具体 k 终点。纸面有限性调用采样结果；新显式高度界本身不需要 MRSTT。原交接未独立重跑或 Lean 化。

## 证据与复用

- [PROOF.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260910-two-prime-finiteness-bc8d653b/delivery/PROOF.md)
- [DEPENDENCIES.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260910-two-prime-finiteness-bc8d653b/delivery/DEPENDENCIES.md)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B686-Four/runs/20260910-two-prime-finiteness-bc8d653b/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B686-Four/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：prime power cofactor Matveev logarithmic forms MRSTT sampling height 线性对数形式 两素数 余因子 有限性。
