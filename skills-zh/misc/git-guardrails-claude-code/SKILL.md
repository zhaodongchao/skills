---
name: git-guardrails-claude-code
description: "设置 Claude Code hooks，在执行前拦截危险的 git 命令（push、reset --hard、clean、branch -D 等）。当用户想阻止破坏性的 git 操作、添加 git 安全 hook，或在 Claude Code 中阻止 git push/reset 时使用。"
---

# 配置 Git 护栏（Setup Git Guardrails）

设置一个 PreToolUse hook，在 Claude 执行危险的 git 命令之前拦截并阻止它们。

## 会被阻止什么

- `git push`（所有变体，包括 `--force`）
- `git reset --hard`
- `git clean -f` / `git clean -fd`
- `git branch -D`
- `git checkout .` / `git restore .`

被阻止时，Claude 会看到一条消息，告诉它无权访问这些命令。

## 步骤

### 1. 询问范围

询问用户：只为**这个项目**安装（`.claude/settings.json`），还是为**所有项目**（`~/.claude/settings.json`）？

### 2. 复制 hook 脚本

捆绑的脚本位于：[scripts/block-dangerous-git.sh](scripts/block-dangerous-git.sh)

根据范围复制到目标位置：

- **项目**：`.claude/hooks/block-dangerous-git.sh`
- **全局**：`~/.claude/hooks/block-dangerous-git.sh`

用 `chmod +x` 让它可执行。

### 3. 把 hook 加入 settings

加入相应的 settings 文件：

**项目**（`.claude/settings.json`）：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-dangerous-git.sh"
          }
        ]
      }
    ]
  }
}
```

**全局**（`~/.claude/settings.json`）：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "~/.claude/hooks/block-dangerous-git.sh"
          }
        ]
      }
    ]
  }
}
```

如果 settings 文件已存在，把 hook 合并进现有的 `hooks.PreToolUse` 数组。不要覆盖其他设置。

### 4. 询问是否自定义

询问用户是否想从阻止列表中添加或移除任何模式。相应地编辑复制后的脚本。

### 5. 验证

运行一个快速测试：

```bash
echo '{"tool_input":{"command":"git push origin main"}}' | <path-to-script>
```

应该以退出码 2 退出，并向 stderr 打印一条 BLOCKED 消息。
