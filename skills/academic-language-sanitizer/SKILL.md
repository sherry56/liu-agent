---
name: academic-language-sanitizer
description: Scan and rewrite paper text to remove engineering pollution — debug logs, revision-history phrasing, LLM self-references, casual tone, TODO markers. Use after every writing step and as final gate before submission. Loads patterns from docs/POLLUTION.md.
---

# academic-language-sanitizer

## When to invoke

- 任何 skill 产出 `.tex` / 论文段落之后
- Pipeline 阶段 6（强制全文走一遍）
- Pipeline 阶段 7 修订后再走一遍

## 两阶段处理

### Stage 1 — 硬规则扫描

加载 `d:/liu_agent/docs/POLLUTION.md` 的正则词表 A–G。
逐 `.tex` 文件 / 段落扫描，输出 `sanitize_report.md`：

```markdown
## paper.tex
### Section: Introduction (line 42)
- [A:修订口吻] "As discussed earlier, we updated the architecture" 
  → 建议改写
- [C:LLM 自指] "Let me explain how the model works"
  → 删除整句

### Section: Method (line 118)
- [G:错段] 出现 "batch size = 64" — Method 段不应含训练超参
  → 移至 Implementation Details
```

### Stage 2 — LLM 改写

对每条命中：
1. 取命中所在段落 + 上下文 1 段
2. **以学术写作口吻重写**，保留原始含义与引用
3. diff 显示给用户，等待 / 自动应用（默认自动）

改写指令模板：
```
Rewrite the following paragraph in formal academic English suitable for a
top-tier ML/BCI venue. Constraints:
- Remove all references to revision history, debugging, or assistant self.
- Use third-person, passive or impersonal voice where natural.
- Preserve all citations (\cite{...}) and numerical results unchanged.
- Do not introduce new claims or numbers.
- Length within ±15% of original.

ORIGINAL:
<paragraph>

REWRITTEN:
```

## 输出

- `outputs/paper.clean.tex` — 净化后版本
- `outputs/sanitize_report.md` — 命中清单 + diff
- `outputs/sanitize_metrics.json`：
  ```json
  {"hits_by_category":{"A":3,"C":1,"D":7,"G":2},
   "lines_rewritten":13,"diff_ratio":0.08}
  ```

## 验收门槛（pipeline 阶段 6 必须通过）

- Stage 1 二次扫描：A / B / C / E / F 类零命中
- `diff_ratio ≤ 0.25`（防止把学术内容也改没了）
- LaTeX 仍可编译

## 与其它 skill 关系

- `latex-paper-assembler` 输出后 → 自动触发本 skill
- `auto-rebuttal` 修订段落后 → 必须重跑本 skill
- 本 skill **不动 Method / Results 的数值与引用**
