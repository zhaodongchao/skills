---
name: implement
description: "根据一份 spec 或一组票据实现一项工作。"
disable-model-invocation: true
---

实现用户在 spec 或票据中描述的工作。

如果用户传入了票据引用，从 issue tracker 获取它（以及它的 spec，如果有），并在开始前说明它的标题。如果引用有歧义，就问清楚。

尽可能在事先约定好的 seam 上调用 Skill 工具，参数为 "tdd"。

定期运行类型检查，定期运行单个测试文件，最后运行一次完整测试套件。

完成后，把你的工作提交到当前分支。

然后调用 Skill 工具，参数为 "code-review"，审查本次会话中产生的所有提交。把任何修复提交到其上。
