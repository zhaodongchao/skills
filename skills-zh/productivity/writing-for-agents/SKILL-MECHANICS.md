# Skill 机制

[`writing-for-agents`](SKILL.md) 的 skill 专属分支：当文档是一个 skill 时有什么不同（frontmatter、调用方式的选择、路由型 skill）。关于写作的其他一切，都是 `SKILL.md` 中的通用参考。

## 调用方式（Invocation）

两种选择，在两种负载之间做权衡：

- **模型调用（model-invoked）** 的 skill 保留 `description`，这样代理可以自主触发它，其他 skill 也可以触达它。你仍然可以输入它的名字：模型调用始终*包含*用户触达；description 只是增加代理发现能力，从不剥夺人类的触达。description 是这个 skill 的顶层上下文指针，被迫始终加载：用永久的上下文负载换取可发现性。一个内容全是参考的模型调用 skill 也是共享参考的一个家：其他 skill 可以调用它，所以多个 skill 需要的参考可以住在一个地方。机制：省略 `disable-model-invocation`，写一个面向模型的 description，携带触发分支（`SKILL.md` 中的指针写作规则完全适用）。
- **用户调用（user-invoked）** 的 skill 把 description 从代理的触达范围中移除：只有人类输入它的名字才能调用它，其他 skill 也不能调用。零上下文负载，但它花认知负载：你是那个必须记得它存在的索引。机制：设置 `disable-model-invocation: true`；`description` 变成面向人类的：一句话摘要，去掉触发列表。

只有当代理必须自己触达这个 skill，或另一个 skill 必须触达它时，才选模型调用。如果它永远只靠手动触发，就做成用户调用，不付任何上下文负载。

两个用户调用的 skill 都需要的共享参考不能住在其中任何一个里：没有 description，两者都无法触发另一个。把它推到 skill 系统之外的一个普通文件：任何 skill 都能指向的外部参考。

## 按调用方式拆分

拆分的调用方式切法（顺序切法在 `SKILL.md` 中）：当你有一个独特的领头词，应该靠它自己触发这个 skill（一个你真的会在 prompt 里使用的触发词），或者另一个 skill 必须触达它时，拆出一个模型调用的 skill。你要为新的始终加载的 description 付上下文负载，所以这种独立触达必须值得。

## 路由型 skill

当用户调用的 skill 多到超出你能记住的范围时，那堆积起来的认知负载可以由一个**路由型 skill（router skill）** 来治愈：一个用户调用的 skill，说出其他 skill 的名字以及何时该用哪一个，这样人类只需要记住一个 skill 而不是许多个。它只能提示，永远不能触发它们：用户调用的 skill 没有 description，所以除了人类没有东西能触达它们。
