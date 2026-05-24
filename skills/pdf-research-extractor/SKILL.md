---
name: pdf-research-extractor
description: Parse local research PDFs and extract structured research problems, methods, datasets, and gaps. Use whenever the user provides PDFs in workspace/inputs/pdfs/ and asks to identify what problems prior work addresses.
---

# pdf-research-extractor

## When to invoke

- User drops PDFs into `workspace/inputs/pdfs/`
- User asks: "提取这些文献的研究问题" / "总结这些 paper 的方法和不足"
- Pipeline 阶段 1

## Tools you must use (in order)

1. **marker-pdf** (preferred, LLM-friendly markdown output):
   ```bash
   marker_single <pdf> --output_dir workspace/literature/<paper_id>/
   ```
   产物：`<paper_id>.md` 含完整正文 + 图表占位。

2. **fallback: pymupdf** 如果 marker 不可用：
   ```python
   import fitz; doc=fitz.open(p); "\n".join(page.get_text() for page in doc)
   ```

3. **structured extraction** — 读 markdown 后逐 paper 抽取以下 JSON：
   ```json
   {
     "paper_id": "smith2024_eeg",
     "title": "...",
     "venue": "...",
     "problem": "原文一句话陈述其要解决的问题",
     "motivation": "为何这个问题重要",
     "method": {"name":"...", "key_idea":"...", "architecture_summary":"..."},
     "datasets": ["SEED-VIG", ...],
     "metrics_reported": {"accuracy": 0.87, ...},
     "limitations": ["..."],
     "gaps_for_future_work": ["作者明示或暗示的未来方向"]
   }
   ```

4. **聚合**：把所有 paper 的 JSON 写到 `workspace/literature/research_problems.json`，
   外层再加 `cross_paper_synthesis`：
   ```json
   {
     "common_problems": [...],
     "underexplored_gaps": [...],   ← 这是阶段 2 实验设计的输入
     "method_taxonomy": {...}
   }
   ```

## 验收规则

- 每篇 PDF 必有 ≥1 `problem` + ≥1 `gap`
- `gaps_for_future_work` 不得空；如 PDF 未写明，标 `"inferred": true`
- 不得引入原文未提到的 dataset / metric（hallucination 防护）

## 禁止

- 不要把 PDF 原文段落整段抄到论文里（违法且会触发 sanitizer）
- 不要替作者"补全"未提到的实验数字
