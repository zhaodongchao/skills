---
name: improve-codebase-architecture
description: "扫描代码库寻找加深机会，以可视化 HTML 报告呈现，然后对选中的候选进行追问。"
disable-model-invocation: true
---

# 改进代码库架构（Improve Codebase Architecture）

浮现架构摩擦，并提出**加深机会（deepening opportunities）**：把浅模块变成深模块的重构。目标是可测试性和 AI 可导航性。

这个命令受项目领域模型*启发*，并建立在共享的设计词汇之上：

- 调用 Skill 工具，参数为 "codebase-design"，获取架构词汇（**module**、**interface**、**depth**、**seam**、**adapter**、**leverage**、**locality**）及其原则（删除测试、「interface 就是测试表面」、「一个 adapter = 假想 seam，两个 = 真实 seam」）。在每个建议中精确使用这些术语，不要漂移到 "component"、"service"、"API" 或 "boundary"。
- `GLOSSARY.md` 中的领域语言为好 seam 提供名字；`docs/adr/` 中的 ADR 记录了这个命令不应重新争论的决策。

## 流程

### 1. 探索

**扫描前先定范围：YAGNI。** 加深一个模块的回报是让它未来的改动更容易，所以给最近发生改动的代码库区域额外权重。在开始看之前先决定*看哪里*：

- 如果用户点了方向（一个模块、一个子系统、一个痛点），就采用它，跳过下面的推断。
- 否则，回看一段足够长的提交历史（`git log --oneline`）找出代码库的热点，即反复出现的文件和区域，让这些路径先吸引你的注意力。如果改动很分散、没有明显热点，就扩大网。

先阅读项目的领域术语表（`GLOSSARY.md`）以及你正在触及区域的 ADR。

然后启动一个拥有全新上下文窗口的子代理去走查代码库。不要遵循僵硬的启发式；有机地探索，并记下你在哪里感受到摩擦：

- 在哪里理解一个概念需要在许多小模块之间来回跳？
- 哪里模块是**浅**的，interface 几乎和 implementation 一样复杂？
- 哪里纯粹为了可测试性抽出了纯函数，但真正的 bug 藏在它们如何被调用里（没有 **locality**）？
- 哪里紧耦合的模块跨过它们的 seam 泄漏？
- 代码库的哪些部分没有测试，或者难以通过当前 interface 测试？

对你怀疑是浅的东西应用**删除测试（deletion test）**：删掉它会让复杂性集中，还是只是搬个家？「是的，会集中」就是你要的信号。

### 2. 以 HTML 报告呈现候选

写一个自包含的 HTML 文件到操作系统临时目录，这样不会有东西落进仓库。从 `$TMPDIR` 解析临时目录，回退到 `/tmp`（Windows 上 `%TEMP%`），并写入 `<tmpdir>/architecture-review-<timestamp>.html`，让每次运行都得到一个新文件。为用户打开它（Linux 上 `xdg-open <path>`，macOS 上 `open <path>`，Windows 上 `start <path>`）并告诉他们绝对路径。

报告使用 **Tailwind via CDN** 做布局和样式，使用 **Mermaid via CDN** 绘制那些用图/流程/时序能可靠传达结构的示意图。把 Mermaid 和手写 CSS/SVG 视觉混用：当关系是图状的（调用图、依赖、时序）时用 Mermaid，当你想要更有编辑感的东西（质量图、剖面图、折叠动画）时用手工 div/SVG。每个候选都配一个**前后对比可视化**。要有视觉感。

对每个候选渲染一张卡片，包含：

- **文件（Files）**：涉及哪些文件/模块
- **问题（Problem）**：为什么当前架构正在造成摩擦
- **解决方案（Solution）**：用平实的语言描述会改什么
- **收益（Benefits）**：用 locality 和 leverage 来解释，以及测试会如何改善
- **前/后示意图（Before / After diagram）**：并排、手绘，展示浅与加深
- **推荐强度（Recommendation strength）**：`Strong`、`Worth exploring`、`Speculative` 之一，渲染为徽章

报告以**最佳推荐（Top recommendation）** 一节结尾：你会先处理哪个候选，为什么。

**领域使用 GLOSSARY.md 的词汇，架构使用 `codebase-design` skill 的词汇。** 如果 `GLOSSARY.md` 定义了 "Order"，就说 "the Order intake module"，而不是 "the FooBarHandler"，也不是 "the Order service"。

**ADR 冲突**：如果一个候选与现有 ADR 矛盾，只有当摩擦真实到值得重新审视该 ADR 时才浮现它。在卡片里清楚标出（例如一条警告提示：_「与 ADR-0007 矛盾，但值得重新打开，因为……」_）。不要列出每个理论上被 ADR 禁止的重构。

完整的 HTML 脚手架、示意图模式和样式指南见 [HTML-REPORT.md](HTML-REPORT.md)。

先不要提议 interface。文件写好后，问用户：「这些里面你想探索哪一个？」

### 3. 追问循环

用户选中一个候选后，调用 Skill 工具两次，分别调用 "grilling" 和 "domain-modeling"。和他们一起走决策树：约束、依赖、加深后模块的形态、seam 后面是什么、哪些测试能活下来。

副作用在决策成型时就地发生：

- **用 `GLOSSARY.md` 里没有的概念给加深后的模块命名？** 把术语加进 `GLOSSARY.md`。文件不存在就按需创建。
- **在对话中打磨了一个模糊术语？** 当场更新 `GLOSSARY.md`。
- **用户以承重的理由拒绝了这个候选？** 提议一个 ADR，这样表述：_「要我把这个记录成 ADR，让未来的架构审查不再重复建议它吗？」_ 只有当未来的探索者确实需要这个理由来避免重复建议同一件事时才提议；跳过临时理由（「现在不值得」）和不言自明的理由。
- **想为加深后的模块探索替代 interface？** 调用 Skill 工具，参数为 "codebase-design"，使用它的 design-it-twice 并行子代理模式。
