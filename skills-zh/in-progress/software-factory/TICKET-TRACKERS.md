# 票据跟踪器（Ticket trackers）

> 调研于 2026-10，不保证是最新的。用它获得方向，然后自己研究当前选项：产品、价格、限制和 beta 变化很快。

票据 tracker 是工厂的人类界面。下面每个类型都是一个起点：读它是什么以及工厂什么时候选它，然后对照[进一步调研](#进一步调研)中的问题检查示例。

## 类型

### 1. Git 主机内置 tracker

构建在 git host 里的 tracker，所以票据、分支和 PR 共享一个产品、一个权限模型和一个身份。工厂在小规模、团队已经住在 git host 上，或仓库公开时选它。这就是「全在 GitHub 上」设计：git host 的 CI 填编排器槽位，不需要胶水。标签是可靠的路由器，因为状态住在另一个 board 上。外部开发者提交到代码所在的地方；非开发者需要账号，所以反馈按钮通过 API 提交。自托管 git host 自带它们的 tracker。

- [GitHub Issues](https://docs.github.com/en/copilot/concepts/agents/about-third-party-agents)：默认；为 Copilot、Claude 和 Codex 提供 assign-to-agent。
- [GitLab Issues](https://about.gitlab.com/blog/how-to-use-a-work-item-created-trigger/)：从 work item 触发的 Duo Agent Platform 流程。
- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：自托管，兼容 Actions。

要验证：哪些 assign-to-agent 功能仍在预览、哪些套餐包含它们；原生代理是读后续评论还是只读指派时的票据（截至 2026-10，Copilot 只在指派时读）。

### 2. 代理原生开发 tracker

面向软件团队的独立 SaaS tracker，把代理当作一等指派人，带代理 API 和自己的编码代理。工厂在产品、支持或设计人员安排工作、团队已经住在那里，或想要精致的 triage 和规划视图时选它。「Linear 票据」设计。状态和 workflow 是一等的，所以「移到 Ready」是一个干净的触发器。代理作为人类委托的 app 用户出现，运行可以把进度流进票据。这里的原生代理是所有类型中最深的，所以一个也能部分填编排器和 runner 槽位。

- [Linear](https://linear.app/developers/agents)：最代理形状的 tracker。
- [Jira](https://support.atlassian.com/jira-software-cloud/docs/collaborate-on-work-items-with-ai-agents/)：状态触发的代理；适合已经用 Atlassian 的组织。
- [Shortcut](https://www.shortcut.com/help/integrations/using-ai-agents)：指派一个 story 或在评论里提到代理。
- [YouTrack](https://www.jetbrains.com/youtrack/)：workflow 即代码；可自托管。

要验证：代理 API 状态（截至 2026-10，Linear 的是开发者预览）；原生代理运行如何计量和定价；代理席位成本；代理 webhook 的确认截止时间；哪个套餐解锁面向客户的表单；自托管版的 end-of-life 日期。

### 3. 开源开发 tracker

可以跑在自己基础设施上的 Linear 风格 tracker，旁边有云版本。工厂在数据留在内部（气隙、受监管）或用户想读和修补 tracker 源码同时仍购买它时选它。按状态、标签和自定义属性路由与类型 2 很像；原生代理更年轻。

- [Plane](https://developers.plane.so/dev-tools/agents/overview)：类 Linear；每个 app 一个 bot 用户；代理在评论里回复。
- [Huly](https://github.com/hcengineering/huly-selfhost)：一体化工作区，带双向 GitHub 同步；运营起来栈很重。
- [OpenProject](https://www.openproject.org/)：成熟、经典的项目管理。

要验证：代理功能状态（截至 2026-10，Plane 的是 beta）；哪个版本带 guest 角色和 intake 表单；许可；自托管栈的运营成本。

### 4. 通用工作工具

工作管理或文档工具，其数据库或任务列表兼作 tracker。工厂在它服务一个已经住在里面的非工程团队，或票据主要是内容、运营或研究而不是代码时选它。表单是强项：任何有链接的人都能提交票据。路由是灵活的数据库属性，所以每个工厂发明自己的 schema。开发者上下文（diff、PR）在 git host 上一键之遥。仅 SaaS。

- [Notion](https://www.notion.com/help/custom-agents)：数据库即 tracker；代理在数据库变化时触发。
- [Asana](https://asana.com/product/ai/ai-teammates)：AI Teammates 接手指派的任务。
- [ClickUp](https://clickup.com/brain/cloud-agents)：Cloud Agents 在任务线程里返回 PR。
- [Trello](https://developer.atlassian.com/cloud/trello/guides/rest-api/webhooks/)：board 和 list；webhook 加 Butler 自动化。

要验证：webhook 延迟和粒度（截至 2026-10，Notion 批量内容更新，晚到一两分钟）；哪个套餐包含代理。

### 5. 仓库原生 tracker

票据作为文件存在仓库里（JSONL、Markdown），由代理通过 CLI 或 MCP server 编辑，像代码一样合并。工厂在一个开发者本地驱动代理、想把计划放在 git 里时选它，或作为运行在真实 tracker 旁边的工作记忆。对 git host 的推送是唯一的触发器，所以编排器对文件做 diff 找变化。身份是 git host 的。外部提交是提交或 PR，是所有类型中最弱的，所以当其他人开始提交票据时，工厂就毕业到 git host tracker。

- [Beads](https://github.com/steveyegge/beads)：带依赖跟踪的 JSONL，所以运行可以挑下一张未阻塞的票。
- [Backlog.md](https://github.com/MrLesk/Backlog.md)：Markdown 任务，带看板视图和 MCP server。

### 6. 自建（Build-your-own）

工厂自己的应用在自有数据库里持有票据，通常挨着编排器。「自有 tracker」设计。工厂在 tracker *就是* 产品（内部平台、面向客户的支持工厂）或没有现成模型适合时选它。触发器变成函数调用；下面问题里的每个特征都变成要写和维护的代码，这就是这个 skill 偏爱购买的原因。带 webhook 的 [Airtable](https://airtable.com/developers/web/api/webhooks-overview) base 是半成品的中间态。

## 进一步调研

对照这些问题检查每个候选。它们决定这个槽位：

- **触发器**：哪些票据变化（创建、打标签、状态移动、指派、评论、提及）发出编排器能变成运行的 webhook 或事件？多快、多细？
- **路由**：运行可以读哪些标签、状态或字段来知道自己的类型（explore、implement、rework）？
- **线程**：人类能在评论里回复代理吗，那个回复会触发下一次运行吗？
- **身份**：是否有 API 加 bot 身份，让运行以自己身份行动、人类能区分代理和同事？bot 要花席位吗？
- **原生代理**：票据能直接指派给代理吗？哪些代理、哪个套餐、怎么计量？它读什么：指派时的票据，还是整个线程？
- **外部提交**：ticket source 或客户如何创建票据：表单、邮件、聊天、API？哪个套餐解锁？
- **托管**：仅 SaaS，还是可自托管，在什么许可下？

答案住在一手来源里：API 和 webhook 参考（事件列表、payload、投递和重试规则）、代理或 app 开发者文档、定价页面和套餐对比表，以及 changelog 或发布说明。优先这些，胜过博客文章和对比网站。

最先过时：代理功能及其预览或 beta 状态、代理计量和信用价格、代理和表单的套餐门、速率限制，以及自托管版本的收购、关停和 end-of-life 日期。Webhook 事件列表和路由模型变化缓慢。

## 持久的坑

依赖每个之前先验证仍然成立：

- **GitHub 的 `GITHUB_TOKEN` 陷阱**：用默认 `GITHUB_TOKEN` 做的改动不触发新的 workflow 运行。一次运行通过给票据打标签或评论来触发下一次运行，要通过 GitHub App token 行动。
- **指派时上下文**：有些原生代理只在指派时读票据，所以后续上下文要放在 PR 上。
- **代理 webhook 期待快速确认**：编排器立刻确认，之后再启动运行。
- **通用工作工具里的批量 webhook** 到达得晚；需要及时运行的工厂在属性变化上触发，或选另一个类型。
