# Productivity（效率类）

通用的工作流工具，不特定于代码。中文翻译版。

## 用户调用（User-invoked）

只有你输入名字才能触达（Claude Code：`disable-model-invocation: true`；Codex：`agents/openai.yaml` 中的 `policy.allow_implicit_invocation: false`）。

- **[grill-me](./grill-me/SKILL.md)**：就一个计划或设计接受无情访谈，直到设计树的每个分支都被解决。
- **[handoff](./handoff/SKILL.md)**：把当前对话压缩成一份交接文档，供另一个代理接手。
- **[teach](./teach/SKILL.md)**：跨多个会话教用户一项新技能或概念，把当前目录当作有状态的教学工作区。
- **[to-questionnaire](./to-questionnaire/SKILL.md)**：把一个你答不了的决策变成一份 Markdown 问卷，交给能回答的那个人，异步填写，或在会议上一起填。
- **[wait-what](./wait-what/SKILL.md)**：当一条消息没讲明白时立刻使用。代理用你缺失的上下文、平实的语言、`GLOSSARY.md` 的词汇重新讲一遍。

## 模型调用（Model-invoked）

模型或用户都能触达（description 里有丰富的触发措辞，让模型能主动取用）。

- **[grilling](./grilling/SKILL.md)**：就一个计划、决策或想法无情访谈用户，直到设计树的每个分支都被解决。`grill-me`、`grill-with-docs`、`triage`、`wayfinder` 和 `improve-codebase-architecture` 背后的可复用访谈原语。
- **[writing-for-agents](./writing-for-agents/SKILL.md)**：为代理编写文档：skills、AGENTS.md/CLAUDE.md，以及任何通过指针到达的文档。
