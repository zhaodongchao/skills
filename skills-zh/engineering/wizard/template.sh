#!/usr/bin/env bash
#
# 向导（wizard）带领人类一步步完成一套手工流程。
# 由 /wizard skill 生成。
#
# "STAGES" 标记之上的所有内容都是向导库：不要手改它。
# 在标记之下编写每个步骤的 stage。

set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────
# 向导库：令人愉快、一致的 UX，每个向导都相同。
# ──────────────────────────────────────────────────────────────────────────

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  BOLD=$(tput bold || true); DIM=$(tput dim || printf '\033[2m'); RESET=$(tput sgr0 || true)
  BLUE=$(tput setaf 4 || true); GREEN=$(tput setaf 2 || true); YELLOW=$(tput setaf 3 || true)
else
  BOLD=""; DIM=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""
fi

# 编写者在 stages 区块顶部设置这个值。
TOTAL_STAGES=0

_STAGE_INDEX=0
ENV_FILE="${ENV_FILE:-.env}"
WRITTEN_ENV=()    # 本次运行写入 ENV_FILE 的 KEY
WRITTEN_SECRET=() # 本次运行设置的 secret NAME
SKIPPED=()        # 没能完成的事（例如缺少 gh）

# _clear 清空终端，让屏幕上只有当前步骤。输出不是终端时为空操作，
# 这样通过管道记录的日志仍然可读。
_clear() {
  [[ -t 1 ]] || return 0
  if command -v tput >/dev/null 2>&1 && tput clear 2>/dev/null; then return 0; fi
  printf '\033[2J\033[3J\033[H'
}

# banner "Title" 显示开场画面：这个向导做什么。
banner() {
  _clear
  printf '\n%s%s  %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
  printf '%s  共 %s 个阶段%s\n\n' "$DIM" "$TOTAL_STAGES" "$RESET"
  printf '%s  你来操作浏览器；本向导会确切告诉你该做什么，并\n' "$DIM"
  printf '  捕获你复制回来的值。随时按 Ctrl-C 停止并稍后重新运行，\n'
  printf '  因为它记得已经保存的值。%s\n' "$RESET"
  pause "准备好了吗？"
}

# stage "Name" 清屏，然后宣布一个阶段并显示进度。
# 清屏让屏幕上只保留当前步骤。
stage() {
  _clear
  _STAGE_INDEX=$((_STAGE_INDEX + 1))
  printf '\n%s%s▸ 阶段 %s/%s · %s%s\n' \
    "$BOLD" "$BLUE" "$_STAGE_INDEX" "$TOTAL_STAGES" "$1" "$RESET"
}

# say "..." 打印一行普通说明。
say()  { printf '  %s\n' "$1"; }
# step "..." 是带编号感的一步，人类在浏览器里执行的动作。
step() { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$1"; }
note() { printf '  %s%s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s⚠ %s%s\n' "$YELLOW" "$1" "$RESET"; }

# open_url URL 在人类的浏览器中打开它，跨平台，包括 WSL。
open_url() {
  local url="$1"
  printf '  %s↗ 正在打开%s %s\n' "$GREEN" "$RESET" "$url"
  { if   command -v wslview     >/dev/null 2>&1; then wslview "$url"
    elif command -v explorer.exe >/dev/null 2>&1; then explorer.exe "$url"
    elif command -v xdg-open    >/dev/null 2>&1; then xdg-open "$url"
    elif command -v open        >/dev/null 2>&1; then open "$url"
    else false; fi
  } >/dev/null 2>&1 || warn "打不开浏览器，请手动访问：$url"
}

# pause "msg" 等待人类确认他们完成了手工部分。
pause() {
  printf '  %s%s%s ' "$DIM" "${1:-按回车继续}" "$RESET"
  read -r _ || true
}

# confirm "question" 是一个 y/N 门；回答 yes 时返回成功。
confirm() {
  local reply=""
  printf '  %s? %s [y/N] ' "$YELLOW" "$1"
  read -r reply || true
  [[ "$reply" =~ ^[Yy] ]]
}

# _existing KEY：KEY 在 ENV_FILE 中的当前值（如果有），还原 write_env 的单引号
# 或普通 dotenv 双引号值。KEY 未保存时返回 1，已保存但无法解码时返回 2，
# 以便调用方重新询问。
_existing() {
  [[ -f "$ENV_FILE" ]] || return 1
  local line value sq="'\\''"; line=$(grep -E "^${1}=" "$ENV_FILE" | tail -n1) || return 1
  value="${line#*=}"
  if [[ "$value" == \'*\' ]]; then value="${value:1:${#value}-2}"; value="${value//"$sq"/\'}"
  elif [[ "$value" == \"*\" ]]; then
    value="${value:1:${#value}-2}"
    [[ "$value" == *[\\\$\"]* ]] && return 2   # 转义、$ 或 "：无法安全解码，重新询问
  fi
  printf '%s' "$value"
}

# ask KEY "Prompt" 把一个值读入 $KEY。重新运行时提供已有的 .env 值作为
# 默认值（回车保留）。可见输入（非 secret），用 Readline 编辑。
# 在 EOF 且无输入时失败。已保存但无法解码的值必须重新输入：
# 直接回车会再次提示。
ask() {
  local key="$1" prompt="$2" current input s=$'\001' e=$'\002' p rc=0 existing_rc=0
  current=$(_existing "$key") || existing_rc=$?
  # Readline 需要用 \001..\002 包裹颜色码来定位光标。
  p="  $s$BOLD$e$prompt$s$RESET$e "
  [[ -n "$current" ]] && p+="$s$DIM$e[回车保留当前值]$s$RESET$e "
  while :; do
    input=""
    read -e -r -p "$p" input || rc=1
    (( existing_rc == 2 && !rc )) && [[ -z "$input" ]] || break
    warn "无法读取 $ENV_FILE 中已保存的 $key，请重新输入"
  done
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# ask_secret KEY "Prompt" 与 ask 类似，但输入是隐藏的。
ask_secret() {
  local key="$1" prompt="$2" current input rc=0 existing_rc=0
  current=$(_existing "$key") || existing_rc=$?
  while :; do
    if [[ -n "$current" ]]; then
      printf '  %s%s%s %s[回车保留当前值]%s ' "$BOLD" "$prompt" "$RESET" "$DIM" "$RESET"
    else
      printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
    fi
    input=""
    read -rs input || rc=1
    printf '\n'
    (( existing_rc == 2 && !rc )) && [[ -z "$input" ]] || break
    warn "无法读取 $ENV_FILE 中已保存的 $key，请重新输入"
  done
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# write_env KEY VALUE 把 KEY='VALUE' 幂等地 upsert 进 ENV_FILE（替换任何已有行）
# 并设置 $KEY。创建 ENV_FILE 时权限为 0600；通过符号链接写入并保留现有文件
# 的权限。
write_env() {
  local key="$1" value="$2" tmp sq="'\\''"
  [[ -e "$ENV_FILE" ]] || (umask 077 && : > "$ENV_FILE")
  tmp=$(mktemp)
  grep -vE "^${key}=" "$ENV_FILE" > "$tmp" || true
  printf "%s='%s'\n" "$key" "${value//\'/$sq}" >> "$tmp"
  cat "$tmp" > "$ENV_FILE"
  rm -f "$tmp"
  printf -v "$key" '%s' "$value"
  WRITTEN_ENV+=("$key")
  printf '  %s✓ 已写入%s %s → %s\n' "$GREEN" "$RESET" "$key" "$ENV_FILE"
}

# set_secret NAME VALUE 通过 gh 设置 GitHub Actions 仓库 secret。
# gh 不可用或未认证时回退为警告（并记录下来）。
set_secret() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if printf '%s' "$value" | gh secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ 已设置%s GitHub secret %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub secret $name（手动设置：gh secret set $name）")
  warn "跳过 GitHub secret $name：gh 未就绪，稍后设置"
}

# set_var NAME VALUE 设置 GitHub Actions 仓库变量（非 secret）。
set_var() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if gh variable set "$name" --body "$value" >/dev/null 2>&1; then
      printf '  %s✓ 已设置%s GitHub variable %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub variable $name")
  warn "跳过 GitHub variable $name：gh 未就绪，稍后设置"
}

# finish 清屏，然后显示所有已配置内容的收尾总结。
finish() {
  _clear
  printf '\n%s%s  ✓ 配置完成%s\n' "$BOLD" "$GREEN" "$RESET"
  (( ${#WRITTEN_ENV[@]} ))    && note "已写入 ${#WRITTEN_ENV[@]} 个值到 $ENV_FILE：${WRITTEN_ENV[*]}"
  (( ${#WRITTEN_SECRET[@]} )) && note "已设置 ${#WRITTEN_SECRET[@]} 个 GitHub secret：${WRITTEN_SECRET[*]}"
  if (( ${#SKIPPED[@]} )); then
    printf '\n'; warn "仍需手工完成："
    for s in "${SKIPPED[@]}"; do note "  - $s"; done
  fi
  printf '\n'
}

# ──────────────────────────────────────────────────────────────────────────
# STAGES：编写这一节。人类采取的每一步一个 stage()。
# 替换下面的示例。设置 TOTAL_STAGES 匹配你写的阶段数。
# 把所有 stage 放在 run_wizard 里，并保持最后一行不变：bash 会在第一个
# 提示之前解析整个文件，所以运行中途的编辑不会破坏它。
# ──────────────────────────────────────────────────────────────────────────

run_wizard() {

TOTAL_STAGES=1

banner "Stripe 配置"

# ── 示例阶段：替换为你的真实步骤 ──────────────────────────────────────────
stage "Stripe：API 密钥"
say "我们将获取你的 Stripe 测试密钥，并保存供本地开发 + CI 使用。"
open_url "https://dashboard.stripe.com/test/apikeys"
step "在 API keys 页面，复制 Publishable key（以 pk_test_ 开头）。"
ask STRIPE_PUBLISHABLE_KEY "粘贴 publishable key："
step "点击 Secret key 行上的 'Reveal test key'，然后复制。"
ask_secret STRIPE_SECRET_KEY "粘贴 secret key："
write_env STRIPE_PUBLISHABLE_KEY "$STRIPE_PUBLISHABLE_KEY"
write_env STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"
set_secret STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"   # CI 需要这个
# ──────────────────────────────────────────────────────────────────────────

finish
}

run_wizard "$@"; exit
