---
name: domain-modeling
description: "构建并打磨项目的领域模型。当讨论代码库术语、编写或编辑 GLOSSARY.md，或记录、编辑 ADR 时使用。"
---

# 领域建模（Domain Modeling）

在设计过程中主动构建并打磨项目的领域模型。这是一项*主动的*纪律：质疑术语、构造边界场景，并在术语和决策成型的那一刻把它们写下来。（仅仅为了查词汇而*阅读* `GLOSSARY.md` 不算这个 skill：那是任何 skill 都能做的一行习惯。这个 skill 用于你在改变模型的时候，而不仅仅是消费模型的时候。）

## 文件结构

大多数仓库只有一个 DDD 意义上的 [bounded context（限界上下文）](https://martinfowler.com/bliki/BoundedContext.html)：

```
/
├── GLOSSARY.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

如果根目录存在 `GLOSSARY-MAP.md`，说明仓库有多个上下文。该映射文件指向每个上下文所在的位置：

```
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/                          ← 系统级决策
├── src/
│   ├── ordering/
│   │   ├── GLOSSARY.md
│   │   └── docs/adr/                 ← 上下文专属决策
│   └── billing/
│       ├── GLOSSARY.md
│       └── docs/adr/
```

按需创建文件：只在有内容要写时才创建。如果没有 `GLOSSARY.md`，在第一个术语确定时创建它。如果没有 `docs/adr/`，在需要第一个 ADR 时创建它。

## 会话期间

### 对照术语表提出质疑

当用户使用的术语与 `GLOSSARY.md` 中已有的语言冲突时，立即指出。「你的术语表把 'cancellation' 定义为 X，但你似乎指的是 Y。到底是哪一个？」

### 让模糊的语言变精确

当用户使用含糊或含义过载的术语时，提出一个精确的规范术语。「你说的 'account' 是指 Customer 还是 User？这是两个不同的东西。」

### 讨论具体场景

当讨论领域关系时，用具体场景对它们做压力测试。构造能探测边界情况的场景，迫使用户对概念之间的边界保持精确。

### 与代码交叉核对

当用户描述某件事如何运作时，检查代码是否同意。如果发现矛盾，把它摆出来：「你的代码取消的是整个 Order，但你刚才说可以部分取消。哪个是对的？」

### 就地更新 GLOSSARY.md

当一个术语确定时，当场更新 `GLOSSARY.md`。不要攒起来批量处理：发生一个就记录一个。使用 [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md) 中的格式。

`GLOSSARY.md` 应该完全不包含实现细节。不要把 `GLOSSARY.md` 当作 spec、草稿本或实现决策的仓库。它只是术语表，仅此而已。

### 谨慎地提议写 ADR

只有当以下三点全部成立时，才提议创建 ADR：

1. **难以逆转**：日后改变主意的代价是实实在在的
2. **脱离上下文会让人意外**：未来的读者会想「他们为什么这样设计？」
3. **是真实权衡的结果**：确实存在多个可选方案，而你出于特定理由选了其中一个

只要缺少其中任意一点，就跳过 ADR。使用 [ADR-FORMAT.md](./ADR-FORMAT.md) 中的格式。
