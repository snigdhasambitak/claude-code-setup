#!/usr/bin/env bash
# End-to-end test of the sync: allowlist, encryption, secret guard, offline retry and restore.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'gpgconf --kill gpg-agent 2>/dev/null || true; rm -rf "$WORK"' EXIT

export HOME="$WORK/home" GNUPGHOME="$WORK/gnupg" CLAUDE_SYNC_LOG="$WORK/sync.log" TMPDIR="$WORK"
export GIT_CONFIG_GLOBAL="$WORK/gitconfig"
mkdir -p "$HOME" "$GNUPGHOME" && chmod 700 "$GNUPGHOME"
git config --global user.name "Demo User"
git config --global user.email "demo@example.com"
git config --global init.defaultBranch main

pass=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
fail() { echo "FAIL  $1"; exit 1; }
remote_files() { git -C "$WORK/remote.git" ls-tree -r --name-only main; }
remote_head() { git -C "$WORK/remote.git" rev-parse main 2>/dev/null || echo none; }

# A ~/.claude with the template plus the files that must never leave the laptop.
cp -R "$REPO/dot-claude" "$HOME/.claude"
C="$HOME/.claude"
echo '{"token":"session"}' > "$C/.credentials.json"
echo '{"display":"my prompt"}' > "$C/history.jsonl"
echo '{}' > "$C/settings.local.json"
echo '{"type":"user"}' > "$C/projects/-Users-me-code-shop-api/a-session.jsonl"
mkdir -p "$C/shell-snapshots" && echo 'export TOKEN=x' > "$C/shell-snapshots/snap.sh"

gpg --batch --pinentry-mode loopback --passphrase '' --quick-gen-key "Demo User <demo@example.com>" default default never 2>/dev/null
FPR="$(gpg --list-keys --with-colons demo@example.com | awk -F: '/^fpr/{print $10; exit}')"

git init -q --bare "$WORK/remote.git"
cd "$C"
git init -q
git remote add origin "$WORK/remote.git"
git-crypt init >/dev/null
git-crypt add-gpg-user --trusted "$FPR" >/dev/null

"$C/sync/push.sh"
[ "$(remote_head)" != none ] && ok "first run pushes" || fail "first run pushes"

files="$(remote_files)"
for f in CLAUDE.md settings.json sync/push.sh skills/pr-description/SKILL.md projects/-Users-me-code-shop-api/memory/MEMORY.md; do
  grep -qx "$f" <<<"$files" || fail "allowlisted file synced: $f"
done
ok "allowlisted files are synced"
for f in .credentials.json history.jsonl settings.local.json projects/-Users-me-code-shop-api/a-session.jsonl shell-snapshots/snap.sh; do
  grep -qx "$f" <<<"$files" && fail "never synced: $f"
done
ok "credentials, history, transcripts and local settings stay local"

git -C "$WORK/remote.git" show main:CLAUDE.md | head -c 9 | grep -q GITCRYPT && ok "CLAUDE.md is encrypted on the remote" || fail "CLAUDE.md is encrypted on the remote"
git -C "$WORK/remote.git" show main:.gitignore | grep -q '^!CLAUDE.md$' && ok ".gitignore stays readable" || fail ".gitignore stays readable"

before="$(remote_head)"
key="AKIA""IOSFODNN7EXAMPLE"
echo "aws key for later: $key" >> "$C/projects/-Users-me-code-shop-api/memory/use-pnpm.md"
"$C/sync/push.sh"
[ "$(remote_head)" = "$before" ] && ok "a staged AWS key blocks the sync" || fail "a staged AWS key blocks the sync"
grep -q "blocked, possible secret in: projects/-Users-me-code-shop-api/memory/use-pnpm.md" "$CLAUDE_SYNC_LOG" && ok "the block is logged with the file name" || fail "the block is logged"
git -C "$C" checkout -q -- projects/-Users-me-code-shop-api/memory/use-pnpm.md

git -C "$C" remote set-url origin "$WORK/offline.git"
echo "- [Offline note](offline.md): written on a plane" >> "$C/projects/-Users-me-code-shop-api/memory/MEMORY.md"
"$C/sync/push.sh"
grep -q "push failed" "$CLAUDE_SYNC_LOG" && ok "an offline push is logged, the commit stays local" || fail "offline push logged"
git -C "$C" remote set-url origin "$WORK/remote.git"
"$C/sync/push.sh"
git -C "$WORK/remote.git" show main:projects/-Users-me-code-shop-api/memory/MEMORY.md >/dev/null
[ "$(remote_head)" = "$(git -C "$C" rev-parse HEAD)" ] && ok "the next run pushes it with nothing new to commit" || fail "retry after offline"

git clone -q "$WORK/remote.git" "$WORK/restore"
head -c 9 "$WORK/restore/CLAUDE.md" | grep -q GITCRYPT && ok "a fresh clone is unreadable without the key" || fail "fresh clone unreadable"
(cd "$WORK/restore" && git-crypt unlock >/dev/null)
head -1 "$WORK/restore/CLAUDE.md" | grep -qx "# How I work" && ok "git-crypt unlock with the GPG key restores it" || fail "unlock restores"
grep -q "Offline note" "$WORK/restore/projects/-Users-me-code-shop-api/memory/MEMORY.md" && ok "the restored memory has the latest note" || fail "restored memory"

out="$(python3 "$REPO/scripts/startup-tokens.py" "$REPO/tests/fixtures/projects")"
grep -q "^2026-11         3   32503  31204$" <<<"$out" && ok "startup-tokens reads only the first request of each session" || fail "startup-tokens: $out"

HOOKS="$REPO/examples/feature-tests/.claude/hooks"
proj="$WORK/hookproj"
git init -q "$proj"
expect() { # branch command want_exit
  git -C "$proj" symbolic-ref HEAD "refs/heads/$1"
  printf '{"tool_input":{"command":"%s"}}' "$2" | CLAUDE_PROJECT_DIR="$proj" python3 "$HOOKS/no-push-to-main.py" 2>/dev/null && got=0 || got=$?
  [ "$got" = "$3" ] || fail "push guard on $1: '$2' gave $got, want $3"
}
expect main "git push origin main" 2
expect main "git push" 2
expect main "git push -u origin HEAD" 2
expect main "git push origin feature/x" 0
expect feature/x "git push" 0
expect feature/x "git push origin HEAD:main" 2
expect feature/x "make test && git push origin main" 2
expect feature/x "ls -la" 0
ok "push guard blocks every push to main and nothing else"

cp -R "$REPO/examples/feature-tests" "$WORK/cart"
(cd "$WORK/cart" && echo '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$WORK/cart" .claude/hooks/run-tests.sh) || fail "stop hook passes a green suite"
sed -i.bak 's/i.unit_price_cents \* i.quantity/i.unit_price_cents/' "$WORK/cart/cart.py"
code=0; msg="$(cd "$WORK/cart" && echo '{"stop_hook_active":false}' | CLAUDE_PROJECT_DIR="$WORK/cart" .claude/hooks/run-tests.sh 2>&1)" || code=$?
[ "$code" = 2 ] && grep -q "test_sums_price_times_quantity" <<<"$msg" && ok "stop hook blocks a red suite and names the failing test" || fail "stop hook on red suite gave $code"
(cd "$WORK/cart" && echo '{"stop_hook_active":true}' | CLAUDE_PROJECT_DIR="$WORK/cart" .claude/hooks/run-tests.sh) && ok "stop hook lets go on the second stop, so it cannot loop" || fail "stop hook loop guard"

for c in "$REPO"/evals/pr-description/cases/*/; do python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$c/case.json"; done
printf 'SHOP-142: Require an email address at signup\n\nSignups without an email crashed. A missing email now returns a validation error.\n' > "$WORK/good.md"
printf 'Added retry logic\n\n- Changed shop/payments/client.py\n' > "$WORK/bad.md"
python3 "$REPO/evals/pr-description/grade.py" "$REPO/evals/pr-description/cases/03-null-email/case.json" "$WORK/good.md" | grep -qv false && \
python3 "$REPO/evals/pr-description/grade.py" "$REPO/evals/pr-description/cases/01-retry-503/case.json" "$WORK/bad.md" | grep -q false && \
  ok "the eval grader passes a good description and fails a bad one" || fail "eval grader"

out="$(python3 "$REPO/scripts/todays-prompts.py" "$REPO/tests/fixtures/review" 2026-12-04)"
[ "$(grep -c '^- ' <<<"$out")" = 6 ] && ! grep -q "secret tool output\|from yesterday" <<<"$out" && ok "the nightly review reads only that day's prompts, never tool output" || fail "todays-prompts: $out"

# The monthly audit: stub claude so the test checks what is sent, not what a model answers.
code="$WORK/code/shop-api"
mkdir -p "$WORK/code" "$WORK/bin" && cp -R "$REPO/tests/fixtures/stale/shop-api" "$code"
folder="$(python3 -c 'import re,sys; print(re.sub(r"[^A-Za-z0-9]", "-", sys.argv[1]))' "$code")"
audit_home="$WORK/audit-home"
mkdir -p "$audit_home/projects/$folder" "$audit_home/skills/demo"
cp -R "$REPO/tests/fixtures/stale/memory" "$audit_home/projects/$folder/memory"
touch -t 202601010000 "$audit_home/projects/$folder/memory/payments-migration.md" "$audit_home/projects/$folder/memory/run-tests.md"
echo "# How I work" > "$audit_home/CLAUDE.md" && echo "demo skill" > "$audit_home/skills/demo/SKILL.md"
cat > "$WORK/bin/claude" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" "---" >> "$CALLS"
[ -f stale.md ] && cat stale.md
[ -f CLAUDE.md ] && [ -f .claude/skills/demo/SKILL.md ] && echo "audit saw CLAUDE.md and skills"
exit 0
STUB
chmod +x "$WORK/bin/claude"
export CALLS="$WORK/calls.txt"
PATH="$WORK/bin:$PATH" CLAUDE_AUDIT_DIR="$WORK/audits" bash "$REPO/scripts/monthly-audit.sh" "$audit_home" 30 >/dev/null
out="$WORK/audits/$(date +%F)"
grep -q "audit saw CLAUDE.md and skills" "$out/instructions.md" && ok "the audit runs on a copy of the instructions and skills" || fail "audit input"
grep -q "^## payments-migration.md" "$out/memory.md" && grep -q "^## run-tests.md" "$out/memory.md" && ! grep -q "fresh-note" "$out/memory.md" && \
  ok "the memory check gets notes older than 30 days and skips fresh ones" || fail "stale selection: $(cat "$out/memory.md")"
grep -qx "Repo: $code" "$out/memory.md" && grep -A1 -x -- "--add-dir" "$CALLS" | grep -qx "$code" && ok "each note is matched to its repo, which the check may read" || fail "repo mapping"
[ "$(grep -cx -- "--no-session-persistence" "$CALLS")" = 2 ] && grep -A3 -x -- "--disallowedTools" "$CALLS" | grep -qx Edit && \
  grep -qx -- "--tools" "$CALLS" && ! grep -qx -e Edit -e Write -e Bash <<<"$(sed -n '/^--tools$/,/^--allowedTools$/p' "$CALLS")" && ok "both runs are read-only and leave no session behind" || fail "read-only flags"

echo "PASS $pass/$pass"
