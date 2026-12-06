#!/usr/bin/env bash
# Commits and pushes the allowlisted files in ~/.claude. Safe to run offline and twice at once.
set -u
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
LOG="${CLAUDE_SYNC_LOG:-$HOME/.local/state/claude-sync.log}"
LOCK="${TMPDIR:-/tmp}/claude-sync.lock"
BRANCH="${CLAUDE_SYNC_BRANCH:-main}"

mkdir -p "$(dirname "$LOG")"
cd "$CLAUDE_DIR" || exit 0
mkdir "$LOCK" 2>/dev/null || exit 0
trap 'rmdir "$LOCK"' EXIT

git add -A
if ! git diff --cached --quiet; then
  SECRET_RE='(AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|glpat-[A-Za-z0-9_-]{20}|xox[abp]-[0-9A-Za-z-]{10,}|sk-ant-[A-Za-z0-9_-]{20,}|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.|://[^/:@ ]+:[^@ ]{8,}@)'
  hits=$(git diff --cached --name-only -z | xargs -0 grep -lIE "$SECRET_RE" 2>/dev/null)
  if [ -n "$hits" ]; then
    git reset -q
    echo "$(date '+%F %T') blocked, possible secret in: $(echo $hits)" >> "$LOG"
    exit 0
  fi

  git commit -q -m "Sync memory and skills" || exit 0
fi

# Push even with nothing new, so a push that failed offline is retried.
git push -q origin "HEAD:$BRANCH" >> "$LOG" 2>&1 || echo "$(date '+%F %T') push failed, will retry next run" >> "$LOG"
