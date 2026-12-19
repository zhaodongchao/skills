# 中文版同步基线

本文件记录 `skills-zh/` 译文所依据的英文上游 commit。同步脚本 `scripts/sync-zh-check.sh` 用它作为对比起点，只处理此基线之后上游 `skills/` 的变更。

## 当前基线

```txt
baseline: 6634aff3416b6cd9cc6ac825ab68349096ff35eb
upstream: https://github.com/mattpocock/skills.git
branch:   main
synced:   2026-12-19
```

含义：中文版已同步至上游 `6634aff`（GitLab `glab mr note create` 命令修正）。此前依据 `349eb10` 全量翻译，并已应用该次增量修正。

## 同步操作

1. 抓取上游：`git fetch upstream`
2. 检查待同步项：`bash scripts/sync-zh-check.sh`
3. 脚本会列出新增、修改、删除三类文件，并打印相对基线的 diff。
4. 按 diff 更新 `skills-zh/` 对应文件，遵守 `GLOSSARY-ZH.md` 的术语约定。
5. 校验通过后，把本文件的 `baseline` 更新为当前 `upstream/main`：

   ```bash
   NEW=$(git rev-parse upstream/main)
   # 用文本编辑器把 baseline 一行替换为：$NEW
   # 同时把 synced 改为当天日期
   ```

6. 提交并推送 `zhaodc_skill` 分支。

## 更新基线时同步做的事

- 每次同步完成必须更新 `baseline`，否则下次会对已处理过的变更重复报警。
- 更新 `synced` 日期，便于追溯。
- 若上游新增了 skill，记得在对应 bucket 的 `README.md` 和根 `README.md` 里补条目。
