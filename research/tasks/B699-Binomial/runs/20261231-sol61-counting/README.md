# 多块二项式比较的交叉阈值 / Binomial block-comparison thresholds

2026-12-31，HuanF 与 GPT-6.1 Sol Ultra。此批次接续已验证的 [Price 短域计数组件](../20261231-literature/short-domain-counting.md)，只研究组合计数不等式与其极限，不含素因子方法、见证构造或整数分解算法；不是 Erdős #699 的解答。

**研究价值：** 明确计数比较能扩大多少，以及为何不能单凭同一不等式把短域比例扩到任意更大的常数。本次一般化与渐近推导是本仓独立推导，尚未确证文献优先权；基础工具 Vandermonde、Pascal 单调性与 Stirling 公式是经典结果，不主张原创。

## 1. 有限参数的多块定理

令整数 q≥2、1≤i<j、n≥qj。如果 qj≤(q+1)i，则

\[
\binom ji^q<\binom ni.
\]

q=2 即此前已有的 Price 计数组件。证明：设 k=j−i。分别从 q 个互不相交的 j 元块各取 k 元，是到 qj 元全集中 qk 元子集的注入。因 0<k<j，在两个块之间交换一个元素会产生不在注入像内的子集，故
\[
\binom jk^q<\binom{qj}{qk}.
\]
条件 qk≤i≤qj/2 给出 Pascal 半行比较，再增大上标到 n。

[BlockThreshold.lean](BlockThreshold.lean) 从 Vandermonde 源定义独立验证这一推广，包括不同大小两块的一元素交换、不严格/严格 q 块比较与退化端点。没有引入此前数论研究模块。

## 2. 平方比较的一步有限扩展（Lean 已验证）

若 2≤i<j≤n/2 且 2j≤3i+1，仍有
\[
\binom ji^2<\binom ni.
\]

只有边界 2j=3i+1 不属于原短域。此时 i=2k−1、j=3k−1、k≥2。置 A=\(\binom jk\)、B=\(\binom j{k-1}\)、C=\(\binom j{k+1}\)。三个 Vandermonde 项给出
\[
\binom{2j}{2k}\ge A^2+2BC.
\]
邻项递推给出 A=2B、(k+1)C=(2k−1)A，因而
\[
(k+1)(A^2+2BC)=3kA^2.
\]
又令 E=\(\binom{2j}{2k-1}\)。由 \(2k\binom{2j}{2k}=(4k-1)E\) 得
\[
(k+1)(4k-1)E\ge6k^2A^2.
\]
而 \(6k^2-(k+1)(4k-1)=(2k-1)(k-1)>0\)，所以 E>A²。增加上标完成证明。

[BoundaryExtension.lean](BoundaryExtension.lean) 完整验证三项 Vandermonde 下界、边界族、一般 +1 扩展及以下两个语义反例。

i≥2 不能删：(i,j,n)=(1,2,4) 为等号。将 +1 无条件改成 +2 也不成立：例如 (i,j,n)=(2,4,8)，36>28。有限扩展不是原数论命题的新子域证明。

## 3. 精确单次交叉与渐近位置（纸面证明）

固定 q≥2、j≥2，定义
\[
R_i=\frac{\binom{qj}{i}}{\binom ji^q}\quad(0\le i\le j),\qquad
T_q(j)=\min\{i:R_i>1\}.
\]

相邻比率为
\[
\frac{R_{i+1}}{R_i}=\frac{(qj-i)(i+1)^{q-1}}{(j-i)^q}
=\left(1+\frac{(q-1)j}{j-i}\right)
 \left(\frac{i+1}{j-i}\right)^{q-1}.
\]
两因子随 i 严格递增，故 R 严格对数凸。R₀=1，R₁=q/j^{q−1}≤1（仅 q=j=2 等号），而 Rⱼ>1；因此序列先降后升，严格成功列恰为一个末区间 {T,…,j}。这是精确的有限性质，不靠浮点比较。

设 H(x)=−x log x−(1−x)log(1−x)，自然对数。Stirling 公式在离端点有固定距离的区间上一致给出（x=i/j）
\[
\log R_i=jF_q(x)+\frac{q-1}{2}\log j+\log A_q(x)+O(j^{-1}),
\]
\[
F_q(x)=q\bigl(H(x/q)-H(x)\bigr),\quad
A_q(x)=(2\pi)^{(q-1)/2}
 \frac{[x(1-x)]^{q/2}}{\sqrt{x(1-x/q)}}.
\]
H 在 (0,1/2) 上严格增、关于 1/2 对称，故 F 在 x₀=q/(q+1) 左右分别负、正，且
\[
F_q(x_0)=0,\quad F'_q(x_0)=(q+1)\log q,\quad
A_q(x_0)=\frac{(2\pi)^{(q-1)/2}q^{q/2-1}}{(q+1)^{q-1}}.
\]

令 λ=(q+1)log q、
\[
t_q(j)=\frac{qj}{q+1}-\frac{q-1}{2(q+1)\log q}\log j
       -\frac{\log A_q(x_0)}{(q+1)\log q}.
\]
对固定 q，所有满足 |i−t_q(j)|≤C 的整数列一致有
\[
\log R_i=\lambda\bigl(i-t_q(j)\bigr)+O((\log j)^2/j).
\]
这由上述一致展开在 x₀ 作一阶 Taylor 得到；二阶项 j(x−x₀)² 是 O((log j)²/j)。取足够大的固定 C，区间两端符号相反，再用单次交叉，得
\[
T_q(j)=\frac{qj}{q+1}
 -\frac{q-1}{2(q+1)\log q}\log j+O(1).
\]

**取整注意：** 不可丢掉 O(1) 后直接用 ceil 作精确公式；T−1 和 T 两个整数上的符号决定取整，近整数边界时误差不可忽略。本批次的脚本只用整数计算精确阈值，渐近式仅用作解释。

因此 q=2 时临界比例确实为 2/3；任何固定更小的比例 r<2/3，i=⌊rj⌋ 最终都会使 \(\binom ji^2>\binom{2j}i\)。它否定了单靠这一个计数比较作**常数比例**扩张的希望，但没有否定别的证明方法、有限修正或原题。

## 4. 文献、证据等级与复现

- Vandermonde 恒等式与 Pascal 单调性：此前 Price 组件的公开来源仍是 [2026-07-18 记录](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_07_18_price)；[NIST DLMF §26.3](https://dlmf.nist.gov/26.3) 给出经典二项式恒等式。
- Stirling 渐近及误差：使用 [NIST DLMF §5.11.1、§5.11(ii)](https://dlmf.nist.gov/5.11)，所有阶乘参数在本地阈值窗口中都与 j 同阶，故误差一致为 O(1/j)。
- 2026-12-31 检索关键词包括 binomial coefficients / squared / block power / crossing / Stirling / Vandermonde。未找到可据以确认此精确推广和阈值位移优先权的原始论文；这不证明首次发现。两项纸面结论是经典工具的初等推论，不应包装成解决开放问题的大突破。
- Lean **已认证**的是第1、2节及精确退化/反例端点；第3节当前是自然语言证明与独立整数检验，不声称已形式化渐近分析。
- `verify-counting.py` 独立核对整数阶乘组合数和有理比率递推、有限 +1 扩展、严格末区间、q块定理、阈值数据。其有限测试不替代理论证明。

锁定 Lean 4.33.1、Mathlib 0df444a360eaa60ab8c11dca51a86af692955474；从依赖完整的仓库执行：

```sh
lake env lean research/tasks/B699-Binomial/runs/20261231-sol61-counting/BlockThreshold.lean
python3 research/tasks/B699-Binomial/runs/20261231-sol61-counting/verify-counting.py
```

作者署名 HuanF；AI 协作：GPT-6.1 Sol Ultra。无虚构机构、同行评审或原创性认证。
