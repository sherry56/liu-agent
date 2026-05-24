---
name: experiment-designer
description: Given extracted research gaps and a user idea, design a rigorous experiment plan with baselines, datasets, metrics, and ablations. Use after pdf-research-extractor and before Codex code generation.
---

# experiment-designer

## When to invoke

- `workspace/literature/research_problems.json` 已生成
- 用户希望针对其中某个 gap 设计实验
- Pipeline 阶段 2

## 流程

1. **读输入**：
   - `workspace/literature/research_problems.json`
   - `workspace/inputs/idea.md`（用户写的研究 idea，可选）
   - `workspace/inputs/dataset_loader.py`（确认能加载哪些数据）

2. **从 `underexplored_gaps` 挑 1–3 个** 作为本文要解决的 problem。
   优先级：用户 idea 显式提到 > 多篇 paper 重复提到 > 单篇明示 > 推断。

3. **生成 `experiment_plan.json`**（写到 `workspace/experiments/`）：
   ```json
   {
     "hypothesis": "If we apply <X> to <BCI fatigue task>, then <metric> will improve by <delta>, because <mechanism>.",
     "research_questions": ["RQ1: ...", "RQ2: ..."],
     "datasets": [{"name":"SEED-VIG","split":"subject-independent","preprocessing":"..."}],
     "baseline_models": [
       {"name":"EEGNet","ref":"Lawhence2018","template":"skills/bci-model-builder/templates/eegnet.py"},
       {"name":"TSception","ref":"Ding2022"},
       {"name":"EEG-Conformer","ref":"Song2023"}
     ],
     "proposed_model": {
       "name":"<给个有意义的名字，避免 FooNet>",
       "novelty":"<相对 baseline 的具体差异>",
       "expected_components":["spatial-temporal encoder","fatigue-specific attention",...]
     },
     "metrics": ["accuracy","macro_f1","cohen_kappa","auroc"],
     "ablations": [
       {"variant":"w/o fatigue attention","what_it_tests":"..."},
       {"variant":"w/o subject-norm","what_it_tests":"..."}
     ],
     "statistical_tests": ["paired t-test across subjects","Wilcoxon signed-rank"],
     "compute_budget": {"max_epochs":100,"max_runs":15,"seeds":[42,1337,2025]}
   }
   ```

4. **自检清单**（不通过则修订）：
   - [ ] 每个 RQ 至少有一个 ablation 直接对应
   - [ ] baseline ≥ 2，且至少 1 个来自近 2 年顶会
   - [ ] dataset 在 `dataset_loader.py` 实际支持
   - [ ] metrics 含 1 个鲁棒性指标（kappa / auroc，不只 accuracy）
   - [ ] proposed_model.name 不能是 OurNet / FooNet / MyModel 等占位名

## 输出格式

仅写 JSON 文件 + 一份 `experiment_plan_summary.md`（给用户人读）。
不要写代码 — 代码由 Codex 在阶段 3 生成。
