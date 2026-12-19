---
name: perfect-docs
description: "一个库文档站点的目标状态：quick start、Learn、Guides 和 Reference，每个事实只有一个家，概念按学习图顺序教授，每个代码示例都对照源码检查，每个导出都被覆盖，严格的交叉链接，每个移动过的 URL 都有重定向。当编写、重构或审计文档站点，决定一段文档该放哪里，或添加让文档与代码保持一致的检查时使用。"
---

# Perfect Docs

对照这个目标衡量一个文档站点：每个差距都是一条发现，每个改动都把站点向它推近。这个目标对任何语言、任何文档工具都成立。下面每个**自动化检查（automated check）** 说明它必须保证什么；工具由项目选。

## 词汇

精确使用这些词，每个只有一个含义。

- **Learn**：读者第一次穿越这个库的旅程。它说出库解决的问题，然后按**学习图（learning-graph）** 顺序教授每个**概念（concept）**。
- **Quick start**：从安装到可运行代码的最短路径，针对一种**使用模式（mode）**。
- **Mode**：使用库的一种不同方式，例如一个 CLI 和一个库 API，或多种框架中的某一种。
- **Guide**：一个任务，标题按开发者搜索它的方式来起。
- **Reference**：每个公共导出一个**条目（entry）**，手工编写。
- **Concept（概念）**：读者使用这个库必须持有的一个想法。它的**家（home）** 是 Learn 中的一个标题。
- **Learning graph（学习图）**：概念作为节点，当 B 只有在 A 之后才讲得通时，从 A 到 B 有一条边。它没有环。
- **Forward mention（前向提及）**：在阅读顺序中，一个概念在其家之前被提到。它是学习图中的一个环。
- **Home（家）**：一个事实居住的唯一地方。其他每个地方都链接到它。
- **Entry（条目）**：Reference 中针对一个导出的标题。它的锚点是导出的名字。
- **Aside（旁白）**：Learn 中一个可折叠的块，装着初次阅读者可以跳过的深度内容。
- **Fold（折叠）**：代码示例中被隐藏、直到读者展开才显示的行。

当「主题」或「想法」可能浮现在脑海时，说**概念（concept）**；当「API 文档」可能浮现时，说**条目（entry）**。

## 各节

站点有三个节，每个拥有一类事实：

| 节 | 拥有 | 链接到 |
| --- | --- | --- |
| Learn | 每个概念是什么、为什么存在、学习的顺序 | 每次提到导出时链接到 Reference |
| Guides | 一个任务的步骤和选择 | 概念链接到 Learn，导出链接到 Reference |
| Reference | 每个导出做什么 | 链接到 Learn，指向它背后的概念 |

一个事实恰好住在一个家里。其他每个需要它的页面都链接过去，最多带一行注释。这样行为的改动就是一处编辑，站点不可能自相矛盾。

每个站点为每种使用模式都有一个 quick start，在导航中排第一，位于 Learn 之前。quick start 采取 Guide 的形状（见 [`guides.md`](guides.md)）：它以可运行、已检查的代码结尾，不教任何概念，所以每个概念都链接到它在 Learn 中的家，每个导出都链接到它的条目。

quick start、Learn 和 Reference 是完整的：每种模式都有一个 quick start，每个概念在 Learn 中都有一个家，每个公共导出在 Reference 中都有一个条目。Guides 是额外的，从不需要来凑完整性。

## 主题文件

当工作触及某个领域时，阅读对应的主题文件。

- [`learn.md`](learn.md)：把学习图变成阅读顺序、广度与深度、问题优先的弧线、旁白。
- [`guides.md`](guides.md)：选择 Guide 主题以及 Guide 的形状。
- [`reference.md`](reference.md)：条目的形状，以及覆盖检查。
- [`examples.md`](examples.md)：简洁的示例、折叠，以及示例检查。
- [`links.md`](links.md)：交叉链接规则、链接检查、URL 列表与重定向。
- [`style.md`](style.md)：散文风格、术语表词汇，以及风格审查。

## 自动化检查

每个都在 CI 中运行，违规就让构建失败。

1. **示例（Examples）**：每个代码块都由项目的编译器或类型检查器对照当前源码检查。见 [`examples.md`](examples.md)。
2. **覆盖（Coverage）**：每个公共导出一个条目，每个条目点名一个公共导出。见 [`reference.md`](reference.md)。
3. **交叉链接（Cross-links）**：Learn 和 Guides 中每次提到导出都链接到它的条目，每个条目都链接到 Learn。见 [`links.md`](links.md)。
4. **链接（Links）**：每个内部链接和锚点都能解析。见 [`links.md`](links.md)。
5. **重定向（Redirects）**：每个离开 URL 列表的页面或锚点都有重定向或别名。见 [`links.md`](links.md)。

任何检查都判断不了的东西（阅读顺序、每节开头的问题、散文本身）是 [`style.md`](style.md) 中**风格审查（style review）** 的工作。
