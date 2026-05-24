# 模板放置目录

把你的 LaTeX 模板（IEEE / NeurIPS / ICML / Elsevier 等）放在本目录。

模板里在每个你希望 LiuAgent 填入内容的位置加占位符（推荐写法）：

```latex
\begin{abstract}
% LIU_AGENT_INSERT_ABSTRACT
\end{abstract}

\section{Introduction}
% LIU_AGENT_INSERT_INTRO

\section{Related Work}
% LIU_AGENT_INSERT_RELATED

\section{Method}
% LIU_AGENT_INSERT_METHOD

\section{Experiments}
% LIU_AGENT_INSERT_EXP

\section{Results}
% LIU_AGENT_INSERT_RESULTS

\section{Discussion}
% LIU_AGENT_INSERT_DISCUSSION

\section{Conclusion}
% LIU_AGENT_INSERT_CONCLUSION
```

如不加占位符，`latex-paper-assembler` 会尝试 `\input{sections/<name>}` 自动改写，
但不如显式占位符稳定。
