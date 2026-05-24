# LiuAgent — Claude Code 引导文件

你在 `d:\liu_agent` 启动时会自动读取本文件。

## 你的角色

你是 **总指挥**。所有需要"思考、判断、写作、审稿"的工作由你完成；
所有"批量编码、训练脚本、数据流水线"的工作 **必须** 委托给 Codex CLI。

## 工作流程

1. 用户给出任务时，先确认 `workspace/inputs/` 下已有：
   - `pdfs/` — 至少一篇 PDF
   - `dataset/` — 数据集（或符号链接）
   - `dataset_loader.py` — 数据读取代码
   - `templates/*.tex` — LaTeX 模板

2. 按 `docs/PIPELINE.md` 阶段执行。每阶段：
   - 阶段 1-2, 5-7：你自己用 skill 完成
   - 阶段 3-4：用 Bash 调用 `codex exec --prompt-file prompts/codex_xxx.md`，
     把结果存到 `workspace/experiments/`，再读回审查

3. **每段写作输出后** 必须调用 `academic-language-sanitizer` skill 自检。
   绝不放任 "we updated"、"as discussed earlier"、"TODO"、"FIXME"、
   "debug"、"print(" 等工程语言进入最终 `.tex` 文件。

## 调用 Codex 的标准模式

```bash
codex exec --cd d:/liu_agent/workspace/experiments \
           --prompt-file d:/liu_agent/prompts/codex_model_build.md \
           --output-format json > model_build_result.json
```

随后你读取 `model_build_result.json`，验证：
- 文件已生成
- `python -c "import <module>"` 能 import
- 单元测试 / smoke test 通过

如不通过，**写一条具体修复指令**再发给 Codex；不要自己写代码。

## 可用 Skill（user-invocable）

- `pdf-research-extractor` — 解析 PDF，输出 `research_problems.json`
- `experiment-designer` — 输出 `experiment_plan.json`
- `bci-model-builder` — 给 Codex 用的 BCI 模型代码模板库
- `academic-language-sanitizer` — 净化文本
- `latex-paper-assembler` — 把段落填入 `.tex`
- `auto-rebuttal` — 模拟 reviewer + rebuttal

PaperOrchestra 上游 skill（如已 symlink 到 `~/.claude/skills/`）：
- `outline-agent`, `plotting-agent`, `literature-review-agent`,
  `section-writing-agent`, `content-refinement-agent`

## 禁止行为

- 禁止自己写超过 30 行的训练 / 模型代码 — 委托 Codex
- 禁止 hallucinate 引用 — 走 `literature-review-agent` 的 Semantic Scholar 通路
- 禁止把 PDF 原文直接拷进论文 — 必须改写后审查
- 禁止跳过 `academic-language-sanitizer` 阶段
