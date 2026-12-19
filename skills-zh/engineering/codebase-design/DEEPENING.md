# 加深（Deepening）

给定依赖，如何安全地加深一簇浅模块。假定已经掌握 [SKILL.md](SKILL.md) 中的词汇：**module**、**interface**、**seam**、**adapter**。

## 依赖分类

评估一个加深候选时，先给它的依赖分类。类别决定了加深后的 module 如何跨 seam 测试。

### 1. 进程内（In-process）

纯计算、内存状态、无 I/O。总是可以加深：合并这些 module，直接通过新 interface 测试。不需要 adapter。

### 2. 可本地替代（Local-substitutable）

有本地测试替身的依赖（Postgres 用 PGLite、内存文件系统）。只要替身存在就可以加深。加深后的 module 在测试套件中带着替身运行来测试。seam 在内部；module 的外部 interface 上没有端口。

### 3. 远程但自有（Remote but owned，Ports & Adapters）

跨网络边界的自有服务（微服务、内部 API）。在 seam 处定义一个**端口（port，interface）**。深模块拥有逻辑；传输层作为 **adapter** 注入。测试使用内存 adapter。生产使用 HTTP/gRPC/队列 adapter。

建议的表述形态：*「在 seam 处定义一个 port，为生产实现一个 HTTP adapter、为测试实现一个内存 adapter，这样即使逻辑跨网络部署，它也坐在一个深模块里。」*

### 4. 真正外部（True external，Mock）

你不掌控的第三方服务（Stripe、Twilio 等）。加深后的 module 把外部依赖作为注入的 port；测试提供一个 mock adapter。

## Seam 纪律

- **一个 adapter 意味着假想的 seam，两个 adapter 意味着真实的 seam。** 除非至少有两个 adapter 站得住脚（通常是生产 + 测试），否则不要引入 port。单 adapter 的 seam 只是间接层。
- **内部 seam 与外部 seam。** 一个深模块可以既有内部 seam（对 implementation 私有，供它自己的测试使用），也有位于 interface 的外部 seam。不要因为测试用到内部 seam 就把它们通过 interface 暴露出来。

## 测试策略：替换，而不是叠加

- 一旦加深后的 module 的 interface 上有了测试，旧的针对浅模块的单元测试就成了浪费；删掉它们。
- 在加深后的 module 的 interface 上写新测试。**interface 就是测试表面**。
- 测试断言通过 interface 观察到的结果，而不是内部状态。
- 测试应该能挺过内部重构，因为它们描述的是行为，不是实现。如果一个测试在实现改变时必须跟着改，那它测到了 interface 之外。
