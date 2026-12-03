#!/usr/bin/env bash
# pack-bot.sh — 把一个 ~/.orca/bots/<dir> 脱敏打包成 bots/<slug>/
#
# 用途：把本机跑过的 bot 目录脱敏成市场可发布的包，剔除一切会泄露身份、
# 凭证、记忆的内容。脚本幂等：重复运行会重建同一个输出目录，结果一致。
#
# 用法：pack-bot.sh <bot-home> <slug> [选项]
#   --version <v>        版本号（默认 1.0.0）
#   --workspaces <列表>  声明会碰哪些工作区，逗号分隔（默认「只读」）
#   --min-orca <v>       最低 Orca 版本（默认 1.4.248）
#   --changelog <文本>   更新记录（默认「首版：从现有 bot 脱敏」）
#   --out <dir>          输出目录（默认 <git 根>/bots/<slug>）
#   -h, --help           显示帮助
set -euo pipefail

PROG="$(basename "$0")"

usage() {
  printf '%s\n' \
    "用法: $PROG <bot-home> <slug> [选项]" \
    "" \
    "把一个 ~/.orca/bots/<dir> 脱敏打包成 bots/<slug>/。" \
    "" \
    "选项:" \
    "  --version <v>        版本号（默认 1.0.0）" \
    "  --workspaces <列表>  声明会碰哪些工作区，逗号分隔（默认「只读」）" \
    "  --min-orca <v>       最低 Orca 版本（默认 1.4.248）" \
    "  --changelog <文本>   更新记录（默认「首版：从现有 bot 脱敏」）" \
    "  --out <dir>          输出目录（默认 <git 根>/bots/<slug>）" \
    "  -h, --help           显示帮助"
  exit "${1:-0}"
}

# 依赖检查：需要 jq 解析 JSON。
if ! command -v jq >/dev/null 2>&1; then
  echo "$PROG: 需要 jq，请先安装（apt install jq / brew install jq）。" >&2
  exit 1
fi

VERSION="1.0.0"
WORKSPACES="只读"
MIN_ORCA="1.4.248"
CHANGELOG="首版：从现有 bot 脱敏"
OUT=""
BOT_HOME=""
SLUG=""

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --version) VERSION="${2:?$PROG: --version 需要一个值}"; shift 2 ;;
    --workspaces) WORKSPACES="${2:?$PROG: --workspaces 需要一个值}"; shift 2 ;;
    --min-orca) MIN_ORCA="${2:?$PROG: --min-orca 需要一个值}"; shift 2 ;;
    --changelog) CHANGELOG="${2:?$PROG: --changelog 需要一个值}"; shift 2 ;;
    --out) OUT="${2:?$PROG: --out 需要一个值}"; shift 2 ;;
    --) shift; break ;;
    -*) echo "$PROG: 未知选项 $1" >&2; usage 2 ;;
    *)
      if [ -z "$BOT_HOME" ]; then BOT_HOME="$1"
      elif [ -z "$SLUG" ]; then SLUG="$1"
      else echo "$PROG: 多余参数 $1" >&2; usage 2; fi
      shift ;;
  esac
done

if [ -z "$BOT_HOME" ] || [ -z "$SLUG" ]; then
  echo "$PROG: 缺少 bot 目录或 slug。" >&2
  usage 2
fi

BOT_HOME="$(cd "$BOT_HOME" && pwd)"
[ -f "$BOT_HOME/SOUL.md" ] || { echo "$PROG: $BOT_HOME 没有 SOUL.md，不是有效的 bot 目录。" >&2; exit 1; }

# 输出目录：默认用脚本所在 git 仓库根下的 bots/<slug>。
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if REPO_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)"; then
  : # 在 git 仓库内
else
  REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
fi
if [ -z "$OUT" ]; then
  OUT="$REPO_ROOT/bots/$SLUG"
fi

# ---- 提取元数据 -----------------------------------------------------------
NAME=""
AGENT=""
if [ -f "$BOT_HOME/bot.json" ]; then
  NAME="$(jq -r '.name // empty' "$BOT_HOME/bot.json" 2>/dev/null || true)"
  AGENT="$(jq -r '.agent // empty' "$BOT_HOME/bot.json" 2>/dev/null || true)"
fi
if [ -z "$NAME" ]; then
  # 兜底：取 SOUL 首个标题。
  NAME="$(sed -n 's/^# \{0,1\}//p' "$BOT_HOME/SOUL.md" | head -1 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
fi
if [ -z "$AGENT" ]; then
  echo "$PROG: 无法从 bot.json 提取 agent 字段，请确认 bot.json 存在且含真实 agent。" >&2
  exit 1
fi

# purpose：SOUL 里第一个非标题、非空行。
PURPOSE="$(grep -vE '^[[:space:]]*(#|$)' "$BOT_HOME/SOUL.md" | head -1 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

# skills：skills/<name>/SKILL.md 的目录名。
SKILLS=()
if [ -d "$BOT_HOME/skills" ]; then
  for d in "$BOT_HOME"/skills/*/; do
    [ -d "$d" ] || continue
    sname="$(basename "$d")"
    [ -f "$d/SKILL.md" ] && SKILLS+=("$sname")
  done
fi

# MCP：只从 .orca/bot-tools.json 提取地址类字段，绝不带凭证。
MCP=()
if [ -f "$BOT_HOME/.orca/bot-tools.json" ]; then
  while IFS= read -r addr; do
    [ -n "$addr" ] && MCP+=("$addr")
  done < <(jq -r '.. | objects | (.url // .address // .baseUrl // empty) | select(type == "string")' "$BOT_HOME/.orca/bot-tools.json" 2>/dev/null | sort -u || true)
fi

# ---- 输出目录（幂等：先清空再重建）------------------------------------
rm -rf "$OUT"
mkdir -p "$OUT/skills"

cp "$BOT_HOME/SOUL.md" "$OUT/SOUL.md"
if [ -f "$BOT_HOME/AGENTS.md" ]; then
  cp "$BOT_HOME/AGENTS.md" "$OUT/AGENTS.md"
fi

for sname in "${SKILLS[@]}"; do
  mkdir -p "$OUT/skills/$sname"
  cp "$BOT_HOME/skills/$sname/SKILL.md" "$OUT/skills/$sname/SKILL.md"
done

# skills.txt：skill 名列表，一行一个。
if [ "${#SKILLS[@]}" -gt 0 ]; then
  printf '%s\n' "${SKILLS[@]}" > "$OUT/skills.txt"
else
  : > "$OUT/skills.txt"
fi

# 生成 JSON 数组（安全处理空数组）。
skills_json() {
  if [ "${#SKILLS[@]}" -gt 0 ]; then printf '%s\n' "${SKILLS[@]}" | jq -R . | jq -s .; else printf '[]'; fi
}
mcp_json() {
  if [ "${#MCP[@]}" -gt 0 ]; then printf '%s\n' "${MCP[@]}" | jq -R . | jq -s .; else printf '[]'; fi
}

SKILLS_JSON="$(skills_json)"
MCP_JSON="$(mcp_json)"
WS_JSON="$(printf '%s' "$WORKSPACES" | jq -R 'split(",") | map(. | gsub("^\\s+|\\s+$"; ""))')"

# manifest.json
jq -n \
  --arg slug "$SLUG" \
  --arg name "$NAME" \
  --arg purpose "$PURPOSE" \
  --arg version "$VERSION" \
  --arg agent "$AGENT" \
  --arg minOrca "$MIN_ORCA" \
  --arg changelog "$CHANGELOG" \
  --argjson skills "$SKILLS_JSON" \
  --argjson mcp "$MCP_JSON" \
  --argjson workspaces "$WS_JSON" \
  '{ slug: $slug, name: $name, purpose: $purpose, version: $version, agent: $agent, skills: $skills, mcp: $mcp, workspaces: $workspaces, minOrca: $minOrca, changelog: $changelog }' \
  > "$OUT/manifest.json"

# tools.json：只放 MCP 地址，无凭证。
jq -n --argjson mcp "$MCP_JSON" '{ mcp: $mcp }' > "$OUT/tools.json"

# ---- 汇总输出 -------------------------------------------------------------
EXCLUDED=()
for item in MEMORY.md memory logs .orca bot.json .claude .agents import CLAUDE.md; do
  if [ -e "$BOT_HOME/$item" ]; then EXCLUDED+=("$item"); fi
done

echo "打包完成 → $OUT"
echo "  打包了: SOUL.md$( [ -f "$OUT/AGENTS.md" ] && echo ', AGENTS.md' )，skills: ${SKILLS[*]:-(无)}，manifest.json、skills.txt、tools.json"
echo "  剔除敏感: ${EXCLUDED[*]:-(未发现)}"
if [ -e "$BOT_HOME/CLAUDE.md" ]; then
  echo "  说明: CLAUDE.md 已剔除（内容多为 \"@AGENTS.md\" 或含本机信息，不属于可移植的 bot 定义）。"
fi
