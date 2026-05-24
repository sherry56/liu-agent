# LiuAgent — BCI 论文写作智能体

> 面向脑机接口疲劳状态监测研究的端到端论文撰写自动化系统。
> 由 **Claude Code**（架构/审稿/学术语言）与 **Codex CLI**（代码实现）双引擎驱动。

## 1. 设计目标

输入：
- 一组本地 PDF 文献（已有研究问题与解决思路的来源）
- 一份基础数据集 + 数据读取代码
- 一份 LaTeX 论文模板（如 IEEE / NeurIPS / Elsevier）

输出：
- 完整的研究问题与方法分析报告（JSON）
- 自动生成的实验设计与可执行代码
- 训练 / 测试 / 评估结果（含图表）
- 填入模板后的 LaTeX 论文初稿
- 经过审稿和 rebuttal 的修订稿，已去除"工程污染"

## 2. 关键创新（相对 PaperOrchestra / AI-Scientist-v2）

| 痛点 | PaperOrchestra | LiuAgent 改进 |
|---|---|---|
| PDF 输入解析 | 假设已有 `experimental_log.md` | **`pdf-research-extractor` skill**：自动提取问题/方法/数据集 |
| 实验设计 | 假设已有实验结果日志 | **`experiment-designer` skill**：基于问题反向设计实验 |
| 领域适配 | 通用 ML | **`bci-model-builder` skill**：EEG/疲劳监测专用模板 |
| "工程污染" | 未处理 | **`academic-language-sanitizer` skill**：硬性规则 + LLM 双重净化 |
| Rebuttal | 仅自动评审 | **`auto-rebuttal` skill**：模拟 reviewer 提问 + 修订循环 |

## 3. 顶层架构

```
                    ┌──────────────────────────────────────┐
                    │   Claude Code  (orchestrator)        │
                    │   ├─ skill 编排                      │
                    │   ├─ 学术语言审查                    │
                    │   └─ 调用 Codex 执行编码任务         │
                    └─────────────┬────────────────────────┘
                                  │
        ┌─────────────────────────┼──────────────────────────┐
        ▼                         ▼                          ▼
 ┌──────────────┐         ┌──────────────┐         ┌──────────────┐
 │  PaperOrch.  │         │   Codex CLI  │         │ DeepScientist│
 │  (上游 skills)│         │ (代码执行)   │         │ (实验循环)   │
 └──────────────┘         └──────────────┘         └──────────────┘
        │                         │                          │
        └─────────────────────────┼──────────────────────────┘
                                  ▼
                  workspace/{inputs,outputs,literature,experiments}
```

## 4. 流水线（7 阶段）

| # | 阶段 | 主执行方 | 调用 skill / 工具 |
|---|---|---|---|
| 0 | 环境初始化 | Claude | `scripts/install.ps1` |
| 1 | PDF 解析 + 研究问题提取 | Claude | `pdf-research-extractor` |
| 2 | 实验设计 | Claude | `experiment-designer` |
| 3 | 模型 / 训练代码编写 | **Codex** | `prompts/codex_model_build.md` + `bci-model-builder` |
| 4 | 训练 / 测试 / 结果生成 | **Codex** | `prompts/codex_train_eval.md` |
| 5 | 论文撰写（填入 LaTeX） | Claude | PaperOrchestra `section-writing-agent` + `latex-paper-assembler` |
| 6 | 学术语言净化 | Claude | `academic-language-sanitizer` |
| 7 | 审稿 + Rebuttal + 修订 | Claude | `auto-rebuttal` + PaperOrchestra `content-refinement-agent` |

## 5. 安装

```powershell
# 1. 安装 PaperOrchestra 上游 skill（被本项目复用）
git clone https://github.com/Ar9av/PaperOrchestra $env:USERPROFILE\paper-orchestra
pip install -r $env:USERPROFILE\paper-orchestra\requirements.txt

# 2. 安装本项目自定义 skills 到 Claude
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1

# 3. 安装 Codex CLI（如未安装）
npm install -g @openai/codex

# 4. 安装 PDF 解析依赖（marker 比 grobid 更适合 LLM 场景）
pip install marker-pdf pymupdf
```

## 6. 使用

```powershell
# 把输入放进去
copy your_pdfs\*.pdf d:\liu_agent\workspace\inputs\pdfs\
copy your_dataset_loader.py d:\liu_agent\workspace\inputs\
copy paper_template.tex d:\liu_agent\templates\

# 启动 Claude Code（在 d:\liu_agent 目录下）
claude

# 在 Claude 会话中：
> 请按 docs/PIPELINE.md 全流程执行 LiuAgent 流水线
```

## 7. 目录结构

```
d:\liu_agent\
├── README.md              ← 本文件
├── CLAUDE.md              ← Claude Code 启动时自动加载
├── AGENTS.md              ← Codex CLI 启动时自动加载
├── docs/
│   ├── PIPELINE.md        ← 7 阶段执行手册
│   ├── DIVISION.md        ← Claude vs Codex 分工命令清单
│   └── POLLUTION.md       ← "工程污染"模式库
├── skills/                ← 自定义 skill（symlink 到 ~/.claude/skills/）
│   ├── pdf-research-extractor/
│   ├── experiment-designer/
│   ├── bci-model-builder/
│   ├── academic-language-sanitizer/
│   ├── latex-paper-assembler/
│   └── auto-rebuttal/
├── prompts/               ← 给 Codex 的任务卡
│   ├── codex_model_build.md
│   ├── codex_train_eval.md
│   └── codex_data_pipeline.md
├── templates/             ← LaTeX 模板
├── workspace/             ← 运行时
│   ├── inputs/{pdfs,dataset,template}
│   ├── literature/        ← 解析后的结构化文献
│   ├── experiments/       ← 模型代码、训练日志、结果
│   └── outputs/           ← 最终 paper.tex / paper.pdf
└── scripts/
    ├── install.ps1        ← Skill 注册
    └── run_pipeline.ps1   ← 一键执行
```

## 8. 参考项目

- [Ar9av/PaperOrchestra](https://github.com/Ar9av/PaperOrchestra) — 五智能体论文写作骨架（被本项目复用其 outline / plotting / literature-review / section-writing / content-refinement skill）
- [Orchestra-Research/AI-research-SKILLs](https://github.com/Orchestra-Research/AI-research-SKILLs) — 98 个 AI 研究 skill 库
- [SakanaAI/AI-Scientist-v2](https://github.com/SakanaAI/AI-Scientist-v2) — agentic tree search 实验设计
- [ResearAI/DeepScientist](https://github.com/ResearAI/DeepScientist) — Findings Memory + Bayesian 优化的实验循环
- [Imbad0202/academic-research-skills](https://github.com/Imbad0202/academic-research-skills) — research→write→review→revise→finalize
