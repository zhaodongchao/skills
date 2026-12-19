# 范围之外知识库（Out-of-Scope Knowledge Base）

仓库中的 `.out-of-scope/` 目录保存被拒绝的功能请求的持久记录。它有两个用途：

1. **机构记忆**：为什么一个功能被拒绝，这样 issue 关闭时理由不会丢失
2. **去重**：当新来的 issue 与之前的拒绝匹配时，这个 skill 可以浮现先前的决策，而不是重新争论一遍

## 目录结构

```
.out-of-scope/
├── dark-mode.md
├── plugin-system.md
└── graphql-api.md
```

每个**概念**一个文件，不是每个 issue 一个文件。请求同一件事的多个 issue 归到一个文件下。

## 文件格式

文件应该用放松、可读的风格来写，更像一份简短的设计文档而不是数据库条目。使用段落、代码示例和例子，让第一次遇到它的读者也能清楚理解理由。

```markdown
# Dark Mode

本项目不支持深色模式或面向用户的主题切换。

## 为什么在范围之外

渲染管线假定只有一套在 `ThemeConfig` 中定义的颜色方案。
支持多主题需要：

- 包裹整个组件树的主题上下文提供者
- 逐组件的主题感知样式解析
- 用户主题偏好的持久化层

这是一项重大的架构改动，与本项目专注于内容创作的定位不符。
主题化是嵌入或再分发输出的下游消费者关心的问题。

```ts
// 当前的 ThemeConfig interface 不是为运行时切换设计的：
interface ThemeConfig {
  colors: ColorPalette; // 单一方案，在构建时解析
  fonts: FontStack;
}
```

## 先前的请求

- #42: "Add dark mode support"
- #87: "Night theme for accessibility"
- #134: "Dark theme option"
```

### 文件命名

为概念取一个简短、描述性的 kebab-case 名字：`dark-mode.md`、`plugin-system.md`、`graphql-api.md`。名字应该足够容易辨认，让浏览目录的人不打开文件就知道被拒绝的是什么。

### 写理由

理由应该有实质内容：不是「我们不想要这个」，而是为什么。好的理由会引用：

- 项目范围或理念（「本项目专注于 X；主题化是下游关心的问题」）
- 技术约束（「支持这个需要 Y，这与我们的 Z 架构冲突」）
- 战略决策（「我们选择用 A 而不是 B，因为……」）

理由应该是持久的。避免引用临时情况（「我们现在太忙了」）；那些不是真正的拒绝，而是推迟。

## 什么时候检查 `.out-of-scope/`

Triage 期间（第 1 步：收集上下文），读取 `.out-of-scope/` 中的所有文件。评估新 issue 时：

- 检查请求是否匹配已有的 out-of-scope 概念
- 匹配按概念相似度，而不是关键词："night theme" 匹配 `dark-mode.md`
- 如果匹配，把它浮现给维护者：「这与 `.out-of-scope/dark-mode.md` 相似。我们之前拒绝过，因为 [理由]。你现在还是同样的想法吗？」

维护者可以：

- **确认**：新 issue 被加入现有文件的「先前的请求」列表，然后关闭
- **重新考虑**：删除或更新 out-of-scope 文件，issue 走正常 triage
- **不同意**：两个 issue 相关但不同，继续正常 triage

## 什么时候写入 `.out-of-scope/`

只有当 **enhancement**（不是 bug）作为 `wontfix` 被*拒绝*时。这同样适用于 enhancement PR：被拒绝的 PR 也记录在这里，避免同一个请求作为新代码再次回来。

当某件事因为**已经实现**而以 `wontfix` 关闭时，**不要**写在这里。那是已构建的功能，不是被拒绝的功能；记录它会让去重检查充满错误的拒绝记录。相反，关闭评论应该指出该功能已经住在哪里。

流程：

1. 维护者决定某个功能请求在范围之外
2. 检查是否已存在匹配的 `.out-of-scope/` 文件
3. 如果是：把新 issue 追加到「先前的请求」列表
4. 如果否：新建文件，写上概念名、决策、理由和第一条先前请求
5. 在 issue 上发布评论，解释决策并提及 `.out-of-scope/` 文件
6. 用 `wontfix` 标签关闭 issue

## 更新或删除 out-of-scope 文件

如果维护者改变了对先前被拒绝概念的想法：

- 删除 `.out-of-scope/` 文件
- 这个 skill 不需要重新打开旧 issue；它们是历史记录
- 触发重新考虑的新 issue 走正常 triage
