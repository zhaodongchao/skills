#!/usr/bin/env bash
# 中文版同步检查：列出上游 skills/ 自基线以来的变更，供人工据此更新 skills-zh/。
# 用法：bash scripts/sync-zh-check.sh
# 前置：git fetch upstream

set -euo pipefail

# 定位仓库根目录，保证从任意目录调用都正确
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

BASE_FILE="skills-zh/SYNC-BASE.md"
UPSTREAM_REF="${UPSTREAM_REF:-upstream/main}"

# 从基线文件里读取 40 位 commit SHA
BASE="$(grep -oE '[0-9a-f]{40}' "$BASE_FILE" | head -n 1 || true)"
if [ -z "$BASE" ]; then
  echo "错误：$BASE_FILE 中没有找到 40 位 commit SHA。" >&2
  exit 1
fi

if ! git rev-parse --verify "$UPSTREAM_REF" >/dev/null 2>&1; then
  echo "错误：找不到 $UPSTREAM_REF。请先运行 git fetch upstream。" >&2
  exit 1
fi

echo "基线：$BASE"
echo "上游：$UPSTREAM_REF ($(git rev-parse --short "$UPSTREAM_REF"))"
echo "本检查只处理 skills/ 目录，中文版独有的 GUIDE.md、README.md 等不受影响。"
echo "------------------------------------------------------------"

# 取得 skills/ 下的变更清单（name-status 格式）
CHANGES="$(git diff --name-status "$BASE" "$UPSTREAM_REF" -- skills/)"

if [ -z "$CHANGES" ]; then
  echo "无变更：skills/ 自基线以来没有改动，中文版无需同步。"
  exit 0
fi

# 按状态分类统计
ADDED=0; MODIFIED=0; DELETED=0; RENAMED=0
while IFS=$'\t' read -r status path rest; do
  case "$status" in
    A*) ADDED=$((ADDED+1)) ;;
    M*) MODIFIED=$((MODIFIED+1)) ;;
    D*) DELETED=$((DELETED+1)) ;;
    R*) RENAMED=$((RENAMED+1)) ;;
  esac
done <<< "$CHANGES"

echo "变更统计：新增 $ADDED，修改 $MODIFIED，删除 $DELETED，重命名 $RENAMED"
echo "------------------------------------------------------------"

# 逐条列出待办动作，把英文路径映射到中文路径
while IFS=$'\t' read -r status path rest; do
  zh_path="skills-zh/${path#skills/}"
  case "$status" in
    A*)
      echo "[新增] $path"
      echo "       动作：新建 $zh_path 并翻译（配置类文件如 openai.yaml 直接复制）"
      ;;
    M*)
      echo "[修改] $path"
      echo "       动作：按下方 diff 更新 $zh_path 的对应段落"
      ;;
    D*)
      echo "[删除] $path"
      echo "       动作：删除 $zh_path，并从相关 README.md 移除条目"
      ;;
    R*)
      echo "[重命名] $path -> $rest"
      echo "       动作：核对 $zh_path 是否需要改名或移动"
      ;;
  esac
done <<< "$CHANGES"

echo "------------------------------------------------------------"
echo "变更 diff（供翻译参考）："
echo "------------------------------------------------------------"
git diff "$BASE" "$UPSTREAM_REF" -- skills/
