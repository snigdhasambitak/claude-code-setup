#!/usr/bin/env bash
# Grades saved answers again, for when the grader changes. Usage: regrade.sh results/<run>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(cd "$1" && pwd)"
for answer in "$OUT"/*.md; do
  [ "$(basename "$answer")" = report.md ] && continue
  name="$(basename "$answer" .md)"
  python3 "$HERE/grade.py" "$HERE/cases/${name%-*}/case.json" "$answer" > "$OUT/$name.json"
done
