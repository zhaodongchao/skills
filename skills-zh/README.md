# Skills 中文版

这是本仓库全部 skill 的中文翻译版本，原版位于 `skills/`。正文已译为中文，skill 名称、slash 命令、文件路径、代码标识符、frontmatter 键名和技术术语保留英文原文。目录结构与原仓库保持一致。

第一次使用请先读 [中文实战指南 GUIDE.md](./GUIDE.md)：它包含安装配置、39 个 skill 的选择地图、主流程逐站精讲、8 个开发实战场景、可直接复制的提示词库、模板文档合集以及 FAQ。

## 主流程：grill → spec → tickets → implement → review → fixes → retro

```txt
grill → spec → tickets → implement → review → fixes → retro
  │       │        │          │         │        │       │
  │       │        │          │         │        │       └─ retro
  │       │        │          │         │        └───────── implement（提交修复）/ diagnosing-bugs（难 bug）
  │       │        │          │         └────────────────── code-review
  │       │        │          └──────────────────────────── implement（内部驱动 tdd、收尾调用 code-review）
  │       │        └─────────────────────────────────────── to-tickets
  │       └──────────────────────────────────────────────── to-spec
  └──────────────────────────────────────────────────────── grill-with-docs（依赖 grilling、domain-modeling）
```

| 阶段 | Skill | 类型 | 说明 |
| --- | --- | --- | --- |
| grill | `grill-with-docs` | 用户调用 | 连续追问打磨计划，同时维护 `GLOSSARY.md` 与 ADR。依赖 `grilling`、`domain-modeling` |
| grill | `grill-me` | 用户调用 | 无状态的追问版本，不在本地保存任何东西，适合没有工作目录的场景 |
| grill | `grilling` | 模型调用 | 追问原语：按轮次推进设计树的前沿 |
| grill | `domain-modeling` | 模型调用 | 领域建模纪律：术语表与 ADR，含 `ADR-FORMAT.md`、`GLOSSARY-FORMAT.md` |
| spec | `to-spec` | 用户调用 | 把当前对话综合成 spec 并发布到 issue tracker，不做访谈 |
| tickets | `to-tickets` | 用户调用 | 把 spec 拆成 tracer-bullet 垂直切片票据，声明阻塞边并发布 |
| implement | `implement` | 用户调用 | 按一张票或 spec 实现：驱动 `tdd`、类型检查、收尾调用 `code-review` 并提交 |
| implement | `implement-spec` | 用户调用 | 一次实现整份 spec：按任务图并行调度实现者子代理，落在集成分支 |
| implement | `tdd` | 模型调用 | 测试驱动开发参考：好测试标准、seam、反模式、red → green 循环，含 `tests.md`、`mocking.md` |
| implement | `codebase-design` | 模型调用 | 深模块共享词汇：module、interface、depth、seam、adapter、leverage、locality，含 `DEEPENING.md`、`DESIGN-IT-TWICE.md` |
| review | `code-review` | 模型调用 | 两轴审查：规范（Standards）与规格（Spec），并行子代理后并排汇总 |
| fixes | `diagnosing-bugs` | 模型调用 | 针对棘手 bug 与性能回归的分阶段诊断循环（反馈循环 → 复现最小化 → 假设 → 埋点 → 修复 → 清理） |
| retro | `retro` | 用户调用 | 回顾会话，按严重程度给出代理环境（导航、自动检查、规范、工具等）的改进建议 |
| retro | `writing-for-agents` | 模型调用 | 面向代理的文档写作参考，`retro` 会调用它；含 `SKILL-MECHANICS.md` |

### 关于 fixes 阶段

原套件没有名为 `fixes` 的独立 skill。review 之后的修复由两处承担：

- `implement` 在调用 `code-review` 后「把任何修复提交到其上」，`implement-spec` 第 7 步用一个全新的实现者子代理修复 code review 提出的所有问题。
- 需要独立排查难 bug 或性能回归时，使用 `diagnosing-bugs`。

## 其余 skill

流程之外的全部 skill 也已翻译，按原仓库的 bucket 分组：

### Engineering（20 个）

`ask-matt`（含 `PHASE-BOUNDARIES.md`）、`triage`（含 `AGENT-BRIEF.md`、`OUT-OF-SCOPE.md`）、`improve-codebase-architecture`（含 `HTML-REPORT.md`）、`setup-matt-pocock-skills`（含 `domain.md`、`issue-tracker-github.md`、`issue-tracker-gitlab.md`、`issue-tracker-local.md`、`triage-labels.md`）、`wayfinder`、`prototype`（含 `LOGIC.md`、`UI.md`）、`research`、`pr`（含 `CREDITS.md`）、`wizard`（含 `template.sh`）。完整列表见 [engineering/README.md](./engineering/README.md)。

### Productivity（7 个）

`handoff`、`teach`（含 `MISSION-FORMAT.md`、`LEARNING-RECORD-FORMAT.md`、`RESOURCES-FORMAT.md`）、`to-questionnaire`、`wait-what`。完整列表见 [productivity/README.md](./productivity/README.md)。

### Misc（3 个）

`git-guardrails-claude-code`（含 `scripts/block-dangerous-git.sh`）、`migrate-to-shoehorn`、`scaffold-exercises`。见 [misc/README.md](./misc/README.md)。

### In Progress（9 个）

`claude-handoff`、`ea`、`loop-me`、`perfect-docs`（含 `learn.md`、`guides.md`、`reference.md`、`examples.md`、`links.md`、`style.md`）、`setup-ts-deep-modules`（含 `dependency-cruiser.config.cjs`）、`software-factory`（含 `EXAMPLE-TASKS.md`、`GIT-HOSTS.md`、`OBSERVABILITY-PLATFORMS.md`、`RUNNERS.md`、`TICKET-TRACKERS.md`）、`writing-beats`、`writing-fragments`、`writing-shape`。见 [in-progress/README.md](./in-progress/README.md)。

### Deprecated

原仓库此 bucket 为空，仅保留翻译后的说明文件 [deprecated/README.md](./deprecated/README.md)。

## 目录结构

```txt
skills-zh/
├── GUIDE.md              中文实战指南（场景、提示词、模板、FAQ）
├── README.md             本说明
├── engineering/          20 个 skill
├── productivity/         7 个 skill
├── misc/                 3 个 skill
├── in-progress/          9 个 skill
└── deprecated/           空 bucket 说明
```

每个 skill 文件夹都保留原版的 `SKILL.md`、配套参考文档以及 `agents/openai.yaml`（原样复制，不翻译）。`wizard/template.sh`、`git-guardrails-claude-code/scripts/block-dangerous-git.sh`、`setup-ts-deep-modules/dependency-cruiser.config.cjs` 保留了原代码逻辑，只把注释和面向用户的提示文本译为中文。

## 使用方式

- 按原版方式安装或直接引用本目录中的 skill 文件夹即可。skill 的 `name` 与原版保持一致，`/grill-with-docs`、`/to-spec` 等调用名不变。
- `to-spec`、`to-tickets`、`code-review`、`implement-spec` 会提示运行 `/setup-matt-pocock-skills`，该前置配置 skill 已包含在本翻译目录的 `engineering/setup-matt-pocock-skills/` 中。
- 安装整个中文版时，建议只安装 `skills-zh/` 而不要同时安装原版 `skills/`，避免同名 skill 重复。

## 翻译约定

- 保留：`name`、slash 命令、skill 之间的调用名、frontmatter 键、文件路径、代码块、`GLOSSARY.md` / `ADR` / `seam` / `tdd` 等标识符与术语。
- 翻译：description、正文说明、模板字段名与示例文本、代码注释、脚本中面向用户的提示。
- 术语首次出现时采用「中文（English）」形式，之后按语境使用中文。
