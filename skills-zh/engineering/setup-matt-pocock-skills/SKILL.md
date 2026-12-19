---
name: setup-matt-pocock-skills
description: "为本仓库配置工程类 skills：设置 issue tracker、triage 标签词汇表和领域文档布局。在第一次使用其他工程 skill 之前运行一次。"
disable-model-invocation: true
---

# Setup Matt Pocock's Skills

搭建工程类 skills 所假设的每仓库配置：

- **Issue tracker**：issue 住在哪里（默认 GitHub；本地 markdown 也开箱支持）
- **Triage 标签**：五个规范 triage 角色所使用的字符串
- **领域文档**：`GLOSSARY.md` 和 ADR 住在哪里，以及读取它们的消费规则

这是一个提示驱动的 skill，不是确定性脚本。先探索，呈现你发现的东西，与用户确认，然后写入。

## 流程

### 1. 探索

查看当前仓库，了解它的初始状态。读已有的一切；不要假设：

- `git remote -v` 和 `.git/config`：这是 GitHub 仓库吗？是哪一个？
- 仓库根目录的 `AGENTS.md` 和 `CLAUDE.md`：存在哪一个？其中是否已经有 `## Agent skills` 一节？
- 仓库根目录的 `GLOSSARY.md` 和 `GLOSSARY-MAP.md`，以及旧的 `CONTEXT.md` / `CONTEXT-MAP.md`。如果存在旧文件且它是领域术语表（而不是比如 `CLAUDE.md` 链接到的代理上下文文件），提议用 `git mv` 把它改名为对应的 `GLOSSARY` 名称，并在 `docs/agents/domain.md` 中改写这些名字。
- `docs/adr/` 以及任何 `src/*/docs/adr/` 目录
- `docs/agents/`：这个 skill 之前的输出是否已经存在？
- `.scratch/`：本地 markdown issue tracker 约定已经在使用的迹象
- `triage` skill 是否已安装？（旁边有这个 skill 的一个 `triage` 文件夹，或你可用 skills 中有 `triage`。）这决定 Section B 是否运行。
- [Bounded contexts（限界上下文）](https://martinfowler.com/bliki/BoundedContext.html)，DDD 意义上的。几乎每个仓库都只有一个。

### 2. 呈现发现并提问

总结已有什么、缺什么。然后按顺序处理各节。一节，一个答案，再下一节。

每节都以推荐答案开头，让用户一个词就能接受。只有当选择真的分叉时才给一行解释；如果探索已经定了，就整节跳过（没装 `triage` 时跳过 Section B，只有一个 bounded context 时跳过 Section C）。

**Section A：Issue tracker。**

> 解释：所谓 "issue tracker" 是这个仓库的 issue 住的地方。`to-tickets`、`triage`、`to-spec` 等 skill 会从它读取并写入。它们需要知道是调用 `gh issue create`、在 `.scratch/` 下写 markdown 文件，还是走你描述的其他工作流。选你实际跟踪这个仓库工作的地方。

默认姿态：这些 skill 为 GitHub 设计。如果 `git remote` 指向 GitHub，就提议 GitHub。如果 `git remote` 指向 GitLab（`gitlab.com` 或自托管主机），就提议 GitLab。否则（或用户偏好时），提供：

- **GitHub**：issue 住在仓库的 GitHub Issues 里（使用 `gh` CLI）
- **GitLab**：issue 住在仓库的 GitLab Issues 里（使用 [`glab`](https://gitlab.com/gitlab-org/cli) CLI）
- **本地 markdown**：issue 作为文件住在本仓库 `.scratch/<feature>/` 下（适合个人项目或没有 remote 的仓库）
- **其他**（Jira、Linear 等）：请用户用一段话描述工作流；skill 会把它记录为自由文本

把选择记录在 `docs/agents/issue-tracker.md`。GitHub 和 GitLab 模板带一个 "PRs as a request surface" 开关，默认**关闭**。保持关闭：想要外部 PR 进入 triage 队列的用户之后可以在文件里打开它。

GitHub 或 GitLab tracker 需要一个可达的仓库。当用户选了其中一个而没有 `git remote` 指向该主机时，向他们要仓库 URL 并接好（必要时 `git init`，`git remote add origin <url>`）再继续。完成标准是：在这个目录里 `gh repo view` / `glab repo view` 能打印出项目；如果不行，停下来并告诉用户缺什么。

**Section B：Triage 标签词汇表。** 如果 `triage` skill 没安装（探索时已知道），整节跳过，因为没装的 skill 不需要标签。

如果已安装，只问一个问题：

> 你想保留默认的 triage 标签吗？（推荐：**是**）

默认就是五个规范角色，每个标签字符串等于它的名字：`needs-triage`、`needs-info`、`ready-for-agent`、`ready-for-human`、`wontfix`。回答**是**，就按原样写入。只有当用户说否，通常因为他们的 tracker 已经用了别的名字（例如用 `bug:triage` 表示 `needs-triage`），才收集覆盖映射，让 `triage` 应用已有标签而不是创建重复标签。

**Section C：领域文档。** 默认**单上下文**（仓库根目录一个 `GLOSSARY.md` + `docs/adr/`）。这适合几乎所有仓库；直接写入，不用问。

只有当探索发现多个 bounded context 时，才提供**多上下文**（根目录 `GLOSSARY-MAP.md` 指向各上下文的 `GLOSSARY.md` 文件）。然后确认他们想要哪种布局。

### 3. 确认并编辑

给用户看草稿：

- 要添加到正在编辑的 `CLAUDE.md` / `AGENTS.md` 的 `## Agent skills` 块（选择规则见第 4 步）
- `docs/agents/issue-tracker.md`、`docs/agents/domain.md` 和 `docs/agents/triage-labels.md` 的内容（最后一个只在 `triage` 已安装时）

让他们在写入前编辑。

### 4. 写入

**选择要编辑的文件：**

- 如果 `CLAUDE.md` 存在，编辑它。
- 否则如果 `AGENTS.md` 存在，编辑它。
- 如果都不存在，问用户创建哪一个；不要替他们选。

当 `CLAUDE.md` 已存在时，绝不要创建 `AGENTS.md`（反之亦然）；始终编辑已经存在的那个。

如果所选文件中已经有 `## Agent skills` 块，就地更新它的内容，而不是追加重复块。不要覆盖用户对周围章节的编辑。

这个块：

```markdown
## Agent skills

### Issue tracker

[issue 跟踪位置的一行摘要]。见 `docs/agents/issue-tracker.md`。

### Triage labels

[标签词汇表的一行摘要]。见 `docs/agents/triage-labels.md`。

### Domain docs

[布局的一行摘要："single-context" 或 "multi-context"]。见 `docs/agents/domain.md`。
```

在 GitLab 上，在 `### Issue tracker` 摘要末尾加上："Write merge request (MR) descriptions with the `pr` skill."

只有 `triage` 已安装且 Section B 运行了，才包含 `### Triage labels` 子块并写入 `docs/agents/triage-labels.md`。否则两者都省略。

当 Section B 在 GitHub 或 GitLab 上运行过，为 tracker 缺少的每个已配置标签创建它（`gh label create` / `glab label create`）。

然后以这个 skill 文件夹中的种子模板为起点写 docs 文件：

- [issue-tracker-github.md](./issue-tracker-github.md)：GitHub issue tracker
- [issue-tracker-gitlab.md](./issue-tracker-gitlab.md)：GitLab issue tracker
- [issue-tracker-local.md](./issue-tracker-local.md)：本地 markdown issue tracker
- [triage-labels.md](./triage-labels.md)：标签映射（只在 `triage` 已安装时）
- [domain.md](./domain.md)：领域文档消费规则 + 布局

对于「其他」issue tracker，用用户的描述从零编写 `docs/agents/issue-tracker.md`。

### 5. 完成

告诉用户配置完成。提一下他们之后可以直接编辑 `docs/agents/*.md`；只有想切换 issue tracker 或从头重来时，才需要重新运行这个 skill。
