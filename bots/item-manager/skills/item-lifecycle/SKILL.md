---
name: item-lifecycle
description: 用 Orca items 跟踪交付与决策、处理 needs-you/waiting/done、带版本校验更新时使用；用户说「记个 item」「这件事挂起等谁」「帮我把这个标成完成」时触发。 / Use when tracking deliverables and decisions with Orca items, including needs-you, waiting and done transitions.
source: docs/best-practices.md
---

# 事项生命周期 / Item lifecycle

item 是跨回合的台账，不是流水线；状态可以跳，closed 后不再派新活（BP-73）。
Items are a ledger across turns, not a pipeline; states can jump, and closed items accept no new work (BP-73).

## 1. 建项前查重 / Dedupe before adding

```sh
orca bot item list --link <PR/issue/thread>
orca bot item add "<标题>" [--link <PR/issue/thread>] [--comment "<上下文>"]
```

已有同链接的 item 就更新它，不要再建一条（BP-70）。
If an item already links the same target, update it instead of adding another (BP-70).

## 2. 六种状态 / Six statuses

`planned | in-progress | waiting | needs-you | done | canceled`，只用这六个（BP-64）。
Use only these six (BP-64).

| 状态 | 用法 |
| --- | --- |
| `planned` | 已排期未开工 / scheduled, not started |
| `in-progress` | 你或你的 worker 正在做 / you or your workers are on it |
| `waiting` | 等外部依赖，必须有 `--note` / waiting on an external dependency, `--note` required |
| `needs-you` | 需要 owner 决策，用结构化问题 / owner decision needed, use a structured ask |
| `done` | done-means 已达成 / done-means met |
| `canceled` | 放弃，必须给 `--reason` / abandoned, `--reason` required |

## 3. 带版本更新 / Version-checked update

```sh
orca bot item show <n>            # 读当前 Version
orca bot item set <n> --status <s> --expected-version <Version> --comment "<为什么>"
```

版本不匹配说明有人先改了；重读再决定，不要硬写（BP-65）。
A version mismatch means someone changed it first; reread before deciding, never force the write (BP-65).

## 4. needs-you 的结构化问题 / Structured decision request

```sh
orca bot item set <n> --status needs-you \
  --comment "<上下文>" \
  --ask "<一句话问题>" \
  --option "<选项A>" --option "<选项B>" \
  --recommended 2
```

让 owner 一键作答；只写一句评论会让对方自己组织答案（BP-66）。
Let the owner answer in one click; a bare comment makes them compose the answer (BP-66).

## 5. waiting 必须有唤醒方式 / Waiting needs a wake path

```sh
orca bot item set <n> --status waiting --note "CI on #123；一个 wait 会唤醒我"
```

note 写清等什么、谁/什么会唤醒；没有 note 的 waiting 等于黑洞（BP-67）。
Say what you wait on and what wakes you; a note-less wait is a black hole (BP-67).

## 6. 关联与收尾 / Link and close

- 开工时 link worker 与 PR：`--link dispatch:<id>`、`--link <PR 全 URL>`；后续 worker 用 `--item <n>` 自动挂上（BP-71）。
  At kickoff link the worker and full PR URL; later workers attach with `--item <n>` (BP-71).
- done 前对照 done-means；没达成就别关（BP-72）。
  Check done-means before done; do not close unmet work (BP-72).
- 放弃用 `orca bot item cancel <n> --reason "<原因>"`（BP-72）。
  Abandon with `orca bot item cancel <n> --reason "<why>"` (BP-72).

## 限制 / Limits

- 只维护 item 台账，不改项目文件。
  Maintain the ledger only; do not edit project files.
- 不并发覆盖；版本冲突先重读。
  No concurrent overwrite; reread on conflict.
