# Guides

一个 Guide 是一个任务，标题按开发者搜索它的方式来起："Add retries to a fetch call"、"Test code that uses X"。Guide 把读者从搜索带进来，服务那些已经知道想做什么的开发者。

## 选择主题

从真实问题中取主题：issue、讨论、聊天、搜索词。通过走查 API 选出来的主题应该放在 Reference 里。

## 形状

1. **最终结果**，用一两行说明。
2. **它假设什么**：链接到读者需要的 Learn section。
3. **带代码的步骤。** 每一步是一个动作和它的代码。
4. **完整结果**：完整的、已检查的示例，长的地方用折叠。

quick start 有同样的形状。它的最终结果是某种模式下的第一段可运行代码，并且它不假设任何 Learn section。

Guide 不解释任何概念。每个概念都链接到它在 Learn 中的家，每次提到导出都链接到它在 Reference 中的条目（见 [`links.md`](links.md)）。
