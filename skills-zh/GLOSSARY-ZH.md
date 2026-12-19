# 中英术语对照表

同步英文上游变更时，译文必须遵守本表，避免同一个术语在不同文件里出现多种译法。原则：skill 名、slash 命令、frontmatter 键、文件路径、代码标识符和技术专有名词保留英文；说明性文字译成中文。

## 通用保留项（永远不翻译）

- skill 名：`grill-with-docs`、`to-spec`、`to-tickets`、`implement`、`implement-spec`、`code-review`、`retro`、`tdd`、`triage`、`wayfinder`、`prototype`、`research` 等。
- slash 命令：`/grill-with-docs`、`/setup-matt-pocock-skills` 等。
- frontmatter 键：`name`、`description`、`disable-model-invocation`、`argument-hint`、`allowed-tools`。
- 文件路径与产物名：`SKILL.md`、`GLOSSARY.md`、`ADR`、`AGENTS.md`、`openai.yaml`。
- 代码标识符、CLI 命令、参数flag：如 `glab mr note create`、`--message`、`gh pr`。

## 工程流程术语

| 英文 | 中文译法 | 说明 |
| --- | --- | --- |
| spec | spec（规格） | 首次出现可写「spec（规格）」，之后用 spec |
| ticket | 票据 | |
| vertical slice | 垂直切片 | |
| tracer-bullet |  tracer-bullet（探路弹） | 保留英文，首次可加括注 |
| blocking edge | 阻塞边 | |
| frontier | 前沿 | |
| integration branch | 集成分支 | |
| seam | seam（接缝） | TDD 术语，保留英文 |
| red-green loop | red-green 循环 | |
| mock | mock（模拟） | |
| smell | 坏味道 | Fowler 代码坏味道 |
| Standards / Spec axis | Standards / Spec 两轴 | 审查双轴，保留轴名英文 |
| retro | retro（回顾） | |
| smart zone / dumb zone | smart zone / dumb zone | 上下文管理术语，保留英文 |

## 领域建模与决策术语

| 英文 | 中文译法 | 说明 |
| --- | --- | --- |
| glossary | 术语表 | 指 `GLOSSARY.md` 时保留文件名 |
| ADR (Architecture Decision Record) | ADR（架构决策记录） | 保留缩写 |
| domain model | 领域模型 | |
| decision ticket | 决策票据 | |
| fog of war | fog of war（战争迷雾） | wayfinder 术语 |
| destination | 目的地 | wayfinder 地图字段 |
| out of scope | 范围之外 | |

## 使用方式

- 翻译新段落时先查本表；表中术语一律按既定译法。
- 遇到本表没有的新术语，翻译后在表末尾追加一行，保持后续一致。
- 中文标题可带英文括注，如「问题陈述（Problem Statement）」，便于对照上游。
