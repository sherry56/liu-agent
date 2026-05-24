# "工程污染" 模式库

由 `academic-language-sanitizer` skill 自动加载。

## A. 修订口吻 / 协作日志（最严禁）

```
\b(we|i)\s+(updated|changed|modified|fixed|removed|added|tweaked)\b
\bas\s+(discussed|mentioned|noted)\s+(earlier|above|previously)\b
\bin\s+(this|the\s+latest)\s+(revision|version|iteration|patch)\b
\b(based\s+on|following)\s+(your|the\s+reviewer'?s)\s+(comment|suggestion|feedback)\b
\bv\d+(\.\d+)*\s+(changes|update)\b
\bsee\s+(updated|new)\s+(figure|table|section)\b
\bnow\s+(uses|supports|handles)\b           # 出现在 method 段算污染
```

## B. 代码 / Debug 残留

```
\bTODO\b | \bFIXME\b | \bXXX\b | \bHACK\b | \bWIP\b
print\s*\( | console\.log | logger\.(debug|info)\(
\b(debug|debugging|sanity\s+check)\b
\bnan|inf\s+detected\b
traceback | stderr | stdout
```

## C. 助理 / LLM 自我指涉

```
\b(as\s+an?\s+(ai|llm|assistant|language\s+model))\b
\b(i\s+(cannot|can'?t|am\s+unable))\b
\bsorry,?\s+(but|i)\b
\b(let\s+me|i'?ll)\s+(explain|describe|walk\s+you\s+through)\b
\bin\s+summary,?\s+i\b
```

## D. 非学术口语

```
\b(basically|stuff|things|kind\s+of|sort\s+of|a\s+bit|pretty\s+good)\b
\b(awesome|amazing|cool|nice|great)\b
\b(super|really|very)\s+(important|fast|good|bad)\b
!{2,} | \?{2,}
```

## E. 占位 / 模板未填

```
\[?\b(TBD|TBA|placeholder|insert\s+here|lorem\s+ipsum)\b\]?
\bxxx+\b
\bfoo\b | \bbar\b | \bbaz\b
```

## F. 引用 / 数字伪造嫌疑

```
\[citation\s+needed\]
\b(citep?|cite)\{\s*\}                       # 空引用
[\?]\s*\\cite                                # 引用前有问号
~\?\s*\d                                     # 含糊数值
\bapproximately\s+\d+%?\b\s+(maybe|perhaps)  # 数字旁犹豫词
```

## G. 训练 / 工程相关但写错段落

| 关键词 | 允许出现的段落 |
|---|---|
| `learning rate`, `batch size`, `epoch` | Experiments / Implementation Details |
| `GPU`, `CUDA`, `RTX`, `A100` | Implementation Details only |
| `checkpoint`, `early stopping` | Experiments only |
| `hyperparameter` | Experiments only |

出现在 Abstract / Intro / Conclusion 即报警。

## 处理策略

- **A / B / C / E**：硬删除，触发 LLM 重写整段
- **D**：替换为学术同义词（`basically` → `essentially`/删除）
- **F**：标红，要求 `literature-review-agent` 重新补全引用
- **G**：标黄，建议移段
