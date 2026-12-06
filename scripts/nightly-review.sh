#!/usr/bin/env bash
# Reads today's prompts and writes proposed memory and skill changes. It never edits them itself.
set -euo pipefail
PROJECTS="${1:-$HOME/.claude/projects}"
DAY="${2:-$(date +%F)}"
OUT="${CLAUDE_PROPOSALS_DIR:-$HOME/.claude/proposals}/$DAY.md"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

python3 "$HERE/todays-prompts.py" "$PROJECTS" "$DAY" > "$WORK/prompts.md"
[ -s "$WORK/prompts.md" ] || exit 0
mkdir -p "$(dirname "$OUT")"

cd "$WORK"
claude -p "prompts.md holds everything I typed to my coding agent today, by project.
Find: every correction I made, anything I asked for twice, and any job I walked the agent through step by step.
For each one, propose one exact change: a line for CLAUDE.md, a memory note (name, description, body with Why and How to apply), or a new or changed skill.
Say which project it belongs to and quote the prompt it comes from.
Skip one-off requests. If nothing qualifies, say so. Write only the proposals, as markdown." \
  --setting-sources project --no-session-persistence --tools "Read" --allowedTools "Read" > "$OUT"
echo "Proposals written to $OUT"
