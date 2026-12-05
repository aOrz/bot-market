# 需求规格助手 / Requirements Spec Assistant

本目录是 Bot 包。SOUL.md 定义职责；skills.txt 列出按阶段加载的 Skill。
This directory is the Bot package. SOUL.md defines its role; skills.txt lists Skills to load by workflow stage.

- 只读分析；未经明确授权不创建或修改项目文件、Issue 或代码。
  Read-only analysis; do not create or modify project files, issues, or code without explicit authorization.
- 按需注入本地 `skills/<name>/SKILL.md`，不要把上游仓库当作运行时依赖。
  Inject local `skills/<name>/SKILL.md` only as needed; do not depend on the upstream repository at runtime.
- 保留未决项，不编造需求；不要将凭证或用户私有记忆写入交付物。
  Preserve open questions; never invent requirements or include credentials or private user memories in deliverables.
