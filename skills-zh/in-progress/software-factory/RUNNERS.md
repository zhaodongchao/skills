# Runner

> 调研于 2026-10，不保证是最新的。用它获得方向，然后自己研究当前选项：产品、价格、限制和 beta 变化很快。

Runner 是**一次性的（disposable）**：每次运行从一台新机器开始，什么都不留下。五种类型填这个槽位。它们主要区别在于谁拥有代理循环、谁拥有机器：

| 类型 | 代理循环 | 机器 | 还填什么 |
| --- | --- | --- | --- |
| CI runner | 你的，在 CI job 内 | CI 厂商的，或你的 | orchestrator、可观测性平台 |
| MicroVM API | 你的，在 orchestrator 或 runner 上 | 提供方的 | 无 |
| 捆绑式代理平台 | 厂商的 | 厂商的 | 部分 orchestrator、可观测性平台 |
| 自带 worker（Bring-your-own worker） | 厂商的 | 你的 | 部分 orchestrator、可观测性平台 |
| 自有 VPS 或容器 | 你的 | 你的 | 无 |

Runner 选择是按运行做的：审查运行用便宜的 CI runner、实现者运行用 microVM 是正常的设计。

## CI runner

每个 CI job 一个全新 VM 或 pod，由 git host 自己的 workflow 引擎启动；代理 CLI 是 job 里的一个步骤。编排器用 workflow 触发器（issue、PR、时间表、手动派发）启动运行，并发组让两个运行避开同一张票。托管 runner 按构造就是一次性的；自托管 runner 通过临时模式达到这一点：每个 job 一个 pod，结束后删除。成本按分钟。

**什么时候选它**：git host 是 GitHub 或 GitLab，且每个触发器都是 git host 事件或时钟：workflow 文件是编排器，运行页面是可观测性平台，所以一个产品填三个槽位。

起点：
- [GitHub Actions](https://docs.github.com/en/actions/reference/limits)：全 GitHub 工厂的默认；[定价](https://docs.github.com/en/billing/reference/actions-runner-pricing)。
- [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions)：Claude Code 作为 workflow 步骤。
- [GitLab 托管 runner](https://docs.gitlab.com/ci/runners/hosted_runners/linux/)：每个 job 一个临时 VM。
- [Actions Runner Controller](https://docs.github.com/en/actions/concepts/runners/actions-runner-controller)：自托管，用户 Kubernetes 上每个 job 一个临时 pod。

## MicroVM API

一次 SDK 调用在约一秒内创建一个隔离的 microVM（厂商说「sandbox」）；编排器把命令 exec 进去，或在里面启动代理 CLI。成本按 vCPU 和 RAM 的秒数。编排器每次运行创建一个，结束时杀掉，并设置超时作为兜底。提供方也卖持久化（暂停/恢复、快照、磁盘）；工厂把它当缓存用，运行之间的记忆留在票据 tracker、git host 和编排器里。

**什么时候选它**：工厂有自己的编排器（服务器、队列），想要许多短命、并行的运行且不想管机器。比较最大运行时长、并发上限，以及等待模型的时间是否计费：截至 2026-10，Vercel 只对活跃 CPU 计费，所以模型等待时间在那里几乎免费。

起点：[E2B](https://e2b.dev/pricing)、[Daytona](https://www.daytona.io/pricing)、[Modal Sandboxes](https://modal.com/docs/guide/sandboxes)、[Vercel Sandbox](https://vercel.com/docs/vercel-sandbox/pricing)。

## 捆绑式代理平台

托管的编码代理，runner 包含在内：厂商每次运行开一个全新 VM 或容器，在那里运行自己的代理循环，并推送一个分支或 PR。只有分支存活。运行从 git host 或票据 tracker 里的 @-mention 或指派、聊天消息、时间表或 HTTP 调用开始，所以平台填了编排器的大部分；它的对话记录视图填了可观测性平台。成本折进席位或订阅，或按运行计费。

**什么时候选它**：用户想要最少的活动部件，并且满意那个厂商的代理。确认它的触发器覆盖用户的票据 tracker。

起点：
- [Claude Code cloud](https://code.claude.com/docs/en/claude-code-on-the-web)，带[定时任务](https://code.claude.com/docs/en/routines)用于 cron、API 和 GitHub 事件触发。
- [Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/overview)：API 优先；针对一个环境创建运行并流式接收事件。
- [Codex cloud](https://developers.openai.com/codex/cloud)：每个任务一个容器。
- [Copilot coding agent](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent)：把 issue 指派给 Copilot；它的 runner 是 GitHub Actions runner。

## 自带 worker（Bring-your-own worker）

捆绑平台保留它的代理循环和运行队列，但工具调用在用户托管的 worker 上执行。Worker 出站轮询厂商，认领一个运行，执行它，然后退出：与自托管 CI runner 相同的形状。一次性是用户的工作：在 Kubernetes 或 microVM API 下运行 worker，让每次运行得到全新磁盘。成本是厂商的席位或用量加上用户的机器。

**什么时候选它**：用户想要捆绑代理，但运行必须到达私有网络、把数据留在用户的机器上，或使用自定义硬件。

起点：[Claude Code 自托管环境](https://code.claude.com/docs/en/self-hosted-environments)、[Cursor 自托管池](https://cursor.com/docs/cloud-agent/self-hosted-pool)、[ARC 上的 Copilot coding agent](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/customize-the-agent-environment)。

## 自有 VPS 或容器

用户租用或运行的机器，每次运行一个全新容器（或机器）：机器可能活几个月，容器只活一次运行。最大运行时长是编排器设置的任何截止时间。一次性来自 `docker run --rm`、带 `ttlSecondsAfterFinished: 0` 的 Kubernetes Job，或结束时销毁的机器；每个缓存在下次运行视为可选的路径上。成本是月度固定，或运行时按秒。

**什么时候选它**：运行长、稳定或重，每小时成本占主导，或服务器已经托管编排器。

起点：[Fly Machines](https://docs.fly.io/machines/overview)（[定价](https://docs.fly.io/about/pricing)）、[Hetzner Cloud](https://www.hetzner.com/cloud/) 加 Docker、[Kubernetes Jobs](https://kubernetes.io/docs/concepts/workloads/controllers/job/)。

## 进一步调研

### 决定槽位的问题

拿着工厂的运行情况，对照这些问题检查每个候选：

1. **编排器如何启动一个运行？** 一个 workflow 触发器、一次 SDK 调用、一个 @-mention、一次 HTTP 调用，或一个由 worker 认领的厂商队列。这是否契合设计已经点名的编排器？
2. **最大运行时长和并发上限是什么？** 找出每个套餐层的默认超时和上限，以及到上限时发生什么。把它们对照设计的最长运行和最忙突发。
3. **成本形状是什么？** 按分钟、按 vCPU 和 RAM 的秒数、仅活跃 CPU、按运行、按席位，还是月度固定。等待模型的时间计费吗？模型 token 在价格里还是额外算？
4. **一次性如何实现？** 默认全新、临时 flag，还是编排器自己的拆除。存在哪些持久化功能，设计能否把它们限制在缓存？
5. **一次运行能触达什么？** 私有网络访问、出站防火墙或 allowlist、secret 如何到达 runner，以及还有谁能读取它们。
6. **它还填哪些槽位？** 把它读取的触发器计为编排器覆盖，把它的运行页面或对话记录计为可观测性平台覆盖。

### 答案住在哪里

- 厂商的**限制或配额页面**和**定价页面**，优先于落地页。
- create 调用的 **SDK 或 API 参考**：它的超时、生命周期和网络参数。
- 关于防火墙、allowlist 和 secret 处理的**安全或网络文档**。
- **changelog 或发布说明**：beta、预览和 GA 状态，以及套餐门（Team、Enterprise）。
- 对于 CI runner，git host 的**计费文档**。

### 过时最快的东西

- **价格和免费额度。** 截至 2026-10，GitHub 已宣布对自托管 runner 收取按分钟费用，然后又推迟了。
- **beta、预览和早期访问状态**，以及哪些套餐解锁功能。截至 2026-10，Claude Managed Agents 和 Claude Code 自托管环境都在 beta。
- 每个套餐层的**默认超时和最大运行时长**。
- 捆绑平台的**触发器集成**：哪些票据 tracker 和聊天工具能启动运行。
- **启动时间**，那是厂商的说法；如果重要就自己测。

上面的类型特征（谁拥有循环、谁拥有机器、填哪些槽位）变化缓慢；相信它们胜过这里的任何数字。
