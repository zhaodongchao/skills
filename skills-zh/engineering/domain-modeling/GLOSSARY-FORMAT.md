# GLOSSARY.md 格式

## 结构

```md
# {上下文名称}

{用一两句话描述这个上下文是什么，以及它为什么存在。}

## 语言（Language）

**Order（订单）**：
{用一两句话描述这个术语}
_避免使用_：Purchase、transaction

**Invoice（发票）**：
发给 **Customer**、针对某个 **Order** 的付款请求，在交付之后发送。
_避免使用_：Bill、payment request

**Customer（客户）**：
发起 **Order** 的个人或组织。
_避免使用_：Client、buyer、account
```

## 规则

- **要有主见。** 当同一个概念存在多个词时，选出最好的那个，并把其他的列在 `_避免使用_` 下面。
- **定义要紧凑。** 最多一两句话。定义它**是**什么，而不是它**做**什么。
- **在定义中加粗其他术语表词条。** 当一个定义提到另一个术语时，写成 `**Order**`，并让句子本身说明两者如何关联。
- **只收录这个项目上下文特有的术语。** 通用编程概念（超时、错误类型、工具模式）不属于这里，即使项目大量使用它们。添加一个术语前先问自己：这是这个上下文独有的概念，还是通用编程概念？只有前者才该收录。
- **当自然形成分组时，用子标题给术语分组。** 如果所有术语都属于同一个紧密相关的领域，用平铺列表即可。

## 单上下文与多上下文仓库

**单上下文（大多数仓库）：** 仓库根目录只有一个 `GLOSSARY.md`。

**多上下文：** 仓库根目录有一个 `GLOSSARY-MAP.md`，列出各个上下文、它们所在的位置，以及它们之间的关系：

```md
# 术语表映射（Glossary Map）

## 上下文

- [Ordering](./src/ordering/GLOSSARY.md)：接收并跟踪客户订单
- [Billing](./src/billing/GLOSSARY.md)：生成发票并处理付款
- [Fulfillment](./src/fulfillment/GLOSSARY.md)：管理仓库拣货与发货

## 关系

- **Ordering → Fulfillment**：Ordering 发出 `OrderPlaced` 事件；Fulfillment 消费这些事件来开始拣货
- **Fulfillment → Billing**：Fulfillment 发出 `ShipmentDispatched` 事件；Billing 消费这些事件来生成发票
- **Ordering ↔ Billing**：共享 `CustomerId` 和 `Money` 类型
```

这个 skill 会推断适用哪种结构：

- 如果存在 `GLOSSARY-MAP.md`，读取它以找到各个上下文
- 如果只存在根目录的 `GLOSSARY.md`，则是单上下文
- 如果两者都不存在，在第一个术语确定时按需创建根目录的 `GLOSSARY.md`

当存在多个上下文时，推断当前话题与哪个上下文相关。如果不清楚，就问用户。
