---
name: codebase-design
description: "设计深模块（deep modules）的共享词汇。当用户想要设计或改进模块的 interface、寻找加深机会、决定 seam 放在哪里、让代码更可测试或更易被 AI 导航，或另一个 skill 需要深模块词汇时使用。"
---

# 代码库设计（Codebase Design）

设计**深模块（deep modules）**：大量行为藏在一个小 interface 后面，放在干净的 seam 上，可以通过那个 interface 测试。在任何设计或重构代码的地方，都使用这套语言和这些原则。目标是给调用方 leverage、给维护者 locality、给所有人可测试性。

## 术语表

精确使用这些术语：不要用 "component"、"service"、"API" 或 "boundary" 来替代。语言一致就是全部意义所在。

**Module（模块）**：任何同时拥有 interface 和 implementation 的东西。刻意不限定尺度：一个函数、类、包，或横跨多层的切片。_避免使用_：unit、component、service。

**Interface（接口）**：调用方为了正确使用 module 必须知道的一切：类型签名，也包括不变量、顺序约束、错误模式、必需配置和性能特征。_避免使用_：API、signature（太窄，它们只指类型层面的表面）。

**Implementation（实现）**：module 内部的东西，它的代码主体。区别于 **Adapter**：一个东西可以是大 implementation 的小 adapter（一个 Postgres 仓库），也可以是大 adapter 的小 implementation（一个内存假实现）。当话题是 seam 时用 "adapter"；其他情况用 "implementation"。

**Depth（深度）**：interface 上的 leverage。调用方（或测试）每学习一单位 interface 能驱动的行为量。当一个 module 在很小的 interface 后面藏着大量行为时，它是**深**的；当 interface 几乎和 implementation 一样复杂时，它是**浅**的。

**Seam（接缝）** _(Michael Feathers)_：一个你可以在不编辑该处的情况下改变行为的地方；module 的 interface 所在的*位置*。seam 放在哪里本身就是一项设计决策，独立于它后面放什么。_避免使用_：boundary（与 DDD 的 bounded context 含义过载）。

**Adapter（适配器）**：在 seam 上满足某个 interface 的具体东西。描述的是*角色*（填哪个槽位），不是实质（里面是什么）。

**Leverage（杠杆）**：调用方从 depth 中得到的东西。每学习一单位 interface 获得更多能力。一份 implementation 在 N 个调用点和 M 个测试上回本。

**Locality（局部性）**：维护者从 depth 中得到的东西。变更、bug、知识和验证集中在一个地方，而不是分散到各调用方。修一处，处处修好。

## 深与浅

**深模块（Deep module）** = 小 interface + 大量 implementation：

```
┌─────────────────────┐
│   Small Interface   │  ← 少量方法，简单参数
├─────────────────────┤
│                     │
│  Deep Implementation│  ← 隐藏复杂逻辑
│                     │
└─────────────────────┘
```

**浅模块（Shallow module）** = 大 interface + 少量 implementation（应避免）：

```
┌─────────────────────────────────┐
│       Large Interface           │  ← 许多方法，复杂参数
├─────────────────────────────────┤
│  Thin Implementation            │  ← 只是透传
└─────────────────────────────────┘
```

设计 interface 时，问自己：

- 我能减少方法的数量吗？
- 我能简化参数吗？
- 我能把更多复杂性藏到内部吗？

## 原则

- **Depth 是 interface 的属性，不是 implementation 的属性。** 一个深模块内部可以由小的、可 mock 的、可替换的部件组成；它们只是不属于 interface。一个 module 既可以有**内部 seam（internal seams）**（对 implementation 私有，供它自己的测试使用），也可以有位于 interface 处的**外部 seam（external seam）**。
- **删除测试（The deletion test）。** 想象删掉这个 module。如果复杂性消失了，它就是个透传。如果复杂性在 N 个调用方那里重新出现，那它就是值回票价的。
- **Interface 就是测试表面。** 调用方和测试穿过同一个 seam。如果你想测试到 interface *之外*，这个 module 的形态大概不对。
- **一个 adapter 意味着假想的 seam，两个 adapter 意味着真实的 seam。** 除非确实有东西在 seam 两侧变化，否则不要引入 seam。

## 为可测试性而设计

好的 interface 让测试变得自然：

1. **接受依赖，而不是创建依赖。**

   ```typescript
   // 可测试
   function processOrder(order, paymentGateway) {}

   // 难以测试
   function processOrder(order) {
     const gateway = new StripeGateway();
   }
   ```

2. **返回结果，而不是产生副作用。**

   ```typescript
   // 可测试
   function calculateDiscount(cart): Discount {}

   // 难以测试
   function applyDiscount(cart): void {
     cart.total -= discount;
   }
   ```

3. **表面积要小。** 更少的方法 = 需要更少的测试。更少的参数 = 更简单的测试准备。

## 关系

- 一个 **Module** 恰好有一个 **Interface**（它呈现给调用方和测试的表面）。
- **Depth** 是 **Module** 的一个属性，相对于它的 **Interface** 衡量。
- **Seam** 是 **Module** 的 **Interface** 所在的位置。
- **Adapter** 坐在 **Seam** 上并满足 **Interface**。
- **Depth** 为调用方产生 **Leverage**，为维护者产生 **Locality**。

## 被否决的表述

- **把 Depth 当作 implementation 行数与 interface 行数之比**（Ousterhout）：这会奖励往 implementation 里灌水。我们改用 depth-as-leverage。
- **把 "Interface" 当作 TypeScript 的 `interface` 关键字或类的公共方法**：太窄：这里的 interface 包含调用方必须知道的每一个事实。
- **"Boundary"**：与 DDD 的 bounded context 含义过载。说 **seam** 或 **interface**。

## 深入

- **给定依赖，加深一个模块簇**：见 [DEEPENING.md](DEEPENING.md)：依赖分类、seam 纪律，以及替换而不是叠加的测试方式。
- **探索替代 interface**：见 [DESIGN-IT-TWICE.md](DESIGN-IT-TWICE.md)：启动并行子代理，用几种截然不同的方式设计 interface，然后按 depth、locality 和 seam 位置比较。
