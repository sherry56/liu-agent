# LiuAgent 7 阶段流水线手册

每阶段标注：**执行方** / **主输入** / **主产物** / **验收条件**

---

## 阶段 0 · 初始化

- 执行方：Claude
- 命令：
  ```powershell
  .\scripts\install.ps1
  ```
- 验收：`~/.claude/skills/` 下出现 6 个本项目 skill 与 8 个 PaperOrchestra skill 的 symlink

## 阶段 1 · PDF 解析与研究问题提取

- 执行方：Claude（skill：`pdf-research-extractor`）
- 输入：`workspace/inputs/pdfs/*.pdf`
- 产物：
  - `workspace/literature/<paper_id>/parsed.md`（marker 输出）
  - `workspace/literature/research_problems.json`（结构化的问题/方法/数据/不足）
- 验收：JSON 通过 schema 校验，每篇 PDF 至少抽出 1 条 `problem` + 1 条 `gap`

## 阶段 2 · 实验设计

- 执行方：Claude（skill：`experiment-designer`）
- 输入：`research_problems.json` + 用户 `idea.md`（可选）
- 产物：`workspace/experiments/experiment_plan.json`
  ```json
  {
    "hypothesis": "...",
    "baseline_models": ["EEGNet","TSception"],
    "proposed_model": {"name":"...","novelty":"..."},
    "datasets": ["SEED-VIG","SEED-IV"],
    "metrics": ["accuracy","f1","kappa"],
    "ablations": [...]
  }
  ```
- 验收：每条 problem 至少对应 1 个 baseline + 1 个 metric + 1 个 ablation

## 阶段 3 · 模型代码生成 ⇒ **委托 Codex**

- 执行方：Codex（由 Claude 调用）
- 命令：
  ```bash
  codex exec --cd d:/liu_agent --prompt-file prompts/codex_model_build.md \
             --json > workspace/experiments/codex_build_log.json
  ```
- 输入：`experiment_plan.json` + `skills/bci-model-builder/templates/`
- 产物：
  - `workspace/experiments/<run_id>/model.py`
  - `workspace/experiments/<run_id>/train.py`
  - `workspace/experiments/<run_id>/config.yaml`
- 验收（Claude 来验）：
  - `python -m py_compile model.py train.py` 无报错
  - `python train.py --config config.yaml --smoke_test` 在 1 个 batch 内不崩

## 阶段 4 · 训练 / 测试 / 结果生成 ⇒ **委托 Codex**

- 执行方：Codex
- 命令：
  ```bash
  codex exec --cd d:/liu_agent --prompt-file prompts/codex_train_eval.md --json
  ```
- 产物：
  - `metrics.json`、`figures/*.pdf`、`tables/*.tex`
  - `experiments/results_summary.md`
- 验收：所有 baseline & proposed 模型至少跑完 1 个 seed；`metrics.json` 字段齐全

## 阶段 5 · 论文撰写

- 执行方：Claude
- Skill 链：
  1. `outline-agent`（PaperOrchestra）⇒ `outline.json`
  2. `literature-review-agent` ⇒ Intro + Related Work（含 Semantic Scholar 引用）
  3. `section-writing-agent` ⇒ Method / Experiments / Results / Discussion
  4. `latex-paper-assembler` ⇒ 填入 `templates/<template>.tex` ⇒ `outputs/paper.tex`
- 验收：`latexmk -pdf outputs/paper.tex` 成功；无 undefined reference

## 阶段 6 · 学术语言净化（关键反污染阶段）

- 执行方：Claude（skill：`academic-language-sanitizer`）
- 输入：`outputs/paper.tex`
- 两遍处理：
  1. **硬规则扫描**（正则）—— 见 `docs/POLLUTION.md` 词表，命中即报警
  2. **LLM 改写** —— 对命中段落以学术口吻重写，保留含义
- 产物：`outputs/paper.clean.tex` + `outputs/sanitize_report.md`
- 验收：硬规则扫描零命中；diff 不超过原文 25%（避免改变学术内容）

## 阶段 7 · 审稿 + Rebuttal + 修订

- 执行方：Claude（skill：`auto-rebuttal` + PaperOrchestra `content-refinement-agent`）
- 三轮循环（halt 条件来自 PaperOrchestra）：
  1. 模拟 3 位 reviewer（严苛 / 友好 / 方法学）各提 5 条意见
  2. 生成 rebuttal letter
  3. 改稿后再走一遍阶段 6 净化
- 产物：
  - `outputs/paper.final.tex`
  - `outputs/rebuttal.md`
  - `outputs/review_log.json`
- 验收：reviewer 平均分 ≥ 阈值（默认 6.5/10）或达 3 轮上限
