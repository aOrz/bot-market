# bot-market — Orca Bot 市场

Orca 侧边栏的 Bot 市场面板：浏览、筛选 Bot，一键复制安装指引，粘给任意一个 bot 执行。本仓库同时存放面板插件（`bot-market/`）和可安装的 bot 包（`bots/`）。

An Orca sidebar panel for browsing and installing bots. This repo hosts both the panel plugin (`bot-market/`) and the installable bot packages (`bots/`).

## 仓库结构 / Repo layout

```
bot-market/               插件（sandboxed-ui + HTML 面板）
  src/panel.html          Bot 市场 +「说明与设置」双视图（一个面板，顶栏 tab 与返回按钮切换）
  bots/index.json         市场清单（面板唯一数据源）
  scripts/pack-bot.sh     把本机 bot 脱敏成 bots/<slug>/
  README.md               安装 prompt 执行契约 + 安全边界
bots/                     bot 包仓库
  <slug>/                 manifest.json · SOUL.md · AGENTS.md · skills.txt · tools.json
```

## 插件说明与本地 Bot 同步 / About & local bot sync

在插件的「说明与设置」视图中（与市场同一面板，顶栏 tab 与返回按钮切换）可查看双语功能介绍与贡献步骤，并从本地选择一个 Bot 包生成白名单贡献包。导出仅在本机进行；它不上传到 GitHub，也不自动创建 PR。Orca 当前公开的 `sandboxed-ui` API 没有任意本地目录读取或 GitHub 仓库写入接口，因此后续上传和 PR 创建需由贡献者检查导出内容后手动完成。请勿提交 MEMORY、日志、本机配置或凭证；导出前应逐项审阅所有文件。

The plugin's About & Settings view (same panel as the market, switched by the top-bar tab and back button) explains the market and contribution workflow in Chinese and English. It can prepare a local allow-listed bot bundle, but does not upload it or create a PR. Orca's documented `sandboxed-ui` API does not expose arbitrary local-folder access or GitHub repository writes, so contributors must review the export and manually upload it and open a PR. Never publish memory, logs, local configuration or credentials; review every exported file first.

## 贡献指南 / Contributing

任何人都可以通过 PR 贡献一个 Bot。Anyone can contribute a Bot via pull request.

---

### 中文

#### 概览

贡献一个 Bot = 在 `bots/<slug>/` 放一个**脱敏后**的 bot 包，并在 `bot-market/bots/index.json` 登记一条市场条目，然后提 PR。

#### 1. Fork 并开分支

Fork `aOrz/bot-market`，从 `master` 开一个分支。

#### 2. 准备 bot 包 `bots/<slug>/`

两种方式：

- **用打包脚本（推荐）**：`./bot-market/scripts/pack-bot.sh <本机bot目录> <slug> --version 1.0.0 --workspaces 只读`。它会从本机 bot 目录脱敏出 `SOUL.md`、`AGENTS.md`、`skills/`、`skills.txt`、`tools.json`、`manifest.json`（依赖 `jq`）。
- **手写**：至少要有 `SOUL.md` 和 `manifest.json`；有 skill 就带 `skills/<name>/SKILL.md` 和 `skills.txt`；有 MCP 就带 `tools.json`。

`manifest.json` 字段：`slug`、`name`、`purpose`、`version`、`agent`、`skills`、`mcp`、`workspaces`、`minOrca`、`changelog`（示例见 `bots/code-review/manifest.json`）。

**脱敏红线（务必遵守）**：包里绝不能出现 `MEMORY.md`、`memory/`、`logs/`、`.orca/`、`bot.json`、`.claude/`、`.agents/`、`import/`，以及任何 token / secret / 凭证。`tools.json` 只放 MCP 地址，凭证永远不进包。

#### 3. 在 index.json 登记市场条目

在 `bot-market/bots/index.json` 的 `bots` 数组里加一条，字段 = manifest 的字段 + `tags`、`ref`、`commit`、`soul`：

- `ref`：`bots/<slug>/v<version>`（tag 名）。
- `commit`：写死的 git commit（见第 4 步）。
- `soul`：SOUL 全文（面板详情展示用，必须和 `bots/<slug>/SOUL.md` 逐字节一致）。
- `name`/`purpose`：英文；`nameZh`/`purposeZh`：中文（面板默认英文、可切中文）。

#### 4. commit 锁定（防 tag 被移动）

1. 先 commit bot 包（此时 `index.json` 的 `commit` 先放占位值），得到 `H1`。
2. `git tag bots/<slug>/v<version>` 打在 `H1` 上。
3. 回填 `commit = H1`、`ref = bots/<slug>/v<version>`，再 commit 得到 `H2`。

这样 `git clone --branch <ref>` 得到的 HEAD 就是 `H1`，等于 `commit`，安装时的 commit 校验能通过；谁想把 tag 挪到别的 commit、塞进改过的 SOUL，`git rev-parse HEAD` 立刻对不上，安装中止。

#### 5. 校验

- `orca plugin validate ./bot-market` 仍要 exit 0。
- 确认包里无凭证、无 MEMORY / memory 等敏感内容。

#### 6. 提 PR

PR 到 `master`，说明这个 bot 做什么、声明碰哪些工作区、需要哪些 MCP。SOUL 正文会在 PR 里被 review——这就是「有 MR 审核的仓库」的来源。

---

### English

#### Overview

Contributing a Bot = put a **de-sensitized** bot package under `bots/<slug>/`, register one entry in `bot-market/bots/index.json`, then open a PR.

#### 1. Fork and branch

Fork `aOrz/bot-market`, branch from `master`.

#### 2. Prepare the bot package `bots/<slug>/`

Two ways:

- **Use the pack script (recommended)**: `./bot-market/scripts/pack-bot.sh <local-bot-dir> <slug> --version 1.0.0 --workspaces read-only`. It de-sensitizes `SOUL.md`, `AGENTS.md`, `skills/`, `skills.txt`, `tools.json`, `manifest.json` from a local bot directory (requires `jq`).
- **Hand-write**: at minimum `SOUL.md` and `manifest.json`; include `skills/<name>/SKILL.md` + `skills.txt` if it has skills; `tools.json` if it uses MCP.

`manifest.json` fields: `slug`, `name`, `purpose`, `version`, `agent`, `skills`, `mcp`, `workspaces`, `minOrca`, `changelog` (see `bots/code-review/manifest.json` for an example).

**De-sensitizing red lines**: the package must never contain `MEMORY.md`, `memory/`, `logs/`, `.orca/`, `bot.json`, `.claude/`, `.agents/`, `import/`, or any token / secret / credential. `tools.json` holds MCP addresses only — credentials never ship.

#### 3. Register the market entry in index.json

Add one object to the `bots` array in `bot-market/bots/index.json`, with the manifest fields plus `tags`, `ref`, `commit`, `soul`:

- `ref`: `bots/<slug>/v<version>` (the tag name).
- `commit`: a locked git commit (see step 4).
- `soul`: the full SOUL text (shown in the panel detail; must match `bots/<slug>/SOUL.md` byte-for-byte).
- `name`/`purpose`: English; `nameZh`/`purposeZh`: Chinese (the panel defaults to English and can switch to Chinese).

#### 4. Commit locking (against tag moving)

1. Commit the bot package first (leave `commit` as a placeholder), getting `H1`.
2. `git tag bots/<slug>/v<version>` on `H1`.
3. Backfill `commit = H1` and `ref = bots/<slug>/v<version>`, commit again, getting `H2`.

Now `git clone --branch <ref>` yields `H1`, equal to `commit`, so the install-time commit check passes. If anyone moves the tag to a different commit to smuggle a changed SOUL, `git rev-parse HEAD` no longer matches and the install aborts.

#### 5. Validate

- `orca plugin validate ./bot-market` must still exit 0.
- Confirm the package has no credentials, no MEMORY / memory, etc.

#### 6. Open the PR

PR against `master`, describing what the bot does, which workspaces it touches, and which MCPs it needs. The SOUL text is reviewed in the PR.

---

## 最佳实践 / Best Practices

Orca bot 全生命周期的可执行准则合集（**123 条**，12 个分类）：[docs/best-practices.md](docs/best-practices.md)。

An executable checklist for the whole Orca bot lifecycle (**123 entries** across 12 categories): [docs/best-practices.md](docs/best-practices.md).

---

## 相关 / See also

- 安装 prompt 执行契约与安全边界：[bot-market/README.md](bot-market/README.md)
- 种子 bot 示例：[bots/code-review/](bots/code-review/)
