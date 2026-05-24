---
name: auto-rebuttal
description: Simulate 3 reviewers with distinct personas (rigorous methodologist, friendly domain expert, harsh empiricist), generate a structured rebuttal, and produce a revised paper. Use as the final review-revise loop, up to 3 rounds.
---

# auto-rebuttal

## When to invoke

- Pipeline 阶段 7
- 已有 `outputs/paper.clean.tex`（已过 sanitizer）
- 用户说："开始审稿和 rebuttal"

## 三位 reviewer persona

### R1 — Methodologist
- 关注：实验严谨性、统计显著性、ablation 是否覆盖关键 claim
- 必问：significance test？seeds？baseline 公平性？
- 评分轴：soundness 主导

### R2 — Domain Expert (BCI / 疲劳监测)
- 关注：数据集选择、subject-independent vs subject-dependent、generalization
- 必问：跨被试性能？真实场景适用性？与临床指标对应？
- 评分轴：significance / contribution

### R3 — Harsh Empiricist
- 关注：novelty 是否被高估、是否只是工程组合、写作清晰度
- 必问：novelty 一句话讲清？为什么不和 X (近期 paper) 比？
- 评分轴：originality / presentation

每位 reviewer 输出：
```json
{
  "summary": "...",
  "strengths": ["..."],
  "weaknesses": ["..."],
  "questions": ["Q1...","Q2...","Q3...","Q4...","Q5..."],
  "scores": {"soundness":7,"presentation":6,"contribution":6,"overall":6.5},
  "recommendation": "borderline accept"
}
```

## Rebuttal 生成

对每条 weakness / question：
- **D**（defend）：给数据 / 公式佐证
- **A**（acknowledge + add）：承认并允诺添加实验 / 段落
- **C**（clarify）：澄清误读，标明对应正文位置

输出 `outputs/rebuttal.md`：每条 ≤ 200 字，引用具体 line / table / fig。

## 修订循环

最多 3 轮：
1. 收集所有 reviewer 意见
2. 改 `.tex`（仅必要段落，diff 越小越好）
3. **强制重跑 `academic-language-sanitizer`**（rebuttal 阶段是污染重灾区，
   非常容易写出 "As reviewer 1 mentioned, we now added ..."）
4. 重新 review；若平均 overall ≥ 6.5 或达 3 轮，停。

## 产物

- `outputs/review_round_<i>.json` × N
- `outputs/rebuttal_round_<i>.md` × N
- `outputs/paper.final.tex`
- `outputs/paper.final.pdf`

## 与 PaperOrchestra `content-refinement-agent` 配合

`content-refinement-agent` 偏 line-level polishing；本 skill 偏 issue-level 修订。
建议顺序：本 skill 跑完一轮 → `content-refinement-agent` 做润色 → sanitizer 收尾。
