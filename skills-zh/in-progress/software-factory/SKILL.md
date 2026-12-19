---
name: software-factory
description: "设计软件工厂的共享语言：它运行的任务以及它接入的服务。"
disable-model-invocation: true
---

一个**软件工厂（software factory）** 是一个代理系统，它把票据、PR 和时间表变成已合并的代码，部署在用户选择的远程基础设施上。这个 skill 是设计一个工厂的语言。讨论或白板一个工厂时，使用这些术语，且只用这些术语；当用户伸手去够*避免使用* 下的词时，点名规范术语。

## 任务与运行

**Task（任务）**：
工厂执行的一类工作，定义一次、运行多次：review、explore、implement、ratchet。一个 task 可以作用于一张票据、一个 PR，或整个代码库。
_避免使用_：job、workflow、action（作为 task 的名字）。CI 厂商的 workflow 文件和它的 job 是 task 接线的地方，不是 task 本身。

**Trigger（触发器）**：
启动一次运行的事件：票据 tracker 或 git host 的变化、编排器里的时钟，或另一次运行。

**Run（运行）**：
一个 task 在一个 runner 上的一次执行，从触发到结束，被当作黑盒。一次运行可以直接通过编排器里的逻辑、或通过改变票据 tracker 或 git host 来触发更多运行。运行从不等待人类：它结束，之后人类对票据 tracker 或 git host 的改动触发一次新的运行。
_避免使用_：session

**Runner（运行器）**：
一次运行执行所在的一次性机器。即使机器本身长寿，它上面没有任何东西能活过这次运行：一次运行对之前运行的唯一记忆是票据 tracker、git host 和编排器。
_避免使用_：server、host、box、compute、sandbox

## 服务

**Ticket tracker（票据跟踪器）**：
票据住的地方，也是工厂的人类界面：人类通过提交票据来安排工作，在票据评论里与代理对话，他们对票据的改动触发运行。
_避免使用_：issue tracker、ticket manager、project board

**Ticket source（票据来源）**：
工厂之外、在票据 tracker 里创建票据的任何东西：反馈按钮、监控器、错误跟踪器、收件箱。
_避免使用_：data source、trigger source、intake

**Git host（Git 主机）**：
分支、PR 和审查住的地方。
_避免使用_：code host、forge、repo

**Orchestrator（编排器）**：
接收触发器、在 runner 上启动运行，并记录哪些运行在排队、进行中或已完成的组件。
_避免使用_：dispatcher、scheduler、control plane

**Observability platform（可观测性平台）**：
runner 发送日志、trace 和状态的地方，让人类能看到每次运行内部发生了什么。可选：填在 runner 或 orchestrator 槽位里的产品往往自己就显示得够多。一次运行从不依据它做决定，直到有东西把它写进票据 tracker 或 git host。
_避免使用_：observability、logs、monitoring、dashboard

## 设计一个工厂

一个设计有两半：**服务（services）**，每个槽位填一个产品；以及**任务（tasks）**，它们的运行让工作在它们之间流动。

从用户的问题出发，而不是从工厂出发：未 triaged 的票据、等待自动审查的 PR、要迁移到的更严格的自动检查、没人看的 bug。当用户说出一个问题或不知道要建什么时，阅读 [EXAMPLE-TASKS.md](EXAMPLE-TASKS.md) 了解解决常见问题的任务。

### 从慢开始

每个触发器都是一个加速器。没有刹车的加速器会变成一台垃圾喷射机。有三种刹车：

- **自动化检查（Automated checks）**：每次运行都必须通过的确定性门（类型、lint、测试）。
- **自动化审查（Automated review）**：一次单独的运行，冷读 diff，对照代码库规范和票据（如果有）。
- **人类审查（Human review）**：人类在 PR 合并前阅读它；它捕获的东西变成新的自动化检查和更锋利的自动化审查。

一次只添加一个自动触发器，起初节流（每十个 bug 报告处理一个、时钟一天一次），每个 PR 都有人类审查。随着刹车赢得信任再打开节流，并把每个运行循环封顶在几次尝试后交给人类。

### 填满每个槽位

每个服务是一个槽位。一个产品可以填多个槽位，一台服务器可以托管多个服务。三个设计并排：

| 服务 | 全在 GitHub 上 | Linear 票据 | 自有 tracker |
| --- | --- | --- | --- |
| Ticket tracker | GitHub Issues | Linear | 自己的应用 |
| Ticket source | 反馈按钮 | 反馈按钮、监控器 | 反馈按钮、监控器 |
| Git host | GitHub | GitHub | GitHub |
| Orchestrator | GitHub Actions | 自己的服务器 + 数据库 | 自己的应用 |
| Runner | Actions runner | Actions、E2B、Daytona 或 VPS | 自己的应用，或 sandbox |
| Observability platform | 无：Actions 运行页面足够 | 一个 LLM trace 平台 | 自己的应用 |

当用户在为某个槽位选产品时，阅读该槽位的调研以获得方向，然后自己研究当前选项；每个调研按类型给选项分组，并列出决定该槽位的问题：

- [TICKET-TRACKERS.md](TICKET-TRACKERS.md)
- [GIT-HOSTS.md](GIT-HOSTS.md)
- [RUNNERS.md](RUNNERS.md)
- [OBSERVABILITY-PLATFORMS.md](OBSERVABILITY-PLATFORMS.md)

买服务，建任务：任务承载用户的设计，服务是通用的。优先选现成的票据 tracker：它稳健，人们已经认识它，外部用户也容易放进来。

### 对每个任务提问

对每个 task，回答：

1. 什么触发它？
2. 它做什么，它读写哪些服务？
3. 它接下来触发什么？
4. 人类在哪里重新进入？
5. 什么阻止两次运行做同样的工作？

对每个 ticket source，回答：什么阻止它把同一张票提交两次？

当一个设计的每个槽位都点名了一个产品（或者对于可观测性平台，刻意选择「无」），并且每个 task 和 ticket source 对每个问题都有答案时，设计就完成了。
