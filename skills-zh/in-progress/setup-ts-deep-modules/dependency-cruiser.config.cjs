// @ts-check
// dependency-cruiser 的深模块强制规则。
//
// packages 根目录下的每个 package 都是一个深模块（DEEP MODULE）：大量行为
// 藏在一个小 interface 后面。package 的公共表面（PUBLIC SURFACE）是它的
// 入口点（ENTRY POINTS）：package 根目录的文件。Implementation 住在
// 子文件夹（SUBFOLDERS）里，是私有的（按约定 `lib/` 放实现，`tests/` 放测试，
// 不过任何子文件夹都是私有的）。一个 package 可以暴露多个小入口点
// （index.ts、client.ts、server.ts、……）；优先这样做，而不是一个巨大的
// barrel index。
//
// 你唯一需要编辑的地方是 PACKAGES_ROOT。

/** packages 住在哪里。每个 package 一个直接子目录（扁平，不嵌套）。 */
const PACKAGES_ROOT = "src/packages";

// --- 派生模式（无需编辑） ---------------------------------------------------
const R = PACKAGES_ROOT;
/**
 * 一个 package 的私有内部：嵌套在 package 子文件夹里的任何东西。
 * package 的根文件是它的入口点，不在这里匹配：
 * 它们保持可从外部 import。
 */
const PACKAGE_INTERNALS = `^${R}/[^/]+/[^/]+/`;

/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    {
      name: "entrypoint-boundary-from-app",
      comment:
        "应用/根代码可以 import package 的入口点（它的根文件），但不能 import 子文件夹里的任何东西。",
      severity: "error",
      from: { pathNot: `^${R}/` }, // importer 不在任何 package 内
      to: { path: PACKAGE_INTERNALS },
    },
    {
      name: "entrypoint-boundary-across-packages",
      comment:
        "一个 package 自己的文件可以自由相互 import，但只能通过入口点触达其他 package，永远不能触达它们的内部。",
      severity: "error",
      // importer 在 package ($1) 内，但不是测试文件
      from: { path: `^${R}/([^/]+)/`, pathNot: `^${R}/[^/]+/tests/` },
      to: {
        path: PACKAGE_INTERNALS,
        pathNot: `^${R}/$1/`, // 同一个 package → 包内自由
      },
    },
    {
      name: "tests-through-entrypoints",
      comment:
        "一个 package 的测试和其他人一样通过入口点使用它：可以 import 任何 package 的入口点和自己的 tests/ fixture，但永远不能 import 任何 package 的内部，连自己的也不行。",
      severity: "error",
      from: { path: `^${R}/([^/]+)/tests/` }, // 测试文件，在 package $1
      to: {
        path: PACKAGE_INTERNALS,
        pathNot: `^${R}/$1/tests/`, // 自己的 tests/ fixture → 允许
      },
    },
    {
      name: "tests-folder-is-private",
      comment:
        "一个 package 的 tests/ 文件夹只能从测试触达：其他任何东西都不能 import fixture。",
      severity: "error",
      from: { pathNot: `^${R}/[^/]+/tests/` }, // importer 本身不是测试
      to: { path: `^${R}/[^/]+/tests/` },
    },
    {
      name: "no-circular",
      comment: "不允许依赖环。如果想允许 packages 之外的环，把范围限定到 `^${R}/`。",
      severity: "error",
      from: {},
      to: { circular: true, viaOnly: { dependencyTypesNot: ["type-only"] } },
    },

    // --- 分层（可选，默认关闭） -------------------------------------------------
    // Interface 隐藏控制你如何（HOW）import（通过入口点）。
    // 分层控制哪些（WHICH）package 可以依赖哪些。在这里添加你自己的规则，例如：
    //
    // {
    //   name: "ui-may-not-depend-on-billing",
    //   severity: "error",
    //   from: { path: `^${R}/ui/` },
    //   to:   { path: `^${R}/billing/` },
    // },
  ],
  options: {
    doNotFollow: { path: "node_modules" },
    tsPreCompilationDeps: true,
    tsConfig: { fileName: "tsconfig.json" },
    enhancedResolveOptions: {
      extensions: [".ts", ".tsx", ".js", ".jsx", ".json"],
    },
  },
};
