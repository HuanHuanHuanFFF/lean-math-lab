# 研究恢复入口 · 2026-12-15

本分支承接主分支 f5a7dced5（合并 #35）。历史提交与各轮实验记录保留。换机后先看 [研究总览](research/README.md)。阅读和检查文件不依赖 Lean。

## 从 GitHub 取回

在短路径下运行，Windows 推荐使用 Git for Windows 和 PowerShell 7。保持 LF，避免改动冻结源码的哈希。

```sh
git clone -c core.longpaths=true -c core.autocrlf=false -b huan/research-recovery-20261215-01a2754e https://github.com/HuanHuanHuanFFF/lean-math-lab.git Math
cd Math
python -B scripts/verify-recovery.py
```

校验覆盖本轮同步文件、B699 实现阶段清单中的 7 件候选、197 个配套文件和两组提取输入。若检出后自行编辑，校验会报告与此快照的差异。

## 从哪里继续

- [Fermat–Catalan 总览](research/tasks/JSP-000031-FermatCatalan/OVERVIEW.md)。先读 11 月 24 日文献补查和 11 月 22 日的 [后续问题](research/tasks/JSP-000031-FermatCatalan/runs/20261122-unconditional-signatures-78a7f1c3/frontier.md)。纸面加强仍需形式化，完整问题未解决。
- [B699 跨轮记录](research/tasks/B699-Binomial/OVERVIEW.md)。移植任务先看 [10 月 7 日最终报告](research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/FINAL-REPORT-20261007.md) 和 [冻结包](research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/BUNDLE-SNAPSHOT.json)。实施阶段的 [保留清单](research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/implementation/RETAINED-SOURCES.json) 与最终冻结包分开读取。完整移植未通过，文件齐全不代表证明验收。
- [B677](research/tasks/B677-Lcm/frontier.md) 和其余题目从各自的 frontier 或 OVERVIEW 接续。文献原文、临时下载和旧机器专用脚本不属于本快照。

## 编译准备

安装 Git、Python 3、PowerShell 7 和 elan。保留仓库中的 lean-toolchain、lakefile.toml、lake-manifest.json 版本，首次恢复需要网络和磁盘空间。标准环境在仓库根运行：

```sh
lake env lean --version
lake exe cache get
pwsh -File scripts/verify.ps1 -List
```

最后一条仅列出主库检查范围。JSP 的历史 verify.ps1 使用仓库局部的 elan。在新的 Windows 检出中，将官方 elan-init.exe 放在仓库外并加入 PATH，在独立 PowerShell 窗口、仓库根目录执行以下命令。已有局部安装时跳过安装步骤。

```powershell
$env:ELAN_HOME = Join-Path $PWD '.tools/elan'
if (!(Test-Path "$env:ELAN_HOME/bin/lake.exe")) {
  elan-init.exe -y --no-modify-path --default-toolchain none
  if ($LASTEXITCODE) { throw 'elan installation failed' }
}
pwsh -File scripts/lake.ps1 env lean --version
pwsh -File scripts/lake.ps1 exe cache get
```

B699 的固定平台环境另见 [环境记录](research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/environment/README.md)，历史绝对路径只表示当时机器。按 [生成次序](research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/publications/20261006-contribution30000/implementation/v2/README.md) 在独立检出中重建中间数据时，设置 B699_CONTRIBUTION_OUT 指向已有的临时输出目录。编译缓存、工具链、pickle 与忽略目录均不随 Git 下载。不要从外部加载不可信 pickle。
