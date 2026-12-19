# Engineering（工程类）

我每天用于代码工作的 skills。中文翻译版。

## 用户调用（User-invoked）

只有你输入名字才能触达（Claude Code：`disable-model-invocation: true`；Codex：`agents/openai.yaml` 中的 `policy.allow_implicit_invocation: false`）。

- **[ask-matt](./ask-matt/SKILL.md)**：询问哪个 skill 或流程适合你当前的处境。本仓库所有用户调用 skill 的路由器。
- **[grill-with-docs](./grill-with-docs/SKILL.md)**：通过连续追问打磨计划或设计，同时构建项目领域模型、锐化术语，并就地更新 `GLOSSARY.md` 与 ADR。
- **[triage](./triage/SKILL.md)**：让 issue 经过 triage 角色的状态机。
- **[improve-codebase-architecture](./improve-codebase-architecture/SKILL.md)**：扫描代码库寻找加深机会，以可视化 HTML 报告呈现，然后对选中的候选进行追问。
- **[setup-matt-pocock-skills](./setup-matt-pocock-skills/SKILL.md)**：为工程类 skills 配置本仓库（issue tracker、triage 标签、领域文档布局）。每个仓库首次使用前运行一次。
- **[to-spec](./to-spec/SKILL.md)**：把当前对话变成一份 spec 并发布到 issue tracker。不做访谈，只综合已经讨论过的内容。
- **[to-tickets](./to-tickets/SKILL.md)**：把任何计划、spec 或对话拆成一组 tracer-bullet 票据，每张声明阻塞边，写成文本存在本地文件，或在真实 tracker 上变成原生阻塞链接。
- **[implement](./implement/SKILL.md)**：实现 spec 或一组票据描述的工作，在事先约定的 seam 上驱动 `/tdd`，提交前以 `/code-review` 收尾。
- **[implement-spec](./implement-spec/SKILL.md)**：在一个集成分支上实现整份 spec。把票据当作任务图，在就绪前沿上并行运行实现者子代理以获得最大并发，然后以 `/code-review` 收尾。
- **[wayfinder](./wayfinder/SKILL.md)**：把一大块工作（超过一个代理会话能承载的量）规划为 issue tracker 上由决策票据组成的共享地图，一张一张解决，直到通往目的地的路清晰。
- **[retro](./retro/SKILL.md)**：在一次会话后建议改进编码代理的环境（导航、自动化检查、编码规范、steering 文件、工具），最严重的在前。

## 模型调用（Model-invoked）

模型或用户都能触达（description 里有丰富的触发措辞，让模型能主动取用）。

- **[prototype](./prototype/SKILL.md)**：构建一次性 prototype 来回答一个设计问题：状态/逻辑问题用单个可分享 HTML 文件，UI 问题用几个可从同一路由切换的截然不同变体。
- **[diagnosing-bugs](./diagnosing-bugs/SKILL.md)**：针对棘手 bug 和性能回归的纪律化诊断循环：构建在这个 bug 上会变红的反馈循环 → 最小化 → 假设 → 埋点 → 修复 → 回归测试。
- **[research](./research/SKILL.md)**：对照高可信度的一手来源调查一个问题，并把发现捕获为仓库里带引用的 Markdown 文件，作为后台代理运行。
- **[tdd](./tdd/SKILL.md)**：测试驱动开发，red-green-refactor 循环。一次一个垂直切片地构建功能或修复 bug。
- **[domain-modeling](./domain-modeling/SKILL.md)**：主动构建并锐化项目领域模型：质疑术语、用场景做压力测试，并就地更新 `GLOSSARY.md` 与 ADR。
- **[codebase-design](./codebase-design/SKILL.md)**：设计深模块的共享纪律和词汇：小 interface、干净 seam、通过 interface 测试。
- **[code-review](./code-review/SKILL.md)**：从固定点以来 diff 的两轴审查：**规范**（是否遵循仓库编码规范，加上 Fowler 坏味道基线？）与**规格**（是否忠实实现原始 issue/spec？），并行子代理运行。
- **[pr](./pr/SKILL.md)**：pull request 正文应取的形状：用最小的可视化让改动清晰，改动有效的 before/after 证据，以及合并风险判断（单向门或双向门，加上影响半径）。
- **[wizard](./wizard/SKILL.md)**：生成一个交互式 bash 向导，带领人类完成只有他们能执行的步骤：开通基础设施、设置凭据或 CI secret、操作陌生的第三方仪表盘，或运行一次性迁移或切换。
