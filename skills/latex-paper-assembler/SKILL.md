---
name: latex-paper-assembler
description: Splice generated sections, tables, and figures into a user-provided LaTeX template, produce paper.tex, and verify it compiles. Use after section-writing-agent completes all sections.
---

# latex-paper-assembler

## When to invoke

- Pipeline 阶段 5 末尾
- 已存在：`workspace/outputs/sections/{abstract,intro,related,method,exp,results,discussion,conclusion}.tex`
- 已存在：`templates/<template>.tex` 用户提供的模板

## 流程

1. **检测模板类型**：扫描 `\documentclass`，识别是 IEEEtran / acmart / neurips_2025 / elsarticle / 其它
2. **定位 section anchor**：在模板里找 `\section{Introduction}` 等，或用户标注的 `% LIU_AGENT_INSERT_INTRO`
3. **插入策略**：
   - 优先使用 `% LIU_AGENT_INSERT_<NAME>` 占位符（无破坏性）
   - 否则用 `\input{sections/<name>}` 改写
4. **插入图表**：
   - `workspace/experiments/<run>/figures/*.pdf` → `outputs/figures/`
   - 自动写 `\begin{figure}...\caption{...}\label{fig:...}` 包裹
5. **bibliography**：
   - 合并 `literature-review-agent` 产生的 `references.bib`
   - 验证每个 `\cite{key}` 在 `.bib` 里存在
6. **编译验证**：
   ```bash
   latexmk -pdf -interaction=nonstopmode outputs/paper.tex
   ```
   如有 undefined reference / overfull hbox 错误 — 报告并尝试修复（仅格式，不动学术内容）

## 产物

- `workspace/outputs/paper.tex`
- `workspace/outputs/paper.pdf`
- `workspace/outputs/figures/`
- `workspace/outputs/references.bib`
- `workspace/outputs/assemble_log.md`

## 禁止

- 不要重新撰写正文（那是 `section-writing-agent` 的活）
- 不要为了"凑长度"加内容 — 缺什么报警
- 不要修改用户模板的 `\documentclass` / `\usepackage` 头部，除非缺少必需包
