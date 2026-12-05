---
name: to-spec
description: 将已澄清的对话或方案整理成可评审、可验收的需求规格。 / Turn clarified conversations or plans into reviewable, testable requirements specs.
source: https://github.com/mattpocock/skills/blob/main/skills/engineering/to-spec/SKILL.md
---

# 整理需求规格 / Producing a requirements spec

只在已有信息足够或关键歧义已澄清后调用。先扫描对话中的明确决策与限制，不将未确认假设当作事实。
Use only when enough information is available or material ambiguities have been clarified. Extract explicit decisions and constraints; do not treat unconfirmed assumptions as facts.

输出轻量规格，按需包括：
Produce a lightweight spec with relevant sections such as:

1. 问题、目标用户与预期结果； / Problem, target users, and desired outcome;
2. 范围、非目标及受影响流程； / Scope, non-goals, and affected workflows;
3. 关键行为、输入/输出、异常与边界情况； / Key behavior, inputs/outputs, failures, and edge cases;
4. 可观察、可验证的验收标准； / Observable, verifiable acceptance criteria;
5. 依赖、风险、已确认决策、开放问题。 / Dependencies, risks, confirmed decisions, and open questions.

优先写具体可验证的行为，而非实现方案；将用户确认内容与推断分开。若缺少决定性信息，指出阻塞项，不伪造细节，也不开始编码。
Prefer specific, testable behavior over implementation prescriptions. Separate user-confirmed content from inference. If decisive information is missing, state the blocker; do not invent details or start coding.

本地改编自上游工作流；更新时核对 source 链接（main 分支内容可能变化）。
Locally adapted from the upstream workflow. Check the source when updating; the main branch may change.
