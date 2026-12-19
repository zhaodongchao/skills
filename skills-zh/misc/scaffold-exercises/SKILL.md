---
name: scaffold-exercises
description: "创建能通过 lint 的练习目录结构，包含 section、problem、solution 和 explainer。当用户想搭建练习脚手架、创建练习 stub，或设置新的课程 section 时使用。"
---

# 搭建练习脚手架（Scaffold Exercises）

创建能通过 `pnpm ai-hero-cli internal lint` 的练习目录结构，然后用 `git commit` 提交。

## 目录命名

- **Section**：`exercises/` 内的 `XX-section-name/`（例如 `01-retrieval-skill-building`）
- **练习**：section 内的 `XX.YY-exercise-name/`（例如 `01.03-retrieval-with-bm25`）
- section 编号 = `XX`，练习编号 = `XX.YY`
- 名字使用 dash-case（小写、连字符）

## 练习变体

每个练习至少需要以下子文件夹之一：

- `problem/`：带 TODO 的学生工作区
- `solution/`：参考实现
- `explainer/`：概念材料，没有 TODO

搭建 stub 时，除非计划另有说明，默认用 `explainer/`。

## 必需文件

每个子文件夹（`problem/`、`solution/`、`explainer/`）都需要一个 `readme.md`，要求：

- **不为空**（必须有真实内容，哪怕只有一行标题也可以）
- 没有损坏的链接

搭建 stub 时，创建一个带标题和描述的极简 readme：

```md
# 练习标题

这里写描述
```

如果子文件夹里有代码，它还需要一个 `main.ts`（>1 行）。但作为 stub，只有 readme 的练习也可以。

## 工作流

1. **解析计划**：提取 section 名、练习名和变体类型
2. **创建目录**：对每个路径 `mkdir -p`
3. **创建 stub readme**：每个变体文件夹一个带标题的 `readme.md`
4. **运行 lint**：`pnpm ai-hero-cli internal lint` 验证
5. **修复所有错误**：反复直到 lint 通过

## Lint 规则摘要

linter（`pnpm ai-hero-cli internal lint`）检查：

- 每个练习有子文件夹（`problem/`、`solution/`、`explainer/`）
- `problem/`、`explainer/` 或 `explainer.1/` 至少存在一个
- 主（primary）子文件夹中存在 `readme.md` 且非空
- 没有 `.gitkeep` 文件
- 没有 `speaker-notes.md` 文件
- readme 中没有损坏的链接
- readme 中没有 `pnpm run exercise` 命令
- 每个子文件夹需要 `main.ts`，除非它只有 readme

## 移动 / 重命名练习

重新编号或移动练习时：

1. 用 `git mv`（不是 `mv`）重命名目录：保留 git 历史
2. 更新数字前缀以保持顺序
3. 移动后重新运行 lint

示例：

```bash
git mv exercises/01-retrieval/01.03-embeddings exercises/01-retrieval/01.04-embeddings
```

## 示例：从计划搭建 stub

给定这样的计划：

```
Section 05: Memory Skill Building
- 05.01 Introduction to Memory
- 05.02 Short-term Memory (explainer + problem + solution)
- 05.03 Long-term Memory
```

创建：

```bash
mkdir -p exercises/05-memory-skill-building/05.01-introduction-to-memory/explainer
mkdir -p exercises/05-memory-skill-building/05.02-short-term-memory/{explainer,problem,solution}
mkdir -p exercises/05-memory-skill-building/05.03-long-term-memory/explainer
```

然后创建 readme stub：

```
exercises/05-memory-skill-building/05.01-introduction-to-memory/explainer/readme.md -> "# Introduction to Memory"
exercises/05-memory-skill-building/05.02-short-term-memory/explainer/readme.md -> "# Short-term Memory"
exercises/05-memory-skill-building/05.02-short-term-memory/problem/readme.md -> "# Short-term Memory"
exercises/05-memory-skill-building/05.02-short-term-memory/solution/readme.md -> "# Short-term Memory"
exercises/05-memory-skill-building/05.03-long-term-memory/explainer/readme.md -> "# Long-term Memory"
```
