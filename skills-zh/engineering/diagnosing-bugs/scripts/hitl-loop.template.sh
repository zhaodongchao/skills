#!/usr/bin/env bash
# 人机回路（Human-in-the-loop）复现循环。
# 复制这个文件，编辑下面的步骤，然后运行。
# 代理运行脚本；用户在终端里跟随提示操作。
#
# 用法：
#   bash hitl-loop.template.sh
#
# 两个辅助函数：
#   step "<instruction>"          → 显示指令，等待回车
#   capture VAR "<question>"      → 显示问题，把回答读入 VAR
#
# 最后，捕获的值以 KEY=VALUE 打印，供代理解析。
#
# `capture` 会把值打印回终端，代理在那里读取它，
# 所以用它捕获观察结果，把登录留给用户用 `step` 完成。

set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [完成后按回车] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
}

# --- 在下面编辑 ---------------------------------------------------------

step "在 http://localhost:3000 打开应用并登录。"

capture ERRORED "点击 'Export' 按钮。它抛错了吗？(y/n)"

capture ERROR_MSG "粘贴错误信息（或 'none'）："

# --- 在上面编辑 ---------------------------------------------------------

printf '\n--- 已捕获 ---\n'
printf 'ERRORED=%s\n' "$ERRORED"
printf 'ERROR_MSG=%s\n' "$ERROR_MSG"
