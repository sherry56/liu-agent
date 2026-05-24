---
name: bci-model-builder
description: BCI/EEG model templates and code patterns. Loaded by Codex (via prompt files) when generating model.py and train.py for fatigue-monitoring experiments. Not invoked directly by Claude — referenced in prompts/codex_model_build.md.
---

# bci-model-builder

## 用途

为 Codex 提供 **可直接套用** 的 BCI / EEG / 疲劳监测模型骨架，
避免 Codex 从零写产生不规范代码。

## 模板清单（`templates/`）

| 文件 | 模型 | 适用场景 |
|---|---|---|
| `eegnet.py` | EEGNet | 通用 EEG 分类基线 |
| `tsception.py` | TSception | 情绪 / 疲劳，多尺度时频 |
| `eeg_conformer.py` | EEG-Conformer | Transformer-based EEG |
| `deepconvnet.py` | DeepConvNet | 经典基线 |
| `shallowconvnet.py` | ShallowConvNet | 经典基线 |

## 数据约定

所有模板假设输入 shape：`(batch, channels, timepoints)`，
label：`(batch,)` long tensor。

如用户 `dataset_loader.py` 与此不符，**Codex 必须写 adapter**，
不修改模板。

## 训练脚本骨架

`templates/train_skeleton.py` 提供：
- `--config <yaml>` / `--out_dir <path>` CLI
- subject-independent CV 循环
- 早停 + best-checkpoint 保存
- 自动 dump `metrics.json` 与混淆矩阵 PDF
- **无 print，无 TODO**，纯 logging.INFO

## 给 Codex 的硬约束（在 prompt 里复述）

1. 模型类必须继承 `torch.nn.Module`，`forward()` 返回 logits（不要 softmax）
2. 训练脚本必须可复现：`torch.manual_seed(cfg.seed)` + 固定 cudnn
3. 评估指标用 `torchmetrics`（不要手写 sklearn 包装）
4. 图表用 `matplotlib`，保存为 PDF，**不调用 `plt.show()`**
5. 配置文件用 yaml，禁止把超参 hardcode 进 `.py`
