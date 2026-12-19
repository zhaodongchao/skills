# Git 主机（Git hosts）

> 调研于 2026-10，不保证是最新的。用它获得方向，然后自己研究当前选项：产品、价格、限制和 beta 变化很快。

## 类型

### 一体化平台

与票据 tracker 捆绑的 git host、充当编排器的 CI 系统，以及托管 runner，全部共享一个事件流和一个权限模型。一个产品填 git host、ticket tracker、orchestrator 和 runner，它的 CI 运行页面往往也覆盖可观测性平台。每个 PR、审查、标签和检查事件既是 webhook 也是原生触发器，所以这个类型拥有最丰富的触发器目录。

**什么时候选它**：工厂从小开始、代码已经住在那里，或用户想要一张账单和一个登录。这就是 [SKILL.md](SKILL.md) 中的「全在 GitHub 上」设计。厂商也自带代理，它们要么与用户的运行竞争，要么作为其中一个接入。

- [GitHub](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)：默认选项；Issues、Actions、Apps 和最大的集成生态。
- [GitLab](https://about.gitlab.com/pricing/)：issue、merge request、CI/CD 和 runner 在一个产品里，SaaS 或自托管。

### 套件型 git 主机

作为更大套件的一个模块出售的 git host，票据 tracker 是兄弟产品（Jira、Azure Boards），通过链接和 webhook 连接。Tracker 事件从第二个流到达，所以编排器要连接两个事件源。

**什么时候选它**：组织已经运行这套套件，而且人类住在 Jira 或 Azure Boards 里。工厂继承那个 tracker 作为它的人类界面。

- [Bitbucket Cloud](https://support.atlassian.com/bitbucket-cloud/docs/api-request-limits/)：Atlassian 的 git host，搭配 Jira 和 Bitbucket Pipelines。
- [Azure DevOps (Azure Repos)](https://learn.microsoft.com/en-us/azure/devops/integrate/concepts/rate-limits)：Repos、Boards、Pipelines 和 Entra 身份在一个组织里，所以它填满全部四个槽位。
- [AWS CodeCommit](https://aws.amazon.com/blogs/devops/aws-codecommit-returns-to-general-availability/)：裸 git host 加 IAM 身份；搭配外部 tracker 和 CI。

### 自托管 git 主机

用户在自有基础设施上运行的 git host，常常与编排器和 runner 在同一网络上。运营者设定速率限制，所以天花板是硬件。用户为它填的每个槽位拥有升级、备份和正常运行时间。

**什么时候选它**：代码必须留在本地或气隙环境、用户想要零按席位成本，或 SaaS API 预算卡住繁忙的工厂。Forgejo 和 Gitea 适合小团队，捆绑 issue 加 GitHub-Actions 兼容的 CI；GitLab 自托管和 GitHub Enterprise Server 适合组织，并保留它们的 Apps 和服务账号。

- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：社区治理、轻量，带 Forgejo Actions。
- [Gitea](https://about.gitea.com/)：轻量，带 Gitea Actions；也出售托管版。
- [GitLab 自托管](https://about.gitlab.com/install/) 和 [GitHub Enterprise Server](https://docs.github.com/en/enterprise-server@latest)：完整平台跑在用户自己的基础设施上。

### 审查优先和去中心化 git 主机

审查模型偏离分支加 PR 形状的 git 主机：带投票标签的按提交 patchset，或在用户运行的节点之间联邦的仓库。大多数工厂工具假定 PR，所以预期要建更多胶水。在 Gerrit 里，一个自动检查运行以 bot 账号投 `Verified`，人类投 `Code-Review`。

**什么时候选它**：用户的团队已经这样审查，或更看重联邦而不是生态。

- [Gerrit](https://www.gerritcodereview.com/)：带标签投票的 patchset 审查；Android 和 Chromium 的模式。
- [Tangled](https://blog.tangled.org/ci/)：基于 AT Protocol 的 git 托管，带堆叠 PR 和自己的 CI runner。

### 代理原生 git 主机

围绕代理作为主要作者构建的新 git 主机：高提交吞吐、用服务端读取代替 clone、按代理归属。整个类型还很早（截至 2026-10），所以门和速率限制可能未公开：问厂商。

**什么时候选它**：工厂针对一个大型仓库运行许多并发运行，clone 时间或 API 限制占主导。在一个仓库的镜像上试点一个，把 GitHub 保留为回退。

- [Cursor Origin](https://cursor.com/origin)：来自 Graphite 团队，带 GitHub 同步和签名的 PR、审查和推送 webhook。
- [GitLab next-gen SCM](https://about.gitlab.com/blog/gitlab-next-gen-scm/)：重建的 GitLab 后端，带免 clone 的代理 API。

### 运行用的 git 存储

无头、API 优先的 git 仓库，成千上万地创建：分支、提交和 diff，没有 PR、审查或门。它们填半个槽位，每次运行铸造短命的按仓库 token。

**什么时候选它**：运行需要便宜的按运行草稿仓库或 fork（每张票一个 fork、代理的工作状态），而 PR 仍然落在上面某个完整类型的 git host 上。

- [Cloudflare Artifacts](https://www.cloudflare.com/product/artifacts/)：Workers 上的 git 兼容存储；每个任务 fork 一个基线。
- [Pierre code.storage](https://code.storage/docs)：白标 git API，带临时分支。

## 进一步调研

对照这些问题检查每个候选：

1. **触发器**：哪些事件（PR 打开、推送、提交审查、添加标签、检查完成）作为 webhook 到达编排器，投递是否签名？
2. **身份**：一次运行能否以专用 bot 或 app 身份行动？这让运行可归属，让一个自动审查运行能批准另一个身份编写的 PR，也决定一次运行自己的推送是否触发下一次运行。
3. **门**：必需检查、必需批准和分支保护在用户的套餐和仓库可见性下是否可用，bot 能否坐在绕过列表里？
4. **速率限制**：每个 runner 上的每次运行共享多少 API 预算，按什么单位（installation、token、user、workspace），如何扩展？
5. **填了哪些槽位**：同一个产品覆盖 ticket tracker、orchestrator、runner 和可观测性平台中的哪些？

在一手来源里找答案：REST API 和 webhook 参考、速率限制页面、定价和套餐对比页面、访问 token 或 app 文档，以及 changelog 或发布说明。

过时最快的东西：beta 和预览状态（整个代理原生和 git 存储类型）、速率限制数字、哪个套餐解锁门，以及收购、关停和重开之后的可用性。例如截至 2026-10，AWS CodeCommit 已重新对新客户开放，Bitbucket Data Center 只作为与 Cloud 的混合许可出售。

## 持久的坑

在设计依赖它们之前，验证每个仍然成立。

- **GitHub 的 `GITHUB_TOKEN` 会终结链。** 由内置 Actions token 导致的事件不会启动新的 workflow 运行（除了 `workflow_dispatch` 和 `repository_dispatch`），所以用它推送的运行会悄悄停掉下一次运行。从第一天起就给运行一个 GitHub App 身份。
- **门往往在付费套餐后面。** 截至 2026-10，私有仓库上的 GitHub rulesets 需要 Pro、Team 或 Enterprise，GitLab 批准规则需要 Premium，强制执行的 Bitbucket 合并检查需要 Premium。
- **速率限制按身份计，bot 的类型会改变它们。** 截至 2026-10，GitHub App installation 每小时 5,000 次请求，而 `GITHUB_TOKEN` 是 1,000 次；Bitbucket 用户 token 保持基础速率，而 access token 会扩展；Azure DevOps 按访问级别提高 bot 的预算。
- **套件型 tracker 意味着两个事件流。** 编排器自己连接 git host 和票据 tracker 的事件。
