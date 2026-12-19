---
name: setup-ts-deep-modules
description: "把 dependency-cruiser 接入 TypeScript 仓库，让每个 package 都是深模块：implementation 藏在子文件夹里，只能通过入口点文件触达。用户调用。"
disable-model-invocation: true
---

# Setup TS Deep Modules

让这个仓库里的每个 package 都成为**深模块（deep module）**：大量行为藏在小的 interface 后面。一个 package 的公共表面是它的**入口点（entry points）**（package 根目录的文件），子文件夹里的一切都是隐藏的。这个 skill 安装 [dependency-cruiser](https://github.com/sverweij/dependency-cruiser) 以及让入口点成为唯一入口的规则，然后证明这些规则真的会咬人。

关于词汇（deep module、interface、seam、depth），调用 Skill 工具 "codebase-design" 并全程使用它的语言。

## 它强制的形状

```
src/packages/
  <name>/
    index.ts        ← 一个入口点（公共）。从外部 import 这个。
    client.ts       ← 另一个入口点。package 可以暴露多个。
    lib/            ← implementation：对外隐藏，内部可自由相互 import。
    tests/          ← 同目录测试 + fixture（是一个子文件夹，所以私有）。
```

公共表面是 package 的**根文件**，而不是一个指定的 `index.ts`。按约定 implementation 住在 `lib/`，测试住在 `tests/`，给每个 package 同样的两文件夹形状。不过规则本身是通用的：*任何*子文件夹里的*任何东西*都是私有的，所以你永远不需要扩展配置来添加一个文件夹。

四条规则，全部 `error`：

1. **入口点边界（Entry-point boundary）**：package 之外的代码（应用代码或另一个 package）只能 import 该 package 的入口点（它的根文件），永远不能 import 子文件夹里的任何东西。
2. **包内自由（Intra-package freedom）**：一个 package 自己的文件可以自由相互 import。
3. **测试通过入口点（Tests through the entry points）**：`<pkg>/tests/` 下的文件可以 import 任何 package 的入口点以及自己的 `tests/` fixture，但永远不能 import 任何 package 的子文件夹内部（连自己的也不行）。跨 package 的集成测试没问题；深层 import 不行。
4. **无环（No cycles）**：没有依赖环。

**入口点，不是 barrel。** 因为公共表面是*每个*根文件，一个 package 可以暴露多个小入口点（`index.ts`、`client.ts`、`server.ts`），而不是把所有东西漏斗到一个巨大的 `index.ts`。不鼓励重新导出整棵子树的 barrel 文件；保持入口点小，把 implementation 藏在子文件夹里。

分层（哪些 package 可以依赖哪些）是*另一个*关注点，留作配置中的注释 stub，由这个仓库自行填写。

## 步骤

### 1. 检测环境

- **包管理器**：`pnpm-lock.yaml` → pnpm，`yarn.lock` → yarn，`bun.lockb` → bun，否则 npm。下面所有命令都用它（`pnpm`/`yarn`/`npm run`/`bunx`）。
- **package 根目录**：如果 `src/` 存在就用 `src/packages`，否则 `packages`。如果仓库已有不同但明显的约定，与用户确认选择。
- **现有配置**：检查是否有 `.dependency-cruiser.*` 文件。如果存在，**不要**覆盖它：把四条规则和选项合并进去，并告诉用户你加了什么。

**完成标准：** 包管理器、package 根目录、现有配置状态都已知。

### 2. 安装 dependency-cruiser

用检测到的包管理器把 `dependency-cruiser` 安装为 devDependency。

**完成标准：** `dependency-cruiser` 在 `devDependencies` 中。

### 3. 编写配置

把 [`dependency-cruiser.config.cjs`](./dependency-cruiser.config.cjs) 复制到仓库根目录作为 `.dependency-cruiser.cjs`。把 `PACKAGES_ROOT` 设为第 1 步检测到的根目录。规则基于路径深度且与扩展名无关，所以其他什么都不需要改。

**完成标准：** `.dependency-cruiser.cjs` 存在且 `PACKAGES_ROOT` 正确，四条禁止规则都在。

### 4. 接入检查

- 添加 `lint:boundaries` 脚本：`depcruise <packages-root>`（或 `depcruise src`）。
- 把它折进仓库的总检查命令，那个已经运行 typecheck 的命令（例如 `check` / `ci` / `validate` 脚本）。**不要**碰 `tsconfig` 或添加路径别名。
- 如果没有总脚本，添加 `lint:boundaries` 并告诉用户把它纳入 CI。

**完成标准：** `lint:boundaries` 存在，并作为与 typecheck 相同的命令的一部分运行。

### 5. 搭建示例 package 脚手架

创建一个已提交的 `<packages-root>/example/` 作为可复制的模板：

- `index.ts` 是一个入口点。导出一个委托给内部文件的函数（让 package 明显是*深*的，不是透传）。
- `lib/impl.ts`：一个在**子文件夹**里的内部文件，被 `index.ts` import，外部不可达。
- `tests/example.test.ts` **只** import `../index`（一个入口点），并对公共函数做断言。

告诉用户这是一个可以复制或删除的起始模板。

**完成标准：** 示例 package 存在，通过根入口点暴露其行为，并把 `impl` 藏在子文件夹里。

### 6. 证明规则会咬人

这是整个 skill 的完成标准：一个在违规时不失败的配置毫无价值。

1. 运行 `lint:boundaries`。它必须在干净的示例上**通过**。
2. 临时在 `tests/example.test.ts` 中加一个深层 import（例如 `import { thing } from "../lib/impl"`）。再次运行 `lint:boundaries`；它必须**失败**并报 `tests-through-entrypoints`。
3. 还原深层 import。再运行一次，它必须**通过**。

**完成标准：** 你观察到了一次通过、然后深层 import 时失败、然后再次通过。如果第 2 步没有失败，规则没有正确接入，完成前先修好。如果运行报告 0 个模块被巡航，dependency-cruiser 无法解析项目的 TypeScript 版本：`npx depcruise --info` 显示支持的版本范围。

### 7. 记录约定

在 **packages 文件夹里**（`<packages-root>/README.md`，挨着它管理的 packages）写一个 `README.md`，覆盖：`src/packages/<name>/` 布局（入口点在根目录，`lib/` 放 implementation，`tests/` 放测试）、「只通过 package 的入口点（它的根文件）import」，以及如何运行 `lint:boundaries`。**明确劝退 barrel 文件**：暴露多个小入口点，而不是通过一个 index 重新导出整棵子树。控制在可复制片段加四条规则各一段话。

然后从仓库的代理指令文件（`CLAUDE.md` 如果存在，否则 `AGENTS.md`，两者都不存在则创建 `AGENTS.md`）添加一个指向它的**上下文指针**。一行就够，例如 `Packages are deep modules: see [src/packages/README.md](./src/packages/README.md) before adding or importing one.` 这能让代理发现边界规则，而不是被它绊倒。

**完成标准：** `<packages-root>/README.md` 存在并劝退 barrel，仓库的 `CLAUDE.md`/`AGENTS.md` 链接到它。

## 说明

- 配置里的 `$1` 反向引用（dependency-cruiser 的分组匹配）让一个 package 能触达自己的内部，而外部不能。不要把它们拍平成每个 package 单独的规则。
- 公共与私有由**深度**决定：package 的根文件是入口点；子文件夹里的任何东西都是私有的。约定的子文件夹是 `lib/`（implementation）和 `tests/`，但规则并不硬编码它们：任何子文件夹都是私有的，所以新文件夹永远不需要改配置。添加入口点就是添加一个根文件（不是 barrel）。
- package 是**扁平的**：根目录下只有一层直接子项。一个 package 的内部可以任意嵌套；一个 package 不能包含另一个 package。
- 使用 `.cjs`（不是 `.js`），这样配置里的 `module.exports` 即使在 `"type": "module"` 仓库里也能工作。
