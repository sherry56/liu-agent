# Codex Task — Build Model & Training Code

You are running inside `d:/liu_agent`. Read `AGENTS.md` first.

## Inputs

- `workspace/experiments/experiment_plan.json` — the plan written by Claude
- `workspace/inputs/dataset_loader.py` — user-provided data loader
- `skills/bci-model-builder/templates/` — model skeletons to reuse

## Tasks

1. For each model in `experiment_plan.baseline_models`:
   - Copy the matching template from `skills/bci-model-builder/templates/`
   - Adapt only what's required for the dataset's channel count / sample rate
   - Place under `workspace/experiments/<run_id>/baselines/<name>.py`

2. For `experiment_plan.proposed_model`:
   - Write `workspace/experiments/<run_id>/model.py`
   - Architecture must reflect `proposed_model.expected_components`
   - No `# TODO`, no debug prints, no Chinese comments

3. Write a unified `train.py` that:
   - Loads via `workspace/inputs/dataset_loader.py` (import, don't duplicate)
   - Takes `--config config.yaml --out_dir <path> [--smoke_test]`
   - `--smoke_test` runs 1 batch only and exits cleanly
   - Implements subject-independent CV per `experiment_plan.datasets[*].split`
   - Writes `metrics.json` matching `experiment_plan.metrics`
   - Uses `torchmetrics` not hand-rolled metric code
   - Uses `logging.INFO`, never `print`

4. Write `config.yaml` with all hyperparams from the plan (epochs, lr, batch_size, seeds).

## Constraints (read AGENTS.md — these are non-negotiable)

- Do NOT touch any `.tex` file
- Do NOT modify `workspace/inputs/`
- Do NOT leave TODO/FIXME/XXX/HACK markers
- Do NOT use `print()` — use `logging`
- Code must pass `python -m py_compile` and `python train.py --config config.yaml --smoke_test`

## Output

Final line must be JSON:
```json
{"status":"ok","run_id":"...","artifacts":["model.py","train.py","config.yaml","baselines/*.py"]}
```
