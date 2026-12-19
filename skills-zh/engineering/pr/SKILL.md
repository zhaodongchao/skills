---
name: pr
description: "在编写 PR 正文时使用。"
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

使用这个模板编写 PR 正文：

```markdown
## 摘要（Summary）

<示意图、diff 草图或树状图>

## 证据（Evidence）

- **之前：** <截图/输出/失败的测试运行>
  **之后：** <截图/输出/通过的测试运行>

## 合并风险（Merge Danger）

**门：** <单向门或双向门>

<可选：描述>

**影响半径（Blast Radius）：** <一个词的描述>

<可选：合并的潜在后果>
```

## 各节

跳过所有开场白，保持文字简短。使用 `GLOSSARY.md` 中用户的领域语言。

### 摘要（Summary）

选最小的、能把关键点说清楚的视图。

- 把逻辑或算法展示为伪代码：

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- 把运行时控制流展示为调用树：

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- 把 UI 结构展示为组件树，包括重要的状态和模块边界：

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- 把文件职责或大范围重构展示为浅层文件树：

```text
src/
├── commands/       # 解析用户动作
├── sessions/       # 拥有会话状态
└── transport/      # 发送 API 请求
```

- 用 Mermaid 展示组件交互、控制流或数据流：

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- 当重点是变化了什么、周围形状已经存在时，用 `diff`。让 diff 形状匹配主题。

对于组件变化：

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

对于文件布局变化：

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # 展开 slash 命令
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

对于调用树或调用栈变化：

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

对于状态或控制流变化：

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- 当大部分是新的、省略上下文会隐藏归属或顺序、或者用户需要一个可复制的目标形状时，展示整块：

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### 指导

把每个可视化放在它所支持的短文本旁边。只保留回答用户当前问题、或解决当前讨论点所需选项的调用、文件、props、状态和边界。

你可以用其中一个，也可以用几个，不太可能全部都用。用你的判断，不要淹没用户。

### 证据（Evidence）

改动有效的具体证据。展示之前和之后。

当环境配置到位且改动是视觉的时，截图是 S 级。

基于执行的证据是 A 级。测试结果、控制台输出。用伪代码展示现在失败、修复后通过的确切测试。

### 合并风险（Merge Danger）

描述它是单向门还是双向门。双向门你可以走回来，单向门不行。回滚成本低的 PR 风险更低。涉及破坏性操作或难以逆转的决策的改动是单向门。

影响半径是这个 PR 引入的改动的潜在影响或范围。考虑所有可能性。例如布局偏移、对消费者的破坏、移动端响应式等。
