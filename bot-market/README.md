# Bot 市场（bot-market）

在 Orca 侧边栏浏览、筛选 Bot 市场，一键复制可粘贴给任意 bot 的安装指引。面板只做两件事：**展示** 与 **生成一段文本**，不读写磁盘、不执行命令、不联网（`fetch` 只能读插件自身的 `bots/index.json`）。

- 插件入口：`src/panel.html`（HTML 面板，`execution: sandboxed-ui`，无 capabilities）。
- 市场数据：`bots/index.json`（面板唯一数据源）。
- 双语字段：`bots/index.json` 的 `name`/`purpose` 是英文，`nameZh`/`purposeZh` 是中文；面板默认英文、可切中文。
- 打包脚本：`scripts/pack-bot.sh`（把本机 bot 目录脱敏成 `bots/<slug>/`）。

---

## 安装 prompt 的执行契约

「复制安装」按钮生成的那段 prompt 是给**任意一个 bot** 去执行的。执行方必须遵守下面的契约，任何一步失败就停下并说明原因。

### 1. 幂等

执行前先扫描 `~/.orca/bots/*/.orca/install-meta.json`，看有没有 `slug` 相同的记录：

- 有：提示「已装 vX，是否覆盖？」，等用户确认后才继续。
- 无：正常安装。

### 2. 原子性

- 先 `git clone --depth 1 --branch <ref>` 到 `/tmp/orca-bot-install`。
- clone 后 `cd /tmp/orca-bot-install/bots/<slug>`：SOUL、AGENTS 与 skills 都在包目录下，不在 clone 根。
- 全部校验通过（commit 校验、minOrca 校验、文件齐全）**之后**才落盘到新 bot 目录。
- 任何一步失败：清理 `/tmp/orca-bot-install`，汇报失败原因，不留半成品。

### 3. 不碰的东西

覆盖进新目录时，**绝对不要**：

- 动 `bot.json` 的 `id`（这是 bot 身份，动了等于换人）。
- 创建或覆盖 `MEMORY.md`、`memory/`（那是用户自己的记忆）。
- 动用户已有的 `.orca/bot-tools.json` 里**其他**工具（只新增本次的 MCP）。

### 4. minOrca 检查

先跑 `orca --version`，低于 manifest 声明的 `minOrca`（如 `1.4.248`）就停止并提示升级。

### 5. 首轮风险

如果新 bot 已经跑过首轮对话，覆盖 SOUL 之后要提示用户：**「新开一个会话才生效」**，因为 SOUL 只在会话启动时加载。

### 6. 错误边界

| 情况 | 处理 |
| --- | --- |
| 同名 bot 已存在 | 见「幂等」，提示是否覆盖，不静默覆盖 |
| 私有仓没权限（clone 失败 / 401 / 403） | 停下，提示先确认 git 凭证 |
| MCP 需要登录 | **不阻断**，列成待办，装完让用户逐个登录 |
| prompt 被改过 | commit 校验兜底：`git rev-parse HEAD` 必须是 `index.json.commit` |
| 市场数据过期 | 面板底部有市场数据版本号（`version` / `updatedAt`），过期就让用户刷新 |

---

## 安全边界（最重要）

- **prompt 只含引用，不含正文**：安装 prompt 里只有 `<ref>`、`<commit>`、`<repo>` 这些**引用**，SOUL/AGENTS 正文必须从仓库里 `git clone` 出来，绝不出现在复制出来的文本里。
- **SOUL 是「会指挥 agent 干活的文本」**：绝不能从市场页面直接复制进别人的机器。它只能来自有 MR 审核的私有仓，且用 commit 锁定（防 tag 被移动导致人格被换）。
- **tools.json 只放 MCP 地址**：凭证一律走本机 `orca bot tools connect`，永不进包。
- **打包脚本自动剔除敏感**：`scripts/pack-bot.sh` 会剔除 MEMORY.md、memory/、logs/、.orca/（含凭证）、bot.json（含 id 与凭证）、.claude/、.agents/、import/，并审查 CLAUDE.md。

---

## index.json.commit 如何生成、如何防 tag 被移动

`index.json` 里每个 bot 的 `commit` 是**写死的真实 git commit hash**，`ref` 是 `bots/<slug>/v<version>` 这个 tag 名。

生成链路（两段提交，解决「commit 不能写进自己所在的那次提交」的自指问题）：

1. 跑 `pack-bot.sh` 产出 `bots/<slug>/`，此时 `index.json` 的 `commit` 先放占位值。
2. `git commit`（含最终版 `bots/<slug>/`），得到 hash `H1`。
3. `git tag bots/<slug>/v<version>` 打在 **`H1`** 上。
4. 回填 `index.json` 的 `commit = H1`、`ref = bots/<slug>/v<version>`，再 `git commit` 得到 `H2`（这是当前 HEAD）。

这样保证：

- `git clone --depth 1 --branch <ref>` 得到的 HEAD 就是 `H1`，等于 `index.json.commit`，安装 prompt 里的 commit 校验能通过。
- `H1` 与 `H2` 之间只改了 `index.json`，所以 `bots/<slug>/` 内容在 `H1` 与 `H2` 完全一致 ——「最终仓库里 `bots/<slug>/` 的内容 == `index.json.commit` 指向的内容」成立。
- 谁想把 tag 挪到别的 commit 塞进改过的 SOUL，`git rev-parse HEAD` 立刻不等于 `commit`，安装中止。

---

## 打包脚本用法

```sh
# 把一个本机 bot 目录脱敏打包成 bots/code-review/
./scripts/pack-bot.sh ~/.orca/bots/pull-request-review code-review --version 1.0.0 --workspaces 只读

# 自定义
./scripts/pack-bot.sh <bot-home> <slug> \
  --version 1.0.0 --workspaces "只读" --min-orca 1.4.248 \
  --changelog "首版：从现有 CR bot 脱敏" --out /path/to/out
```

产出 `bots/<slug>/`：`manifest.json`、`SOUL.md`、`AGENTS.md`、`skills.txt`、`tools.json`，以及 `skills/<name>/SKILL.md`（有 skill 内容才带）。
