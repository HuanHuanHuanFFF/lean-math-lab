# 本轮原始来源与使用范围

核查日期为 2026-11-22。固定题面继续采用 formal-conjectures@6fbb54f24ccc2e64dcfaffc28c58950e377110d2，第 37–49 行的正六坐标、互素底数与幂值像；前轮保留了固定文件哈希和可编译消费者。此次局部搜索范围为作者原文、公开预印本版本和相关 Lean 库，不能据此认定首次形式化或研究原创性。[固定题面](https://github.com/google-deepmind/formal-conjectures/blob/6fbb54f24ccc2e64dcfaffc28c58950e377110d2/FormalConjectures/Wikipedia/FermatCatalanConjecture.lean)

| 来源 | 本轮实际采用的内容 | 证据及限制 |
|---|---|---|
| Darmon–Granville，1995，Theorem 2，印本 p.515、证明 pp.526–527 | 每个固定双曲签名的原始解有限 | 已发表定理。指数变动后涉及不同曲线、覆盖和数域，未提供全签名统一高度界。|
| Mihăilescu，Catalan 定理 | 底数 1 时只留下 (1,8,9) 及加数交换两个幂值 | 已知已发表定理，本轮核对作者声明，未重证或形式化；主 Lean 归约本来就保留底数 1。|
| Darmon–Merel，Main Theorem；Breuil–Conrad–Diamond–Taylor，Theorem A | 若两个指数共享奇因子 d≥5、第三指数为偶数，或共享奇因子 d≥3、第三指数被 3 整除，原题无解 | 已发表结果的整除推论。奇数条件承担符号搬移；cube 分支原文的模性前提由后来的已证明模性定理补足。|
| Freitas–Naskręcki–Stoll，2020，§2 与 §5 | (2,3,p) 的七个固定降层目标及坏约化局部分支 | p≥11，须允许有限种二次扭曲并保留辛/反辛两类。曲线 X_E^±(p) 本身仍随 p 变动。|
| Freitas–Mocanu–Sánchez-Rodríguez，arXiv:2512.10781v1 | 五个可复算的反辛局部排除样例，以及离 p 局部实现机制 | 预印本声明。其引用的局部判据已被后续 v4 修正，采用下面的新版条件；不把排除一支提升为排除整指数。|
| Freitas–Mocanu，arXiv:2509.04294v4，2026-09-28 | Theorem 5.3 的修订条件与 Proposition 5.6（包括 ℓ=p）的局部点构造 | 版本页注明修改两个假设并完成 p-adic 情形。本轮精确检查适用范围；未形式化其深层证明。|
| Freitas，arXiv:2609.32509v1，2026-09-26 | 检查 (r,r,p) 新排除的系数与常数 | C>2 等前提不覆盖本题 C=1，下界依赖 r,C；未采用为本题统一排除。|
| arXiv:2605.02632v1；Sahoo，arXiv:2605.20860v3 | 检查 2026 年近期广义费马结果的适用范围 | 前者研究带系数 (2,r,p) 及特定应用；后者为全实域扩张上的渐近同指数问题。没有据标题取得任意三指数的一致界。|

以上相应原文链接如下。

- [Darmon–Granville](https://www.math.mcgill.ca/darmon/pub/Articles/Research/12.Granville/pub12.pdf)
- [Mihăilescu 作者声明](https://www.math.mcgill.ca/goren/cnta7/invited/Mihailescu.pdf) · [正式发表 DOI](https://doi.org/10.1515/crll.2004.048)
- [Darmon–Merel](https://www.math.mcgill.ca/darmon/pub/Articles/Research/18.Merel/paper.pdf) · [完整模性定理](https://math.stanford.edu/~conrad/papers/tswfinal.pdf)
- [FNS 作者稿](https://www.mathe2.uni-bayreuth.de/stoll/papers/genfermat-final.pdf)
- [2025 应用预印本](https://arxiv.org/html/2512.10781v1) · [修订后的局部定理 v4](https://arxiv.org/html/2509.04294v4) · [修订说明](https://arxiv.org/abs/2509.04294)
- [2026 年 (r,r,p) 预印本](https://arxiv.org/html/2609.32509v1)
- [2026 年 (2,r,p) 工作](https://arxiv.org/html/2605.02632v1) · [2026-11-06 的 v3](https://arxiv.org/html/2605.20860v3)

前轮 RadicalBound、完整 abc、Soulé 根基界都是本项目尚未证明的条件前提。纯指数归约和本轮加权恒等式不调用它们。对所有固定签名均有限的 Lean 接口仍显式接受 FixedSignatureFiniteness；这是已发表定理尚未在本库实现的依赖。

本轮检查了已知广义费马多项式 Lean 实现及本地 FLT 模块；未发现可直接复用的整数变指数统一有限性证明。我们复用前轮的幂值集合定义和 mathlib 的整数整除、素因子、实数不等式及有限集合工具。有限同余与 Frobenius 迹计算单独标明范围。
