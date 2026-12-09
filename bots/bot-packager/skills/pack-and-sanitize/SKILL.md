---
name: pack-and-sanitize
description: 把本机 bot 目录脱敏打包成市场包时使用；用户说「打包这个 bot」「上架前脱敏」「检查包里有没有敏感内容」时触发。 / Use when a local bot directory must be sanitized into a market package.
source: docs/best-practices.md
---

# 脱敏打包 / Sanitize and pack

只在确实要把本机 bot 变成可发布包时使用；普通改 SOUL 或开 PR 不要加载。
Use only when a local bot really has to become a publishable package; do not load it for a normal SOUL edit or a PR.

## 1. 前置检查 / Preflight

1. 确认源目录有 `SOUL.md`，否则不是有效 bot 目录，停下。
   Confirm `SOUL.md` exists; otherwise it is not a valid bot directory — stop.
2. 读 `bot.json` 的 `agent`，确认是真实值；读不到就补，不要猜（BP-36）。
   Read `agent` from `bot.json` and confirm it is real; fix it if missing, never guess (BP-36).
3. 确认 `jq` 可用；缺依赖就说明并停止，不改用别的方式绕过脚本。
   Confirm `jq` is available; if missing, explain and stop instead of bypassing the script.

## 2. 打包 / Pack

```sh
bot-market/scripts/pack-bot.sh <bot-home> <slug> \
  --version 1.0.0 --workspaces <只读|可写> \
  --min-orca 1.4.248 --changelog "<一句更新记录>"
```

脚本幂等：重复运行会重建同一个输出目录（BP-32）。
The script is idempotent: rerunning rebuilds the same output directory (BP-32).

## 3. 红线核对 / Red-line check

逐项确认输出目录里没有这些东西（BP-34、BP-99）：

- 记忆文件与记忆目录 / memory files and directories
- 日志 / logs
- 本机配置目录与身份文件 / local config directory and identity file
- 注入式 agent 配置目录 / injected agent config directories
- 导入目录 / import directories
- 任何 token、secret、凭证值 / any token, secret or credential value

`tools.json` 只允许 MCP 的地址字段，登录交给使用者的本机命令（BP-33、BP-98）。
`tools.json` may hold MCP address fields only; login happens on the user's machine (BP-33, BP-98).

检查示例（命中即停）：

```sh
grep -RInE 'gh[pousr]_|github_pat_|sk-[A-Za-z0-9_-]{20,}|BEGIN [A-Z ]*PRIVATE KEY' bots/<slug>
grep -RInE '(memory|logs?|import)/|(bot\.json|MEMORY\.md|\.env)' bots/<slug>
```

## 4. 人工审阅 / Human review

1. `manifest.json` 十字段齐全：slug、name、purpose、version、agent、skills、mcp、workspaces、minOrca、changelog（BP-31）。
   All ten manifest fields present (BP-31).
2. `skills.txt` 与 `skills/` 目录一一对应。
   `skills.txt` matches the `skills/` directory one to one.
3. `SOUL.md` 与 `AGENTS.md` 不含本机路径、账号或真实记忆（BP-11）。
   SOUL and AGENTS contain no machine paths, accounts or real memory (BP-11).
4. 把自动导出当草稿，逐个文件看过再交付（BP-39）。
   Treat the export as a draft; inspect every file before handing off (BP-39).

## 5. 交付 / Hand off

输出包路径 + 已剔除项清单 + 仍需人工确认的项；市场登记交给 market-contributor。
Return the output path, the excluded list and any open questions; leave listing to market-contributor.

## 限制 / Limits

- 不提交、不打 tag、不改源 bot。
  Do not commit, tag or edit the source bot.
- 不把「脚本跑完了」当成「包是安全的」；语义敏感内容仍需人判断（BP-39）。
  "The script ran" is not "the package is safe"; semantic sensitivity still needs human judgment (BP-39).
