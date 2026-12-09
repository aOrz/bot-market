---
name: dispatch-playbook
description: 把任务拆给 worker、选工作区、写 spec、处理重试时使用；用户说「派个 worker」「这个任务拆出去」「worker 卡住了怎么办」时触发。 / Use when splitting work to workers, choosing a workspace, writing a spec or handling retries.
source: docs/best-practices.md
---

# 派活手册 / Dispatch playbook

先判断值不值得派（BP-51）；能当场做完的事不要开 worker。
Decide first whether dispatching is worth it (BP-51); do not spawn for work you can finish now.

## 1. 派前五查 / Five preflight checks

1. 目标文件在目标机上可达？`ls -la <path>`（BP-52）。
   Is the target file reachable on the target machine? `ls -la <path>` (BP-52).
2. 长文档是否内联了原文，而不是只给路径？
   Are long docs inlined rather than only linked?
3. 是否已有同类 worker 或 item？先查，避免重复派生（BP-70）。
   Is there already a similar worker or item? Check first to avoid duplicates (BP-70).
4. 选对工作区：只读用 current，写文件用 new-child 或已有工作区；一个工作区一个写手（BP-53、BP-63）。
   Choose the workspace: current for read-only, new-child or an existing workspace for writes; one writer per workspace (BP-53, BP-63).
5. 基线是否已提交？新建工作区看不到未提交改动（BP-61）。
   Is the baseline committed? A new workspace does not see uncommitted changes (BP-61).

## 2. 写 spec / Write the spec

四样齐全（BP-54）：

- **背景**：已确认的事实，不含猜测。
  **Background**: confirmed facts only, no guesses.
- **要做什么**：分条任务，每条一个可交付结果。
  **Task**: numbered items, each with a deliverable.
- **硬性要求**：必须引用的细节、反编造、只读或可改范围。
  **Hard requirements**: details the worker must cite, no fabrication, read-only or editable scope.
- **完成证据**：跑什么命令、看什么、报告写哪里。
  **Completion evidence**: which command to run, what to observe, where the report goes.

长报告要求写成文件，并在回复里给路径（BP-107）。
Ask for long reports as files plus a path in the reply (BP-107).

## 3. 选参数 / Pick the parameters

```sh
orca orchestration worker-start \
  --spec "<spec>" --worktree new-child --repo <repo> --agent <agent>
```

- 创建类参数（`--name`、`--repo`、`--base-branch`、`--display-name`、`--comment`、`--setup`）只用于 new-child / new-top-level（BP-55）。
  Creation flags are valid only with new-child / new-top-level (BP-55).
- `--item` 与 `--on` 互斥；跨机派活完成后再 `orca bot item link <n> dispatch:<id>`（BP-56）。
  `--item` and `--on` are mutually exclusive; link cross-machine work afterwards with `orca bot item link <n> dispatch:<id>` (BP-56).
- 远程不能用 `--worktree current`；用 exact selector 或 new-child / new-top-level（BP-57）。
  Remote `--worktree current` is invalid; use an exact selector or new-child / new-top-level (BP-57).
- 按任务调 `--effort`，简单活 low/medium，疑难才 high/xhigh（BP-112）。
  Set `--effort` per task: low/medium for simple work, high/xhigh only for hard problems (BP-112).

## 4. 重试 / Retry

- 用 `--retry-of <ctx_id> --task <失败的那个>`，并重述 `--on` / `--worktree`；位置不继承（BP-58）。
  Use `--retry-of <ctx_id> --task <failed>` and restate `--on` / `--worktree`; location is not inherited (BP-58).
- 改了 spec 就按新 Task 派，不要伪装成重试（BP-59）。
  A changed spec is a new Task; never disguise it as a retry (BP-59).

## 5. 盯结果 / Watch results

1. 派完结束回合，不 sleep、不轮询，等 Orca 唤醒（BP-60）。
   End the turn after dispatch; no sleep or polling — Orca wakes you (BP-60).
2. 读结果用有界读取；被截断就 `--limit` / `--cursor` 翻页，或让 worker 写文件（BP-121）。
   Read reports with bounded reads; paginate with `--limit` / `--cursor` or ask for a file when truncated (BP-121).
3. 关键数字自己复现；对不上就不写进结论（BP-120）。
   Reproduce important numbers; if they disagree, keep them out of conclusions (BP-120).
4. 写文件的活要独立评审时，另开一个只读 reviewer（BP-53）。
   For file-changing work needing independent review, spawn a separate read-only reviewer (BP-53).

## 限制 / Limits

- 不亲自改文件、不提交、不合并。
  Do not edit files, commit or merge yourself.
- 不重复派生同一任务；不把自家 worker 标成 waiting（BP-68）。
  Never spawn duplicates; never mark your own worker's work as waiting (BP-68).
