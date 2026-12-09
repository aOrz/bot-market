---
name: verify-and-slim
description: 核对说法与数字、找重复派活或重复读、降本、对齐版本与通信协议时使用；用户说「这个说法对吗」「查查有没有重复」「哪里在浪费」时触发。 / Use when verifying claims and numbers, finding duplicate dispatch or reads, cutting cost, and aligning versions and the comms protocol.
source: docs/best-practices.md
---

# 验伪与瘦身 / Verify and slim

只核对与建议，不改文件（BP-114）。
Verify and advise only; do not edit files (BP-114).

## 1. 验伪 / Falsify

每条结论必须占下面四类依据之一，并写明是哪一类：

- 逐字原文（引用到行）。
  Verbatim text, cited by line.
- 能跑的命令与输出。
  A runnable command and its output.
- 具体字段名或参数名。
  A concrete field or flag name.
- 完整枚举值，缺一不算过（BP-115）。
  A complete enum; a missing value fails (BP-115).

引用 CLI 前先跑 `--help`；文档里的旧参数可能已变（BP-116）。
Run `--help` before quoting a CLI; old docs may be stale (BP-116).

## 2. 复现数字 / Reproduce numbers

1. worker 说跑了 6/6，就自己重跑同一条命令（BP-120）。
   If a worker claims 6/6, rerun the same command yourself (BP-120).
2. 有界读取被截断时用 `--limit` / `--cursor` 翻页；仍拿不到就让它写文件回报路径（BP-121）。
   Paginate truncated reads with `--limit` / `--cursor`; if still short, ask for a file and its path (BP-121).
3. 瞬时值现查：`orca bot list`、automation 与 worker 数量都别写进文档（BP-117）。
   Query transient values live; never hardcode bot, automation or worker counts (BP-117).

## 3. 唯一事实源 / Single source of truth

- 同一口径只存一份完整版本，其他文件只放指针（BP-118）。
  Keep one full copy of each rule; other files hold pointers only (BP-118).
- 改完 grep 旧说法，并对着内容数标题里的「N 条 / N 种」（BP-119）。
  After a change, grep the old wording and recount the "N items" in headings (BP-119).
- 文档写核对基准版本，必要时对账 `orca --version`（BP-122）。
  Record the baseline version and reconcile it against `orca --version` when needed (BP-122).

## 4. 降本 / Cut cost

1. SOUL 是否短、Skill 是否只在需要时加载（BP-105）。
   Is the SOUL short and are Skills loaded only when needed (BP-105)?
2. 是否重复读同一文件或同一条命令输出（BP-108）。
   Are the same files or command outputs read repeatedly (BP-108)?
3. 长报告是否写成文件并只给路径（BP-107）。
   Are long reports files with a path, not chat dumps (BP-107)?
4. 定时任务是否有 `--precheck`，避免空转（BP-106）；并发是否按容量控制（BP-113）。
   Do schedules use `--precheck` to avoid idle runs (BP-106), and is concurrency capped to capacity (BP-113)?
5. MEMORY 是否只存跨会话稳定事实（BP-110）。
   Does memory hold only stable, cross-session facts (BP-110)?

## 5. 通信协议 / Comms protocol

- 回到唤醒处：`orca bot reply --text ...` 或本轮最终消息（BP-84）。
  Answer where woken: `orca bot reply --text ...` or the final message (BP-84).
- 只答一次、只答所问，不发感谢或确认；每次 send/reply 都会唤醒对方（BP-91）。
  Reply once and only what was asked; no thanks or acknowledgements — every send/reply wakes the other side (BP-91).
- 身份：GitHub / Linear 用 owner 身份，Slack 用 bot 自己（BP-86）。
  Identity: owner on GitHub / Linear, the bot itself on Slack (BP-86).
- thread 归属显式：离开用 `--leave-thread`，跨 thread 传对 id（BP-92）。
  Make thread ownership explicit: leave with `--leave-thread`, pass the right id across threads (BP-92).
- Slack 不手动加 👀 / ✅；只有唯一回应是 reaction 时才 `--react :emoji:` 并让最终消息只有 `NO_REPLY`（BP-85）。
  Do not add 👀 / ✅ by hand; use `--react :emoji:` only when a reaction is the whole reply, with `NO_REPLY` as the final message (BP-85).
- 提及会真的 ping：确认需要通知再写 `<@U123>`（BP-93）。
  Mentions really ping; confirm the notification is wanted before writing `<@U123>` (BP-93).

## 6. 报告 / Report

按「说法 → 依据 → 结论（真 / 假 / 无法核实）」三列给表；无法核实的说明缺什么证据，不硬判。
Report as a table: claim → evidence → verdict (true / false / cannot verify). For "cannot verify", say what evidence is missing instead of guessing.

## 限制 / Limits

- 只核对与建议，不改文件、不代发、不 ping。
  Verify and advise; never edit, post or ping.
- 没有实测不写「已验证」；前后对照要留痕（BP-123）。
  Never claim "verified" without an observed result; leave a trace of before/after comparisons (BP-123).
