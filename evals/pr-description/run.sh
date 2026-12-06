#!/usr/bin/env bash
# Runs the pr-description skill on every case and grades it. Usage: run.sh [runs per case]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SKILL="${SKILL:-$HERE/../../dot-claude/skills/pr-description/SKILL.md}"
RUNS="${1:-1}"
OUT="$HERE/results/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

for dir in "$HERE"/cases/*/; do
  name="$(basename "$dir")"
  for run in $(seq 1 "$RUNS"); do
    prompt="Write the pull request title and description for this change.
Context from the author: $(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["context"])' "$dir/case.json")
Reply with the title on the first line, a blank line, then the description. Nothing else.

$(cat "$dir/diff.patch")"
    (cd "$WORK" && claude -p "$prompt" --append-system-prompt "$(cat "$SKILL")" \
      --setting-sources project --no-session-persistence --tools "") > "$OUT/$name-$run.md"
    python3 "$HERE/grade.py" "$dir/case.json" "$OUT/$name-$run.md" > "$OUT/$name-$run.json"
  done
done

"$HERE/report.sh" "$OUT"
