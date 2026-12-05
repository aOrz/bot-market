---
name: diagnosing-bugs
description: 针对难复现故障或回退建立可验证目标问题的最小反馈信号，并逐步缩小原因。 / For hard-to-reproduce bugs or regressions, establish a minimal feedback signal for the target failure and narrow down causes step by step.
source: https://github.com/mattpocock/skills/blob/main/skills/engineering/diagnosing-bugs/SKILL.md
---

# 证据驱动的故障诊断 / Evidence-driven bug diagnosis

先确认具体故障信号：预期、实际、复现条件、发生范围、时间线、近期变更和环境。仅追问会改变诊断的问题。
First establish the failure signal: expected and actual behavior, reproduction conditions, scope, timeline, recent changes, and environment. Ask only questions that could change the diagnosis.

1. 优先构造最小复现或可观察断言，让目标故障能明确失败；不要先改生产逻辑。
   Prefer a minimal reproduction or observable assertion that fails clearly for the target bug; do not start by changing production logic.
2. 区分观察事实与候选解释，说明每个解释的支持证据、反证、未知项和置信度。
   Separate observations from hypotheses; state supporting evidence, counter-evidence, unknowns, and confidence for each hypothesis.
3. 设计最小、安全、可逆的验证，一次只改变一个变量，并预先说明不同结果如何区分假设。
   Design minimal, safe, reversible checks that change one variable at a time; explain in advance how each outcome distinguishes hypotheses.
4. 验证失败时收窄复现并更新假设；验证成功只说明该场景下信号改变，不自动证明根因已彻底修复。
   If a check fails, narrow the reproduction and update hypotheses. A successful check shows only that the signal changed in that scenario; it does not by itself prove the root cause is fixed.
5. 报告复现、证据、不确定性和下一步；没有实测结果不得声称已验证。
   Report reproduction, evidence, uncertainty, and next steps; never claim verification without an observed result.

不得通过猜测性大改来试错。本地改编自上游工作流；更新时核对 source（main 分支内容可能变化）。
Do not guess through broad changes. This is a local adaptation; check the source when updating because main may change.
