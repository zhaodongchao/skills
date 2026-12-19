---
name: claude-handoff
description: "把当前对话交接给一个全新的后台代理，让它立刻接手工作。"
argument-hint: "下一个会话用来做什么？"
disable-model-invocation: true
---

写一份当前对话的交接摘要，让一个全新的代理能够继续工作。保存到用户操作系统的临时目录，然后启动一个以它为提示词的后台代理：`claude --bg --name "<descriptive name>" -- "$(cat <summary file>)"`。传文件可以避免 shell 执行反引号或展开摘要中的 `$`。它在当前工作目录启动并立即返回；用户用 `claude agents` 管理它。

始终传 `-n`/`--name` 并带一个描述性的名字（例如 `--name "Fix login bug"`）；它设置任务列表、会话选择器和终端标题中显示的名称。

摘要里包含一个「建议的 skills」一节，点名下一个代理应该调用 Skill 工具调用哪些 skill。

不要重复其他产物中已经捕获的内容（spec、计划、ADR、issue、提交、diff）。改用路径或 URL 引用它们。

脱敏任何敏感信息，例如 API key、密码或可识别个人身份的信息，因为摘要会成为代理的提示词。

如果用户传了参数，把它们当作对下一个会话重点的描述，并据此调整摘要。
