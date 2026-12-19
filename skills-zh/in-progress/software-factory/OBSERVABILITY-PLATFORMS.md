# 可观测性平台（Observability platforms）

> 调研于 2026-10，不保证是最新的。用它获得方向，然后自己研究当前选项：产品、价格、限制和 beta 变化很快。

填可观测性平台槽位，或决定刻意选择「无」的方向指南。类型按**人类需要看到运行内部的什么** 来分：它的日志、它的代理 trace（每次模型调用和工具调用作为一个 span），或者那条 trace 与用户系统其余部分连接。自托管 vs SaaS 横切后三种类型。当一次运行应该依据平台所见采取行动时，把平台做成 ticket source：监控器提交票据，运行读取它。

## Runner 如何接入

每个类型通过五种钩子之一接收数据。填槽位时，把钩子和产品一起点名。

- **Harness OTel**：代理 harness 自己导出 OpenTelemetry。Claude Code 和 Claude Agent SDK 接受 `CLAUDE_CODE_ENABLE_TELEMETRY=1` 加 `OTEL_*` 变量，提示词和工具输出需要主动选择开启；Codex CLI 接受 `config.toml` 里的 `[otel]` 块。（[Claude Agent SDK](https://code.claude.com/docs/en/agent-sdk/observability)、[Claude Code](https://code.claude.com/docs/en/monitoring-usage)、[Codex config](https://developers.openai.com/codex/config-advanced)）
- **平台推送（Platform push）**：模型平台替你发送 trace，比如 Claude Managed Agents 发送到 Claude Console 中设置的 OTLP 目的地。（[Claude 文档](https://platform.claude.com/docs/en/manage-claude/opentelemetry/api)）
- **SDK 包装（SDK wrapper）**：runner 代码里的一次调用，例如 LangSmith 的 `configure_claude_agent_sdk()`。
- **钩子插件（Hook plugin）**：一个 Claude Code hook 在每次 Stop 时读取会话记录并发送，例如 Langfuse 的 Claude Code 插件。
- **网关（Gateway）**：runner 的模型 base URL 指向一个记录日志的代理。零 runner 代码，但它只看到模型调用：harness 内部的工具调用不可见。

OpenTelemetry 是共同的线：harness OTel 和平台推送落到任何 OTLP 后端。GenAI 语义约定（`invoke_agent`、`chat`、`execute_tool` span）仍在稳定中，所以预期 span 名称会漂移。（[OTel GenAI agent spans](https://opentelemetry.io/docs/specs/semconv/gen-ai/gen-ai-agent-spans)）

## 类型 1：无（runner 或 orchestrator 产品显示得够多）

**它是什么**：人类在 runner 或 orchestrator 已经显示运行的地方阅读每次运行：CI 运行页面、sandbox 仪表盘、作为运行产物保存的代理对话记录。没有要建的钩子，和 runner 一样自托管，并捆绑在它的成本里。

**工厂什么时候选它**：一天几次运行，一个人看着，问题是「它失败了吗，打印了什么？」大多数工厂从这里开始，当需要跨运行搜索、每次运行的 token 或成本汇总，或比 runner 保留更久的留存时，就长大了。

**起点**：[GitHub Actions 运行日志](https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization)、[E2B sandbox 日志和指标](https://e2b.dev/docs)、[Daytona sandbox telemetry](https://www.daytona.io/docs/en/observability/otel-collection/)、[OpenAI Agents SDK trace](https://openai.github.io/openai-agents-python/tracing/)。Sandbox 产品往往通过 OTLP 转发同样的数据，这是通往类型 2 的路径。

**验证**：每个 runner 产品的留存天数；有些 sandbox 保留得很少（截至 2026-10，Daytona 是 3 天）。

## 类型 2：LLM 和代理 trace 平台

**它是什么**：围绕代理 trace 构建的后端：每次运行是一棵模型调用和工具调用的树，带 token 成本、提示词和会话，通常上面还有 eval 和数据集。

**工厂什么时候选它**：人类跨许多运行问「代理为什么那样做」；一次 retro 运行或人类比较运行；token 花费需要按运行汇总。自托管一个开源的可以把对话记录留在内部。

**该类型的特征**：接受 harness OTel、SDK 包装或钩子插件，往往也接受平台推送。按量计费，而代理运行 span 很多（每次工具调用一个 span），所以按运行做预算，而不是按请求。

**起点**：[Langfuse](https://langfuse.com/pricing) 和 [Arize Phoenix](https://phoenix.arize.com)（开源、可自托管）、[LangSmith](https://www.langchain.com/pricing-langsmith)、[Braintrust](https://www.braintrust.dev/pricing)。

**验证**：免费层限制、计费单位（trace、span、unit 或 GB；Braintrust 在 2026-03 转成 GB）、哪个套餐解锁自托管，以及当前归属。

## 类型 3：通用 APM 和日志后端

**它是什么**：用户现有的可观测性栈（日志、指标、每个服务的分布式 trace），加上一个代理或 LLM 视图。

**工厂什么时候选它**：团队已经为它付钱；运行需要与应用的 trace 连接（Agent SDK 传播 `TRACEPARENT`，所以一次运行嵌套在调用方的 trace 里）；或者一个监控器 ticket source 已经从它读取。

**该类型的特征**：harness OTel 直接发到厂商的 OTLP 端点。按 GB、事件或主机定价，所以工厂的量在现有账单上是舍入误差，在新账单上是惊吓。

**起点**：[Datadog Agent Observability](https://www.datadoghq.com/product/llm-observability/)、[Grafana Cloud](https://grafana.com/pricing/)、[Honeycomb](https://www.honeycomb.io/pricing)、[SigNoz](https://signoz.io/pricing/)（开源）。

**验证**：代理视图是 GA 还是预览，哪些 harness 有配置指南，以及免费层容量。

## 类型 4：带请求日志的 LLM 网关

**它是什么**：runner 和模型提供方之间的代理，记录每个请求和响应，同时附带路由、密钥、预算和缓存。

**工厂什么时候选它**：用户想要按运行的花费上限，或为许多 runner 准备一个密钥库，而日志随之而来；或者 harness 自己没有导出。它只看到模型调用，所以搭配类型 2 或 3 来看工具调用。

**起点**：[LiteLLM Proxy](https://docs.litellm.ai/docs/proxy/logging)（开源，把日志转发到 Langfuse 或 OTel）、[Portkey](https://portkey.ai/pricing)。

**验证**：SaaS 的按请求定价，以及产品是否仍在积极开发（截至 2026-10，Helicone 被收购后进入维护模式）。

## 进一步调研

对照决定这个槽位的问题检查每个候选：

1. **runner 或 orchestrator 已经显示得够多吗？** 比较人类需要的（跨运行搜索、按运行成本、留存）与运行页面或 sandbox 仪表盘给的。这里答「是」意味着刻意选择「无」。
2. **代理 harness 如何导出 trace？** 找出 harness 支持五种钩子中的哪些，然后产品接受哪些。确认工具调用以 span 到达，以及提示词和工具输出是否需要主动开启。
3. **能自托管吗？** 许可、哪个套餐允许，以及它跑在什么上。当对话记录必须留在内部时是决定性的。
4. **成本形状是什么？** 计费单位、免费层，以及给定每次工具调用一个 span 的每次运行估算，乘以每天运行数。
5. **留存多久？** 每个套餐保留的天数，对照运行出错时人类回看的范围。

**答案住在哪里**：厂商的定价页面（单位、套餐、留存）；厂商针对具体 harness 的集成文档；harness 自己的监控文档（导出什么、哪些 flag 是 beta）；OpenTelemetry GenAI 语义约定；产品的仓库（许可和发布活动）；厂商的 changelog 或博客（归属变化）。

**过时最快的东西**：免费层限制和价格；beta 和预览 flag（Claude Code trace 导出、Console 平台推送、厂商代理视图）；归属和维护状态；计费单位；留存天数；GenAI span 名称。
