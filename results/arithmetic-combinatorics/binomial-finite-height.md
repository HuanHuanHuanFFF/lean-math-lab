# A height cutoff for a common prime divisor of two binomial coefficients

**以 n−i 为高度的公共素因子结论** · Lean-checked · research artifact

The certified region uses a strict bound on n−i rather than a new complete-index tail.

## 命题与适用条件

设 n,i,j 为自然数且 1≤i<j≤⌊n/2⌋。目标是存在同一个素数 p≥i，同时整除 C(n,i) 和 C(n,j)。 已接受：在 i≥4883 且 n−i<122568684 的范围成立。特别地，i≥4883 且 n≤122568684 的合法输入也包含在内。

## 为什么成立，或实验如何判别

原题消费者把区间内的素数间隔证书与先前已验对象接合；看正式签件中的量词、原件清单和固定版本，不用文件夹名称判断范围。

## 边界

高度上界是严格小于。较大的 i 若高度也相应增长，不能使用这张卡；它不扩大对全部合法 n,j 成立的完整指标上限。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-halfhour/REPORT.md)
- [FINITE-HEIGHT-INDEPENDENT-ACCEPTED.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-lean-halfhour/reviews/FINITE-HEIGHT-INDEPENDENT-ACCEPTED.json)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：binomial height difference 4883 122568684 二项式 有限高度 公共大素因子。
