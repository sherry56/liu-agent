# Claude vs Codex 分工命令清单

> 本文是给用户和 Claude 看的"接线图"。
> 凡是 ❌ 标记的事，Claude 一律不直接做，必须用对应的 ✅ 命令委托给 Codex。

## 总原则

| 维度 | Claude Code | Codex CLI |
|---|---|---|
| 强项 | 长文本理解 / 结构化推理 / 写作 / 审稿 / skill 编排 | 单文件高强度编码 / 数值实验 / 大段代码改写 |
| 工作产物 | `.md` / `.json` / `.tex` / skill 调度 | `.py` / `.yaml` / `metrics.json` / `figures/` |
| 上下文窗口策略 | 主对话窗口，长期持有任务图 | 一次性、隔离、用 prompt 文件传命令 |

## 阶段 ↔ 执行方对照

| 阶段 | Claude 命令 | Codex 命令 |
|---|---|---|
| 1. PDF 解析 | `> 调用 pdf-research-extractor on workspace/inputs/pdfs` | — |
| 2. 实验设计 | `> 调用 experiment-designer` | — |
| 3. 模型构建 | `> Bash: codex exec --prompt-file prompts/codex_model_build.md` | 执行 prompt，写 `model.py / train.py` |
| 3v. 代码验收 | `> Bash: python -m py_compile model.py && python train.py --smoke_test` | — |
| 4. 训练评估 | `> Bash: codex exec --prompt-file prompts/codex_train_eval.md` | 跑训练 / 生成 `metrics.json / figures/` |
| 5. 论文撰写 | `> 调用 outline-agent → literature-review-agent → section-writing-agent → latex-paper-assembler` | — |
| 6. 净化 | `> 调用 academic-language-sanitizer on outputs/paper.tex` | — |
| 7. 审稿 | `> 调用 auto-rebuttal then content-refinement-agent` | — |

## 高频"易越界"操作清单

### Claude 易越界（必须委托）

- ❌ "我帮你写一个 EEGNet 训练脚本"
  ✅ "我把任务卡写到 `prompts/codex_model_build.md`，然后用 codex exec 调起 Codex"
- ❌ "我跑一下 `python train.py`"
  ✅ 让 Codex 在其 sandbox 里跑；Claude 只读 `metrics.json` 验收
- ❌ "我手写一段 PyTorch DataLoader"
  ✅ Codex 基于 `workspace/inputs/dataset_loader.py` 扩写
- ❌ 直接 import pandas / torch 来分析数据
  ✅ 写一个一次性 analysis prompt 让 Codex 跑、把表格写到 `tables/*.tex`

### Codex 易越界（Claude 在 prompt 里要明示禁止）

- ❌ 修改 `.tex` 文件 → 论文文本只由 Claude 改
- ❌ 在 `model.py` 留 `# TODO`, `print("debug")`, 行内中文注释
- ❌ 改 `workspace/inputs/`（用户输入只读）
- ❌ pip install 大型依赖而不在 `requirements.txt` 登记

## 一行启动

```powershell
# Claude
cd d:\liu_agent ; claude

# Codex 单步（一般由 Claude 在会话里调起，不直接跑）
codex exec --cd d:\liu_agent --prompt-file prompts\codex_model_build.md
```
