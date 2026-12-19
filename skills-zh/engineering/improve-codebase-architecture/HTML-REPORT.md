# HTML 报告格式

架构审查渲染为操作系统临时目录中的一个自包含 HTML 文件。Tailwind 和 Mermaid 都来自 CDN。Mermaid 可靠地处理图状示意图；手工构建的 div 和内联 SVG 处理更有编辑感的视觉（质量图、剖面图）。把两者混用：不要什么都靠 Mermaid，它会开始显得千篇一律。

## 脚手架

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <title>Architecture review for {{repo name}}</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script type="module">
      import mermaid from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs";
      mermaid.initialize({ startOnLoad: true, theme: "neutral", securityLevel: "loose" });
    </script>
    <style>
      /* 小自定义层，用于 Tailwind 不能干净覆盖的东西：
         虚线 seam、手绘感的箭头等。 */
      .seam { stroke-dasharray: 4 4; }
      .leak { stroke: #dc2626; }
      .deep { background: linear-gradient(135deg, #0f172a, #1e293b); }
    </style>
  </head>
  <body class="bg-stone-50 text-slate-900 font-sans">
    <main class="max-w-5xl mx-auto px-6 py-12 space-y-12">
      <header>...</header>
      <section id="candidates" class="space-y-10">...</section>
      <section id="top-recommendation">...</section>
    </main>
  </body>
</html>
```

## 页头

仓库名、日期，以及一个紧凑的图例：实心框 = module，虚线 = seam，红色箭头 = 泄漏，深色粗框 = deep module。不要引言段落。直接进入候选。

## 候选卡片

示意图承担主要分量。文字要稀疏、平实，不摆架子地使用术语表词汇（来自 `codebase-design` skill）。

每个候选是一个 `<article>`：

- **标题**：简短，点出加深（例如 "Collapse the Order intake pipeline"）。
- **徽章行**：推荐强度（`Strong` = 翡翠绿，`Worth exploring` = 琥珀色，`Speculative` = 石板灰），加上依赖分类标签（`in-process`、`local-substitutable`、`ports & adapters`、`mock`）。
- **文件**：等宽列表，`font-mono text-sm`。
- **前/后示意图**：核心。两列并排。见下面的模式。
- **问题**：一句话。哪里痛。
- **解决方案**：一句话。改什么。
- **收益**：要点列表，每条 ≤6 个词。例如 "Tests hit one interface"、"Pricing logic stops leaking"、"Delete 4 shallow wrappers"。
- **ADR 提示**（如适用）：琥珀色底框中的一行。

不要解释性的段落。如果示意图需要一段话才能被理解，重画示意图。

## 示意图模式

选择适合该候选的模式。混用它们。不要每张图都长一样。多样性是意义的一部分。

### Mermaid 图（依赖 / 调用流的主力）

当重点是「X 调用 Y，Y 调用 Z，看看这一团乱」时，用 Mermaid `flowchart` 或 `graph`。把它包在 Tailwind 样式的卡片里，这样不显得突兀。用 classDef 把泄漏边染红、把深模块染深色。时序图很适合「之前：6 次往返；之后：1 次」。

```html
<div class="rounded-lg border border-slate-200 bg-white p-4">
  <pre class="mermaid">
    flowchart LR
      A[OrderHandler] --> B[OrderValidator]
      B --> C[OrderRepo]
      C -.leak.-> D[PricingClient]
      classDef leak stroke:#dc2626,stroke-width:2px;
      class C,D leak
  </pre>
</div>
```

### 手工框与箭头（当 Mermaid 的布局跟你打架时）

模块用带边框和标签的 `<div>`。箭头用绝对定位在相对容器上的内联 SVG `<line>` 或 `<path>`。当你想要「之后」的图看起来像一个粗边框深模块、内部灰掉时，用它，因为 Mermaid 渲染不出合适的份量。

### 剖面图（适合层叠的浅）

堆叠水平条带（`h-12 border-l-4`）展示调用穿过的层。之前：6 个薄层，每层什么都不做。之后：1 个厚条带，标着合并后的职责。

### 质量图（适合「interface 和 implementation 一样宽」）

每个模块两个矩形：一个表示 interface 表面积，一个表示 implementation。之前：interface 矩形几乎和 implementation 矩形一样高（浅）。之后：interface 矩形短，implementation 矩形高（深）。

### 调用图折叠

之前：函数调用树渲染成嵌套的盒子。之后：同一棵树折叠成一个盒子，现在内部的调用在盒子里淡化显示。

## 样式指南

- 偏编辑感，不是企业仪表盘。留白慷慨。标题可选衬线（`font-serif` 与 stone/slate 很搭）。
- 颜色克制：一个强调色（翡翠绿或靛蓝），加上红色表示泄漏、琥珀色表示警告。
- 示意图保持约 320px 高，让前后对比可以舒适地并排而不滚动。
- 示意图内的模块标签用 `text-xs uppercase tracking-wider`，让它们读起来像原理图，而不是 UI。
- 唯一的脚本是 Tailwind CDN 和 Mermaid ESM import。报告其他部分是静态的：没有应用代码，除了 Mermaid 自身渲染之外没有交互。

## 最佳推荐一节

一张更大的卡片。候选名、一句为什么、指向它卡片的锚点链接。就这些。

## 语气

平实的语言，简洁，但架构名词和动词直接来自 `codebase-design` skill。简洁不是漂移的借口。

**精确使用：** module、interface、implementation、depth、deep、shallow、seam、adapter、leverage、locality。

**绝不要替换成：** component、service、unit（代替 module）· API、signature（代替 interface）· boundary（代替 seam）· layer、wrapper（指 module 时，用 module）。

**符合风格的表述：**

- "Order intake module is shallow: interface nearly matches the implementation."
- "Pricing leaks across the seam."
- "Deepen: one interface, one place to test."
- "Two adapters justify the seam: HTTP in prod, in-memory in tests."

**收益要点**用术语表词汇点名所得：*"locality: bugs concentrate in one module"*、*"leverage: one interface, N call sites"*、*"interface shrinks; implementation absorbs the wrappers"*。不要写 *"easier to maintain"* 或 *"cleaner code"*，因为这些词不在术语表里，也不配占位置。

不要模糊措辞，不要清嗓子，不要 "it's worth noting that…"。如果一句话可以变成要点，就变成要点。如果一条要点可以删，就删。如果一个词不在 `codebase-design` 术语表里，先找表里已有的，再考虑造新词。
