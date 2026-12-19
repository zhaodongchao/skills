---
name: to-spec
description: "把当前对话整理成一份 spec 并发布到项目的 issue tracker：不再访谈，只综合你们已经讨论过的内容。"
disable-model-invocation: true
---

这个 skill 读取当前对话上下文和对代码库的理解，产出一份 spec。不要访谈用户；只综合你已经知道的内容。

issue tracker 和 triage 标签词汇表应该已经提供给你了。如果没有，告诉用户运行 `/setup-matt-pocock-skills`。

## 流程

1. 如果还没有探索过仓库，先探索仓库以了解代码库的当前状态。整份 spec 中都要使用项目的领域术语表词汇，并遵守你正在改动的区域里的 ADR。

2. 勾勒出你打算在哪些 seam（接缝）上测试这个功能。优先使用已有的 seam，而不是新建 seam。尽可能使用层级最高的 seam。如果需要新的 seam，在你能提出的最高位置提出它。整个代码库中的 seam 越少越好，理想数量是一个。

与用户确认这些 seam 是否符合他们的预期。

3. 使用下面的模板编写 spec，然后发布到项目的 issue tracker。打上 `ready-for-agent` 的 triage 标签，不需要额外的 triage。

<spec-template>

## 问题陈述（Problem Statement）

用户面临的问题，从用户的视角描述。

## 解决方案（Solution）

针对该问题的解决方案，从用户的视角描述。

## 用户故事（User Stories）

一份很长的、编号的用户故事列表。每个用户故事应采用以下格式：

1. 作为一个<角色>，我想要<功能>，以便<收益>

<user-story-example>
1. 作为一名手机银行客户，我想查看账户余额，以便对自己的消费做出更明智的决策
</user-story-example>

这份用户故事列表应该非常详尽，覆盖该功能的方方面面。

## 实现决策（Implementation Decisions）

已经做出的实现决策列表。可以包括：

- 将要构建或修改的模块
- 这些模块中将要修改的接口
- 来自开发者的技术澄清
- 架构决策
- schema 变更
- API 契约
- 具体的交互方式

不要包含具体的文件路径或代码片段，它们很快就会过时。

例外：如果原型产出的某个片段比文字更精确地编码了某项决策（状态机、reducer、schema、类型形状），可以把它内联在相关决策中，并简要注明它来自原型。只保留富含决策的部分，不要放一个可运行的 demo，只要关键片段。

## 测试决策（Testing Decisions）

已经做出的测试决策列表。包括：

- 什么算好的测试（只测试外部行为，不测试实现细节）
- 哪些模块会被测试
- 测试的既有先例（即代码库中类似类型的测试）

## 范围之外（Out of Scope）

描述本 spec 不包含的内容。

## 补充说明（Further Notes）

关于该功能的任何其他说明。

</spec-template>
