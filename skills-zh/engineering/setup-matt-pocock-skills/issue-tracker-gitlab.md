# Issue tracker：GitLab

本仓库的 issue 和 spec 作为 GitLab issue 存在。所有操作都使用 [`glab`](https://gitlab.com/gitlab-org/cli) CLI。

## 约定

- **创建 issue**：`glab issue create --title "..." --description "..."`。多行描述用 heredoc。传 `--description -` 会打开编辑器。
- **读取 issue**：`glab issue view <number> --comments`。用 `-F json` 得到机器可读输出。
- **列出 issue**：`glab issue list -O json`，配上合适的 `--label` 过滤。
- **评论 issue**：`glab issue note <number> --message "..."`。GitLab 把评论叫做 "note"。
- **添加/移除标签**：`glab issue update <number> --label "..."` / `--unlabel "..."`。多个标签可以逗号分隔，也可以重复这个 flag。
- **关闭**：`glab issue close <number>`。`glab issue close` 不接受关闭评论，所以先用 `glab issue note <number> --message "..."` 发布解释，然后关闭。
- **合并请求（Merge requests）**：GitLab 把 PR 叫做 "merge request"。使用 `glab mr create`、`glab mr view`、`glab mr note create` 等，形状与 `gh pr ...` 相同，用 `mr` 替代 `pr`，用 `note create --message` 替代 `comment --body`。

从 `git remote -v` 推断仓库；在 clone 里运行时 `glab` 会自动做这件事。

## 把 Merge Request 作为 triage 入口

**MRs as a request surface: no.** _（如果本仓库把外部 merge request 当作功能请求，设为 `yes`；`/triage` 会读取这个开关。）_

设为 `yes` 时，MR 和 issue 走同样的标签和状态，使用对应的 `glab mr` 命令：

- **读取 MR**：`glab mr view <number> --comments`，以及 `glab mr diff <number>` 看 diff。
- **列出待 triage 的外部 MR**：`glab mr list -O json`，然后只保留作者不是项目成员/所有者的 MR（贡献者的 MR，而不是维护者进行中的工作）。
- **评论 / 标签 / 关闭**：`glab mr note create`、`glab mr update --label`/`--unlabel`、`glab mr close`。

与 GitHub 不同，GitLab 的 issue 和 MR 分开编号，所以一旦知道维护者指哪个表面，`#42` 就没有歧义。

## 当 skill 说「publish to the issue tracker」

创建一个 GitLab issue。

## 当 skill 说「fetch the relevant ticket」

运行 `glab issue view <number> --comments`。

## Wayfinding 操作

由 `/wayfinder` 使用。**地图（map）** 是一个单独的 issue，**子（child）** issue 是票据。

- **地图**：一个带 `wayfinder:map` 标签的 issue，承载 Notes / Decisions-so-far / Fog 正文。`glab issue create --label wayfinder:map`。（在支持原生 epic 的 GitLab 套餐上，也可以由一个 epic 承载地图；带标签的 issue 在哪里都能用。）
- **子票据**：描述顶部带 `Part of #<map>` 的 issue，链接到地图（`glab issue create --linked-issues <map> --link-type relates_to`），标签为 `wayfinder:<type>`（`research`/`prototype`/`grilling`/`task`）。一旦认领，票据分配给驱动它的开发者。
- **阻塞**：GitLab 的**原生阻塞链接**，规范且在 UI 中可见的表示。用 `/blocked_by #<n>` quick action 添加，以 note 形式发布（`glab issue note <child> --message "/blocked_by #<blocker>"`）。原生阻塞链接是 Premium/Ultimate 功能；在免费套餐（或不可用处）回退到描述顶部的 `Blocked by: #<n>, #<n>` 行。当每个阻塞者都关闭时，票据解除阻塞。
- **前沿查询**：用 `glab api projects/:id/issues/<map>/links` 列出地图的子项，保留带 `wayfinder:<type>` 标签的未关闭 issue；剔除任何有未关闭阻塞者的：指向未关闭 issue 的原生 `blocked_by` 链接（`glab api projects/:id/issues/<child-iid>/links`）、`Blocked by` 行里的未关闭 issue，或有指派人的；地图顺序第一个获胜。
- **认领**：`glab issue update <n> --assignee @me`，会话的第一次写入。
- **解决**：`glab issue note <n> --message "<answer>"`，然后 `glab issue close <n>`，然后在地图的 `## Decisions so far` 标题下添加一个上下文指针（要点 + 链接）。
