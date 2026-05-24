# 输入目录（请填充以下文件）

```
inputs/
├── pdfs/                     ← 参考文献 PDF（≥ 1 篇）
│   └── *.pdf
├── dataset/                  ← 数据集本体或符号链接
├── dataset_loader.py         ← 用户的数据读取代码
└── idea.md                   ← (可选) 你的研究想法/方向，1-3 段
```

`dataset_loader.py` 接口建议（不强制 — Codex 会写 adapter）：

```python
def load_subject(subject_id: int) -> tuple[np.ndarray, np.ndarray]:
    """Return (X, y) where X is (n_trials, n_channels, n_timepoints), y is (n_trials,)."""

def list_subjects() -> list[int]: ...

CHANNEL_NAMES: list[str]
SAMPLE_RATE: int
NUM_CLASSES: int
```
