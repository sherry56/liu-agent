# Codex Task — Run Training, Evaluation, and Generate Paper Artifacts

Read `AGENTS.md` first.

## Inputs

- `workspace/experiments/<run_id>/` (created in previous step)
- `workspace/experiments/experiment_plan.json`

## Tasks

1. Run training for every baseline and the proposed model, every seed in plan:
   ```bash
   python train.py --config config.yaml --out_dir runs/<model>_seed<s>
   ```
   Use the smallest GPU / CPU available. If OOM, halve batch_size and retry once.

2. Aggregate results into `workspace/experiments/<run_id>/metrics.json`:
   ```json
   {
     "<model>": {
       "<metric>": {"mean": ..., "std": ..., "per_seed":[...]},
       ...
     }
   }
   ```

3. Generate figures (PDF, vector, `matplotlib` no `plt.show()`):
   - `figures/main_results.pdf` — bar chart with error bars
   - `figures/ablation.pdf`
   - `figures/confusion_matrix_<model>.pdf`
   - `figures/training_curves.pdf`

4. Generate LaTeX tables (do NOT put them in the paper — leave under `tables/`):
   - `tables/main_results.tex`
   - `tables/ablation.tex`
   Use `booktabs` style.

5. Statistical tests per `experiment_plan.statistical_tests`. Write `stats.json`.

6. Write `results_summary.md` — plain bullet points, factual, no marketing language.

## Constraints

- All numbers in `metrics.json` and tables must come from actual runs — fabrication = critical failure
- If a model crashes, log `"status":"failed","error":"..."` for it; do NOT fake numbers
- Tables/figures will be ingested by Claude into the LaTeX paper — keep captions empty, Claude writes them

## Output

```json
{"status":"ok","metrics_file":"...","figures":[...],"tables":[...],"failed_runs":[...]}
```
