#!/usr/bin/env bash
# Stop hook: Claude may only finish when the test suite passes.
input="$(cat)"
if [ "$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("stop_hook_active", False))')" = "True" ]; then
  exit 0
fi
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
if ! out="$(python3 -m unittest discover -s tests -t . 2>&1)"; then
  printf 'Tests fail. Fix them before you finish:\n%s\n' "$(printf '%s' "$out" | tail -25)" >&2
  exit 2
fi
