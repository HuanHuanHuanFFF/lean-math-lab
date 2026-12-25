# Result catalog · 机器可读检索入口

[按数学对象阅读](../results/README.md) · [按问题和未解范围](../results/by-problem.md) · [下载 JSONL](results.jsonl)

一行一个可引用条目，UTF-8。稳定标识 `id` = 仓库名 + `/` + 结果页相对路径；`title`、`zh` 为英中标题，`summary` 为英文摘要，`terms` 含双语同义词。可用 `field`（学科）、`kind`（证据等级）和 `task`（来源问题）筛选。`source_revision` 和 `evidence` 固定到**原材料**版本，不是新结果页所在的提交；外部导入者应另外固定结果页的实际版本。不要仅按题号或“Lean”二字推断结论已经形式化。

从仓库根目录运行（仅需 Python 3）：

```sh
python3 scripts/find-results.py "竖直间隔"
python3 scripts/find-results.py "prime gap"
python3 scripts/find-results.py --task B699 --kind Conditional
python3 scripts/find-results.py --json "Clebsch"
```

不加参数列出全部条目。空格分开的关键词必须全部命中，大小写不敏感。无命中并不代表项目从未讨论；[完整批次索引](../research/CATALOG.md)保留研究背景与未整理材料。引用时指向具体结果页和其中的固定源、证明或证书。
