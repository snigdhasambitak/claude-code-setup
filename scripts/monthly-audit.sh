#!/usr/bin/env bash
# Audits instructions and skills, and checks old memory notes against today's code. Writes reports, never edits.
set -euo pipefail
CLAUDE_DIR="${1:-$HOME/.claude}"
DAYS="${2:-30}"
OUT="${CLAUDE_AUDIT_DIR:-$HOME/claude-audits}/$(date +%F)"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT" "$WORK/config/.claude" "$WORK/memory"
HEADLESS=(--setting-sources project --no-session-persistence --permission-mode default)

[ -f "$CLAUDE_DIR/CLAUDE.md" ] && cp "$CLAUDE_DIR/CLAUDE.md" "$WORK/config/"
for d in skills agents commands rules output-styles; do
  [ -d "$CLAUDE_DIR/$d" ] && rsync -a --exclude .trash --exclude synced "$CLAUDE_DIR/$d" "$WORK/config/.claude/"
done
git -C "$WORK/config" init -q
(cd "$WORK/config" && claude -p "/doctor prompt-audit ." "${HEADLESS[@]}" \
  --allowedTools Read Glob Grep "Bash(test:*)" "Bash(readlink:*)" "Bash(ls:*)" "Bash(find:*)" "Bash(stat:*)" \
  --disallowedTools Edit Write NotebookEdit > "$OUT/instructions.md")

python3 "$HERE/stale-notes.py" "$CLAUDE_DIR/projects" "$DAYS" > "$WORK/memory/stale.md"
if [ -s "$WORK/memory/stale.md" ]; then
  repos=()
  while IFS= read -r r; do repos+=(--add-dir "$r"); done < <(sed -n 's/^Repo: \(\/.*\)$/\1/p' "$WORK/memory/stale.md" | sort -u)
  (cd "$WORK/memory" && claude -p "stale.md lists memory notes my coding agent wrote more than $DAYS days ago, with the repo each one belongs to.
Check each note against that repo as it is today: the files, commands, versions and config it names.
Give each note one verdict: keep, update or delete. Quote the evidence: a file and line, or what is missing.
For update, give the new note text. If the repo cannot settle it, say keep and why.
Do not edit anything. Write only the list, as markdown with a heading per note and no bold." "${HEADLESS[@]}" "${repos[@]}" \
    --tools Read Glob Grep --allowedTools Read Glob Grep > "$OUT/memory.md")
fi
echo "Reports written to $OUT"
