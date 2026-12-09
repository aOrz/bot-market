---
name: market-listing
description: 把脱敏后的 bot 包登记进市场、打 tag、做 commit 锁并开 PR 时使用；用户说「上架这个 bot」「加进 index.json」「开个市场 PR」时触发。 / Use when listing a sanitized bot package in the market: index entry, tag, commit lock and PR.
source: docs/best-practices.md
---

# 市场登记 / Market listing

只在 bot 包已经脱敏、准备上架时使用；包还没打包时先交给 bot-packager。
Use only when the package is already sanitized and ready to list; send unpacked work to bot-packager first.

## 1. 写 index 条目 / Build the index entry

字段 = manifest 的十个字段 + `tags`、`ref`、`commit`、`soul`（BP-41）。
Fields = the ten manifest fields plus `tags`, `ref`, `commit` and `soul` (BP-41).

- `ref` 固定为 `bots/<slug>/v<version>`（BP-42）。
  `ref` is always `bots/<slug>/v<version>` (BP-42).
- `tags` 给 2–4 个中英标签。
  Give 2–4 Chinese and English tags.
- `soul` 必须与 `bots/<slug>/SOUL.md` 逐字节一致（BP-43）。

```sh
jq --slurpfile m bots/<slug>/manifest.json \
   --rawfile soul bots/<slug>/SOUL.md \
   --argjson tags '["中文","english"]' \
   -n '$m[0] as $b | {
     slug: $b.slug, name: $b.name, purpose: $b.purpose, tags: $tags,
     version: $b.version, ref: ("bots/" + $b.slug + "/v" + $b.version),
     commit: "0000000000000000000000000000000000000000",
     agent: $b.agent, skills: $b.skills, mcp: $b.mcp,
     workspaces: $b.workspaces, minOrca: $b.minOrca,
     changelog: $b.changelog, soul: $soul
   }'
```

## 2. 两段提交与 tag / Two commits and a tag

1. 把包和占位 index 一起提交，得到 H1（BP-44）。
   Commit the package and the placeholder index together to get H1 (BP-44).
2. `git tag bots/<slug>/v<version> <H1>`，八个包共用同一个 H1 时逐个打。
   Tag H1; when several packages share one H1, tag each in turn.
3. 用 jq 回填 `commit = H1`，再提交得 H2。
   Backfill `commit = H1` with jq, then commit to get H2.
4. `git push -u origin <branch> && git push origin --tags`，务必推 tag，否则 squash 后无法按 tag clone。
   Push the branch and tags; skipping tags breaks clone-by-tag after a squash merge.

## 3. 提交前校验 / Pre-submit checks

- `orca plugin validate ./bot-market` 必须 exit 0（BP-48）。
  `orca plugin validate ./bot-market` must exit 0 (BP-48).
- 在 `git diff --cached` 上 grep 敏感路径与密钥模式（BP-49）。
  Grep the staged diff for sensitive paths and key patterns (BP-49).
- 确认 `index.json` 顶层 `updatedAt` 改成当天，必要时递增 `version`（BP-50）。
  Set the top-level `updatedAt` to today and bump `version` when needed (BP-50).

## 4. 开 PR / Open the PR

`gh pr create --base master --head <branch>`，body 写清用途、workspaces、所需 MCP、验证命令，并请审查者重点看 SOUL（BP-46、BP-47）。
Use `gh pr create --base master --head <branch>`; the body states purpose, workspaces, required MCPs and verification, and asks reviewers to focus on SOUL (BP-46, BP-47).

## 限制 / Limits

- 只改目标 bot 目录与 index.json；不顺手格式化别的文件。
  Touch only the target bot directory and index.json; do not reformat other files.
- 不移动 tag、不 force-push、不把凭证写进任何提交。
  Never move tags, force-push, or commit credentials.
