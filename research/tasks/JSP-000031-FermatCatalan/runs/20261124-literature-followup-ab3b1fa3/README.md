# JSP-000031 文献检索补记 · 2026-11-24

负责人为本题执行者。本批只核对文献、方程符号、定理假设及与已有归约的关系，未运行新的 Lean 证明。起点为 b52267988 工作区和[前轮归约](../20261122-unconditional-signatures-78a7f1c3/notes/divisor-reduction.md)。本轮未设时限。

## 可直接组合的已发表结果

- Bennett、Chen、Dahmen、Yazdani 的 [Generalized Fermat equations: A miscellany](https://personal.math.ubc.ca/~bennett/BeChDaYa-IJNT-2015.pdf) 以非零互素整数为定义域，表 1 分列 (2,4,n)、(2,n,4)，均为 n≥4 的完整已知解族。前者可追到 [Bennett–Ellenberg–Ng 原稿](https://personal.math.ubc.ca/~bennett/BeElNgdraftFINAL.pdf)，后者为表中所引 Bennett–Skinner 与 Bruin 的合并结论。这里采用表 1 的已发表分类，未重做所引下降或计算。
- 对前轮唯一含合数且仍可无界的最小签名 (2,4,p)，p 是 ≥5 的奇素数。右边是 p 次幂或四次幂时，交换加数即为表中相应行。右边是平方时，从 u⁴+vᵖ=w² 得 w²+(−v)ᵖ=u⁴，互素与非零均保持。变换是可逆的，恢复正数和原来的有序位置至多涉及有限个选择。确有非零解，例为 7²+2⁵=3⁴ 及 11⁴+3⁵=122²。原题允许底数 1，Catalan 边界只贡献 (1,8,9) 和交换。
- 配合前轮纸面的最小签名分类与 [Darmon–Granville 定理 2](https://www.math.mcgill.ca/darmon/pub/Articles/Research/12.Granville/pub12.pdf)，含合数的最小签名所贡献的幂值集合有限。其余 18 个固定签名及其排列逐个用固定签名有限性。因而在通常的文献数学意义下，全题有限性等价于三个指数均为素数时的有限性。这不是集合相等的主张。前轮无条件 Lean 集合等式仍只降到“素数或八个合数”；未在 Lean 引入上述文献结果或形式化这次加强。
- 三个素数上的进展也有精确例子。[Freitas 定理 3（2016）](https://doi.org/10.4171/cmh/386) 排除 x³+y³=zᵖ 中 p≥17 且 p≡2 mod 3 的所有非平凡本原解。[Pacetti–Villagra Torcomian 定理 B](https://arxiv.org/html/2512.17845v1) 对 x⁵+yᵖ+z³=0 在 p 不属于 {2,7,11,13,19,29,31,41,61}、y 为奇数且被 3 或 5 整除时排除本原解。转回正整数方程时取 z 为右端底数的负数。该预印本的定理 B 无额外猜想，定理 C 的另一结论显式依赖大像猜想。

## AI 成果的证据边界

- 独立作者 Manvir Jaswal 在[三次幂原稿](https://manvirjaswal.github.io/papers/x3-y3-zn/jaswal-x3y3zn.pdf)的 Research methodology 中说明使用其搭建的 Claude 多代理系统。预印本声称排除 x³+y³=zⁿ 的所有 n≥3 非零互素整数解。如果得到独立核验，会直接覆盖全素数归约里 (3,3,p) 的整个分支。需要复核的核心为用三阶超几何对象区分真实解和 1³+2³=3² 产生的旧分支，以及相容系统在 3 处的论证。本文未验证这些步骤。
- 作者另一份[平方加立方原稿](https://manvirjaswal.github.io/papers/x2-y3-zn/jaswal-generalized-fermat-2-3-n.pdf) 定理 A 声称无条件分类 n=11,17,19；定理 C 处理 25 并使用 Freitas–Stoll 的归约；定理 B、D 涉及 23,29,13 的特定数域类数条件，26 由 13 推得。没有接入或运行作者程序。具体交点是 p=29≡5 mod 24，表 4 含 864b1 的正负两支。定理 B(b) 用到五个 30 次域类数与 7 互素，只处理这个 p，不能推广到整条同余类。
- 公司直接发布的 [Anthropic 的 FLT 形式化](https://www.anthropic.com/research/formalizing-fermats-last-theorem) 可在数学上排除三指数有公因子 d≥3 的族：吸收指数商即成 Xᵈ+Yᵈ=Zᵈ。该排除本身是经典推论，未在本仓复编 Anthropic 项目。[Axiom Math 的部分正则素数结果](https://arxiv.org/abs/2602.05090) 只对密度一素数及指定特征分量给出控制，尚无排除遗漏素数中无限幂值的连接。

接续检查可从 p=29 原稿定理 B(b) 的五个类数假设和 §10 的具体下降开始，比对作者程序、数域及 864b1 两支各自的依赖；所有 p 的统一步骤仍缺。这里核对了原文命题及范围，未把 AI 手稿登记为已接受的证明。
