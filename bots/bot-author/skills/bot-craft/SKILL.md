---
name: bot-craft
description: 把一句话 brief 变成 SOUL.md、AGENTS.md 与 Skill 骨架时使用；用户说「写个 bot」「给它写 SOUL」「设计一个 skill」时触发。 / Use when turning a one-line brief into SOUL.md, AGENTS.md and a Skill skeleton.
source: docs/best-practices.md
---

# 从 brief 到 bot 定义 / From brief to bot definition

只在用户要「写或改 bot 定义」时加载；只要一句评价、只想装包时不要用。
Load only when the user wants bot definitions written or changed; skip it for a quick opinion or an install-only request.

## 1. 抽取 brief / Extract the brief

1. 记下名字与角色（角色是两个词能说完的活）。
   Capture the name and role (the job in two words).
2. 列出 3–6 种用户会输入的说法，作为 Skill 的触发语。
   List 3–6 phrasings the user will type; these become the Skill's triggers.
3. 划自治边界：哪些直接做，哪些只起草。发布、发消息、花钱、碰生产、联系他人，每次都要 owner 同意（BP-103）。
   Draw the autonomy line: what runs alone and what is draft-only. Publishing, sending, spending, touching production and contacting people need the owner's consent each time (BP-103).
4. 最多问三个问题，只问会改变结果的那三个；其余默认并写明假设。
   Ask at most three questions, only the ones that change the result; default the rest and state assumptions.

## 2. 写 SOUL.md / Write SOUL.md

- 第一人称，标题下第一段一句话目的（约 110 字符内，BP-1、BP-2）。
  First person; one-sentence purpose under the title, about 110 characters (BP-1, BP-2).
- 先写 `## Never` 划红线，再写 `## Purpose` 收口（BP-6）。
  Put `## Never` first, then close with `## Purpose` (BP-6).
- 高风险场景单设 serious mode：玩笑停、事实继续（BP-7）。
  Add a serious mode for high stakes: jokes stop, facts continue (BP-7).
- 对外产物（PR、邮件、客户页面）保持中性，不带人格（BP-8）。
  Keep external output (PRs, emails, client pages) neutral and persona-free (BP-8).
- 只读型 bot 把「只读、只报告」同时写进 SOUL 与 AGENTS（BP-9）。
  For read-only bots, write "read and report only" in both SOUL and AGENTS (BP-9).
- 双语版逐句中文 + 英文对应，并声明语言跟随用户（BP-10）。
  For bilingual versions, pair each Chinese line with an English line and state that the language follows the user (BP-10).

## 3. 写 AGENTS.md / Write AGENTS.md

- 只写可移植规则，不写本机路径、账号、密钥（BP-11）。
  Portable rules only; no machine paths, accounts or keys (BP-11).
- 一句话交代分工：SOUL 定义职责，skills.txt 按阶段列出 Skill（BP-12）。
  State the split in one line: SOUL defines the role, skills.txt lists Skills by stage (BP-12).
- 写明 Skill 从本地 `skills/<name>/SKILL.md` 注入，不把上游仓库当运行时依赖（BP-13）。
  State that Skills are injected from local `skills/<name>/SKILL.md`, not fetched from an upstream repo at runtime (BP-13).
- 保留未决项、不编造需求、不把私有内容写进交付物（BP-15）。
  Keep open questions open, never invent requirements, never put private content in deliverables (BP-15).

## 4. 写 Skill 骨架 / Write the Skill skeleton

- frontmatter 写 `name` 与覆盖触发场景的 `description`（BP-21、BP-25）。
  Frontmatter needs `name` and a `description` that covers trigger scenarios (BP-21, BP-25).
- 正文用编号步骤，每步给出输入、动作和可验证产出（BP-24）。
  Use numbered steps, each with input, action and a checkable output (BP-24).
- 开头写何时用、何时停；信息足够就停止追问（BP-26）。
  State when to use and when to stop; stop asking once information is enough (BP-26).
- 报告段要求不确定就说不知道，未实测不得声称已验证（BP-29）。
  Require "unknown" when unsure and forbid "verified" without an observed result (BP-29).

## 5. 交付前自检 / Pre-handoff check

- SOUL 是否短到能每次调用都重读而不浪费（BP-105）。
  Is the SOUL short enough to reread on every call without waste (BP-105)?
- AGENTS 是否没有任何本机信息。
  Does AGENTS contain zero machine-specific data?
- Skill 的每一步是否都能验收，且没有空话。
  Is every Skill step checkable and free of filler?
- 结果以文本块交回，交给用户自己安装、打包或登记。
  Return text blocks; the user installs, packs or lists them.

## 何时停止 / When to stop

用户确认定义可用了，或明确要求只改某一个文件时停止，不要顺手重写其余部分。
Stop when the user accepts the definitions or asks to change just one file; do not rewrite the rest unasked.
