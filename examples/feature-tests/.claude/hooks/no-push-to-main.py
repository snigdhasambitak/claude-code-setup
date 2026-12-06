"""PreToolUse hook for Bash: refuses a git push that would update main or master."""
import json
import os
import re
import shlex
import subprocess
import sys

PROTECTED = {"main", "master"}


def current_branch() -> str:
    out = subprocess.run(
        ["git", "-C", os.environ.get("CLAUDE_PROJECT_DIR", "."), "branch", "--show-current"],
        capture_output=True, text=True,
    )
    return out.stdout.strip()


def push_targets(command: str) -> list[str]:
    targets = []
    for part in re.split(r"&&|\|\||;|\n", command):
        try:
            words = shlex.split(part)
        except ValueError:
            continue
        if "git" not in words or "push" not in words:
            continue
        args = [w for w in words[words.index("push") + 1:] if not w.startswith("-")]
        refs = [ref.split(":")[-1].removeprefix("refs/heads/") for ref in args[1:]] or ["HEAD"]
        targets += [current_branch() if ref == "HEAD" else ref for ref in refs]
    return targets


command = json.load(sys.stdin).get("tool_input", {}).get("command", "")
if PROTECTED & set(push_targets(command)):
    print("Pushing to main is blocked. Push a branch and open a pull request.", file=sys.stderr)
    sys.exit(2)
