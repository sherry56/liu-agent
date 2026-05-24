# Codex Task — Wrap User's Dataset Loader

Read `AGENTS.md` first.

## Context

User provided `workspace/inputs/dataset_loader.py`. It may not conform to the
expected interface `(batch, channels, timepoints) → (logits, label)`.

## Tasks

1. Inspect `dataset_loader.py`: identify the entry function, return signature,
   subject-id field, label encoding.

2. Write `workspace/experiments/<run_id>/data_adapter.py`:
   - Class `BCIAdapter(torch.utils.data.Dataset)` wrapping user's loader
   - Conforms to expected shape
   - Implements subject-independent split: `split_by_subject(test_subjects=[...])`
   - Caches preprocessed tensors to `workspace/experiments/<run_id>/cache/`

3. Write `tests/test_adapter.py` with 3 smoke tests:
   - `__len__` non-zero
   - first sample shape matches expectations
   - train/test subject sets disjoint

4. Run `pytest tests/test_adapter.py -x` — must pass.

## Constraints

- Do NOT modify `workspace/inputs/dataset_loader.py`
- If loader's interface is irrecoverably broken, write `data_adapter.py` that
  raises a clear error with instructions for the user; do NOT silently mock data

## Output

```json
{"status":"ok|needs_user_input","adapter":"...","tests_passed":N}
```
