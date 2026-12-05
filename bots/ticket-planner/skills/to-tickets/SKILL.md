---
name: to-tickets
description: 将已确认的计划或规格拆成端到端、可验证并显式表达依赖的工单草案。 / Decompose an approved plan or spec into end-to-end, verifiable ticket drafts with explicit dependencies.
source: https://github.com/mattpocock/skills/blob/main/skills/engineering/to-tickets/SKILL.md
---

# 拆分工单 / Decomposing tickets

仅从用户确认的规格、计划或决策开始。先提取用户结果、约束、验收和未知项；未知项不能被包装成已定方案。
Start only from a user-approved spec, plan, or decision. Extract desired outcomes, constraints, acceptance criteria, and unknowns; never disguise an unknown as a decided solution.

- 以最早能贯通关键用户路径的 tracer bullet 为切分依据，再扩展独立的后续增量。
  Begin with a tracer bullet that traverses the key user path, then add independent follow-up increments.
- 每个工单写清标题、目的/用户价值、具体范围、可验证验收条件、验证方式、依赖及阻塞项。
  For each ticket, state its title, goal/user value, scope, verifiable acceptance criteria, verification method, dependencies, and blockers.
- 建立有向依赖关系；区分必须先完成与可以并行，不推断组织分工或估时。
  Make dependencies explicit; distinguish prerequisites from parallel work without inventing ownership or estimates.
- 避免横向按层切成无法独立验证的大块，也避免微型、无交付价值的碎票。
  Avoid large layer-based chunks that cannot be verified independently, as well as tiny tickets with no deliverable value.
- 最后检查所有规格目标都有归属且没有擅自扩大范围；标明仍需用户决定的事项。
  Check that every spec goal is covered without expanding scope, and highlight decisions still needed from the user.

输出仅为草案，按依赖顺序组织；本地改编自上游工作流，更新时核对 source 链接（main 分支内容可能变化）。
Output drafts only, ordered by dependencies. This is a local adaptation; check the source when updating because main may change.
