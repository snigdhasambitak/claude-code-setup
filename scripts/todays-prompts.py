"""Prints what you typed in Claude Code sessions on one day, grouped by project. Tool output is left out."""
import datetime
import glob
import json
import os
import sys


def prompts(path: str, day: str) -> list[str]:
    found = []
    with open(path) as f:
        for line in f:
            try:
                row = json.loads(line)
            except json.JSONDecodeError:
                continue
            msg = row.get("message")
            if row.get("type") != "user" or not row.get("timestamp", "").startswith(day) or not isinstance(msg, dict):
                continue
            content = msg.get("content")
            if isinstance(content, str):
                found.append(content)
            elif isinstance(content, list):
                found += [c["text"] for c in content if c.get("type") == "text"]
    return [p.strip() for p in found if p.strip() and not p.startswith("<")]


def main(projects_dir: str, day: str) -> None:
    for project in sorted(glob.glob(os.path.join(projects_dir, "*"))):
        lines = [p for path in sorted(glob.glob(os.path.join(project, "*.jsonl"))) for p in prompts(path, day)]
        if lines:
            print(f"## {os.path.basename(project)}\n")
            print("\n".join(f"- {p[:500]}" for p in lines) + "\n")


if __name__ == "__main__":
    main(
        sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/.claude/projects"),
        sys.argv[2] if len(sys.argv) > 2 else datetime.date.today().isoformat(),
    )
