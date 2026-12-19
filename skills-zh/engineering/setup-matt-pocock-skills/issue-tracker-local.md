# Issue tracker：本地 Markdown

本仓库的 issue 和 spec 作为 markdown 文件住在 `.scratch/` 中。

## 约定

- 每个功能一个目录：`.scratch/<feature-slug>/`
- spec 是 `.scratch/<feature-slug>/spec.md`
- 实现 issue 每票一个文件，位于 `.scratch/<feature-slug>/issues/<NN>-<slug>.md`，从 `01` 开始编号，永远不要合成一个票据文件
- triage 状态记录在每个 issue 文件顶部附近的 `Status:` 行（角色字符串见 `triage-labels.md`）
- 评论和对话历史追加到文件底部 `## Comments` 标题下

## 当 skill 说「publish to the issue tracker」

在 `.scratch/<feature-slug>/` 下新建文件（必要时创建目录）。

## 当 skill 说「fetch the relevant ticket」

读取所引用路径的文件。用户通常会直接传入路径或 issue 编号。

## Wayfinding 操作

由 `/wayfinder` 使用。**地图（map）** 是一个文件，每张**子（child）**票据一个文件。

- **地图**：`.scratch/<effort>/map.md`（Notes / Decisions-so-far / Fog 正文）。
- **子票据**：`.scratch/<effort>/issues/NN-<slug>.md`，从 `01` 开始编号，正文里是问题。`Type:` 行记录票据类型（`research`/`prototype`/`grilling`/`task`）；`Status:` 行记录 `claimed`/`resolved`。
- **阻塞**：顶部附近的 `Blocked by: NN, NN` 行。当它列出的每个文件都是 `resolved` 时，票据解除阻塞。
- **前沿**：扫描 `.scratch/<effort>/issues/` 中未关闭、未阻塞且未认领的文件；编号最小者获胜。
- **认领**：在做任何工作之前设置 `Status: claimed` 并保存。
- **解决**：在 `## Answer` 标题下追加答案，设置 `Status: resolved`，然后在 `map.md` 的 `## Decisions so far` 标题下添加一个上下文指针（要点 + 链接）。
