---
name: triage
description: "让 issue 和外部 PR 经过 triage 角色的状态机：分类、核实、必要时追问，并写出 agent-ready 的简报。"
disable-model-invocation: true
---

# Triage

让项目 issue tracker 上的 issue 经过一个小型的 triage 角色状态机。

如果这个仓库把外部 pull request 当作请求入口（见 issue-tracker 配置），triage 也覆盖它们：**PR 是附带代码的 issue**，使用同样的角色、同样的状态、同样的状态机，只有下面标着「针对 PR」的几处差异。按 tracker 配置把裸 `#42` 解析为 issue 或 PR。

triage 期间发布到 issue tracker 的每一条评论或 issue，都**必须**以下面的免责声明开头：

```
> *本内容由 AI 在 triage 过程中生成。*
```

## 参考文档

- [AGENT-BRIEF.md](AGENT-BRIEF.md)：如何写持久的 agent 简报
- [OUT-OF-SCOPE.md](OUT-OF-SCOPE.md)：`.out-of-scope/` 知识库如何运作

## 角色

两个**分类（category）** 角色：

- `bug`：有东西坏了
- `enhancement`：新功能或改进

五个**状态（state）** 角色：

- `needs-triage`：需要维护者评估
- `needs-info`：等待报告者提供更多信息
- `ready-for-agent`：已完整说明，可供 AFK 代理接手
- `ready-for-human`：需要人类实现
- `wontfix`：不会处理

对于 PR，同样的状态针对附带的代码来读：`ready-for-agent` 表示附了简报、代理应该对 diff 走下一步；`ready-for-human` 表示可以交给人类合并了。

每个 triaged 的 issue 应该恰好带一个分类角色和一个状态角色。如果状态角色冲突，标出来并在做任何事之前询问维护者。

这些是规范角色名。issue tracker 里实际使用的标签字符串可能不同。映射关系应该已经提供给你了。如果没有，告诉用户运行 `/setup-matt-pocock-skills`。

状态转换：没有标签的 issue 通常先进入 `needs-triage`；从那里移动到 `needs-info`、`ready-for-agent`、`ready-for-human` 或 `wontfix`。报告者回复后，`needs-info` 回到 `needs-triage`。维护者可以随时覆盖；标出看起来不寻常的转换，并在继续前询问。

## 调用

维护者调用 `/triage` 并用自然语言描述他们想要什么。理解请求并行动。示例：

- 「给我看看需要我关注的东西」
- 「看看 #42」（issue 或 PR）
- 「把 #42 移到 ready-for-agent」
- 「有哪些已经准备好让代理接手了？」

## 展示需要关注的东西

查询 issue tracker 并呈现三个桶，最旧的在前：

1. **无标签**：从未 triaged。
2. **`needs-triage`**：评估进行中。
3. **`needs-info` 且自上次 triage 笔记以来报告者有活动**：需要重新评估。

当 PR 在范围内时，把这些桶里的外部 PR 也包含进来，并给每行打上 `[PR]` 或 `[issue]` 标签。发现只浮现*外部* PR（tracker 配置定义谁算外部），所以协作者进行中的 PR 不算 triage 工作。这个过滤只用于发现；被明确点名的 PR 无论作者是谁都会被 triage。

展示数量以及每条一行摘要。让维护者挑。

## Triage 某个具体的 issue 或 PR

1. **收集上下文。** 读完整的 issue 或 PR（正文、评论、标签、作者、日期；PR 还要读 diff）。解析之前的 triage 笔记，避免重复询问已解决的问题。使用项目的领域术语表探索代码库，遵守该区域的 ADR。对代码库做两项检查：(a) **冗余**：按领域概念（不只是请求的字面措辞）搜索请求行为的现有实现，并报告你查了哪里。如果找到了，它是已实现的 `wontfix`（第 5 步）。(b) **先前拒绝**：读 `.out-of-scope/*.md`，浮现任何与这个请求相似的条目。

2. **建议。** 告诉维护者你的分类和状态建议及理由，加上一段与请求相关的简要代码库总结（包括它是否已经实现）。等待指示。

3. **核实声明。** 在任何追问之前，检查声明是否站得住脚。对于 bug，按报告者的步骤复现它。对于 PR，确认 diff 确实做了它声称的事：检出、运行相关测试或命令。报告结果：已确认（附代码路径）、失败，或细节不足（强烈的 `needs-info` 信号）。经过确认的核实能让 agent 简报强得多。

4. **追问（如需要）。** 如果请求需要充实，调用 Skill 工具两次，分别调用 "grilling" 和 "domain-modeling"，一轮问题一轮问题地把它追问成型，打磨领域术语，并在决策落定时就地更新 `GLOSSARY.md`/ADR。

5. **应用结果：**
   - `ready-for-agent`：发布一条 agent 简报评论（[AGENT-BRIEF.md](AGENT-BRIEF.md)）。
   - `ready-for-human`：结构与 agent 简报相同，但注明为什么不能委托（判断题、外部访问、设计决策、手动测试）。
   - `needs-info`：发布 triage 笔记（下面模板）。
   - 对于 `wontfix`，关闭 issue，评论内容取决于*为什么*：
     - **已经实现**：改动已经存在于代码库中。指出它住在哪里；**不要**写入 `.out-of-scope/`（那个知识库是给*被拒绝*的请求的，不是已构建的）。
     - **被拒绝（bug）**：礼貌解释，然后关闭。
     - **被拒绝（enhancement）**：写入 `.out-of-scope/`，从评论里链接过去，然后关闭（[OUT-OF-SCOPE.md](OUT-OF-SCOPE.md)）。
   - `needs-triage`：应用角色。如果有部分进展，可选评论。

## 快速状态覆盖

如果维护者说「把 #42 移到 ready-for-agent」，相信他们，直接应用角色。确认你即将做什么（角色变更、评论、关闭），然后行动。跳过追问。如果没有经过追问会话就要移到 `ready-for-agent`，询问他们是否想写一份 agent 简报。

## Needs-info 模板

```markdown
## Triage 笔记

**目前已经确认：**

- 要点 1
- 要点 2

**我们还需要你（@reporter）提供：**

- 问题 1
- 问题 2
```

把追问过程中解决的一切都记在「目前已经确认」下，避免工作丢失。问题必须具体、可行动，不能是「请提供更多信息」。

## 恢复之前的会话

如果 issue 或 PR 上已有 triage 笔记，读它们，检查报告者是否回答了任何悬而未决的问题，并在继续之前呈现更新的全貌。不要重复询问已解决的问题。
