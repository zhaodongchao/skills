# In Progress（进行中）

Beta。这些 skills 故意公开：试试它们，然后告诉我哪里坏了。它们在毕业到稳定 bucket 之前被排除在插件和顶层 README 之外，没有文档页面，并且可能无预警地改变或消失。

插件不会提供这些。直接安装其中一个：

```bash
npx skills@latest add mattpocock/skills --skill=<name>
```

- **[loop-me](./loop-me/SKILL.md)**：跨多个会话追问你自己，把工作流打磨成可实现的 spec，把当前目录当作有状态的工作区。用户调用。
- **[writing-beats](./writing-beats/SKILL.md)**：把一篇文章塑造成由节拍（beats）组成的旅程，选择你自己的冒险风格。选一个起始节拍，只写那个节拍，然后转向下一个，直到文章到达自然的结尾。
- **[writing-fragments](./writing-fragments/SKILL.md)**：追问会话，从你身上挖掘片段（异质的写作碎块）并把它们追加到单个文档，作为未来文章的原始材料。
- **[writing-shape](./writing-shape/SKILL.md)**：拿一份装着原始材料的 markdown 文件，一段一段地塑造成文章，在每一步争论格式选择。
- **[claude-handoff](./claude-handoff/SKILL.md)**：把当前对话交接给一个全新的后台代理，通过 `claude --bg` 用交接摘要播种，让它立刻接手工作。用户调用。
- **[setup-ts-deep-modules](./setup-ts-deep-modules/SKILL.md)**：把 dependency-cruiser 接入 TypeScript 仓库，让每个 package 都是深模块：implementation 藏在子文件夹里，只能通过入口点文件触达，测试也通过入口点使用它。用户调用。
- **[software-factory](./software-factory/SKILL.md)**：设计软件工厂的共享语言：它运行的任务以及它接入的服务。与追问会话一起调用。用户调用。
- **[ea](./ea/SKILL.md)**：你的行政助理：把任何事交给它，它记住学到的东西，你永远不用管理它的上下文。用户调用。
- **[perfect-docs](./perfect-docs/SKILL.md)**：一个库文档站点的目标状态：quick start、Learn、Guides 和 Reference，每个事实只有一个家，概念按学习图顺序教授，每个代码示例都对照源码检查，每个导出都被覆盖，严格的交叉链接，每个移动过的 URL 都有重定向。
