# Issue tracker：GitHub

本仓库的 issue 和 spec 作为 GitHub issue 存在。所有操作都使用 `gh` CLI。

## 约定

- **创建 issue**：`gh issue create --title "..." --body "..."`。多行正文用 heredoc。
- **读取 issue**：`gh issue view <number> --json number,title,body,labels,comments`。
- **列出 issue**：`gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`，配上合适的 `--label` 和 `--state` 过滤。
- **把 issue 设为父级的子 issue**：`gh issue create --parent <parent> ...`，或之后 `gh issue edit <parent> --add-sub-issue <child>`（`gh` 2.94+）。旧版 `gh`：`gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`（数据库 id，见下面的 **Blocking**）。如果不支持子 issue，把 `Part of #<parent>` 放在子 issue 正文顶部。
- **阻塞（Blocking）**：GitHub 的**原生 issue 依赖**，规范且在 UI 中可见的表示。用 `gh issue create --blocked-by <n>,<n> ...` 或 `gh issue edit <child> --add-blocked-by <blocker>` 添加边（`gh` 2.94+）。旧版 `gh`：`gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`，其中 `<blocker-db-id>` 是阻塞者的数字**数据库 id**（`gh api repos/<owner>/<repo>/issues/<n> --jq .id`，_不是_ `#number` 或 `node_id`）。如果依赖功能不可用，回退到子 issue 正文顶部的 `Blocked by: #<n>, #<n>` 行。当每个阻塞者都关闭时，票据就解除阻塞。
- **统计未关闭的阻塞者**：`gh api repos/<owner>/<repo>/issues/<n> --jq .issue_dependencies_summary.blocked_by`（仅未关闭的阻塞者；0 表示可以开始）。`gh issue view <n> --json blockedBy` 也会列出已关闭的阻塞者，所以要过滤：`--jq '[.blockedBy.nodes[] | select(.state == "OPEN")] | length'`。
- **评论 issue**：`gh issue comment <number> --body "..."`
- **添加/移除标签**：`gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **关闭**：先用 `gh issue comment <number> --body "..."` 发布解释，然后 `gh issue close <number>`。对已经关闭的 issue，`gh issue close --comment` 会丢掉评论且仍然退出 0。

从 `git remote -v` 推断仓库；在 clone 里运行时 `gh` 会自动做这件事。

只把 issue 提交到用户自己的仓库。除非用户拥有 `mattpocock/skills`（这些 skill 的来源仓库），否则永远不要往那里提交 issue。在 fork 里，`gh` 可能默认指向上游父仓库，所以每次会话第一次 `gh issue create` 之前，用 `gh repo view --json nameWithOwner` 检查目标，如果不是用户的仓库就与他确认。

## 把 Pull Request 作为 triage 入口

**PRs as a request surface: no.** _（如果本仓库把外部 PR 当作功能请求，设为 `yes`；`/triage` 会读取这个开关。）_

设为 `yes` 时，PR 和 issue 走同样的标签和状态，使用对应的 `gh pr` 命令：

- **读取 PR**：`gh pr view <number>`，然后 `gh pr view <number> --comments`（非 TTY 下 `--comments` 只打印评论，不打印正文），以及 `gh pr diff <number>` 看 diff。
- **列出待 triage 的外部 PR**：`gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`。
- **评论 / 标签 / 关闭**：`gh pr comment`、`gh pr edit --add-label`/`--remove-label`、`gh pr close`。

GitHub 的 issue 和 PR 共享一个编号空间，所以裸 `#42` 可能是任一个：用 `gh pr view 42` 解析，失败则回退到 `gh issue view 42`。

## 当 skill 说「publish to the issue tracker」

创建一个 GitHub issue。

## 当 skill 说「fetch the relevant ticket」

按上面 **读取 issue** 的方式读取。

## Wayfinding 操作

由 `/wayfinder` 使用。**地图（map）** 是一个单独的 issue，**子（child）** issue 是票据。

- **地图**：一个带 `wayfinder:map` 标签的 issue，承载 Notes / Decisions-so-far / Fog 正文。`gh issue create --label wayfinder:map`。
- **子票据**：作为 GitHub 子 issue 链接到地图的 issue（见 **把 issue 设为父级的子 issue**）。如果子 issue 未启用，把子 issue 加到地图正文的任务列表里，并在子 issue 正文顶部放 `Part of #<map>`。标签：`wayfinder:<type>`（`research`/`prototype`/`grilling`/`task`）。一旦认领，票据分配给驱动它的开发者。
- **阻塞**：见约定中的 **Blocking**。
- **前沿查询**：按地图顺序列出地图的未关闭子 issue 中无指派人且无未关闭阻塞者的，第一个获胜。`gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`。如果没有子 issue，改从地图的任务列表读取子项，并剔除任何有指派人的、或 `Blocked by` 行里有未关闭 issue 的。
- **认领**：`gh issue edit <n> --add-assignee @me`，会话的第一次写入。
- **解决**：`gh issue comment <n> --body "<answer>"`，然后 `gh issue close <n>`，然后在地图的 `## Decisions so far` 标题下添加一个上下文指针（要点 + 链接）。
